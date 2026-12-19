--!strict
-- Compras em Robux. Com os IDs em 0 (Catalog), nada é vendido e a loja mostra "em breve".
-- ProcessReceipt só confirma depois de entregar e salvar, e nunca entrega o mesmo recibo duas vezes.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Economy = require(script.Parent.Economy)
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Parent.Lib.Util)

local Monetization = {}

local MAX_RECEIPTS = 50

local function packFor(productId: number): Catalog.FaiscaPack?
	if productId == 0 then
		return nil
	end
	for _, pack in Catalog.FaiscaPacks do
		if pack.productId == productId then
			return pack
		end
	end
	return nil
end

local function checkVip(player: Player)
	if Catalog.VipPassId == 0 then
		return
	end
	local ok, owns = Util.withRetry(3, "VipCheck", function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, Catalog.VipPassId)
	end)
	if ok and owns then
		PlayerData.setVip(player, true)
	end
end

local function processReceipt(info: { [string]: any }): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local profile = player and PlayerData.get(player)
	if not player or not profile then
		return Enum.ProductPurchaseDecision.NotProcessedYet -- o Roblox tenta de novo quando ele voltar
	end
	local receiptId = tostring(info.PurchaseId)
	if table.find(profile.receipts, receiptId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted -- já entregue antes
	end
	local pack = packFor(info.ProductId)
	if not pack then
		warn("[Monetization] produto desconhecido:", info.ProductId)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	Economy.grantFaiscas(player, pack.amount)
	table.insert(profile.receipts, receiptId)
	while #profile.receipts > MAX_RECEIPTS do
		table.remove(profile.receipts, 1)
	end
	if not PlayerData.save(player, false) then
		-- desfaz para não entregar de novo sem registro
		profile.faiscas -= pack.amount
		table.remove(profile.receipts, table.find(profile.receipts, receiptId) or #profile.receipts)
		PlayerData.markChanged(player)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	Economy.notify(player, `+{pack.amount} Faíscas. Obrigado!`, Config.Colors.Amber)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function Monetization.init()
	PlayerData.Loaded:Connect(function(player)
		checkVip(player)
	end)
	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if purchased and passId == Catalog.VipPassId and Catalog.VipPassId ~= 0 then
			PlayerData.setVip(player, true)
			Economy.notify(player, "Passe do Observatório ativo: Faíscas em dobro e rastro Eclipse!", Config.Colors.Amber)
		end
	end)
end

function Monetization.start() end

return Monetization

--!strict
-- Compras em Robux. Com os IDs em 0 (Catalog), nada é vendido e a loja mostra "em breve".
-- ProcessReceipt só confirma depois de entregar, e nunca entrega o mesmo recibo duas vezes.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Usos = require(ReplicatedStorage.Shared.Usos)
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Parent.Lib.Util)

local Monetization = {}

-- Quem entrega cada produto (os sistemas registram no init: ninho, ovos)
local deliverers: { [string]: (player: Player) -> boolean } = {}
function Monetization.onProduct(key: string, fn: (player: Player) -> boolean)
	deliverers[key] = fn
end

local MAX_RECEIPTS = 50

local function productKey(productId: number): string?
	if productId == 0 then
		return nil
	end
	for _, prod in Catalog.Products do
		if prod.productId == productId then
			return prod.key
		end
	end
	if Usos.Punhado.productId == productId then
		return Usos.Punhado.key
	end
	for _, c in Usos.Cestas do
		if c.productId == productId then
			return c.key
		end
	end
	return nil
end

local function checkPasses(player: Player)
	for _, pass in Catalog.Passes do
		if pass.passId ~= 0 then
			local ok, owns = Util.withRetry(3, "PassCheck", function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.passId)
			end)
			if ok and owns then
				PlayerData.setPass(player, pass.key, true)
			end
		end
	end
end

local function processReceipt(info: any): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local p = player and PlayerData.get(player)
	if not player or not p then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local receiptId = tostring(info.PurchaseId)
	if table.find(p.receipts, receiptId) then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	local key = productKey(info.ProductId)
	local deliver = key and deliverers[key]
	if not deliver then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if not deliver(player) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	table.insert(p.receipts, receiptId)
	while #p.receipts > MAX_RECEIPTS do
		table.remove(p.receipts, 1)
	end
	-- salva antes de confirmar: se o servidor cair agora, o recibo não se perde
	if not PlayerData.save(player, false) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function Monetization.init()
	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
		if not purchased then
			return
		end
		for _, pass in Catalog.Passes do
			if pass.passId ~= 0 and pass.passId == passId then
				PlayerData.setPass(player, pass.key, true)
			end
		end
	end)
	PlayerData.Loaded:Connect(function(player)
		task.spawn(checkPasses, player)
	end)
end

return Monetization

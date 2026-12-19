--!strict
-- Faíscas, XP, diário e loja. Toda conta acontece aqui, com o preço da tabela do servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Levels = require(ReplicatedStorage.Shared.Levels)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Parent.Lib.Util)

local Economy = {}

Economy.ItemEquipped = Util.signal() :: Util.Signal<Player>

local function notify(player: Player, text: string, color: Color3?)
	Net.event("Notify"):FireClient(player, text, color or Config.Colors.Amber)
end
Economy.notify = notify

-- Dá Faíscas e XP. `reason` aparece no aviso do jogador ("+40 chegou em 2º").
function Economy.reward(player: Player, faiscas: number, xp: number, reason: string?)
	local p = PlayerData.get(player)
	if not p then
		return
	end
	local mult = if PlayerData.isVip(player) then Catalog.VipMultiplier else 1
	local gained = math.floor(faiscas * mult)
	local levelBefore = Levels.fromXp(p.xp)
	p.faiscas += gained
	p.xp += xp
	local levelAfter = Levels.fromXp(p.xp)
	if gained > 0 and reason then
		Net.event("Fx"):FireClient(player, "reward", { amount = gained, xp = xp, reason = reason })
	end
	if levelAfter > levelBefore then
		local bonus = 30 + levelAfter * 10
		p.faiscas += bonus
		Net.event("Fx"):FireClient(player, "levelUp", { level = levelAfter, bonus = bonus })
	end
	PlayerData.markChanged(player)
end

function Economy.grantFaiscas(player: Player, amount: number): boolean
	local p = PlayerData.get(player)
	if not p then
		return false
	end
	p.faiscas += amount
	PlayerData.markChanged(player)
	return true
end

local function claimDaily(player: Player)
	if not Util.allow(player, "ClaimDaily", 0.5, 2) then
		return
	end
	local p = PlayerData.get(player)
	if not p then
		return
	end
	local d = os.time() // 86400
	if p.dailyLastDay == d then
		notify(player, "Prêmio de hoje já coletado. Volte amanhã!", Config.Colors.Cream)
		return
	end
	p.dailyStreak = if p.dailyLastDay == d - 1 then p.dailyStreak + 1 else 1
	p.dailyLastDay = d
	local amount = Levels.dailyReward(p.dailyStreak)
	Economy.reward(player, amount, 20, `Diário · dia {p.dailyStreak}`)
end

local function buyItem(player: Player, itemId: unknown)
	if not Util.allow(player, "BuyItem", 2, 4) then
		return
	end
	if typeof(itemId) ~= "string" or #itemId > 32 then
		return
	end
	local kind, item = Catalog.getItem(itemId)
	if not kind or not item then
		return
	end
	local p = PlayerData.get(player)
	if not p then
		return
	end
	if p.owned[itemId] then
		return
	end
	if item.vipOnly then
		if not PlayerData.isVip(player) then
			notify(player, "Exclusivo do Passe do Observatório.", Config.Colors.Danger)
		end
		return
	end
	local price = item.price :: number
	if p.faiscas < price then
		notify(player, `Faltam {price - p.faiscas} Faíscas.`, Config.Colors.Danger)
		return
	end
	p.faiscas -= price
	p.owned[itemId] = true
	if kind == "trail" then
		p.equippedTrail = itemId
	else
		p.equippedAura = itemId
	end
	Net.event("Fx"):FireClient(player, "purchased", { item = itemId })
	PlayerData.markChanged(player)
	Economy.ItemEquipped:Fire(player)
end

local function equipItem(player: Player, itemId: unknown)
	if not Util.allow(player, "EquipItem", 4, 6) then
		return
	end
	if typeof(itemId) ~= "string" or #itemId > 32 then
		return
	end
	local kind, item = Catalog.getItem(itemId)
	if not kind or not item then
		return
	end
	local p = PlayerData.get(player)
	if not p then
		return
	end
	local allowed = p.owned[itemId] or (item.vipOnly and PlayerData.isVip(player))
	if not allowed then
		return
	end
	if kind == "trail" then
		p.equippedTrail = itemId
	else
		p.equippedAura = itemId
	end
	PlayerData.markChanged(player)
	Economy.ItemEquipped:Fire(player)
end

function Economy.init()
	Net.event("ClaimDaily").OnServerEvent:Connect(claimDaily)
	Net.event("BuyItem").OnServerEvent:Connect(buyItem)
	Net.event("EquipItem").OnServerEvent:Connect(equipItem)
	Net.event("TutorialDone").OnServerEvent:Connect(function(player)
		if not Util.allow(player, "TutorialDone", 0.2, 1) then
			return
		end
		local p = PlayerData.get(player)
		if p and not p.tutorialDone then
			p.tutorialDone = true
			Economy.reward(player, 50, 30, "Bem-vindo ao observatório")
		end
	end)
end

function Economy.start()
	-- prêmio por tempo jogado: quem fica ganha, mesmo sem vencer
	task.spawn(function()
		while true do
			task.wait(300)
			for _, player in Players:GetPlayers() do
				if PlayerData.get(player) then
					Economy.reward(player, 15, 10, "5 minutos no observatório")
				end
			end
		end
	end)
end

return Economy

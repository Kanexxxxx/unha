--!strict
-- Moedas, Força, Pique, missões, diário, loja de luvas e tênis e renascer.
-- Toda conta acontece aqui, com preços da tabela do servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Enfeites = require(ReplicatedStorage.Shared.Enfeites)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Levels = require(ReplicatedStorage.Shared.Levels)
local Missions = require(ReplicatedStorage.Shared.Missions)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Parent.Lib.Util)

local C = Config.Colors

local Economy = {}

Economy.Rebirthed = Util.signal() :: Util.Signal<Player, number>
Economy.Equipped = Util.signal() :: Util.Signal<Player>
Economy.NestUp = Util.signal() :: Util.Signal<Player, number>

local function notify(player: Player, text: string, color: Color3?)
	Net.event("Notify"):FireClient(player, text, color or C.Egg)
end
Economy.notify = notify

local function fx(player: Player, kind: string, data: { [string]: any })
	Net.event("Fx"):FireClient(player, kind, data)
end

-- Moedas com multiplicador (renascer, VIP). `source` vira o texto do número que pula.
function Economy.addCoins(player: Player, amount: number, source: string?, at: Vector3?): number
	local p = PlayerData.get(player)
	if not p or amount <= 0 then
		return 0
	end
	local gained = math.floor(amount * Formula.coinMult(p.rebirths, PlayerData.passes(player)))
	p.coins += gained
	if source then
		fx(player, "coins", { amount = gained, source = source, at = at })
	end
	PlayerData.markChanged(player)
	return gained
end

-- Quanto o ninho de cada pessoa rende por segundo (sem multiplicador). Quem conta é o Nests.
local rendas: { [Player]: number } = {}
local ultimoSoco: { [Player]: number } = {}
function Economy.setRenda(player: Player, porSegundo: number?)
	rendas[player] = porSegundo
end
function Economy.renda(player: Player): number
	return rendas[player] or 0
end
-- O tanto a mais que um feito paga para esta pessoa (ver Config.Feitos)
function Economy.feito(player: Player, qual: string): number
	if qual == "soco" then
		local t = os.clock()
		if t - (ultimoSoco[player] or -1e9) < Config.FeitoSocoEspera then
			return 0
		end
		ultimoSoco[player] = t
	end
	return math.floor(Economy.renda(player) * (Config.Feitos[qual] or 0))
end
Players.PlayerRemoving:Connect(function(player)
	rendas[player] = nil
	ultimoSoco[player] = nil
end)

-- Força com multiplicador. Sem `quiet`, o número pula do corpo do jogador.
function Economy.addForce(player: Player, amount: number, quiet: boolean?): number
	local p = PlayerData.get(player)
	if not p or amount <= 0 then
		return 0
	end
	local gained = amount * Formula.forceMult(p.rebirths, PlayerData.passes(player))
	local banho = player:GetAttribute("Banho") -- banho de cheiro da Zefa: treino em dobro
	if not quiet and typeof(banho) == "number" and banho > os.clock() then
		gained *= 2
	end
	gained = math.floor(gained * 10 + 0.5) / 10
	p.force += gained
	if not quiet then
		fx(player, "force", { amount = gained })
	end
	PlayerData.markChanged(player)
	return gained
end

-- Fichas da quermesse. Só entram por aqui, e só por coisa feita no jogo (nunca por Robux).
function Economy.addFicha(player: Player, amount: number, why: string?)
	local p = PlayerData.get(player)
	if not p or amount <= 0 then
		return
	end
	p.fichas = math.min(999, p.fichas + amount)
	if why then
		fx(player, "ficha", { amount = amount, why = why })
	end
	PlayerData.markChanged(player)
end

function Economy.addPique(player: Player, amount: number)
	local p = PlayerData.get(player)
	if not p or amount <= 0 then
		return
	end
	local shoe = Catalog.shoe(p.shoe)
	local gained = amount * Formula.piqueMult(p.rebirths, PlayerData.passes(player), if shoe then shoe.pique else 1)
	p.pique += gained
	Economy.progress(player, "pique", gained)
	PlayerData.markChanged(player)
end

------------------------------------------------------------------ missões
local function newMission(p: any, avoid: { [string]: boolean }, renda: number?): any
	local pool: { Missions.Template } = {}
	for _, t in Missions.Pool do
		if not avoid[t.id] then
			table.insert(pool, t)
		end
	end
	local t = pool[math.random(1, #pool)]
	local k = Missions.scale(p.rebirths)
	local goal = math.max(1, math.floor(t.goal * (if t.goal <= 3 then 1 else k)))
	if t.stat == "collect" then -- cofrinho: sempre uns três minutos de ninho, senão com ninho cheio ela se cumpria sozinha
		local tres = (renda or 0) * 180
		local passo = 10 ^ math.max(2, math.floor(math.log10(math.max(tres, 1))) - 1)
		goal = math.max(goal, math.floor(tres / passo) * passo)
	end
	return {
		id = t.id,
		progress = 0,
		goal = goal,
		reward = math.floor(t.reward * k),
		force = math.floor(t.force * k),
	}
end

local function fillMissions(p: any)
	local have: { [string]: boolean } = {}
	for _, m in p.missions do
		have[m.id] = true
	end
	while #p.missions < 3 do
		local m = newMission(p, have)
		have[m.id] = true
		table.insert(p.missions, m)
	end
end

-- Avança as missões que contam `stat`. Cumpriu: paga e troca por outra.
function Economy.progress(player: Player, stat: string, amount: number?)
	local p = PlayerData.get(player)
	if not p then
		return
	end
	local add = amount or 1
	local changed = false
	for i, m in p.missions do
		local t = Missions.get(m.id)
		if t and t.stat == stat and m.progress < m.goal then
			m.progress = math.min(m.goal, m.progress + add)
			changed = true
			if m.progress >= m.goal then
				local desc = Missions.describe(t, m.goal)
				local have: { [string]: boolean } = {}
				for _, other in p.missions do
					have[other.id] = true
				end
				p.missions[i] = newMission(p, have, Economy.renda(player))
				local pago = Economy.addCoins(player, m.reward + Economy.feito(player, "missao"))
				Economy.addForce(player, m.force, true)
				Economy.addFicha(player, 1, "missão cumprida")
				fx(player, "mission", { text = desc, coins = pago, force = m.force })
			end
		end
	end
	if changed then
		PlayerData.markChanged(player)
	end
end

------------------------------------------------------------------ diário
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
		notify(player, "O presente de hoje já foi aberto. Volte amanhã!", C.Cream)
		return
	end
	p.dailyStreak = if p.dailyLastDay == d - 1 then p.dailyStreak + 1 else 1
	p.dailyLastDay = d
	local amount = Levels.dailyReward(p.dailyStreak) * (1 + p.rebirths)
	Economy.addCoins(player, amount, `Presente do dia {p.dailyStreak}`)
	Economy.addForce(player, 20 * p.dailyStreak, true)
	Economy.addFicha(player, 2, "presente do dia")
end

------------------------------------------------------------------ loja
local function buyItem(player: Player, kind: unknown, id: unknown)
	if not Util.allow(player, "BuyItem", 2, 4) then
		return
	end
	if typeof(kind) ~= "string" or typeof(id) ~= "string" or #id > 32 then
		return
	end
	local p = PlayerData.get(player)
	if not p then
		return
	end
	local price: number, name: string
	local quantos = 1
	if kind == "glove" then
		local g = Catalog.glove(id)
		if not g then
			return
		end
		price, name = g.price, g.name
	elseif kind == "shoe" then
		local s = Catalog.shoe(id)
		if not s then
			return
		end
		price, name = s.price, s.name
	elseif kind == "acess" then
		local a = Enfeites.acessorio(id)
		if not a or a.feito then
			return
		end
		price, name = a.moeda, a.name
	elseif kind == "aura" then
		local a = Enfeites.aura(id)
		if not a then
			return
		end
		price, name = a.moeda, a.name
	elseif kind == "ninho" then
		price, name = Formula.nestCost(p.nestLevel), Config.NestNames[p.nestLevel + 1] or ""
		if price == 0 then
			return
		end
	elseif kind == "sacola" then
		price, name = Formula.sackCost(p.sack), Catalog.sacola(p.sack + 1).name
		if price == 0 then
			return
		end
	elseif kind == "pombo" then
		-- de um em um, de cinco em cinco ou de dez em dez; nada além disso é pedido válido
		local lote = Config.Courier.Lotes[if id == "" then "1" else id]
		if not lote then
			return
		end
		quantos = lote
		if p.correio + quantos > Config.Courier.Max then
			notify(player, `O pombal só aguenta {Config.Courier.Max} pombos.`, C.Tomato)
			return
		end
		price, name = Config.Courier.Price * (1 + p.rebirths) * quantos, if quantos == 1 then "Pombo-correio" else `{quantos} pombos-correio`
	else
		return
	end
	-- acessório e aura moram no mesmo cofre das luvas, com prefixo para os nomes não baterem
	local key = if kind == "acess" then "ac_" .. id elseif kind == "aura" then "au_" .. id else id
	if (kind ~= "ninho" and kind ~= "sacola" and kind ~= "pombo") and p.owned[key] then
		return
	end
	if p.coins < price then
		notify(player, `Faltam {Formula.short(price - p.coins)} moedas.`, C.Tomato)
		return
	end
	p.coins -= price
	if kind == "ninho" then
		p.nestLevel += 1
	elseif kind == "sacola" then
		p.sack += 1
	elseif kind == "pombo" then
		p.correio += quantos
	else
		p.owned[key] = true
		if kind == "glove" then
			p.glove = id
		elseif kind == "shoe" then
			p.shoe = id
		end
	end
	fx(player, "bought", { kind = kind, id = id, name = name, nivel = if kind == "ninho" then p.nestLevel else nil })
	PlayerData.markChanged(player)
	if kind == "ninho" then
		Economy.NestUp:Fire(player, p.nestLevel)
	elseif kind == "glove" or kind == "shoe" then
		Economy.Equipped:Fire(player)
	end
end
Economy._buy = buyItem

local function equipItem(player: Player, kind: unknown, id: unknown)
	if not Util.allow(player, "EquipItem", 3, 6) then
		return
	end
	if typeof(kind) ~= "string" or typeof(id) ~= "string" or #id > 32 then
		return
	end
	local p = PlayerData.get(player)
	if not p or not p.owned[id] then
		return
	end
	if kind == "glove" and Catalog.glove(id) then
		p.glove = id
	elseif kind == "shoe" and Catalog.shoe(id) then
		p.shoe = id
	else
		return
	end
	PlayerData.markChanged(player)
	Economy.Equipped:Fire(player)
end

------------------------------------------------------------------ renascer
local function rebirth(player: Player)
	if not Util.allow(player, "Rebirth", 0.5, 1) then
		return
	end
	local p = PlayerData.get(player)
	if not p then
		return
	end
	if p.rebirths >= Config.Rebirth.MaxRebirths then
		return
	end
	local cost = Formula.rebirthCost(p.rebirths)
	if p.coins < cost then
		notify(player, `Para renascer: {Formula.short(cost)} moedas.`, C.Tomato)
		return
	end
	-- zera moedas, Força e Pique; os Trecos do ninho ficam
	p.coins = 0
	p.force = 1
	p.pique = 0
	p.rebirths += 1
	PlayerData.bump(player, "rebirths")
	Net.event("Fx"):FireAllClients("rebirth", { userId = player.UserId, n = p.rebirths })
	PlayerData.markChanged(player)
	Economy.Rebirthed:Fire(player, p.rebirths)
end

function Economy.init()
	Net.event("ClaimDaily").OnServerEvent:Connect(claimDaily)
	Net.event("BuyItem").OnServerEvent:Connect(buyItem)
	Net.event("EquipItem").OnServerEvent:Connect(equipItem)
	Net.event("Rebirth").OnServerEvent:Connect(rebirth)
	Net.event("TutorialDone").OnServerEvent:Connect(function(player)
		if not Util.allow(player, "TutorialDone", 0.2, 1) then
			return
		end
		local p = PlayerData.get(player)
		if p and not p.tutorialDone then
			p.tutorialDone = true
			Economy.addCoins(player, 100, "Bem-vindo ao quintal")
		end
	end)
	PlayerData.Loaded:Connect(function(_player, p)
		fillMissions(p)
	end)
end

function Economy.start()
	-- Força +1 por segundo para todo mundo (o coração do "+1")
	task.spawn(function()
		while true do
			task.wait(Config.Growth.TickSeconds)
			for _, player in Players:GetPlayers() do
				if PlayerData.get(player) then
					Economy.addForce(player, Config.Growth.ForcePerSecond)
				end
			end
		end
	end)
end

return Economy

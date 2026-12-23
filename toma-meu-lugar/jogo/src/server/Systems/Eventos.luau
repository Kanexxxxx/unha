--!strict
-- O que o céu manda para o chão:
--   * noite, luar e chuva fazem brotar ovos que não existem em outra hora;
--   * o raio cai num lugar avisado (o cliente desenha o círculo) e pode deixar um Ovo Raio ali.
--     Quem fica parado embaixo toma um susto e cai: é a graça de esperar perto, não em cima;
--   * o arco-íris encosta no chão em dois lugares. Na ponta A tem um ovo; quem chega em qualquer ponta
--     ganha moedas, e quem corre de uma até a outra ganha o prêmio da travessia.
-- O relógio e o sorteio dos raios estão em shared/Ceu: servidor e cliente fazem a mesma conta.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local Viagem = require(script.Parent.Viagem)

local Eventos = {}

local MAX = { noite = 4, luar = 1, chuva = 5 } :: { [string]: number }
local NEAR = 450 -- metade dos ovos nasce até esta distância de alguém
local STRIKE_EGG = 0.28 -- chance de ovo por raio que cai no chão (o primeiro da tempestade é certo)
local ZAP_RADIUS = 9
local END_RADIUS = 16
local END_COINS = 60
local CROSS_COINS = 260

local rng = Random.new()
local all: { Vector3 } = {}
local high: { Vector3 } = {}
local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include
ground.FilterDescendantsInstances = { Workspace.Terrain }

local function rootOf(player: Player): BasePart?
	local char = player.Character
	local r = char and char:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end

-- um canto livre para o ovo; metade das vezes, perto de quem está jogando
local function corner(list: { Vector3 }): Vector3?
	if #list == 0 then
		return nil
	end
	local crowd = Players:GetPlayers()
	local who = if #crowd > 0 and rng:NextNumber() < 0.5 then rootOf(crowd[rng:NextInteger(1, #crowd)]) else nil
	for _ = 1, 24 do
		local at = list[rng:NextInteger(1, #list)]
		if (not who or (at - who.Position).Magnitude < NEAR) and not Nests.wildNear(at, 6) then
			return at
		end
	end
	return nil
end

function Eventos.sprout(event: string, at: Vector3?): boolean
	local pool: { { id: string, w: number } } = {}
	for _, o in Ovos.doEvento(event) do
		table.insert(pool, { id = o.id, w = o.weight })
	end
	local spot = at or corner(if event == "luar" then high else all)
	if #pool == 0 or not spot then
		return false
	end
	local egg = Ovos.pickFrom(pool, rng:NextNumber())
	Nests.spawnWild(event, egg, spot)
	Net.event("Fx"):FireAllClients("sprout", { at = spot, id = egg, evento = event })
	return true
end

------------------------------------------------------------------ raio
local lastStrike = -1
local stormWithEgg = -1
function Eventos.strike(r: Ceu.Raio): boolean
	if r.pico then
		return false -- esse foi no para-raios da Serra
	end
	local x, z = r.at.X, r.at.Z
	if not Continente.region(x, z) or Continente.water(x, z, Continente.height(x, z)) then
		return false
	end
	local hit = Workspace:Raycast(Vector3.new(x, 420, z), Vector3.new(0, -520, 0), ground)
	if not hit or hit.Material == Enum.Material.Water then
		return false
	end
	for _, player in Players:GetPlayers() do
		local root, char = rootOf(player), player.Character
		if root and char and (root.Position - hit.Position).Magnitude < ZAP_RADIUS and not char:GetAttribute("Ragdolled") then
			local away = (root.Position - hit.Position) * Vector3.new(1, 0, 1)
			local dir = if away.Magnitude > 0.5 then away.Unit else Vector3.xAxis
			Viagem.knock(player, char, dir * 46 + Vector3.new(0, 54, 0))
			Net.event("Fx"):FireAllClients("danger", { at = root.Position, kind = "raio", userId = player.UserId })
		end
	end
	local storm = r.t // Ceu.SLOT
	if stormWithEgg ~= storm or rng:NextNumber() < STRIKE_EGG then
		stormWithEgg = storm
		return Eventos.sprout("tempestade", hit.Position)
	end
	return false
end

local function strikeTick(t: number)
	local n = Ceu.strikeIndex(t)
	for k = math.max(lastStrike + 1, n - 1), n do
		local r = Ceu.strike(k, Workspace:GetAttribute("Pico") :: Vector3? or Vector3.new(0, 200, 0))
		if r and r.t > t then
			return -- ainda não caiu; olha de novo na próxima
		end
		lastStrike = k
		if r and t - r.t < 3 then
			Eventos.strike(r)
		end
	end
end

------------------------------------------------------------------ arco-íris
type Bow = { slot: number, a: Vector3, b: Vector3, seen: { [Player]: { a: boolean, b: boolean } } }
local bow: Bow? = nil
function Eventos.placeBow(slot: number)
	-- duas pontas em terra firme, longe o bastante para o arco ficar grande e perto o bastante para correr
	local a, b = nil :: Vector3?, nil :: Vector3?
	for _ = 1, 60 do
		local p = corner(all) or all[1]
		if not p then
			return -- o mundo ainda não abriu
		end
		local q = all[rng:NextInteger(1, #all)]
		local d = ((p - q) * Vector3.new(1, 0, 1)).Magnitude
		if d > 240 and d < 520 and math.abs(p.Y - q.Y) < 45 then
			a, b = p, q
			break
		end
	end
	if not a or not b then
		return
	end
	bow = { slot = slot, a = a, b = b, seen = {} }
	Workspace:SetAttribute("ArcoA", a)
	Workspace:SetAttribute("ArcoB", b)
	Eventos.sprout("arcoiris", a)
end

local function bowTick(t: number)
	local level, slot = Ceu.bow(t)
	if level <= 0 then
		if bow then
			bow = nil
			Workspace:SetAttribute("ArcoA", nil)
			Workspace:SetAttribute("ArcoB", nil)
		end
		return
	end
	if not bow or bow.slot ~= slot then
		Eventos.placeBow(slot)
	end
	local w = bow
	if not w then
		return
	end
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		if not root then
			continue
		end
		local seen = w.seen[player] or { a = false, b = false }
		local side = if not seen.a and (root.Position - w.a).Magnitude < END_RADIUS
			then "a"
			elseif not seen.b and (root.Position - w.b).Magnitude < END_RADIUS then "b"
			else nil
		if side then
			if side == "a" then
				seen.a = true
			else
				seen.b = true
			end
			w.seen[player] = seen
			local both = seen.a and seen.b
			local at = if side == "a" then w.a else w.b
			local won = Economy.addCoins(player, if both then CROSS_COINS else END_COINS, if both then "Travessia do arco-íris" else "Ponta do arco-íris", at)
			Net.event("Fx"):FireAllClients("arcoiris", { at = at, userId = player.UserId, coins = won, both = both })
			Economy.notify(
				player,
				if both then "Você atravessou o arco-íris de ponta a ponta!" else "Achou a ponta! Corra até a outra e ganhe mais.",
				Config.Colors.Egg
			)
		end
	end
end

------------------------------------------------------------------ ligar
local function eggTick(t: number)
	local on = Ceu.eventsNow(t)
	for event, max in MAX do
		if on[event] and Nests.wildCount(event) < max and rng:NextNumber() < (if event == "luar" then 0.02 else 0.12) then
			Eventos.sprout(event)
		end
	end
end

function Eventos.start()
	for _, g in Continente.List do
		for _, at in Viagem.spots(g.id) do
			table.insert(all, at)
		end
	end
	if #all == 0 then
		return
	end
	local byHeight = table.clone(all)
	table.sort(byHeight, function(a: Vector3, b: Vector3)
		return a.Y > b.Y
	end)
	table.move(byHeight, 1, math.max(4, #byHeight // 7), 1, high)
	lastStrike = Ceu.strikeIndex(Ceu.now()) - 1
	Players.PlayerRemoving:Connect(function(player)
		if bow then
			bow.seen[player] = nil
		end
	end)
	local slow = 0
	while true do
		local dt = task.wait(0.25)
		local t = Ceu.now()
		strikeTick(t)
		bowTick(t)
		slow += dt
		if slow > 2 then
			slow = 0
			eggTick(t)
		end
	end
end

Eventos._tick = function(t: number)
	strikeTick(t)
	bowTick(t)
	eggTick(t)
end

return Eventos

--!strict
-- Portas da Dona Chica: uma em cada região e uma no quintal.
--   * chegar a pé perto de uma porta acorda ela para sempre (fica salva no perfil);
--   * de qualquer porta acordada dá para ir a qualquer outra acordada; a do quintal nasce acordada;
--   * quem leva coisa roubada do ninho dos outros não passa: a perseguição tem que valer.
-- O cliente só pede. Distância, destino e carga são conferidos aqui.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Net = require(ReplicatedStorage.Shared.Net)
local Util = require(script.Parent.Parent.Lib.Util)
local Plantio = require(script.Parent.Parent.World.Plantio)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)

local C = Config.Colors

local Portas = {}

local WAKE = 24 -- chegar a esta distância acorda a porta
local USE = 20 -- e a esta dá para usar
local EVERY = 2.5 -- segundos entre viagens
local CLOSE = 0.5 -- a casca fecha na tela antes de o corpo mudar de lugar

local ready: { [Player]: number } = {}

local function nameOf(id: string): string
	for _, r in Continente.List do
		if r.id == id then
			return r.name
		end
	end
	return "QUINTAL"
end

local function find(id: string): Plantio.Porta?
	for _, p in Plantio.portas do
		if p.id == id then
			return p
		end
	end
	return nil
end

function Portas.awake(player: Player, id: string): boolean
	if id == "quintal" then
		return true
	end
	local p = PlayerData.get(player)
	return p ~= nil and p.doors[id] == true
end

local function flat(a: Vector3, b: Vector3): number
	return if math.abs(a.Y - b.Y) > 30 then math.huge else Vector2.new(a.X - b.X, a.Z - b.Z).Magnitude
end

function Portas.nearest(at: Vector3, reach: number): Plantio.Porta?
	local best: Plantio.Porta? = nil
	local bd = reach
	for _, p in Plantio.portas do
		local d = flat(p.frame.Position, at)
		if d < bd then
			best, bd = p, d
		end
	end
	return best
end

function Portas.wake(player: Player, id: string): boolean
	local p = PlayerData.get(player)
	local door = find(id)
	if not p or not door or Portas.awake(player, id) then
		return false
	end
	p.doors[id] = true
	PlayerData.markChanged(player)
	local n = 0
	for _ in p.doors do
		n += 1
	end
	Net.event("Fx"):FireClient(player, "door", { id = id, name = nameOf(id), n = n, total = #Continente.List, at = door.frame.Position, userId = player.UserId })
	return true
end

-- lugar de saída: um passo à frente da porta, de costas para ela
function Portas.exit(door: Plantio.Porta): CFrame
	local f = door.frame * CFrame.new(0, 0, -8)
	local g = Plantio.ground(f.X, f.Z)
	return CFrame.new(f.X, math.max(g.Y, f.Y) + 3.6, f.Z) * f.Rotation
end

-- confere tudo; devolve a porta de destino ou o motivo da recusa
function Portas.check(player: Player, id: unknown): (Plantio.Porta?, string?, Plantio.Porta?)
	if typeof(id) ~= "string" then
		return nil, nil, nil
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 or char:GetAttribute("Ragdolled") then
		return nil, nil, nil
	end
	local here = Portas.nearest(root.Position, USE)
	if not here then
		return nil, "Chegue perto de uma porta colorida para viajar.", nil
	end
	local to = find(id)
	if not to or to == here then
		return nil, "Você já está nessa porta.", nil
	end
	if not Portas.awake(player, id) then
		return nil, `Vá a pé até {nameOf(id)} uma vez para acordar a porta de lá.`, nil
	end
	local item = Nests.carriedBy(char)
	if item and item.home and item.home ~= player then
		return nil, "A porta não deixa passar coisa dos outros. Corra!", nil
	end
	return to, nil, here
end

local function travel(player: Player, id: unknown)
	if not Util.allow(player, "Travel", 1, 2) then
		return
	end
	local to, why, here = Portas.check(player, id)
	local t = os.clock()
	if not to or not here or t < (ready[player] or 0) then
		Net.event("Warp"):FireClient(player, false, "")
		if why then
			Economy.notify(player, why, C.Cream)
		end
		return
	end
	ready[player] = t + EVERY
	Net.event("Fx"):FireAllClients("warp", { userId = player.UserId, from = here.frame.Position, to = to.frame.Position, a = here.id, b = to.id })
	task.wait(CLOSE)
	-- meio segundo depois tudo pode ter mudado: confere de novo
	local again = Portas.check(player, id)
	local char = player.Character
	if again ~= to or not char then
		Net.event("Warp"):FireClient(player, false, "")
		return
	end
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			d.AssemblyLinearVelocity = Vector3.zero
		end
	end
	char:PivotTo(Portas.exit(to))
	char:SetAttribute("GraceUntil", os.clock() + 2) -- ninguém apanha de perigo assim que chega
	Net.event("Warp"):FireClient(player, true, to.id)
end

local function wakeTick()
	for _, player in Players:GetPlayers() do
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local d = Portas.nearest(root.Position, WAKE)
			if d and not Portas.awake(player, d.id) then
				Portas.wake(player, d.id)
			end
		end
	end
end
Portas._tick = wakeTick

function Portas.init()
	Net.event("Travel").OnServerEvent:Connect(travel)
	Players.PlayerRemoving:Connect(function(player)
		ready[player] = nil
	end)
end

function Portas.start()
	while true do
		task.wait(0.5)
		wakeTick()
	end
end

return Portas

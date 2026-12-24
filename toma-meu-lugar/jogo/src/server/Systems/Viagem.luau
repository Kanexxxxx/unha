--!strict
-- Viagem entre o quintal e as ilhas:
--   * pisar no alvo da luva de mola = soco gigante que te arremessa (o cliente voa, o servidor marca);
--   * ilha paga: libera uma vez com moedas, fica salva no perfil;
--   * ovos brotam nos cantos de cada ilha;
--   * perigos (melancia, piranha, gelo, redemoinho, feijão) derrubam quem encostar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Perigos = require(ReplicatedStorage.Shared.Perigos)
local Relevo = require(ReplicatedStorage.Shared.Relevo)
local Ragdoll = require(script.Parent.Parent.Lib.Ragdoll)
local Arquipelago = require(script.Parent.Parent.World.Arquipelago)
local Plantio = require(script.Parent.Parent.World.Plantio)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Parent.Lib.Util)

local E = Config.Eggs
local C = Config.Colors
local rng = Random.new()

local Viagem = {}

local STEP_ON = 5.2 -- raio do alvo
local flights: { [Player]: { until_: number, to: Vector3 } } = {}
local ready: { [Player]: number } = {}
local warned: { [Player]: number } = {}

local function rootOf(player: Player): (BasePart?, Humanoid?)
	local char = player.Character
	local r = char and char:FindFirstChild("HumanoidRootPart")
	local h = char and char:FindFirstChildOfClass("Humanoid")
	return if r and r:IsA("BasePart") then r else nil, h
end

function Viagem.unlocked(player: Player, i: Ilhas.Ilha): boolean
	if i.price == 0 then
		return true
	end
	local p = PlayerData.get(player)
	return p ~= nil and p.islands[i.id] == true
end

function Viagem.unlock(player: Player, i: Ilhas.Ilha): boolean
	local p = PlayerData.get(player)
	if not p or Viagem.unlocked(player, i) then
		return false
	end
	if p.coins < i.price then
		Economy.notify(player, `Faltam {i.price - math.floor(p.coins)} moedas para {i.name}.`, C.Cream)
		return false
	end
	p.coins -= i.price
	p.islands[i.id] = true
	PlayerData.markChanged(player)
	Net.event("Fx"):FireAllClients("island", { userId = player.UserId, ilha = i.id, name = i.name })
	return true
end

function Viagem.launch(player: Player, i: Ilhas.Ilha, back: boolean): boolean
	local root, hum = rootOf(player)
	local char = player.Character
	if not root or not hum or hum.Health <= 0 or not char or char:GetAttribute("Ragdolled") then
		return false
	end
	local to = if back then Ilhas.landBack(i) else Ilhas.landOut(i)
	local from = root.Position
	local T = Ilhas.flightTime(from, to)
	flights[player] = { until_ = os.clock() + T + 1, to = to }
	ready[player] = os.clock() + T + 2.5
	Net.event("Fly"):FireClient(player, i.id, back, from, to, T)
	Net.event("Fx"):FireAllClients("fly", { userId = player.UserId, ilha = i.id, back = back, seconds = T })
	return true
end

------------------------------------------------------------------ quem pisou no alvo
local function padTick()
	local t = os.clock()
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		if root and t >= (ready[player] or 0) then
			for _, pad in Arquipelago.pads do
				local d = root.Position - pad.plate.Position
				if math.abs(d.Y) < 7 and Vector2.new(d.X, d.Z).Magnitude < STEP_ON then
					if pad.back or Viagem.unlocked(player, pad.ilha) then
						Viagem.launch(player, pad.ilha, pad.back)
					elseif t > (warned[player] or 0) then
						warned[player] = t + 5
						local p = PlayerData.get(player)
						if p and p.coins >= pad.ilha.price then
							-- gastar é decisão da pessoa: o botão LIBERAR confirma
							Economy.notify(player, `Você já pode pagar esta luva: toque em CONHECER.`, C.Egg)
						else
							Economy.notify(player, `Esta luva custa {Formula.pontos(pad.ilha.price)} moedas. A pé, {pad.ilha.name} já é livre.`, C.Cream)
						end
					end
					break
				end
			end
		end
	end
end

------------------------------------------------------------------ perigos
local function knock(player: Player, char: Model, velocity: Vector3)
	local dur = 1.5
	if not Nests.firme(char) then
		Nests.dropCarried(char)
	end
	Ragdoll.apply(char, dur, velocity, false)
	char:SetAttribute("GraceUntil", os.clock() + dur + 1.4)
	Net.event("Ragdoll"):FireClient(player, velocity, dur)
end

Viagem.knock = knock

local function dangerTick()
	local st = Workspace:GetServerTimeNow()
	local cache: { [string]: { Perigos.Perigo } } = {}
	for _, player in Players:GetPlayers() do
		local root = rootOf(player)
		local char = player.Character
		if not root or not char or flights[player] and flights[player].until_ - 0.8 > os.clock() then
			continue
		end
		local where = Continente.at(root.Position)
		local ilha = Ilhas.get(where)
		if not ilha or char:GetAttribute("Ragdolled") then
			continue
		end
		local grace = char:GetAttribute("GraceUntil")
		if typeof(grace) == "number" and os.clock() < grace then
			continue
		end
		local frame = Ilhas.frame(ilha)
		local lp = frame:PointToObjectSpace(root.Position)
		-- caldo fervendo do Panelão: caiu no fosso, pula
		if where == "panelao" then
			local r = Vector2.new(lp.X, lp.Z).Magnitude
			if r > Relevo.MOAT[1] and r < Relevo.MOAT[2] and lp.Y < 0.9 then
				local out = Vector3.new(lp.X, 0, lp.Z).Unit
				knock(player, char, frame:VectorToWorldSpace(out * 62 + Vector3.new(0, 78, 0)))
				Net.event("Fx"):FireAllClients("danger", { at = root.Position, kind = "caldo", userId = player.UserId })
				continue
			end
		end
		local list = cache[where]
		if not list then
			list = Perigos.at(where, st)
			cache[where] = list
		end
		for _, d in list do
			if d.live and (d.pos - lp).Magnitude < d.radius + 1.6 then
				local dir = frame:VectorToWorldSpace(d.push)
				knock(player, char, dir * 58 + Vector3.new(0, 26, 0))
				Net.event("Fx"):FireAllClients("danger", { at = root.Position, kind = d.kind, userId = player.UserId })
				break
			end
		end
	end
end

------------------------------------------------------------------ ovos que brotam
local spotsOf: { [string]: { Vector3 } } = {}
-- cantos de ovo da região: os do coração dela mais os espalhados pelo mato
function Viagem.spots(id: string): { Vector3 }
	local list = spotsOf[id]
	if not list then
		list = {}
		local heart = Arquipelago.list[id]
		if heart then
			table.move(heart.spots, 1, #heart.spots, 1, list)
		end
		local wild = Plantio.spots[id]
		if wild then
			table.move(wild, 1, #wild, #list + 1, list)
		end
		if #list > 0 then
			spotsOf[id] = list
		end
	end
	return list
end

function Viagem.sprout(id: string): boolean
	local spots = Viagem.spots(id)
	if #spots == 0 then
		return false
	end
	for _ = 1, 6 do
		local at = spots[rng:NextInteger(1, #spots)]
		if not Nests.wildNear(at, 5) then
			local pool = Ovos.brota(id)
			if #pool == 0 then
				return false
			end
			local egg = Ovos.pickFrom(pool, rng:NextNumber())
			Nests.spawnWild(id, egg, at)
			Net.event("Fx"):FireAllClients("sprout", { at = at, id = egg })
			return true
		end
	end
	return false
end

------------------------------------------------------------------ ligar
function Viagem.init()
	for _, pad in Arquipelago.pads do
		if not pad.back and pad.ilha.price > 0 then
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "Liberar"
			prompt.ActionText = "CONHECER"
			prompt.ObjectText = `Luva: {Formula.pontos(pad.ilha.price)} moedas`
			prompt.HoldDuration = 0
			prompt.MaxActivationDistance = 24 -- pega também quem para na frente da placa
			prompt:SetAttribute("Ilha", pad.ilha.id)
			prompt.RequiresLineOfSight = false
			prompt.Style = Enum.ProximityPromptStyle.Custom -- quem desenha é o Chamado
			prompt.Parent = pad.plate
		end
	end
	-- o cartaz mostra preço e saldo; quem paga é aqui, e só de perto
	Net.event("Luva").OnServerEvent:Connect(function(player: Player, id: unknown)
		if not Util.allow(player, "Luva", 1, 2) or typeof(id) ~= "string" or #id > 20 then
			return
		end
		local root = rootOf(player)
		for _, pad in Arquipelago.pads do
			if not pad.back and pad.ilha.id == id and root and (root.Position - pad.plate.Position).Magnitude < 32 then
				if Viagem.unlock(player, pad.ilha) then
					Viagem.launch(player, pad.ilha, false)
				end
				return
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		flights[player] = nil
		ready[player] = nil
		warned[player] = nil
	end)
end

function Viagem.start()
	for _, i in Continente.List do
		for _ = 1, E.WildPerIsland do
			Viagem.sprout(i.id)
		end
	end
	task.spawn(function()
		while true do
			task.wait(E.WildEvery / #Continente.List)
			local i = Continente.List[rng:NextInteger(1, #Continente.List)]
			if Nests.wildCount(i.id) < E.WildPerIsland then
				Viagem.sprout(i.id)
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.1)
			padTick()
			dangerTick()
		end
	end)
end

Viagem._tick = function()
	padTick()
	dangerTick()
end

return Viagem

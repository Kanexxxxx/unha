--!strict
-- Soco. O cliente só diz "soquei"; o servidor escolhe quem estava na frente, calcula o voo pela
-- diferença de Força e pela luva, deixa o corpo mole e faz a pessoa soltar o que carregava.
-- O 3º soco seguido (dentro de 1,1 s) é o Cruzado: voa mais.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local Achados = require(script.Parent.Achados)
local Chefe = require(script.Parent.Chefe)
local Marcos = require(script.Parent.Marcos)
local PlayerData = require(script.Parent.PlayerData)
local Ring = require(script.Parent.Ring)
local Thieves = require(script.Parent.Thieves)
local Viagem = require(script.Parent.Viagem)
local World = require(script.Parent.World)
local Ragdoll = require(script.Parent.Parent.Lib.Ragdoll)
local Util = require(script.Parent.Parent.Lib.Util)

local P = Config.Punch
local G = Config.Growth

local Combat = {}

type Attacker = { last: number, combo: number, lastHit: number }
local state: { [Player]: Attacker } = {}
local bagCooldown: { [BasePart]: number } = {}

local function rootOf(m: Model): BasePart?
	local r = m:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end

local function alive(m: Model): boolean
	local h = m:FindFirstChildOfClass("Humanoid")
	return h ~= nil and h.Health > 0
end

-- efeito que vale por alguns socos (atributo = até quando; atributo.."N" = quantos restam)
local function gasta(player: Player, attr: string): boolean
	local ate, n = player:GetAttribute(attr), player:GetAttribute(attr .. "N")
	if typeof(ate) ~= "number" or ate < os.clock() or typeof(n) ~= "number" or n < 1 then
		return false
	end
	player:SetAttribute(attr .. "N", n - 1)
	return true
end

type Target = { kind: string, model: Model?, part: BasePart, player: Player? }

function Combat._gente(): { Player }
	return Players:GetPlayers()
end

-- parede de verdade (parada e dura) entre um e outro. Grade baixa e degrau não contam: o raio passa na altura da cabeça
local function parede(de: BasePart, ate: BasePart, alvo: Model?): boolean
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.RespectCanCollide = true
	rp.FilterDescendantsInstances = { de.Parent :: Instance, alvo :: Instance, World.items, World.npcs }
	local alto = Vector3.new(0, 1.2, 0)
	local hit = Workspace:Raycast(de.Position + alto, ate.Position - de.Position, rp)
	return hit ~= nil and hit.Instance.Anchored and hit.Instance:FindFirstAncestorOfClass("Model") ~= nil
end

-- Quem está na frente: personagens, gambás e sacos de pancada
local function findTarget(attacker: Player, root: BasePart): Target?
	local look = root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = if flat.Magnitude > 0.01 then flat.Unit else Vector3.new(0, 0, -1)
	local best: Target? = nil
	local bestScore = -math.huge

	local function consider(t: Target)
		local off = t.part.Position - root.Position
		local d = off.Magnitude
		if d > P.Range + P.Folga or d < 0.01 then
			return
		end
		local dir = Vector3.new(off.X, 0, off.Z)
		local dot = if dir.Magnitude > 0.01 then dir.Unit:Dot(flat) else 1
		-- na frente vale mais; bem pertinho vale de qualquer lado (mira de celular é difícil)
		if dot < P.ConeDot and d > P.Range * 0.45 then
			return
		end
		local score = dot * 2 - d / P.Range
		if score > bestScore then
			if t.kind == "player" and parede(root, t.part, t.model) then
				return -- tem parede no meio: soco não atravessa casa
			end
			best, bestScore = t, score
		end
	end

	for _, pl in Combat._gente() do
		local c = pl.Character
		if pl ~= attacker and c and alive(c) and not Chefe.tregua(root.Position, c:GetPivot().Position) and not c:GetAttribute("Ragdolled") then
			local grace = c:GetAttribute("GraceUntil")
			local r = rootOf(c)
			local cena = pl:GetAttribute("CenaAte") -- vendo o próprio Treco nascer
			if typeof(cena) == "number" and os.clock() < cena and not Ring.isFighter(c) then
				continue
			end
			local casca = pl:GetAttribute("Abobora") -- escondido dentro da abóbora
			if r and not (typeof(grace) == "number" and os.clock() < grace) and (Ring.isFighter(c) or not (typeof(casca) == "number" and os.clock() < casca)) then
				consider({ kind = "player", model = c, part = r, player = pl })
			end
		end
	end
	for _, npc in World.npcs:GetChildren() do
		if npc:IsA("Model") and alive(npc) and not npc:GetAttribute("Ragdolled") then
			local r = rootOf(npc)
			if r then
				consider({ kind = if npc:GetAttribute("Espantalho") then "espantalho" else "gamba", model = npc, part = r })
			end
		end
	end
	for _, info in World.nests do
		consider({ kind = "bag", part = info.bag })
	end
	return best
end

local function punch(player: Player, _dir: unknown)
	if not Util.allow(player, "Punch", 6, 8) then
		return
	end
	local char = player.Character
	local root = char and rootOf(char)
	if not char or not root or not alive(char) or char:GetAttribute("Ragdolled") then
		return
	end
	local p = PlayerData.get(player)
	if not p then
		return
	end
	local st = state[player]
	if not st then
		st = { last = 0, combo = 0, lastHit = 0 }
		state[player] = st
	end
	local t = os.clock()
	if t - st.last < P.Cooldown * 0.85 then
		return
	end
	st.last = t
	player:SetAttribute("CenaAte", nil)
	-- quem carrega não soca (mãos ocupadas): solta antes
	if Nests.isCarrying(char) then
		return
	end

	-- socar de dentro da abóbora racha a abóbora
	local casca = player:GetAttribute("Abobora")
	if typeof(casca) == "number" and casca > t then
		player:SetAttribute("Abobora", 0)
		Net.event("Fx"):FireAllClients("usoFim", { kind = "semente", userId = player.UserId })
	end

	-- briga com o chefe: ele e as caixas dele vêm antes de qualquer outro alvo
	local forte = st.combo >= 2 and t - st.lastHit <= P.ComboWindow
	local noChefe = Chefe.soco(player, root, p.force, forte)
	if noChefe then
		st.combo = if forte then 0 elseif t - st.lastHit <= P.ComboWindow then st.combo + 1 else 1
		st.lastHit = t
		Economy.addForce(player, G.ForcePerPunchHit * (if forte then 2 else 1))
		Economy.progress(player, "hit")
		Net.event("Fx"):FireAllClients("punch", {
			userId = player.UserId,
			kind = "chefe",
			at = noChefe,
			power = 1,
			speed = 46,
			cruzado = forte,
			glove = p.glove,
			dir = root.CFrame.LookVector * Vector3.new(1, 0, 1),
		})
		return
	end

	local target = findTarget(player, root)
	if not target then
		-- costela do galinhossauro: é nota, não é briga
		local osso = Marcos.soco(player, root)
		if osso then
			Net.event("Fx"):FireAllClients("punch", { userId = player.UserId, kind = "osso", at = osso, power = 1, speed = 30, cruzado = false, glove = p.glove, dir = root.CFrame.LookVector * Vector3.new(1, 0, 1) })
			return
		end
		if Achados.soco(player, root.Position, root.CFrame.LookVector) then
			return
		end
		Net.event("Fx"):FireAllClients("swing", { userId = player.UserId })
		return
	end

	st.combo = if t - st.lastHit <= P.ComboWindow then st.combo + 1 else 1
	st.lastHit = t
	local cruzado = st.combo >= 3
	if cruzado then
		st.combo = 0
	end
	local glove = Catalog.glove(p.glove)
	local power = if glove then glove.power else 1

	if target.kind == "bag" then
		local bag = target.part
		if (bagCooldown[bag] or 0) > t then
			return
		end
		bagCooldown[bag] = t + 0.35
		Economy.addForce(player, if cruzado then 2 else 1)
		Economy.progress(player, "hit")
		Net.event("Fx"):FireAllClients("punch", {
			userId = player.UserId,
			kind = "bag",
			at = bag.Position,
			power = power,
			cruzado = cruzado,
			glove = p.glove,
			dir = (bag.Position - root.Position) * Vector3.new(1, 0, 1),
		})
		return
	end

	local model = target.model :: Model
	local tRoot = target.part
	local targetForce = 1
	if target.player then
		local tp = PlayerData.get(target.player)
		targetForce = if tp then tp.force else 1
	else
		targetForce = math.max(1, p.force * 0.35) -- gambá sempre voa bonito
	end
	local speed = Formula.launch(p.force, targetForce, power) * (if cruzado then 1.35 else 1)
	speed = math.min(speed, P.MaxLaunch * 1.35)
	-- açaí: os próximos socos saem roxos
	local naBacia = Ring.isFighter(char) -- na bacia ninguém usa achado
	local roxo = not naBacia and gasta(player, "SocoRoxo")
	if roxo then
		speed *= 1.5
	end
	local flat = (tRoot.Position - root.Position) * Vector3.new(1, 0, 1)
	flat = if flat.Magnitude > 0.05 then flat.Unit else root.CFrame.LookVector
	local velocity = flat * speed + Vector3.new(0, speed * P.LaunchUp + 18, 0)
	local duration = Formula.ragdollTime(speed)
	-- abacaxi: quem bate é que voa
	if target.player and not naBacia and gasta(target.player, "Espinho") then
		Viagem.knock(player, char, -flat * 48 + Vector3.new(0, 34, 0))
		Net.event("Fx"):FireAllClients("usoFim", { kind = "abacaxi", userId = target.player.UserId, espetou = true, at = tRoot.Position, resta = target.player:GetAttribute("EspinhoN") })
		return
	end

	if not Nests.firme(model) then
		Nests.dropCarried(model)
		Nests.spillSack(model)
	end
	if target.player then
		Ragdoll.apply(model, duration, velocity, false)
		model:SetAttribute("GraceUntil", os.clock() + duration + P.GetUpGrace)
		Net.event("Ragdoll"):FireClient(target.player, velocity, duration)
		PlayerData.bump(player, "hits")
		Ring.noteHit(char, model)
	else
		Ragdoll.apply(model, duration, velocity, true)
		if model:GetAttribute("Espantalho") then
			Ring.punched(model, player)
		else
			Thieves.punched(model, player)
		end
	end
	Economy.addForce(player, G.ForcePerPunchHit * (if cruzado then 2 else 1))
	Economy.progress(player, "hit")
	Net.event("Fx"):FireAllClients("punch", {
		userId = player.UserId,
		kind = target.kind,
		victim = if target.player then target.player.UserId else 0,
		at = tRoot.Position,
		power = power,
		speed = speed,
		cruzado = cruzado,
		glove = p.glove,
		dir = flat,
		roxo = roxo,
	})
end

function Combat.init()
	Net.event("Punch").OnServerEvent:Connect(punch)
	Players.PlayerRemoving:Connect(function(player)
		state[player] = nil
	end)
end

Combat._punch = punch
Combat._findTarget = findTarget

return Combat

--!strict
-- Movimento feito à mão, sem arquivo de animação: a cada quadro, depois das animações padrão do
-- Roblox, somamos uma rotação em cada junta (Motor6D.Transform). Assim dá para misturar:
--   SOCO     preparo (braço vai para trás, tronco torce) → golpe (braço estica, corpo avança) → volta
--   CRUZADO  o 3º soco do combo: gancho de baixo para cima com o corpo inteiro
--   CARREGAR braços para cima segurando o ovo/Treco sobre a cabeça, tronco um pouco para trás
--   CORRIDA  rápido demais = corrida de anime: tronco inclinado e braços esticados para trás
-- Também dá vida aos Trecos: pás do ventilador giram, válvula da panela gira, redemoinho do
-- Orelhão roda, cabelo de fogo do Curupira balança, e ovo perto de chocar treme.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Animate = {}

local rad = math.rad

type Rig = {
	model: Model,
	root: BasePart?,
	motors: { [string]: Motor6D },
	punchAt: number,
	punchDur: number,
	punchSide: number, -- 1 = direita, -1 = esquerda
	heavy: boolean,
	carry: number,
	run: number,
	cheer: number,
}

local rigs: { [Model]: Rig } = {}

local MOTORS = { "RightShoulder", "LeftShoulder", "RightElbow", "LeftElbow", "Waist", "Neck", "Root", "RightHip", "LeftHip" }

local function track(model: Model): Rig?
	local existing = rigs[model]
	if existing then
		return existing
	end
	if not model:FindFirstChildOfClass("Humanoid") then
		return nil
	end
	local motors: { [string]: Motor6D } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Motor6D") and table.find(MOTORS, d.Name) then
			motors[d.Name] = d
		end
	end
	local root = model:FindFirstChild("HumanoidRootPart")
	local rig: Rig = {
		model = model,
		root = if root and root:IsA("BasePart") then root else nil,
		motors = motors,
		punchAt = -10,
		punchDur = 0.34,
		punchSide = 1,
		heavy = false,
		carry = 0,
		run = 0,
		cheer = 0,
	}
	rigs[model] = rig
	model.Destroying:Connect(function()
		rigs[model] = nil
	end)
	return rig
end

-- Dispara o soco no boneco. `heavy` = Cruzado.
function Animate.punch(model: Model, heavy: boolean?)
	local rig = track(model)
	if not rig then
		return
	end
	rig.punchSide = if heavy then 1 else -rig.punchSide
	rig.heavy = heavy == true
	rig.punchDur = if heavy then 0.52 else 0.34
	rig.punchAt = os.clock()
end

function Animate.cheer(model: Model)
	local rig = track(model)
	if rig then
		rig.cheer = 1.6
	end
end

local function smooth(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- curva do soco: 0..1 de "golpe" e -1..0 de "preparo"
local function punchCurve(u: number): number
	if u < 0.22 then
		return -smooth(u / 0.22) * 0.45
	elseif u < 0.42 then
		return -0.45 + smooth((u - 0.22) / 0.2) * 1.45
	elseif u < 0.6 then
		return 1
	end
	return 1 - smooth((u - 0.6) / 0.4)
end

local function apply(motor: Motor6D?, offset: CFrame)
	if motor then
		motor.Transform = motor.Transform * offset
	end
end

local function stepRig(rig: Rig, now: number, dt: number)
	local model = rig.model
	if model:GetAttribute("Ragdolled") then
		return
	end
	local m = rig.motors
	-- carregar
	local carrying = model:GetAttribute("Carrying") ~= nil
	rig.carry += ((if carrying then 1 else 0) - rig.carry) * math.min(1, dt * 10)
	-- corrida de anime
	local speed = 0
	local root = rig.root
	if root then
		local v = root.AssemblyLinearVelocity
		speed = Vector3.new(v.X, 0, v.Z).Magnitude
	end
	local runTarget = if carrying then 0 else math.clamp((speed - 24) / 10, 0, 1)
	rig.run += (runTarget - rig.run) * math.min(1, dt * 6)
	rig.cheer = math.max(0, rig.cheer - dt)

	local rs, ls, re, le = CFrame.identity, CFrame.identity, CFrame.identity, CFrame.identity
	local waist, neck, rootOff = CFrame.identity, CFrame.identity, CFrame.identity

	if rig.carry > 0.01 then
		local k = rig.carry
		local bob = math.sin(now * 9) * 0.05 * math.clamp(speed / 16, 0, 1)
		rs *= CFrame.Angles(rad(168) * k, 0, rad(-14) * k)
		ls *= CFrame.Angles(rad(168) * k, 0, rad(14) * k)
		re *= CFrame.Angles(rad(28) * k + bob, 0, 0)
		le *= CFrame.Angles(rad(28) * k - bob, 0, 0)
		waist *= CFrame.Angles(rad(8) * k, 0, 0)
		neck *= CFrame.Angles(rad(-6) * k, 0, 0)
	end
	if rig.run > 0.01 then
		local k = rig.run
		local flap = math.sin(now * 18) * rad(6) * k
		rs *= CFrame.Angles(rad(-72) * k + flap, 0, rad(8) * k)
		ls *= CFrame.Angles(rad(-72) * k - flap, 0, rad(-8) * k)
		waist *= CFrame.Angles(rad(-18) * k, 0, 0)
		neck *= CFrame.Angles(rad(10) * k, 0, 0)
	end
	if rig.cheer > 0 then
		local k = math.min(1, rig.cheer * 2)
		local wave = math.sin(now * 14) * rad(18)
		rs *= CFrame.Angles(rad(160) * k, 0, rad(-20) * k + wave)
		ls *= CFrame.Angles(rad(160) * k, 0, rad(20) * k - wave)
	end

	local u = (now - rig.punchAt) / rig.punchDur
	if u >= 0 and u <= 1 then
		local p = punchCurve(u)
		local side = rig.punchSide
		if rig.heavy then
			-- gancho: braço vem de baixo/trás e sobe na frente, corpo gira e sobe junto
			local arm = if p < 0 then CFrame.Angles(rad(-40) * -p / 0.45, 0, 0) else CFrame.Angles(rad(150) * p, 0, rad(-10) * p)
			rs = arm * CFrame.identity
			re = CFrame.Angles(rad(40) * math.abs(p), 0, 0)
			waist *= CFrame.Angles(rad(-12) * p, rad(48) * p, 0)
			rootOff *= CFrame.new(0, 0.5 * math.max(p, 0), -0.9 * math.max(p, 0))
			ls *= CFrame.Angles(rad(50) * math.abs(p), 0, rad(18) * math.abs(p))
			le *= CFrame.Angles(rad(70) * math.abs(p), 0, 0)
		else
			-- direto: o braço do lado `side` estica para frente; o outro guarda o rosto
			local strike = CFrame.Angles(rad(92) * math.max(p, 0) + rad(-40) * math.min(p, 0) / 0.45 * -1, 0, rad(-6) * side * math.max(p, 0))
			local guard = CFrame.Angles(rad(70) * math.abs(p), 0, rad(22) * side * math.abs(p))
			local bendStrike = CFrame.Angles(rad(60) * (1 - math.max(p, 0)) * math.abs(p), 0, 0)
			local bendGuard = CFrame.Angles(rad(95) * math.abs(p), 0, 0)
			if side > 0 then
				rs, re = strike, bendStrike
				ls, le = ls * guard, le * bendGuard
			else
				ls, le = strike, bendStrike
				rs, re = rs * guard, re * bendGuard
			end
			waist *= CFrame.Angles(0, rad(28) * p * side, 0)
			neck *= CFrame.Angles(0, rad(-18) * p * side, 0)
			rootOff *= CFrame.new(0, 0, -0.6 * math.max(p, 0))
		end
	end

	apply(m.RightShoulder, rs)
	apply(m.LeftShoulder, ls)
	apply(m.RightElbow, re)
	apply(m.LeftElbow, le)
	apply(m.Waist, waist)
	apply(m.Neck, neck)
	apply(m.Root, rootOff)
end

------------------------------------------------------------------ Trecos vivos
type Spinner = { welds: { Weld }, base: { CFrame }, hub: CFrame, kind: string, phase: number }
type Living = { model: Model, core: BasePart, spinners: { Spinner }, all: { Weld }?, allBase: { CFrame }? }
local living: { [Model]: Living } = {}

local ANIMATED: { [string]: string } = { Blades = "spin", Valve = "valve", Swirl = "swirl", Hair = "sway" }

local function weldsOf(container: Instance): ({ Weld }, { CFrame })
	local welds: { Weld } = {}
	local base: { CFrame } = {}
	for _, d in container:GetDescendants() do
		if d:IsA("Weld") then
			table.insert(welds, d)
			table.insert(base, d.C0)
		end
	end
	return welds, base
end

local function watchItem(model: Instance)
	if not model:IsA("Model") or living[model] then
		return
	end
	local core = model.PrimaryPart
	if not core then
		return
	end
	local entry: Living = { model = model, core = core, spinners = {} }
	for name, kind in ANIMATED do
		local sub = model:FindFirstChild(name)
		if sub and sub:IsA("Model") then
			local hubPart = sub.PrimaryPart
			local welds, base = weldsOf(sub)
			if hubPart and #welds > 0 then
				local hub = core.CFrame:ToObjectSpace(hubPart.CFrame)
				table.insert(entry.spinners, { welds = welds, base = base, hub = hub, kind = kind, phase = math.random() * 6 })
			end
		end
	end
	living[model] = entry
	model.Destroying:Connect(function()
		living[model] = nil
	end)
end

local function stepLiving(now: number, camPos: Vector3)
	for model, e in living do
		if not model.Parent then
			living[model] = nil
			continue
		end
		if (e.core.Position - camPos).Magnitude > 140 then
			continue
		end
		for _, s in e.spinners do
			local rot: CFrame
			if s.kind == "spin" then
				rot = CFrame.Angles(0, now * 7 + s.phase, 0)
			elseif s.kind == "valve" then
				rot = CFrame.Angles(0, now * 11, 0) * CFrame.new(0, math.abs(math.sin(now * 5)) * 0.15, 0)
			elseif s.kind == "swirl" then
				rot = CFrame.Angles(0, -now * 4, 0)
			else
				rot = CFrame.Angles(math.sin(now * 3 + s.phase) * 0.12, 0, math.cos(now * 2.3) * 0.1)
			end
			local pivot = s.hub * rot * s.hub:Inverse()
			for i, w in s.welds do
				w.C0 = pivot * s.base[i]
			end
		end
		-- ovo quase chocando: treme cada vez mais
		if model:GetAttribute("Kind") == "egg" and model:GetAttribute("State") == "slot" then
			local at = model:GetAttribute("HatchAt")
			if typeof(at) == "number" then
				local left = at - Workspace:GetServerTimeNow()
				if left < 4 and left > -1 then
					if not e.all then
						local w, b = weldsOf(model)
						e.all, e.allBase = w, b
					end
					local k = math.clamp(1 - left / 4, 0, 1)
					local shake = CFrame.Angles(math.sin(now * (20 + 30 * k)) * 0.12 * k, 0, math.cos(now * (23 + 30 * k)) * 0.12 * k)
					local all, allBase = e.all :: { Weld }, e.allBase :: { CFrame }
					for i, w in all do
						w.C0 = shake * allBase[i]
					end
				end
			end
		end
	end
end

------------------------------------------------------------------ início
function Animate.init()
	local function hookPlayer(p: Player)
		p.CharacterAdded:Connect(function(c)
			task.defer(function()
				track(c)
			end)
		end)
		if p.Character then
			track(p.Character)
		end
	end
	for _, p in Players:GetPlayers() do
		hookPlayer(p)
	end
	Players.PlayerAdded:Connect(hookPlayer)

	task.spawn(function()
		local gambas = Workspace:WaitForChild("Gambas", 30)
		if gambas then
			for _, g in gambas:GetChildren() do
				if g:IsA("Model") then
					task.defer(track, g)
				end
			end
			gambas.ChildAdded:Connect(function(g)
				if g:IsA("Model") then
					task.wait(0.2)
					track(g)
				end
			end)
		end
		local itens = Workspace:WaitForChild("Itens", 30)
		if itens then
			for _, it in itens:GetChildren() do
				watchItem(it)
			end
			itens.ChildAdded:Connect(function(it)
				task.wait()
				watchItem(it)
			end)
		end
	end)
end

function Animate.start()
	RunService.Stepped:Connect(function(_, dt)
		local now = os.clock()
		for model, rig in rigs do
			if not model.Parent then
				rigs[model] = nil
				continue
			end
			stepRig(rig, now, dt)
		end
	end)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 1 / 30 then
			return
		end
		acc = 0
		local cam = Workspace.CurrentCamera
		stepLiving(os.clock(), if cam then cam.CFrame.Position else Vector3.zero)
	end)
end

return Animate

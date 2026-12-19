--!strict
-- O estúdio vivo, só do lado de cada celular (nada disso precisa ir ao servidor):
--   • TELÃO desliza no trilho do teto um pouco à sua frente, vira a tela para você, pisca e muda de cara
--     quando alguém cai, quando uma armadilha arma e quando alguém chega;
--   • os manequins da plateia viram a cabeça para você aos trancos (de propósito: parece stop-motion);
--   • a cortina da largada fecha na contagem e abre no "VALENDO";
--   • quadros de título balançam nos cabos, a esteira rola, as lâmpadas correm e os canhões soltam confete.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local State = require(script.Parent.State)
local World = require(script.Parent.World)

local C = Config.Colors

local Show = {}

-- para onde o estúdio olha: o seu corpo; para o Eco (corpo parado na cabine), a câmera da armadilha
local function focusPoint(): Vector3?
	local cam = Workspace.CurrentCamera
	if State.role() ~= "eco" then
		local _, _, root = State.character()
		if root then
			return root.Position
		end
	end
	return if cam then cam.CFrame.Position else nil
end

-- corpos na pista, recalculados 10 vezes por segundo (não a cada quadro)
local bodies: { Model } = {}
local bodiesAt = 0
local function runnerBodies(): { Model }
	local now = os.clock()
	if now - bodiesAt > 0.1 then
		bodiesAt = now
		bodies = World.runnerBodies()
	end
	return bodies
end

-- ===================== TELÃO =====================
type Face = {
	eyes: { Frame },
	pupils: { Frame },
	cheeks: { Frame },
	mouth: Frame,
	teeth: Frame,
	bg: Frame,
}
local host: Model? = nil
local hostFace: Face? = nil
local hostZ = 0
local hostYaw = 0
local railZ0, railZ1, hostY, hostX = 0, 0, 0, 0
local mood = "idle"
local moodUntil = 0
local blinkAt = 0

local EYE_SIZE = UDim2.fromScale(0.2, 0.36)
local MOUTH_SIZE = UDim2.fromScale(0.56, 0.2)

local function findFace(m: Model): Face?
	local screen = m:FindFirstChild("FaceScreen")
	local sg = screen and screen:FindFirstChildOfClass("SurfaceGui")
	local bg = sg and sg:FindFirstChild("Face")
	if not bg or not bg:IsA("Frame") then
		return nil
	end
	local eyes, pupils, cheeks = {}, {}, {}
	for _, side in { "L", "R" } do
		local e = bg:FindFirstChild("Eye" .. side)
		if e and e:IsA("Frame") then
			table.insert(eyes, e)
			local p = e:FindFirstChild("Pupil")
			if p and p:IsA("Frame") then
				table.insert(pupils, p)
			end
		end
		local c = bg:FindFirstChild("Cheek" .. side)
		if c and c:IsA("Frame") then
			table.insert(cheeks, c)
		end
	end
	local mouth = bg:FindFirstChild("Mouth")
	local teeth = mouth and mouth:FindFirstChild("Teeth")
	if not mouth or not mouth:IsA("Frame") or not teeth or not teeth:IsA("Frame") then
		return nil
	end
	return { eyes = eyes, pupils = pupils, cheeks = cheeks, mouth = mouth, teeth = teeth, bg = bg }
end

local FAST = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SOFT = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function tween(inst: Instance, info: TweenInfo, goal: { [string]: any })
	TweenService:Create(inst, info, goal):Play()
end

-- caras: idle (sorriso largo demais), sinistro (sorriso rasgado, pupila de alfinete),
-- susto (boca redonda, olhos grandes), festa (olhos fechados de alegria, bochecha acesa)
local function setMood(name: string, hold: number?)
	local f = hostFace
	if not f then
		return
	end
	mood = name
	moodUntil = os.clock() + (hold or 0)
	local eyeSize, pupilSize, mouthSize, teethSize, cheekT, tint
	if name == "sinistro" then
		eyeSize, pupilSize = UDim2.fromScale(0.2, 0.3), UDim2.fromScale(0.22, 0.2)
		mouthSize, teethSize = UDim2.fromScale(0.74, 0.26), UDim2.fromScale(0.86, 0.55)
		cheekT, tint = 0.8, Color3.fromRGB(90, 20, 40)
	elseif name == "susto" then
		eyeSize, pupilSize = UDim2.fromScale(0.24, 0.42), UDim2.fromScale(0.36, 0.3)
		mouthSize, teethSize = UDim2.fromScale(0.2, 0.22), UDim2.fromScale(0.5, 0.2)
		cheekT, tint = 0.6, Color3.fromRGB(40, 60, 90)
	elseif name == "festa" then
		eyeSize, pupilSize = UDim2.fromScale(0.22, 0.08), UDim2.fromScale(0.5, 0.42)
		mouthSize, teethSize = UDim2.fromScale(0.6, 0.26), UDim2.fromScale(0.76, 0.4)
		cheekT, tint = 0, Color3.fromRGB(70, 40, 90)
	else
		eyeSize, pupilSize = EYE_SIZE, UDim2.fromScale(0.5, 0.42)
		mouthSize, teethSize = MOUTH_SIZE, UDim2.fromScale(0.76, 0.4)
		cheekT, tint = 0.3, Color3.fromRGB(18, 40, 46)
	end
	for _, e in f.eyes do
		tween(e, SOFT, { Size = eyeSize })
	end
	for _, p in f.pupils do
		tween(p, SOFT, { Size = pupilSize })
	end
	for _, c in f.cheeks do
		tween(c, SOFT, { BackgroundTransparency = cheekT })
	end
	tween(f.mouth, SOFT, { Size = mouthSize })
	tween(f.teeth, SOFT, { Size = teethSize })
	tween(f.bg, SOFT, { BackgroundColor3 = tint })
end

-- chiado de sinal: a cara treme e some por um instante
local function glitch()
	local f = hostFace
	if not f then
		return
	end
	task.spawn(function()
		for i = 1, 6 do
			f.bg.Position = UDim2.fromOffset(math.random(-14, 14), math.random(-6, 6))
			f.bg.BackgroundTransparency = if i % 2 == 0 then 0.5 else 0
			task.wait(0.05)
		end
		f.bg.Position = UDim2.new()
		f.bg.BackgroundTransparency = 0
	end)
end

local function blink()
	local f = hostFace
	if not f or mood == "festa" then
		return
	end
	for _, e in f.eyes do
		local open = e.Size
		local t = TweenService:Create(e, FAST, { Size = UDim2.new(open.X.Scale, 0, 0.03, 0) })
		t.Completed:Once(function()
			tween(e, FAST, { Size = open })
		end)
		t:Play()
	end
end

local function hostTargetZ(): number
	local focus = focusPoint()
	local z = if focus then focus.Z + 26 else hostZ
	-- na corrida, fica entre você e o líder: nunca longe da ação
	if State.round() == "running" and State.role() ~= "runner" then
		local lead = -math.huge
		for _, body in runnerBodies() do
			local r = World.rootOf(body)
			if r and r.Position.Z > lead then
				lead = r.Position.Z
			end
		end
		if lead > -math.huge then
			z = lead + 20
		end
	end
	return math.clamp(z, railZ0 + 8, railZ1 - 8)
end

local function stepHost(dt: number)
	local m = host
	if not m then
		return
	end
	local target = hostTargetZ()
	local step = (target - hostZ) * (1 - math.exp(-dt * 1.2))
	hostZ += math.clamp(step, -45 * dt, 45 * dt)
	local now = os.clock()
	local pos = Vector3.new(hostX, hostY + math.sin(now * 1.6) * 0.35, hostZ)
	-- vira a tela (frente = -Z) para quem está olhando
	local focus = focusPoint()
	local yawGoal = 0
	if focus then
		local d = focus - pos
		yawGoal = math.clamp(math.atan2(-d.X, -d.Z), -1.1, 1.1)
	end
	hostYaw += (yawGoal - hostYaw) * (1 - math.exp(-dt * 3))
	local tilt = math.sin(now * 0.9) * 0.05
	m:PivotTo(CFrame.new(pos) * CFrame.Angles(0, hostYaw, tilt))

	local f = hostFace
	if f then
		-- pupilas acompanham você
		local off = math.clamp((yawGoal - hostYaw) * -0.8, -0.18, 0.18)
		for _, p in f.pupils do
			p.Position = UDim2.fromScale(0.5 + off, 0.55)
		end
		if now > blinkAt then
			blinkAt = now + 2 + math.random() * 3.5
			blink()
		end
		if mood ~= "idle" and now > moodUntil then
			setMood("idle")
		end
	end
end

local function setupHost(course: Instance)
	for _, d in course:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("Host") then
			host = d
			break
		end
	end
	local m = host
	if not m then
		return
	end
	local rail = m.Parent and m.Parent:FindFirstChild("HostRail")
	local pivot = m:GetPivot()
	hostX, hostY, hostZ = pivot.Position.X, pivot.Position.Y, pivot.Position.Z
	if rail and rail:IsA("BasePart") then
		railZ0 = rail.Position.Z - rail.Size.Z / 2
		railZ1 = rail.Position.Z + rail.Size.Z / 2
	else
		railZ0, railZ1 = hostZ - 20, hostZ + 20
	end
	hostFace = findFace(m)
end

-- ===================== plateia que olha =====================
type Watcher = { rig: Model, base: CFrame, yaw: number, pitch: number, last: number }
local watchers: { Watcher } = {}
local watchIndex = 1
local WATCH_PER_FRAME = 36
local WATCH_RANGE = 150

local function setupWatchers(course: Instance)
	for _, d in course:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("Watcher") then
			local rig = d:FindFirstChild("HeadRig")
			if rig and rig:IsA("Model") and rig.PrimaryPart then
				table.insert(watchers, { rig = rig, base = rig:GetPivot(), yaw = 0, pitch = 0, last = os.clock() })
			end
		end
	end
	-- em ordem de Z: a cada quadro só olhamos a fatia perto de você
	table.sort(watchers, function(a: Watcher, b: Watcher)
		return a.base.Position.Z < b.base.Position.Z
	end)
end

local function firstAtLeast(z: number): number
	local lo, hi = 1, #watchers + 1
	while lo < hi do
		local mid = (lo + hi) // 2
		if watchers[mid].base.Position.Z < z then
			lo = mid + 1
		else
			hi = mid
		end
	end
	return lo
end

local function stepWatchers()
	local n = #watchers
	if n == 0 then
		return
	end
	local focus = focusPoint()
	if not focus then
		return
	end
	local now = os.clock()
	local lo = firstAtLeast(focus.Z - WATCH_RANGE)
	local hi = firstAtLeast(focus.Z + WATCH_RANGE) - 1
	if hi < lo then
		return
	end
	if watchIndex < lo or watchIndex > hi then
		watchIndex = lo
	end
	for _ = 1, math.min(WATCH_PER_FRAME, hi - lo + 1) do
		local w = watchers[watchIndex]
		watchIndex = if watchIndex >= hi then lo else watchIndex + 1
		local dist = (w.base.Position - focus).Magnitude
		if dist < WATCH_RANGE then
			local lp = w.base:PointToObjectSpace(focus + Vector3.new(0, 2, 0))
			local yawGoal = math.clamp(math.atan2(-lp.X, -lp.Z), -1.25, 1.25)
			local flat = math.sqrt(lp.X * lp.X + lp.Z * lp.Z)
			local pitchGoal = math.clamp(math.atan2(lp.Y, flat), -0.45, 0.35)
			-- passo máximo por atualização: o tranco é o susto
			local maxStep = math.min(0.6, (now - w.last) * 3)
			w.yaw += math.clamp(yawGoal - w.yaw, -maxStep, maxStep)
			w.pitch += math.clamp(pitchGoal - w.pitch, -maxStep, maxStep)
			w.last = now
			w.rig:PivotTo(w.base * CFrame.Angles(0, w.yaw, 0) * CFrame.Angles(w.pitch, 0, 0))
		else
			w.last = now
		end
	end
end

-- ===================== cortina da largada =====================
type Leaf = { model: Model, base: CFrame, side: number }
local leaves: { Leaf } = {}
local curtainOpen = Instance.new("NumberValue")
curtainOpen.Value = 1

local function placeCurtains()
	local k = curtainOpen.Value
	for _, l in leaves do
		l.model:PivotTo(l.base * CFrame.new(l.side * 15 * k, 0, 0))
	end
end

local function refreshCurtain(animate: boolean)
	local closed = State.round() == "countdown"
	local goal = if closed then 0 else 1
	if curtainOpen.Value == goal then
		return
	end
	if animate then
		local info = if closed
			then TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			else TweenInfo.new(0.7, Enum.EasingStyle.Back, Enum.EasingDirection.In)
		tween(curtainOpen, info, { Value = goal })
	else
		curtainOpen.Value = goal
	end
end

local function setupCurtains(course: Instance)
	for _, d in course:GetDescendants() do
		if d:IsA("Model") and (d.Name == "CurtainL" or d.Name == "CurtainR") then
			local side = d:GetAttribute("Side")
			-- guarda a posição FECHADA; o valor 1 empurra cada folha para o seu lado
			table.insert(leaves, { model = d, base = d:GetPivot(), side = if typeof(side) == "number" then side else 1 })
		end
	end
	curtainOpen.Changed:Connect(placeCurtains)
	placeCurtains()
	refreshCurtain(false)
end

-- ===================== quadros, esteira, lâmpadas, confete =====================
type Card = { model: Model, base: CFrame, phase: number }
local cards: { Card } = {}
type Belt = { frame: Frame, speed: number, offset: number }
local belts: { Belt } = {}
type Bulb = { part: BasePart, on: Color3, off: Color3, index: number }
local bulbs: { Bulb } = {}
type Cannon = { barrel: BasePart, emitter: ParticleEmitter, ready: number }
local cannons: { Cannon } = {}

local function makeConfetti(barrel: BasePart): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Name = "Confete"
	e.EmissionDirection = Enum.NormalId.Right
	e.Enabled = false
	e.Speed = NumberRange.new(30, 46)
	e.SpreadAngle = Vector2.new(22, 22)
	e.Lifetime = NumberRange.new(2.2, 3.4)
	e.Acceleration = Vector3.new(0, -26, 0)
	e.Drag = 1.6
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-260, 260)
	e.Size = NumberSequence.new(0.45)
	e.LightEmission = 0.3
	e.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.HotPink),
		ColorSequenceKeypoint.new(0.33, C.Butter),
		ColorSequenceKeypoint.new(0.66, C.Mint),
		ColorSequenceKeypoint.new(1, C.Lilac),
	})
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Parent = barrel
	return e
end

local function setupProps(course: Instance)
	for _, d in course:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("TitleCard") then
			table.insert(cards, { model = d, base = d:GetPivot(), phase = #cards * 1.3 })
		elseif d:IsA("Model") and d:GetAttribute("Confetti") then
			local barrel = d:FindFirstChild("Barrel")
			if barrel and barrel:IsA("BasePart") then
				table.insert(cannons, { barrel = barrel, emitter = makeConfetti(barrel), ready = 0 })
			end
		elseif d:IsA("BasePart") and d:GetAttribute("BeltSpeed") then
			-- cada esteira tem a sua arte logo ao lado; acha a mais próxima
			local best: Frame? = nil
			local bestD = math.huge
			for _, s in (d.Parent :: Instance):GetChildren() do
				if s.Name == "BeltArt" and s:IsA("BasePart") then
					local dd = (s.Position - d.Position).Magnitude
					local sg = s:FindFirstChildOfClass("SurfaceGui")
					local stripes = sg and sg:FindFirstChild("Stripes")
					if dd < bestD and stripes and stripes:IsA("Frame") then
						best, bestD = stripes, dd
					end
				end
			end
			local speed = d:GetAttribute("BeltSpeed")
			if best then
				-- duas listras a mais no fim, para o rolo nunca mostrar buraco
				best.Size = UDim2.new(1, 0, 1, 48)
				table.insert(belts, { frame = best, speed = if typeof(speed) == "number" then speed else -7, offset = 0 })
			end
		elseif d:IsA("BasePart") and d.Name == "Bulb" then
			local i = d:GetAttribute("Bulb")
			if typeof(i) == "number" then
				table.insert(bulbs, { part = d, on = d.Color, off = d.Color:Lerp(Color3.new(0, 0, 0), 0.6), index = i })
			end
		end
	end
	-- a arte da esteira repete a cada 24 px; as listras novas cobrem o fim
	for _, b in belts do
		local count = #b.frame:GetChildren()
		for i = 0, 1 do
			local bar = Instance.new("Frame")
			bar.BackgroundColor3 = if (count + i) % 2 == 0 then C.Sky else Color3.fromRGB(140, 150, 170)
			bar.BackgroundTransparency = 0.2
			bar.BorderSizePixel = 0
			bar.Position = UDim2.new(0, 0, 0, (count + i) * 24)
			bar.Size = UDim2.new(1, 0, 0, 6)
			bar.Parent = b.frame
		end
	end
end

local beltClock = 0
local chaseTick = 0
local chaseClock = 0

local function stepProps(dt: number)
	local now = os.clock()
	for _, c in cards do
		local bob = math.sin(now * 1.1 + c.phase) * 0.35
		local sway = math.sin(now * 0.8 + c.phase) * math.rad(1.4)
		c.model:PivotTo(c.base * CFrame.new(0, bob, 0) * CFrame.Angles(0, 0, sway))
	end
	-- esteira: 8 px por stud, listras a cada 24 px. A 15 quadros por segundo basta para o olho e poupa o
	-- celular de redesenhar a tela da esteira a todo quadro.
	beltClock += dt
	if beltClock >= 1 / 15 then
		for _, b in belts do
			b.offset = (b.offset + beltClock * math.abs(b.speed) * 8) % 24
			b.frame.Position = UDim2.fromOffset(0, -24 + (if b.speed < 0 then 24 - b.offset else b.offset))
		end
		beltClock = 0
	end
	chaseClock += dt
	if chaseClock > 0.22 then
		chaseClock = 0
		chaseTick += 1
		for _, b in bulbs do
			b.part.Color = if (b.index + chaseTick) % 3 == 0 then b.off else b.on
		end
	end
	if #cannons > 0 and State.round() == "running" then
		for _, body in runnerBodies() do
			local r = World.rootOf(body)
			if r then
				for _, c in cannons do
					if now > c.ready and (r.Position - c.barrel.Position).Magnitude < 16 then
						c.ready = now + 3.5
						c.emitter:Emit(45)
					end
				end
			end
		end
	end
end

-- ===================== reações ao programa =====================
local function onFx(kind: any, data: any)
	if typeof(kind) ~= "string" then
		return
	end
	local d = if typeof(data) == "table" then data else {}
	if kind == "telegraph" then
		if mood == "idle" then
			setMood("susto", 1.2)
		end
	elseif kind == "fell" then
		setMood("sinistro", 2)
		local lp = Players.LocalPlayer
		if lp and d.userId == lp.UserId then
			glitch()
		end
	elseif kind == "feint" then
		setMood("festa", 0.9) -- o TELÃO ri da própria pegadinha
	elseif kind == "swap" then
		glitch()
		setMood("sinistro", 2.4)
	elseif kind == "finished" then
		setMood("festa", 2.2)
		for _, c in cannons do
			c.emitter:Emit(25)
		end
	elseif kind == "go" then
		setMood("festa", 1.4)
	elseif kind == "results" then
		setMood("festa", 4)
	end
end

function Show.init()
	local course = Workspace:WaitForChild("Course", 30)
	if not course then
		return
	end
	setupHost(course)
	setupWatchers(course)
	setupCurtains(course)
	setupProps(course)
	State.RoundChanged:connect(function()
		refreshCurtain(true)
	end)
	if RunService:IsClient() then
		Net.event("Fx").OnClientEvent:Connect(onFx)
	end
end

function Show.start()
	RunService.RenderStepped:Connect(function(dt: number)
		stepHost(dt)
		stepWatchers()
		stepProps(dt)
	end)
end

-- Para as fotos e testes: um passo de simulação sem RenderStepped.
function Show.step(dt: number)
	stepHost(dt)
	stepWatchers()
	stepProps(dt)
end
Show.setMood = setMood

return Show

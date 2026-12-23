--!strict
-- O tempo mexe com o CORPO, não com a tela. Olhando só para o boneco dá para saber onde ele está:
--   frio     bafo saindo da boca, corpo encolhido tremendo, touca de neve crescendo na cabeça e nos
--            ombros (pula que ela cai) e geada nascendo nos cantos da tela, devagar
--   chuva    a roupa pinga; quanto mais tempo na chuva, mais pinga, e demora para secar
--   calor    gota de suor pula da testa
--   vento    corpo inclina contra a rajada
--   noite    um lampião aceso com você: nunca mais andar no preto
-- Só desenho, só no boneco de quem está jogando.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Animate = require(script.Parent.Animate)
local Clima = require(script.Parent.Clima)

local Sentir = {}

local rgb = Color3.fromRGB
local rng = Random.new()

Sentir.frio = 0
Sentir.molhado = 0
Sentir.calor = 0

type Corpo = {
	char: Model,
	root: BasePart,
	head: BasePart,
	breath: ParticleEmitter,
	sweat: ParticleEmitter,
	drip: ParticleEmitter,
	lamp: PointLight,
	caps: { { part: Part, weld: Weld, full: Vector3, seat: CFrame } },
	snow: number,
	breathAt: number,
	sweatAt: number,
	wasAir: boolean,
}
local me: Corpo? = nil

local function seq(...: number): NumberSequence
	local v = { ... }
	local ks: { NumberSequenceKeypoint } = {}
	for i = 1, #v, 2 do
		table.insert(ks, NumberSequenceKeypoint.new(v[i], v[i + 1]))
	end
	return NumberSequence.new(ks)
end

local function emitter(parent: Instance, forma: string, color: Color3, size: NumberSequence, alpha: NumberSequence, life: NumberRange, speed: NumberRange, accel: Vector3): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = Formas.get(forma)
	e.Color = ColorSequence.new(color)
	e.Size = size
	e.Transparency = alpha
	e.Lifetime = life
	e.Speed = speed
	e.Acceleration = accel
	e.LightInfluence = 0.8
	e.Enabled = false
	e.Parent = parent
	return e
end

-- topo de verdade da cabeça: chapéu e cabelo contam, senão a neve nasce dentro deles
local function topOf(char: Model, head: BasePart): number
	local top = head.Size.Y / 2
	for _, a in char:GetChildren() do
		local h = if a:IsA("Accessory") then a:FindFirstChild("Handle") else nil
		if h and h:IsA("BasePart") then
			local at = head.CFrame:PointToObjectSpace(h.Position)
			if Vector2.new(at.X, at.Z).Magnitude < head.Size.X * 0.7 and at.Y > 0 then
				top = math.max(top, math.min(at.Y + h.Size.Y / 2, head.Size.Y * 1.2))
			end
		end
	end
	return top
end

local function cap(char: Model, to: BasePart, seat: CFrame, full: Vector3): { part: Part, weld: Weld, full: Vector3, seat: CFrame }
	local p = Instance.new("Part")
	p.Name = "NeveNoCorpo"
	p.Material = Enum.Material.SmoothPlastic
	p.Color = rgb(244, 249, 255)
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, true, false
	p.Size = Vector3.one * 0.05
	p.Transparency = 1
	-- bola achatada
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = to, p
	w.C0 = seat
	w.Parent = p
	p.Parent = char
	return { part = p, weld = w, full = full, seat = seat }
end

local function wear(char: Model)
	local root = char:WaitForChild("HumanoidRootPart", 15)
	local head = char:WaitForChild("Head", 15)
	if not root or not root:IsA("BasePart") or not head or not head:IsA("BasePart") then
		return
	end
	task.wait(1) -- roupa e cabelo chegam depois do corpo
	if not char.Parent then
		return
	end
	local mouth = Instance.new("Attachment")
	mouth.Name = "Boca"
	mouth.CFrame = CFrame.new(0, -head.Size.Y * 0.18, -head.Size.Z * 0.55) * CFrame.Angles(math.rad(-80), 0, 0)
	mouth.Parent = head
	local breath = emitter(mouth, "fumaca", rgb(244, 250, 255), seq(0, 0.25, 1, 1.5), seq(0, 0.45, 0.4, 0.62, 1, 1), NumberRange.new(0.9, 1.4), NumberRange.new(1.6, 2.6), Vector3.new(0, 0.9, 0))
	breath.SpreadAngle = Vector2.new(9, 9)
	breath.RotSpeed = NumberRange.new(-30, 30)
	local brow = Instance.new("Attachment")
	brow.Name = "Testa"
	brow.CFrame = CFrame.new(0, head.Size.Y * 0.4, 0)
	brow.Parent = head
	local sweat = emitter(brow, "gota", rgb(150, 220, 255), seq(0, 0.34, 1, 0.22), seq(0, 0, 0.8, 0.1, 1, 1), NumberRange.new(0.5, 0.65), NumberRange.new(6, 8), Vector3.new(0, -26, 0))
	sweat.SpreadAngle = Vector2.new(48, 48)
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or root
	local drip = emitter(torso, "gota", rgb(190, 226, 255), seq(0, 0.12, 0.3, 0.2, 1, 0.2), seq(0, 0.15, 0.9, 0.2, 1, 1), NumberRange.new(0.35, 0.5), NumberRange.new(0, 0.4), Vector3.new(0, -34, 0))
	drip.Shape = Enum.ParticleEmitterShape.Box
	drip.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	local lamp = Instance.new("PointLight")
	lamp.Name = "Lampiao"
	lamp.Color = rgb(255, 206, 140)
	lamp.Range = 24
	lamp.Brightness = 0
	lamp.Shadows = false
	lamp.Parent = root
	local caps = {}
	local hs = head.Size
	table.insert(caps, cap(char, head, CFrame.new(0, topOf(char, head) - 0.02, 0), Vector3.new(hs.X * 0.86, hs.Y * 0.42, hs.Z * 0.86)))
	for _, n in { "LeftUpperArm", "RightUpperArm" } do
		local arm = char:FindFirstChild(n)
		if arm and arm:IsA("BasePart") then
			table.insert(caps, cap(char, arm, CFrame.new(0, arm.Size.Y * 0.5, 0), Vector3.new(arm.Size.X * 0.95, arm.Size.X * 0.36, arm.Size.Z * 0.95)))
		end
	end
	me = { char = char, root = root, head = head, breath = breath, sweat = sweat, drip = drip, lamp = lamp, caps = caps, snow = 0, breathAt = 0, sweatAt = 0, wasAir = false }
end

local function drawSnow(b: Corpo)
	for _, c in b.caps do
		local k = b.snow
		c.part.Transparency = if k < 0.06 then 1 else 0
		local s = Vector3.new(c.full.X * (0.55 + 0.45 * k), c.full.Y * k, c.full.Z * (0.55 + 0.45 * k))
		c.part.Size = Vector3.new(math.max(s.X, 0.05), math.max(s.Y, 0.05), math.max(s.Z, 0.05))
		c.weld.C0 = c.seat * CFrame.new(0, s.Y * 0.18, 0)
	end
end

------------------------------------------------------------------ geada nos cantos
local frost: { ImageLabel } = {}
local frostGui: ScreenGui?
local function buildFrost(host: Instance)
	local g = Instance.new("ScreenGui")
	g.Name = "Geada"
	g.IgnoreGuiInset = true
	g.ResetOnSpawn = false
	g.DisplayOrder = 1 -- por baixo de todos os botões
	g.Enabled = false
	g.Parent = host
	for i = 1, 4 do
		local right, low = i % 2 == 0, i > 2
		local p = Instance.new("ImageLabel")
		p.BackgroundTransparency = 1
		p.Image = Formas.get(if i == 1 or i == 4 then "geada1" else "geada2")
		p.AnchorPoint = Vector2.new(if right then 1 else 0, if low then 1 else 0)
		p.Position = UDim2.fromScale(if right then 1 else 0, if low then 1 else 0)
		p.ImageColor3 = rgb(232, 246, 255)
		p.ImageTransparency = 1
		-- o desenho cresce do canto de cima à esquerda; nos outros cantos ele é espelhado
		p.ImageRectSize = Vector2.new(if right then -512 else 512, if low then -512 else 512)
		p.ImageRectOffset = Vector2.new(if right then 512 else 0, if low then 512 else 0)
		local sq = Instance.new("UIAspectRatioConstraint")
		sq.DominantAxis = Enum.DominantAxis.Height
		sq.Parent = p
		p.Parent = g
		frost[i] = p
	end
	frostGui = g
end
function Sentir.drawFrost(k: number)
	local g = frostGui
	if not g then
		return
	end
	g.Enabled = k > 0.02
	for i, p in frost do
		local low = i > 2
		local s = (if low then 0.3 else 0.42) * (0.45 + 0.55 * k)
		p.Size = UDim2.fromScale(s, s)
		p.ImageTransparency = 1 - k * (if low then 0.45 else 0.7)
	end
end

------------------------------------------------------------------ laço
local function toward(now: number, want: number, up: number, down: number, dt: number): number
	return if want > now then math.min(want, now + dt / up) else math.max(want, now - dt / down)
end

-- quanto frio faz aqui, 0..1
function Sentir.cold(region: string, y: number, dark: number, rain: number, inside: boolean): number
	local k = 0
	if region == "freezer" then
		k = 0.85 + 0.15 * dark
	elseif region == "serra" then
		k = math.clamp((y - 60) / 80, 0, 1) * (0.55 + 0.3 * dark)
	end
	k = math.max(k, rain * 0.25)
	return if inside then k * 0.2 else math.min(1, k)
end

local acc = 0
local function step(dt: number)
	acc += dt
	if acc < 0.1 then
		return
	end
	dt = acc
	acc = 0
	local b = me
	if not b or not b.char.Parent then
		Animate.frio, Animate.vento = 0, Vector3.zero
		return
	end
	local t = Ceu.now()
	local now = os.clock()
	local mix = Clima.mix()
	local dark = Ceu.dark(t)
	local at = b.root.Position
	local region = Clima.region
	local under = Clima.sheltered
	local v = b.root.AssemblyLinearVelocity
	local speed = Vector2.new(v.X, v.Z).Magnitude

	Sentir.frio = toward(Sentir.frio, Sentir.cold(region, at.Y, dark, mix.chuva, Clima.indoors), 14, 5, dt)
	Sentir.molhado = toward(Sentir.molhado, if region ~= "freezer" and not under and mix.chuva > 0.15 then 1 else 0, 9, 20, dt)
	Sentir.calor = toward(Sentir.calor, if region == "panelao" then 1 elseif region == "sertao" then 0.7 * (1 - dark) * (1 - mix.chuva) else 0, 10, 6, dt)
	local cold = Sentir.frio

	-- bafo: ritmo de respiração, mais curto correndo
	if cold > 0.3 and now > b.breathAt then
		b.breathAt = now + (if speed > 10 then 1.1 else 2.4) * rng:NextNumber(0.9, 1.1)
		b.breath:Emit(if speed > 10 then 3 else 4)
	end
	if Sentir.calor > 0.5 and now > b.sweatAt then
		b.sweatAt = now + (if speed > 10 then 1 else 2) * rng:NextNumber(0.8, 1.3)
		b.sweat:Emit(if speed > 10 then 3 else 2)
	end
	b.drip.Rate = 16 * Sentir.molhado
	b.drip.Enabled = Sentir.molhado > 0.12
	b.lamp.Brightness = 1.1 * dark
	b.lamp.Enabled = dark > 0.05

	-- touca de neve
	local snowing = region == "freezer" and not under
	local grow = if snowing then dt / (if mix.chuva > 0.2 then 14 else 34) else -dt / 4
	local hum = b.char:FindFirstChildOfClass("Humanoid")
	local air = hum ~= nil and hum.FloorMaterial == Enum.Material.Air
	if (b.wasAir and not air) or b.char:GetAttribute("Ragdolled") then
		if b.snow > 0.2 then
			for _, c in b.caps do
				local e = c.part:FindFirstChildOfClass("ParticleEmitter")
				if not e then
					e = emitter(c.part, "bolha", rgb(255, 255, 255), seq(0, 0.35, 1, 0.1), seq(0, 0, 0.7, 0.1, 1, 1), NumberRange.new(0.4, 0.7), NumberRange.new(4, 9), Vector3.new(0, -30, 0))
					e.SpreadAngle = Vector2.new(80, 80)
				end
				(e :: ParticleEmitter):Emit(math.ceil(8 * b.snow))
			end
		end
		b.snow *= 0.25
	end
	b.wasAir = air
	b.snow = math.clamp(b.snow + grow, 0, 1)
	drawSnow(b)

	Animate.frio = math.clamp((cold - 0.45) / 0.45, 0, 1)
	Animate.vento = if under then Vector3.zero else Clima.windDir * (Clima.gust * (0.4 + 0.6 * mix.vento))
	local f = math.clamp((cold - 0.4) / 0.6, 0, 1)
	Sentir.drawFrost(f * f * (3 - 2 * f))
end

function Sentir.init()
	local p = Players.LocalPlayer
	if p then
		buildFrost(p:WaitForChild("PlayerGui"))
	end
end
Sentir._buildFrost = buildFrost
Sentir._wear = wear

function Sentir.start()
	local p = Players.LocalPlayer
	p.CharacterAdded:Connect(wear)
	if p.Character then
		task.spawn(wear, p.Character)
	end
	RunService.Heartbeat:Connect(step)
end

return Sentir

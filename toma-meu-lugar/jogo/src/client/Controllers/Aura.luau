--!strict
-- O que a raridade faz aparecer em volta de cada Treco (a lista está em shared/Poderes):
--   raro      rastro ao andar
--   épico     rastro + aura
--   lendário  aura forte, luz própria e duas formas girando em volta
--   mítico    tudo isso + desenho aceso girando no chão
-- As formas (coração, nota, pena, floco…) são desenhos nossos, um por personagem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Poderes = require(ReplicatedStorage.Shared.Poderes)
local Vida = require(script.Parent.Vida)

local Aura = {}

type Set = {
	host: Part,
	trail: ParticleEmitter,
	aura: ParticleEmitter?,
	orbit: { BillboardGui },
	disc: Part?,
	light: PointLight?,
	rank: number,
	seen: number,
}
local sets: { [Model]: Set } = {}
local folder: Folder

local function emitter(parent: Instance, tex: string, c1: Color3, c2: Color3, size: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = tex
	e.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(0.6, c1), ColorSequenceKeypoint.new(1, c2) })
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size * 0.3), NumberSequenceKeypoint.new(0.25, size), NumberSequenceKeypoint.new(1, size * 0.4) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.05), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) })
	e.Rotation = NumberRange.new(-25, 25)
	e.RotSpeed = NumberRange.new(-60, 60)
	e.LightEmission = 0.35
	e.LightInfluence = 0.3
	e.Enabled = false
	e.Parent = parent
	return e
end

local function build(b: Vida.Being): Set?
	local traje = Poderes.get(b.id)
	local rank = Config.RarityOrder[tostring(b.model:GetAttribute("Rarity") or "comum")] or 1
	if not traje or rank < 2 then
		return nil
	end
	local tex = Formas.get(traje.forma)
	local host = Instance.new("Part")
	host.Name = "Aura"
	host.Anchored = true
	host.CanCollide = false
	host.CanQuery = false
	host.CanTouch = false
	host.Transparency = 1
	host.Size = Vector3.new(3, 0.4, 3)
	host.Parent = folder

	local trail = emitter(host, tex, traje.cor, traje.cor2, 0.75 + rank * 0.12)
	trail.Lifetime = NumberRange.new(0.8, 1.4)
	trail.Speed = NumberRange.new(0.6, 2)
	trail.Acceleration = Vector3.new(0, 1.4, 0)
	trail.SpreadAngle = Vector2.new(40, 40)
	trail.Rate = 5 + rank * 2

	local set: Set = { host = host, trail = trail, aura = nil, orbit = {}, disc = nil, light = nil, rank = rank, seen = 0 }
	if rank >= 3 then
		local a = emitter(host, tex, traje.cor, traje.cor2, 0.55 + rank * 0.1)
		a.Lifetime = NumberRange.new(1.4, 2.4)
		a.Speed = NumberRange.new(1.4, 2.6)
		a.SpreadAngle = Vector2.new(14, 14)
		a.Rate = if rank >= 5 then 9 elseif rank == 4 then 6 else 3
		a.Shape = Enum.ParticleEmitterShape.Cylinder
		a.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		set.aura = a
	end
	if rank >= 4 then
		local l = Instance.new("PointLight")
		l.Color = traje.cor
		l.Range = 9 + rank
		l.Brightness = 1.1
		l.Shadows = false
		l.Parent = host
		set.light = l
		for i = 1, rank - 2 do
			local bb = Instance.new("BillboardGui")
			bb.Size = UDim2.fromScale(0.95, 0.95)
			bb.Adornee = host
			bb.LightInfluence = 0
			bb.MaxDistance = 90
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.Size = UDim2.fromScale(1, 1)
			img.Image = tex
			img.ImageColor3 = if i % 2 == 0 then traje.cor2 else traje.cor
			img.Parent = bb
			bb.Parent = host
			table.insert(set.orbit, bb)
		end
	end
	if rank >= 5 then
		local d = Instance.new("Part")
		d.Name = "Desenho"
		d.Anchored = true
		d.CanCollide = false
		d.CanQuery = false
		d.CanTouch = false
		d.CastShadow = false
		d.Transparency = 1
		d.Size = Vector3.new(8, 0.05, 8)
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Top
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 32
		sg.LightInfluence = 0
		sg.Brightness = 1.6
		sg.Parent = d
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.AnchorPoint = Vector2.new(0.5, 0.5)
			img.Position = UDim2.fromScale(0.5 + math.cos(a) * 0.4, 0.5 + math.sin(a) * 0.4)
			img.Size = UDim2.fromScale(0.16, 0.16)
			img.Rotation = math.deg(a) + 90
			img.Image = tex
			img.ImageColor3 = if i % 2 == 0 then traje.cor else traje.cor2
			img.Parent = sg
		end
		for _, r in { 0.94, 0.6 } do
			local ring = Instance.new("Frame")
			ring.AnchorPoint = Vector2.new(0.5, 0.5)
			ring.Position = UDim2.fromScale(0.5, 0.5)
			ring.Size = UDim2.fromScale(r, r)
			ring.BackgroundTransparency = 1
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(1, 0)
			c.Parent = ring
			local st = Instance.new("UIStroke")
			st.Color = traje.cor
			st.Thickness = 5
			st.Parent = ring
			ring.Parent = sg
		end
		d.Parent = folder
		set.disc = d
	end
	return set
end

local function drop(m: Model)
	local s = sets[m]
	if s then
		s.host:Destroy()
		if s.disc then
			s.disc:Destroy()
		end
		sets[m] = nil
	end
end

-- chamado por Vida a cada quadro que o Treco é desenhado. `feet` = chão embaixo dele agora
local none: { [Model]: boolean } = {}
local function pose(b: Vida.Being, feet: CFrame, moving: boolean, t: number)
	if b.kind ~= "treco" or none[b.model] then
		return
	end
	local s = sets[b.model]
	if not s then
		s = build(b)
		if not s then
			none[b.model] = true
			return
		end
		sets[b.model] = s
	end
	local set = s :: Set
	set.seen = t
	set.host.CFrame = feet * CFrame.new(0, 0.3, 0)
	set.trail.Enabled = moving or b.state == "carried"
	if set.aura then
		set.aura.Enabled = true
	end
	for i, bb in set.orbit do
		local a = t * 1.7 + i / #set.orbit * math.pi * 2
		bb.StudsOffsetWorldSpace = Vector3.new(math.cos(a) * 2.7, 2.6 + math.sin(t * 2 + i) * 0.7, math.sin(a) * 2.7)
	end
	if set.disc then
		set.disc.CFrame = CFrame.new(feet.Position + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, t * 0.6, 0)
	end
end

function Aura.count(): number
	local n = 0
	for _ in sets do
		n += 1
	end
	return n
end

function Aura.init()
	folder = Instance.new("Folder")
	folder.Name = "Auras"
	folder.Parent = Workspace
	Vida.onPose = pose
end

function Aura.start()
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.5 then
			return
		end
		acc = 0
		local now = os.clock()
		for m, s in sets do
			if not m.Parent then
				drop(m)
			elseif now - s.seen > 0.6 then -- longe da câmera: descansa
				s.trail.Enabled = false
				if s.aura then
					s.aura.Enabled = false
				end
			end
		end
		for m in none do
			if not m.Parent then
				none[m] = nil
			end
		end
	end)
end

return Aura

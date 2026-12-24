--!strict
-- O que a raridade faz aparecer em volta de cada Treco (a lista está em shared/Poderes):
--   raro      rastro ao andar
--   épico     rastro + aura pintada quadro a quadro, que passa atrás e na frente do bicho
--   lendário  a mesma aura, maior, com luz própria e faíscas
--   mítico    tudo isso + a toalhinha de crochê acesa girando no chão
--   da loja   a aura comprada vale como a de um mítico, no bicho ou na pessoa
-- As formas (coração, nota, pena, floco…) são desenhos nossos, um por personagem.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Auras = require(ReplicatedStorage.Shared.Auras)
local Config = require(ReplicatedStorage.Shared.Config)
local Enfeites = require(ReplicatedStorage.Shared.Enfeites)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Poderes = require(ReplicatedStorage.Shared.Poderes)
local Vida = require(script.Parent.Vida)

local Aura = {}

type Look = { aura: string, tex: string, cor: Color3, cor2: Color3, rank: number, k: number }
type Set = {
	host: Part,
	trail: ParticleEmitter,
	aura: ParticleEmitter?,
	folhas: { { gui: BillboardGui, img: ImageLabel } }, -- a pintura: [1] atrás, [2] na frente
	def: Auras.Folhas?,
	phase: number,
	perto: boolean, -- só os mais próximos da câmera mostram a pintura
	disc: Part?,
	rank: number,
	k: number, -- tamanho de quem veste
	key: string,
	seen: number,
}
local sets: { [Model]: Set } = {}
local people: { [Player]: Set } = {}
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

-- o que este bicho veste: a aura comprada manda; sem ela, vale a da raridade
local function lookOf(b: Vida.Being): (Look?, string)
	local extra = tostring(b.model:GetAttribute("AuraExtra") or "")
	local k = b.model:GetScale()
	local e = Enfeites.aura(extra)
	if e then
		return { aura = e.aura, tex = Formas.get(e.forma), cor = e.cor, cor2 = e.cor2, rank = 5, k = k }, extra
	end
	local traje = Poderes.get(b.id)
	local rank = Config.RarityOrder[tostring(b.model:GetAttribute("Rarity") or "comum")] or 1
	if not traje or rank < 2 then
		return nil, extra
	end
	return { aura = traje.aura, tex = Formas.get(traje.forma), cor = traje.cor, cor2 = traje.cor2, rank = rank, k = k }, extra
end

local function build(traje: Look, key: string): Set
	local rank, tex, k = traje.rank, traje.tex, traje.k
	local host = Instance.new("Part")
	host.Name = "Aura"
	host.Anchored = true
	host.CanCollide = false
	host.CanQuery = false
	host.CanTouch = false
	host.Transparency = 1
	host.Size = Vector3.new(3.6 * k, 0.4, 3.6 * k)
	host.Parent = folder

	local trail = emitter(host, tex, traje.cor, traje.cor2, (0.75 + rank * 0.12) * (0.4 + k * 0.7))
	trail.Lifetime = NumberRange.new(0.8, 1.4)
	trail.Speed = NumberRange.new(0.6, 2)
	trail.Acceleration = Vector3.new(0, 1.4, 0)
	trail.SpreadAngle = Vector2.new(40, 40)
	trail.Rate = 5 + rank * 2

	local set: Set = { host = host, trail = trail, aura = nil, folhas = {}, def = Auras.get(traje.aura), phase = math.random() * 4, perto = true, disc = nil, rank = rank, k = k, key = key, seen = 0 }
	if rank >= 3 then
		local a = emitter(host, tex, traje.cor, traje.cor2, (0.55 + rank * 0.1) * (0.4 + k * 0.7))
		a.Lifetime = NumberRange.new(1.4, 2.4)
		a.Speed = NumberRange.new(1.4, 2.6)
		a.SpreadAngle = Vector2.new(14, 14)
		a.Rate = if rank >= 5 then 4 elseif rank == 4 then 2.5 else 1.2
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
	end
	local def = set.def
	if rank >= 3 and def then
		local side = (6 + rank * 0.55) * k
		for i, id in { def.t, def.f } do
			local bb = Instance.new("BillboardGui")
			bb.Name = if i == 1 then "Atras" else "Frente"
			bb.Size = UDim2.fromScale(side, side)
			bb.Adornee = host
			bb.LightInfluence = 0.15
			bb.MaxDistance = 130
			bb.ClipsDescendants = false
			-- a roda do chão fica nos pés; uma folha recua e a outra avança, e o corpo fica no meio
			bb.StudsOffsetWorldSpace = Vector3.new(0, side * 0.41, 0)
			bb.StudsOffset = Vector3.new(0, 0, if i == 1 then -1.5 * k else 1.7 * k)
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.Size = UDim2.fromScale(1, 1)
			img.Image = id
			img.ImageRectSize = Vector2.new(Auras.LADO, Auras.LADO)
			img.Parent = bb
			bb.Parent = host
			set.folhas[i] = { gui = bb, img = img }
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
		d.Size = Vector3.new(8 * k, 0.05, 8 * k)
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Top
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = math.floor(256 / (8 * k))
		sg.LightInfluence = 0
		sg.Brightness = 1.6
		sg.Parent = d
		-- duas toalhinhas: a grande na cor do bicho e a pequena na outra cor, girando ao contrário
		for i, r in { 1, 0.52 } do
			local img = Instance.new("ImageLabel")
			img.Name = if i == 1 then "Renda" else "Miolo"
			img.BackgroundTransparency = 1
			img.AnchorPoint = Vector2.new(0.5, 0.5)
			img.Position = UDim2.fromScale(0.5, 0.5)
			img.Size = UDim2.fromScale(r, r)
			img.Image = Auras.RENDA
			img.ImageColor3 = if i == 1 then traje.cor else traje.cor2
			img.ZIndex = i
			img.Parent = sg
		end
		d.Parent = folder
		set.disc = d
	end
	return set
end

local function wipe(s: Set)
	s.host:Destroy()
	if s.disc then
		s.disc:Destroy()
	end
end
local function drop(m: Model)
	local s = sets[m]
	if s then
		wipe(s)
		sets[m] = nil
	end
end

-- põe tudo no lugar deste quadro. `feet` = chão embaixo de quem veste
local function place(set: Set, feet: CFrame, moving: boolean, t: number)
	set.seen = t
	set.host.CFrame = feet * CFrame.new(0, 0.3, 0)
	set.trail.Enabled = moving
	if set.aura then
		set.aura.Enabled = true
	end
	local def = set.def
	if def then
		for _, q in set.folhas do
			if q.gui.Enabled ~= set.perto then
				q.gui.Enabled = set.perto
			end
			if set.perto then
				local at = Auras.quadro(def, t + set.phase)
				if q.img.ImageRectOffset ~= at then
					q.img.ImageRectOffset = at
				end
			end
		end
	end
	if set.disc then
		set.disc.CFrame = CFrame.new(feet.Position + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, t * 0.6, 0)
	end
end

-- chamado por Vida a cada quadro que o Treco é desenhado
local none: { [Model]: boolean } = {}
local function pose(b: Vida.Being, feet: CFrame, moving: boolean, t: number)
	if b.kind ~= "treco" or none[b.model] then
		return
	end
	local s = sets[b.model]
	if not s then
		local look, key = lookOf(b)
		if not look then
			none[b.model] = true
			return
		end
		s = build(look, key)
		sets[b.model] = s
	end
	place(s :: Set, feet, moving or b.state == "carried", t)
end

-- a aura que a própria pessoa veste (atributo "Aura" do jogador)
local function dressPeople(t: number)
	local cam = Workspace.CurrentCamera
	for _, p in Players:GetPlayers() do
		local e = Enfeites.aura(tostring(p:GetAttribute("Aura") or ""))
		local char = p.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = hum and hum.RootPart
		local s = people[p]
		local far = root ~= nil and cam ~= nil and (root.Position - cam.CFrame.Position).Magnitude > 160
		if s and (not e or not root or far or s.key ~= e.id) then
			wipe(s)
			people[p] = nil
			s = nil
		end
		if e and root and hum and not far then
			if not s then
				s = build({ aura = e.aura, tex = Formas.get(e.forma), cor = e.cor, cor2 = e.cor2, rank = 5, k = 0.62 }, e.id)
				people[p] = s
			end
			local v = root.AssemblyLinearVelocity
			place(s :: Set, CFrame.new(root.Position - Vector3.new(0, hum.HipHeight + root.Size.Y / 2, 0)), v.X * v.X + v.Z * v.Z > 9, t)
		end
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
		dressPeople(os.clock())
		acc += dt
		if acc < 0.5 then
			return
		end
		acc = 0
		local now = os.clock()
		for p, s in people do
			if not p.Parent then
				wipe(s)
				people[p] = nil
			end
		end
		for m, s in sets do
			if not m.Parent or s.key ~= tostring(m:GetAttribute("AuraExtra") or "") then
				drop(m)
			elseif now - s.seen > 0.6 then -- longe da câmera: descansa
				s.trail.Enabled = false
				if s.aura then
					s.aura.Enabled = false
				end
			end
		end
		-- a pintura anima só em quem está perto: no celular, dez de uma vez já enchem a tela
		local cam = Workspace.CurrentCamera
		if cam then
			local eye = cam.CFrame.Position
			local fila: { { s: Set, d: number } } = {}
			for _, grupo in { sets :: any, people :: any } do
				for _, s: Set in grupo do
					if s.def and #s.folhas > 0 then
						table.insert(fila, { s = s, d = (s.host.Position - eye).Magnitude - (if s.rank >= 5 then 25 else 0) })
					end
				end
			end
			table.sort(fila, function(a: { s: Set, d: number }, b: { s: Set, d: number })
				return a.d < b.d
			end)
			for i, f in fila do
				f.s.perto = i <= 10 and f.d < 110 and now - f.s.seen < 0.6
				if not f.s.perto then
					for _, q in f.s.folhas do
						q.gui.Enabled = false
					end
				end
			end
		end
		for m in none do
			if not m.Parent or m:GetAttribute("AuraExtra") ~= nil then
				none[m] = nil
			end
		end
	end)
end

return Aura

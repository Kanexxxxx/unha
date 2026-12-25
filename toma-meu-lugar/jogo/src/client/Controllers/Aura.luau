--!strict
-- O que a raridade faz aparecer em volta de cada Treco (a lista está em shared/Poderes):
--   raro      rastro ao andar
--   épico     rastro + a CENA da aura dele, atrás e em volta do corpo (client/Lib/Veu): fogueira com bandeirinha,
--             Cruzeiro do Sul, resplendor, onda que se fecha… No gelo o corpo também brota (client/Lib/Broto)
--   lendário  a cena cresce, ganha luz própria e um contorno aceso no corpo
--   mítico    cena no máximo + a toalhinha de crochê acesa girando no chão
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
local Marca = require(script.Parent.Parent.Lib.Marca)
local Broto = require(script.Parent.Parent.Lib.Broto)
local Veu = require(script.Parent.Parent.Lib.Veu)
local Vida = require(script.Parent.Vida)

local Aura = {}

type Look = { aura: string, tex: string, cor: Color3, cor2: Color3, rank: number, k: number }
type Set = {
	host: Part,
	trail: ParticleEmitter,
	broto: Broto.Jogo?, -- a aura que sai do corpo
	veu: Veu.Jogo?, -- a que envolve o corpo inteiro
	nivel: number, -- 1 = inteira; 0.5 = metade das peças; 0 = longe demais, descansa
	forca: number, -- cresce de 0 a 1 quando aparece
	antes: Vector3, -- onde estava no quadro passado, para a aura ficar para trás quando ele corre
	vel: Vector3,
	quando: number,
	disc: Part?,
	fio: Highlight?, -- contorno aceso: liga a aura ao corpo; só nos quatro mais perto
	rank: number,
	k: number, -- tamanho de quem veste
	key: string,
	seen: number,
	char: Model?,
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

local function build(traje: Look, key: string, poros: { Broto.Poro }, esc: number, tras: number, meio: Vector3, corpo: Model?): Set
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

	local set: Set = {
		host = host, trail = trail, disc = nil, fio = nil, rank = rank, k = k, key = key, seen = 0,
		broto = if rank >= 3 and Veu.brota(traje.aura) then Broto.novo(folder, traje.aura, rank, poros, esc, tras) else nil,
		veu = if rank >= 3 then Veu.novo(folder, traje.aura, rank, meio.X, meio.Z, meio.Y, traje.cor) else nil,
		nivel = 0, forca = 0, antes = Vector3.zero, vel = Vector3.zero, quando = 0,
	}
	if rank >= 4 and corpo then
		local f = Instance.new("Highlight")
		f.FillTransparency = 1
		f.OutlineColor = Veu.tom(traje.aura) or traje.cor
		f.OutlineTransparency = 0.25
		f.DepthMode = Enum.HighlightDepthMode.Occluded -- não atravessa parede
		f.Enabled = false
		f.Adornee = corpo
		f.Parent = host
		set.fio = f
	end
	if rank >= 4 then
		local l = Instance.new("PointLight")
		l.Color = Veu.tom(traje.aura) or traje.cor
		l.Range = 9 + rank
		l.Brightness = 1.1
		l.Shadows = false
		l.Parent = host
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
	if s.broto then
		Broto.fim(s.broto)
	end
	if s.veu then
		Veu.fim(s.veu)
	end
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
	local dt = math.clamp(t - set.quando, 0, 0.1)
	if dt > 0 then
		local v = (feet.Position - set.antes) / dt
		set.vel = set.vel:Lerp(if v.Magnitude > 60 then Vector3.zero else v, math.min(1, dt * 6))
		set.antes, set.quando = feet.Position, t
		set.forca = math.min(1, set.forca + dt * 1.6)
	end
	if set.broto then
		Broto.mover(set.broto, t, set.vel, set.forca, set.nivel)
	end
	if set.veu then
		Veu.mover(set.veu, t, feet, set.vel, set.forca, set.nivel)
	end
	if set.fio then
		set.fio.Enabled = set.nivel >= 1
	end
	if set.disc then
		set.disc.CFrame = CFrame.new(feet.Position + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, t * 0.6, 0)
	end
end

-- ovo solto no chão: a assinatura da raridade (Lib/Marca)
local ovos: { [Model]: Marca.Assinatura } = {}
local function largaOvo(m: Model)
	local a = ovos[m]
	if a then
		Marca.apaga(a)
		ovos[m] = nil
	end
end
local function poseOvo(b: Vida.Being, feet: CFrame, t: number)
	local cam = Workspace.CurrentCamera
	local longe = if cam then (feet.Position - cam.CFrame.Position).Magnitude else math.huge
	if b.state ~= "ground" or longe > Marca.LONGE then
		largaOvo(b.model)
		return
	end
	local a = ovos[b.model]
	if not a then
		local rx, rz, h = Vida.medida(b.model)
		a = Marca.novo(folder, tostring(b.model:GetAttribute("Rarity") or "comum"), math.max(rx, rz), h)
		ovos[b.model] = a
	end
	Marca.mover(a :: Marca.Assinatura, feet.Position, longe, t)
end
Aura._ovos = ovos

-- chamado por Vida a cada quadro que o Treco é desenhado
local none: { [Model]: boolean } = {}
local function pose(b: Vida.Being, feet: CFrame, moving: boolean, t: number)
	if b.kind == "egg" then
		poseOvo(b, feet, t)
		return
	end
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
		local poros, esc = Broto.doBicho(b.model, b.id)
		local rx, rz, h = Vida.medida(b.model)
		s = build(look, key, poros, esc, 1, Vector3.new(rx, h, rz), b.model)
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
		if s and (not e or not root or far or s.key ~= e.id or s.char ~= char) then
			wipe(s)
			people[p] = nil
			s = nil
		end
		if e and root and hum and not far then
			if not s then
				local poros, esc = Broto.daPessoa(char :: Model)
				s = build({ aura = e.aura, tex = Formas.get(e.forma), cor = e.cor, cor2 = e.cor2, rank = 4, k = 0.62 }, e.id, poros, esc, -1, Vector3.new(root.Size.X * 0.85, hum.HipHeight + root.Size.Y * 1.5, root.Size.Z * 1.1), char)
				s.char = char
				people[p] = s
			end
			local v = root.AssemblyLinearVelocity
			local olha = root.CFrame.LookVector
			place(s :: Set, CFrame.new(root.Position - Vector3.new(0, hum.HipHeight + root.Size.Y / 2, 0)) * CFrame.Angles(0, math.atan2(-olha.X, -olha.Z), 0), v.X * v.X + v.Z * v.Z > 9, t)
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
		for m, a in ovos do
			if not m.Parent or now - a.visto > 0.6 then
				largaOvo(m)
			end
		end
		for m, s in sets do
			if not m.Parent or s.key ~= tostring(m:GetAttribute("AuraExtra") or "") then
				drop(m)
			elseif now - s.seen > 0.6 then -- longe da câmera: descansa
				s.trail.Enabled = false
				if s.fio then
					s.fio.Enabled = false
				end
				if s.broto then
					Broto.mover(s.broto, now, Vector3.zero, 0, 0)
				end
				if s.veu then
					Veu.mover(s.veu, now, s.host.CFrame, Vector3.zero, 0, 0)
					s.forca = 0
				end
			end
		end
		-- a aura inteira só em quem está perto: no celular, muitas de uma vez pesam e enchem a tela
		local cam = Workspace.CurrentCamera
		if cam then
			local eye = cam.CFrame.Position
			local fila: { { s: Set, d: number } } = {}
			for _, grupo in { sets :: any, people :: any } do
				for _, s: Set in grupo do
					if s.veu then
						table.insert(fila, { s = s, d = (s.host.Position - eye).Magnitude - (if s.rank >= 5 then 25 else 0) })
					end
				end
			end
			table.sort(fila, function(a: { s: Set, d: number }, b: { s: Set, d: number })
				return a.d < b.d
			end)
			for i, f in fila do
				f.s.nivel = if i <= 4 and f.d < 70 then 1 elseif i <= 10 and f.d < 120 then 0.5 else 0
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

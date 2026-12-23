--!strict
-- O céu e o tempo vistos por quem joga. A hora e o tempo vêm de shared/Ceu (conta em cima da hora do
-- servidor): aqui só se desenha. Tudo acompanha a câmera e é reaproveitado, para não pesar no celular.
--   luz do dia, entardecer, noite com estrela, lua de queijo e estrela cadente
--   chuva que cai em risco, espirra no chão, faz roda na água e enche poça; some debaixo de telhado
--   raio com aviso no chão, clarão, galho, e o trovão que chega depois conforme a distância
--   vento que se enxerga (fiapo que dá volta no ar), folha, poeira, neve, brasa: cada região com o seu
--   arco-íris quando a chuva vai embora de dia

local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Sounds = require(ReplicatedStorage.Shared.Sounds)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local State = require(script.Parent.State)
local Vida = require(script.Parent.Vida)

local Clima = {}
Clima.sheltered = false
Clima.indoors = false -- quem liga é Casas
Clima.region = "quintal"

local rgb = Color3.fromRGB
local rng = Random.new()
local folder: Folder

local function lerp(a: number, b: number, k: number): number
	return a + (b - a) * k
end

local function hidden(name: string, size: Vector3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = size
	p.Parent = folder
	return p
end

local function seq(...: number): NumberSequence
	local v = { ... }
	local ks: { NumberSequenceKeypoint } = {}
	for i = 1, #v, 2 do
		table.insert(ks, NumberSequenceKeypoint.new(v[i], v[i + 1]))
	end
	return NumberSequence.new(ks)
end

------------------------------------------------------------------ luz
-- quatro luzes que se misturam: dia, dourado (nascer e pôr do sol), noite e tempo fechado
type Luz = { amb: Color3, out: Color3, bri: number, exp: number, air: Color3, decay: Color3, haze: number, dens: number, cloud: Color3, top: Color3 }
local DIA: Luz = { amb = rgb(110, 100, 120), out = rgb(150, 150, 170), bri = 3, exp = 0.15, air = rgb(190, 225, 255), decay = rgb(120, 170, 230), haze = 0.8, dens = 0.26, cloud = rgb(255, 255, 255), top = rgb(0, 0, 0) }
local OURO: Luz = { amb = rgb(122, 92, 104), out = rgb(176, 136, 134), bri = 2.7, exp = 0.12, air = rgb(255, 196, 140), decay = rgb(240, 110, 90), haze = 2, dens = 0.3, cloud = rgb(255, 196, 168), top = rgb(60, 26, 0) }
-- noite de história: azul e clara o bastante para brincar
local NOITE: Luz = { amb = rgb(66, 70, 118), out = rgb(96, 108, 172), bri = 1.6, exp = 0.42, air = rgb(74, 92, 168), decay = rgb(30, 36, 84), haze = 0.6, dens = 0.24, cloud = rgb(92, 104, 158), top = rgb(0, 0, 0) }
local FECHADO: Luz = { amb = rgb(86, 90, 112), out = rgb(120, 128, 148), bri = 1.3, exp = 0.2, air = rgb(150, 164, 184), decay = rgb(92, 104, 128), haze = 3, dens = 0.36, cloud = rgb(140, 146, 164), top = rgb(0, 0, 0) }
local mixed: Luz = table.clone(DIA)
local function blend(to: Luz, k: number)
	if k <= 0 then
		return
	end
	local m = mixed
	m.amb = m.amb:Lerp(to.amb, k)
	m.out = m.out:Lerp(to.out, k)
	m.air = m.air:Lerp(to.air, k)
	m.decay = m.decay:Lerp(to.decay, k)
	m.cloud = m.cloud:Lerp(to.cloud, k)
	m.top = m.top:Lerp(to.top, k)
	m.bri = lerp(m.bri, to.bri, k)
	m.exp = lerp(m.exp, to.exp, k)
	m.haze = lerp(m.haze, to.haze, k)
	m.dens = lerp(m.dens, to.dens, k)
end

local atm: Atmosphere?
local clouds: Clouds?
local flash = 0 -- clarão do raio, desce sozinho

local function light(t: number, mix: Ceu.Mistura)
	local h = Ceu.hour(t)
	local dark = Ceu.dark(t)
	for k, v in DIA :: any do
		(mixed :: any)[k] = v
	end
	local gold = math.max(1 - math.abs(h - 17.8) / 1.3, 1 - math.abs(h - 6.4) / 1.2, 0)
	blend(OURO, gold * (1 - mix.nuvem * 0.6))
	blend(FECHADO, math.max(mix.chuva * 0.85, (mix.nuvem - 0.6) * 0.8) * (1 - dark * 0.6))
	blend(NOITE, dark)
	local m = mixed
	Lighting.ClockTime = h
	Lighting.Ambient = m.amb
	Lighting.OutdoorAmbient = m.out:Lerp(rgb(214, 224, 255), flash * 0.8)
	Lighting.Brightness = m.bri + flash * 2.5
	Lighting.ExposureCompensation = m.exp + flash * 0.75
	Lighting.ColorShift_Top = m.top
	local a = atm
	if a then
		a.Color = m.air
		a.Decay = m.decay
		a.Haze = m.haze
		a.Density = m.dens
		a.Glare = 0.3 + gold * 0.5
	end
	local c = clouds
	if c then
		c.Cover = lerp(0.42, 0.86, mix.nuvem)
		c.Density = lerp(0.4, 0.85, mix.nuvem)
		c.Color = m.cloud:Lerp(rgb(255, 255, 255), flash)
	end
end

------------------------------------------------------------------ chuva
local rainBox: Part
local rainFall: ParticleEmitter
local rainFar: ParticleEmitter
type Drop = { at: Attachment, crown: ParticleEmitter, ring: ParticleEmitter, steam: ParticleEmitter, hail: ParticleEmitter }
local drops: { Drop } = {}
local dropN = 0
local dropAcc = 0
local under = RaycastParams.new()
under.FilterType = Enum.RaycastFilterType.Exclude

local function buildRain()
	rainBox = hidden("Chuva", Vector3.new(74, 1, 74))
	local function fall(size: number, alpha: number): ParticleEmitter
		local e = Instance.new("ParticleEmitter")
		e.Texture = Formas.get("pingo")
		e.Orientation = Enum.ParticleOrientation.VelocityParallel
		e.EmissionDirection = Enum.NormalId.Bottom
		e.Speed = NumberRange.new(78, 96)
		e.Lifetime = NumberRange.new(0.42, 0.52)
		e.Size = NumberSequence.new(size)
		e.Transparency = NumberSequence.new(alpha)
		e.Color = ColorSequence.new(rgb(206, 226, 255))
		e.LightInfluence = 0.5
		e.LightEmission = 0.2
		e.SpreadAngle = Vector2.new(2, 2)
		e.Enabled = false
		e.Parent = rainBox
		return e
	end
	rainFall = fall(3.4, 0.25)
	rainFar = fall(6.5, 0.6) -- risco comprido e apagado: dá profundidade com poucas partículas
	for i = 1, 12 do
		local at = Instance.new("Attachment")
		at.Parent = Workspace.Terrain
		at.Name = "Respingo" .. i
		local c = Instance.new("ParticleEmitter")
		c.Texture = Formas.get("respingo")
		c.Color = ColorSequence.new(rgb(214, 234, 255))
		c.Size = seq(0, 0.3, 0.4, 1.3, 1, 0.9)
		c.Transparency = seq(0, 0.1, 0.5, 0.3, 1, 1)
		c.Lifetime = NumberRange.new(0.2, 0.28)
		c.Speed = NumberRange.new(1.5, 2)
		c.Enabled = false
		c.Parent = at
		local r = Instance.new("ParticleEmitter")
		r.Texture = Formas.get("anel")
		r.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		r.Color = ColorSequence.new(rgb(224, 240, 255))
		r.Size = NumberSequence.new(0.2, 2.4)
		r.Transparency = NumberSequence.new(0.25, 1)
		r.Lifetime = NumberRange.new(0.5, 0.7)
		r.Speed = NumberRange.new(0.02, 0.02)
		r.SpreadAngle = Vector2.zero
		r.Enabled = false
		r.Parent = at
		local v = Instance.new("ParticleEmitter")
		v.Texture = Formas.get("fumaca")
		v.Color = ColorSequence.new(rgb(255, 246, 236))
		v.Size = NumberSequence.new(0.6, 3.6)
		v.Transparency = seq(0, 0.4, 1, 1)
		v.Lifetime = NumberRange.new(0.9, 1.5)
		v.Speed = NumberRange.new(4, 7)
		v.RotSpeed = NumberRange.new(-60, 60)
		v.Enabled = false
		v.Parent = at
		local h = Instance.new("ParticleEmitter")
		h.Texture = Formas.get("bolha")
		h.Color = ColorSequence.new(rgb(240, 248, 255))
		h.LightEmission = 0.4
		h.Size = NumberSequence.new(0.5, 0.35)
		h.Lifetime = NumberRange.new(0.5, 0.62)
		h.Speed = NumberRange.new(8, 13)
		h.SpreadAngle = Vector2.new(38, 38)
		h.Acceleration = Vector3.new(0, -42, 0)
		h.Enabled = false
		h.Parent = at
		table.insert(drops, { at = at, crown = c, ring = r, steam = v, hail = h })
	end
end

-- uma gota encontra o chão de verdade: telha, folha, água, estrada
local function splash(eye: Vector3, look: Vector3)
	local ahead = Vector3.new(look.X, 0, look.Z)
	ahead = if ahead.Magnitude > 0.1 then ahead.Unit * 15 else Vector3.zero
	local a, d = rng:NextNumber(0, 6.283), 27 * math.sqrt(rng:NextNumber())
	local from = eye + ahead + Vector3.new(math.cos(a) * d, 34, math.sin(a) * d)
	local hit = Workspace:Raycast(from, Vector3.new(0, -90, 0), under)
	if not hit then
		return
	end
	dropN = dropN % #drops + 1
	local s = drops[dropN]
	s.at.WorldPosition = hit.Position + Vector3.new(0, 0.12, 0)
	if hit.Material == Enum.Material.Water then
		s.ring:Emit(1)
	elseif Clima.region == "panelao" then
		s.steam:Emit(1) -- no chão quente a gota chia e vira vapor
	elseif Clima.region == "serra" then
		s.hail:Emit(1) -- lá no alto cai granizo, que quica
	elseif hit.Normal.Y > 0.75 then
		s.crown:Emit(1)
		if rng:NextNumber() < 0.4 then
			s.ring:Emit(1)
		end
	end
end

------------------------------------------------------------------ poças: nascem na chuva e secam depois
type Poca = { part: Part, at: Vector3, size: number, wet: number }
Clima.pocas = {} :: { Poca }
local function buildPuddles()
	for i = 1, 14 do
		local p = hidden("Poca", Vector3.new(0.1, 1, 1))
		p.Shape = Enum.PartType.Cylinder
		p.Material = Enum.Material.Glass
		p.Color = rgb(120, 156, 186)
		p.Reflectance = 0.28
		table.insert(Clima.pocas, { part = p, at = Vector3.new(0, -9999, 0), size = 0, wet = 0 })
		local _ = i
	end
end
local pocaTurn = 0
local function puddles(eye: Vector3, rain: number, dt: number)
	-- a cada passo cuida de uma poça só: se ficou longe, muda para um canto plano perto de você
	pocaTurn = pocaTurn % #Clima.pocas + 1
	local one = Clima.pocas[pocaTurn]
	if rain > 0.3 and ((one.at - eye) * Vector3.new(1, 0, 1)).Magnitude > 95 then
		for _ = 1, 4 do
			local a, d = rng:NextNumber(0, 6.283), rng:NextNumber(14, 82)
			local x, z = eye.X + math.cos(a) * d, eye.Z + math.sin(a) * d
			local hit = Workspace:Raycast(Vector3.new(x, eye.Y + 50, z), Vector3.new(0, -140, 0), under)
			if hit and hit.Instance == Workspace.Terrain and hit.Material ~= Enum.Material.Water and hit.Normal.Y > 0.985 then
				one.at = hit.Position
				one.size = rng:NextNumber(4, 9)
				one.wet = 0
				one.part.CFrame = CFrame.lookAlong(hit.Position + hit.Normal * 0.02, hit.Normal) * CFrame.Angles(0, math.rad(90), 0)
				break
			end
		end
	end
	for _, q in Clima.pocas do
		if q.size > 0 then
			local want = if rain > 0.2 then 1 else 0
			local was = q.wet
			q.wet = math.clamp(q.wet + (if want == 1 then dt / 22 else -dt / 45), 0, 1)
			if q.wet ~= was then
				local s = q.size * (0.25 + 0.75 * math.sqrt(q.wet))
				q.part.Size = Vector3.new(0.08, s, s)
				q.part.Transparency = 1 - 0.62 * math.min(1, q.wet * 3)
			end
			if q.wet <= 0 and want == 0 then
				q.size = 0
				q.at = Vector3.new(0, -9999, 0)
				q.part.Transparency = 1
			end
		end
	end
end

------------------------------------------------------------------ o que o vento carrega em cada região
type Carga = { f: string, c1: Color3, c2: Color3, size: number, rate: number, windy: number, life: number, up: number, spin: number, calm: boolean? }
local CARGA: { [string]: { Carga } } = {
	quintal = { { f = "folha", c1 = rgb(150, 196, 78), c2 = rgb(226, 190, 70), size = 0.55, rate = 1, windy = 9, life = 5, up = -1.4, spin = 160 } },
	feira = { { f = "folha", c1 = rgb(255, 150, 80), c2 = rgb(150, 196, 78), size = 0.6, rate = 1.5, windy = 10, life = 5, up = -1.4, spin = 160 } },
	mata = {
		{ f = "folha", c1 = rgb(70, 140, 70), c2 = rgb(190, 170, 60), size = 0.7, rate = 4, windy = 14, life = 6, up = -1.6, spin = 130 },
		{ f = "fumaca", c1 = rgb(206, 232, 214), c2 = rgb(170, 206, 190), size = 13, rate = 1.4, windy = 1, life = 9, up = 0.1, spin = 6, calm = true },
	},
	igarape = {
		{ f = "pena", c1 = rgb(255, 255, 255), c2 = rgb(160, 230, 220), size = 0.55, rate = 1, windy = 6, life = 6, up = -0.8, spin = 90 },
		{ f = "fumaca", c1 = rgb(214, 246, 240), c2 = rgb(180, 226, 220), size = 11, rate = 1.2, windy = 0, life = 8, up = 0.1, spin = 5, calm = true },
	},
	serra = {
		{ f = "fumaca", c1 = rgb(232, 230, 250), c2 = rgb(200, 198, 230), size = 16, rate = 2, windy = 2, life = 9, up = 0.2, spin = 5, calm = true },
		{ f = "semente", c1 = rgb(250, 244, 226), c2 = rgb(226, 206, 250), size = 0.45, rate = 2, windy = 12, life = 5, up = -0.6, spin = 120 },
	},
	freezer = {
		{ f = "floco", c1 = rgb(255, 255, 255), c2 = rgb(200, 232, 255), size = 0.5, rate = 34, windy = 30, life = 6, up = -5, spin = 70 },
		{ f = "brilho", c1 = rgb(230, 246, 255), c2 = rgb(170, 220, 255), size = 0.3, rate = 6, windy = 4, life = 4, up = -1, spin = 0 },
	},
	panelao = {
		{ f = "brasa", c1 = rgb(255, 190, 70), c2 = rgb(255, 70, 30), size = 0.42, rate = 9, windy = 10, life = 5, up = 5, spin = 60 },
		{ f = "fumaca", c1 = rgb(255, 224, 206), c2 = rgb(214, 150, 130), size = 9, rate = 1.6, windy = 2, life = 8, up = 1.6, spin = 8, calm = true },
	},
	sertao = {
		{ f = "fumaca", c1 = rgb(236, 176, 122), c2 = rgb(206, 128, 84), size = 9, rate = 1.6, windy = 7, life = 6, up = 0.2, spin = 14, calm = true },
		{ f = "semente", c1 = rgb(214, 150, 92), c2 = rgb(150, 92, 60), size = 0.4, rate = 2, windy = 16, life = 4, up = -0.6, spin = 200 },
	},
	milharal = {
		{ f = "semente", c1 = rgb(255, 224, 120), c2 = rgb(232, 180, 70), size = 0.5, rate = 4, windy = 16, life = 5, up = -0.9, spin = 170 },
		{ f = "folha", c1 = rgb(220, 196, 110), c2 = rgb(180, 150, 70), size = 0.8, rate = 1, windy = 7, life = 5, up = -1.6, spin = 180 },
	},
}
local windBox: Part
local carry: { ParticleEmitter } = {}
local carryNow: { Carga } = {}
local function buildWind()
	windBox = hidden("Vento", Vector3.new(80, 24, 80))
	for _ = 1, 2 do
		local e = Instance.new("ParticleEmitter")
		e.Shape = Enum.ParticleEmitterShape.Box
		e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward
		e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		e.SpreadAngle = Vector2.new(180, 180)
		e.LightInfluence = 0.8
		e.Enabled = false
		e.Parent = windBox
		table.insert(carry, e)
	end
end
local function dress(region: string)
	carryNow = CARGA[region] or CARGA.quintal
	for i, e in carry do
		local c = carryNow[i]
		if c then
			e.Texture = Formas.get(c.f)
			e.Color = ColorSequence.new(c.c1, c.c2)
			e.Size = seq(0, c.size * 0.5, 0.2, c.size, 0.8, c.size, 1, c.size * 0.4)
			e.Transparency = if c.calm then seq(0, 1, 0.3, 0.86, 0.7, 0.86, 1, 1) else seq(0, 1, 0.12, 0.05, 0.85, 0.1, 1, 1)
			e.Lifetime = NumberRange.new(c.life * 0.7, c.life)
			e.Speed = NumberRange.new(0.3, 1.6)
			e.RotSpeed = NumberRange.new(-c.spin, c.spin)
			e.Rotation = NumberRange.new(0, 360)
			e.LightEmission = if c.f == "brasa" or c.f == "brilho" then 1 else 0.1
			e.LightInfluence = if c.f == "brasa" or c.f == "brilho" then 0 else 0.8
		else
			e.Enabled = false
		end
	end
end
local WINDDIR = Vector3.new(0.86, 0, 0.5).Unit
Clima.windDir = WINDDIR

-- fiapo de vento: um risco branco que corre, dá uma volta no ar e some
type Fiapo = { a: Attachment, b: Attachment, trail: Trail, host: Part, t0: number, dur: number, from: Vector3, loop: number, on: boolean }
local wisps: { Fiapo } = {}
local wispAt = 0
local function buildWisps()
	for i = 1, 3 do
		local host = hidden("Fiapo" .. i, Vector3.one * 0.2)
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position = Vector3.new(0, 0.16, 0)
		b.Position = Vector3.new(0, -0.16, 0)
		a.Parent = host
		b.Parent = host
		local tr = Instance.new("Trail")
		tr.Attachment0 = a
		tr.Attachment1 = b
		tr.Lifetime = 0.7
		tr.FaceCamera = true
		tr.LightEmission = 0.4
		tr.Color = ColorSequence.new(rgb(255, 255, 255))
		tr.Transparency = seq(0, 0.45, 0.5, 0.6, 1, 1)
		tr.WidthScale = seq(0, 0.2, 0.3, 1, 1, 0)
		tr.Enabled = false
		tr.Parent = host
		table.insert(wisps, { a = a, b = b, trail = tr, host = host, t0 = 0, dur = 1, from = Vector3.zero, loop = 0, on = false })
	end
end
local function stepWisps(t: number, eye: Vector3, look: Vector3, wind: number)
	if t > wispAt then
		wispAt = t + rng:NextNumber(0.5, 1.6) / math.max(0.12, wind)
		for _, w in wisps do
			if not w.on then
				local side = Vector3.new(-look.Z, 0, look.X)
				w.from = eye + look * rng:NextNumber(16, 42) + side * rng:NextNumber(-20, 20) - WINDDIR * 26 + Vector3.new(0, rng:NextNumber(-3, 9), 0)
				w.t0 = t
				w.dur = 2.1 - wind * 0.7
				w.loop = if rng:NextNumber() < 0.6 then rng:NextNumber(0.35, 0.6) else 9
				w.on = true
				w.host.CFrame = CFrame.new(w.from)
				w.trail:Clear()
				w.trail.Enabled = true
				break
			end
		end
	end
	for _, w in wisps do
		if w.on then
			local u = (t - w.t0) / w.dur
			if u > 1 then
				w.trail.Enabled = false
				if u > 1.4 then
					w.on = false
				end
			else
				local p = w.from + WINDDIR * (56 * u) + Vector3.new(0, math.sin(u * 7) * 1.1, 0)
				local v = (u - w.loop) / 0.22
				if v > 0 and v < 1 then
					local an = v * 6.283
					p += WINDDIR * (math.sin(an) * 3 - 9 * v) + Vector3.new(0, (1 - math.cos(an)) * 2.6, 0)
				elseif v >= 1 then
					p -= WINDDIR * 9
				end
				w.host.CFrame = CFrame.new(p)
			end
		end
	end
end

------------------------------------------------------------------ noite: vaga-lume solto e estrela cadente
local glow: ParticleEmitter
local star: { host: Part, trail: Trail, t0: number, from: Vector3, dir: Vector3 }
local starAt = 0
local function buildNight()
	glow = Instance.new("ParticleEmitter")
	glow.Texture = Formas.get("brilho")
	glow.Color = ColorSequence.new(rgb(222, 255, 120))
	glow.LightEmission = 1
	glow.LightInfluence = 0
	glow.Shape = Enum.ParticleEmitterShape.Box
	glow.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	glow.SpreadAngle = Vector2.new(180, 180)
	-- pisca-pisca: acende, apaga, acende
	glow.Size = seq(0, 0, 0.12, 0.6, 0.3, 0.08, 0.5, 0.55, 0.7, 0.05, 0.86, 0.5, 1, 0)
	glow.Lifetime = NumberRange.new(4, 6)
	glow.Speed = NumberRange.new(0.6, 1.8)
	glow.Enabled = false
	glow.Parent = windBox
	local host = hidden("Cadente", Vector3.one)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0, 2.2, 0), Vector3.new(0, -2.2, 0)
	a.Parent, b.Parent = host, host
	local tr = Instance.new("Trail")
	tr.Attachment0, tr.Attachment1 = a, b
	tr.FaceCamera = true
	tr.Lifetime = 0.55
	tr.LightEmission = 1
	tr.LightInfluence = 0
	tr.Color = ColorSequence.new(rgb(255, 255, 255), rgb(150, 190, 255))
	tr.Transparency = NumberSequence.new(0, 1)
	tr.WidthScale = NumberSequence.new(1, 0)
	tr.Enabled = false
	tr.Parent = host
	star = { host = host, trail = tr, t0 = -9, from = Vector3.zero, dir = Vector3.xAxis }
end
local function stepStar(t: number, eye: Vector3, dark: number, cloudy: number)
	if t > starAt then
		starAt = t + rng:NextNumber(9, 26)
		if dark > 0.9 and cloudy < 0.7 then
			local a = rng:NextNumber(0, 6.283)
			star.from = eye + Vector3.new(math.cos(a) * 900, rng:NextNumber(420, 640), math.sin(a) * 900)
			star.dir = Vector3.new(-math.sin(a), -0.45, math.cos(a)).Unit
			star.t0 = t
			star.host.CFrame = CFrame.new(star.from)
			star.trail:Clear()
			star.trail.Enabled = true
		end
	end
	local u = t - star.t0
	if u < 0.9 then
		star.host.CFrame = CFrame.new(star.from + star.dir * u * 620)
	elseif star.trail.Enabled then
		star.trail.Enabled = false
	end
end

------------------------------------------------------------------ raio
type Bolt = { parts: { Part }, t0: number, n: number }
local bolt: Bolt
local mark: Part
local markLight: PointLight
local lastStrike = -1
local pending: Ceu.Raio? = nil
local SEG = 26
local function buildBolt()
	local parts: { Part } = {}
	for i = 1, SEG do
		local p = hidden("Raio" .. i, Vector3.one)
		p.Material = Enum.Material.Neon
		p.Color = if i % 5 == 0 then rgb(190, 220, 255) else rgb(255, 250, 214)
		table.insert(parts, p)
	end
	bolt = { parts = parts, t0 = -9, n = 0 }
	mark = hidden("AlvoRaio", Vector3.new(0.3, 14, 14))
	mark.Shape = Enum.PartType.Cylinder
	mark.Material = Enum.Material.Neon
	mark.Color = rgb(255, 226, 70)
	markLight = Instance.new("PointLight")
	markLight.Color = rgb(255, 236, 170)
	markLight.Range = 60
	markLight.Brightness = 0
	markLight.Parent = mark
end
local function stroke(p: Part, a: Vector3, b: Vector3, w: number)
	local d = (b - a).Magnitude
	p.Size = Vector3.new(w, w, d + w * 0.5)
	p.CFrame = CFrame.lookAt((a + b) / 2, b)
	p.Transparency = 0
end
-- desce quebrando; de dois nós saem galhos que não chegam ao chão
local function drawBolt(ground: Vector3, n: number)
	local r = Random.new(n * 31 + 7)
	local top = ground + Vector3.new(r:NextNumber(-70, 70), 330, r:NextNumber(-70, 70))
	local prev = top
	local i = 1
	local MAIN = 14
	for s = 1, MAIN do
		local u = s / MAIN
		local wob = (1 - u) * 26 + 6
		local p = if s == MAIN then ground else top:Lerp(ground, u) + Vector3.new(r:NextNumber(-wob, wob), r:NextNumber(-6, 6), r:NextNumber(-wob, wob))
		stroke(bolt.parts[i], prev, p, lerp(3.6, 1.8, u))
		i += 1
		if (s == 4 or s == 7) and i + 6 <= SEG + 1 then
			local dir = Vector3.new(r:NextNumber(-1, 1), -0.7, r:NextNumber(-1, 1)).Unit
			local q = p
			for g = 1, 6 do
				local w = q + dir * 22 + Vector3.new(r:NextNumber(-11, 11), r:NextNumber(-5, 5), r:NextNumber(-11, 11))
				stroke(bolt.parts[i], q, w, 1.7 - g * 0.22)
				i += 1
				q = w
			end
		end
		prev = p
	end
end
Clima.onStrike = nil :: ((Ceu.Raio, Vector3) -> ())?

local function stepStorm(t: number, eye: Vector3)
	local peak = Workspace:GetAttribute("Pico")
	local pk = if typeof(peak) == "Vector3" then peak else Vector3.new(-560, 150, 300)
	local n = Ceu.strikeIndex(t)
	if pending == nil then
		for k = n, n + 1 do
			if k > lastStrike then
				local s = Ceu.strike(k, pk)
				if s and s.t > t - 0.4 and s.t - t < 1.6 then
					local g = s.at
					if not s.pico then
						g = Vector3.new(g.X, math.max(Continente.height(g.X, g.Z), -1.6), g.Z)
					end
					pending = { t = s.t, at = g, pico = s.pico, n = s.n }
					break
				end
			end
		end
	end
	local now = os.clock()
	local s = pending
	if s then
		local left = s.t - t
		if left > 0 then
			-- aviso: anel que aperta no lugar onde vai cair
			local u = 1 - left / 1.6
			local w = 22 - 14 * u
			mark.Size = Vector3.new(0.3, w, w)
			mark.CFrame = CFrame.new(s.at + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90))
			mark.Transparency = 0.8 - 0.35 * u + 0.12 * math.sin(u * 60)
			markLight.Brightness = u * 2
		else
			pending = nil
			lastStrike = s.n
			mark.Transparency = 1
			drawBolt(s.at, s.n)
			bolt.t0 = now
			local d = (s.at - eye).Magnitude
			flash = math.clamp(1.25 - d / 1100, 0.3, 1)
			markLight.Brightness = 9
			if d < 260 then
				Fx.shapes(s.at + Vector3.new(0, 2, 0), "raio", rgb(255, 230, 80), 16, rgb(150, 220, 255))
				Fx.boom(s.at, rgb(255, 236, 140))
				Audio.at("Estalo", s.at, { volume = 1.3 }, 420)
				Shake.add(math.clamp(0.9 - d / 260, 0.1, 0.8))
			end
			-- o som anda devagar: conte os segundos e saiba a distância
			task.delay(math.min(d / 420, 2.6), function()
				if d < 330 then
					Audio.play("TrovaoPerto", { volume = 1.2 * math.clamp(1.2 - d / 420, 0.45, 1), stopAfter = 7 })
				else
					Audio.play("TrovaoLonge", { volume = 0.9, start = rng:NextNumber(0, 40), stopAfter = 7 })
				end
				Vida.startle(eye, 130)
			end)
			local cb = Clima.onStrike
			if cb then
				cb(s, s.at)
			end
		end
	end
	local age = now - bolt.t0
	if age < 0.7 then
		-- acende, falha, acende de novo e apaga
		local on = age < 0.09 or (age > 0.14 and age < 0.24) or (age > 0.29 and age < 0.36)
		local tr = if on then 0 elseif age < 0.36 then 0.7 else math.min(1, 0.4 + (age - 0.36) * 1.9)
		for _, p in bolt.parts do
			p.Transparency = tr
		end
		markLight.Brightness = 9 * (1 - age / 0.7)
	elseif bolt.n ~= 0 or bolt.parts[1].Transparency < 1 then
		for _, p in bolt.parts do
			p.Transparency = 1
		end
		if not pending then
			markLight.Brightness = 0
		end
	end
end

------------------------------------------------------------------ arco-íris
-- sete fitas de luz que se pintam de uma ponta à outra e encostam no chão de verdade. O servidor
-- escolhe as pontas (atributos ArcoA e ArcoB) e deixa prêmio na primeira.
local BANDS = { rgb(240, 60, 70), rgb(252, 140, 46), rgb(255, 222, 70), rgb(104, 208, 96), rgb(70, 184, 240), rgb(92, 106, 224), rgb(176, 88, 206) }
type Fita = { a: Attachment, b: Attachment, beam: Beam }
local bands: { Fita } = {}
local fountain: { ParticleEmitter } = {}
local bowHost: Part
local bowKey = Vector3.zero
local function buildBow()
	bowHost = hidden("ArcoIris", Vector3.one)
	for i, c in BANDS do
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Parent, b.Parent = bowHost, bowHost
		local m = Instance.new("Beam")
		m.Attachment0, m.Attachment1 = a, b
		m.Color = ColorSequence.new(c)
		m.LightEmission = 0.55
		m.LightInfluence = 0
		m.FaceCamera = true
		m.Segments = 48
		m.Width0, m.Width1 = 8.6, 8.6
		m.Transparency = NumberSequence.new(1)
		m.Enabled = false
		m.Parent = bowHost
		bands[i] = { a = a, b = b, beam = m }
	end
	for k = 1, 2 do
		local at = Instance.new("Attachment")
		at.Name = "Ponta" .. k
		at.Parent = bowHost
		local e = Instance.new("ParticleEmitter")
		e.Texture = Formas.get("estrela")
		local ks: { ColorSequenceKeypoint } = {}
		for i, c in BANDS do
			table.insert(ks, ColorSequenceKeypoint.new((i - 1) / (#BANDS - 1), c))
		end
		e.Color = ColorSequence.new(ks) -- cada estrela atravessa as sete cores antes de sumir
		e.LightEmission = 0.8
		e.LightInfluence = 0
		e.Size = seq(0, 0, 0.15, 1.5, 0.7, 1, 1, 0)
		e.Lifetime = NumberRange.new(1.6, 2.6)
		e.Speed = NumberRange.new(12, 24)
		e.SpreadAngle = Vector2.new(24, 24)
		e.Acceleration = Vector3.new(0, -13, 0)
		e.RotSpeed = NumberRange.new(-200, 200)
		e.Rate = 14
		e.Enabled = false
		e.Parent = at
		fountain[k] = e
	end
end
local function stepBow(t: number)
	local level = Ceu.bow(t)
	local a, b = Workspace:GetAttribute("ArcoA"), Workspace:GetAttribute("ArcoB")
	local on = level > 0 and typeof(a) == "Vector3" and typeof(b) == "Vector3"
	if on and typeof(a) == "Vector3" and typeof(b) == "Vector3" then
		if bowKey ~= a then
			bowKey = a
			local flat = ((b - a) * Vector3.new(1, 0, 1)).Unit
			local R = ((b - a) * Vector3.new(1, 0, 1)).Magnitude / 2
			for i, f in bands do
				local inset = (i - 1) * 8
				f.a.CFrame = CFrame.fromMatrix(a + flat * inset - Vector3.new(0, 2, 0), Vector3.yAxis, flat)
				f.b.CFrame = CFrame.fromMatrix(b - flat * inset - Vector3.new(0, 2, 0), -Vector3.yAxis, flat)
				f.beam.CurveSize0 = (R - inset) * 1.333
				f.beam.CurveSize1 = (R - inset) * 1.333
			end
			for k, at in { a + flat * 24, b - flat * 24 } do
				(fountain[k].Parent :: Attachment).CFrame = CFrame.new(at)
			end
		end
		for i, f in bands do
			-- a tinta avança com cada cor um tiquinho atrasada, e um brilho passeia por dentro
			local head = math.clamp(level * 1.25 - (i - 1) * 0.035, 0.03, 1)
			local glint = (t * 0.16 + i * 0.05) % 1.3
			local ks = { NumberSequenceKeypoint.new(0, 0.34) }
			if glint > 0.05 and glint < math.min(head, 0.98) - 0.06 then
				table.insert(ks, NumberSequenceKeypoint.new(glint - 0.04, 0.42))
				table.insert(ks, NumberSequenceKeypoint.new(glint, 0.08))
				table.insert(ks, NumberSequenceKeypoint.new(glint + 0.04, 0.42))
			end
			if head < 0.98 then
				table.insert(ks, NumberSequenceKeypoint.new(head - 0.01, 0.3))
				table.insert(ks, NumberSequenceKeypoint.new(head, 1))
				table.insert(ks, NumberSequenceKeypoint.new(1, 1))
			else
				table.insert(ks, NumberSequenceKeypoint.new(1, 0.34))
			end
			f.beam.Transparency = NumberSequence.new(ks)
			f.beam.Enabled = true
		end
		fountain[1].Enabled = true
		fountain[2].Enabled = level >= 0.9
	elseif bands[1].beam.Enabled then
		for _, f in bands do
			f.beam.Enabled = false
		end
		for _, e in fountain do
			e.Enabled = false
		end
		bowKey = Vector3.zero
	end
end

------------------------------------------------------------------ sons do lugar
local loops: { [string]: Sound } = {}
local muffle: EqualizerSoundEffect
local function buildSounds()
	local g = Instance.new("SoundGroup")
	g.Name = "Ambiente"
	g.Volume = 0.8
	g.Parent = SoundService
	muffle = Instance.new("EqualizerSoundEffect")
	muffle.HighGain, muffle.MidGain, muffle.LowGain = 0, 0, 0
	muffle.Parent = g
	for _, n in { "Chuva", "ChuvaTelhado", "VentoForte", "Grilos", "Passaros", "Sapos" } do
		local s = Instance.new("Sound")
		s.Name = n
		s.SoundId = (Sounds :: any)[n]
		s.Looped = true
		s.Volume = 0
		s.SoundGroup = g
		s.Parent = g
		loops[n] = s
	end
end
local function setLoop(n: string, v: number, dt: number)
	local s = loops[n]
	if not s then
		return
	end
	s.Volume += (v - s.Volume) * math.min(1, dt * 1.6)
	if s.Volume > 0.01 and not s.IsPlaying then
		s:Play()
	elseif s.Volume <= 0.01 and s.IsPlaying and v == 0 then
		s:Stop()
	end
end
local owlAt = 0
local wasWedding = false
local function sounds(dark: number, mix: Ceu.Mistura, dt: number)
	local r = Clima.region
	local wild = r ~= "freezer" and r ~= "panelao"
	local inside = Clima.sheltered
	setLoop("Chuva", if inside then 0 else mix.chuva * 0.55, dt)
	setLoop("ChuvaTelhado", if inside then mix.chuva * 0.6 else 0, dt)
	setLoop("VentoForte", (0.04 + 0.4 * math.max(0, mix.vento - 0.3)) * (if r == "serra" or r == "sertao" or r == "freezer" then 1.5 else 1), dt)
	setLoop("Grilos", if wild then dark * (1 - mix.chuva) * 0.3 else 0, dt)
	setLoop("Passaros", if wild then (1 - dark) * (1 - mix.chuva) * (if r == "mata" or r == "igarape" then 0.34 else 0.14) else 0, dt)
	setLoop("Sapos", if r == "igarape" or r == "mata" then math.max(dark, mix.chuva) * 0.32 else 0, dt)
	muffle.HighGain += ((if inside then -14 else 0) - muffle.HighGain) * math.min(1, dt * 4)
	local t = os.clock()
	if dark > 0.8 and wild and mix.chuva < 0.2 and t > owlAt then
		if owlAt > 0 then
			Audio.play("Coruja", { volume = 0.35, vary = 0.08 })
		end
		owlAt = t + rng:NextNumber(24, 60)
	end
	-- chuva com sol: "casamento de viúva". Os sinos tocam uma vez, quando ele começa
	local wed = Ceu.wedding(Ceu.now())
	if wed and not wasWedding and mix.chuva > 0.2 then
		wasWedding = true
		Audio.play("sinos_casamento", { volume = 0.7, vary = 0 })
	elseif not wed then
		wasWedding = false
	end
end

------------------------------------------------------------------ ligar
local slow = 0
local sky_: Sky? = nil
local mixNow: Ceu.Mistura = { chuva = 0, vento = 0.25, nuvem = 0.35, raio = 0 }

-- parte devagar: 8 vezes por segundo
local function tick(t: number, eye: Vector3, dt: number)
	mixNow = Ceu.mix(t)
	local dark = Ceu.dark(t)
	local _, _, root = State.character()
	local me = if root then root.Position else eye
	local region = Continente.at(me)
	if region ~= "" and region ~= Clima.region then
		Clima.region = region
		dress(region)
	end
	-- telhado, copa ou caverna em cima da cabeça?
	local char = root and root.Parent
	under.FilterDescendantsInstances = if char then { folder, char } else { folder }
	Clima.sheltered = Clima.indoors or Workspace:Raycast(me + Vector3.new(0, 2, 0), Vector3.new(0, 70, 0), under) ~= nil
	light(t, mixNow)
	local cold = Clima.region == "freezer" -- no freezer a chuva vira neve grossa
	local rain = if Clima.sheltered or cold then 0 else mixNow.chuva
	rainFall.Rate = 230 * rain
	rainFar.Rate = 70 * rain
	rainFall.Enabled = rain > 0.03
	rainFar.Enabled = rain > 0.03
	local lean = WINDDIR * (4 + 26 * mixNow.vento)
	rainFall.Acceleration = lean * 2
	rainFar.Acceleration = lean * 2
	local w = mixNow.vento
	Workspace.GlobalWind = WINDDIR * (3 + 26 * w)
	for i, e in carry do
		local c = carryNow[i]
		if c then
			local rate = c.rate + c.windy * w + (if cold and i == 1 then mixNow.chuva * 60 else 0)
			if mixNow.chuva > 0.3 and (c.f == "fumaca" or c.f == "semente") and not cold then
				rate *= 0.3 -- poeira assenta na chuva
			end
			e.Rate = if Clima.sheltered then rate * 0.15 else rate
			e.Enabled = true
			e.Acceleration = WINDDIR * (0.8 + 7 * w) + Vector3.new(0, c.up * 0.5, 0)
		end
	end
	local nice = Clima.region ~= "freezer" and Clima.region ~= "panelao"
	glow.Rate = if nice then 9 * dark * (1 - mixNow.chuva) else 0
	glow.Enabled = glow.Rate > 0.3
	stepBow(t)
	local sky = sky_
	if sky then
		-- o sol é desenho animado; a lua, um queijo que vai sumindo
		local sun = Formas.icon(Ceu.sun(t))
		if sky.SunTextureId ~= sun then
			sky.SunTextureId = sun
		end
		local moon = Formas.icon(`lua_{Ceu.moon(t)}`)
		if sky.MoonTextureId ~= moon then
			sky.MoonTextureId = moon
		end
	end
	puddles(me, if cold then 0 else mixNow.chuva, dt)
	sounds(dark, mixNow, dt)
end
Clima._tick = tick

local function frame(dt: number)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local t = Ceu.now()
	local eye = cam.CFrame.Position
	local look = cam.CFrame.LookVector
	slow += dt
	if slow > 0.125 then
		tick(t, eye, slow)
		slow = 0
	elseif flash > 0 then
		light(t, mixNow)
	end
	flash = if flash > 0.02 then flash * math.exp(-dt * 7) else 0
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = if flat.Magnitude > 0.05 then flat.Unit else Vector3.zAxis
	rainBox.CFrame = CFrame.new(eye + flat * 16 + Vector3.new(0, 24, 0) - WINDDIR * (4 + 8 * mixNow.vento))
	windBox.CFrame = CFrame.new(eye + flat * 26 + Vector3.new(0, 3, 0))
	if rainFall.Enabled then
		dropAcc += dt * 34 * mixNow.chuva
		while dropAcc >= 1 do
			dropAcc -= 1
			splash(eye, look)
		end
	end
	local now = os.clock()
	stepWisps(now, eye, look, if Clima.sheltered then 0.05 else mixNow.vento)
	stepStar(now, eye, Ceu.dark(t), mixNow.nuvem)
	stepStorm(t, eye)
end

function Clima.mix(): Ceu.Mistura
	return mixNow
end

function Clima.init()
	folder = Instance.new("Folder")
	folder.Name = "Clima"
	folder.Parent = Workspace
	buildRain()
	buildPuddles()
	buildWind()
	buildWisps()
	buildNight()
	buildBolt()
	buildBow()
	dress("quintal")
end

function Clima.start()
	buildSounds()
	atm = Lighting:FindFirstChildOfClass("Atmosphere")
	clouds = Workspace.Terrain:FindFirstChildOfClass("Clouds")
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if not sky then
		sky = Instance.new("Sky")
	end
	local s = sky :: Sky
	s.StarCount = 4200
	s.SunAngularSize = 17
	s.MoonAngularSize = 15
	s.Parent = Lighting
	sky_ = s
	-- carrega todas as caras antes, senão a troca pisca
	task.spawn(function()
		local list: { string } = {}
		for _, id in Formas.icons do
			table.insert(list, id)
		end
		pcall(function()
			ContentProvider:PreloadAsync(list :: any)
		end)
	end)
	RunService.PreRender:Connect(frame)
end

return Clima

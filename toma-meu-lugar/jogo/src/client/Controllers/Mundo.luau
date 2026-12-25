--!strict
-- O cenário se mexe e reage:
--   perigos (melancia, piranha, gelo, redemoinho, feijão) desenhados pela mesma conta do servidor;
--   folha balança, vitória-régia boia, bandeirinha tremula;
--   objeto socado chacoalha e solta o que tem dentro.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Perigos = require(ReplicatedStorage.Shared.Perigos)
local Relevo = require(ReplicatedStorage.Shared.Relevo)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)

local Mundo = {}

local folder: Folder
local FLIP = CFrame.Angles(0, math.pi, 0) -- o Roblox vira as malhas 180° ao importar

------------------------------------------------------------------ perigos
type Prop = { part: BasePart, center: Vector3, last: Vector3?, roll: number, mark: BasePart?, was: boolean, extra: ParticleEmitter? }
local shown: { [string]: Prop } = {}

local MOLDE: { [string]: string } = { melancia = "per_melancia", piranha = "per_piranha", gelo = "per_gelo", feijao = "per_feijao" }

local function ghost(p: BasePart)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
end

local function make(d: Perigos.Perigo): Prop?
	local part: BasePart
	local center = Vector3.zero
	if d.kind == "redemoinho" then
		local p = Instance.new("Part")
		p.Size = Vector3.new(1, 1, 1)
		p.Transparency = 1
		part = p
		ghost(part)
		part.Parent = folder
		-- funil: três andares de vento, cada um mais largo
		for i = 0, 2 do
			local att = Instance.new("Attachment")
			att.Position = Vector3.new(0, -4 + i * 5, 0)
			att.Parent = part
			local e = Instance.new("ParticleEmitter")
			e.Texture = if i == 1 then Formas.get("vento") else Formas.get("fumaca")
			e.Color = ColorSequence.new(if i == 1 then Color3.fromRGB(255, 240, 210) else Color3.fromRGB(214, 142, 92))
			e.Size = NumberSequence.new(3 + i * 2.6, 5 + i * 3)
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.3), NumberSequenceKeypoint.new(1, 1) })
			e.Lifetime = NumberRange.new(0.5, 0.9)
			e.Rate = 26
			e.Speed = NumberRange.new(3, 7)
			e.RotSpeed = NumberRange.new(420, 620)
			e.SpreadAngle = Vector2.new(12, 12)
			e.Parent = att
		end
		return { part = part, center = center, last = nil, roll = 0, mark = nil, was = false, extra = nil }
	end
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild(MOLDE[d.kind] or "")
	if not src or not src:IsA("BasePart") then
		return nil
	end
	part = src:Clone()
	ghost(part)
	part.CastShadow = true
	local mark: BasePart? = nil
	if d.kind == "feijao" then
		-- sombra que aperta: dá tempo de sair de baixo
		local m = Instance.new("Part")
		m.Shape = Enum.PartType.Cylinder
		m.Material = Enum.Material.Neon
		m.Color = Color3.fromRGB(255, 70, 40)
		m.CastShadow = false
		ghost(m)
		m.Parent = folder
		mark = m
	end
	part.Parent = folder
	return { part = part, center = center, last = nil, roll = 0, mark = mark, was = false, extra = nil }
end

local function clearHazards()
	for k, p in shown do
		p.part:Destroy()
		if p.mark then
			p.mark:Destroy()
		end
		shown[k] = nil
	end
end

local current = ""
local function drawHazards(eye: Vector3)
	-- a ilha mais próxima de quem olha
	local best, bd = nil :: Ilhas.Ilha?, 260
	for _, i in Ilhas.List do
		local d = (Ilhas.center(i) - eye).Magnitude
		if d < bd then
			best, bd = i, d
		end
	end
	local id = if best then best.id else ""
	if id ~= current then
		clearHazards()
		current = id
	end
	if not best then
		return
	end
	local frame = Ilhas.frame(best)
	for _, d in Perigos.at(id, Workspace:GetServerTimeNow()) do
		local p = shown[d.key]
		if not p then
			local made = make(d)
			if not made then
				continue
			end
			shown[d.key] = made
			p = made
		end
		local pr = p :: Prop
		local w = frame:PointToWorldSpace(d.pos)
		local prev = pr.last or w
		local move = w - prev
		if move.Magnitude > 30 then
			move = Vector3.zero -- voltou ao começo do ciclo
		end
		pr.last = w
		if d.kind == "melancia" then
			pr.roll += move.Magnitude / 3.4
			pr.part.CFrame = CFrame.new(w) * frame.Rotation * CFrame.Angles(-pr.roll, 0, 0)
			pr.part.Transparency = if d.live then 0 else 1
			if pr.was ~= d.live and d.live then
				Audio.at("bate_fruta", w, { volume = 0.9, pitch = 0.7 }, 90)
			end
		elseif d.kind == "piranha" then
			pr.part.Transparency = if d.live then 0 else 1
			local dir = frame:VectorToWorldSpace(d.push * Vector3.new(1, 0, 1))
			local rise = math.cos(math.clamp(d.u / 0.42, 0, 1) * math.pi)
			pr.part.CFrame = CFrame.lookAt(w, w + dir + Vector3.new(0, rise * 1.3, 0)) * CFrame.Angles(0, 0, math.sin(d.u * 60) * 0.3) * FLIP
			if pr.was ~= d.live then
				Fx.splash(Vector3.new(w.X, frame.Position.Y + Relevo.WATER, w.Z), 1)
			end
		elseif d.kind == "gelo" then
			local lean = frame:VectorToObjectSpace(move) * 0.12
			pr.part.CFrame = CFrame.new(w) * frame.Rotation * CFrame.Angles(math.clamp(lean.Z, -0.2, 0.2), math.sin(d.u * 6.28) * 0.5, math.clamp(-lean.X, -0.2, 0.2)) * FLIP
		elseif d.kind == "redemoinho" then
			pr.part.CFrame = CFrame.new(w) * CFrame.Angles(0.12 * math.sin(d.u * 6.28), 0, 0.12 * math.cos(d.u * 6.28))
		elseif d.kind == "feijao" then
			pr.roll += 0.16
			local fall = d.u
			pr.part.Transparency = math.clamp((fall - 1.2) / 0.35, 0, 1)
			pr.part.CFrame = CFrame.new(w) * CFrame.Angles(if fall < 1 then pr.roll else 0, pr.roll * 0.4, 0) * FLIP
			local m = pr.mark
			if m and d.mark then
				local g = frame:PointToWorldSpace(d.mark)
				local r = 14 - 5 * math.clamp(fall, 0, 1)
				m.Size = Vector3.new(0.2, r, r)
				m.CFrame = CFrame.new(g + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.rad(90))
				m.Transparency = if fall < 1 then 0.75 - 0.4 * fall + 0.1 * math.sin(fall * 40) else 1
			end
			if fall >= 1 and not pr.was then
				Fx.boom(w, Color3.fromRGB(255, 120, 40))
			end
			pr.was = fall >= 1
			continue
		end
		pr.was = d.live
	end
end

------------------------------------------------------------------ balanço
type Bob = { part: BasePart, base: CFrame, kind: string, phase: number, foot: CFrame, gain: number, r: number, abre: number, soft: boolean, para: Vector3? }
type Flag = { part: BasePart, base: CFrame, phase: number, alto: number? }
type Spin = { part: BasePart, base: CFrame, speed: number, turn: number }
type Lamp = { part: BasePart, light: Light?, flies: ParticleEmitter?, on: boolean }
local bobs: { Bob } = {}
local flags: { Flag } = {}
local spins: { Spin } = {}
local lamps: { Lamp } = {}
-- manga e cipó: pêndulo com peso. Vento, soco e gente passando empurram; a manga madura cai.
type Pendant = { part: BasePart, pivot: Vector3, rel: CFrame, len: number, kind: string, ax: number, az: number, vx: number, vz: number, fall: number, drop: Vector3, vy: number, full: Vector3 }
local pendants: { Pendant } = {}
local nearPend: { Pendant } = {}
local scare: { part: BasePart, base: CFrame }? = nil
local bobOf: { [BasePart]: Bob } = {}
-- só quem está perto da câmera se mexe; a lista é refeita duas vezes por segundo
local nearBobs: { Bob } = {}
local nearFlags: { Flag } = {}
local nearAt = 0
local andarilhos: { BasePart } = {}
local pes: { Vector3 } = {}

local function lampOf(d: BasePart): Lamp
	local light = d:FindFirstChildWhichIsA("Light", true)
	local flies: ParticleEmitter? = nil
	if d.Name == "potevagalume" then
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(206, 255, 110)
		l.Range = 22
		l.Brightness = 1.8
		l.Parent = d
		light = l
		local e = Instance.new("ParticleEmitter")
		e.Texture = Formas.get("brilho")
		e.Color = ColorSequence.new(Color3.fromRGB(214, 255, 120))
		e.LightEmission = 1
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.2, 0.7), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(0.75, 0.7), NumberSequenceKeypoint.new(1, 0) })
		e.Lifetime = NumberRange.new(2.4, 4)
		e.Rate = 5
		e.Speed = NumberRange.new(1, 2.4)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Acceleration = Vector3.new(0, 0.5, 0)
		e.Enabled = false
		e.Parent = d
		flies = e
	end
	if light then
		light.Enabled = false
	end
	return { part = d, light = light, flies = flies, on = false }
end

local seen: { [Instance]: boolean } = {}
local function collect(d: Instance)
	if not d:IsA("BasePart") or seen[d] then
		return
	end
	local k = d:GetAttribute("Bob")
	local g = d:GetAttribute("Gira")
	local hung = d:GetAttribute("Pende")
	if typeof(hung) == "string" then
		local top = d:GetAttribute("Preso")
		if typeof(top) ~= "Vector3" then
			return
		end
		table.insert(pendants, {
			part = d, pivot = top, rel = CFrame.new(top):ToObjectSpace(d.CFrame), len = d.Size.Y, kind = hung,
			ax = 0, az = 0, vx = 0, vz = 0, fall = 0, drop = Vector3.zero, vy = 0, full = d.Size,
		})
	elseif typeof(k) == "string" then
		local cf = d.CFrame
		-- planta alta e fina dobra mais que moita
		-- árvore grande só respira: o tronco é pesado
		local gain = if k == "copa" then 0.2 else math.clamp(d.Size.Y / math.max(2, math.max(d.Size.X, d.Size.Z)), 0.5, 1.5)
		local b: Bob = { part = d, base = cf, kind = k, phase = cf.X * 0.045 + cf.Z * 0.03, foot = CFrame.new(cf.X, cf.Y - d.Size.Y / 2, cf.Z), gain = gain, r = math.max(d.Size.X, d.Size.Z) * 0.5, abre = 0, soft = not d.CanCollide and k == "folha" }
		bobOf[d] = b
		table.insert(bobs, b)
	elseif typeof(g) == "number" then
		table.insert(spins, { part = d, base = d.CFrame, speed = g, turn = 0 })
	elseif d:GetAttribute("Bandeira") then
		table.insert(flags, { part = d, base = d.CFrame, phase = (d.Position.X + d.Position.Z) * 0.35 })
	elseif d:GetAttribute("Estandarte") then -- pano pendurado: balança pela barra de cima
		table.insert(flags, { part = d, base = d.CFrame, phase = (d.Position.X + d.Position.Z) * 0.35, alto = d:GetAttribute("Estandarte") :: number })
	elseif d:GetAttribute("Noite") then
		table.insert(lamps, lampOf(d))
	elseif d:GetAttribute("Espantalho") then
		scare = { part = d, base = d.CFrame }
	else
		return
	end
	seen[d] = true
end

local function refreshNear(eye: Vector3)
	table.clear(nearBobs)
	table.clear(nearFlags)
	table.clear(nearPend)
	table.clear(andarilhos)
	for _, pl in Players:GetPlayers() do
		local r = pl.Character and (pl.Character :: Model):FindFirstChild("HumanoidRootPart")
		if r and r:IsA("BasePart") and (r.Position - eye).Magnitude < 90 then
			table.insert(andarilhos, r)
		end
	end
	local bichos = Workspace:FindFirstChild("Companheiros")
	if bichos then
		for _, m in bichos:GetChildren() do
			local r = if m:IsA("Model") then m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart") else nil
			if r and (r.Position - eye).Magnitude < 90 then
				table.insert(andarilhos, r)
			end
		end
	end
	for _, p in pendants do
		if (p.pivot - eye).Magnitude < 110 or p.fall > 0 then
			table.insert(nearPend, p)
		end
	end
	for _, b in bobs do
		if (b.base.Position - eye).Magnitude < 210 then
			table.insert(nearBobs, b)
		end
	end
	for _, f in flags do
		if (f.base.Position - eye).Magnitude < 130 then
			table.insert(nearFlags, f)
		end
	end
	local dark = Ceu.dark(Ceu.now()) > 0.35
	for _, l in lamps do
		local on = dark and (l.part.Position - eye).Magnitude < 190
		if l.light then
			-- de cara no lampião a luz não lava a tela: baixa até um terço
			local cheia = (l.light:GetAttribute("Cheia") :: number?) or l.light.Brightness
			l.light:SetAttribute("Cheia", cheia)
			l.light.Brightness = cheia * math.clamp(((l.part.Position - eye).Magnitude - 4) / 18, 0.33, 1)
		end
		if on ~= l.on then
			l.on = on
			if l.light then
				l.light.Enabled = on
			end
			if l.flies then
				l.flies.Enabled = on
			end
		end
	end
	-- o espantalho só se mexe quando você NÃO está olhando
	local e = scare
	local cam = Workspace.CurrentCamera
	if e and cam then
		local to = eye - e.base.Position
		if to.Magnitude < 170 then
			local _, onScreen = cam:WorldToViewportPoint(e.base.Position)
			if not onScreen then
				local yaw = math.atan2(-to.X, -to.Z)
				local _, now, _ = e.base:ToOrientation()
				e.part.CFrame = CFrame.new(e.base.Position) * CFrame.Angles(0, yaw - now, 0) * e.base.Rotation
			end
		end
	end
end

-- o vento atravessa o mapa em ondas: a rajada chega primeiro de um lado
Mundo.wind = 0.25
-- histórico da rajada: quem está adiante no caminho do vento a sente depois, e dá para VER ela passando
local TRAIL = 180
local past: { number } = table.create(TRAIL, 0)
local pastAt = 0
local pastAcc = 0
local windward = Vector3.new(0.86, 0, 0.5).Unit
local function gustAt(late: number): number
	local i = math.clamp(math.floor(late * 30), 0, TRAIL - 1)
	return past[(pastAt - i - 1) % TRAIL + 1]
end
local function swingPendants(t: number, dt: number, eye: Vector3)
	local h = math.min(dt, 1 / 30)
	local char = Players.LocalPlayer and Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local me = if root and root:IsA("BasePart") then root else nil
	for i, p in nearPend do
		if Mundo.presos[p.part] then
			continue -- levou soco: quem balança agora é o Mexe
		end
		if p.fall > 0 then
			-- já caiu (quem desenha a queda é o Mexe): espera e nasce outra no lugar
			p.fall += h
			if p.fall > 22 then
				local g = math.min(1, (p.fall - 22) / 2)
				p.part.Size = p.full * math.max(0.02, g * (1 + 0.25 * math.sin(g * math.pi)))
				p.part.CFrame = CFrame.new(p.pivot) * CFrame.new(p.rel.Position * g) * p.rel.Rotation
				if g >= 1 then
					p.part.Size = p.full
					p.fall, p.ax, p.az, p.vx, p.vz, p.vy = 0, 0, 0, 0, 0, 0
				end
			end
			continue
		end
		local late = math.clamp(((p.pivot - eye):Dot(windward) + 90) / 55, 0, 5.9)
		local blow = gustAt(late) * (if p.kind == "cipo" then 5 elseif p.kind == "inquilino" then 3 else 7) + 1.7 * math.sin(t * 1.3 + i * 1.7)
		if me then
			local d = p.pivot - Vector3.new(0, p.len * 0.7, 0) - me.Position
			if d.Magnitude < 3.4 then
				local v = me.AssemblyLinearVelocity
				p.vx += v.Z * h * 1.4
				p.vz -= v.X * h * 1.4
			end
		end
		local k = 42 / math.max(1.4, p.len) -- fio curto balança depressa, comprido balança devagar
		p.vx += (windward.Z * blow - p.ax * k - p.vx * 0.9) * h
		p.vz += (-windward.X * blow - p.az * k - p.vz * 0.9) * h
		p.ax = math.clamp(p.ax + p.vx * h, -1.1, 1.1)
		p.az = math.clamp(p.az + p.vz * h, -1.1, 1.1)
		p.part.CFrame = CFrame.new(p.pivot) * CFrame.Angles(-p.ax, 0, p.az) * p.rel
	end
end

-- a fruta que caiu saiu de algum galho: solta a que pende ali e devolve de onde ela partiu
function Mundo.colhe(tree: BasePart): Vector3
	local reach = math.max(tree.Size.X, tree.Size.Z) * 0.55
	for _, p in pendants do
		local d = p.pivot - tree.Position
		if p.kind == "fruta" and p.fall == 0 and Vector3.new(d.X, 0, d.Z).Magnitude < reach and math.abs(d.Y) < tree.Size.Y then
			p.fall, p.vy = 6.01, 0 -- brota outra no lugar daqui a pouco
			p.part.Size = p.full * 0.02
			return p.part.Position
		end
	end
	local a = math.random() * 6.28
	return tree.Position + Vector3.new(math.cos(a) * tree.Size.X * 0.24, tree.Size.Y * 0.12, math.sin(a) * tree.Size.Z * 0.24)
end

-- soco na árvore: tudo que pende dela chacoalha
local function shakeTree(tree: BasePart, from: Vector3)
	local reach = math.max(tree.Size.X, tree.Size.Z) * 0.62
	for _, p in pendants do
		local d = p.pivot - tree.Position
		if p.fall > 0 or Vector3.new(d.X, 0, d.Z).Magnitude > reach then
			continue
		end
		p.vx += (math.random() - 0.5) * 7
		p.vz += (math.random() - 0.5) * 7
	end
	Audio.at("galho", from, { volume = 0.7, vary = 0.1 }, 80)
	Fx.shapes(from + Vector3.new(0, tree.Size.Y * 0.35, 0), "folha", Color3.fromRGB(96, 168, 70), 14)
end

local frameNo = 0
local function sway(t: number, eye: Vector3, dt: number?)
	frameNo += 1
	if t - nearAt > 0.5 then
		nearAt = t
		Mundo.wind = Ceu.mix(Ceu.now()).vento
		refreshNear(eye)
	end
	local w = Mundo.wind
	pastAcc += dt or 1 / 60
	if pastAcc > 1 / 30 then
		pastAcc = 0
		pastAt = pastAt % TRAIL + 1
		past[pastAt] = Ceu.gust(Ceu.now()) * (0.3 + 0.7 * w)
	end
	local lean, shiver = 0.022 + 0.05 * w, 0.02 + 0.035 * w
	-- quem está andando no meio do mato agora (gente e bicho): a folhagem abre caminho
	table.clear(pes)
	for _, r in andarilhos do
		if r.Parent and #pes < 10 then
			table.insert(pes, r.Position)
		end
	end
	for i, b in nearBobs do
		if Mundo.presos[b.part] then
			continue
		end
		local far = (b.base.Position - eye).Magnitude > 80
		if far and (frameNo + i) % 3 ~= 0 then
			continue
		end
		local p = b.phase
		if b.kind == "folha" or b.kind == "copa" then
			local gust = 0.5 + 0.5 * math.sin(t * (0.7 + 0.5 * w) - p)
			gust *= gust
			local fine = math.sin(t * (2.1 + 2.4 * w) + p * 7)
			local late = math.clamp(((b.base.Position - eye):Dot(windward) + 90) / 55, 0, 5.9)
			local blow = gustAt(late)
			local a = (lean * gust + 0.13 * blow + shiver * (0.5 + blow) * fine) * b.gain
			local giro = CFrame.Angles(a * 0.6, 0, -a)
			if b.soft and not far then
				local ab, dir = 0, Vector3.xAxis
				for _, q in pes do
					local dx, dz = b.foot.X - q.X, b.foot.Z - q.Z
					local alcance = b.r + 1.6
					local dd = math.sqrt(dx * dx + dz * dz)
					if dd < alcance and math.abs(q.Y - b.foot.Y) < 8 and 1 - dd / alcance > ab then
						ab = 1 - dd / alcance
						dir = if dd > 0.05 then Vector3.new(dx / dd, 0, dz / dd) else dir
					end
				end
				if ab > 0.15 and b.abre < 0.05 then
					Audio.at("bate_planta", b.foot.Position, { volume = 0.22, pitch = 1.25, vary = 0.2 }, 45)
				end
				b.abre += (ab - b.abre) * math.min(1, (dt or 1 / 60) * (if ab > b.abre then 14 else 4))
				if b.abre > 0.01 then
					b.para = if ab > 0 then dir else b.para
					giro = CFrame.fromAxisAngle(Vector3.yAxis:Cross(b.para or dir).Unit, b.abre * 0.75 + math.sin(t * 17) * 0.05 * b.abre) * giro
				end
			end
			b.part.CFrame = b.foot * giro * b.foot:ToObjectSpace(b.base)
		elseif b.kind == "pano" then -- roupa no varal: balança pela corda de cima
			local alto = CFrame.new(0, b.part.Size.Y / 2, 0)
			local blow = gustAt(math.clamp(((b.base.Position - eye):Dot(windward) + 90) / 55, 0, 5.9))
			b.part.CFrame = b.base * alto * CFrame.Angles((0.01 + 0.035 * blow) * math.sin(t * 2.3 + p), 0, 0) * alto:Inverse()
		elseif b.kind == "balao" then -- balão de São João: sobe, desce e gira devagar
			b.part.CFrame = CFrame.new(b.base.Position + Vector3.new(math.sin(t * 0.5 + p * 9) * 0.6, math.sin(t * 0.8 + p * 7) * 0.9, math.cos(t * 0.45 + p * 5) * 0.6)) * CFrame.Angles(0, t * 0.22 + p, 0) * b.base.Rotation
		elseif b.kind == "agua" then
			b.part.CFrame = b.base * CFrame.new(0, math.sin(t * 1.2 + p) * 0.14, 0) * CFrame.Angles(math.sin(t * 0.9 + p) * 0.018, 0, math.cos(t * 1.1 + p) * 0.018)
		else
			b.part.CFrame = b.base * CFrame.new(0, math.sin(t * 1.6 + p) * 0.2, 0) * CFrame.Angles(math.sin(t * 1.4 + p) * 0.03, 0, math.cos(t * 1.7 + p) * 0.03)
		end
	end
	if frameNo % 2 == 0 then
		for _, f in nearFlags do
			-- colada na lente a bandeirinha virava uma faixa preta: vai sumindo de 7 studs para dentro
			f.part.LocalTransparencyModifier = math.clamp((7 - (f.base.Position - eye).Magnitude) / 4, 0, 1)
			if f.alto then
				local vai = math.sin(t * (1.3 + 1.2 * w) + f.phase)
				f.part.CFrame = f.base * CFrame.new(0, f.alto, 0) * CFrame.Angles((0.05 + 0.22 * w) * (vai * 0.7 + 0.55), 0, 0.02 * math.sin(t * 1.9 + f.phase)) * CFrame.new(0, -f.alto, 0)
				continue
			end
			f.part.CFrame = f.base * CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, math.sin(t * (3 + 4 * w) + f.phase) * (0.2 + 0.4 * w)) * CFrame.new(0, -1, 0)
		end
	end
	swingPendants(t, dt or 1 / 60, eye)
	for _, s in spins do
		s.turn += (dt or 1 / 60) * s.speed * (0.25 + 2.4 * w)
		if (s.base.Position - eye).Magnitude < 420 then
			s.part.CFrame = s.base * CFrame.Angles(0, 0, s.turn)
		end
	end
end

------------------------------------------------------------------ soco no cenário
-- quem anima cada coisa é o Mexe; aqui fica o que é do balanço
Mundo.presos = {} :: { [BasePart]: boolean } -- peças que o Mexe está animando agora
function Mundo.baseDe(p: BasePart): CFrame?
	local b = bobOf[p]
	return if b then b.base else nil
end
Mundo.arvore = shakeTree
-- coisa sem comportamento próprio: som do que ela é feita e um tremido
function Mundo.toque(m: BasePart, at: Vector3, coins: number)
	if m:GetAttribute("Bob") then
		shakeTree(m, at)
	else
		Fx.shapes(at + Vector3.new(0, 2, 0), "estrela", Color3.fromRGB(255, 214, 90), 7)
	end
	local mat = m.Material
	Audio.at(
		if mat == Enum.Material.Metal then "bate_metal" elseif mat == Enum.Material.Glass then "bate_vidro" else "bate_madeira",
		at, { volume = 0.95, vary = 0.08 }
	)
	Fx.comic(at + Vector3.new(0, 5, 0), if coins > 0 then `+{math.floor(coins)}!` else "TOC!", Color3.fromRGB(250, 200, 50), 0.9, 0.8)
end

Mundo._draw = drawHazards
Mundo._sway = sway
Mundo._collect = collect

function Mundo.init()
	folder = Instance.new("Folder")
	folder.Name = "Perigos"
	folder.Parent = Workspace
end

function Mundo.start()
	for _, name in { "Ilhas", "Plantio" } do
		local f = Workspace:WaitForChild(name, 60)
		if f then
			for _, d in f:GetDescendants() do
				collect(d)
			end
			f.DescendantAdded:Connect(function(d)
				task.defer(collect, d)
			end)
		end
	end
	local quintal = Workspace:WaitForChild("Quintal", 30)
	if quintal then
		for _, d in quintal:GetDescendants() do
			if d:GetAttribute("Bob") then
				collect(d)
			end
		end
		-- ninho reformado no meio da partida: o balão novo também precisa boiar
		quintal.DescendantAdded:Connect(function(d)
			if d:IsA("BasePart") and d:GetAttribute("Bob") then
				task.defer(collect, d)
			end
		end)
		quintal.DescendantRemoving:Connect(function(d)
			local b = bobOf[d :: any]
			if b then
				bobOf[d :: any] = nil
				seen[d] = nil
				local i = table.find(bobs, b)
				if i then
					table.remove(bobs, i)
				end
			end
		end)
	end
	RunService.PreRender:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if cam then
			local eye = cam.CFrame.Position
			sway(os.clock(), eye, dt)
			drawHazards(eye)
		end
	end)
end

return Mundo

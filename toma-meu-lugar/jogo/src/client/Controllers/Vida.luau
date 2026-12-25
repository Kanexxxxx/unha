--!strict
-- Tudo que é vivo e não é gente: ovos e Trecos. O servidor só diz onde cada coisa está; aqui ela
-- ganha peso, vontade e jeito.
--   OVO NO CHÃO     descansa, e de vez em quando dá um pulinho para chamar atenção
--   SENDO PEGO      sai do chão quando as mãos encostam, passa do ponto e assenta em cima delas
--   ARREMESSADO     faz um arco das mãos até a vaga, amassa ao cair e quica
--   CHOCANDO        bate como coração, racha em 3 fases, treme em rajadas e prende a respiração
--   NASCEU          a casca parte no meio (Fx), o Treco pula de dentro esticando e aterrissa
--   TRECO NO NINHO  passeia perto da vaga com um andar próprio (pula, ginga, voa, dirige, pisa
--                   pesado, galopa, rasteja), para, espia você, comemora quando o cofrinho é esvaziado
-- Nada disso muda a posição de verdade no servidor: é só desenho, feito nas soldas de cada peça.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Juntas = require(ReplicatedStorage.Shared.Juntas)
local Novos = require(ReplicatedStorage.Shared.Novos)
local Olhos = require(ReplicatedStorage.Shared.Olhos)
local Jeitos = require(script.Parent.Parent.Lib.Jeitos)
local Animate = require(script.Parent.Animate)

local Vida = {}

local rad = math.rad
local MOOD_TIME = 1.5

type Piece = { weld: Weld, base: CFrame, part: BasePart, size: Vector3, upright: boolean, junta: number, k: number, crack: boolean }
type Style = { gait: string, speed: number, beat: number, height: number, idle: string, more: { string }? }
type Lid = { weld: Weld, part: Part, lash: Part, lashWeld: Weld, base: CFrame, w: number, h: number, side: number, junta: number }
export type Being = {
	model: Model,
	core: BasePart,
	kind: string,
	id: string,
	state: string,
	pieces: { Piece },
	style: Style,
	phase: number,
	-- mola de amassar/esticar: 0 = normal, + estica, - amassa
	sq: number,
	sqV: number,
	-- passeio (coordenadas da vaga, em studs)
	x: number,
	z: number,
	yaw: number,
	tx: number,
	tz: number,
	walking: boolean,
	nextAt: number,
	mood: string,
	moodAt: number,
	rest: CFrame, -- último lugar parado no mundo
	held: CFrame, -- último lugar nas mãos
	flyFrom: CFrame?,
	flyAt: number,
	flyDur: number,
	flyHigh: number,
	bornAt: number,
	crack: number,
	lastBeat: number,
	conns: { RBXScriptConnection },
	grab: boolean, -- alguém acabou de pegar: o corpo de quem pegou ainda vai fazer o gesto
	foot: number, -- contador de passos
	petBy: Vector3?, -- quem está fazendo carinho
	lids: { Lid }?, -- pálpebras (só de quem está perto)
	olhos: { { base: CFrame, w: number, h: number } }, -- onde ficam os olhos (o suspense do nascimento acende eles)
	pisca: { BasePart }, -- olho fechado, desenhado e moldado na cara dele
	feliz: { BasePart }, -- olho sorrindo (^ ^)
	cara: number, -- 0 aberto, 1 fechado, 2 sorrindo
	lid: number, -- 0 = olho aberto, 1 = fechado
	blinkAt: number,
	asleep: boolean,
	dozeAt: number,
	lean: number, -- inclinação na curva (companheiro que voa)
	-- o corpo em pedaços (shared/Juntas, client/Lib/Jeitos)
	ficha: Juntas.Bicho?,
	corpo: Jeitos.Corpo,
	deltas: { CFrame },
	escalas: { number },
	tam: number, -- escala do modelo
	molaV: number,
	altoAntes: number,
	vyAntes: number,
	rumo: number,
}

local beings: { [Model]: Being } = {}
local rng = Random.new()

-- quem escuta: Fx liga som e poeira no quadro exato
Vida.onLand = nil :: ((Being, Vector3) -> ())?
Vida.onCrack = nil :: ((Being, number) -> ())?
Vida.onStep = nil :: ((Being, Vector3) -> ())?
Vida.onMood = nil :: ((Being, string) -> ())?
Vida.onDoze = nil :: ((Being, Vector3) -> ())?
Vida.onPose = nil :: ((Being, CFrame, boolean, number) -> ())?

local STYLE: { [string]: Style } = {
	chinelo = { gait = "fly", speed = 3.4, beat = 9, height = 1.1, idle = "loop" },
	coxinha = { gait = "stomp", speed = 2.2, beat = 7, height = 0.25, idle = "tantrum" },
	paodequeijo = { gait = "hop", speed = 2.4, beat = 6, height = 1.0, idle = "stretch" },
	brigadeiro = { gait = "roll", speed = 2.6, beat = 1, height = 0, idle = "stretch" },
	ventilador = { gait = "fly", speed = 1.8, beat = 4, height = 1.6, idle = "dizzy" },
	panela = { gait = "stomp", speed = 1.7, beat = 9, height = 0.18, idle = "boil" },
	orelhao = { gait = "waddle", speed = 1.6, beat = 6, height = 0.15, idle = "gossip" },
	galinha = { gait = "waddle", speed = 3.0, beat = 11, height = 0.2, idle = "peck" },
	picole = { gait = "hop", speed = 2.0, beat = 7, height = 0.7, idle = "shiver" },
	melancia = { gait = "waddle", speed = 2.0, beat = 7, height = 0.25, idle = "laugh" },
	calhambeque = { gait = "drive", speed = 4.4, beat = 16, height = 0.07, idle = "boil" },
	capivara = { gait = "waddle", speed = 1.0, beat = 3.4, height = 0.08, idle = "zen" },
	tucano = { gait = "hop", speed = 2.6, beat = 8, height = 0.6, idle = "dance" },
	pastel = { gait = "float", speed = 1.5, beat = 2.4, height = 0.9, idle = "sigh" },
	piranha = { gait = "stomp", speed = 3.2, beat = 12, height = 0.35, idle = "tantrum" },
	mandacaru = { gait = "waddle", speed = 1.3, beat = 5, height = 0.15, idle = "hug" },
	saci = { gait = "onefoot", speed = 4.0, beat = 7, height = 1.7, idle = "spin" },
	boto = { gait = "waddle", speed = 2.2, beat = 6, height = 0.35, idle = "dance" },
	caixadagua = { gait = "stomp", speed = 1.1, beat = 3.6, height = 0.4, idle = "slosh" },
	potefeijao = { gait = "hop", speed = 1.8, beat = 6, height = 0.55, idle = "peek" },
	sanfona = { gait = "inch", speed = 1.7, beat = 3.2, height = 0, idle = "yawn" },
	feijoada = { gait = "stomp", speed = 1.4, beat = 5, height = 0.3, idle = "boil" },
	mula = { gait = "gallop", speed = 5.0, beat = 11, height = 0.6, idle = "rear" },
	curupira = { gait = "waddle", speed = 3.0, beat = 10, height = 0.3, idle = "spin" },
	boitata = { gait = "slither", speed = 2.0, beat = 3, height = 0.2, idle = "sway" },
	vagalume = { gait = "fly", speed = 2.6, beat = 5, height = 1.2, idle = "shy", more = { "loop", "spin" } },
	galocha = { gait = "hop", speed = 2.8, beat = 7, height = 1.5, idle = "puddle", more = { "peek", "stretch" } },
	morcego = { gait = "fly", speed = 3.0, beat = 6, height = 1.7, idle = "hang", more = { "spin", "loop" } },
	frevo = { gait = "frevo", speed = 3.2, beat = 9, height = 1.1, idle = "frevo", more = { "frevo", "spin", "frevo" } },
	gatochoque = { gait = "prowl", speed = 4.2, beat = 10, height = 0.14, idle = "lick", more = { "pounce", "zap", "arch", "lick", "chase" } },
	lua = { gait = "float", speed = 1.2, beat = 1.6, height = 1.5, idle = "phase", more = { "sway", "zen" } },
	nuvem = { gait = "float", speed = 1.4, beat = 2, height = 1.1, idle = "cry", more = { "cry", "sigh", "cry" } },
	galotempo = { gait = "hop", speed = 3.0, beat = 8, height = 0.6, idle = "crow", more = { "peck", "proud", "crow" } },
}
-- além da mania principal, cada um tem outras: nunca é a mesma coisa duas vezes seguidas
local MORE: { [string]: { string } } = {
	coxinha = { "proud", "peek" }, paodequeijo = { "melt", "laugh" }, brigadeiro = { "spin", "peek" }, galinha = { "shake", "gossip" },
	capivara = { "sigh", "yawn" }, tucano = { "gossip", "peck" }, piranha = { "peek", "pounce" }, picole = { "melt", "peek" }, melancia = { "dance", "tickle" },
	saci = { "laugh", "loop" }, boto = { "proud", "spin" }, mandacaru = { "sway", "stretch" }, curupira = { "laugh", "dance" }, mula = { "tantrum", "proud" },
	orelhao = { "shiver", "yawn" }, pastel = { "sway", "stretch" }, chinelo = { "dance", "shake" }, calhambeque = { "shiver", "proud" }, sanfona = { "dance", "sway" },
	panela = { "tantrum", "dance" }, feijoada = { "proud", "laugh" }, potefeijao = { "gossip", "shiver" }, caixadagua = { "yawn", "hug" }, ventilador = { "sway", "loop" }, boitata = { "loop", "yawn" },
}
-- quem é da noite não dorme; quem é da água adora chuva; quem é do raio não tem medo de trovão
local NIGHT: { [string]: boolean } = { vagalume = true, morcego = true, lua = true, boitata = true, saci = true, curupira = true, mula = true, gatochoque = true }
local WET: { [string]: string } = { galocha = "puddle", nuvem = "cry", boto = "dance", piranha = "dance", caixadagua = "slosh", capivara = "zen", galotempo = "crow", frevo = "frevo", morcego = "hang" }
local BRAVE: { [string]: string } = { gatochoque = "zap", galotempo = "crow", saci = "laugh", boitata = "sway" }
for _, f in Novos.list do
	STYLE[f.id] = { gait = f.gait, speed = f.speed, beat = f.beat, height = f.height, idle = f.idle, more = f.more }
	if f.night then
		NIGHT[f.id] = true
	end
	if f.wet then
		WET[f.id] = f.wet
	end
	if f.brave then
		BRAVE[f.id] = f.brave
	end
end
local DEFAULT: Style = { gait = "hop", speed = 2, beat = 6, height = 0.6, idle = "stretch" }

local LOOK_R = 15
local FLOOR_DROP = 0.55 -- a vaga é um cestinho: fora dele o chão é mais baixo

local function smooth(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

------------------------------------------------------------------ montar
-- onde cada peça mora com o bicho parado: medido uma vez só, senão quem chega depois mede no meio do movimento
local casa: { [Weld]: { cf: CFrame, size: Vector3 } } = setmetatable({}, { __mode = "k" }) :: any
local function pieceFor(core: BasePart, w: Weld): Piece?
	local part = w.Part1
	if not part or w.Part0 ~= core then
		return nil
	end
	local lar = casa[w]
	if not lar then
		lar = { cf = w.C0, size = part.Size }
		casa[w] = lar
	end
	local base = lar.cf
	return { weld = w, base = base, part = part, size = lar.size, upright = math.abs(base.UpVector.Y) > 0.96, junta = 0, k = 1, crack = false }
end

local function collect(b: Being)
	b.pieces = {}
	local ficha = b.ficha
	local num: { [string]: number } = {}
	if ficha then
		b.tam = b.model:GetScale()
		for i, p in ficha.pecas do
			num[p.n] = i
		end
		num.Acessorio = ficha.cab -- o chapéu vai com a cabeça
	end
	for _, d in b.model:GetDescendants() do
		if d:IsA("Weld") and d.Name ~= "Olho" then
			local p = pieceFor(b.core, d)
			if p then
				p.junta = num[p.part.Name] or 0
				table.insert(b.pieces, p)
			end
		end
	end
end

local function kick(b: Being, v: number)
	b.sqV += v
end

local function setMood(b: Being, mood: string)
	b.mood = mood
	b.moodAt = os.clock()
	local cb = Vida.onMood
	if cb then
		cb(b, mood)
	end
end

local function carrierOf(b: Being): (BasePart?, Model?, Weld?)
	for _, w in b.core:GetChildren() do
		if w:IsA("Weld") and w.Name == "Carga" then
			local root = w.Part0
			local m = root and root.Parent
			if root and m and m:IsA("Model") then
				return root, m, w
			end
		end
	end
	return nil, nil, nil
end

-- começa um arco do lugar `from` até o lugar atual (o servidor já pôs o item no destino)
local function arc(b: Being, from: CFrame, dur: number, high: number)
	b.flyFrom = from
	b.flyAt = os.clock()
	b.flyDur = dur
	b.flyHigh = high
end

local function onState(b: Being)
	local new = tostring(b.model:GetAttribute("State") or "ground")
	local old = b.state
	b.state = new
	if old == new then
		return
	end
	if new == "carried" then
		b.crack = 0
		b.grab = true
	elseif old == "carried" then
		b.rest = b.core.CFrame
		local d = (b.held.Position - b.rest.Position).Magnitude
		if d < 60 then
			if new == "slot" then
				arc(b, b.held, 0.34 + math.min(d, 30) * 0.013, 3.2 + d * 0.14)
			else
				arc(b, b.held, 0.36, 1.2)
			end
		end
		b.x, b.z, b.tx, b.tz = 0, 0, 0, 0
		b.walking = false
		b.nextAt = os.clock() + 1.4
	end
end

local function nascer(inst: Model, core: BasePart): Being
	local id = tostring(inst:GetAttribute("Id") or "")
	local born = inst:GetAttribute("Born")
	local ago = if typeof(born) == "number" then Workspace:GetServerTimeNow() - born else 99
	local b: Being = {
		model = inst,
		core = core,
		kind = tostring(inst:GetAttribute("Kind") or "egg"),
		id = id,
		state = tostring(inst:GetAttribute("State") or "ground"),
		pieces = {},
		style = STYLE[id] or DEFAULT,
		phase = rng:NextNumber(0, 6.28),
		sq = 0,
		sqV = 0,
		x = 0,
		z = 0,
		yaw = 0,
		tx = 0,
		tz = 0,
		walking = false,
		nextAt = os.clock() + rng:NextNumber(0.5, 3),
		mood = "",
		moodAt = 0,
		rest = core.CFrame,
		held = core.CFrame,
		flyFrom = nil,
		flyAt = 0,
		flyDur = 0,
		flyHigh = 0,
		bornAt = if ago < 2 then os.clock() else -99,
		crack = 0,
		lastBeat = 0,
		conns = {},
		grab = false,
		foot = 0,
		petBy = nil,
		lids = nil,
		olhos = {},
		pisca = {},
		feliz = {},
		cara = 0,
		lid = 0,
		blinkAt = os.clock() + rng:NextNumber(1, 5),
		asleep = false,
		dozeAt = 0,
		lean = 0,
		ficha = Juntas[id],
		corpo = { t = 0, fase = 0, passo = 0, anda = 0, andar = "", alto = 0, mola = 0, giro = 0, mania = "", forca = 0, sono = 0, feliz = false, estrada = 0 },
		deltas = {},
		escalas = {},
		tam = 1,
		molaV = 0,
		altoAntes = 0,
		vyAntes = 0,
		rumo = 0,
	}
	collect(b)
	return b
end

local function watch(inst: Instance)
	if not inst:IsA("Model") or beings[inst] then
		return
	end
	local core = inst.PrimaryPart
	if not core then
		local found = inst:WaitForChild("Core", 8)
		core = inst.PrimaryPart or (if found and found:IsA("BasePart") then found else nil)
		if not core then
			return
		end
	end
	local b = nascer(inst, core :: BasePart)
	beings[inst] = b
	if b.state == "ground" and b.kind == "egg" and b.bornAt < 0 then
		kick(b, -9) -- acabou de cair do céu
	end
	table.insert(b.conns, inst:GetAttributeChangedSignal("State"):Connect(function()
		onState(b)
	end))
	-- peças que chegam atrasadas pela rede
	table.insert(b.conns, inst.DescendantAdded:Connect(function(d)
		if d:IsA("Weld") and d.Name ~= "Racha" and d.Name ~= "Carga" and d.Name ~= "Olho" then
			task.defer(function()
				if beings[inst] == b then
					collect(b)
				end
			end)
		end
	end))
end

local function forget(inst: Instance)
	local b = beings[inst :: any]
	if b then
		for _, c in b.conns do
			c:Disconnect()
		end
		beings[inst :: any] = nil
	end
end

------------------------------------------------------------------ rachaduras
local function setCrack(b: Being, stage: number)
	if b.crack == stage then
		return
	end
	b.crack = stage
	for i = #b.pieces, 1, -1 do
		if b.pieces[i].crack then
			b.pieces[i].part:Destroy()
			table.remove(b.pieces, i)
		end
	end
	if stage == 0 then
		return
	end
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild("racha" .. stage)
	local shell = b.model:FindFirstChild("Corpo")
	if not src or not src:IsA("MeshPart") or not shell or not shell:IsA("BasePart") then
		return
	end
	local c = src:Clone()
	local k = b.model:GetAttribute("EggScale")
	local s = if typeof(k) == "number" then k else 1
	c.Size = src.Size * Vector3.new(s, 1, s)
	c.TextureID = ""
	c.CanCollide = false
	c.CanQuery = false
	c.CanTouch = false
	c.Massless = true
	c.CastShadow = false
	c.Anchored = false
	local col: Color3 = (Config.RarityColor :: any)[tostring(b.model:GetAttribute("Rarity") or "comum")] or Color3.new(1, 1, 1)
	c.Material = Enum.Material.Neon
	c.Color = if stage == 1 then Color3.fromRGB(60, 40, 34) else col:Lerp(Color3.new(1, 1, 1), if stage == 3 then 0.55 else 0.15)
	if stage == 1 then
		c.Material = Enum.Material.SmoothPlastic
	end
	local w = Instance.new("Weld")
	w.Name = "Racha"
	w.Part0 = b.core
	w.Part1 = c
	local center = src:GetAttribute("Center")
	w.C0 = b.core.CFrame:Inverse() * b.core.CFrame * CFrame.new((if typeof(center) == "Vector3" then center else Vector3.new(0, 1.7, 0)) - Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, math.pi, 0)
	w.Parent = c
	c.Parent = b.model
	local p = pieceFor(b.core, w)
	if p then
		p.crack = true
		table.insert(b.pieces, p)
	end
	local cb = Vida.onCrack
	if cb then
		cb(b, stage)
	end
end

------------------------------------------------------------------ pálpebras e lágrimas
local function flesh(parent: Instance, color: Color3): (Part, Weld)
	local p = Instance.new("Part")
	p.Name = "Palpebra"
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.Transparency = 1
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	local w = Instance.new("Weld")
	w.Name = "Olho"
	w.Part1 = p
	w.Parent = p
	p.Parent = parent
	return p, w
end

local function tearDrops(host: BasePart, core: BasePart)
	-- a lágrima incha na beira do olho, cai com peso e faz roda no chão
	local a = Instance.new("Attachment")
	a.Position = Vector3.new(0, -0.1, -0.15)
	a.Parent = host
	local e = Instance.new("ParticleEmitter")
	e.Texture = Formas.get("gota")
	e.Color = ColorSequence.new(Color3.fromRGB(110, 190, 255), Color3.fromRGB(170, 225, 255))
	e.LightEmission = 0.25
	e.LightInfluence = 0.5
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.22, 0.62), NumberSequenceKeypoint.new(1, 0.5) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.92, 0.05), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(0.78, 0.92)
	e.Speed = NumberRange.new(0.7, 1.5)
	e.SpreadAngle = Vector2.new(16, 10)
	e.EmissionDirection = Enum.NormalId.Front
	e.Acceleration = Vector3.new(0, -13, 0)
	e.Rate = 5
	e.Parent = a
	if not core:FindFirstChild("PocaDeChoro") then
		local g = Instance.new("Attachment")
		g.Name = "PocaDeChoro"
		g.Position = Vector3.new(0, -core.Size.Y / 2 + 0.12, -0.9)
		g.Parent = core
		local ring = Instance.new("ParticleEmitter")
		ring.Texture = Formas.get("anel")
		ring.Color = ColorSequence.new(Color3.fromRGB(150, 215, 255))
		ring.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		ring.Speed = NumberRange.new(0.01, 0.01)
		ring.SpreadAngle = Vector2.new(0, 0)
		ring.Size = NumberSequence.new(0.2, 2.6)
		ring.Transparency = NumberSequence.new(0.1, 1)
		ring.Lifetime = NumberRange.new(0.6, 0.9)
		ring.Rate = 6
		ring.Shape = Enum.ParticleEmitterShape.Disc
		ring.LockedToPart = false
		ring.Parent = g
	end
end

local function growLids(b: Being)
	local list: { Lid } = {}
	b.lids = list
	local k = b.model:GetScale() -- companheiro é menor que o do ninho
	table.clear(b.olhos)
	table.clear(b.pisca)
	table.clear(b.feliz)
	for _, d in b.model:GetChildren() do
		if d:IsA("BasePart") then
			if string.sub(d.Name, 1, 5) == "Pisca" then
				table.insert(b.pisca, d)
			elseif string.sub(d.Name, 1, 5) == "Feliz" then
				table.insert(b.feliz, d)
			end
		end
	end
	b.cara = 0
	for i, o in Olhos[b.id] or {} do
		local at = (o.p - o.n * 0.05) * k
		local base = CFrame.new(-Vector3.new(0, 0.1 * k, 0)) * CFrame.lookAt(at, at + o.n)
		table.insert(b.olhos, { base = base, w = o.w * k, h = o.h * k })
		if #b.pisca > 0 and b.id ~= "nuvem" then
			continue -- o olho fechado dele já vem esculpido; da nuvem ainda precisa sair a lágrima
		end
		local skin = Color3.new(o.c.R * 0.9, o.c.G * 0.9, o.c.B * 0.9)
		local p, w = flesh(b.model, skin)
		local lash, lw = flesh(b.model, Color3.new(o.c.R * 0.22, o.c.G * 0.2, o.c.B * 0.24))
		w.Part0 = b.core
		lw.Part0 = b.core
		table.insert(list, { weld = w, part = p, lash = lash, lashWeld = lw, base = base, w = o.w * k, h = o.h * k, side = math.sign(o.p.X), junta = if b.ficha then b.ficha.olho[i] or 0 else 0 })
		if b.id == "nuvem" then
			tearDrops(p, b.core)
		end
	end
end

-- leva um ponto do corpo parado para onde o pedaço dele está agora (a junta fala em tamanho 1, a partir do chão)
local function leva(b: Being, junta: number, base: CFrame): CFrame
	local d = b.deltas[junta]
	local f = b.ficha
	if not d or not f then
		return base
	end
	local k = b.tam
	local chao = Vector3.new(0, 0.1 * k, 0) -- o núcleo fica um tiquinho acima do chão
	local em = (base.Position + chao) / k
	local cresce = b.escalas[junta]
	if cresce ~= 1 then
		local hub = f.pecas[junta].hub
		em = hub + (em - hub) * cresce
	end
	local novo = d * (CFrame.new(em) * base.Rotation)
	return CFrame.new(novo.Position * k - chao) * novo.Rotation
end

local SQUINT: { [string]: number } = { nuzzle = 0.8, melt = 0.9, zen = 0.85, yawn = 0.9, cheer = 0.45, laugh = 0.75, tantrum = 0.42, boil = 0.4, hug = 0.8, sigh = 0.6, proud = 0.55, lick = 0.7, cry = 0.35, purr = 0.95, crow = 0.8, phase = 0.5 }
local ANGRY: { [string]: boolean } = { tantrum = true, boil = true, arch = true }
-- manias em que o olho vira risquinho feliz, e em que ele só fecha
local SORRI: { [string]: boolean } = { nuzzle = true, melt = true, cheer = true, laugh = true, hug = true, purr = true, crow = true, lick = true, dance = true, frevo = true }
local FECHA: { [string]: boolean } = { zen = true, yawn = true, sigh = true, stretch = true }
local function stepCara(b: Being, t: number)
	local quer = 0
	if b.asleep then
		quer = 1
	elseif b.mood == "scared" then
		quer = 0
	elseif b.petBy ~= nil or (SORRI[b.mood] and t > b.moodAt + 0.35 and t < b.moodAt + MOOD_TIME - 0.3) then
		quer = 2
	elseif FECHA[b.mood] and t > b.moodAt + 0.5 and t < b.moodAt + MOOD_TIME - 0.4 then
		quer = 1
	elseif t > b.blinkAt then
		quer = 1
		if t > b.blinkAt + 0.11 then
			b.blinkAt = t + (if rng:NextNumber() < 0.25 then 0.18 else rng:NextNumber(1.8, 5.5)) -- às vezes pisca duas vezes seguidas
		end
	end
	if quer == b.cara then
		return
	end
	b.cara = quer
	for _, p in b.pisca do
		p.Transparency = if quer == 1 then 0 else 1
	end
	for _, p in b.feliz do
		p.Transparency = if quer == 2 then 0 else 1
	end
end
local function stepLids(b: Being, t: number, dt: number, off: CFrame, sx: number, sy: number)
	local desenhado = #b.pisca > 0
	if desenhado then
		stepCara(b, t)
	end
	local lids = b.lids
	if not lids or #lids == 0 then
		return
	end
	local want = if b.mood ~= "" then SQUINT[b.mood] or 0 else 0
	if b.asleep then
		want = 1
	elseif b.mood == "scared" then
		want = 0
	elseif t > b.blinkAt then
		want = 1
		if t > b.blinkAt + 0.1 then
			-- às vezes pisca duas vezes seguidas
			b.blinkAt = t + (if rng:NextNumber() < 0.25 then 0.16 else rng:NextNumber(1.8, 5.5))
		end
	end
	b.lid += (want - b.lid) * math.min(1, dt * 26)
	local u = b.lid
	local shut = u > 0.05 and not desenhado
	local tilt = if ANGRY[b.mood] then 0.4 else 0
	for _, l in lids do
		local tr = if shut then 0 else 1
		if l.part.Transparency ~= tr then
			l.part.Transparency = tr
			l.lash.Transparency = tr
		end
		if shut or b.id == "nuvem" then -- a lágrima sai daqui mesmo com o olho aberto
			local h = l.h * 2.24 * math.max(u, 0.08)
			local onde = if l.junta > 0 then leva(b, l.junta, l.base) else l.base
			local bp = onde.Position
			local eye = CFrame.new(bp.X * sx, bp.Y * sy, bp.Z * sx) * onde.Rotation * CFrame.Angles(0, 0, tilt * l.side)
			l.part.Size = Vector3.new(l.w * 2.24 * sx, h * sy, 0.32)
			l.weld.C0 = off * eye * CFrame.new(0, (l.h * 1.12 - h / 2) * sy, 0)
			l.lash.Size = Vector3.new(l.w * 2.1 * sx, 0.1, 0.38)
			l.lashWeld.C0 = off * eye * CFrame.new(0, (l.h * 1.12 - h + 0.05) * sy, 0)
		end
	end
end

------------------------------------------------------------------ poses
type Pose = { x: number, y: number, z: number, yaw: number, pitch: number, roll: number, s: number, scale: number }

local function gaitPose(b: Being, t: number, k: number, p: Pose)
	local st = b.style
	local ph = t * st.beat + b.phase
	local foot = math.floor(ph / math.pi)
	if foot ~= b.foot then
		b.foot = foot
		local cb = Vida.onStep
		if k > 0.5 and cb and st.gait ~= "fly" and st.gait ~= "float" then
			cb(b, (b.core.CFrame * CFrame.new(b.x, 0, b.z)).Position)
		end
	end
	local s, c = math.sin(ph), math.cos(ph)
	local g = st.gait
	if g == "hop" or g == "onefoot" then
		local a = math.abs(math.sin(ph * 0.5))
		p.y += a * st.height * k
		p.s += (a - 0.45) * 0.26 * k
		p.pitch += -math.cos(ph * 0.5) * math.sign(math.sin(ph * 0.5)) * 9 * k
		if g == "onefoot" then
			p.roll += 7 * k
		end
	elseif g == "waddle" then
		p.roll += s * 9 * k
		p.y += math.abs(s) * st.height * k
		p.yaw += c * 7 * k
	elseif g == "stomp" then
		p.roll += s * 6 * k
		p.y += math.abs(s) ^ 0.6 * st.height * k
		p.s += -math.max(0, 0.25 - math.abs(s)) * 0.5 * k
		p.pitch += -4 * k
	elseif g == "fly" then
		p.y += st.height + math.sin(t * 2.1 + b.phase) * 0.3
		p.pitch += -16 * k
		p.roll += math.sin(t * 1.7 + b.phase) * 8
	elseif g == "float" then
		p.y += st.height * (0.5 + 0.5 * math.sin(t * st.beat + b.phase))
		p.roll += math.sin(t * 1.3) * 7
		p.s += math.sin(t * st.beat * 2 + b.phase) * 0.05
	elseif g == "roll" then
		p.roll += s * 14 * k
		p.y += math.abs(s) * 0.14 * k
		p.x += s * 0.2 * k
	elseif g == "drive" then
		p.y += math.abs(math.sin(ph * 1.7)) * st.height * (0.6 + k)
		p.pitch += 5 * k
		p.roll += math.sin(ph * 1.1) * 1.6
	elseif g == "gallop" then
		p.y += math.max(0, s) * st.height * k
		p.pitch += c * 13 * k
		p.s += s * 0.06 * k
	elseif g == "inch" then
		p.s += s * 0.17 * k
		p.pitch += c * 5 * k
	elseif g == "prowl" then
		-- gato: baixo, ombro sobe e desce, sem barulho
		p.y += math.abs(s) * st.height * k
		p.roll += s * 5 * k
		p.yaw += c * 5 * k
		p.s += -0.09 * k + math.abs(c) * 0.06 * k
		p.pitch += -5 * k
	elseif g == "frevo" then
		-- nem parado fica parado
		local a = math.abs(math.sin(ph * 0.5))
		p.y += a * st.height * (0.35 + 0.65 * k)
		p.roll += math.sin(ph * 0.5) * 13
		p.yaw += math.cos(ph * 0.5) * 16
		p.s += (a - 0.5) * 0.16
	elseif g == "slither" then
		p.yaw += s * 16 * k
		p.x += c * 0.3 * k
		p.y += 0.06 + 0.06 * math.sin(t * 2)
	end
end

-- manias: o que cada um faz quando está parado. u = 0..1 dentro da mania
local function idlePose(b: Being, u: number, t: number, p: Pose)
	local e = smooth(u * 6) * smooth((1 - u) * 6)
	local m = b.mood
	if m == "tantrum" then
		p.x += math.sin(t * 42) * 0.12 * e
		p.y += math.abs(math.sin(t * 19)) * 0.3 * e
		p.roll += math.sin(t * 38) * 5 * e
	elseif m == "stretch" then
		local k = math.sin(u * math.pi)
		p.s += (if u < 0.3 then -0.22 * math.sin(u / 0.3 * math.pi) else 0.32 * math.sin((u - 0.3) / 0.7 * math.pi)) * e
		p.yaw += k * 10
	elseif m == "dizzy" then
		p.roll += math.sin(t * 5) * 20 * e
		p.yaw += u * 360
	elseif m == "boil" then
		p.x += math.sin(t * 55) * 0.05 * e
		p.s += math.abs(math.sin(t * 9)) * 0.1 * e
		p.y += (if u > 0.75 then math.sin((u - 0.75) * 4 * math.pi) * 0.8 else 0)
	elseif m == "gossip" then
		p.yaw += (if math.sin(t * 2.4) > 0 then 38 else -38) * e
		p.roll += math.sin(t * 9) * 3 * e
	elseif m == "peck" then
		p.pitch += -math.max(0, math.sin(t * 13)) * 42 * e
	elseif m == "shiver" then
		p.x += math.sin(t * 60) * 0.07 * e
		p.roll += math.sin(t * 53) * 2.4 * e
		p.s += -0.06 * e
	elseif m == "laugh" then
		p.pitch += 13 * e
		p.y += math.abs(math.sin(t * 15)) * 0.28 * e
		p.s += math.sin(t * 30) * 0.05 * e
	elseif m == "zen" then
		p.s += math.sin(u * math.pi * 2) * 0.05
	elseif m == "dance" then
		p.roll += math.sin(t * 7.8) * 15 * e
		p.yaw += math.sin(t * 3.9) * 26 * e
		p.y += math.abs(math.sin(t * 7.8)) * 0.45 * e
	elseif m == "sigh" then
		p.s += -0.2 * math.sin(u * math.pi) * e
	elseif m == "hug" then
		p.pitch += -14 * math.sin(u * math.pi * 3) * e
		p.s += 0.1 * math.sin(u * math.pi * 3) * e
	elseif m == "spin" or m == "loop" then
		p.yaw += smooth(u) * 720
		p.y += math.sin(u * math.pi) * (if m == "loop" then 2.4 else 1)
	elseif m == "slosh" then
		p.roll += math.sin(t * 4.2) * 13 * e
		p.x += math.sin(t * 4.2 + 0.6) * 0.3 * e
	elseif m == "peek" then
		p.s += (if math.sin(t * 5) > 0.2 then 0.14 else -0.12) * e
	elseif m == "yawn" then
		p.s += 0.26 * math.sin(u * math.pi) - 0.1 * math.sin(u * math.pi * 6) * e * 0.4
		p.pitch += 16 * math.sin(u * math.pi)
	elseif m == "rear" then
		p.pitch += 34 * math.sin(u * math.pi)
		p.y += 0.9 * math.sin(u * math.pi)
	elseif m == "sway" then
		p.yaw += math.sin(t * 2.4) * 26 * e
		p.s += math.sin(t * 4.8) * 0.08 * e
	elseif m == "shake" then
		-- sacode a água igual cachorro: começa na cabeça e desce
		p.roll += math.sin(t * 44) * 17 * e
		p.yaw += math.sin(t * 44 + 1) * 12 * e
	elseif m == "scared" then
		p.y += math.max(0, math.sin(u * 5)) * 1.3 * (1 - u)
		p.s += 0.26 * math.max(0, 1 - u * 4) - 0.2 * e
		p.x += math.sin(t * 58) * 0.08 * e
	elseif m == "shy" then
		-- fecha em volta da própria luz
		p.s += -0.22 * e
		p.yaw += 150 * e
		p.pitch += -12 * e
	elseif m == "puddle" then
		-- três pulos de pés juntos, cada um mais forte
		local q = u * 3
		local a = math.abs(math.sin(q * math.pi))
		p.y += a * (0.8 + 0.6 * math.floor(q))
		p.s += (a - 0.5) * 0.4
	elseif m == "hang" then
		-- vira de ponta-cabeça e balança
		p.roll += 180 * e + math.sin(t * 3.2) * 12 * e
		p.y += 4.6 * e
	elseif m == "frevo" then
		-- agacha, chuta de um lado, chuta do outro, gira
		local q = math.floor(u * 4)
		p.s += -0.2 * math.abs(math.cos(u * 4 * math.pi)) * e
		p.y += math.abs(math.sin(u * 4 * math.pi)) * 1.1 * e
		p.roll += (if q % 2 == 0 then 24 else -24) * math.sin(u * 4 * math.pi % math.pi) * e
		p.yaw += if u > 0.7 then smooth((u - 0.7) / 0.3) * 360 else 0
	elseif m == "lick" then
		-- senta e lambe a pata
		p.pitch += -16 * e + math.max(0, math.sin(t * 11)) * -9 * e
		p.roll += 12 * e
		p.s += -0.1 * e
	elseif m == "pounce" then
		-- rebola, mira e pula
		if u < 0.55 then
			p.s += -0.24 * smooth(u * 5)
			p.roll += math.sin(t * 22) * 7
			p.pitch += -7
		else
			local v = (u - 0.55) / 0.45
			p.y += math.sin(v * math.pi) * 2
			p.z += -math.sin(v * math.pi) * 1.7
			p.s += 0.3 * math.cos(v * math.pi)
			p.pitch += 20 * math.cos(v * math.pi)
		end
	elseif m == "zap" then
		-- tomou choque: arrepia inteiro
		local z = if math.sin(t * 50) > 0 then 1 else -1
		p.s += (0.2 + 0.08 * z) * e
		p.x += z * 0.09 * e
		p.y += 0.35 * e
	elseif m == "arch" then
		p.s += 0.3 * e
		p.pitch += 12 * e
		p.x += math.sin(t * 40) * 0.05 * e
	elseif m == "chase" then
		-- corre atrás do próprio rabo
		p.yaw += smooth(u) * 1080
		p.x += math.sin(smooth(u) * 18.85) * 0.7 * e
		p.z += math.cos(smooth(u) * 18.85) * 0.7 * e
		p.roll += 14 * e
	elseif m == "phase" then
		-- lua vira de perfil devagarinho, como fase
		p.yaw += math.sin(u * math.pi) * 84
		p.s += math.sin(u * math.pi) * 0.07
	elseif m == "cry" then
		-- soluça: sobe devagar, despenca de uma vez
		local q = (u * 3) % 1
		p.s += (0.14 * q - (if q < 0.12 then 0.2 * (1 - q / 0.12) else 0)) * e
		p.y += 0.3 * q * e
		p.pitch += -9 * e
		p.x += math.sin(t * 30) * 0.05 * q * e
	elseif m == "crow" then
		-- enche o peito, estica o pescoço e canta
		local q = if u < 0.35 then -smooth(u / 0.35) else smooth((u - 0.35) / 0.12)
		p.s += (if q < 0 then 0.2 * q else 0.34 * q) * e
		p.pitch += (if q < 0 then -10 else 26) * math.abs(q) * e
		p.roll += (if u > 0.45 then math.sin(t * 34) * 3 else 0) * e
	elseif m == "nuzzle" then
		-- encosta na mão e se esfrega
		p.pitch += -12 * e
		p.roll += math.sin(t * 7) * 13 * e
		p.s += math.sin(t * 14) * 0.05 * e - 0.05 * e
	elseif m == "purr" then
		-- ronrona: encosta de lado e vibra
		p.roll += 17 * e
		p.x += math.sin(t * 70) * 0.03 * e
		p.s += math.sin(t * 5) * 0.06 * e
		p.yaw += math.sin(t * 2.6) * 24 * e
	elseif m == "melt" then
		-- derrete de contente
		p.s += -0.34 * math.sin(u * math.pi) + math.sin(t * 18) * 0.03 * e
		p.roll += math.sin(t * 3) * 6 * e
	elseif m == "tickle" then
		p.x += math.sin(t * 34) * 0.14 * e
		p.roll += math.sin(t * 27) * 11 * e
		p.y += math.abs(math.sin(t * 13)) * 0.35 * e
	elseif m == "proud" then
		p.s += 0.2 * e
		p.pitch += 10 * e
		p.yaw += math.sin(t * 2) * 8 * e
	elseif m == "cheer" then
		local a = math.abs(math.sin(u * math.pi * 3))
		p.y += a * 1.8 * (1 - u * 0.5)
		p.s += (a - 0.4) * 0.3 * e
		p.yaw += u * 360
	end
end


local function stepTreco(b: Being, t: number, dt: number, eye: Vector3?, p: Pose)
	-- de noite, quem não é bicho de noite dorme (a não ser que chegue visita)
	local sky = Ceu.now()
	local close = false
	if eye then
		close = (b.core.Position - eye).Magnitude < LOOK_R
	end
	local sleepy = not close and not NIGHT[b.id] and Ceu.isNight(sky) and b.petBy == nil
	if sleepy ~= b.asleep and (not sleepy or t > b.nextAt) then
		b.asleep = sleepy
		b.walking = false
		b.nextAt = t + rng:NextNumber(0.6, 2.5)
		if not sleepy then
			setMood(b, "stretch")
		else
			b.mood = ""
		end
	end
	if b.asleep then
		b.nextAt = t + 1
		if t > b.dozeAt then
			b.dozeAt = t + 2.8
			local cb = Vida.onDoze
			if cb then
				cb(b, (b.core.CFrame * CFrame.new(b.x, 0, b.z)).Position)
			end
		end
		p.s += -0.12 + math.sin(t * 1.5 + b.phase) * 0.05
		p.roll += 7
		p.pitch += -6
	end
	-- decide: passear, ter uma mania, ou só olhar
	if t > b.nextAt then
		if b.walking then
			b.walking = false
			b.nextAt = t + rng:NextNumber(1.2, 3.5)
		elseif rng:NextNumber() < 0.5 then
			local wet = Ceu.mix(sky).chuva > 0.3 and rng:NextNumber() < 0.6
			local more = b.style.more or MORE[b.id]
			local mood = b.style.idle
			if wet then
				mood = WET[b.id] or "shake"
			elseif more and rng:NextNumber() < 0.55 then
				mood = more[rng:NextInteger(1, #more)]
			end
			setMood(b, mood)
			b.nextAt = t + MOOD_TIME + rng:NextNumber(0.4, 2.2)
		else
			b.tx = rng:NextNumber(-2.3, 2.3)
			b.tz = rng:NextNumber(-3.8, 0.2)
			b.walking = true
			b.nextAt = t + 6
		end
	end
	local k = 0
	local wantYaw = b.yaw
	if b.walking then
		local dx, dz = b.tx - b.x, b.tz - b.z
		local d = math.sqrt(dx * dx + dz * dz)
		if d < 0.15 then
			b.walking = false
			b.nextAt = t + rng:NextNumber(1, 3.5)
			kick(b, -2.5)
		else
			local step = math.min(d, b.style.speed * dt)
			b.x += dx / d * step
			b.z += dz / d * step
			wantYaw = math.atan2(-dx, -dz)
			k = 1
		end
	elseif b.petBy then
		local lp = b.core.CFrame:PointToObjectSpace(b.petBy :: Vector3)
		wantYaw = math.atan2(-(lp.X - b.x), -(lp.Z - b.z))
	elseif eye then
		-- alguém chegou perto? vira a cara para a pessoa
		local lp = b.core.CFrame:PointToObjectSpace(eye)
		if Vector2.new(lp.X - b.x, lp.Z - b.z).Magnitude < LOOK_R then
			wantYaw = math.atan2(-(lp.X - b.x), -(lp.Z - b.z))
		else
			wantYaw = 0
		end
	end
	local diff = (wantYaw - b.yaw + math.pi) % (2 * math.pi) - math.pi
	b.yaw += diff * math.min(1, dt * 7)
	local out = smooth((math.sqrt(b.x * b.x + b.z * b.z) - 1.1) / 0.9)
	p.x += b.x
	p.z += b.z
	p.y -= FLOOR_DROP * out
	p.yaw += math.deg(b.yaw)
	gaitPose(b, t, k, p)
	-- respiração
	p.s += math.sin(t * 2.6 + b.phase) * 0.022
	local u = (t - b.moodAt) / MOOD_TIME
	if b.mood ~= "" then
		if u < 1 then
			idlePose(b, u, t, p)
		else
			b.mood = ""
			b.petBy = nil
		end
	end
end

local function stepEgg(b: Being, t: number, p: Pose)
	if b.state == "ground" then
		-- a cada tantos segundos, um pulinho com meia volta
		local cyc = (t * 0.32 + b.phase) % 1
		if cyc < 0.13 then
			local u = cyc / 0.13
			p.y += math.sin(u * math.pi) * 1.1
			p.yaw += smooth(u) * 180
			p.s += math.cos(u * math.pi * 2) * -0.13
		end
		p.roll += math.sin(t * 2 + b.phase) * 3
		return
	end
	if b.state ~= "slot" then
		return
	end
	local at = b.model:GetAttribute("HatchAt")
	local total = b.model:GetAttribute("HatchTotal")
	if typeof(at) ~= "number" or typeof(total) ~= "number" then
		return
	end
	local left = at - Workspace:GetServerTimeNow()
	local done = 1 - left / math.max(total, 1)
	setCrack(b, if left < 4 then 3 elseif done > 0.66 then 2 elseif done > 0.33 then 1 else 0)
	if left > 4 then
		-- coração: tum-tum, mais rápido conforme chega a hora
		local period = 1.7 - 0.9 * math.clamp(done, 0, 1)
		local c = (t + b.phase) % period
		p.s += 0.055 * math.exp(-c * 14) + 0.035 * math.exp(-math.abs(c - 0.2) * 16)
		-- alguém se mexe lá dentro
		local w = (t * 0.21 + b.phase) % 1
		if w < 0.09 then
			p.roll += math.sin(w / 0.09 * math.pi * 4) * (5 + 9 * done)
		end
	elseif left > 0.38 then
		-- rajadas de tremor com pausa: é a pausa que dá suspense
		local k = 1 - left / 4
		local burst = math.sin(t * (5 + 4 * k)) > -0.35 and 1 or 0.12
		p.roll += math.sin(t * 46) * (5 + 11 * k) * burst
		p.pitch += math.cos(t * 39) * (3 + 7 * k) * burst
		p.y += math.abs(math.sin(t * 14)) * 0.5 * k * burst
		p.s += math.sin(t * 28) * 0.06 * k * burst
	else
		-- prende a respiração: amassa e segura
		p.s -= 0.3 * smooth((0.38 - left) / 0.16)
	end
end

-- companheiro: quem o leva é o controlador Companheiro; aqui só o jeito de andar e as manias
local function stepMate(b: Being, t: number, p: Pose)
	gaitPose(b, t, if b.walking then 1 else 0, p)
	p.roll += b.lean
	p.s += math.sin(t * 2.6 + b.phase) * 0.022
	if b.mood ~= "" then
		local u = (t - b.moodAt) / MOOD_TIME
		if u < 1 then
			idlePose(b, u, t, p)
		else
			b.mood = ""
		end
	end
end

-- o que o corpo está fazendo agora vira o que cada pedaço faz: quem é mole chega atrasado, quem olha olha, quem anda anda
local function pedacos(b: Being, p: Pose, t: number, dt: number)
	local f = b.ficha
	if not f then
		return
	end
	local h = math.clamp(dt, 1 / 240, 1 / 30)
	local c = b.corpo
	local vy = math.clamp((p.y - b.altoAntes) / h, -14, 14)
	-- a mola sente a freada, não a subida: a orelha sobe quando o corpo cai
	b.molaV += (math.clamp(b.vyAntes - vy, -6, 6) * 0.55 - b.sqV * 0.012) - (c.mola * 190 + b.molaV * 11) * h
	c.mola = math.clamp(c.mola + b.molaV * h, -0.55, 0.55)
	b.altoAntes, b.vyAntes = p.y, vy
	local vira = (p.yaw - b.rumo + 180) % 360 - 180
	b.rumo = p.yaw
	c.giro += (math.clamp(vira / h / 300, -1, 1) - c.giro) * math.min(1, h * 9)
	local anda = if b.walking then 1 else 0
	c.anda += (anda - c.anda) * math.min(1, h * 9)
	c.sono += ((if b.asleep then 1 else 0) - c.sono) * math.min(1, h * 3)
	c.t, c.fase, c.andar = t, b.phase, b.style.gait
	c.passo = t * b.style.beat + b.phase
	c.estrada = (c.estrada + (c.anda * b.style.speed * 1.35) * h) % (2 * math.pi)
	c.alto = math.max(0, p.y)
	c.mania = b.mood
	local u = (t - b.moodAt) / MOOD_TIME
	c.forca = if b.mood ~= "" and u >= 0 and u < 1 then smooth(u * 6) * smooth((1 - u) * 6) else 0
	c.feliz = b.petBy ~= nil
	Jeitos.mover(f.pecas, c, b.deltas, b.escalas)
end

local function apply(b: Being, p: Pose, t: number, dt: number)
	local sy = math.clamp(1 + p.s + b.sq, 0.35, 1.8) * p.scale
	local sx = p.scale / math.sqrt(math.clamp(1 + p.s + b.sq, 0.35, 1.8))
	local off = CFrame.new(p.x, p.y, p.z) * CFrame.Angles(0, rad(p.yaw), 0) * CFrame.Angles(rad(p.pitch), 0, rad(p.roll))
	pedacos(b, p, t, dt)
	for _, e in b.pieces do
		local base = e.base
		local cresce = 1
		if e.junta > 0 and b.deltas[e.junta] then
			cresce = b.escalas[e.junta]
			base = leva(b, e.junta, base)
		end
		local pos = base.Position
		e.weld.C0 = off * (CFrame.new(pos.X * sx, pos.Y * sy, pos.Z * sx) * base.Rotation)
		if e.upright then
			e.part.Size = Vector3.new(e.size.X * sx, e.size.Y * sy, e.size.Z * sx) * cresce
		elseif cresce ~= e.k then
			e.part.Size = e.size * cresce
		end
		e.k = cresce
	end
	stepLids(b, t, dt, off, sx, sy)
	-- depois do corpo no lugar: a aura brota da pele e precisa da posição deste quadro
	local cb = Vida.onPose
	if cb and b.state ~= "vitrine" then
		cb(b, b.core.CFrame * CFrame.new(p.x, math.min(0, p.y), p.z), b.walking, t)
	end
end

local function step(b: Being, t: number, dt: number, eye: Vector3?)
	local h = math.min(dt, 1 / 30)
	b.sqV += (-b.sq * 420 - b.sqV * 15) * h
	b.sq = math.clamp(b.sq + b.sqV * h, -0.5, 0.6)
	local p: Pose = { x = 0, y = 0, z = 0, yaw = 0, pitch = 0, roll = 0, s = 0, scale = 1 }

	if b.state == "carried" then
		local root, char, w = carrierOf(b)
		if root and char and w then
			if b.grab then
				b.grab = false
				if Animate.pickTime(char) > 0.6 then
					Animate.pick(char)
				end
			end
			local hands = Animate.handsOf(char)
			local since = Animate.pickTime(char)
			local top = if hands then hands + Vector3.new(0, 0.1, 0) else root.Position + Vector3.new(0, 1.7 * root.Size.Y, 0)
			local _, ry = root.CFrame:ToOrientation()
			local target = CFrame.new(top) * CFrame.Angles(0, ry, 0)
			local k = 1
			if since < Animate.PICK_CONTACT then
				k = 0
			elseif since < 0.36 then
				k = smooth((since - Animate.PICK_CONTACT) / 0.21)
			end
			if since >= Animate.PICK_CONTACT and since - dt < Animate.PICK_CONTACT then
				kick(b, 7)
			end
			local at = if k >= 1 then target else b.rest:Lerp(target, k)
			w.C0 = root.CFrame:Inverse() * at
			b.held = at
			-- balanço do peso para trás quando corre
			local v = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity)
			p.pitch += math.clamp(-v.Z * 0.35, -14, 14)
			p.roll += math.sin(t * 11) * math.clamp(math.abs(v.Z) / 16, 0, 1) * 5
			if b.kind == "treco" then
				-- não quer ir: esperneia
				p.roll += math.sin(t * 17) * 10
				p.yaw += math.sin(t * 9) * 22
				p.s += math.sin(t * 21) * 0.06
			end
		end
		apply(b, p, t, dt)
		return
	end

	local from = b.flyFrom
	if from then
		local u = (t - b.flyAt) / b.flyDur
		if u >= 1 then
			b.flyFrom = nil
			b.core.CFrame = b.rest
			kick(b, -11)
			local cb = Vida.onLand
			if cb then
				cb(b, b.rest.Position)
			end
		else
			local uu = math.max(u, 0)
			local pos = from.Position:Lerp(b.rest.Position, uu) + Vector3.new(0, 4 * b.flyHigh * uu * (1 - uu), 0)
			b.core.CFrame = CFrame.new(pos) * b.rest.Rotation
			p.pitch -= uu * 360
			p.s += 0.12
			apply(b, p, t, dt)
			return
		end
	end

	local bt = t - b.bornAt
	if bt < 1.1 then
		-- nasce: some dentro do clarão, pula esticado, cai amassado, comemora
		if bt < 0.1 then
			p.scale = 0.05
		else
			local u = (bt - 0.1) / 0.62
			if u < 1 then
				p.scale = 0.3 + 0.7 * smooth(u * 2.2)
				p.y += math.sin(u * math.pi) * 5.2
				p.yaw += (1 - (1 - u) ^ 2) * 360
				p.s += 0.28 * math.cos(u * math.pi)
			elseif bt - dt < 0.72 then
				kick(b, -13)
				setMood(b, "cheer")
				local cb = Vida.onLand
				if cb then
					cb(b, b.core.Position)
				end
			end
		end
	end
	if b.kind == "treco" and b.state == "slot" then
		if bt >= 0.72 then
			stepTreco(b, t, dt, eye, p)
		end
	elseif b.state == "mate" then
		if bt >= 0.72 then
			stepMate(b, t, p)
		end
	elseif b.kind == "treco" then
		p.y += math.abs(math.sin(t * 5 + b.phase)) * 0.6
		p.s += math.sin(t * 10) * 0.06
		p.yaw += math.sin(t * 2) * 40
	else
		stepEgg(b, t, p)
	end
	apply(b, p, t, dt)
end

------------------------------------------------------------------ uso de fora
-- todo mundo do ninho comemora (cofrinho esvaziado, renascimento)
function Vida.cheerNest(nest: number)
	local i = 0
	for _, b in beings do
		if b.kind == "treco" and b.state == "slot" and b.model:GetAttribute("Nest") == nest then
			i += 1
			task.delay(i * 0.07, setMood, b, "cheer")
		end
	end
end

-- cada um gosta de carinho do seu jeito
local PET: { [string]: string } = {
	chinelo = "loop", coxinha = "tickle", paodequeijo = "melt", brigadeiro = "melt", ventilador = "dizzy", panela = "boil",
	orelhao = "gossip", galinha = "nuzzle", picole = "melt", melancia = "laugh", calhambeque = "shiver", capivara = "zen",
	tucano = "dance", pastel = "sigh", piranha = "tickle", mandacaru = "hug", saci = "spin", boto = "dance",
	caixadagua = "slosh", potefeijao = "peek", sanfona = "yawn", feijoada = "proud", mula = "rear", curupira = "cheer", boitata = "sway",
	vagalume = "shy", galocha = "puddle", morcego = "hang", frevo = "frevo", gatochoque = "purr", lua = "melt", nuvem = "cheer", galotempo = "crow",
}
for _, f in Novos.list do
	PET[f.id] = f.pet
end
function Vida.pet(model: Model, from: Vector3?)
	local b = beings[model]
	if b and b.state == "slot" then
		b.walking = false
		b.petBy = from
		b.nextAt = os.clock() + MOOD_TIME + 1
		setMood(b, PET[b.id] or "nuzzle")
		kick(b, -4)
	end
end

-- trovão: todo mundo pula de susto, menos quem é amigo do raio
function Vida.startle(at: Vector3, r: number)
	for _, b in beings do
		if b.kind == "treco" and (b.state == "slot" or b.state == "mate") then
			local d = (b.core.Position - at).Magnitude
			if d < r then
				task.delay(d / 340, function()
					b.walking = false
					b.asleep = false
					b.nextAt = os.clock() + MOOD_TIME + rng:NextNumber(0.4, 1.4)
					setMood(b, BRAVE[b.id] or "scared")
					kick(b, 5)
				end)
			end
		end
	end
end

-- onde o desenho do item está de verdade agora (para efeitos e cartões)
function Vida.offsetOf(model: Model): Vector3
	local b = beings[model]
	return if b then Vector3.new(b.x, 0, b.z) else Vector3.zero
end

function Vida.count(): number
	local n = 0
	for _ in beings do
		n += 1
	end
	return n
end

-- companheiro: um Treco que não está em ninho nenhum
function Vida.adopt(model: Model): Being?
	watch(model)
	return beings[model]
end
Vida.release = forget
Vida.mood = setMood
-- a mania da vez, combinando com o tempo
function Vida.idleOf(b: Being): string
	if Ceu.mix(Ceu.now()).chuva > 0.3 then
		return WET[b.id] or "shake"
	end
	local more = b.style.more or MORE[b.id]
	return if more and rng:NextNumber() < 0.6 then more[rng:NextInteger(1, #more)] else b.style.idle
end

------------------------------------------------------------------ dentro da tela (Lib/Vitrine)
-- meio corpo para o lado e para a frente, e a altura, do bicho inteiro
function Vida.medida(m: Model): (number, number, number)
	local f = Juntas[tostring(m:GetAttribute("Id") or m:GetAttribute("TrecoId") or m.Name)]
	if f then
		local t = f.tam * m:GetScale()
		return t.X / 2, t.Z / 2, t.Y
	end
	local _, tam = m:GetBoundingBox()
	return tam.X / 2, tam.Z / 2, tam.Y
end

function Vida.vitrine(m: Model, id: string): Being?
	local core = m.PrimaryPart or m:FindFirstChild("Core")
	if not core or not core:IsA("BasePart") then
		return nil
	end
	m:SetAttribute("Id", id)
	local b = nascer(m, core)
	b.kind, b.state, b.bornAt = "treco", "vitrine", -99
	local feitas: { [BasePart]: boolean } = {}
	for _, p in b.pieces do
		feitas[p.part] = true
	end
	do
		-- o molde vem sem solda: cada peça ganha uma "solda" só de anotação, que nunca entra no modelo
		local num: { [string]: number } = {}
		if b.ficha then
			for i, p in b.ficha.pecas do
				num[p.n] = i
			end
			num.Acessorio = b.ficha.cab
		end
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and d ~= core and not feitas[d] then
				local w = Instance.new("Weld")
				w.Part0, w.Part1 = core, d
				w.C0 = core.CFrame:ToObjectSpace(d.CFrame)
				local p = pieceFor(core, w)
				if p then
					p.junta = num[d.Name] or 0
					table.insert(b.pieces, p)
				end
			end
		end
	end
	growLids(b)
	return b
end

-- um instante parado no lugar, mas vivo. Na tela não existe física: cada peça é posta à mão
function Vida.posa(b: Being, t: number, dt: number, manias: boolean)
	local h = math.min(dt, 1 / 30)
	b.sqV += (-b.sq * 420 - b.sqV * 15) * h
	b.sq = math.clamp(b.sq + b.sqV * h, -0.5, 0.6)
	local p: Pose = { x = 0, y = 0, z = 0, yaw = 0, pitch = 0, roll = 0, s = 0, scale = 1 }
	gaitPose(b, t, 0, p)
	p.s += math.sin(t * 2.6 + b.phase) * 0.028
	p.roll += math.sin(t * 1.3 + b.phase) * 1.6
	p.pitch += math.sin(t * 0.9 + b.phase * 2) * 1.4
	if manias then
		if b.mood == "" and t > b.nextAt then
			local more = b.style.more or MORE[b.id]
			b.mood = if more and rng:NextNumber() < 0.6 then more[rng:NextInteger(1, #more)] else b.style.idle
			b.moodAt = t
			b.nextAt = t + MOOD_TIME + rng:NextNumber(1, 2.4)
		end
		if b.mood ~= "" then
			local u = (t - b.moodAt) / MOOD_TIME
			if u < 0 or u >= 1 then
				b.mood = ""
				b.nextAt = math.min(b.nextAt, t + 2.4)
			else
				idlePose(b, u, t, p)
			end
		end
	end
	-- não deixa pular para fora do quadro
	p.x, p.z = p.x * 0.4, p.z * 0.4
	p.y = math.clamp(p.y * 0.45, -0.3, 1.1)
	-- de ponta-cabeça (morcego dormindo, cambalhota): sobe a própria altura, senão entra no chão
	local _, _, alto = Vida.medida(b.model)
	p.y += (1 - math.cos(math.rad(p.pitch)) * math.cos(math.rad(p.roll))) / 2 * alto
	if t > b.blinkAt + 8 or t < b.blinkAt - 8 then
		b.blinkAt = t + 0.6
	end
	apply(b, p, t, dt)
	local base = b.core.CFrame
	for _, e in b.pieces do
		e.part.CFrame = base * e.weld.C0 * e.weld.C1:Inverse()
	end
	for _, l in b.lids or {} do
		l.part.CFrame = base * l.weld.C0
		l.lash.CFrame = base * l.lashWeld.C0
	end
end

function Vida.solta(b: Being)
	for _, c in b.conns do
		c:Disconnect()
	end
	table.clear(b.pieces)
end

Vida._step = step
Vida._beings = beings
Vida._watch = watch

------------------------------------------------------------------ início
function Vida.start()
	task.spawn(function()
		local itens = Workspace:WaitForChild("Itens", 60)
		if not itens then
			return
		end
		for _, it in itens:GetChildren() do
			task.spawn(watch, it)
		end
		itens.ChildAdded:Connect(watch)
		itens.ChildRemoved:Connect(forget)
	end)
	local far = 0
	RunService.PreRender:Connect(function(dt)
		local t = os.clock()
		local cam = Workspace.CurrentCamera
		local eye = if cam then cam.CFrame.Position else Vector3.zero
		local lp = Players.LocalPlayer
		local char = lp and lp.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local me = if root and root:IsA("BasePart") then root.Position else nil
		far += 1
		for _, b in beings do
			local d = (b.core.Position - eye).Magnitude
			-- longe: não gasta; meia distância: metade dos quadros
			if d < 75 then
				if b.lids == nil and b.kind == "treco" and d < 60 and #b.pieces > 0 then
					growLids(b)
				end
				step(b, t, dt, me)
			elseif d < 190 and (far + math.floor(b.phase * 10)) % 3 == 0 then
				step(b, t, dt * 3, me)
			end
		end
	end)
end

return Vida

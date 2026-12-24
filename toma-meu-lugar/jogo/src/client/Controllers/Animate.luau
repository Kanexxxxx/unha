--!strict
-- Movimento do corpo feito à mão, sem arquivo de animação. A cada quadro, depois da animação
-- padrão do Roblox, somamos uma rotação em cada junta (`Transform`).
--   PEGAR     agacha, mergulha os braços, encosta (0,15 s) e sobe com o peso
--   CARREGAR  braços para cima travados no que está sendo levado; anda gingando com o peso
--   GUARDAR   recua o corpo e arremessa o ovo para a vaga
--   SOCO      preparo → golpe → volta; o 3º do combo é o CRUZADO, gancho com o corpo inteiro
--   VOO       a luva de mola te arremessa: corpo deitado, braço na frente, pernas batendo
--   CORRIDA   rápido demais = tronco inclinado
--   FRIO      parado na neve, se abraça e treme; VENTO: escora o corpo contra a rajada
--   CARINHO   ajoelha, inclina a cabeça e passa a mão devagar
--   PULO      braços jogados para cima na subida, abrem na queda
--   MÃOS      punho fecha correndo, pulso solto andando; nunca duas tábuas paradas
--   POUSO     caiu de alto? os joelhos dobram
--   GAMBÁ     anda na ponta do pé espiando para os lados; com ovo na mão, corre de perna aberta
-- IMPORTANTE: o Roblox trocou as juntas dos bonecos de Motor6D para AnimationConstraint. As duas
-- têm `Transform`, e aqui aceitamos as duas. Procurar só Motor6D = nenhuma animação aparece.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Animate = {}

local rad = math.rad
local SIDES: { [string]: number } = { Right = 1, Left = -1 }

-- segundo em que as mãos encostam no ovo; Vida (item) e Fx (som) usam o mesmo número
Animate.PICK_CONTACT = 0.15
Animate.PICK_TOTAL = 0.46
Animate.TOSS_RELEASE = 0.13
Animate.TOSS_TOTAL = 0.5
Animate.PET_TOTAL = 1.7
-- Sentir escreve aqui o que o tempo faz com o corpo de quem joga
Animate.frio = 0 -- 0..1
Animate.balanco = false -- a pessoa está no pneu
Animate.vento = Vector3.zero -- direção da rajada; o tamanho é a força

type Joint = {
	inst: Instance,
	base: CFrame, -- o que a animação do Roblox pediu
	last: CFrame?, -- o que nós escrevemos por último
	ang: Vector3,
	pos: Vector3,
	mute: number, -- 0..1: quanto apagar da animação do Roblox nesta junta
}

export type Rig = {
	model: Model,
	root: BasePart?,
	joints: { [string]: Joint },
	npc: boolean,
	scale: number,
	punchAt: number,
	punchDur: number,
	punchSide: number, -- 1 = direita, -1 = esquerda
	heavy: boolean,
	pickAt: number,
	tossAt: number,
	petAt: number,
	air: number,
	landAt: number,
	landK: number,
	cheerAt: number,
	gestoAt: number,
	gesto: string,
	carry: number,
	carryV: number,
	run: number,
	fly: number,
	phase: number,
	lastPos: Vector3?,
	lastVy: number,
	born: number,
}

local rigs: { [Model]: Rig } = {}

-- o pé encostou: (boneco, lado, velocidade). Passos ouve isto.
Animate.onStep = nil :: ((Model, number, number) -> ())?

local NAMES = {
	RightShoulder = true, LeftShoulder = true, RightElbow = true, LeftElbow = true, RightWrist = true, LeftWrist = true,
	Waist = true, Neck = true, Root = true, RightHip = true, LeftHip = true, RightKnee = true, LeftKnee = true,
	RightAnkle = true, LeftAnkle = true,
} :: { [string]: boolean }

local function isJoint(d: Instance): boolean
	return NAMES[d.Name] == true and (d:IsA("AnimationConstraint") or d:IsA("Motor6D"))
end

local function addJoint(rig: Rig, d: Instance)
	if isJoint(d) then
		rig.joints[d.Name] = { inst = d, base = CFrame.identity, last = nil, ang = Vector3.zero, pos = Vector3.zero, mute = 0 }
	end
end

local function track(model: Model): Rig?
	local existing = rigs[model]
	if existing then
		return existing
	end
	if not model:FindFirstChildOfClass("Humanoid") then
		return nil
	end
	local rig: Rig = {
		model = model,
		root = nil,
		joints = {},
		npc = Players:GetPlayerFromCharacter(model) == nil,
		scale = 1,
		punchAt = -10,
		punchDur = 0.34,
		punchSide = 1,
		heavy = false,
		pickAt = -10,
		tossAt = -10,
		petAt = -10,
		air = 0,
		landAt = -10,
		landK = 0,
		cheerAt = -10,
		gestoAt = -10,
		gesto = "",
		carry = 0,
		carryV = 0,
		run = 0,
		fly = 0,
		phase = math.random() * 6,
		lastPos = nil,
		lastVy = 0,
		born = os.clock(),
	}
	for _, d in model:GetDescendants() do
		addJoint(rig, d)
	end
	-- o corpo pode chegar aos pedaços, e trocar de roupa refaz as juntas
	model.DescendantAdded:Connect(function(d)
		addJoint(rig, d)
	end)
	rigs[model] = rig
	model.Destroying:Connect(function()
		rigs[model] = nil
	end)
	return rig
end

Animate.track = track

-- Quantas juntas o boneco tem ligadas (os testes conferem que não é zero)
function Animate.jointCount(model: Model): number
	local rig = track(model)
	local n = 0
	if rig then
		for _ in rig.joints do
			n += 1
		end
	end
	return n
end

------------------------------------------------------------------ gatilhos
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

-- o tranco do golpe: o braço para esticado por um instante
function Animate.trava(model: Model, segundos: number)
	local rig = track(model)
	if rig and os.clock() - rig.punchAt < rig.punchDur then
		rig.punchAt += segundos
	end
end

function Animate.cheer(model: Model)
	local rig = track(model)
	if rig then
		rig.cheerAt = os.clock()
	end
end

-- usar um achado: "come" | "atira" | "ergue" | "finca" | "estoura"
function Animate.gesto(model: Model, tipo: string)
	local rig = track(model)
	if rig then
		rig.gestoAt = os.clock()
		rig.gesto = tipo
	end
end

function Animate.pick(model: Model)
	local rig = track(model)
	if rig then
		rig.pickAt = os.clock()
		rig.carry = 0
		rig.carryV = 0
	end
end

function Animate.toss(model: Model)
	local rig = track(model)
	if rig then
		rig.tossAt = os.clock()
	end
end

function Animate.pet(model: Model)
	local rig = track(model)
	if rig then
		rig.petAt = os.clock()
	end
end

------------------------------------------------------------------ curvas
local function smooth(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function outBack(x: number): number
	x = math.clamp(x, 0, 1) - 1
	return 1 + 2.7 * x * x * x + 1.7 * x * x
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

------------------------------------------------------------------ pose
-- soma graus na junta; `mute` apaga a animação padrão naquela junta (0..1)
local function add(rig: Rig, name: string, x: number, y: number, z: number, mute: number?)
	local j = rig.joints[name]
	if j then
		j.ang += Vector3.new(rad(x), rad(y), rad(z))
		if mute then
			j.mute = math.max(j.mute, mute)
		end
	end
end

local function shift(rig: Rig, x: number, y: number, z: number)
	local j = rig.joints.Root
	if j then
		j.pos += Vector3.new(x, y, z) * rig.scale
	end
end

-- agacha dobrando quadril, joelho e tornozelo; o tronco desce o mesmo tanto que a perna encolhe
local function crouch(rig: Rig, k: number, mute: number)
	local a = 58 * k
	for _, s in { "Right", "Left" } do
		add(rig, s .. "Hip", a, 0, 0, mute)
		add(rig, s .. "Knee", -2 * a, 0, 0, mute)
		add(rig, s .. "Ankle", a, 0, 0, mute)
	end
	shift(rig, 0, -2 * (1 - math.cos(rad(a))), 0)
end

local function flush(j: Joint)
	local inst = j.inst :: any
	local cur: CFrame = inst.Transform
	local base = if j.last and cur == j.last then j.base else cur
	j.base = base
	if j.mute > 0 then
		base = base:Lerp(CFrame.identity, math.min(1, j.mute))
	end
	local a = j.ang
	if a ~= Vector3.zero or j.pos ~= Vector3.zero or j.mute > 0 or j.last then
		inst.Transform = base * CFrame.new(j.pos) * CFrame.Angles(a.X, a.Y, a.Z)
		j.last = inst.Transform
	end
	j.ang = Vector3.zero
	j.pos = Vector3.zero
	j.mute = 0
end

local function gait(rig: Rig, speed: number, carrying: boolean, now: number)
	-- só para quem não tem animação do Roblox (gambás)
	local k = math.clamp(speed / 10, 0, 1)
	local s = math.sin(rig.phase)
	local c = math.cos(rig.phase)
	local amp = if carrying then 46 else 38
	for side, sg in SIDES do
		local sw = s * sg
		local lift = math.max(0, c * sg)
		add(rig, side .. "Hip", sw * amp * k + lift * 22 * k, 0, sg * (if carrying then 12 else 2) * k)
		add(rig, side .. "Knee", -lift * 70 * k - 6 * k, 0, 0)
		add(rig, side .. "Ankle", -18 * k + lift * 14 * k, 0, 0)
		if not carrying then
			-- patas encolhidas na frente do peito, mexendo os dedos
			add(rig, side .. "Shoulder", 52 - sw * 14 * k, 0, sg * -10)
			add(rig, side .. "Elbow", 78 + math.sin(now * 9 + sg) * 8, 0, 0)
			add(rig, side .. "Wrist", -35 + math.sin(now * 11 + sg * 2) * 14, 0, 0)
		end
	end
	shift(rig, 0, math.abs(s) * 0.22 * k - 0.1, 0)
	add(rig, "Waist", (if carrying then 4 else -20) - 4 * k, s * 8 * k, 0)
	add(rig, "Root", 0, 0, s * 5 * k)
	-- espia: cabeça para um lado, para, e para o outro
	local look = math.sin(now * 1.3 + rig.phase * 0.05)
	look = math.sign(look) * smooth(math.abs(look) * 1.8)
	add(rig, "Neck", if carrying then 0 else 14, look * (if carrying then 12 else 34) * (1 - 0.5 * k), 0)
	-- parado: respira
	if k < 0.2 then
		add(rig, "Waist", math.sin(now * 3) * 3, 0, 0)
	end
end

local function stepRig(rig: Rig, now: number, dt: number)
	local model = rig.model
	if model:GetAttribute("Ragdolled") then
		for _, j in rig.joints do
			j.last = nil
		end
		return
	end
	local root = rig.root
	if not root then
		local r = model:FindFirstChild("HumanoidRootPart")
		if not r or not r:IsA("BasePart") then
			return
		end
		root = r
		rig.root = r
	end
	-- medido sempre: o servidor ajusta o tamanho do corpo logo depois de ele nascer
	rig.scale = math.clamp((root :: BasePart).Size.Y / 2, 0.3, 2)
	local v = (root :: BasePart).AssemblyLinearVelocity
	local speed = Vector3.new(v.X, 0, v.Z).Magnitude
	local foot = math.floor(rig.phase / math.pi)
	rig.phase += math.min(speed, 40) * dt * 0.62
	local now2 = math.floor(rig.phase / math.pi)
	if now2 ~= foot and speed > 3 and Animate.onStep then
		Animate.onStep(model, if now2 % 2 == 0 then 1 else -1, speed)
	end

	local pickT = now - rig.pickAt
	local tossT = now - rig.tossAt
	local picking = pickT < Animate.PICK_TOTAL
	local carrying = model:GetAttribute("Carrying") ~= nil
	-- mola do carregar: passa um pouco do ponto e assenta (peso)
	local want = if carrying and pickT > Animate.PICK_CONTACT then 1 else 0
	local h = math.min(dt, 1 / 30)
	rig.carryV += ((want - rig.carry) * 260 - rig.carryV * 20) * h
	rig.carry += rig.carryV * h
	local flying = model:GetAttribute("Voando") == true
	rig.fly += ((if flying then 1 else 0) - rig.fly) * math.min(1, dt * (if flying then 9 else 14))
	local runTarget = if carrying or flying then 0 else math.clamp((speed - 24) / 10, 0, 1)
	rig.run += (runTarget - rig.run) * math.min(1, dt * 6)

	-- pouso
	if rig.lastVy < -46 and v.Y > -8 and not flying then
		rig.landAt = now
		rig.landK = math.clamp(-rig.lastVy / 110, 0.4, 1)
	end
	rig.lastVy = v.Y

	if rig.npc then
		gait(rig, speed, carrying, now)
	end

	local k = math.clamp(rig.carry, 0, 1.25)
	if k > 0.01 then
		local walk = math.clamp(speed / 14, 0, 1)
		local w = math.sin(now * 11)
		for s, sg in SIDES do
			add(rig, s .. "Shoulder", 158 * k, 0, sg * -9 * k, math.min(1, k))
			add(rig, s .. "Elbow", 26 * k + w * sg * 3 * walk, 0, 0, math.min(1, k))
			add(rig, s .. "Wrist", -28 * k, 0, 0, math.min(1, k))
		end
		add(rig, "Waist", 7 * k, 0, w * 4 * walk * k)
		add(rig, "Neck", -7 * k, 0, -w * 3 * walk * k)
		add(rig, "Root", 0, 0, w * 5 * walk * k)
		shift(rig, 0, (-0.12 + math.abs(w) * 0.12 * walk) * k, 0)
	end

	-- mãos vivas: o pulso acompanha o braço com atraso, e no ar os braços abrem
	if not rig.npc and k < 0.5 and not flying then
		local w = math.clamp(speed / 16, 0, 1)
		local s = math.sin(rig.phase)
		local idle = (1 - w)
		for sd, sg in SIDES do
			add(rig, sd .. "Wrist", -s * sg * 26 * w + math.sin(now * 1.7 + sg) * 9 * idle, math.sin(now * 1.1 + sg * 2) * 8 * idle, sg * (6 * w + 5 * idle))
			add(rig, sd .. "Elbow", (26 + s * sg * 12) * w + (8 + math.sin(now * 1.4) * 3) * idle, 0, 0)
			add(rig, sd .. "Shoulder", 0, 0, sg * (3 + math.sin(now * 1.4) * 2) * idle)
		end
		add(rig, "Waist", 0, s * 7 * w, 0)
		local up = math.abs(v.Y) > 9
		rig.air += ((if up then 1 else 0) - rig.air) * math.min(1, dt * 11)
		if rig.air > 0.02 then
			local a = rig.air
			local rise = smooth((v.Y + 20) / 50)
			for sd, sg in SIDES do
				add(rig, sd .. "Shoulder", (150 * rise + 34 * (1 - rise)) * a, 0, sg * (-10 * rise + 62 * (1 - rise)) * a, a)
				add(rig, sd .. "Elbow", (18 + math.sin(now * 16 + sg) * 10 * (1 - rise)) * a, 0, 0, a)
				add(rig, sd .. "Wrist", math.sin(now * 16 + sg) * 20 * a, 0, 0)
			end
			add(rig, "RightHip", 34 * a, 0, 0, a * 0.7)
			add(rig, "RightKnee", -58 * a, 0, 0, a * 0.7)
			add(rig, "LeftHip", -10 * a, 0, 0, a * 0.7)
			add(rig, "LeftKnee", -24 * a, 0, 0, a * 0.7)
		end
	end

	-- agarrado no pau de sebo: braços abraçam em revezamento, joelhos apertam (quem marca é o Controllers/Marcos)
	local sobe = model:GetAttribute("Sobe")
	if typeof(sobe) == "number" then
		local w = math.sin(sobe * 3.7)
		for s, sg in SIDES do
			add(rig, s .. "Shoulder", 118 + 30 * w * sg, 0, sg * -16, 1)
			add(rig, s .. "Elbow", 34 - 16 * w * sg, 0, 0, 1)
			add(rig, s .. "Wrist", 0, 0, 0, 1)
			add(rig, s .. "Hip", 74 - 24 * w * sg, 0, sg * 16, 1)
			add(rig, s .. "Knee", -84 + 20 * w * sg, 0, 0, 1)
		end
		add(rig, "Neck", 22, 0, 0)
	end

	local petT = now - rig.petAt
	if petT >= 0 and petT < Animate.PET_TOTAL then
		local e = smooth(petT / 0.22) * (1 - smooth((petT - Animate.PET_TOTAL + 0.3) / 0.3))
		local stroke = math.sin(petT * 9)
		crouch(rig, 0.62 * e, e)
		add(rig, "Waist", -24 * e, 0, stroke * 3 * e, e)
		add(rig, "Neck", 8 * e, 0, 13 * e)
		-- mão direita alisa; a esquerda apoia no joelho
		add(rig, "RightShoulder", (72 + stroke * 11) * e, 0, (-6 + stroke * 12) * e, e)
		add(rig, "RightElbow", (14 - stroke * 9) * e, 0, 0, e)
		add(rig, "RightWrist", (-18 + math.sin(petT * 9 - 0.7) * 26) * e, 0, 0, e)
		add(rig, "LeftShoulder", 26 * e, 0, -10 * e, e)
		add(rig, "LeftElbow", 46 * e, 0, 0, e)
	end

	if picking and pickT >= 0 then
		local c = Animate.PICK_CONTACT
		-- desce rápido, segura um tantinho no contato, sobe com força
		local d = if pickT < c then smooth(pickT / c) elseif pickT < c + 0.05 then 1 else 1 - smooth((pickT - c - 0.05) / (Animate.PICK_TOTAL - c - 0.05))
		local q = d * (if speed > 20 then 0.6 else 1)
		crouch(rig, q, d * 0.8)
		add(rig, "Waist", -52 * d, 0, 0, d)
		add(rig, "Neck", 26 * d, 0, 0)
		local arm = if pickT < c then d else d * (1 - rig.carry)
		for s, sg in SIDES do
			add(rig, s .. "Shoulder", 74 * arm, 0, sg * -14 * arm, d)
			add(rig, s .. "Elbow", 14 * arm, 0, 0, d)
		end
	end

	if tossT >= 0 and tossT < Animate.TOSS_TOTAL then
		local r = Animate.TOSS_RELEASE
		local wind = if tossT < r then smooth(tossT / r) else math.max(0, 1 - (tossT - r) / 0.08)
		local go = if tossT < r then 0 else outBack((tossT - r) / 0.14)
		local out = 1 - smooth((tossT - 0.32) / (Animate.TOSS_TOTAL - 0.32))
		for s, sg in SIDES do
			add(rig, s .. "Shoulder", (176 * wind + 78 * go * (1 - wind)) * out, 0, sg * -6 * out, out)
			add(rig, s .. "Elbow", (54 * wind + 4 * go) * out, 0, 0, out)
		end
		add(rig, "Waist", 20 * wind - 34 * go * out * (1 - wind), 0, 0)
		add(rig, "Neck", 12 * go * out, 0, 0)
		shift(rig, 0, 0.35 * go * out * (1 - smooth((tossT - r) / 0.25)), -0.3 * go * out)
	end

	-- correndo: só o tronco avança. Os braços ficam com a corrida do próprio avatar (cada pessoa tem a
	-- sua); antes eles iam esticados para trás e, vistos de costas, pareciam abertos feito cruz.
	if rig.run > 0.01 and not rig.npc then
		local r = rig.run
		add(rig, "Waist", -15 * r, 0, 0)
		add(rig, "Neck", 11 * r, 0, 0)
	end

	-- no balanço: mãos na corda, perna estica na ida e dobra na volta
	local hum = model:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if seat and seat:GetAttribute("Balanco") then
		local go = math.clamp(seat.AssemblyLinearVelocity:Dot(seat.CFrame.LookVector) / 14, -1, 1)
		for s, sg in SIDES do
			add(rig, s .. "Shoulder", 128, 0, sg * 10, 1)
			add(rig, s .. "Elbow", 34, 0, 0, 1)
			add(rig, s .. "Knee", 46 * go - 6, 0, 0)
		end
		add(rig, "Waist", 14 * go, 0, 0)
		add(rig, "Neck", -12 * go, 0, 0)
	end

	local mine = model == (Players.LocalPlayer and Players.LocalPlayer.Character)
	if mine and k < 0.4 and not flying then
		-- vento: o corpo escora contra a rajada
		local gust = Animate.vento
		if gust.Magnitude > 0.05 then
			local g = (root :: BasePart).CFrame:VectorToObjectSpace(gust)
			local shake = 1 + math.sin(now * 13) * 0.12
			add(rig, "Root", -g.Z * 13 * shake, 0, g.X * 13 * shake)
			add(rig, "Neck", g.Z * 8, 0, -g.X * 6)
		end
		-- frio: parado, se abraça e treme; andando, encolhe o pescoço
		local c = Animate.frio
		if c > 0.02 then
			local still = c * (1 - math.clamp(speed / 6, 0, 1)) * (1 - math.clamp(rig.air, 0, 1))
			local tr = math.sin(now * 41) * 1.6 * c + math.sin(now * 57) * 0.9 * c
			add(rig, "Neck", -7 * c + tr * 0.6, tr, 0)
			add(rig, "Waist", -7 * c, tr * 0.8, 0)
			if still > 0.02 and pickT > 1 and petT > Animate.PET_TOTAL then
				-- esfrega os braços de vez em quando
				local rub = math.sin(now * 9) * 9 * (if now % 5 < 1.6 then 1 else 0)
				add(rig, "RightShoulder", (58 + rub) * still, 0, -34 * still, still)
				add(rig, "LeftShoulder", (50 - rub) * still, 0, 34 * still, still)
				add(rig, "RightElbow", (104 + tr) * still, 0, 0, still)
				add(rig, "LeftElbow", (108 - tr) * still, 0, 0, still)
			end
		end
	end

	local ch = now - rig.cheerAt
	if ch >= 0 and ch < 1.5 then
		local e = smooth(ch / 0.12) * (1 - smooth((ch - 1.25) / 0.25))
		local wave = math.sin(ch * 16) * 16
		add(rig, "RightShoulder", 162 * e, 0, (-20 + wave) * e, e)
		add(rig, "LeftShoulder", 162 * e, 0, (20 - wave) * e, e)
		local hop = math.abs(math.sin(ch * 8.4))
		shift(rig, 0, hop * 0.9 * e, 0)
		crouch(rig, (1 - hop) * 0.3 * e, 0.6 * e)
	end

	-- usando um achado: cada verbo tem o seu jeito
	local ge = now - rig.gestoAt
	if ge >= 0 and ge < 0.8 then
		local e = smooth(ge / 0.12) * (1 - smooth((ge - 0.58) / 0.22))
		local g = rig.gesto
		if g == "come" then
			-- leva à boca, morde três vezes e a cabeça vai junto
			local m = math.abs(math.sin(ge * 14))
			add(rig, "RightShoulder", 74 * e, 0, -26 * e, e)
			add(rig, "RightElbow", (112 + 12 * m) * e, 0, 0, e)
			add(rig, "Neck", (-14 + 16 * m) * e, 0, 0, 0.6 * e)
		elseif g == "atira" then
			local p = punchCurve(math.clamp(ge / 0.7, 0, 1))
			local vai, puxa = math.max(p, 0), math.max(-p, 0) / 0.45
			add(rig, "RightShoulder", (150 * puxa + 58 * vai) * e, 0, 14 * puxa, e)
			add(rig, "RightElbow", 96 * puxa * e, 0, 0, e)
			add(rig, "LeftShoulder", 70 * puxa * e, 0, 12 * e, 0.7 * e)
			add(rig, "Waist", (12 * puxa - 20 * vai) * e, (-26 * puxa + 24 * vai) * e, 0)
		elseif g == "ergue" then
			add(rig, "RightShoulder", (168 + math.sin(ge * 20) * 5) * e, 0, -6 * e, e)
			add(rig, "LeftShoulder", 0, 0, -44 * e, 0.8 * e)
			add(rig, "LeftElbow", 88 * e, 0, 0, 0.8 * e)
			add(rig, "Neck", 22 * e, 0, 0)
			shift(rig, 0, 0.25 * math.sin(math.clamp(ge / 0.5, 0, 1) * math.pi), 0)
		elseif g == "finca" then
			-- as duas mãos no alto e, pá, no chão
			local bate = smooth((ge - 0.16) / 0.1)
			add(rig, "RightShoulder", (165 - 118 * bate) * e, 0, -12 * e, e)
			add(rig, "LeftShoulder", (165 - 118 * bate) * e, 0, 12 * e, e)
			add(rig, "Waist", (10 - 48 * bate) * e, 0, 0)
			crouch(rig, 0.75 * bate * e, 0.7 * e)
		else -- estoura: encolhe tudo e abre os braços
			local abre = smooth((ge - 0.2) / 0.08)
			add(rig, "RightShoulder", 60 * (1 - abre) * e + 20 * abre * e, 0, (-40 + 135 * abre) * e, e)
			add(rig, "LeftShoulder", 60 * (1 - abre) * e + 20 * abre * e, 0, (40 - 135 * abre) * e, e)
			add(rig, "RightElbow", 110 * (1 - abre) * e, 0, 0, e)
			add(rig, "LeftElbow", 110 * (1 - abre) * e, 0, 0, e)
			add(rig, "Waist", (-26 + 38 * abre) * e, 0, 0)
			crouch(rig, 0.5 * (1 - abre) * e, 0.5 * e)
		end
	end

	local ld = now - rig.landAt
	if ld >= 0 and ld < 0.34 then
		local d = if ld < 0.07 then smooth(ld / 0.07) else 1 - smooth((ld - 0.07) / 0.27)
		crouch(rig, 0.7 * rig.landK * d, 0.5 * d)
		add(rig, "Waist", -24 * rig.landK * d, 0, 0)
		if k < 0.5 then
			add(rig, "RightShoulder", 0, 0, 38 * rig.landK * d)
			add(rig, "LeftShoulder", 0, 0, -38 * rig.landK * d)
		end
	end

	if rig.fly > 0.01 then
		local f = rig.fly
		local kick = math.sin(now * 15) * 16
		-- inclina na direção do voo: sobe de peito, desce de cabeça
		local pitch = math.clamp(math.deg(math.atan2(v.Y, math.max(speed, 1))), -60, 60)
		add(rig, "Root", (-76 + pitch * 0.7) * f, math.sin(now * 2.2) * 14 * f, 0, f)
		add(rig, "Neck", 46 * f, 0, 0, f)
		add(rig, "Waist", 8 * f, 0, 0, f)
		if k < 0.5 then
			add(rig, "RightShoulder", 172 * f, 0, -8 * f, f)
			add(rig, "LeftShoulder", (-24 + kick * 0.5) * f, 0, -28 * f, f)
			add(rig, "LeftElbow", 30 * f, 0, 0, f)
		end
		add(rig, "RightHip", (-6 + kick) * f, 0, 4 * f, f)
		add(rig, "LeftHip", (-6 - kick) * f, 0, -4 * f, f)
		add(rig, "RightKnee", (-22 - kick) * f, 0, 0, f)
		add(rig, "LeftKnee", (-22 + kick) * f, 0, 0, f)
	end

	local u = (now - rig.punchAt) / rig.punchDur
	if u >= 0 and u <= 1 then
		local p = punchCurve(u)
		local hit, wind = math.max(p, 0), math.max(-p, 0) / 0.45
		local on = math.clamp(math.abs(p) * 2.2, 0, 1)
		local sd = rig.punchSide
		local S, G = if sd > 0 then "Right" else "Left", if sd > 0 then "Left" else "Right"
		if rig.heavy then
			-- gancho: braço vem de baixo/trás e sobe na frente, corpo gira e sobe junto
			add(rig, S .. "Shoulder", -50 * wind + 150 * hit, 0, -10 * hit, on)
			add(rig, S .. "Elbow", 40 * wind + 34 * hit, 0, 0, on)
			add(rig, G .. "Shoulder", 50 * on, 0, 18 * on, on)
			add(rig, G .. "Elbow", 80 * on, 0, 0, on)
			add(rig, "Waist", -14 * hit, -34 * wind + 52 * hit, 0)
			crouch(rig, 0.45 * wind, 0.5 * wind)
			shift(rig, 0, 0.7 * hit, -0.9 * hit)
		else
			-- direto: um braço estica com o ombro junto; o outro guarda o rosto
			add(rig, S .. "Shoulder", -38 * wind + 92 * hit, 0, -6 * sd * hit, on)
			add(rig, S .. "Elbow", 78 * wind, 0, 0, on)
			add(rig, G .. "Shoulder", 62 * on, 0, 20 * sd * on, on)
			add(rig, G .. "Elbow", 95 * on, 0, 0, on)
			add(rig, "Waist", -6 * hit, (-20 * wind + 32 * hit) * sd, 0)
			add(rig, "Neck", 0, (14 * wind - 22 * hit) * sd, 0)
			shift(rig, 0, -0.1 * hit, -0.6 * hit)
		end
	end

	for _, j in rig.joints do
		if j.inst.Parent then
			flush(j)
		end
	end
end

Animate._step = stepRig -- usado pelos testes de foto

------------------------------------------------------------------ onde as mãos estão
-- ponto entre as duas mãos (é onde o ovo apoia); nil se o corpo não carregou
function Animate.handsOf(model: Model): Vector3?
	local r, l = model:FindFirstChild("RightHand"), model:FindFirstChild("LeftHand")
	if r and l and r:IsA("BasePart") and l:IsA("BasePart") then
		return (r.Position + l.Position) / 2 + Vector3.new(0, math.min(r.Size.Y, l.Size.Y) * 0.4, 0)
	end
	return nil
end

function Animate.carryAmount(model: Model): number
	local rig = rigs[model]
	return if rig then rig.carry else 1
end

function Animate.pickTime(model: Model): number
	local rig = rigs[model]
	return if rig then os.clock() - rig.pickAt else 10
end

------------------------------------------------------------------ início
function Animate.init()
	local function hookPlayer(p: Player)
		p.CharacterAdded:Connect(function(c)
			c:WaitForChild("Humanoid", 10)
			track(c)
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
			local function hook(g: Instance)
				if g:IsA("Model") then
					g:WaitForChild("Humanoid", 10)
					track(g)
				end
			end
			for _, g in gambas:GetChildren() do
				task.spawn(hook, g)
			end
			gambas.ChildAdded:Connect(hook)
		end
	end)
end

function Animate.start()
	-- PreSimulation: depois da animação do Roblox, antes de o corpo ser posicionado
	RunService.PreSimulation:Connect(function(dt)
		local now = os.clock()
		local cam = Workspace.CurrentCamera
		local eye = if cam then cam.CFrame.Position else nil
		for model, rig in rigs do
			if not model.Parent then
				if now - rig.born > 5 then
					rigs[model] = nil
				end
				continue
			end
			local root = rig.root
			if eye and root and (root.Position - eye).Magnitude > 260 then
				continue
			end
			stepRig(rig, now, dt)
		end
	end)
end

return Animate

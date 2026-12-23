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

local Config = require(ReplicatedStorage.Shared.Config)
local Animate = require(script.Parent.Animate)

local Vida = {}

local rad = math.rad

type Piece = { weld: Weld, base: CFrame, part: BasePart, size: Vector3, upright: boolean, spin: string?, hub: CFrame, crack: boolean }
type Style = { gait: string, speed: number, beat: number, height: number, idle: string }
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
}

local beings: { [Model]: Being } = {}
local rng = Random.new()

-- quem escuta: Fx liga som e poeira no quadro exato
Vida.onLand = nil :: ((Being, Vector3) -> ())?
Vida.onCrack = nil :: ((Being, number) -> ())?
Vida.onStep = nil :: ((Being, Vector3) -> ())?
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
}
local DEFAULT: Style = { gait = "hop", speed = 2, beat = 6, height = 0.6, idle = "stretch" }

local SPIN: { [string]: string } = { Blades = "spin", Valve = "valve", Swirl = "swirl", Hair = "sway" }
local LOOK_R = 15
local FLOOR_DROP = 0.55 -- a vaga é um cestinho: fora dele o chão é mais baixo

local function smooth(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

------------------------------------------------------------------ montar
local function pieceFor(core: BasePart, w: Weld): Piece?
	local part = w.Part1
	if not part or w.Part0 ~= core then
		return nil
	end
	local base = w.C0
	return { weld = w, base = base, part = part, size = part.Size, upright = math.abs(base.UpVector.Y) > 0.96, spin = nil, hub = CFrame.identity, crack = false }
end

local function collect(b: Being)
	b.pieces = {}
	local hubs: { [Instance]: { kind: string, hub: CFrame } } = {}
	for name, kind in SPIN do
		local sub = b.model:FindFirstChild(name)
		local pp = if sub and sub:IsA("Model") then sub.PrimaryPart else nil
		if sub and pp then
			hubs[sub] = { kind = kind, hub = CFrame.new((b.core.CFrame:ToObjectSpace(pp.CFrame)).Position) }
		end
	end
	for _, d in b.model:GetDescendants() do
		if d:IsA("Weld") then
			local p = pieceFor(b.core, d)
			if p then
				local owner = p.part.Parent
				local h = if owner then hubs[owner] else nil
				if h then
					p.spin = h.kind
					p.hub = h.hub
				end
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
	local id = tostring(inst:GetAttribute("Id") or "")
	local born = inst:GetAttribute("Born")
	local ago = if typeof(born) == "number" then Workspace:GetServerTimeNow() - born else 99
	local b: Being = {
		model = inst,
		core = core :: BasePart,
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
		rest = (core :: BasePart).CFrame,
		held = (core :: BasePart).CFrame,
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
	}
	collect(b)
	beings[inst] = b
	if b.state == "ground" and b.kind == "egg" and b.bornAt < 0 then
		kick(b, -9) -- acabou de cair do céu
	end
	table.insert(b.conns, inst:GetAttributeChangedSignal("State"):Connect(function()
		onState(b)
	end))
	-- peças que chegam atrasadas pela rede
	table.insert(b.conns, inst.DescendantAdded:Connect(function(d)
		if d:IsA("Weld") and d.Name ~= "Racha" and d.Name ~= "Carga" then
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
	elseif m == "nuzzle" then
		-- encosta na mão e se esfrega
		p.pitch += -12 * e
		p.roll += math.sin(t * 7) * 13 * e
		p.s += math.sin(t * 14) * 0.05 * e - 0.05 * e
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

local MOOD_TIME = 1.5

local function stepTreco(b: Being, t: number, dt: number, eye: Vector3?, p: Pose)
	-- decide: passear, ter uma mania, ou só olhar
	if t > b.nextAt then
		if b.walking then
			b.walking = false
			b.nextAt = t + rng:NextNumber(1.2, 3.5)
		elseif rng:NextNumber() < 0.45 then
			setMood(b, b.style.idle)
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

local function apply(b: Being, p: Pose, t: number)
	local cb = Vida.onPose
	if cb then
		cb(b, b.core.CFrame * CFrame.new(p.x, math.min(0, p.y), p.z), b.walking, t)
	end
	local sy = math.clamp(1 + p.s + b.sq, 0.35, 1.8) * p.scale
	local sx = p.scale / math.sqrt(math.clamp(1 + p.s + b.sq, 0.35, 1.8))
	local off = CFrame.new(p.x, p.y, p.z) * CFrame.Angles(0, rad(p.yaw), 0) * CFrame.Angles(rad(p.pitch), 0, rad(p.roll))
	for _, e in b.pieces do
		local base = e.base
		if e.spin then
			local rot: CFrame
			if e.spin == "spin" then
				rot = CFrame.Angles(0, t * 7 + b.phase, 0)
			elseif e.spin == "valve" then
				rot = CFrame.Angles(0, t * 11, 0) * CFrame.new(0, math.abs(math.sin(t * 5)) * 0.15, 0)
			elseif e.spin == "swirl" then
				rot = CFrame.Angles(0, -t * 4, 0)
			else
				rot = CFrame.Angles(math.sin(t * 3 + b.phase) * 0.12, 0, math.cos(t * 2.3) * 0.1)
			end
			base = e.hub * rot * e.hub:Inverse() * base
		end
		local pos = base.Position
		e.weld.C0 = off * (CFrame.new(pos.X * sx, pos.Y * sy, pos.Z * sx) * base.Rotation)
		if e.upright then
			e.part.Size = Vector3.new(e.size.X * sx, e.size.Y * sy, e.size.Z * sx)
		end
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
			local top = if hands then hands + Vector3.new(0, 0.1, 0) else root.Position + Vector3.new(0, 3.4, 0)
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
		apply(b, p, t)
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
			apply(b, p, t)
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
	elseif b.kind == "treco" then
		p.y += math.abs(math.sin(t * 5 + b.phase)) * 0.6
		p.s += math.sin(t * 10) * 0.06
		p.yaw += math.sin(t * 2) * 40
	else
		stepEgg(b, t, p)
	end
	apply(b, p, t)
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
}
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
				step(b, t, dt, me)
			elseif d < 190 and (far + math.floor(b.phase * 10)) % 3 == 0 then
				step(b, t, dt * 3, me)
			end
		end
	end)
end

return Vida

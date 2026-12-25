--!strict
-- Dentro de casa: a casca some só para quem entrou (a sala tem face só para dentro, então a câmera vê
-- tudo de fora da parede), a porta abre sozinha para quem chega perto, a canastra do porão se abre
-- e cada casa tem o seu sinal de vida: chaminé, bafo de café, bolhas, lamparina.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Regra = require(ReplicatedStorage.Shared.Casas)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Clima = require(script.Parent.Clima)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)

local C = Config.Colors
local K = Regra.K
local NEAR = 190

type Swing = { part: BasePart, hinge: CFrame, rel: CFrame, open: number }
type House = {
	def: Regra.Casa,
	base: CFrame,
	inv: CFrame,
	shell: BasePart?,
	fade: number,
	door: Swing?,
	wide: boolean, -- a porta está abrindo?
	lid: Swing?,
	lidUntil: number,
	lights: { PointLight },
	smoke: { ParticleEmitter },
	seen: boolean,
}

local Casas = {}
local houses: { [string]: House } = {}
local here: string? = nil

function Casas.inside(): string?
	return here
end

local function swing(part: Instance?): Swing?
	if part and part:IsA("BasePart") then
		local hinge = part:GetAttribute("Dobra")
		if typeof(hinge) == "CFrame" then
			return { part = part, hinge = hinge, rel = hinge:Inverse() * part.CFrame, open = 0 }
		end
	end
	return nil
end

local function emitter(at: Attachment, tex: string, a: Color3, b: Color3, rate: number, size: number, life: number, speed: number, grow: number): ParticleEmitter
	return Ui.new("ParticleEmitter", {
		Texture = Formas.get(tex), Color = ColorSequence.new(a, b), Rate = rate, Lifetime = NumberRange.new(life * 0.7, life), Speed = NumberRange.new(speed * 0.7, speed),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, size * grow) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.2, 0.35), NumberSequenceKeypoint.new(1, 1) }),
		SpreadAngle = Vector2.new(9, 9), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-24, 24), Acceleration = Vector3.new(1.2, 0.6, 0.4), Parent = at,
	})
end

-- onde cada casa respira (em unidades da escultura)
local BREATH: { [string]: { { at: Vector3, tex: string, a: Color3, b: Color3, rate: number, size: number, life: number, speed: number, grow: number } } } = {
	jaca = { { at = Vector3.new(-2, 6.5, 1.5), tex = "fumaca", a = Color3.fromRGB(250, 240, 220), b = Color3.fromRGB(210, 200, 190), rate = 3, size = 1.4, life = 4, speed = 3.4, grow = 3.4 } },
	peixe = {
		{ at = Vector3.new(0, 3.2, -4.9), tex = "bolha", a = Color3.fromRGB(220, 250, 255), b = Color3.fromRGB(140, 220, 240), rate = 1.6, size = 0.6, life = 3.4, speed = 3, grow = 1.8 },
		{ at = Vector3.new(-1, -3.8, 0.8), tex = "bolha", a = Color3.fromRGB(220, 250, 255), b = Color3.fromRGB(140, 220, 240), rate = 2, size = 0.3, life = 1.8, speed = 1.6, grow = 1.6 },
	},
	iglu = { { at = Vector3.new(0, 1.6, -5.1), tex = "fumaca", a = Color3.fromRGB(236, 250, 255), b = Color3.fromRGB(190, 226, 246), rate = 3, size = 1, life = 2.4, speed = 1, grow = 2.6 } },
	chapeu = { { at = Vector3.new(-2.58, 1.36, -1.44), tex = "chama", a = Color3.fromRGB(255, 220, 120), b = Color3.fromRGB(240, 110, 40), rate = 7, size = 0.6, life = 0.5, speed = 1.2, grow = 0.2 } },
	bule = {
		{ at = Vector3.new(6.15, 5.6, 1.75), tex = "fumaca", a = Color3.fromRGB(255, 250, 240), b = Color3.fromRGB(226, 214, 204), rate = 6, size = 1.2, life = 3.6, speed = 5, grow = 4 },
		{ at = Vector3.new(-2.2, -3.4, 0), tex = "chama", a = Color3.fromRGB(255, 210, 90), b = Color3.fromRGB(236, 80, 30), rate = 9, size = 1.3, life = 0.7, speed = 2, grow = 0.2 },
	},
}

function Casas.setup(m: Model)
	local id = m:GetAttribute("Casa")
	local base = m:GetAttribute("Base")
	local def = if typeof(id) == "string" then Regra.get(id) else nil
	if not def or typeof(base) ~= "CFrame" or houses[def.id] then
		return
	end
	local shell = m:FindFirstChild("Casca")
	local box = m:FindFirstChild("Canastra")
	local h: House = {
		def = def, base = base, inv = base:Inverse(), shell = if shell and shell:IsA("BasePart") then shell else nil, fade = 0,
		door = swing(m:FindFirstChild("Porta")), wide = false, lid = swing(box and box:FindFirstChild("Tampa")), lidUntil = 0, lights = {}, smoke = {}, seen = false,
	}
	for _, d in m:GetDescendants() do
		if d:IsA("PointLight") then
			table.insert(h.lights, d)
		end
	end
	local host: Part = Ui.new("Part", { Name = "Sopro", Size = Vector3.one, CFrame = base, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Parent = m })
	for _, b in BREATH[def.id] or {} do
		local at: Attachment = Ui.new("Attachment", { CFrame = CFrame.new(b.at * K), Parent = host })
		table.insert(h.smoke, emitter(at, b.tex, b.a, b.b, b.rate, b.size, b.life, b.speed, b.grow))
	end
	houses[def.id] = h
end

local function turn(s: Swing, angle: CFrame)
	s.part.CFrame = s.hinge * angle * s.rel
end

-- alguém (qualquer pessoa) a menos de 9 studs do vão?
local function anyoneAt(p: Vector3): boolean
	for _, pl in Players:GetPlayers() do
		local char = pl.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and (root.Position - p).Magnitude < 9 then
			return true
		end
	end
	return false
end

function Casas.step(me: Vector3, dt: number, crowd: ((Vector3) -> boolean)?)
	local now = os.clock()
	local inId: string? = nil
	for id, h in houses do
		local far = (me - h.base.Position).Magnitude > NEAR
		for _, e in h.smoke do
			e.Enabled = not far
		end
		if far then
			if h.shell and h.fade > 0 then
				h.fade = 0
				h.shell.LocalTransparencyModifier = 0
			end
			continue
		end
		local spot = Regra.where(h.def, h.inv * me / K)
		if spot then
			inId = id
		end
		-- a casca some em um quinto de segundo e volta quando a pessoa sai
		local want = if spot then 1 else 0
		if h.fade ~= want then
			h.fade = if want == 1 then math.min(1, h.fade + dt * 5) else math.max(0, h.fade - dt * 5)
			local shell = h.shell
			if shell then
				shell.LocalTransparencyModifier = h.fade
				shell.CastShadow = h.fade < 0.5
			end
		end
		-- lamparina: a luz da casa treme de leve, cada uma no seu tempo
		for i, l in h.lights do
			l.Enabled = (me - h.base.Position).Magnitude < 90
			l.Brightness = (if i == 1 then 1.3 else 1.6) + math.noise(now * 2.2, i * 7.3, h.def.door) * 0.5
		end
		local d = h.door
		if d then
			local near = (crowd or anyoneAt)((h.base * CFrame.new(0, 3, h.def.door * K)).Position)
			if near ~= h.wide then
				h.wide = near
				Audio.at(if near then "destranca" else "larga", d.part.Position, { volume = 0.5 }, 50)
			end
			local goal = if near then 1 else 0
			if d.open ~= goal then
				d.open = if near then math.min(1, d.open + dt * 3.2) else math.max(0, d.open - dt * 2.2)
				local x = d.open
				-- passa um tico do ponto e assenta
				local e = 1 - (1 - x) ^ 3 + math.sin(x * math.pi) * 0.08
				turn(d, CFrame.Angles(0, -math.rad(98) * e, 0))
			end
		end
		local lid = h.lid
		if lid then
			local goal = if now < h.lidUntil then 1 else 0
			if lid.open ~= goal then
				lid.open = if goal == 1 then math.min(1, lid.open + dt * 3.6) else math.max(0, lid.open - dt * 1.8)
				local x = lid.open
				turn(lid, CFrame.Angles(math.rad(104) * (1 - (1 - x) ^ 3 + math.sin(x * math.pi) * 0.12), 0, 0))
			end
		end
	end
	if inId ~= here then
		here = inId
		Clima.indoors = inId ~= nil
		local h = if inId then houses[inId] else nil
		if h and not h.seen then
			h.seen = true
			Fx.banner(h.def.name, h.def.line, C.Egg, 2.2, "casa")
		end
	end
end

function Casas.opened(d: { [string]: any })
	local h = houses[tostring(d.id)]
	if not h then
		return
	end
	if d.ok ~= true then
		Audio.play("nao", { volume = 0.6 })
		Hud.toast(tostring(d.why), C.InkSoft)
		return
	end
	h.lidUntil = os.clock() + 4
	local at = (h.base * CFrame.new(Regra.CHEST[1] * K, Regra.DEEP * K + 2.4, Regra.CHEST[2] * K)).Position
	Audio.at("bau", at, { volume = 1 }, 70)
	task.delay(0.28, function()
		Fx.shapes(at, "brilho", C.Egg, 18, C.Cream)
		Fx.shapes(at, "estrela", C.Tomato, 6, C.Egg)
		for i = 1, 5 do
			task.delay(i * 0.08, function()
				Audio.play("moeda" .. i, { volume = 0.6 })
			end)
		end
	end)
	if d.egg then
		Fx.banner("OVO DE CHITA!", "As cinco canastras no mesmo dia. Já está no ninho.", C.Egg, 3.2)
	elseif d.full then
		Hud.toast("Cinco canastras! Abra vaga no ninho e volte para pegar o ovo.", C.Tomato)
	else
		Hud.toast(`Canastra {tostring(d.n)} de {tostring(d.total)} hoje: +{tostring(d.coins)} moedas`, C.Grass)
	end
end

Casas._houses = houses

function Casas.init()
	Net.event("Bau").OnClientEvent:Connect(function(d)
		if typeof(d) == "table" then
			Casas.opened(d)
		end
	end)
end

function Casas.start()
	local root = Workspace:WaitForChild("Ilhas", 90)
	if not root then
		return
	end
	local function look(d: Instance)
		if d:IsA("Model") and d:GetAttribute("Casa") then
			Casas.setup(d)
		end
	end
	for _, d in root:GetDescendants() do
		look(d)
	end
	RunService.PreRender:Connect(function(dt)
		local char = Players.LocalPlayer.Character
		local r = char and char:FindFirstChild("HumanoidRootPart")
		if r and r:IsA("BasePart") then
			Casas.step(r.Position - Vector3.new(0, 2, 0), dt)
		end
	end)
end

return Casas

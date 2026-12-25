--!strict
-- O chão responde ao corpo. Cada material tem o seu passo: som, o que levanta e como recebe um pouso.
--   correr   poeira, capim, neve, respingo… sai de trás do pé, no instante em que ele encosta
--   pular    um empurrão do chão e o "hup"
--   pousar   quanto mais alto o pulo, maior a coroa que abre no chão
--   frear    virar de repente correndo risca o chão e levanta mais
-- Os passos vêm de Animate.onStep (o pé que vemos é o pé que ouvimos). Os sons padrão do Roblox ficam mudos.
-- Tudo usa oito emissores fixos que mudam de lugar; nada é criado durante o jogo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Formas = require(ReplicatedStorage.Shared.Formas)
local Arte = require(ReplicatedStorage.Shared.Arte)
local Animate = require(script.Parent.Animate)
local Audio = require(script.Parent.Audio)
local Clima = require(script.Parent.Clima)
local Pegadas = require(script.Parent.Parent.Lib.Pegadas)
local Shake = require(script.Parent.Parent.Lib.Shake)

local Passos = {}

local SMOKE = Arte.ef_l_poeira -- quatro rolinhos de poeira desenhados; cada partícula sorteia um
local rgb = Color3.fromRGB

type Chao = {
	som: string,
	vol: number,
	f: string, -- desenho em Formas; "" = fumaça
	c1: Color3,
	c2: Color3,
	size: number,
	n: number, -- quantas por passo correndo
	up: number, -- força para cima
	fall: number, -- gravidade da partícula
	life: number,
	stay: number?, -- pegada que fica no chão (segundos)
	mark: Color3?,
}
local CHAO: { [string]: Chao } = {
	grama = { som = "p_grama", vol = 0.5, f = "folha", c1 = rgb(120, 190, 70), c2 = rgb(196, 214, 90), size = 0.3, n = 2, up = 8, fall = -22, life = 0.6 },
	folha = { som = "p_folha", vol = 0.55, f = "folha", c1 = rgb(196, 140, 60), c2 = rgb(90, 140, 60), size = 0.5, n = 3, up = 7, fall = -9, life = 1 },
	palha = { som = "p_palha", vol = 0.5, f = "folha", c1 = rgb(240, 206, 110), c2 = rgb(214, 170, 80), size = 0.35, n = 3, up = 8, fall = -14, life = 0.8 },
	terra = { som = "p_terra", vol = 0.5, f = "", c1 = rgb(196, 140, 96), c2 = rgb(170, 116, 80), size = 1, n = 3, up = 3, fall = 1, life = 0.6, stay = 6, mark = rgb(120, 78, 52) },
	areia = { som = "p_areia", vol = 0.45, f = "", c1 = rgb(244, 218, 160), c2 = rgb(226, 190, 130), size = 1.2, n = 4, up = 4, fall = -3, life = 0.7, stay = 9, mark = rgb(190, 156, 104) },
	neve = { som = "p_neve", vol = 0.55, f = "floco", c1 = rgb(255, 255, 255), c2 = rgb(206, 234, 255), size = 0.35, n = 4, up = 7, fall = -12, life = 0.8, stay = 14, mark = rgb(148, 186, 226) },
	gelo = { som = "p_gelo", vol = 0.45, f = "brilho", c1 = rgb(220, 246, 255), c2 = rgb(150, 214, 255), size = 0.35, n = 2, up = 6, fall = -16, life = 0.5 },
	pedra = { som = "p_pedra", vol = 0.45, f = "", c1 = rgb(206, 200, 190), c2 = rgb(170, 166, 160), size = 0.7, n = 1, up = 2, fall = 1, life = 0.45 },
	madeira = { som = "p_madeira", vol = 0.5, f = "", c1 = rgb(230, 206, 166), c2 = rgb(200, 170, 130), size = 0.6, n = 1, up = 2, fall = 1, life = 0.4 },
	metal = { som = "p_metal", vol = 0.35, f = "brilho", c1 = rgb(255, 236, 170), c2 = rgb(255, 255, 255), size = 0.25, n = 1, up = 6, fall = -20, life = 0.35 },
	lama = { som = "p_lama", vol = 0.55, f = "gota", c1 = rgb(110, 76, 50), c2 = rgb(84, 58, 40), size = 0.4, n = 4, up = 11, fall = -40, life = 0.6, stay = 9, mark = rgb(70, 48, 34) },
	agua = { som = "p_agua", vol = 0.55, f = "gota", c1 = rgb(190, 232, 255), c2 = rgb(255, 255, 255), size = 0.42, n = 6, up = 14, fall = -46, life = 0.6 },
}
Passos.CHAO = CHAO

local M = Enum.Material
local KIND: { [Enum.Material]: string } = {
	[M.Grass] = "grama", [M.LeafyGrass] = "folha", [M.Ground] = "terra", [M.Mud] = "lama", [M.Sand] = "areia", [M.Salt] = "areia",
	[M.Sandstone] = "pedra", [M.Snow] = "neve", [M.Glacier] = "gelo", [M.Ice] = "gelo", [M.Wood] = "madeira", [M.WoodPlanks] = "madeira",
	[M.Metal] = "metal", [M.CorrodedMetal] = "metal", [M.DiamondPlate] = "metal", [M.Foil] = "metal", [M.Water] = "agua",
	[M.Fabric] = "palha", [M.Cardboard] = "madeira", [M.Plastic] = "madeira", [M.SmoothPlastic] = "madeira", [M.Leather] = "madeira",
}
function Passos.kind(material: Enum.Material, at: Vector3): string
	-- poça de chuva vale mais que o chão embaixo dela
	for _, q in Clima.pocas do
		if q.wet > 0.35 then
			local s = q.size * 0.45
			local dx, dz = q.at.X - at.X, q.at.Z - at.Z
			if dx * dx + dz * dz < s * s and math.abs(q.at.Y - at.Y) < 5 then
				return "agua"
			end
		end
	end
	return KIND[material] or "pedra"
end

------------------------------------------------------------------ emissores fixos
type Emissor = { at: Attachment, e: ParticleEmitter, kind: string }
local emitters: { Emissor } = {}
local eTurn = 0

local function buildEmitters()
	for i = 1, 8 do
		local at = Instance.new("Attachment")
		at.Name = `Passo{i}`
		at.Parent = Workspace.Terrain
		local e = Instance.new("ParticleEmitter")
		e.Enabled = false
		e.EmissionDirection = Enum.NormalId.Top
		e.RotSpeed = NumberRange.new(-220, 220)
		e.Rotation = NumberRange.new(0, 360)
		e.Drag = 2
		e.LightInfluence = 1
		e.FlipbookMode, e.FlipbookFramerate, e.FlipbookStartRandom = Enum.ParticleFlipbookMode.Loop, NumberRange.new(0), true
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.7, 0.35), NumberSequenceKeypoint.new(1, 1) })
		e.Parent = at
		emitters[i] = { at = at, e = e, kind = "" }
	end
end

-- k: 1 = passo correndo; pouso alto chega a 4. back: para onde o pé empurra
local function kick(kind: string, at: Vector3, back: Vector3, k: number)
	local c = CHAO[kind]
	eTurn = eTurn % #emitters + 1
	local m = emitters[eTurn]
	local e = m.e
	if m.kind ~= kind then
		m.kind = kind
		e.Texture = if c.f == "" then SMOKE else Formas.get(c.f)
		e.FlipbookLayout = if c.f == "" then Enum.ParticleFlipbookLayout.Grid2x2 else Enum.ParticleFlipbookLayout.None
		e.Color = ColorSequence.new(c.c1, c.c2)
		e.Lifetime = NumberRange.new(c.life * 0.7, c.life * 1.2)
		e.Acceleration = Vector3.new(0, c.fall, 0)
	end
	local grow = 0.75 + k * 0.25
	e.Size = if c.f == ""
		then NumberSequence.new({ NumberSequenceKeypoint.new(0, c.size * 0.4 * grow), NumberSequenceKeypoint.new(1, c.size * 1.5 * grow) })
		else NumberSequence.new({ NumberSequenceKeypoint.new(0, c.size * grow), NumberSequenceKeypoint.new(1, c.size * 0.4 * grow) })
	e.Speed = NumberRange.new(c.up * 0.5 * grow, c.up * grow)
	local round = k > 1.4
	e.SpreadAngle = if round then Vector2.new(75, 75) else Vector2.new(26, 26)
	local aim = if round or back.Magnitude < 0.1 then Vector3.yAxis else (Vector3.yAxis + back.Unit * 0.9).Unit
	m.at.WorldCFrame = CFrame.lookAlong(at + Vector3.new(0, 0.15, 0), aim) * CFrame.Angles(math.rad(-90), 0, 0)
	e:Emit(math.ceil(c.n * k))
end

------------------------------------------------------------------ pegadas: quem pisa na lama leva a lama no pé
export type Pe = { cor: Color3, resta: number }
local LEVA = 8 -- passos que o pé continua sujo ou molhado
local MOLHADO = rgb(58, 64, 78)
-- devolve a cor e a força da marca neste chão, e o que fica grudado no pé
local function marca(kind: string, pe: Pe?): (Color3?, number, number, Pe?)
	local c = CHAO[kind]
	if kind == "agua" then
		return nil, 0, 0, { cor = MOLHADO, resta = LEVA }
	end
	if c.stay and c.mark then
		return c.mark, if kind == "terra" then 0.6 else 1, c.stay, if kind == "terra" then nil else { cor = c.mark, resta = LEVA }
	end
	if pe and pe.resta > 0 and kind ~= "grama" and kind ~= "folha" then
		pe.resta -= 1
		return pe.cor, 0.85 * (pe.resta + 1) / LEVA, 7, pe
	end
	return nil, 0, 0, if kind == "grama" or kind == "folha" then nil else pe
end
Passos._marca = marca

-- o rastro do companheiro (e de quem mais andar sem ser gente)
function Passos.bicho(id: string, material: Enum.Material, at: Vector3, normal: Vector3, rumo: Vector3, lado: number, tam: number, pe: Pe?, chao: RaycastParams?): Pe?
	local d = Pegadas.BICHO[id]
	if not d then
		return pe
	end
	local cor, forca, dura, novo = marca(Passos.kind(material, at), pe)
	if cor then
		local t = tam * (d.k or 1)
		Pegadas.deixa(d.d, cor, forca, at, normal, if d.tras then -rumo else rumo, if d.meio then 0 else lado * t * 0.42, t, dura, chao)
	end
	return novo
end

------------------------------------------------------------------ o corpo
local down = RaycastParams.new()
down.FilterType = Enum.RaycastFilterType.Exclude
down.IgnoreWater = false

type Corpo = { char: Model, hum: Humanoid, root: BasePart, high: number, wasAir: boolean, dir: Vector3, skidAt: number, pe: Pe? }
local bodies: { [Model]: Corpo } = {}

local function floorOf(b: Corpo, reach: number): RaycastResult?
	down.FilterDescendantsInstances = { b.char }
	return Workspace:Raycast(b.root.Position, Vector3.new(0, -reach, 0), down)
end
local function closeBy(at: Vector3, r: number): boolean
	local cam = Workspace.CurrentCamera
	return cam ~= nil and (cam.Focus.Position - at).Magnitude < r
end

function Passos.step(model: Model, side: number, speed: number)
	local b = bodies[model]
	if not b or not closeBy(b.root.Position, 90) then
		return
	end
	local hit = floorOf(b, 5.5)
	if not hit then
		return
	end
	local kind = Passos.kind(hit.Material, hit.Position)
	local c = CHAO[kind]
	local run = math.clamp((speed - 8) / 14, 0, 1.6)
	Audio.at(c.som, hit.Position, { volume = c.vol * (0.55 + 0.45 * math.min(1, run)), pitch = 0.94 + 0.08 * run, vary = 0.07 }, 60)
	local v = b.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	if run > 0.15 or kind == "agua" or kind == "neve" then
		kick(kind, hit.Position, -v, 0.5 + run * 0.8)
	end
	local cor, forca, dura, pe = marca(kind, b.pe)
	b.pe = pe
	if cor then
		local shoe = model:GetAttribute("Shoe")
		Pegadas.deixa(Pegadas.SOLA[if typeof(shoe) == "string" then shoe else "dedo"] or 0, cor, forca, hit.Position, hit.Normal, v, 0.3 * side, 0.95, dura, down)
	end
end

local function jumped(b: Corpo)
	local hit = floorOf(b, 6)
	if hit then
		kick(Passos.kind(hit.Material, hit.Position), hit.Position, Vector3.zero, 1.5)
	end
	Audio.at("pulo", b.root.Position, { volume = 0.5, vary = 0.08 }, 70)
end

local function landed(b: Corpo, drop: number)
	local hit = floorOf(b, 7)
	if not hit then
		return
	end
	local kind = Passos.kind(hit.Material, hit.Position)
	local k = math.clamp(drop / 14, 0.3, 2.4)
	kick(kind, hit.Position, Vector3.zero, 1.5 + k)
	Audio.at(CHAO[kind].som, hit.Position, { volume = CHAO[kind].vol * 1.3, pitch = 0.82 }, 70)
	if drop > 6 then
		Audio.at("pouso", hit.Position, { volume = math.min(0.9, 0.3 + k * 0.3), pitch = 1.1 - k * 0.1 }, 80)
	end
	if drop > 16 and b.char == (Players.LocalPlayer and Players.LocalPlayer.Character) then
		Shake.add(math.min(0.35, 0.08 * k))
	end
end

local MUTE = { Running = true, Jumping = true, Landing = true, GettingUp = true } :: { [string]: boolean }
local function watch(char: Model)
	local hum = char:WaitForChild("Humanoid", 15)
	local root = char:WaitForChild("HumanoidRootPart", 15)
	if not hum or not hum:IsA("Humanoid") or not root or not root:IsA("BasePart") then
		return
	end
	local b: Corpo = { char = char, hum = hum, root = root, high = root.Position.Y, wasAir = false, dir = Vector3.zero, skidAt = 0 }
	bodies[char] = b
	local function hush(s: Instance)
		if s:IsA("Sound") and MUTE[s.Name] then
			s.Volume = 0
			s:GetPropertyChangedSignal("Volume"):Connect(function()
				if s.Volume > 0 then
					s.Volume = 0
				end
			end)
		end
	end
	for _, s in root:GetChildren() do
		hush(s)
	end
	root.ChildAdded:Connect(hush)
	hum.StateChanged:Connect(function(_, new)
		if new == Enum.HumanoidStateType.Jumping and closeBy(root.Position, 80) then
			jumped(b)
		end
	end)
	char.Destroying:Connect(function()
		bodies[char] = nil
	end)
end

local function stepBody(b: Corpo, now: number)
	if not b.root.Parent then
		return
	end
	local y = b.root.Position.Y
	local air = b.hum.FloorMaterial == Enum.Material.Air
	if air then
		b.high = if b.wasAir then math.max(b.high, y) else y
	elseif b.wasAir then
		local drop = b.high - y
		if drop > 1.5 and closeBy(b.root.Position, 80) then
			landed(b, drop)
		end
	end
	b.wasAir = air
	-- freada: a direção pedida virou o contrário da velocidade
	local v = b.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	local want = b.hum.MoveDirection
	if not air and v.Magnitude > 17 and want.Magnitude > 0.5 and want:Dot(v.Unit) < -0.2 and now - b.skidAt > 0.5 then
		b.skidAt = now
		local hit = floorOf(b, 5.5)
		if hit then
			local kind = Passos.kind(hit.Material, hit.Position)
			kick(kind, hit.Position, v, 1.35)
			Audio.at(CHAO[kind].som, hit.Position, { volume = CHAO[kind].vol * 1.2, pitch = 0.7 }, 60)
		end
	end
end

function Passos.init()
	buildEmitters()
	Pegadas.init()
	Animate.onStep = Passos.step
end

function Passos.start()
	local function player(p: Player)
		p.CharacterAdded:Connect(watch)
		p.CharacterRemoving:Connect(function(char)
			bodies[char] = nil
		end)
		if p.Character then
			task.spawn(watch, p.Character)
		end
	end
	Players.PlayerAdded:Connect(player)
	for _, p in Players:GetPlayers() do
		player(p)
	end
	local slow = 0
	RunService.Heartbeat:Connect(function(dt)
		local now = os.clock()
		for _, b in bodies do
			stepBody(b, now)
		end
		slow += dt
		if slow > 0.2 then
			slow = 0
			Pegadas.passa(now)
		end
	end)
end

Passos._bodies = bodies
Passos._watch = watch
return Passos

--!strict
-- O cenário se mexe e reage:
--   perigos (melancia, piranha, gelo, redemoinho, feijão) desenhados pela mesma conta do servidor;
--   folha balança, vitória-régia boia, bandeirinha tremula;
--   objeto socado chacoalha e solta o que tem dentro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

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
			e.Texture = if i == 1 then Formas.get("vento") else "rbxasset://textures/particles/smoke_main.dds"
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
				Audio.at("Bag", w, { volume = 0.7, pitch = 0.6 }, 90)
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
type Bob = { part: BasePart, base: CFrame, kind: string, phase: number }
local bobs: { Bob } = {}
local flags: { { part: BasePart, base: CFrame, phase: number } } = {}
local shakes: { [BasePart]: { base: CFrame, at: number } } = {}

local function collect(d: Instance)
	if not d:IsA("BasePart") then
		return
	end
	local k = d:GetAttribute("Bob")
	if typeof(k) == "string" then
		table.insert(bobs, { part = d, base = d.CFrame, kind = k, phase = (d.Position.X * 0.13 + d.Position.Z * 0.17) % 6.28 })
	elseif d:GetAttribute("Bandeira") then
		table.insert(flags, { part = d, base = d.CFrame, phase = (d.Position.X + d.Position.Z) * 0.35 })
	end
end

local frameNo = 0
local function sway(t: number, eye: Vector3)
	frameNo += 1
	for i, b in bobs do
		local d = (b.base.Position - eye).Magnitude
		if d > 240 or (d > 90 and (frameNo + i) % 3 ~= 0) then
			continue
		end
		local p = b.phase
		if b.kind == "folha" then
			local foot = CFrame.new(b.base.X, b.base.Y - b.part.Size.Y / 2, b.base.Z)
			local gust = math.sin(t * 0.9 + p) + 0.5 * math.sin(t * 2.3 + p * 2)
			b.part.CFrame = foot * CFrame.Angles(gust * 0.022, 0, gust * 0.03) * foot:Inverse() * b.base
		elseif b.kind == "agua" then
			b.part.CFrame = b.base * CFrame.new(0, math.sin(t * 1.2 + p) * 0.14, 0) * CFrame.Angles(math.sin(t * 0.9 + p) * 0.018, 0, math.cos(t * 1.1 + p) * 0.018)
		else
			b.part.CFrame = b.base * CFrame.new(0, math.sin(t * 1.6 + p) * 0.2, 0) * CFrame.Angles(math.sin(t * 1.4 + p) * 0.03, 0, math.cos(t * 1.7 + p) * 0.03)
		end
	end
	if frameNo % 2 == 0 then
		for _, f in flags do
			if (f.base.Position - eye).Magnitude < 130 then
				f.part.CFrame = f.base * CFrame.new(0, 1, 0) * CFrame.Angles(0, 0, math.sin(t * 4.2 + f.phase) * 0.34) * CFrame.new(0, -1, 0)
			end
		end
	end
	for part, s in shakes do
		local u = (os.clock() - s.at) / 0.6
		if u >= 1 or not part.Parent then
			part.CFrame = s.base
			shakes[part] = nil
		else
			local foot = CFrame.new(s.base.X, s.base.Y - part.Size.Y / 2, s.base.Z)
			local k = (1 - u) ^ 2 * math.sin(u * 38)
			part.CFrame = foot * CFrame.Angles(k * 0.2, 0, k * 0.26) * foot:Inverse() * s.base
		end
	end
end

------------------------------------------------------------------ soco no cenário
local INSIDE: { [string]: string } = { caixote = "folha", balanca = "estrela", pinguim = "floco", cubogelo = "floco", boicaveira = "pena", feijaozao = "semente" }
local function onProp(d: { [string]: any })
	local inst = d.model :: any
	if typeof(inst) ~= "Instance" or not (inst :: Instance):IsA("BasePart") then
		return
	end
	local m = inst :: BasePart
	if not shakes[m] then
		shakes[m] = { base = m.CFrame, at = os.clock() }
	else
		shakes[m].at = os.clock()
	end
	local at = if typeof(d.at) == "Vector3" then d.at else m.Position
	Fx.shapes(at + Vector3.new(0, 2, 0), INSIDE[m.Name] or "estrela", Color3.fromRGB(255, 214, 90), 9)
	Audio.at("Bag", at, { volume = 0.9, pitch = 1.1 })
	Fx.comic(at + Vector3.new(0, 5, 0), if (d.coins or 0) > 0 then `+{math.floor(d.coins)}!` else "TOC!", Color3.fromRGB(250, 200, 50), 0.9, 0.8)
end

Mundo._draw = drawHazards
Mundo._sway = sway
Mundo._collect = collect

function Mundo.init()
	folder = Instance.new("Folder")
	folder.Name = "Perigos"
	folder.Parent = Workspace
	Fx.on("prop", onProp)
end

function Mundo.start()
	local ilhas = Workspace:WaitForChild("Ilhas", 60)
	if ilhas then
		for _, d in ilhas:GetDescendants() do
			collect(d)
		end
		ilhas.DescendantAdded:Connect(function(d)
			task.defer(collect, d)
		end)
	end
	local quintal = Workspace:WaitForChild("Quintal", 30)
	if quintal then
		for _, d in quintal:GetDescendants() do
			if d:GetAttribute("Bob") then
				collect(d)
			end
		end
	end
	RunService.PreRender:Connect(function()
		local cam = Workspace.CurrentCamera
		if cam then
			local eye = cam.CFrame.Position
			sway(os.clock(), eye)
			drawHazards(eye)
		end
	end)
end

return Mundo

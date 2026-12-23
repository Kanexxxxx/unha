--!strict
-- As portas da Dona Chica, vistas de perto.
--   DORMINDO   folha fechada, só treme quando alguém passa (tem coisa viva do outro lado)
--   ACORDADA   entreabre, vaza luz; você chega perto e ela se escancara. No vão, em vez de escuro,
--              um OVO ESTRELADO girando devagar: a clara é a beirada do redemoinho, a gema é a passagem
--   VIAGEM     a tela fecha como casca de ovo, racha, e abre do outro lado

local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Net = require(ReplicatedStorage.Shared.Net)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Mapa = require(script.Parent.Mapa)
local State = require(script.Parent.State)

local C = Config.Colors
local Portas = {}

-- o que sopra de dentro de cada porta: um gostinho do lugar
local SOPRO: { [string]: { f: string, c: Color3, gema: Color3 } } = {
	quintal = { f = "coracao", c = Color3.fromRGB(255, 120, 150), gema = Color3.fromRGB(255, 186, 40) },
	feira = { f = "nota", c = Color3.fromRGB(255, 170, 60), gema = Color3.fromRGB(255, 170, 40) },
	mata = { f = "folha", c = Color3.fromRGB(110, 200, 80), gema = Color3.fromRGB(190, 214, 60) },
	igarape = { f = "gota", c = Color3.fromRGB(90, 190, 240), gema = Color3.fromRGB(120, 214, 190) },
	serra = { f = "raio", c = Color3.fromRGB(255, 226, 90), gema = Color3.fromRGB(196, 160, 255) },
	freezer = { f = "floco", c = Color3.fromRGB(210, 240, 255), gema = Color3.fromRGB(150, 220, 255) },
	panelao = { f = "chama", c = Color3.fromRGB(255, 130, 50), gema = Color3.fromRGB(255, 96, 50) },
	sertao = { f = "vento", c = Color3.fromRGB(240, 206, 150), gema = Color3.fromRGB(240, 130, 60) },
	milharal = { f = "pena", c = Color3.fromRGB(250, 214, 90), gema = Color3.fromRGB(255, 206, 60) },
}

type Face = { clara: { Frame }, gema: Frame, brilho: Frame }
type Door = {
	id: string,
	at: Vector3,
	gap: BasePart,
	leaf: BasePart?,
	base: CFrame, -- folha fechada
	hinge: CFrame, -- dobradiça no mundo
	open: number, -- graus
	vel: number,
	faces: { Face },
	guis: { SurfaceGui },
	breath: ParticleEmitter,
	light: PointLight,
	knock: number,
	creaked: boolean,
}
local doors: { Door } = {}

------------------------------------------------------------------ o ovo estrelado do vão
local function egg(gap: BasePart, side: Enum.NormalId, gema: Color3): (SurfaceGui, Face)
	local sg = Instance.new("SurfaceGui")
	sg.Name = "OvoEstrelado"
	sg.Face = side
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 26
	sg.LightInfluence = 0
	sg.Brightness = 1.5
	sg.ClipsDescendants = true
	sg.Enabled = false
	sg.Parent = gap
	-- o vão é um arco: retângulo de topo redondo, com o pé passando do chão
	local arch: Frame = Ui.new("CanvasGroup", { Size = UDim2.fromScale(1, 1.4), BackgroundColor3 = Ui.darker(gema, 0.55), BorderSizePixel = 0, Parent = sg })
	Ui.new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = arch })
	Ui.gradient(arch, Ui.darker(gema, 0.9), Ui.darker(gema, 0.3), 90)
	local clara: { Frame } = {}
	for i = 1, 7 do
		local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 251, 240), BorderSizePixel = 0, ZIndex = 2, Parent = arch })
		Ui.round(f)
		clara[i] = f
	end
	local g: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = gema, BorderSizePixel = 0, ZIndex = 4, Parent = arch })
	Ui.round(g)
	Ui.stroke(g, Ui.darker(gema, 0.82), 4)
	Ui.gradient(g, gema:Lerp(Color3.new(1, 1, 1), 0.25), Ui.darker(gema, 0.9), 65)
	local b: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(0.3, 0.17), Position = UDim2.fromScale(0.34, 0.27), Rotation = -32, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.15, BorderSizePixel = 0, ZIndex = 5, Parent = g })
	Ui.round(b)
	return sg, { clara = clara, gema = g, brilho = b }
end

local function drawEgg(f: Face, t: number, k: number)
	-- em pixels do vão: 26 por stud, o vão tem 7,25 × 11,5
	local W, H = 188, 299
	local cx, cy = W / 2, H * 0.5
	for i, b in f.clara do
		local a = t * 0.8 + i / #f.clara * math.pi * 2
		-- cada pedaço de clara tem um tamanho: beirada irregular de ovo na frigideira, não pétala
		local r = (24 + 6 * math.sin(t * 1.9 + i * 2.3) + (i * 5 % 7) * 2.6) * k
		local d = (98 + 9 * math.sin(t * 1.3 + i * 1.7) - (i * 3 % 7) * 6) * k
		b.Size = UDim2.fromOffset(d, d * 1.12)
		b.Position = UDim2.fromOffset(cx + math.cos(a) * r, cy + math.sin(a) * r * 1.35)
	end
	local s = 74 * k * (1 + 0.05 * math.sin(t * 3.1))
	local w = 1 + 0.05 * math.sin(t * 4.3)
	f.gema.Size = UDim2.fromOffset(s * w, s / w)
	f.gema.Position = UDim2.fromOffset(cx + math.sin(t * 1.1) * 5, cy + math.cos(t * 0.9) * 7)
end
Portas._egg = egg
Portas._drawEgg = drawEgg

------------------------------------------------------------------ achar as portas
local function setup(m: Instance)
	local id = m:GetAttribute("Regiao")
	local gap = m:FindFirstChild("Vao")
	if not m:IsA("Model") or typeof(id) ~= "string" or not gap or not gap:IsA("BasePart") then
		return
	end
	local look = SOPRO[id] or SOPRO.quintal
	local leaf = m:FindFirstChild("Folha")
	local lp = if leaf and leaf:IsA("BasePart") then leaf else nil
	local hinge = gap.CFrame
	if lp then
		local h = lp:GetAttribute("Dobradica")
		hinge = gap.CFrame * CFrame.new((if typeof(h) == "Vector3" then h.X else -3.6), 0, 0)
	end
	local guis: { SurfaceGui } = {}
	local faces: { Face } = {}
	for _, side in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local sg, f = egg(gap, side, look.gema)
		table.insert(guis, sg)
		table.insert(faces, f)
	end
	local att = Instance.new("Attachment")
	att.Parent = gap
	local e = Instance.new("ParticleEmitter")
	e.Texture = Formas.get(look.f)
	e.Color = ColorSequence.new(look.c)
	e.LightEmission = 0.3
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.3, 0.9), NumberSequenceKeypoint.new(1, 0.3) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.1), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(1.4, 2.4)
	e.Speed = NumberRange.new(2, 5)
	e.SpreadAngle = Vector2.new(35, 45)
	e.EmissionDirection = Enum.NormalId.Front
	e.RotSpeed = NumberRange.new(-80, 80)
	e.Rate = 7
	e.Enabled = false
	e.Parent = att
	local l = Instance.new("PointLight")
	l.Color = look.gema
	l.Range = 16
	l.Brightness = 0
	l.Shadows = false
	l.Parent = gap
	table.insert(doors, {
		id = id, at = gap.Position, gap = gap, leaf = lp, base = if lp then lp.CFrame else gap.CFrame, hinge = hinge,
		open = 0, vel = 0, faces = faces, guis = guis, breath = e, light = l, knock = 0, creaked = false,
	})
end

function Portas.awake(id: string): boolean
	local p = State.profile
	return id == "quintal" or (p ~= nil and p.doors[id] == true)
end

------------------------------------------------------------------ a cada quadro
local function stepDoor(d: Door, me: Vector3, t: number, dt: number)
	local dist = (d.at - me).Magnitude
	local on = Portas.awake(d.id)
	local near = dist < 95
	for _, g in d.guis do
		g.Enabled = near and on
	end
	d.breath.Enabled = on and dist < 60
	if not near then
		return
	end
	local want = 0
	if on then
		want = if dist < 26 then 108 else 24 + math.sin(t * 0.8 + d.at.X) * 5
	elseif dist < 40 and t > d.knock then
		-- alguém bate do lado de lá
		d.knock = t + 3.6
		for i = 0, 2 do
			task.delay(i * 0.2, function()
				d.vel += 90
				Audio.at("p_madeira", d.at, { volume = 0.8 }, 60)
			end)
		end
	end
	if on and dist < 26 and not d.creaked then
		d.creaked = true
		Audio.at("Porta", d.at, { volume = 0.5 }, 70)
	elseif dist > 40 then
		d.creaked = false
	end
	d.vel += ((want - d.open) * 42 - d.vel * 6.5) * dt
	d.open = math.clamp(d.open + d.vel * dt, 0, 124)
	if d.leaf then
		d.leaf.CFrame = d.hinge * CFrame.Angles(0, math.rad(d.open), 0) * d.hinge:Inverse() * d.base
	end
	d.light.Brightness = if on then 0.8 + 1.4 * math.clamp(d.open / 108, 0, 1) else 0
	if on then
		local k = 0.75 + 0.35 * math.clamp(d.open / 108, 0, 1)
		for _, f in d.faces do
			drawEgg(f, t, k)
		end
	end
end

------------------------------------------------------------------ a casca que fecha a tela
local shell: Ui.Screen
local top: ImageLabel
local bottom: ImageLabel
local title: TextLabel
local blurb: TextLabel
local busy = false
local answer: boolean? = nil

local SHUT_T, SHUT_B = UDim2.fromScale(-0.04, -0.02), UDim2.fromScale(-0.04, 0.4)
local OPEN_T, OPEN_B = UDim2.fromScale(-0.04, -0.72), UDim2.fromScale(-0.04, 1.08)

local function buildShell()
	shell = Ui.screen("Casca", 80, true)
	top = Ui.new("ImageLabel", { Name = "Cima", Size = UDim2.fromScale(1.08, 0.624), Position = OPEN_T, BackgroundTransparency = 1, Image = Formas.icon("casca_cima"), ScaleType = Enum.ScaleType.Stretch, ZIndex = 3, Parent = shell.root })
	bottom = Ui.new("ImageLabel", { Name = "Baixo", Size = UDim2.fromScale(1.08, 0.62), Position = OPEN_B, BackgroundTransparency = 1, Image = Formas.icon("casca_baixo"), ScaleType = Enum.ScaleType.Stretch, ZIndex = 2, Parent = shell.root })
	title = Ui.label(top, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.new(0.8, 0, 0, 60), Text = "", Font = Ui.Display, TextSize = 52, TextColor3 = C.TomatoDeep, ZIndex = 5 })
	Ui.fit(title, 52, 20)
	blurb = Ui.label(bottom, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.new(0.8, 0, 0, 28), Text = "", Font = Ui.BodyBold, TextSize = 20, TextColor3 = C.Ink, ZIndex = 5 })
	Ui.fit(blurb, 20, 11)
	shell.setEnabled(false)
end

function Portas.shell(k: number, id: string) -- para fotos: 0 aberta, 1 fechada
	shell.setEnabled(true)
	title.Text = Mapa.placeName(id)
	local i = Ilhas.get(id)
	blurb.Text = if i then i.blurb else "lar, doce ninho"
	top.Position = OPEN_T:Lerp(SHUT_T, k)
	bottom.Position = OPEN_B:Lerp(SHUT_B, k)
end

local function openShell()
	-- a casca racha em três solavancos e abre
	for i = 1, 3 do
		local n = i * 0.006
		top.Position = SHUT_T + UDim2.fromScale((math.random() - 0.5) * 0.012, -n)
		bottom.Position = SHUT_B + UDim2.fromScale((math.random() - 0.5) * 0.012, n)
		top.Rotation = (math.random() - 0.5) * 1.2
		Audio.play("trinca" .. i, { volume = 0.9, vary = 0 })
		task.wait(0.11)
	end
	local info = TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	Ui.tween(top, info, { Position = OPEN_T, Rotation = -3 })
	Ui.tween(bottom, info, { Position = OPEN_B })
	task.wait(0.56)
	top.Rotation = 0
	shell.setEnabled(false)
end

function Portas.travel(id: string)
	if busy then
		return
	end
	busy = true
	answer = nil
	Ui.closeModal(true)
	Portas.shell(0, id)
	Audio.play("portal_vai", { volume = 0.9, vary = 0 })
	Net.event("Travel"):FireServer(id)
	local info = TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	Ui.tween(top, info, { Position = SHUT_T })
	Ui.tween(bottom, info, { Position = SHUT_B })
	task.wait(0.43)
	Shake.add(0.25)
	local t0 = os.clock()
	while answer == nil and os.clock() - t0 < 4 do
		task.wait()
	end
	if answer then
		-- câmera atrás da pessoa, olhando para onde ela saiu
		task.wait(0.35)
		local _, _, root = State.character()
		local cam = Workspace.CurrentCamera
		if root and cam then
			local back = root.CFrame * CFrame.new(0, 5, 14)
			cam.CFrame = CFrame.lookAt(back.Position, root.Position + Vector3.new(0, 1.5, 0))
		end
	end
	openShell()
	busy = false
end

------------------------------------------------------------------ ligar
function Portas.init()
	buildShell()
	Mapa.onDoor = Portas.travel
	Net.event("Warp").OnClientEvent:Connect(function(ok)
		answer = ok == true
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		if prompt.Name == "Porta" and prompt.Parent and prompt.Parent.Parent then
			local id = prompt.Parent.Parent:GetAttribute("Regiao")
			if typeof(id) == "string" then
				Mapa.travel(id)
			end
		end
	end)
	Fx.on("door", function(d)
		if typeof(d.at) ~= "Vector3" then
			return
		end
		local look = SOPRO[tostring(d.id)] or SOPRO.quintal
		Audio.play("portal_abre", { volume = 1 })
		Fx.shapes(d.at + Vector3.new(0, 6, 0), look.f, look.c, 26, look.gema)
		Fx.banner("A PORTA ACORDOU!", `{tostring(d.name)}: agora dá para voltar de qualquer porta ({tostring(d.n)}/{tostring(d.total)})`, look.gema, 3)
	end)
	-- quem está por perto vê a pessoa sumir numa e sair na outra
	Fx.on("warp", function(d)
		if typeof(d.from) == "Vector3" and typeof(d.to) == "Vector3" then
			local a, b = SOPRO[tostring(d.a)] or SOPRO.quintal, SOPRO[tostring(d.b)] or SOPRO.quintal
			Fx.shapes(d.from + Vector3.new(0, 4, 0), b.f, b.c, 18, b.gema)
			task.delay(0.6, Fx.shapes, d.to + Vector3.new(0, 4, 0), a.f, a.c, 18, a.gema)
			Audio.at("portal_vai", d.to, { volume = 0.5 }, 90)
		end
	end)
end

function Portas.start()
	local mato = Workspace:WaitForChild("Plantio", 90)
	if not mato then
		return
	end
	for _, d in mato:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("Regiao") and string.sub(d.Name, 1, 6) == "Porta_" then
			setup(d)
		end
	end
	Ui.renderStep():Connect(function(dt)
		local _, _, root = State.character()
		local cam = Workspace.CurrentCamera
		local me = if root then root.Position elseif cam then cam.CFrame.Position else Vector3.zero
		local t = os.clock()
		for _, d in doors do
			stepDoor(d, me, t, math.min(dt, 1 / 30))
		end
	end)
end

Portas._doors = doors
Portas._setup = setup
Portas._step = stepDoor

return Portas

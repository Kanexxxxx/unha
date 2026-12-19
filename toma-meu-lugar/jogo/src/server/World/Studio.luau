--!strict
-- O estúdio: um galpão de TV fechado. A pista fica suspensa sobre um fosso escuro ("FORA DO AR"),
-- com arquibancadas de manequins dos dois lados, treliças de luz no teto, telões nas paredes
-- e câmeras de TV na beira da pista. Tudo o que não se mexe e não é pista mora aqui.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)

local P = Kit.P
local Y = Config.Course.BaseY

local Studio = {}

-- medidas do galpão
local X_HALF = 140
local Z_BACK = -150
local Z_FRONT = 780
local FLOOR_Y = 46
local CEIL_Y = 222
local TRUSS_Y = 142

Studio.Bounds = { xHalf = X_HALF, zBack = Z_BACK, zFront = Z_FRONT, floorY = FLOOR_Y, ceilY = CEIL_Y }

local rng = Random.new(77)

local function atmosphere()
	for _, child in Lighting:GetChildren() do
		if child:IsA("PostEffect") or child:IsA("Atmosphere") or child:IsA("Sky") then
			child:Destroy()
		end
	end
	Lighting.ClockTime = 0
	Lighting.Brightness = 0
	Lighting.Ambient = Color3.fromRGB(104, 88, 132)
	Lighting.OutdoorAmbient = Color3.fromRGB(112, 96, 140)
	Lighting.EnvironmentDiffuseScale = 0.4
	Lighting.EnvironmentSpecularScale = 0.6
	Lighting.ExposureCompensation = 0.25
	Lighting.GlobalShadows = true

	-- névoa de palco: é ela que faz o facho dos refletores aparecer
	local atmo = Instance.new("Atmosphere")
	atmo.Density = 0.28
	atmo.Offset = 0
	atmo.Color = Color3.fromRGB(92, 62, 120)
	atmo.Decay = Color3.fromRGB(40, 22, 60)
	atmo.Glare = 0
	atmo.Haze = 1.2
	atmo.Parent = Lighting

	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.9
	bloom.Size = 28
	bloom.Threshold = 1.1
	bloom.Parent = Lighting

	local cc = Instance.new("ColorCorrectionEffect")
	cc.Contrast = 0.14
	cc.Saturation = 0.22
	cc.Brightness = 0.03
	cc.TintColor = Color3.fromRGB(255, 240, 250)
	cc.Parent = Lighting
end

-- texto grande num SurfaceGui (letreiros pintados no chão, nas paredes, nos telões)
local function paint(gui: SurfaceGui, text: string, color: Color3, font: Enum.Font, props: { [string]: any }?)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Text = text
	t.TextColor3 = color
	t.Font = font
	t.TextScaled = true
	t.TextWrapped = true
	if props then
		for k, v in props do
			(t :: any)[k] = v
		end
	end
	t.Parent = gui
	return t
end

local function surface(part: BasePart, face: Enum.NormalId, ppu: number?): SurfaceGui
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppu or 10
	sg.LightInfluence = 0
	sg.Brightness = 1.4
	sg.Parent = part
	return sg
end

-- Fosso: chão escuro bem lá embaixo, com faixas vermelhas e "FORA DO AR" pintado
local function pit(parent: Instance)
	local f = Kit.folder(parent, "Fosso")
	local w = X_HALF * 2
	local len = Z_FRONT - Z_BACK
	local floor = Kit.part(f, Vector3.new(w, 4, len), CFrame.new(0, FLOOR_Y - 2, (Z_BACK + Z_FRONT) / 2), P.Deep, Enum.Material.DiamondPlate, { Name = "PitFloor" })
	floor.CastShadow = false
	-- faixas de perigo atravessando o fosso, uma a cada 60 studs
	for z = Z_BACK + 40, Z_FRONT - 40, 60 do
		Kit.deco(f, Vector3.new(w - 20, 0.2, 1.2), CFrame.new(0, FLOOR_Y + 0.1, z), P.Danger, Enum.Material.Neon)
	end
	-- letreiros no chão, legíveis de cima (quem cai lê antes de sumir)
	for z = Z_BACK + 70, Z_FRONT - 70, 120 do
		local plate = Kit.deco(f, Vector3.new(70, 0.2, 16), CFrame.new(0, FLOOR_Y + 0.12, z), P.Deep, Enum.Material.SmoothPlastic, { Name = "PitSign" })
		local sg = surface(plate, Enum.NormalId.Top, 8)
		paint(sg, "FORA DO AR", P.Danger, Enum.Font.FredokaOne, { Rotation = 180 })
		local glow = Kit.light(plate, "PointLight", { Color = P.Danger, Range = 40, Brightness = 2.2, Shadows = false })
		local _ = glow
	end
end

-- Paredes de veludo com nervuras acústicas e faixa de LED no rodapé
local function walls(parent: Instance)
	local f = Kit.folder(parent, "Paredes")
	local h = CEIL_Y - FLOOR_Y
	local midY = (CEIL_Y + FLOOR_Y) / 2
	local len = Z_FRONT - Z_BACK
	local zMid = (Z_BACK + Z_FRONT) / 2
	for _, side in { -1, 1 } do
		Kit.part(f, Vector3.new(4, h, len), CFrame.new(side * (X_HALF + 2), midY, zMid), P.Velvet, Enum.Material.Fabric, { Name = "SideWall" })
		-- nervuras verticais (painéis acústicos)
		for z = Z_BACK + 10, Z_FRONT - 10, 20 do
			Kit.deco(f, Vector3.new(1.6, h, 3), CFrame.new(side * (X_HALF - 0.6), midY, z), P.Night, Enum.Material.Metal)
		end
		-- colunas de luz pastel (cada 40 studs), dão ritmo às paredes escuras
		local wallColors = { P.Pink, P.Lilac, P.Mint, P.Sky }
		local k = 0
		for z = Z_BACK + 30, Z_FRONT - 30, 40 do
			k += 1
			Kit.deco(f, Vector3.new(0.5, 70, 1.2), CFrame.new(side * (X_HALF - 1.2), Y + 30, z), wallColors[k % #wallColors + 1], Enum.Material.Neon)
		end
		-- faixa de LED a meia altura, acompanha a pista
		Kit.deco(f, Vector3.new(0.4, 0.8, len), CFrame.new(side * (X_HALF - 1.6), Y + 64, zMid), P.Lilac, Enum.Material.Neon)
	end
	-- fundo e frente
	for _, z in { Z_BACK - 2, Z_FRONT + 2 } do
		Kit.part(f, Vector3.new(X_HALF * 2 + 8, h, 4), CFrame.new(0, midY, z), P.Velvet, Enum.Material.Fabric, { Name = "EndWall" })
	end
	-- teto escuro (não deixa o céu vazar)
	Kit.part(f, Vector3.new(X_HALF * 2 + 8, 4, len + 8), CFrame.new(0, CEIL_Y + 2, zMid), P.Deep, Enum.Material.Metal, { Name = "Ceiling", CastShadow = false })
end

-- Treliças do teto com refletores. Duas linhas compridas + travessas; os refletores miram a pista.
local function rig(parent: Instance, spotsAt: { Vector3 })
	local f = Kit.folder(parent, "Treliças")
	for _, x in { -24, 24 } do
		Kit.truss(f, Vector3.new(x, TRUSS_Y, Z_BACK + 40), Vector3.new(x, TRUSS_Y, Z_FRONT - 40), 5)
	end
	for z = Z_BACK + 60, Z_FRONT - 60, 110 do
		Kit.truss(f, Vector3.new(-X_HALF + 4, TRUSS_Y + 4, z), Vector3.new(X_HALF - 4, TRUSS_Y + 4, z), 4)
		-- cabos que penduram a travessa no teto
		for _, x in { -90, -24, 24, 90 } do
			Kit.tube(f, Vector3.new(x, TRUSS_Y + 6, z), Vector3.new(x, CEIL_Y, z), 0.15, P.Steel, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		end
	end
	local colors = { P.Pink, P.Mint, P.Lilac, P.Butter, P.Sky }
	for i, aim in spotsAt do
		local side = if i % 2 == 0 then 1 else -1
		local pos = Vector3.new(side * 24, TRUSS_Y - 3.5, aim.Z - 16)
		Kit.spot(f, pos, aim, colors[(i - 1) % #colors + 1], 6, 38, i % 4 == 1)
	end
end

-- Arquibancada: degraus de concreto escuro, bancos estofados por setor e manequins nos setores perto da ação
export type StandOpts = { z0: number, z1: number, rows: number, crowdEvery: number }
local SECTOR_COLORS = { P.Pink, P.Mint, P.Lilac, P.Butter }

local function stand(parent: Instance, side: number, o: StandOpts, sectorIndex: number)
	local f = Kit.model(parent, "Arquibancada")
	local len = o.z1 - o.z0
	local zMid = (o.z0 + o.z1) / 2
	local tint = SECTOR_COLORS[(sectorIndex - 1) % #SECTOR_COLORS + 1]
	local x0 = 44 -- primeira fileira
	for row = 0, o.rows - 1 do
		local x = side * (x0 + row * 6)
		local top = Y - 6 + row * 4.5
		-- degrau (vai até o fosso: parece uma estrutura de verdade, não uma prateleira solta)
		local stepH = top - FLOOR_Y
		Kit.part(f, Vector3.new(6, stepH, len), CFrame.new(x, FLOOR_Y + stepH / 2, zMid), P.Graphite, Enum.Material.Concrete, { Name = "Step" })
		-- banco estofado: assento + encosto
		Kit.deco(f, Vector3.new(2.4, 1, len - 2), CFrame.new(x + side * 0.6, top + 1.8, zMid), tint:Lerp(P.Velvet, 0.35), Enum.Material.Fabric)
		Kit.deco(f, Vector3.new(0.6, 2.6, len - 2), CFrame.new(x + side * 2.1, top + 3.1, zMid), tint:Lerp(P.Velvet, 0.5), Enum.Material.Fabric)
		-- pé do banco
		Kit.deco(f, Vector3.new(1.6, 1.3, len - 2), CFrame.new(x + side * 0.6, top + 0.65, zMid), P.Steel, Enum.Material.Metal)
		-- luzinhas no espelho do degrau (cara de auditório de TV)
		Kit.bulbs(f, Vector3.new(x - side * 3.05, top - 0.6, o.z0 + 2), Vector3.new(x - side * 3.05, top - 0.6, o.z1 - 2), 4, tint, 0.35)
		-- manequins: uma cabeça a cada `crowdEvery` studs, com falhas aleatórias (plateia nunca é perfeita)
		local z = o.z0 + 3
		while z < o.z1 - 2 do
			if rng:NextNumber() < 0.78 then
				local seat = CFrame.new(x + side * 0.6, top + 0.9, z) * CFrame.Angles(0, if side > 0 then math.rad(90) else math.rad(-90), 0)
				Kit.mannequin(f, seat, tint)
			end
			z += o.crowdEvery
		end
	end
	-- guarda-corpo na frente da arquibancada
	Kit.rail(f, Vector3.new(side * (x0 - 3.4), Y - 6, o.z0), Vector3.new(side * (x0 - 3.4), Y - 6, o.z1), P.Gold, tint)
	-- placa do setor
	local plate = Kit.deco(f, Vector3.new(0.4, 6, 18), CFrame.new(side * (x0 - 3.8), Y - 1, zMid), P.Night, Enum.Material.SmoothPlastic)
	local sg = surface(plate, if side > 0 then Enum.NormalId.Left else Enum.NormalId.Right, 12)
	paint(sg, "SETOR " .. string.char(64 + sectorIndex), tint, Enum.Font.FredokaOne, { Size = UDim2.fromScale(0.8, 0.6), Position = UDim2.fromScale(0.1, 0.2) })
	Kit.marquee(f, CFrame.new(side * (x0 - 4.1), Y - 1, zMid) * CFrame.Angles(0, math.rad(90), 0), 18.6, 6.6, 1.5, P.Butter)
end

-- Câmera de TV num tripé/pedestal: corpo, lente, luz vermelha "gravando"
function Studio.camera(parent: Instance, base: Vector3, look: Vector3, height: number?): Model
	local m = Kit.model(parent, "CameraTV")
	local h = height or 6
	-- pedestal: base em cruz com rodinhas, coluna
	for a = 0, 2 do
		local ang = a * math.pi * 2 / 3
		local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
		Kit.tube(m, base + Vector3.new(0, 0.6, 0), base + d * 2.6 + Vector3.new(0, 0.4, 0), 0.4, P.Graphite, Enum.Material.Metal, { CanCollide = false })
		Kit.ball(m, 0.6, base + d * 2.6 + Vector3.new(0, 0.3, 0), P.Deep, Enum.Material.Rubber, { CanCollide = false })
	end
	Kit.tube(m, base + Vector3.new(0, 0.5, 0), base + Vector3.new(0, h, 0), 0.7, P.Steel, Enum.Material.Metal, { CanCollide = false })
	local head = CFrame.lookAt(base + Vector3.new(0, h + 1.2, 0), look)
	Kit.deco(m, Vector3.new(2, 2.2, 3.6), head, P.Graphite, Enum.Material.SmoothPlastic)
	Kit.deco(m, Vector3.new(1.6, 0.4, 3), head * CFrame.new(0, 1.3, 0.2), P.Steel, Enum.Material.Metal) -- alça
	Kit.cyl(m, 1.6, 1.5, head * CFrame.new(0, 0, -2.4) * CFrame.Angles(0, math.rad(90), 0), P.Deep, Enum.Material.Metal, { CanCollide = false })
	Kit.cyl(m, 0.15, 1.2, head * CFrame.new(0, 0, -3.25) * CFrame.Angles(0, math.rad(90), 0), P.Sky, Enum.Material.Glass, { CanCollide = false, Reflectance = 0.4 })
	-- visor traseiro e lâmpada "no ar"
	Kit.deco(m, Vector3.new(1.6, 1.2, 0.2), head * CFrame.new(0, 0.2, 1.85), P.Mint, Enum.Material.Neon)
	Kit.ball(m, 0.5, (head * CFrame.new(0.7, 1.25, -1.4)).Position, P.Danger, Enum.Material.Neon, { CanCollide = false, CastShadow = false, Name = "Tally" })
	-- braço de manopla
	Kit.tube(m, (head * CFrame.new(0.4, -0.4, 1.6)).Position, (head * CFrame.new(1.8, -1.2, 3.6)).Position, 0.25, P.Steel, Enum.Material.Metal, { CanCollide = false })
	return m
end

-- Telão de parede com moldura e luzes; o conteúdo é desenhado por quem chama
function Studio.wallScreen(parent: Instance, cf: CFrame, w: number, h: number): SurfaceGui
	local m = Kit.model(parent, "Telao")
	local _, sg = Kit.screen(m, cf, w, h, 8)
	Kit.bezel(m, cf * CFrame.new(0, 0, 0.3), w, h, P.Graphite, 1.4)
	Kit.bulbs(m, (cf * CFrame.new(-w / 2 - 1.4, -h / 2 - 1.4, -0.4)).Position, (cf * CFrame.new(w / 2 + 1.4, -h / 2 - 1.4, -0.4)).Position, 2.4, P.Butter, 0.55)
	return sg
end

-- Conteúdo padrão dos telões: logotipo do programa sobre fundo listrado
function Studio.logoCard(sg: SurfaceGui, sub: string?)
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = P.Night
	bg.BorderSizePixel = 0
	bg.Parent = sg
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, P.Velvet),
		ColorSequenceKeypoint.new(0.5, P.Night),
		ColorSequenceKeypoint.new(1, P.Velvet),
	})
	grad.Rotation = 90
	grad.Parent = bg
	-- raios de sol atrás do logo (marca de programa de auditório)
	for i = 0, 11 do
		local ray = Instance.new("Frame")
		ray.AnchorPoint = Vector2.new(0.5, 0.5)
		ray.Position = UDim2.fromScale(0.5, 0.48)
		ray.Size = UDim2.new(2, 0, 0, 14)
		ray.Rotation = i * 15
		ray.BackgroundColor3 = if i % 2 == 0 then P.HotPink else P.Lilac
		ray.BackgroundTransparency = 0.82
		ray.BorderSizePixel = 0
		ray.Parent = bg
	end
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Position = UDim2.fromScale(0.5, 0.42)
	title.Size = UDim2.fromScale(0.9, 0.46)
	title.Text = "TOMA MEU\nLUGAR"
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextWrapped = true
	title.TextColor3 = P.Butter
	title.LineHeight = 0.86
	title.Rotation = -4
	title.Parent = bg
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 6
	stroke.Color = P.HotPink
	stroke.Parent = title
	local tag = Instance.new("TextLabel")
	tag.BackgroundColor3 = P.Danger
	tag.BorderSizePixel = 0
	tag.AnchorPoint = Vector2.new(0.5, 0.5)
	tag.Position = UDim2.fromScale(0.5, 0.82)
	tag.Size = UDim2.fromScale(0.5, 0.13)
	tag.Text = sub or "● AO VIVO"
	tag.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
	tag.TextScaled = true
	tag.TextWrapped = true
	tag.TextColor3 = P.White
	tag.Parent = bg
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.3, 0)
	corner.Parent = tag
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.14, 0)
	pad.PaddingBottom = UDim.new(0.14, 0)
	pad.Parent = tag
end

export type StudioInfo = {
	root: Folder,
	screens: { SurfaceGui },
}

-- `spotTargets`: onde os refletores miram (o percurso passa a lista). `stands`: trechos com plateia.
function Studio.build(root: Folder, spotTargets: { Vector3 }, stands: { StandOpts }): StudioInfo
	atmosphere()
	local f = Kit.folder(root, "Estudio")
	pit(f)
	walls(f)
	rig(f, spotTargets)
	local crowd = Kit.folder(f, "Plateia")
	for i, o in stands do
		stand(crowd, -1, o, i)
		stand(crowd, 1, o, i + 2)
	end
	-- telões nas paredes, acima das arquibancadas
	local screens: { SurfaceGui } = {}
	local tf = Kit.folder(f, "Teloes")
	for z = 60, Z_FRONT - 140, 170 do
		for _, side in { -1, 1 } do
			local cf = CFrame.new(side * (X_HALF - 3), Y + 52, z) * CFrame.Angles(0, if side > 0 then math.rad(90) else math.rad(-90), 0)
			local sg = Studio.wallScreen(tf, cf, 56, 30)
			Studio.logoCard(sg)
			table.insert(screens, sg)
		end
	end
	-- telão gigante no fundo, atrás da chegada
	local big = Studio.wallScreen(tf, CFrame.new(0, Y + 64, Z_FRONT - 4), 84, 44)
	Studio.logoCard(big, "● GRANDE FINAL")
	table.insert(screens, big)
	return { root = f, screens = screens }
end

return Studio

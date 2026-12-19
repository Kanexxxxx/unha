--!strict
-- Monta o observatório flutuante por código: lobby, percurso, mar, luz e decoração.
-- As armadilhas ficam em Traps.luau; aqui só a parte que não se mexe.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local C = Config.Colors
local Y = Config.Course.BaseY

export type Waypoint = { pos: Vector3, jump: boolean }

export type Course = {
	root: Folder,
	lobbySpawn: CFrame,
	startSpawns: { CFrame },
	checkpoints: { CFrame }, -- índice 1 = largada, depois o começo de cada trecho
	checkpointZ: { number },
	finishZ: number,
	startBarrier: BasePart,
	ecoPark: CFrame,
	waypoints: { Waypoint },
}

local MapBuilder = {}

local rng = Random.new(1907)

type PartProps = {
	Name: string?,
	Size: Vector3,
	CFrame: CFrame,
	Color: Color3?,
	Material: Enum.Material?,
	Shape: Enum.PartType?,
	Transparency: number?,
	CanCollide: boolean?,
	CastShadow: boolean?,
	Reflectance: number?,
}

local function part(parent: Instance, p: PartProps): Part
	local x = Instance.new("Part")
	x.Name = p.Name or "Part"
	x.Anchored = true
	x.Size = p.Size
	x.CFrame = p.CFrame
	x.Color = p.Color or C.Stone
	x.Material = p.Material or Enum.Material.Slate
	if p.Shape then
		x.Shape = p.Shape
	end
	x.Transparency = p.Transparency or 0
	x.CanCollide = if p.CanCollide == nil then true else p.CanCollide
	x.CastShadow = if p.CastShadow == nil then true else p.CastShadow
	x.Reflectance = p.Reflectance or 0
	x.TopSurface = Enum.SurfaceType.Smooth
	x.BottomSurface = Enum.SurfaceType.Smooth
	x.Parent = parent
	return x
end
MapBuilder.part = part

local function folder(parent: Instance, name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

-- Plataforma com borda de bronze: o topo fica exatamente na altura `top`.
local function platform(parent: Instance, center: Vector3, size: Vector3, color: Color3?, material: Enum.Material?): Part
	local top = center.Y
	local base = part(parent, {
		Name = "Floor",
		Size = size,
		CFrame = CFrame.new(center.X, top - size.Y / 2, center.Z),
		Color = color or C.Stone,
		Material = material or Enum.Material.Limestone,
	})
	-- friso de bronze nas laterais, para ler a borda até em tela pequena
	for _, side in { -1, 1 } do
		part(parent, {
			Name = "Trim",
			Size = Vector3.new(0.6, 0.5, size.Z),
			CFrame = CFrame.new(center.X + side * (size.X / 2 - 0.3), top + 0.05, center.Z),
			Color = C.Brass,
			Material = Enum.Material.Metal,
			CanCollide = false,
			CastShadow = false,
		})
	end
	return base
end
MapBuilder.platform = platform

-- Rocha flutuante debaixo de cada plataforma: dá peso visual e esconde o "vazio" de cubo solto.
local function rockUnder(parent: Instance, center: Vector3, width: number, length: number)
	local pieces = math.max(2, math.floor(length / 14))
	for i = 1, pieces do
		local t = (i - 0.5) / pieces
		local z = center.Z - length / 2 + t * length
		local w = width * rng:NextNumber(0.55, 0.95)
		local h = rng:NextNumber(7, 16)
		part(parent, {
			Name = "Rock",
			Size = Vector3.new(w, h, length / pieces * rng:NextNumber(0.9, 1.25)),
			CFrame = CFrame.new(center.X + rng:NextNumber(-2, 2), center.Y - 2 - h / 2, z)
				* CFrame.Angles(rng:NextNumber(-0.12, 0.12), rng:NextNumber(-0.3, 0.3), rng:NextNumber(-0.2, 0.2)),
			Color = C.StoneDark:Lerp(C.Ink, rng:NextNumber(0, 0.45)),
			Material = Enum.Material.Basalt,
			CanCollide = false,
		})
		-- ponta de baixo, mais estreita
		if rng:NextNumber() < 0.7 then
			local h2 = rng:NextNumber(5, 11)
			part(parent, {
				Name = "RockTip",
				Size = Vector3.new(w * 0.45, h2, length / pieces * 0.5),
				CFrame = CFrame.new(center.X + rng:NextNumber(-3, 3), center.Y - 2 - h - h2 / 2 + 1, z)
					* CFrame.Angles(rng:NextNumber(-0.25, 0.25), rng:NextNumber(0, math.pi), rng:NextNumber(-0.25, 0.25)),
				Color = C.Ink,
				Material = Enum.Material.Basalt,
				CanCollide = false,
			})
		end
	end
end
MapBuilder.rockUnder = rockUnder

local function lantern(parent: Instance, pos: Vector3, withLight: boolean)
	part(parent, {
		Name = "LanternPole",
		Size = Vector3.new(0.5, 7, 0.5),
		CFrame = CFrame.new(pos + Vector3.new(0, 3.5, 0)),
		Color = C.Brass,
		Material = Enum.Material.Metal,
		CanCollide = false,
	})
	local bulb = part(parent, {
		Name = "Lantern",
		Size = Vector3.new(1.6, 1.6, 1.6),
		CFrame = CFrame.new(pos + Vector3.new(0, 7.4, 0)),
		Color = C.Amber,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		CanCollide = false,
		CastShadow = false,
	})
	if withLight then
		local light = Instance.new("PointLight")
		light.Color = C.Amber
		light.Range = 18
		light.Brightness = 1.6
		light.Shadows = false
		light.Parent = bulb
	end
end

local function sign(parent: Instance, cf: CFrame, text: string, sub: string?)
	local board = part(parent, {
		Name = "Sign",
		Size = Vector3.new(14, 4.4, 0.6),
		CFrame = cf,
		Color = C.Ink,
		Material = Enum.Material.Wood,
		CanCollide = false,
	})
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.2
	gui.Parent = board
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.fromScale(1, if sub then 0.62 else 1)
	title.Text = text
	title.TextScaled = true
	title.FontFace = Font.fromEnum(Enum.Font.LuckiestGuy)
	title.TextColor3 = C.Amber
	title.Parent = gui
	if sub then
		local s = Instance.new("TextLabel")
		s.BackgroundTransparency = 1
		s.Position = UDim2.fromScale(0.05, 0.6)
		s.Size = UDim2.fromScale(0.9, 0.34)
		s.Text = sub
		s.TextScaled = true
		s.FontFace = Font.fromEnum(Enum.Font.Sarpanch)
		s.TextColor3 = C.Cream
		s.Parent = gui
	end
end
MapBuilder.sign = sign

-- Anel feito de segmentos (o Roblox não tem toro): usado na esfera armilar da chegada.
local function ring(parent: Instance, center: CFrame, radius: number, thickness: number, color: Color3, spin: Vector3)
	local model = Instance.new("Model")
	model.Name = "Ring"
	local segments = 28
	local segLen = 2 * math.pi * radius / segments * 1.08
	local first: Part? = nil
	for i = 1, segments do
		local a = (i / segments) * math.pi * 2
		local p = part(model, {
			Name = "Seg",
			Size = Vector3.new(thickness, thickness, segLen),
			CFrame = center * CFrame.Angles(0, a, 0) * CFrame.new(radius, 0, 0),
			Color = color,
			Material = Enum.Material.Metal,
			CanCollide = false,
			CastShadow = false,
		})
		first = first or p
	end
	-- pivô no centro: o cliente gira o modelo inteiro em volta dele
	local pivot = part(model, {
		Name = "Pivot",
		Size = Vector3.new(0.2, 0.2, 0.2),
		CFrame = center,
		Transparency = 1,
		CanCollide = false,
	})
	model.PrimaryPart = pivot
	model:SetAttribute("Spin", spin)
	model.Parent = parent
end

local function setupAtmosphere()
	for _, child in Lighting:GetChildren() do
		if child:IsA("PostEffect") or child:IsA("Atmosphere") or child:IsA("Sky") then
			child:Destroy()
		end
	end
	local atmo = Instance.new("Atmosphere")
	atmo.Density = 0.34
	atmo.Offset = 0.22
	atmo.Color = Color3.fromRGB(255, 205, 160)
	atmo.Decay = Color3.fromRGB(96, 128, 132)
	atmo.Glare = 0.55
	atmo.Haze = 1.7
	atmo.Parent = Lighting

	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.7
	bloom.Size = 30
	bloom.Threshold = 1.4
	bloom.Parent = Lighting

	local rays = Instance.new("SunRaysEffect")
	rays.Intensity = 0.11
	rays.Spread = 0.75
	rays.Parent = Lighting

	local cc = Instance.new("ColorCorrectionEffect")
	cc.Contrast = 0.12
	cc.Saturation = 0.14
	cc.Brightness = 0.02
	cc.TintColor = Color3.fromRGB(255, 243, 230)
	cc.Parent = Lighting

	local terrain = Workspace.Terrain
	terrain.WaterColor = Color3.fromRGB(16, 92, 96)
	terrain.WaterTransparency = 0.35
	terrain.WaterReflectance = 1
	terrain.WaterWaveSize = 0.3
	terrain.WaterWaveSpeed = 7

	local clouds = terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
	clouds.Cover = 0.6
	clouds.Density = 0.55
	clouds.Color = Color3.fromRGB(255, 226, 205)
	clouds.Parent = terrain

	-- mar lá embaixo: cair tem destino visível, não um vazio cinza
	terrain:FillBlock(CFrame.new(0, 18, 170), Vector3.new(1100, 8, 1300), Enum.Material.Water)
end

local function islandsFar(parent: Instance)
	-- ilhas distantes no horizonte, só silhueta, dão profundidade à cena
	for i = 1, 14 do
		local side = if i % 2 == 0 then 1 else -1
		local x = side * rng:NextNumber(110, 260)
		local z = rng:NextNumber(-120, 520)
		local y = rng:NextNumber(40, 150)
		local s = rng:NextNumber(18, 44)
		part(parent, {
			Name = "FarIsland",
			Size = Vector3.new(s, s * 0.35, s * rng:NextNumber(0.7, 1.3)),
			CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0),
			Color = C.Stone:Lerp(C.Amber, 0.15),
			Material = Enum.Material.Limestone,
			CanCollide = false,
		})
		rockUnder(parent, Vector3.new(x, y - s * 0.17, z), s * 0.8, s)
	end
end

local function buildLobby(parent: Instance): CFrame
	local lobby = folder(parent, "Lobby")
	local center = Vector3.new(0, Y, -72)
	platform(lobby, center, Vector3.new(70, 4, 48), C.Cream, Enum.Material.Marble)
	rockUnder(lobby, center, 60, 48)
	-- mosaico de rosa-dos-ventos no piso
	part(lobby, {
		Name = "Compass",
		Size = Vector3.new(0.2, 22, 22),
		CFrame = CFrame.new(center + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = C.Teal,
		Material = Enum.Material.Glass,
		Shape = Enum.PartType.Cylinder,
		CanCollide = false,
		CastShadow = false,
	})
	for i = 0, 7 do
		local a = i * math.pi / 4
		part(lobby, {
			Name = "CompassRay",
			Size = Vector3.new(1.2, 0.25, if i % 2 == 0 then 18 else 11),
			CFrame = CFrame.new(center + Vector3.new(0, 0.14, 0)) * CFrame.Angles(0, a, 0),
			Color = C.Amber,
			Material = Enum.Material.Neon,
			CanCollide = false,
			CastShadow = false,
		})
	end
	-- colunas e arco
	for _, x in { -30, -15, 15, 30 } do
		part(lobby, {
			Name = "Column",
			Size = Vector3.new(3, 16, 3),
			CFrame = CFrame.new(x, Y + 8, -94),
			Color = C.Cream,
			Material = Enum.Material.Marble,
		})
	end
	part(lobby, {
		Name = "Lintel",
		Size = Vector3.new(66, 2.4, 4),
		CFrame = CFrame.new(0, Y + 17, -94),
		Color = C.Brass,
		Material = Enum.Material.Metal,
	})
	sign(lobby, CFrame.new(0, Y + 11, -93.4), "TOMA MEU LUGAR", "caiu? vira Eco. derrubou? toma o lugar.")
	for _, x in { -32, 32 } do
		for _, z in { -88, -56 } do
			lantern(lobby, Vector3.new(x, Y, z), true)
		end
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.CFrame = CFrame.new(center + Vector3.new(0, 0.5, 6))
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = lobby

	return CFrame.new(center + Vector3.new(0, 4, 6)) * CFrame.Angles(0, math.pi, 0)
end

local function sectionDecor(parent: Instance, z0: number, z1: number, halfWidth: number, label: string, sub: string)
	sign(parent, CFrame.new(halfWidth + 6, Y + 6, z0 + 2) * CFrame.Angles(0, math.rad(-120), 0), label, sub)
	for z = z0 + 6, z1 - 4, 22 do
		for _, side in { -1, 1 } do
			lantern(parent, Vector3.new(side * (halfWidth + 1.6), Y - 0.5, z), z % 44 < 22)
		end
	end
end

function MapBuilder.build(): Course
	local existing = Workspace:FindFirstChild("Course")
	if existing then
		existing:Destroy()
	end
	local root = folder(Workspace, "Course")
	local static = folder(root, "Static")
	folder(root, "Traps")

	setupAtmosphere()
	islandsFar(static)
	local lobbySpawn = buildLobby(static)

	-- Largada
	local start = folder(static, "Start")
	platform(start, Vector3.new(0, Y, 0), Vector3.new(30, 4, 28), C.Cream, Enum.Material.Marble)
	rockUnder(start, Vector3.new(0, Y, 0), 26, 28)
	local barrier = part(start, {
		Name = "StartBarrier",
		Size = Vector3.new(30, 10, 0.6),
		CFrame = CFrame.new(0, Y + 5, 14),
		Color = C.Teal,
		Material = Enum.Material.ForceField,
		Transparency = 0.2,
		CastShadow = false,
	})
	sign(start, CFrame.new(0, Y + 13, 14) * CFrame.Angles(0, math.pi, 0), "LARGADA", "corra. ou caia e tome um lugar.")
	part(start, {
		Name = "StartArchL",
		Size = Vector3.new(2, 14, 2),
		CFrame = CFrame.new(-15, Y + 7, 14),
		Color = C.Brass,
		Material = Enum.Material.Metal,
	})
	part(start, {
		Name = "StartArchR",
		Size = Vector3.new(2, 14, 2),
		CFrame = CFrame.new(15, Y + 7, 14),
		Color = C.Brass,
		Material = Enum.Material.Metal,
	})

	local startSpawns = {}
	for i = 0, 7 do
		local x = -10.5 + (i % 4) * 7
		local z = if i < 4 then 2 else -5
		table.insert(startSpawns, CFrame.new(x, Y + 3, z))
	end

	-- Trechos do percurso (o chão; as armadilhas são montadas em Traps.luau)
	local sections = folder(static, "Sections")

	-- 1. Pêndulos: z 20..100
	platform(sections, Vector3.new(0, Y, 60), Vector3.new(16, 3, 80), C.Stone, Enum.Material.Limestone)
	rockUnder(sections, Vector3.new(0, Y, 60), 14, 80)
	sectionDecor(sections, 20, 100, 8, "1 · PÊNDULOS", "o relógio bate em você")

	-- 2. Ladrilhos: z 106..170 (o piso é a própria armadilha)
	rockUnder(sections, Vector3.new(0, Y, 138), 14, 64)
	sectionDecor(sections, 106, 170, 8, "2 · LADRILHOS", "nem todo chão é chão")

	-- 3. Ponte do vento: z 176..246
	for z = 176, 240, 8 do
		part(sections, {
			Name = "GlassBridge",
			Size = Vector3.new(6, 1, 7.8),
			CFrame = CFrame.new(0, Y - 0.5, z + 4),
			Color = Color3.fromRGB(190, 240, 236),
			Material = Enum.Material.Glass,
			Transparency = 0.35,
			Reflectance = 0.15,
		})
		part(sections, {
			Name = "BridgeRib",
			Size = Vector3.new(7, 0.6, 0.6),
			CFrame = CFrame.new(0, Y - 1.2, z),
			Color = C.Brass,
			Material = Enum.Material.Metal,
			CanCollide = false,
		})
	end
	sectionDecor(sections, 176, 246, 3, "3 · PONTE DO VENTO", "segure firme")

	-- 4. Pistões: z 252..322
	platform(sections, Vector3.new(0, Y, 287), Vector3.new(20, 3, 70), C.Stone, Enum.Material.Limestone)
	rockUnder(sections, Vector3.new(0, Y, 287), 18, 70)
	sectionDecor(sections, 252, 322, 10, "4 · PISTÕES", "a parede tem pressa")

	-- 5. Varredor: disco centrado em z 355, raio 26
	local disc = part(sections, {
		Name = "SweeperDisc",
		Size = Vector3.new(3, 52, 52),
		CFrame = CFrame.new(0, Y - 1.5, 355) * CFrame.Angles(0, 0, math.rad(90)),
		Color = C.Cream,
		Material = Enum.Material.Marble,
		Shape = Enum.PartType.Cylinder,
	})
	part(sections, {
		Name = "SweeperRim",
		Size = Vector3.new(0.4, 53, 53),
		CFrame = disc.CFrame * CFrame.new(1.1, 0, 0), -- abaixo do topo: só o aro aparece
		Color = C.Brass,
		Material = Enum.Material.Metal,
		Shape = Enum.PartType.Cylinder,
		CanCollide = false,
		CastShadow = false,
	})
	rockUnder(sections, Vector3.new(0, Y, 355), 40, 46)
	sign(sections, CFrame.new(30, Y + 6, 332) * CFrame.Angles(0, math.rad(-120), 0), "5 · VARREDOR", "pule na hora certa")

	-- Chegada: z 387..420
	local finish = folder(static, "Finish")
	platform(finish, Vector3.new(0, Y, 404), Vector3.new(30, 4, 34), C.Cream, Enum.Material.Marble)
	rockUnder(finish, Vector3.new(0, Y, 404), 26, 34)
	for _, x in { -12, 12 } do
		part(finish, {
			Name = "GatePillar",
			Size = Vector3.new(3, 18, 3),
			CFrame = CFrame.new(x, Y + 9, 398),
			Color = C.Brass,
			Material = Enum.Material.Metal,
		})
	end
	part(finish, {
		Name = "GateBeam",
		Size = Vector3.new(27, 2, 3),
		CFrame = CFrame.new(0, Y + 18, 398),
		Color = C.Amber,
		Material = Enum.Material.Neon,
		CastShadow = false,
	})
	part(finish, {
		Name = "FinishLine",
		Size = Vector3.new(24, 0.2, 2),
		CFrame = CFrame.new(0, Y + 0.1, 398),
		Color = C.Amber,
		Material = Enum.Material.Neon,
		CanCollide = false,
		CastShadow = false,
	})
	sign(finish, CFrame.new(0, Y + 22, 398) * CFrame.Angles(0, math.pi, 0), "CHEGADA")
	-- esfera armilar: a peça que se vê de longe e diz "é ali"
	local armCenter = CFrame.new(0, Y + 30, 416)
	ring(finish, armCenter, 9, 0.8, C.Brass, Vector3.new(0, 18, 0))
	ring(finish, armCenter * CFrame.Angles(math.rad(70), 0, 0), 8, 0.7, C.Amber, Vector3.new(22, 0, 0))
	ring(finish, armCenter * CFrame.Angles(0, 0, math.rad(60)), 7, 0.6, C.Teal, Vector3.new(0, 0, -26))
	local core = part(finish, {
		Name = "ArmillaryCore",
		Size = Vector3.new(4, 4, 4),
		CFrame = armCenter,
		Color = C.Amber,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		CanCollide = false,
		CastShadow = false,
	})
	local coreLight = Instance.new("PointLight")
	coreLight.Color = C.Amber
	coreLight.Range = 40
	coreLight.Brightness = 3
	coreLight.Parent = core

	-- Parque dos Ecos: caixa escondida onde o corpo de quem caiu espera, enquanto a câmera voa pelas armadilhas
	local park = folder(static, "EcoPark")
	local parkCenter = Vector3.new(0, Y + 220, -260)
	part(park, {
		Name = "ParkFloor",
		Size = Vector3.new(40, 2, 40),
		CFrame = CFrame.new(parkCenter - Vector3.new(0, 1, 0)),
		Transparency = 1,
	})

	-- Pontos de retorno: o começo de cada trecho
	local checkpointZ = { 0, 22, 108, 178, 254, 331, 392 }
	local checkpoints = {}
	for _, z in checkpointZ do
		table.insert(checkpoints, CFrame.new(0, Y + 3, z))
	end

	-- Caminho dos bots: alvo + "pule aqui"
	local wp: { Waypoint } = {}
	local function add(x: number, z: number, jump: boolean?)
		table.insert(wp, { pos = Vector3.new(x, Y, z), jump = jump == true })
	end
	add(0, 12, true) -- fim da largada (borda em z 14)
	add(0, 24)
	add(0, 60)
	add(0, 98, true)
	add(0, 110)
	add(rng:NextNumber(-4, 4), 140)
	add(0, 168, true)
	add(0, 180)
	add(0, 244, true)
	add(0, 256)
	add(0, 320, true)
	add(10, 334)
	add(14, 355)
	add(8, 378, true)
	add(0, 392)
	add(0, 408)

	return {
		root = root,
		lobbySpawn = lobbySpawn,
		startSpawns = startSpawns,
		checkpoints = checkpoints,
		checkpointZ = checkpointZ,
		finishZ = 398,
		startBarrier = barrier,
		ecoPark = CFrame.new(parkCenter + Vector3.new(0, 3, 0)),
		waypoints = wp,
	}
end

return MapBuilder

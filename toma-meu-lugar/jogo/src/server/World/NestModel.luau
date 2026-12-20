--!strict
-- Um ninho do quintal: deque de madeira redondo, cerca de estaca pintada na cor do ninho, portão
-- de pilastras com a placa do dono, cofrinho de porquinho no meio, vagas de palha em volta,
-- saco de pancada e o botão do cadeado. Quando trancado, barras de luz fecham o portão.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)

local P = Kit.P

local NestModel = {}

NestModel.Colors = { P.Tomato, P.Egg, P.Sky, P.Turquoise, P.Pink, P.Lilac, P.Grass, P.Tile }

export type Info = {
	model: Model,
	frame: CFrame,
	color: Color3,
	slots: { CFrame }, -- onde o ovo/Treco fica (base apoiada)
	slotParts: { BasePart },
	piggy: BasePart,
	bag: BasePart,
	lockButton: BasePart,
	barrier: { BasePart },
	nameLabel: TextLabel,
	subLabel: TextLabel,
	spawn: CFrame,
	floorY: number,
}

local FENCE_R = 21.4
local DECK_R = 23
local FLOOR = 1.2
local GATE_HALF = 5.2 -- metade da abertura do portão (studs)

local function nc(props: Kit.Props?): Kit.Props
	local t: Kit.Props = { CanCollide = false, CanQuery = false, CanTouch = false }
	if props then
		for k, v in props do
			t[k] = v
		end
	end
	return t
end

local function textOn(part: BasePart, face: Enum.NormalId, ppu: number): Frame
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppu
	sg.LightInfluence = 0.4
	sg.Parent = part
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromScale(1, 1)
	f.Parent = sg
	return f
end

local function piggyBank(parent: Instance, cf: CFrame): BasePart
	local m = Kit.model(parent, "Cofrinho")
	local pink = Color3.fromRGB(255, 150, 190)
	local pinkDeep = Color3.fromRGB(232, 96, 150)
	-- fardo de feno redondo de pedestal
	Kit.cyl(m, 2.2, 7.4, cf * CFrame.new(0, 1.1, 0) * CFrame.Angles(0, 0, math.rad(90)), P.Straw, Enum.Material.Fabric)
	for i = 0, 2 do
		Kit.cyl(m, 0.12, 7.5, cf * CFrame.new(0, 0.4 + i * 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)), P.StrawDark, Enum.Material.Fabric, nc())
	end
	local base = cf * CFrame.new(0, 2.2, 0)
	-- corpo
	local body = Kit.ellipsoid(m, Vector3.new(5.2, 4.4, 6.6), base * CFrame.new(0, 2.6, 0), pink, Enum.Material.SmoothPlastic, { Name = "PiggyBody" })
	-- patas
	for _, x in { -1.5, 1.5 } do
		for _, z in { -1.8, 1.8 } do
			Kit.cyl(m, 1.4, 1.3, base * CFrame.new(x, 0.7, z) * CFrame.Angles(0, 0, math.rad(90)), pinkDeep, Enum.Material.SmoothPlastic, nc())
		end
	end
	-- focinho (olha para -Z, para o portão)
	Kit.cyl(m, 0.9, 2, base * CFrame.new(0, 2.5, -3.4) * CFrame.Angles(0, math.rad(90), 0), pinkDeep, Enum.Material.SmoothPlastic, nc())
	for _, x in { -0.35, 0.35 } do
		Kit.ball(m, 0.36, (base * CFrame.new(x, 2.5, -3.86)).Position, P.Ink, Enum.Material.SmoothPlastic, nc())
	end
	-- olhos
	for _, x in { -1.2, 1.2 } do
		Kit.eye(m, base * CFrame.new(x, 3.6, -2.75) * CFrame.Angles(math.rad(-15), x * -0.25, 0), 0.9)
	end
	-- orelhas
	for _, x in { -1.5, 1.5 } do
		Kit.wedge(m, Vector3.new(0.3, 1.3, 1.1), base * CFrame.new(x, 5, -1.6) * CFrame.Angles(math.rad(-20), 0, x * -0.3), pinkDeep, Enum.Material.SmoothPlastic, nc())
	end
	-- fenda das moedas em cima e moeda entrando
	Kit.part(m, Vector3.new(0.4, 0.2, 2), base * CFrame.new(0, 4.8, 0.4), P.Ink, Enum.Material.SmoothPlastic, nc())
	Kit.cyl(m, 0.25, 1.4, base * CFrame.new(0, 5.2, 0.4) * CFrame.Angles(0, math.rad(90), 0), P.Gold, Enum.Material.Metal, nc({ Name = "Coin" }))
	-- rabinho enrolado
	local tail = base * CFrame.new(0, 3, 3.3)
	for i = 0, 5 do
		local a = i / 5 * math.pi * 1.6
		Kit.ball(m, 0.45, (tail * CFrame.new(math.cos(a) * 0.45, math.sin(a) * 0.45, i * 0.12)).Position, pinkDeep, Enum.Material.SmoothPlastic, nc())
	end
	-- bochechas
	for _, x in { -1.9, 1.9 } do
		Kit.ellipsoid(m, Vector3.new(0.9, 0.6, 0.2), base * CFrame.new(x, 2.9, -2.7) * CFrame.Angles(0, x * -0.4, 0), pinkDeep, Enum.Material.SmoothPlastic, nc())
	end
	return body
end

local function strawCup(parent: Instance, cf: CFrame, index: number): BasePart
	local m = Kit.model(parent, "Vaga" .. index)
	-- almofadinha + coroa de palha
	local pad = Kit.cyl(m, 0.6, 5.2, cf * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.rad(90)), P.StrawDark, Enum.Material.Fabric, { Name = "Pad" })
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		Kit.ellipsoid(m, Vector3.new(1.9, 0.9, 1.1), cf * CFrame.new(math.cos(a) * 2.3, 0.75, math.sin(a) * 2.3) * CFrame.Angles(0, -a + math.pi / 2, 0.25), if i % 2 == 0 then P.Straw else P.StrawDark, Enum.Material.Fabric, nc())
	end
	-- fiapos soltos
	for i = 0, 3 do
		local a = i * 1.7
		Kit.tube(m, (cf * CFrame.new(math.cos(a) * 2.6, 0.9, math.sin(a) * 2.6)).Position, (cf * CFrame.new(math.cos(a) * 3.4, 1.3, math.sin(a) * 3.4)).Position, 0.08, P.Straw, Enum.Material.Fabric, nc())
	end
	-- estaca com o número da vaga
	local stake = cf * CFrame.new(0, 0, 3.6)
	Kit.part(m, Vector3.new(0.3, 2.4, 0.3), stake * CFrame.new(0, 1.2, 0), P.WoodDark, Enum.Material.Wood, nc())
	local plate = Kit.part(m, Vector3.new(1.4, 1, 0.15), stake * CFrame.new(0, 2.4, -0.2), P.Paper, Enum.Material.Wood, nc({ Name = "NumberPlate" }))
	local f = textOn(plate, Enum.NormalId.Front, 60)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Text = tostring(index)
	t.TextScaled = true
	t.Font = Enum.Font.FredokaOne
	t.TextColor3 = P.Ink
	t.Parent = f
	pad:SetAttribute("Slot", index)
	return pad
end

local function punchingBag(parent: Instance, cf: CFrame): BasePart
	local m = Kit.model(parent, "SacoDePancada")
	-- forca de madeira em L
	Kit.part(m, Vector3.new(0.8, 10, 0.8), cf * CFrame.new(2.6, 5, 0), P.WoodDark, Enum.Material.Wood)
	Kit.part(m, Vector3.new(4, 0.8, 0.8), cf * CFrame.new(0.9, 9.8, 0), P.WoodDark, Enum.Material.Wood, nc())
	Kit.wedge(m, Vector3.new(0.6, 1.6, 1.6), cf * CFrame.new(2, 8.8, 0) * CFrame.Angles(0, math.rad(90), 0), P.WoodDark, Enum.Material.Wood, nc())
	-- corrente
	for i = 0, 3 do
		Kit.cyl(m, 0.35, 0.5, cf * CFrame.new(0, 9.2 - i * 0.4, 0) * CFrame.Angles(0, if i % 2 == 0 then 0 else math.rad(90), 0), P.Steel, Enum.Material.Metal, nc())
	end
	-- saco de couro vermelho com remendo de fita
	local bag = Kit.cyl(m, 5, 2.8, cf * CFrame.new(0, 5.6, 0) * CFrame.Angles(0, 0, math.rad(90)), P.Tomato, Enum.Material.Leather, { Name = "Bag" })
	Kit.cyl(m, 0.4, 2.85, cf * CFrame.new(0, 7.6, 0) * CFrame.Angles(0, 0, math.rad(90)), P.TomatoDeep, Enum.Material.Leather, nc())
	Kit.cyl(m, 0.4, 2.85, cf * CFrame.new(0, 3.6, 0) * CFrame.Angles(0, 0, math.rad(90)), P.TomatoDeep, Enum.Material.Leather, nc())
	Kit.part(m, Vector3.new(1.6, 0.3, 0.1), cf * CFrame.new(-0.2, 5.8, -1.42) * CFrame.Angles(0, 0, 0.6), P.Paper, Enum.Material.Fabric, nc())
	Kit.part(m, Vector3.new(1.6, 0.3, 0.1), cf * CFrame.new(-0.2, 5.8, -1.42) * CFrame.Angles(0, 0, -0.6), P.Paper, Enum.Material.Fabric, nc())
	bag:SetAttribute("Bag", true)
	return bag
end

local function lockButton(parent: Instance, cf: CFrame): BasePart
	local m = Kit.model(parent, "Cadeado")
	Kit.cyl(m, 3, 1.6, cf * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.rad(90)), P.Graphite, Enum.Material.Metal)
	Kit.cyl(m, 0.5, 2.6, cf * CFrame.new(0, 3.1, 0) * CFrame.Angles(0, 0, math.rad(90)), P.Chrome, Enum.Material.Metal, nc())
	local cap = Kit.ellipsoid(m, Vector3.new(2.6, 1.4, 2.6), cf * CFrame.new(0, 3.5, 0), P.Tomato, Enum.Material.SmoothPlastic, { Name = "LockButton" })
	-- cadeado desenhado numa plaquinha de frente
	local plate = Kit.part(m, Vector3.new(1.4, 1.4, 0.1), cf * CFrame.new(0, 1.8, -0.82), P.Egg, Enum.Material.SmoothPlastic, nc())
	local f = textOn(plate, Enum.NormalId.Front, 50)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Text = "🔒"
	t.TextScaled = true
	t.Parent = f
	return cap
end

function NestModel.build(parent: Instance, index: number, frame: CFrame): Info
	local m = Kit.model(parent, "Ninho" .. index)
	m:SetAttribute("NestIndex", index)
	local color = NestModel.Colors[(index - 1) % #NestModel.Colors + 1]
	m:SetAttribute("NestColor", color)
	local light = color:Lerp(P.White, 0.45)

	-- deque redondo de tábuas
	Kit.cyl(m, FLOOR, DECK_R * 2, frame * CFrame.new(0, FLOOR / 2, 0) * CFrame.Angles(0, 0, math.rad(90)), P.WoodLight, Enum.Material.WoodPlanks, { Name = "Deck" })
	Kit.cyl(m, 0.8, DECK_R * 2 + 1.2, frame * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.rad(90)), P.WoodDark, Enum.Material.Wood, nc())
	-- tapete redondo de crochê no meio (anéis de cores)
	local rugColors = { color, P.White, light, P.Egg }
	for i, c in rugColors do
		Kit.cyl(m, 0.08, 16 - i * 3, frame * CFrame.new(0, FLOOR + 0.04 + i * 0.01, 0) * CFrame.Angles(0, 0, math.rad(90)), c, Enum.Material.Fabric, nc())
	end

	-- cerca de estacas (sem a abertura do portão) + parede invisível alta (não dá para pular)
	local n = 72
	for i = 0, n - 1 do
		local a = i / n * math.pi * 2
		local x, z = math.sin(a) * FENCE_R, -math.cos(a) * FENCE_R
		if z < 0 and math.abs(x) < GATE_HALF then
			continue
		end
		local face = frame * CFrame.new(x, 0, z) * CFrame.Angles(0, -a, 0)
		local h = 5.4 + (if i % 2 == 0 then 0.5 else 0)
		Kit.part(m, Vector3.new(1.1, h, 0.35), face * CFrame.new(0, FLOOR + h / 2, 0), color, Enum.Material.Wood, nc())
		Kit.part(m, Vector3.new(0.78, 0.78, 0.35), face * CFrame.new(0, FLOOR + h, 0) * CFrame.Angles(0, 0, math.rad(45)), color, Enum.Material.Wood, nc())
	end
	-- travessas brancas
	local segs = 36
	for i = 0, segs - 1 do
		local a0, a1 = i / segs * math.pi * 2, (i + 1) / segs * math.pi * 2
		local mid = (a0 + a1) / 2
		local mx, mz = math.sin(mid) * FENCE_R, -math.cos(mid) * FENCE_R
		if mz < 0 and math.abs(mx) < GATE_HALF + 0.6 then
			continue
		end
		for _, y in { 1.6, 4.2 } do
			local p0 = (frame * CFrame.new(math.sin(a0) * (FENCE_R + 0.3), FLOOR + y, -math.cos(a0) * (FENCE_R + 0.3))).Position
			local p1 = (frame * CFrame.new(math.sin(a1) * (FENCE_R + 0.3), FLOOR + y, -math.cos(a1) * (FENCE_R + 0.3))).Position
			Kit.tube(m, p0, p1, 0.35, P.White, Enum.Material.Wood, nc())
		end
		-- parede invisível
		local wall = frame * CFrame.new(mx, FLOOR + 6, mz) * CFrame.Angles(0, -mid, 0)
		Kit.part(m, Vector3.new(FENCE_R * 2 * math.pi / segs + 0.6, 12, 1), wall, P.White, Enum.Material.SmoothPlastic, { Transparency = 1, CanQuery = false, CanTouch = false, Name = "FenceWall" })
	end

	-- portão: duas pilastras de reboco com capitel de telha e arco com a placa do dono
	local gateZ = -FENCE_R
	for _, sx in { -1, 1 } do
		local post = frame * CFrame.new(sx * (GATE_HALF + 0.8), 0, gateZ)
		Kit.part(m, Vector3.new(2.4, 10, 2.4), post * CFrame.new(0, 5, 0), P.Plaster, Enum.Material.Plaster)
		Kit.part(m, Vector3.new(2.4, 1, 2.4), post * CFrame.new(0, 0.5, 0), color, Enum.Material.Plaster, nc())
		Kit.part(m, Vector3.new(3, 0.6, 3), post * CFrame.new(0, 10.3, 0), P.Tile, Enum.Material.Brick, nc())
		Kit.wedge(m, Vector3.new(3, 1, 1.5), post * CFrame.new(0, 11.1, -0.75), P.Tile, Enum.Material.Brick, nc())
		Kit.wedge(m, Vector3.new(3, 1, 1.5), post * CFrame.new(0, 11.1, 0.75) * CFrame.Angles(0, math.rad(180), 0), P.Tile, Enum.Material.Brick, nc())
		-- lampião
		Kit.ball(m, 1.2, (post * CFrame.new(0, 12.4, 0)).Position, P.Egg, Enum.Material.Neon, nc({ CastShadow = false }))
		-- mastro das bandeirinhas
		Kit.tube(m, (post * CFrame.new(0, 11.5, 0)).Position, (post * CFrame.new(0, 14.2, 0)).Position, 0.2, P.WoodDark, Enum.Material.Wood, nc())
	end
	-- placa do dono (tábua pendurada entre as pilastras)
	local signCF = frame * CFrame.new(0, 8.6, gateZ - 0.2)
	local board = Kit.pillBox(m, Vector3.new(GATE_HALF * 2 + 3, 3.6, 0.6), signCF, 0.28, P.Paper, Enum.Material.Wood, nc())
	local signFace = Kit.part(m, Vector3.new(GATE_HALF * 2 + 2.4, 3.2, 0.1), signCF * CFrame.new(0, 0, -0.32), P.Paper, Enum.Material.SmoothPlastic, nc({ Name = "Sign" }))
	local _ = board
	-- as letras olham para fora do ninho (-Z local)
	local sf = textOn(signFace, Enum.NormalId.Front, 28)
	local nameLabel = Instance.new("TextLabel")
	nameLabel.BackgroundTransparency = 1
	nameLabel.Size = UDim2.fromScale(0.94, 0.62)
	nameLabel.Position = UDim2.fromScale(0.03, 0.04)
	nameLabel.TextScaled = true
	nameLabel.Font = Enum.Font.FredokaOne
	nameLabel.TextColor3 = P.Ink
	nameLabel.Text = "NINHO VAGO"
	nameLabel.Parent = sf
	local subLabel = Instance.new("TextLabel")
	subLabel.BackgroundTransparency = 1
	subLabel.Size = UDim2.fromScale(0.9, 0.3)
	subLabel.Position = UDim2.fromScale(0.05, 0.66)
	subLabel.TextScaled = true
	subLabel.Font = Enum.Font.GothamBold
	subLabel.TextColor3 = color:Lerp(P.Ink, 0.35)
	subLabel.Text = "entre e é seu"
	subLabel.Parent = sf
	-- cordinhas da placa
	for _, sx in { -1, 1 } do
		Kit.tube(m, (signCF * CFrame.new(sx * (GATE_HALF - 0.5), 1.6, 0)).Position, (frame * CFrame.new(sx * (GATE_HALF + 0.2), 10.2, gateZ)).Position, 0.12, P.Ink, Enum.Material.Fabric, nc())
	end

	-- barras de luz do cadeado (escondidas até trancar)
	local barrier: { BasePart } = {}
	for i = 0, 4 do
		local bar = Kit.part(m, Vector3.new(GATE_HALF * 2, 0.35, 0.35), frame * CFrame.new(0, FLOOR + 1 + i * 1.6, gateZ), P.Tomato, Enum.Material.Neon, { Name = "Barrier", Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
		table.insert(barrier, bar)
	end
	local wallBar = Kit.part(m, Vector3.new(GATE_HALF * 2, 12, 1), frame * CFrame.new(0, FLOOR + 6, gateZ), P.Tomato, Enum.Material.SmoothPlastic, { Name = "BarrierWall", Transparency = 1, CanCollide = false, CanQuery = false })
	table.insert(barrier, wallBar)

	-- vagas em volta do cofrinho, deixando livre a frente (caminho do portão)
	local slots: { CFrame } = {}
	local slotParts: { BasePart } = {}
	local maxSlots = Config.Nest.MaxSlots
	for i = 1, maxSlots do
		local a = math.rad(48 + (i - 1) * (264 / (maxSlots - 1)))
		local x, z = math.sin(a) * 13.2, -math.cos(a) * 13.2
		local cf = frame * CFrame.new(x, FLOOR, z) * CFrame.Angles(0, -a + math.pi, 0)
		local pad = strawCup(m, cf, i)
		table.insert(slotParts, pad)
		table.insert(slots, cf * CFrame.new(0, 0.6, 0))
	end

	local piggy = piggyBank(m, frame * CFrame.new(0, FLOOR, 1))
	local bag = punchingBag(m, frame * CFrame.new(10.5, FLOOR, -13) * CFrame.Angles(0, math.rad(30), 0))
	local lock = lockButton(m, frame * CFrame.new(-10, FLOOR, -14) * CFrame.Angles(0, math.rad(-30), 0))

	-- lamparinas nas bordas do deque (pontos de luz quente à tarde)
	for i = 0, 5 do
		local a = math.rad(70 + i * 44)
		local p = frame * CFrame.new(math.sin(a) * (FENCE_R - 1.4), FLOOR, -math.cos(a) * (FENCE_R - 1.4))
		Kit.part(m, Vector3.new(0.3, 3.4, 0.3), p * CFrame.new(0, 1.7, 0), P.WoodDark, Enum.Material.Wood, nc())
		local bulb = Kit.ball(m, 0.8, (p * CFrame.new(0, 3.6, 0)).Position, P.Egg, Enum.Material.Neon, nc({ CastShadow = false }))
		local _ = bulb
	end

	return {
		model = m,
		frame = frame,
		color = color,
		slots = slots,
		slotParts = slotParts,
		piggy = piggy,
		bag = bag,
		lockButton = lock,
		barrier = barrier,
		nameLabel = nameLabel,
		subLabel = subLabel,
		spawn = frame * CFrame.new(0, FLOOR + 3, -9) * CFrame.Angles(0, 0, 0),
		floorY = (frame * CFrame.new(0, FLOOR, 0)).Position.Y,
	}
end

return NestModel

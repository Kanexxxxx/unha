--!strict
-- Um ninho do quintal: terreiro de terra batida, cerca de tábua velha (pintada um dia na cor da
-- casa), portão de pilastra rebocada com a placa esmaltada do dono, cofrinho de barro num caixote,
-- ninhos de graveto com plaquinha de número, saco de pancada e um cadeado de latão (o botão).
-- Quando trancado, barras de luz fecham o portão.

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
	cups: { Model }, -- o ninho de graveto de cada vaga (some enquanto a vaga não abre)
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

local function Ui_lum(c: Color3): number
	return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
end

local function nc(props: Kit.Props?): Kit.Props
	local t: Kit.Props = { CanCollide = false, CanQuery = false, CanTouch = false }
	if props then
		for k, v in props do
			t[k] = v
		end
	end
	return t
end

local OSWALD = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
local MONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
local WOOD_OLD = Color3.fromRGB(132, 116, 96) -- tábua velha, cinza de sol e chuva
local WOOD_RAW = Color3.fromRGB(170, 136, 96) -- tábua trocada há pouco
local CLAY = Color3.fromRGB(178, 96, 58)
local BRASS = Color3.fromRGB(190, 150, 70)
local CREAM = Color3.fromRGB(243, 238, 226)

local function textOn(part: BasePart, face: Enum.NormalId, ppu: number): Frame
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppu
	sg.LightInfluence = 0.7
	sg.Parent = part
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size = UDim2.fromScale(1, 1)
	f.Parent = sg
	return f
end

-- Placa esmaltada (a mesma linguagem da interface): chapa, filete claro por dentro, dois parafusos
local function enamelPlate(m: Instance, cf: CFrame, w: number, h: number, color: Color3, filet: Color3): BasePart
	local plate = Kit.part(m, Vector3.new(w, h, 0.14), cf, color, Enum.Material.SmoothPlastic, nc({ Reflectance = 0.06, Name = "Sign" }))
	local i = math.min(w, h) * 0.08
	for _, sy in { -1, 1 } do
		Kit.part(m, Vector3.new(w - 2 * i, 0.07, 0.02), cf * CFrame.new(0, sy * (h / 2 - i), -0.08), filet, Enum.Material.SmoothPlastic, nc())
	end
	for _, sx in { -1, 1 } do
		Kit.part(m, Vector3.new(0.07, h - 2 * i, 0.02), cf * CFrame.new(sx * (w / 2 - i), 0, -0.08), filet, Enum.Material.SmoothPlastic, nc())
		Kit.ball(m, math.min(0.3, h * 0.1), (cf * CFrame.new(sx * (w / 2 - i * 0.5), 0, -0.08)).Position, Color3.fromRGB(170, 170, 166), Enum.Material.Metal, nc())
	end
	return plate
end

-- Cofrinho de barro pintado à mão (de feira), em cima de um caixote de madeira
local function piggyBank(parent: Instance, cf: CFrame): BasePart
	local m = Kit.model(parent, "Cofrinho")
	local clay = CLAY
	local clayDeep = Color3.fromRGB(140, 70, 42)
	-- caixote de feira: ripas com fresta
	for i = 0, 2 do
		local y = 0.45 + i * 0.85
		for _, sz in { -1, 1 } do
			Kit.part(m, Vector3.new(6.6, 0.6, 0.25), cf * CFrame.new(0, y, sz * 2.6), WOOD_RAW, Enum.Material.WoodPlanks)
		end
		for _, sx in { -1, 1 } do
			Kit.part(m, Vector3.new(0.25, 0.6, 5), cf * CFrame.new(sx * 3.2, y, 0), WOOD_RAW:Lerp(WOOD_OLD, 0.4), Enum.Material.WoodPlanks)
		end
	end
	Kit.part(m, Vector3.new(6.4, 0.3, 5), cf * CFrame.new(0, 2.25, 0), WOOD_RAW, Enum.Material.WoodPlanks)
	local stamp = Kit.part(m, Vector3.new(2.6, 0.5, 0.05), cf * CFrame.new(0, 1.3, -2.76), WOOD_RAW, Enum.Material.WoodPlanks, nc())
	local sf = textOn(stamp, Enum.NormalId.Front, 40)
	local st = Instance.new("TextLabel")
	st.BackgroundTransparency = 1
	st.Size = UDim2.fromScale(1, 1)
	st.Text = "CEASA"
	st.TextScaled = true
	st.FontFace = OSWALD
	st.TextColor3 = Color3.fromRGB(150, 50, 40)
	st.TextTransparency = 0.3
	st.Parent = sf
	local base = cf * CFrame.new(0, 2.4, 0)
	-- corpo de barro (meio brilhante, verniz)
	local body = Kit.ellipsoid(m, Vector3.new(4.6, 4, 6), base * CFrame.new(0, 2.3, 0), clay, Enum.Material.SmoothPlastic, { Name = "PiggyBody", Reflectance = 0.08 })
	for _, x in { -1.3, 1.3 } do
		for _, z in { -1.6, 1.6 } do
			Kit.cyl(m, 1, 1.1, base * CFrame.new(x, 0.5, z) * CFrame.Angles(0, 0, math.rad(90)), clayDeep, Enum.Material.SmoothPlastic, nc())
		end
	end
	Kit.cyl(m, 0.7, 1.7, base * CFrame.new(0, 2.2, -3.1) * CFrame.Angles(0, math.rad(90), 0), clayDeep, Enum.Material.SmoothPlastic, nc())
	for _, x in { -0.3, 0.3 } do
		Kit.ball(m, 0.28, (base * CFrame.new(x, 2.2, -3.47)).Position, Color3.fromRGB(50, 30, 24), Enum.Material.SmoothPlastic, nc())
	end
	-- olhinhos pintados (pontos pretos com cílio), nada de olho de plástico
	for _, x in { -1, 1 } do
		Kit.ellipsoid(m, Vector3.new(0.38, 0.5, 0.12), base * CFrame.new(x, 3.15, -2.62) * CFrame.Angles(0, x * -0.35, 0), Color3.fromRGB(30, 24, 22), Enum.Material.SmoothPlastic, nc())
	end
	for _, x in { -1.3, 1.3 } do
		Kit.wedge(m, Vector3.new(0.25, 1.1, 0.9), base * CFrame.new(x, 4.3, -1.4) * CFrame.Angles(math.rad(-20), 0, x * -0.3), clayDeep, Enum.Material.SmoothPlastic, nc())
	end
	-- florzinhas pintadas na lateral (branco e amarelo, como as de feira)
	for _, sx in { -1, 1 } do
		for k = 0, 2 do
			local c = base * CFrame.new(sx * 2.15, 2.4 + (k - 1) * 0.9, -0.6 + k * 0.9)
			for q = 0, 4 do
				local qa = q / 5 * math.pi * 2
				Kit.ball(m, 0.32, (c * CFrame.new(0, math.cos(qa) * 0.28, math.sin(qa) * 0.28)).Position, CREAM, Enum.Material.SmoothPlastic, nc())
			end
			Kit.ball(m, 0.26, c.Position, Color3.fromRGB(236, 186, 40), Enum.Material.SmoothPlastic, nc())
		end
	end
	Kit.part(m, Vector3.new(0.35, 0.2, 1.8), base * CFrame.new(0, 4.3, 0.3), Color3.fromRGB(40, 24, 18), Enum.Material.SmoothPlastic, nc())
	Kit.cyl(m, 0.22, 1.3, base * CFrame.new(0, 4.6, 0.3) * CFrame.Angles(0, math.rad(90), 0), P.Gold, Enum.Material.Metal, nc({ Name = "Coin" }))
	local tail = base * CFrame.new(0, 2.8, 3)
	for i = 0, 4 do
		local a = i / 4 * math.pi * 1.6
		Kit.ball(m, 0.38, (tail * CFrame.new(math.cos(a) * 0.4, math.sin(a) * 0.4, i * 0.1)).Position, clayDeep, Enum.Material.SmoothPlastic, nc())
	end
	return body
end

-- Ninho de gravetos com palha no fundo e a plaquinha de número de casa
local function strawCup(parent: Instance, cf: CFrame, index: number): (BasePart, Model)
	local m = Kit.model(parent, "Vaga" .. index)
	local rng = Random.new(index * 31 + 5)
	local pad = Kit.cyl(m, 0.5, 4.4, cf * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), P.StrawDark, Enum.Material.Grass, { Name = "Pad" })
	local twig = { Color3.fromRGB(96, 72, 50), Color3.fromRGB(120, 92, 62), Color3.fromRGB(82, 62, 44) }
	for layer = 0, 1 do
		local r = 2.2 + layer * 0.15
		for i = 0, 7 do
			local a = i / 8 * math.pi * 2 + layer * 0.4 + rng:NextNumber(-0.1, 0.1)
			local a2 = a + 1.05
			local y0, y1 = 0.45 + layer * 0.45 + rng:NextNumber(-0.1, 0.1), 0.5 + layer * 0.45 + rng:NextNumber(-0.1, 0.15)
			Kit.tube(m, (cf * CFrame.new(math.cos(a) * r, y0, math.sin(a) * r)).Position, (cf * CFrame.new(math.cos(a2) * (r + 0.2), y1, math.sin(a2) * (r + 0.2))).Position, rng:NextNumber(0.2, 0.3), twig[(i + layer) % 3 + 1], Enum.Material.Wood, nc())
		end
	end
	-- fiapos de palha saindo
	for i = 0, 4 do
		local a = rng:NextNumber(0, math.pi * 2)
		Kit.tube(m, (cf * CFrame.new(math.cos(a) * 1.6, 0.8, math.sin(a) * 1.6)).Position, (cf * CFrame.new(math.cos(a) * 2.9, 1.1 + rng:NextNumber(0, 0.4), math.sin(a) * 2.9)).Position, 0.07, P.Straw, Enum.Material.Fabric, nc())
	end
	-- estaca com plaquinha esmaltada de número de casa (azul, número branco)
	local stake = cf * CFrame.new(0, 0, 3.4)
	Kit.part(m, Vector3.new(0.3, 2.6, 0.3), stake * CFrame.new(0, 1.3, 0), WOOD_OLD, Enum.Material.Wood, nc())
	local plate = enamelPlate(m, stake * CFrame.new(0, 2.5, -0.22), 1.3, 1, P.Sky, CREAM)
	plate.Name = "NumberPlate"
	local f = textOn(plate, Enum.NormalId.Front, 60)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(0.8, 0.8)
	t.Position = UDim2.fromScale(0.1, 0.1)
	t.Text = tostring(index)
	t.TextScaled = true
	t.FontFace = OSWALD
	t.TextColor3 = CREAM
	t.Parent = f
	pad:SetAttribute("Slot", index)
	return pad, m
end

local function punchingBag(parent: Instance, cf: CFrame): BasePart
	local m = Kit.model(parent, "SacoDePancada")
	-- forca de caibro velho
	Kit.part(m, Vector3.new(0.8, 10, 0.8), cf * CFrame.new(2.6, 5, 0), WOOD_OLD, Enum.Material.Wood)
	Kit.part(m, Vector3.new(4, 0.8, 0.8), cf * CFrame.new(0.9, 9.8, 0), WOOD_OLD, Enum.Material.Wood, nc())
	Kit.wedge(m, Vector3.new(0.6, 1.6, 1.6), cf * CFrame.new(2, 8.8, 0) * CFrame.Angles(0, math.rad(90), 0), WOOD_OLD, Enum.Material.Wood, nc())
	for i = 0, 3 do
		Kit.cyl(m, 0.35, 0.5, cf * CFrame.new(0, 9.2 - i * 0.4, 0) * CFrame.Angles(0, if i % 2 == 0 then 0 else math.rad(90), 0), P.Steel, Enum.Material.Metal, nc())
	end
	-- saco de couro gasto, remendado com fita prata
	local leather = Color3.fromRGB(116, 46, 36)
	local bag = Kit.cyl(m, 5, 2.8, cf * CFrame.new(0, 5.6, 0) * CFrame.Angles(0, 0, math.rad(90)), leather, Enum.Material.Leather, { Name = "Bag" })
	for _, y in { 7.6, 3.6 } do
		Kit.cyl(m, 0.4, 2.85, cf * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90)), leather:Lerp(P.Ink, 0.3), Enum.Material.Leather, nc())
	end
	Kit.part(m, Vector3.new(1.8, 0.5, 0.1), cf * CFrame.new(-0.3, 5.9, -1.42) * CFrame.Angles(0, 0, 0.5), Color3.fromRGB(150, 152, 156), Enum.Material.Fabric, nc({ Reflectance = 0.15 }))
	Kit.part(m, Vector3.new(1.8, 0.5, 0.1), cf * CFrame.new(-0.3, 5.9, -1.42) * CFrame.Angles(0, 0, -0.5), Color3.fromRGB(150, 152, 156), Enum.Material.Fabric, nc({ Reflectance = 0.15 }))
	bag:SetAttribute("Bag", true)
	return bag
end

-- Cadeado de latão grande pendurado num mourão (o cadeado é o botão)
local function lockButton(parent: Instance, cf: CFrame): BasePart
	local m = Kit.model(parent, "Cadeado")
	Kit.part(m, Vector3.new(1.1, 4.2, 1.1), cf * CFrame.new(0, 2.1, 0), WOOD_OLD, Enum.Material.Wood)
	Kit.part(m, Vector3.new(1.3, 0.3, 1.3), cf * CFrame.new(0, 4.3, 0), WOOD_OLD:Lerp(P.Ink, 0.2), Enum.Material.Wood, nc())
	-- argola na frente do mourão
	Kit.ring(m, cf * CFrame.new(0, 3.5, -0.6) * CFrame.Angles(0, math.rad(90), 0), 0.35, 0.14, P.Steel, Enum.Material.Metal, 8)
	-- alça do cadeado
	Kit.ring(m, cf * CFrame.new(0, 3.05, -0.75) * CFrame.Angles(0, math.rad(90), 0), 0.7, 0.26, Color3.fromRGB(176, 178, 180), Enum.Material.Metal, 10)
	local body = Kit.part(m, Vector3.new(2.2, 2, 0.9), cf * CFrame.new(0, 1.9, -0.8), BRASS, Enum.Material.Metal, { Name = "LockButton", Reflectance = 0.15 })
	Kit.cyl(m, 0.9, 2.2, cf * CFrame.new(0, 0.9, -0.8) * CFrame.Angles(0, math.rad(90), 0), BRASS, Enum.Material.Metal, nc({ Reflectance = 0.15 }))
	Kit.cyl(m, 0.05, 0.5, cf * CFrame.new(0, 1.6, -1.27) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(40, 32, 20), Enum.Material.SmoothPlastic, nc())
	Kit.part(m, Vector3.new(0.18, 0.5, 0.05), cf * CFrame.new(0, 1.3, -1.27), Color3.fromRGB(40, 32, 20), Enum.Material.SmoothPlastic, nc())
	return body
end

function NestModel.build(parent: Instance, index: number, frame: CFrame): Info
	local m = Kit.model(parent, "Ninho" .. index)
	m:SetAttribute("NestIndex", index)
	local color = NestModel.Colors[(index - 1) % #NestModel.Colors + 1]
	m:SetAttribute("NestColor", color)
	local rng = Random.new(index * 97 + 3)

	-- chão de terra batida, com uma borda de grama pisada
	Kit.cyl(m, FLOOR, DECK_R * 2, frame * CFrame.new(0, FLOOR / 2, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(236, 214, 190), Enum.Material.Ground, { Name = "Deck", MaterialVariant = "terra" })
	Kit.cyl(m, 0.8, DECK_R * 2 + 1.6, frame * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(92, 112, 56), Enum.Material.Grass, nc())
	-- tapete de crochê no meio (cores da casa, já lavado muitas vezes)
	local rugColors = { color:Lerp(CREAM, 0.25), CREAM, color:Lerp(CREAM, 0.55), Color3.fromRGB(226, 196, 110) }
	for i, c in rugColors do
		Kit.cyl(m, 0.08, 16 - i * 3, frame * CFrame.new(0, FLOOR + 0.04 + i * 0.01, 0) * CFrame.Angles(0, 0, math.rad(90)), c, Enum.Material.Fabric, nc())
	end
	-- palha solta pelo chão
	for _ = 1, 40 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(9, FENCE_R - 1.5)
		Kit.part(m, Vector3.new(rng:NextNumber(0.6, 1.4), 0.06, 0.12), frame * CFrame.new(math.sin(a) * r, FLOOR + 0.03, -math.cos(a) * r) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), P.Straw:Lerp(P.StrawDark, rng:NextNumber(0, 1)), Enum.Material.Fabric, nc({ CastShadow = false }))
	end

	-- cerca de tábua velha: pintada um dia na cor da casa, hoje desbotada; umas tábuas trocadas
	local n = 64
	for i = 0, n - 1 do
		local a = i / n * math.pi * 2
		local x, z = math.sin(a) * FENCE_R, -math.cos(a) * FENCE_R
		if z < 0 and math.abs(x) < GATE_HALF + 0.4 then
			continue
		end
		local face = frame * CFrame.new(x, 0, z) * CFrame.Angles(0, -a, 0)
		local h = 5.6 + rng:NextNumber(-0.5, 0.7)
		local roll = rng:NextNumber()
		local c = if roll < 0.14 then WOOD_RAW:Lerp(WOOD_OLD, rng:NextNumber(0, 0.4)) elseif roll < 0.24 then WOOD_OLD else color:Lerp(WOOD_OLD, rng:NextNumber(0.3, 0.55))
		Kit.part(m, Vector3.new(1.85, h, 0.3), face * CFrame.new(0, FLOOR + h / 2 - 0.3, 0) * CFrame.Angles(0, 0, rng:NextNumber(-0.035, 0.035)), c, Enum.Material.WoodPlanks, nc())
	end
	-- travessas de caibro por fora + parede invisível alta (não dá para pular)
	local segs = 32
	for i = 0, segs - 1 do
		local a0, a1 = i / segs * math.pi * 2, (i + 1) / segs * math.pi * 2
		local mid = (a0 + a1) / 2
		local mx, mz = math.sin(mid) * FENCE_R, -math.cos(mid) * FENCE_R
		if mz < 0 and math.abs(mx) < GATE_HALF + 0.8 then
			continue
		end
		for _, y in { 1.4, 4.4 } do
			local p0 = (frame * CFrame.new(math.sin(a0) * (FENCE_R + 0.35), FLOOR + y, -math.cos(a0) * (FENCE_R + 0.35))).Position
			local p1 = (frame * CFrame.new(math.sin(a1) * (FENCE_R + 0.35), FLOOR + y, -math.cos(a1) * (FENCE_R + 0.35))).Position
			Kit.part(m, Vector3.new((p1 - p0).Magnitude + 0.3, 0.55, 0.35), CFrame.lookAt((p0 + p1) / 2, p1) * CFrame.Angles(0, math.rad(90), 0), WOOD_OLD:Lerp(P.Ink, 0.15), Enum.Material.Wood, nc())
		end
		local wall = frame * CFrame.new(mx, FLOOR + 6, mz) * CFrame.Angles(0, -mid, 0)
		Kit.part(m, Vector3.new(FENCE_R * 2 * math.pi / segs + 0.6, 12, 1), wall, P.White, Enum.Material.SmoothPlastic, { Transparency = 1, CanQuery = false, CanTouch = false, Name = "FenceWall" })
	end

	-- portão: pilastras de bloco rebocado (com o reboco caindo e o tijolo aparecendo), capa de telha
	local gateZ = -FENCE_R
	local plaster = Color3.fromRGB(214, 204, 186)
	for _, sx in { -1, 1 } do
		local post = frame * CFrame.new(sx * (GATE_HALF + 0.8), 0, gateZ)
		Kit.part(m, Vector3.new(2.4, 10, 2.4), post * CFrame.new(0, 5, 0), plaster, Enum.Material.Plaster)
		Kit.part(m, Vector3.new(2.42, 1.4, 2.42), post * CFrame.new(0, 0.7, 0), color:Lerp(plaster, 0.3), Enum.Material.Plaster, nc())
		for k = 1, 3 do
			local y = rng:NextNumber(3, 8)
			Kit.part(m, Vector3.new(rng:NextNumber(0.6, 1.2), rng:NextNumber(0.4, 0.8), 0.05), post * CFrame.new(rng:NextNumber(-0.5, 0.5), y, -1.22), CLAY, Enum.Material.Brick, nc())
			local _ = k
		end
		Kit.part(m, Vector3.new(3, 0.4, 3), post * CFrame.new(0, 10.2, 0), plaster:Lerp(P.Ink, 0.15), Enum.Material.Concrete, nc())
		Kit.wedge(m, Vector3.new(3.2, 1.1, 1.6), post * CFrame.new(0, 10.95, -0.8), CLAY, Enum.Material.ClayRoofTiles, nc())
		Kit.wedge(m, Vector3.new(3.2, 1.1, 1.6), post * CFrame.new(0, 10.95, 0.8) * CFrame.Angles(0, math.rad(180), 0), CLAY, Enum.Material.ClayRoofTiles, nc())
		-- lâmpada nua no bocal, pendurada no fio
		Kit.tube(m, (post * CFrame.new(0, 11.4, 0)).Position, (post * CFrame.new(0, 14.2, 0)).Position, 0.2, WOOD_OLD, Enum.Material.Wood, nc())
		Kit.part(m, Vector3.new(0.5, 0.6, 0.5), post * CFrame.new(0, 9.4, -1.6), Color3.fromRGB(30, 30, 30), Enum.Material.SmoothPlastic, nc())
		Kit.part(m, Vector3.new(0.1, 0.4, 1.3), post * CFrame.new(0, 9.9, -1.1), Color3.fromRGB(30, 30, 30), Enum.Material.SmoothPlastic, nc())
		Kit.ellipsoid(m, Vector3.new(0.75, 0.95, 0.75), post * CFrame.new(0, 8.75, -1.6), Color3.fromRGB(255, 214, 150), Enum.Material.Neon, nc({ CastShadow = false }))
	end
	-- placa do dono: placa esmaltada na cor da casa, aparafusada numa travessa entre as pilastras
	Kit.part(m, Vector3.new(GATE_HALF * 2 + 3.6, 0.6, 0.6), frame * CFrame.new(0, 10.1, gateZ), WOOD_OLD, Enum.Material.Wood, nc())
	local signCF = frame * CFrame.new(0, 8.2, gateZ - 0.4)
	local signFace = enamelPlate(m, signCF, GATE_HALF * 2 + 1.2, 3.2, color:Lerp(P.Ink, 0.12), CREAM)
	local sf = textOn(signFace, Enum.NormalId.Front, 28)
	local nameLabel = Instance.new("TextLabel")
	nameLabel.BackgroundTransparency = 1
	nameLabel.Size = UDim2.fromScale(0.86, 0.58)
	nameLabel.Position = UDim2.fromScale(0.07, 0.1)
	nameLabel.TextScaled = true
	nameLabel.FontFace = OSWALD
	nameLabel.TextColor3 = if Ui_lum(color) > 0.62 then P.Ink else CREAM
	nameLabel.Text = "NINHO VAGO"
	nameLabel.Parent = sf
	local subLabel = Instance.new("TextLabel")
	subLabel.BackgroundTransparency = 1
	subLabel.Size = UDim2.fromScale(0.8, 0.22)
	subLabel.Position = UDim2.fromScale(0.1, 0.68)
	subLabel.TextScaled = true
	subLabel.FontFace = MONT
	subLabel.TextColor3 = nameLabel.TextColor3
	subLabel.TextTransparency = 0.1
	subLabel.Text = "entre e é seu"
	subLabel.Parent = sf
	for _, sx in { -1, 1 } do
		Kit.tube(m, (signCF * CFrame.new(sx * (GATE_HALF - 0.5), 1.6, 0.2)).Position, (frame * CFrame.new(sx * (GATE_HALF - 0.5), 9.8, gateZ)).Position, 0.12, Color3.fromRGB(150, 150, 150), Enum.Material.Metal, nc())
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
	local cups: { Model } = {}
	local maxSlots = Config.Nest.MaxSlots
	for i = 1, maxSlots do
		local a = math.rad(48 + (i - 1) * (264 / (maxSlots - 1)))
		local x, z = math.sin(a) * 13.2, -math.cos(a) * 13.2
		local cf = frame * CFrame.new(x, FLOOR, z) * CFrame.Angles(0, -a + math.pi, 0)
		local pad, cup = strawCup(m, cf, i)
		table.insert(cups, cup)
		table.insert(slotParts, pad)
		table.insert(slots, cf * CFrame.new(0, 0.6, 0))
	end

	local piggy = piggyBank(m, frame * CFrame.new(0, FLOOR, 1))
	local bag = punchingBag(m, frame * CFrame.new(10.5, FLOOR, -13) * CFrame.Angles(0, math.rad(30), 0))
	local lock = lockButton(m, frame * CFrame.new(-10, FLOOR, -14) * CFrame.Angles(0, math.rad(-30), 0))

	-- lamparinas de lata nas bordas (pontinho de fogo à tarde)
	for i = 0, 5 do
		local a = math.rad(70 + i * 44)
		local p = frame * CFrame.new(math.sin(a) * (FENCE_R - 1.4), FLOOR, -math.cos(a) * (FENCE_R - 1.4))
		Kit.part(m, Vector3.new(0.3, 2.6, 0.3), p * CFrame.new(0, 1.3, 0), WOOD_OLD, Enum.Material.Wood, nc())
		Kit.cyl(m, 0.8, 0.7, p * CFrame.new(0, 2.9, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(160, 160, 150), Enum.Material.Metal, nc())
		Kit.ellipsoid(m, Vector3.new(0.3, 0.6, 0.3), p * CFrame.new(0, 3.6, 0), Color3.fromRGB(255, 170, 70), Enum.Material.Neon, nc({ CastShadow = false }))
	end

	return {
		model = m,
		frame = frame,
		color = color,
		slots = slots,
		slotParts = slotParts,
		cups = cups,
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

------------------------------------------------------------------ níveis
-- Cada nível acrescenta uma camada à anterior. Quem passa na frente vê até onde a pessoa chegou:
--   2 CHITA      varal de bandeirinha florida em volta
--   3 AZULEJO    roda de azulejo azul no chão e bancos ladrilhados
--   4 MADEIRA    pérgola de madeira de lei com vaso de ipê
--   5 JUNINO     cordão de luz cruzando por cima e balões
--   6 BARROCO    colunas torcidas douradas no portão
--   7 PALÁCIO    cúpula de ouro com um ovo enorme em cima
local CHITA = { Color3.fromRGB(214, 52, 70), Color3.fromRGB(244, 190, 40), Color3.fromRGB(40, 120, 176), Color3.fromRGB(230, 110, 160), Color3.fromRGB(58, 150, 84) }
local GILT = Color3.fromRGB(226, 172, 62)
local IPE = Color3.fromRGB(104, 58, 36)

local function rim(frame: CFrame, deg: number, r: number, y: number): CFrame
	local a = math.rad(deg)
	return frame * CFrame.new(math.sin(a) * r, y, -math.cos(a) * r) * CFrame.Angles(0, -a, 0)
end

local function bunting(m: Instance, a: Vector3, b: Vector3, sag: number, n: number, seed: number, bulbs: boolean)
	local last = a
	for k = 1, n do
		local t = k / n
		local p = a:Lerp(b, t) - Vector3.new(0, math.sin(t * math.pi) * sag, 0)
		Kit.tube(m, last, p, 0.07, Color3.fromRGB(230, 222, 200), Enum.Material.Fabric, nc({ CastShadow = false }))
		local mid = (last + p) / 2
		local c = CHITA[(k + seed) % #CHITA + 1]
		if bulbs then
			Kit.ellipsoid(m, Vector3.new(0.42, 0.55, 0.42), CFrame.new(mid - Vector3.new(0, 0.35, 0)), c:Lerp(Color3.new(1, 0.95, 0.8), 0.55), Enum.Material.Neon, nc({ CastShadow = false }))
		else
			-- bandeirinha com o corte em V de festa: duas metades
			local face = CFrame.lookAt(mid, p)
			for _, s in { -1, 1 } do
				Kit.wedge(m, Vector3.new(0.05, 0.42, 0.36), face * CFrame.new(0, -0.86, s * 0.18) * CFrame.Angles(0, if s > 0 then 0 else math.pi, 0) * CFrame.Angles(math.pi, 0, 0), c, Enum.Material.Fabric, nc({ CastShadow = false }))
				Kit.part(m, Vector3.new(0.05, 0.62, 0.36), face * CFrame.new(0, -0.35, s * 0.18), if (k + seed) % 2 == 0 then c else c:Lerp(CREAM, 0.12), Enum.Material.Fabric, nc({ CastShadow = false }))
			end
		end
		last = p
	end
end

function NestModel.level(info: Info, level: number)
	if info.model:GetAttribute("Nivel") == level then
		return
	end
	info.model:SetAttribute("Nivel", level)
	local old = info.model:FindFirstChild("Enfeite")
	if old then
		old:Destroy()
	end
	if level < 2 then
		return
	end
	local m = Instance.new("Model")
	m.Name = "Enfeite"
	local f = info.frame
	-- chita: mastros e varal
	local posts: { Vector3 } = {}
	for i = 0, 7 do
		local at = rim(f, 32 + i * 42.3, FENCE_R - 0.5, FLOOR)
		Kit.part(m, Vector3.new(0.34, 9, 0.34), at * CFrame.new(0, 4.5, 0), if level >= 4 then IPE else WOOD_RAW, Enum.Material.Wood, nc())
		Kit.ball(m, 0.6, (at * CFrame.new(0, 9.1, 0)).Position, if level >= 6 then GILT else CHITA[i % #CHITA + 1], if level >= 6 then Enum.Material.Metal else Enum.Material.SmoothPlastic, nc())
		table.insert(posts, (at * CFrame.new(0, 8.6, 0)).Position)
	end
	for i = 1, #posts - 1 do
		bunting(m, posts[i], posts[i + 1], 1.5, 8, i, false)
	end
	if level >= 3 then
		-- azulejo: roda no chão (fora do tapete, por dentro das vagas) e três bancos
		local blue, white = Color3.fromRGB(38, 88, 164), Color3.fromRGB(240, 240, 234)
		for i = 0, 35 do
			local at = rim(f, i * 10, 8.6, FLOOR + 0.05)
			Kit.part(m, Vector3.new(1.46, 0.1, 1.5), at, if i % 2 == 0 then blue else white, Enum.Material.SmoothPlastic, nc({ Reflectance = 0.06, CastShadow = false }))
			Kit.part(m, Vector3.new(0.62, 0.12, 0.62), at * CFrame.Angles(0, math.rad(45), 0), if i % 2 == 0 then white else blue, Enum.Material.SmoothPlastic, nc({ CastShadow = false }))
		end
		for _, d in { 118, 180, 242 } do
			local at = rim(f, d, 18.6, FLOOR)
			Kit.part(m, Vector3.new(5, 1.2, 1.5), at * CFrame.new(0, 0.6, 0), white, Enum.Material.SmoothPlastic, { Reflectance = 0.05 })
			Kit.part(m, Vector3.new(5.3, 0.22, 1.8), at * CFrame.new(0, 1.3, 0), blue, Enum.Material.SmoothPlastic, { Reflectance = 0.06 })
			for k = -2, 2 do
				Kit.part(m, Vector3.new(0.5, 0.5, 0.06), at * CFrame.new(k, 0.6, -0.76) * CFrame.Angles(0, 0, math.rad(45)), blue, Enum.Material.SmoothPlastic, nc({ CastShadow = false }))
			end
		end
	end
	if level >= 4 then
		-- pérgola de madeira de lei no fundo, com vaso de ipê dos dois lados
		for _, d in { 150, 210 } do
			local at = rim(f, d, 17.4, FLOOR)
			Kit.part(m, Vector3.new(0.8, 9.6, 0.8), at * CFrame.new(0, 4.8, 0), IPE, Enum.Material.Wood)
			local pot = at * CFrame.new(if d < 180 then 2.4 else -2.4, 0, 0)
			Kit.cyl(m, 1.6, 1.9, pot * CFrame.new(0, 0.8, 0) * CFrame.Angles(0, 0, math.rad(90)), CLAY, Enum.Material.SmoothPlastic, nc())
			Kit.tube(m, (pot * CFrame.new(0, 1.4, 0)).Position, (pot * CFrame.new(0.2, 3.6, 0)).Position, 0.26, WOOD_OLD, Enum.Material.Wood, nc())
			for k = 0, 8 do
				local a = k * 2.4
				Kit.ball(m, 0.95, (pot * CFrame.new(math.cos(a) * 0.8, 3.9 + (k % 3) * 0.42, math.sin(a) * 0.8)).Position, Color3.fromRGB(250, 206, 44):Lerp(Color3.fromRGB(255, 232, 130), (k % 3) / 3), Enum.Material.SmoothPlastic, nc())
			end
		end
		local a, b = rim(f, 150, 17.4, FLOOR + 9.6), rim(f, 210, 17.4, FLOOR + 9.6)
		local mid = CFrame.lookAt((a.Position + b.Position) / 2, b.Position)
		for _, side in { -0.6, 0.6 } do
			Kit.part(m, Vector3.new(0.4, 0.8, (a.Position - b.Position).Magnitude + 3), mid * CFrame.new(side, 0, 0), IPE, Enum.Material.Wood, nc())
		end
		for k = -4, 4 do
			Kit.part(m, Vector3.new(5, 0.4, 0.4), mid * CFrame.new(0, 0.55, k * 2), IPE:Lerp(WOOD_RAW, 0.3), Enum.Material.Wood, nc())
		end
	end
	if level >= 5 then
		-- noite de São João: luz cruzando o terreiro e balão de papel
		for i, pair in { { 1, 5 }, { 2, 7 }, { 4, 8 } } do
			bunting(m, posts[pair[1]] + Vector3.new(0, 0.6, 0), posts[pair[2]] + Vector3.new(0, 0.6, 0), 2.2, 16, i, true)
		end
		for i, d in { 70, 180, 290 } do
			local at = rim(f, d, 15, FLOOR + 15 + i)
			local c = CHITA[i]
			Kit.ellipsoid(m, Vector3.new(2.4, 2.8, 2.4), at, c, Enum.Material.Fabric, nc())
			Kit.ellipsoid(m, Vector3.new(2.5, 0.9, 2.5), at, CHITA[i % #CHITA + 2], Enum.Material.Fabric, nc())
			Kit.cyl(m, 0.7, 0.9, at * CFrame.new(0, -1.6, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 190, 90), Enum.Material.Neon, nc({ CastShadow = false }))
		end
	end
	if level >= 6 then
		-- colunas torcidas douradas, como altar de igreja mineira
		for _, sx in { -1, 1 } do
			local post = f * CFrame.new(sx * (GATE_HALF + 0.8), 0, -FENCE_R - 1.9)
			Kit.part(m, Vector3.new(2, 0.7, 2), post * CFrame.new(0, 0.35 + FLOOR * 0.5, 0), GILT, Enum.Material.Metal, nc())
			for k = 0, 15 do
				local a = k * 0.62
				Kit.ball(m, 1.05, (post * CFrame.new(math.cos(a) * 0.24, 1.6 + k * 0.62, math.sin(a) * 0.24)).Position, if k % 2 == 0 then GILT else GILT:Lerp(CREAM, 0.35), Enum.Material.Metal, nc({ Reflectance = 0.12 }))
			end
			Kit.part(m, Vector3.new(1.9, 0.6, 1.9), post * CFrame.new(0, 11.7, 0), GILT, Enum.Material.Metal, nc())
			-- voluta em caracol
			for k = 0, 11 do
				local a, r = k * 0.55, 1.5 - k * 0.11
				Kit.ball(m, 0.62 - k * 0.02, (post * CFrame.new(-sx * (1.5 - math.cos(a) * r), 13 + math.sin(a) * r, 0)).Position, GILT, Enum.Material.Metal, nc({ Reflectance = 0.12 }))
			end
		end
	end
	if level >= 7 then
		-- cúpula sobre o portão com o ovo de ouro
		local c = f * CFrame.new(0, 12.6, -FENCE_R - 0.4)
		for k = 0, 12 do
			local a = k / 12 * math.pi
			Kit.ball(m, 1.1, (c * CFrame.new(math.cos(a) * 5.2, math.sin(a) * 3.6, 0)).Position, GILT, Enum.Material.Metal, nc({ Reflectance = 0.14 }))
		end
		Kit.ellipsoid(m, Vector3.new(3.2, 4.2, 3.2), c * CFrame.new(0, 5.6, 0), Color3.fromRGB(255, 206, 80), Enum.Material.Metal, nc({ Reflectance = 0.25 }))
		for k = 0, 11 do
			local a = k / 12 * math.pi * 2
			Kit.part(m, Vector3.new(0.18, 2.2 + (k % 2) * 0.9, 0.18), c * CFrame.new(0, 5.6, 0.4) * CFrame.Angles(0, 0, a) * CFrame.new(0, 3.4, 0), GILT, Enum.Material.Metal, nc())
		end
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 206, 110)
		l.Range = 18
		l.Brightness = 1
		l.Parent = m:FindFirstChildWhichIsA("BasePart")
	end
	m.Parent = info.model
end

return NestModel

--!strict
-- O Quintal da Dona Chica: uma ilha de grama que flutua no céu. No meio, a Chocadeira;
-- em volta, oito ninhos; entre eles, o quintal de verdade (mangueira, varal, caixa-d'água,
-- laje com cadeira de praia, horta). Bandeirinhas ligam a Chocadeira a cada ninho.
-- Aqui fica só o cenário. Ninhos e Chocadeira têm módulos próprios.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Kit = require(script.Parent.Kit)
local TrecoModels = require(script.Parent.TrecoModels)

local P = Kit.P

local Yard = {}

Yard.IslandRadius = 182
Yard.PatioRadius = 26
Yard.Pond = Vector3.zero

export type Layout = {
	root: Folder,
	nestFrames: { CFrame }, -- centro do piso de cada ninho, -Z apontando para o meio do quintal
	ringPad: CFrame, -- cama elástica que leva ao ringue
}

local rng = Random.new(20261219)

local function nc(props: Kit.Props?): Kit.Props
	local t: Kit.Props = { CanCollide = false, CanQuery = false, CanTouch = false }
	if props then
		for k, v in props do
			t[k] = v
		end
	end
	return t
end

local function flatDisc(parent: Instance, center: Vector3, diameter: number, height: number, color: Color3, material: Enum.Material?, props: Kit.Props?): Part
	return Kit.cyl(parent, height, diameter, CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90)), color, material, props)
end

------------------------------------------------------------------------------------------
-- Ilha: grama por cima, barranco de terra e pedra por baixo, raízes penduradas
------------------------------------------------------------------------------------------
local function island(parent: Instance)
	-- A ilha agora é TERRENO de verdade (grama que balança, morrinhos, barranco de terra e pedra,
	-- um laguinho), não um disco de peça lisa. O chão onde se joga continua plano em Y = 0.
	local f = Kit.model(parent, "Ilha")
	local terrain = Workspace.Terrain
	terrain:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(104, 138, 62))
	terrain:SetMaterialColor(Enum.Material.LeafyGrass, Color3.fromRGB(86, 122, 52))
	terrain:SetMaterialColor(Enum.Material.Ground, Color3.fromRGB(118, 90, 64))
	terrain:SetMaterialColor(Enum.Material.Mud, Color3.fromRGB(96, 74, 54))
	terrain:SetMaterialColor(Enum.Material.Rock, Color3.fromRGB(122, 116, 108))
	terrain:SetMaterialColor(Enum.Material.Sand, Color3.fromRGB(196, 176, 132))
	terrain.WaterColor = Color3.fromRGB(58, 104, 96)
	terrain.WaterTransparency = 0.55
	terrain.WaterWaveSize = 0.06
	terrain.WaterWaveSpeed = 6
	terrain.WaterReflectance = 0.6

	local R = Yard.IslandRadius
	local down = CFrame.Angles(0, 0, 0)
	-- tampo: grama até Y = 0 (múltiplo de 4, então o chão fica liso e exato)
	terrain:FillCylinder(CFrame.new(0, -6, 0) * down, 12, R, Enum.Material.Grass)
	-- borda irregular: bolhas de grama que avançam um pouco e descem no barranco
	for i = 1, 30 do
		local a = (i / 30) * math.pi * 2 + rng:NextNumber(-0.07, 0.07)
		local r = R + rng:NextNumber(-8, 4)
		terrain:FillBall(Vector3.new(math.cos(a) * r, -15, math.sin(a) * r), rng:NextNumber(10, 15), Enum.Material.Grass)
	end
	-- barranco: cone de terra que afina para baixo, com pedra aparecendo
	local layers = {
		{ r = R - 6, y = -18, h = 16, m = Enum.Material.Ground },
		{ r = R - 30, y = -34, h = 18, m = Enum.Material.Ground },
		{ r = R - 62, y = -52, h = 20, m = Enum.Material.Rock },
		{ r = R - 98, y = -70, h = 18, m = Enum.Material.Ground },
		{ r = R - 128, y = -86, h = 16, m = Enum.Material.Slate },
	}
	for _, l in layers do
		terrain:FillCylinder(CFrame.new(0, l.y, 0), l.h, l.r, l.m)
	end
	for i = 1, 70 do
		local a = rng:NextNumber(0, math.pi * 2)
		local depth = rng:NextNumber(12, 92)
		local r = (R - 4) * (1 - depth / 118)
		local m = if i % 3 == 0 then Enum.Material.Rock elseif i % 3 == 1 then Enum.Material.Ground else Enum.Material.Slate
		terrain:FillBall(Vector3.new(math.cos(a) * r, -depth, math.sin(a) * r), rng:NextNumber(8, 20), m)
	end
	-- ponta de baixo: uma lasca de pedra
	terrain:FillBall(Vector3.new(4, -104, -6), 18, Enum.Material.Slate)
	terrain:FillBall(Vector3.new(-6, -116, 4), 10, Enum.Material.Rock)

	-- morrinhos de grama perto da borda, entre os ninhos (onde não se joga)
	local n = Config.Nest.Count
	for k = 0, n - 1 do
		local a = (k + 0.5) * math.pi * 2 / n
		local base = Vector3.new(math.cos(a), 0, math.sin(a))
		local r = rng:NextNumber(150, 162)
		local c = base * r
		if k == 5 or k % 2 == 0 then
			continue -- casa da Dona Chica (5) e luvas de mola para as ilhas (pares)
		end
		terrain:FillBall(c + Vector3.new(0, -16, 0), rng:NextNumber(20, 25), Enum.Material.Grass)
		terrain:FillBall(c + base * 8 + Vector3.new(rng:NextNumber(-8, 8), -14, rng:NextNumber(-8, 8)), rng:NextNumber(12, 16), Enum.Material.LeafyGrass)
		-- uma pedra grande aparecendo no morro
		if k % 2 == 1 then
			terrain:FillBall(c + Vector3.new(rng:NextNumber(-6, 6), 2, rng:NextNumber(-6, 6)), rng:NextNumber(4, 6), Enum.Material.Rock)
		end
	end
	-- manchas de grama mais escura e de terra batida (o chão de quintal nunca é um tapete só)
	for i = 1, 60 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(Yard.PatioRadius + 8, R - 14)
		local pos = Vector3.new(math.cos(a) * r, -2, math.sin(a) * r)
		local sz = rng:NextNumber(10, 22)
		terrain:FillBlock(CFrame.new(pos) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), Vector3.new(sz, 4, sz * rng:NextNumber(0.5, 1)), if i % 4 == 0 then Enum.Material.Ground else Enum.Material.LeafyGrass)
	end

	-- capim alto é bonito, mas não em cima de ninho, caminho e luva: ali a grama é aparada
	for k = 0, n - 1 do
		local a = k * math.pi * 2 / n
		local d = Vector3.new(math.cos(a), 0, math.sin(a))
		terrain:FillCylinder(CFrame.new(d * Config.Nest.Radius + Vector3.new(0, -2, 0)), 4, 29, Enum.Material.LeafyGrass)
		terrain:FillBlock(CFrame.lookAt(d * 60 + Vector3.new(0, -2, 0), Vector3.new(0, -2, 0)), Vector3.new(14, 4, 72), Enum.Material.LeafyGrass)
	end
	for _, i in Ilhas.List do
		local c = Ilhas.padOut(i).Position
		terrain:FillCylinder(CFrame.new(c.X, -2, c.Z), 4, 20, Enum.Material.LeafyGrass)
	end

	-- laguinho com borda de areia, entre dois ninhos, perto do pátio
	local pa = 3.5 * math.pi * 2 / n
	local pond = Vector3.new(math.cos(pa), 0, math.sin(pa)) * 62
	Yard.Pond = pond
	terrain:FillCylinder(CFrame.new(pond + Vector3.new(0, -2, 0)), 4, 15, Enum.Material.Sand)
	terrain:FillBall(pond + Vector3.new(0, 3, 0), 11.5, Enum.Material.Air)
	terrain:FillCylinder(CFrame.new(pond + Vector3.new(0, -4.6, 0)), 6.4, 10.5, Enum.Material.Water)
	terrain:FillBall(pond + Vector3.new(0, -9, 0), 6, Enum.Material.Mud)
	-- pedras de beira de lago
	for i = 1, 9 do
		local a = i / 9 * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
		local rr = rng:NextNumber(11.5, 13.5)
		local s = rng:NextNumber(1.6, 3)
		Kit.part(f, Vector3.new(s * 1.3, s * 0.7, s), CFrame.new(pond + Vector3.new(math.cos(a) * rr, 0.1, math.sin(a) * rr)) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), rng:NextNumber(0, 6), rng:NextNumber(-0.2, 0.2)), P.Rock:Lerp(P.Concrete, rng:NextNumber(0, 0.3)), Enum.Material.Concrete, nc())
	end
	-- taboas na beira (caule fino + espiga marrom)
	for i = 1, 14 do
		local a = rng:NextNumber(0, math.pi * 2)
		local rr = rng:NextNumber(9, 11)
		local base = pond + Vector3.new(math.cos(a) * rr, -1.2, math.sin(a) * rr)
		local h = rng:NextNumber(3.5, 5.5)
		local top = base + Vector3.new(rng:NextNumber(-0.4, 0.4), h, rng:NextNumber(-0.4, 0.4))
		Kit.tube(f, base, top, 0.16, P.LeafDeep, Enum.Material.Grass, nc({ CastShadow = false }))
		Kit.ellipsoid(f, Vector3.new(0.42, 1.2, 0.42), CFrame.new(top - Vector3.new(0, 0.9, 0)), P.WoodDark, Enum.Material.Fabric, nc())
	end
	-- vitórias-régias
	for i = 1, 5 do
		local a = rng:NextNumber(0, math.pi * 2)
		local rr = rng:NextNumber(2, 7)
		Kit.cyl(f, 0.12, rng:NextNumber(1.6, 2.4), CFrame.new(pond + Vector3.new(math.cos(a) * rr, -1.35, math.sin(a) * rr)) * CFrame.Angles(0, 0, math.rad(90)), P.Leaf, Enum.Material.SmoothPlastic, nc({ CastShadow = false }))
	end

	-- florzinhas soltas: poucas e pequenas (a grama do terreno já faz o volume)
	local flowerColors = { P.Egg, P.Cream, P.Lilac, P.Tomato }
	for i = 1, 70 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(Yard.PatioRadius + 6, R - 20)
		local pos = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		local inNest = false
		for k = 0, n - 1 do
			local na = k * math.pi * 2 / n
			if (pos - Vector3.new(math.cos(na), 0, math.sin(na)) * Config.Nest.Radius).Magnitude < 25 then
				inNest = true
				break
			end
		end
		if inNest or (pos - pond).Magnitude < 16 then
			continue
		end
		local c = flowerColors[i % #flowerColors + 1]
		Kit.tube(f, pos, pos + Vector3.new(0, 1.1, 0), 0.1, P.LeafDeep, Enum.Material.Grass, nc({ CastShadow = false }))
		for q = 0, 4 do
			local qa = q * math.pi * 2 / 5
			Kit.ellipsoid(f, Vector3.new(0.4, 0.1, 0.26), CFrame.new(pos + Vector3.new(math.cos(qa) * 0.22, 1.15, math.sin(qa) * 0.22)) * CFrame.Angles(0, -qa, 0), c, Enum.Material.SmoothPlastic, nc({ CastShadow = false }))
		end
	end
end

------------------------------------------------------------------------------------------
-- Pátio do meio: piso de cimento queimado com faixa de caco de azulejo
------------------------------------------------------------------------------------------
local function patio(parent: Instance)
	local f = Kit.model(parent, "Patio")
	local R = Yard.PatioRadius
	flatDisc(f, Vector3.new(0, 0.15, 0), R * 2, 0.3, P.Concrete, Enum.Material.Concrete, { Name = "Patio" })
	-- faixa de caco de azulejo (mosaico portuguesinho): pedacinhos coloridos girados
	local cacos = { P.Sky, P.White, P.SkyDeep, P.Egg, P.White, P.Tomato, P.Turquoise }
	local n = 120
	for i = 1, n do
		local a = i / n * math.pi * 2
		for ring = 0, 1 do
			local r = R - 2.2 - ring * 1.6 + rng:NextNumber(-0.25, 0.25)
			local s = rng:NextNumber(0.9, 1.4)
			Kit.part(f, Vector3.new(s, 0.12, s * rng:NextNumber(0.6, 1)), CFrame.new(math.cos(a) * r, 0.33, math.sin(a) * r) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), cacos[rng:NextInteger(1, #cacos)], Enum.Material.Glass, nc({ Reflectance = 0.08 }))
		end
	end
	-- meio-fio
	for i = 1, 48 do
		local a = i / 48 * math.pi * 2
		Kit.part(f, Vector3.new(3.6, 0.7, 1.2), CFrame.new(math.cos(a) * (R + 0.4), 0.35, math.sin(a) * (R + 0.4)) * CFrame.Angles(0, -a + math.pi / 2, 0), P.Plaster, Enum.Material.Concrete)
	end
end

-- Caminho de pedras do pátio até o portão de cada ninho
local function stepping(parent: Instance, from: Vector3, to: Vector3)
	local d = to - from
	local n = math.floor(d.Magnitude / 4.2)
	for i = 1, n do
		local t = i / (n + 1)
		local side = Vector3.new(-d.Unit.Z, 0, d.Unit.X) * math.sin(i * 1.7) * 1.1
		local pos = from + d * t + side
		local s = rng:NextNumber(2.6, 3.4)
		Kit.cyl(parent, 0.3, s, CFrame.new(pos + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6), math.rad(90)), P.Concrete:Lerp(P.Rock, rng:NextNumber(0, 0.4)), Enum.Material.Concrete, nc())
	end
end

------------------------------------------------------------------------------------------
-- Peças do quintal
------------------------------------------------------------------------------------------
-- tronco afinando em gomos levemente tortos, de a até b
local function trunk(m: Instance, a: Vector3, b: Vector3, d0: number, d1: number, color: Color3)
	local n = 4
	local prev = a
	for i = 1, n do
		local t = i / n
		local p = a:Lerp(b, t) + (if i < n then Vector3.new(rng:NextNumber(-0.6, 0.6), 0, rng:NextNumber(-0.6, 0.6)) else Vector3.zero)
		local d = d0 + (d1 - d0) * (t - 0.5 / n)
		Kit.tube(m, prev, p, d, color, Enum.Material.Wood, nc())
		Kit.ball(m, d * 0.98, p, color, Enum.Material.Wood, nc())
		prev = p
	end
end

-- árvore esculpida; devolve false se a malha não carregou (aí entra a versão de peças)
local function meshTree(parent: Instance, key: string, base: Vector3, k: number, yaw: number): boolean
	local mp, cf = TrecoModels.meshClone("ilha_" .. key)
	if not mp or not cf then
		return false
	end
	mp.Size *= k
	mp.CFrame = CFrame.new(base) * CFrame.Angles(0, yaw, 0) * CFrame.new(cf.Position * k) * cf.Rotation
	mp.CanCollide = true
	mp.CanQuery = true
	mp.CastShadow = true
	mp.Name = key
	mp:SetAttribute("Bob", "folha")
	mp.Parent = parent
	return true
end

local function mangoTree(parent: Instance, base: Vector3)
	if meshTree(parent, "mangueira", base, 3.1, base.X * 0.1) then
		return
	end
	local m = Kit.model(parent, "Mangueira")
	local bark = Color3.fromRGB(88, 70, 56)
	-- tronco grosso com raiz saltada e duas forquilhas
	local fork = base + Vector3.new(0.6, 9, -0.4)
	Kit.tube(m, base + Vector3.new(0, -1, 0), fork, 3.4, bark, Enum.Material.Wood)
	for i = 0, 4 do
		local a = i / 5 * math.pi * 2 + 0.3
		Kit.tube(m, base + Vector3.new(0, 1.6, 0), base + Vector3.new(math.cos(a) * 3.2, -0.3, math.sin(a) * 3.2), 1.3, bark, Enum.Material.Wood, nc())
	end
	local tips = { Vector3.new(7, 7, 3), Vector3.new(-6, 8, 4), Vector3.new(2, 9, -7), Vector3.new(-3, 10, -2) }
	for _, t in tips do
		trunk(m, fork, fork + t, 2, 0.8, bark)
	end
	-- copa de mangueira: cúpula larga e escura, mais larga do que alta, feita de tufos achatados
	local center = fork + Vector3.new(0, 9, 0)
	local greens = { Color3.fromRGB(58, 86, 40), Color3.fromRGB(70, 100, 46), Color3.fromRGB(50, 76, 36), Color3.fromRGB(84, 114, 52) }
	local N = 30
	for i = 0, N - 1 do
		-- pontos espalhados numa meia-esfera (espiral de Fibonacci)
		local y = 1 - (i / (N - 1)) * 1.15
		local r = math.sqrt(math.max(0, 1 - y * y))
		local th = i * 2.39996
		local pos = center + Vector3.new(math.cos(th) * r * 13, y * 7.5, math.sin(th) * r * 13)
		local size = Vector3.new(rng:NextNumber(8, 11), rng:NextNumber(5, 7), rng:NextNumber(8, 11))
		local tone = if y > 0.5 then greens[4] elseif y < -0.05 then greens[3] else greens[rng:NextInteger(1, 2)]
		Kit.ellipsoid(m, size, CFrame.new(pos) * CFrame.Angles(rng:NextNumber(-0.25, 0.25), rng:NextNumber(0, 6.28), rng:NextNumber(-0.25, 0.25)), tone, Enum.Material.Grass, nc())
	end
	Kit.ellipsoid(m, Vector3.new(24, 12, 24), CFrame.new(center + Vector3.new(0, -0.5, 0)), greens[3], Enum.Material.Grass, nc())
	-- mangas penduradas no cabinho, entre verdes e rosadas
	local mangoTones = { Color3.fromRGB(132, 150, 60), Color3.fromRGB(206, 150, 54), Color3.fromRGB(190, 82, 60) }
	for i = 1, 12 do
		local a = i / 12 * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
		local rr = rng:NextNumber(8, 12)
		local p = center + Vector3.new(math.cos(a) * rr, rng:NextNumber(-6.5, -4.5), math.sin(a) * rr)
		Kit.tube(m, p + Vector3.new(0, 1.6, 0), p + Vector3.new(0, 0.6, 0), 0.08, Color3.fromRGB(70, 60, 40), Enum.Material.Wood, nc())
		Kit.ellipsoid(m, Vector3.new(1, 1.5, 0.9), CFrame.new(p) * CFrame.Angles(0, a, 0.25), mangoTones[i % 3 + 1], Enum.Material.SmoothPlastic, nc())
	end
	-- mangas caídas no chão (uma bicada)
	for i = 1, 4 do
		local a = rng:NextNumber(0, math.pi * 2)
		Kit.ellipsoid(m, Vector3.new(1, 0.8, 1.4), CFrame.new(base + Vector3.new(math.cos(a) * rng:NextNumber(4, 10), 0.35, math.sin(a) * rng:NextNumber(4, 10))) * CFrame.Angles(0, a, 0), mangoTones[i % 3 + 1], Enum.Material.SmoothPlastic, nc())
	end
	-- balanço de pneu num galho
	local hang = fork + tips[1] * 0.75
	local tire = Vector3.new(hang.X, base.Y + 3.2, hang.Z)
	Kit.tube(m, hang, tire + Vector3.new(0, 1.6, 0), 0.2, Color3.fromRGB(196, 180, 140), Enum.Material.Fabric, nc())
	Kit.cyl(m, 1.1, 3.6, CFrame.new(tire) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(34, 34, 36), Enum.Material.Rubber, nc())
	Kit.cyl(m, 1.15, 1.8, CFrame.new(tire) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(20, 20, 22), Enum.Material.Rubber, nc())
end

-- Ipê: tronco fino e torto, copa rala TODA de flor (amarelo ou roxo) e o chão forrado de flor caída
local function ipeTree(parent: Instance, base: Vector3, purple: boolean, seed: number)
	if meshTree(parent, if purple then "iperoxo" else "ipeamarelo", base, 2.9, seed) then
		return
	end
	local m = Kit.model(parent, if purple then "IpeRoxo" else "IpeAmarelo")
	local rng = Random.new(seed)
	local bark = Color3.fromRGB(104, 92, 80)
	local fork = base + Vector3.new(rng:NextNumber(-1, 1), 8, rng:NextNumber(-1, 1))
	Kit.tube(m, base + Vector3.new(0, -1, 0), fork, 1.5, bark, Enum.Material.Wood)
	local flowers = if purple
		then { Color3.fromRGB(176, 92, 168), Color3.fromRGB(196, 118, 186), Color3.fromRGB(150, 74, 150), Color3.fromRGB(214, 150, 204) }
		else { Color3.fromRGB(242, 196, 40), Color3.fromRGB(250, 214, 70), Color3.fromRGB(226, 172, 30), Color3.fromRGB(252, 228, 120) }
	for b = 0, 3 do
		local a = b / 4 * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local tip = fork + Vector3.new(math.cos(a) * 5, rng:NextNumber(4, 6.5), math.sin(a) * 5)
		trunk(m, fork, tip, 0.9, 0.35, bark)
		-- cachos de flor em volta da ponta do galho
		for c = 1, 7 do
			local off = Vector3.new(rng:NextNumber(-2.6, 2.6), rng:NextNumber(-1.2, 1.8), rng:NextNumber(-2.6, 2.6))
			local d = rng:NextNumber(1.8, 3.2)
			Kit.ellipsoid(m, Vector3.new(d, d * 0.75, d), CFrame.new(tip + off), flowers[(c + b) % #flowers + 1], Enum.Material.Fabric, nc({ CastShadow = c % 2 == 0 }))
		end
	end
	-- tapete de flor caída em volta do pé
	for i = 1, 26 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(1.5, 8)
		Kit.cyl(m, 0.08, rng:NextNumber(0.6, 1.3), CFrame.new(base + Vector3.new(math.cos(a) * r, 0.06, math.sin(a) * r)) * CFrame.Angles(0, 0, math.rad(90)), flowers[i % #flowers + 1], Enum.Material.SmoothPlastic, nc({ CastShadow = false }))
	end
end

-- Quadro-negro de recordes: lousa verde de escola numa moldura de madeira, em dois pés, com calha de giz
local function recordsBoard(parent: Instance, base: Vector3, facing: Vector3)
	local m = Kit.model(parent, "QuadroDeRecordes")
	local cf = CFrame.lookAt(base, base + Vector3.new(facing.X, 0, facing.Z))
	local wood = Color3.fromRGB(132, 92, 58)
	local W, H = 15, 8.5
	for _, sx in { -1, 1 } do
		Kit.part(m, Vector3.new(0.7, 12.5, 0.7), cf * CFrame.new(sx * (W / 2 + 0.2), 6.25, 0), wood, Enum.Material.Wood)
		Kit.part(m, Vector3.new(0.6, 0.6, 3.4), cf * CFrame.new(sx * (W / 2 + 0.2), 0.3, 0), wood, Enum.Material.Wood, nc())
	end
	local board = Kit.part(m, Vector3.new(W, H, 0.3), cf * CFrame.new(0, 7.6, 0), Color3.fromRGB(40, 66, 54), Enum.Material.SmoothPlastic, { Name = "Lousa" })
	-- moldura
	Kit.part(m, Vector3.new(W + 1, 0.6, 0.6), cf * CFrame.new(0, 7.6 + H / 2 + 0.3, 0), wood, Enum.Material.Wood, nc())
	Kit.part(m, Vector3.new(W + 1, 0.5, 0.6), cf * CFrame.new(0, 7.6 - H / 2 - 0.25, 0), wood, Enum.Material.Wood, nc())
	-- calha de giz com giz e apagador
	Kit.part(m, Vector3.new(W, 0.2, 0.9), cf * CFrame.new(0, 7.6 - H / 2 - 0.45, -0.55), wood, Enum.Material.Wood, nc())
	for i, c in { Color3.fromRGB(246, 244, 236), Color3.fromRGB(240, 200, 200), Color3.fromRGB(246, 230, 150) } do
		Kit.cyl(m, 0.9, 0.22, cf * CFrame.new(-4 + i * 0.9, 7.6 - H / 2 - 0.22, -0.6) * CFrame.Angles(0, 0, 0), c, Enum.Material.SmoothPlastic, nc())
	end
	Kit.part(m, Vector3.new(1.6, 0.35, 0.6), cf * CFrame.new(4, 7.6 - H / 2 - 0.15, -0.6), Color3.fromRGB(60, 48, 40), Enum.Material.Fabric, nc())
	Kit.part(m, Vector3.new(1.6, 0.18, 0.6), cf * CFrame.new(4, 7.6 - H / 2 - 0.42, -0.6), Color3.fromRGB(210, 206, 196), Enum.Material.Fabric, nc())
	-- telhadinho de zinco por cima, para a chuva não apagar o giz
	Kit.wedge(m, Vector3.new(W + 2.4, 1.2, 1.6), cf * CFrame.new(0, 7.6 + H / 2 + 1.2, -0.8), Color3.fromRGB(150, 156, 160), Enum.Material.CorrodedMetal, nc())
	Kit.wedge(m, Vector3.new(W + 2.4, 1.2, 1.6), cf * CFrame.new(0, 7.6 + H / 2 + 1.2, 0.8) * CFrame.Angles(0, math.pi, 0), Color3.fromRGB(150, 156, 160), Enum.Material.CorrodedMetal, nc())
	return board
end

local function clothesline(parent: Instance, a: Vector3, b: Vector3)
	local m = Kit.model(parent, "Varal")
	local along = (b - a).Unit -- (olhar de `b` para `b` daria posição inválida)
	for _, p in { a, b } do
		Kit.column(m, 9, 0.6, p, P.WoodLight, Enum.Material.Wood)
		local top = p + Vector3.new(0, 8.6, 0)
		Kit.part(m, Vector3.new(3, 0.4, 0.4), CFrame.lookAt(top, top + along) * CFrame.Angles(0, math.rad(90), 0), P.WoodLight, Enum.Material.Wood, nc())
	end
	local clothes = {
		{ c = P.Tomato, kind = "shirt" }, { c = P.Sky, kind = "towel" }, { c = P.Egg, kind = "shirt" },
		{ c = P.White, kind = "sheet" }, { c = P.Pink, kind = "sock" }, { c = P.Turquoise, kind = "towel" },
	}
	local dir = (b - a)
	local span = dir.Magnitude
	for line = 0, 1 do
		local off = Vector3.new(-dir.Unit.Z, 0, dir.Unit.X) * (line - 0.5) * 1.6
		local y = 8.6
		-- fio com barriga (5 trechos)
		local prev = a + off + Vector3.new(0, y, 0)
		for s = 1, 6 do
			local t = s / 6
			local sag = math.sin(t * math.pi) * 0.9
			local cur = a + dir * t + off + Vector3.new(0, y - sag, 0)
			Kit.tube(m, prev, cur, 0.08, P.Paper, Enum.Material.SmoothPlastic, nc())
			prev = cur
		end
		for i, cl in clothes do
			if (i + line) % 2 == 0 then
				continue
			end
			local t = (i - 0.5) / #clothes
			local sag = math.sin(t * math.pi) * 0.9
			local at = a + dir * t + off + Vector3.new(0, y - sag, 0)
			local face = CFrame.lookAt(at, at + Vector3.new(-dir.Unit.Z, 0, dir.Unit.X)) * CFrame.Angles(0, 0, rng:NextNumber(-0.06, 0.06))
			if cl.kind == "shirt" then
				Kit.part(m, Vector3.new(2.6, 2.8, 0.1), face * CFrame.new(0, -1.5, 0), cl.c, Enum.Material.Fabric, nc())
				for _, sx in { -1, 1 } do
					Kit.part(m, Vector3.new(1.2, 0.9, 0.1), face * CFrame.new(sx * 1.6, -0.6, 0) * CFrame.Angles(0, 0, sx * 0.5), cl.c, Enum.Material.Fabric, nc())
				end
			elseif cl.kind == "towel" then
				Kit.part(m, Vector3.new(2.2, 3.8, 0.1), face * CFrame.new(0, -1.9, 0), cl.c, Enum.Material.Fabric, nc())
				Kit.part(m, Vector3.new(2.2, 0.35, 0.12), face * CFrame.new(0, -3.2, 0), P.White, Enum.Material.Fabric, nc())
			elseif cl.kind == "sheet" then
				Kit.part(m, Vector3.new(span / #clothes * 1.6, 4.6, 0.1), face * CFrame.new(0, -2.3, 0), cl.c, Enum.Material.Fabric, nc())
			else
				Kit.part(m, Vector3.new(0.6, 1.6, 0.1), face * CFrame.new(0, -0.8, 0), cl.c, Enum.Material.Fabric, nc())
				Kit.part(m, Vector3.new(0.9, 0.5, 0.1), face * CFrame.new(0.2, -1.6, 0), cl.c, Enum.Material.Fabric, nc())
			end
			-- prendedor
			Kit.part(m, Vector3.new(0.18, 0.55, 0.22), face * CFrame.new(0, -0.1, 0), P.Egg, Enum.Material.SmoothPlastic, nc())
		end
	end
	-- bacia de roupa no chão
	local mid = (a + b) / 2 + Vector3.new(2, 0, 2)
	Kit.cyl(m, 1.4, 3.4, CFrame.new(mid + Vector3.new(0, 0.7, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Sky, Enum.Material.SmoothPlastic)
	Kit.ball(m, 1.1, mid + Vector3.new(0.4, 1.4, 0), P.White, Enum.Material.Fabric, nc())
	Kit.ball(m, 1, mid + Vector3.new(-0.5, 1.4, 0.3), P.Pink, Enum.Material.Fabric, nc())
end

local function waterTower(parent: Instance, base: Vector3)
	local m = Kit.model(parent, "CaixaDagua")
	-- torre de tijolo com escadinha e a caixa azul em cima
	for _, x in { -3, 3 } do
		for _, z in { -3, 3 } do
			Kit.part(m, Vector3.new(1.4, 16, 1.4), CFrame.new(base + Vector3.new(x, 8, z)), P.Tile, Enum.Material.Brick)
		end
	end
	Kit.part(m, Vector3.new(8.4, 0.8, 8.4), CFrame.new(base + Vector3.new(0, 16.4, 0)), P.Concrete, Enum.Material.Concrete)
	for i = 0, 3 do
		local y = 3 + i * 3.6
		Kit.part(m, Vector3.new(7, 0.5, 0.5), CFrame.new(base + Vector3.new(0, y, -3)), P.Tile, Enum.Material.Brick, nc())
		Kit.part(m, Vector3.new(0.5, 0.5, 7), CFrame.new(base + Vector3.new(3, y + 1.8, 0)), P.Tile, Enum.Material.Brick, nc())
	end
	local tankBase = base + Vector3.new(0, 16.8, 0)
	-- caixa de polietileno azul (a de toda laje do Brasil), tampa cônica
	local tank = Color3.fromRGB(44, 116, 178)
	Kit.cyl(m, 6, 8.6, CFrame.new(tankBase + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.rad(90)), tank, Enum.Material.Plastic)
	Kit.cyl(m, 0.6, 9.2, CFrame.new(tankBase + Vector3.new(0, 6.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), tank:Lerp(P.White, 0.08), Enum.Material.Plastic)
	for k = 0, 3 do
		Kit.cyl(m, 0.5, 8.4 - k * 1.8, CFrame.new(tankBase + Vector3.new(0, 6.7 + k * 0.4, 0)) * CFrame.Angles(0, 0, math.rad(90)), tank:Lerp(P.White, 0.08), Enum.Material.Plastic, nc())
	end
	-- frisos horizontais da caixa
	for _, y in { 1.2, 2.9, 4.6 } do
		Kit.cyl(m, 0.3, 8.9, CFrame.new(tankBase + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(38, 102, 160), Enum.Material.Plastic, nc())
	end
	-- cano descendo
	Kit.tube(m, tankBase + Vector3.new(3.6, 1, 0), base + Vector3.new(3.6, 0.5, 0), 0.6, P.Steel, Enum.Material.Metal, nc())
	-- gato dormindo em cima (bola laranja com orelhas e rabo)
	local cat = tankBase + Vector3.new(1.4, 8.6, 1)
	Kit.ellipsoid(m, Vector3.new(2.4, 1.3, 1.6), CFrame.new(cat), P.Mango, Enum.Material.SmoothPlastic, nc())
	Kit.ball(m, 1.2, cat + Vector3.new(1.2, 0.3, 0), P.Mango, Enum.Material.SmoothPlastic, nc())
	for _, z in { -0.35, 0.35 } do
		Kit.wedge(m, Vector3.new(0.2, 0.5, 0.4), CFrame.new(cat + Vector3.new(1.3, 0.95, z)) * CFrame.Angles(0, math.rad(90), 0), P.Mango, Enum.Material.SmoothPlastic, nc())
	end
	Kit.tube(m, cat + Vector3.new(-1.1, 0, 0), cat + Vector3.new(-1.8, -0.5, 1.2), 0.35, P.Mango, Enum.Material.SmoothPlastic, nc())
end

local function laje(parent: Instance, base: Vector3, facing: number)
	local m = Kit.model(parent, "Laje")
	local cf = CFrame.new(base) * CFrame.Angles(0, facing, 0)
	-- casinha de reboco com janela e a laje em cima (escada de ferro do lado)
	local wall = P.Plaster
	Kit.part(m, Vector3.new(14, 9, 10), cf * CFrame.new(0, 4.5, 0), wall, Enum.Material.Plaster)
	-- faixa de tinta descascada na base
	Kit.part(m, Vector3.new(14.1, 1.6, 10.1), cf * CFrame.new(0, 0.8, 0), P.Turquoise, Enum.Material.Plaster, nc())
	-- janela basculante e porta
	Kit.part(m, Vector3.new(3.4, 2.6, 0.3), cf * CFrame.new(-3, 5.6, -5.05), P.Sky, Enum.Material.Glass, nc({ Reflectance = 0.2 }))
	Kit.part(m, Vector3.new(3.8, 3, 0.2), cf * CFrame.new(-3, 5.6, -5.0), P.White, Enum.Material.SmoothPlastic, nc())
	Kit.part(m, Vector3.new(3, 6.4, 0.3), cf * CFrame.new(3.5, 3.2, -5.05), P.Tomato, Enum.Material.Wood, nc())
	Kit.ball(m, 0.4, (cf * CFrame.new(2.4, 3.2, -5.3)).Position, P.Gold, Enum.Material.Metal, nc())
	-- laje: piso + mureta baixa + cadeira de praia + guarda-sol
	Kit.part(m, Vector3.new(14.6, 0.8, 10.6), cf * CFrame.new(0, 9.4, 0), P.Concrete, Enum.Material.Concrete)
	for _, sx in { -1, 1 } do
		Kit.part(m, Vector3.new(0.6, 1.4, 10.6), cf * CFrame.new(sx * 7, 10.5, 0), P.Concrete, Enum.Material.Concrete)
	end
	Kit.part(m, Vector3.new(14.6, 1.4, 0.6), cf * CFrame.new(0, 10.5, 5), P.Concrete, Enum.Material.Concrete)
	-- cadeira de praia listrada
	local chair = cf * CFrame.new(-2, 10.2, 1)
	for i = 0, 4 do
		local c = if i % 2 == 0 then P.Egg else P.Sky
		Kit.part(m, Vector3.new(2.4, 0.15, 0.6), chair * CFrame.new(0, 0.6 + i * 0.35, -0.6 + i * 0.3) * CFrame.Angles(math.rad(-50), 0, 0), c, Enum.Material.Fabric, nc())
	end
	Kit.part(m, Vector3.new(2.4, 0.15, 2.4), chair * CFrame.new(0, 0.6, 1), P.Egg, Enum.Material.Fabric, nc())
	-- guarda-sol
	local pole = cf * CFrame.new(2.5, 9.8, 1.5)
	Kit.tube(m, pole.Position, (pole * CFrame.new(0, 6, 0)).Position, 0.25, P.White, Enum.Material.Metal, nc())
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		local c = if i % 2 == 0 then P.Tomato else P.White
		Kit.part(m, Vector3.new(0.2, 0.15, 3.6), pole * CFrame.new(0, 5.6, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -1.8) * CFrame.Angles(math.rad(-14), 0, 0), c, Enum.Material.Fabric, nc())
		Kit.wedge(m, Vector3.new(0.15, 0.8, 3.6), pole * CFrame.new(0, 5.6, 0) * CFrame.Angles(0, a + 0.39, 0) * CFrame.new(0, -0.3, -1.8) * CFrame.Angles(math.rad(-14), 0, 0), c, Enum.Material.Fabric, nc())
	end
	-- escada de ferro encostada
	local ladder = cf * CFrame.new(7.6, 0, -2)
	for _, z in { -0.8, 0.8 } do
		Kit.tube(m, (ladder * CFrame.new(0, 0, z)).Position, (ladder * CFrame.new(-0.4, 10.4, z)).Position, 0.25, P.Graphite, Enum.Material.Metal, nc())
	end
	for i = 1, 7 do
		Kit.tube(m, (ladder * CFrame.new(-i * 0.05, i * 1.4, -0.8)).Position, (ladder * CFrame.new(-i * 0.05, i * 1.4, 0.8)).Position, 0.18, P.Graphite, Enum.Material.Metal, nc())
	end
	-- vaso de comigo-ninguém-pode na porta
	local pot = (cf * CFrame.new(5.8, 0, -6.4)).Position
	Kit.cyl(m, 1.6, 1.6, CFrame.new(pot + Vector3.new(0, 0.8, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Tile, Enum.Material.Brick, nc())
	for i = 1, 5 do
		local a = i / 5 * math.pi * 2
		Kit.ellipsoid(m, Vector3.new(0.6, 2.4, 0.15), CFrame.new(pot + Vector3.new(math.cos(a) * 0.6, 2.6, math.sin(a) * 0.6)) * CFrame.Angles(math.sin(a) * 0.5, 0, -math.cos(a) * 0.5), P.Leaf, Enum.Material.SmoothPlastic, nc())
	end
end

local function scarecrow(m: Instance, at: Vector3, yaw: number)
	local cf = CFrame.new(at) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, math.rad(4))
	local wood = Color3.fromRGB(110, 90, 66)
	Kit.part(m, Vector3.new(0.45, 8.4, 0.45), cf * CFrame.new(0, 4.2, 0), wood, Enum.Material.Wood, nc())
	Kit.part(m, Vector3.new(5.8, 0.4, 0.4), cf * CFrame.new(0, 5.6, 0), wood, Enum.Material.Wood, nc())
	-- camisa xadrez velha: corpo e mangas, com listras cruzadas
	local shirt = Color3.fromRGB(128, 54, 44)
	local stripe = Color3.fromRGB(70, 36, 34)
	Kit.part(m, Vector3.new(2.3, 2.8, 1.1), cf * CFrame.new(0, 4.4, 0) * CFrame.Angles(0, 0, math.rad(-3)), shirt, Enum.Material.Fabric, nc())
	Kit.part(m, Vector3.new(5, 0.95, 0.95), cf * CFrame.new(0, 5.6, 0), shirt, Enum.Material.Fabric, nc())
	for i = -2, 2 do
		Kit.part(m, Vector3.new(0.12, 2.8, 1.14), cf * CFrame.new(i * 0.45, 4.4, 0), stripe, Enum.Material.Fabric, nc())
		Kit.part(m, Vector3.new(0.12, 0.99, 0.99), cf * CFrame.new(1.3 + i * 0.55, 5.6, 0), stripe, Enum.Material.Fabric, nc())
		Kit.part(m, Vector3.new(0.12, 0.99, 0.99), cf * CFrame.new(-1.3 + i * 0.55, 5.6, 0), stripe, Enum.Material.Fabric, nc())
	end
	for k = 0, 3 do
		Kit.part(m, Vector3.new(2.34, 0.12, 1.14), cf * CFrame.new(0, 3.3 + k * 0.7, 0), stripe, Enum.Material.Fabric, nc())
	end
	-- calça jeans pendurada e palha saindo das mangas e da barra
	local jeans = Color3.fromRGB(62, 80, 108)
	for _, sx in { -1, 1 } do
		Kit.part(m, Vector3.new(0.9, 2.6, 0.9), cf * CFrame.new(sx * 0.55, 1.9, 0) * CFrame.Angles(0, 0, sx * 0.05), jeans, Enum.Material.Fabric, nc())
		for q = 0, 3 do
			local base = cf * CFrame.new(sx * 2.5, 5.6, 0)
			Kit.tube(m, base.Position, (base * CFrame.new(sx * 0.9, -0.3 - q * 0.2, (q - 1.5) * 0.25)).Position, 0.08, P.Straw, Enum.Material.Fabric, nc())
		end
	end
	-- cabeça de saco de estopa com cara costurada
	local burlap = Color3.fromRGB(176, 152, 112)
	local head = cf * CFrame.new(0, 7.1, 0)
	Kit.ellipsoid(m, Vector3.new(1.9, 2.1, 1.8), head, burlap, Enum.Material.Fabric, nc())
	Kit.cyl(m, 0.25, 1.1, cf * CFrame.new(0, 6.1, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(150, 120, 80), Enum.Material.Fabric, nc())
	local thread = Color3.fromRGB(40, 32, 28)
	for _, x in { -0.42, 0.42 } do
		for _, r in { 0.7, -0.7 } do
			Kit.part(m, Vector3.new(0.45, 0.08, 0.05), head * CFrame.new(x, 0.25, -0.88) * CFrame.Angles(0, 0, r), thread, Enum.Material.Fabric, nc())
		end
	end
	for i = -2, 2 do
		Kit.part(m, Vector3.new(0.22, 0.07, 0.05), head * CFrame.new(i * 0.24, -0.42 + math.abs(i) * 0.05, -0.85), thread, Enum.Material.Fabric, nc())
	end
	-- chapéu de palha torto com fita vermelha
	local hat = head * CFrame.new(0.1, 1, 0) * CFrame.Angles(0, 0, math.rad(-9))
	Kit.cyl(m, 0.15, 3.8, hat * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(214, 184, 116), Enum.Material.Fabric, nc())
	Kit.cyl(m, 1, 1.9, hat * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(214, 184, 116), Enum.Material.Fabric, nc())
	Kit.cyl(m, 0.3, 1.95, hat * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(160, 40, 34), Enum.Material.Fabric, nc())
end

local function veggieGarden(parent: Instance, base: Vector3, facing: number)
	local m = Kit.model(parent, "Horta")
	local cf = CFrame.new(base) * CFrame.Angles(0, facing, 0)
	local plank = Color3.fromRGB(128, 108, 84)
	local bamboo = Color3.fromRGB(182, 162, 104)
	for row = -1, 1 do
		local bed = cf * CFrame.new(row * 4.4, 0, 0)
		-- canteiro de terra fofa, levantado com tábua velha
		Kit.part(m, Vector3.new(3.2, 0.9, 12), bed * CFrame.new(0, 0.45, 0), Color3.fromRGB(190, 160, 136), Enum.Material.Ground, { MaterialVariant = "terra" })
		for _, sx in { -1.75, 1.75 } do
			Kit.part(m, Vector3.new(0.3, 1.1, 12.5), bed * CFrame.new(sx, 0.55, 0), plank, Enum.Material.WoodPlanks, nc())
		end
		for _, sz in { -6.2, 6.2 } do
			Kit.part(m, Vector3.new(3.8, 1.1, 0.3), bed * CFrame.new(0, 0.55, sz), plank, Enum.Material.WoodPlanks, nc())
		end
		if row == 0 then
			-- couve: rosetas de folha larga verde-azulada, abertas para cima
			for i = -2, 2 do
				local p = bed * CFrame.new(rng:NextNumber(-0.3, 0.3), 0.9, i * 2.3)
				for k = 0, 6 do
					local a = k / 7 * math.pi * 2
					local outer = k < 5
					local len = if outer then 1.9 else 1.1
					Kit.ellipsoid(m, Vector3.new(len, 0.18, len * 0.75), p * CFrame.Angles(0, a, 0) * CFrame.new(len * 0.42, 0.35, 0) * CFrame.Angles(0, 0, if outer then 0.55 else 1.0), Color3.fromRGB(86, 120, 92):Lerp(Color3.fromRGB(110, 140, 100), rng:NextNumber()), Enum.Material.SmoothPlastic, nc())
				end
			end
		else
			-- tomateiro amarrado em bambu (armação em A), folhagem miúda e cachos de tomate
			for i = -2, 2 do
				local p = bed * CFrame.new(0, 0.9, i * 2.3)
				local top = p * CFrame.new(0, 4.2, 0)
				for _, sx in { -1, 1 } do
					Kit.tube(m, (p * CFrame.new(sx * 1, 0, 0)).Position, (top * CFrame.new(sx * 0.15, 0, 0)).Position, 0.16, bamboo, Enum.Material.Wood, nc())
				end
				for k = 0, 5 do
					local h = 0.6 + k * 0.6
					local off = p * CFrame.new(rng:NextNumber(-0.6, 0.6), h, rng:NextNumber(-0.5, 0.5))
					Kit.ellipsoid(m, Vector3.new(rng:NextNumber(1, 1.4), 0.5, rng:NextNumber(0.8, 1.1)), off * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6), rng:NextNumber(-0.4, 0.4)), Color3.fromRGB(64, 100, 50):Lerp(Color3.fromRGB(90, 126, 60), rng:NextNumber()), Enum.Material.Grass, nc())
				end
				local tones = { Color3.fromRGB(196, 50, 36), Color3.fromRGB(216, 110, 50), Color3.fromRGB(120, 150, 60) }
				for k = 0, 2 do
					local c = p * CFrame.new(rng:NextNumber(-0.5, 0.5), 1.3 + k * 0.9, -0.55)
					for q = 0, 2 do
						Kit.ball(m, 0.5, (c * CFrame.new((q - 1) * 0.35, -math.abs(q - 1) * 0.2, 0)).Position, tones[(k + q) % 3 + 1], Enum.Material.SmoothPlastic, nc({ Reflectance = 0.05 }))
					end
				end
			end
			Kit.tube(m, (bed * CFrame.new(0, 5.1, -6)).Position, (bed * CFrame.new(0, 5.1, 6)).Position, 0.14, bamboo, Enum.Material.Wood, nc())
		end
	end
	-- regador de zinco
	local w = (cf * CFrame.new(7.4, 0, 3)).Position
	local zinc = Color3.fromRGB(150, 156, 160)
	Kit.cyl(m, 1.9, 1.7, CFrame.new(w + Vector3.new(0, 0.95, 0)) * CFrame.Angles(0, 0, math.rad(90)), zinc, Enum.Material.Metal, nc({ Reflectance = 0.08 }))
	Kit.tube(m, w + Vector3.new(0.6, 0.6, 0), w + Vector3.new(2.2, 1.9, 0), 0.28, zinc, Enum.Material.Metal, nc())
	Kit.cyl(m, 0.25, 0.6, CFrame.new(w + Vector3.new(2.3, 2, 0)) * CFrame.Angles(0, 0, math.rad(40)), zinc, Enum.Material.Metal, nc())
	Kit.ring(m, CFrame.new(w + Vector3.new(-0.2, 2, 0)) * CFrame.Angles(0, math.rad(90), 0), 0.7, 0.16, zinc, Enum.Material.Metal, 8)
	scarecrow(m, (cf * CFrame.new(-7.8, 0, -4)).Position, facing + math.rad(20))
end

-- Bandeirinhas de festa junina: fio com barriga e triângulos coloridos alternados
local function flags(parent: Instance, a: Vector3, b: Vector3, sag: number)
	local m = Kit.model(parent, "Bandeirinhas")
	local colors = { P.Tomato, P.Egg, P.Sky, P.Turquoise, P.Pink, P.Lilac, P.White }
	local d = b - a
	local n = math.floor(d.Magnitude / 2.6)
	local function at(t: number): Vector3
		return a + d * t - Vector3.new(0, math.sin(t * math.pi) * sag, 0)
	end
	local segs = 10
	for s = 1, segs do
		Kit.tube(m, at((s - 1) / segs), at(s / segs), 0.08, P.Paper, Enum.Material.SmoothPlastic, nc({ CastShadow = false }))
	end
	local flat = Vector3.new(d.X, 0, d.Z).Unit
	for i = 1, n - 1 do
		local t = i / n
		local p = at(t)
		local c = colors[(i - 1) % #colors + 1]
		local cf = CFrame.lookAt(p, p + Vector3.new(-flat.Z, 0, flat.X)) * CFrame.new(0, -0.75, 0)
		-- triângulo apontando para baixo: duas cunhas costas com costas
		Kit.wedge(m, Vector3.new(0.05, 1.5, 0.75), cf * CFrame.new(0, 0, -0.375) * CFrame.Angles(0, math.rad(90), math.rad(180)), c, Enum.Material.Fabric, nc({ CastShadow = false }))
		Kit.wedge(m, Vector3.new(0.05, 1.5, 0.75), cf * CFrame.new(0, 0, 0.375) * CFrame.Angles(0, math.rad(-90), math.rad(180)), c, Enum.Material.Fabric, nc({ CastShadow = false }))
	end
end

-- Nuvens fofas embaixo e em volta da ilha (vende a ideia de "flutuando")
local function lighting()
	Lighting.ClockTime = 14.3
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(110, 100, 120)
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 170)
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.5
	Lighting.ExposureCompensation = 0.15
	Lighting.GlobalShadows = true
	for _, c in Lighting:GetChildren() do
		if c:IsA("PostEffect") or c:IsA("Atmosphere") or c:IsA("Sky") then
			c:Destroy()
		end
	end
	local atm = Instance.new("Atmosphere")
	atm.Density = 0.26
	atm.Offset = 0.1
	atm.Color = Color3.fromRGB(190, 225, 255)
	atm.Decay = Color3.fromRGB(120, 170, 230)
	atm.Glare = 0.3
	atm.Haze = 0.8
	atm.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.55
	bloom.Size = 22
	bloom.Threshold = 1.6
	bloom.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Saturation = 0.18
	cc.Contrast = 0.08
	cc.Brightness = 0.02
	cc.TintColor = Color3.fromRGB(255, 250, 240)
	cc.Parent = Lighting
	local rays = Instance.new("SunRaysEffect")
	rays.Intensity = 0.06
	rays.Spread = 0.8
	rays.Parent = Lighting
	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	if terrain and not terrain:FindFirstChildOfClass("Clouds") then
		local cl = Instance.new("Clouds")
		cl.Cover = 0.55
		cl.Density = 0.6
		cl.Color = Color3.fromRGB(255, 255, 255)
		cl.Parent = terrain
	end
	-- FallenPartsDestroyHeight e a grama (Decoration) ficam no default.project.json: script de jogo NÃO
	-- pode escrever nelas no servidor real, e o erro cancelava a montagem do quintal inteiro.
end

------------------------------------------------------------------------------------------
-- Muro do quintal: bloco com chapisco, mancha de umidade embaixo, caco de vidro em cima e,
-- num trecho, o letreiro pintado à mão da Dona Chica. Tem buraco onde o muro caiu.
------------------------------------------------------------------------------------------
Yard.WallRadius = 177
local function wall(parent: Instance)
	local f = Kit.model(parent, "Muro")
	local R = Yard.WallRadius
	local seg = 10
	local n = math.floor(2 * math.pi * R / seg)
	local plaster = Color3.fromRGB(200, 192, 176)
	local gaps = { [11] = true, [12] = true, [47] = true, [80] = true, [81] = true }
	local glass = { Color3.fromRGB(70, 120, 70), Color3.fromRGB(120, 84, 40), Color3.fromRGB(180, 200, 190) }
	for i = 0, n - 1 do
		local a = (i + 0.5) / n * math.pi * 2
		local pos = Vector3.new(math.cos(a) * R, 0, math.sin(a) * R)
		local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0)) -- frente para o centro
		local len = 2 * math.pi * R / n + 0.15
		-- porteira: abertura onde começa cada estrada do continente
		local off = (math.deg(a) - 22.5 + 22.5) % 45 - 22.5
		if math.abs(math.rad(off)) * R < 11.5 then
			continue
		end
		if gaps[i] then
			-- pedaço caído: só a base e uns blocos no chão
			Kit.part(f, Vector3.new(len, 1.2, 1.2), cf * CFrame.new(0, -0.2, 0), plaster, Enum.Material.Plaster)
			for k = 0, 2 do
				Kit.part(f, Vector3.new(2.6, 1.3, 1.2), cf * CFrame.new(rng:NextNumber(-3, 3), 0.4, rng:NextNumber(-3, -0.5)) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 3), rng:NextNumber(-0.3, 0.3)), Color3.fromRGB(150, 146, 140), Enum.Material.Concrete, nc())
				local _ = k
			end
			continue
		end
		local h = 4.6 + (if i % 7 == 3 then -0.4 else 0)
		local tone = plaster:Lerp(Color3.fromRGB(176, 168, 152), rng:NextNumber(0, 0.6))
		Kit.part(f, Vector3.new(len, h + 1, 1.2), cf * CFrame.new(0, h / 2 - 0.5, 0), tone, Enum.Material.Plaster)
		-- mancha de umidade (verde-escuro sujo) na base, dos dois lados
		for _, sz in { -0.62, 0.62 } do
			Kit.part(f, Vector3.new(len, rng:NextNumber(0.6, 1.3), 0.04), cf * CFrame.new(0, 0.3, sz), Color3.fromRGB(96, 98, 80), Enum.Material.Concrete, nc({ Transparency = 0.35 }))
		end
		-- pilar a cada segmento e capa de cimento
		Kit.part(f, Vector3.new(1.4, h + 1.3, 1.6), cf * CFrame.new(len / 2, h / 2 - 0.35, 0), tone:Lerp(Color3.fromRGB(150, 146, 140), 0.25), Enum.Material.Concrete, nc())
		Kit.part(f, Vector3.new(len, 0.3, 1.5), cf * CFrame.new(0, h + 0.15, 0), Color3.fromRGB(160, 156, 150), Enum.Material.Concrete, nc())
		-- caco de vidro cimentado em cima
		for k = 0, 3 do
			Kit.wedge(f, Vector3.new(0.1, rng:NextNumber(0.5, 0.9), rng:NextNumber(0.3, 0.6)), cf * CFrame.new(-len / 2 + 1.2 + k * 2.3, h + 0.6, rng:NextNumber(-0.3, 0.3)) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), glass[(i + k) % 3 + 1], Enum.Material.Glass, nc({ Transparency = 0.3, CastShadow = false }))
		end
		-- reboco caído mostrando o bloco
		if i % 5 == 2 then
			Kit.part(f, Vector3.new(rng:NextNumber(1.5, 3), rng:NextNumber(0.8, 1.6), 0.05), cf * CFrame.new(rng:NextNumber(-2.5, 2.5), rng:NextNumber(1.5, 3.4), -0.62), Color3.fromRGB(146, 142, 138), Enum.Material.Concrete, nc())
		end
	end
	-- letreiro pintado à mão no muro, virado para dentro, perto da casa
	local a = 5.5 * math.pi * 2 / Config.Nest.Count + 0.2
	local pos = Vector3.new(math.cos(a) * (R - 0.9), 0, math.sin(a) * (R - 0.9))
	local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
	local board = Kit.part(f, Vector3.new(22, 3.8, 0.05), cf * CFrame.new(0, 2.5, 0), Color3.fromRGB(236, 228, 206), Enum.Material.Plaster, nc())
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 24
	sg.LightInfluence = 0.9
	sg.Parent = board
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(0.96, 0.66)
	t.Position = UDim2.fromScale(0.02, 0.04)
	t.TextScaled = true
	t.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
	t.TextColor3 = Color3.fromRGB(168, 36, 30)
	t.Text = "VENDE-SE OVO CAIPIRA"
	t.Parent = sg
	local t2 = t:Clone()
	t2.Size = UDim2.fromScale(0.9, 0.26)
	t2.Position = UDim2.fromScale(0.05, 0.7)
	t2.TextColor3 = Color3.fromRGB(40, 70, 130)
	t2.Text = "TRATAR C/ DONA CHICA  ·  NÃO FIAMOS"
	t2.Parent = sg
end

------------------------------------------------------------------------------------------
-- Casa da Dona Chica: frente de reboco ocre, janelas de madeira azul, telhado de barro,
-- varanda com cadeira de plástico, tanque de lavar roupa e o número 47 esmaltado.
------------------------------------------------------------------------------------------
local function house(parent: Instance)
	local m = Kit.model(parent, "CasaDaDonaChica")
	local a = 5.5 * math.pi * 2 / Config.Nest.Count
	local pos = Vector3.new(math.cos(a), 0, math.sin(a)) * 150
	local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0)) -- frente (-Z) para o centro
	local W, H, D = 30, 12, 16
	local ochre = Color3.fromRGB(214, 180, 110)
	local blue = Color3.fromRGB(52, 98, 130)
	local tile = Color3.fromRGB(168, 86, 52)
	-- piso e degrau
	Kit.part(m, Vector3.new(W + 8, 1, D + 10), cf * CFrame.new(0, 0.2, -3), Color3.fromRGB(150, 70, 50), Enum.Material.CeramicTiles)
	Kit.part(m, Vector3.new(10, 0.5, 2), cf * CFrame.new(0, 0.25, -D / 2 - 6.6), Color3.fromRGB(170, 166, 158), Enum.Material.Concrete)
	-- paredes
	Kit.part(m, Vector3.new(W, H, D), cf * CFrame.new(0, H / 2 + 0.7, 0), ochre, Enum.Material.Plaster)
	Kit.part(m, Vector3.new(W + 0.1, 1.6, D + 0.1), cf * CFrame.new(0, 1.5, 0), Color3.fromRGB(110, 96, 74), Enum.Material.Plaster, nc())
	-- porta de madeira e janelas com folhas abertas
	local front = -D / 2 - 0.05
	Kit.part(m, Vector3.new(4.2, 8, 0.3), cf * CFrame.new(-2, 4.7, front), blue, Enum.Material.WoodPlanks, nc())
	Kit.ball(m, 0.4, (cf * CFrame.new(-0.4, 4.6, front - 0.2)).Position, P.Gold, Enum.Material.Metal, nc())
	for _, x in { -10, 7.5 } do
		Kit.part(m, Vector3.new(5, 4.6, 0.2), cf * CFrame.new(x, 6.6, front), Color3.fromRGB(40, 36, 32), Enum.Material.SmoothPlastic, nc())
		Kit.part(m, Vector3.new(4.6, 0.5, 1), cf * CFrame.new(x, 4.1, front - 0.4), Color3.fromRGB(200, 196, 186), Enum.Material.Concrete, nc())
		for _, sx in { -1, 1 } do
			Kit.part(m, Vector3.new(2.5, 4.6, 0.25), cf * CFrame.new(x + sx * 3.75, 6.6, front - 0.3) * CFrame.Angles(0, sx * math.rad(-15), 0), blue, Enum.Material.WoodPlanks, nc())
		end
		-- cortina de chita
		Kit.part(m, Vector3.new(4.6, 1.6, 0.1), cf * CFrame.new(x, 8.1, front + 0.05), Color3.fromRGB(196, 66, 60), Enum.Material.Fabric, nc())
	end
	-- número esmaltado
	local np = Kit.part(m, Vector3.new(1.8, 1.4, 0.12), cf * CFrame.new(2, 8.8, front - 0.06), Color3.fromRGB(47, 95, 168), Enum.Material.SmoothPlastic, nc())
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 60
	sg.Parent = np
	local tl = Instance.new("TextLabel")
	tl.BackgroundTransparency = 1
	tl.Size = UDim2.fromScale(0.8, 0.8)
	tl.Position = UDim2.fromScale(0.1, 0.1)
	tl.TextScaled = true
	tl.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
	tl.TextColor3 = Color3.fromRGB(243, 238, 226)
	tl.Text = "47"
	tl.Parent = sg
	-- telhado de duas águas com telha de barro e beiral
	local roofY = H + 0.7
	Kit.wedge(m, Vector3.new(W + 3, 5, D / 2 + 2), cf * CFrame.new(0, roofY + 2.5, -D / 4 - 1), tile, Enum.Material.ClayRoofTiles)
	Kit.wedge(m, Vector3.new(W + 3, 5, D / 2 + 2), cf * CFrame.new(0, roofY + 2.5, D / 4 + 1) * CFrame.Angles(0, math.rad(180), 0), tile, Enum.Material.ClayRoofTiles)
	Kit.cyl(m, W + 3.4, 0.9, cf * CFrame.new(0, roofY + 5, 0), tile:Lerp(P.Ink, 0.15), Enum.Material.ClayRoofTiles, nc())
	-- varanda: duas colunas, cadeira de plástico branca e um vaso de samambaia pendurado
	for _, x in { -14, 10 } do
		Kit.part(m, Vector3.new(0.9, 9, 0.9), cf * CFrame.new(x, 4.7, -D / 2 - 5), Color3.fromRGB(226, 220, 206), Enum.Material.Plaster, nc())
	end
	Kit.part(m, Vector3.new(W + 3, 0.5, 6), cf * CFrame.new(0, 9.4, -D / 2 - 3) * CFrame.Angles(math.rad(-8), 0, 0), tile, Enum.Material.ClayRoofTiles, nc())
	local chair = cf * CFrame.new(5, 0.7, -D / 2 - 2.6) * CFrame.Angles(0, math.rad(160), 0)
	local white = Color3.fromRGB(236, 236, 230)
	Kit.part(m, Vector3.new(2.6, 0.3, 2.4), chair * CFrame.new(0, 2.1, 0), white, Enum.Material.Plastic, nc())
	Kit.part(m, Vector3.new(2.6, 2.8, 0.3), chair * CFrame.new(0, 3.6, 1.2) * CFrame.Angles(math.rad(10), 0, 0), white, Enum.Material.Plastic, nc())
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			Kit.tube(m, (chair * CFrame.new(sx * 1.1, 2, sz * 1)).Position, (chair * CFrame.new(sx * 1.35, 0, sz * 1.25)).Position, 0.3, white, Enum.Material.Plastic, nc())
		end
	end
	local fern = cf * CFrame.new(-12, 7.4, -D / 2 - 5)
	Kit.tube(m, (fern * CFrame.new(0, 1.8, 0)).Position, (fern * CFrame.new(0, 0.6, 0)).Position, 0.08, Color3.fromRGB(80, 80, 80), Enum.Material.Metal, nc())
	Kit.cyl(m, 1, 1.4, fern * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(150, 70, 44), Enum.Material.Plaster, nc())
	for i = 0, 6 do
		local fa = i / 7 * math.pi * 2
		Kit.ellipsoid(m, Vector3.new(0.5, 0.15, 2.4), fern * CFrame.Angles(0, fa, 0) * CFrame.new(0, -0.2, 1) * CFrame.Angles(math.rad(35), 0, 0), Color3.fromRGB(80, 120, 56), Enum.Material.LeafyGrass, nc())
	end
	-- tanque de lavar roupa encostado na lateral, com balde e sabão em barra
	local tq = cf * CFrame.new(W / 2 + 3, 0.7, -2)
	Kit.part(m, Vector3.new(3.4, 3.4, 5), tq * CFrame.new(0, 1.7, 0), Color3.fromRGB(176, 172, 164), Enum.Material.Concrete)
	Kit.part(m, Vector3.new(3.6, 0.4, 5.4), tq * CFrame.new(0, 3.6, 0), Color3.fromRGB(190, 186, 178), Enum.Material.Concrete, nc())
	Kit.part(m, Vector3.new(2.6, 0.1, 2), tq * CFrame.new(0, 3.82, -1.2), Color3.fromRGB(150, 146, 138), Enum.Material.Concrete, nc())
	Kit.part(m, Vector3.new(0.9, 0.35, 0.5), tq * CFrame.new(0.6, 3.95, 1.4), Color3.fromRGB(110, 160, 200), Enum.Material.SmoothPlastic, nc())
	Kit.tube(m, (tq * CFrame.new(-1.4, 3.6, 0)).Position, (tq * CFrame.new(-1.4, 6, 0)).Position, 0.3, Color3.fromRGB(200, 200, 196), Enum.Material.Metal, nc())
	Kit.cyl(m, 2, 2, tq * CFrame.new(0, -0.7 + 1, -4) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(230, 100, 60), Enum.Material.Plastic, nc())
end

local function decorate(name: string, fn: (...any) -> any, ...: any)
	local ok, err = pcall(fn, ...)
	if not ok then
		warn(`[Quintal] enfeite "{name}" falhou: {err}`)
	end
end

function Yard.build(): Layout
	local old = Workspace:FindFirstChild("Quintal")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Folder")
	root.Name = "Quintal"
	-- o chão vem primeiro; enfeite com erro avisa e é pulado, nunca derruba a ilha
	island(root)
	decorate("luz", lighting)
	patio(root)
	decorate("muro", wall, root)
	decorate("casa", house, root)

	local nestFrames: { CFrame } = {}
	local decor = Kit.model(root, "Decoracao")
	local n = Config.Nest.Count
	for k = 0, n - 1 do
		local a = k * math.pi * 2 / n
		local pos = Vector3.new(math.cos(a), 0, math.sin(a)) * Config.Nest.Radius
		table.insert(nestFrames, CFrame.lookAt(pos, Vector3.zero))
		-- caminho de pedras até o portão
		decorate("stepping", stepping, decor, Vector3.new(math.cos(a), 0, math.sin(a)) * (Yard.PatioRadius + 2), Vector3.new(math.cos(a), 0, math.sin(a)) * (Config.Nest.Radius - 24))
		-- bandeirinhas do topo da Chocadeira até o mastro do portão
		local gate = Vector3.new(math.cos(a), 0, math.sin(a)) * (Config.Nest.Radius - 22)
		decorate("flags", flags, decor, Vector3.new(math.cos(a) * 9, 44, math.sin(a) * 9), gate + Vector3.new(0, 14, 0), 6)
		-- entre um ninho e o próximo, um pedaço do quintal
		local mid = a + math.pi / n
		local dir = Vector3.new(math.cos(mid), 0, math.sin(mid))
		local kind = k % 4
		if kind == 0 then
			decorate("mangoTree", mangoTree, decor, dir * 96)
		elseif kind == 1 then
			local side = Vector3.new(-dir.Z, 0, dir.X)
			decorate("clothesline", clothesline, decor, dir * 84 - side * 12, dir * 84 + side * 12)
		elseif kind == 2 then
			decorate("waterTower", waterTower, decor, dir * 100)
		else
			decorate("laje", laje, decor, dir * 92, -mid + math.pi / 2)
		end
		-- um segundo detalhe mais perto do pátio, alternado
		if k % 2 == 0 then
			decorate("veggieGarden", veggieGarden, decor, dir * 56, -mid)
		elseif k ~= 3 then -- no k = 3 fica o laguinho
			decorate("ipeTree", ipeTree, decor, dir * 64, k ~= 1, 40 + k)
		end
	end
	-- quadro de recordes entre o pátio e o primeiro caminho, virado para quem nasce no pátio
	local bdir = Vector3.new(math.cos(math.pi / n), 0, math.sin(math.pi / n))
	recordsBoard(decor, bdir * (Yard.PatioRadius + 10), -bdir)
	root.Parent = Workspace
	-- cama elástica do ringue: no pátio, perto da Chocadeira (o ringue fica lá em cima)
	return { root = root, nestFrames = nestFrames, ringPad = CFrame.new(0, 0, -Yard.PatioRadius + 6) }
end

return Yard

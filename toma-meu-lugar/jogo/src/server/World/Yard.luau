--!strict
-- O Quintal da Dona Chica: uma ilha de grama que flutua no céu. No meio, a Chocadeira;
-- em volta, oito ninhos; entre eles, o quintal de verdade (mangueira, varal, caixa-d'água,
-- laje com cadeira de praia, horta). Bandeirinhas ligam a Chocadeira a cada ninho.
-- Aqui fica só o cenário. Ninhos e Chocadeira têm módulos próprios.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Arte = require(ReplicatedStorage.Shared.Arte)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Kit = require(script.Parent.Kit)
local Peca = require(script.Parent.Peca)
local Terreno = require(script.Parent.Terreno)
local TrecoModels = require(script.Parent.TrecoModels)

local P = Kit.P

local Yard = {}

Yard.IslandRadius = 182
Yard.PatioRadius = 26
Yard.Pond = Vector3.zero
Yard.PondLado = Vector3.zAxis -- para que lado fica a prainha
Yard.AGUA = -1 -- altura da água da lagoa (client/Controllers/Lagoa usa a mesma)

-- distância até a beira da lagoa (negativa = dentro): dois círculos que se fundem, com a margem ondulada
function Yard.beira(p: Vector3, pond: Vector3, tang: Vector3): number
	local r = Vector3.new(p.X - pond.X, 0, p.Z - pond.Z)
	local a = r.Magnitude - 13.4
	local b = (r - tang * 12.5).Magnitude - 9.4
	local h = math.clamp(0.5 + 0.5 * (b - a) / 7, 0, 1)
	return b + (a - b) * h - 7 * h * (1 - h) + math.sin(p.X * 0.42 + p.Z * 0.31) * 0.7
end
-- altura do chão: barranco macio no lado fundo, prainha que desce devagar no lado raso
function Yard.fundo(p: Vector3, pond: Vector3, tang: Vector3): number
	local d = Yard.beira(p, pond, tang)
	local u = (Vector3.new(p.X - pond.X, 0, p.Z - pond.Z)):Dot(tang)
	local praia = math.clamp((u - 7) / 7, 0, 1)
	local dentro = math.max(0, 1.6 - d)
	return -math.min(dentro * (0.78 - 0.5 * praia), 7.4 - 4.8 * praia)
end
-- esculpe coluna por coluna; a mesma célula guarda areia E água, então a beira é rasa de verdade
function Yard.cavaLagoa(terrain: Terrain, pond: Vector3, tang: Vector3)
	local M = Enum.Material
	local x0, z0, y0, n, ny = math.floor((pond.X - 28) / 4) * 4, math.floor((pond.Z - 28) / 4) * 4, -12, 14, 3
	local reg = Region3.new(Vector3.new(x0, y0, z0), Vector3.new(x0 + n * 4, y0 + ny * 4, z0 + n * 4))
	local era = terrain:ReadVoxelChannels(reg, 4, { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" })
	for i = 1, n do
		for k = 1, n do
			local p = Vector3.new(x0 + i * 4 - 2, 0, z0 + k * 4 - 2)
			local d = Yard.beira(p, pond, tang)
			if d > 3.4 then
				continue
			end
			local h = Yard.fundo(p, pond, tang)
			for j = 1, ny do
				local base = y0 + (j - 1) * 4
				local topo = j == ny
				era.SolidOccupancy[i][j][k] = math.clamp((h - Terreno.MEIA - base) / 4, 0, 1)
				era.LiquidOccupancy[i][j][k] = if d < 2.4 then math.clamp((Yard.AGUA - base) / 4, 0, 1) else 0
				era.SolidMaterial[i][j][k] = if h - Terreno.MEIA - base <= 0.02 then M.Air elseif not topo and h < -5 then M.Mud elseif d > 1.8 then M.LeafyGrass else M.Sand
			end
		end
	end
	terrain:WriteVoxelChannels(reg, 4, { SolidMaterial = era.SolidMaterial, SolidOccupancy = era.SolidOccupancy, LiquidOccupancy = era.LiquidOccupancy })
end

-- embaixo de campinho e canteiro o capim não cresce: o mesmo chão, sem as folhas altas atravessando a peça
local function semCapim(centro: Vector3, raio: number)
	local terrain = Workspace.Terrain
	local x0, z0 = math.floor((centro.X - raio) / 4) * 4, math.floor((centro.Z - raio) / 4) * 4
	local n = math.ceil(raio * 2 / 4) + 1
	local reg = Region3.new(Vector3.new(x0, -8, z0), Vector3.new(x0 + n * 4, 8, z0 + n * 4))
	local era = terrain:ReadVoxelChannels(reg, 4, { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" })
	for i = 1, n do
		for k = 1, n do
			if Vector3.new(x0 + i * 4 - 2 - centro.X, 0, z0 + k * 4 - 2 - centro.Z).Magnitude < raio then
				for j = 1, 4 do
					if era.SolidMaterial[i][j][k] == Enum.Material.Grass then
						era.SolidMaterial[i][j][k] = Enum.Material.LeafyGrass
					end
				end
			end
		end
	end
	terrain:WriteVoxelChannels(reg, 4, { SolidMaterial = era.SolidMaterial, SolidOccupancy = era.SolidOccupancy, LiquidOccupancy = era.LiquidOccupancy })
end

export type Layout = {
	root: Folder,
	nestFrames: { CFrame },
	ringPad: CFrame,
	coisas: { BasePart }, -- o que reage a soco
	gol: CFrame?, -- a trave do campinho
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
	-- as cores do chão ficam todas em World/Terreno (COLORS)
	terrain.WaterColor = Color3.fromRGB(38, 128, 132) -- verde de lagoa funda; a areia aparece no raso
	terrain.WaterTransparency = 0.72
	terrain.WaterWaveSize = 0.11
	terrain.WaterWaveSpeed = 6
	terrain.WaterReflectance = 0.42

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
		-- três rodelas encostadas: canteiro de borda torta, nunca um retângulo. Terra batida sempre com orla de grama baixa
		local side = Vector3.new(-math.sin(a), 0, math.cos(a))
		for e = -1, 1 do
			local q0 = pos + side * e * sz * 0.42 + pos.Unit * rng:NextNumber(-3, 3)
			local q = Vector3.new(q0.X, -2, q0.Z) -- altura exata: um centésimo acima e o Roblox empilha um cubo inteiro de terra
			terrain:FillCylinder(CFrame.new(q), 4, sz * (0.5 - math.abs(e) * 0.12), Enum.Material.LeafyGrass)
		end
		if i % 5 == 0 then
			terrain:FillCylinder(CFrame.new(pos), 4, math.max(4.5, sz * 0.26), Enum.Material.Ground)
		end
	end

	-- capim alto é bonito, mas não em cima de ninho, caminho e luva: ali a grama é aparada
	for k = 0, n - 1 do
		local a = k * math.pi * 2 / n
		local d = Vector3.new(math.cos(a), 0, math.sin(a))
		terrain:FillCylinder(CFrame.new(d * Config.Nest.Radius + Vector3.new(0, -2, 0)), 4, 31, Enum.Material.LeafyGrass)
		terrain:FillBlock(CFrame.lookAt(d * 60 + Vector3.new(0, -2, 0), Vector3.new(0, -2, 0)), Vector3.new(14, 4, 72), Enum.Material.LeafyGrass)
	end
	terrain:FillCylinder(CFrame.new(0, -2, 0), 4, Yard.PatioRadius + 3, Enum.Material.LeafyGrass) -- capim não fura o mosaico
	for _, i in Ilhas.List do
		local c = Ilhas.padOut(i).Position
		terrain:FillCylinder(CFrame.new(c.X, -2, c.Z), 4, 20, Enum.Material.LeafyGrass)
	end

	-- lagoa em forma de feijão, entre dois ninhos: duas bacias que se encontram, rasa na prainha e funda no meio
	local pa = 3.5 * math.pi * 2 / n
	local pond = Vector3.new(math.cos(pa), 0, math.sin(pa)) * 62
	local tang = Vector3.new(-math.sin(pa), 0, math.cos(pa))
	Yard.Pond = pond
	Yard.PondLado = tang
	local rasa = pond + tang * 12.5
	Terreno.assenta(R + 3)
	Yard.cavaLagoa(terrain, pond, tang)
	-- pedras com limo na linha da água; a prainha (lado raso) fica livre para entrar andando
	local molhe = { 0.35, 1.25, 2.3, 3.0, 3.95, 5.2 } -- ângulos contados a partir da prainha
	for i, g in molhe do
		local d = tang * math.cos(g) + Vector3.new(math.cos(pa), 0, math.sin(pa)) * math.sin(g)
		local centro = if math.cos(g) > 0.3 then rasa else pond
		local rr = if math.cos(g) > 0.3 then 10.2 else 13.6
		if i == 1 then
			d = tang * math.cos(1.15) + Vector3.new(math.cos(pa), 0, math.sin(pa)) * math.sin(1.15)
		end
		local pe = centro + d * rr
		local chave = if i % 2 == 0 then "pedralago1" else "pedralago2"
		if Peca.tem(chave) then
			Peca.poe(f, chave, CFrame.new(pe + Vector3.new(0, -0.75, 0)) * CFrame.Angles(0, g * 2.7, 0), rng:NextNumber(0.85, 1.25), "PedraLago")
		elseif Peca.tem("mi_pedrinhas") then
			Peca.poe(f, "mi_pedrinhas", CFrame.new(pe + Vector3.new(0, -0.6, 0)) * CFrame.Angles(0, g * 2.7, 0), rng:NextNumber(2.4, 3.2), "PedraLago")
		end
	end
	-- taboa em duas moitas, no fundo da lagoa, com o pé na água
	for i = 1, 7 do
		local g = if i <= 4 then 2.55 + i * 0.16 else 4.1 + i * 0.15
		local d = tang * math.cos(g) + Vector3.new(math.cos(pa), 0, math.sin(pa)) * math.sin(g)
		local t = Peca.poe(f, "taboa", CFrame.new(pond + d * rng:NextNumber(10.6, 12) + Vector3.new(0, -1.6, 0)) * CFrame.Angles(0, i * 1.9, 0), rng:NextNumber(1, 1.4), "Taboa")
		t:SetAttribute("Bob", "folha")
	end
	-- vitória-régia: uma grande com flor e três pequenas, boiando
	for i, v in { { -3.6, 3.4, 0.72 }, { 1.6, -5.4, 0.5 }, { -7.4, -2.6, 0.42 }, { 4.2, 4.6, 0.36 } } do
		local pos = pond + tang * v[1] + Vector3.new(math.cos(pa), 0, math.sin(pa)) * v[2] + Vector3.new(0, Yard.AGUA - 0.12 * v[3], 0)
		local folha = Peca.poe(f, "vitoriaregia", CFrame.new(pos) * CFrame.Angles(0, i * 1.7, 0), v[3], "Regia")
		folha:SetAttribute("Bob", "agua")
		if i == 1 then
			local flor = Peca.poe(f, "florregia", CFrame.new(pos + Vector3.new(0.7, 0.12, 0.4)), 0.34, "FlorRegia")
			flor:SetAttribute("Bob", "agua")
		end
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
			if (pos - Vector3.new(math.cos(na), 0, math.sin(na)) * Config.Nest.Radius).Magnitude < 32 then
				inNest = true
				break
			end
		end
		if inNest or (pos - pond).Magnitude < 20 then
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
	-- laje lisa que segura os pés; o desenho da praça é uma pintura por cima
	flatDisc(f, Vector3.new(0, 0.15, 0), R * 2, 0.3, Color3.fromRGB(226, 196, 150), Enum.Material.SmoothPlastic, { Name = "Patio" })
	flatDisc(f, Vector3.new(0, 0.1, 0), R * 2 + 2.4, 0.2, Color3.fromRGB(168, 84, 56), Enum.Material.SmoothPlastic, nc())
	Peca.chao(f, Arte.ch_praca, CFrame.new(0, 0.33, 0), R * 2)
end

-- Caminho de pedras do pátio até o portão de cada ninho
local function stepping(parent: Instance, from: Vector3, to: Vector3)
	local d = to - from
	local n = math.floor(d.Magnitude / 4.2)
	for i = 1, n do
		local t = i / (n + 1)
		local side = Vector3.new(-d.Unit.Z, 0, d.Unit.X) * math.sin(i * 1.7) * 1.1
		local pos = from + d * t + side
		if (to - pos).Magnitude < 6 then
			continue -- na porta fica livre: ali entra o passeio de azulejo
		end
		-- pegada da galinha gigante: ela sempre anda da praça para o ninho, trocando o pé
		local yaw = math.atan2(-d.X, -d.Z) + (if i % 2 == 0 then 0.25 else -0.25)
		Peca.poe(parent, "pegada", CFrame.new(pos + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, yaw, 0), rng:NextNumber(1.55, 1.8), "Pegada")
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
	mp.CanCollide = false -- só o tronco segura; por baixo da copa se passa
	mp.CanQuery = true
	mp.CastShadow = true
	mp.Name = key
	mp:SetAttribute("Bob", "copa")
	mp:SetAttribute("Arvore", true)
	local grosso = if key == "mangueira" then 0.75 else 0.42
	Kit.cyl(parent, 4 * k, grosso * 2 * k, CFrame.new(base + Vector3.new(0, 2 * k, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Ink, Enum.Material.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "Tronco" })
	mp.Parent = parent
	return true
end

local function mangoTree(parent: Instance, base: Vector3)
	if meshTree(parent, "mangueira", base, 4.2, base.X * 0.1) then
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
	if meshTree(parent, if purple then "iperoxo" else "ipeamarelo", base, 3.9, seed) then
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
	local W, H = 15, 8.5
	Peca.poe(m, "quadrorec", cf, 2, "Moldura") -- moldura com os dois galos, o troféu e o telhadinho
	local board = Kit.part(m, Vector3.new(W, H, 0.3), cf * CFrame.new(0, 7.6, 0), Color3.fromRGB(40, 66, 54), Enum.Material.SmoothPlastic, { Name = "Lousa" })
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Parede_mundo"
	prompt.ActionText = "Ver os retratos"
	prompt.ObjectText = "Os xodós da Dona Chica"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom -- quem desenha é o Chamado
	prompt.Parent = board
	return board
end

local function clothesline(parent: Instance, a: Vector3, b: Vector3)
	local m = Kit.model(parent, "Varal")
	local along = (b - a).Unit
	local cf = CFrame.lookAlong((a + b) / 2, Vector3.new(-along.Z, 0, along.X))
	Peca.poe(m, "varalzao", cf, 2, "Varal"):SetAttribute("Bob", "pano")
	for _, sx in { -1, 1 } do
		Peca.corpo(m, Vector3.new(1.2, 9, 1.2), cf * CFrame.new(sx * 12, 4.5, 0))
	end
end

local function waterTower(parent: Instance, base: Vector3)
	local m = Kit.model(parent, "CaixaDagua")
	local cf = CFrame.lookAt(base, Vector3.new(0, base.Y, 0))
	Peca.poe(m, "torrecaixa", cf, 2.6, "Torre")
	Peca.corpo(m, Vector3.new(8, 16, 8), cf * CFrame.new(0, 8, 0))
end

local function laje(parent: Instance, onde: Vector3?): BasePart
	local base = onde or Vector3.zero
	local m = Kit.model(parent, "Laje")
	local cf = CFrame.lookAt(base, Vector3.new(0, base.Y, 0))
	Peca.corpo(m, Vector3.new(20, 9.5, 14), cf * CFrame.new(0, 4.75, 0))
	return Peca.casa(m, "lajefesta", cf, 2.9)
end

local function veggieGarden(parent: Instance, base: Vector3)
	local m = Kit.model(parent, "Horta")
	local cf = CFrame.lookAt(base, Vector3.new(0, base.Y, 0))
	Peca.poe(m, "hortaboa", cf, 2, "Canteiros")
	Peca.poe(m, "espantalhao", cf * CFrame.new(9, 0, 2) * CFrame.Angles(0, 0.35, 0), 2, "EspantalhoAmigo")
	Peca.poste(m, cf * CFrame.new(9, 0, 2), 0.7, 9)
end

-- Bandeirinhas de festa junina: fio com barriga e triângulos coloridos alternados
local function flags(parent: Instance, a: Vector3, b: Vector3, sag: number, no: Vector3)
	local m = Kit.model(parent, "Bandeirinhas")
	-- o barbante sai do colarinho da galinha e se apoia na beirada da geladeira antes de descer
	Kit.tube(m, no, a, 0.08, P.Paper, Enum.Material.SmoothPlastic, nc({ CastShadow = false }))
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
	-- quatro murais que se revezam: a galinha e os pintinhos, o cobogó, o mosaico de caco e a primavera
	local murais = { "muroovo", "murocaco", "muroflor", "murocobogo", "murocaco", "muroovo", "muroflor" }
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
		-- metade dos murais olha para dentro, metade para quem chega de fora
		local virado = if i % 3 == 1 then CFrame.Angles(0, math.pi, 0) else CFrame.identity
		Peca.poe(f, murais[i % #murais + 1], cf * virado, len / 4.9, "Mural")
		Peca.corpo(f, Vector3.new(len, 5.6, 1.2), cf * CFrame.new(0, 2.3, 0))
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
local function house(parent: Instance): BasePart
	local m = Kit.model(parent, "CasaDaDonaChica")
	local a = 5.5 * math.pi * 2 / Config.Nest.Count
	local pos = Vector3.new(math.cos(a), 0, math.sin(a)) * 150
	local cf = CFrame.lookAt(pos, Vector3.new(0, 0, 0)) -- frente (-Z) para o centro
	local casa = Peca.casa(m, "casachica", cf, 3.1)
	-- piso da varanda, a casa e os degraus
	Peca.corpo(m, Vector3.new(32, 1.9, 21.6), cf * CFrame.new(0, 0.95, -1.2))
	Peca.corpo(m, Vector3.new(27.4, 13, 13), cf * CFrame.new(0, 8, 2.2))
	Peca.corpo(m, Vector3.new(6.8, 1, 3), cf * CFrame.new(-1.9, 0.5, -13))
	for _, x in { -13.6, -5.9, 5.9, 13.6 } do
		Peca.corpo(m, Vector3.new(1.2, 10, 1.2), cf * CFrame.new(x, 6, -10.9))
	end
	return casa
end

local function decorate(name: string, fn: (...any) -> any, ...: any)
	local ok, err = pcall(fn, ...)
	if not ok then
		warn(`[Quintal] enfeite "{name}" falhou: {err}`)
	end
end

-- O que fica em cada vão do quintal: nenhum se repete (medidas do corpo em unidades da escultura)
type Vao = { key: string, k: number, d: number, limpa: number?, corpos: { { number } } } -- corpo: largura, altura, fundo, x, y, z
local GRANDES: { [number]: Vao } = {
	[4] = { key = "galinheiro", k = 2.7, d = 97, corpos = { { 3.9, 5, 2, 0, 2.5, 0 } } },
	[5] = { key = "fornobarro", k = 2.5, d = 93, corpos = { { 4.1, 1.4, 3.3, 0, 0.7, 0 }, { 2.9, 1.7, 2.6, 0, 2.1, 0.2 } } },
	[6] = { key = "pocosapo", k = 2.8, d = 104, corpos = { { 3, 1.5, 3, 0, 0.75, 0 }, { 0.3, 2.4, 0.3, -1.3, 2.4, 0 }, { 0.3, 2.4, 0.3, 1.3, 2.4, 0 } } },
	[7] = { key = "campinho", k = 3.4, d = 95, limpa = 13, corpos = { { 0.35, 2.9, 0.35, -2.3, 1.45, 0 }, { 0.35, 2.9, 0.35, 2.3, 1.45, 0 }, { 4.6, 1.2, 0.3, 0, 0.6, 1.35 } } },
}
local PEQUENOS: { [number]: Vao } = {
	[2] = { key = "banheiraflor", k = 2.1, d = 57, corpos = { { 4, 1.8, 2, 0, 0.9, 0 } } },
	[4] = { key = "pneugalinha", k = 2.1, d = 57, limpa = 7, corpos = { { 2.2, 0.8, 2.2, -1.7, 0.4, 0 }, { 2.2, 0.8, 2.2, 1.7, 0.4, 0 }, { 2.4, 1.4, 2.4, 0, 0.7, 1.55 } } },
	[6] = { key = "rocamelancia", k = 2.1, d = 57, limpa = 8, corpos = { { 2.4, 1.5, 1.6, 0.9, 0.75, 0.1 } } },
}

local function vao(parent: Instance, v: Vao, dir: Vector3, coisas: { BasePart }): CFrame
	local base = dir * v.d
	local cf = CFrame.lookAt(base, Vector3.new(0, base.Y, 0)) -- a frente olha para a praça
	if v.limpa then
		semCapim(base, v.limpa)
	end
	local mp = Peca.poe(parent, v.key, cf, v.k)
	mp.CanQuery = true
	mp:SetAttribute("Soco", true)
	table.insert(coisas, mp)
	for _, c in v.corpos do
		Peca.corpo(parent, Vector3.new(c[1], c[2], c[3]) * v.k, cf * CFrame.new(Vector3.new(c[4], c[5], c[6]) * v.k))
	end
	return cf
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

	local nestFrames: { CFrame } = {}
	local coisas: { BasePart } = {}
	local gol: CFrame? = nil
	local function morada(faz: (Instance, Vector3?) -> BasePart, onde: Instance, base: Vector3?) -- casa também responde ao soco
		local casa = faz(onde, base)
		casa:SetAttribute("Soco", true)
		table.insert(coisas, casa)
	end
	decorate("casa", morada, house, root)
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
		local c, s = math.cos(a), math.sin(a)
		local beira = math.min(12.75 / math.max(math.abs(c), 0.01), 9.56 / math.max(math.abs(s), 0.01)) - 2 - 1.7 * math.abs(math.sin(2 * a))
		decorate("flags", flags, decor, Vector3.new(c * beira, 43.4, s * beira), gate + Vector3.new(0, 14, 0), 6, Vector3.new(c * 4.5, 44.3, s * 4.5))
		-- entre um ninho e o próximo, um pedaço do quintal
		local mid = a + math.pi / n
		local dir = Vector3.new(math.cos(mid), 0, math.sin(mid))
		local grande, pequeno = GRANDES[k], PEQUENOS[k]
		if grande then
			decorate(grande.key, function()
				local cf = vao(decor, grande, dir, coisas)
				if grande.key == "campinho" then
					gol = cf
					local bola = Peca.poe(decor, "bolameia", cf * CFrame.new(0, 0.05, -2.1 * grande.k), 1.35)
					bola.CanCollide = true
					bola.CanQuery = true
					bola:SetAttribute("Soco", true)
					table.insert(coisas, bola)
				end
				return nil
			end)
		elseif k == 0 then
			decorate("mangoTree", mangoTree, decor, dir * 96)
		elseif k == 1 then
			local side = Vector3.new(-dir.Z, 0, dir.X)
			decorate("clothesline", clothesline, decor, dir * 84 - side * 12, dir * 84 + side * 12)
		elseif k == 2 then
			decorate("waterTower", waterTower, decor, dir * 100)
		else
			decorate("laje", morada, laje, decor, dir * 92)
		end
		-- um segundo detalhe mais perto do pátio, alternado
		if pequeno then
			decorate(pequeno.key, vao, decor, pequeno, dir, coisas)
		elseif k == 0 then
			decorate("veggieGarden", veggieGarden, decor, dir * 56)
		elseif k == 5 then
			decorate("jabuticabeira", meshTree, decor, "jabuticabeira", dir * 62, 3.6, 0.8)
		elseif k ~= 3 then -- no k = 3 fica o laguinho
			decorate("ipeTree", ipeTree, decor, dir * 64, k ~= 1, 40 + k)
		end
	end
	-- quadro de recordes entre o pátio e o primeiro caminho, virado para quem nasce no pátio
	local bdir = Vector3.new(math.cos(math.pi / n), 0, math.sin(math.pi / n))
	recordsBoard(decor, bdir * (Yard.PatioRadius + 10), -bdir)
	root.Parent = Workspace
	-- cama elástica do ringue: no pátio, perto da Chocadeira (o ringue fica lá em cima)
	return { root = root, nestFrames = nestFrames, ringPad = CFrame.new(0, 0, -Yard.PatioRadius + 6), coisas = coisas, gol = gol }
end

return Yard

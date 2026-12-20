--!strict
-- O Quintal da Dona Chica: uma ilha de grama que flutua no céu. No meio, a Chocadeira;
-- em volta, oito ninhos; entre eles, o quintal de verdade (mangueira, varal, caixa-d'água,
-- laje com cadeira de praia, horta). Bandeirinhas ligam a Chocadeira a cada ninho.
-- Aqui fica só o cenário. Ninhos e Chocadeira têm módulos próprios.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)

local P = Kit.P

local Yard = {}

Yard.IslandRadius = 182
Yard.PatioRadius = 26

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
	local f = Kit.model(parent, "Ilha")
	local R = Yard.IslandRadius
	-- tampo de grama (onde se anda)
	flatDisc(f, Vector3.new(0, -3, 0), R * 2, 6, P.Grass, Enum.Material.Grass, { Name = "Ground" })
	-- borda irregular: discos menores deslocados, com a grama descendo um pouco no barranco
	for i = 1, 22 do
		local a = (i / 22) * math.pi * 2 + rng:NextNumber(-0.08, 0.08)
		local r = R - rng:NextNumber(4, 14)
		local d = rng:NextNumber(26, 46)
		flatDisc(f, Vector3.new(math.cos(a) * r, -3.6, math.sin(a) * r), d, 6, P.Grass, Enum.Material.Grass)
	end
	-- barranco: camadas de terra que afinam para baixo (cone em degraus) e pedras salientes
	local layers = {
		{ r = R + 1, y = -9, h = 8, c = P.Dirt },
		{ r = R - 10, y = -18, h = 12, c = P.DirtDark },
		{ r = R - 34, y = -32, h = 18, c = P.Dirt },
		{ r = R - 64, y = -50, h = 20, c = P.Rock },
		{ r = R - 100, y = -70, h = 22, c = P.DirtDark },
		{ r = R - 130, y = -88, h = 18, c = P.Rock },
		{ r = R - 152, y = -102, h = 14, c = P.Dirt },
	}
	for _, l in layers do
		flatDisc(f, Vector3.new(0, l.y, 0), l.r * 2, l.h, l.c, Enum.Material.Ground, nc())
	end
	for i = 1, 30 do
		local a = rng:NextNumber(0, math.pi * 2)
		local depth = rng:NextNumber(10, 80)
		local r = (R - 6) * (1 - depth / 120)
		local s = rng:NextNumber(10, 24)
		local rock = Kit.part(f, Vector3.new(s, s * 0.8, s * 1.1), CFrame.new(math.cos(a) * r, -depth, math.sin(a) * r) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), rng:NextNumber(0, 6)), if i % 3 == 0 then P.Rock else P.DirtDark, Enum.Material.Slate, nc())
		local _ = rock
	end
	-- raízes penduradas na borda (fios grossos marrons, alguns com folhinha na ponta)
	for i = 1, 40 do
		local a = rng:NextNumber(0, math.pi * 2)
		local top = Vector3.new(math.cos(a) * (R - 2), -6, math.sin(a) * (R - 2))
		local len = rng:NextNumber(8, 26)
		local bottom = top + Vector3.new(rng:NextNumber(-3, 3), -len, rng:NextNumber(-3, 3))
		Kit.tube(f, top, bottom, rng:NextNumber(0.4, 0.9), P.WoodDark, Enum.Material.Wood, nc())
		if i % 3 == 0 then
			Kit.ball(f, 1.6, bottom, P.Leaf, Enum.Material.Grass, nc())
		end
	end
	-- tufos de grama alta e florzinhas espalhados (cor e altura variadas quebram o tapete liso)
	local flowerColors = { P.Egg, P.Pink, P.White, P.Lilac, P.Tomato }
	for i = 1, 170 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(Yard.PatioRadius + 6, R - 4)
		local pos = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		-- não poluir dentro dos ninhos
		local inNest = false
		for k = 0, Config.Nest.Count - 1 do
			local na = k * math.pi * 2 / Config.Nest.Count
			local np = Vector3.new(math.cos(na), 0, math.sin(na)) * Config.Nest.Radius
			if (pos - np).Magnitude < 25 then
				inNest = true
				break
			end
		end
		if inNest then
			continue
		end
		if i % 4 == 0 then
			local c = flowerColors[(i // 4) % #flowerColors + 1]
			Kit.tube(f, pos, pos + Vector3.new(0, 1.4, 0), 0.15, P.LeafDeep, Enum.Material.Grass, nc())
			for p = 0, 4 do
				local pa = p * math.pi * 2 / 5
				Kit.ellipsoid(f, Vector3.new(0.55, 0.16, 0.38), CFrame.new(pos + Vector3.new(math.cos(pa) * 0.32, 1.45, math.sin(pa) * 0.32)) * CFrame.Angles(0, -pa, 0), c, Enum.Material.SmoothPlastic, nc({ CastShadow = false }))
			end
			Kit.ball(f, 0.32, pos + Vector3.new(0, 1.5, 0), P.Egg, Enum.Material.SmoothPlastic, nc({ CastShadow = false }))
		else
			for b = 1, 3 do
				local h = rng:NextNumber(0.9, 2.2)
				local lean = Vector3.new(rng:NextNumber(-0.5, 0.5), h, rng:NextNumber(-0.5, 0.5))
				Kit.tube(f, pos + Vector3.new(b * 0.25 - 0.5, 0, 0), pos + lean, rng:NextNumber(0.16, 0.26), if b == 2 then P.LeafDeep else P.Leaf, Enum.Material.Grass, nc({ CastShadow = false }))
			end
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
		Kit.cyl(parent, 0.3, s, CFrame.new(pos + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6), math.rad(90)), P.Concrete:Lerp(P.Rock, rng:NextNumber(0, 0.4)), Enum.Material.Slate, nc())
	end
end

------------------------------------------------------------------------------------------
-- Peças do quintal
------------------------------------------------------------------------------------------
local function mangoTree(parent: Instance, base: Vector3)
	local m = Kit.model(parent, "Mangueira")
	-- tronco que se divide em três galhos
	local top = base + Vector3.new(0, 11, 0)
	Kit.tube(m, base, top, 3.2, P.WoodDark, Enum.Material.Wood)
	Kit.tube(m, base + Vector3.new(0, 0.6, 0), base + Vector3.new(2.2, -0.2, 1.4), 1.4, P.WoodDark, Enum.Material.Wood, nc())
	Kit.tube(m, base + Vector3.new(0, 0.6, 0), base + Vector3.new(-2, -0.2, -1.6), 1.3, P.WoodDark, Enum.Material.Wood, nc())
	local branches = { Vector3.new(6, 7, 2), Vector3.new(-5, 8, 3), Vector3.new(1, 9, -6) }
	for _, b in branches do
		Kit.tube(m, top, top + b, 1.6, P.WoodDark, Enum.Material.Wood, nc())
	end
	-- copa: bolas de folha em três tons, uma em cima da outra (copa cheia, não pirulito)
	local tones = { P.LeafDeep, P.Leaf, P.Grass }
	for i = 1, 16 do
		local off = Vector3.new(rng:NextNumber(-9, 9), rng:NextNumber(4, 13), rng:NextNumber(-9, 9))
		Kit.ball(m, rng:NextNumber(8, 12), top + off, tones[(i % 3) + 1], Enum.Material.Grass, nc())
	end
	-- mangas penduradas
	for i = 1, 9 do
		local a = i / 9 * math.pi * 2
		local p = top + Vector3.new(math.cos(a) * 9.5, rng:NextNumber(2, 6), math.sin(a) * 9.5)
		Kit.ellipsoid(m, Vector3.new(1.2, 1.6, 1.2), CFrame.new(p) * CFrame.Angles(0, 0, 0.3), if i % 3 == 0 then P.Tomato else P.Mango, Enum.Material.SmoothPlastic, nc())
	end
	-- balanço de pneu num galho
	local hang = top + Vector3.new(6, 7, 2)
	local tire = hang + Vector3.new(0, -12, 0)
	Kit.tube(m, hang, tire + Vector3.new(0, 1.5, 0), 0.2, P.Paper, Enum.Material.Fabric, nc())
	Kit.cyl(m, 1, 3.4, CFrame.new(tire) * CFrame.Angles(0, math.rad(90), 0), P.Ink, Enum.Material.Rubber, nc())
end

local function clothesline(parent: Instance, a: Vector3, b: Vector3)
	local m = Kit.model(parent, "Varal")
	for _, p in { a, b } do
		Kit.column(m, 9, 0.6, p, P.WoodLight, Enum.Material.Wood)
		Kit.part(m, Vector3.new(3, 0.4, 0.4), CFrame.lookAt(p + Vector3.new(0, 8.6, 0), b + Vector3.new(0, 8.6, 0)) * CFrame.Angles(0, math.rad(90), 0), P.WoodLight, Enum.Material.Wood, nc())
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
	Kit.cyl(m, 6, 8.6, CFrame.new(tankBase + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.SkyDeep, Enum.Material.SmoothPlastic)
	Kit.cyl(m, 0.6, 9.2, CFrame.new(tankBase + Vector3.new(0, 6.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Sky, Enum.Material.SmoothPlastic)
	Kit.cyl(m, 1.2, 4, CFrame.new(tankBase + Vector3.new(0, 7, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Sky, Enum.Material.SmoothPlastic, nc())
	-- frisos horizontais da caixa
	for _, y in { 1.2, 4.6 } do
		Kit.cyl(m, 0.3, 8.9, CFrame.new(tankBase + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Sky, Enum.Material.SmoothPlastic, nc())
	end
	-- cano descendo
	Kit.tube(m, tankBase + Vector3.new(3.6, 1, 0), base + Vector3.new(3.6, 0.5, 0), 0.6, P.Steel, Enum.Material.Metal, nc())
	-- gato dormindo em cima (bola laranja com orelhas e rabo)
	local cat = tankBase + Vector3.new(1.4, 8, 1)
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

local function veggieGarden(parent: Instance, base: Vector3, facing: number)
	local m = Kit.model(parent, "Horta")
	local cf = CFrame.new(base) * CFrame.Angles(0, facing, 0)
	for row = -1, 1 do
		local bed = cf * CFrame.new(row * 4.2, 0, 0)
		-- canteiro com borda de tábua
		Kit.part(m, Vector3.new(3, 0.8, 12), bed * CFrame.new(0, 0.4, 0), P.DirtDark, Enum.Material.Ground)
		for _, sx in { -1.6, 1.6 } do
			Kit.part(m, Vector3.new(0.3, 1, 12.4), bed * CFrame.new(sx, 0.5, 0), P.WoodLight, Enum.Material.Wood, nc())
		end
		for i = -2, 2 do
			local p = (bed * CFrame.new(0, 0.8, i * 2.3)).Position
			if row == 0 then
				-- couve: folhas largas em roseta
				for k = 1, 5 do
					local a = k / 5 * math.pi * 2
					Kit.ellipsoid(m, Vector3.new(1.4, 0.3, 0.9), CFrame.new(p + Vector3.new(math.cos(a) * 0.5, 0.5, math.sin(a) * 0.5)) * CFrame.Angles(0, -a, 0.4), P.LeafDeep, Enum.Material.SmoothPlastic, nc())
				end
			else
				-- tomate: hastes com bolinhas vermelhas e estaca
				Kit.tube(m, p, p + Vector3.new(0, 3, 0), 0.15, P.WoodLight, Enum.Material.Wood, nc())
				Kit.ball(m, 1.6, p + Vector3.new(0, 1.4, 0), P.Leaf, Enum.Material.Grass, nc())
				for k = 1, 3 do
					Kit.ball(m, 0.55, p + Vector3.new(math.cos(k * 2) * 0.7, 1 + k * 0.4, math.sin(k * 2) * 0.7), P.Tomato, Enum.Material.SmoothPlastic, nc())
				end
			end
		end
	end
	-- regador
	local w = (cf * CFrame.new(7, 0, 3)).Position
	Kit.cyl(m, 1.8, 1.6, CFrame.new(w + Vector3.new(0, 0.9, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Turquoise, Enum.Material.Metal, nc())
	Kit.tube(m, w + Vector3.new(0.5, 0.8, 0), w + Vector3.new(1.8, 1.8, 0), 0.3, P.Turquoise, Enum.Material.Metal, nc())
	-- espantalho de camisa xadrez e chapéu de palha
	local s = (cf * CFrame.new(-7.5, 0, -4)).Position
	Kit.tube(m, s, s + Vector3.new(0, 7.5, 0), 0.4, P.WoodDark, Enum.Material.Wood, nc())
	Kit.tube(m, s + Vector3.new(-2.6, 5.2, 0), s + Vector3.new(2.6, 5.2, 0), 0.35, P.WoodDark, Enum.Material.Wood, nc())
	Kit.part(m, Vector3.new(2.2, 2.6, 1), CFrame.new(s + Vector3.new(0, 4.6, 0)), P.Tomato, Enum.Material.Fabric, nc())
	Kit.part(m, Vector3.new(5.2, 0.9, 0.9), CFrame.new(s + Vector3.new(0, 5.2, 0)), P.Tomato, Enum.Material.Fabric, nc())
	Kit.ball(m, 1.8, s + Vector3.new(0, 6.8, 0), P.Paper, Enum.Material.Fabric, nc())
	Kit.cyl(m, 0.2, 3.4, CFrame.new(s + Vector3.new(0, 7.6, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Straw, Enum.Material.Fabric, nc())
	Kit.cyl(m, 0.9, 1.8, CFrame.new(s + Vector3.new(0, 8.1, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Straw, Enum.Material.Fabric, nc())
	for _, x in { -0.35, 0.35 } do
		Kit.ball(m, 0.3, s + Vector3.new(x, 6.95, -0.85), P.Ink, Enum.Material.SmoothPlastic, nc())
	end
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
local function clouds(parent: Instance)
	local f = Kit.model(parent, "Nuvens")
	for i = 1, 26 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(200, 520)
		local y = rng:NextNumber(-140, 60)
		local center = Vector3.new(math.cos(a) * r, y, math.sin(a) * r)
		local puffs = rng:NextInteger(4, 7)
		for k = 1, puffs do
			local s = rng:NextNumber(20, 42)
			Kit.ball(f, s, center + Vector3.new(rng:NextNumber(-26, 26), rng:NextNumber(-4, 8), rng:NextNumber(-16, 16)), P.White, Enum.Material.SmoothPlastic, nc({ CastShadow = false }))
		end
	end
end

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
	Workspace.FallenPartsDestroyHeight = -220
end

function Yard.build(): Layout
	local old = Workspace:FindFirstChild("Quintal")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Folder")
	root.Name = "Quintal"
	lighting()
	island(root)
	patio(root)
	clouds(root)

	local nestFrames: { CFrame } = {}
	local decor = Kit.model(root, "Decoracao")
	local n = Config.Nest.Count
	for k = 0, n - 1 do
		local a = k * math.pi * 2 / n
		local pos = Vector3.new(math.cos(a), 0, math.sin(a)) * Config.Nest.Radius
		table.insert(nestFrames, CFrame.lookAt(pos, Vector3.zero))
		-- caminho de pedras até o portão
		stepping(decor, Vector3.new(math.cos(a), 0, math.sin(a)) * (Yard.PatioRadius + 2), Vector3.new(math.cos(a), 0, math.sin(a)) * (Config.Nest.Radius - 24))
		-- bandeirinhas do topo da Chocadeira até o mastro do portão
		local gate = Vector3.new(math.cos(a), 0, math.sin(a)) * (Config.Nest.Radius - 22)
		flags(decor, Vector3.new(math.cos(a) * 9, 44, math.sin(a) * 9), gate + Vector3.new(0, 14, 0), 6)
		-- entre um ninho e o próximo, um pedaço do quintal
		local mid = a + math.pi / n
		local dir = Vector3.new(math.cos(mid), 0, math.sin(mid))
		local kind = k % 4
		if kind == 0 then
			mangoTree(decor, dir * 96)
		elseif kind == 1 then
			local side = Vector3.new(-dir.Z, 0, dir.X)
			clothesline(decor, dir * 84 - side * 12, dir * 84 + side * 12)
		elseif kind == 2 then
			waterTower(decor, dir * 100)
		else
			laje(decor, dir * 92, -mid + math.pi / 2)
		end
		-- um segundo detalhe mais perto do pátio, alternado
		if k % 2 == 0 then
			veggieGarden(decor, dir * 56, -mid)
		end
	end
	root.Parent = Workspace
	-- cama elástica do ringue: no pátio, perto da Chocadeira (o ringue fica lá em cima)
	return { root = root, nestFrames = nestFrames, ringPad = CFrame.new(0, 0, -Yard.PatioRadius + 6) }
end

return Yard

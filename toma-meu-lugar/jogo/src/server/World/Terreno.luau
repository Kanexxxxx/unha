--!strict
--!native
--!optimize 2
-- Esculpe o continente inteiro (2 km de ponta a ponta) a partir de shared/Continente.
-- Vai em blocos de 256 studs e respira entre um e outro, para o servidor não engasgar ao abrir.
-- Só a casca existe: por dentro é oco, ninguém vê e o celular agradece.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Continente = require(ReplicatedStorage.Shared.Continente)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Relevo = require(ReplicatedStorage.Shared.Relevo)

local M = Enum.Material
local noise, abs, max, min, floor, sqrt, clamp = math.noise, math.abs, math.max, math.min, math.floor, math.sqrt, math.clamp

local Terreno = {}
Terreno.INNER = 168 -- daqui para dentro quem faz o chão é o quintal

-- TINTA DO CHÃO. Cada textura nossa já vem na cor certa, e o Roblox MULTIPLICA a textura por esta tinta.
-- Pintar de novo com a mesma cor dobrava tudo: barro virava sangue, gelo virava mancha azul, pedra virava preto
-- (era o "sertão vermelho" e as "manchas" dos vídeos). Por isso aqui é quase tudo branco: só um acerto leve.
-- A grama em pé (Grass) não tem textura nossa: essa sim leva a cor cheia.
local WHITE = Color3.new(1, 1, 1)
local COLORS: { [Enum.Material]: Color3 } = {
	[M.Grass] = Color3.fromRGB(104, 138, 62),
	[M.LeafyGrass] = WHITE,
	[M.Ground] = Color3.fromRGB(228, 230, 255),
	[M.Mud] = WHITE,
	[M.Rock] = WHITE,
	[M.Sand] = Color3.fromRGB(250, 246, 240),
	[M.Cobblestone] = WHITE,
	[M.Pavement] = Color3.fromRGB(248, 248, 250),
	[M.Limestone] = WHITE,
	[M.Snow] = WHITE,
	[M.Ice] = WHITE,
	[M.Glacier] = WHITE,
	[M.Sandstone] = WHITE,
	[M.Salt] = WHITE,
	[M.Basalt] = WHITE,
	[M.CrackedLava] = WHITE,
	[M.Asphalt] = Color3.fromRGB(255, 250, 240),
	[M.Slate] = WHITE,
}

type Heart = { id: string, x: number, z: number, R: number, ca: number, sa: number }
local hearts: { Heart } = {}
for _, i in Ilhas.List do
	local c = Ilhas.center(i)
	local a = math.rad(i.angle)
	table.insert(hearts, { id = i.id, x = c.X, z = c.Z, R = i.radius, ca = math.cos(a), sa = math.sin(a) })
end

-- mancha larga (uns 40 studs) com beirada quebrada. Mancha menor que duas células vira triângulo solto no celular.
local function mancha(x: number, z: number): number
	return noise(x / 44, z / 44, 7.5) + 0.32 * noise(x / 17, z / 17, 5.5)
end

-- o chão que se pisa. Entre dois chãos diferentes entra sempre um do meio, para a troca não saltar
local function skin(id: string, x: number, z: number, h: number, s: number, rd: number, w: number): Enum.Material
	local n = noise(x / 13, z / 13, 5.5)
	if rd < 6.5 + n * 2 then
		return if id == "feira" then M.Cobblestone elseif id == "freezer" then M.Slate else M.Pavement
	end
	if id == "feira" then
		return if s > 1 then M.Rock elseif w > 0.2 then M.Grass elseif w > 0.1 then M.LeafyGrass else M.Limestone
	elseif id == "mata" then
		return if s > 1.2 then M.Rock elseif w > 0.27 then M.Grass elseif w > 0.13 then M.LeafyGrass else M.Ground
	elseif id == "igarape" then
		if h < -0.2 then
			return M.Mud
		elseif h < 2.2 + n * 2 then
			return M.Sand
		end
		return if s > 1.1 then M.Rock elseif h < 4 + n * 2 or w < -0.22 then M.LeafyGrass else M.Grass
	elseif id == "serra" then
		if s > 0.85 then
			return M.Slate
		elseif h > 118 + w * 30 then
			return M.Salt
		end
		return if w > 0.22 then M.Rock elseif w > 0.12 then M.LeafyGrass else M.Grass
	elseif id == "freezer" then
		return if s > 0.95 or w > 0.36 then M.Glacier else M.Snow
	elseif id == "panelao" then
		if s < 0.8 and abs(noise(x / 34, z / 34, 17.7)) < 0.042 then
			return M.CrackedLava -- veia de caldo aparecendo na pedra
		end
		return M.Basalt
	elseif id == "sertao" then
		if s > 0.7 then
			return if floor((h + n * 2) / 5) % 2 == 0 then M.Sandstone else M.Salt
		end
		return if w > 0.17 then M.Salt else M.Sandstone
	end
	-- milharal: terra arada, com faixas de capim entre as roças
	return if s > 1 then M.Rock elseif w > 0.24 then M.Grass elseif w > 0.14 then M.LeafyGrass else M.Asphalt
end

-- FRONTEIRA. Os dois chãos se entrelaçam numa faixa de uns 60 studs, e os que brigam (neve com grama, neve com
-- barro) ganham um chão do meio. T vai de 0 (miolo de a) a 1 (miolo de b) e é o mesmo dos dois lados da linha:
-- antes cada lado fazia a sua conta e a emenda saía reta.
local MEIO: { [string]: { m: Enum.Material, r: number } } = {
	["feira|mata"] = { m = M.LeafyGrass, r = 0.03 },
	["serra|freezer"] = { m = M.Rock, r = 0.05 },
	["freezer|panelao"] = { m = M.Slate, r = 0.05 },
	["milharal|feira"] = { m = M.LeafyGrass, r = 0.03 },
	["sertao|milharal"] = { m = M.Ground, r = 0.025 },
}
local function fronteira(x: number, z: number, w: number): (string, Enum.Material?)
	local i, j, t = Continente.sector(x, z)
	local L = Continente.List
	local a, b = i, j
	if j ~= i % 8 + 1 then
		a, b, t = j, i, 1 - t
	end
	local q = t + w * 0.19 - 0.5
	local seam = MEIO[L[a].id .. "|" .. L[b].id]
	local id = L[if q > 0 then b else a].id
	if seam then
		local e = abs(q) + noise(x / 9, z / 9, 31) * 0.02
		if e < seam.r then
			return id, seam.m
		elseif e < seam.r + 0.05 and id == "serra" and L[b].id == "freezer" then
			return id, M.LeafyGrass -- capim alto não nasce encostado na neve
		end
	end
	return id, nil
end

-- o que aparece no corte do barranco
local function deep(id: string, h: number, d: number, n: number): Enum.Material
	if id == "freezer" then
		return M.Glacier
	elseif id == "panelao" then
		return if n > 0.3 then M.CrackedLava else M.Basalt
	elseif id == "sertao" then
		return if floor((h - d + n * 2) / 5) % 2 == 0 then M.Sandstone else M.Salt
	elseif id == "serra" then
		return M.Slate
	end
	return M.Rock
end

-- lugares com chão próprio dentro do coração de cada região
local function heartSkin(k: Heart, x: number, z: number, h: number, base: Enum.Material): Enum.Material
	local dx, dz = x - k.x, z - k.z
	local lz = dx * k.ca + dz * k.sa
	local lx = dx * k.sa - dz * k.ca
	if k.id == "feira" then
		if abs(lx) < 13 and lz > -k.R and lz < 84 then
			return M.Cobblestone
		end
	elseif k.id == "freezer" then
		if dx * dx + dz * dz < 42 * 42 then
			return M.Ice
		end
	elseif k.id == "panelao" then
		local r = sqrt(dx * dx + dz * dz)
		if r > Relevo.MOAT[1] - 2 and r < Relevo.MOAT[2] + 2 then
			return M.CrackedLava
		end
	end
	return base
end

local CELL = 4
-- MEIA CÉLULA. O Roblox desenha (e colide) o chão 2 studs acima do que a ocupação do cubo diria: um cubo cheio com ar
-- em cima termina 2 studs além da borda dele. Medido com raio em cinco regiões: 1,98 de mediana, e a água não tem esse
-- desvio. Quem esculpe em altura h precisa pedir h - 2; sem isso o mundo inteiro fica enterrado até o joelho.
local MEIA = 2
Terreno.MEIA = MEIA
local N = 64 -- células por bloco

local function chunk(terrain: Terrain, x0: number, z0: number)
	-- altura na grade, com uma célula de folga em volta para medir a inclinação
	local W = N + 2
	local hs = table.create(W * W, 0)
	local used = false
	local lo, hi = math.huge, -math.huge
	for a = 0, W - 1 do
		local x = x0 + (a - 1) * CELL + 2
		for c = 0, W - 1 do
			local z = z0 + (c - 1) * CELL + 2
			local r = sqrt(x * x + z * z)
			local h = -math.huge
			if r > Terreno.INNER and r < 1130 and r < Continente.edge(x, z) + 8 then
				h = Continente.height(x, z)
				used = true
				lo = min(lo, h)
				hi = max(hi, h)
			end
			hs[a * W + c + 1] = h
		end
	end
	if not used then
		return
	end
	local rim = max(abs(x0), abs(x0 + N * CELL)) ^ 2 + max(abs(z0), abs(z0 + N * CELL)) ^ 2 > 860 ^ 2
	local y0 = floor((lo - (if rim then 76 else 24)) / CELL) * CELL
	local y1 = math.ceil((max(hi, 0) + 8) / CELL) * CELL
	local ny: number = (y1 - y0) / CELL
	local AIR = M.Air
	local mats: { { { Enum.Material } } } = table.create(N) :: { any }
	local occ: { { { number } } } = table.create(N) :: { any }
	local liq: { { { number } } } = table.create(N) :: { any } -- água em canal próprio: areia e água cabem na mesma célula
	for a = 1, N do
		local ma: { { Enum.Material } }, oa: { { number } } = table.create(ny) :: { any }, table.create(ny) :: { any }
		local la: { { number } } = table.create(ny) :: { any }
		for b = 1, ny do
			ma[b] = table.create(N, AIR) :: { any }
			oa[b] = table.create(N, 0)
			la[b] = table.create(N, 0)
		end
		local x = x0 + (a - 1) * CELL + 2
		for c = 1, N do
			local at = a * W + c + 1
			local h = hs[at]
			if h == -math.huge then
				continue
			end
			local z = z0 + (c - 1) * CELL + 2
			local e, o_, u, v = hs[at - W], hs[at + W], hs[at - 1], hs[at + 1]
			local low = h
			local steep = 0
			for _, q in { e, o_, u, v } do
				if q > -math.huge then
					low = min(low, q)
					steep = max(steep, abs(q - h))
				end
			end
			local s = steep / CELL
			local n = noise(x / 11, z / 11, 2.2)
			local w = mancha(x, z)
			local id, seam = fronteira(x, z, w)
			local heart: Heart? = nil
			for _, k in hearts do
				if (x - k.x) ^ 2 + (z - k.z) ^ 2 < (k.R + 6 + n * 8) ^ 2 then
					heart = k
					id = k.id
					seam = nil
					break
				end
			end
			local rd = Continente.road(x, z)
			local top = skin(id, x, z, h, s, rd, w)
			if seam and rd > 7.5 and s < 0.85 and (id ~= "igarape" or h > 2) then
				top = seam
			end
			if heart then
				top = heartSkin(heart, x, z, h, top)
			end
			local edge = Continente.edge(x, z)
			local r = sqrt(x * x + z * z)
			local bottom = low - 12
			if r > edge - 70 then
				bottom = min(bottom, h - 20 - 40 * clamp((edge - r) / 50, 0, 1) - (n + 0.5) * 14)
			end
			-- saída do quintal: a grama vai rareando, e quem mora no frio ou no seco começa por pedra ou terra
			local rr = r + w * 34 + n * 5
			if r < 192 or (rr < 206 and rd > 7.5) then
				top = M.Grass
			elseif rr < 232 and rd > 7.5 and s < 0.85 then
				if id == "freezer" then
					top = if rr < 218 then M.LeafyGrass else M.Rock
				elseif id == "sertao" or id == "panelao" then
					top = if rr < 218 then M.LeafyGrass else M.Ground
				end
			end
			local lvl = Continente.water(x, z, h)
			-- a água entra uma célula por baixo do barranco: a linha da margem segue o chão, não a grade
			if not lvl and low < h then
				for _, viz in { { x - CELL, z, e }, { x + CELL, z, o_ }, { x, z - CELL, u }, { x, z + CELL, v } } :: { { number } } do
					local nl = if viz[3] > -math.huge then Continente.water(viz[1], viz[2], viz[3]) else nil
					if nl and h > nl then
						lvl = nl
						break
					end
				end
			end
			local b0 = max(1, floor((bottom - y0) / CELL) + 1)
			local b1 = min(ny, math.ceil((max(h, lvl or h) - y0) / CELL) + 1)
			for b = b0, b1 do
				local under = y0 + (b - 1) * CELL
				local o = min(clamp((h - MEIA - under) / CELL, 0, 1), clamp((under + CELL - bottom) / CELL, 0, 1))
				if o > 0.02 then
					local d = h - under - 2
					ma[b][c] = if d > 5 then deep(id, h, d, n) else top
					oa[b][c] = o
				end
				if lvl and under < lvl and o < 1 and under >= bottom then -- nunca embaixo da casca do chão
					la[b][c] = clamp((lvl - under) / CELL, 0, 1)
				end
			end
		end
		mats[a] = ma
		occ[a] = oa
		liq[a] = la
	end
	terrain:WriteVoxelChannels(Region3.new(Vector3.new(x0, y0, z0), Vector3.new(x0 + N * CELL, y1, z0 + N * CELL)), CELL, { SolidMaterial = mats, SolidOccupancy = occ, LiquidOccupancy = liq })
end

-- TERREIRO: aplaina o chão em volta de uma casa. Plano até `r`, e daí até `r + faixa` volta à ladeira sem degrau.
-- É o próprio terreno que muda (corta de um lado, aterra do outro): nada de disco pendurado no barranco.
function Terreno.terreiro(x: number, z: number, y: number, r: number, faixa: number, piso: Enum.Material?)
	local terrain = Workspace.Terrain
	local R = r + faixa + CELL
	local x0, z0 = floor((x - R) / CELL) * CELL, floor((z - R) / CELL) * CELL
	local n = math.ceil(2 * R / CELL) + 1
	local hs = table.create(n * n, 0)
	local lo: number, hi: number = y, y
	for a = 0, n - 1 do
		for c = 0, n - 1 do
			local h = Continente.height(x0 + a * CELL + 2, z0 + c * CELL + 2)
			hs[a * n + c + 1] = h
			lo, hi = min(lo, h), max(hi, h)
		end
	end
	local y0 = floor(((lo :: number) - 16) / CELL) * CELL
	local y1 = math.ceil(((hi :: number) + 8) / CELL) * CELL
	local ny: number = (y1 - y0) / CELL
	local reg = Region3.new(Vector3.new(x0, y0, z0), Vector3.new(x0 + n * CELL, y1, z0 + n * CELL)) :: Region3
	local lido = terrain:ReadVoxelChannels(reg, CELL, { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" })
	local mats, occ, liq = lido.SolidMaterial, lido.SolidOccupancy, lido.LiquidOccupancy
	for a = 1, n do
		local px = x0 + (a - 1) * CELL + 2
		for c = 1, n do
			local pz = z0 + (c - 1) * CELL + 2
			local d = sqrt((px - x) ^ 2 + (pz - z) ^ 2)
			if d >= r + faixa then
				continue
			end
			local h0: number = hs[(a - 1) * n + c] or y
			local t = clamp((d - r) / faixa, 0, 1)
			local h = y + (h0 - y) * t * t * (3 - 2 * t)
			-- o chão de cima da coluna continua o mesmo; no miolo entra o piso batido, de borda irregular
			local topo: Enum.Material = M.Ground
			for b = ny, 1, -1 do
				if occ[a][b][c] > 0.02 and mats[a][b][c] ~= M.Air then
					topo = mats[a][b][c]
					break
				end
			end
			if piso and d < r * 0.82 + (noise(px / 7, pz / 7, 41) :: number) * 5 then
				topo = piso
			end
			for b = 1, ny do
				local under = y0 + (b - 1) * CELL
				local o = clamp((h - MEIA - under) / CELL, 0, 1)
				if o > 0.02 then
					local fundo = h - under > 7
					if not fundo or mats[a][b][c] == M.Air then
						mats[a][b][c] = topo
					end
					-- embaixo da casca antiga o que já existia continua valendo
					occ[a][b][c] = if h0 - under > 16 and h >= h0 - 1 then occ[a][b][c] else o
				else
					mats[a][b][c] = M.Air
					occ[a][b][c] = 0
				end
			end
		end
	end
	terrain:WriteVoxelChannels(reg, CELL, { SolidMaterial = mats, SolidOccupancy = occ, LiquidOccupancy = liq })
end

-- quem enche o chão com FillCylinder e FillBall pensa na borda do cubo: aqui o topo de cada coluna desce a meia célula
-- que o Roblox soma, e y = 0 passa a ser y = 0. Só dentro do raio R.
function Terreno.assenta(R: number)
	local terrain = Workspace.Terrain
	local n = math.ceil((R + CELL) / CELL)
	local y0, ny = -12, 9
	local reg = Region3.new(Vector3.new(-n * CELL, y0, -n * CELL), Vector3.new(n * CELL, y0 + ny * CELL, n * CELL))
	local lido = terrain:ReadVoxelChannels(reg, CELL, { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" })
	local mats, occ = lido.SolidMaterial, lido.SolidOccupancy
	for a = 1, 2 * n do
		local x = (a - n) * CELL - 2
		for c = 1, 2 * n do
			local z = (c - n) * CELL - 2
			if x * x + z * z > R * R then
				continue
			end
			for b = ny, 2, -1 do
				if occ[a][b][c] > 0.02 then
					local under = y0 + (b - 1) * CELL
					local topo = under + occ[a][b][c] * CELL
					-- na emenda com o resto do mundo (já certo) o chão plano pode estar entre -2 e 0
					local alvo = if topo <= 0 then -MEIA else topo - MEIA
					local m = mats[a][b][c]
					for q = b, b - 1, -1 do
						local o = clamp((alvo - (y0 + (q - 1) * CELL)) / CELL, 0, 1)
						occ[a][q][c] = o
						mats[a][q][c] = if o > 0.02 then m else M.Air
					end
					break
				end
			end
		end
	end
	terrain:WriteVoxelChannels(reg, CELL, { SolidMaterial = mats, SolidOccupancy = occ, LiquidOccupancy = lido.LiquidOccupancy })
end

-- area opcional {x0, z0, x1, z1}: esculpe só um pedaço (testes)
function Terreno.build(area: { number }?)
	local terrain = Workspace.Terrain
	if not area then
		terrain:Clear()
	end
	for mat, color in COLORS do
		terrain:SetMaterialColor(mat, color)
	end
	local size = N * CELL
	local n = 0
	for x = -1280, 1279, size do
		for z = -1280, 1279, size do
			if area and (x + size < area[1] or x > area[3] or z + size < area[2] or z > area[4]) then
				continue
			end
			chunk(terrain, x, z)
			n += 1
			if n % 3 == 0 then
				task.wait()
			end
		end
	end
end

return Terreno

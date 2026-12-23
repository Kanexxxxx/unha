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

local COLORS: { [Enum.Material]: Color3 } = {
	[M.Cobblestone] = Color3.fromRGB(168, 146, 122),
	[M.Pavement] = Color3.fromRGB(186, 142, 100),
	[M.Limestone] = Color3.fromRGB(206, 178, 116),
	[M.Snow] = Color3.fromRGB(240, 248, 255),
	[M.Ice] = Color3.fromRGB(140, 205, 240),
	[M.Glacier] = Color3.fromRGB(110, 178, 224),
	[M.Sandstone] = Color3.fromRGB(196, 84, 44),
	[M.Salt] = Color3.fromRGB(240, 220, 178),
	[M.Basalt] = Color3.fromRGB(124, 80, 70),
	[M.CrackedLava] = Color3.fromRGB(226, 84, 30),
	[M.Asphalt] = Color3.fromRGB(128, 92, 60),
	[M.Slate] = Color3.fromRGB(116, 110, 124),
}

type Heart = { id: string, x: number, z: number, R: number, ca: number, sa: number }
local hearts: { Heart } = {}
for _, i in Ilhas.List do
	local c = Ilhas.center(i)
	local a = math.rad(i.angle)
	table.insert(hearts, { id = i.id, x = c.X, z = c.Z, R = i.radius, ca = math.cos(a), sa = math.sin(a) })
end

-- o chão que se pisa
local function skin(id: string, x: number, z: number, h: number, s: number, rd: number): Enum.Material
	local n = noise(x / 13, z / 13, 5.5)
	local w = noise(x / 46, z / 46, 7.5)
	if rd < 6.5 + n * 2.4 then
		return if id == "feira" then M.Cobblestone else M.Pavement
	end
	if id == "feira" then
		return if s > 1 then M.Rock elseif w > 0.12 then M.Grass elseif n > 0.3 then M.LeafyGrass else M.Limestone
	elseif id == "mata" then
		return if s > 1.2 then M.Rock elseif w > 0.3 then M.Grass elseif n > 0.28 then M.LeafyGrass else M.Ground
	elseif id == "igarape" then
		if h < -0.2 then
			return M.Mud
		elseif h < 2.2 + n * 2 then
			return M.Sand
		end
		return if s > 1.1 then M.Rock elseif n > -0.18 then M.Grass else M.LeafyGrass
	elseif id == "serra" then
		return if s > 0.85 then M.Slate elseif h > 118 + w * 30 then M.Salt elseif n > 0.22 then M.Rock else M.Grass
	elseif id == "freezer" then
		return if s > 0.95 then M.Glacier elseif n > 0.42 then M.Glacier else M.Snow
	elseif id == "panelao" then
		if s < 0.8 and abs(noise(x / 34, z / 34, 17.7)) < 0.03 then
			return M.CrackedLava -- veia de caldo aparecendo na pedra
		end
		return M.Basalt
	elseif id == "sertao" then
		if s > 0.7 then
			return if floor((h + n * 2) / 5) % 2 == 0 then M.Sandstone else M.Salt
		end
		return if n > 0.34 then M.Salt else M.Sandstone
	end
	-- milharal: terra arada, com faixas de capim entre as roças
	return if s > 1 then M.Rock elseif w > 0.2 then M.Grass elseif n > 0.36 then M.LeafyGrass else M.Asphalt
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
	local ny = (y1 - y0) / CELL
	local AIR, WATER = M.Air, M.Water
	local mats: { { { Enum.Material } } } = table.create(N) :: { any }
	local occ: { { { number } } } = table.create(N) :: { any }
	for a = 1, N do
		local ma: { { Enum.Material } }, oa: { { number } } = table.create(ny) :: { any }, table.create(ny) :: { any }
		for b = 1, ny do
			ma[b] = table.create(N, AIR) :: { any }
			oa[b] = table.create(N, 0)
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
			local i, j, w = Continente.sector(x, z)
			local n = noise(x / 11, z / 11, 2.2)
			-- fronteira esfarelada: os dois chãos se misturam por uns 20 studs
			local id = Continente.List[if w > 0.44 + n * 0.09 then j else i].id
			local heart: Heart? = nil
			for _, k in hearts do
				if (x - k.x) ^ 2 + (z - k.z) ^ 2 < (k.R + 6 + n * 8) ^ 2 then
					heart = k
					id = k.id
					break
				end
			end
			local top = skin(id, x, z, h, s, Continente.road(x, z))
			if heart then
				top = heartSkin(heart, x, z, h, top)
			end
			local edge = Continente.edge(x, z)
			local r = sqrt(x * x + z * z)
			local bottom = low - 12
			if r > edge - 70 then
				bottom = min(bottom, h - 20 - 40 * clamp((edge - r) / 50, 0, 1) - (n + 0.5) * 14)
			end
			if r < 196 then
				top = M.Grass
			end
			local lvl = Continente.water(x, z, h)
			local b0 = max(1, floor((bottom - y0) / CELL) + 1)
			local b1 = min(ny, math.ceil((max(h, lvl or h) - y0) / CELL) + 1)
			for b = b0, b1 do
				local under = y0 + (b - 1) * CELL
				local o = min(clamp((h - under) / CELL, 0, 1), clamp((under + CELL - bottom) / CELL, 0, 1))
				if o > 0.02 then
					local d = h - under - 2
					ma[b][c] = if d > 5 then deep(id, h, d, n) else top
					oa[b][c] = o
				elseif lvl and under < lvl then
					ma[b][c] = WATER
					oa[b][c] = clamp((lvl - under) / CELL, 0, 1)
				end
			end
		end
		mats[a] = ma
		occ[a] = oa
	end
	terrain:WriteVoxels(Region3.new(Vector3.new(x0, y0, z0), Vector3.new(x0 + N * CELL, y1, z0 + N * CELL)), CELL, mats, occ)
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

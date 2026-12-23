--!strict
-- As cinco ilhas em volta do quintal: terreno esculpido (relevo próprio), objetos gigantes e as
-- luvas de mola que arremessam para lá e de volta. As medidas vêm de shared/Ilhas e shared/Relevo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Relevo = require(ReplicatedStorage.Shared.Relevo)
local Kit = require(script.Parent.Kit)
local TrecoModels = require(script.Parent.TrecoModels)
local MeshIds = require(script.Parent.TrecoMeshIds)

local C = Config.Colors
local M = Enum.Material
local rng = Random.new(77)

export type Info = { ilha: Ilhas.Ilha, frame: CFrame, spots: { Vector3 }, model: Model, used: { { number } } }

local Arquipelago = {}
Arquipelago.list = {} :: { [string]: Info }
Arquipelago.props = {} :: { { at: Vector3, r: number, model: BasePart, ready: number } } -- coisas que reagem a soco

local COLORS: { [Enum.Material]: Color3 } = {
	[M.Cobblestone] = Color3.fromRGB(168, 146, 122),
	[M.Pavement] = Color3.fromRGB(206, 176, 132),
	[M.Limestone] = Color3.fromRGB(214, 186, 120),
	[M.Snow] = Color3.fromRGB(240, 248, 255),
	[M.Ice] = Color3.fromRGB(140, 205, 240),
	[M.Glacier] = Color3.fromRGB(110, 178, 224),
	[M.Sandstone] = Color3.fromRGB(196, 84, 44),
	[M.Salt] = Color3.fromRGB(240, 220, 178),
	[M.Basalt] = Color3.fromRGB(124, 80, 70),
	[M.CrackedLava] = Color3.fromRGB(226, 84, 30),
	[M.Asphalt] = Color3.fromRGB(158, 96, 68),
}

-- que chão vai aqui (d = quanto abaixo da superfície)
local function material(id: string, x: number, z: number, d: number, r: number): Enum.Material
	local n = math.noise(x / 13, z / 13, 5.5)
	if id == "feira" then
		if d > 7 then
			return if n > 0 then M.Ground else M.Rock
		end
		if math.abs(x) < 13 and z > -104 and z < 84 then
			return M.Cobblestone
		end
		return if n > 0.12 then M.Pavement elseif n < -0.25 then M.Grass else M.Limestone
	elseif id == "igarape" then
		if d > 8 then
			return if n > 0.1 then M.Rock else M.Mud
		end
		return if Relevo.height(id, x, z) < 0.4 then M.Mud else (if n > -0.12 then M.Grass else M.LeafyGrass)
	elseif id == "freezer" then
		if d > 9 then
			return M.Glacier
		end
		return if r < 42 then M.Ice elseif n > 0.38 then M.Glacier else M.Snow
	elseif id == "sertao" then
		-- faixas claras e escuras no barranco: parece camada de gravura
		if d > 3 then
			return if math.floor((d + n * 2) / 5) % 2 == 0 then M.Sandstone else M.Salt
		end
		return if n > 0.3 then M.Salt else M.Sandstone
	else
		if r > Relevo.MOAT[1] - 2 and r < Relevo.MOAT[2] + 2 then
			return M.CrackedLava
		end
		return if d > 6 then (if n > 0.18 then M.CrackedLava else M.Basalt) elseif n > 0.25 then M.Asphalt else M.Basalt
	end
end

local function sculptTerrain(i: Ilhas.Ilha)
	local terrain = Workspace.Terrain
	local frame = Ilhas.frame(i)
	local center = frame.Position
	local R = i.radius
	local seed = i.angle
	local half = math.ceil((R + 16) / 4) * 4
	local cx, cz = math.round(center.X / 4) * 4, math.round(center.Z / 4) * 4
	local y0, y1 = math.floor((i.y - 104) / 4) * 4, math.ceil((i.y + 48) / 4) * 4
	local nx, ny = half * 2 / 4, (y1 - y0) / 4
	local right, back = frame.RightVector, -frame.LookVector
	local AIR, WATER = M.Air, M.Water
	local mats: { { { Enum.Material } } } = {}
	local occ: { { { number } } } = {}
	for a = 1, nx do
		local ma: { { Enum.Material } }, oa: { { number } } = {}, {}
		for b = 1, ny do
			ma[b] = table.create(nx, AIR) :: { any }
			oa[b] = table.create(nx, 0)
		end
		local wx = cx - half + a * 4 - 2 - center.X
		for c = 1, nx do
			local wz = cz - half + c * 4 - 2 - center.Z
			local x = wx * right.X + wz * right.Z
			local z = wx * back.X + wz * back.Z
			local r = math.sqrt(x * x + z * z)
			local ang = math.atan2(z, x)
			local edge = R + math.noise(math.cos(ang) * 2.2, math.sin(ang) * 2.2, seed) * 16
			if r < edge then
				local h = Relevo.height(i.id, x, z)
				h -= math.max(0, r - (edge - 9)) ^ 1.5 * 0.35
				local k = 1 - (r / edge) ^ 1.7
				local bottom = -10 - 74 * k + math.noise(x / 15, z / 15, seed + 9) * 22 * (0.35 + k)
				local top = h + i.y
				local bot = math.min(bottom + i.y, top - 6)
				for b = 1, ny do
					local yc = y0 + b * 4 - 2
					local o = math.clamp((top - (yc - 2)) / 4, 0, 1) * math.clamp((yc + 2 - bot) / 4, 0, 1)
					if o > 0.02 then
						ma[b][c] = material(i.id, x, z, top - yc, r)
						oa[b][c] = o
					elseif i.id == "igarape" and r < 100 and yc > top and yc - 2 < i.y + Relevo.WATER then
						ma[b][c] = WATER
						oa[b][c] = math.clamp((i.y + Relevo.WATER - (yc - 2)) / 4, 0, 1)
					end
				end
			end
		end
		mats[a] = ma
		occ[a] = oa
	end
	local region = Region3.new(Vector3.new(cx - half, y0, cz - half), Vector3.new(cx + half, y1, cz + half))
	terrain:WriteVoxels(region, 4, mats, occ)
end

------------------------------------------------------------------ objetos
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include

local function ground(info: Info, x: number, z: number): Vector3
	local p = (info.frame * CFrame.new(x, 60, z)).Position
	ray.FilterDescendantsInstances = { Workspace.Terrain }
	ray.IgnoreWater = true
	local hit = Workspace:Raycast(p, Vector3.new(0, -140, 0), ray)
	return if hit then hit.Position else (info.frame * CFrame.new(x, Relevo.height(info.ilha.id, x, z), z)).Position
end

type Put = { yaw: number?, dy: number?, solid: boolean?, soco: boolean?, bob: string?, flat: boolean?, y: number? }
local function put(info: Info, key: string, x: number, z: number, k: number, o: Put?): BasePart?
	local opt: Put = o or {}
	local mp, cf = TrecoModels.meshClone("ilha_" .. key)
	if not mp or not cf then
		return nil
	end
	local g = ground(info, x, z)
	local y = if opt.y then info.ilha.y + (opt.y :: number) else g.Y + (opt.dy or -0.15 * k)
	local base = CFrame.new(g.X, y, g.Z) * info.frame.Rotation * CFrame.Angles(0, math.rad(opt.yaw or 0), 0)
	mp.Size *= k
	mp.CFrame = base * CFrame.new(cf.Position * k) * cf.Rotation
	mp.CanCollide = opt.solid ~= false
	mp.CanQuery = true
	mp.CastShadow = true
	mp.Name = key
	mp.Parent = info.model
	table.insert(info.used, { x, z, math.max(mp.Size.X, mp.Size.Z) * 0.45 })
	if opt.bob then
		mp:SetAttribute("Bob", opt.bob) -- o cliente balança (Mundo)
	end
	if opt.soco then
		mp:SetAttribute("Soco", true)
		table.insert(Arquipelago.props, { at = g + Vector3.new(0, 3, 0), r = math.max(mp.Size.X, mp.Size.Z) / 2, model = mp, ready = 0 })
	end
	return mp
end

local function lamp(info: Info, x: number, z: number, y: number, color: Color3, range: number)
	local g = ground(info, x, z)
	local p = Kit.part(info.model, Vector3.new(1, 1, 1), CFrame.new(g + Vector3.new(0, y, 0)), color, M.Neon, { Transparency = 1, CanCollide = false })
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range
	l.Brightness = 2
	l.Parent = p
end

-- fio de bandeirinha: triângulos de papel de seda, cores chapadas
local BAND = { Color3.fromRGB(232, 70, 60), Color3.fromRGB(250, 200, 50), Color3.fromRGB(50, 150, 210), Color3.fromRGB(80, 180, 90), Color3.fromRGB(240, 120, 170) }
local function bunting(info: Info, a: Vector3, b: Vector3, sag: number)
	local n = math.max(6, math.floor((b - a).Magnitude / 3.4))
	local prev = a
	for i = 1, n do
		local t = i / n
		local p = a:Lerp(b, t) - Vector3.new(0, sag * 4 * t * (1 - t), 0)
		Kit.tube(info.model, prev, p, 0.1, Color3.fromRGB(240, 236, 220), M.SmoothPlastic, { CanCollide = false, CastShadow = false })
		local mid = (prev + p) / 2
		local dir = (p - prev) * Vector3.new(1, 0, 1)
		if dir.Magnitude > 0.1 then
			local cf = CFrame.lookAt(mid, mid + dir) * CFrame.new(0, -1.1, 0)
			local flag = Kit.part(info.model, Vector3.new(0.06, 2, 1.7), cf, BAND[i % #BAND + 1], M.SmoothPlastic, { CanCollide = false, CastShadow = false })
			flag:SetAttribute("Bandeira", true)
		end
		prev = p
	end
end

local function spots(info: Info, list: { { number } })
	for _, s in list do
		table.insert(info.spots, ground(info, s[1], s[2]))
		table.insert(info.used, { s[1], s[2], 5 })
	end
end

---------------------------------------------------------------- miudezas
-- Grupinhos: uma peça que conta uma história e duas ou três miudezas em volta. Nada nasce em cima de
-- caminho, ovo, luva ou de outra peça, nem em barranco (lá a peça ficaria torta ou no ar).
type Bit = { key: string, k: number, soco: boolean?, soft: boolean?, bob: string? }

local function free(info: Info, x: number, z: number, r: number, keep: (number, number) -> boolean, steep: number?): boolean
	local R = info.ilha.radius
	if x * x + z * z > (R - 15 - r) ^ 2 or not keep(x, z) then
		return false
	end
	local p = Relevo.PAD[info.ilha.id]
	if (x - p[1]) ^ 2 + (z - p[2]) ^ 2 < (17 + r) ^ 2 or x * x + (z + R - 30) ^ 2 < (15 + r) ^ 2 or (math.abs(x) < 11 + r and z < -30) then
		return false
	end
	for _, u in info.used do
		if (x - u[1]) ^ 2 + (z - u[2]) ^ 2 < (u[3] + r) ^ 2 then
			return false
		end
	end
	local id = info.ilha.id
	local h = Relevo.height(id, x, z)
	local d = math.max(2, r)
	local s = math.max(math.abs(Relevo.height(id, x + d, z) - h), math.abs(Relevo.height(id, x - d, z) - h), math.abs(Relevo.height(id, x, z + d) - h), math.abs(Relevo.height(id, x, z - d) - h))
	return s < (steep or 0.5) * d
end

local function groups(info: Info, n: number, heroes: { Bit }, small: { Bit }, keep: (number, number) -> boolean)
	local function drop(b: Bit, x: number, z: number, yaw: number)
		put(info, b.key, x, z, b.k * rng:NextNumber(0.88, 1.14), { yaw = yaw, soco = b.soco, solid = not b.soft, bob = b.bob })
	end
	local made, tries = 0, 0
	while made < n and tries < n * 40 do
		tries += 1
		local a = rng:NextNumber(0, math.pi * 2)
		local r = math.sqrt(rng:NextNumber(0.03, 1)) * (info.ilha.radius - 18)
		local x, z = math.cos(a) * r, math.sin(a) * r
		if free(info, x, z, 4.5, keep) then
			made += 1
			-- a peça olha para o meio da ilha, com um desvio (frente dela é -Z)
			drop(heroes[(made - 1) % #heroes + 1], x, z, math.deg(math.atan2(x, z)) + rng:NextNumber(-35, 35))
			for _ = 1, rng:NextInteger(2, 4) do
				local b = small[rng:NextInteger(1, #small)]
				local q, w = rng:NextNumber(0, math.pi * 2), rng:NextNumber(5, 9)
				local sx, sz = x + math.cos(q) * w, z + math.sin(q) * w
				if free(info, sx, sz, 1.4, keep) then
					drop(b, sx, sz, rng:NextNumber(0, 360))
				end
			end
		end
	end
end

-- miudeza sozinha, espalhada onde `keep` deixar
local function sprinkle(info: Info, n: number, bits: { Bit }, keep: (number, number) -> boolean, steep: number?)
	local made, tries = 0, 0
	while made < n and tries < n * 40 do
		tries += 1
		local a = rng:NextNumber(0, math.pi * 2)
		local r = math.sqrt(rng:NextNumber(0, 1)) * (info.ilha.radius - 16)
		local x, z = math.cos(a) * r, math.sin(a) * r
		if free(info, x, z, 1.4, keep, steep) then
			made += 1
			local b = bits[made % #bits + 1]
			put(info, b.key, x, z, b.k * rng:NextNumber(0.8, 1.25), { yaw = rng:NextNumber(0, 360), soco = b.soco, solid = not b.soft, bob = b.bob })
		end
	end
end

local BUILD: { [string]: (Info) -> () } = {}

function BUILD.feira(info)
	-- rua de barracas dos dois lados, subindo até a melancia gigante
	for i, z in { -62, -36, -10, 16, 42 } do
		put(info, "barraca", -23, z, 2.6, { yaw = -90 })
		put(info, "barraca", 23, z + 11, 2.6, { yaw = 90 })
		put(info, "caixote", if i % 2 == 0 then -14.5 else 15, z + 9, 1.35, { yaw = i * 37, soco = true })
		local a = ground(info, -19, z + 4) + Vector3.new(0, 15, 0)
		local b = ground(info, 19, z + 8) + Vector3.new(0, 15, 0)
		bunting(info, a, b, 1.6)
		put(info, "postelampada", -19, z + 4, 2.75, { yaw = -90 })
		put(info, "postelampada", 19, z + 8, 2.75, { yaw = 90 })
		if i % 2 == 1 then
			lamp(info, -16, z + 4, 12, Color3.fromRGB(255, 214, 130), 24)
		end
	end
	put(info, "melancionaca", 0, 74, 6.2, { yaw = 0, dy = -2 })
	put(info, "abacaxizao", 72, 44, 5.4, { yaw = 60, dy = -1 })
	put(info, "abacaxizao", -78, -30, 3, { yaw = -70, dy = -0.5 })
	put(info, "balanca", -15, -78, 1.9, { yaw = 40, soco = true })
	put(info, "balanca", 60, -34, 1.9, { yaw = 200, soco = true })
	for _, p in { { -52, -70 }, { -60, 4 }, { -46, 58 }, { -86, 26 }, { 70, -60 }, { 62, 0 }, { 90, 8 }, { 44, 86 }, { -36, 92 } } do
		put(info, "bananeira", p[1], p[2], rng:NextNumber(1.7, 2.6), { yaw = rng:NextNumber(0, 360), bob = "folha" })
	end
	for _, p in { { -44, -34 }, { -49, -30 }, { 47, 22 }, { 52, 26 }, { -40, 30 } } do
		put(info, "caixote", p[1], p[2], 1.8, { yaw = rng:NextNumber(0, 360), soco = true })
	end
	spots(info, { { -42, -58 }, { 44, -52 }, { -48, -10 }, { 46, 6 }, { -44, 44 }, { 40, 52 }, { -70, 40 }, { 74, 74 }, { 0, 92 }, { 84, -22 }, { -80, -58 } })
	local off = function(x: number, z: number): boolean
		return math.abs(x) > 32 or z > 92
	end
	groups(info, 15, {
		{ key = "mesabar", k = 1.75 },
		{ key = "sacofeijao", k = 1.7, soco = true },
		{ key = "garapa", k = 1.9, soco = true },
	}, {
		{ key = "frutas", k = 1.6, soft = true },
		{ key = "sacofeijao", k = 1.15, soco = true },
		{ key = "caixote", k = 1.05, soco = true },
	}, off)
	sprinkle(info, 14, { { key = "frutas", k = 1.5, soft = true } }, function(x, z)
		return math.abs(x) > 13
	end)
end

function BUILD.igarape(info)
	put(info, "samauma", 0, 26, 4.6, { dy = -1.2 })
	put(info, "palafita", -56, -14, 2.7, { yaw = -57, dy = 0.4 })
	put(info, "palafita", 58, 6, 2.7, { yaw = 46, dy = 0.4 })
	put(info, "carranca", -14, -84, 2.4, { yaw = 12 })
	put(info, "carranca", 14, -84, 2.4, { yaw = -12 })
	-- caminho de vitória-régia: só quem pisa certo não molha o pé
	local pads = { { 0, -78 }, { -7, -66 }, { 4, -55 }, { -4, -43 }, { 7, -32 }, { 0, -20 }, { -14, -24 }, { -27, -20 }, { -38, -18 }, { 20, -22 }, { 32, -14 }, { 24, 54 }, { -24, 58 }, { -34, 70 } }
	for i, p in pads do
		put(info, "vitoriaregia", p[1], p[2], rng:NextNumber(1.25, 1.55), { yaw = i * 71, y = Relevo.WATER - 0.35, bob = "agua" })
	end
	for i, p in { { -20, -58 }, { 22, -48 }, { 44, -30 }, { -44, 26 }, { 14, 74 } } do
		put(info, "florregia", p[1], p[2], 1.7, { yaw = i * 50, y = Relevo.WATER - 0.3, solid = false, bob = "agua" })
	end
	put(info, "canoa", 30, -62, 2.1, { yaw = 35, y = Relevo.WATER - 0.9, bob = "agua" })
	put(info, "canoa", -40, 44, 2.1, { yaw = 110, y = Relevo.WATER - 0.9, bob = "agua" })
	for i = 1, 20 do
		local a = i / 20 * math.pi * 2 + 0.2
		local r = rng:NextNumber(96, 116)
		local x, z = math.cos(a) * r, math.sin(a) * r
		if not (math.abs(x) < 26 and z < 0) and (x - 44) ^ 2 + (z + 92) ^ 2 > 440 then
			put(info, "acaizeiro", x, z, rng:NextNumber(2, 3), { yaw = rng:NextNumber(0, 360), bob = "folha" })
		end
	end
	for _, p in { { 40, 66 }, { 46, 70 }, { -50, -2 }, { 66, 16 } } do
		put(info, "acaizeiro", p[1], p[2], 1.9, { yaw = p[1] * 9, bob = "folha" })
	end
	spots(info, { { -20, 28 }, { 21, 22 }, { 2, 48 }, { -46, -24 }, { 48, -6 }, { 38, 60 }, { -100, 20 }, { 100, 24 }, { 40, 94 }, { -44, 92 } })
	local dry = function(x: number, z: number): boolean
		return Relevo.height("igarape", x, z) > 0.6
	end
	groups(info, 15, {
		{ key = "troncocogumelo", k = 1.75 },
		{ key = "sapo", k = 1.5, soco = true },
		{ key = "rede", k = 1.9 },
		{ key = "sapo", k = 1.1, soco = true },
	}, { { key = "heliconia", k = 1.7, soft = true, bob = "folha" } }, dry)
	-- taboa só na beira, com o pé na água
	sprinkle(info, 40, { { key = "taboa", k = 1.7, soft = true, bob = "folha" } }, function(x, z)
		local h = Relevo.height("igarape", x, z)
		return h > -3.6 and h < 0.4
	end, 1.4)
	sprinkle(info, 14, { { key = "heliconia", k = 1.6, soft = true, bob = "folha" } }, dry)
end

function BUILD.freezer(info)
	put(info, "freezerzao", 0, 88, 6.4, { yaw = 0, dy = -2 })
	put(info, "pinguim", -30, 58, 4.6, { yaw = 18, dy = -1, soco = true })
	put(info, "potao", 52, 60, 4.2, { yaw = -34, dy = -1.4 })
	put(info, "potao", -70, 6, 3, { yaw = 60, dy = -1 })
	put(info, "potao", 78, -6, 2.4, { yaw = 110, dy = -0.8 })
	for _, p in { { -46, -40 }, { 46, -44 }, { -62, 40 }, { 64, 28 }, { -84, -34 }, { 86, -40 }, { -26, -72 }, { 74, -74 }, { -90, 36 }, { 24, 60 } } do
		put(info, "picolezao", p[1], p[2], rng:NextNumber(1.8, 2.9), { yaw = rng:NextNumber(-50, 50), dy = -1 })
	end
	for i = 1, 9 do
		local a = i / 9 * math.pi * 2
		if math.abs(math.cos(a)) > 0.3 then
			put(info, "cubogelo", math.cos(a) * 50, math.sin(a) * 50, rng:NextNumber(1, 1.7), { yaw = math.deg(-a) + 90, soco = true })
		end
	end
	put(info, "pinguim", 17, -80, 1.7, { yaw = -20, soco = true })
	spots(info, { { 0, 6 }, { -20, 24 }, { 24, -20 }, { -56, -8 }, { 62, 8 }, { 40, 78 }, { -44, 78 }, { -70, -56 }, { 66, -64 }, { 92, 20 } })
	local snow = function(x: number, z: number): boolean
		return x * x + z * z > 57 ^ 2 and not (math.abs(x) < 24 and z > 50)
	end
	groups(info, 15, {
		{ key = "bonecodeneve", k = 1.6, soco = true },
		{ key = "formagelo", k = 2.2 },
		{ key = "ervilhas", k = 1.9, soco = true },
	}, { { key = "cristais", k = 1.35 }, { key = "cubogelo", k = 0.7, soco = true } }, snow)
	sprinkle(info, 22, { { key = "cristais", k = 1.5 } }, snow)
end

function BUILD.sertao(info)
	put(info, "solcordel", -6, 84, 5.4, { dy = -0.6 })
	put(info, "sanfonona", 24, 0, 3, { yaw = 180 + 30, dy = -0.4 })
	put(info, "boicaveira", -14, -84, 2.5, { yaw = 14, soco = true })
	put(info, "boicaveira", 15, -78, 2.1, { yaw = -14, soco = true })
	put(info, "casataipa", -52, 8, 3.1, { yaw = -20 })
	put(info, "casataipa", 50, 40, 3.1, { yaw = 40 })
	put(info, "casataipa", 62, -42, 2.4, { yaw = 110 })
	for _, p in { { -28, -56 }, { 30, -60 }, { -78, -30 }, { -72, 28 }, { 24, 40 }, { 68, 20 }, { 84, -8 }, { -30, 38 }, { -40, 84 }, { 30, 88 }, { -94, 4 }, { 4, -36 }, { 92, 44 } } do
		put(info, "cactao", p[1], p[2], rng:NextNumber(1.4, 2.7), { yaw = rng:NextNumber(0, 360), dy = -0.8 })
	end
	-- varal de bandeirinha entre os dois morros, cada ponta num mastro fincado no chão
	local pa, pb = ground(info, -36, 0), ground(info, 34, 28)
	for _, g in { pa, pb } do
		Kit.tube(info.model, g - Vector3.new(0, 1, 0), g + Vector3.new(0, 18.6, 0), 0.7, Color3.fromRGB(74, 55, 44), M.Wood)
	end
	bunting(info, pa + Vector3.new(0, 18, 0), pb + Vector3.new(0, 18, 0), 4)
	spots(info, { { -40, 16 }, { -60, -8 }, { 38, 48 }, { 58, 30 }, { 8, 66 }, { -22, 72 }, { 0, -10 }, { -40, -50 }, { 50, -62 }, { 78, -24 }, { -84, 44 } })
	local all = function(_x: number, _z: number): boolean
		return true
	end
	groups(info, 17, {
		{ key = "bode", k = 1.5, soco = true },
		{ key = "varalcordel", k = 1.9 },
		{ key = "potebarro", k = 1.7, soco = true },
		{ key = "cercapau", k = 1.8 },
	}, { { key = "palma", k = 1.4 }, { key = "potebarro", k = 0.95, soco = true }, { key = "cactao", k = 0.7 } }, all)
	sprinkle(info, 18, { { key = "palma", k = 1.5 } }, all)
end

function BUILD.panelao(info)
	put(info, "panelona", 0, 4, 5, { dy = -1.5 })
	-- degraus de laranja por cima do caldo
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2 - math.pi / 2
		put(info, "laranja", math.cos(a) * 44, math.sin(a) * 44, if i == 0 then 2.6 else 2.1, { yaw = i * 40, y = -0.6, bob = "caldo" })
	end
	put(info, "linguica", 0, -72, 3.6, { dy = -1 })
	for _, p in { { -64, -20 }, { 66, 10 }, { -30, 64 }, { 34, 62 }, { 88, 40 }, { -92, 20 }, { -70, 60 } } do
		put(info, "feijaozao", p[1], p[2], rng:NextNumber(1.8, 3.2), { yaw = rng:NextNumber(0, 360), soco = true })
	end
	for _, p in { { -44, -88 }, { 78, -72 }, { -98, -14 }, { 100, -14 }, { 64, 78 }, { -36, 98 }, { 12, 106 }, { -84, 52 } } do
		put(info, "loureiro", p[1], p[2], rng:NextNumber(2, 3), { yaw = rng:NextNumber(0, 360), bob = "folha" })
	end
	for _, p in { { -23, -90 }, { 23, -84 }, { 76, -40 }, { -76, -44 } } do
		put(info, "fogaozinho", p[1], p[2], 1.8, {})
		lamp(info, p[1], p[2], 6, Color3.fromRGB(255, 150, 60), 26)
	end
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		lamp(info, math.cos(a) * 44, math.sin(a) * 44, 5, Color3.fromRGB(255, 110, 40), 30)
	end
	spots(info, { { -29, 4 }, { 29, -2 }, { 4, 32 }, { -8, -27 }, { -76, 0 }, { 78, -8 }, { -50, 62 }, { 54, 60 }, { 0, 84 }, { -52, -78 } })
	local land = function(x: number, z: number): boolean
		return x * x + z * z > 58 ^ 2
	end
	groups(info, 16, {
		{ key = "alho", k = 2.3, soco = true },
		{ key = "colherpau", k = 2.1 },
		{ key = "cebola", k = 2.3, soco = true },
	}, { { key = "couve", k = 1.7, soft = true, bob = "folha" }, { key = "alho", k = 1, soco = true }, { key = "pimenta", k = 1.5, soft = true, bob = "folha" } }, land)
	sprinkle(info, 24, { { key = "pimenta", k = 1.7, soft = true, bob = "folha" }, { key = "couve", k = 1.7, soft = true, bob = "folha" } }, land)
end

------------------------------------------------------------------ luva de mola
local function signOn(parent: Instance, cf: CFrame, w: number, h: number, color: Color3, lines: { { text: string, size: number } })
	local board = Kit.part(parent, Vector3.new(w, h, 0.5), cf, color, M.SmoothPlastic, { CanCollide = false })
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Back
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 30
	sg.LightInfluence = 0.4
	sg.Parent = board
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(1, -16, 1, -16)
	frame.Position = UDim2.fromOffset(8, 8)
	frame.BackgroundTransparency = 1
	frame.Parent = sg
	local st = Instance.new("UIStroke")
	st.Color = C.Cream
	st.Thickness = 4
	st.Parent = frame
	local y = 0.04
	for _, l in lines do
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.new(0.04, 0, y, 0)
		t.Size = UDim2.new(0.92, 0, l.size, 0)
		t.Font = Enum.Font.Oswald
		t.TextScaled = true
		t.TextColor3 = C.Cream
		t.Text = l.text
		t.Parent = frame
		y += l.size
	end
	for _, x in { -w / 2 + 0.6, w / 2 - 0.6 } do
		Kit.tube(parent, (cf * CFrame.new(x, -h / 2, 0)).Position, (cf * CFrame.new(x, -h / 2 - 7, 0)).Position, 0.5, Color3.fromRGB(110, 80, 56), M.Wood)
	end
end

local function pad(parent: Instance, name: string, cf: CFrame, color: Color3, back: boolean, ilha: Ilhas.Ilha)
	local m = Kit.model(parent, name)
	m:SetAttribute("Ilha", ilha.id)
	m:SetAttribute("Volta", back)
	-- alvo no chão: é aqui que se pisa
	Kit.cyl(m, 0.5, 13, cf * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, 0, math.rad(90)), C.Cream, M.SmoothPlastic)
	Kit.cyl(m, 0.6, 9.6, cf * CFrame.new(0, 0.12, 0) * CFrame.Angles(0, 0, math.rad(90)), color, M.SmoothPlastic)
	local plate = Kit.cyl(m, 0.7, 5.4, cf * CFrame.new(0, 0.14, 0) * CFrame.Angles(0, 0, math.rad(90)), C.Egg, M.SmoothPlastic, { Name = "Alvo" })
	m.PrimaryPart = plate
	-- caixa da mola, atrás, inclinada para cima na direção do voo
	local box = cf * CFrame.new(0, 2.2, 10.5) * CFrame.Angles(math.rad(26), 0, 0)
	Kit.pillBox(m, Vector3.new(7, 7, 4), box, 0.8, color, M.SmoothPlastic)
	Kit.part(m, Vector3.new(5.4, 5.4, 0.4), box * CFrame.new(0, 0, -2.05), C.Ink, M.SmoothPlastic, { CanCollide = false })
	for k = 0, 5 do
		local coil = Kit.cyl(m, 0.45, 3.6 - k * 0.12, box * CFrame.new(0, 0, -2.4 - k * 0.55) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(190, 196, 206), M.Metal, { CanCollide = false, Name = "Mola" })
		coil:SetAttribute("K", k)
	end
	local glove, gcf = TrecoModels.meshClone("ilha_luvona")
	if glove and gcf then
		glove.Size *= 1.5
		glove.CFrame = box * CFrame.new(0, 0, -6.4) * CFrame.new(gcf.Position * 1.5) * gcf.Rotation
		glove.Name = "Luva"
		glove.CastShadow = true
		glove.Parent = m
	else
		Kit.ball(m, 5.5, (box * CFrame.new(0, 0, -7)).Position, C.Tomato, M.SmoothPlastic, { Name = "Luva", CanCollide = false })
	end
	-- placa: nome, o que tem lá e o preço
	if back then
		signOn(m, cf * CFrame.new(-11, 9, 5) * CFrame.Angles(0, math.rad(-24), 0), 13, 5, C.Turquoise, { { text = "VOLTAR PRO QUINTAL", size = 0.9 } })
	else
		signOn(m, cf * CFrame.new(-12.5, 11, 5) * CFrame.Angles(0, math.rad(-24), 0), 16, 9, color, {
			{ text = ilha.name, size = 0.42 },
			{ text = ilha.blurb, size = 0.2 },
			{ text = if ilha.price == 0 then "PISE NO ALVO E VOE" else `LIBERAR: {ilha.price} MOEDAS`, size = 0.28 },
		})
	end
	return m, plate
end

export type Pad = { ilha: Ilhas.Ilha, back: boolean, plate: BasePart, model: Model }
Arquipelago.pads = {} :: { Pad }

function Arquipelago.build()
	local old = Workspace:FindFirstChild("Ilhas")
	if old then
		old:Destroy()
	end
	local root = Instance.new("Folder")
	root.Name = "Ilhas"
	root.Parent = Workspace
	for mat, color in COLORS do
		Workspace.Terrain:SetMaterialColor(mat, color)
	end
	table.clear(Arquipelago.pads)
	table.clear(Arquipelago.props)
	for _, i in Ilhas.List do
		local ok, err = pcall(function()
			sculptTerrain(i)
			local info: Info = { ilha = i, frame = Ilhas.frame(i), spots = {}, model = Kit.model(root, i.id), used = {} }
			Arquipelago.list[i.id] = info
			local b = BUILD[i.id]
			if b then
				b(info)
			end
			local out = Ilhas.padOut(i)
			local m1, p1 = pad(root, "Ida_" .. i.id, out, i.color, false, i)
			table.insert(Arquipelago.pads, { ilha = i, back = false, plate = p1 :: BasePart, model = m1 })
			local bk = Ilhas.padBack(i)
			local at = Relevo.PAD[i.id]
			local g = ground(info, at[1], at[2])
			local m2, p2 = pad(root, "Volta_" .. i.id, CFrame.new(g) * bk.Rotation, C.Turquoise, true, i)
			table.insert(Arquipelago.pads, { ilha = i, back = true, plate = p2 :: BasePart, model = m2 })
		end)
		if not ok then
			warn(`[Ilhas] "{i.id}" falhou: {err}`)
		end
		task.wait()
	end
	local _ = MeshIds
end

return Arquipelago

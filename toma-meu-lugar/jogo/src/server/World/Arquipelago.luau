--!strict
-- O coração de cinco regiões do continente (o chão é de World/Terreno): objetos gigantes e as
-- luvas de mola que arremessam para lá e de volta. As medidas vêm de shared/Ilhas e shared/Relevo.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Mexe = require(ReplicatedStorage.Shared.Mexe)
local Peca = require(script.Parent.Peca)
local Relevo = require(ReplicatedStorage.Shared.Relevo)
local Casinhas = require(script.Parent.Casinhas)
local Kit = require(script.Parent.Kit)
local TrecoModels = require(script.Parent.TrecoModels)
local MeshIds = require(script.Parent.TrecoMeshIds)

local C = Config.Colors
local M = Enum.Material
local rng = Random.new(77)

export type Info = { ilha: Ilhas.Ilha, frame: CFrame, spots: { Vector3 }, model: Model, used: { { number } } }

local Arquipelago = {}
Arquipelago.list = {} :: { [string]: Info }
Arquipelago.props = {} :: { { at: Vector3, r: number, model: BasePart, ready: number, tree: boolean?, gol: CFrame? } } -- coisas que reagem a soco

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

-- árvore no coração da região: só o tronco segura a pessoa, e o tamanho acompanha o resto do mapa
local TRONCO: { [string]: { number } } = { bananeira = { 0.55, 5 }, acaizeiro = { 0.6, 5 }, iperoxo = { 0.42, 4 }, ipeamarelo = { 0.42, 4 }, araucaria = { 0.52, 6 }, loureiro = { 0.42, 3.4 }, mangueira = { 0.75, 3.2 } }
type Put = { yaw: number?, dy: number?, solid: boolean?, soco: boolean?, bob: string?, flat: boolean?, y: number? }
local function put(info: Info, key: string, x: number, z: number, k: number, o: Put?): BasePart?
	local opt: Put = o or {}
	local mp, cf = TrecoModels.meshClone("ilha_" .. key)
	if not mp or not cf then
		return nil
	end
	local tronco = TRONCO[key]
	if tronco then
		k *= 1.5
	end
	local g = ground(info, x, z)
	local y = if opt.y then info.ilha.y + (opt.y :: number) else g.Y + (opt.dy or -0.15 * k)
	local base = CFrame.new(g.X, y, g.Z) * info.frame.Rotation * CFrame.Angles(0, math.rad(opt.yaw or 0), 0)
	mp.Size *= k
	mp.CFrame = base * CFrame.new(cf.Position * k) * cf.Rotation
	mp.CanCollide = opt.solid ~= false and tronco == nil
	mp.CanQuery = true
	mp.CastShadow = true
	mp.Name = key
	mp.Parent = info.model
	table.insert(info.used, { x, z, if tronco then tronco[1] * k + 2 else math.max(mp.Size.X, mp.Size.Z) * 0.45 })
	if tronco then
		mp:SetAttribute("Arvore", true)
		local pole = Kit.cyl(info.model, tronco[2] * k, tronco[1] * 2 * k, base * CFrame.new(0, tronco[2] * k / 2, 0) * CFrame.Angles(0, 0, math.rad(90)), C.Ink, M.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "Tronco" })
		pole.CanTouch = false
	end
	if key == "postelampada" then
		Peca.poste(info.model, base, 0.16 * k, 5 * k)
		mp.CanCollide = false
	end
	if opt.bob then
		mp:SetAttribute("Bob", opt.bob) -- o cliente balança (Mundo)
	end
	if opt.soco or Mexe.Coisas[key] then
		mp:SetAttribute("Soco", true)
		table.insert(Arquipelago.props, { at = g + Vector3.new(0, 3, 0), r = if tronco then tronco[1] * k else math.max(mp.Size.X, mp.Size.Z) / 2, model = mp, ready = 0, tree = tronco ~= nil })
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

-- perto demais de um canto de ovo?
local function onSpot(info: Info, x: number, z: number, r: number): boolean
	for _, p in info.spots do
		local l = info.frame:PointToObjectSpace(p)
		if (l.X - x) ^ 2 + (l.Z - z) ^ 2 < r * r then
			return true
		end
	end
	return false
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
				if free(info, sx, sz, if b.soft then 1.4 else 2.7, keep) then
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
		local b = bits[(made + 1) % #bits + 1]
		if free(info, x, z, if b.soft then 1.4 else 2.7, keep, steep) then
			made += 1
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
	for _, p in { { -44, -36 }, { -51, -29 }, { 46, 21 }, { 53, 28 }, { -40, 30 } } do
		put(info, "caixote", p[1], p[2], 1.8, { yaw = rng:NextNumber(0, 360), soco = true })
	end
	spots(info, { { -42, -58 }, { 44, -52 }, { -48, -10 }, { 46, 6 }, { -44, 44 }, { 40, 52 }, { -70, 40 }, { 74, 74 }, { 0, 92 }, { 84, -22 }, { -80, -58 } })
	local off = function(x: number, z: number): boolean
		return math.abs(x) > 32 or z > 92
	end
	Casinhas.build(info.ilha, info.frame, info.used, info.model)
	groups(info, 15, {
		{ key = "mesabar", k = 1.75 },
		{ key = "sacofeijao", k = 1.7, soco = true },
		{ key = "garapa", k = 1.9, soco = true },
	}, {
		{ key = "frutas", k = 1.6, soco = true },
		{ key = "sacofeijao", k = 1.15, soco = true },
		{ key = "caixote", k = 1.05, soco = true },
	}, off)
	sprinkle(info, 14, { { key = "frutas", k = 1.5, soco = true } }, function(x, z)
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
	spots(info, { { -20, 28 }, { 21, 22 }, { 2, 48 }, { -46, -24 }, { 48, -6 }, { 38, 60 }, { -106, 44 }, { 100, 24 }, { 40, 94 }, { -44, 92 } })
	for i = 1, 20 do
		local a = i / 20 * math.pi * 2 + 0.2
		local r = rng:NextNumber(96, 116)
		local x, z = math.cos(a) * r, math.sin(a) * r
		if not (math.abs(x) < 26 and z < 0) and (x - 44) ^ 2 + (z + 92) ^ 2 > 440 and not onSpot(info, x, z, 10) then
			put(info, "acaizeiro", x, z, rng:NextNumber(2, 3), { yaw = rng:NextNumber(0, 360), bob = "folha" })
		end
	end
	for _, p in { { 40, 66 }, { 46, 70 }, { -50, -2 }, { 66, 16 } } do
		put(info, "acaizeiro", p[1], p[2], 1.9, { yaw = p[1] * 9, bob = "folha" })
	end
	local dry = function(x: number, z: number): boolean
		return Relevo.height("igarape", x, z) > 0.6
	end
	Casinhas.build(info.ilha, info.frame, info.used, info.model)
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
	Casinhas.build(info.ilha, info.frame, info.used, info.model)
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
	put(info, "casatatu", -56, 8, 2.4, { yaw = -20 }) -- cada morador do sertão com a sua casa
	put(info, "casamoringa", 50, 40, 2.5, { yaw = 40 })
	put(info, "casalampiao", 62, -42, 2.4, { yaw = 110 })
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
	Casinhas.build(info.ilha, info.frame, info.used, info.model)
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
	Casinhas.build(info.ilha, info.frame, info.used, info.model)
	groups(info, 16, {
		{ key = "alho", k = 2.3, soco = true },
		{ key = "colherpau", k = 2.1 },
		{ key = "cebola", k = 2.3, soco = true },
	}, { { key = "couve", k = 1.7, soft = true, bob = "folha" }, { key = "alho", k = 1, soco = true }, { key = "pimenta", k = 1.5, soft = true, bob = "folha" } }, land)
	sprinkle(info, 24, { { key = "pimenta", k = 1.7, soft = true, bob = "folha" }, { key = "couve", k = 1.7, soft = true, bob = "folha" } }, land)
end

------------------------------------------------------------------ luva de mola
-- A placa é um quadro de parque (malha) com a tábua pintada dentro; o texto deixa folga em cima para o til não ser cortado.
local function signOn(parent: Instance, chao: CFrame, color: Color3, lines: { { text: string, size: number } })
	local cf = chao * CFrame.new(0, 11, 0)
	Peca.poe(parent, "quadroluva", chao, 2, "Moldura")
	for _, x in { -7.3, 7.3 } do
		Peca.poste(parent, chao * CFrame.new(x, 0, 0.2), 0.45, 7)
	end
	local board = Kit.part(parent, Vector3.new(16, 9, 0.35), cf, color, M.SmoothPlastic, { CanCollide = false, Name = "Placa" })
	for _, face in { Enum.NormalId.Back, Enum.NormalId.Front } do
		local sg = Instance.new("SurfaceGui")
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 30
		sg.LightInfluence = 0.4
		sg.Parent = board
		local y = 0.12
		for _, l in lines do
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency = 1
			t.Position = UDim2.fromScale(0.1, y)
			t.Size = UDim2.fromScale(0.8, l.size)
			t.Font = Enum.Font.Oswald
			t.TextScaled = true
			t.TextColor3 = C.Cream
			t.Text = l.text
			t.Parent = sg
			local folga = Instance.new("UIPadding")
			folga.PaddingTop = UDim.new(0.2, 0)
			folga.Parent = t
			y += l.size
		end
	end
end

-- de onde a luva sai: uma coisa do lugar para onde ela joga (na volta, a casinha do caramelo)
local LANCA: { [string]: string } = { feira = "lfeira", igarape = "ligarape", freezer = "lfreezer", sertao = "lsertao", panelao = "lpanelao" }

local function pad(parent: Instance, name: string, cf: CFrame, color: Color3, back: boolean, ilha: Ilhas.Ilha)
	local m = Kit.model(parent, name)
	m:SetAttribute("Ilha", ilha.id)
	m:SetAttribute("Volta", back)
	-- alvo no chão: é aqui que se pisa
	Peca.poe(m, "alvochao", cf, 2, "AlvoPintado")
	local plate = Kit.cyl(m, 0.7, 5.4, cf * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, 0, math.rad(90)), C.Egg, M.SmoothPlastic, { Name = "Alvo", Transparency = 1, CastShadow = false })
	m.PrimaryPart = plate
	-- a boca fica atrás do alvo, inclinada para cima na direção do voo
	local chao = cf * CFrame.new(0, 0, 10.5)
	Peca.poe(m, if back then "lvolta" else (LANCA[ilha.id] or "lvolta"), chao, 2, "Lancador")
	Peca.corpo(m, Vector3.new(6.6, 6, 5.2), chao * CFrame.new(0, 3, 0.6))
	local box = chao * CFrame.new(0, 2.7, 0) * CFrame.Angles(math.rad(26), 0, 0)
	for k = 0, 5 do
		local coil = Kit.cyl(m, 0.45, 3.4 - k * 0.1, box * CFrame.new(0, 0, -0.2 - k * 0.92) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(190, 196, 206), M.Metal, { CanCollide = false, Name = "Mola" })
		coil:SetAttribute("K", k)
	end
	local glove, gcf = TrecoModels.meshClone("ilha_luvona")
	if glove and gcf then
		glove.Size *= 1.35
		glove.CFrame = box * CFrame.new(0, 0, -6.4) * CFrame.new(gcf.Position * 1.35) * gcf.Rotation
		glove.Name = "Luva"
		glove.CastShadow = true
		glove.Parent = m
	else
		Kit.ball(m, 5.5, (box * CFrame.new(0, 0, -7)).Position, C.Tomato, M.SmoothPlastic, { Name = "Luva", CanCollide = false })
	end
	-- placa: nome, o que tem lá e o preço
	if back then
		signOn(m, cf * CFrame.new(-13, 0, 5) * CFrame.Angles(0, math.rad(-24), 0), Color3.fromRGB(24, 118, 116), { { text = "VOLTAR PRO", size = 0.34 }, { text = "QUINTAL", size = 0.44 } })
	else
		signOn(m, cf * CFrame.new(-13, 0, 5) * CFrame.Angles(0, math.rad(-24), 0), color, {
			{ text = ilha.name, size = 0.38 },
			{ text = ilha.blurb, size = 0.18 },
			{ text = if ilha.price == 0 then "PISE NO ALVO E VOE" else `LUVA: {Formula.pontos(ilha.price)} MOEDAS`, size = 0.24 },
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
	table.clear(Arquipelago.pads)
	table.clear(Arquipelago.props)
	for _, i in Ilhas.List do
		local ok, err = pcall(function()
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

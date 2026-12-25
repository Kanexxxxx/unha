--!strict
-- Desenho de cada Treco e de cada ovo. Tudo montado em volta da origem, com a base em y = 0 e
-- a cara olhando para -Z. O servidor guarda um molde de cada um em ReplicatedStorage.Moldes
-- (o cliente usa os moldes nos cards e no álbum).
-- Regra: corpo de uma forma só, liso e de cor viva, olho grande brilhante e um detalhe que só ele tem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InsertService = game:GetService("InsertService")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)
local Enfeites = require(ReplicatedStorage.Shared.Enfeites)
local Mexe = require(ReplicatedStorage.Shared.Mexe)
local Ovos = require(game:GetService("ReplicatedStorage").Shared.Ovos)
local MeshIds = require(script.Parent.TrecoMeshIds)
local Juntas = require(ReplicatedStorage.Shared.Juntas)

local P = Kit.P
local SP = Enum.Material.SmoothPlastic

local TrecoModels = {}

local function nc(props: Kit.Props?): Kit.Props
	local t: Kit.Props = { CanCollide = false, CanQuery = false, CanTouch = false, Massless = true }
	if props then
		for k, v in props do
			t[k] = v
		end
	end
	return t
end

local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end

local function ball(m: Model, d: number, x: number, y: number, z: number, c: Color3, mat: Enum.Material?): Part
	return Kit.ball(m, d, Vector3.new(x, y, z), c, mat or SP, nc())
end

local function ell(m: Model, size: Vector3, cf: CFrame, c: Color3, mat: Enum.Material?): Part
	return Kit.ellipsoid(m, size, cf, c, mat or SP, nc())
end

local function cylY(m: Model, h: number, d: number, cf: CFrame, c: Color3, mat: Enum.Material?): Part
	return Kit.cyl(m, h, d, cf * CFrame.Angles(0, 0, math.rad(90)), c, mat or SP, nc())
end

local function tube(m: Model, a: Vector3, b: Vector3, d: number, c: Color3, mat: Enum.Material?): Part
	return Kit.tube(m, a, b, d, c, mat or SP, nc())
end

local function ballAt(m: Model, d: number, pos: Vector3, c: Color3, mat: Enum.Material?): Part
	return Kit.ball(m, d, pos, c, mat or SP, nc())
end

-- Cara dos Trecos, jeito "brinquedo de vinil": corpo de uma forma só, liso e de cor viva, olho GRANDE
-- escuro e brilhante (dois brilhos brancos), boca pequena, bochecha rosada e pezinho curto. Cada Treco
-- leva só UM detalhe que é dele (a tira do chinelo, o fogo da mula, os óculos da capivara...).
-- Referência de proporção: os bichinhos dos jogos mais jogados do Roblox (corpo redondo, olho ocupa a cara).
local INK = Color3.fromRGB(32, 24, 38)
local WHITE = Color3.fromRGB(255, 255, 255)
local MOUTH = Color3.fromRGB(92, 34, 46)
local TONGUE = Color3.fromRGB(255, 118, 128)
local BLUSH = Color3.fromRGB(255, 130, 150)

local arc: (m: Model, cf: CFrame, w: number, curve: number, th: number, c: Color3?) -> ()

local function shade(c: Color3, k: number): Color3
	return c:Lerp(Color3.new(0, 0, 0), k)
end
local function tint(c: Color3, k: number): Color3
	return c:Lerp(Color3.new(1, 1, 1), k)
end

-- ponto na casca de um elipsoide (centro c, raios r), com o -Z do CFrame apontando para fora
local function onEll(c: Vector3, r: Vector3, x: number, y: number): CFrame
	local k = 1 - (x / r.X) ^ 2 - (y / r.Y) ^ 2
	local z = -r.Z * math.sqrt(math.max(0.0004, k))
	local p = c + Vector3.new(x, y, z)
	local n = Vector3.new(x / (r.X * r.X), y / (r.Y * r.Y), z / (r.Z * r.Z)).Unit
	return CFrame.lookAt(p, p + n)
end
-- ponto na lateral de um cilindro em pé (centro c, raio rr)
local function onCyl(c: Vector3, rr: number, x: number, y: number): CFrame
	local z = -math.sqrt(math.max(0.0004, rr * rr - x * x))
	local p = c + Vector3.new(x, y, z)
	return CFrame.lookAt(p, p + Vector3.new(x, 0, z).Unit)
end

-- corpo elipsoide: devolve centro e raios para pôr a cara em cima
local function blob(m: Model, c: Vector3, r: Vector3, color: Color3, rot: CFrame?): (Vector3, Vector3)
	ell(m, r * 2, CFrame.new(c) * (rot or CFrame.identity), color)
	return c, r
end

type EyeOpts = {
	iris: Color3?, -- cor que aparece embaixo do preto (dá "vida")
	brow: number?, -- sobrancelha: > 0 brava (ponta de dentro desce), < 0 preocupada, nil = sem
	browUp: number?, -- sobe a sobrancelha (cara de desconfiado)
	look: Vector2?, -- para onde o olho olha (mexe os brilhos)
	happy: boolean?, -- olho fechado de riso "^"
	squash: number?, -- achata o olho (1 = redondo)
}

local function bigEye(m: Model, cf: CFrame, d: number, sx: number, o: EyeOpts)
	if o.happy then
		arc(m, cf * CFrame.new(0, -d * 0.05, -0.04), d * 0.78, -d * 0.3, d * 0.16, INK)
	else
		local sq = o.squash or 1
		local lk = o.look or Vector2.zero
		ell(m, Vector3.new(d * 0.84, d * sq, d * 0.4), cf, INK)
		if o.iris then
			ell(m, Vector3.new(d * 0.6, d * 0.34 * sq, 0.12), cf * CFrame.new(0, -d * 0.26 * sq, -d * 0.16), o.iris)
		end
		ell(m, Vector3.new(d * 0.36, d * 0.36 * sq, 0.12), cf * CFrame.new(-d * 0.15 + lk.X * d * 0.12, d * 0.2 * sq + lk.Y * d * 0.1, -d * 0.18), WHITE)
		ell(m, Vector3.new(d * 0.15, d * 0.15 * sq, 0.1), cf * CFrame.new(d * 0.17 + lk.X * d * 0.08, -d * 0.2 * sq, -d * 0.17), WHITE)
	end
	if o.brow then
		local up = o.browUp or 0
		local b = o.brow
		local inner = cf * CFrame.new(-sx * d * 0.32, d * (0.72 + up) - b * d * 0.22, -d * 0.08)
		local outer = cf * CFrame.new(sx * d * 0.36, d * (0.72 + up) + b * d * 0.22, -d * 0.08)
		tube(m, inner.Position, outer.Position, d * 0.16, INK)
		ballAt(m, d * 0.16, inner.Position, INK)
		ballAt(m, d * 0.16, outer.Position, INK)
	end
end

-- par de olhos: `place(x, y)` devolve o CFrame na superfície; o2 = jeito do olho direito (cara torta)
local function eyePair(m: Model, place: (x: number, y: number) -> CFrame, y: number, spread: number, d: number, o: EyeOpts, o2: EyeOpts?)
	for _, sx in { -1, 1 } do
		local oo = if sx == 1 and o2 then o2 else o
		bigEye(m, place(sx * spread, y), d, sx, oo)
	end
end

-- traço curvo no plano do CFrame: curve > 0 sorri (pontas sobem), < 0 vira "^" ou boca triste
arc = function(m: Model, cf: CFrame, w: number, curve: number, th: number, c: Color3?)
	local n = 6
	local prev: Vector3? = nil
	for i = 0, n do
		local t = i / n * 2 - 1
		local p = (cf * CFrame.new(t * w / 2, curve * t * t, 0)).Position
		if prev then
			tube(m, prev, p, th, c or INK)
		end
		prev = p
	end
	ballAt(m, th, (cf * CFrame.new(-w / 2, curve, 0)).Position, c or INK)
	ballAt(m, th, (cf * CFrame.new(w / 2, curve, 0)).Position, c or INK)
end

-- boca aberta pequena (fundo vinho e língua)
local function mouthOpen(m: Model, cf: CFrame, w: number, h: number)
	ell(m, Vector3.new(w, h, 0.3), cf, MOUTH)
	ell(m, Vector3.new(w * 0.62, h * 0.45, 0.26), cf * CFrame.new(0, -h * 0.2, -0.05), TONGUE)
end

-- boquinha de gato "w"
local function catMouth(m: Model, cf: CFrame, w: number)
	arc(m, cf * CFrame.new(-w * 0.25, 0, 0), w * 0.5, w * 0.16, w * 0.13, INK)
	arc(m, cf * CFrame.new(w * 0.25, 0, 0), w * 0.5, w * 0.16, w * 0.13, INK)
end

local function blush(m: Model, cf: CFrame, w: number)
	local p = ell(m, Vector3.new(w, w * 0.55, 0.16), cf * CFrame.new(0, 0, -0.02), BLUSH)
	p.Transparency = 0.3
end

local function blushPair(m: Model, place: (x: number, y: number) -> CFrame, y: number, spread: number, w: number)
	for _, sx in { -1, 1 } do
		blush(m, place(sx * spread, y), w)
	end
end

-- pezinho curto e gordinho
local function feet(m: Model, spread: number, z: number, d: number, color: Color3)
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(d, d * 0.62, d * 1.25), at(sx * spread, d * 0.31, z), color)
	end
end

-- modelo que o cliente anima (gira, balança): precisa de um "eixo" invisível
local function animated(m: Model, name: string, hubAt: Vector3): (Model, Part)
	local am = Kit.model(m, name)
	local hub = ballAt(am, 0.1, hubAt, WHITE)
	hub.Transparency = 1
	am.PrimaryPart = hub
	return am, hub
end

------------------------------------------------------------------------------------------
local B: { [string]: (m: Model) -> () } = {}

------------------------------------------------------------------------------------------
-- Chinelo voador: sola azul gordinha, palmilha branca, tira amarela que vira faixa de cabeça
B.chinelo = function(m)
	local sole = Color3.fromRGB(46, 128, 236)
	local bed = Color3.fromRGB(252, 250, 244)
	local strap = Color3.fromRGB(255, 200, 40)
	local root = at(0, 3.0, 0) * CFrame.Angles(math.rad(8), 0, 0)
	local function L(x: number, y: number, z: number): CFrame
		return root * CFrame.new(x, y, z)
	end
	-- sola em formato de pegada: bico largo em cima, cintura fina, calcanhar redondo embaixo
	Kit.cyl(m, 0.8, 3.1, L(0, 1.0, 0) * CFrame.Angles(0, math.rad(90), 0), sole, SP, nc())
	Kit.cyl(m, 0.8, 2.5, L(0, -1.25, 0) * CFrame.Angles(0, math.rad(90), 0), sole, SP, nc())
	ell(m, Vector3.new(2.3, 2.6, 0.8), L(0, -0.1, 0), sole)
	Kit.cyl(m, 0.3, 2.75, L(0, 1.0, -0.42) * CFrame.Angles(0, math.rad(90), 0), bed, SP, nc())
	Kit.cyl(m, 0.3, 2.15, L(0, -1.25, -0.42) * CFrame.Angles(0, math.rad(90), 0), bed, SP, nc())
	ell(m, Vector3.new(1.95, 2.5, 0.3), L(0, -0.1, -0.42), bed)
	local place = function(x: number, y: number): CFrame
		return L(x, y, -0.6)
	end
	eyePair(m, place, 0.45, 0.6, 0.95, { iris = Color3.fromRGB(70, 140, 255), brow = 0.3 })
	mouthOpen(m, place(0, -0.45), 0.55, 0.38)
	blushPair(m, place, -0.1, 1.0, 0.5)
	-- tira em V: sai do meio dos dedos (no alto) e desce para os lados da cintura
	local post = L(0, 2.2, -0.7).Position
	ballAt(m, 0.5, post, strap)
	for _, sx in { -1, 1 } do
		local mid = L(sx * 0.7, 1.95, -0.9).Position
		local bend = L(sx * 1.2, 1.55, -0.85).Position
		local foot = L(sx * 1.5, 1.1, -0.55).Position
		tube(m, post, mid, 0.42, strap)
		tube(m, mid, bend, 0.42, strap)
		tube(m, bend, foot, 0.42, strap)
		ballAt(m, 0.42, mid, strap)
		ballAt(m, 0.42, bend, strap)
		ballAt(m, 0.48, foot, strap)
	end
	-- asinhas (balançam)
	local wings = animated(m, "Hair", L(0, 0.6, 0.5).Position)
	for _, sx in { -1, 1 } do
		ell(wings, Vector3.new(1.9, 1.0, 0.3), L(sx * 1.7, 0.9, 0.45) * CFrame.Angles(0, 0, sx * 0.45), WHITE)
		ell(wings, Vector3.new(1.3, 0.7, 0.32), L(sx * 2.1, 1.35, 0.45) * CFrame.Angles(0, 0, sx * 0.75), WHITE)
	end
end

-- Coxinha brava: gota lisa dourada com a pontinha torta e uma mordida mostrando o recheio
B.coxinha = function(m)
	local dough = Color3.fromRGB(240, 160, 70)
	local c, r = blob(m, Vector3.new(0, 1.8, 0), Vector3.new(1.9, 1.7, 1.85), dough)
	ell(m, Vector3.new(2.7, 3.0, 2.7), at(0, 3.1, 0.1), dough)
	ell(m, Vector3.new(1.4, 1.9, 1.4), at(0.18, 4.4, 0.15) * CFrame.Angles(0, 0, -0.3), dough)
	ballAt(m, 0.7, Vector3.new(0.45, 5.15, 0.15), dough)
	local place = function(x: number, y: number): CFrame
		return onEll(c, r, x, y)
	end
	eyePair(m, place, 0.35, 0.66, 1.0, { iris = Color3.fromRGB(170, 80, 30), brow = 0.45 })
	mouthOpen(m, place(0, -0.55), 0.55, 0.32)
	blushPair(m, place, -0.2, 1.15, 0.55)
	-- mordida do lado: recheio de frango aparecendo
	ell(m, Vector3.new(1.3, 1.4, 1.1), at(1.55, 2.9, 0.6), Color3.fromRGB(255, 240, 210))
	for _, p in { Vector3.new(1.95, 3.1, 0.4), Vector3.new(1.9, 2.6, 0.75), Vector3.new(2.0, 2.85, 0.95) } do
		ballAt(m, 0.32, p, Color3.fromRGB(250, 190, 120))
	end
	feet(m, 0.8, -0.55, 1.0, shade(dough, 0.2))
end

-- Pão de queijo: bolinho fofo rachado em cima, rindo de boca aberta, queijo escorrendo
B.paodequeijo = function(m)
	local bread = Color3.fromRGB(250, 214, 122)
	local c, r = blob(m, Vector3.new(0, 1.55, 0), Vector3.new(2.1, 1.5, 1.95), bread)
	for _, p in { Vector3.new(-0.85, 2.6, 0.35), Vector3.new(0.8, 2.7, 0.25), Vector3.new(0, 2.85, 0.75) } do
		ballAt(m, 1.7, p, tint(bread, 0.15))
	end
	for _, p in { Vector3.new(-0.3, 3.1, 0.2), Vector3.new(0.9, 3.0, 0.9), Vector3.new(-1.1, 2.9, 0.9) } do
		ell(m, Vector3.new(0.6, 0.18, 0.5), at(p.X, p.Y, p.Z), Color3.fromRGB(232, 168, 82))
	end
	local place = function(x: number, y: number): CFrame
		return onEll(c, r, x, y)
	end
	eyePair(m, place, 0.15, 0.78, 0.95, { iris = Color3.fromRGB(200, 120, 40) })
	mouthOpen(m, place(0, -0.55), 0.8, 0.55)
	blushPair(m, place, -0.3, 1.35, 0.6)
	-- queijo derretendo de cima
	local cheese = Color3.fromRGB(255, 226, 70)
	ell(m, Vector3.new(1.7, 0.45, 1.5), at(0.15, 3.25, 0.35), cheese)
	ell(m, Vector3.new(0.55, 0.9, 0.5), at(0.85, 2.85, -0.2) * CFrame.Angles(0.3, 0, 0.2), cheese)
	ballAt(m, 0.5, Vector3.new(0.95, 2.4, -0.35), cheese)
	feet(m, 0.9, -0.5, 0.9, shade(bread, 0.15))
end

-- Brigadeiro de festa: bolinha de chocolate com confeito colorido, forminha dourada e chapéu de festa
B.brigadeiro = function(m)
	local choc = Color3.fromRGB(128, 74, 50)
	local c, r = blob(m, Vector3.new(0, 2.35, 0), Vector3.new(1.65, 1.6, 1.6), choc)
	-- forminha de papel dourado com babado
	local gold = Color3.fromRGB(246, 196, 64)
	cylY(m, 1.1, 3.1, at(0, 0.85, 0), gold)
	for i = 0, 13 do
		local a = i / 14 * math.pi * 2
		ballAt(m, 0.62, Vector3.new(math.cos(a) * 1.55, 1.45, math.sin(a) * 1.55), tint(gold, 0.2))
	end
	-- confeitos: só no alto e atrás (a cara fica limpa)
	local cols = { Color3.fromRGB(255, 110, 160), Color3.fromRGB(255, 220, 60), Color3.fromRGB(90, 190, 255), Color3.fromRGB(120, 220, 120), WHITE }
	local rng = Random.new(7)
	local placed = 0
	while placed < 18 do
		local dir = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-0.2, 1), rng:NextNumber(-1, 1))
		if dir.Magnitude < 0.2 then
			continue
		end
		dir = dir.Unit
		if dir.Z < -0.2 and dir.Y < 0.75 then
			continue
		end
		local p = c + Vector3.new(dir.X * r.X, dir.Y * r.Y, dir.Z * r.Z)
		local s = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, rng:NextNumber(0, math.pi))
		ell(m, Vector3.new(0.5, 0.2, 0.2), s, cols[placed % #cols + 1])
		placed += 1
	end
	local place = function(x: number, y: number): CFrame
		return onEll(c, r, x, y)
	end
	eyePair(m, place, 0.1, 0.62, 0.95, { iris = Color3.fromRGB(160, 90, 60) })
	catMouth(m, place(0, -0.55), 0.6)
	blushPair(m, place, -0.35, 1.1, 0.5)
	-- chapéu de festa torto
	local hcf = at(0.45, 3.75, 0.25) * CFrame.Angles(0, 0, -0.3)
	local tip = (hcf * CFrame.new(0, 1.7, 0)).Position
	for i = 0, 7 do
		local a0 = i / 8 * math.pi * 2
		local a1 = (i + 1) / 8 * math.pi * 2
		local p0 = (hcf * CFrame.new(math.cos(a0) * 0.7, 0, math.sin(a0) * 0.7)).Position
		local p1 = (hcf * CFrame.new(math.cos(a1) * 0.7, 0, math.sin(a1) * 0.7)).Position
		Kit.triangle(m, p0, p1, tip, 0.05, if i % 2 == 0 then Color3.fromRGB(255, 96, 150) else Color3.fromRGB(255, 220, 60), SP, nc())
	end
	ballAt(m, 0.55, tip, Color3.fromRGB(90, 190, 255))
end

-- Ventilador de teto tonto: corpo de motor verde-água, olho de espiral, pás de madeira girando por cima
B.ventilador = function(m)
	local body = Color3.fromRGB(150, 224, 206)
	local c, r = blob(m, Vector3.new(0, 1.9, 0), Vector3.new(1.65, 1.55, 1.6), body)
	ell(m, Vector3.new(3.4, 0.6, 3.4), at(0, 0.9, 0), Color3.fromRGB(246, 196, 64))
	local place = function(x: number, y: number): CFrame
		return onEll(c, r, x, y)
	end
	-- olhos de espiral: branco grande com espiral escura
	for _, sx in { -1, 1 } do
		local cf = place(sx * 0.62, 0.2)
		ell(m, Vector3.new(1.0, 1.0, 0.4), cf, WHITE)
		local prev: Vector3? = nil
		for i = 0, 22 do
			local t = i / 22
			local a = t * math.pi * 4 * sx
			local rr = 0.04 + t * 0.4
			local p = (cf * CFrame.new(math.cos(a) * rr, math.sin(a) * rr, -0.2)).Position
			if prev then
				tube(m, prev, p, 0.1, INK)
			end
			prev = p
		end
	end
	arc(m, place(0, -0.65), 0.7, -0.1, 0.12, INK)
	blushPair(m, place, -0.45, 1.15, 0.5)
	-- haste e pás (o cliente gira o modelo "Blades")
	cylY(m, 0.8, 0.45, at(0, 3.75, 0), Color3.fromRGB(246, 196, 64))
	local blades = animated(m, "Blades", Vector3.new(0, 4.2, 0))
	cylY(blades, 0.35, 1.0, at(0, 4.2, 0), Color3.fromRGB(246, 196, 64))
	for i = 0, 3 do
		local a = i / 4 * math.pi * 2
		ell(blades, Vector3.new(3.0, 0.2, 1.05), at(math.cos(a) * 1.7, 4.2, math.sin(a) * 1.7) * CFrame.Angles(0, -a, 0), Color3.fromRGB(232, 184, 120))
	end
	-- passarinhos de tontura (estrelinhas)
	for i = 0, 2 do
		local a = i / 3 * math.pi * 2
		ballAt(m, 0.4, Vector3.new(math.cos(a) * 1.9, 3.3, math.sin(a) * 1.9), Color3.fromRGB(255, 226, 70))
	end
end

-- Panela de pressão braba: alumínio claro, cabo comprido, válvula chiando
B.panela = function(m)
	local alu = Color3.fromRGB(214, 222, 232)
	local cc = Vector3.new(0, 1.55, 0)
	cylY(m, 2.4, 3.5, CFrame.new(cc), alu).Reflectance = 0.12
	ell(m, Vector3.new(3.5, 0.6, 3.5), at(0, 0.35, 0), shade(alu, 0.08))
	ell(m, Vector3.new(3.6, 1.3, 3.6), at(0, 2.75, 0), tint(alu, 0.3)).Reflectance = 0.1
	-- borracha vermelha aparecendo entre a tampa e a panela
	cylY(m, 0.18, 3.56, at(0, 2.68, 0), Color3.fromRGB(230, 70, 70))
	local handle = Color3.fromRGB(56, 56, 72)
	for _, y in { 2.4, 2.9 } do
		local a = Vector3.new(-1.6, y, 0)
		local b = Vector3.new(-3.0, y, 0)
		tube(m, a, b, 0.5, handle)
		ballAt(m, 0.5, b, handle)
	end
	local place = function(x: number, y: number): CFrame
		return onCyl(cc, 1.75, x, y)
	end
	eyePair(m, place, 0.0, 0.66, 0.95, { iris = Color3.fromRGB(80, 120, 200), brow = 0.55 })
	mouthOpen(m, place(0, -0.75), 0.7, 0.42)
	blushPair(m, place, -0.4, 1.2, 0.5)
	-- válvula girando e vapor
	local valve = animated(m, "Valve", Vector3.new(0, 3.55, 0))
	cylY(valve, 0.45, 0.5, at(0, 3.55, 0), handle)
	ballAt(valve, 0.55, Vector3.new(0, 3.9, 0), Color3.fromRGB(230, 70, 70))
	local steam = ballAt(m, 1.3, Vector3.new(0.3, 4.8, 0), WHITE)
	steam.Name = "Steam"
	steam.Transparency = 0.35
	ballAt(m, 0.8, Vector3.new(-0.5, 5.4, 0.2), WHITE).Transparency = 0.5
end

-- Orelhão fofoqueiro: concha laranja redonda, telefone na barriga e o fone pendurado de lado
B.orelhao = function(m)
	local shell = Color3.fromRGB(255, 132, 42)
	local c, r = blob(m, Vector3.new(0, 2.45, 0), Vector3.new(1.75, 2.1, 1.55), shell)
	local place = function(x: number, y: number): CFrame
		return onEll(c, r, x, y)
	end
	eyePair(m, place, 0.85, 0.6, 0.9, { iris = Color3.fromRGB(200, 90, 30), look = Vector2.new(1, 0) })
	arc(m, place(0.2, 0.2), 0.55, 0.1, 0.13, INK)
	blushPair(m, place, 0.35, 1.05, 0.45)
	-- barriga: buraco da concha com o aparelho cinza e o teclado
	local belly = place(0, -0.75)
	ell(m, Vector3.new(2.1, 1.9, 0.6), belly, shade(shell, 0.3))
	Kit.pillBox(m, Vector3.new(1.0, 1.3, 0.4), belly * CFrame.new(0, 0, -0.2), 0.16, Color3.fromRGB(150, 156, 168), SP, nc())
	for ix = -1, 1 do
		for iy = -1, 1 do
			ballAt(m, 0.18, (belly * CFrame.new(ix * 0.26, iy * 0.26 - 0.1, -0.42)).Position, WHITE)
		end
	end
	-- fone de lado no fio enrolado
	local fone = Color3.fromRGB(60, 60, 76)
	local hcf = CFrame.new(c + Vector3.new(1.95, -0.8, -0.4)) * CFrame.Angles(0, 0, 0.2)
	Kit.pillBox(m, Vector3.new(0.5, 1.6, 0.5), hcf, 0.24, fone, SP, nc())
	for i = 0, 5 do
		ballAt(m, 0.22, c + Vector3.new(1.6 + math.sin(i) * 0.15, -1.6 + i * 0.2, -0.6), fone)
	end
	feet(m, 0.8, -0.3, 0.95, shade(shell, 0.25))
end

-- Galinha carijó de botina: bola branca pintadinha, crista vermelha e botinha de couro
B.galinha = function(m)
	local white = Color3.fromRGB(252, 250, 244)
	local c, r = blob(m, Vector3.new(0, 2.15, 0), Vector3.new(1.75, 1.7, 1.65), white)
	local place = function(x: number, y: number): CFrame
		return onEll(c, r, x, y)
	end
	-- pintinhas pretas só nas costas e dos lados
	local rng = Random.new(3)
	local done = 0
	while done < 10 do
		local dir = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-0.6, 0.9), rng:NextNumber(-0.3, 1)).Unit
		local p = c + Vector3.new(dir.X * r.X, dir.Y * r.Y, dir.Z * r.Z)
		ell(m, Vector3.new(0.45, 0.45, 0.14), CFrame.lookAt(p, p + dir), Color3.fromRGB(70, 66, 80))
		done += 1
	end
	eyePair(m, place, 0.4, 0.62, 0.9, { iris = Color3.fromRGB(255, 140, 40), brow = 0.35 })
	-- bico e barbela
	local beak = place(0, -0.15)
	ell(m, Vector3.new(0.75, 0.55, 0.9), beak * CFrame.new(0, 0, -0.25), Color3.fromRGB(255, 190, 40))
	ballAt(m, 0.45, (beak * CFrame.new(0, -0.5, -0.12)).Position, Color3.fromRGB(240, 60, 60))
	blushPair(m, place, -0.2, 1.15, 0.45)
	-- crista
	for i, p in { Vector3.new(-0.4, 3.85, -0.3), Vector3.new(0, 4.05, -0.1), Vector3.new(0.4, 3.85, 0.15) } do
		ballAt(m, if i == 2 then 0.95 else 0.75, p, Color3.fromRGB(240, 60, 60))
	end
	-- asas e rabo
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.5, 1.3, 1.6), at(sx * 1.72, 2.1, 0.25) * CFrame.Angles(0, 0, sx * 0.25), white)
	end
	for i = -1, 1 do
		ell(m, Vector3.new(0.4, 1.4, 0.5), at(i * 0.4, 3.2, 1.55) * CFrame.Angles(-0.6, 0, i * 0.3), Color3.fromRGB(70, 66, 80))
	end
	-- botina de couro com sola clara
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(1.0, 0.9, 1.3), at(sx * 0.7, 0.5, -0.1), Color3.fromRGB(150, 92, 56))
		ell(m, Vector3.new(1.05, 0.25, 1.35), at(sx * 0.7, 0.12, -0.1), Color3.fromRGB(240, 226, 200))
	end
end

-- Calhambeque: carrinho baixinho creme, olhos no para-brisa, farol amarelo e pneu gordinho
B.calhambeque = function(m)
	local cream = Color3.fromRGB(252, 234, 184)
	local top = Color3.fromRGB(90, 70, 100)
	Kit.pillBox(m, Vector3.new(3.8, 1.7, 4.8), at(0, 1.55, 0), 0.6, cream, SP, nc())
	Kit.pillBox(m, Vector3.new(3.2, 1.8, 2.6), at(0, 3.05, 0.55), 0.55, top, SP, nc())
	Kit.pillBox(m, Vector3.new(2.7, 1.25, 0.2), at(0, 3.05, -0.78), 0.12, Color3.fromRGB(182, 228, 255), SP, nc())
	local place = function(x: number, y: number): CFrame
		return at(x, y, -0.9)
	end
	eyePair(m, place, 3.05, 0.62, 0.85, { iris = Color3.fromRGB(80, 140, 230), brow = 0.2 })
	-- frente: farol, sorriso no para-choque
	for _, sx in { -1, 1 } do
		ballAt(m, 0.85, Vector3.new(sx * 1.35, 1.95, -2.35), Color3.fromRGB(255, 226, 90))
		blush(m, at(sx * 1.1, 1.35, -2.42), 0.6)
	end
	arc(m, at(0, 1.25, -2.45), 1.4, 0.3, 0.2, INK)
	tube(m, Vector3.new(-1.9, 0.75, -2.45), Vector3.new(1.9, 0.75, -2.45), 0.35, Color3.fromRGB(200, 206, 216))
	-- pneus
	for _, sx in { -1, 1 } do
		for _, sz in { -1.55, 1.55 } do
			Kit.cyl(m, 0.8, 1.5, at(sx * 1.85, 0.75, sz), Color3.fromRGB(56, 54, 66), SP, nc())
			Kit.cyl(m, 0.84, 0.6, at(sx * 1.85, 0.75, sz), Color3.fromRGB(230, 232, 240), SP, nc())
		end
	end
	-- buzina de bola e estepe
	ballAt(m, 0.6, Vector3.new(2.1, 2.5, -1.4), Color3.fromRGB(240, 70, 70))
	Kit.cyl(m, 0.5, 1.4, at(0, 1.9, 2.6) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(56, 54, 66), SP, nc())
end

-- Capivara de óculos: sentadona, focinho quadradinho, óculos redondos e uma laranja na cabeça
B.capivara = function(m)
	local fur = Color3.fromRGB(198, 138, 88)
	blob(m, Vector3.new(0, 1.6, 0.5), Vector3.new(1.85, 1.55, 2.0), fur)
	local hc, hr = blob(m, Vector3.new(0, 3.0, -0.7), Vector3.new(1.5, 1.3, 1.35), fur)
	Kit.pillBox(m, Vector3.new(2.1, 1.35, 1.3), at(0, 2.55, -1.85), 0.55, tint(fur, 0.12), SP, nc())
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.22, 0.3, 0.12), at(sx * 0.35, 2.85, -2.52), shade(fur, 0.55))
	end
	arc(m, at(0, 2.25, -2.52), 0.6, 0.08, 0.1, shade(fur, 0.55))
	tube(m, Vector3.new(0.25, 2.2, -2.5), Vector3.new(1.1, 2.0, -2.8), 0.1, Color3.fromRGB(120, 200, 80))
	local place = function(x: number, y: number): CFrame
		return onEll(hc, hr, x, y)
	end
	eyePair(m, place, 0.45, 0.6, 0.78, { iris = Color3.fromRGB(150, 90, 40), squash = 0.85 })
	-- óculos redondos dourados
	local gold = Color3.fromRGB(240, 190, 60)
	for _, sx in { -1, 1 } do
		local cf = place(sx * 0.6, 0.45) * CFrame.new(0, 0, -0.22)
		local lens = ell(m, Vector3.new(0.95, 0.95, 0.06), cf, Color3.fromRGB(210, 240, 255))
		lens.Transparency = 0.7
		Kit.ring(m, cf * CFrame.Angles(0, math.rad(90), 0), 0.5, 0.1, gold, SP, 18)
	end
	tube(m, (place(-0.12, 0.5) * CFrame.new(0, 0, -0.22)).Position, (place(0.12, 0.5) * CFrame.new(0, 0, -0.22)).Position, 0.1, gold)
	blushPair(m, place, 0.0, 1.0, 0.45)
	-- orelhinhas, laranja com folha
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.45, 0.5, 0.3), at(sx * 1.0, 4.1, -0.5), shade(fur, 0.25))
	end
	ballAt(m, 1.0, Vector3.new(0, 4.5, -0.6), Color3.fromRGB(255, 150, 40))
	ell(m, Vector3.new(0.55, 0.12, 0.3), at(0.25, 5.0, -0.6) * CFrame.Angles(0, 0, 0.4), Color3.fromRGB(90, 190, 80))
	-- patinhas
	feet(m, 0.9, -0.85, 0.9, shade(fur, 0.25))
	feet(m, 1.2, 1.6, 0.9, shade(fur, 0.25))
end

-- Tucano DJ: bola azul-noite, peito creme, bico enorme laranja, fone vermelho e toca-discos
B.tucano = function(m)
	local feather = Color3.fromRGB(46, 50, 76)
	local c, r = blob(m, Vector3.new(0, 2.2, 0), Vector3.new(1.6, 1.85, 1.5), feather)
	local place = function(x: number, y: number): CFrame
		return onEll(c, r, x, y)
	end
	ell(m, Vector3.new(2.2, 2.0, 0.8), place(0, -0.55), Color3.fromRGB(255, 240, 200))
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(1.15, 1.15, 0.3), place(sx * 0.58, 0.7), Color3.fromRGB(90, 190, 255))
	end
	eyePair(m, place, 0.7, 0.58, 0.78, { iris = Color3.fromRGB(80, 170, 255), squash = 0.8 })
	-- bico: laranja, faixa amarela em cima, pontinha preta
	local base = place(0, 0.1)
	ell(m, Vector3.new(1.3, 1.1, 2.6), base * CFrame.new(0, 0, -1.0), Color3.fromRGB(255, 140, 30))
	ell(m, Vector3.new(0.9, 0.5, 2.0), base * CFrame.new(0, 0.3, -0.9), Color3.fromRGB(255, 210, 60))
	ell(m, Vector3.new(0.6, 0.55, 0.6), base * CFrame.new(0, -0.1, -2.15), INK)
	-- fone vermelho
	local red = Color3.fromRGB(240, 70, 80)
	local prev: Vector3? = nil
	for i = 0, 8 do
		local a = math.pi * i / 8
		local p = c + Vector3.new(-math.cos(a) * 1.72, 0.4 + math.sin(a) * 1.85, 0.1)
		if prev then
			tube(m, prev, p, 0.28, red)
		end
		prev = p
	end
	for _, sx in { -1, 1 } do
		Kit.cyl(m, 0.45, 1.0, CFrame.new(c + Vector3.new(sx * 1.6, 0.4, 0.1)), red, SP, nc())
	end
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.5, 1.4, 1.3), at(sx * 1.6, 1.9, 0.3) * CFrame.Angles(0, 0, sx * 0.2), shade(feather, 0.15))
	end
	feet(m, 0.6, -0.3, 0.8, Color3.fromRGB(255, 150, 40))
	-- toca-discos do lado (o disco gira)
	Kit.pillBox(m, Vector3.new(1.6, 0.4, 1.6), at(2.3, 0.2, -0.9), 0.15, Color3.fromRGB(150, 100, 70), SP, nc())
	local deck = animated(m, "Blades", Vector3.new(2.3, 0.48, -0.9))
	cylY(deck, 0.08, 1.3, at(2.3, 0.46, -0.9), INK)
	cylY(deck, 0.1, 0.42, at(2.3, 0.48, -0.9), red)
end

-- Saci de pijama: cabeção, gorro vermelho caído, pijama azul listrado, uma pantufa rosa
B.saci = function(m)
	local skin = Color3.fromRGB(128, 80, 54)
	local pj = Color3.fromRGB(80, 130, 236)
	-- perna única e pantufa
	tube(m, Vector3.new(0, 1.3, 0), Vector3.new(0, 0.5, 0), 0.55, pj)
	ell(m, Vector3.new(1.0, 0.7, 1.4), at(0, 0.35, -0.15), Color3.fromRGB(255, 160, 200))
	ballAt(m, 0.4, Vector3.new(0, 0.7, -0.75), WHITE)
	-- corpinho de pijama com listras
	ell(m, Vector3.new(1.8, 1.9, 1.5), at(0, 1.85, 0), pj)
	for _, y in { 1.55, 2.05 } do
		ell(m, Vector3.new(1.82, 0.22, 1.52), at(0, y, 0), WHITE)
	end
	-- bracinho acenando e o outro segurando o travesseiro
	tube(m, Vector3.new(-0.8, 2.3, 0), Vector3.new(-1.4, 3.0, -0.1), 0.42, pj)
	ballAt(m, 0.5, Vector3.new(-1.45, 3.1, -0.1), skin)
	tube(m, Vector3.new(0.8, 2.2, 0), Vector3.new(1.25, 1.7, -0.2), 0.42, pj)
	Kit.pillBox(m, Vector3.new(1.0, 0.7, 0.5), at(1.45, 1.6, -0.25) * CFrame.Angles(0, 0, 0.3), 0.25, WHITE, SP, nc())
	-- cabeção
	local hc, hr = blob(m, Vector3.new(0, 3.55, 0), Vector3.new(1.35, 1.3, 1.25), skin)
	local place = function(x: number, y: number): CFrame
		return onEll(hc, hr, x, y)
	end
	eyePair(m, place, 0.05, 0.52, 0.95, { iris = Color3.fromRGB(190, 120, 60) })
	mouthOpen(m, place(0, -0.6), 0.6, 0.38)
	blushPair(m, place, -0.3, 0.9, 0.42)
	-- gorro vermelho caído com pompom
	local red = Color3.fromRGB(236, 56, 56)
	ell(m, Vector3.new(2.5, 1.3, 2.4), at(0, 4.55, 0.1), red)
	ell(m, Vector3.new(1.4, 1.6, 1.3), at(0.35, 5.25, 0.35) * CFrame.Angles(0, 0, -0.5), red)
	ell(m, Vector3.new(0.9, 1.2, 0.9), at(1.05, 5.55, 0.55) * CFrame.Angles(0, 0, -1.1), red)
	ballAt(m, 0.6, Vector3.new(1.6, 5.4, 0.6), WHITE)
	-- redemoinho (o cliente gira)
	local swirl = animated(m, "Swirl", Vector3.new(0, 1.2, 0))
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		ell(swirl, Vector3.new(0.9, 0.14, 0.3), at(math.cos(a) * 1.5, 0.4 + i * 0.22, math.sin(a) * 1.5) * CFrame.Angles(0, -a, 0.3), WHITE).Transparency = 0.45
	end
end

-- Boto cor-de-rosa de boné virado: feijão rosa sentado, focinho comprido sorrindo
B.boto = function(m)
	local pink = Color3.fromRGB(250, 156, 190)
	local c, r = blob(m, Vector3.new(0, 2.15, 0), Vector3.new(1.55, 1.95, 1.5), pink)
	local place = function(x: number, y: number): CFrame
		return onEll(c, r, x, y)
	end
	ell(m, Vector3.new(2.1, 2.3, 0.8), place(0, -0.7), Color3.fromRGB(255, 214, 228))
	eyePair(m, place, 0.95, 0.58, 0.8, { iris = Color3.fromRGB(230, 100, 160), brow = -0.15 })
	-- focinho
	local sn = place(0, 0.2)
	ell(m, Vector3.new(0.95, 0.8, 1.8), sn * CFrame.new(0, 0, -0.65), shade(pink, 0.06))
	arc(m, sn * CFrame.new(0, -0.22, -1.1) * CFrame.Angles(math.rad(-60), 0, 0), 0.7, 0.12, 0.1, INK)
	blushPair(m, place, 0.45, 1.05, 0.45)
	-- nadadeiras e rabo enrolado na frente
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.4, 1.4, 0.9), at(sx * 1.5, 1.6, -0.2) * CFrame.Angles(0, 0, sx * 0.7), shade(pink, 0.08))
	end
	ell(m, Vector3.new(2.6, 0.4, 1.0), at(0.3, 0.25, -1.2) * CFrame.Angles(0, 0.3, 0), shade(pink, 0.08))
	-- boné vermelho virado para trás
	local cap = Color3.fromRGB(236, 60, 60)
	ell(m, Vector3.new(2.3, 1.1, 2.2), at(0, 3.85, 0.05), cap)
	Kit.pillBox(m, Vector3.new(1.4, 0.15, 1.0), at(0, 3.55, 1.25) * CFrame.Angles(math.rad(-12), 0, 0), 0.07, cap, SP, nc())
	ballAt(m, 0.3, Vector3.new(0, 4.4, 0.05), WHITE)
end

-- Caixa-d'água desconfiada: tanque azul liso, tampa redonda, uma sobrancelha lá em cima, ladrão pingando
B.caixadagua = function(m)
	local blue = Color3.fromRGB(56, 146, 236)
	local cc = Vector3.new(0, 1.95, 0)
	cylY(m, 2.7, 3.7, CFrame.new(cc), blue)
	ell(m, Vector3.new(3.7, 0.9, 3.7), at(0, 0.65, 0), blue)
	ell(m, Vector3.new(4.0, 1.5, 4.0), at(0, 3.3, 0), tint(blue, 0.2))
	ballAt(m, 0.7, Vector3.new(0, 4.05, 0), tint(blue, 0.35))
	local place = function(x: number, y: number): CFrame
		return onCyl(cc, 1.85, x, y)
	end
	eyePair(m, place, 0.15, 0.7, 1.0, { iris = Color3.fromRGB(120, 200, 255), brow = 0.25, squash = 0.85 },
		{ iris = Color3.fromRGB(120, 200, 255), brow = -0.25, browUp = 0.2 })
	arc(m, place(0.25, -0.8) * CFrame.Angles(0, 0, 0.2), 0.75, 0.12, 0.13, INK)
	blushPair(m, place, -0.5, 1.25, 0.5)
	-- ladrão (cano branco) pingando
	local pipe = Color3.fromRGB(245, 245, 250)
	tube(m, Vector3.new(1.7, 2.9, -0.5), Vector3.new(2.5, 2.9, -0.5), 0.36, pipe)
	tube(m, Vector3.new(2.5, 2.9, -0.5), Vector3.new(2.5, 2.3, -0.5), 0.36, pipe)
	for i = 0, 1 do
		ballAt(m, 0.32 - i * 0.08, Vector3.new(2.5, 1.85 - i * 0.55, -0.5), Color3.fromRGB(150, 220, 255)).Transparency = 0.2
	end
	feet(m, 0.95, -0.4, 1.0, shade(blue, 0.25))
end

-- Mula sem cabeça: mulinha marrom de manta de chita, e no lugar da cabeça um fogo de olho grande
B.mula = function(m)
	local coat = Color3.fromRGB(172, 112, 70)
	ell(m, Vector3.new(2.7, 2.4, 3.9), at(0, 2.1, 0.4), coat)
	for _, sx in { -1, 1 } do
		for _, sz in { -0.9, 1.6 } do
			tube(m, Vector3.new(sx * 0.75, 1.5, sz), Vector3.new(sx * 0.75, 0.4, sz), 0.85, coat)
			ell(m, Vector3.new(0.85, 0.5, 0.95), at(sx * 0.75, 0.25, sz), Color3.fromRGB(80, 60, 70))
		end
	end
	-- manta de chita: vermelha com bolas brancas
	Kit.pillBox(m, Vector3.new(2.9, 0.3, 2.0), at(0, 3.25, 0.5), 0.14, Color3.fromRGB(232, 60, 70), SP, nc())
	for _, p in { Vector3.new(-0.8, 3.42, 0.1), Vector3.new(0.6, 3.42, 0.9), Vector3.new(0, 3.42, 0.3), Vector3.new(-0.5, 3.42, 1.1), Vector3.new(0.9, 3.42, -0.1) } do
		ell(m, Vector3.new(0.4, 0.06, 0.4), at(p.X, p.Y, p.Z), WHITE)
	end
	-- pescoço e o fogo (com cara)
	ell(m, Vector3.new(1.4, 2.0, 1.4), at(0, 3.2, -1.3) * CFrame.Angles(math.rad(-25), 0, 0), coat)
	local fc, fr = Vector3.new(0, 4.75, -1.85), Vector3.new(1.1, 1.35, 1.05)
	local fire = ell(m, fr * 2, CFrame.new(fc), Color3.fromRGB(255, 146, 46))
	fire.Name = "Fire"
	ell(m, Vector3.new(1.5, 1.7, 0.7), at(0, 4.55, -2.45), Color3.fromRGB(255, 206, 84))
	for i, p in { Vector3.new(-0.5, 6.0, -1.8), Vector3.new(0.1, 6.35, -1.9), Vector3.new(0.6, 5.95, -1.7) } do
		ell(m, Vector3.new(0.55, 1.0, 0.55), at(p.X, p.Y, p.Z) * CFrame.Angles(0, 0, (i - 2) * -0.3), Color3.fromRGB(255, 120, 40), Enum.Material.Neon)
	end
	local place = function(x: number, y: number): CFrame
		return onEll(fc, fr, x, y) * CFrame.new(0, 0, -0.32)
	end
	eyePair(m, place, 0.15, 0.45, 0.8, { iris = Color3.fromRGB(255, 120, 40) })
	arc(m, place(0, -0.45), 0.45, 0.12, 0.11, INK)
	-- rabo de fogo
	ell(m, Vector3.new(0.6, 1.3, 0.6), at(0, 2.9, 2.5) * CFrame.Angles(math.rad(40), 0, 0), Color3.fromRGB(255, 140, 40), Enum.Material.Neon)
end

-- Curupira bebê: cabeção verde-folha, cabelo de fogo, saia de folha e os pés virados para trás
B.curupira = function(m)
	local skin = Color3.fromRGB(144, 206, 112)
	local leaf = Color3.fromRGB(56, 160, 84)
	-- pés para trás (dedos apontando para +Z)
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.75, 0.55, 1.3), at(sx * 0.45, 0.28, 0.45), shade(skin, 0.1))
		for t = -1, 1 do
			ballAt(m, 0.25, Vector3.new(sx * 0.45 + t * 0.2, 0.3, 1.05), shade(skin, 0.1))
		end
		tube(m, Vector3.new(sx * 0.45, 0.5, 0), Vector3.new(sx * 0.4, 1.2, 0), 0.5, skin)
	end
	-- saia de folha e corpinho
	ell(m, Vector3.new(1.7, 1.6, 1.5), at(0, 1.9, 0), skin)
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		ell(m, Vector3.new(0.6, 1.0, 0.25), at(math.cos(a) * 0.85, 1.35, math.sin(a) * 0.8) * CFrame.Angles(0, -a + math.pi / 2, 0.15), if i % 2 == 0 then leaf else tint(leaf, 0.2))
	end
	-- braço com a mudinha no vasinho
	tube(m, Vector3.new(0.75, 2.2, 0), Vector3.new(1.3, 1.9, -0.4), 0.4, skin)
	cylY(m, 0.55, 0.65, at(1.4, 1.75, -0.45), Color3.fromRGB(200, 110, 70))
	ell(m, Vector3.new(0.45, 0.6, 0.2), at(1.4, 2.35, -0.45) * CFrame.Angles(0, 0, 0.4), leaf)
	tube(m, Vector3.new(-0.75, 2.2, 0), Vector3.new(-1.3, 2.9, -0.2), 0.4, skin)
	ballAt(m, 0.48, Vector3.new(-1.35, 3.0, -0.2), skin)
	-- cabeção
	local hc, hr = blob(m, Vector3.new(0, 3.55, 0), Vector3.new(1.4, 1.3, 1.25), skin)
	local place = function(x: number, y: number): CFrame
		return onEll(hc, hr, x, y)
	end
	eyePair(m, place, 0.05, 0.52, 0.85, { iris = Color3.fromRGB(60, 170, 90) })
	mouthOpen(m, place(0, -0.6), 0.5, 0.32)
	blushPair(m, place, -0.3, 0.95, 0.45)
	-- cabelo de fogo (balança)
	local hair = animated(m, "Hair", Vector3.new(0, 4.6, 0))
	local flames = { Color3.fromRGB(255, 90, 40), Color3.fromRGB(255, 150, 40), Color3.fromRGB(255, 200, 60) }
	for i = 0, 6 do
		local a = i / 7 * math.pi * 2
		local p = Vector3.new(math.cos(a) * 0.8, 4.55, math.sin(a) * 0.7 + 0.15)
		ell(hair, Vector3.new(0.8, 1.5, 0.8), CFrame.new(p) * CFrame.Angles(math.sin(a) * 0.4, 0, -math.cos(a) * 0.4), flames[i % 3 + 1])
	end
	ell(hair, Vector3.new(0.9, 1.9, 0.9), at(0, 5.0, 0.2), flames[1])
end

------------------------------------------------------------------------------------------
-- Ovo: casca com pintinhas, faixa da raridade, rachaduras (o cliente mostra conforme choca)
------------------------------------------------------------------------------------------
local EGG_STYLE: { [string]: { shell: Color3, spots: Color3, mat: Enum.Material } } = {
	comum = { shell = P.Paper, spots = Color3.fromRGB(214, 190, 150), mat = SP },
	raro = { shell = Color3.fromRGB(150, 210, 255), spots = Color3.fromRGB(64, 150, 255), mat = SP },
	epico = { shell = Color3.fromRGB(196, 150, 255), spots = Color3.fromRGB(130, 60, 230), mat = SP },
	lendario = { shell = Color3.fromRGB(255, 214, 90), spots = Color3.fromRGB(255, 150, 30), mat = Enum.Material.Foil },
	mitico = { shell = Color3.fromRGB(255, 120, 170), spots = Color3.fromRGB(120, 230, 255), mat = Enum.Material.Glass },
}

function TrecoModels.egg(rarity: string): Model
	local m = Instance.new("Model")
	m.Name = "Ovo"
	local st = EGG_STYLE[rarity] or EGG_STYLE.comum
	local shell = Kit.ellipsoid(m, Vector3.new(2.6, 3.3, 2.6), at(0, 1.65, 0), st.shell, st.mat, nc({ Name = "Shell" }))
	if rarity == "mitico" then
		shell.Transparency = 0.15
		shell.Reflectance = 0.2
	end
	local rng = Random.new(#rarity * 97)
	for i = 1, 9 do
		local a = rng:NextNumber(0, math.pi * 2)
		local yy = rng:NextNumber(-0.6, 0.7)
		local r = math.sqrt(1 - yy * yy)
		local p = Vector3.new(math.cos(a) * 1.28 * r, 1.65 + yy * 1.62, math.sin(a) * 1.28 * r)
		local s = rng:NextNumber(0.3, 0.55)
		Kit.ellipsoid(m, Vector3.new(s, s, 0.12), CFrame.lookAt(p, Vector3.new(0, p.Y, 0)), st.spots, SP, nc())
	end
	-- faixa em ziguezague no meio
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		local p = Vector3.new(math.cos(a) * 1.3, 1.6 + (if i % 2 == 0 then 0.18 else -0.18), math.sin(a) * 1.3)
		Kit.part(m, Vector3.new(0.75, 0.22, 0.1), CFrame.lookAt(p, Vector3.new(0, p.Y, 0)) * CFrame.Angles(0, 0, if i % 2 == 0 then 0.45 else -0.45), st.spots, SP, nc())
	end
	-- base invisível no chão (o ovo fica em pé, não enterrado)
	local core = Kit.part(m, Vector3.new(1, 0.2, 1), at(0, 0.1, 0), P.White, SP, nc({ Name = "Core", Transparency = 1 }))
	m.PrimaryPart = core
	m:SetAttribute("Rarity", rarity)
	return m
end

------------------------------------------------------------------------------------------
-- Versão esculpida: se o modelo enviado ao Roblox carregou, o Treco usa a malha lisa com o rosto
-- pintado; senão, cai no desenho de peças acima (o jogo nunca fica sem Treco).
local templates: { [string]: MeshPart } = {}

function TrecoModels.loadMeshes()
	local pending = 0
	for key, e in MeshIds.list do
		if e.model == 0 then
			continue -- vem dentro do arquivo do bicho
		end
		pending += 1
		task.spawn(function()
			local ok, res = pcall(function()
				return InsertService:LoadAsset(e.model)
			end)
			if ok and res then
				local mp = res:FindFirstChildWhichIsA("MeshPart", true)
				if e.junto then
					-- um arquivo por bicho, com o corpo e todas as peças que mexem
					for _, d in res:GetDescendants() do
						if d:IsA("MeshPart") then
							local nome = if d.Name == "Corpo" then key else key .. "__" .. d.Name
							if MeshIds.list[nome] then
								d.Parent = nil
								templates[nome] = d
							end
						end
					end
				elseif mp then
					mp.Parent = nil
					if e.image > 0 then
						mp.TextureID = "rbxassetid://" .. e.image
					end
					templates[key] = mp
				end
				res:Destroy()
			else
				warn("[Trecos] não carreguei a malha " .. key .. ": " .. tostring(res))
			end
			pending -= 1
		end)
	end
	local t0 = os.clock()
	while pending > 0 and os.clock() - t0 < 45 do
		task.wait(0.1)
	end
end

-- cópia da malha já no tamanho certo; `cf` é onde o centro dela fica no espaço do dono
function TrecoModels.meshClone(key: string): (MeshPart?, CFrame?)
	local t = templates[key]
	local e = MeshIds.list[key]
	if not t or not e then
		return nil, nil
	end
	local mp = t:Clone()
	mp.Size = e.size
	mp.Anchored = true
	mp.CanCollide = false
	mp.CanQuery = false
	mp.CanTouch = false
	mp.Massless = true
	mp.Name = key
	mp:SetAttribute("MeshKey", key)
	return mp, CFrame.new(e.center) * MeshIds.rot
end

local function meshBuild(m: Model, id: string): boolean
	local body, cf = TrecoModels.meshClone(id)
	if not body or not cf then
		return false
	end
	body.Name = "Corpo"
	body.CFrame = cf
	body.Parent = m
	local ficha = Juntas[id]
	for _, p in if ficha then ficha.pecas else {} do
		local mp, pcf = TrecoModels.meshClone(id .. "__" .. p.n)
		if mp and pcf then
			mp.Name = p.n
			mp.CFrame = pcf
			mp.Parent = m
			if p.n == "Swirl" then
				mp.Transparency = 0.35
			elseif p.j == "rosto" then
				mp.Transparency = 1 -- olho fechado e olho feliz: escondidos até a hora (Vida.stepCara)
				mp.CastShadow = false
			end
		end
	end
	if id == "panela" then
		local steam = ball(m, 1.3, 0.3, 4.8, 0, Color3.new(1, 1, 1))
		steam.Name = "Steam"
		steam.Transparency = 0.35
		ball(m, 0.8, -0.5, 5.4, 0.2, Color3.new(1, 1, 1)).Transparency = 0.5
	elseif id == "mula" then
		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 160, 60)
		light.Range = 10
		light.Brightness = 1.2
		light.Parent = m:FindFirstChild("Head") or body
	end
	return true
end

function TrecoModels.build(id: string): Model
	local m = Instance.new("Model")
	m.Name = id
	local builder = B[id]
	if meshBuild(m, id) then
		-- esculpido
	elseif builder then
		builder(m)
	else
		ball(m, 3, 0, 1.5, 0, P.Pink)
	end
	-- base invisível (âncora) no chão, centro do Treco
	local core = Kit.part(m, Vector3.new(1, 0.2, 1), at(0, 0.1, 0), P.White, SP, nc({ Name = "Core", Transparency = 1 }))
	m.PrimaryPart = core
	m:SetAttribute("TrecoId", id)
	return m
end

-- Moldes para o cliente (cards, álbum): um de cada Treco e um ovo de cada raridade
-- ovo esculpido (um desenho por ovo); se a malha não carregou, usa o ovo de peças da raridade
function TrecoModels.eggOf(id: string, rarity: string): Model
	local body, cf = TrecoModels.meshClone("ovo_" .. id)
	if not body or not cf then
		return TrecoModels.egg(rarity)
	end
	local m = Instance.new("Model")
	body.Name = "Corpo"
	body.CFrame = cf
	body.CastShadow = true
	body.Parent = m
	local core = Kit.part(m, Vector3.new(1, 0.2, 1), at(0, 0.1, 0), P.White, SP, nc({ Name = "Core", Transparency = 1 }))
	m.PrimaryPart = core
	m:SetAttribute("Rarity", rarity)
	return m
end

-- o boneco ficou menor no mundo: ovo e bicho acompanham, senão viram gigantes ao lado dele
local SMALL = Config.Avatar.TrecoScale
function TrecoModels.publishTemplates(ids: { string }, eggs: { string })
	local old = ReplicatedStorage:FindFirstChild("Moldes")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "Moldes"
	for _, id in ids do
		local t = TrecoModels.build(id)
		t:ScaleTo(SMALL)
		t.Parent = folder
	end
	for _, id in eggs do
		local o = Ovos.get(id)
		local e = TrecoModels.eggOf(id, if o then o.rarity else "comum")
		e.Name = "Ovo_" .. id
		e:ScaleTo(SMALL)
		e.Parent = folder
	end
	for _, key in { "racha1", "racha2", "racha3", "casca_topo", "casca_base", "casca_caco" } do
		local mp, cf = TrecoModels.meshClone(key)
		if mp and cf then
			mp.CFrame = cf
			mp.Size *= SMALL
			mp.CFrame = cf.Rotation + cf.Position * SMALL
			mp:SetAttribute("Center", cf.Position * SMALL)
			mp.Parent = folder
		end
	end
	-- peças da aura que brota da pele (client/Lib/Broto), do véu que envolve o corpo (client/Lib/Veu) e prêmios das rodas
	-- e o que a vendinha põe na prateleira: luvas, calçados, sacolas, pombo
	local loja: { [string]: boolean } = {}
	for _, key in Catalog.Vitrine do
		loja[key] = true
	end
	for key in MeshIds.list do
		if loja[key] or string.sub(key, 1, 6) == "broto_" or string.sub(key, 1, 3) == "ki_" or string.sub(key, 1, 8) == "ilha_pre" or string.sub(key, 1, 8) == "ilha_mi_" or string.sub(key, 1, 9) == "ilha_pomb" or string.sub(key, 1, 8) == "ilha_pap" then
			local mp, cf = TrecoModels.meshClone(key)
			if mp and cf then
				mp.CFrame = cf
				mp:SetAttribute("Center", cf.Position)
				mp.Parent = folder
			end
		end
	end
	-- achados que o mundo solta (client/Controllers/Mexe)
	for id, a in Mexe.Achados do
		local mp, cf = TrecoModels.meshClone(a.molde or ("ach_" .. id))
		if mp and cf then
			mp.CFrame = cf.Rotation
			mp.Name = a.molde or ("ach_" .. id)
			mp.Parent = folder
		end
	end
	-- peças de quem usa um achado (client/Controllers/Usos)
	for _, id in { "uso_casca", "uso_pe", "uso_abobora" } do
		local mp, cf = TrecoModels.meshClone(id)
		if mp and cf then
			mp.CFrame = cf.Rotation
			mp.Name = id
			mp.Parent = folder
		end
	end
	-- acessórios: o cliente põe na cabeça de cada um (Controllers/Vestir)
	for _, a in Enfeites.Acessorios do
		local mp, cf = TrecoModels.meshClone("ac_" .. a.id)
		if mp and cf then
			mp:SetAttribute("Center", cf.Position)
			mp.Parent = folder
		end
	end
	-- perigos das ilhas, no tamanho em que aparecem
	for key, spec in { per_melancia = { "ilha_perigomelancia", 1.7 }, per_piranha = { "piranha", 1.5 }, per_gelo = { "ilha_cubogelo", 1 }, per_feijao = { "ilha_feijaozao", 1.1 } } :: { [string]: { any } } do
		local mp = TrecoModels.meshClone(spec[1])
		if mp then
			mp.Size *= spec[2]
			mp.Name = key
			mp.Parent = folder
		end
	end
	folder.Parent = ReplicatedStorage
end

return TrecoModels

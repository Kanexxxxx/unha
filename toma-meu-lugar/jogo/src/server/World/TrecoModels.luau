--!strict
-- Desenho de cada Treco e de cada ovo. Tudo montado em volta da origem, com a base em y = 0 e
-- a cara olhando para -Z. O servidor guarda um molde de cada um em ReplicatedStorage.Moldes
-- (o cliente usa os moldes nos cards e no álbum).
-- Regra: cada Treco tem silhueta própria, material de verdade, olho pintado com pálpebra (é a pálpebra que
-- faz a expressão) e um detalhe que só ele tem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)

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

local function box(m: Model, size: Vector3, cf: CFrame, c: Color3, mat: Enum.Material?): Part
	return Kit.part(m, size, cf, c, mat or SP, nc())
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

-- Cara dos Trecos: olho pintado (branco amarelado, íris colorida, pupila, dois brilhos) com pálpebra da
-- cor do corpo. A pálpebra é o que dá a expressão: cobre mais (sono, calma), inclina (bravo, preocupado).
local SCLERA = Color3.fromRGB(250, 246, 234)
local PUPIL = Color3.fromRGB(20, 16, 18)
local LASH = Color3.fromRGB(34, 26, 24)
local IRIS = Color3.fromRGB(104, 66, 38)
local TONGUE = Color3.fromRGB(214, 84, 92)
local BLUSH = Color3.fromRGB(236, 120, 120)

type EyeOpts = {
	lid: Color3?, -- cor da pálpebra (normalmente a do corpo)
	cover: number?, -- quanto a pálpebra desce (0 = aberto, 0.6 = quase fechado)
	angry: number?, -- > 0 canto de dentro desce (bravo); < 0 sobe (preocupado)
	look: Vector2?,
	iris: Color3?,
	tilt: number?, -- graus, inclina o olho para cima/baixo
	yaw: number?, -- quanto cada olho vira para fora
}

local function eye(m: Model, cf: CFrame, d: number, sx: number, o: EyeOpts)
	local lk = o.look or Vector2.zero
	ell(m, Vector3.new(d, d * 1.18, d * 0.42), cf, SCLERA)
	local icf = cf * CFrame.new(lk.X * d * 0.14, lk.Y * d * 0.14, -d * 0.15)
	ell(m, Vector3.new(d * 0.64, d * 0.76, d * 0.16), icf, o.iris or IRIS)
	ell(m, Vector3.new(d * 0.36, d * 0.44, d * 0.17), icf * CFrame.new(0, 0, -0.012), PUPIL)
	ballAt(m, d * 0.17, (icf * CFrame.new(d * 0.12, d * 0.15, -d * 0.08)).Position, SCLERA)
	ballAt(m, d * 0.07, (icf * CFrame.new(-d * 0.1, -d * 0.15, -d * 0.08)).Position, SCLERA)
	local lid = o.lid
	if lid then
		local cover = o.cover or 0.2
		local lcf = cf * CFrame.Angles(0, 0, sx * (o.angry or 0)) * CFrame.new(0, d * 0.95 - cover * d * 1.18, -0.01)
		ell(m, Vector3.new(d * 1.14, d * 0.72, d * 0.5), lcf, lid)
		ell(m, Vector3.new(d * 1.02, d * 0.09, d * 0.49), lcf * CFrame.new(0, -d * 0.34, -0.006), LASH)
	end
end

-- par de olhos em (±spread, y, z); o segundo jeito (o2) serve para cara torta (sobrancelha levantada)
local function eyes(m: Model, y: number, z: number, spread: number, d: number, o: EyeOpts, o2: EyeOpts?)
	for _, sx in { -1, 1 } do
		local oo = if sx == 1 and o2 then o2 else o
		local cf = at(sx * spread, y, z) * CFrame.Angles(math.rad(oo.tilt or 0), sx * -(oo.yaw or 0.18), 0)
		eye(m, cf, d, sx, oo)
	end
end

-- traço curvo no plano da cara: curve > 0 sorri (pontas sobem), < 0 vira "^" (olho rindo, boca triste)
local function arc(m: Model, cf: CFrame, w: number, curve: number, th: number, c: Color3?)
	local n = 6
	local prev: Vector3? = nil
	for i = 0, n do
		local t = i / n * 2 - 1
		local p = (cf * CFrame.new(t * w / 2, curve * t * t, 0)).Position
		if prev then
			tube(m, prev, p, th, c or LASH)
		end
		prev = p
	end
	ballAt(m, th * 1.1, (cf * CFrame.new(-w / 2, curve, 0)).Position, c or LASH)
	ballAt(m, th * 1.1, (cf * CFrame.new(w / 2, curve, 0)).Position, c or LASH)
end

-- boca aberta: fundo escuro, língua e (se quiser) dentinhos de cima
local function mouthOpen(m: Model, cf: CFrame, w: number, h: number, teeth: boolean?)
	ell(m, Vector3.new(w, h, 0.34), cf, LASH)
	ell(m, Vector3.new(w * 0.56, h * 0.42, 0.3), cf * CFrame.new(0, -h * 0.2, -0.05), TONGUE)
	if teeth then
		box(m, Vector3.new(w * 0.56, h * 0.2, 0.08), cf * CFrame.new(0, h * 0.3, -0.13), SCLERA)
	end
end

local function blush(m: Model, cf: CFrame, w: number)
	local p = ell(m, Vector3.new(w, w * 0.55, 0.14), cf, BLUSH)
	p.Transparency = 0.25
end

local function mitten(m: Model, pos: Vector3, d: number, c: Color3, mat: Enum.Material?)
	ballAt(m, d, pos, c, mat)
end

------------------------------------------------------------------------------------------
local B: { [string]: (m: Model) -> () } = {}

-- Chinelo de dedo em pé, voando: sola azul, palmilha branca, tira em Y que vira "sobrancelha"
B.chinelo = function(m)
	local sole = Color3.fromRGB(44, 98, 168)
	local bed = Color3.fromRGB(238, 234, 222)
	local root = at(0, 3.0, 0) * CFrame.Angles(math.rad(14), 0, 0)
	local function L(x: number, y: number, z: number): CFrame
		return root * CFrame.new(x, y, z)
	end
	local R = Enum.Material.Rubber
	-- sola (bico largo, calcanhar estreito): círculo, retângulo, círculo
	Kit.cyl(m, 0.5, 2.8, L(0, 1.25, 0) * CFrame.Angles(0, math.rad(90), 0), sole, R, nc())
	Kit.cyl(m, 0.5, 2.3, L(0, -1.35, 0) * CFrame.Angles(0, math.rad(90), 0), sole, R, nc())
	box(m, Vector3.new(2.25, 2.6, 0.5), L(0, -0.05, 0), sole, R)
	-- palmilha branca por cima (lado da cara)
	Kit.cyl(m, 0.22, 2.56, L(0, 1.25, -0.35) * CFrame.Angles(0, math.rad(90), 0), bed, R, nc())
	Kit.cyl(m, 0.22, 2.08, L(0, -1.35, -0.35) * CFrame.Angles(0, math.rad(90), 0), bed, R, nc())
	box(m, Vector3.new(2.04, 2.6, 0.22), L(0, -0.05, -0.35), bed, R)
	-- marca do pé gasto na palmilha
	ell(m, Vector3.new(1.3, 1.1, 0.05), L(0, 1.6, -0.47), Color3.fromRGB(214, 206, 190))
	-- tira em Y saindo do pino entre os dedos
	local post = L(0, 2.0, -0.6).Position
	ballAt(m, 0.42, post, sole, R)
	for _, sx in { -1, 1 } do
		local mid = L(sx * 0.75, 1.05, -0.95).Position
		local foot = L(sx * 1.12, 0.15, -0.5).Position
		tube(m, post, mid, 0.34, sole, R)
		tube(m, mid, foot, 0.34, sole, R)
		ballAt(m, 0.36, mid, sole, R)
	end
	-- cara embaixo da tira: a tira parece sobrancelha franzida
	for _, sx in { -1, 1 } do
		eye(m, L(sx * 0.52, -0.35, -0.42) * CFrame.Angles(0, sx * -0.12, 0), 0.72, sx, { lid = bed, cover = 0.32, angry = 0.4, look = Vector2.new(0, -0.2) })
	end
	arc(m, L(0, -1.45, -0.5), 0.9, 0.18, 0.13)
	-- asas de pena nas costas (balançam: modelo "Hair")
	local wings = Kit.model(m, "Hair")
	local hub = box(wings, Vector3.new(0.2, 0.2, 0.2), L(0, 0.6, 0.45), bed)
	hub.Transparency = 1
	for _, sx in { -1, 1 } do
		for k = 0, 2 do
			local f = L(sx * (1.3 + k * 0.35), 0.9 + k * 0.28, 0.45) * CFrame.Angles(0, 0, sx * (0.35 + k * 0.28))
			ell(wings, Vector3.new(1.9 - k * 0.35, 0.52, 0.2), f, if k == 2 then Color3.fromRGB(214, 214, 206) else P.White)
		end
	end
	wings.PrimaryPart = hub
	-- rastro de vento embaixo
	for k = 0, 2 do
		local p = ballAt(m, 0.55 - k * 0.12, Vector3.new(0.3 * (k - 1), 0.35 + k * 0.05, 0.9 + k * 0.7), P.White)
		p.Transparency = 0.35 + k * 0.15
	end
end

-- Coxinha brava: gota lisa de massa empanada, pontinha torta, alguém já deu uma mordida
B.coxinha = function(m)
	local dough = Color3.fromRGB(214, 140, 58)
	local crust = Color3.fromRGB(176, 104, 40)
	local S = Enum.Material.Sand
	ell(m, Vector3.new(3.6, 3.2, 3.6), at(0, 1.6, 0), dough, S)
	-- cone: bolas que diminuem devagar (o contorno vira uma gota lisa)
	for k = 0, 12 do
		local t = k / 12
		local r = 1.65 * (1 - t) + 0.16 * t
		local bend = t ^ 3 * 0.55
		ballAt(m, r * 2, Vector3.new(bend, 2.2 + t * 2.8, 0), dough, S)
	end
	ballAt(m, 0.34, Vector3.new(0.68, 5.05, 0), crust, S)
	-- farelos do empanado
	local rr = Random.new(5)
	for _ = 1, 26 do
		local a = rr:NextNumber(0, math.pi * 2)
		local y = rr:NextNumber(0.35, 3.6)
		local rad = if y < 2.2 then 1.8 * math.sqrt(math.max(0.05, 1 - ((y - 1.6) / 1.6) ^ 2)) else 1.65 * (1 - (y - 2.2) / 2.8) + 0.1
		if math.cos(a) < 0 and math.abs(math.sin(a)) < 0.8 and y > 0.9 and y < 2.9 then
			continue -- deixa a cara limpa
		end
		box(m, Vector3.new(0.2, 0.14, 0.18), at(math.sin(a) * rad, y, -math.cos(a) * rad) * CFrame.Angles(a, a * 2, a), crust, S)
	end
	-- a mordida (de lado): recheio de frango aparecendo
	local bite = CFrame.lookAt(Vector3.new(1.62, 1.9, 0.55), Vector3.new(0, 1.9, 0))
	ell(m, Vector3.new(1.3, 1.1, 0.5), bite, Color3.fromRGB(242, 226, 184), Enum.Material.Fabric)
	for k = 0, 5 do
		box(m, Vector3.new(0.12, 0.45, 0.1), bite * CFrame.new((k - 2.5) * 0.16, ((k * 37) % 5 - 2) * 0.08, -0.22) * CFrame.Angles(0, 0, (k - 2.5) * 0.25), Color3.fromRGB(226, 196, 140), Enum.Material.Fabric)
	end
	-- cara brava
	eyes(m, 2.25, -1.5, 0.62, 0.82, { lid = dough, cover = 0.34, angry = 0.42 })
	mouthOpen(m, at(0, 1.22, -1.66) * CFrame.Angles(0, 0, 0.08), 0.95, 0.5, true)
	-- bracinhos cruzados
	tube(m, Vector3.new(-1.62, 1.0, -0.3), Vector3.new(0.5, 0.62, -1.62), 0.42, dough, S)
	tube(m, Vector3.new(1.62, 1.0, -0.3), Vector3.new(-0.5, 0.74, -1.7), 0.42, dough, S)
	mitten(m, Vector3.new(0.6, 0.62, -1.62), 0.5, dough, S)
	mitten(m, Vector3.new(-0.6, 0.74, -1.7), 0.5, dough, S)
end

-- Pão de queijo bochechudo: casca rachada por cima, rindo de olho fechado, fio de queijo esticando
B.paodequeijo = function(m)
	local c = Color3.fromRGB(236, 192, 102)
	local top = Color3.fromRGB(212, 150, 64)
	local inner = Color3.fromRGB(250, 226, 150)
	local S = Enum.Material.Sand
	ell(m, Vector3.new(3.9, 2.7, 3.7), at(0, 1.35, 0), c, S)
	ell(m, Vector3.new(3.7, 0.5, 3.5), at(0, 0.28, 0), top, S)
	-- casca que estourou no forno
	local lumps = { { 0, 2.55, 0.3, 1.6 }, { -0.95, 2.4, -0.25, 1.1 }, { 0.95, 2.42, -0.15, 1.2 }, { -0.5, 2.4, 1.1, 1 }, { 0.7, 2.35, 1.05, 1 } }
	for i, l in lumps do
		ell(m, Vector3.new(l[4], 0.62, l[4] * 0.85), at(l[1], l[2], l[3]) * CFrame.Angles(0, i, 0), top, S)
		ell(m, Vector3.new(l[4] * 0.45, 0.4, l[4] * 0.3), at(l[1], l[2] + 0.12, l[3] + 0.05) * CFrame.Angles(0, i, 0), inner, S)
	end
	-- olhos fechados de tanto rir
	for _, sx in { -1, 1 } do
		arc(m, at(sx * 0.75, 1.62, -1.75) * CFrame.Angles(0, sx * -0.2, 0), 0.62, -0.2, 0.15)
	end
	blush(m, at(-1.25, 1.2, -1.55) * CFrame.Angles(0, 0.45, 0), 0.65)
	blush(m, at(1.25, 1.2, -1.55) * CFrame.Angles(0, -0.45, 0), 0.65)
	mouthOpen(m, at(0, 0.92, -1.8), 1.0, 0.62, true)
	-- fio de queijo esticado até a mãozinha
	tube(m, Vector3.new(0.35, 0.85, -1.9), Vector3.new(1.0, 0.6, -2.35), 0.13, inner)
	tube(m, Vector3.new(1.0, 0.6, -2.35), Vector3.new(1.65, 0.75, -2.55), 0.11, inner)
	tube(m, Vector3.new(1.85, 1.0, -0.6), Vector3.new(1.75, 0.8, -2.45), 0.42, c, S)
	mitten(m, Vector3.new(1.75, 0.8, -2.55), 0.52, c, S)
end

-- Brigadeiro: granulado de chocolate de verdade, forminha dourada, chapéu de festa torto e língua-de-sogra
B.brigadeiro = function(m)
	local choc = Color3.fromRGB(74, 42, 30)
	-- forminha pregueada
	for i = 0, 17 do
		local a = i / 18 * math.pi * 2
		box(m, Vector3.new(0.62, 1.1, 0.08), at(math.cos(a) * 1.5, 0.55, math.sin(a) * 1.5) * CFrame.Angles(0, -a + math.pi / 2, 0) * CFrame.Angles(-0.22, 0, 0), if i % 2 == 0 then P.Gold else Color3.fromRGB(196, 140, 40), Enum.Material.Foil)
	end
	cylY(m, 0.2, 2.9, at(0, 0.1, 0), Color3.fromRGB(196, 140, 40), Enum.Material.Foil)
	ballAt(m, 3.2, Vector3.new(0, 2.0, 0), choc)
	-- granulado (fora da cara)
	local cols = { Color3.fromRGB(46, 26, 20), Color3.fromRGB(96, 60, 40), Color3.fromRGB(58, 34, 24) }
	for i = 1, 80 do
		local a = i * 2.39996
		local yy = 1 - (i / 80) * 1.55
		local r = math.sqrt(math.max(0, 1 - yy * yy))
		local dir = Vector3.new(math.cos(a) * r, yy, math.sin(a) * r)
		if dir.Z < -0.45 and yy > -0.55 and yy < 0.62 then
			continue
		end
		local p = Vector3.new(0, 2, 0) + dir * 1.6
		box(m, Vector3.new(0.1, 0.1, 0.34), CFrame.lookAt(p, p + dir) * CFrame.Angles(0, math.rad(90), a), cols[i % 3 + 1])
	end
	-- sono de fim de festa
	eyes(m, 2.4, -1.36, 0.56, 0.8, { lid = choc:Lerp(P.White, 0.12), cover = 0.44, angry = -0.1, look = Vector2.new(0, -0.3) })
	-- língua-de-sogra listrada saindo da boca
	ell(m, Vector3.new(0.5, 0.36, 0.3), at(-0.1, 1.55, -1.55), LASH)
	local a0 = Vector3.new(-0.1, 1.55, -1.62)
	local a1 = Vector3.new(-0.3, 1.35, -2.6)
	for k = 0, 3 do
		local p0 = a0:Lerp(a1, k / 4)
		local p1 = a0:Lerp(a1, (k + 1) / 4)
		tube(m, p0, p1, 0.22, if k % 2 == 0 then P.Tomato else P.White)
	end
	Kit.cyl(m, 0.24, 0.62, at(-0.32, 1.12, -2.72) * CFrame.Angles(0, math.rad(90), 0), P.Tomato, SP, nc())
	-- chapéu de festa torto (cone de listras)
	local hat = at(0.55, 3.45, 0.1) * CFrame.Angles(0, 0, -0.38)
	for k = 0, 9 do
		local t = k / 9
		ballAt(m, (0.62 * (1 - t) + 0.06) * 2, (hat * CFrame.new(0, t * 1.7, 0)).Position, if k % 3 == 0 then P.Turquoise elseif k % 3 == 1 then P.White else P.Pink)
	end
	ballAt(m, 0.42, (hat * CFrame.new(0, 1.8, 0)).Position, P.Egg)
end

-- Ventilador de teto tonto: carcaça bege com olho de espiral, pás de madeira (o cliente gira "Blades")
B.ventilador = function(m)
	local shell = Color3.fromRGB(232, 222, 198)
	tube(m, Vector3.new(0, 3.3, 0), Vector3.new(0, 5.2, 0), 0.28, P.Chrome, Enum.Material.Metal)
	cylY(m, 0.35, 1.3, at(0, 5.25, 0), shell)
	ell(m, Vector3.new(2.6, 1.6, 2.6), at(0, 2.75, 0), shell)
	cylY(m, 0.25, 2.7, at(0, 2.2, 0), Color3.fromRGB(196, 150, 70), Enum.Material.Foil)
	local blades = Kit.model(m, "Blades")
	local hub = cylY(blades, 0.3, 1, at(0, 2.0, 0), P.Chrome, Enum.Material.Metal)
	for i = 0, 3 do
		local a = i * math.pi / 2
		local base = at(0, 2.0, 0) * CFrame.Angles(0, a, 0)
		box(blades, Vector3.new(0.18, 0.12, 1.2), base * CFrame.new(0, 0, -0.9), P.Chrome, Enum.Material.Metal)
		box(blades, Vector3.new(1.15, 0.1, 3.2), base * CFrame.new(0, -0.05, -2.9) * CFrame.Angles(0, 0, 0.16), Color3.fromRGB(150, 98, 56), Enum.Material.Wood)
	end
	blades.PrimaryPart = hub
	-- olhos de espiral (tontura)
	for _, sx in { -1, 1 } do
		local cf = at(sx * 0.5, 2.88, -1.15) * CFrame.Angles(0, sx * -0.35, 0)
		ell(m, Vector3.new(0.78, 0.86, 0.3), cf, SCLERA)
		local prev: Vector3? = nil
		for k = 0, 14 do
			local a = k * 0.62 * sx
			local r = 0.03 + k * 0.024
			local p = (cf * CFrame.new(math.cos(a) * r, math.sin(a) * r, -0.15)).Position
			if prev then
				tube(m, prev, p, 0.075, LASH)
			end
			prev = p
		end
	end
	mouthOpen(m, at(0.1, 2.3, -1.05) * CFrame.Angles(0, 0, 0.3), 0.42, 0.34)
	-- lustre e a correntinha
	ell(m, Vector3.new(1.6, 1.0, 1.6), at(0, 1.35, 0), Color3.fromRGB(250, 228, 170), Enum.Material.Glass)
	for k = 0, 5 do
		ballAt(m, 0.1, Vector3.new(0.5, 1.55 - k * 0.17, -0.3), P.Chrome, Enum.Material.Metal)
	end
	ballAt(m, 0.22, Vector3.new(0.5, 0.48, -0.3), P.WoodLight, Enum.Material.Wood)
	-- passarinhos de tontura em volta
	for i = 0, 2 do
		local a = i * 2.1
		local p = Vector3.new(math.cos(a) * 1.5, 4.15, math.sin(a) * 1.5)
		ballAt(m, 0.3, p, P.Egg)
		Kit.wedge(m, Vector3.new(0.06, 0.18, 0.2), CFrame.new(p + Vector3.new(0, 0, -0.2)) * CFrame.Angles(math.rad(90), 0, 0), P.Mango, SP, nc())
	end
	box(m, Vector3.new(0.1, 0.1, 0.1), at(0, 0, 0), P.White).Transparency = 1
end

-- Panela de pressão: alumínio, cabos pretos alinhados, borracha aparecendo e a válvula girando
B.panela = function(m)
	local alu = Color3.fromRGB(198, 202, 208)
	local M = Enum.Material.Metal
	local black = Color3.fromRGB(30, 28, 30)
	cylY(m, 2.4, 3.4, at(0, 1.3, 0), alu, M)
	cylY(m, 0.18, 3.5, at(0, 0.12, 0), Color3.fromRGB(150, 152, 156), M)
	cylY(m, 0.12, 3.52, at(0, 2.48, 0), Color3.fromRGB(40, 36, 38), Enum.Material.Rubber) -- borracha
	cylY(m, 0.2, 3.5, at(0, 2.6, 0), alu, M)
	ell(m, Vector3.new(3.3, 0.85, 3.3), at(0, 2.7, 0), alu, M)
	-- cabos compridos (corpo e tampa, um em cima do outro)
	box(m, Vector3.new(2.3, 0.42, 0.6), at(2.75, 2.2, 0), black, Enum.Material.Plastic)
	box(m, Vector3.new(2.6, 0.42, 0.6), at(2.75, 2.82, 0), black, Enum.Material.Plastic)
	for _, y in { 2.2, 2.82 } do
		ballAt(m, 0.16, Vector3.new(1.9, y + 0.22, 0), alu, M)
	end
	box(m, Vector3.new(1.0, 0.38, 0.62), at(-2.15, 2.2, 0), black, Enum.Material.Plastic)
	-- amassadinho de tanto cair no chão
	ell(m, Vector3.new(0.9, 0.7, 0.2), CFrame.lookAt(Vector3.new(-1.55, 1.0, 0.75), Vector3.new(0, 1.0, 0)), Color3.fromRGB(168, 172, 178), M)
	local valve = Kit.model(m, "Valve")
	local v = cylY(valve, 0.55, 0.62, at(0, 3.3, 0), black, M)
	box(valve, Vector3.new(0.85, 0.16, 0.16), at(0, 3.55, 0), black, M)
	valve.PrimaryPart = v
	-- muito brava
	eyes(m, 1.78, -1.5, 0.62, 0.82, { lid = alu, cover = 0.3, angry = 0.5 })
	blush(m, at(-1.15, 1.2, -1.28) * CFrame.Angles(0, 0.7, 0), 0.6)
	blush(m, at(1.15, 1.2, -1.28) * CFrame.Angles(0, -0.7, 0), 0.6)
	mouthOpen(m, at(0, 0.85, -1.66), 1.0, 0.55, true)
	local steam = box(m, Vector3.new(0.2, 0.2, 0.2), at(0, 3.8, 0), P.White)
	steam.Name = "Steam"
	steam.Transparency = 1
end

-- Orelhão fofoqueiro: concha laranja de fibra, aparelho de ficha e o fone pendurado no fio enrolado
B.orelhao = function(m)
	local shell = Color3.fromRGB(236, 128, 38)
	local inner = Color3.fromRGB(250, 196, 128)
	cylY(m, 2.4, 0.42, at(0, 1.2, 0.8), P.Graphite, Enum.Material.Metal)
	cylY(m, 0.25, 1.6, at(0, 0.12, 0.8), P.Graphite, Enum.Material.Concrete)
	ell(m, Vector3.new(3.4, 4, 3), at(0, 3.6, 0.6), shell, Enum.Material.Plastic)
	ell(m, Vector3.new(2.4, 2.7, 1.4), at(0, 3.15, -0.55), inner, Enum.Material.Plastic)
	Kit.ring(m, at(0, 3.15, -0.95) * CFrame.Angles(0, math.rad(90), 0), 1.22, 0.22, shell, Enum.Material.Plastic, 18)
	-- aparelho
	box(m, Vector3.new(1.1, 1.7, 0.5), at(0, 3.0, -0.95), P.Steel, Enum.Material.Metal)
	box(m, Vector3.new(0.6, 0.2, 0.08), at(0, 3.65, -1.22), P.Ink)
	for ix = -1, 1 do
		for iy = 0, 3 do
			box(m, Vector3.new(0.2, 0.16, 0.08), at(ix * 0.28, 2.45 + iy * 0.25, -1.22), P.White)
		end
	end
	-- fone fora do gancho, pendurado
	box(m, Vector3.new(0.36, 1.4, 0.36), at(1.0, 2.55, -1.45) * CFrame.Angles(0, 0, 0.45), Color3.fromRGB(28, 26, 30), Enum.Material.Plastic)
	for k = 0, 7 do
		ballAt(m, 0.16, Vector3.new(0.42 + k * 0.07 + math.sin(k * 1.8) * 0.05, 2.95 - k * 0.15, -1.3), Color3.fromRGB(28, 26, 30))
	end
	-- olhos na concha, de rabo de olho
	eyes(m, 4.95, -0.28, 0.62, 0.72, { lid = shell, cover = 0.4, angry = -0.1, look = Vector2.new(0.9, 0), tilt = -25 })
	arc(m, at(0.15, 4.4, -0.62) * CFrame.Angles(math.rad(-20), 0, 0.15), 0.55, 0.1, 0.11)
	-- "trim trim"
	for _, sx in { -1, 1 } do
		for k = 0, 1 do
			box(m, Vector3.new(0.1, 0.5 - k * 0.12, 0.1), at(sx * (2.05 + k * 0.32), 5.0 + k * 0.2, 0) * CFrame.Angles(0, 0, sx * -0.5), P.Ink)
		end
	end
end

-- Galinha carijó de botina: pintadinha de preto e branco, olho laranja, botina de couro com elástico
B.galinha = function(m)
	local white = Color3.fromRGB(232, 228, 220)
	local dark = Color3.fromRGB(52, 48, 48)
	ell(m, Vector3.new(2.9, 2.6, 3.6), at(0, 2.3, 0.25) * CFrame.Angles(0.15, 0, 0), white)
	ell(m, Vector3.new(2.3, 2.3, 1.8), at(0, 2.55, -0.95), white)
	ballAt(m, 1.9, Vector3.new(0, 3.95, -1.05), white)
	-- pintas do carijó
	local rr = Random.new(11)
	for _ = 1, 46 do
		local a = rr:NextNumber(0, math.pi * 2)
		local yy = rr:NextNumber(-0.7, 0.8)
		local r = math.sqrt(1 - yy * yy)
		local dir = Vector3.new(math.cos(a) * r, yy, math.sin(a) * r)
		if dir.Z < -0.5 then
			continue
		end
		local p = Vector3.new(0, 2.3, 0.25) + Vector3.new(dir.X * 1.42, dir.Y * 1.27, dir.Z * 1.76)
		ell(m, Vector3.new(0.34, 0.16, 0.1), CFrame.lookAt(p, p + dir) * CFrame.Angles(0, 0, rr:NextNumber(-0.3, 0.3)), dark)
	end
	for k = 0, 9 do
		local a = k * 2.4
		local p = Vector3.new(0, 3.95, -1.05) + Vector3.new(math.cos(a) * 0.9, 0.2 + (k % 3) * 0.12, math.sin(a) * 0.4 + 0.45)
		ell(m, Vector3.new(0.22, 0.12, 0.08), CFrame.lookAt(p, p + (p - Vector3.new(0, 3.95, -1.05))), dark)
	end
	-- crista e barbela
	for i = 0, 3 do
		ballAt(m, 0.62 - i * 0.08, Vector3.new(0, 4.85 + math.sin(i * 0.9) * 0.12, -1.45 + i * 0.32), P.Tomato)
	end
	ell(m, Vector3.new(0.38, 0.7, 0.3), at(0, 3.25, -1.85), P.Tomato)
	-- bico entreaberto
	Kit.wedge(m, Vector3.new(0.48, 0.3, 0.6), at(0, 3.78, -2.12), Color3.fromRGB(236, 176, 60), SP, nc())
	Kit.wedge(m, Vector3.new(0.4, 0.18, 0.4), at(0, 3.55, -2.0) * CFrame.Angles(math.rad(180), 0, 0), Color3.fromRGB(214, 150, 44), SP, nc())
	-- rabo escuro de pena brilhante
	for i = -2, 2 do
		ell(m, Vector3.new(0.35, 1.7 - math.abs(i) * 0.2, 0.7), at(i * 0.25, 3.35, 2.0) * CFrame.Angles(-0.55, 0, i * 0.22), if i % 2 == 0 then Color3.fromRGB(30, 46, 40) else dark)
	end
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.4, 1.5, 2.1), at(sx * 1.45, 2.4, 0.35) * CFrame.Angles(0.1, 0, sx * -0.22), white)
		for k = 0, 2 do
			ell(m, Vector3.new(0.12, 0.16, 1.4 - k * 0.3), at(sx * 1.66, 2.0 + k * 0.35, 0.5) * CFrame.Angles(0.1, 0, sx * -0.22), dark)
		end
	end
	-- olho laranja de galinha, bravo
	eyes(m, 4.12, -1.72, 0.5, 0.62, { lid = white, cover = 0.3, angry = 0.38, iris = Color3.fromRGB(224, 132, 36), yaw = 0.35 })
	-- pernas amarelas e botinas
	local boot = Color3.fromRGB(118, 70, 38)
	for _, sx in { -0.62, 0.62 } do
		tube(m, Vector3.new(sx, 1.35, 0.2), Vector3.new(sx, 0.95, 0.1), 0.25, Color3.fromRGB(236, 176, 60))
		Kit.cyl(m, 0.85, 0.78, at(sx, 0.62, 0.1) * CFrame.Angles(0, 0, math.rad(90)), boot, Enum.Material.Leather, nc())
		ell(m, Vector3.new(0.8, 0.55, 1.3), at(sx, 0.3, -0.25), boot, Enum.Material.Leather)
		box(m, Vector3.new(0.82, 0.14, 1.35), at(sx, 0.07, -0.2), Color3.fromRGB(34, 30, 28), Enum.Material.Rubber)
		box(m, Vector3.new(0.06, 0.6, 0.35), at(sx + (if sx > 0 then 0.39 else -0.39), 0.66, 0.1), Color3.fromRGB(46, 40, 36), Enum.Material.Fabric) -- elástico
	end
end

-- Calhambeque valente: carro antigo creme e preto, farol que é olho, grade que é dente, manivela na frente
B.calhambeque = function(m)
	local paint = Color3.fromRGB(222, 206, 156)
	local black = Color3.fromRGB(32, 30, 32)
	local M = Enum.Material.Metal
	box(m, Vector3.new(2.0, 1.3, 2.0), at(0, 1.75, -1.6), paint)
	box(m, Vector3.new(2.4, 1.9, 2.3), at(0, 2.2, 0.55), paint)
	box(m, Vector3.new(2.7, 0.22, 2.7), at(0, 3.25, 0.45), black, Enum.Material.Fabric)
	box(m, Vector3.new(2.2, 1.2, 1.0), at(0, 1.6, 2.0), paint)
	box(m, Vector3.new(2.06, 1.0, 0.08), at(0, 2.65, -0.62), Color3.fromRGB(150, 196, 210), Enum.Material.Glass)
	for _, sx in { -1, 1 } do
		box(m, Vector3.new(0.08, 0.9, 1.4), at(sx * 1.21, 2.6, 0.55), Color3.fromRGB(150, 196, 210), Enum.Material.Glass)
		box(m, Vector3.new(0.55, 0.12, 2.0), at(sx * 1.3, 0.92, 0.05), black)
		for _, sz in { -1.55, 1.55 } do
			ell(m, Vector3.new(0.75, 1.1, 1.9), at(sx * 1.25, 1.1, sz), black)
			Kit.cyl(m, 0.5, 1.4, at(sx * 1.25, 0.7, sz), black, Enum.Material.Rubber, nc())
			Kit.cyl(m, 0.54, 0.62, at(sx * 1.25, 0.7, sz), paint, SP, nc())
		end
		-- faróis-olhos em cima dos para-lamas
		local hcf = at(sx * 0.82, 2.55, -2.58)
		ell(m, Vector3.new(1.0, 1.0, 0.7), hcf * CFrame.new(0, 0, 0.25), P.Chrome, M)
		Kit.ring(m, hcf * CFrame.Angles(0, math.rad(90), 0), 0.46, 0.13, P.Chrome, M, 14)
		eye(m, hcf * CFrame.Angles(0, sx * -0.12, 0), 0.78, sx, { lid = paint, cover = 0.28, angry = 0.25 })
		tube(m, Vector3.new(sx * 0.82, 2.2, -2.4), Vector3.new(sx * 0.82, 1.9, -2.2), 0.16, P.Chrome, M)
	end
	-- grade = boca de dentes
	box(m, Vector3.new(1.4, 1.15, 0.14), at(0, 1.75, -2.62), P.Chrome, M)
	box(m, Vector3.new(1.18, 0.9, 0.1), at(0, 1.75, -2.66), LASH)
	for k = -2, 2 do
		box(m, Vector3.new(0.1, 0.84, 0.08), at(k * 0.22, 1.75, -2.7), P.Chrome, M)
	end
	ballAt(m, 0.32, Vector3.new(0, 2.5, -2.45), P.Gold, M) -- tampinha do radiador
	-- manivela de pegar no tranco
	tube(m, Vector3.new(0, 1.05, -2.62), Vector3.new(0, 1.05, -3.0), 0.12, P.Chrome, M)
	tube(m, Vector3.new(0, 1.05, -3.0), Vector3.new(0.4, 0.75, -3.0), 0.12, P.Chrome, M)
	tube(m, Vector3.new(0.4, 0.75, -3.0), Vector3.new(0.4, 0.75, -3.25), 0.16, P.Tomato)
	-- buzina fom-fom e estepe
	ballAt(m, 0.45, Vector3.new(1.45, 2.15, -0.5), P.Tomato, Enum.Material.Rubber)
	tube(m, Vector3.new(1.42, 2.15, -0.7), Vector3.new(1.42, 2.25, -1.4), 0.2, P.Gold, M)
	Kit.cyl(m, 0.4, 1.35, at(0, 1.75, 2.62) * CFrame.Angles(0, math.rad(90), 0), black, Enum.Material.Rubber, nc())
	-- fumacinha do escapamento
	ballAt(m, 0.6, Vector3.new(0.8, 0.9, 2.9), P.Paper)
	ballAt(m, 0.45, Vector3.new(1.1, 1.3, 3.3), P.Paper)
end

-- Capivara de óculos: sentada, focinho quadradão, óculos escorregando no nariz, laranja na cabeça
B.capivara = function(m)
	local fur = Color3.fromRGB(148, 102, 66)
	local furDark = Color3.fromRGB(112, 76, 50)
	local nose = Color3.fromRGB(58, 40, 32)
	local F = Enum.Material.Fabric
	ell(m, Vector3.new(3.2, 3.0, 3.8), at(0, 1.8, 0.5) * CFrame.Angles(-0.2, 0, 0), fur, F)
	ell(m, Vector3.new(2.2, 2.0, 1.2), at(0, 1.9, -1.1), Color3.fromRGB(172, 128, 88), F)
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(1.1, 1.4, 1.9), at(sx * 1.35, 0.9, 0.9), fur, F)
		ell(m, Vector3.new(0.7, 0.4, 1.0), at(sx * 1.35, 0.2, 0.2), furDark, F)
		tube(m, Vector3.new(sx * 0.7, 1.6, -1.2), Vector3.new(sx * 0.75, 0.3, -1.45), 0.55, fur, F)
		ell(m, Vector3.new(0.6, 0.3, 0.75), at(sx * 0.75, 0.15, -1.55), furDark, F)
		ell(m, Vector3.new(0.4, 0.45, 0.25), at(sx * 0.8, 4.5, -0.4) * CFrame.Angles(0, 0, sx * -0.3), furDark, F)
	end
	-- cabeça e focinho quadradão
	ell(m, Vector3.new(2.2, 2.0, 3.0), at(0, 3.6, -1.2) * CFrame.Angles(0.15, 0, 0), fur, F)
	ell(m, Vector3.new(2.0, 1.55, 1.7), at(0, 3.25, -2.5), fur, F)
	ell(m, Vector3.new(1.8, 1.4, 1.2), at(0, 3.3, -2.85), fur, F)
	ell(m, Vector3.new(1.25, 0.45, 0.55), at(0, 3.72, -3.15), furDark, F)
	for _, sx in { -0.3, 0.3 } do
		ell(m, Vector3.new(0.14, 0.3, 0.1), at(sx, 3.6, -3.42) * CFrame.Angles(0, 0, sx * 1.2), nose)
	end
	box(m, Vector3.new(0.06, 0.4, 0.06), at(0, 3.15, -3.44), nose)
	arc(m, at(0, 2.92, -3.38), 0.7, 0.07, 0.08, nose)
	-- capim no canto da boca
	tube(m, Vector3.new(0.35, 2.95, -3.0), Vector3.new(1.3, 2.75, -3.45), 0.07, Color3.fromRGB(176, 186, 90))
	-- olhos calmos por cima dos óculos
	eyes(m, 4.25, -2.2, 0.6, 0.55, { lid = fur, cover = 0.48, look = Vector2.new(0, 0.2) })
	for _, sx in { -1, 1 } do
		local g = at(sx * 0.5, 3.88, -3.05) * CFrame.Angles(math.rad(-15), sx * -0.1, 0)
		ell(m, Vector3.new(0.78, 0.72, 0.08), g, Color3.fromRGB(26, 30, 34), Enum.Material.Glass)
		Kit.ring(m, g * CFrame.Angles(0, math.rad(90), 0), 0.39, 0.08, P.Gold, Enum.Material.Metal, 14)
		tube(m, (g * CFrame.new(sx * 0.4, 0, 0)).Position, Vector3.new(sx * 0.95, 4.1, -1.6), 0.06, P.Gold, Enum.Material.Metal)
	end
	box(m, Vector3.new(0.25, 0.06, 0.06), at(0, 3.95, -3.1), P.Gold, Enum.Material.Metal)
	-- laranja na cabeça
	ballAt(m, 1.0, Vector3.new(0, 4.8, -1.05), P.Mango)
	ell(m, Vector3.new(0.45, 0.12, 0.25), at(0.12, 5.32, -1.05) * CFrame.Angles(0, 0.4, 0.2), P.Leaf)
end

-- Tucano DJ: bico laranja de ponta preta, pele azul em volta do olho, fone e toca-discos girando
B.tucano = function(m)
	local black = Color3.fromRGB(24, 22, 26)
	local bill = Color3.fromRGB(240, 128, 32)
	ell(m, Vector3.new(2.4, 3.0, 2.4), at(0, 2.1, 0.3), black)
	ell(m, Vector3.new(1.7, 1.6, 0.8), at(0, 3.0, -0.75), Color3.fromRGB(250, 236, 186))
	ell(m, Vector3.new(1.4, 0.4, 0.5), at(0, 2.05, -0.8), Color3.fromRGB(200, 40, 40)) -- faixa vermelha embaixo
	ballAt(m, 1.9, Vector3.new(0, 4.0, 0), black)
	-- bico
	ell(m, Vector3.new(0.95, 1.1, 3.0), at(0, 3.85, -2.05) * CFrame.Angles(0.14, 0, 0), bill)
	ell(m, Vector3.new(0.8, 0.45, 2.4), at(0, 3.42, -1.95) * CFrame.Angles(0.06, 0, 0), Color3.fromRGB(214, 104, 24))
	ell(m, Vector3.new(0.7, 0.85, 1.1), at(0, 3.55, -3.2) * CFrame.Angles(0.35, 0, 0), Color3.fromRGB(120, 54, 20))
	ell(m, Vector3.new(0.5, 0.65, 0.8), at(0, 3.4, -3.55) * CFrame.Angles(0.45, 0, 0), black)
	box(m, Vector3.new(0.9, 0.08, 1.6), at(0, 3.62, -2.0) * CFrame.Angles(0.08, 0, 0), Color3.fromRGB(150, 60, 20))
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.2, 0.95, 0.95), at(sx * 0.86, 4.15, -0.45), Color3.fromRGB(70, 128, 210))
		ell(m, Vector3.new(0.4, 1.6, 2.2), at(sx * 1.2, 2.2, 0.4) * CFrame.Angles(0.15, 0, sx * -0.15), black)
		ell(m, Vector3.new(0.5, 0.3, 0.9), at(sx * 0.5, 0.45, -0.1), Color3.fromRGB(90, 110, 150))
		cylY(m, 0.42, 1, at(sx * 1.05, 4.0, 0.2) * CFrame.Angles(0, 0, math.rad(90)), P.Graphite)
		Kit.ring(m, at(sx * 1.27, 4.0, 0.2), 0.42, 0.1, P.Tomato, SP, 12)
	end
	eyes(m, 4.18, -0.5, 0.88, 0.52, { lid = black, cover = 0.38, yaw = 0.9, iris = Color3.fromRGB(60, 110, 180) })
	ell(m, Vector3.new(0.45, 1.8, 0.7), at(0, 1.2, 1.5) * CFrame.Angles(-0.5, 0, 0), black)
	-- arco do fone
	local prev = Vector3.new(-1.05, 4.2, 0.2)
	for k = 1, 6 do
		local a = k / 6 * math.pi
		local p = Vector3.new(-math.cos(a) * 1.05, 4.2 + math.sin(a) * 1.05, 0.2)
		tube(m, prev, p, 0.2, P.Tomato)
		prev = p
	end
	-- toca-discos na frente (o disco gira: modelo "Blades")
	box(m, Vector3.new(2.3, 0.5, 1.7), at(0, 0.25, -2.4), Color3.fromRGB(150, 98, 56), Enum.Material.Wood)
	box(m, Vector3.new(2.2, 0.06, 1.6), at(0, 0.52, -2.4), P.Graphite)
	local deck = Kit.model(m, "Blades")
	local disc = cylY(deck, 0.06, 1.4, at(-0.3, 0.6, -2.4), Color3.fromRGB(16, 16, 18))
	cylY(deck, 0.07, 0.5, at(-0.3, 0.61, -2.4), P.Tomato)
	box(deck, Vector3.new(0.12, 0.08, 0.5), at(-0.3, 0.64, -2.85), P.Egg)
	deck.PrimaryPart = disc
	tube(m, Vector3.new(0.75, 0.7, -1.85), Vector3.new(0.1, 0.68, -2.55), 0.07, P.Chrome, Enum.Material.Metal)
end

-- Saci de pijama: pijama listrado, uma pantufa só, perna da calça dobrada com alfinete, gorro caído
B.saci = function(m)
	local skin = Color3.fromRGB(96, 60, 42)
	local pj = Color3.fromRGB(72, 120, 186)
	local F = Enum.Material.Fabric
	tube(m, Vector3.new(0, 0.7, 0), Vector3.new(0, 2.2, 0), 0.85, pj, F)
	ell(m, Vector3.new(1.1, 0.75, 1.7), at(0, 0.36, -0.2), Color3.fromRGB(236, 160, 176), F)
	ballAt(m, 0.45, Vector3.new(0, 0.72, -0.95), P.White, F)
	for _, sx in { -1, 1 } do
		ballAt(m, 0.22, Vector3.new(sx * 0.25, 0.75, -0.95), LASH)
	end
	-- a outra perna da calça, dobrada e presa com alfinete
	ell(m, Vector3.new(0.8, 0.7, 0.8), at(0.75, 2.05, -0.05), pj, F)
	tube(m, Vector3.new(0.55, 2.0, -0.42), Vector3.new(0.95, 2.0, -0.42), 0.05, P.Chrome, Enum.Material.Metal)
	-- blusa listrada
	cylY(m, 2.1, 2.0, at(0, 3.1, 0), pj, F)
	ell(m, Vector3.new(2.0, 0.8, 2.0), at(0, 2.1, 0), pj, F)
	for i = 0, 3 do
		cylY(m, 0.16, 2.04, at(0, 2.3 + i * 0.5, 0), P.White, F)
	end
	for k = 0, 2 do
		ballAt(m, 0.16, Vector3.new(0, 3.7 - k * 0.5, -1.02), P.White)
	end
	-- um braço acenando, o outro segurando o travesseiro
	tube(m, Vector3.new(-1, 3.8, 0), Vector3.new(-1.75, 4.85, -0.3), 0.48, pj, F)
	mitten(m, Vector3.new(-1.82, 5.0, -0.3), 0.55, skin)
	tube(m, Vector3.new(1, 3.7, 0), Vector3.new(1.35, 2.85, -0.5), 0.48, pj, F)
	ell(m, Vector3.new(1.0, 1.6, 0.7), at(1.55, 3.05, -0.1) * CFrame.Angles(0, 0, -0.25), P.White, F)
	mitten(m, Vector3.new(1.35, 2.7, -0.6), 0.5, skin)
	-- cabeça
	ballAt(m, 2, Vector3.new(0, 5.0, 0), skin)
	for _, sx in { -1, 1 } do
		ballAt(m, 0.45, Vector3.new(sx * 1.0, 5.0, 0.05), skin)
	end
	eyes(m, 5.15, -0.82, 0.38, 0.58, { lid = skin, cover = 0.18, angry = -0.05, look = Vector2.new(0.5, 0.1) })
	arc(m, at(0, 4.5, -0.92), 0.62, 0.14, 0.1)
	-- gorro caído com pompom
	ell(m, Vector3.new(2.1, 1.1, 2.1), at(0, 5.85, 0.08), Color3.fromRGB(194, 40, 38), F)
	cylY(m, 0.3, 2.06, at(0, 5.42, 0.08), Color3.fromRGB(170, 32, 32), F)
	local pts = { Vector3.new(0, 6.2, 0.1), Vector3.new(0.1, 6.95, 0.35), Vector3.new(0.45, 7.45, 0.75), Vector3.new(0.95, 7.4, 1.1), Vector3.new(1.25, 6.95, 1.25) }
	for k = 1, #pts - 1 do
		tube(m, pts[k], pts[k + 1], 1.0 - k * 0.17, Color3.fromRGB(194, 40, 38), F)
		ballAt(m, 1.0 - k * 0.17, pts[k + 1], Color3.fromRGB(194, 40, 38), F)
	end
	ballAt(m, 0.55, Vector3.new(1.3, 6.7, 1.3), P.White, F)
	-- redemoinho em volta (o cliente gira)
	local swirl = Kit.model(m, "Swirl")
	local core = ballAt(swirl, 0.1, Vector3.new(0, 1.2, 0), P.White)
	core.Transparency = 1
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		ell(swirl, Vector3.new(0.9, 0.12, 0.3), at(math.cos(a) * 1.6, 0.6 + i * 0.25, math.sin(a) * 1.6) * CFrame.Angles(0, -a, 0.3), P.White).Transparency = 0.45
	end
	swirl.PrimaryPart = core
end

-- Boto cor-de-rosa de boné virado: testa redonda, bico fino comprido, sentado no rabo
B.boto = function(m)
	local pink = Color3.fromRGB(238, 156, 172)
	local belly = Color3.fromRGB(250, 208, 212)
	ell(m, Vector3.new(2.5, 3.6, 2.4), at(0, 2.2, 0.35) * CFrame.Angles(-0.2, 0, 0), pink)
	ell(m, Vector3.new(1.8, 2.6, 1.0), at(0, 2.2, -0.6) * CFrame.Angles(-0.2, 0, 0), belly)
	ballAt(m, 2.15, Vector3.new(0, 4.1, -0.4), pink)
	ell(m, Vector3.new(1.4, 1.1, 0.9), at(0, 4.35, -1.1), pink) -- testa (melão)
	ell(m, Vector3.new(0.62, 0.52, 2.3), at(0, 3.72, -2.1) * CFrame.Angles(0.12, 0, 0), pink:Lerp(P.Tomato, 0.12))
	arc(m, at(0, 3.62, -1.35) * CFrame.Angles(math.rad(-10), 0, 0), 0.7, 0.12, 0.08)
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(1.6, 0.3, 0.95), at(sx * 1.4, 2.2, -0.35) * CFrame.Angles(0, sx * 0.4, sx * -0.6), pink)
	end
	-- rabo enrolado na frente, nadadeira no chão
	ell(m, Vector3.new(1.4, 0.9, 2.4), at(0.2, 0.5, -0.6) * CFrame.Angles(0, 0.3, 0), pink)
	ell(m, Vector3.new(2.3, 0.28, 1.0), at(0.75, 0.3, -1.85) * CFrame.Angles(0, 0.45, 0), pink)
	-- olhar charmoso
	eyes(m, 4.2, -1.3, 0.52, 0.6, { lid = pink, cover = 0.38, angry = -0.22, look = Vector2.new(0.4, 0) })
	-- boné virado para trás
	ell(m, Vector3.new(2.15, 0.95, 2.15), at(0, 4.95, -0.35), Color3.fromRGB(200, 44, 40), Enum.Material.Fabric)
	box(m, Vector3.new(1.4, 0.12, 1.2), at(0, 4.68, 0.85) * CFrame.Angles(-0.22, 0, 0), Color3.fromRGB(200, 44, 40), Enum.Material.Fabric)
	ballAt(m, 0.28, Vector3.new(0, 5.42, -0.35), P.White)
	-- colar de conchinhas
	for i = 0, 6 do
		local a = math.rad(-60 + i * 20)
		ell(m, Vector3.new(0.28, 0.24, 0.14), at(math.sin(a) * 1.05, 3.05, -0.4 - math.cos(a) * 0.95), P.Paper)
	end
end

-- Caixa-d'água de polietileno com tampa cônica, desconfiada (uma sobrancelha lá em cima) e o "ladrão" pingando
B.caixadagua = function(m)
	local tank = Color3.fromRGB(44, 116, 178)
	local rib = Color3.fromRGB(36, 98, 156)
	local PL = Enum.Material.Plastic
	cylY(m, 3.0, 3.8, at(0, 2.3, 0), tank, PL)
	for _, y in { 1.05, 2.3, 3.55 } do
		cylY(m, 0.14, 3.88, at(0, y, 0), rib, PL)
	end
	for k = 0, 3 do
		cylY(m, 0.3, 3.9 - k * 0.85, at(0, 3.95 + k * 0.24, 0), tank:Lerp(P.White, 0.06), PL)
	end
	cylY(m, 0.35, 1.1, at(0, 4.95, 0), rib, PL)
	-- tábuas e tijolo embaixo
	for _, sx in { -1, 1 } do
		box(m, Vector3.new(0.9, 0.55, 1.9), at(sx * 1.1, 0.28, 0), P.Tile, Enum.Material.Brick)
	end
	box(m, Vector3.new(3.6, 0.2, 0.7), at(0, 0.68, -0.6), P.WoodLight, Enum.Material.Wood)
	box(m, Vector3.new(3.6, 0.2, 0.7), at(0, 0.68, 0.6), P.WoodLight, Enum.Material.Wood)
	-- cara desconfiada
	eyes(m, 2.8, -1.68, 0.7, 0.88, { lid = tank, cover = 0.42, look = Vector2.new(-0.3, 0) }, { lid = tank, cover = 0.08, angry = -0.28, look = Vector2.new(-0.3, 0) })
	arc(m, at(0.2, 1.75, -1.92) * CFrame.Angles(0, 0, 0.18), 0.85, 0.12, 0.13)
	-- o "ladrão" (cano de sobra) pingando
	tube(m, Vector3.new(1.6, 3.2, -0.6), Vector3.new(2.3, 3.2, -0.6), 0.3, P.White, PL)
	tube(m, Vector3.new(2.3, 3.2, -0.6), Vector3.new(2.3, 2.6, -0.6), 0.3, P.White, PL)
	for k = 0, 2 do
		ell(m, Vector3.new(0.22, 0.32, 0.22), at(2.3, 2.25 - k * 0.55, -0.6), P.Water, Enum.Material.Glass)
	end
end

-- Mula sem cabeça: corpo de mula, pescoço que termina em fogo, manta de chita, ferradura dourada
B.mula = function(m)
	local coat = Color3.fromRGB(62, 46, 40)
	local hoof = Color3.fromRGB(30, 26, 24)
	ell(m, Vector3.new(2.4, 2.3, 4.4), at(0, 3.0, 0.2), coat)
	ell(m, Vector3.new(2.1, 2.2, 1.8), at(0, 3.15, -1.55), coat)
	ell(m, Vector3.new(2.3, 2.2, 1.8), at(0, 3.1, 1.75), coat)
	ell(m, Vector3.new(1.6, 1.0, 3.0), at(0, 2.2, 0.2), Color3.fromRGB(92, 70, 60))
	-- pescoço que acaba em fogo
	tube(m, Vector3.new(0, 3.6, -1.8), Vector3.new(0, 4.7, -2.45), 1.15, coat)
	cylY(m, 0.2, 1.15, at(0, 4.78, -2.5) * CFrame.Angles(-0.55, 0, 0), Color3.fromRGB(40, 24, 20))
	local fire = ell(m, Vector3.new(1.3, 1.5, 1.3), at(0, 5.15, -2.6), P.Tomato, Enum.Material.Neon)
	fire.Name = "Fire"
	fire.Transparency = 0.15
	ell(m, Vector3.new(0.8, 1.6, 0.8), at(0.05, 5.75, -2.6), P.Mango, Enum.Material.Neon).Transparency = 0.2
	ell(m, Vector3.new(0.4, 0.9, 0.4), at(-0.1, 6.25, -2.55), P.Egg, Enum.Material.Neon).Transparency = 0.25
	ell(m, Vector3.new(0.45, 1, 0.45), at(0.45, 5.55, -2.4) * CFrame.Angles(0, 0, -0.4), P.Mango, Enum.Material.Neon).Transparency = 0.25
	for i = 0, 3 do
		ell(m, Vector3.new(0.3, 0.9, 0.5), at(0, 4.3 - i * 0.22, -1.25 + i * 0.5) * CFrame.Angles(-0.4, 0, 0), P.Mango, Enum.Material.Neon)
	end
	-- manta de chita
	local chita = Color3.fromRGB(196, 50, 48)
	for _, sx in { -1, 1 } do
		box(m, Vector3.new(0.08, 1.3, 1.8), at(sx * 1.2, 3.25, 0.2) * CFrame.Angles(0, 0, sx * 0.2), chita, Enum.Material.Fabric)
		for k = 0, 3 do
			local p = Vector3.new(sx * 1.26, 3.0 + (k % 2) * 0.55, -0.4 + k * 0.42)
			ballAt(m, 0.28, p, P.Egg)
			ballAt(m, 0.12, p + Vector3.new(sx * 0.1, 0, 0), Color3.fromRGB(40, 90, 170))
		end
	end
	box(m, Vector3.new(2.2, 0.08, 1.8), at(0, 4.12, 0.2), chita, Enum.Material.Fabric)
	-- pernas com joelho, casco e ferradura
	for _, sx in { -0.72, 0.72 } do
		for _, sz in { -1.3, 1.5 } do
			ell(m, Vector3.new(0.9, 1.4, 1.0), at(sx, 2.3, sz), coat)
			tube(m, Vector3.new(sx, 1.8, sz), Vector3.new(sx, 0.45, sz - 0.05), 0.45, coat)
			cylY(m, 0.4, 0.6, at(sx, 0.25, sz - 0.05), hoof)
			cylY(m, 0.1, 0.66, at(sx, 0.04, sz - 0.05), P.Gold, Enum.Material.Metal)
		end
	end
	-- rabo de fogo
	tube(m, Vector3.new(0, 3.4, 2.5), Vector3.new(0, 2.6, 3.2), 0.42, P.Mango, Enum.Material.Neon)
	ell(m, Vector3.new(0.5, 0.9, 0.5), at(0, 2.2, 3.35), P.Tomato, Enum.Material.Neon).Transparency = 0.2
	-- gravatinha borboleta no pescoço
	ell(m, Vector3.new(0.6, 0.42, 0.2), at(-0.3, 3.95, -2.25), P.Lilac)
	ell(m, Vector3.new(0.6, 0.42, 0.2), at(0.3, 3.95, -2.25), P.Lilac)
	ballAt(m, 0.25, Vector3.new(0, 3.95, -2.3), P.Pink)
end

-- Curupira bebê: cabeção, cabelo de fogo, saia de folha, pés virados para trás e uma mudinha na mão
B.curupira = function(m)
	local skin = Color3.fromRGB(168, 108, 72)
	local leaf = P.Leaf
	for _, sx in { -0.42, 0.42 } do
		tube(m, Vector3.new(sx, 0.4, 0), Vector3.new(sx, 1.6, 0), 0.55, skin)
		ell(m, Vector3.new(0.68, 0.45, 1.25), at(sx, 0.24, 0.42), skin)
		for k = -1, 1 do
			ballAt(m, 0.18, Vector3.new(sx + k * 0.17, 0.2, 1.02), skin:Lerp(P.Pink, 0.2))
		end
	end
	ell(m, Vector3.new(1.6, 1.7, 1.35), at(0, 2.3, 0), skin)
	for i = 0, 10 do
		local a = i / 11 * math.pi * 2
		ell(m, Vector3.new(0.55, 0.95, 0.16), at(math.cos(a) * 0.78, 1.65, math.sin(a) * 0.68) * CFrame.Angles(0, -a + math.pi / 2, 0.18), if i % 2 == 0 then leaf else P.LeafDeep)
	end
	tube(m, Vector3.new(-0.6, 2.4, 0.5), Vector3.new(0.6, 3.0, -0.55), 0.14, P.LeafDeep) -- alça de cipó
	-- braço com a mudinha num vasinho de barro
	tube(m, Vector3.new(-0.75, 2.6, 0), Vector3.new(-1.2, 2.0, -0.55), 0.4, skin)
	cylY(m, 0.55, 0.6, at(-1.2, 1.75, -0.75), P.Tile, Enum.Material.Brick)
	tube(m, Vector3.new(-1.2, 2.0, -0.75), Vector3.new(-1.2, 2.6, -0.75), 0.06, P.LeafDeep)
	ell(m, Vector3.new(0.4, 0.12, 0.25), at(-1.05, 2.55, -0.75) * CFrame.Angles(0, 0, 0.5), leaf)
	ell(m, Vector3.new(0.4, 0.12, 0.25), at(-1.35, 2.45, -0.75) * CFrame.Angles(0, 0, -0.5), leaf)
	mitten(m, Vector3.new(-1.2, 2.0, -0.55), 0.42, skin)
	tube(m, Vector3.new(0.75, 2.6, 0), Vector3.new(1.5, 3.3, -0.2), 0.4, skin)
	mitten(m, Vector3.new(1.55, 3.4, -0.2), 0.45, skin)
	-- cabeção
	ballAt(m, 2.4, Vector3.new(0, 3.95, 0), skin)
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.3, 0.55, 0.4), at(sx * 1.2, 3.95, 0.05), skin)
	end
	eyes(m, 4.0, -0.98, 0.48, 0.72, { lid = skin, cover = 0.12, look = Vector2.new(0, 0.1) })
	mouthOpen(m, at(0, 3.38, -1.08), 0.5, 0.32)
	blush(m, at(-0.75, 3.55, -0.9) * CFrame.Angles(0, 0.6, 0), 0.45)
	blush(m, at(0.75, 3.55, -0.9) * CFrame.Angles(0, -0.6, 0), 0.45)
	-- cabelo de fogo
	local hair = Kit.model(m, "Hair")
	local h0 = ballAt(hair, 1.8, Vector3.new(0, 5.0, 0.3), P.Mango, Enum.Material.Neon)
	for i = 0, 6 do
		local a = i / 7 * math.pi * 2
		ell(hair, Vector3.new(0.5, 1.4, 0.5), at(math.cos(a) * 0.75, 5.5, math.sin(a) * 0.75 + 0.3) * CFrame.Angles(math.sin(a) * 0.4, 0, -math.cos(a) * 0.4), if i % 2 == 0 then P.Tomato else P.Egg, Enum.Material.Neon)
	end
	hair.PrimaryPart = h0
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

function TrecoModels.build(id: string): Model
	local m = Instance.new("Model")
	m.Name = id
	local builder = B[id]
	if builder then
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
function TrecoModels.publishTemplates(ids: { string })
	local old = ReplicatedStorage:FindFirstChild("Moldes")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "Moldes"
	for _, id in ids do
		local t = TrecoModels.build(id)
		t.Parent = folder
	end
	for _, r in Config.Eggs.Rarities do
		local e = TrecoModels.egg(r.id)
		e.Name = "Ovo_" .. r.id
		e.Parent = folder
	end
	folder.Parent = ReplicatedStorage
end

return TrecoModels

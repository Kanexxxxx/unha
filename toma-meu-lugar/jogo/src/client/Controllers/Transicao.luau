--!strict
-- A passagem de cada porta: um teatrinho por região. Fecha a tela, espera do outro lado e abre.
--   quintal casca de ovo · feira toldo que desce · mata folhas com olhos no escuro · igarapé água que sobe
--   serra nuvens e raio · freezer porta de geladeira · panelão tampa que cai · sertão varal de cordel
--   milharal palha que estoura em pipoca
-- Cada cena é uma função de k (0 aberta, 1 fechada) e do tempo: dá para fotografar qualquer instante.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)

local C = Config.Colors
local Q = Formas.portal
local Transicao = {}

type Set = (k: number, t: number, out: boolean) -> ()
type Scene = { root: Frame, set: Set, close: number, open: number }

local screen: Ui.Screen
local WHITE = Color3.new(1, 1, 1)

------------------------------------------------------------------ curvas
local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function part(k: number, a: number, b: number): number -- fatia de k entre a e b, de 0 a 1
	return clamp01((k - a) / (b - a))
end
local function soft(x: number): number
	return x * x * (3 - 2 * x)
end
local function outBack(x: number): number
	local u = x - 1
	return 1 + 2.2 * u * u * u + 1.2 * u * u
end
local function bounce(x: number): number -- cai e quica
	if x < 0.62 then
		return (x / 0.62) ^ 2
	elseif x < 0.86 then
		local u = (x - 0.74) / 0.12
		return 1 - 0.07 * (1 - u * u)
	end
	local u = (x - 0.93) / 0.07
	return 1 - 0.018 * (1 - u * u)
end

------------------------------------------------------------------ peças. Medidas em alturas de tela; x de 0 a 1 na largura
local function aspect(): number
	local s = screen.root.AbsoluteSize
	return if s.Y > 0 then math.max(1, s.X / s.Y) else 1.8
end

local function pic(parent: Instance, key: string, z: number, rect: { number }?): ImageLabel
	return Ui.new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = Q[key] or Formas.get(key),
		ImageRectOffset = if rect then Vector2.new(rect[1], rect[2]) else Vector2.zero,
		ImageRectSize = if rect then Vector2.new(rect[3], rect[4]) else Vector2.zero,
		ScaleType = Enum.ScaleType.Stretch,
		ZIndex = z,
		Parent = parent,
	})
end

local function put(l: GuiObject, x: number, y: number, w: number, h: number, rot: number?)
	l.Position = UDim2.fromScale(x, y)
	l.Size = UDim2.fromScale(w / aspect(), h)
	l.Rotation = rot or 0
end

local function back(parent: Instance, a: Color3, b: Color3): Frame
	local f: Frame = Ui.new("Frame", { Size = UDim2.fromScale(1.1, 1.1), Position = UDim2.fromScale(-0.05, -0.05), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1, Parent = parent })
	Ui.gradient(f, a, b, 90)
	return f
end

type Words = { title: TextLabel, blurb: TextLabel, move: (x: number, y: number, w: number, h: number, rot: number) -> () }
local function words(parent: Instance, title: string, blurb: string, color: Color3, stroke: Color3?, hand: boolean?): Words
	local a = Ui.label(parent, { AnchorPoint = Vector2.new(0.5, 0.5), Text = title, Font = if hand then Ui.Hand else Ui.Display, TextScaled = true, TextWrapped = false, TextColor3 = color, ZIndex = 40 })
	local b = Ui.label(parent, { AnchorPoint = Vector2.new(0.5, 0.5), Text = blurb, Font = if hand then Ui.Hand else Ui.BodyBold, TextScaled = true, TextWrapped = false, TextColor3 = color, ZIndex = 40 })
	if stroke then
		Ui.textStroke(a, stroke, 4)
		Ui.textStroke(b, stroke, 2.5)
	end
	return {
		title = a,
		blurb = b,
		move = function(x: number, y: number, w: number, h: number, rot: number)
			local r = math.rad(rot)
			put(a, x, y, w, h, rot)
			local d = h * 0.82
			put(b, x - math.sin(r) * d / aspect(), y + math.cos(r) * d, w, h * 0.42, rot)
		end,
	}
end

------------------------------------------------------------------ as cenas
local S: { [string]: (root: Frame, title: string, blurb: string) -> (Set, number, number) } = {}

function S.quintal(root: Frame, title: string, blurb: string): (Set, number, number)
	local top = pic(root, "", 3)
	top.Image = Formas.icon("casca_cima")
	local low = pic(root, "", 2)
	low.Image = Formas.icon("casca_baixo")
	local tw = words(root, title, blurb, C.TomatoDeep, C.Cream)
	return function(k: number, t: number, out: boolean)
		local e = if out then k ^ 3 else k * k
		local shakeIt = if out and k > 0.86 then math.sin(t * 90) * 0.006 else 0
		local a = aspect()
		put(top, 0.5 + shakeIt, -0.42 + 0.71 * e, a * 1.08, 0.624, if out then (1 - k) * -4 else 0)
		put(low, 0.5 - shakeIt, 1.42 - 0.71 * e, a * 1.08, 0.62, if out then (1 - k) * 4 else 0)
		tw.move(0.5, -0.5 + 0.78 * e, 1.5, 0.15, 0)
		tw.blurb.TextTransparency = 1 - part(e, 0.8, 1)
	end, 0.42, 0.62
end

function S.feira(root: Frame, title: string, blurb: string): (Set, number, number)
	local lona = pic(root, "toldo", 5)
	local bg = back(root, C.TomatoDeep, C.TomatoDeep)
	local fruit: { ImageLabel } = {}
	for i = 1, 6 do
		fruit[i] = pic(root, "frutas", 12, { ((i - 1) % 4) * 256, 0, 256, 256 })
	end
	local tw = words(root, title, blurb, C.Cream)
	return function(k: number, t: number, out: boolean)
		local e = if out then soft(k) else bounce(k)
		local s = math.max(aspect() * 1.03 / 1024, 1.2 / 660)
		local h = 660 * s
		local cy = 0.46 - 0.43 * h + h / 2 -- a placa verde fica no meio da tela
		local lift = -(1 - e) * (cy + h / 2 + 0.06)
		put(lona, 0.5, cy + lift, 1024 * s, h, 0)
		bg.BackgroundTransparency = if e > 0.995 then 0 else 1
		local px = 0.5 + (506 - 512) * s / aspect()
		tw.move(px, 0.43 + lift, 560 * s, 84 * s, 0)
		for i, f in fruit do
			-- rolam pela beirada enquanto a pessoa espera; na abertura pulam para fora
			local u = ((t * 0.34 + i / 6) % 1.0) * 1.3 - 0.15
			local fall = if out then (1 - k) ^ 2 * 2.2 - (1 - k) * 0.7 else (1 - e) * 1.4
			put(f, u, 0.89 + fall - math.abs(math.sin(t * 5 + i)) * 0.02, 0.17, 0.17, (t * 0.34 * aspect() / 0.53) * 360 + i * 60)
			f.Visible = k > 0.02
		end
	end, 0.62, 0.55
end

local FOLHAS: { { number } } = { -- x, y, para onde aponta (graus), tamanho
	{ 0.02, 0.5, 0, 1.0 }, { 0.98, 0.5, 180, 1.0 }, { 0.12, 0.02, 48, 0.95 }, { 0.88, 0.02, 132, 0.95 }, { 0.12, 0.98, -48, 0.95 }, { 0.88, 0.98, -132, 0.95 },
	{ 0.34, -0.06, 78, 0.8 }, { 0.66, -0.06, 102, 0.8 }, { 0.32, 1.06, -78, 0.8 }, { 0.68, 1.06, -102, 0.8 }, { 0.5, -0.12, 90, 0.72 }, { 0.5, 1.12, -90, 0.72 },
}
local OLHOS: { { number } } = { { 0.3, 0.35, 0.17 }, { 0.71, 0.33, 0.13 }, { 0.28, 0.69, 0.12 }, { 0.72, 0.7, 0.18 } }
function S.mata(root: Frame, title: string, blurb: string): (Set, number, number)
	local bg = back(root, Color3.fromRGB(10, 34, 28), Color3.fromRGB(4, 16, 18))
	local leaves: { ImageLabel } = {}
	for i in FOLHAS do
		leaves[i] = pic(root, "folhona", 4 + (i * 5) % 12)
		leaves[i].ImageColor3 = WHITE:Lerp(Color3.fromRGB(150, 190, 170), (i % 4) * 0.22)
	end
	local eyes: { ImageLabel } = {}
	for i in OLHOS do
		eyes[i] = pic(root, "olhos", 3, { (i - 1) * 256, 0, 256, 128 })
	end
	local tw = words(root, title, blurb, Color3.fromRGB(226, 244, 170), Color3.fromRGB(8, 26, 22))
	return function(k: number, t: number, out: boolean)
		bg.BackgroundTransparency = 1 - part(k, 0.45, 0.95)
		for i, f in FOLHAS do
			local e = outBack(part(k, (i % 5) * 0.08, 0.62 + (i % 5) * 0.09))
			local a = math.rad(f[3])
			local away = (1 - e) * 1.5
			local sway = math.sin(t * 1.4 + i * 1.7) * 3 + (if out then (1 - e) * 26 * (if i % 2 == 0 then 1 else -1) else 0)
			put(leaves[i], f[1] - math.cos(a) * away / aspect(), f[2] - math.sin(a) * away, f[4], f[4], f[3] - 90 + sway)
		end
		for i, o in OLHOS do
			-- piscam cada um na sua hora, e somem de susto quando a folha abre
			local c = (t + i * 0.83) % 2.6
			local lid = part(k, 0.9, 1) * (if c < 0.16 then math.abs(c - 0.08) / 0.08 else 1)
			local look = math.sin(t * 0.9 + i) * 0.008
			put(eyes[i], o[1] + look, o[2], o[3], o[3] / 2 * (if out then 0 else lid), 0)
		end
		tw.move(0.5, 0.47, 0.95, 0.15, 0)
		local a = part(k, 0.8, 1)
		tw.title.TextTransparency, tw.blurb.TextTransparency = 1 - a, 1 - a
		tw.title.Visible, tw.blurb.Visible = a > 0.05, a > 0.05
	end, 0.7, 0.6
end

function S.igarape(root: Frame, title: string, blurb: string): (Set, number, number)
	local body: Frame = Ui.new("Frame", { BackgroundColor3 = WHITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0), ZIndex = 5, Parent = root })
	Ui.gradient(body, Color3.fromRGB(31, 143, 180), Color3.fromRGB(12, 66, 104), 90)
	local waves: { ImageLabel } = {}
	for i = 1, 8 do
		waves[i] = pic(root, "onda", if i <= 4 then 3 else 5)
		waves[i].ImageColor3 = if i <= 4 then Color3.fromRGB(150, 214, 206) else WHITE
	end
	local pads = { pic(root, "regia", 4), pic(root, "regia", 4) }
	local fish: { ImageLabel } = {}
	local bubbles: { ImageLabel } = {}
	for i = 1, 4 do
		fish[i] = pic(root, "peixe", 8)
	end
	for i = 1, 14 do
		bubbles[i] = pic(root, "bolha", 7)
	end
	local tw = words(root, title, blurb, Color3.fromRGB(234, 252, 255), Color3.fromRGB(10, 52, 84))
	return function(k: number, t: number, out: boolean)
		local e = if out then k * k else soft(k)
		local a = aspect()
		local y = 1.16 - 1.5 * e
		local w = 1.5
		local h = w * 300 / 1024
		for i, l in waves do
			local row = if i <= 4 then 0 else 1
			local shift = (t * (if row == 0 then -0.16 else 0.24)) % w
			put(l, ((i - 1) % 4 * w - w * 0.5 + shift) / a, y + (if row == 0 then -0.07 else 0) + h * 0.2, w + 0.01, h, 0)
		end
		body.Position = UDim2.fromScale(0.5, y + h * 0.66)
		body.Size = UDim2.fromScale(1.1, 1.7)
		for i, l in pads do
			put(l, if i == 1 then 0.2 else 0.83, y - 0.02 + math.sin(t * 2 + i * 2) * 0.02, 0.44, 0.17, math.sin(t * 1.6 + i) * 5)
		end
		for i, l in fish do
			local u = (t * (0.13 + i * 0.03) + i * 0.29) % 1
			local s = 0.13 + (i % 3) * 0.045
			put(l, 1.15 - u * 1.3, math.max(y + 0.35, 0.16 + (i * 37 % 10) * 0.075) + math.sin(t * 3 + i) * 0.012, s * 2, s, math.sin(t * 7 + i) * 4)
			l.ImageTransparency = 1 - part(e, 0.5, 0.8)
		end
		for i, l in bubbles do
			local u = (t * (0.35 + (i % 4) * 0.08) + i * 0.137) % 1
			local s = 0.03 + (i % 5) * 0.012
			put(l, (i * 0.618) % 1 + math.sin(t * 3 + i) * 0.006, 1.05 - u * 1.2, s, s, 0)
			l.ImageTransparency = if 1.05 - u * 1.2 > y + 0.25 then 0.15 else 1
		end
		tw.move(0.5, y + 0.8, 1.5, 0.17, math.sin(t * 1.3) * 1.2)
	end, 0.7, 0.65
end

local NUVENS: { { number } } = { -- lado, x fechado, y, altura
	{ -1, 0.1, 0.2, 0.75 }, { 1, 0.9, 0.24, 0.75 }, { -1, 0.18, 0.84, 0.8 }, { 1, 0.84, 0.84, 0.8 }, { -1, 0.34, 0.5, 0.82 }, { 1, 0.68, 0.52, 0.82 }, { -1, 0.42, 0.04, 0.6 }, { 1, 0.6, 1.02, 0.6 },
}
function S.serra(root: Frame, title: string, blurb: string): (Set, number, number)
	local bg = back(root, Color3.fromRGB(125, 119, 173), Color3.fromRGB(78, 74, 120))
	local clouds: { ImageLabel } = {}
	for i in NUVENS do
		clouds[i] = pic(root, "nuvem", 3 + (i * 3) % 7)
	end
	local dark = pic(root, "nuvem", 16)
	dark.ImageColor3 = Color3.fromRGB(96, 88, 150)
	local bolt = pic(root, "raio", 20)
	local flash: Frame = Ui.new("Frame", { Size = UDim2.fromScale(1.1, 1.1), Position = UDim2.fromScale(-0.05, -0.05), BackgroundColor3 = Color3.fromRGB(255, 250, 226), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 19, Parent = root })
	local tw = words(root, title, blurb, Color3.fromRGB(255, 246, 214), Color3.fromRGB(46, 42, 84))
	return function(k: number, t: number, out: boolean)
		bg.BackgroundTransparency = 1 - part(k, 0.6, 0.98)
		for i, n in NUVENS do
			local e = soft(part(k, (i % 4) * 0.07, 0.72 + (i % 4) * 0.09))
			local h = n[4]
			put(clouds[i], n[2] + n[1] * (1 - e) * 1.05 + math.sin(t * 0.8 + i * 2) * 0.012, n[3] + math.sin(t * 1.1 + i) * 0.012, h * 1.83, h, 0)
		end
		-- o raio só existe na abertura: cai no meio, a tela clareia e as nuvens fogem
		local b = if out then part(1 - k, 0, 0.1) * (1 - part(1 - k, 0.3, 0.42)) else 0
		put(bolt, 0.5, 0.5, 0.36, 1.2, 4)
		bolt.ImageTransparency = 1 - b
		flash.BackgroundTransparency = if out then 1 - 0.85 * b * (if t * 24 % 2 < 1.3 then 1 else 0.35) else 1
		local d = outBack(part(k, 0.55, 1))
		put(dark, 0.5, 0.5 + (1 - d) * 1.2 + math.sin(t * 1.3) * 0.01, 1.62, 0.74, 0)
		tw.move(0.5, 0.48, 1.12, 0.15, 0)
		local a = if out then part(k, 0.9, 1) else part(k, 0.8, 1)
		tw.title.TextTransparency, tw.blurb.TextTransparency = 1 - a, 1 - a
		tw.title.Visible, tw.blurb.Visible = a > 0.05, a > 0.05
	end, 0.72, 0.7
end

function S.freezer(root: Frame, title: string, blurb: string): (Set, number, number)
	local door = pic(root, "geladeira", 5)
	local edge: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Color3.fromRGB(240, 250, 250), BorderSizePixel = 0, ZIndex = 6, Parent = root })
	Ui.stroke(edge, C.Ink, 3)
	local ice: { ImageLabel } = {}
	for i = 1, 4 do
		ice[i] = pic(root, if i % 2 == 0 then "geada2" else "geada1", 14)
	end
	local flakes: { ImageLabel } = {}
	for i = 1, 16 do
		flakes[i] = pic(root, "floco", 15)
		flakes[i].ImageColor3 = Color3.fromRGB(224, 244, 255)
	end
	local tw = words(root, title, blurb, Color3.fromRGB(40, 60, 110), nil, true)
	return function(k: number, t: number, out: boolean)
		-- porta com dobradiça à direita: de lado ela é estreita, de frente toma a tela
		local e = if out then soft(k) else bounce(k)
		local a = aspect()
		local s = math.max(a * 1.04 / 1024, 1.04 / 660)
		local wide = 1024 * s * math.sin(e * math.pi / 2)
		local cx = 0.5 + (1024 * s / 2 - wide / 2) / a
		local tall = 660 * s * (1 + 0.28 * (1 - e))
		put(door, cx, 0.5, wide, tall, 0)
		edge.Position = UDim2.fromScale(cx - wide / 2 / a, 0.5)
		edge.Size = UDim2.fromScale(0.05 * (1 - e), 1.4)
		edge.Visible = e < 0.98 and k > 0.01
		local function at(px: number, py: number): (number, number)
			return cx + (px - 512) * s * (wide / (1024 * s)) / a, 0.5 + (py - 330) * s
		end
		local x, y = at(462, 312)
		tw.move(x, y, 440 * s * (wide / (1024 * s)), 78 * s, -1.2)
		local g = part(k, 0.95, 1) * (if out then 0 else 1)
		for i, l in ice do
			local lx, ly = if i % 2 == 0 then 1 else 0, if i > 2 then 1 else 0
			local z = 0.62 * g * (1 + 0.02 * math.sin(t * 2 + i))
			put(l, lx + (if lx == 0 then z / 2 else -z / 2) / a, ly + (if ly == 0 then z / 2 else -z / 2), z, z, if i == 1 then 0 elseif i == 2 then 90 elseif i == 3 then 270 else 180)
			l.ImageTransparency = 0.15
		end
		for i, l in flakes do
			local u = (t * (0.18 + (i % 5) * 0.03) + i * 0.31) % 1
			local z = 0.03 + (i % 4) * 0.012
			put(l, (i * 0.618 + math.sin(t + i) * 0.02) % 1, u * 1.2 - 0.1, z, z, t * 40 + i * 30)
			l.ImageTransparency = 1 - 0.8 * part(k, 0.6, 1)
		end
	end, 0.6, 0.55
end

function S.panelao(root: Frame, title: string, blurb: string): (Set, number, number)
	local bg = back(root, Color3.fromRGB(120, 52, 36), Color3.fromRGB(60, 24, 24))
	local lid = pic(root, "tampa", 6)
	local steam: { ImageLabel } = {}
	for i = 1, 14 do
		steam[i] = pic(root, "fumaca", 12)
		steam[i].ImageColor3 = Color3.fromRGB(255, 246, 232)
	end
	local tw = words(root, title, blurb, Color3.fromRGB(255, 236, 200))
	return function(k: number, t: number, out: boolean)
		local e = if out then soft(k) else bounce(k)
		local a = aspect()
		local d = 1.12 * math.sqrt(a * a + 1.25)
		local rattle = if out then math.sin(t * 46) * 1.4 * part(k, 0.7, 1) else math.sin(t * 38) * 3 * math.exp(-math.max(0, t - 0.4) * 5) * (if e > 0.95 then 1 else 0) + math.sin(t * 9) * 0.35
		local tilt = rattle + (if out then (1 - e) * 16 else (1 - e) * -14)
		-- o meio da tampa fica um pouco abaixo do cabo, para a placa cair no meio da tela
		local cy = 0.5 - 0.085 * d - (1 - e) * (0.5 + d)
		put(lid, 0.5, cy, d, d, tilt)
		bg.BackgroundTransparency = if e > 0.99 then 0 else 1
		local r = math.rad(tilt)
		local px, py = 0, (612 - 512) / 1024 * d
		tw.move(0.5 + (px * math.cos(r) - py * math.sin(r)) / a, cy + px * math.sin(r) + py * math.cos(r), 0.53 * d, 0.075 * d, tilt)
		for i, l in steam do
			local u = (t * (0.5 + (i % 4) * 0.1) + i * 0.23) % 1
			local side = if i % 2 == 0 then 1 else -1
			local base = if out then 1 - k else 0
			local z = 0.16 + u * 0.4
			put(l, 0.5 + side * (0.2 + ((i * 0.37) % 0.36)), 1.04 - u * (0.24 + base * 1.1), z, z, t * 30 * side + i * 40)
			l.ImageTransparency = 1 - (1 - u) * (0.35 + base * 0.6) * (if k > 0.02 then math.min(1, k * 6) else 0) * part(k, if out then 0 else 0.9, if out then 0.3 else 1)
		end
	end, 0.62, 0.65
end

function S.sertao(root: Frame, title: string, blurb: string): (Set, number, number)
	local bg = back(root, Color3.fromRGB(244, 186, 104), Color3.fromRGB(214, 110, 62))
	local rope: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(196, 158, 104), BorderSizePixel = 0, ZIndex = 9, Parent = root })
	Ui.stroke(rope, C.Ink, 2)
	local books: { { sheet: ImageLabel, pin: ImageLabel } } = {}
	for i = 1, 6 do
		books[i] = { sheet = pic(root, "folhetos", 5 + i % 2, { ((i - 1) % 3) * 338 + 4, 20, 340, 490 }), pin = pic(root, "pregador", 10) }
	end
	local band = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 244, 214), BorderSizePixel = 0, ZIndex = 20, Parent = root }) :: Frame
	Ui.stroke(band, C.Ink, 4)
	local tw = words(root, title, blurb, Color3.fromRGB(40, 28, 24))
	return function(k: number, t: number, out: boolean)
		local a = aspect()
		local e0 = soft(part(k, 0, 0.35))
		bg.BackgroundTransparency = if out then 1 - part(k, 0.55, 0.9) else 1 - part(k, 0.3, 0.8)
		rope.Position = UDim2.fromScale(0.5, -0.05 + 0.13 * e0)
		rope.Size = UDim2.fromScale(1.1, 0.011)
		local n = math.min(6, math.ceil(a / 0.42))
		for i, b in books do
			b.sheet.Visible, b.pin.Visible = i <= n, i <= n
			local e = outBack(part(k, 0.12 + (i * 2 % 5) * 0.08, 0.62 + (i * 2 % 5) * 0.09))
			local h = 0.72
			local x = (i - 0.5) / n
			-- pendurado pelo pregador: balança em volta dele; na saída o vento leva um por um
			local go = if out then (1 - e) else 0
			local sw = math.sin(t * 2.1 + i * 1.3) * 3 + (if out then 0 else (1 - e) * 24) + go * 50
			local r = math.rad(sw)
			local top = 0.085 - (if out then 0 else (1 - e) * 1.1) - go * 0.5
			local xx = x + go * 1.4
			put(b.sheet, xx - math.sin(r) * h / 2 / a, top + math.cos(r) * h / 2, h * 340 / 490, h, sw)
			put(b.pin, xx, top + 0.012, 0.055, 0.11, sw * 0.4)
		end
		local e2 = outBack(part(k, 0.5, 1))
		put(band, 0.5, 0.88 + (1 - e2) * 0.4, math.min(a * 0.9, 1.35), 0.2, -1.2)
		tw.move(0.5, 0.858 + (1 - e2) * 0.4, math.min(a * 0.82, 1.2), 0.1, -1.2)
	end, 0.8, 0.65
end

function S.milharal(root: Frame, title: string, blurb: string): (Set, number, number)
	local bg = back(root, Color3.fromRGB(214, 196, 98), Color3.fromRGB(146, 150, 58))
	local husk: { ImageLabel } = {}
	for i = 1, 15 do
		husk[i] = pic(root, "palha", 3 + (i * 7) % 10)
		husk[i].ImageColor3 = WHITE:Lerp(Color3.fromRGB(206, 200, 150), (i % 3) * 0.3)
	end
	local board: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 20, Parent = root })
	Ui.corner(board, 10)
	Ui.stroke(board, C.Ink, 5)
	Ui.gradient(board, Color3.fromRGB(150, 98, 54), Color3.fromRGB(104, 62, 34), 90)
	local pops: { ImageLabel } = {}
	for i = 1, 26 do
		pops[i] = pic(root, "pipoca", 25, { (i % 4) * 256, 0, 256, 256 })
		pops[i].Visible = false
	end
	local tw = words(root, title, blurb, Color3.fromRGB(255, 248, 214), Color3.fromRGB(70, 62, 18))
	return function(k: number, t: number, out: boolean)
		local a = aspect()
		bg.BackgroundTransparency = 1 - part(k, 0.6, 0.95)
		for i, l in husk do
			local up = i % 2 == 0
			local e = outBack(part(k, ((i * 4) % 7) * 0.045, 0.7 + ((i * 4) % 7) * 0.05))
			local x = (i - 0.5) / 15
			local lean = (x - 0.5) * (if up then -16 else 16) + math.sin(t * 1.7 + i) * 1.5 + (if out then (1 - e) * (x - 0.5) * 70 else 0)
			put(l, x + (if out then (1 - e) * (x - 0.5) * 0.8 else 0), (if up then 0.34 else 0.66) + (if up then -1 else 1) * (1 - e) * 1.35, 0.5, 1.62, lean + (if up then 180 else 0))
		end
		for i, l in pops do
			-- pipoca só estoura na abertura
			local u = (1 - k) * 1.25 - (i % 7) * 0.035
			l.Visible = out and u > 0 and k > 0.005
			if l.Visible then
				local an = i * 2.399
				local v = 0.7 + (i % 5) * 0.22
				local z = (0.1 + (i % 4) * 0.03) * math.min(1, 0.4 + u * 5)
				put(l, 0.5 + math.cos(an) * v * u * 1.3 / a, 0.52 + math.sin(an) * v * u * 0.8 - u * 0.9 + u * u * 1.5, z, z, u * 500 * (if i % 2 == 0 then 1 else -1))
			end
		end
		local d = if out then part(k, 0.8, 1) else outBack(part(k, 0.55, 1))
		put(board, 0.5, 0.49 - (1 - d) * 1.1, 1.36, 0.36, -1.5 + math.sin(t * 1.2) * 0.8)
		tw.move(0.5, 0.45, 1.2, 0.16, -1.5 + math.sin(t * 1.2) * 0.8)
		local c = if out then part(k, 0.88, 1) else part(k, 0.8, 1)
		tw.title.TextTransparency, tw.blurb.TextTransparency = 1 - c, 1 - c
		tw.title.Visible, tw.blurb.Visible = c > 0.05, c > 0.05
	end, 0.7, 0.75
end

------------------------------------------------------------------ rodar
local now: Scene? = nil
local clock = 0

local function build(id: string, title: string, blurb: string): Scene
	if now then
		now.root:Destroy()
	end
	screen.setEnabled(true)
	local root: Frame = Ui.new("Frame", { Name = "Cena", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = true, ClipsDescendants = true, Parent = screen.root })
	local make = S[id] or S.quintal
	local set, close, open = make(root, title, blurb)
	local s: Scene = { root = root, set = set, close = close, open = open }
	now = s
	clock = 0
	set(0, 0, false)
	return s
end

-- para fotos: um instante qualquer da cena
function Transicao.pose(id: string, title: string, blurb: string, k: number, t: number, out: boolean)
	build(id, title, blurb).set(k, t, out)
end

local function run(s: Scene, from: number, to: number, secs: number, out: boolean)
	local u = 0
	while u < 1 and now == s do
		local dt = math.min(Ui.renderStep():Wait(), 1 / 20)
		u = math.min(1, u + dt / secs)
		clock += dt
		s.set(from + (to - from) * u, clock, out)
	end
end

local idle: RBXScriptConnection? = nil
function Transicao.close(id: string, title: string, blurb: string)
	local s = build(id, title, blurb)
	Audio.play(`via_{if S[id] then id else "quintal"}_vai`, { volume = 0.85, vary = 0 })
	run(s, 0, 1, s.close, false)
	Shake.add(0.22)
	-- fechada, a cena continua viva até o outro lado responder
	idle = Ui.renderStep():Connect(function(dt)
		if now == s then
			clock += dt
			s.set(1, clock, false)
		end
	end)
end

function Transicao.open(id: string)
	if idle then
		idle:Disconnect()
		idle = nil
	end
	local s = now
	if not s then
		return
	end
	Audio.play(`via_{if S[id] then id else "quintal"}_abre`, { volume = 0.9, vary = 0 })
	run(s, 1, 0, s.open, true)
	if now == s then
		now = nil
		s.root:Destroy()
		screen.setEnabled(false)
	end
end

function Transicao.init()
	screen = Ui.screen("Passagem", 80, true)
	screen.setEnabled(false)
end

function Transicao.start()
	-- as imagens chegam antes da primeira viagem, sem travar a entrada no jogo
	task.wait(6)
	local list: { any } = {}
	for _, id in Q do
		table.insert(list, id)
	end
	pcall(function()
		ContentProvider:PreloadAsync(list)
	end)
end

return Transicao

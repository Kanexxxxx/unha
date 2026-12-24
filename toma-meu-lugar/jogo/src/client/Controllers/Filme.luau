--!strict
-- O filminho de abertura: quatro folhas de cordel penduradas no varal, gravuras recortadas que se mexem e a história em
-- verso. Explica o jogo sem explicar: de onde vêm os ovos, o que sai deles, para onde levar e quem rouba.
-- A cena inteira é uma função do tempo (monta().set(t)): dá para fotografar qualquer instante e pular quando quiser.
-- Medidas em alturas de tela; x de 0 a 1 na largura.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Palco = require(script.Parent.Parent.Lib.Palco)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)
local Music = require(script.Parent.Music)

local C = Config.Colors
local Q = Formas.filme :: { [string]: string }
local WHITE = Color3.new(1, 1, 1)
local TINTA = Color3.fromHex("1d1713")
local Filme = {}

export type Fita = { set: (t: number) -> (), dura: number, sons: { { t: number, n: string, v: number } } }

local screen: Ui.Screen
local tocando = false
Filme.INICIO = { 0, 7.2, 14.4, 21.2 } -- quando cada folha chega

------------------------------------------------------------------ curvas
local function fatia(t: number, a: number, b: number): number
	return math.clamp((t - a) / (b - a), 0, 1)
end
local function macio(x: number): number
	return x * x * (3 - 2 * x)
end
local function passa(x: number): number -- chega, passa um pouco e volta
	local u = x - 1
	return 1 + 2.7 * u * u * u + 1.7 * u * u
end
local function toco(t: number, em: number, dura: number): number -- um tranco: sobe na hora e some
	local u = (t - em) / dura
	return if u < 0 or u > 1 then 0 else math.sin(u * math.pi) * (1 - u * 0.5)
end

------------------------------------------------------------------ montar
function Filme.monta(host: GuiObject): Fita
	local function aspecto(): number
		local s = host.AbsoluteSize
		return if s.Y > 0 then math.max(1, s.X / s.Y) else 2.1
	end
	local A = aspecto()
	local function pic(parent: Instance, key: string, z: number, alto: number, clarinho: number?): ImageLabel
		local l: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Image = Q[key], ScaleType = Enum.ScaleType.Stretch, ImageTransparency = clarinho or 0, ZIndex = z, Parent = parent })
		l:SetAttribute("Alto", alto) -- largura dividida pela altura
		return l
	end
	-- põe a gravura: centro, altura, giro, espichada na largura e na altura
	local function put(l: GuiObject, x: number, y: number, h: number, rot: number?, ex: number?, ey: number?)
		l.Position = UDim2.fromScale(x, y)
		l.Size = UDim2.fromScale(h * (l:GetAttribute("Alto") :: number) * (ex or 1) / A, h * (ey or 1))
		l.Rotation = rot or 0
	end

	-- a parede de madeira e o varal atrás das folhas
	local fundo: Frame = Ui.new("Frame", { Name = "Parede", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ClipsDescendants = true, Parent = host })
	Ui.gradient(fundo, Color3.fromHex("5a3a26"), Color3.fromHex("2c1b12"), 90)
	for i = 1, 7 do
		Ui.new("Frame", { Position = UDim2.fromScale(0, i / 8), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.fromHex("23150e"), BackgroundTransparency = 0.4, BorderSizePixel = 0, ZIndex = 1, Parent = fundo })
	end
	local CORES = { "f0b7ab", "f3d27e", "b4d6a6", "f6e9cc" }
	local folhas: { Frame } = {}
	for i, cor in CORES do
		local f: Frame = Ui.new("Frame", { Name = `Folha{i}`, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex(cor), BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2, Parent = fundo })
		-- moldura de xilogravura: um traço grosso e um fininho
		for k, m in { { 0.025, 5 }, { 0.045, 1.6 } } do
			local q: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1 - 2 * m[1] / A, 1 - 2 * m[1]), BackgroundTransparency = 1, ZIndex = 30 + k, Parent = f })
			Ui.stroke(q, TINTA, m[2])
		end
		folhas[i] = f
	end
	local corda: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.012), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Color3.fromHex("e9d9b4"), BorderSizePixel = 0, ZIndex = 60, Parent = fundo })
	corda.Name = "Varal"
	local pregos: { Frame } = {}
	for i = 1, #CORES * 2 do
		local p: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.35), Size = UDim2.fromScale(0.03 / A, 0.085), BackgroundColor3 = Color3.fromHex("d9a25a"), BorderSizePixel = 0, ZIndex = 61, Parent = fundo })
		Ui.stroke(p, TINTA, 2)
		Ui.new("Frame", { Position = UDim2.fromScale(0, 0.3), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = TINTA, BorderSizePixel = 0, ZIndex = 62, Parent = p })
		pregos[i] = p
	end

	-- os versos: quatro linhas que se escrevem sozinhas
	local function verso(f: Frame, x: number, y: number, linhas: { string }): (u: number) -> ()
		local ls: { TextLabel } = {}
		for i, s in linhas do
			ls[i] = Ui.label(f, { AnchorPoint = Vector2.new(0, 0.5), Text = s, Font = Ui.Display, TextScaled = true, TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = TINTA, ZIndex = 20, MaxVisibleGraphemes = 0 })
			ls[i].Size = UDim2.fromScale(0.5, 0.122)
		end
		return function(u: number)
			for i, l in ls do
				local k = fatia(u, 0.35 + (i - 1) * 0.95, 1.15 + (i - 1) * 0.95)
				l.MaxVisibleGraphemes = math.floor(k * utf8.len(linhas[i]) :: number + 0.5)
				l.Position = UDim2.fromScale(x, y + (i - 1) * 0.113 + (1 - passa(math.min(1, k * 2.5))) * 0.03)
			end
		end
	end

	local CENA: { (u: number) -> () } = {}
	---------------------------------------------------------------- 1. a geladeira bota ovo
	do
		local f = folhas[1]
		local quintal = pic(f, "quintal", 3, 2, 0.72)
		local gel = pic(f, "geladeira", 6, 512 / 704)
		local c1, c2 = pic(f, "cara1", 7, 320 / 170), pic(f, "cara2", 7, 320 / 170)
		local porta = pic(f, "porta", 9, 324 / 378)
		local ovos: { ImageLabel } = {}
		for i = 1, 7 do
			ovos[i] = pic(f, "ovo", 8, 256 / 320)
		end
		local texto = verso(f, 0.055, 0.17, { "A geladeira da Dona Chica", "morreu de velha no quintal.", "Um dia deu três soluços", "e botou ovo. Coisa normal." })
		CENA[1] = function(u: number)
			texto(u)
			put(quintal, 0.5 - u * 0.004, 1.02 - A / 4, A / 2 * 1.08)
			local sol = toco(u, 2.35, 0.42) + toco(u, 2.95, 0.42) + toco(u, 3.55, 0.6) * 1.35
			local cospe = 0
			for i = 1, 7 do
				cospe += toco(u, 4.55 + i * 0.24, 0.22) * 0.35
			end
			local H = 0.8
			local ey = 1 - 0.16 * sol + cospe * 0.12
			local ex = 1 + 0.13 * sol - cospe * 0.08
			local h = H * ey
			local base = 0.93 - 0.07 * math.max(0, math.sin(sol * 3))
			local cx, cy = 0.74, base - h / 2
			local rot = math.sin(u * 38) * sol * 3.5 + math.sin(u * 1.3) * 0.5
			local w = H * 512 / 704 * ex / A
			put(gel, cx, cy, H, rot, ex, ey)
			local morta = u < 2.3
			c1.Visible, c2.Visible = morta, not morta
			local susto = 1 + 0.25 * sol
			put(c1, cx, cy - 0.32 * h, H * 0.24, rot)
			put(c2, cx, cy - 0.32 * h, H * 0.24, rot, 1, if u % 2.7 > 2.58 then 0.12 else susto)
			-- a porta gira na dobradiça da esquerda
			local abre = fatia(u, 4.45, 4.8)
			local fecha = math.cos(passa(abre) * 1.42)
			local pw = w * 324 / 512
			local dobra = cx - pw / 2
			put(porta, dobra + pw * fecha / 2, cy + 0.105 * h, H * 378 / 704, rot, ex * math.max(0.06, math.abs(fecha)), ey * (1 + 0.1 * abre))
			for i, o in ovos do
				local v = (u - 4.6 - i * 0.24) / 1.15
				o.Visible = v > 0 and v < 1.6
				local lado = if i % 3 == 0 then 1 else -1
				local vx = lado * (0.16 + 0.12 * (i * 0.618 % 1)) * (if lado < 0 then 1.7 else 0.8)
				put(o, cx + vx * v, cy + 0.1 - 1.5 * v + (1.25 + 0.25 * (i % 2)) * v * v, 0.17 + 0.02 * (i % 3), v * 300 * lado, math.min(1, v * 6), math.min(1, v * 6))
			end
		end
	end
	---------------------------------------------------------------- 2. de cada ovo sai um bicho; os raros caem longe
	do
		local f = folhas[2]
		local ovo = pic(f, "ovo", 6, 256 / 320)
		local a, b = pic(f, "casca1", 9, 256 / 320), pic(f, "casca2", 9, 256 / 320)
		local bichos: { ImageLabel } = {}
		for i = 1, 5 do
			bichos[i] = pic(f, `bicho{i}`, 10 + i, 1)
		end
		local mundo = pic(f, "mundo", 7, 1024 / 400)
		local cometa, rastro, estrela = pic(f, "ovo", 9, 256 / 320), pic(f, "cauda", 8, 512 / 164), pic(f, "estrela", 9, 1)
		local sol: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.Tomato, ZIndex = 8, Parent = f })
		sol:SetAttribute("Alto", 1)
		Ui.round(sol)
		Ui.stroke(sol, TINTA, 3)
		local texto = verso(f, 0.055, 0.15, { "De cada ovo sai um bicho", "que ninguém sabe explicar.", "Os mais raros caem longe:", "você vai ter que buscar." })
		local LUGAR = { 0.42, 0.55, 0.93, 0.1, 0.24 }
		CENA[2] = function(u: number)
			texto(u)
			local sai = macio(fatia(u, 4.0, 4.7)) -- o ovo e os bichos descem, o mundo sobe
			local treme = (toco(u, 0.75, 0.3) + toco(u, 1.1, 0.3) + toco(u, 1.4, 0.35) * 1.5)
			local abriu = fatia(u, 1.62, 2.1)
			local cx, cy = 0.745, 0.6 + sai * 1.1
			ovo.Visible = u < 1.62
			a.Visible, b.Visible = u >= 1.62 and u < 3.2, u >= 1.62 and u < 4.8
			local rot = math.sin(u * 44) * treme * 9
			put(ovo, cx, cy, 0.66, rot, 1 + treme * 0.05, 1 - treme * 0.05)
			put(a, cx + abriu * 0.1, cy - 0.02 - 1.25 * passa(abriu) * abriu, 0.66, abriu * 140)
			put(b, cx, cy, 0.66, math.sin(u * 9) * 3 * (1 - fatia(u, 1.7, 3.6)), 1 + 0.08 * toco(u, 1.62, 0.4), 1 - 0.1 * toco(u, 1.62, 0.4))
			for i, l in bichos do
				local v = fatia(u, 1.7 + (i - 1) * 0.36, 2.4 + (i - 1) * 0.36)
				l.Visible = v > 0
				local x = cx + (LUGAR[i] - cx) * macio(v)
				local pulo = if v < 1 then (if i == 4 then 0.7 else 1.5) * v * (1 - v) else math.abs(math.sin(u * (6.2 + i * 0.7) + i)) * 0.045
				local y = (0.6 + 0.2 * v) - pulo + sai * (0.7 + 0.12 * i)
				local k = math.min(1, 0.35 + v)
				put(l, x, y, 0.3 * k, math.sin(u * (6.2 + i * 0.7) + i) * 5 + (1 - v) * 200 * (if i % 2 == 0 then 1 else -1), 1 + (if v >= 1 then pulo * -1.2 + 0.03 else 0), 1 + (if v >= 1 then pulo * 1.6 - 0.04 else 0))
			end
			local sobe = passa(fatia(u, 4.2, 5.0))
			local mh = A * 0.97 / 2.56
			put(mundo, 0.5, 1.02 - mh / 2 + (1 - sobe) * mh * 1.1, mh)
			local q = fatia(u, 4.9, 5.75)
			local x0, y0, x1, y1 = 0.55, 0.06, 0.885, 1.02 - mh * 0.62
			cometa.Visible, rastro.Visible = q > 0 and q < 1, q > 0 and q < 1
			local qq = q * q
			local x, y = x0 + (x1 - x0) * q, y0 + (y1 - y0) * qq
			local g = math.deg(math.atan2((y1 - y0) * 2 * q, (x1 - x0) * A))
			put(cometa, x, y, 0.15 - 0.07 * q, u * 500)
			local r = math.rad(g)
			put(rastro, x - math.cos(r) * 0.16 / A, y - math.sin(r) * 0.16, 0.1 - 0.03 * q, g)
			local e = fatia(u, 5.75, 6.05)
			estrela.Visible = e > 0
			sol.Visible = e > 0
			put(sol, x1, y1, 0.36 * passa(e) * (1 + 0.03 * math.sin(u * 9 + 1)))
			put(estrela, x1, y1, (0.27 + 0.035 * math.sin(u * 9)) * passa(e), u * 40)
		end
	end
	---------------------------------------------------------------- 3. corre para o ninho; o gambá vem atrás
	do
		local f = folhas[3]
		local chao: { ImageLabel } = {}
		for i = 1, 4 do
			chao[i] = pic(f, "mundo", 3, 1024 / 400)
		end
		-- papel de seda por cima clareia o chão inteiro de uma vez (cada pedaço transparente mostrava a emenda)
		Ui.new("Frame", { Name = "Seda", Size = UDim2.fromScale(1, 1), BackgroundColor3 = f.BackgroundColor3, BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 4, Parent = f })
		local p1, p2 = pic(f, "corre1", 8, 256 / 384), pic(f, "corre2", 8, 256 / 384)
		local ovo = pic(f, "ovo", 9, 256 / 320)
		local g1, g2, g3 = pic(f, "gamba1", 10, 1), pic(f, "gamba2", 10, 1), pic(f, "gamba3", 10, 1)
		local luva, pof = pic(f, "luva", 12, 3), pic(f, "pof", 13, 1)
		local vento1, vento2 = pic(f, "cauda", 6, 512 / 164, 0.25), pic(f, "cauda", 6, 512 / 164, 0.25)
		local texto = verso(f, 0.055, 0.15, { "Leve o ovo pro seu ninho", "antes que alguém passe a mão.", "Se o gambá for mais esperto,", "a luva é a solução." })
		CENA[3] = function(u: number)
			texto(u)
			local anda = math.min(u, 4.62) -- o mundo corre até o soco
			local h = 0.62
			local w = h * 2.56 / A
			local corre = (anda * 0.42) % w
			for i, l in chao do
				put(l, (i - 0.5) * w - corre, 1.0 - h / 2, h, 0, 1.004)
			end
			local passo = math.floor(u * 7.5) % 2 == 0
			local bob = math.abs(math.sin(u * 7.5 * math.pi / 2))
			local foge = fatia(u, 3.5, 4.3)
			local px = 0.62 + math.sin(u * 1.6) * 0.02 + foge * foge * 0.6
			p1.Visible, p2.Visible = passo, not passo
			put(p1, px, 0.66 - bob * 0.03, 0.52, 3)
			put(p2, px, 0.66 - bob * 0.03, 0.52, 3)
			put(ovo, px - 0.004, 0.345 - bob * 0.05 - 0.03 * math.abs(math.sin(u * 5)), 0.2, math.sin(u * 11) * 10)
			put(vento1, px - 0.13, 0.62, 0.09, 0, 0.8 + 0.3 * math.sin(u * 21))
			put(vento2, px - 0.15, 0.78, 0.06, 0, 0.8 + 0.3 * math.sin(u * 17 + 2))
			-- o gambá entra na ponta do pé e depois dispara
			local gx = -0.12 + 0.38 * macio(fatia(u, 0.9, 2.6)) + 0.32 * macio(fatia(u, 3.2, 4.5))
			local bateu = u >= 4.62
			local pata = math.floor(u * (if u > 3.2 then 10 else 5)) % 2 == 0
			g1.Visible, g2.Visible, g3.Visible = not bateu and pata, not bateu and not pata, bateu
			local gy = 0.755 - (if pata then 0.02 else 0)
			put(g1, gx, gy, 0.42, if u > 3.2 then 6 else 0)
			put(g2, gx, gy, 0.42, if u > 3.2 then 6 else 0)
			local v = math.max(0, u - 4.62)
			put(g3, 0.56 - v * 0.7, 0.72 - 0.85 * v + 1.1 * v * v, 0.42, -v * 620)
			-- a luva de mola
			local sai = fatia(u, 4.46, 4.62)
			local volta = macio(fatia(u, 5.25, 5.75))
			luva.Visible = sai > 0 and volta < 1
			local alcance = sai * sai * (1 - volta) * (1 + 0.05 * math.sin(v * 40) * math.exp(-v * 6))
			local lw = 0.36 * 3 / A
			local mola = math.max(0.5, 0.6 + 0.4 * alcance)
			put(luva, 1.02 - alcance * 0.4 + lw * mola / 2, 0.72, 0.36, 0, mola)
			local pp = fatia(u, 4.62, 4.78)
			pof.Visible = pp > 0 and u < 5.9
			put(pof, 0.56, 0.5, 0.5 * passa(pp) * (1 - macio(fatia(u, 5.65, 5.9))), -8 + 5 * math.sin(u * 30) * math.exp(-v * 5))
		end
	end
	---------------------------------------------------------------- 4. o nome do jogo, carimbado
	do
		local f = folhas[4]
		local ninho, ovo, titulo = pic(f, "ninho", 8, 384 / 224), pic(f, "ovo", 7, 256 / 320), pic(f, "titulo", 14, 1024 / 470)
		local lado: { ImageLabel } = {}
		for i = 1, 5 do
			lado[i] = pic(f, `bicho{i}`, 5, 1)
		end
		CENA[4] = function(u: number)
			local cai = fatia(u, 0.55, 0.95)
			local assenta = toco(u, 0.95, 0.4)
			put(ninho, 0.5, 0.86 + assenta * 0.015, 0.34, 0, 1 + assenta * 0.06, 1 - assenta * 0.1)
			put(ovo, 0.5, -0.2 + 0.93 * cai * cai + (if cai >= 1 then math.abs(math.sin(u * 6)) * -0.015 else 0), 0.27, (1 - cai) * -200 + math.sin(u * 13) * 5 * cai)
			local k = fatia(u, 1.18, 1.32)
			titulo.Visible = k > 0
			titulo.ImageTransparency = 1 - k
			put(titulo, 0.5, 0.39, 0.56 * (2.1 - 1.1 * k) * (1 + 0.03 * toco(u, 1.32, 0.3)), -2.5 + (1 - k) * -9)
			for i, l in lado do
				local v = fatia(u, 1.5 + i * 0.09, 1.95 + i * 0.09)
				local x = ({ 0.1, 0.9, 0.215, 0.785, 0.315 })[i]
				put(l, x, 1.3 - 0.5 * passa(v) - math.abs(math.sin(u * 7 + i * 1.7)) * 0.05 * v, if i > 2 then 0.25 else 0.32, math.sin(u * 7 + i * 1.7) * 7)
			end
		end
	end

	local T0 = Filme.INICIO
	local FIM = 25
	local function set(t: number)
		A = aspecto()
		-- as folhas correm pelo varal: puxa, passa um pouco e volta
		local onde = 0
		for i = 2, 4 do
			onde += passa(macio(fatia(t, T0[i] - 0.1, T0[i] + 0.6)))
		end
		local VAO = 1.07
		for i, f in folhas do
			local x = (i - 1 - onde) * VAO
			local vento = math.sin(t * 1.9 + i) * 0.0022
			f.Position = UDim2.fromScale(x, 0.012 + vento)
			f.Visible = math.abs(x) < 1.06
			for s = 1, 2 do
				local p = pregos[(i - 1) * 2 + s]
				p.Position = UDim2.fromScale(x + (if s == 1 then 0.07 else 0.93), 0.012 + vento)
				p.Rotation = math.sin(t * 2.3 + i + s) * 3
				p.Visible = f.Visible
			end
			if f.Visible then
				CENA[i](math.max(0, t - T0[i] - (if i == 1 then 0 else 0.25)))
			end
		end
		-- no fim o varal inteiro sobe e o mundo aparece atrás
		local sobe = fatia(t, FIM - 0.75, FIM)
		fundo.Position = UDim2.fromScale(0, -1.05 * sobe * sobe)
	end

	local sons: { { t: number, n: string, v: number } } = {
		{ t = 0.05, n = "fi_papel", v = 0.5 },
		{ t = 2.35, n = "fi_soluco", v = 0.7 }, { t = 2.95, n = "fi_soluco", v = 0.75 }, { t = 3.55, n = "fi_soluco", v = 0.9 },
		{ t = 4.45, n = "fi_porta", v = 0.8 },
		{ t = 7.1, n = "fi_papel", v = 0.8 },
		{ t = 8.2, n = "fi_racha", v = 0.8 },
		{ t = 12.35, n = "fi_longe", v = 0.8 },
		{ t = 14.3, n = "fi_papel", v = 0.8 },
		{ t = 15.0, n = "fi_corre", v = 0.45 },
		{ t = 19.1, n = "fi_mola", v = 0.8 }, { t = 19.27, n = "fi_pof", v = 0.95 },
		{ t = 21.1, n = "fi_papel", v = 0.8 },
		{ t = 22.5, n = "fi_carimbo", v = 1 },
		{ t = 24.2, n = "fi_papel", v = 0.6 },
	}
	for i = 1, 7 do
		table.insert(sons, { t = 4.6 + i * 0.24, n = "fi_ovo", v = 0.45 })
	end
	for i = 1, 5 do
		table.insert(sons, { t = T0[2] + 0.25 + 1.7 + (i - 1) * 0.36, n = "fi_ovo", v = 0.6 })
	end
	table.sort(sons, function(a: { t: number, n: string, v: number }, b: { t: number, n: string, v: number }): boolean
		return a.t < b.t
	end)
	set(0)
	return { set = set, dura = FIM, sons = sons }
end

------------------------------------------------------------------ tocar
function Filme.tocando(): boolean
	return tocando
end

function Filme.toca(depois: (() -> ())?)
	if tocando then
		return
	end
	tocando = true
	screen.setEnabled(true)
	Palco.entra("filme", { "Filme" })
	local host: Frame = Ui.new("Frame", { Name = "Filme", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = true, Parent = screen.gui })
	-- engole o toque: ninguém anda nem soca atrás do filme
	local tampa: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Modal = true, ZIndex = 1, Parent = host })
	tampa.Name = "Tampa"
	local palco: Frame = Ui.new("Frame", { Name = "Palco", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2, Parent = host })
	local fita = Filme.monta(palco)
	local acabou = false
	local conn: RBXScriptConnection? = nil
	local function fim()
		if acabou then
			return
		end
		acabou = true
		if conn then
			conn:Disconnect()
		end
		Music.scene("", 0)
		host:Destroy()
		screen.setEnabled(false)
		tocando = false
		Palco.sai("filme")
		if depois then
			depois()
		end
	end
	local pular: TextButton = Ui.new("TextButton", { Name = "Pular", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -46, 0, 30), Size = UDim2.fromOffset(104, 46), BackgroundColor3 = TINTA, AutoButtonColor = true, Text = "PULAR", TextColor3 = C.Paper, FontFace = Ui.Display, TextSize = 20, ZIndex = 80, Parent = host })
	Ui.corner(pular, 6)
	-- as gravuras chegam antes da cortina; internet ruim não segura ninguém
	local imgs: { Instance } = {}
	for _, d in palco:GetDescendants() do
		if d:IsA("ImageLabel") then
			table.insert(imgs, d)
		end
	end
	local pronto = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(imgs)
		end)
		pronto = true
	end)
	local pediu = os.clock()
	while not pronto and os.clock() - pediu < 5 do
		task.wait()
	end
	Music.scene("sertao", fita.dura)
	local t0: number = os.clock()
	local prox = 1
	local final = fita.dura
	pular.Activated:Connect(function()
		-- pular não corta seco: o varal sobe já
		local agora = os.clock() - t0
		if agora < final - 0.75 then
			t0 -= final - 0.75 - agora
			prox = #fita.sons
			pular.Visible = false
		end
	end)
	conn = RunService.RenderStepped:Connect(function()
		local t = os.clock() - t0
		if t >= final then
			fim()
			return
		end
		fita.set(t)
		while prox <= #fita.sons and fita.sons[prox].t <= t do
			local s = fita.sons[prox]
			Audio.play(s.n, { volume = s.v })
			if s.n == "fi_pof" or s.n == "fi_carimbo" then
				Shake.add(0.4)
			end
			prox += 1
		end
	end)
end

function Filme.init()
	screen = Ui.screen("Filme", 90, true)
	screen.setEnabled(false)
	Hud.menu.film = function()
		if Hud.closeDrawer then
			Hud.closeDrawer()
		end
		task.spawn(function()
			Filme.toca()
		end)
	end
end

return Filme

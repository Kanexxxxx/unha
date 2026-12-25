--!strict
-- Como o escuro vai embora. Cada superior abre a própria cena: o Mapinguari rasga com a garra, a Boiúna baixa a maré,
-- a Sanfona abre o fole, o Pote de Sorvete levanta a tampa. Nenhuma se repete.
-- Abertura.nova(pai, jeito, cor, cor2) devolve draw(u, t): u vai de 0 (tudo escuro) a 1 (cena livre). Só depende de u e t.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Formas = require(ReplicatedStorage.Shared.Formas)
local Ui = require(script.Parent.Ui)

local Abertura = {}
export type Draw = (u: number, t: number) -> ()
type Faz = (p: Frame, c1: Color3, c2: Color3) -> Draw

local BREU = Color3.fromRGB(9, 7, 16)
local MEIO = Vector2.new(0.5, 0.5)

local function c01(x: number): number
	return math.clamp(x, 0, 1)
end
local function suave(x: number): number
	local u = c01(x)
	return u * u * (3 - 2 * u)
end
local function entra(x: number): number -- começa devagar e dispara
	local u = c01(x)
	return u * u * u
end
local function acaso(n: number): number
	local x = math.sin(n * 91.7 + 3.1) * 43758.5
	return x - math.floor(x)
end
local function bloco(p: Instance, cor: Color3, z: number, ax: number?, ay: number?): Frame
	return Ui.new("Frame", { AnchorPoint = Vector2.new(ax or 0.5, ay or 0.5), BackgroundColor3 = cor, BorderSizePixel = 0, ZIndex = z, Parent = p })
end
local function bola(p: Instance, cor: Color3, z: number, lado: number): Frame
	local f = bloco(p, cor, z)
	f.SizeConstraint = Enum.SizeConstraint.RelativeYY
	f.Size = UDim2.fromScale(lado, lado)
	Ui.round(f)
	return f
end
local function figura(p: Instance, forma: string, cor: Color3, z: number, lado: number): ImageLabel
	return Ui.new("ImageLabel", { AnchorPoint = MEIO, BackgroundTransparency = 1, Image = forma, ImageColor3 = cor, SizeConstraint = Enum.SizeConstraint.RelativeYY, Size = UDim2.fromScale(lado, lado), ZIndex = z, Parent = p })
end
local function letra(p: Instance, texto: string, cor: Color3, z: number, tam: number): TextLabel
	return Ui.label(p, { AnchorPoint = MEIO, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Text = texto, Font = Ui.Display, TextSize = tam, TextColor3 = cor, ZIndex = z })
end

local F: { [string]: Faz } = {}

-- Mapinguari: quatro unhadas, uma por vez; cada rasgo já deixa ver um pedaço dele; depois as tiras se soltam
F.garra = function(p: Frame, c1: Color3, _c2: Color3)
	local tiras: { Frame }, riscos: { ImageLabel } = {}, {}
	for i = 1, 5 do
		tiras[i] = bloco(p, BREU, 1)
	end
	for i = 1, 4 do
		local r = figura(p, Formas.get("risco"), c1:Lerp(Color3.new(1, 1, 1), 0.6), 2, 1)
		r.SizeConstraint = Enum.SizeConstraint.RelativeXY
		riscos[i] = r
	end
	return function(u: number, t: number)
		local L = 0.235
		for i, f in tiras do
			local k = i - 3
			-- o rasgo i fica entre a tira i e a i+1; abre assim que a unha passa
			local ea = if i > 1 then suave((u - 0.05 - (i - 2) * 0.1) / 0.14) else 0
			local ed = if i < 5 then suave((u - 0.05 - (i - 1) * 0.1) / 0.14) else 0
			local vao = 0.028
			local solta = entra((u - 0.5 - math.abs(k) * 0.03) / 0.45)
			local w = (if math.abs(k) == 2 then 0.9 else L) - (ea + ed) * vao
			local x = (if math.abs(k) == 2 then 0.5 + math.sign(k) * (1.5 * L + 0.45) else 0.5 + k * L) + (ea - ed) * vao / 2
			local treme = math.sin(t * 40 + i * 2) * 0.002 * (ea + ed) * (1 - solta)
			f.Size = UDim2.new(w, 1, 2.6, 0)
			f.Rotation = 24 + k * solta * 9 + (i % 2 - 0.5) * (ea + ed) * 0.7
			f.Position = UDim2.fromScale(x + treme + math.sign(k) * solta * 1.15, 0.5 + solta * (0.35 + 0.2 * (i % 2)) + (if k == 0 then solta * 2.6 else 0))
		end
		for i, r in riscos do
			local e = suave((u - (i - 1) * 0.1) / 0.13)
			local some = c01((u - 0.1 - (i - 1) * 0.1) / 0.2)
			r.Size = UDim2.fromScale(0.05 * (1 - some * 0.6), 1.7)
			r.Rotation = 24
			r.Position = UDim2.fromScale(0.5 + (i - 2.5) * L + (1 - e) * 0.3, 0.5 - (1 - e) * 1.15)
			r.ImageTransparency = some
			r.Visible = e > 0 and some < 1
		end
	end
end

-- Rasga-Mortalha: os pontos da costura estouram de cima para baixo e o pano abre
F.pano = function(p: Frame, _c1: Color3, _c2: Color3)
	local lados: { Frame }, dentes: { { Frame } }, pontos: { Frame } = {}, { {}, {} }, {}
	for s = 1, 2 do
		lados[s] = bloco(p, BREU, 1, if s == 1 then 1 else 0, 0.5)
		lados[s].Size = UDim2.fromScale(1.3, 1.8)
		for i = 1, 12 do
			local d = bloco(lados[s], BREU, 1)
			d.SizeConstraint = Enum.SizeConstraint.RelativeYY
			d.Size = UDim2.fromScale(0.06, 0.06)
			d.Rotation = 45
			d.Position = UDim2.fromScale(if s == 1 then 1 else 0, (i - (if s == 1 then 0.5 else 0)) / 12)
			dentes[s][i] = d
		end
	end
	for i = 1, 9 do
		local q = bloco(p, Color3.fromRGB(214, 170, 74), 3)
		q.Size = UDim2.fromOffset(46, 6)
		Ui.corner(q, 3)
		pontos[i] = q
	end
	return function(u: number, t: number)
		local abre = c01((u - 0.3) / 0.7) ^ 2.2
		local treme = if u < 0.34 then math.sin(t * 60) * 0.0025 * c01(u * 4) else 0
		for s, f in lados do
			local d = if s == 1 then -1 else 1
			f.Position = UDim2.fromScale(0.42 + d * (abre * 1.15 + c01(u / 0.3) * 0.008) + treme, 0.5 + abre * 0.25)
			f.Rotation = d * abre * 26
		end
		for i, q in pontos do
			local b = c01((u - i * 0.03) / 0.16)
			q.Position = UDim2.new(0.42, (if i % 2 == 0 then 1 else -1) * b * 190, (i - 0.5) / 9, b * b * 220 - b * 90)
			q.Rotation = (if i % 2 == 0 then 28 else -28) + b * 400
			q.BackgroundTransparency = c01(b * 1.6 - 0.6)
		end
	end
end

-- água: uma faixa com a borda feita de ondas (bolas grandes de que só aparece o topo)
local function agua(p: Frame, cor: Color3, z: number, n: number): (Frame, { Frame })
	local f = bloco(p, cor, z, 0.5, 0)
	local ondas = {}
	for i = 1, n do
		local o = bloco(f, cor, z)
		o.SizeConstraint = Enum.SizeConstraint.RelativeXX
		o.Size = UDim2.fromScale(1.32 / n, 1.32 / n)
		Ui.round(o)
		ondas[i] = o
	end
	return f, ondas
end
-- `lado` 1 = ondas em cima, -1 = embaixo
local function ondula(ondas: { Frame }, t: number, fase: number, lado: number)
	local n = #ondas
	for i, o in ondas do
		o.Position = UDim2.new((i - 0.5) / n + math.sin(t * 1.9 + fase) * 0.012, 0, if lado > 0 then 0 else 1, lado * (44 + math.sin(t * 5 + i * 1.7 + fase) * 9))
	end
end
-- Boiúna: o rio cobria tudo; a maré baixa e a lua aparece primeiro
F.mare = function(p: Frame, c1: Color3, _c2: Color3)
	local camadas = {}
	for i, k in { 0.42, 0.22, 0.06 } do
		local f, o = agua(p, BREU:Lerp(c1, k), i, 9)
		camadas[i] = { f = f, o = o }
	end
	return function(u: number, t: number)
		for i, c in camadas do
			local d = c01((u - 0.05 * (3 - i)) / 0.9) ^ 1.7
			c.f.Size = UDim2.fromScale(1.3, 1.8)
			c.f.Position = UDim2.fromScale(0.5 + math.sin(t * 1.7 + i) * 0.02, -0.1 + (i - 1) * 0.16 + d * (1.42 - (i - 1) * 0.16))
			ondula(c.o, t, i * 2, 1)
		end
	end
end
-- Caixa-d'Água: o cano estoura, a água sobe até o teto e passa por cima
F.enchente = function(p: Frame, c1: Color3, c2: Color3)
	local breu = bloco(p, BREU, 1)
	breu.Size = UDim2.fromScale(1.2, 1.2)
	breu.Position = UDim2.fromScale(0.5, 0.5)
	local f, o = agua(p, c1, 2, 8)
	local g, q = agua(p, c1:Lerp(c2, 0.45), 1, 8)
	local bolhas = {}
	for i = 1, 14 do
		bolhas[i] = figura(p, Formas.get("bolha"), Color3.new(1, 1, 1), 4, 0.05 + 0.09 * acaso(i))
	end
	return function(u: number, t: number)
		local sobe = suave(u / 0.44)
		local foge = c01((u - 0.46) / 0.46) ^ 2
		for k, a in { { f = f, o = o }, { f = g, o = q } } do
			local h = 1.35
			a.f.Size = UDim2.fromScale(1.3, h)
			a.f.Position = UDim2.fromScale(0.5, 1.08 - sobe * (1.24 + (k - 1) * 0.03) - foge * 1.45 - (k - 1) * 0.05)
			ondula(a.o, t, k * 2, if foge > 0 then -1 else 1)
		end
		breu.Visible = u < 0.48
		for i, b in bolhas do
			local v = (t * (0.7 + acaso(i * 3)) + acaso(i * 5)) % 1
			b.Position = UDim2.fromScale(acaso(i * 7) + math.sin(t * 3 + i) * 0.01, 1.1 - v * 1.2)
			b.ImageTransparency = 1 - c01(sobe * 1.4 - 0.4) * (1 - foge) * 0.8
		end
	end
end

-- Mula: o escuro queima de baixo para cima
F.fogo = function(p: Frame, c1: Color3, c2: Color3)
	local pano = bloco(p, BREU, 1, 0.5, 0)
	local linhas = {}
	for k = 1, 3 do
		for i = 1, 11 do
			local im = figura(p, Formas.get("chama"), if k == 1 then c1:Lerp(Color3.new(0.3, 0, 0), 0.5) elseif k == 2 then c1 else c2, 2 + k, 1)
			table.insert(linhas, { im = im, k = k, i = i })
		end
	end
	return function(u: number, t: number)
		local y = 1.12 - suave(u) * 1.6
		pano.Size = UDim2.fromScale(1.3, math.max(0, y + 0.62))
		pano.Position = UDim2.fromScale(0.5, -0.6)
		for _, l in linhas do
			local pulsa = 1 + 0.22 * math.sin(t * (11 + l.i % 4) + l.i * 2 + l.k)
			local h = (0.62 - l.k * 0.13) * pulsa * c01(u * 5)
			l.im.SizeConstraint = Enum.SizeConstraint.RelativeYY
			l.im.Size = UDim2.fromScale(h * 0.75, h)
			l.im.Position = UDim2.fromScale((l.i - 0.5) / 11 + (l.k - 2) * 0.03, y + 0.03 * l.k - h * 0.12)
			l.im.Rotation = 8 * math.sin(t * 6 + l.i * 1.3 + l.k)
		end
	end
end
-- Feijoada: o escuro era vapor; engrossa, rola e sobe
F.vapor = function(p: Frame, c1: Color3, _c2: Color3)
	local fundo = bloco(p, BREU, 1)
	fundo.Size = UDim2.fromScale(1.2, 1.2)
	fundo.Position = UDim2.fromScale(0.5, 0.5)
	local puf = {}
	for i = 1, 22 do
		puf[i] = bola(p, BREU:Lerp(c1, 0.1 + 0.24 * acaso(i * 3)), 2 + i % 3, 0.5)
	end
	return function(u: number, t: number)
		fundo.BackgroundTransparency = c01((u - 0.24) / 0.1)
		for i, f in puf do
			local x, y = ((i - 1) % 6 + 0.5) / 6, (math.floor((i - 1) / 6) + 0.5) / 4
			local nasce = suave(u / 0.26 - acaso(i) * 0.2)
			local vai = entra((u - 0.3 - (1 - y) * 0.22 + acaso(i * 7) * 0.05) / 0.5)
			local s = 0.62 * nasce * (1 + 0.1 * math.sin(t * 4 + i)) * (1 - vai * 0.45)
			f.Size = UDim2.fromScale(s, s)
			f.Position = UDim2.fromScale(x + math.sin(t * 2.3 + i) * 0.025 + vai * math.sin(i * 2.4) * 0.16, y - vai * 1.7)
		end
	end
end

-- Boitatá: contagem de rolo de filme, 3, 2, 1, e a cortina corre
F.cinema = function(p: Frame, c1: Color3, c2: Color3)
	local pregas = {}
	for i = 1, 16 do
		local f = bloco(p, Color3.fromRGB(122, 16, 40):Lerp(Color3.fromRGB(58, 6, 22), i % 2), 1, 0, 0.5)
		pregas[i] = f
	end
	local tela = bloco(p, BREU, 2)
	tela.Size = UDim2.fromScale(1.2, 1.2)
	tela.Position = UDim2.fromScale(0.5, 0.5)
	local roda = bola(tela, c1, 3, 0.42)
	roda.Position = UDim2.fromScale(0.5, 0.5)
	local dentro = bola(roda, c2, 4, 0.86)
	dentro.Position = UDim2.fromScale(0.5, 0.5)
	local pont = bloco(roda, Color3.fromRGB(60, 24, 10), 5)
	local n = letra(roda, "3", Color3.fromRGB(60, 24, 10), 6, 120)
	return function(u: number, t: number)
		local k = u / 0.2 -- cada número dura um quinto da cena
		tela.Visible = k < 3
		n.Text = tostring(math.max(1, 3 - math.floor(k)))
		n.Position = UDim2.fromScale(0.5 + math.sin(t * 47) * 0.004, 0.5 + math.cos(t * 39) * 0.006)
		local a = (k % 1) * math.pi * 2
		pont.Size = UDim2.fromScale(0.03, 0.43)
		pont.Position = UDim2.fromScale(0.5 + math.sin(a) * 0.21, 0.5 - math.cos(a) * 0.21)
		pont.Rotation = math.deg(a)
		local corre = suave((u - 0.62) / 0.38)
		for i, f in pregas do
			local esq = i <= 8
			local w = 0.0625 * (1 - 0.72 * corre)
			local x = if esq then (i - 1) * w - corre * 0.16 else 1 - (17 - i) * w + corre * 0.16
			f.Size = UDim2.new(w, 2, 1.2, 0)
			f.Position = UDim2.fromScale(x, 0.5 + math.sin(t * 5 + i) * 0.004)
		end
	end
end

-- Galo do Tempo: um raio parte o céu e os cacos despencam
F.raio = function(p: Frame, _c1: Color3, c2: Color3)
	local cacos = {}
	for i = 1, 24 do
		cacos[i] = bloco(p, BREU, 1)
	end
	local r1 = figura(p, Formas.get("raio"), c2, 3, 1.2)
	local r2 = figura(p, Formas.get("raio"), Color3.new(1, 1, 1), 4, 0.95)
	return function(u: number, _t: number)
		local bate = u > 0.12 and u < 0.42
		for _, r in { r1, r2 } do
			r.Visible = bate
			r.Position = UDim2.fromScale(0.42, 0.42)
			r.Rotation = 12
			r.ImageTransparency = c01((u - 0.22) / 0.2)
		end
		for i, f in cacos do
			local cx, cy = (i - 1) % 6, math.floor((i - 1) / 6)
			local q = c01((u - 0.2 - (math.abs(cx - 2) + (3 - cy)) * 0.045) / 0.45)
			local d = q * q
			f.Size = UDim2.new(1 / 6, 3, 0.25, 3)
			f.Position = UDim2.fromScale((cx + 0.5) / 6 + d * (acaso(i) - 0.5) * 0.3, (cy + 0.5) / 4 + d * 1.5 - q * 0.05)
			f.Rotation = d * (acaso(i * 3) - 0.5) * 240
		end
	end
end
-- Curupira: folhas cobrem o escuro e saem voando para trás, todas ao contrário
F.folhas = function(p: Frame, c1: Color3, _c2: Color3)
	local fundo = bloco(p, BREU, 1)
	fundo.Size = UDim2.fromScale(1.2, 1.2)
	fundo.Position = UDim2.fromScale(0.5, 0.5)
	local fs = {}
	for i = 1, 40 do
		fs[i] = figura(p, Formas.get("folha"), BREU:Lerp(c1, 0.08 + 0.4 * acaso(i * 5)), 2 + i % 4, 0.5)
	end
	return function(u: number, t: number)
		local cobre = suave(u / 0.34)
		fundo.BackgroundTransparency = c01((u - 0.34) / 0.08)
		for i, f in fs do
			local x, y = ((i - 1) % 8 + 0.5) / 8, (math.floor((i - 1) / 8) + 0.5) / 5
			local vai = entra((u - 0.38 - x * 0.2) / 0.42)
			local s = 0.54 * cobre * (1 - 0.3 * vai)
			f.Size = UDim2.fromScale(s, s)
			f.Position = UDim2.fromScale(x + vai * 1.7, y + math.sin(t * 3 + i) * 0.012 - vai * (0.2 + 0.5 * acaso(i)))
			f.Rotation = i * 47 + math.sin(t * 2 + i) * 6 - vai * 520
		end
	end
end
-- Lua: o ratinho come o escuro, quatro bocadas da direita para a esquerda
F.mordida = function(p: Frame, c1: Color3, _c2: Color3)
	local resto = bloco(p, BREU, 1, 1, 0.5)
	local borda = figura(p, Formas.get("mordida"), BREU, 1, 1)
	borda.AnchorPoint = Vector2.new(0, 0.5)
	local queijo = figura(p, Formas.get("mordida"), c1:Lerp(Color3.fromRGB(240, 210, 130), 0.4), 0, 1)
	queijo.AnchorPoint = Vector2.new(0, 0.5)
	local migas = {}
	for i = 1, 20 do
		migas[i] = bola(p, Color3.fromRGB(255, 236, 178), 3, 0.018 + 0.03 * acaso(i))
	end
	return function(u: number, _t: number)
		-- cada bocada: avança de uma vez e dá um tranco de volta
		local n = math.floor((u - 0.08) / 0.2)
		local q = c01(((u - 0.08) - n * 0.2) / 0.07)
		local comeu = if u < 0.08 then 0 else n + 1 - (1 - q) ^ 3
		local x = 0.94 - math.min(comeu, 5) * 0.245 + math.sin(q * math.pi) * 0.012
		if u < 0.08 then
			x = 1.2
		end
		local sobe = ((n % 2) - 0.5) * 0.09
		resto.Size = UDim2.fromScale(1.6, 1.5)
		resto.Position = UDim2.fromScale(x + 0.002, 0.5)
		borda.Size = UDim2.fromScale(0.375, 1.5)
		borda.Position = UDim2.fromScale(x, 0.5 + sobe)
		queijo.Size = borda.Size
		queijo.Position = UDim2.new(x, 12, 0.5 + sobe, 0)
		for i, m in migas do
			local k = i % 5
			local g = c01((u - 0.1 - k * 0.2) / 0.32)
			m.Visible = g > 0 and g < 1
			m.Position = UDim2.fromScale(0.94 - (k + 1) * 0.245 + 0.1 + (acaso(i) - 0.5) * 0.22 * (1 + g), 0.3 + acaso(i * 3) * 0.4 - g * 0.3 + g * g * 1.2)
		end
	end
end
-- Nuvem Chorona: o escuro escorre pela tela feito chuva no vidro
F.chuva = function(p: Frame, c1: Color3, _c2: Color3)
	local fios = {}
	for i = 1, 26 do
		local f = bloco(p, BREU, 1, 0.5, 0)
		local ponta = bloco(f, BREU, 1, 0.5, 0.5)
		ponta.Position = UDim2.fromScale(0.5, 0)
		ponta.Size = UDim2.new(1, 0, 0, 44)
		Ui.round(ponta)
		local brilho = bloco(f, c1, 2, 0.5, 0)
		brilho.Size = UDim2.new(0, 3, 0.12, 0)
		brilho.Position = UDim2.fromScale(0.72, 0.03)
		fios[i] = f
	end
	return function(u: number, _t: number)
		for i, f in fios do
			local q = c01((u - 0.4 * acaso(i * 3)) / 0.56) ^ 2
			f.Size = UDim2.new(1 / 26, 2, 1.4, 0)
			f.Position = UDim2.fromScale((i - 0.5) / 26, -0.2 + q * 1.5)
		end
	end
end
-- Sanfona: o fole enche, prende, enche de novo e abre
F.fole = function(p: Frame, c1: Color3, c2: Color3)
	local ds = {}
	for i = 1, 18 do
		local f = bloco(p, c1:Lerp(BREU, if i % 2 == 0 then 0.55 else 0.8), 1, 0, 0.5)
		local fio = bloco(f, c2, 2, 0, 0.5)
		fio.Size = UDim2.new(0, 3, 1, 0)
		fio.Position = UDim2.fromScale(0, 0.5)
		ds[i] = f
	end
	return function(u: number, _t: number)
		local respira = if u < 0.55 then math.sin(u / 0.55 * math.pi * 3) * 0.16 else 0
		local abre = entra((u - 0.52) / 0.48)
		for i, f in ds do
			local esq = i <= 9
			local k = if esq then i else 19 - i -- 1 = beirada, 9 = meio
			-- respirando, as dobras do meio alargam enquanto as da beira apertam
			local w = (1 / 18) * (1 - abre) * (1 + respira * ((k - 5) / 4))
			local x = (k - 1) / 18 * (1 - abre) * (1 + respira * (k - 10) / 8 * 0.5)
			f.Size = UDim2.new(w, 3, 1.2, 0)
			f.Position = UDim2.fromScale(if esq then x - abre * 0.06 else 1 - x - w + abre * 0.06, 0.5)
		end
	end
end
-- Pote de Sorvete (é feijão): a tela inteira era a tampa
F.tampa = function(p: Frame, c1: Color3, _c2: Color3)
	local t0 = bloco(p, c1:Lerp(BREU, 0.55), 2)
	t0.Size = UDim2.fromScale(1.3, 1.3)
	local risca = bloco(t0, c1:Lerp(BREU, 0.35), 3)
	risca.Size = UDim2.new(1, 0, 0, 34)
	risca.Position = UDim2.fromScale(0.5, 0.985)
	local a = letra(t0, "SORVETE", Color3.fromRGB(255, 244, 236), 4, 96)
	local b = letra(t0, "(mentira)", c1:Lerp(Color3.new(1, 1, 1), 0.5), 4, 30)
	local risco = bloco(t0, Color3.fromRGB(230, 40, 50), 5)
	risco.Rotation = -3
	local frio = {}
	for i = 1, 12 do
		frio[i] = bola(p, Color3.fromRGB(226, 246, 255), 1, 0.3)
	end
	return function(u: number, t: number)
		local sobe = entra((u - 0.5) / 0.5)
		local bate = if u > 0.36 and u < 0.52 then math.sin(t * 70) * 0.006 else 0
		t0.Position = UDim2.fromScale(0.5 + bate, 0.5 - sobe * 1.5)
		t0.Rotation = -sobe * 14
		a.Position = UDim2.fromScale(0.44, 0.46)
		risco.Position = UDim2.fromScale(0.44, 0.465)
		risco.Size = UDim2.new(0, 460 * suave((u - 0.12) / 0.14), 0, 11)
		b.Position = UDim2.fromScale(0.44, 0.58)
		b.TextTransparency = 1 - c01((u - 0.28) / 0.06)
		for i, f in frio do
			local q = c01((u - 0.5) / 0.5)
			local s = (0.2 + 0.2 * acaso(i)) * suave(q * 3) * (1 - q * 0.4)
			f.Size = UDim2.fromScale(s, s)
			f.Position = UDim2.fromScale((i - 0.5) / 12, 1.1 - sobe * 1.5 + acaso(i * 3) * 0.1 + math.sin(t * 3 + i) * 0.01)
			f.BackgroundTransparency = 0.25 + 0.75 * q * q
		end
	end
end
-- Onça da Meia-Noite: a tela é o olho dela, abrindo
F.olho = function(p: Frame, c1: Color3, _c2: Color3)
	local cima, baixo = bola(p, BREU, 1, 6), bola(p, BREU, 1, 6)
	local iris = bola(p, c1:Lerp(BREU, 0.5), 0, 0.1)
	local estrelas = {}
	for i = 1, 24 do
		estrelas[i] = figura(p, Formas.get("brilho"), Color3.fromRGB(216, 226, 255), 3, 0.03 + 0.03 * acaso(i))
		estrelas[i].Position = UDim2.fromScale(acaso(i * 3), acaso(i * 7))
	end
	return function(u: number, t: number)
		-- abre um dedo, fecha (piscou) e arregala
		local a = 0.09 * math.sin(c01(u / 0.4) * math.pi) + entra((u - 0.42) / 0.58) * 1.05
		cima.Position = UDim2.fromScale(0.42, 0.5 - 3 - a * 0.75)
		baixo.Position = UDim2.fromScale(0.42, 0.5 + 3 + a * 0.75)
		iris.Visible = false
		for i, e in estrelas do
			-- apagando uma por uma
			e.ImageTransparency = if u < i / 24 * 0.4 then 0.2 + 0.3 * math.sin(t * 5 + i) else 1
		end
	end
end
-- Lobisomem de Sexta: a folhinha corre até sexta e a sexta toma a tela
F.calendario = function(p: Frame, _c1: Color3, _c2: Color3)
	local fundo = bloco(p, BREU, 1)
	fundo.Size = UDim2.fromScale(1.2, 1.2)
	fundo.Position = UDim2.fromScale(0.5, 0.5)
	local folhas = {}
	for i, dia in { "SEXTA", "QUINTA", "QUARTA", "TERÇA", "SEGUNDA" } do
		local f = bloco(p, Color3.fromRGB(246, 240, 224), 1 + i)
		f.Size = UDim2.fromOffset(250, 230)
		local faixa = bloco(f, if i == 1 then Color3.fromRGB(196, 36, 40) else Color3.fromRGB(70, 78, 100), 2 + i, 0.5, 0)
		faixa.Size = UDim2.new(1, 0, 0, 52)
		faixa.Position = UDim2.fromScale(0.5, 0)
		letra(faixa, dia, Color3.new(1, 1, 1), 3 + i, 34)
		local n = letra(f, tostring(14 - i), if i == 1 then Color3.fromRGB(196, 36, 40) else Color3.fromRGB(40, 38, 50), 3 + i, 120)
		n.Position = UDim2.fromScale(0.5, 0.62)
		folhas[i] = { f = f, s = Ui.scaleOf(f) }
	end
	return function(u: number, t: number)
		for i, l in folhas do
			local vez = 5 - i -- segunda sai primeiro
			if i > 1 then
				local q = c01((u - 0.03 - vez * 0.085) / 0.15)
				l.f.Visible = q < 1
				l.f.Position = UDim2.new(0.42, q * q * 420 * (if i % 2 == 0 then 1 else -1), 0.46, -q * 90 + q * q * 620)
				l.f.Rotation = q * 140 * (if i % 2 == 0 then 1 else -1) + (i - 3) * 1.6
			else
				local cresce = suave((u - 0.44) / 0.15)
				local vai = entra((u - 0.58) / 0.3)
				l.s.Scale = 1 + cresce * 7.5
				l.f.Position = UDim2.fromScale(0.42 + math.sin(t * 60) * 0.004 * c01((u - 0.38) * 10) * (1 - cresce) + cresce * 0.08 + vai * 0.4, 0.46 + vai * 2.4)
				l.f.Rotation = vai * 34
				fundo.Visible = cresce < 0.95
			end
		end
	end
end
-- Saci: um redemoinho junta o escuro inteiro e vai embora com ele
F.redemoinho = function(p: Frame, c1: Color3, _c2: Color3)
	local voltas, folhas = {}, {}
	for i = 1, 18 do
		local f = bloco(p, BREU:Lerp(c1, if i % 2 == 0 then 0.1 else 0), 1 + i % 2)
		voltas[i] = { f = f, canto = Ui.round(f) }
	end
	for i = 1, 14 do
		folhas[i] = figura(p, Formas.get("folha"), Color3.fromRGB(120, 176, 74), 5, 0.06)
	end
	return function(u: number, t: number)
		local junta = suave(u / 0.55)
		local vai = entra((u - 0.55) / 0.45)
		local x0 = 0.42 + vai * 1.3
		for i, v in voltas do
			local f = v.f
			local y = (i - 0.5) / 18
			local largo = 0.07 + (1 - y) ^ 1.3 * 0.42 -- funil: largo em cima, fino embaixo
			local w = 1.4 + (largo - 1.4) * junta
			f.Size = UDim2.new(w, 0, 1 / 18, if junta > 0.05 then 8 else 3)
			f.Position = UDim2.fromScale((0.5 + (x0 - 0.5) * junta) + math.sin(t * 9 + i * 0.55) * 0.045 * junta, y)
			f.Rotation = math.sin(t * 9 + i * 0.55) * 5 * junta
			v.canto.CornerRadius = UDim.new(0.5 * junta, 0)
		end
		for i, l in folhas do
			local a = t * 8 + i * 1.7
			local y = (i / 14 + t * 0.2) % 1
			l.Position = UDim2.fromScale(x0 + math.sin(a) * (0.1 + (1 - y) * 0.26), y)
			l.Rotation = t * 300 + i * 40
			l.ImageTransparency = 1 - c01(junta * 2 - 1)
			l.ZIndex = if math.cos(a) > 0 then 5 else 0
		end
	end
end
-- Boto: o escuro era o chapéu dele. A câmera recua, o chapéu se mostra inteiro, cumprimenta e sai de cena
F.chapeu = function(p: Frame, c1: Color3, _c2: Color3)
	local g: Frame = Ui.new("Frame", { AnchorPoint = MEIO, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 1, Parent = p })
	local s = Ui.scaleOf(g)
	local feltro = BREU:Lerp(c1, 0.07)
	local copa = bloco(g, feltro, 2)
	copa.Size = UDim2.fromScale(1.5, 1.9)
	copa.Position = UDim2.fromScale(0.5, 0.4)
	Ui.new("UICorner", { CornerRadius = UDim.new(0.24, 0), Parent = copa })
	local vinco = bloco(g, BREU, 3)
	vinco.Size = UDim2.fromScale(0.5, 0.1)
	vinco.Position = UDim2.fromScale(0.5, -0.47)
	Ui.round(vinco)
	local fitaC = bloco(g, c1, 3)
	fitaC.Size = UDim2.fromScale(1.5, 0.3)
	fitaC.Position = UDim2.fromScale(0.5, 1.12)
	local laco = figura(g, Formas.get("coracao"), Color3.fromRGB(255, 240, 246), 4, 0.24)
	laco.Position = UDim2.fromScale(1.02, 1.12)
	local aba = bloco(g, BREU:Lerp(c1, 0.16), 4)
	aba.Size = UDim2.fromScale(2.7, 0.3)
	aba.Position = UDim2.fromScale(0.5, 1.36)
	Ui.round(aba)
	local brilho = bloco(aba, BREU:Lerp(c1, 0.42), 5)
	brilho.Size = UDim2.fromScale(0.86, 0.1)
	brilho.Position = UDim2.fromScale(0.5, 0.24)
	Ui.round(brilho)
	local coracoes = {}
	for i = 1, 9 do
		coracoes[i] = figura(p, Formas.get("coracao"), c1, 6, 0.05 + 0.05 * acaso(i))
	end
	return function(u: number, t: number)
		local longe = suave((u - 0.04) / 0.34)
		local aceno = math.sin(c01((u - 0.4) / 0.24) * math.pi * 2)
		local tira = entra((u - 0.62) / 0.38)
		s.Scale = 1 - 0.7 * longe
		g.Rotation = aceno * 13 - tira * 50
		g.Position = UDim2.fromScale(0.5 + tira * 0.75, 0.5 - 0.2 * longe - math.abs(aceno) * 0.03 - tira * 1.1)
		for i, c in coracoes do
			local q = c01((u - 0.42 - acaso(i) * 0.2) / 0.36)
			c.Visible = q > 0 and q < 1
			c.Position = UDim2.fromScale(0.5 + (acaso(i * 3) - 0.5) * 0.6 + math.sin(t * 4 + i) * 0.01, 0.8 - q * 0.6)
			c.ImageTransparency = q * q
		end
	end
end

-- pinturas feitas em ferramentas-teste/abertura (pinta.js)
local P_PORTA, P_OLHO, P_CHAVE, P_PAREDE = "rbxassetid://94908986218261", "rbxassetid://111523067899591", "rbxassetid://106589481617860", "rbxassetid://102348820223094"
local P_DENTE = { "rbxassetid://116262622829979", "rbxassetid://105756081486435" }
local P_TEJU = "rbxassetid://88759097319969"
local function pintura(p: Instance, id: string, z: number, ax: number?, ay: number?): ImageLabel
	return Ui.new("ImageLabel", { AnchorPoint = Vector2.new(ax or 0.5, ay or 0.5), BackgroundTransparency = 1, BorderSizePixel = 0, Image = id, ZIndex = z, Parent = p })
end

-- Cabra Cabriola: três batidas, um olho de pupila deitada aparece no visor, espia para os dois lados… a chave gira
-- sozinha do lado de dentro e a porta (com o desenho que a criança deixou de aviso) vem abaixo com parede e tudo
F.porta = function(p: Frame, c1: Color3, c2: Color3)
	local LARG = 0.31
	local fundo = bloco(p, BREU, 1)
	fundo.Size = UDim2.fromScale(1, 1)
	local paredes: { ImageLabel } = {}
	for s = 1, 2 do
		local f = pintura(p, P_PAREDE, 2, if s == 1 then 1 else 0, 0.5)
		f.Size = UDim2.fromScale(0.5, 1.12)
		paredes[s] = f
	end
	local cima = bloco(p, Color3.fromRGB(40, 24, 34), 3, 0.5, 1)
	local folha = pintura(p, P_PORTA, 4, 0, 0.5)
	local luz = bloco(p, c2, 4, 0.5, 0) -- a luz por baixo da porta
	local pes: { Frame } = {}
	for s = 1, 2 do -- a sombra de dois cascos na fresta
		pes[s] = bloco(luz, BREU, 5)
	end
	local olho = pintura(folha, P_OLHO, 5)
	local chave = pintura(folha, P_CHAVE, 6)
	chave.Size = UDim2.fromScale(0.215, 0.1075)
	chave.Position = UDim2.fromScale(0.859, 0.592)
	local toc: { TextLabel } = {}
	for i = 1, 3 do
		toc[i] = letra(p, "TOC", c1:Lerp(Color3.new(1, 1, 1), 0.65), 9, 40 + i * 12)
		toc[i].Size = UDim2.fromScale(0.3, 0.2)
		toc[i].Rotation = (i - 2) * 12
	end
	return function(u: number, t: number)
		local bate = 0
		for i, l in toc do
			local v = c01((u - (i - 1) * 0.1) / 0.09)
			local soco = if v > 0 and v < 1 then (1 - v) * math.sin(v * 22) else 0
			bate += soco
			l.TextTransparency = if v <= 0 then 1 else c01((u - (i - 1) * 0.1 - 0.05) / 0.1)
			l.Position = UDim2.fromScale(0.27 + (i % 2) * 0.46, 0.28 + i * 0.1 - v * 0.05)
		end
		local gira = suave((u - 0.38) / 0.1)
		local fresta = suave((u - 0.48) / 0.08) * 0.1 -- abre um dedo e para
		local cai = c01((u - 0.62) / 0.38) ^ 2.4
		folha.Size = UDim2.fromScale(LARG * (1 - fresta) * (1 + cai * 2.2), 1.02 + cai * 1.6)
		folha.Position = UDim2.fromScale(0.5 - LARG / 2 - cai * LARG * 1.1 + bate * 0.006, 0.52 + cai * 1.75)
		folha.Rotation = bate * 1.2 + cai * 13
		for s, f in paredes do
			local d = if s == 1 then -1 else 1
			f.Position = UDim2.fromScale(0.5 + d * (LARG / 2 + cai * 0.75) + bate * 0.002, 0.5)
			f.Rotation = d * cai * 7
		end
		fundo.BackgroundTransparency = if u > 0.48 then 1 else 0 -- quando a fresta abre, o que se vê já é o lado de lá
		cima.Size = UDim2.fromScale(LARG + 0.02, 0.6)
		cima.Position = UDim2.fromScale(0.5, 0.012 - cai * 0.7)
		luz.Size = UDim2.fromScale(LARG, 0.05)
		luz.Position = UDim2.fromScale(0.5, 0.965 + cai * 0.3)
		luz.BackgroundTransparency = 0.25 + 0.1 * math.sin(t * 9) + cai
		for s, f in pes do
			f.Size = UDim2.fromScale(0.13, 1)
			f.Position = UDim2.fromScale(0.5 + (s - 1.5) * 0.34 + math.sin(t * 2) * 0.03, 0.5)
			f.BackgroundTransparency = cai
		end
		chave.Rotation = gira * 90 + math.sin(t * 34) * 7 * gira * (1 - gira) * 4
		-- o olho só abre depois da segunda batida; espia para um lado, para o outro, pisca e encara
		local abre = suave((u - 0.13) / 0.06) * (if u > 0.3 and u < 0.33 then 0.08 else 1)
		local espia = if u < 0.22 then -1 elseif u < 0.3 then 1 else 0
		olho.Size = UDim2.fromScale(0.345, 0.1 * math.max(abre, 0.02))
		olho.Visible = abre > 0.03
		olho.Position = UDim2.fromScale(0.5 + espia * 0.018 + math.sin(t * 7) * 0.002, 0.362)
	end
end
-- Teju Jaguá: a gruta é uma boca. No escuro acendem um par de olhos, dois… sete; ela dá uma mordida e só então se abre
F.gruta = function(p: Frame, c1: Color3, _c2: Color3)
	local dentes: { { f: ImageLabel, i: number, cima: boolean, h: number } } = {}
	local fundo: { Frame } = {}
	for k = 1, 2 do
		fundo[k] = bloco(p, BREU, 1, 0.5, if k == 1 then 1 else 0)
		fundo[k].Size = UDim2.fromScale(1.4, 1)
	end
	for k = 1, 2 do
		for i = 1, 9 do
			local f = pintura(p, P_DENTE[1 + (i + k) % 2], if i % 2 == 0 then 4 else 3)
			f.SizeConstraint = Enum.SizeConstraint.RelativeYY
			table.insert(dentes, { f = f, i = i, cima = k == 1, h = 0.62 + 0.26 * acaso(i * 5 + k * 7) })
		end
	end
	local olhos: { { f: ImageLabel, x: number, y: number, n: number, s: number } } = {}
	local ONDE = { { 0.5, 0.53, 0.15 }, { 0.335, 0.45, 0.1 }, { 0.665, 0.45, 0.1 }, { 0.21, 0.55, 0.085 }, { 0.79, 0.55, 0.085 }, { 0.42, 0.36, 0.075 }, { 0.58, 0.36, 0.075 } }
	for i, o in ONDE do
		for s = 1, 2 do
			local f = pintura(p, P_TEJU, 2)
			f.SizeConstraint = Enum.SizeConstraint.RelativeYY
			if s == 1 then -- espelhado: a testa franzida aponta para o focinho
				f.ImageRectOffset, f.ImageRectSize = Vector2.new(256, 0), Vector2.new(-256, 256)
			end
			table.insert(olhos, { f = f, x = o[1] + (s - 1.5) * o[3] * 0.72, y = o[2], n = i, s = s })
		end
	end
	local mel: { ImageLabel } = {}
	for i = 1, 6 do
		mel[i] = figura(p, Formas.get("gota"), c1, 7, 0.05 + 0.03 * acaso(i * 9))
	end
	return function(u: number, t: number)
		local morde = suave((u - 0.5) / 0.055) -- os dentes batem
		local abre = c01((u - 0.62) / 0.38) ^ 1.9
		local ronca = if u > 0.54 and u < 0.72 then math.sin(t * 46) * 0.005 * (1 - c01((u - 0.54) / 0.18)) else 0
		for k, f in fundo do
			local d = if k == 1 then -1 else 1
			f.Position = UDim2.fromScale(0.5, 0.5 + d * (abre * 1.05 - 0.004) + ronca)
		end
		for _, q in dentes do
			local d = if q.cima then -1 else 1
			local atraso = 1 + 0.35 * (acaso(q.i * 11) - 0.5)
			local ponta = 0.17 + 0.05 * acaso(q.i * 3) - morde * 0.29 + math.sin(t * 1.4 + q.i) * 0.006 * (1 - morde) -- distância da ponta ao meio
			q.f.Size = UDim2.fromScale(q.h * 0.62, q.h)
			q.f.Position = UDim2.fromScale((q.i - 0.5) / 9 + (if q.cima then 0 else 0.055), 0.5 + d * (ponta + q.h / 2 + abre * 1.25 * atraso) + ronca * d)
			q.f.Rotation = (if q.cima then 0 else 180) + (acaso(q.i * 2 + d) - 0.5) * 9 + abre * d * 18 * (acaso(q.i) - 0.5)
			local claro = 0.42 + 0.2 * acaso(q.i * 13 + d) + 0.3 * morde
			q.f.ImageColor3 = Color3.new(claro, claro, claro)
		end
		for _, o in olhos do
			-- 1 par, depois 3, depois os 7; no fim todos arregalam e somem na mordida
			local hora = if o.n == 1 then 0.04 elseif o.n <= 3 then 0.15 + o.n * 0.012 else 0.24 + (o.n - 3) * 0.03
			local a = suave((u - hora) / 0.05) * (1 - suave((u - 0.53) / 0.03))
			local pisca = if math.sin(t * 1.7 + o.n * 2.4) > 0.985 then 0.1 else 1
			local sz = ONDE[o.n][3] * (1 + 0.22 * suave((u - 0.44) / 0.06))
			o.f.Size = UDim2.fromScale(sz, sz * math.max(a * pisca, 0.02))
			o.f.Position = UDim2.fromScale(o.x + math.sin(t * 1.3 + o.n) * 0.004, o.y + math.sin(t * 1.6 + o.n) * 0.006)
			o.f.Visible = a > 0.03
		end
		for i, m in mel do
			local v = c01((u - 0.3 - acaso(i) * 0.2) / 0.3)
			m.Visible = v > 0 and v < 1
			m.Position = UDim2.fromScale(0.12 + 0.76 * acaso(i * 4), 0.1 + v * v * 0.95)
		end
	end
end

-- Arraia do Arraial: o céu de São João é uma colcha de retalhos. As lanterninhas acendem uma a uma, as estrelas da colcha
-- se costuram numa arraia, ela bate asa duas vezes e sobe levando o céu inteiro pela barra de bandeirinhas
local P_CEU, P_COSTURA = "rbxassetid://127977775493853", "rbxassetid://88966009854607"
local P_LANT = { "rbxassetid://89474001273658", "rbxassetid://117158192822036", "rbxassetid://105674278423163" } -- duas acesas e uma apagada
F.colcha = function(p: Frame, _c1: Color3, _c2: Color3)
	local N = 32
	local tiras: { ImageLabel } = {}
	for k = 1, N do -- em tiras, para o pano ondular de verdade
		local f = pintura(p, P_CEU, 2, 0, 0)
		f.ImageRectOffset, f.ImageRectSize = Vector2.new((k - 1) * 1024 / N, 0), Vector2.new(1024 / N, 800)
		f.Size = UDim2.new(1 / N, 1, 1.05, 0)
		tiras[k] = f
	end
	local ONDE = { { 0.12, 0.2 }, { 0.88, 0.16 }, { 0.27, 0.34 }, { 0.73, 0.3 }, { 0.07, 0.5 }, { 0.93, 0.47 }, { 0.36, 0.1 }, { 0.62, 0.08 }, { 0.2, 0.62 }, { 0.8, 0.62 } }
	local lant: { { apaga: ImageLabel, acesa: ImageLabel } } = {}
	for k in ONDE do
		local q = { apaga = pintura(p, P_LANT[3], 3, 0.5, 0), acesa = pintura(p, P_LANT[1 + k % 2], 4, 0.5, 0) }
		for _, f in { q.apaga, q.acesa } do
			f.SizeConstraint = Enum.SizeConstraint.RelativeYY
			f.Size = UDim2.fromScale(0.17, 0.216)
		end
		lant[k] = q
	end
	local bicho = pintura(p, P_COSTURA, 5)
	bicho.SizeConstraint = Enum.SizeConstraint.RelativeYY
	return function(u: number, t: number)
		local sobe = c01((u - 0.64) / 0.36) ^ 1.8
		local puxa = suave((u - 0.6) / 0.06) * (1 - sobe) -- o tranco antes de ir
		for k, f in tiras do
			local x = (k - 0.5) / N
			local onda = math.sin(t * 1.9 + x * 6) * 0.006 + math.sin(t * 7 + x * 11) * 0.02 * (puxa + sobe)
			local meio = 1 - math.abs(x - 0.5) * 2 -- o meio sobe primeiro: é por ali que ela puxa
			f.Position = UDim2.fromScale((k - 1) / N, -0.03 + onda - 0.03 * puxa * meio - sobe * (1.16 + 0.42 * meio))
		end
		for k, q in lant do
			local o = ONDE[k]
			local hora = 0.05 + 0.032 * k
			local v = c01((u - hora) / 0.04)
			local treme = if v > 0 and v < 1 then math.sin(u * 900) * 0.35 else 0 -- a chama pega falhando
			local meio = 1 - math.abs(o[1] - 0.5) * 2
			local pos = UDim2.fromScale(o[1], o[2] - 0.08 - sobe * (1.2 + 0.4 * meio))
			local giro = math.sin(t * 1.6 + k * 1.9) * (4 + 14 * sobe)
			q.apaga.Position, q.acesa.Position = pos, pos
			q.apaga.Rotation, q.acesa.Rotation = giro, giro
			q.acesa.ImageTransparency = c01(1 - v - treme)
			local incha = 1 + 0.12 * math.sin(c01((u - hora) / 0.09) * math.pi)
			q.acesa.Size = UDim2.fromScale(0.17 * incha, 0.216 * incha)
		end
		local surge = suave((u - 0.38) / 0.12)
		local asa = math.sin(c01((u - 0.5) / 0.16) * math.pi * 4) -- duas batidas
		local lado = 0.5 * (0.7 + 0.3 * surge) * (1 + sobe * 1.3)
		bicho.Size = UDim2.fromScale(lado * (1 - 0.16 * math.abs(asa)), lado * (1 + 0.05 * asa))
		bicho.Position = UDim2.fromScale(0.5 + math.sin(t * 1.1) * 0.006, 0.5 - 0.025 * asa - sobe * 1.6)
		bicho.ImageTransparency = 1 - surge
		bicho.Rotation = math.sin(t * 1.4) * 2.5
	end
end
-- Boi de Fitas: cortina de fitas bordadas. Cada batida de matraca dá um tranco nelas; na fresta aparece uma estrela,
-- dois olhos, dois chifres… ele abaixa a cabeça e vem, e as fitas voam para os lados
local P_FITA = { "rbxassetid://85448881276392", "rbxassetid://110454909038900", "rbxassetid://128626654459703", "rbxassetid://130694982944154" }
local P_BOI = "rbxassetid://133129418824315"
F.fitas = function(p: Frame, _c1: Color3, _c2: Color3)
	local fundo = bloco(p, BREU, 1, 0, 0)
	fundo.Size = UDim2.fromScale(1, 1)
	local boi = pintura(p, P_BOI, 2)
	boi.SizeConstraint = Enum.SizeConstraint.RelativeYY
	local fitas: { { f: ImageLabel, x: number, tras: boolean, n: number } } = {}
	for camada = 1, 2 do
		local n = if camada == 1 then 10 else 11
		for k = 1, n do
			table.insert(fitas, { f = pintura(p, P_FITA[1 + (k * (if camada == 1 then 3 else 1) + camada) % 4], 2 + camada), x = (k - 0.5) / n, tras = camada == 1, n = k })
		end
	end
	local BATE = { 0.07, 0.15, 0.23, 0.27, 0.35, 0.43 }
	return function(u: number, t: number)
		local tranco, acende = 0, 0
		for i, h in BATE do
			local v = (u - h) / 0.075
			if v > 0 and v < 1 then
				tranco += math.sin(v * math.pi * 2) * (1 - v) * (if i % 2 == 0 then -1 else 1)
				acende = math.max(acende, 1 - v)
			end
		end
		local tam = p.AbsoluteSize
		local asp = if tam.X > 0 and tam.Y > 0 then tam.X / tam.Y else 1.8
		local fresta = suave((u - 0.37) / 0.12) * 0.5
		local vem = c01((u - 0.66) / 0.34) ^ 1.6
		for _, q in fitas do
			local d = if q.x < 0.5 then -1 else 1
			local perto = 1 - math.abs(q.x - 0.5) * 2 -- as do meio abrem mais
			local larg = (if q.tras then 0.13 else 0.122) * (1 - 0.35 * vem)
			local ang = math.sin(t * 1.5 + q.n * 1.7 + (if q.tras then 2 else 0)) * 1.3 + tranco * (3.2 + perto * 2) * (if q.tras then -0.7 else 1)
			ang -= d * (fresta * (10 + 36 * perto ^ 2) + vem * (58 + 34 * perto)) -- na tela, giro negativo joga a ponta para a direita
			local comp = 1.24 + (if q.tras then 0.1 else 0) + 0.05 * acaso(q.n * 3)
			local r = math.rad(ang)
			local alto = -0.1 - vem * 0.42
			q.f.Size = UDim2.fromScale(larg, comp)
			q.f.Rotation = ang
			q.f.Position = UDim2.fromScale(q.x - math.sin(r) * comp / 2 / asp, alto + math.cos(r) * comp / 2)
			local claro = (if q.tras then 0.34 else 0.62) + acende * 0.38 + vem * 0.2
			q.f.ImageColor3 = Color3.new(math.min(claro, 1), math.min(claro, 1), math.min(claro * 1.04, 1))
		end
		-- ele: primeiro só respira no escuro, depois baixa a cabeça e vem
		local ve = suave((u - 0.4) / 0.08)
		local baixa = suave((u - 0.56) / 0.09)
		local lado = 0.62 + math.sin(t * 2.6) * 0.008 - baixa * 0.05 + vem * 3.4
		boi.Size = UDim2.fromScale(lado, lado * (1 - baixa * 0.1 * (1 - vem)))
		boi.Position = UDim2.fromScale(0.5 + tranco * 0.004, 0.5 + baixa * 0.05 + vem * 0.35)
		boi.Rotation = math.sin(t * 1.3) * 1.6 * (1 - vem)
		boi.ImageTransparency = math.max(1 - ve, c01((u - 0.78) / 0.14))
		fundo.BackgroundTransparency = c01((u - 0.76) / 0.12)
	end
end

function Abertura.nova(pai: Instance, jeito: string, c1: Color3, c2: Color3, z: number): (Frame, Draw)
	local p: Frame = Ui.new("Frame", { Name = "Abertura", AnchorPoint = MEIO, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 200, 1, 200), BackgroundTransparency = 1, ZIndex = z, Parent = pai })
	local faz = F[jeito] or F.mare
	local draw = faz(p, c1, c2)
	draw(0, 0)
	return p, draw
end
Abertura._jeitos = F

-- quanto cada uma dura: as que contam uma historinha precisam de mais tempo que um simples rasgo
local DURA: { [string]: number } = { colcha = 2.4, fitas = 2.2, porta = 1.9, gruta = 1.9 }
function Abertura.dura(jeito: string?): number
	return if jeito then DURA[jeito] or 1.15 else 1.15
end

return Abertura

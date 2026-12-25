--!strict
-- O que o ovo apronta ANTES de abrir. São oito jeitos de nascer (batuque, queda, rolada, pião, lamparina, espiada,
-- soluço, sopro); cada Treco tem o seu, com o próprio tempo, o lado da tela, como o cenário chega e como ele entra.
-- Todos têm a mesma espinha: o ovo mexe, racha três vezes, PARA (é a pausa que prende) e só então abre.
-- Tudo é função do tempo: dá para fotografar qualquer instante.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cascas = require(ReplicatedStorage.Shared.Cascas)
local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Ui = require(script.Parent.Ui)

local Parto = {}

-- x, y em alturas de ovo (y para cima), rot/giro em graus, s = barriga (1 = normal, >1 estufa),
-- racha 0..3, luz 0..1 do cenário, sombra = o vulto dele lá dentro, olho = quanto o buraco abriu
export type Pose = { x: number, y: number, rot: number, giro: number, s: number, racha: number, luz: number, brilho: number, sombra: number, chuta: number, olho: number, olhoX: number, zoom: number }
export type Som = { t: number, n: string, v: number, p: number? }
export type Plano = { jeito: string, abre: number, sons: { Som }, pose: (t: number) -> Pose, entrada: string, lado: number, palco: string }
type Faz = (W: number, D: number, s: { Som }) -> (t: number, p: Pose) -> ()

local function c01(x: number): number
	return math.clamp(x, 0, 1)
end
local function suave(x: number): number
	local u = c01(x)
	return u * u * (3 - 2 * u)
end
local function bate(d: number, k: number): number -- pancada que se apaga
	return if d < 0 then 0 else math.exp(-d * k)
end
local function tempos(W: number, f: { number }): { number }
	local r = {}
	for i, x in f do
		r[i] = x * W
	end
	return r
end
local function ultimo(q: { number }, t: number): (number, number)
	local n, at = 0, 0
	for i, x in q do
		if t >= x then
			n, at = i, x
		end
	end
	return n, t - at
end
local function trinca(s: { Som }, a: number, b: number, c: number)
	table.insert(s, { t = a, n = "ov_racha1", v = 0.7 })
	table.insert(s, { t = b, n = "ov_racha1", v = 0.8, p = 0.9 })
	table.insert(s, { t = c, n = "ov_racha2", v = 0.9 })
end
local function fase(t: number, a: number, b: number, c: number): number
	return if t >= c then 3 elseif t >= b then 2 elseif t >= a then 1 else 0
end

local J: { [string]: Faz } = {}

-- pula no ritmo: três, três, dois, e vai apertando
J.batuque = function(W: number, _D: number, s: { Som })
	local q = tempos(W, { 0.12, 0.27, 0.42, 0.54, 0.63, 0.72, 0.8, 0.87, 0.93, 0.98 })
	for i, x in q do
		local forte = i == 1 or i == 4 or i == 6 or i == 8 or i == 10
		table.insert(s, { t = x, n = if forte then "ov_zabumba" else "ov_triangulo", v = if forte then 0.8 else 0.4 })
	end
	trinca(s, q[4], q[7], q[10])
	return function(t: number, p: Pose)
		local n, d = ultimo(q, t)
		if n > 0 then
			local vao = (q[n + 1] or W + 0.2) - q[n]
			local alto = math.min(0.24, vao * 0.92)
			p.y = math.sin(math.pi * c01(d / alto)) * (0.1 + 0.018 * n)
			p.rot = (if n % 2 == 0 then 1 else -1) * (5 + n * 0.9) * bate(d, 5)
			p.s = 1 + 0.15 * bate(d, 16) - 0.05 * math.sin(math.pi * c01(d / alto))
			p.zoom = 0.02 * n
		end
		p.racha = fase(t, q[4], q[7], q[10])
	end
end

-- despenca do alto e quica quatro vezes; a cada tombo, uma rachadura
J.queda = function(W: number, _D: number, s: { Som })
	local q = tempos(W, { 0.24, 0.52, 0.71, 0.83 })
	table.insert(s, { t = 0.02, n = "ov_cai", v = 0.6 })
	for i, x in q do
		table.insert(s, { t = x, n = "ov_quica", v = 1 - i * 0.14, p = 1 + i * 0.07 })
	end
	trinca(s, q[1], q[2], q[4])
	return function(t: number, p: Pose)
		local n, d = ultimo(q, t)
		if n == 0 then
			local u = t / q[1]
			p.y = 3.4 * (1 - u * u)
			p.rot = 150 * (1 - u)
			p.s = 0.93
		else
			local vao = (q[n + 1] or q[n] + 0.12) - q[n]
			local u = c01(d / vao)
			p.y = 4 * u * (1 - u) * ({ 0.85, 0.36, 0.14, 0.03 })[n]
			p.s = 1 + 0.26 * bate(d, 15) / n
			p.rot = (if n % 2 == 0 then -1 else 1) * 13 / n * math.sin(math.min(d, 1.4) * 9) * bate(d, 2.6)
			p.x = 0.02 * math.sin(d * 60) * bate(d, 12)
		end
		p.racha = fase(t, q[1], q[2], q[4])
	end
end

-- vem rolando de fora, passa do ponto, volta e se ajeita em pé
J.rola = function(W: number, _D: number, s: { Som })
	table.insert(s, { t = 0.06, n = "ov_rola", v = 0.9, p = math.clamp(1.1 / (0.55 * W), 0.6, 1.4) })
	local a, b, c = W * 0.56, W * 0.76, W * 0.94
	table.insert(s, { t = a, n = "ov_quica", v = 0.6, p = 1.2 })
	table.insert(s, { t = b, n = "ov_toc2", v = 0.8 })
	trinca(s, a + 0.02, b + 0.02, c)
	return function(t: number, p: Pose)
		local u = c01(t / (0.56 * W))
		local volta = c01((t - 0.56 * W) / (0.18 * W))
		-- 0,22 além do ponto, e volta
		p.x = if u < 1 then -3.6 + 3.82 * (1 - (1 - u) ^ 2.4) else 0.22 * (1 - suave(volta))
		local g = p.x / 0.43
		p.rot = -math.deg(g)
		p.y = math.sqrt((0.5 * math.cos(g)) ^ 2 + (0.39 * math.sin(g)) ^ 2) - 0.5
		local d = t - 0.74 * W
		if d > 0 then
			p.rot += 11 * math.sin(d * 13) * bate(d, 3.2)
		end
		p.s = 1 + 0.1 * bate(t - b, 14)
		p.racha = fase(t, a + 0.02, b + 0.02, c)
	end
end

-- gira como pião, bambeia, tomba de lado. Silêncio. Aí batem de dentro
J.piao = function(W: number, _D: number, s: { Som })
	table.insert(s, { t = 0.05, n = "ov_piao", v = 0.9, p = math.clamp(1.7 / (0.66 * W), 0.65, 1.35) })
	local a, b, c = W * 0.74, W * 0.86, W * 0.96
	table.insert(s, { t = a, n = "ov_toc1", v = 0.9 })
	table.insert(s, { t = b, n = "ov_toc2", v = 0.95 })
	trinca(s, a + 0.02, b + 0.02, c)
	local tomba = W * 0.6
	return function(t: number, p: Pose)
		local u = c01(t / tomba)
		p.giro = 2600 * (u - u * u * 0.5)
		local bamba = u ^ 3 * 17
		p.rot = math.sin(t * (15 - 9 * u)) * bamba
		p.x = math.cos(t * (15 - 9 * u)) * bamba * 0.006
		local d = t - tomba
		if d > 0 then
			local e = c01(d / 0.2)
			p.rot = p.rot * (1 - e) + 74 * e * e + 7 * math.sin(math.max(0, d - 0.2) * 16) * bate(d - 0.2, 5) * (if d > 0.2 then 1 else 0)
			p.y = -0.11 * e * e
		end
		p.s = 1 + 0.09 * bate(t - a, 15) + 0.12 * bate(t - b, 15) + 0.14 * bate(t - c, 15)
		p.rot += 8 * bate(t - a, 10) - 11 * bate(t - b, 10)
		p.racha = fase(t, a + 0.02, b + 0.02, c)
	end
end

-- no escuro, uma lâmpada atrás da casca: dá para ver o vulto dele se mexendo. Ele chuta. A luz apaga
J.lamparina = function(W: number, D: number, s: { Som })
	local q = tempos(W, { 0.34, 0.52, 0.66, 0.78, 0.86, 0.93 })
	table.insert(s, { t = 0.14 * W, n = "ov_lampada", v = 0.8 })
	for i, x in q do
		table.insert(s, { t = x, n = "ov_toc" .. tostring(1 + i % 3), v = 0.6 + i * 0.05, p = 0.8 })
	end
	table.insert(s, { t = W, n = "ov_apaga", v = 0.8 })
	trinca(s, q[3], q[5], D - 0.12)
	return function(t: number, p: Pose)
		local acesa = if t < 0.14 * W or t >= W then 0 else 1
		if t > 0.14 * W and t < 0.14 * W + 0.16 then -- a lâmpada velha pisca antes de firmar
			acesa = if math.floor((t - 0.14 * W) * 26) % 2 == 0 then 1 else 0.25
		end
		p.luz = 0.1 + 0.1 * acesa
		p.brilho = acesa * (0.92 + 0.08 * math.sin(t * 23))
		p.sombra = acesa
		local n, d = ultimo(q, t)
		if n > 0 then
			local lado = if n % 2 == 0 then 1 else -1
			p.chuta = lado * bate(d, 9)
			p.rot = lado * (5 + n) * bate(d, 8)
			p.x = lado * 0.03 * bate(d, 9)
			p.s = 1 + 0.06 * bate(d, 14)
		end
		p.racha = fase(t, q[3], q[5], D - 0.12)
	end
end

-- abre um furinho e dois olhos espiam: para um lado, para o outro, e aí te veem
J.espia = function(W: number, _D: number, s: { Som })
	local a = W * 0.2
	for k, x in { 0.08, 0.14, 0.2 } do
		table.insert(s, { t = x * W, n = "ov_toc1", v = 0.5 + k * 0.12, p = 1.15 })
	end
	table.insert(s, { t = W * 0.36, n = "ov_olho", v = 0.7 })
	table.insert(s, { t = W * 0.8, n = "ov_olho", v = 0.7, p = 1.35 })
	table.insert(s, { t = W * 0.9, n = "ov_toc3", v = 0.9 })
	trinca(s, a, W * 0.3, W * 0.95)
	return function(t: number, p: Pose)
		local u = t / W
		p.olho = suave((u - 0.3) / 0.05) * (1 - c01((u - 0.86) / 0.03))
		local pisca = 1
		for _, x in { 0.44, 0.57, 0.76 } do
			pisca = math.min(pisca, math.clamp(math.abs(u - x) * W / 0.07, 0.06, 1))
		end
		p.olho *= pisca
		p.olhoX = if u < 0.45 then -suave((u - 0.37) / 0.04) elseif u < 0.6 then -1 + 2 * suave((u - 0.46) / 0.04) else 1 - suave((u - 0.68) / 0.03)
		for _, x in { 0.08, 0.14, 0.2 } do
			p.rot += 6 * bate(t - x * W, 14)
		end
		local susto = t - W * 0.8 -- te viu
		if susto > 0 then
			p.y = 0.16 * math.sin(math.pi * c01(susto / 0.18))
			p.x = 0.022 * math.sin(t * 70) * c01(susto / 0.1)
			p.s = 1 + 0.1 * bate(susto - 0.18, 12)
		end
		p.rot += p.olhoX * 5 * p.olho
		p.zoom = 0.16 * suave((u - 0.25) / 0.4)
		p.racha = fase(t, a, W * 0.3, W * 0.95)
	end
end

-- soluço: nunca se sabe quando vem o próximo, e cada um é maior
J.soluco = function(W: number, _D: number, s: { Som })
	local q = tempos(W, { 0.14, 0.36, 0.45, 0.68, 0.86, 0.95 })
	for i, x in q do
		table.insert(s, { t = x, n = "ov_solu", v = 0.55 + i * 0.07, p = 0.92 + (i % 3) * 0.09 })
	end
	trinca(s, q[2], q[4], q[6])
	return function(t: number, p: Pose)
		local n, d = ultimo(q, t)
		if n > 0 then
			local h = 0.12 + n * 0.055
			local ar = 0.17 + n * 0.02
			p.y = math.sin(math.pi * c01(d / ar)) * h
			p.s = 0.94 + 0.06 * c01(d / ar) + 0.17 * bate(d - ar, 13)
			p.rot = (if n % 2 == 0 then -1 else 1) * (4 + n * 2) * math.sin(math.pi * c01(d / (ar * 2)))
			p.x = (if n % 2 == 0 then 0.05 else -0.05) * suave(d / ar)
		end
		p.racha = fase(t, q[2], q[4], q[6])
	end
end

-- respira fundo três vezes, cada uma maior, e segura
J.sopro = function(W: number, D: number, s: { Som })
	local q = tempos(W, { 0.1, 0.4, 0.7 })
	for i, x in q do
		table.insert(s, { t = x, n = "ov_sopro", v = 0.6 + i * 0.12, p = 1.12 - i * 0.12 })
	end
	trinca(s, q[2] + 0.14 * W, q[3] + 0.12 * W, W)
	return function(t: number, p: Pose)
		local n, d = ultimo(q, t)
		if n > 0 then
			local dur = 0.3 * W
			local cheio = ({ 0.1, 0.2, 0.34 })[n]
			local u = d / dur
			local ar = if n < 3 then (if u < 0.6 then suave(u / 0.6) else 1 - suave((u - 0.6) / 0.4)) else suave(u / 0.85)
			p.s = 1 + cheio * ar
			p.x = 0.014 * math.sin(t * 75) * (if n == 3 then ar else 0)
			p.rot = 2.4 * math.sin(t * 61) * (if n == 3 then ar else 0)
		end
		if t > W then -- segura o ar até não dar mais
			p.s = 1.34 + 0.1 * c01((t - W) / (D - W))
		end
		p.racha = fase(t, q[2] + 0.14 * W, q[3] + 0.12 * W, W)
	end
end

------------------------------------------------------------------ quem nasce como
-- v = ritmo (maior é mais demorado). lado = 1 põe o bicho à direita (só cenário sem nada escrito pode espelhar)
type Quem = { j: string, e: string, v: number, lado: number, palco: string }
local QUEM: { [string]: Quem } = {
	chinelo = { j = "queda", e = "cai", v = 0.9, lado = -1, palco = "trilho" },
	coxinha = { j = "batuque", e = "pula", v = 0.95, lado = -1, palco = "dobra" },
	paodequeijo = { j = "sopro", e = "cresce", v = 1, lado = 1, palco = "mergulho" },
	brigadeiro = { j = "rola", e = "rodopia", v = 1, lado = 1, palco = "dobra" },
	calango = { j = "espia", e = "lado", v = 1, lado = 1, palco = "trilho" },
	joaninha = { j = "soluco", e = "cai", v = 1.05, lado = -1, palco = "dobra" },
	sapo = { j = "soluco", e = "pula", v = 0.95, lado = 1, palco = "mergulho" },
	sagui = { j = "espia", e = "cai", v = 0.86, lado = -1, palco = "dobra" },
	caramelo = { j = "batuque", e = "lado", v = 1.05, lado = -1, palco = "trilho" },
	ventilador = { j = "piao", e = "rodopia", v = 1, lado = -1, palco = "trilho" },
	panela = { j = "sopro", e = "pula", v = 0.9, lado = -1, palco = "dobra" },
	orelhao = { j = "espia", e = "cresce", v = 1.05, lado = -1, palco = "mergulho" },
	galinha = { j = "batuque", e = "lado", v = 0.9, lado = 1, palco = "dobra" },
	picole = { j = "soluco", e = "cresce", v = 1.1, lado = -1, palco = "trilho" },
	melancia = { j = "rola", e = "pula", v = 1.05, lado = -1, palco = "trilho" },
	vagalume = { j = "lamparina", e = "cresce", v = 1, lado = 1, palco = "mergulho" },
	galocha = { j = "queda", e = "pula", v = 1, lado = -1, palco = "dobra" },
	preguica = { j = "espia", e = "cresce", v = 1.4, lado = -1, palco = "mergulho" },
	queroquero = { j = "batuque", e = "cai", v = 0.85, lado = -1, palco = "trilho" },
	tatubola = { j = "rola", e = "rodopia", v = 0.85, lado = -1, palco = "dobra" },
	maritaca = { j = "espia", e = "lado", v = 0.9, lado = -1, palco = "trilho" },
	tamandua = { j = "soluco", e = "lado", v = 1.15, lado = -1, palco = "mergulho" },
	calhambeque = { j = "rola", e = "lado", v = 1.1, lado = -1, palco = "trilho" },
	capivara = { j = "sopro", e = "cresce", v = 1.3, lado = -1, palco = "mergulho" },
	tucano = { j = "batuque", e = "rodopia", v = 1.1, lado = 1, palco = "dobra" },
	pastel = { j = "sopro", e = "cai", v = 1, lado = -1, palco = "trilho" },
	piranha = { j = "espia", e = "lado", v = 0.95, lado = -1, palco = "mergulho" },
	mandacaru = { j = "piao", e = "cresce", v = 1.15, lado = 1, palco = "dobra" },
	morcego = { j = "lamparina", e = "cai", v = 1.05, lado = -1, palco = "mergulho" },
	frevo = { j = "piao", e = "rodopia", v = 0.85, lado = 1, palco = "trilho" },
	gatochoque = { j = "queda", e = "lado", v = 0.95, lado = 1, palco = "mergulho" },
	urubu = { j = "lamparina", e = "lado", v = 1.15, lado = -1, palco = "trilho" },
	jacare = { j = "espia", e = "pula", v = 1.2, lado = 1, palco = "mergulho" },
	arara = { j = "batuque", e = "cresce", v = 1.05, lado = -1, palco = "trilho" },
	loboguara = { j = "queda", e = "lado", v = 1.1, lado = -1, palco = "mergulho" },
	mariposa = { j = "lamparina", e = "rodopia", v = 1.1, lado = 1, palco = "mergulho" },
	pintolixo = { j = "soluco", e = "pula", v = 0.8, lado = 1, palco = "trilho" },
	barata = { j = "rola", e = "lado", v = 0.75, lado = 1, palco = "dobra" },
	ursoisopor = { j = "sopro", e = "cresce", v = 1.2, lado = 1, palco = "trilho" },
	porcoespiga = { j = "batuque", e = "pula", v = 0.8, lado = 1, palco = "dobra" },
	tartaruga = { j = "espia", e = "cresce", v = 1.35, lado = 1, palco = "mergulho" },
	quati = { j = "queda", e = "lado", v = 0.95, lado = 1, palco = "trilho" },
	polvo = { j = "rola", e = "cresce", v = 1.05, lado = 1, palco = "mergulho" },
	jegue = { j = "batuque", e = "rodopia", v = 1, lado = 1, palco = "trilho" },
	morsa = { j = "sopro", e = "cai", v = 1.1, lado = 1, palco = "dobra" },
	tanajura = { j = "queda", e = "rodopia", v = 0.95, lado = 1, palco = "dobra" },
	ourico = { j = "rola", e = "cai", v = 0.8, lado = 1, palco = "dobra" },
	siri = { j = "batuque", e = "lado", v = 0.8, lado = -1, palco = "trilho" },
	anta = { j = "sopro", e = "cresce", v = 1.05, lado = 1, palco = "dobra" },
	coruja = { j = "soluco", e = "pula", v = 1.1, lado = -1, palco = "trilho" },
	jabuti = { j = "piao", e = "cresce", v = 1.4, lado = 1, palco = "trilho" },
	peixeboi = { j = "queda", e = "cai", v = 1.15, lado = 1, palco = "mergulho" },
	-- superiores: o ovo se mexe no breu e a luz apaga; quem abre a cena é a Abertura de cada um
	saci = { j = "piao", e = "pula", v = 0.9, lado = 1, palco = "mergulho" },
	boto = { j = "rola", e = "pula", v = 1, lado = -1, palco = "mergulho" },
	caixadagua = { j = "sopro", e = "pula", v = 1, lado = 1, palco = "mergulho" },
	feijoada = { j = "soluco", e = "pula", v = 0.9, lado = 1, palco = "mergulho" },
	potefeijao = { j = "espia", e = "pula", v = 1, lado = -1, palco = "mergulho" },
	sanfona = { j = "sopro", e = "pula", v = 1.05, lado = -1, palco = "mergulho" },
	rasgamortalha = { j = "lamparina", e = "pula", v = 1, lado = -1, palco = "mergulho" },
	oncapreta = { j = "espia", e = "pula", v = 1.1, lado = 1, palco = "mergulho" },
	lobisomem = { j = "batuque", e = "pula", v = 1, lado = -1, palco = "mergulho" },
	lua = { j = "queda", e = "pula", v = 0.95, lado = 1, palco = "mergulho" },
	nuvem = { j = "soluco", e = "pula", v = 1.05, lado = -1, palco = "mergulho" },
	curupira = { j = "rola", e = "pula", v = 0.9, lado = 1, palco = "mergulho" },
	galotempo = { j = "queda", e = "pula", v = 1.05, lado = -1, palco = "mergulho" },
	cabriola = { j = "soluco", e = "pula", v = 1.1, lado = 1, palco = "mergulho" },
	arraia = { j = "lamparina", e = "pula", v = 1.05, lado = 1, palco = "mergulho" },
	boifitas = { j = "batuque", e = "pula", v = 1, lado = 1, palco = "mergulho" },
	teju = { j = "batuque", e = "pula", v = 1.15, lado = -1, palco = "mergulho" },
	mula = { j = "batuque", e = "pula", v = 0.85, lado = 1, palco = "mergulho" },
	boitata = { j = "lamparina", e = "pula", v = 1.05, lado = -1, palco = "mergulho" },
	mapinguari = { j = "piao", e = "pula", v = 1.1, lado = 1, palco = "mergulho" },
	boiuna = { j = "sopro", e = "pula", v = 1.1, lado = 1, palco = "mergulho" },
}
local TODOS = { "batuque", "queda", "rola", "piao", "lamparina", "espia", "soluco", "sopro" }
local ENTRA = { "pula", "cai", "lado", "cresce", "rodopia" }
local PALCO = { "dobra", "trilho", "mergulho" }
Parto.TODOS = TODOS
Parto.QUEM = QUEM

local function quem(id: string): Quem
	local q = QUEM[id]
	if q then
		return q
	end
	local n = 0
	for i = 1, #id do
		n = (n * 31 + string.byte(id, i)) % 9973
	end
	return { j = TODOS[n % #TODOS + 1], e = ENTRA[n % #ENTRA + 1], v = 0.9 + (n % 7) * 0.05, lado = -1, palco = PALCO[n % #PALCO + 1] }
end

local BASE = { 2.7, 3.2, 3.9, 3.2, 3.2 } -- segundos de ovo, por raridade
local PAUSA = { 0.42, 0.5, 0.68, 0.6, 0.6 } -- o silêncio antes de abrir

-- `curto`: a pessoa já tem este e a fila está grande. Continua uma cena inteira, só mais apertada
function Parto.plano(id: string, rank: number, curto: boolean?): Plano
	local q = quem(id)
	local D = BASE[rank] * q.v * (if curto then 0.7 else 1)
	local pausa = PAUSA[rank]
	local W = D - pausa
	local sons: { Som } = {}
	local faz = J[q.j](W, D, sons)
	table.insert(sons, { t = D - 0.42, n = "ov_prende", v = 0.6 })
	table.insert(sons, { t = D, n = if rank >= 4 then "ov_apaga" else "ov_abre", v = 0.95 })
	return {
		jeito = q.j, abre = D, sons = sons, entrada = q.e, lado = q.lado, palco = q.palco,
		pose = function(t: number): Pose
			local p: Pose = { x = 0, y = 0, rot = 0, giro = 0, s = 1, racha = 0, luz = 0.66, brilho = 0, sombra = 0, chuta = 0, olho = 0, olhoX = 0, zoom = 0 }
			faz(math.max(0, t), p)
			-- na pausa o cenário escurece e a câmera chega um passo
			local k = suave((t - W) / math.min(0.3, pausa))
			p.luz *= 1 - 0.42 * k
			p.zoom += 0.12 * k
			return p
		end,
	}
end

------------------------------------------------------------------ o ovo na tela
export type Ovo = { vp: ViewportFrame, furo: ImageLabel, olhos: { Frame }, raiz: Frame, passo: (p: Pose, b: number, cx: number, chao: number, alto: number) -> () }
local CAMPO = 4 -- a vitrine tem quatro ovos de altura: sobra ar para a casca voar
type Peca = { part: BasePart, at: Vector3, size: Vector3, r: CFrame }

-- `cor` é a luz que vaza pela rachadura
function Parto.ovo(parent: Instance, ovoId: string, rarity: string, cor: Color3, z: number): Ovo?
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and (moldes:FindFirstChild("Ovo_" .. ovoId) or moldes:FindFirstChild("Ovo_" .. rarity))
	if not moldes or not src or not src:IsA("Model") then
		return nil
	end
	local raiz: Frame = Ui.new("Frame", { Name = "Ovo", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z, Parent = parent })
	local vp: ViewportFrame = Ui.new("ViewportFrame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Ambient = Color3.fromRGB(150, 146, 158), LightColor = Color3.fromRGB(255, 248, 232), LightDirection = Vector3.new(0.5, -0.8, 0.9), ZIndex = z, Parent = raiz })
	local m = src:Clone()
	m:PivotTo(CFrame.new())
	local bb, tam = m:GetBoundingBox()
	local meio = bb.Position
	local H = tam.Y
	local casca: { Peca } = {}
	local function guarda(p: BasePart): Peca
		p.Anchored = true
		return { part = p, at = p.Position - meio, size = p.Size, r = p.CFrame.Rotation }
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Transparency >= 1 then
				d:Destroy()
			else
				table.insert(casca, guarda(d))
			end
		end
	end
	m.Parent = vp
	local function solta(key: string, corDela: Color3, mat: Enum.Material, pintura: string?): Peca?
		local s = moldes:FindFirstChild(key)
		if not s or not s:IsA("BasePart") then
			return nil
		end
		local p = s:Clone()
		if p:IsA("MeshPart") then
			p.TextureID = pintura or ""
		end
		p.Color = corDela
		p.Material = mat
		p.Transparency = 1
		p.Parent = vp
		local c = s:GetAttribute("Center")
		p.Anchored = true
		return { part = p, at = (if typeof(c) == "Vector3" then c else Vector3.new(0, H / 2, 0)) - meio, size = p.Size, r = p.CFrame.Rotation }
	end
	local rar: Color3 = (Config.RarityColor :: any)[rarity] or Color3.new(1, 1, 1)
	local fendas: { Peca } = {}
	for i = 1, 3 do
		local f = solta("racha" .. i, if i == 1 then Color3.fromRGB(58, 38, 32) else cor:Lerp(Color3.new(1, 1, 1), if i == 3 then 0.6 else 0.2), if i == 1 then Enum.Material.SmoothPlastic else Enum.Material.Neon)
		if f then
			fendas[i] = f
		end
	end
	local cq = Cascas[ovoId] or Cascas[rarity]
	local tom = if cq then cq.cor else rar:Lerp(Color3.fromRGB(253, 243, 220), 0.5)
	local topo = solta("casca_topo", if cq then Color3.new(1, 1, 1) else tom, Enum.Material.SmoothPlastic, if cq then cq.topo else nil)
	local base = solta("casca_base", if cq then Color3.new(1, 1, 1) else tom, Enum.Material.SmoothPlastic, if cq then cq.base else nil)
	local cacos: { Peca } = {}
	for i = 1, 9 do
		local c = solta("casca_caco", if i % 3 == 0 then Color3.fromRGB(253, 243, 224) else tom, Enum.Material.SmoothPlastic)
		if c then
			cacos[i] = c
		end
	end
	local cam = Instance.new("Camera")
	cam.FieldOfView = 24
	local dist = H * CAMPO / 2 / math.tan(math.rad(12))
	cam.CFrame = CFrame.lookAt(Vector3.new(0, H * 0.35, -dist), Vector3.zero)
	cam.Parent = vp
	vp.CurrentCamera = cam

	-- o furo por onde ele espia
	local furo: ImageLabel = Ui.new("ImageLabel", { Name = "Furo", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Image = Formas.get("furo"), Visible = false, ZIndex = z + 1, Parent = raiz })
	local olhos: { Frame } = {}
	for i = 1, 2 do
		local o: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 252, 240), BorderSizePixel = 0, ZIndex = z + 2, Parent = furo })
		Ui.round(o)
		local pu: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.56, 0.62), BackgroundColor3 = Color3.fromRGB(26, 16, 22), BorderSizePixel = 0, ZIndex = z + 3, Parent = o })
		Ui.round(pu)
		olhos[i] = o
	end

	local function poe(c: Peca, base0: CFrame, esc: Vector3)
		c.part.Size = c.size * esc
		c.part.CFrame = base0 * CFrame.new(c.at * esc) * c.r
	end

	return {
		vp = vp, furo = furo, olhos = olhos, raiz = raiz,
		-- cx, chao = onde ele pisa; alto = altura do ovo em pontos; b = segundos depois de abrir (negativo = fechado)
		passo = function(p: Pose, b: number, cx: number, chao: number, alto: number)
			local gordo = p.s
			local esc = Vector3.new(gordo, 1 / math.sqrt(gordo), gordo)
			local x, y = cx + p.x * alto, chao - alto / 2 - p.y * alto + (1 - esc.Y) * alto / 2
			vp.Position = UDim2.fromOffset(x, y)
			vp.Size = UDim2.fromOffset(alto * CAMPO, alto * CAMPO)
			-- a câmera olha de trás para a frente: girar em Z positivo é horário na tela
			local cf = CFrame.Angles(0, 0, math.rad(p.rot)) * CFrame.Angles(0, math.rad(p.giro), 0)
			local fechado = b < 0
			for _, c in casca do
				c.part.Transparency = if fechado then 0 else 1
				if fechado then
					poe(c, cf, esc)
				end
			end
			for i = 1, 3 do
				local f = fendas[i]
				if f then
					local ve = fechado and p.racha == i
					f.part.Transparency = if ve then 0 else 1
					if ve then
						poe(f, cf, esc * 1.012)
					end
				end
			end
			-- a lâmpada atrás: a casca acende por dentro
			vp.Ambient = Color3.fromRGB(150, 146, 158):Lerp(Color3.fromRGB(255, 176, 84), p.brilho)
			vp.LightColor = Color3.fromRGB(255, 248, 232):Lerp(Color3.fromRGB(255, 150, 60), p.brilho)
			vp.ImageColor3 = Color3.new(1, 1, 1):Lerp(Color3.new(0, 0, 0), if fechado then math.clamp(0.62 - p.luz - p.brilho, 0, 0.5) else 0)
			local soltas = not fechado and b < 1.5
			if topo then
				topo.part.Transparency = if soltas then 0 else 1
				if soltas then
					topo.part.CFrame = cf * CFrame.new(topo.at + Vector3.new(-b * H * 0.9, (b * 3.1 - b * b * 3.6) * H, -b * H * 0.4)) * CFrame.Angles(b * 7, b * 3, b * 5) * topo.r
				end
			end
			if base then
				base.part.Transparency = if soltas then 0 else 1
				if soltas then
					local k = c01(b / 0.35)
					base.part.CFrame = CFrame.new(base.at + Vector3.new(k * H * 0.62, -0.05 * H * k, 0)) * CFrame.Angles(0, 0, math.rad(-62 * k * k + 9 * math.sin(b * 14) * math.exp(-b * 4))) * base.r
				end
			end
			for i, c in cacos do
				c.part.Transparency = if soltas then 0 else 1
				if soltas then
					local a = i * 2.4
					local v = Vector3.new(math.cos(a) * (0.9 + i % 3 * 0.5), 1.5 + (i * 7 % 5) * 0.34, math.sin(a) * 0.7)
					local yy = math.max(-0.5, v.Y * b - 3.3 * b * b) * H
					c.part.CFrame = CFrame.new(v.X * b * H, yy, v.Z * b * H) * CFrame.Angles(b * (6 + i), b * i * 2, b * 4) * c.r
					c.part.Size = c.size * (1 - c01((b - 1.1) / 0.4) * 0.9)
				end
			end
			-- espiada
			local ab = if fechado then p.olho else 0
			furo.Visible = fechado and (p.olho > 0.01)
			if furo.Visible then
				local r = math.rad(p.rot)
				local dy = alto * 0.12
				furo.Position = UDim2.fromOffset(x + math.sin(r) * dy, y - math.cos(r) * dy)
				furo.Size = UDim2.fromOffset(alto * 0.5, alto * 0.31)
				furo.Rotation = p.rot
				for i, o in olhos do
					o.Position = UDim2.fromScale(0.5 + (i - 1.5) * 0.36 + p.olhoX * 0.06, 0.5)
					o.Size = UDim2.new(0.27, 0, 0.52 * ab, 0)
					local pu = o:FindFirstChildOfClass("Frame")
					if pu then
						pu.Position = UDim2.fromScale(0.5 + p.olhoX * 0.2, 0.52)
					end
				end
			end
		end,
	}
end

------------------------------------------------------------------ como ele entra depois que a casca abre
-- devolve deslocamento (em alturas do bicho), tamanho, rotação; antes de `chega` só se vê a casca vazia
export type Entrada = { x: number, y: number, s: number, rot: number, chega: number }
local CHEGA: { [string]: number } = { pula = 0, cresce = 0, rodopia = 0.04, cai = 0.42, lado = 0.36 }
Parto.CHEGA = CHEGA
function Parto.entrada(jeito: string, b: number, lado: number): Entrada
	local q = CHEGA[jeito] or 0
	local d = b - q
	local e: Entrada = { x = 0, y = 0, s = 1, rot = 0, chega = q }
	if d < 0 then
		e.s = 0
		return e
	end
	if jeito == "cai" then -- foi parar longe e volta de cima
		local u = c01(d / 0.24)
		e.y = 2.2 * (1 - u * u)
		e.s = 1 + 0.12 * math.sin((d - 0.24) * 22) * bate(d - 0.24, 6)
		e.rot = 22 * (1 - u)
	elseif jeito == "lado" then -- entra derrapando
		local u = c01(d / 0.38)
		e.x = -lado * 3.1 * (1 - u) ^ 2.6
		e.rot = lado * 16 * math.sin(math.pi * u) - lado * 6 * math.sin((d - 0.38) * 18) * bate(d - 0.38, 6) * (if d > 0.38 then 1 else 0)
	elseif jeito == "cresce" then
		local u = c01(d / 0.2)
		e.s = (0.15 + 0.85 * u) * (1 + 0.24 * math.sin((d - 0.1) * 19) * bate(d - 0.1, 4.4))
	elseif jeito == "rodopia" then
		local u = c01(d / 0.62)
		e.rot = -lado * 720 * (1 - u) ^ 2
		e.s = 0.3 + 0.7 * suave(u * 1.5)
		e.y = 0.5 * math.sin(math.pi * u)
	else -- pula de dentro da casca
		local u = c01(d / 0.5)
		e.y = 0.95 * math.sin(math.pi * u)
		e.s = math.min(1, 0.45 + d * 3.4) * (1 + 0.1 * math.sin((d - 0.5) * 20) * bate(d - 0.5, 6) * (if d > 0.5 then 1 else 0))
		e.rot = 10 * math.sin(math.pi * 2 * u)
	end
	return e
end

return Parto

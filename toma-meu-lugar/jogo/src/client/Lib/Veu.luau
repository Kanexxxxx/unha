--!strict
-- A aura grande. Cada tipo é uma CENA só dele, com um elemento que ninguém mais tem, montada atrás e em volta de quem
-- veste: a luz é resplendor de altar barroco, a noite tem lua e estrela cadente, o fogo é fogueira com bandeirinha, o
-- vento solta pipa, a água é uma onda que se fecha por cima… A cara do bicho fica sempre livre: o grande vai para trás.
-- Peça de luz são recortes de neon encaixados (borda escura, meio vivo, miolo claro); peça de matéria é pintada.
-- Tudo é função do tempo, então dá para fotografar qualquer instante. Só usa MeshPart, porque partícula não aparece
-- nas vitrines da tela. Desenhos: ferramentas-teste/aura3.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fulgor = require(script.Parent.Fulgor)

local Veu = {}
local TAU, PI = math.pi * 2, math.pi
local sin, cos, floor, abs, max, min, exp = math.sin, math.cos, math.floor, math.abs, math.max, math.min, math.exp

type Camada = { mp: MeshPart, size: Vector3, center: Vector3, rot: CFrame, ult: Vector3, tr: number }
type Ator = { camadas: { Camada }, dentro: boolean, extra: boolean } -- extra = a que descansa quando a câmera está longe
type Grupos = { [string]: { Ator } }
export type Jogo = { parent: Instance, g: Grupos, aura: string, rank: number, rx: number, rz: number, h: number, longe: boolean, palco: Fulgor.Jogo?, aperto: number? }
-- o que a cena recebe a cada quadro. E = estúdio: tudo já virado para onde quem veste olha (cara para -Z)
type Quadro = { chao: CFrame, H: number, rx: number, rz: number, R: number, leva: Vector3, f: number, rank: number }

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
-- três tons por aura: borda, meio, miolo
local TOM: { [string]: { Color3 } } = {
	fogo = { rgb(232, 48, 12), rgb(255, 138, 20), rgb(255, 232, 130) }, fatuo = { rgb(18, 70, 226), rgb(40, 170, 255), rgb(206, 255, 255) },
	maldito = { rgb(150, 40, 200), rgb(220, 90, 255), rgb(255, 214, 255) }, peconha = { rgb(46, 150, 30), rgb(130, 226, 40), rgb(240, 255, 170) },
	sangue = { rgb(150, 8, 26), rgb(232, 44, 44), rgb(255, 170, 120) }, noite = { rgb(255, 196, 70), rgb(150, 170, 255), rgb(255, 250, 220) },
	sombra = { rgb(150, 70, 235), rgb(30, 16, 48), rgb(255, 64, 64) }, agua = { rgb(20, 104, 226), rgb(70, 180, 255), rgb(240, 252, 255) },
	vento = { rgb(150, 206, 240), rgb(214, 240, 255), rgb(255, 255, 255) }, encanto = { rgb(255, 64, 140), rgb(255, 140, 190), rgb(255, 232, 244) },
	mata = { rgb(40, 140, 56), rgb(120, 206, 70), rgb(240, 255, 150) }, ipe = { rgb(240, 176, 20), rgb(255, 214, 60), rgb(255, 248, 190) },
	raio = { rgb(255, 176, 10), rgb(255, 226, 60), rgb(255, 255, 226) }, luz = { rgb(240, 160, 30), rgb(255, 214, 90), rgb(255, 252, 214) },
	gelo = { rgb(70, 170, 250), rgb(170, 228, 255), rgb(246, 254, 255) }, sabao = { rgb(150, 220, 255), rgb(255, 170, 220), rgb(255, 255, 255) },
	fitas = { rgb(240, 56, 84), rgb(255, 206, 60), rgb(255, 246, 220) },
	pauta = { rgb(232, 120, 30), rgb(60, 150, 240), rgb(255, 244, 210) },
}
local NOITE = rgb(24, 14, 40)

local function hash(n: number): number
	local x = sin(n * 91.7 + 3.1) * 43758.5453
	return x - floor(x)
end
local function suave(x: number): number
	local u = math.clamp(x, 0, 1)
	return u * u * (3 - 2 * u)
end
local function some(a: Ator)
	if a.dentro then
		a.dentro = false
		for _, c in a.camadas do
			c.mp.Parent = nil
		end
	end
end

------------------------------------------------------------------ peças
local ORDEM = { "f", "m", "c", "o", "t" }
-- monta uma peça com todas as camadas que ela tiver; `tons` pinta borda, meio, miolo e olho
local function peca(nome: string, tons: { Color3 }, tr: number?, fosco: boolean?): Ator?
	local pasta = ReplicatedStorage:FindFirstChild("Moldes")
	if not pasta then
		return nil
	end
	local a: Ator = { camadas = {}, dentro = false, extra = false }
	for i, s in ORDEM do
		local src = pasta:FindFirstChild("ki_" .. nome .. "_" .. s) or (if i == 1 then pasta:FindFirstChild("ki_" .. nome) else nil)
		if src and src:IsA("MeshPart") then
			local mp = src:Clone()
			mp.Name = "Veu"
			mp.CastShadow = false
			if s == "t" or fosco then
				mp.Material = Enum.Material.SmoothPlastic
			else
				mp.Material = Enum.Material.Neon
			end
			if s ~= "t" then
				mp.Color = tons[i] or tons[#tons]
			end
			table.insert(a.camadas, { mp = mp, size = src.Size, center = (src:GetAttribute("Center") :: Vector3?) or Vector3.zero, rot = src.CFrame.Rotation, ult = Vector3.zero, tr = tr or 0 })
		end
	end
	return if #a.camadas > 0 then a else nil
end
-- `alfa` 0 = inteira, 1 = sumida. A peça nasce com a base (ou o centro) na origem de `cf`
local function poe(j: Jogo, a: Ator?, cf: CFrame, w: number, h: number, alfa: number?, d: number?)
	if not a then
		return
	end
	local al = math.clamp(alfa or 0, 0, 1)
	if al > 0.97 or h < 0.02 or (j.longe and a.extra) then
		some(a)
		return
	end
	local inteira = #a.camadas > 1 -- peça de camadas não pode ficar translúcida (o miolo some): ela encolhe
	local s = Vector3.new(w, h, d or w) * (if inteira then 1 - al else 1)
	for _, c in a.camadas do
		if (s - c.ult).Magnitude > 0.03 * h then -- mexer no tamanho custa: só quando dá para notar
			c.ult = s
			c.mp.Size = c.size * s
		end
		c.mp.CFrame = cf * CFrame.new(c.center * c.ult) * c.rot
		if not inteira then
			c.mp.Transparency = c.tr + (1 - c.tr) * al
		end
	end
	if not a.dentro then
		a.dentro = true
		for _, c in a.camadas do
			c.mp.Parent = j.parent
		end
	end
end
local function giro(x: number, y: number, z: number): CFrame
	return CFrame.Angles(x, y, z)
end
-- lugar em volta do corpo: a = 0 à direita, PI/2 atrás, -PI/2 na cara; a peça olha para fora
-- o rosto fica livre: quem cruza a frente na altura da cara mergulha e passa por baixo do queixo
local function roda(q: Quadro, a: number, raio: number, y: number): CFrame
	local frente = suave((-sin(a) - 0.05) / 0.4) * suave((y / q.H - 0.2) / 0.15) * suave((1.2 - y / q.H) / 0.2)
	y -= frente * (y - 0.14 * q.H)
	local alto = y / q.H
	return q.chao * CFrame.new(cos(a) * q.rx * raio - q.leva.X * alto, y, sin(a) * q.rz * raio - q.leva.Z * alto) * giro(0, -PI / 2 - a, 0)
end
-- plano de fundo: atrás das costas, x de lado, y de altura, z = quanto para trás além do corpo
local function fundo(q: Quadro, x: number, y: number, z: number): CFrame
	local alto = y / q.H
	return q.chao * CFrame.new(x - q.leva.X * alto, y, q.rz + z - q.leva.Z * alto)
end

------------------------------------------------------------------ cenas
type Faz = (string, number, { Color3 }?, number?, boolean?) -> { Ator }
type Cena = { monta: (n: Faz, tom: { Color3 }, rank: number) -> Grupos, move: (Jogo, Quadro, number) -> () }
local CENA: { [string]: Cena } = {}
local function por(rank: number, a: number, b: number, c: number): number
	return if rank >= 5 then c elseif rank == 4 then b else a
end

-- FOGO: fogueira de São João aberta em leque nas costas, saia de labareda no chão e bandeirinha voando no calor
CENA.fogo = {
	monta = function(n: Faz, _tom: { Color3 }, rank: number): Grupos
		local b: { Ator } = {}
		for i = 1, por(rank, 3, 5, 7) do
			for _, a in n("flamula" .. ((i - 1) % 4 + 1), 1) do
				table.insert(b, a)
			end
		end
		local crista = n("lingua1", por(rank, 2, 3, 4))
		for _, a in n("lingua2", por(rank, 1, 2, 3)) do
			table.insert(crista, a)
		end
		return { crista = crista, saia = n("lingua2", por(rank, 4, 5, 6)), bandeira = b }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		local n = #g.crista
		for i, a in g.crista do
			local k = if n == 1 then 0 else ((i * 2 - 1) % n) / (n - 1) * 2 - 1 -- espalha sem deixar iguais lado a lado
			local vivo = 1 + 0.1 * sin(t * 7.1 + i * 1.9) + 0.07 * sin(t * 12.3 + i * 4.1)
			local h = H * (1.48 - 0.68 * abs(k)) * vivo * q.f
			poe(j, a, fundo(q, k * q.rx * 1.25, -0.02 * H, q.R * (0.42 - 0.3 * abs(k) + 0.06 * (i % 3))) * giro(-0.1, if i % 2 == 0 then PI else 0, 0) * giro(0, 0, (if i % 2 == 0 then 1 else -1) * k * 0.5 + 0.05 * sin(t * 4.3 + i)), h * (0.66 + 0.05 * sin(t * 9 + i)), h)
		end
		for i, a in g.saia do
			local ang = -0.25 + (i - 0.5) / #g.saia * (PI + 0.5)
			local h = H * (0.42 + 0.1 * sin(t * 8.3 + i * 2.7) + 0.06 * hash(i)) * q.f
			poe(j, a, roda(q, ang, 1.32, 0) * giro(0.16, i * PI, 0), h * 0.8, h)
		end
		for i, a in g.bandeira do
			local ang = i / #g.bandeira * TAU + t * 0.62
			local h = H * 0.3
			local y = H * (0.86 + 0.2 * sin(i * 2.4) + 0.07 * sin(t * 2.1 + i))
			poe(j, a, roda(q, ang, 1.75, y) * giro(0.35 * sin(t * 5 + i * 2), 0, 0.2 * sin(t * 3.2 + i)) * CFrame.new(0, -h, 0), h, h * (0.5 + 0.5 * q.f))
		end
	end,
}

-- FOGO-FÁTUO: almas penadas que rondam, espiam e se escondem atrás dele
CENA.fatuo = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		return { alma = n("alma", por(rank, 3, 4, 5), { tom[1], tom[2], tom[3], NOITE }), crista = n("lingua2", por(rank, 2, 3, 5)) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		for i, a in g.alma do
			local ang = i / #g.alma * TAU + t * 0.5 + 0.35 * sin(t * 0.9 + i * 2)
			local h = H * (0.5 + 0.07 * sin(t * 2.6 + i * 3)) * q.f
			poe(j, a, roda(q, ang, 1.7 + 0.2 * sin(t * 0.7 + i), H * (0.34 + 0.3 * (i % 2) + 0.16 * sin(t * 1.3 + i * 2.2))) * giro(0, 0.3 * sin(t * 1.6 + i), 0.22 * sin(t * 2.2 + i * 1.7)), h * 0.95, h)
		end
		for i, a in g.crista do
			local k = if #g.crista == 1 then 0 else (i - 1) / (#g.crista - 1) * 2 - 1
			local h = H * (1.15 - 0.45 * abs(k)) * (1 + 0.14 * sin(t * 2.9 + i * 2)) * q.f
			poe(j, a, fundo(q, k * q.rx * 1.2, 0, q.R * 0.3) * giro(-0.1, i * PI, 0) * giro(0, 0, (if i % 2 == 0 then -1 else 1) * -k * 0.35 + 0.12 * sin(t * 1.9 + i)), h * 0.6, h)
		end
	end,
}

-- GELO: um floco de renda gigante que gira no estalo do ponteiro, com coroa de cristal crescendo do chão
CENA.gelo = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		return { mini = n("floco", por(rank, 2, 4, 6), { tom[2], tom[2], tom[3] }), caco = n("caco", por(rank, 4, 6, 8), { tom[1], tom[2], tom[3] }) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		for i, a in g.mini do
			local ang = i / #g.mini * TAU + t * 0.4
			local z = H * (0.2 + 0.07 * hash(i))
			poe(j, a, roda(q, ang, 1.65 + 0.2 * hash(i * 3), H * (0.25 + 0.75 * ((hash(i) - t * 0.09) % 1))) * giro(t * 0.7 + i, t * 1.1, 0), z, z)
		end
		for i, a in g.caco do
			local ang = 0.05 + (i - 0.5) / #g.caco * (PI - 0.1)
			local u = (t * 0.22 + hash(i * 7)) % 1
			local cresce = if u < 0.08 then suave(u / 0.03) * 0.5 elseif u < 0.16 then 0.5 + 0.5 * suave((u - 0.08) / 0.03) elseif u > 0.94 then 1 - suave((u - 0.94) / 0.06) else 1
			local h = H * (0.36 + 0.34 * sin(ang)) * cresce * q.f
			poe(j, a, roda(q, ang, 1.28, 0) * giro(0.3, i * PI, 0.1 * (hash(i) - 0.5)), H * 0.42 * (0.6 + 0.4 * cresce), h)
		end
	end,
}

-- ÁGUA: duas ondas que sobem dos lados e se fecham por cima, com gota pulando de uma para a outra
CENA.agua = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		return { onda = n("onda", 2, tom), gota = n("gota", por(rank, 4, 6, 9), { tom[2], tom[2], tom[3] }) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		for i, a in g.onda do
			local lado = if i % 2 == 0 then -1 else 1
			local s = 0.5 + 0.5 * sin(t * 1.7 + (if lado < 0 then 0.9 else 0) )
			local h = H * 0.95 * (0.84 + 0.22 * s) * q.f
			poe(j, a, fundo(q, -lado * q.rx * 1.3, -0.04 * H, 0) * giro(-0.08, if lado < 0 then PI else 0, 0) * giro(0, 0, 0.16 - 0.24 * s), h * (0.86 + 0.1 * s), h)
		end
		for i, a in g.gota do
			local c = t * 0.62 + i / #g.gota
			local u, volta = c % 1, floor(c)
			local ang = PI * (0.08 + 0.84 * (if (volta + i) % 2 == 0 then u else 1 - u))
			local h = H * (0.13 + 0.08 * hash(i + volta))
			poe(j, a, roda(q, ang, 1.35, H * (0.75 + 0.85 * u * (1 - u) * 4 * (0.7 + 0.5 * hash(volta * 3 + i)) - 0.35 * u)) * giro(0, 0, (u - 0.5) * 2.4), h, h, max(1 - u / 0.1, (u - 0.85) / 0.15))
		end
	end,
}

-- RAIO: uma trovoada particular em cima da cabeça, halo de faísca nas costas e corisco que cai em volta
CENA.raio = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		return { nuvem = n("trovoada", 1, { rgb(66, 62, 104), rgb(66, 62, 104), rgb(128, 124, 176) }), aro = n("aro", 1, { tom[1], tom[1], tom[3] }), corisco = n("corisco", por(rank, 3, 4, 6), { tom[1], tom[1], tom[3] }) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		local clarao = 0
		for i, a in g.corisco do
			local c = t * 1.15 + i * 0.37
			local u, volta = c % 1, floor(c)
			local aceso = u < 0.3 and (u * 40) % 3 < 2.2
			if aceso then
				clarao = 1
				local ang = -0.5 + hash(volta * 1.7 + i) * (PI + 1)
				local h = H * (1.15 + 0.3 * hash(volta + i * 3))
				poe(j, a, roda(q, ang, 1.4, 0) * giro(0, floor(u * 13) * 1.3, 0.24 * (hash(volta * 5 + i) - 0.5)), h * 0.72, h * q.f, 0)
			else
				some(a)
			end
		end
		local w = max(q.R * 1.9, H * 0.72) * (1 + 0.06 * clarao) * q.f
		poe(j, g.nuvem[1], q.chao * CFrame.new(-q.leva.X * 1.3, H * (1.2 + 0.04 * sin(t * 1.4)) - w * 0.2, q.rz * 0.35 - q.leva.Z * 1.3), w, w * (0.94 + 0.05 * sin(t * 2.3)), 0, w * 2.4)
		local s = H * 1.5 * q.f
		poe(j, g.aro[1], fundo(q, 0, H * 0.62, q.R * 0.35) * giro(0, 0, floor(t * 9) * 0.71), s, s, if hash(floor(t * 9)) < 0.2 then 1 else 0)
	end,
}

-- SOMBRA: a sombra dele cresceu, tem olho próprio e abraça por trás
CENA.sombra = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		return { vulto = n("vulto", 1, { tom[1], tom[2], tom[2], tom[3] }), garra = n("garra", por(rank, 2, 2, 4), { tom[1], tom[2], tom[2] }) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		local ar = 0.5 + 0.5 * sin(t * 1.3)
		local v = g.vulto[1]
		local h = H * (1.3 + 0.1 * ar) * q.f
		poe(j, v, fundo(q, 0.12 * q.R * sin(t * 0.8), -0.05 * H, q.R * 0.5) * giro(-0.06 - 0.05 * ar, 0, 0.05 * sin(t * 0.8)), max(h * 0.95, q.rx * 2.5), h, 0, h)
		if v then -- pisca devagar, os dois de uma vez
			local pisca = (t % 3.4) < 0.16
			local olho = v.camadas[#v.camadas]
			olho.mp.Transparency = if pisca then 1 else 0
		end
		for i, a in g.garra do
			local lado = if i % 2 == 0 then -1 else 1
			local frente = i > 2
			local u = (t * 0.32 + i * 0.5) % 1
			local sobe = suave(u / 0.25) * (1 - suave((u - 0.72) / 0.28))
			local aperta = 0.25 * sin(u * TAU * 2)
			poe(j, a, roda(q, if lado > 0 then (if frente then -0.75 else 0.1) else (if frente then PI + 0.75 else PI - 0.1), 1.5, 0) * giro(-0.3 - aperta, 0, lado * 0.12), H * 0.62, H * 0.78 * sobe * q.f)
		end
	end,
}

-- MALDITO: asa de mortalha rasgada batendo pesada e vela acesa rondando
CENA.maldito = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		local k = por(rank, 3, 4, 6)
		return { asa = n("mortalha", 2), vela = n("vela", k), chama = n("chaminha", k, { tom[1], tom[2], tom[3] }) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		local c = (t * 0.55) % 1
		local bate = if c < 0.35 then suave(c / 0.35) else 1 - suave((c - 0.35) / 0.65)
		for i, a in g.asa do
			local lado = if i == 2 then -1 else 1
			local s = max(H * 1.05, q.rx * 1.6) * q.f
			poe(j, a, fundo(q, lado * q.rx * 0.3, H * (0.3 + 0.05 * bate), q.R * 0.12) * giro(0, (if lado < 0 then PI else 0) - lado * (-0.15 + 0.85 * bate), 0) * giro(0, 0, 0.18 - 0.4 * bate) * CFrame.new(s * 0.48, 0, 0), s, s)
		end
		for i, a in g.vela do
			local ang = i / #g.vela * TAU + t * 0.38
			local y, h = H * (0.42 + 0.2 * sin(t * 1.1 + i * 2.1)), H * 0.3
			local cf = roda(q, ang, 1.75, y) * giro(0.08 * sin(t * 2 + i), 0, 0.12 * sin(t * 1.7 + i))
			poe(j, a, cf, h, h * q.f)
			local ch = H * (0.24 + 0.04 * sin(t * 11 + i * 3))
			poe(j, g.chama[i], cf * CFrame.new(0, h * 0.6 * q.f, 0) * giro(0, 0, 0.14 * sin(t * 6 + i)), ch * 0.8, ch * q.f)
		end
	end,
}

-- PEÇONHA: gota grossa que pinga por trás e bolha que incha e estoura
CENA.peconha = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		return { gota = n("gota", por(rank, 3, 5, 7), { tom[1], tom[1], tom[3] }), bolha = n("reflexo", por(rank, 3, 5, 8), { tom[3] }) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		for i, a in g.gota do
			local c = t * 0.8 + hash(i * 3)
			local u, volta = c % 1, floor(c)
			local x = (hash(volta * 2 + i) - 0.5) * q.rx * 2.5
			local h = H * 0.17
			poe(j, a, fundo(q, x, H * (0.95 - 0.98 * u * u), q.R * 0.35) * CFrame.new(0, 0, 0), h * (0.8 - 0.2 * u), h * (0.7 + 0.8 * u), max(1 - u / 0.08, (u - 0.93) / 0.07))
		end
		for i, a in g.bolha do
			local c = t * 0.5 + i / #g.bolha
			local u, volta = c % 1, floor(c)
			local s = H * (0.16 + 0.16 * hash(volta + i * 2)) * suave(u / 0.5) * (1 + 0.25 * suave((u - 0.9) / 0.1))
			poe(j, a, roda(q, hash(volta * 3 + i) * TAU, 1.45, s * 0.5 + H * 0.45 * u), s, s, (u - 0.92) / 0.08)
		end
	end,
}

-- SANGUE: morcego cruzando na frente da lua vermelha (a lua é o emblema)
CENA.sangue = {
	monta = function(n: Faz, _tom: { Color3 }, rank: number): Grupos
		return { morcego = n("morcego", por(rank, 3, 4, 7)) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		for i, a in g.morcego do
			local vai = if i % 2 == 0 then -1 else 1
			local ang = i / #g.morcego * TAU + t * (0.9 + 0.25 * hash(i)) * vai
			local bate = abs(sin(t * 9 + i * 1.7))
			local w = H * (0.42 + 0.14 * hash(i * 5))
			poe(j, a, roda(q, ang, 1.65 + 0.3 * hash(i), H * (0.55 + 0.5 * hash(i * 3) + 0.1 * sin(t * 3 + i))) * giro(0, 0, 0.25 * sin(t * 2 + i)), w * (0.55 + 0.45 * bate), w * (1.15 - 0.2 * bate), 0, w)
		end
	end,
}

-- NOITE: lua minguante de ouro com o Cruzeiro do Sul aceso dentro dela; de vez em quando passa uma estrela cadente
local CRUZEIRO = { Vector3.new(0.02, 0.4, 0.3), Vector3.new(-0.03, -0.36, 0.36), Vector3.new(-0.24, 0.06, 0.3), Vector3.new(0.25, 0.1, 0.26), Vector3.new(0.1, -0.1, 0.15) }
CENA.noite = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		return { lua = n("minguante", 1, { tom[1], tom[1], tom[3] }), cruz = n("brilho", 5, { tom[2], tom[2], tom[3] }), cometa = n("cometa", por(rank, 1, 1, 2), { tom[2], tom[2], tom[3] }), solta = n("brilho", por(rank, 2, 4, 7), { tom[1], tom[1], tom[3] }) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		local s = H * 0.66 * q.f
		local c = fundo(q, H * 0.72, H * 1.3, q.R * 0.4) * giro(0, 0, 0.1 * sin(t * 0.6))
		poe(j, g.lua[1], c, s, s, 0, s)
		for i, a in g.cruz do
			local p = CRUZEIRO[i]
			local z = H * p.Z * (0.85 + 0.3 * max(0, sin(t * 2.6 + i * 1.9)) ^ 3) * q.f
			poe(j, a, c * CFrame.new((p.X * 1.15 + 0.34) * H, (p.Y * 0.85 + 0.4) * H, -0.05 * H) * giro(0, 0, 0.12 * sin(t * 1.2 + i)), z, z)
		end
		for i, a in g.cometa do
			local u = (t * 0.34 + i * 0.5) % 1
			local ang = PI * 0.98 - u * PI * 0.96 -- risca só por trás, nunca na cara
			local w = H * 0.62
			poe(j, a, roda(q, ang, 2.1, H * (1.25 - 0.7 * u)) * giro(0, PI, 0.2), w, w, max(1 - u / 0.1, (u - 0.75) / 0.25))
		end
		for i, a in g.solta do
			local ang = i / #g.solta * TAU + t * 0.3
			local z = H * 0.2 * (0.35 + 0.65 * abs(sin(t * 1.7 + i * 2.3)))
			poe(j, a, roda(q, ang, 1.6, H * (0.12 + 0.85 * hash(i * 4))), z, z)
		end
	end,
}

-- VENTO: pé de vento em funil com pipa de rabiola dando volta
CENA.vento = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		local p: { Ator } = {}
		for i = 1, por(rank, 2, 3, 5) do
			for _, a in n("pipa" .. ((i - 1) % 3 + 1), 1) do
				table.insert(p, a)
			end
		end
		return { fita = n("fita", por(rank, 4, 5, 6), { tom[1] }, 0.12), claro = n("fita", por(rank, 1, 2, 2), { tom[3] }, 0), pipa = p }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		for k, lista in { g.fita, g.claro } do
			for i, a in lista do
				local u = (t * 0.2 + i / #lista + k * 0.13) % 1
				local w = q.R * (1.2 + 0.95 * u) * (if k == 2 then 1.12 else 1)
				poe(j, a, q.chao * CFrame.new(-q.leva.X * u, H * (-0.02 + 1.2 * u), -q.leva.Z * u) * giro(-0.24 + 0.06 * sin(t + i), 0, 0.08 * cos(t * 1.3 + i)) * giro(0, -t * 4.4 + i * 2.1, 0), w, H * 0.34 * q.f, max(1 - u / 0.12, (u - 0.72) / 0.28))
			end
		end
		for i, a in g.pipa do
			local ang = i / #g.pipa * TAU - t * 1.05
			local h = H * 0.6
			poe(j, a, roda(q, ang, 1.95, H * (1.62 + 0.22 * sin(ang) + 0.16 * sin(t * 1.4 + i * 2))) * giro(0.25, 0.3 * sin(t * 2 + i), 0.3 + 0.28 * sin(t * 2.7 + i * 1.6)), h, h * q.f)
		end
	end,
}

-- ENCANTO: coraçãozinho que se solta a cada batida
CENA.encanto = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		return { mini = n("coracao", por(rank, 5, 7, 10), { tom[1], tom[2], tom[3] }) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		local c = (t * 1.05) % 1
		local tum = exp(-((c - 0.08) / 0.05) ^ 2) + 0.7 * exp(-((c - 0.28) / 0.06) ^ 2)
		for i, a in g.mini do
			local b = t * 0.5 + i / #g.mini
			local u, volta = b % 1, floor(b)
			local ang = hash(volta + i * 3) * TAU + u * 1.6
			local s = H * (0.16 + 0.12 * hash(i * 2 + volta)) * (1 + 0.2 * tum) * suave(u / 0.15)
			poe(j, a, roda(q, ang, 1.35 + 0.3 * u, H * (0.1 + 1.05 * u)) * giro(0, 0.5 * sin(t * 2 + i), 0.3 * sin(t * 2.4 + i * 2)), s, s, (u - 0.75) / 0.25)
		end
	end,
}

-- MATA: leque de folhona que brota das costas e borboleta azul passeando
CENA.mata = {
	monta = function(n: Faz, _tom: { Color3 }, rank: number): Grupos
		local l: { Ator } = {}
		local total = por(rank, 5, 7, 9)
		for i = 1, total do
			for _, a in n(if i % 2 == 0 then "folhona" else "bananeira", 1) do
				table.insert(l, a)
			end
		end
		return { leque = l, asa = n("asaborbo", por(rank, 1, 2, 4) * 2) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		local n = #g.leque
		for i, a in g.leque do
			local k = (i - 1) / (n - 1) * 2 - 1
			local onda = 0.06 * sin(t * 2.1 + i * 0.8)
			local h = H * ((if i % 2 == 0 then 1.0 else 1.32) - 0.3 * abs(k)) * (0.96 + 0.06 * sin(t * 1.7 + i)) * q.f
			poe(j, a, fundo(q, k * q.rx * 0.6, H * 0.12, q.R * (if i % 2 == 0 then 0.12 else 0.32)) * giro(0.12 + onda, 0, -k * 1.42 + onda), h * (if i % 2 == 0 then 0.92 else 1.05), h)
		end
		for i = 1, #g.asa, 2 do
			local ang = i * 1.9 + t * 0.7
			local cf = roda(q, ang, 1.6 + 0.3 * sin(t * 0.9 + i), H * (0.72 + 0.28 * sin(t * 1.3 + i * 2))) * giro(-0.5, 0.6 * sin(t * 0.8 + i), 0.2 * sin(t * 2 + i))
			local abre = 0.25 + 0.95 * abs(sin(t * 7 + i))
			local s = H * 0.36
			for lado = 0, 1 do
				poe(j, g.asa[i + lado], cf * giro(0, (if lado == 1 then PI + abre else -abre), 0) * CFrame.new(s * 0.42, -s * 0.42, 0), s, s * q.f)
			end
		end
	end,
}

-- IPÊ: dois galhos floridos que se fecham em arco por cima e pétala caindo em parafuso
CENA.ipe = {
	monta = function(n: Faz, _tom: { Color3 }, rank: number): Grupos
		return { galho = n("galho", por(rank, 1, 2, 2)), petala = n("petala", por(rank, 7, 11, 17)) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		for i, a in g.galho do
			local lado = if i % 2 == 0 then -1 else 1
			local s = max(H * 1.5, q.rx * 1.9) * (if i == 2 then 0.86 else 1) * q.f
			local vai = 0.05 * sin(t * 1.3 + i * 1.4)
			poe(j, a, fundo(q, -lado * q.rx * 1.15, -0.03 * H, q.R * (0.1 + 0.3 * i)) * giro(-0.05, if lado < 0 then PI else 0, vai) * CFrame.new(s * 0.36, 0, 0), s, s, 0, s)
		end
		for i, a in g.petala do
			local c = t * 0.24 + i / #g.petala
			local u, volta = c % 1, floor(c)
			local pousa = u > 0.72
			local ar = min(u / 0.72, 1)
			local ang = hash(volta * 3 + i) * TAU + ar * 3.4
			local h = H * (0.2 + 0.1 * hash(i))
			poe(j, a, roda(q, ang, 0.9 + 0.75 * ar, H * (1.35 * (1 - ar)) + 0.05) * (if pousa then giro(PI / 2, 0, i) else giro(t * 2.2 + i, i, t * 1.6 + i * 2)), h, h, max(1 - u / 0.06, (u - 0.88) / 0.12))
		end
	end,
}

-- LUZ: resplendor de altar barroco, dois discos de ouro girando ao contrário, e centelha
CENA.luz = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		return { disco = n("resplendor", 1, { tom[1], tom[2], tom[3] }), fora = n("cetro", 1, { tom[2], tom[2], tom[3] }), centelha = n("brilho", por(rank, 3, 5, 8), { tom[1], tom[2], tom[3] }) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		local s = max(H * 1.15, q.rx * 1.9) * q.f * (1 + 0.03 * sin(t * 2.4))
		local c = fundo(q, 0, H * 0.72, q.R * 0.42)
		poe(j, g.disco[1], c * giro(0, 0, t * 0.22), s, s)
		for i, a in g.fora do
			local z = s * (1.18 + 0.32 * (i - 1)) * (1 + 0.05 * sin(t * 3.1 + i * 2))
			poe(j, a, c * CFrame.new(0, 0, 0.1 * i * q.R) * giro(0, 0, -t * 0.34), z, z)
		end
		for i, a in g.centelha do
			local b = t * 0.45 + i / #g.centelha
			local u, volta = b % 1, floor(b)
			local z = H * 0.26 * sin(PI * u) * (0.6 + 0.5 * hash(i + volta))
			poe(j, a, roda(q, hash(volta * 5 + i) * TAU, 1.45, H * (0.15 + 0.9 * hash(volta * 2 + i) + 0.15 * u)) * giro(0, 0, u * 1.2), z, z)
		end
	end,
}

-- SABÃO: bolha que sobe em volta e estoura em estrelinha (a película de arco-íris é o emblema)
CENA.sabao = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		local k = por(rank, 6, 8, 12)
		return { bolha = n("bolha", k, { tom[1] }, 0.55, true), rosa = n("reflexo", k, { tom[3] }), pop = n("brilho", k, { tom[2], tom[2], tom[3] }) }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		for i, a in g.rosa do
			local c = t * (0.16 + 0.08 * hash(i)) + hash(i * 7)
			local u, volta = c % 1, floor(c)
			local ang = i / #g.rosa * TAU + 0.8 * hash(volta + i) + 0.5 * sin(t * 0.6 + i)
			local s = H * (0.2 + 0.36 * hash(i * 3 + volta) ^ 2) * suave(u / 0.12)
			local cf = roda(q, ang, 1.45 + 0.35 * hash(i * 5), s * 0.5 + H * 1.15 * u) * giro(0, 0, 0.3 * sin(t * 1.5 + i))
			local ginga = 1 + 0.07 * sin(t * 4 + i * 2)
			if u < 0.9 then
				poe(j, g.bolha[i], cf, s * ginga, s / ginga)
				poe(j, a, cf * CFrame.new(0, 0, -s * 0.42), s * ginga, s / ginga)
				some(g.pop[i])
			else
				some(a)
				if g.bolha[i] then
					some(g.bolha[i])
				end
				local z = s * (0.6 + 1.1 * (u - 0.9) / 0.1)
				poe(j, g.pop[i], cf, z, z, (u - 0.93) / 0.07)
			end
		end
	end,
}

-- PAUTA: as cinco linhas viram arco em volta do corpo, a clave rege nas costas e a nota anda no compasso
CENA.pauta = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		local notas = n("colcheia", por(rank, 3, 4, 6), { tom[2], tom[2], tom[3] })
		for _, a in n("colcheias", por(rank, 2, 3, 4), { tom[1], tom[1], tom[3] }) do
			table.insert(notas, a)
		end
		return { linhas = n("cinco", 1, { tom[1] }), clave = n("clave", 1, { tom[1], tom[1], tom[3] }), nota = notas }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		local b = t * 1.9
		local passo = floor(b) + suave((b % 1) * 2.4)
		local pulo = 4 * (b % 1) * (1 - b % 1)
		local tomba = 0.42
		local function no(ang: number, raio: number, y: number): CFrame -- ponto na pauta inclinada
			return roda(q, ang, raio, H * (0.5 + tomba * sin(ang)) + y)
		end
		for i, a in g.linhas do
			local r = q.R * 1.62
			poe(j, a, q.chao * CFrame.new(-q.leva.X * 0.5, H * 0.5, -q.leva.Z * 0.5) * giro(-math.atan2(H * tomba, r), 0, 0) * giro(0, t * 0.5, 0), q.rx * 1.62, H * 1.25 * q.f, 0, math.sqrt((q.rz * 1.62) ^ 2 + (H * tomba) ^ 2))
		end
		local s = H * 1.15 * q.f
		poe(j, g.clave[1], fundo(q, 0, -0.02 * H, q.R * 0.45) * giro(-0.05, 0, 0.12 * (if floor(b) % 2 == 0 then 1 else -1) * (1 - 2 * suave((b % 1) * 2.4)) * -1), s, s, 0, s)
		for i, a in g.nota do
			local ang = i / #g.nota * TAU + passo * 0.3
			local h = H * 0.4
			poe(j, a, no(ang, 1.62, H * (0.02 + 0.09 * (i % 3) + (if (floor(b) + i) % 2 == 0 then 0.13 * pulo else 0)) - h * 0.2) * giro(0, PI, 0.1 * sin(b * PI + i)), h, h * q.f)
		end
	end,
}

-- FITAS: a dança do pau-de-fita. Metade das fitas vai, metade volta, e elas se cruzam por dentro e por fora
CENA.fitas = {
	monta = function(n: Faz, tom: { Color3 }, rank: number): Grupos
		local fitas: { Ator }, flores: { Ator } = {}, {}
		for _ = 1, por(rank, 1, 2, 3) do
			for k = 1, 4 do
				for _, a in n("fitona" .. k, 1, tom) do
					table.insert(fitas, a)
				end
			end
		end
		for _ = 1, por(rank, 1, 1, 2) do
			for k = 1, 3 do
				for _, a in n("fuxico" .. k, 1, tom) do
					table.insert(flores, a)
				end
			end
		end
		return { mastro = n("mastro", 1, tom), fita = fitas, flor = flores }
	end,
	move = function(j: Jogo, q: Quadro, t: number)
		local g, H = j.g, q.H
		local alto = H * 2.05 * q.f
		local batida = abs(sin(t * 3.3)) -- zabumba
		local pau = fundo(q, 0, 0, q.R * 0.5) * giro(0.03 * sin(t * 1.65), 0, 0.045 * sin(t * 1.65 + 1)) * CFrame.new(0, 0.05 * H * batida, 0)
		poe(j, g.mastro[1], pau, H * 1.7, alto, 0, H * 1.7)
		local topo = (pau * CFrame.new(0, alto * 0.8, 0)).Position
		for i, a in g.fita do
			local vai = if i % 2 == 0 then 1 else -1
			local u = t * 0.62 * vai + i / #g.fita * TAU
			local ang = PI / 2 + 1.5 * sin(u)
			local pe = roda(q, ang, 2.35 + 0.3 * cos(u) * vai, H * (0.34 + 0.34 * abs(sin(u * 1.5 + i)))).Position -- esticada para longe, como quem dança segurando a ponta
			local cima = topo - pe
			local cumpre = cima.Magnitude
			if cumpre > 0.05 then
				cima = cima / cumpre
				local fora = Vector3.new(pe.X - q.chao.X, 0, pe.Z - q.chao.Z)
				fora = if fora.Magnitude > 0.05 then fora.Unit else q.chao.LookVector
				local dir = cima:Cross(-fora)
				dir = if dir.Magnitude > 0.05 then dir.Unit else q.chao.RightVector
				local ginga = 1 + 0.22 * sin(t * 3.1 + i * 2.1) -- a curva da fita abre e fecha com o vento
				poe(j, a, CFrame.fromMatrix(pe, dir, cima, dir:Cross(cima)) * giro(0, 0.5 * sin(t * 2.3 + i * 1.7), 0), H * 0.95 * ginga, cumpre * q.f, 0, H)
			end
		end
		for i, a in g.flor do
			local ang = i / #g.flor * TAU - t * 0.7
			local s = H * (0.26 + 0.05 * (i % 3)) * q.f * (1 + 0.12 * batida)
			poe(j, a, roda(q, ang, 1.75, H * (0.42 + 0.3 * sin(t * 1.3 + i * 2.2))) * giro(0.75, 0.35 * sin(t * 1.7 + i), 0) * giro(0, 0, t * 1.4 * (if i % 2 == 0 then 1 else -1)), s, s, 0, s)
		end
	end,
}

------------------------------------------------------------------ por fora
function Veu.tem(aura: string): boolean
	return CENA[aura] ~= nil
end
-- só o gelo também brota da pele (vira coroa); nas outras o broto tampava a cara do bicho
function Veu.brota(aura: string): boolean
	return aura == "gelo"
end
-- a cor de luz da aura: contorno no corpo e luz no chão
function Veu.tom(aura: string): Color3?
	local t = TOM[aura]
	return if t then (if aura == "sombra" then t[1] else t[2]) else nil
end

-- `rx`, `rz` = meio corpo para o lado e para a frente; `h` = altura de quem veste; `cor` puxa o tom para o dono
function Veu.novo(parent: Instance, aura: string, rank: number, rx: number, rz: number, h: number, cor: Color3?, forma: string?): Jogo?
	local cena, tom = CENA[aura], TOM[aura]
	if not cena or not tom or rank < 3 then
		return nil
	end
	local meu = { tom[1], if cor then tom[2]:Lerp(cor, 0.18) else tom[2], tom[3] }
	local function n(nome: string, quantos: number, tons: { Color3 }?, tr: number?, fosco: boolean?): { Ator }
		local l: { Ator } = {}
		for _ = 1, quantos do
			local a = peca(nome, tons or meu, tr, fosco)
			if a then
				table.insert(l, a)
			end
		end
		return l
	end
	local g = cena.monta(n, meu, rank)
	for nome, l in g do
		for i, a in l do -- a borboleta tem duas asas: some ou fica inteira
			a.extra = #l > 3 and (if nome == "asa" then (i - 1) // 2 else i) % 2 == 1
		end
	end
	return { parent = parent, g = g, aura = aura, rank = rank, rx = rx, rz = rz, h = h, longe = false, palco = Fulgor.novo(parent, aura, rank, (rx + rz) / 2, h, meu, forma), aperto = nil }
end

-- `chao` = chão embaixo de quem veste, virado para onde ele olha; `forca` 0..1 nasce (passa de 1 quando se transforma)
function Veu.mover(j: Jogo, t: number, chao: CFrame, vel: Vector3, forca: number, nivel: number)
	if j.palco then
		Fulgor.mover(j.palco, t, chao, vel, forca, nivel, j.aperto)
	end
	if forca <= 0.02 or nivel <= 0 then
		for _, l in j.g do
			for _, a in l do
				some(a)
			end
		end
		return
	end
	j.longe = nivel < 1
	local v = chao:VectorToObjectSpace(vel) * 0.05
	local R = (j.rx + j.rz) / 2
	local q: Quadro = {
		chao = chao, H = j.h * (if j.rank >= 5 then 1.12 elseif j.rank == 4 then 1 else 0.8), rx = j.rx, rz = j.rz, R = R, rank = j.rank, f = forca,
		leva = Vector3.new(math.clamp(v.X, -0.6, 0.6), 0, math.clamp(v.Z, -0.6, 0.6)) * j.h * 0.5,
	}
	CENA[j.aura].move(j, q, t)
end

-- quantas peças estão montadas (para as provas)
function Veu.conta(j: Jogo): number
	local n = 0
	for _, l in j.g do
		for _, a in l do
			n += #a.camadas
		end
	end
	return n
end

function Veu.fim(j: Jogo)
	if j.palco then
		Fulgor.fim(j.palco)
		j.palco = nil
	end
	for _, l in j.g do
		for _, a in l do
			for _, c in a.camadas do
				c.mp:Destroy()
			end
		end
	end
end

return Veu

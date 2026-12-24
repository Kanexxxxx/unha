--!strict
-- O véu: a força que envolve o corpo INTEIRO (o broto, em Broto.luau, sai da pele; este fica em volta, do chão à cabeça).
-- Cada tipo de aura é montado com peças e com um movimento só dele: o fogo sobe e se rasga na ponta, a água arrebenta
-- em onda e volta, o raio pula de lugar, a planta trepa, o gelo cresce estalando, a partitura dá voltas no compasso.
-- Nada fica parado: toda peça nasce, sobe, se desfaz e volta em outro lugar. Tudo é função do tempo, então dá para
-- fotografar qualquer instante. Só usa MeshPart, porque partícula não aparece nas vitrines da tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Veu = {}
local TAU = math.pi * 2
local sin, cos, floor, max = math.sin, math.cos, math.floor, math.max

type Peca = { mp: MeshPart, size: Vector3, center: Vector3, rot: CFrame, jeito: string, i: number, n: number, f: number, dentro: boolean, tr: number, vel: number }
export type Jogo = { parent: Instance, pecas: { Peca }, rx: number, rz: number, h: number, quadro: number }
type Receita = { jeito: string, malha: { string }, n: number, tom: number, vel: number?, solido: boolean? }

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
-- três tons por aura: fora, meio, miolo
local TOM: { [string]: { Color3 } } = {
	fogo = { rgb(255, 74, 20), rgb(255, 158, 28), rgb(255, 232, 140) }, fatuo = { rgb(20, 96, 255), rgb(60, 190, 255), rgb(214, 255, 255) },
	maldito = { rgb(92, 20, 190), rgb(182, 60, 255), rgb(255, 190, 255) }, peconha = { rgb(34, 140, 40), rgb(140, 232, 40), rgb(244, 255, 150) },
	sangue = { rgb(130, 6, 26), rgb(230, 30, 46), rgb(255, 150, 120) }, noite = { rgb(38, 46, 160), rgb(96, 120, 255), rgb(255, 236, 170) },
	sombra = { rgb(30, 18, 44), rgb(96, 48, 150), rgb(255, 60, 60) }, agua = { rgb(28, 116, 232), rgb(96, 196, 255), rgb(240, 252, 255) },
	vento = { rgb(176, 214, 240), rgb(226, 244, 255), rgb(255, 255, 255) }, encanto = { rgb(255, 82, 150), rgb(255, 156, 200), rgb(255, 236, 246) },
	mata = { rgb(40, 140, 56), rgb(120, 206, 70), rgb(240, 255, 150) }, ipe = { rgb(240, 176, 20), rgb(255, 214, 60), rgb(255, 248, 190) },
	raio = { rgb(255, 190, 20), rgb(255, 236, 90), rgb(150, 230, 255) }, luz = { rgb(255, 206, 90), rgb(255, 238, 160), rgb(255, 255, 236) },
	gelo = { rgb(120, 200, 255), rgb(190, 236, 255), rgb(255, 255, 255) }, sabao = { rgb(255, 150, 210), rgb(140, 220, 255), rgb(255, 255, 255) },
	pauta = { rgb(255, 176, 50), rgb(70, 150, 240), rgb(255, 246, 220) },
}
local LING = { "ki_chama1", "ki_chama2" }
-- quantos `n` são para o lendário; o épico leva menos e o mítico leva mais
local RECEITA: { [string]: { Receita } } = {
	fogo = { { jeito = "sobe", malha = LING, n = 9, tom = 1 }, { jeito = "sobe", malha = LING, n = 6, tom = 2, vel = 1.25 } },
	fatuo = { { jeito = "sobe", malha = LING, n = 7, tom = 1, vel = 0.6 }, { jeito = "volta", malha = { "ki_fita" }, n = 3, tom = 2, vel = 0.7 } },
	maldito = { { jeito = "sobe", malha = LING, n = 9, tom = 1, vel = 0.8 }, { jeito = "salta", malha = { "ki_raio" }, n = 3, tom = 3 } },
	peconha = { { jeito = "sobe", malha = LING, n = 7, tom = 1, vel = 0.7 }, { jeito = "sobe", malha = { "ki_fumo" }, n = 5, tom = 2, vel = 0.5 } },
	sangue = { { jeito = "sobe", malha = LING, n = 9, tom = 1, vel = 0.9 }, { jeito = "volta", malha = { "ki_fita" }, n = 2, tom = 2, vel = -0.8 } },
	noite = { { jeito = "sobe", malha = LING, n = 8, tom = 1, vel = 0.55 }, { jeito = "volta", malha = { "ki_fita" }, n = 2, tom = 3, vel = 0.5 } },
	sombra = { { jeito = "sobe", malha = { "ki_fumo" }, n = 8, tom = 1, vel = 0.5, solido = true }, { jeito = "sobe", malha = LING, n = 5, tom = 2, vel = 0.7 } },
	agua = { { jeito = "arrebenta", malha = { "ki_onda" }, n = 9, tom = 2, solido = true }, { jeito = "volta", malha = { "ki_fita" }, n = 3, tom = 3, vel = 0.9 } },
	vento = { { jeito = "volta", malha = { "ki_fita" }, n = 8, tom = 2, vel = 1.9 }, { jeito = "sobe", malha = { "ki_fumo" }, n = 7, tom = 3, vel = 0.8 } },
	encanto = { { jeito = "volta", malha = { "ki_fita" }, n = 5, tom = 1, vel = 1 }, { jeito = "sobe", malha = LING, n = 7, tom = 2, vel = 0.7 } },
	mata = { { jeito = "trepa", malha = { "ki_ramo" }, n = 9, tom = 1, solido = true }, { jeito = "volta", malha = { "ki_fita" }, n = 3, tom = 3, vel = 0.7 } },
	ipe = { { jeito = "trepa", malha = { "ki_ramo" }, n = 7, tom = 2, solido = true }, { jeito = "volta", malha = { "ki_fita" }, n = 4, tom = 1, vel = -0.9 } },
	raio = { { jeito = "salta", malha = { "ki_raio" }, n = 7, tom = 3 }, { jeito = "sobe", malha = LING, n = 9, tom = 1, vel = 1.6 } },
	luz = { { jeito = "sobe", malha = { "ki_cristal" }, n = 8, tom = 2, vel = 0.55 }, { jeito = "volta", malha = { "ki_fita" }, n = 3, tom = 1, vel = 0.8 } },
	gelo = { { jeito = "estala", malha = { "ki_cristal" }, n = 9, tom = 2, solido = true }, { jeito = "sobe", malha = { "ki_fumo" }, n = 5, tom = 3, vel = 0.4 } },
	sabao = { { jeito = "volta", malha = { "ki_fita" }, n = 4, tom = 1, vel = 0.8 }, { jeito = "volta", malha = { "ki_fita" }, n = 3, tom = 2, vel = -0.6 } },
	pauta = { { jeito = "compasso", malha = { "ki_fita" }, n = 5, tom = 1 }, { jeito = "compasso", malha = { "ki_fita" }, n = 5, tom = 2 } },
}
local MULT = { 0, 0, 0.55, 1, 1.35 }

local function hash(n: number): number
	local x = sin(n * 91.7 + 3.1) * 43758.5453
	return x - floor(x)
end
local function suave(x: number): number
	local u = math.clamp(x, 0, 1)
	return u * u * (3 - 2 * u)
end

local function nova(malha: string, jeito: string, i: number, n: number, cor: Color3, vel: number, solido: boolean, tr: number): Peca?
	local pasta = ReplicatedStorage:FindFirstChild("Moldes")
	local src = pasta and pasta:FindFirstChild(malha)
	if not src or not src:IsA("MeshPart") then
		return nil
	end
	local mp = src:Clone()
	mp.Name = "Veu"
	mp.Color = cor
	mp.Material = if solido then Enum.Material.SmoothPlastic else Enum.Material.Neon
	mp.CastShadow = false
	mp.Transparency = 1
	return { mp = mp, size = src.Size, center = (src:GetAttribute("Center") :: Vector3?) or Vector3.zero, rot = src.CFrame.Rotation, jeito = jeito, i = i, n = n, f = (i * 0.618 + n * 0.07) % 1, dentro = false, tr = tr, vel = vel }
end

function Veu.tem(aura: string): boolean
	return RECEITA[aura] ~= nil
end

-- `rx`, `rz` = meio corpo para o lado e para a frente; `h` = altura de quem veste; `cor` puxa o tom para o dono
function Veu.novo(parent: Instance, aura: string, rank: number, rx: number, rz: number, h: number, cor: Color3?): Jogo?
	local rec, tom = RECEITA[aura], TOM[aura]
	if not rec or not tom or (MULT[rank] or 0) <= 0 then
		return nil
	end
	local j: Jogo = { parent = parent, pecas = {}, rx = rx, rz = rz, h = h, quadro = 0 }
	local function poe(malha: string, jeito: string, i: number, n: number, c: Color3, vel: number, solido: boolean, tr: number)
		local p = nova(malha, jeito, i, n, c, vel, solido, tr)
		if p then
			table.insert(j.pecas, p)
		end
	end
	for k, r in rec do
		local n = max(2, math.round(r.n * MULT[rank]))
		local c = tom[r.tom]
		c = if cor and r.tom < 3 then c:Lerp(cor, 0.22) else c
		for i = 1, n do
			poe(r.malha[i % #r.malha + 1], r.jeito, i + (k - 1) * 40, n, c, r.vel or 1, r.solido == true, if r.solido then 0.22 elseif k == 1 then 0.42 else 0.3)
		end
	end
	if rank >= 4 then
		-- o chão sente: coroa que estoura para fora e pedrisco que levanta
		poe("ki_anel", "estoura", 1, 1, tom[2], if rank >= 5 then 0.62 else 0.4, false, 0.25)
		for i = 1, if rank >= 5 then 7 else 4 do
			poe("ki_pedra", "levanta", i, 1, rgb(120, 92, 74):Lerp(tom[1], 0.25), 1, true, 0)
		end
	end
	return j
end

local function some(q: Peca)
	if q.dentro then
		q.dentro = false
		q.mp.Parent = nil
	end
end

-- `chao` = chão embaixo de quem veste, virado para onde ele olha; `forca` 0..1 nasce (passa de 1 quando se transforma)
function Veu.mover(j: Jogo, t: number, chao: CFrame, vel: Vector3, forca: number, nivel: number)
	j.quadro += 1
	local H, rx, rz = j.h, j.rx, j.rz
	local R = (rx + rz) / 2
	-- respira, e de tempos em tempos dá um tranco de força
	local s = (t * 0.38) % 1
	local tranco = forca * (1 + 0.05 * sin(t * 5.3) + 0.2 * math.exp(-((s - 0.12) / 0.07) ^ 2))
	local arrasto = chao:VectorToObjectSpace(vel) * 0.045
	arrasto = Vector3.new(math.clamp(arrasto.X, -0.7, 0.7), 0, math.clamp(arrasto.Z, -0.7, 0.7))
	for k, q in j.pecas do
		if forca <= 0.02 or nivel <= 0 or (nivel < 1 and k % 2 == 0) then
			some(q)
			continue
		end
		local i, f = q.i, q.f
		-- a: em volta do corpo (0 = lado, frente = -Z); raio: distância; y: altura; w, h: tamanho; tomba: para dentro; gira: no próprio pé
		local a, raio, y, w, h, tomba, gira, tr = 0, 1, 0, 1, 1, 0, 0, 0
		local jeito = q.jeito
		if jeito == "sobe" then
			local c = t * 0.92 * q.vel + f
			local u, volta = c % 1, floor(c)
			a = (i / q.n + 0.17 * (hash(volta * 3 + i) - 0.5)) * TAU + u * 0.5
			local frente = 0.5 + 0.5 * sin(a) -- 1 atrás, 0 na cara
			local corpo = sin(math.pi * u ^ 0.62)
			h = H * (0.3 + 0.82 * frente) * (0.4 + 0.75 * corpo) * (0.85 + 0.3 * hash(i * 5 + volta))
			w = R * (0.8 + 1.1 * corpo) * (1 - 0.3 * u) * (0.6 + 0.4 * frente)
			y = H * (0.01 + (0.1 + 0.8 * frente) * u ^ 1.25)
			raio = 1.42 - 0.62 * u ^ 1.4
			tomba = 0.1 + 0.42 * u + 0.1 * sin(t * 7 + i)
			gira = 0.22 * sin(t * 5.1 + i * 2)
			tr = max(1 - u / 0.12, suave((u - 0.5) / 0.5)) + 0.3 * (1 - frente) ^ 2
		elseif jeito == "volta" then
			local c = t * 0.42 * math.abs(q.vel) + f
			local u = c % 1
			a = i / q.n * TAU + t * 3.1 * q.vel
			h = H * (0.45 + 0.2 * sin(i * 2.1))
			w = R * (1.42 - 0.42 * u) * (0.55 + 0.45 * suave(u / 0.2))
			y = H * (-0.1 + 0.82 * u)
			raio = 0
			tomba = 0.16 * sin(t * 1.7 + i)
			tr = max(1 - u / 0.18, suave((u - 0.66) / 0.34))
		elseif jeito == "compasso" then
			-- anda uma casa por batida e para, como quem lê a partitura
			local b = t * 1.9
			local passo = floor(b) + suave((b % 1) * 2.2)
			local lado = if i > 40 then -1 else 1
			a = i / q.n * TAU + passo * 0.42 * lado
			h = H * 0.42
			w = R * 1.42
			y = H * ((i % 5) * 0.16 + 0.05 * sin(b * math.pi + i))
			raio = 0
			tr = 0.12 + 0.28 * (b % 1)
		elseif jeito == "salta" then
			local c = floor(t * 9 + f * 7)
			local u = (t * 9 + f * 7) % 1
			if hash(c * 1.7 + i) < 0.34 then
				some(q)
				continue
			end
			a = hash(c + i * 7) * TAU
			h = H * (0.38 + 0.6 * hash(c * 2 + i)) * (if hash(c * 5 + i) > 0.5 then 1 else 0.7)
			w = h * 0.9
			y = H * 0.55 * hash(c * 3 + i * 2)
			raio = 0.95 + 0.25 * hash(c * 7 + i)
			tomba = (hash(c * 11 + i) - 0.5) * 1.5
			gira = hash(c * 13 + i) * TAU
			tr = u * 0.6
		elseif jeito == "arrebenta" then
			local c = t * 0.55 + f
			local u, volta = c % 1, floor(c)
			a = (i / q.n + 0.1 * hash(volta + i)) * TAU + t * 0.5
			local sobe = if u < 0.45 then suave(u / 0.45) else 1 - 0.92 * suave((u - 0.5) / 0.5)
			local frente = 0.5 + 0.5 * sin(a)
			h = H * (0.42 + 0.72 * frente) * max(0.05, sobe)
			w = R * (1.7 + 0.4 * u)
			y = 0
			raio = 1.12 + 0.16 * u
			tomba = 0.16 - 0.22 * suave((u - 0.35) / 0.5)
			tr = max(1 - u / 0.1, suave((u - 0.72) / 0.28))
		elseif jeito == "trepa" then
			local c = t * 0.3 + f
			local u, volta = c % 1, floor(c)
			local g = suave(u / 0.42)
			local solavanco = (floor(g * 6) + suave((g * 6) % 1 * 1.5)) / 6
			a = (i / q.n + 0.1 * hash(volta + i * 3)) * TAU + solavanco * 0.9
			local frente = 0.5 + 0.5 * sin(a)
			h = H * (0.4 + 0.55 * frente) * max(0.04, solavanco)
			w = h * 0.7
			y = H * 0.3 * suave((u - 0.7) / 0.3)
			raio = 1.12
			tomba = 0.28 * solavanco + 0.09 * sin(t * 2.6 + i)
			gira = 0.25 * sin(t * 1.9 + i * 2)
			tr = suave((u - 0.76) / 0.24)
		elseif jeito == "estala" then
			local c = t * 0.36 + f
			local u, volta = c % 1, floor(c)
			local cresce = if u < 0.1 then 0.4 * suave(u / 0.025) elseif u < 0.2 then 0.4 + 0.3 * suave((u - 0.1) / 0.025) else 0.7 + 0.3 * suave((u - 0.2) / 0.025)
			a = (i / q.n + 0.13 * hash(volta + i)) * TAU
			local frente = 0.5 + 0.5 * sin(a)
			h = H * (0.24 + 0.42 * frente * hash(volta * 3 + i)) * cresce
			w = h * 0.85
			y = H * 0.5 * suave((u - 0.72) / 0.28)
			raio = 1.12 + 0.12 * hash(i)
			tomba = -0.42 + (if u > 0.62 and u < 0.72 then 0.08 * sin(t * 80) else 0)
			gira = i + suave((u - 0.72) / 0.28) * 4
			tr = suave((u - 0.76) / 0.24)
		elseif jeito == "estoura" then
			local u = (t * q.vel) % 1
			local e = 1 - (1 - u) ^ 2.4
			h = H * 0.5 * (1 - e) + 0.02
			w = R * (0.7 + 1.5 * e)
			raio = 0
			a = floor(t * q.vel) * 1.7 + e * 0.5
			tr = suave(u / 0.75)
		else -- levanta: a pedrinha treme no chão, sobe rodando e despenca no tranco
			local c = t * 0.38 + hash(i) * 0.12
			local u = c % 1
			local sobe = if u < 0.12 then 0.55 * (1 - (u / 0.12) ^ 2) elseif u < 0.3 then 0 else 0.55 * suave((u - 0.3) / 0.7)
			a = i * 2.39 + floor(c) * 0.8
			w = R * (0.1 + 0.09 * hash(i * 3))
			h = w
			y = H * sobe * (0.6 + 0.6 * hash(i * 9)) + (if u > 0.2 and u < 0.3 then 0.03 * H * math.abs(sin(t * 40)) else 0)
			raio = 1.35 + 0.35 * hash(i * 7)
			gira = t * (1 + hash(i) * 2) * (if sobe > 0 then 1 else 0)
			tomba = gira * 0.7
		end
		local alpha = q.tr + (1 - q.tr) * math.clamp(tr, 0, 1)
		if alpha > 0.97 then
			some(q)
			continue
		end
		w, h = w * tranco, h * tranco
		local ca, sa = cos(a), sin(a)
		-- sa = 1 é atrás (+Z), sa = -1 é na cara (-Z)
		local alto = (y + h * 0.5) / H
		local px, pz = ca * rx * raio * 1.16 - arrasto.X * alto * H, sa * rz * raio * 1.16 - arrasto.Z * alto * H
		local base = chao * CFrame.new(px, y, pz) * CFrame.Angles(0, math.pi / 2 - a, 0) * CFrame.Angles(-tomba, gira, 0)
		if (k + j.quadro) % 2 == 0 or not q.dentro or nivel < 1 then
			q.mp.Size = Vector3.new(q.size.X * w, q.size.Y * h, q.size.Z * w)
		end
		q.mp.CFrame = base * CFrame.new(q.center.X * w, q.center.Y * h, q.center.Z * w) * q.rot
		q.mp.Transparency = alpha
		if not q.dentro then
			q.dentro = true
			q.mp.Parent = j.parent
		end
	end
end

function Veu.fim(j: Jogo)
	for _, q in j.pecas do
		q.mp:Destroy()
	end
end

return Veu

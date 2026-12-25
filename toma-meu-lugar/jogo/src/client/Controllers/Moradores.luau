--!strict
-- A gente do mapa, viva: cada ofício é um movimento próprio, calculado pelo tempo do mundo (todos veem igual).
-- O servidor só colocou as peças; aqui elas respiram, piscam, olham para quem chega, conversam e trabalham.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Cfg = require(ReplicatedStorage.Shared.Mexe)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Gente = require(ReplicatedStorage.Shared.Moradores)
local OlhosGente = require(ReplicatedStorage.Shared.OlhosGente)
local Rotina = require(ReplicatedStorage.Shared.Rotina)
local Balao = require(script.Parent.Parent.Lib.Balao)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Mexe = require(script.Parent.Mexe)
local State = require(script.Parent.State)

local Moradores = {}

-- o que cada ofício preenche a cada quadro (tudo relativo ao corpo, tamanho 1)
export type Pose = {
	corpo: CFrame, estica: Vector3,
	cabeca: CFrame, queixo: number,
	bracoE: CFrame, bracoD: CFrame,
	extra: CFrame, extraS: Vector3, -- solto = em volta do pivô da peça
	pet: CFrame, petS: Vector3,
}
export type Quadro = { t: number, fala: number, festa: number, susto: number, perto: number, noite: number, vento: number, anda: number, la: number, sono: number }
type Olho = { pele: Part, risco: Part, base: CFrame, w: number, h: number }
type Vivo = {
	def: Gente.Morador, m: Model, base: CFrame, k: number,
	lar: CFrame, fim: CFrame, rota: { Vector3 }?, total: number, andar: Rotina.Andar, -- casa, destino e onde vai
	anda: number, la: number, sono: number, chegou: boolean, pe: number,
	pecas: { [string]: { p: BasePart, solto: CFrame, size: Vector3 } },
	olhos: { Olho }, piscaEm: number, palpebra: number,
	giro: number, olha: Vector2, -- quanto virou o corpo e a cabeça
	festaAte: number, sustoAte: number, passo: number, marco: number,
	cumprimentou: number, frase: { [string]: number }, brinquedos: { BasePart }, tem: BasePart?, pose: Pose,
}

local vivos: { [string]: Vivo } = {}
local pasta: Folder
local sin, cos, abs, max, min = math.sin, math.cos, math.abs, math.max, math.min
local A = CFrame.Angles
local UM = Vector3.one
local V = Vector3.new

local function sobe(x: number): number -- 0→1 macio
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
-- pulso: vale 1 entre a e b do ciclo, com rampas
local function janela(u: number, a: number, b: number, r: number): number
	return sobe((u - a) / r) * (1 - sobe((u - b + r) / r))
end
local function arco(u: number): number
	return if u <= 0 or u >= 1 then 0 else 4 * u * (1 - u)
end

------------------------------------------------------------------ o que cada um faz quando chega onde queria
-- por cima do ofício: `p` já vem limpa e é misturada com a do trabalho conforme `q.la`
local LA: { [string]: (q: Quadro, p: Pose) -> () } = {
	chica = function(q, p) -- aponta a vassoura para a geladeira e dá sermão
		local b = max(0, sin(q.t * 2.6)) ^ 2
		p.corpo = A(-0.08 - 0.06 * b, 0.1 * sin(q.t * 1.3), 0)
		p.bracoD = A(1.15 + 0.3 * b, 0, 0.1 * sin(q.t * 5.2))
		p.cabeca = A(0.18 - 0.2 * b, 0.12 * sin(q.t * 2.6), 0.05)
		p.pet = A(-0.5 * b, 0.3 * sin(q.t), 0)
	end,
	toninho = function(q, p) -- pula de alegria, a pipa dá volta inteira
		local h = abs(sin(q.t * 3.4))
		p.corpo = CFrame.new(0, 0.7 * h, 0) * A(0, 0.5 * sin(q.t * 1.7), 0)
		p.estica = V(1 - 0.06 * h, 1 + 0.09 * h, 1 - 0.06 * h)
		p.bracoD, p.bracoE = A(1.5, 0, 0.3 * sin(q.t * 6.8)), A(1.1 + 0.3 * h, 0, 0)
		p.cabeca = A(0.5, 0, 0.1 * sin(q.t * 3.4))
		p.extra = CFrame.new(7 * cos(q.t * 1.5), 17 + 5 * sin(q.t * 1.5), 6) * A(-0.5, 0, q.t * 1.5)
		p.extraS = UM * 1.5
	end,
	dirce = function(q, p) -- mão na boca, grita para a rua
		local g = janela((q.t / 3.2) % 1, 0.1, 0.6, 0.08)
		p.corpo = A(0.1 * g, 0.35 * sin(q.t * 0.9), 0.05 * sin(q.t * 2.7))
		p.bracoE = A(1.9 * g, 0, 0.55 * g)
		p.bracoD = A(0.6 + 0.5 * max(0, sin(q.t * 5.4)), 0, 0)
		p.cabeca = A(0.22 * g, 0.2 * sin(q.t * 0.9), 0)
		p.queixo = 0.07 * g * abs(sin(q.t * 9))
		p.pet = CFrame.new(0, 0.3 * g, 0) * A(0, q.t * 1.2, 0)
	end,
	assobio = function(q, p) -- abaixa até o chão e conversa com o broto
		local r = sin(q.t * 0.6)
		p.corpo = A(-0.34 + 0.03 * r, 0, 0.03 * r)
		p.bracoE = A(0.75 + 0.1 * sin(q.t * 1.4), 0, 0.12)
		p.cabeca = A(-0.2, 0.15 * r, 0.06)
	end,
	lume = function(q, p) -- sobe em parafuso até pegar a estrela
		local u = (q.t / 6) % 1
		local s = sobe(u * 2) * (1 - sobe((u - 0.7) / 0.3))
		p.corpo = CFrame.new(0.9 * sin(q.t * 2) * s, 0.8 + 4.2 * s, 0.9 * cos(q.t * 2) * s) * A(0.2 * s, -q.t * 2 * s, 0)
		p.bracoD = A(1.6 * s, 0, 0.1 * sin(q.t * 6))
		local z = abs(sin(q.t * 30))
		p.extra, p.extraS = A(0.12 * sin(q.t * 30), 0, 0), V(0.6 + 0.5 * z, 1, 1)
		p.pet = CFrame.new(1.3 + 1.2 * cos(q.t * 2), 1.5 * s, 0.4 + 1.2 * sin(q.t * 2)) * A(0, -q.t * 2, 0.25)
	end,
	zefa = function(q, p) -- mão na testa, vigia a nuvem e ameaça com o punho
		local u = (q.t / 5) % 1
		local briga = janela(u, 0.62, 0.95, 0.06)
		p.corpo = A(0.1, 0.35 * sin(q.t * 0.8) * (1 - briga), 0)
		p.bracoE = A(2.05, 0, 0.62)
		p.bracoD = A(0.3 + 1.7 * briga, 0, 0.16 * sin(q.t * 15) * briga)
		p.cabeca = A(0.32, 0.2 * sin(q.t * 0.8), 0.04)
	end,
	tiao = function(q, p) -- boia: só o chapéu, os olhos e o siri mandando
		p.corpo = CFrame.new(0.5 * sin(q.t * 0.5), 0.12 * sin(q.t * 1.3), 0.5 * cos(q.t * 0.5)) * A(0, 0.7 * sin(q.t * 0.3), 0.04 * sin(q.t * 1.1))
		p.cabeca = A(0.05 * sin(q.t * 1.3), 0.5 * sin(q.t * 0.45), 0)
		p.pet = CFrame.new(0.2 * sin(q.t * 1.6), 0.05 * abs(sin(q.t * 9)), 0) * A(0, q.t * 0.6, 0)
		p.extra = CFrame.new(0, -9, 0)
	end,
	astro = function(q, p) -- dedo para o céu, muda de ideia, dedo para outro lado
		local lado = if (q.t / 2.4) % 2 < 1 then 1 else -1
		local v = sobe(((q.t / 2.4) % 1) * 5)
		local g = lado * (2 * v - 1)
		p.corpo = A(0.06, 0.6 * g, 0.05 * sin(q.t * 11))
		p.bracoE = A(2.4, 0.3 * g, 0.1 * sin(q.t * 17))
		p.bracoD = A(0.4 + 0.2 * sin(q.t * 7), 0, 0)
		p.cabeca = A(0.45, 0.4 * g, 0)
		p.extra = A(0, q.t * 4, 0)
		p.pet = A(0, 0.6 * g, 0) + V(0, 0.2 * abs(sin(q.t * 6)), 0)
	end,
	nevinha = function(q, p) -- chama freguês com o corpo todo
		local b = sin(q.t * 4.2)
		p.corpo = CFrame.new(0, 0.18 * abs(b), 0) * A(0, 0.22 * sin(q.t * 1.05), 0.08 * b)
		p.bracoE = A(2.3, 0, -0.4 + 0.5 * sin(q.t * 9))
		p.bracoD = A(0.3 * max(0, b), 0, 0)
		p.cabeca = A(0.1, 0.2 * sin(q.t * 1.05), 0.12 * b)
		p.pet = CFrame.new(0, 0.35 * abs(b), 0) * A(0, q.t * 1.4, 0)
	end,
	caldo = function(q, p) -- fareja o chão feito cachorro e coça a barriga
		local u = (q.t / 5) % 1
		local f = janela(u, 0.05, 0.6, 0.1)
		p.corpo = A(-0.42 * f, 0.25 * sin(q.t * 1.2) * f, 0.04 * sin(q.t * 3) * (1 - f))
		p.cabeca = A(-0.15 * f + 0.05 * f * sin(q.t * 16), 0, 0.08 * sin(q.t * 2))
		p.bracoE = A(0.7, 0, 0.35 + 0.18 * sin(q.t * 8) * (1 - f))
		p.pet = CFrame.new(0, 0.2 * f, 0) * A(-0.3 * f, 0, 0)
	end,
	severino = function(q, p) -- verso com a mão no peito e reverência no fim
		local u = (q.t / 7.25) % 1
		local rev = janela(u, 0.78, 0.98, 0.05)
		p.corpo = A(-0.55 * rev, 0.16 * sin(q.t * 1.3) * (1 - rev), 0.04 * sin(q.t * 2.6))
		p.bracoE = A(0.9 * (1 - rev) + 0.25 * sin(q.t * 1.7), 0, -0.55 * (1 - rev))
		p.bracoD = A(0.13 * sin(q.t * 10.4) * (1 - rev), 0, 0)
		p.cabeca = A(0.2 * (1 - rev) - 0.2 * rev, 0.2 * sin(q.t * 1.3), 0.08)
		p.pet = CFrame.new(0, 0.3 * rev, 0) * A(-0.4 * rev, q.t * 0.8 * (1 - rev), 0)
	end,
	genaro = function(q, p) -- procura o corvo em todo canto, menos no próprio braço
		local g = sin(q.t * 1.8)
		p.corpo = A(0, 0.9 * g, 0.03 * sin(q.t * 23))
		p.cabeca = A(0.1 * sin(q.t * 3.6), 0.7 * g, 0.05 * sin(q.t * 27))
		p.bracoD = A(0, 0, 0.25 + 0.06 * sin(q.t * 25))
		p.pet = CFrame.new(0, 0.1 * abs(sin(q.t * 5)), 0) * A(0, -1.6 * g, 0.15)
	end,
}

------------------------------------------------------------------ ofícios
local OFICIO: { [string]: (q: Quadro, p: Pose) -> () } = {}

-- varre em leque; a cada tanto levanta a vassoura e enxota alguém que não existe
OFICIO.chica = function(q: Quadro, p: Pose)
	local u = (q.t / 13) % 1
	local bronca = janela(u, 0.8, 0.98, 0.04)
	local w = sin(q.t * 3.1)
	p.corpo = A(0.05 * bronca, 0.16 * w * (1 - bronca), 0.025 * w)
	p.bracoD = A(0.12 * w * (1 - bronca) + bronca * (0.95 + 0.22 * sin(q.t * 17)), 0.34 * w * (1 - bronca), 0.1 * w)
	p.bracoE = A(0.1 * sin(q.t * 3.1 + 0.6) + 0.5 * bronca, 0, 0)
	p.cabeca = A(-0.16 * (1 - bronca) * (1 - q.perto), -0.12 * w, 0.06 * sin(q.t * 1.55))
	-- a galinha cisca o ombro e se arrepia na bronca
	local c = (q.t / 3.7) % 1
	local bica = janela(c, 0.1, 0.42, 0.03) * abs(sin(q.t * 11))
	p.pet = CFrame.new(0, 0.1 * arco((c - 0.7) / 0.12), 0) * A(-0.7 * bica, 0.5 * sin(q.t * 0.8) + bronca * sin(q.t * 23) * 0.3, 0)
	p.petS = UM * (1 + 0.18 * bronca)
end

-- malabares de verdade: braços alternam, o quadril marca o tempo; as frutas são brinquedos à parte
OFICIO.dirce = function(q: Quadro, p: Pose)
	local f = q.t * 5.4
	p.corpo = A(0, 0.1 * sin(f / 2), 0.07 * sin(f / 2)) + V(0.09 * sin(f / 2), 0.05 * abs(sin(f / 2)), 0)
	p.bracoD = A(0.2 + 0.42 * max(0, sin(f)), 0.1, 0)
	p.bracoE = A(0.2 + 0.42 * max(0, sin(f + math.pi)), -0.1, 0)
	p.cabeca = A(0.2 + 0.06 * sin(f), 0.22 * sin(f / 2), 0)
	-- o mico se estica para roubar, erra e gira
	local u = (q.t / 6) % 1
	local pulo = arco((u - 0.55) / 0.2)
	p.pet = CFrame.new(0.35 * pulo, 0.9 * pulo, -0.3 * pulo) * A(0.15 * sin(q.t * 9) * (1 - pulo), pulo * 0.6 + 6.283 * sobe((u - 0.55) / 0.2), 0.12 * sin(q.t * 4))
end

-- puxa a linha aos trancos, na ponta do pé; a pipa responde lá em cima
OFICIO.toninho = function(q: Quadro, p: Pose)
	local puxa = max(0, sin(q.t * 2.3)) ^ 3
	p.corpo = CFrame.new(0, 0.1 * puxa, 0) * A(0.1 * puxa, 0.18 * sin(q.t * 0.7), 0.05 * sin(q.t * 1.9))
	p.estica = V(1 - 0.03 * puxa, 1 + 0.05 * puxa, 1 - 0.03 * puxa)
	p.bracoD = A(-0.55 * puxa + 0.12, 0, 0.1 * sin(q.t * 2.3))
	p.bracoE = A(0.24 * sin(q.t * 9) * puxa, 0, 0)
	p.cabeca = A(0.42 * (1 - q.perto), 0.2 * sin(q.t * 0.7), 0)
	-- a pipa desenha oito deitado; com vento ela abre mais
	local g = 1 + 0.5 * q.vento
	local x, y = sin(q.t * 0.62) * 6.5 * g, sin(q.t * 1.24) * 1.6 * g
	p.extra = CFrame.new(x - 2, 15 + y + puxa * 1.3, 7) * A(-0.5, 0.35 * cos(q.t * 0.62), -0.55 * cos(q.t * 0.62)) * A(0, 0, 0.12 * sin(q.t * 7))
	p.extraS = UM * 1.5
	p.pet = CFrame.new(0, 0.1 * sin(q.t * 0.9), 0) * A(0, 0, 0.09 * sin(q.t * 2.6)) -- o calango sobe e desce a perna
	p.petS = V(1, 1 + 0.05 * sin(q.t * 6), 1)
end

-- quase árvore: respira devagar, bate o cajado de vez em quando; o passarinho entra e sai da barba
OFICIO.assobio = function(q: Quadro, p: Pose)
	local r = sin(q.t * 0.7)
	p.corpo = A(0, 0, 0.03 * sin(q.t * 0.43)) * A(0.02 * r, 0, 0)
	p.estica = V(1 + 0.015 * r, 1 + 0.022 * r, 1 + 0.015 * r)
	local bate = arco(((q.t / 7) % 1 - 0.5) / 0.07)
	p.bracoD = CFrame.new(0, 0.55 * bate, 0) * A(0.05 * r, 0, 0)
	p.bracoE = A(0.15 + 0.12 * sin(q.t * 0.6), 0, 0.06 * r)
	p.cabeca = A(0.05 * r, 0.3 * sin(q.t * 0.27) * (1 - q.perto), 0.08 * sin(q.t * 0.33))
	local u = (q.t / 9) % 1
	local fora = janela(u, 0.12, 0.8, 0.05)
	p.pet = CFrame.new(0, -0.32 * (1 - fora), 0.35 * (1 - fora)) * A(0.25 * abs(sin(q.t * 8)) * janela(u, 0.3, 0.5, 0.03), 0.9 * sin(q.t * 1.3), 0)
	p.petS = UM * (0.35 + 0.65 * fora)
end

-- não pisa: boia, as asas zunem, o lampião balança; o vaga-lume de estimação faz órbita
OFICIO.lume = function(q: Quadro, p: Pose)
	local b = sin(q.t * 1.7)
	p.corpo = CFrame.new(0.15 * sin(q.t * 0.9), 0.75 + 0.22 * b, 0) * A(0.06 * cos(q.t * 1.7), 0.2 * sin(q.t * 0.6), 0.05 * sin(q.t * 0.9))
	p.bracoD = A(0.16 * sin(q.t * 1.7 + 0.8), 0, 0.12 * sin(q.t * 2.1))
	p.bracoE = A(0.12 * sin(q.t * 1.3), 0, 0)
	p.cabeca = A(0.05 * b, 0.16 * sin(q.t * 0.8), 0.1 * sin(q.t * 1.1))
	local z = abs(sin(q.t * 24))
	p.extra = A(0.12 * sin(q.t * 24), 0, 0)
	p.extraS = V(0.66 + 0.4 * z, 1, 1)
	local o = q.t * 1.15
	p.pet = CFrame.new(1.3 + 1.75 * cos(o), 0.35 * sin(q.t * 2.3), 0.4 + 1.5 * sin(o)) * A(0, -o + math.pi, 0.25)
	p.petS = V(1, 1, 1 + 0.12 * sin(q.t * 9))
end

-- esfrega com o corpo todo; de tempos em tempos torce a roupa
OFICIO.zefa = function(q: Quadro, p: Pose)
	local u = (q.t / 9) % 1
	local torce = janela(u, 0.72, 0.95, 0.04)
	local w = sin(q.t * 7.2) * (1 - torce)
	p.corpo = A(-0.16 - 0.07 * w + 0.16 * torce, 0, 0.02 * w)
	p.bracoD = A(-0.12 * w + 0.4 * torce, 0.14 * torce * sin(q.t * 9), 0) + V(0, 0, 0.12 * w)
	p.bracoE = A(0.12 * w + 0.4 * torce, 0.14 * torce * sin(q.t * 9), 0) + V(0, 0, -0.12 * w)
	p.cabeca = A(0.14 + 0.05 * w, 0, 0.09 * sin(q.t * 1.2) + 0.12 * torce * sin(q.t * 9))
	p.extra = A(0, 0, 0.012 * w)
	p.pet = CFrame.new(0.1 * sin(q.t * 0.9), 0.06 * sin(q.t * 3.4), 0.08 * cos(q.t * 0.9)) * A(0.1 * sin(q.t * 3.4), q.t * 0.35, 0.1 * sin(q.t * 2.2))
end

-- espera… espera… a boia afunda e ele briga com o peixe
local PESCA = 17
OFICIO.tiao = function(q: Quadro, p: Pose)
	local u = (q.t / PESCA) % 1
	local briga = janela(u, 0.62, 0.8, 0.03)
	local salto = (u - 0.76) / 0.12
	local treme = sin(q.t * 21) * briga
	p.corpo = A(0.24 * briga + 0.02 * sin(q.t * 1.1), 0.05 * treme, 0.03 * treme)
	p.bracoD = A(0.55 * briga + 0.04 * sin(q.t * 1.4) + 0.06 * treme, 0, 0)
	p.bracoE = A(0.45 * briga + 0.05 * sin(q.t * 1.4), 0.1 * treme, 0)
	p.cabeca = A(-0.08 * (1 - briga) * (1 - q.perto), 0.1 * sin(q.t * 0.5), 0.07 * sin(q.t * 0.8))
	-- o peixe pula em arco, dá uma cambalhota e cai de volta (fora disso mora embaixo d'água)
	local a = arco(salto)
	p.extra = CFrame.new(1.5 - 1.2 * salto * (if a > 0 then 1 else 0), -5 + 9.5 * a, -8.5) * A(6.283 * salto, 0.4, 0)
	p.extraS = UM * 1.15
	-- o siri anda de lado na aba
	p.pet = CFrame.new(0.24 * sin(q.t * 1.6), 0.05 * abs(sin(q.t * 9)), 0) * A(0, 0, 0.1 * sin(q.t * 1.6)) * A(0, 0.3 * briga * sin(q.t * 12), 0)
	p.petS = V(1, 1 + 0.12 * briga, 1)
end

-- eletricidade no corpo: tiques, e a cada onze segundos o choque
local CHOQUE = 11
OFICIO.astro = function(q: Quadro, p: Pose)
	local u = (q.t / CHOQUE) % 1
	local z = janela(u, 0.7, 0.8, 0.02)
	local tique = if sin(q.t * 1.9) > 0.93 then sin(q.t * 60) * 0.05 else 0
	local e = sin(q.t * 70) * z
	p.corpo = CFrame.new(0.07 * e, 0.35 * arco((u - 0.7) / 0.09), 0) * A(0.05 * sin(q.t * 1.3), 0.12 * sin(q.t * 0.8), 0.04 * e)
	p.estica = V(1 - 0.06 * z, 1 + 0.08 * z, 1 - 0.06 * z)
	p.bracoD = CFrame.new(0, 0.35 * janela(u, 0.55, 0.8, 0.05), 0) * A(0.05 * sin(q.t * 1.3), 0, 0.03 * e)
	p.bracoE = A(0.18 * sin(q.t * 3.1) + 0.8 * z, 0.3 * sin(q.t * 3.1), 0.2 * e)
	p.cabeca = A(tique + 0.12 * (1 - q.perto), tique * 3 + 0.18 * sin(q.t * 0.9), 0.05 * sin(q.t * 2.7) + 0.12 * e)
	p.extra = A(0, q.t * (0.7 + 3.4 * q.vento) + 14 * sobe((u - 0.7) / 0.25), 0) -- o galo gira com o vento de verdade
	p.pet = CFrame.new(0, 0.5 * arco((u - 0.72) / 0.1), 0) * A(0, 0.4 * sin(q.t * 0.7), 0.05 * sin(q.t * 2))
	p.petS = UM * (1 + 0.22 * z) * (1 + 0.02 * sin(q.t * 3))
end

-- balança o carrinho, toca o sino e dá tchau para a rua inteira
OFICIO.nevinha = function(q: Quadro, p: Pose)
	local u = (q.t / 8) % 1
	local tchau = max(janela(u, 0.5, 0.85, 0.05), q.perto * 0.6)
	local b = sin(q.t * 3)
	p.corpo = CFrame.new(0, 0.07 * abs(b), 0) * A(0, 0.05 * b, 0.05 * b)
	p.estica = V(1 + 0.025 * abs(b), 1 - 0.03 * abs(b), 1 + 0.025 * abs(b))
	p.bracoE = A(1.75 * tchau, 0, tchau * (-0.75 + 0.35 * sin(q.t * 9)))
	p.bracoD = A(0.04 * b, 0, 0)
	p.cabeca = A(0.05 * b, 0, 0.13 * sin(q.t * 1.5))
	p.extra = A(0, 0, 0.012 * b)
	p.pet = CFrame.new(0.14 * sin(q.t * 1.1), 0.05 * abs(sin(q.t * 5)), 0) * A(0, 0.5 * sin(q.t * 1.1), 0.16 * sin(q.t * 5))
	p.petS = V(1, 1 - 0.04 * abs(sin(q.t * 5)), 1)
end

-- mexe o tacho em círculo com o peso da barriga; prova, pensa, aprova
OFICIO.caldo = function(q: Quadro, p: Pose)
	local u = (q.t / 12) % 1
	local prova = janela(u, 0.74, 0.96, 0.05)
	local w = q.t * 2.2
	local m = 1 - prova
	p.corpo = A(-0.05 * cos(w) * m + 0.04 * prova, 0.07 * sin(w) * m, 0.05 * sin(w) * m)
	p.estica = V(1 + 0.02 * sin(w), 1 - 0.015 * sin(w), 1 + 0.02 * sin(w))
	p.bracoD = CFrame.new(0.16 * sin(w) * m, 0.5 * prova, 0.16 * cos(w) * m) * A(0.13 * cos(w) * m + 0.28 * prova, 0, 0.12 * sin(w) * m)
	p.bracoE = A(0.08 * sin(w) + 0.35 * prova, 0, 0)
	p.cabeca = A(-0.12 * m * (1 - q.perto) + 0.14 * prova, 0.08 * sin(w), 0.1 * prova * sin(q.t * 5))
	p.extra = A(0.008 * sin(q.t * 13), 0, 0.012 * sin(q.t * 11))
	-- o ratinho rege a panela com a colher
	p.pet = CFrame.new(0, 0.06 * abs(sin(q.t * 6)), 0) * A(0.12 * sin(q.t * 6), 0.35 * sin(w), 0)
	p.petS = V(1, 1 + 0.06 * sin(q.t * 6), 1)
end

-- moda de viola: a mão direita rasga em grupos de quatro, a esquerda anda no braço, o pé marca
OFICIO.severino = function(q: Quadro, p: Pose)
	local b = q.t * 5.2
	local compasso = (b / 6.283 / 2) % 1
	local rasga = sin(b * 2) * (if compasso < 0.8 then 1 else 0.15)
	p.corpo = CFrame.new(0, 0.05 * abs(sin(b / 2)), 0) * A(0.03 * sin(b / 2), 0.12 * sin(b / 4), 0.06 * sin(b / 4))
	p.bracoD = A(0.13 * rasga, 0, 0.1 * rasga)
	p.bracoE = CFrame.new(0.12 * math.round(sin(q.t * 1.1) * 2) / 2, 0.05 * math.round(sin(q.t * 1.1) * 2) / 2, 0) * A(0.04 * rasga, 0, 0)
	p.cabeca = A(0.1 * abs(sin(b / 2)), 0.18 * sin(b / 4), 0.12 * sin(b / 4))
	p.extra = A(0, 0, 0.02 * rasga)
	-- o tatu dança no contratempo
	p.pet = CFrame.new(0, 0.22 * abs(sin(b / 2 + 0.8)), 0) * A(0, 0.3 * sin(b / 4), 0.14 * sin(b / 2))
	p.petS = V(1 + 0.05 * sin(b), 1 - 0.07 * sin(b), 1 + 0.05 * sin(b))
end

-- duro feito pau… até o corvo grasnar
local SUSTO = 10
OFICIO.genaro = function(q: Quadro, p: Pose)
	local u = (q.t / SUSTO) % 1
	local grito = arco((u - 0.6) / 0.09)
	local treme = 0.025 + 0.06 * janela(u, 0.6, 0.85, 0.05)
	local v = 0.04 + 0.05 * q.vento
	p.corpo = CFrame.new(0, 0.9 * grito, 0) * A(0.02 * sin(q.t * 1.1), 0.08 * sin(q.t * 0.5), v * sin(q.t * 0.9))
	p.estica = V(1 - 0.05 * grito, 1 + 0.1 * grito, 1 - 0.05 * grito)
	p.bracoD = A(0, 0, 0.9 * grito + treme * sin(q.t * 31))
	p.bracoE = A(0, 0, -0.12 * grito + treme * sin(q.t * 29 + 1))
	-- olha o corvo de rabo de olho e desvira rápido
	local espia = janela(u, 0.2, 0.42, 0.04)
	p.cabeca = A(0.12 * grito, 0.75 * espia + 0.05 * sin(q.t * 33) * grito, 0.06 * sin(q.t * 0.9))
	local cra = janela(u, 0.55, 0.68, 0.02)
	p.pet = CFrame.new(0.22 * sin(q.t * 0.7), 0.12 * abs(sin(q.t * 7)) * (if sin(q.t * 0.7) > 0.4 then 1 else 0), 0) * A(-0.35 * cra, 0.7 * sin(q.t * 0.8) - 0.9 * espia, 0.2 * sin(q.t * 1.7))
	p.petS = UM * (1 + 0.16 * cra)
end

local function novaPose(): Pose
	return { corpo = CFrame.identity, estica = UM, cabeca = CFrame.identity, queixo = 0, bracoE = CFrame.identity, bracoD = CFrame.identity, extra = CFrame.identity, extraS = UM, pet = CFrame.identity, petS = UM }
end
local function limpa(p: Pose)
	p.corpo, p.estica, p.cabeca, p.queixo = CFrame.identity, UM, CFrame.identity, 0
	p.bracoE, p.bracoD, p.extra, p.extraS, p.pet, p.petS = CFrame.identity, CFrame.identity, CFrame.identity, UM, CFrame.identity, UM
end

local function mistura(a: Pose, b: Pose, u: number)
	a.corpo, a.cabeca = a.corpo:Lerp(b.corpo, u), a.cabeca:Lerp(b.cabeca, u)
	a.bracoE, a.bracoD = a.bracoE:Lerp(b.bracoE, u), a.bracoD:Lerp(b.bracoD, u)
	a.extra, a.pet = a.extra:Lerp(b.extra, u), a.pet:Lerp(b.pet, u)
	a.estica, a.extraS, a.petS = a.estica:Lerp(b.estica, u), a.extraS:Lerp(b.extraS, u), a.petS:Lerp(b.petS, u)
	a.queixo += (b.queixo - a.queixo) * u
end
local outra = novaPose()
-- o carro, a tina e o tacho são do lugar; a pipa e o carrinho de picolé vão junto
local DO_LAR: { [string]: boolean } = { zefa = true, caldo = true, tiao = true }

-- peças que não acompanham o corpo: ficam no chão ou no céu
local FIXA: { [string]: boolean } = { zefa = true, nevinha = true, caldo = true, tiao = true, toninho = true }
-- em que o bichinho está montado (padrão: no corpo)
local MONTA: { [string]: string } = { tiao = "Head", genaro = "ArmL", assobio = "Head", nevinha = "Extra", zefa = "Extra", astro = "chao", severino = "chao" }

local function quadro(v: Vivo, t: number, perto: number): Quadro
	local agora = os.clock()
	local mix = Ceu.mix(Ceu.now())
	return {
		t = t + #v.def.nome * 1.37, -- ninguém mexe junto com ninguém
		fala = if Balao.falando(v.m.PrimaryPart :: BasePart) then 1 else 0,
		festa = max(0, v.festaAte - agora), susto = max(0, v.sustoAte - agora),
		perto = perto, noite = Ceu.dark(Ceu.now()), vento = mix.vento, anda = v.anda, la = v.la, sono = v.sono,
	}
end

-- calcula onde vai cada peça. Puro: não encosta no mundo (os testes usam direto).
function Moradores.resolve(def: Gente.Morador, base: CFrame, giro: number, olha: Vector2, q: Quadro, p: Pose, lar: CFrame?): { [string]: { cf: CFrame, s: Vector3 } }
	limpa(p)
	OFICIO[def.id](q, p)
	local k = def.tam
	local j = Rotina.JEITO[def.id]
	if q.la > 0.01 then
		limpa(outra)
		LA[def.id](q, outra)
		mistura(p, outra, q.la)
	end
	if q.anda > 0.01 and j then
		-- andando o serviço fica pela metade: o corpo é do passo (a fruta e a viola continuam)
		local guarda = if def.id == "dirce" or def.id == "severino" or def.id == "toninho" or def.id == "lume" then 0.25 else 0.8
		limpa(outra)
		outra.extra, outra.extraS, outra.pet, outra.petS = p.extra, p.extraS, p.pet, p.petS
		mistura(p, outra, q.anda * guarda)
		local f = q.t * j.passo * math.pi
		local h = abs(sin(f))
		local torto = if def.id == "astro" then 0.35 * sin(q.t * 2.3) else 0 -- não sabe andar reto
		p.corpo = CFrame.new(torto * q.anda, j.pulo * h * q.anda, 0) * p.corpo * A(-j.inclina * q.anda, (0.09 * cos(f) + torto) * q.anda, j.rola * sin(f) * q.anda)
		local pousa = (1 - h) ^ 3 * math.min(0.09, j.pulo * 0.3) * q.anda
		p.estica *= V(1 + pousa, 1 - pousa, 1 + pousa)
		if def.id ~= "nevinha" and def.id ~= "dirce" and def.id ~= "severino" then
			p.bracoE *= A(0.32 * cos(f) * q.anda, 0, 0)
			p.bracoD *= A(-0.22 * cos(f) * q.anda, 0, 0)
		end
	end
	if q.sono > 0.01 then
		limpa(outra)
		local r = sin(q.t * 1.05)
		outra.corpo = A(0.05, 0, 0.05 * sin(q.t * 0.35))
		outra.estica = V(1 + 0.02 * r, 1 - 0.03 + 0.025 * r, 1 + 0.02 * r)
		outra.cabeca = A(-0.34 + 0.05 * r, 0.1, 0.16) -- queixo no peito, tombada
		outra.pet = A(-0.3, 0, 0.06 * r)
		outra.petS = V(1 + 0.03 * r, 0.94 - 0.03 * r, 1 + 0.03 * r)
		if def.id == "toninho" then
			outra.extra, outra.extraS = CFrame.new(-1.4, 2.2 + 0.2 * r, 2.4) * A(-0.9, 0.3, 0.05 * r), UM * 1.5 -- a pipa dorme baixinho
		elseif def.id == "tiao" then
			outra.extra = CFrame.new(0, -9, 0)
		end
		mistura(p, outra, q.sono)
	end
	-- conversar por cima do trabalho: a cabeça marca as sílabas e uma mão acompanha
	if q.fala > 0 then
		p.queixo = 0.045 * abs(sin(q.t * 13))
		p.cabeca *= A(0.07 * sin(q.t * 6.5), 0, 0.05 * sin(q.t * 4.1))
		p.corpo *= A(0, 0, 0.02 * sin(q.t * 4.1))
	end
	-- recebeu o pedido: dois pulos e um rodopio
	local gira = 0
	if q.festa > 0 then
		local u = 1 - math.clamp(q.festa / 1.8, 0, 1)
		local h = abs(sin(u * math.pi * 2)) * (1 - u * 0.4)
		p.corpo = CFrame.new(0, 1.1 * h, 0) * p.corpo
		p.estica *= V(1 - 0.08 * h, 1 + 0.12 * h, 1 - 0.08 * h)
		p.bracoE *= A(0.7 * h, 0, -0.3 * h)
		p.bracoD *= A(0.5 * h, 0, 0.3 * h)
		if not FIXA[def.id] then
			gira = 6.283 * sobe(u * 1.6)
		end
	end
	if q.susto > 0 then
		local u = q.susto / 0.7
		p.corpo *= A(0.3 * u, 0.3 * sin(q.t * 40) * u, 0)
		p.estica *= V(1 + 0.1 * u, 1 - 0.14 * u, 1 + 0.1 * u)
	end
	local out: { [string]: { cf: CFrame, s: Vector3 } } = {}
	local chao = base * A(0, giro + gira, 0)
	local corpo = chao * (CFrame.new(p.corpo.Position * k) * p.corpo.Rotation)
	local function junta(em: CFrame, pivo: Vector3, mov: CFrame): CFrame
		local a = pivo * k
		return em * CFrame.new(a + mov.Position * k) * mov.Rotation * CFrame.new(-a)
	end
	out.Corpo = { cf = corpo, s = p.estica }
	local alto = V(0, (p.estica.Y - 1) * def.ombro.Y, 0) -- o tronco esticou: ombro e cabeça sobem junto
	local cab = def.cabeca
	out.Head = { cf = junta(corpo, cab, CFrame.new(alto) * A(0, olha.X, 0) * A(olha.Y, 0, 0) * p.cabeca), s = V(1, 1 - p.queixo, 1) }
	out.ArmR = { cf = junta(corpo, def.ombro, CFrame.new(alto) * p.bracoD), s = UM }
	out.ArmL = { cf = junta(corpo, def.ombro * V(-1, 1, 1), CFrame.new(alto) * p.bracoE), s = UM }
	if def.extra then
		out.Extra = { cf = junta(if FIXA[def.id] then (if DO_LAR[def.id] and lar then lar else base) elseif def.id == "astro" then out.Head.cf else corpo, def.extra, p.extra), s = p.extraS }
	end
	local monta = MONTA[def.id]
	local em = if monta == "chao" then base elseif monta then out[monta].cf else corpo
	out.Pet = { cf = junta(em, def.pet, p.pet), s = p.petS }
	return out
end

-- posição final da malha: escala em volta do pivô da peça
local PIVO: { [string]: string } = { Extra = "extra", Pet = "pet" }
local function assenta(def: Gente.Morador, nome: string, r: { cf: CFrame, s: Vector3 }, solto: CFrame): CFrame
	local quem = PIVO[nome]
	local pivo = if quem == "extra" then (def.extra or Vector3.zero) * def.tam elseif quem == "pet" then def.pet * def.tam elseif nome == "Head" then def.cabeca * def.tam else Vector3.zero
	return r.cf * CFrame.new(pivo + (solto.Position - pivo) * r.s) * solto.Rotation
end
Moradores.assenta = assenta

------------------------------------------------------------------ pálpebras
local function bola(cor: Color3): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Color = cor
	p.Material = Enum.Material.SmoothPlastic
	p.Transparency = 1
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = p
	p.Parent = pasta
	return p
end

local function pisca(v: Vivo, cabeca: CFrame, agora: number, dt: number, quer: number)
	if agora > v.piscaEm then
		quer = 1
		if agora > v.piscaEm + 0.11 then
			v.piscaEm = agora + (if math.random() < 0.22 then 0.18 else 1.6 + math.random() * 3.6)
		end
	end
	v.palpebra += (quer - v.palpebra) * min(1, dt * 26)
	local u = v.palpebra
	local tr = if u > 0.05 then 0 else 1
	for _, o in v.olhos do
		if o.pele.Transparency ~= tr then
			o.pele.Transparency = tr
			o.risco.Transparency = tr
		end
		if tr == 0 then
			local h = o.h * 2.24 * max(u, 0.08)
			local cf = cabeca * o.base
			o.pele.Size = V(o.w * 2.24, h, 0.34)
			o.pele.CFrame = cf * CFrame.new(0, o.h * 1.12 - h / 2, 0)
			o.risco.Size = V(o.w * 2.1, 0.09, 0.4)
			o.risco.CFrame = cf * CFrame.new(0, o.h * 1.12 - h + 0.05, 0)
		end
	end
end

------------------------------------------------------------------ brinquedos: o que gira em volta do ofício
local function molde(achado: string, tam: number): BasePart?
	local def = Cfg.Achados[achado]
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = def and moldes and moldes:FindFirstChild(def.molde or ("ach_" .. achado))
	if not src or not src:IsA("BasePart") then
		return nil
	end
	local p = src:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size *= tam / max(p.Size.X, p.Size.Y, p.Size.Z)
	p.Parent = pasta
	return p
end
local function conta(cor: Color3, tam: number, neon: boolean, tr: number?): Part
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Color = cor
	p.Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	p.Transparency = tr or 0
	p.Size = UM * tam
	p.Parent = pasta
	return p
end
local function linha(a: BasePart, em: Vector3, b: BasePart, bEm: Vector3, barriga: number)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = em, bEm
	a0.Parent, a1.Parent = a, b
	local l = Instance.new("Beam")
	l.Attachment0, l.Attachment1 = a0, a1
	l.Width0, l.Width1 = 0.05, 0.05
	l.FaceCamera = true
	l.Segments = 14
	l.CurveSize0, l.CurveSize1 = barriga, -barriga
	l.Color = ColorSequence.new(Color3.fromRGB(250, 246, 232))
	l.LightInfluence = 1
	l.Parent = a
end
local function vapor(pai: BasePart, em: Vector3, forma: string, cor: Color3, rate: number, tam: number)
	local a = Instance.new("Attachment")
	a.Position = em
	a.Parent = pai
	local e = Instance.new("ParticleEmitter")
	e.Texture = Formas.get(forma)
	e.Color = ColorSequence.new(cor)
	e.Rate = rate
	e.Lifetime = NumberRange.new(1.8, 3)
	e.Speed = NumberRange.new(1, 2.2)
	e.SpreadAngle = Vector2.new(14, 14)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, tam * 0.3), NumberSequenceKeypoint.new(0.5, tam), NumberSequenceKeypoint.new(1, tam * 1.5) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.45), NumberSequenceKeypoint.new(1, 1) })
	e.Rotation = NumberRange.new(-30, 30)
	e.RotSpeed = NumberRange.new(-25, 25)
	e.Parent = a
end

local FRUTAS = { "banana", "manga", "abacaxi" }
local function equipa(v: Vivo)
	local id, b, k = v.def.id, v.brinquedos, v.k
	local function peca(n: string): BasePart?
		return if v.pecas[n] then v.pecas[n].p else nil
	end
	if id == "dirce" then
		for _, f in FRUTAS do
			local p = molde(f, 1.05)
			if p then
				table.insert(b, p)
			end
		end
	elseif id == "toninho" then
		local pipa, mao = peca("Extra"), peca("ArmL")
		if pipa and mao then
			linha(mao, V(0, 0, 0), pipa, V(0, 0, 0), 5)
		end
	elseif id == "tiao" then
		local vara = peca("ArmR")
		local boia = conta(Color3.fromRGB(230, 60, 46), 0.55, false)
		table.insert(b, boia)
		if vara then
			local s = v.pecas.ArmR.solto
			linha(vara, s:PointToObjectSpace(V(1.5, 4.6, -3.8) * k), boia, V(0, 0.2, 0), 1.2)
		end
	elseif id == "zefa" then
		for i = 1, 7 do
			table.insert(b, conta(Color3.fromHSV(0.5 + i * 0.05, 0.16, 1), 0.3 + i * 0.07, false, 0.45))
		end
	elseif id == "caldo" then
		for i = 1, 6 do
			table.insert(b, conta(Color3.fromRGB(96, 44, 30), 0.4, false))
		end
		local tacho = peca("Extra")
		if tacho then
			vapor(tacho, V(0, tacho.Size.Y * 0.3, 0), "fumaca", Color3.fromRGB(250, 240, 226), 5, 2.2)
		end
	elseif id == "nevinha" then
		local car = peca("Extra")
		if car then
			vapor(car, V(0, -car.Size.Y * 0.12, 0), "floco", Color3.fromRGB(226, 246, 255), 3, 0.5)
		end
	elseif id == "lume" then
		for _ = 1, 8 do
			table.insert(b, conta(Color3.fromRGB(242, 255, 110), 0.16, true))
		end
		local lampiao = peca("ArmR")
		if lampiao then
			local a = Instance.new("Attachment")
			a.Position = v.pecas.ArmR.solto:PointToObjectSpace(V(1.15, 1.9, -1.08) * k)
			a.Parent = lampiao
			local l = Instance.new("PointLight")
			l.Name = "Lampiao"
			l.Color = Color3.fromRGB(255, 222, 120)
			l.Range, l.Brightness = 22, 0.4
			l.Parent = a
		end
	elseif id == "astro" then
		table.insert(b, conta(Color3.fromRGB(255, 244, 160), 0.36, true))
	end
end

-- a boia assenta na água de verdade (ou no chão, se o rio for raso ali)
local niveis: { [string]: number } = {}
local function nivel(v: Vivo): number
	local n = niveis[v.def.id]
	if not n then
		local at = v.lar * V(1.4, 0, -9.5)
		local h = Continente.height(at.X, at.Z)
		n = Continente.water(at.X, at.Z, h) or h + 0.3
		niveis[v.def.id] = n
	end
	return n
end

local function brinca(v: Vivo, q: Quadro, r: { [string]: { cf: CFrame, s: Vector3 } })
	local id, b, k, base = v.def.id, v.brinquedos, v.k, if DO_LAR[v.def.id] then v.lar else v.base
	if id == "dirce" then
		-- cascata: cada fruta sobe de uma mão, cruza e cai na outra
		for i, p in b do
			local c = (q.t * 0.86 + (i - 1) / 3) % 1 * 2
			local lado = if c < 1 then 1 else -1
			local u = c % 1
			local x = lado * (0.95 - 1.9 * u)
			local at = V(x * k, (2.45 + 3.6 * arco(u)) * k, (-1.25 - 0.25 * sin(u * 3.14)) * k)
			local noAr = r.Corpo.cf * CFrame.new(at) * A(q.t * 6 + i, q.t * 4, 0)
			-- dormiu: as três ficam juntinhas no pé dela
			p.CFrame = if q.sono > 0.01 then noAr:Lerp(base * CFrame.new((i - 2) * 0.75 * k, 0.42 * k, -1.7 * k) * A(0, i, 0.4), q.sono) else noAr
		end
	elseif id == "tiao" then
		local u = (q.t / PESCA) % 1
		local briga = janela(u, 0.62, 0.8, 0.03)
		local boia = b[1]
		local agua = nivel(v)
		local p = base * V(1.4 + 0.4 * briga * sin(q.t * 13), 0, -9.5)
		boia.CFrame = CFrame.new(p.X, agua + 0.06 * sin(q.t * 2.2) - 0.5 * briga, p.Z)
	elseif id == "zefa" then
		for i, p in b do
			local u = (q.t * (0.16 + 0.02 * i) + i * 0.37) % 1
			p.CFrame = base * CFrame.new((0.7 * sin(i * 2.4) + 0.4 * sin(q.t * 1.3 + i)) * k, (1.5 + 5.5 * u) * k, (-1.75 + 0.6 * cos(i * 2.4)) * k)
			p.Transparency = if u > 0.94 then 1 else 0.45
		end
	elseif id == "caldo" then
		for i, p in b do
			local u = (q.t * 0.55 + i * 0.29) % 1
			local a = i * 2.4 + math.floor(q.t * 0.55 + i * 0.29) * 1.7
			local s = 0.1 + 0.5 * sobe(u)
			p.Size = V(s, s * 0.8, s)
			p.Transparency = if u > 0.93 then 1 else 0
			p.CFrame = base * CFrame.new(0.62 * cos(a) * k, 1.56 * k, (-2.15 + 0.62 * sin(a)) * k)
		end
	elseif id == "lume" then
		for i, p in b do
			local a = q.t * (0.35 + 0.05 * i) * (if i % 2 == 0 then 1 else -1) + i * 0.8
			local rr = 2.2 + 0.4 * i
			p.CFrame = base * CFrame.new(cos(a) * rr, 2.4 + 1.6 * sin(q.t * 0.7 + i * 1.9), sin(a) * rr)
			local acende = max(0, sin(q.t * 2.1 + i * 2.7))
			p.Transparency = 1 - acende * (0.35 + 0.65 * q.noite)
			p.Size = UM * (0.1 + 0.16 * acende)
		end
		local arm = v.pecas.ArmR
		local l = arm and arm.p:FindFirstChild("Lampiao", true)
		if l and l:IsA("PointLight") then
			l.Brightness = (0.3 + 2 * q.noite) * (0.9 + 0.1 * sin(q.t * 9))
		end
	elseif id == "astro" then
		local u = (q.t / CHOQUE) % 1
		local z = janela(u, 0.62, 0.8, 0.02)
		local p = b[1]
		p.CFrame = r.ArmR.cf * CFrame.new(V(1, 5.08, -1.05) * k)
		p.Size = UM * (0.24 + (0.5 + 0.3 * abs(sin(q.t * 47))) * z)
	end
end

------------------------------------------------------------------ marcos do ofício: som e desenho uma vez por ciclo
type Marco = { ciclo: number, em: { number }, faz: (v: Vivo, n: number) -> () }
local function em(v: Vivo, p: Vector3): Vector3
	return v.base * (p * v.k)
end
local MARCO: { [string]: Marco } = {
	chica = { ciclo = 13, em = { 0.08, 0.24, 0.4, 0.56, 0.72, 0.84 }, faz = function(v: Vivo, n: number)
		if n < 6 then
			Audio.at("vassoura", v.base.Position, { volume = 0.35, vary = 0.12 }, 45)
			Fx.shapes(em(v, V(0.8, 0.5, -1.4)), "fumaca", Color3.fromRGB(222, 200, 160), 3)
		else
			Fx.comic(em(v, V(0.4, 6, 0)), "XÔ!", v.def.cor, 0.8, 0.9)
			Audio.at("pet_chica", v.base.Position, { volume = 0.6, vary = 0.08 }, 60)
		end
	end },
	dirce = { ciclo = 6, em = { 0.56 }, faz = function(v: Vivo, _: number)
		Audio.at("pet_dirce", v.base.Position, { volume = 0.45, vary = 0.1 }, 55)
	end },
	toninho = { ciclo = 9, em = { 0.2, 0.7 }, faz = function(v: Vivo, _: number)
		Audio.at("pipavento", em(v, V(0, 8, 0)), { volume = 0.4, vary = 0.15 }, 60)
	end },
	assobio = { ciclo = 9, em = { 0.3, 0.68 }, faz = function(v: Vivo, n: number)
		if n == 1 then
			Audio.at("pet_assobio", em(v, V(0, 3.6, -1)), { volume = 0.5, vary = 0.1 }, 60)
			Fx.shapes(em(v, V(0.3, 4.2, -1.3)), "nota", Color3.fromRGB(255, 190, 90), 2)
		else
			Fx.shapes(em(v, V(0, 6, 0)), "folha", Color3.fromRGB(134, 190, 82), 4)
		end
	end },
	zefa = { ciclo = 9, em = { 0.1, 0.4, 0.8 }, faz = function(v: Vivo, n: number)
		if n < 3 then
			Audio.at("esfrega", v.base.Position, { volume = 0.4, vary = 0.1 }, 45)
			Fx.shapes(em(v, V(0, 1.8, -1.7)), "bolha", Color3.fromRGB(220, 246, 255), 4)
		else
			Audio.at("pet_zefa", v.base.Position, { volume = 0.5, vary = 0.1 }, 55)
			Fx.shapes(em(v, V(0, 2, -1.5)), "gota", Color3.fromRGB(150, 214, 255), 8)
		end
	end },
	tiao = { ciclo = PESCA, em = { 0.3, 0.64, 0.765 }, faz = function(v: Vivo, n: number)
		if n == 1 then
			Audio.at("pet_tiao", v.base.Position, { volume = 0.4 }, 45)
		elseif n == 2 then
			Fx.comic(em(v, V(0, 6.4, 0)), "FISGOU!", Color3.fromRGB(255, 150, 60), 0.85, 1)
			Audio.at("fisgou", v.base.Position, { volume = 0.7 }, 70)
		else
			Fx.shapes(em(v, V(1.2, 0.5, -8.5)), "gota", Color3.fromRGB(170, 224, 255), 16, Color3.new(1, 1, 1))
		end
	end },
	astro = { ciclo = CHOQUE, em = { 0.705 }, faz = function(v: Vivo, _: number)
		local topo = em(v, V(1, 5.1, -1))
		Audio.at("faisca", topo, { volume = 0.8, vary = 0.1 }, 75)
		Fx.shapes(topo, "raio", Color3.fromRGB(255, 240, 120), 9, Color3.new(1, 1, 1))
		task.delay(0.35, function()
			Audio.at("pet_astro", v.base.Position, { volume = 0.5, vary = 0.08 }, 55)
		end)
	end },
	nevinha = { ciclo = 8, em = { 0.05, 0.5 }, faz = function(v: Vivo, n: number)
		Audio.at(if n == 1 then "sininho" else "pet_nevinha", v.base.Position, { volume = 0.45, vary = 0.05 }, 70)
	end },
	caldo = { ciclo = 12, em = { 0.15, 0.45, 0.8 }, faz = function(v: Vivo, n: number)
		if n < 3 then
			Audio.at("tachobolha", v.base.Position, { volume = 0.5, vary = 0.12 }, 50)
		else
			Audio.at("pet_caldo", v.base.Position, { volume = 0.4 }, 45)
			Fx.comic(em(v, V(0, 6.2, 0)), "HMMM…", v.def.cor, 0.7, 1.1)
		end
	end },
	severino = { ciclo = 7.25, em = { 0.02, 0.35, 0.68 }, faz = function(v: Vivo, n: number)
		-- frases soltas da viola: três ponteados que combinam em qualquer ordem
		Audio.at("graca_severino", v.base.Position, { volume = 0.32, pitch = ({ 1, 1.125, 0.75 })[n] }, 65)
		Fx.shapes(em(v, V(0.4, 3, -1.4)), "nota", ({ Color3.fromRGB(210, 69, 46), Color3.fromRGB(30, 26, 28), Color3.fromRGB(242, 178, 60) })[n], 3)
		if n == 2 then
			Audio.at("pet_severino", v.base.Position, { volume = 0.3 }, 45)
		end
	end },
	genaro = { ciclo = SUSTO, em = { 0.56, 0.62 }, faz = function(v: Vivo, n: number)
		if n == 1 then
			Audio.at("pet_genaro", v.base.Position, { volume = 0.8, vary = 0.06 }, 80)
		else
			Fx.comic(em(v, V(0, 6.6, 0)), "AAAI!", Color3.fromRGB(240, 204, 98), 0.8, 0.8)
			Fx.shapes(em(v, V(0, 3, 0)), "folha", Color3.fromRGB(240, 204, 98), 7)
		end
	end },
	lume = { ciclo = 10, em = { 0.4 }, faz = function(v: Vivo, _: number)
		Audio.at("pet_lume", v.base.Position, { volume = 0.3, vary = 0.05 }, 50)
		Fx.shapes(em(v, V(0, 4, 0)), "brilho", Color3.fromRGB(255, 236, 140), 5)
	end },
}
local function marcos(v: Vivo, t: number)
	local m = MARCO[v.def.id]
	if not m then
		return
	end
	local u = (t / m.ciclo) % 1
	local n = 0
	for i, x in m.em do
		if u >= x then
			n = i
		end
	end
	local chave = math.floor(t / m.ciclo) * 10 + n
	if chave ~= v.marco then
		local primeira = v.marco < 0
		v.marco = chave
		if n > 0 and not primeira then
			m.faz(v, n)
		end
	end
end

------------------------------------------------------------------ conversa
local function meuNome(): string
	local eu = Players.LocalPlayer
	return if eu then eu.DisplayName else "Ana_Lua"
end
local function nomeDoBicho(): string?
	local p = State.profile
	if not p or p.mate == "" then
		return nil
	end
	local pet = p.pets and p.pets[p.mate]
	if pet and pet.nome ~= "" then
		return pet.nome
	end
	local def = require(ReplicatedStorage.Shared.Trecos).get(p.mate)
	return if def then def.name else nil
end
local function veste(s: string, d: { [string]: any }?): string
	local out = string.gsub(s, "{(%w+)}", function(k: string): string
		if k == "nome" then
			return meuNome()
		elseif k == "bicho" then
			return nomeDoBicho() or "Bicho nenhum"
		elseif d and d[k] ~= nil then
			return tostring(d[k])
		end
		return ""
	end)
	return out
end
-- a próxima frase daquela gaveta; só repete quando acabarem todas
local function frase(v: Vivo, gaveta: string, l: { string }): string
	local i = v.frase[gaveta] or math.random(0, #l - 1)
	v.frase[gaveta] = i + 1
	return l[i % #l + 1]
end
local function diz(v: Vivo, texto: string, d: { [string]: any }?, mais: { [string]: any }?)
	local alvo = v.m.PrimaryPart
	if not alvo then
		return
	end
	local o: any = { nome = v.def.nome, cor = v.def.cor, voz = `fala_{v.def.id}*`, tom = v.def.tom, alto = v.def.corpo.Y * v.k / 2 + 1.4 }
	for k, x in mais or {} do
		o[k] = x
	end
	Balao.fala(alvo, veste(texto, d), o)
end

local function nomeItem(achado: string, n: number): string
	local a = Cfg.Achados[achado]
	local s = if a then a.nome else achado
	return if n == 1 then string.lower(s) else string.lower((Gente.PLURAL :: any)[achado] or s)
end

-- as coisas saem da mão da pessoa e vão parar na do morador
local function entregaVoando(v: Vivo, achado: string, n: number)
	local _, _, root = State.character()
	local de = if root then root.Position else em(v, V(0, 3, -6))
	for i = 1, n do
		task.delay((i - 1) * 0.16, function()
			local p = molde(achado, 1.3)
			if not p then
				return
			end
			local t0 = os.clock()
			local con: RBXScriptConnection
			con = RunService.Heartbeat:Connect(function()
				local u = min(1, (os.clock() - t0) / 0.5)
				p.CFrame = CFrame.new(de:Lerp(em(v, V(0, 3, -1)), u) + V(0, 3.2 * arco(u), 0)) * A(u * 8, u * 5, 0)
				if u >= 1 then
					con:Disconnect()
					p:Destroy()
					Audio.at("bate_fruta", v.base.Position, { volume = 0.5, pitch = 1.1 + i * 0.12 }, 60)
				end
			end)
		end)
	end
end

local EFEITO: { [string]: { string | Color3 | string } } = {
	choca = { "coracao", Color3.fromRGB(255, 120, 130), "+1 MINUTO DE CHOCO!" }, vento = { "vento", Color3.fromRGB(190, 240, 255), "VENTO NAS COSTAS!" },
	garapa = { "gota", Color3.fromRGB(200, 224, 90), "GARAPA!" }, rastro = { "folha", Color3.fromRGB(134, 190, 82), "SIGA AS LUZES" },
	luz = { "estrela", Color3.fromRGB(255, 226, 110), "ACENDEU!" }, banho = { "bolha", Color3.fromRGB(210, 244, 255), "TREINO EM DOBRO!" },
	pesca = { "gota", Color3.fromRGB(120, 200, 240), "OLHA A PESCARIA!" }, choque = { "raio", Color3.fromRGB(255, 240, 110), "BZZZT!" },
	picole = { "floco", Color3.fromRGB(255, 190, 224), "GELOU A PERNA!" }, caldo = { "chama", Color3.fromRGB(255, 140, 60), "SUSTANÇA!" },
	verso = { "nota", Color3.fromRGB(210, 69, 46), "DEU RIMA!" }, guarda = { "pena", Color3.fromRGB(70, 66, 96), "NINHO VIGIADO!" },
}

local function onMorador(d: { [string]: any })
	local v = vivos[d.id]
	if not v then
		return
	end
	local def = v.def
	v.cumprimentou = os.clock()
	local info: { [string]: any } = { n = d.n, item = nomeItem(d.achado, d.n), falta = max(0, d.n - d.tem) }
	local pedido = { item = d.achado, conta = `{min(d.tem, d.n)}/{d.n}`, segundos = 6.5 }
	if d.estado == "oi" then
		diz(v, def.oi[1])
		task.delay(3.4, function()
			if v.m.Parent then
				diz(v, frase(v, "pede", def.pede), info, pedido)
			end
		end)
	elseif d.estado == "pede" or d.estado == "falta" then
		diz(v, frase(v, d.estado, if d.estado == "pede" then def.pede else def.falta), info, pedido)
	elseif d.estado == "descansa" then
		local amigo = d.amizade :: number
		if amigo > 0 and math.random() < 0.55 then
			diz(v, frase(v, "conto", { table.unpack(def.amigo, 1, amigo) }))
		else
			diz(v, frase(v, "descansa", def.descansa))
		end
	elseif d.estado == "entrega" then
		entregaVoando(v, d.achado, d.n)
		task.delay(0.45 + d.n * 0.16, function()
			if not v.m.Parent then
				return
			end
			v.festaAte = os.clock() + 1.8
			local lista = def.obrigado
			if def.agrado == "verso" and not nomeDoBicho() then
				lista = { lista[1], lista[2] }
			end
			diz(v, frase(v, "obrigado", lista), info, { segundos = if def.agrado == "verso" then 9 else 5 })
			Audio.at(`graca_{def.id}`, v.base.Position, { volume = 0.9 }, 80)
			local fx = EFEITO[def.agrado]
			local _, _, root = State.character()
			local aqui = if root then root.Position else em(v, V(0, 3, -5))
			Fx.shapes(aqui, fx[1] :: string, fx[2] :: Color3, 18, Color3.new(1, 1, 1))
			Fx.comic(aqui + V(0, 4, 0), fx[3] :: string, fx[2] :: Color3, 0.95, 1.6)
			if typeof(d.alvo) == "Vector3" then
				Mexe.trilha(aqui - V(0, 3, 0), d.alvo)
			end
			if typeof(d.peixes) == "table" then
				for _, x in d.peixes do
					Mexe._cai(x.id, x.achado, em(v, V(0, 1, -7)), x.to)
				end
			end
			if def.agrado == "choque" then
				local s = Ceu.untilWeather(Ceu.now(), "tempestade")
				task.delay(5.2, function()
					diz(v, if s <= 0 then "E a tempestade é AGORA! Corre pro alto da serra!" else `Minha antena diz: tempestade em {max(1, math.ceil(s / 60))} min. Leva a luva!`)
				end)
			end
			if d.amigo then
				task.delay(if def.agrado == "choque" then 10 else 5.4, function()
					Audio.play("amizade", { volume = 0.7 })
					Fx.shapes(em(v, V(0, 5, 0)), "coracao", Color3.fromRGB(255, 96, 120), 22, Color3.fromRGB(255, 200, 210))
					Fx.comic(em(v, V(0, 7, 0)), if d.amigo == 1 then "AMIGO!" elseif d.amigo == 2 then "AMIGÃO!" else "DE CASA!", Color3.fromRGB(255, 96, 120), 1.1, 2)
					diz(v, def.amigo[d.amigo], nil, { segundos = 7 })
				end)
			end
		end)
	end
end

-- quem chega ganha um bom-dia do jeito do lugar: chuva, noite, o bicho que veio junto, ou a prosa de sempre
local function cumprimenta(v: Vivo)
	v.cumprimentou = os.clock()
	local def = v.def
	local mix = Ceu.mix(Ceu.now())
	local s = math.random()
	if mix.chuva > 0.4 and s < 0.6 then
		diz(v, def.chuva)
	elseif Ceu.isNight(Ceu.now()) and s < 0.5 then
		diz(v, def.noite)
	elseif nomeDoBicho() and s > 0.62 then
		diz(v, def.bicho)
	else
		diz(v, frase(v, "oi", def.oi))
	end
end

-- soco em gente: ninguém se machuca, mas reclama
local RECLAMA: { [string]: { string } } = {
	chica = { "Olha o respeito! Eu troquei tua fralda!", "A próxima é na vassoura." }, toninho = { "Ei! Quase soltei a linha!", "Vou contar pra minha vó. Ela é brava." },
	dirce = { "Cuidado com a fruta! O resto pode bater.", "Isso é massagem? Mais pra esquerda." }, assobio = { "Foi um mosquito?", "Já levei machadada. Isso foi carinho." },
	lume = { "Ui! Apaguei! …Acendi.", "Bate mais fraco que eu voo longe!" }, zefa = { "Bateu, molhou. Regra da tina.", "Vou te esfregar junto com o tapete." },
	tiao = { "Psiu! Espantou o peixe E o Coronel.", "Escorregou, né? Eu sou liso." }, astro = { "HAHA! Levou choque, né? LEVOU!", "De novo! De novo! Quase carregou!" },
	nevinha = { "Fofo, né? É tudo casaco. Quase tudo.", "Ganhou um abraço gelado. Vem cá." }, caldo = { "Hohoho! Faz cócega.", "Bate na barriga que solta o tempero." },
	severino = { "Bateu na madeira. Dá sorte.", "Cuidado que eu solto farpa." }, genaro = { "AAAI! Ah. Achei que era ELE.", "Bate nele! NELE! Não em mim!" },
}
local function onSwing(d: { [string]: any })
	local quem = if typeof(d.userId) == "number" then Players:GetPlayerByUserId(d.userId) else nil
	local r = quem and quem.Character and (quem.Character :: Model):FindFirstChild("HumanoidRootPart")
	if not r or not r:IsA("BasePart") then
		return
	end
	for _, v in vivos do
		local x = v.base.Position - r.Position
		if (x * V(1, 0, 1)).Magnitude < 7.5 and abs(x.Y) < 9 and v.sustoAte < os.clock() then
			v.sustoAte = os.clock() + 0.7
			Audio.at("bate_borracha", v.base.Position, { volume = 0.7, vary = 0.1 }, 60)
			Fx.shapes(em(v, V(0, 3, -1)), "estrela", v.def.cor, 7)
			diz(v, frase(v, "reclama", RECLAMA[v.def.id]))
			return
		end
	end
end

------------------------------------------------------------------ passo
function Moradores.liga(m: Model)
	local id = m:GetAttribute("Morador")
	local base = m:GetAttribute("Base")
	local def = if typeof(id) == "string" then Gente.get(id) else nil
	if not def or typeof(base) ~= "CFrame" or vivos[def.id] then
		return
	end
	local v: Vivo = {
		def = def, m = m, base = base, lar = base, fim = if typeof(m:GetAttribute("Fim")) == "CFrame" then m:GetAttribute("Fim") :: any else base, rota = nil, total = 0,
		andar = { s = 0, t = 0, dir = 0 }, anda = 0, la = 0, sono = 0, chegou = false, pe = 0, k = def.tam, pecas = {}, olhos = {}, piscaEm = os.clock() + math.random() * 4, palpebra = 0, giro = 0, olha = Vector2.zero,
		festaAte = 0, sustoAte = 0, passo = 0, marco = -1, cumprimentou = 0, frase = {}, brinquedos = {}, tem = nil, pose = novaPose(),
	}
	for _, c in m:GetChildren() do
		local solto = c:GetAttribute("Solto")
		if c:IsA("BasePart") and typeof(solto) == "CFrame" then
			v.pecas[c.Name] = { p = c, solto = solto, size = c.Size }
		end
	end
	for _, o in OlhosGente[def.id] or {} do
		local at = (o.p - o.n * 0.05) * def.tam
		table.insert(v.olhos, {
			pele = bola(Color3.new(o.c.R * 0.9, o.c.G * 0.9, o.c.B * 0.9)), risco = bola(Color3.new(o.c.R * 0.22, o.c.G * 0.2, o.c.B * 0.24)),
			base = CFrame.lookAt(at, at + o.n), w = o.w * def.tam, h = o.h * def.tam,
		})
	end
	equipa(v)
	vivos[def.id] = v
	local function leRota()
		local rota, fim = m:GetAttribute("Rota"), m:GetAttribute("Fim")
		if typeof(rota) == "string" and typeof(fim) == "CFrame" then
			local l = Rotina.le(rota)
			if #l > 1 then
				v.rota, v.total, v.fim = l, Rotina.comprimento(l), fim
			end
		end
	end
	local function leAndar()
		local a = m:GetAttribute("Andar")
		local x = if typeof(a) == "string" then Rotina.leAndar(a) else nil
		if x then
			v.andar = x
		end
	end
	leRota()
	leAndar()
	m:GetAttributeChangedSignal("Rota"):Connect(leRota)
	m:GetAttributeChangedSignal("Fim"):Connect(leRota)
	m:GetAttributeChangedSignal("Andar"):Connect(leAndar)
end

-- o pé no chão: quem tem peso levanta poeira, quem voa deixa brilho, quem nada faz bolha
local function pisada(v: Vivo)
	local id = v.def.id
	local at = v.base.Position + V(0, 0.3, 0)
	if id == "lume" then
		Fx.shapes(at + V(0, 2, 0), "brilho", Color3.fromRGB(255, 236, 140), 2)
	elseif id == "tiao" then
		Fx.shapes(at + V(0, 1.6, 0), "gota", Color3.fromRGB(170, 224, 255), 4)
	elseif id == "assobio" then
		Fx.shapes(at, "folha", Color3.fromRGB(134, 190, 82), 2)
	elseif id == "nevinha" then
		Fx.shapes(at, "floco", Color3.fromRGB(226, 246, 255), 2)
	elseif id == "genaro" then
		Fx.shapes(at, "folha", Color3.fromRGB(240, 204, 98), 3)
	elseif id == "caldo" then
		Fx.shapes(at, "fumaca", Color3.fromRGB(210, 190, 160), 4)
	elseif id == "severino" then
		if v.pe % 2 == 0 then
			Fx.shapes(v.base * (V(0.4, 3, -1.2) * v.k), "nota", v.def.cor, 1)
		end
	else
		Fx.shapes(at, "fumaca", Color3.fromRGB(222, 200, 160), 1)
	end
end

-- dorme de verdade: um ronco pintado a cada respiração
local function ronca(v: Vivo, t: number)
	local n = math.floor(t * 1.05 / 6.283)
	if n ~= v.pe then
		v.pe = n
		Fx.comic(v.base * ((v.def.cabeca + V(0.5, 2, 0)) * v.k), if n % 3 == 0 then "ZZZ…" else "ronc", v.def.cor, 0.5, 1.4)
	end
end

local function vira(v: Vivo, alvo: Vector3?, dt: number)
	local gx, cx, cy = 0, 0, 0
	if alvo then
		local d = v.base:PointToObjectSpace(alvo)
		local ang = math.atan2(-d.X, -d.Z)
		if not FIXA[v.def.id] and v.def.id ~= "genaro" then
			gx = math.clamp(ang, -1.9, 1.9) * 0.62 -- o tronco vai um tanto, a cabeça completa
		end
		cx = math.clamp(ang - gx, -0.85, 0.85)
		cy = math.clamp(math.atan2(d.Y - v.def.cabeca.Y * v.k, V(d.X, 0, d.Z).Magnitude), -0.35, 0.4)
	end
	local f = min(1, dt * 4)
	v.giro += (gx - v.giro) * f
	v.olha += (Vector2.new(cx, cy) - v.olha) * min(1, dt * 7)
end

-- onde ele está agora: no serviço, no caminho ou no passeio
local dormem = Rotina.JEITO
local function anda(v: Vivo, agora: number, dt: number, perto: number)
	local j = dormem[v.def.id]
	local indo, la = 0, 0
	if v.rota and j then
		local s = Rotina.quanto(v.andar, j.vel, v.total, agora)
		if s <= 0.01 then
			v.base = v.lar:Lerp(v.base, math.exp(-dt * 6)).Rotation + v.lar.Position
		elseif s >= v.total - 0.01 then
			v.base = v.fim:Lerp(v.base, math.exp(-dt * 5)).Rotation + v.fim.Position
			la = 1
		else
			local p, d = Rotina.ponto(v.rota, s)
			indo = if v.andar.dir ~= 0 then 1 else 0
			local sentido = if v.andar.dir ~= 0 then v.andar.dir else 0
			local rumo = if sentido ~= 0 then CFrame.lookAt(Vector3.zero, V(d.X, 0, d.Z) * sentido) else v.base.Rotation
			v.base = rumo:Lerp(v.base.Rotation, math.exp(-dt * 7)) + p
		end
		-- a caixa da conversa vem do servidor aos saltos; aqui ela cola no corpo (o balão mora nela)
		local caixa = v.m.PrimaryPart
		if caixa and (indo > 0 or v.anda > 0.05) then
			local c = v.def.corpo * v.k
			local frente = if c.Z > 3 then -(c.Z / 2 - 1.1) else 0
			caixa.CFrame = v.base * CFrame.new(0, c.Y / 2, frente)
		end
		if la == 1 and not v.chegou and perto < 45 then
			v.chegou = true
			if not Balao.falando(caixa :: BasePart) then
				diz(v, frase(v, "passeio", j.diz))
			end
		elseif la == 0 then
			v.chegou = false
		end
		if indo > 0 and perto < 70 then
			local pe = math.floor((agora % 7200 + #v.def.nome * 1.37) * j.passo)
			if pe ~= v.pe then
				v.pe = pe
				pisada(v)
			end
		end
	end
	local sono = if j and j.dorme and Ceu.isNight(Ceu.now()) and indo == 0 and la == 0 and perto > 9 and not Balao.falando(v.m.PrimaryPart :: BasePart) and v.sustoAte < os.clock() then 1 else 0
	v.anda += (indo - v.anda) * min(1, dt * 5)
	v.la += (la - v.la) * min(1, dt * 3)
	v.sono += (sono - v.sono) * min(1, dt * (if sono > v.sono then 1.2 else 6)) -- cochila devagar, acorda de um pulo
end
Moradores._anda = anda

function Moradores.desenha(v: Vivo, t: number, dt: number, olhar: Vector3?)
	vira(v, if v.anda > 0.5 or v.sono > 0.5 then nil else olhar, dt)
	local q = quadro(v, t, if olhar then 1 else 0)
	local r = Moradores.resolve(v.def, v.base, v.giro, v.olha, q, v.pose, v.lar)
	for nome, e in v.pecas do
		local x = r[nome]
		if x then
			e.p.CFrame = assenta(v.def, nome, x, e.solto)
			local s = e.size * x.s
			if (s - e.p.Size).Magnitude > 0.004 then
				e.p.Size = s
			end
		end
	end
	pisca(v, r.Head.cf, os.clock(), dt, if q.susto > 0 then 1 elseif q.sono > 0.4 then 1 elseif q.festa > 0 then 0.55 elseif v.def.id == "assobio" then 0.22 else 0)
	brinca(v, q, r)
	if q.anda < 0.5 and q.la < 0.5 and q.sono < 0.5 then
		marcos(v, q.t)
	elseif q.sono > 0.6 then
		ronca(v, q.t)
	end
end

-- quem já tem o que o morador quer vê a encomenda flutuando em cima dele
local function encomendas()
	local p = State.profile
	if not p or not p.moradores then
		return
	end
	for id, v in vivos do
		local favores = p.moradores[id]
		local achado, n = Gente.pedido(v.def, favores or 0)
		local pronto = favores ~= nil and (p.achados[achado] or 0) >= n and os.clock() > v.passo
		if pronto and not v.tem then
			v.tem = molde(achado, 1.25)
		elseif not pronto and v.tem then
			v.tem:Destroy()
			v.tem = nil
		end
	end
end

function Moradores.init()
	pasta = Instance.new("Folder")
	pasta.Name = "MoradoresVivos"
	pasta.Parent = Workspace
	Fx.on("morador", function(d)
		local v = vivos[d.id]
		if v and d.estado == "entrega" then
			v.passo = os.clock() + Gente.DESCANSO -- descansando: tira a encomenda de cima
			encomendas()
		elseif v and d.estado == "descansa" then
			v.passo = os.clock() + (d.espera or 0)
		end
		onMorador(d)
	end)
	Fx.also("swing", onSwing)
end

local relogio, segundo = 0, 0
function Moradores.step(dt: number)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	relogio += dt
	segundo += dt
	local olho = cam.CFrame.Position
	local _, _, root = State.character()
	local eu = if root then root.Position else nil
	local t = Workspace:GetServerTimeNow() % 7200
	for _, v in vivos do
		local d = (v.base.Position - olho).Magnitude
		if d > 190 then
			continue -- longe demais para notar
		end
		local perto = if eu then (v.base.Position - eu).Magnitude else 999
		anda(v, Workspace:GetServerTimeNow(), dt, perto)
		Moradores.desenha(v, t, dt, if perto < 24 and eu then eu + V(0, 1.2, 0) else nil)
		if v.tem then
			local s = 1 + 0.08 * sin(t * 4)
			v.tem.CFrame = v.base * CFrame.new(0, (v.def.corpo.Y + 2.6) * v.k + 0.25 * sin(t * 2.2), 0) * A(0, t * 1.6, 0.15 * s)
		end
		if perto < 15 and os.clock() - v.cumprimentou > 75 then
			cumprimenta(v)
		end
	end
	if segundo > 1 then
		segundo = 0
		encomendas()
	end
end

function Moradores.start()
	local f = Workspace:WaitForChild("Moradores", 60)
	if not f then
		return
	end
	for _, m in f:GetChildren() do
		if m:IsA("Model") then
			Moradores.liga(m)
		end
	end
	RunService.PreRender:Connect(Moradores.step)
end

Moradores._vivos = vivos
Moradores._OFICIO = OFICIO
Moradores._novaPose = novaPose
Moradores._fala = onMorador
Moradores._oi = cumprimenta

return Moradores

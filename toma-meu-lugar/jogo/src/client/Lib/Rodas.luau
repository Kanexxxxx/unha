--!strict
-- As duas rodas da quermesse, no mundo: o disco com pino de verdade, a Galinha que apara os pinos com o bico e o Boi
-- Estrela que apara com a língua. A cena de um giro inteiro (puxão, corrida, freada, bicada ou lambida, prêmio saindo)
-- sai de contas sobre o tempo: `giroEm`, `cabeca`, `premioEm` e `camera` não guardam nada, então qualquer instante
-- pode ser fotografado e testado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Regra = require(ReplicatedStorage.Shared.Quermesse)
local Ui = require(script.Parent.Ui)

local V, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local rad = math.rad
local K = 1.5 -- escala do pé no mundo (a mesma do servidor/Arraial)

export type Giro = { de: number, ate: number, t0: number, slice: number, meu: boolean }
export type Mundo = {
	id: string,
	roda: Regra.Roda,
	eixo: CFrame,
	pe: CFrame,
	pescoco: CFrame,
	disco: BasePart?,
	discoRel: CFrame,
	cabeca: BasePart?,
	cabecaRel: CFrame,
	face: BasePart,
	faceRel: CFrame,
	giro: number,
	sob: number,
	gira: Giro?,
}

local Rodas = {}

local PUXA = 0.8 -- o disco vai um pouco para trás antes de disparar
Rodas.PUXA = PUXA
Rodas.VOLTAS = 6

local function fatia(t: number, a: number, b: number): number
	return math.clamp((t - a) / (b - a), 0, 1)
end
local function macio(x: number): number
	return x * x * (3 - 2 * x)
end
local function passa(x: number): number
	local u = x - 1
	return 1 + 2.7 * u * u * u + 1.7 * u * u
end
local function morro(t: number, a: number, b: number): number
	return math.sin(fatia(t, a, b) * math.pi)
end

-- quando o disco para, quando o prêmio aparece e quando ele chega na frente da câmera
function Rodas.para(r: Regra.Roda): number
	return r.tempo - (if r.id == "boi" then 2 else 1.5)
end
function Rodas.sai(r: Regra.Roda): number
	return r.tempo - 0.55
end

------------------------------------------------------------------ disco
-- `desvio` de -1 a 1: onde dentro da fatia o ponteiro para. Só enfeite, a fatia já veio sorteada do servidor
function Rodas.alvo(r: Regra.Roda, de: number, slice: number, desvio: number): number
	local meio, meia = Regra.fatia(r, slice)
	local quer = -meio + desvio * meia * 0.62
	return de + Rodas.VOLTAS * 360 + (quer - de) % 360
end

function Rodas.giroEm(r: Regra.Roda, g: Giro, t: number): number
	local fim = Rodas.para(r)
	if t <= 0 then
		return g.de
	elseif t < PUXA then
		return g.de - 15 * macio(t / PUXA)
	elseif t < fim then
		local x = (t - PUXA) / (fim - PUXA)
		return g.de - 15 + (g.ate - g.de + 15) * (1 - (1 - x) ^ 3.5)
	end
	-- parou: o pino encosta e o disco balança um tiquinho, sem sair da fatia
	local _, meia = Regra.fatia(r, g.slice)
	local u = t - fim
	return g.ate + math.min(1.1, meia * 0.25) * math.exp(-4.5 * u) * math.sin(u * 15)
end

-- pinos ficam nas divisas. Devolve quantos graus o último pino já andou depois do ponteiro
local function depoisDoPino(r: Regra.Roda, giro: number): number
	local menor = 360
	for i = 1, #r.fatias do
		local meio, meia = Regra.fatia(r, i)
		menor = math.min(menor, (giro + meio - meia) % 360)
	end
	return menor
end

-- quanto o pino está empurrando o bico (0 a 1): empurra, escapa, volta
function Rodas.empurra(r: Regra.Roda, giro: number): number
	local d = depoisDoPino(r, giro)
	return if d < 6 then d / 6 elseif d < 8.5 then 1 - (d - 6) / 2.5 else 0
end

------------------------------------------------------------------ cabeça
-- parada: a Galinha cochila e espia de lado; o Boi rumina. Girando: apara os pinos. Parou: ela bica três vezes, ele
-- lambe a fatia, sacode e arremessa
function Rodas.cabeca(r: Regra.Roda, giro: number, t: number?, agora: number): CFrame
	local boi = r.id == "boi"
	if not t then
		if boi then
			local rumina = math.sin(agora * 3.4)
			return ANG(rad(2.5 * math.sin(agora * 1.7)), rad(9 * math.sin(agora * 0.55)), rad(4 * rumina))
		end
		local x = (agora / 6) % 1
		local espia = morro(x, 0.62, 0.92)
		return ANG(rad(-9 * morro(x, 0, 0.55)), rad(34 * espia), rad(12 * espia))
	end
	local para = Rodas.para(r)
	local e = Rodas.empurra(r, giro)
	local base = ANG(0, 0, rad(-e * (if boi then 24 else 17)))
	if t < PUXA then
		-- os dois se abaixam para ver quem puxou
		return base * ANG(rad(-16 * macio(t / PUXA)), 0, 0)
	elseif t < para then
		local x = fatia(t, para - 1.8, para)
		local susto = 1 - fatia(t, PUXA, PUXA + 0.3)
		-- na freada a cabeça vai chegando perto, de olho no pino
		return base * ANG(rad(-16 * susto - 7 * x), 0, rad(6 * x * math.sin(agora * 9)))
	end
	local u = t - para
	local sai = Rodas.sai(r) - para
	if boi then
		local lambe = macio(fatia(u, 0.12, 0.5)) * (1 - macio(fatia(u, 0.74, 1.02)))
		local sacode = fatia(u, 0.8, 0.95) * (1 - fatia(u, sai - 0.12, sai))
		local joga = macio(fatia(u, sai - 0.2, sai)) * (1 - macio(fatia(u, sai, sai + 0.35)))
		local feliz = fatia(u, sai + 0.4, sai + 0.7)
		return ANG(rad(-34 * lambe + 26 * macio(fatia(u, 0.8, 1.1)) * (1 - fatia(u, sai - 0.2, sai)) - 30 * joga), rad(24 * sacode * math.sin(u * 27)), rad(9 * feliz * math.sin(u * 7)))
	end
	local bica = 0
	for i = 0, 2 do
		bica = math.max(bica, morro(u, 0.18 + i * 0.25, 0.4 + i * 0.25))
	end
	local cacareja = fatia(u, sai, sai + 0.2) * (1 - fatia(u, sai + 1.6, sai + 2))
	return ANG(rad(-44 * bica + 20 * cacareja), rad(16 * cacareja * math.sin(u * 13)), 0)
end

------------------------------------------------------------------ prêmio
-- onde o prêmio está, no espaço do pé da roda, e o tamanho dele (0 a 1). Antes de sair devolve nil
function Rodas.premioEm(r: Regra.Roda, t: number, pescoco: CFrame): (CFrame?, number)
	local sai = Rodas.sai(r)
	local destino = V(0, 6.3, -9.6)
	if r.id == "boi" then
		-- sai grudado na língua e só depois voa
		local gruda = Rodas.para(r) + 0.5
		if t < gruda then
			return nil, 0
		end
		local ponta = pescoco * V(0, -1.98 * K, -1.75 * K)
		if t < sai then
			return CF(ponta) * ANG(0, 0, rad(18 * math.sin(t * 21))), 0.2 + 0.25 * passa(fatia(t, gruda, gruda + 0.25))
		end
		local x = fatia(t, sai, sai + 0.62)
		local p = ponta:Lerp(destino, macio(x)) + V(0, 4.6 * math.sin(x * math.pi) * (1 - 0.4 * x), 0)
		return CF(p) * ANG(rad(-360 * macio(x)), 0, 0), 0.45 + 0.55 * passa(x)
	end
	if t < sai then
		return nil, 0
	end
	-- pula da fatia bicada, bate no ar e assenta
	local de = V(0, 5 * K + 3.6, -1.3)
	local x = fatia(t, sai, sai + 0.7)
	local p = de:Lerp(destino, macio(x)) + V(0, 3.4 * math.sin(x * math.pi), 0)
	return CF(p) * ANG(0, rad(540 * macio(x)), rad(24 * math.sin(x * math.pi))), passa(x)
end

------------------------------------------------------------------ câmera (no espaço do pé: -Z é a frente, -X é a direita de quem olha)
local function mira(de: Vector3, para: Vector3, tomba: number): CFrame
	return CFrame.lookAt(de, para) * ANG(0, 0, rad(tomba))
end
function Rodas.escolhe(agora: number): (CFrame, number)
	return mira(V(-3.4 + 0.25 * math.sin(agora * 0.6), 8.1 + 0.15 * math.sin(agora * 0.8), -24.5), V(-6.9, 8.8, 0), 0), 48
end
function Rodas.camera(r: Regra.Roda, t: number, agora: number): (CFrame, number)
	local para, sai = Rodas.para(r), Rodas.sai(r)
	local a, fa = Rodas.escolhe(agora)
	local corre, fc = mira(V(-4.6, 4.2, -17.5), V(-0.2, 8.4, 0), -5), 56
	local boi = r.id == "boi"
	-- o Boi tem a cara grande: a câmera olha de mais longe para caber o focinho inteiro e a fatia
	local perto, fp = mira(if boi then V(6.4, 9.4, -16.5) else V(3.4, 10.7, -9.6), if boi then V(-0.1, 13.6, -1) else V(-0.1, 12.3, -1), 4), if boi then 46 else 42
	-- de baixo para cima: o prêmio fica no alto da tela, livre do bilhete, com o bicho comemorando atrás
	local premio, fr = mira(V(1, 3.2, -20.5), V(0, 6.5, 0), 0), 55
	local k1 = macio(fatia(t, 0, PUXA + 0.15))
	local k2 = macio(fatia(t, para - 2.7, para - 0.5))
	local k3 = macio(fatia(t, sai - 0.12, sai + 0.5))
	local cf = a:Lerp(corre, k1):Lerp(perto, k2):Lerp(premio, k3)
	return cf, fa + (fc - fa) * k1 * (1 - k2) + (fp - fa) * k2 * (1 - k3) + (fr - fa) * k3
end

------------------------------------------------------------------ montar e mover
local function relDe(part: BasePart, a: CFrame): CFrame
	return a:Inverse() * part.CFrame
end

function Rodas.monta(root: Instance, id: string): Mundo?
	local w = root:WaitForChild("Roda_" .. id, 20)
	local face = w and w:WaitForChild("Face", 10)
	if not w or not face or not face:IsA("BasePart") then
		return nil
	end
	local eixo, pe, pescoco = w:GetAttribute("Eixo"), w:GetAttribute("Pe"), w:GetAttribute("Pescoco")
	if typeof(eixo) ~= "CFrame" or typeof(pe) ~= "CFrame" or typeof(pescoco) ~= "CFrame" then
		return nil
	end
	local g: SurfaceGui = Ui.new("SurfaceGui", { Name = "Pintura", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 60, LightInfluence = 1, Parent = face })
	Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = if id == "boi" then Arte.ui_rodaboi else Formas.icon("roda"), Parent = g })
	local d, h = w:FindFirstChild("Disco"), w:FindFirstChild("Cabeca")
	local disco = if d and d:IsA("BasePart") then d else nil
	local cabeca = if h and h:IsA("BasePart") then h else nil
	return {
		id = id,
		roda = Regra.Rodas[id],
		eixo = eixo,
		pe = pe,
		pescoco = pescoco,
		disco = disco,
		discoRel = if disco then relDe(disco, eixo) else CFrame.identity,
		cabeca = cabeca,
		cabecaRel = if cabeca then relDe(cabeca, pescoco) else CFrame.identity,
		face = face,
		faceRel = relDe(face, eixo),
		giro = 0,
		sob = 1,
		gira = nil,
	}
end

-- põe disco e cabeça no lugar para o instante `t` do giro (nil = parada). Devolve true se um pino passou agora
function Rodas.move(m: Mundo, t: number?, agora: number): boolean
	local g = m.gira
	if g and t then
		m.giro = Rodas.giroEm(m.roda, g, t)
	end
	local vira = m.eixo * ANG(0, 0, rad(m.giro % 360))
	if m.disco then
		m.disco.CFrame = vira * m.discoRel
	end
	m.face.CFrame = vira * m.faceRel
	if m.cabeca then
		m.cabeca.CFrame = m.pescoco * Rodas.cabeca(m.roda, m.giro, t, agora) * m.cabecaRel
	end
	local s = Regra.sob(m.roda, m.giro)
	local passou = s ~= m.sob
	m.sob = s
	return passou
end

-- o pescoço no espaço do pé, já virado: é dele que sai a ponta da língua
function Rodas.pescocoLocal(m: Mundo, t: number, agora: number): CFrame
	return m.pe:Inverse() * m.pescoco * Rodas.cabeca(m.roda, m.giro, t, agora)
end

return Rodas

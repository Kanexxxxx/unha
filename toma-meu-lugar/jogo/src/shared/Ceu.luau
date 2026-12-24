--!strict
-- O relógio e o tempo do mundo. É tudo conta em cima da hora do servidor: todo mundo, em qualquer
-- servidor, vê a mesma noite, a mesma chuva e o mesmo raio no mesmo segundo, sem mandar nada pela rede.
--   dia inteiro = 12 minutos: ~8 de sol, ~4 de noite
--   tempo muda a cada 150 s; em cada volta de 6 trocas SEMPRE tem chuva e tempestade (dá para esperar)

local Workspace = game:GetService("Workspace")

local Ceu = {}

Ceu.DAY = 960 -- segundos de um dia: 16 minutos, dá para sair, achar o ovo da noite e voltar
Ceu.SLOT = 200 -- segundos de cada tempo
Ceu.NIGHT_FROM = 18.6
Ceu.NIGHT_TO = 5.6

export type Tempo = "limpo" | "vento" | "chuva" | "tempestade"
export type Mistura = { chuva: number, vento: number, nuvem: number, raio: number }
export type Raio = { t: number, at: Vector3, pico: boolean, n: number }

local LIGHT = 0.655 -- fração do dia com sol
local DECK: { Tempo } = { "limpo", "vento", "limpo", "chuva", "limpo", "tempestade" }
local FORCE: { [string]: Mistura } = {
	limpo = { chuva = 0, vento = 0.25, nuvem = 0.35, raio = 0 },
	vento = { chuva = 0, vento = 1, nuvem = 0.6, raio = 0 },
	chuva = { chuva = 0.65, vento = 0.45, nuvem = 0.9, raio = 0 },
	tempestade = { chuva = 1, vento = 0.9, nuvem = 1, raio = 1 },
}

local function sm(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

function Ceu.now(): number
	return Workspace:GetServerTimeNow()
end

-- a historinha de abertura escolhe a hora e o tempo dela, só na tela de quem está assistindo
Ceu.cena = nil :: { hora: number, mix: Mistura }?

-- hora do mundo, 0..24
function Ceu.hour(t: number): number
	local cena = Ceu.cena
	if cena then
		return cena.hora
	end
	local u = (t % Ceu.DAY) / Ceu.DAY
	local day = Ceu.NIGHT_FROM - Ceu.NIGHT_TO
	if u < LIGHT then
		return Ceu.NIGHT_TO + day * (u / LIGHT)
	end
	return (Ceu.NIGHT_FROM + (24 - day) * ((u - LIGHT) / (1 - LIGHT))) % 24
end

-- 0 = dia claro, 1 = noite fechada (o entardecer e a madrugada são rampas)
function Ceu.dark(t: number): number
	local h = Ceu.hour(t)
	if h >= 12 then
		return sm((h - 17.6) / 1.9)
	end
	return 1 - sm((h - 4.9) / 1.7)
end
function Ceu.isNight(t: number): boolean
	local h = Ceu.hour(t)
	return h >= Ceu.NIGHT_FROM or h < Ceu.NIGHT_TO
end
-- segundos até anoitecer (se é dia) ou amanhecer (se é noite)
function Ceu.untilTurn(t: number): number
	local u = (t % Ceu.DAY) / Ceu.DAY
	return (if u < LIGHT then LIGHT - u else 1 - u) * Ceu.DAY
end

local decks: { [number]: { Tempo } } = {}
local function deckOf(turn: number): { Tempo }
	local d = decks[turn]
	if d then
		return d
	end
	table.clear(decks) -- só interessam a volta atual e a próxima; refazer é barato
	local r = Random.new(turn * 7919 + 13)
	d = table.clone(DECK)
	for i = #d, 2, -1 do
		local j = r:NextInteger(1, i)
		d[i], d[j] = d[j], d[i]
	end
	decks[turn] = d
	return d
end
local function kindOf(slot: number): Tempo
	return deckOf(slot // #DECK)[slot % #DECK + 1]
end

-- o tempo agora, quantos segundos faltam para mudar e o que vem depois
function Ceu.weather(t: number): (Tempo, number, Tempo)
	local s = t // Ceu.SLOT
	return kindOf(s), Ceu.SLOT - t % Ceu.SLOT, kindOf(s + 1)
end

-- quanto falta para um tempo específico (0 = é agora)
function Ceu.untilWeather(t: number, kind: Tempo): number
	local s = t // Ceu.SLOT
	for k = 0, 14 do
		if kindOf(s + k) == kind then
			return if k == 0 then 0 else (s + k) * Ceu.SLOT - t
		end
	end
	return 0
end

-- quanto de cada coisa está no ar. A troca leva 14 s, então nada aparece de repente.
function Ceu.mix(t: number): Mistura
	local cena = Ceu.cena
	if cena then
		return cena.mix
	end
	local s = t // Ceu.SLOT
	local a, b = FORCE[kindOf(s - 1)], FORCE[kindOf(s)]
	local k = sm((t % Ceu.SLOT) / 14)
	-- com sol, a nuvem abre (e fecha devagar quando a chuva acaba)
	local open = if Ceu.wedding(t) then 0.5 * k elseif Ceu.wedding(s * Ceu.SLOT - 1) then 0.5 * (1 - k) else 0
	return {
		chuva = a.chuva + (b.chuva - a.chuva) * k,
		vento = a.vento + (b.vento - a.vento) * k,
		nuvem = a.nuvem + (b.nuvem - a.nuvem) * k - open,
		raio = if b.raio > 0 then k else 0,
	}
end

-- a rajada: de tempos em tempos o vento respira fundo. 0..1, igual para todo mundo. Capim, copa,
-- folha solta e som leem a MESMA rajada, por isso dá para ver o vento chegando.
local BREATH = 8
function Ceu.gust(t: number): number
	local n = t // BREATH
	local r = Random.new(n * 7349 + 11)
	local start, long = r:NextNumber(0, 2.4), r:NextNumber(3.2, 5)
	local u = (t % BREATH - start) / long
	if u <= 0 or u >= 1 then
		return 0
	end
	local up = if u < 0.3 then sm(u / 0.3) else 1 - sm((u - 0.3) / 0.7)
	return up * r:NextNumber(0.55, 1)
end

-- "chuva com sol, casamento de viúva": metade das chuvas de dia cai com o céu aberto
function Ceu.wedding(t: number): boolean
	local s = t // Ceu.SLOT
	-- decide uma vez só, para a chuva inteira: se escurecer no meio, não começa
	local ini = s * Ceu.SLOT
	return kindOf(s) == "chuva" and Ceu.dark(ini) < 0.3 and Ceu.dark(ini + Ceu.SLOT) < 0.3 and Random.new(s * 131 + 3):NextNumber() < 0.5
end

-- a lua é um queijo: cada noite o ratinho come mais um pedaço (0 = inteira, 7 = só a casca)
function Ceu.moon(t: number): number
	return (t // Ceu.DAY) % 8
end

-- cara do sol nesta hora
function Ceu.sun(t: number): string
	local h = Ceu.hour(t)
	if Ceu.wedding(t) then
		return "sol_noiva"
	elseif h < 7.4 then
		return "sol_sono"
	elseif h > 16.8 then
		return "sol_bocejo"
	elseif h > 11 and h < 13.6 then
		return "sol_oculos"
	end
	-- desenho animado de dois quadros, e uma piscadinha de vez em quando
	if t % 11 < 0.5 then
		return "sol_pisca"
	end
	return if t % 1.2 < 0.6 then "sol_riso1" else "sol_riso2"
end

-- arco-íris: 0 = não tem; sobe pintando de uma ponta à outra. Vem depois da chuva ou junto do casamento
Ceu.BOW = 130 -- segundos que ele fica
function Ceu.bow(t: number): (number, number)
	local s = t // Ceu.SLOT
	local gone = t % Ceu.SLOT
	local wet = kindOf(s - 1) == "chuva" or kindOf(s - 1) == "tempestade"
	local dry = kindOf(s) ~= "chuva" and kindOf(s) ~= "tempestade"
	local start = if wet and dry then 6 elseif Ceu.wedding(t) then 30 else -1
	if start < 0 or gone < start or gone > start + Ceu.BOW then
		return 0, s
	end
	-- só nasce se ficar claro até o fim. Antes ele sumia com 10 s e a pessoa corria à toa
	local ini = s * Ceu.SLOT + start
	if Ceu.dark(ini) > 0.5 or Ceu.dark(ini + Ceu.BOW) > 0.5 then
		return 0, s
	end
	local u = gone - start
	return math.min(1, u / 9) * math.clamp((Ceu.BOW - u) / 8, 0, 1), s
end

-- os raios de uma tempestade: um a cada ~6,5 s, quase metade no para-raios da Serra
local STRIKE = 6.5
function Ceu.strike(n: number, peak: Vector3): Raio?
	local r = Random.new(n * 104729 + 5)
	local t = (n + 0.15 + r:NextNumber() * 0.7) * STRIKE
	if kindOf(t // Ceu.SLOT) ~= "tempestade" or t % Ceu.SLOT < 9 then
		return nil
	end
	if r:NextNumber() < 0.42 then
		return { t = t, at = peak, pico = true, n = n }
	end
	local a, d = r:NextNumber(0, 6.283), 210 + 640 * math.sqrt(r:NextNumber())
	return { t = t, at = Vector3.new(math.cos(a) * d, 0, math.sin(a) * d), pico = false, n = n }
end
function Ceu.strikeIndex(t: number): number
	return t // STRIKE
end

-- eventos que trazem bicho: o que está acontecendo agora
-- `antes` = o aviso que chega Ceu.AVISO segundos antes, com o que dá para preparar
export type Evento = { id: string, name: string, dica: string, antes: string }
Ceu.Eventos = {
	noite = { id = "noite", name = "NOITE DE LAMPIÃO", dica = "Ovo Lampião aceso no mato", antes = "Anoitece em 40 s" },
	luar = { id = "luar", name = "LUA DE QUEIJO", dica = "Ovo Lunar nos lugares altos", antes = "Em 40 s: suba num morro" },
	chuva = { id = "chuva", name = "PÉ-D'ÁGUA", dica = "Ovo Poça brota na chuva", antes = "Chove em 40 s" },
	arcoiris = { id = "arcoiris", name = "PONTA DO ARCO-ÍRIS", dica = "Corra até onde ele encosta no chão", antes = "Em 40 s: esvazie as mãos" },
	tempestade = { id = "tempestade", name = "TEMPORAL", dica = "Corra para onde o raio cair!", antes = "Em 40 s: olho nos círculos" },
} :: { [string]: Evento }
function Ceu.eventsNow(t: number): { [string]: boolean }
	local w, left = Ceu.weather(t)
	local h = Ceu.hour(t)
	-- a chuva leva 8 s para pegar; se já vinha chovendo, ela não para e recomeça
	local settled = Ceu.SLOT - left > 8
	local vinha = kindOf(t // Ceu.SLOT - 1)
	return {
		noite = Ceu.isNight(t),
		luar = h >= 21.5 or h < 3.5,
		chuva = (settled or vinha == "chuva" or vinha == "tempestade") and (w == "chuva" or w == "tempestade"),
		tempestade = (settled or vinha == "tempestade") and w == "tempestade",
		arcoiris = (Ceu.bow(t)) > 0,
	}
end

-- o que começa daqui a Ceu.AVISO segundos (ou menos) e ainda não começou
Ceu.AVISO = 40
function Ceu.vem(t: number): { string }
	local ja, logo = Ceu.eventsNow(t), Ceu.eventsNow(t + Ceu.AVISO)
	local out = {}
	for id, on in logo do
		if on and not ja[id] then
			table.insert(out, id)
		end
	end
	return out
end

return Ceu

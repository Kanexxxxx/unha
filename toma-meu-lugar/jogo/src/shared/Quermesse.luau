--!strict
-- Quermesse do quintal: o que vende, o que sorteia e com que chance. Os dois lados leem daqui,
-- então a chance que aparece na tela é a mesma que o servidor usa.
--   * ovo se compra com moeda;
--   * roleta e moringa só aceitam ficha, e ficha só se ganha jogando. Nunca se vende por Robux:
--     é jogo de criança, sorteio não pode custar dinheiro.

local Ovos = require(script.Parent.Ovos)
local Trecos = require(script.Parent.Trecos)

export type Prize = { kind: string, n: number, egg: string?, text: string } -- kind: coins | force | ficha | egg
export type Odd = { w: number, prize: Prize }
export type Pot = { id: string, name: string, line: string, cost: number, color: Color3, odds: { Odd } }

local Quermesse = {}

local function coins(n: number): Prize
	return { kind = "coins", n = n, text = `{n} moedas` }
end
local function force(n: number): Prize
	return { kind = "force", n = n, text = `+{n} de Força` }
end
local function fichas(n: number): Prize
	return { kind = "ficha", n = n, text = if n == 1 then "1 ficha de volta" else `{n} fichas` }
end
local function egg(id: string): Prize
	local o = Ovos.get(id)
	return { kind = "egg", n = 1, egg = id, text = if o then o.name else "Ovo" }
end

-- As duas rodas. O tamanho da fatia no desenho É a chance (w em cem), na ordem do disco: a primeira fica centrada no
-- alto e as outras seguem no sentido do relógio. Cada roda dá um giro de graça de tempos em tempos (a hora é contada
-- no servidor e guardada no perfil); fora disso, ficha.
export type Roda = { id: string, name: string, cost: number, espera: number, renasc: number, tempo: number, fatias: { Odd } }
local H = 3600
Quermesse.Rodas = {
	tacho = { id = "tacho", name = "Tacho da Sorte", cost = 2, espera = 4 * H, renasc = 0, tempo = 7.4, fatias = {
		{ w = 10, prize = coins(150) },
		{ w = 10, prize = egg("comum") },
		{ w = 10, prize = force(80) },
		{ w = 10, prize = coins(400) },
		{ w = 10, prize = fichas(2) },
		{ w = 10, prize = egg("raro") },
		{ w = 10, prize = force(250) },
		{ w = 10, prize = coins(1000) },
		{ w = 10, prize = egg("epico") },
		{ w = 10, prize = fichas(1) },
	} },
	-- a do Boi é para quem já renasceu
	boi = { id = "boi", name = "Roda do Boi Estrela", cost = 8, espera = 2 * H, renasc = 1, tempo = 8.6, fatias = {
		{ w = 24, prize = coins(800) },
		{ w = 16, prize = egg("raro") },
		{ w = 14, prize = force(400) },
		{ w = 7, prize = coins(5000) },
		{ w = 9, prize = egg("epico") },
		{ w = 18, prize = coins(2000) },
		{ w = 10, prize = fichas(3) },
		{ w = 2, prize = egg("lendario") },
	} },
} :: { [string]: Roda }

-- meio da fatia e metade da largura dela, em graus, a partir do alto
function Quermesse.fatia(r: Roda, i: number): (number, number)
	local a = -r.fatias[1].w * 1.8
	for k = 1, i - 1 do
		a += r.fatias[k].w * 3.6
	end
	local meia = r.fatias[i].w * 1.8
	return a + meia, meia
end

-- qual fatia está debaixo do ponteiro com o disco girado `giro` graus
function Quermesse.sob(r: Roda, giro: number): number
	local x = (-giro + r.fatias[1].w * 1.8) % 360
	for i, f in r.fatias do
		x -= f.w * 3.6
		if x < 0 then
			return i
		end
	end
	return #r.fatias
end

-- quantos segundos faltam para o próximo giro de graça (0 = já pode)
function Quermesse.falta(r: Roda, ultimo: number?, agora: number): number
	return math.max(0, (ultimo or 0) + r.espera - agora)
end

Quermesse.SMASH_TIME = 2.4
Quermesse.Pots = {
	{ id = "moringa1", name = "SONECA", line = "Dorme em cima do que guarda.", cost = 4, color = Color3.fromRGB(200, 104, 60), odds = {
		{ w = 55, prize = coins(500) },
		{ w = 41, prize = egg("raro") },
		{ w = 4, prize = egg("epico") },
	} },
	{ id = "moringa2", name = "VAIDOSA", line = "Só guarda coisa que combina com ela.", cost = 10, color = Color3.fromRGB(224, 164, 92), odds = {
		{ w = 74, prize = coins(2500) },
		{ w = 24, prize = egg("epico") },
		{ w = 2, prize = egg("lendario") },
	} },
	{ id = "moringa3", name = "BANGUELA", line = "Engoliu, tá guardado.", cost = 25, color = Color3.fromRGB(150, 62, 54), odds = {
		{ w = 89, prize = egg("epico") },
		{ w = 10, prize = egg("lendario") },
		{ w = 1, prize = egg("mitico") },
	} },
} :: { Pot }

function Quermesse.pot(id: string): Pot?
	for _, p in Quermesse.Pots do
		if p.id == id then
			return p
		end
	end
	return nil
end

-- x de 0 a 1 → qual linha da tabela
function Quermesse.sorteia(odds: { Odd }, x: number): number
	local total = 0
	for _, o in odds do
		total += o.w
	end
	local at = x * total
	for i, o in odds do
		at -= o.w
		if at < 0 then
			return i
		end
	end
	return #odds
end
function Quermesse.draw(odds: { Odd }, x: number): Prize
	return odds[Quermesse.sorteia(odds, x)].prize
end

------------------------------------------------------------------ carroça do ovo
Quermesse.STOCK_EVERY = 300

function Quermesse.epoch(now: number): number
	return math.floor(now / Quermesse.STOCK_EVERY)
end
function Quermesse.left(now: number): number
	return Quermesse.STOCK_EVERY - now % Quermesse.STOCK_EVERY
end

-- Três ovos por vez, iguais para todo mundo. O mítico e os de tempo (chuva, raio, lua) não se
-- vendem: esses têm que ser caçados.
function Quermesse.stock(epoch: number): { string }
	local rng = Random.new(epoch * 7919 + 13)
	local out: { string } = {}
	for _, want in { { "comum", "raro" }, { "raro", "epico" }, { "epico", "lendario" } } do
		local list: { string } = {}
		for _, o in Ovos.List do
			if o.quando == nil and table.find(want, o.rarity) and not table.find(out, o.id) then
				table.insert(list, o.id)
			end
		end
		table.insert(out, list[rng:NextInteger(1, #list)])
	end
	return out
end

-- a chance escrita do jeito que se fala: inteira em por cento; abaixo disso, "1 em 250". Nunca sai "0%"
function Quermesse.chance(w: number, total: number): string
	local x = w / math.max(total, 1e-6)
	if x >= 0.00995 then
		local d = math.floor(x * 1000 + 0.5) -- em décimos: 97,5% e 2,5% somam cem, 98% e 3% não
		return if d % 10 == 0 then `{d // 10}%` else `{d // 10},{d % 10}%`
	end
	local n = tostring(math.floor(1 / math.max(x, 1e-6) + 0.5))
	while true do
		local novo, trocou = string.gsub(n, "^(%d+)(%d%d%d)", "%1.%2")
		n = novo
		if trocou == 0 then
			return `1 em {n}`
		end
	end
end

-- Quanto rende, em média, vender na hora o que nasce daqui
function Quermesse.worth(eggId: string): number
	local o = Ovos.get(eggId)
	if not o then
		return math.huge
	end
	local total, sum = 0, 0
	for _, e in o.pool do
		local def = Trecos.get(e.id)
		total += e.w
		sum += e.w * (if def then Trecos.sellPrice(def) else 0)
	end
	return sum / math.max(total, 1)
end

-- quanto mais raro, mais caro é o atalho de não ir caçar
local MARKUP: { [string]: number } = { comum = 1.8, raro = 4, epico = 12, lendario = 45, mitico = 90 }

-- Preço sempre acima do que rende revender (senão comprar e vender vira fábrica de moeda).
-- `mult` é o multiplicador de moedas da pessoa, o mesmo que vale na venda.
function Quermesse.price(eggId: string, mult: number): number
	local o = Ovos.get(eggId)
	local raw = Quermesse.worth(eggId) * (if o then MARKUP[o.rarity] or 1.6 else 1.6) * mult
	local step = 10 ^ math.max(0, math.floor(math.log10(raw)) - 1)
	return math.ceil(raw / step) * step
end

return Quermesse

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

-- Dez fatias do mesmo tamanho: cada uma sai 1 vez em 10. Na ordem do desenho (Formas.icon "roda"),
-- a partir do alto, no sentido do relógio.
Quermesse.SPIN_COST = 2
Quermesse.SPIN_TIME = 5.2
Quermesse.Wheel = { coins(150), egg("comum"), force(80), coins(400), fichas(2), egg("raro"), force(250), coins(1000), egg("epico"), fichas(1) } :: { Prize }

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

-- x de 0 a 1 → prêmio
function Quermesse.draw(odds: { Odd }, x: number): Prize
	local total = 0
	for _, o in odds do
		total += o.w
	end
	local at = x * total
	for _, o in odds do
		at -= o.w
		if at < 0 then
			return o.prize
		end
	end
	return odds[#odds].prize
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

--!strict
-- Todos os ovos do jogo: de qual ilha vêm, quanto demoram para chocar e quem pode nascer.
-- Os cinco primeiros usam o próprio nome da raridade como id (é como já estavam salvos).

export type Ovo = {
	id: string,
	name: string,
	ilha: string, -- id em Ilhas ("quintal" = atirado pela Chocadeira)
	rarity: string,
	hatch: number, -- segundos
	weight: number, -- chance dentro da ilha
	pool: { { id: string, w: number } }, -- quem pode nascer
	quando: string?, -- só aparece num evento do céu (shared/Ceu.Eventos)
}

local LIST: { Ovo } = {
	-- quintal
	{ id = "comum", name = "Ovo Caipira", ilha = "quintal", rarity = "comum", hatch = 25, weight = 7445, pool = { { id = "chinelo", w = 38 }, { id = "coxinha", w = 30 }, { id = "paodequeijo", w = 22 }, { id = "brigadeiro", w = 10 } } },
	{ id = "raro", name = "Ovo de Azulejo", ilha = "quintal", rarity = "raro", hatch = 90, weight = 2140, pool = { { id = "ventilador", w = 42 }, { id = "panela", w = 30 }, { id = "orelhao", w = 19 }, { id = "galinha", w = 9 } } },
	{ id = "epico", name = "Ovo de Chita", ilha = "quintal", rarity = "epico", hatch = 300, weight = 400, pool = { { id = "calhambeque", w = 56 }, { id = "capivara", w = 31 }, { id = "tucano", w = 13 } } },
	{ id = "lendario", name = "Ovo Barroco", ilha = "quintal", rarity = "lendario", hatch = 1200, weight = 14, pool = { { id = "saci", w = 56 }, { id = "boto", w = 31 }, { id = "caixadagua", w = 13 } } },
	{ id = "mitico", name = "Ovo de Fitinha", ilha = "quintal", rarity = "mitico", hatch = 3600, weight = 1, pool = { { id = "mula", w = 78 }, { id = "curupira", w = 22 } } },
	-- feira
	{ id = "melancia", name = "Ovo Melancia", ilha = "feira", rarity = "raro", hatch = 90, weight = 4200, pool = { { id = "melancia", w = 58 }, { id = "galinha", w = 41 }, { id = "pastel", w = 1 } } },
	{ id = "abacaxi", name = "Ovo Abacaxi", ilha = "feira", rarity = "epico", hatch = 300, weight = 620, pool = { { id = "calhambeque", w = 62 }, { id = "pastel", w = 38 } } },
	-- igarapé
	{ id = "marajoara", name = "Ovo Marajoara", ilha = "igarape", rarity = "epico", hatch = 300, weight = 1100, pool = { { id = "capivara", w = 64 }, { id = "piranha", w = 35.6 }, { id = "boto", w = 0.4 } } },
	{ id = "pirarucu", name = "Ovo de Pirarucu", ilha = "igarape", rarity = "lendario", hatch = 1200, weight = 18, pool = { { id = "boto", w = 100 } } },
	-- freezer
	{ id = "gelo", name = "Ovo Congelado", ilha = "freezer", rarity = "raro", hatch = 90, weight = 5200, pool = { { id = "picole", w = 99.6 }, { id = "potefeijao", w = 0.4 } } },
	{ id = "sorvete", name = "Ovo Napolitano", ilha = "freezer", rarity = "lendario", hatch = 1200, weight = 22, pool = { { id = "potefeijao", w = 72 }, { id = "caixadagua", w = 28 } } },
	-- sertão
	{ id = "cordel", name = "Ovo de Cordel", ilha = "sertao", rarity = "epico", hatch = 300, weight = 1050, pool = { { id = "mandacaru", w = 99.4 }, { id = "sanfona", w = 0.6 } } },
	{ id = "cacto", name = "Ovo Espinhento", ilha = "sertao", rarity = "lendario", hatch = 1200, weight = 20, pool = { { id = "saci", w = 62 }, { id = "sanfona", w = 38 } } },
	-- panelão
	{ id = "brasa", name = "Ovo de Brasa", ilha = "panelao", rarity = "lendario", hatch = 1200, weight = 60, pool = { { id = "feijoada", w = 97.5 }, { id = "mula", w = 2.5 } } },
	{ id = "boitata", name = "Ovo do Boitatá", ilha = "panelao", rarity = "mitico", hatch = 3600, weight = 3, pool = { { id = "mula", w = 86 }, { id = "boitata", w = 14 } } },
	-- mata, serra e milharal
	{ id = "musgo", name = "Ovo do Oco", ilha = "mata", rarity = "epico", hatch = 300, weight = 1300, pool = { { id = "capivara", w = 62 }, { id = "tucano", w = 36.7 }, { id = "saci", w = 1.2 }, { id = "curupira", w = 0.1 } } },
	{ id = "cristal", name = "Ovo de Ametista", ilha = "serra", rarity = "lendario", hatch = 1200, weight = 32, pool = { { id = "saci", w = 60 }, { id = "caixadagua", w = 39 }, { id = "curupira", w = 1 } } },
	{ id = "palha", name = "Ovo de Palha de Milho", ilha = "milharal", rarity = "raro", hatch = 90, weight = 5000, pool = { { id = "panela", w = 55 }, { id = "galinha", w = 41.6 }, { id = "calhambeque", w = 3.2 }, { id = "sanfona", w = 0.2 } } },
	-- só quando o céu manda
	{ id = "lampiao", name = "Ovo Lampião", ilha = "", quando = "noite", rarity = "raro", hatch = 90, weight = 100, pool = { { id = "vagalume", w = 93 }, { id = "morcego", w = 7 } } },
	{ id = "luar", name = "Ovo de Queijo Lunar", ilha = "", quando = "luar", rarity = "lendario", hatch = 1200, weight = 100, pool = { { id = "morcego", w = 62 }, { id = "lua", w = 38 } } },
	{ id = "poca", name = "Ovo Poça", ilha = "", quando = "chuva", rarity = "raro", hatch = 90, weight = 9940, pool = { { id = "galocha", w = 94 }, { id = "frevo", w = 6 } } },
	{ id = "temporal", name = "Ovo Pé-d'Água", ilha = "", quando = "chuva", rarity = "lendario", hatch = 1200, weight = 60, pool = { { id = "frevo", w = 55 }, { id = "nuvem", w = 45 } } },
	{ id = "raio", name = "Ovo Raio", ilha = "", quando = "tempestade", rarity = "epico", hatch = 300, weight = 100, pool = { { id = "gatochoque", w = 97 }, { id = "galotempo", w = 3 } } },
	{ id = "arcoiris", name = "Ovo Arco-Íris", ilha = "", quando = "arcoiris", rarity = "epico", hatch = 300, weight = 100, pool = { { id = "frevo", w = 62 }, { id = "morcego", w = 28 }, { id = "nuvem", w = 6.5 }, { id = "lua", w = 3 }, { id = "galotempo", w = 0.4 }, { id = "curupira", w = 0.1 } } },
}

-- Em cada região brota também o ovo do quintal: o de lá é o prêmio de ter ido longe, não a regra.
local COMPANY: { [string]: { { id: string, weight: number } } } = {
	feira = { { id = "comum", weight = 5180 } },
	igarape = { { id = "comum", weight = 5252 }, { id = "raro", weight = 3630 } },
	freezer = { { id = "comum", weight = 4368 }, { id = "epico", weight = 410 } },
	sertao = { { id = "comum", weight = 5300 }, { id = "raro", weight = 3630 } },
	panelao = { { id = "raro", weight = 7753 }, { id = "epico", weight = 2184 } },
	mata = { { id = "comum", weight = 5100 }, { id = "raro", weight = 3600 } },
	serra = { { id = "raro", weight = 8018 }, { id = "epico", weight = 1950 } },
	milharal = { { id = "comum", weight = 5000 } },
}

local Ovos = {}
Ovos.List = LIST

local byId: { [string]: Ovo } = {}
local byIlha: { [string]: { Ovo } } = {}
for _, o in LIST do
	byId[o.id] = o
	byIlha[o.ilha] = byIlha[o.ilha] or {}
	table.insert(byIlha[o.ilha], o)
end

function Ovos.get(id: string): Ovo?
	return byId[id]
end

function Ovos.ofIlha(ilha: string): { Ovo }
	return byIlha[ilha] or {}
end

-- o que pode brotar numa região, com o peso de cada um lá (soma 10 000)
function Ovos.brota(ilha: string): { { id: string, w: number } }
	local out: { { id: string, w: number } } = {}
	for _, o in Ovos.ofIlha(ilha) do
		table.insert(out, { id = o.id, w = o.weight })
	end
	for _, c in COMPANY[ilha] or {} do
		table.insert(out, { id = c.id, w = c.weight })
	end
	return out
end

-- ovos de um evento do céu
function Ovos.doEvento(quando: string): { Ovo }
	local out = {}
	for _, o in LIST do
		if o.quando == quando then
			table.insert(out, o)
		end
	end
	return out
end

-- sorteio com peso; x vai de 0 a 1
function Ovos.pickFrom(list: { { id: string, w: number } }, x: number): string
	local total = 0
	for _, e in list do
		total += e.w
	end
	local at = x * total
	for _, e in list do
		at -= e.w
		if at <= 0 then
			return e.id
		end
	end
	return list[#list].id
end

return Ovos

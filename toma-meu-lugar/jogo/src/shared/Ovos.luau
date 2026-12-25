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
	{ id = "comum", name = "Ovo Caipira", ilha = "quintal", rarity = "comum", hatch = 25, weight = 7445, pool = { { id = "chinelo", w = 23 }, { id = "coxinha", w = 16 }, { id = "paodequeijo", w = 16 }, { id = "calango", w = 10 }, { id = "brigadeiro", w = 8 }, { id = "joaninha", w = 7 }, { id = "sapo", w = 6 }, { id = "pintolixo", w = 3 }, { id = "barata", w = 2 }, { id = "sagui", w = 3 }, { id = "caramelo", w = 2 }, { id = "ourico", w = 4 } } },
	{ id = "raro", name = "Ovo de Azulejo", ilha = "quintal", rarity = "raro", hatch = 90, weight = 2140, pool = { { id = "ventilador", w = 31 }, { id = "panela", w = 21 }, { id = "orelhao", w = 16 }, { id = "galinha", w = 8 }, { id = "tatubola", w = 7 }, { id = "tamandua", w = 4 }, { id = "tartaruga", w = 2 }, { id = "quati", w = 2 }, { id = "preguica", w = 2 }, { id = "siri", w = 4 }, { id = "anta", w = 3 } } },
	{ id = "epico", name = "Ovo de Chita", ilha = "quintal", rarity = "epico", hatch = 300, weight = 400, pool = { { id = "calhambeque", w = 40 }, { id = "capivara", w = 25 }, { id = "tucano", w = 11 }, { id = "urubu", w = 11 }, { id = "tanajura", w = 7 }, { id = "jabuti", w = 6 } } },
	{ id = "lendario", name = "Ovo Barroco", ilha = "quintal", rarity = "lendario", hatch = 1200, weight = 14, pool = { { id = "saci", w = 50 }, { id = "boto", w = 31 }, { id = "caixadagua", w = 13 }, { id = "boifitas", w = 6 } } },
	{ id = "mitico", name = "Ovo de Fitinha", ilha = "quintal", rarity = "mitico", hatch = 3600, weight = 1, pool = { { id = "mula", w = 78 }, { id = "curupira", w = 20 }, { id = "teju", w = 2 } } },
	-- feira
	{ id = "melancia", name = "Ovo Melancia", ilha = "feira", rarity = "raro", hatch = 90, weight = 4200, pool = { { id = "melancia", w = 47 }, { id = "galinha", w = 31 }, { id = "maritaca", w = 18 }, { id = "pastel", w = 1 }, { id = "siri", w = 3 } } },
	{ id = "abacaxi", name = "Ovo Abacaxi", ilha = "feira", rarity = "epico", hatch = 300, weight = 620, pool = { { id = "calhambeque", w = 49 }, { id = "pastel", w = 30 }, { id = "polvo", w = 21 } } },
	-- igarapé
	{ id = "marajoara", name = "Ovo Marajoara", ilha = "igarape", rarity = "epico", hatch = 300, weight = 1100, pool = { { id = "capivara", w = 40 }, { id = "piranha", w = 30 }, { id = "jacare", w = 14.55 }, { id = "tartaruga", w = 10 }, { id = "boto", w = 0.4 }, { id = "boiuna", w = 0.05 }, { id = "anta", w = 5 } } },
	{ id = "pirarucu", name = "Ovo de Pirarucu", ilha = "igarape", rarity = "lendario", hatch = 1200, weight = 18, pool = { { id = "boto", w = 99 }, { id = "boiuna", w = 1 } } },
	-- freezer
	{ id = "gelo", name = "Ovo Congelado", ilha = "freezer", rarity = "raro", hatch = 90, weight = 5200, pool = { { id = "picole", w = 77 }, { id = "ursoisopor", w = 20 }, { id = "morsa", w = 2.6 }, { id = "potefeijao", w = 0.4 } } },
	{ id = "sorvete", name = "Ovo Napolitano", ilha = "freezer", rarity = "lendario", hatch = 1200, weight = 22, pool = { { id = "potefeijao", w = 72 }, { id = "caixadagua", w = 28 } } },
	-- sertão
	{ id = "cordel", name = "Ovo de Cordel", ilha = "sertao", rarity = "epico", hatch = 300, weight = 1050, pool = { { id = "mandacaru", w = 53.7 }, { id = "loboguara", w = 19.6 }, { id = "jegue", w = 17.4 }, { id = "sanfona", w = 0.6 }, { id = "cabriola", w = 0.4 }, { id = "jabuti", w = 8 }, { id = "boifitas", w = 0.3 } } },
	{ id = "cacto", name = "Ovo Espinhento", ilha = "sertao", rarity = "lendario", hatch = 1200, weight = 20, pool = { { id = "saci", w = 44 }, { id = "sanfona", w = 26 }, { id = "cabriola", w = 16 }, { id = "boifitas", w = 14 } } },
	-- panelão
	{ id = "brasa", name = "Ovo de Brasa", ilha = "panelao", rarity = "lendario", hatch = 1200, weight = 60, pool = { { id = "feijoada", w = 97.5 }, { id = "mula", w = 2.5 } } },
	{ id = "boitata", name = "Ovo do Boitatá", ilha = "panelao", rarity = "mitico", hatch = 3600, weight = 3, pool = { { id = "mula", w = 86 }, { id = "boitata", w = 14 } } },
	-- mata, serra e milharal
	{ id = "musgo", name = "Ovo do Oco", ilha = "mata", rarity = "epico", hatch = 300, weight = 1300, pool = { { id = "capivara", w = 42 }, { id = "tucano", w = 29 }, { id = "arara", w = 18 }, { id = "quati", w = 9 }, { id = "saci", w = 1.2 }, { id = "oncapreta", w = 0.7 }, { id = "curupira", w = 0.08 }, { id = "mapinguari", w = 0.02 } } },
	{ id = "cristal", name = "Ovo de Ametista", ilha = "serra", rarity = "lendario", hatch = 1200, weight = 32, pool = { { id = "saci", w = 51.9 }, { id = "caixadagua", w = 35 }, { id = "oncapreta", w = 12 }, { id = "curupira", w = 0.9 }, { id = "mapinguari", w = 0.1 }, { id = "teju", w = 0.1 } } },
	{ id = "palha", name = "Ovo de Palha de Milho", ilha = "milharal", rarity = "raro", hatch = 90, weight = 5000, pool = { { id = "panela", w = 36 }, { id = "galinha", w = 24 }, { id = "queroquero", w = 19 }, { id = "porcoespiga", w = 17.6 }, { id = "calhambeque", w = 3.2 }, { id = "sanfona", w = 0.2 } } },
	-- só quando o céu manda
	{ id = "lampiao", name = "Ovo Lampião", ilha = "", quando = "noite", rarity = "raro", hatch = 90, weight = 100, pool = { { id = "vagalume", w = 78 }, { id = "coruja", w = 12 }, { id = "morcego", w = 6 }, { id = "mariposa", w = 4 } } },
	{ id = "luar", name = "Ovo de Queijo Lunar", ilha = "", quando = "luar", rarity = "lendario", hatch = 1200, weight = 100, pool = { { id = "morcego", w = 35 }, { id = "lua", w = 26 }, { id = "arraia", w = 9 }, { id = "mariposa", w = 16 }, { id = "lobisomem", w = 9 }, { id = "rasgamortalha", w = 5 } } },
	{ id = "poca", name = "Ovo Poça", ilha = "", quando = "chuva", rarity = "raro", hatch = 90, weight = 9940, pool = { { id = "galocha", w = 87 }, { id = "peixeboi", w = 3 }, { id = "frevo", w = 6 }, { id = "tanajura", w = 4 } } },
	{ id = "temporal", name = "Ovo Pé-d'Água", ilha = "", quando = "chuva", rarity = "lendario", hatch = 1200, weight = 60, pool = { { id = "frevo", w = 52 }, { id = "nuvem", w = 43 }, { id = "rasgamortalha", w = 5 } } },
	{ id = "raio", name = "Ovo Raio", ilha = "", quando = "tempestade", rarity = "epico", hatch = 300, weight = 100, pool = { { id = "gatochoque", w = 97 }, { id = "galotempo", w = 3 } } },
	{ id = "arcoiris", name = "Ovo Arco-Íris", ilha = "", quando = "arcoiris", rarity = "epico", hatch = 300, weight = 100, pool = { { id = "frevo", w = 52 }, { id = "peixeboi", w = 10 }, { id = "morcego", w = 28 }, { id = "nuvem", w = 6.5 }, { id = "lua", w = 3 }, { id = "galotempo", w = 0.4 }, { id = "curupira", w = 0.1 } } },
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

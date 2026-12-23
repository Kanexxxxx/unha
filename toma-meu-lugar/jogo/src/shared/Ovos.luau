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
	{ id = "comum", name = "Ovo Caipira", ilha = "quintal", rarity = "comum", hatch = 15, weight = 60, pool = { { id = "chinelo", w = 28 }, { id = "coxinha", w = 26 }, { id = "paodequeijo", w = 26 }, { id = "brigadeiro", w = 20 } } },
	{ id = "raro", name = "Ovo de Azulejo", ilha = "quintal", rarity = "raro", hatch = 30, weight = 25, pool = { { id = "ventilador", w = 30 }, { id = "panela", w = 28 }, { id = "orelhao", w = 24 }, { id = "galinha", w = 18 } } },
	{ id = "epico", name = "Ovo de Chita", ilha = "quintal", rarity = "epico", hatch = 45, weight = 10, pool = { { id = "calhambeque", w = 40 }, { id = "capivara", w = 34 }, { id = "tucano", w = 26 } } },
	{ id = "lendario", name = "Ovo Barroco", ilha = "quintal", rarity = "lendario", hatch = 70, weight = 4, pool = { { id = "saci", w = 40 }, { id = "boto", w = 30 }, { id = "caixadagua", w = 30 } } },
	{ id = "mitico", name = "Ovo de Fitinha", ilha = "quintal", rarity = "mitico", hatch = 90, weight = 1, pool = { { id = "curupira", w = 60 }, { id = "mula", w = 40 } } },
	-- feira
	{ id = "melancia", name = "Ovo Melancia", ilha = "feira", rarity = "raro", hatch = 28, weight = 70, pool = { { id = "melancia", w = 70 }, { id = "galinha", w = 25 }, { id = "pastel", w = 5 } } },
	{ id = "abacaxi", name = "Ovo Abacaxi", ilha = "feira", rarity = "epico", hatch = 45, weight = 30, pool = { { id = "pastel", w = 75 }, { id = "calhambeque", w = 25 } } },
	-- igarapé
	{ id = "marajoara", name = "Ovo Marajoara", ilha = "igarape", rarity = "epico", hatch = 45, weight = 75, pool = { { id = "piranha", w = 65 }, { id = "capivara", w = 28 }, { id = "boto", w = 7 } } },
	{ id = "pirarucu", name = "Ovo de Pirarucu", ilha = "igarape", rarity = "lendario", hatch = 70, weight = 25, pool = { { id = "boto", w = 70 }, { id = "piranha", w = 30 } } },
	-- freezer
	{ id = "gelo", name = "Ovo Congelado", ilha = "freezer", rarity = "raro", hatch = 35, weight = 68, pool = { { id = "picole", w = 85 }, { id = "potefeijao", w = 15 } } },
	{ id = "sorvete", name = "Ovo Napolitano", ilha = "freezer", rarity = "lendario", hatch = 70, weight = 32, pool = { { id = "potefeijao", w = 75 }, { id = "caixadagua", w = 25 } } },
	-- sertão
	{ id = "cordel", name = "Ovo de Cordel", ilha = "sertao", rarity = "epico", hatch = 50, weight = 70, pool = { { id = "mandacaru", w = 78 }, { id = "sanfona", w = 22 } } },
	{ id = "cacto", name = "Ovo Espinhento", ilha = "sertao", rarity = "lendario", hatch = 75, weight = 30, pool = { { id = "sanfona", w = 65 }, { id = "saci", w = 35 } } },
	-- panelão
	{ id = "brasa", name = "Ovo de Brasa", ilha = "panelao", rarity = "lendario", hatch = 80, weight = 78, pool = { { id = "feijoada", w = 80 }, { id = "mula", w = 20 } } },
	{ id = "boitata", name = "Ovo do Boitatá", ilha = "panelao", rarity = "mitico", hatch = 120, weight = 22, pool = { { id = "boitata", w = 60 }, { id = "mula", w = 40 } } },
	-- mata, serra e milharal
	{ id = "musgo", name = "Ovo do Oco", ilha = "mata", rarity = "epico", hatch = 45, weight = 100, pool = { { id = "capivara", w = 42 }, { id = "tucano", w = 40 }, { id = "saci", w = 14 }, { id = "curupira", w = 4 } } },
	{ id = "cristal", name = "Ovo de Ametista", ilha = "serra", rarity = "lendario", hatch = 70, weight = 100, pool = { { id = "caixadagua", w = 44 }, { id = "saci", w = 40 }, { id = "curupira", w = 16 } } },
	{ id = "palha", name = "Ovo de Palha de Milho", ilha = "milharal", rarity = "raro", hatch = 28, weight = 100, pool = { { id = "galinha", w = 46 }, { id = "panela", w = 30 }, { id = "calhambeque", w = 20 }, { id = "sanfona", w = 4 } } },
	-- só quando o céu manda
	{ id = "lampiao", name = "Ovo Lampião", ilha = "", quando = "noite", rarity = "epico", hatch = 45, weight = 100, pool = { { id = "vagalume", w = 60 }, { id = "morcego", w = 40 } } },
	{ id = "luar", name = "Ovo de Queijo Lunar", ilha = "", quando = "luar", rarity = "lendario", hatch = 75, weight = 100, pool = { { id = "lua", w = 70 }, { id = "morcego", w = 30 } } },
	{ id = "poca", name = "Ovo Poça", ilha = "", quando = "chuva", rarity = "raro", hatch = 30, weight = 78, pool = { { id = "galocha", w = 65 }, { id = "frevo", w = 35 } } },
	{ id = "temporal", name = "Ovo Pé-d'Água", ilha = "", quando = "chuva", rarity = "lendario", hatch = 75, weight = 22, pool = { { id = "nuvem", w = 70 }, { id = "frevo", w = 30 } } },
	{ id = "raio", name = "Ovo Raio", ilha = "", quando = "tempestade", rarity = "mitico", hatch = 100, weight = 100, pool = { { id = "gatochoque", w = 72 }, { id = "galotempo", w = 28 } } },
	{ id = "arcoiris", name = "Ovo Arco-Íris", ilha = "", quando = "arcoiris", rarity = "lendario", hatch = 70, weight = 100, pool = { { id = "nuvem", w = 38 }, { id = "lua", w = 26 }, { id = "galotempo", w = 22 }, { id = "curupira", w = 14 } } },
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

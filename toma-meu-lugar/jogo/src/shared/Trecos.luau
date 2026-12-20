--!strict
-- Os Trecos: coisas do dia a dia brasileiro que nasceram de um ovo e ganharam olhos.
-- Cada um rende moedas por segundo no ninho. O desenho de cada um fica em server/World/TrecoModels.

export type Rarity = "comum" | "raro" | "epico" | "lendario" | "mitico"

export type TrecoDef = {
	id: string,
	name: string,
	rarity: Rarity,
	income: number, -- moedas por segundo
	blurb: string, -- uma linha de personalidade (aparece no álbum e no card)
}

local LIST: { TrecoDef } = {
	-- comuns
	{ id = "chinelo", name = "Chinelo Voador", rarity = "comum", income = 1, blurb = "Voa na direção de quem desobedece." },
	{ id = "coxinha", name = "Coxinha Brava", rarity = "comum", income = 2, blurb = "Crocante por fora, nervosa por dentro." },
	{ id = "paodequeijo", name = "Pão de Queijo Bochechudo", rarity = "comum", income = 2, blurb = "Estica quando ri." },
	{ id = "brigadeiro", name = "Brigadeiro Granulado", rarity = "comum", income = 3, blurb = "Sempre o último a sair da festa." },
	-- raros
	{ id = "ventilador", name = "Ventilador de Teto Tonto", rarity = "raro", income = 6, blurb = "Gira, gira e nunca chega." },
	{ id = "panela", name = "Panela de Pressão Apitona", rarity = "raro", income = 7, blurb = "Apita quando fica com raiva. Fica sempre." },
	{ id = "orelhao", name = "Orelhão Fofoqueiro", rarity = "raro", income = 8, blurb = "Sabe de tudo. Conta tudo." },
	{ id = "galinha", name = "Galinha de Botina", rarity = "raro", income = 10, blurb = "Ciscou, chutou, ciscou de novo." },
	-- épicos
	{ id = "calhambeque", name = "Calhambeque Valente", rarity = "epico", income = 25, blurb = "Pega no tranco e não para mais." },
	{ id = "capivara", name = "Capivara de Óculos", rarity = "epico", income = 32, blurb = "Calma. Muito calma. Calma demais." },
	{ id = "tucano", name = "Tucano DJ", rarity = "epico", income = 40, blurb = "Solta o grave no bico." },
	-- lendários
	{ id = "saci", name = "Saci de Pijama", rarity = "lendario", income = 100, blurb = "Pula numa perna só, de pantufa." },
	{ id = "boto", name = "Boto de Boné", rarity = "lendario", income = 125, blurb = "Aparece nas festas. Some antes do bolo." },
	{ id = "caixadagua", name = "Caixa-d'Água Gigante", rarity = "lendario", income = 150, blurb = "Guarda um oceano e uma opinião." },
	-- míticos
	{ id = "mula", name = "Mula de Fogo", rarity = "mitico", income = 450, blurb = "Sem cabeça, com estilo, pegando fogo." },
	{ id = "curupira", name = "Curupira Bebê", rarity = "mitico", income = 600, blurb = "Pés para trás, coração pra frente." },
}

local Trecos = {}

Trecos.List = LIST

local byId: { [string]: TrecoDef } = {}
local byRarity: { [string]: { TrecoDef } } = {}
for _, t in LIST do
	byId[t.id] = t
	local bucket = byRarity[t.rarity]
	if not bucket then
		bucket = {}
		byRarity[t.rarity] = bucket
	end
	table.insert(bucket, t)
end

function Trecos.get(id: string): TrecoDef?
	return byId[id]
end

function Trecos.ofRarity(rarity: string): { TrecoDef }
	return byRarity[rarity] or {}
end

-- quanto o jogo paga se você vender o Treco (2 minutos de renda, no mínimo 10)
function Trecos.sellPrice(def: TrecoDef): number
	return math.max(10, def.income * 120)
end

return Trecos

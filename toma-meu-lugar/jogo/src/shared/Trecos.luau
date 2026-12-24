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
	{ id = "picole", name = "Picolé Friorento", rarity = "raro", income = 11, blurb = "É de gelo e morre de frio." },
	{ id = "melancia", name = "Melancia Banguela", rarity = "raro", income = 13, blurb = "Cospe caroço quando fala." },
	-- épicos
	{ id = "calhambeque", name = "Calhambeque Valente", rarity = "epico", income = 25, blurb = "Pega no tranco e não para mais." },
	{ id = "capivara", name = "Capivara de Óculos", rarity = "epico", income = 32, blurb = "Calma. Muito calma. Calma demais." },
	{ id = "tucano", name = "Tucano DJ", rarity = "epico", income = 40, blurb = "Solta o grave no bico." },
	{ id = "pastel", name = "Pastel de Vento", rarity = "epico", income = 30, blurb = "Prometeu recheio. Entregou sopro." },
	{ id = "piranha", name = "Piranha de Aparelho", rarity = "epico", income = 37, blurb = "Sorri torto. Morde reto." },
	{ id = "mandacaru", name = "Mandacaru Abraçador", rarity = "epico", income = 46, blurb = "Só quer um abraço. Ninguém quer dar." },
	-- lendários
	{ id = "saci", name = "Saci de Pijama", rarity = "lendario", income = 100, blurb = "Pula numa perna só, de pantufa." },
	{ id = "boto", name = "Boto de Boné", rarity = "lendario", income = 125, blurb = "Aparece nas festas. Some antes do bolo." },
	{ id = "caixadagua", name = "Caixa-d'Água Gigante", rarity = "lendario", income = 150, blurb = "Guarda um oceano e uma opinião." },
	{ id = "potefeijao", name = "Pote de Sorvete (É Feijão)", rarity = "lendario", income = 135, blurb = "A maior decepção do congelador." },
	{ id = "sanfona", name = "Sanfona Bocejona", rarity = "lendario", income = 145, blurb = "Cada bocejo é um forró inteiro." },
	{ id = "feijoada", name = "Caldeirão Ranzinza", rarity = "lendario", income = 180, blurb = "Ferve por qualquer coisa." },
	-- míticos
	{ id = "mula", name = "Mula de Fogo", rarity = "mitico", income = 450, blurb = "Sem cabeça, com estilo, pegando fogo." },
	{ id = "curupira", name = "Curupira Bebê", rarity = "mitico", income = 600, blurb = "Pés para trás, coração pra frente." },
	{ id = "boitata", name = "Boitatá Lanterninha", rarity = "mitico", income = 800, blurb = "Cobra de fogo com medo do escuro." },
	-- só nascem de ovo de evento (noite, chuva, raio)
	{ id = "vagalume", name = "Vaga-Lume de Lampião", rarity = "raro", income = 15, blurb = "Acende sozinho. Apaga quando tem vergonha." },
	{ id = "galocha", name = "Galocha Pula-Poça", rarity = "raro", income = 16, blurb = "Tem um sapo morando dentro. Ele paga aluguel." },
	{ id = "morcego", name = "Morcego de Guarda-Chuva", rarity = "epico", income = 52, blurb = "Abre a asa e ninguém se molha." },
	{ id = "frevo", name = "Sombrinha de Frevo", rarity = "epico", income = 55, blurb = "Não sabe andar. Só sabe dançar." },
	{ id = "gatochoque", name = "Gato da Gambiarra", rarity = "epico", income = 64, blurb = "Levou choque uma vez. Gostou." },
	{ id = "lua", name = "Lua de Queijo Coalho", rarity = "lendario", income = 195, blurb = "Assada na brasa da noite, com orégano." },
	{ id = "nuvem", name = "Nuvem Chorona", rarity = "lendario", income = 210, blurb = "Chora até em comercial de margarina." },
	{ id = "galotempo", name = "Galo do Tempo Fechado", rarity = "mitico", income = 950, blurb = "Canta, e o céu obedece." },
}

-- os bichos da leva nova têm a ficha completa em shared/Novos
for _, f in require(script.Parent.Novos).list do
	table.insert(LIST, { id = f.id, name = f.name, rarity = f.rarity :: Rarity, income = f.income, blurb = f.blurb })
end
-- álbum: por raridade e, dentro dela, do que rende menos ao que rende mais
local RANK: { [string]: number } = { comum = 1, raro = 2, epico = 3, lendario = 4, mitico = 5 }
table.sort(LIST, function(a: TrecoDef, b: TrecoDef): boolean
	if a.rarity ~= b.rarity then
		return RANK[a.rarity] < RANK[b.rarity]
	end
	return if a.income ~= b.income then a.income < b.income else a.id < b.id
end)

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

-- quanto o jogo paga se você vender o Treco (1 minuto e meio de renda, no mínimo 10)
function Trecos.sellPrice(def: TrecoDef): number
	return math.max(10, def.income * 90)
end

return Trecos

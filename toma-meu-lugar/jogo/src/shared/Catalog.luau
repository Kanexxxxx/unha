--!strict
-- Tudo o que se coleciona ou se compra. Preços aqui são só para mostrar;
-- o servidor confere com esta mesma tabela antes de cobrar.

local Catalog = {}

export type Trail = {
	id: string,
	name: string,
	blurb: string,
	price: number, -- em Faíscas; 0 = de graça
	vipOnly: boolean?,
	color0: Color3,
	color1: Color3,
	light: number, -- LightEmission do rastro (0 a 1)
	width: number,
	order: number,
}

export type Aura = {
	id: string,
	name: string,
	blurb: string,
	price: number,
	color: Color3,
	order: number,
}

Catalog.Trails = {
	["giz"] = {
		id = "giz",
		name = "Poeira de Giz",
		blurb = "o rastro de quem acabou de chegar",
		price = 0,
		color0 = Color3.fromRGB(255, 244, 223),
		color1 = Color3.fromRGB(214, 196, 170),
		light = 0.2,
		width = 1.2,
		order = 1,
	},
	["cobre"] = {
		id = "cobre",
		name = "Fio de Cobre",
		blurb = "puxado do relógio do observatório",
		price = 150,
		color0 = Color3.fromRGB(242, 165, 65),
		color1 = Color3.fromRGB(150, 80, 30),
		light = 0.5,
		width = 1.3,
		order = 2,
	},
	["mare"] = {
		id = "mare",
		name = "Maré Baixa",
		blurb = "cheiro de mar lá embaixo",
		price = 300,
		color0 = Color3.fromRGB(120, 255, 236),
		color1 = Color3.fromRGB(18, 110, 112),
		light = 0.7,
		width = 1.4,
		order = 3,
	},
	["brasa"] = {
		id = "brasa",
		name = "Brasa de Farol",
		blurb = "acesa desde o último naufrágio",
		price = 550,
		color0 = Color3.fromRGB(255, 210, 120),
		color1 = Color3.fromRGB(255, 77, 58),
		light = 0.9,
		width = 1.5,
		order = 4,
	},
	["nanquim"] = {
		id = "nanquim",
		name = "Nanquim",
		blurb = "o mapa sendo desenhado enquanto você corre",
		price = 900,
		color0 = Color3.fromRGB(27, 36, 48),
		color1 = Color3.fromRGB(255, 244, 223),
		light = 0,
		width = 1.6,
		order = 5,
	},
	["constelacao"] = {
		id = "constelacao",
		name = "Constelação",
		blurb = "para quem já tomou muitos lugares",
		price = 1600,
		color0 = Color3.fromRGB(255, 255, 255),
		color1 = Color3.fromRGB(120, 255, 236),
		light = 1,
		width = 1.8,
		order = 6,
	},
	["eclipse"] = {
		id = "eclipse",
		name = "Eclipse",
		blurb = "só para quem tem o Passe do Observatório",
		price = 0,
		vipOnly = true,
		color0 = Color3.fromRGB(255, 200, 90),
		color1 = Color3.fromRGB(10, 10, 14),
		light = 0.8,
		width = 2,
		order = 7,
	},
} :: { [string]: Trail }

Catalog.Auras = {
	["agua"] = {
		id = "agua",
		name = "Eco d'Água",
		blurb = "o brilho padrão de quem caiu",
		price = 0,
		color = Color3.fromRGB(120, 255, 236),
		order = 1,
	},
	["ambar"] = {
		id = "ambar",
		name = "Eco Âmbar",
		blurb = "parece lanterna, é armadilha",
		price = 200,
		color = Color3.fromRGB(242, 165, 65),
		order = 2,
	},
	["coral"] = {
		id = "coral",
		name = "Eco Coral",
		blurb = "vermelho de aviso",
		price = 450,
		color = Color3.fromRGB(255, 110, 90),
		order = 3,
	},
	["ouro"] = {
		id = "ouro",
		name = "Eco Dourado",
		blurb = "todo mundo sabe que é você",
		price = 800,
		color = Color3.fromRGB(255, 214, 92),
		order = 4,
	},
	["carvao"] = {
		id = "carvao",
		name = "Eco Carvão",
		blurb = "quase invisível no pôr do sol",
		price = 1200,
		color = Color3.fromRGB(70, 70, 80),
		order = 5,
	},
} :: { [string]: Aura }

Catalog.DefaultTrail = "giz"
Catalog.DefaultAura = "agua"

-- Produtos em Robux. IDs ficam em 0 até serem criados no Creator Hub
-- (Monetização → Passes / Produtos do desenvolvedor). Com 0, a loja mostra "em breve".
Catalog.VipPassId = 0
Catalog.VipMultiplier = 2

export type FaiscaPack = { productId: number, amount: number, label: string }

Catalog.FaiscaPacks = {
	{ productId = 0, amount = 500, label = "Punhado" },
	{ productId = 0, amount = 1500, label = "Lanterna" },
	{ productId = 0, amount = 4000, label = "Farol" },
} :: { FaiscaPack }

function Catalog.getItem(itemId: string): (string?, any)
	if Catalog.Trails[itemId] then
		return "trail", Catalog.Trails[itemId]
	end
	if Catalog.Auras[itemId] then
		return "aura", Catalog.Auras[itemId]
	end
	return nil, nil
end

return Catalog

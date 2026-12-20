--!strict
-- Tudo o que se coleciona ou se compra. Preços aqui são só para mostrar;
-- o servidor confere com esta mesma tabela antes de cobrar.

local Catalog = {}

export type Trail = {
	id: string,
	name: string,
	blurb: string,
	price: number, -- em Aplausos; 0 = de graça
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

-- Os ids ficam como estavam (o progresso salvo usa eles); nome, frase e cor são do programa de TV.
Catalog.Trails = {
	["giz"] = {
		id = "giz",
		name = "Fita Crepe",
		blurb = "a marca no chão de quem acabou de entrar no programa",
		price = 0,
		color0 = Color3.fromRGB(255, 247, 238),
		color1 = Color3.fromRGB(186, 160, 255),
		light = 0.2,
		width = 1.2,
		order = 1,
	},
	["cobre"] = {
		id = "cobre",
		name = "Serpentina",
		blurb = "sobrou da festa de estreia",
		price = 150,
		color0 = Color3.fromRGB(255, 72, 150),
		color1 = Color3.fromRGB(255, 214, 102),
		light = 0.5,
		width = 1.3,
		order = 2,
	},
	["mare"] = {
		id = "mare",
		name = "Fumaça de Palco",
		blurb = "a máquina de fumaça ficou ligada a noite toda",
		price = 300,
		color0 = Color3.fromRGB(186, 160, 255),
		color1 = Color3.fromRGB(116, 204, 255),
		light = 0.6,
		width = 1.5,
		order = 3,
	},
	["brasa"] = {
		id = "brasa",
		name = "Holofote",
		blurb = "a luz te segue, quer você queira ou não",
		price = 550,
		color0 = Color3.fromRGB(255, 255, 255),
		color1 = Color3.fromRGB(255, 214, 102),
		light = 0.9,
		width = 1.6,
		order = 4,
	},
	["nanquim"] = {
		id = "nanquim",
		name = "Fora do Ar",
		blurb = "o chuvisco de quando o sinal cai",
		price = 900,
		color0 = Color3.fromRGB(24, 14, 38),
		color1 = Color3.fromRGB(255, 247, 238),
		light = 0,
		width = 1.6,
		order = 5,
	},
	["constelacao"] = {
		id = "constelacao",
		name = "Chuva de Confete",
		blurb = "para quem já tomou muitos lugares",
		price = 1600,
		color0 = Color3.fromRGB(255, 72, 150),
		color1 = Color3.fromRGB(104, 232, 188),
		light = 1,
		width = 1.8,
		order = 6,
	},
	["eclipse"] = {
		id = "eclipse",
		name = "Tapete Vermelho",
		blurb = "só para quem tem o Crachá VIP",
		price = 0,
		vipOnly = true,
		color0 = Color3.fromRGB(255, 56, 84),
		color1 = Color3.fromRGB(255, 192, 56),
		light = 0.8,
		width = 2,
		order = 7,
	},
} :: { [string]: Trail }

Catalog.Auras = {
	["agua"] = {
		id = "agua",
		name = "Chuvisco",
		blurb = "o brilho de quem acabou de sair do ar",
		price = 0,
		color = Color3.fromRGB(116, 228, 255),
		order = 1,
	},
	["ambar"] = {
		id = "ambar",
		name = "Luz de Camarim",
		blurb = "parece espelho, é armadilha",
		price = 200,
		color = Color3.fromRGB(255, 214, 102),
		order = 2,
	},
	["coral"] = {
		id = "coral",
		name = "Gravando",
		blurb = "o vermelho do REC piscando",
		price = 450,
		color = Color3.fromRGB(255, 56, 84),
		order = 3,
	},
	["ouro"] = {
		id = "ouro",
		name = "Algodão-Doce",
		blurb = "fofo por fora, cruel por dentro",
		price = 800,
		color = Color3.fromRGB(255, 150, 196),
		order = 4,
	},
	["carvao"] = {
		id = "carvao",
		name = "Bastidor",
		blurb = "quase invisível atrás da cortina",
		price = 1200,
		color = Color3.fromRGB(70, 56, 92),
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
	{ productId = 0, amount = 500, label = "Palmas" },
	{ productId = 0, amount = 1500, label = "Ovação" },
	{ productId = 0, amount = 4000, label = "Plateia de pé" },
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

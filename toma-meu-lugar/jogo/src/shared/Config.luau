--!strict
-- Soco no Ninho: todos os números do jogo num lugar só. Ajuste aqui depois de cada teste.

local Config = {}

Config.GameName = "SOCO NO NINHO"

-- Crescer sozinho: a Força sobe a cada segundo; o Pique sobe andando.
Config.Growth = {
	ForcePerSecond = 1,
	ForcePerPunchHit = 2, -- soco que acerta alguém, gambá ou o saco de pancada
	PiquePerStuds = 4, -- +1 de Pique a cada 4 studs andados
	BaseWalkSpeed = 16,
	MaxExtraSpeed = 22, -- velocidade máxima = 16 + 22
	PiquePerSpeed = 160, -- a cada 160 de Pique, +1 de velocidade
	SkateFactor = 1.35, -- passe Patins
	CarrySpeedFactor = 0.72, -- carregando ovo ou Treco
	TickSeconds = 1,
}

-- Nascimento: quantos segundos a cena protege o dono (ninguém bate nele) e o recém-nascido (ninguém leva), por raridade
Config.Nascer = { Cena = { 10, 11, 14, 17, 20 } }

-- Soco: voo pela diferença de Força, corpo mole por um tempo
Config.Punch = {
	Range = 6.2, -- o que a tela promete (a mira no chão)
	Folga = 1.4, -- o servidor perdoa isto a mais: no celular o outro já andou quando o pedido chega
	Trava = 0.07, -- o tranco: tudo para um instante no golpe
	ConeDot = 0.35, -- precisa estar mais ou menos na frente (cos ~70°)
	Cooldown = 0.42,
	BaseLaunch = 62, -- studs/s de voo com Forças iguais
	MinLaunch = 34,
	MaxLaunch = 175,
	LaunchUp = 0.55, -- fração para cima
	RagdollMin = 1.1,
	RagdollMax = 2.6,
	GetUpGrace = 1.2, -- depois de levantar, não leva outro soco por este tempo
	ComboWindow = 1.1, -- socos seguidos dentro disso contam como combo (3º soco é o "Cruzado")
}

Config.Eggs = {
	LaunchEvery = { 5.5, 9.5 }, -- segundos entre tiros da Chocadeira (sorteio)
	MaxOnGround = 9,
	Lifetime = 60,
	WildLifetime = 160, -- ovo que brota nas ilhas
	WildPerIsland = 5,
	WildEvery = 16,
	PickupRange = 8,
	-- raridades: peso no sorteio e segundos para chocar
	Rarities = {
		{ id = "comum", name = "Comum", weight = 7445, hatch = 25 },
		{ id = "raro", name = "Raro", weight = 2140, hatch = 90 },
		{ id = "epico", name = "Épico", weight = 400, hatch = 300 },
		{ id = "lendario", name = "Lendário", weight = 14, hatch = 1200 },
		{ id = "mitico", name = "Mítico", weight = 1, hatch = 3600 },
	},
}

Config.Nest = {
	Count = 8,
	Radius = 118, -- distância do centro do quintal
	BaseSlots = 4,
	MaxSlots = 10,
	VipSlots = 2,
	LockSeconds = 35,
	LockCooldown = 90,
	VipLockSeconds = 70,
	CollectRange = 7,
	StealRange = 7,
}

-- Ninho que sobe de nível: preço para chegar no nível 2, 3, 4…
-- (a curva inteira saiu de ferramentas-teste/economia.py: mudou preço, renda ou Feitos, rode de novo)
Config.NestLevels = { 5000, 50000, 500000, 4000000, 30000000, 200000000 }
Config.NestNames = { "Ninho de Palha", "Ninho de Chita", "Ninho de Azulejo", "Ninho de Madeira de Lei", "Ninho Junino", "Ninho Barroco", "Palácio do Ovo" }

-- Sacola: quantos ovos a mais cabem na caminhada (o primeiro vai nas mãos)
Config.Sack = { Prices = { 15000, 300000, 5000000 }, Pass = 3 }
Config.Bag = { Size = 40, PassSize = 80 }
Config.Courier = { Price = 600, Start = 2, Max = 99, Cooldown = 12, Flight = 2.6, Lotes = { ["1"] = 1, ["5"] = 5, ["10"] = 10 } :: { [string]: number } }

-- Boneco: todo avatar entra no mundo com a mesma altura, seja qual for o corpo da pessoa
Config.Avatar = { Height = 3.8, JumpHeight = 7, TrecoScale = 0.8 }

-- Feito paga, além do valor fixo, tantos segundos do que o ninho da pessoa rende. Sem isso, com o ninho
-- cheio, ficar parado virava 98% da moeda e jogar não valia nada.
Config.Feitos = { missao = 75, soco = 2, disputa = 90, ringue = 150, chefe = 240, marco = 40 } :: { [string]: number }
Config.FeitoSocoEspera = 10 -- segundos entre dois socos que pagam pela renda

-- Disputa: ovo Épico ou melhor recém-pego vira caça
Config.Dispute = { Seconds = 30, Near = 90, Shield = 2, Steal = 400, Escape = 150 }

-- Enquanto a pessoa dorme: os ovos chocam e o cofrinho junta um pouco
Config.Offline = { CoinShare = 0.25, MaxHours = 4 }

Config.Thieves = {
	MaxActive = 5,
	SpawnEvery = { 18, 34 },
	WalkSpeed = 15,
	FleeSpeed = 13,
	ForceReward = 6, -- derrubar um gambá dá Força
	CoinReward = 25,
}

Config.Rebirth = {
	BaseCost = 300000,
	CostGrowth = 5,
	MultPerRebirth = 0.5,
	MaxRebirths = 50,
}

Config.Ring = {
	Every = 300, -- segundos entre rodadas
	FirstAfter = 75, -- a primeira rodada de um servidor novo vem logo
	JoinReach = 90, -- o botão ENTRAR só vale perto do pátio (studs até a cama elástica)
	JoinSeconds = 15,
	FightSeconds = 60,
	MinFighters = 2, -- com bots completando
	Fill = 6,
	FallY = -30, -- abaixo disso (relativo ao ringue), caiu
}

-- Paleta: tinta de verdade. Cores de placa esmaltada, parede de quintal pintada e azulejo,
-- um pouco mais fundas e menos "bala de goma". Nada de turquesa neon nem rosa-chiclete.
Config.Colors = {
	Ink = Color3.fromRGB(27, 34, 48), -- texto e contorno: azul quase preto (tinta de placa)
	InkSoft = Color3.fromRGB(70, 78, 94),
	Cream = Color3.fromRGB(243, 238, 226), -- esmalte branco
	Paper = Color3.fromRGB(233, 225, 206),
	Egg = Color3.fromRGB(242, 183, 5), -- amarelo de placa de aviso: a cor do jogo
	EggDeep = Color3.fromRGB(196, 138, 0),
	Tomato = Color3.fromRGB(210, 59, 46), -- vermelho esmalte: soco, perigo
	TomatoDeep = Color3.fromRGB(158, 38, 32),
	Turquoise = Color3.fromRGB(31, 127, 134), -- verde-água de parede antiga
	TurquoiseDeep = Color3.fromRGB(20, 90, 96),
	Grass = Color3.fromRGB(60, 141, 63),
	GrassDeep = Color3.fromRGB(39, 107, 45),
	Sky = Color3.fromRGB(47, 95, 168), -- azul de placa de rua
	SkyDeep = Color3.fromRGB(31, 62, 122),
	Tile = Color3.fromRGB(181, 82, 43), -- telha
	Lilac = Color3.fromRGB(122, 85, 176),
	Pink = Color3.fromRGB(199, 91, 122),
	Gold = Color3.fromRGB(227, 162, 26),
	White = Color3.fromRGB(255, 255, 255),
	-- botão: VERDE pode, CINZA ainda não dá (e o texto sempre diz o que falta). Nenhuma tela inventa outro sinal
	Nao = Color3.fromRGB(132, 134, 138),
	-- raridades
	Comum = Color3.fromRGB(207, 200, 184),
	Raro = Color3.fromRGB(63, 127, 209),
	Epico = Color3.fromRGB(138, 85, 201),
	Lendario = Color3.fromRGB(232, 163, 23),
	Mitico = Color3.fromRGB(214, 51, 95),
}

Config.RarityColor = {
	comum = Config.Colors.Comum,
	raro = Config.Colors.Raro,
	epico = Config.Colors.Epico,
	lendario = Config.Colors.Lendario,
	mitico = Config.Colors.Mitico,
}

Config.RarityOrder = { comum = 1, raro = 2, epico = 3, lendario = 4, mitico = 5 } :: { [string]: number }

return Config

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
	MaxExtraSpeed = 26, -- velocidade máxima = 16 + 26
	PiquePerSpeed = 60, -- a cada 60 de Pique, +1 de velocidade
	CarrySpeedFactor = 0.72, -- carregando ovo ou Treco
	TickSeconds = 1,
}

-- Soco: voo pela diferença de Força, corpo mole por um tempo
Config.Punch = {
	Range = 7.5,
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
	LaunchEvery = { 2.6, 4.6 }, -- segundos entre tiros da Chocadeira (sorteio)
	MaxOnGround = 14,
	Lifetime = 60,
	WildLifetime = 160, -- ovo que brota nas ilhas
	WildPerIsland = 6,
	WildEvery = 10,
	PickupRange = 8,
	-- raridades: peso no sorteio e segundos para chocar
	Rarities = {
		{ id = "comum", name = "Comum", weight = 60, hatch = 15 },
		{ id = "raro", name = "Raro", weight = 25, hatch = 30 },
		{ id = "epico", name = "Épico", weight = 10, hatch = 45 },
		{ id = "lendario", name = "Lendário", weight = 4, hatch = 70 },
		{ id = "mitico", name = "Mítico", weight = 1, hatch = 90 },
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

Config.Thieves = {
	MaxActive = 5,
	SpawnEvery = { 18, 34 },
	WalkSpeed = 15,
	FleeSpeed = 13,
	ForceReward = 6, -- derrubar um gambá dá Força
	CoinReward = 25,
}

Config.Rebirth = {
	BaseCost = 5000,
	CostGrowth = 3,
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

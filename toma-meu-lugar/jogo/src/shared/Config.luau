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
	JoinSeconds = 15,
	FightSeconds = 60,
	MinFighters = 2, -- com bots completando
	Fill = 6,
	FallY = -30, -- abaixo disso (relativo ao ringue), caiu
}

-- Paleta do Quintal da Dona Chica: sol das duas da tarde, tudo saturado e alegre
Config.Colors = {
	Ink = Color3.fromRGB(34, 22, 46), -- contorno e texto escuro (roxo-noite, nunca preto puro)
	InkSoft = Color3.fromRGB(70, 52, 90),
	Cream = Color3.fromRGB(255, 248, 234),
	Paper = Color3.fromRGB(255, 240, 210),
	Egg = Color3.fromRGB(255, 213, 74), -- amarelo-gema: a cor do jogo
	EggDeep = Color3.fromRGB(240, 156, 34),
	Tomato = Color3.fromRGB(255, 84, 70), -- soco, perigo, impacto
	TomatoDeep = Color3.fromRGB(196, 44, 52),
	Turquoise = Color3.fromRGB(46, 214, 196), -- a Chocadeira, botões principais
	TurquoiseDeep = Color3.fromRGB(18, 140, 150),
	Grass = Color3.fromRGB(110, 214, 82),
	GrassDeep = Color3.fromRGB(56, 156, 64),
	Sky = Color3.fromRGB(92, 190, 255),
	SkyDeep = Color3.fromRGB(44, 120, 222),
	Tile = Color3.fromRGB(232, 120, 72), -- telha
	Lilac = Color3.fromRGB(170, 120, 255), -- épico
	Pink = Color3.fromRGB(255, 120, 190),
	Gold = Color3.fromRGB(255, 196, 40),
	White = Color3.fromRGB(255, 255, 255),
	-- raridades
	Comum = Color3.fromRGB(230, 226, 214),
	Raro = Color3.fromRGB(64, 170, 255),
	Epico = Color3.fromRGB(176, 96, 255),
	Lendario = Color3.fromRGB(255, 186, 30),
	Mitico = Color3.fromRGB(255, 64, 120),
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

--!strict
-- Números do jogo num lugar só, para ajustar depois de cada teste sem caçar valores no código.

local Config = {}

Config.Round = {
	MinPlayers = 1,
	IntermissionSeconds = 12,
	CountdownSeconds = 4,
	RunSeconds = 150,
	ResultsSeconds = 8,
	MaxWinners = 3,
	TargetRunners = 6, -- bots completam até este número de corredores
}

Config.Course = {
	BaseY = 100,
	KillY = 70, -- abaixo disso, o corredor caiu
	PathWidth = 16,
}

Config.Trap = {
	TelegraphSeconds = 0.55, -- aviso antes de qualquer armadilha agir: dá chance de reagir
	CooldownSeconds = 3.5, -- cada armadilha
	EcoCooldownSeconds = 1.2, -- cada Eco
	AutoFireIdleSeconds = 6, -- sem Eco por perto, o observatório age sozinho
	AutoFireChance = 0.35,
	CreditWindowSeconds = 4, -- até quanto tempo depois do golpe a queda conta para o Eco
}

Config.Colors = {
	Amber = Color3.fromRGB(242, 165, 65),
	AmberDeep = Color3.fromRGB(196, 112, 34),
	Teal = Color3.fromRGB(46, 196, 182),
	TealDeep = Color3.fromRGB(18, 110, 112),
	Ink = Color3.fromRGB(27, 36, 48),
	Cream = Color3.fromRGB(255, 244, 223),
	Stone = Color3.fromRGB(214, 196, 170),
	StoneDark = Color3.fromRGB(122, 104, 92),
	Brass = Color3.fromRGB(201, 150, 72),
	Danger = Color3.fromRGB(255, 77, 58),
	Eco = Color3.fromRGB(120, 255, 236),
}

return Config

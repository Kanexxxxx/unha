--!strict
-- Números do jogo num lugar só, para ajustar depois de cada teste sem caçar valores no código.

local Config = {}

Config.Round = {
	MinPlayers = 1,
	IntermissionSeconds = 12,
	CountdownSeconds = 4,
	RunSeconds = 210,
	ResultsSeconds = 8,
	MaxWinners = 3,
	TargetRunners = 6, -- bots completam até este número de corredores
}

Config.Course = {
	BaseY = 100,
	KillY = 70, -- abaixo disso, o corredor caiu
	OutX = 30, -- além disso para os lados, o corredor foi parar na plateia ou no cenário
	OutZ0 = -24, -- atrás da largada
	OutZ1 = 712, -- depois do palco final
	PathWidth = 16,
}

Config.Trap = {
	TelegraphSeconds = 0.55, -- aviso antes de qualquer armadilha agir: dá chance de reagir
	CooldownSeconds = 3.5, -- cada armadilha
	EcoCooldownSeconds = 1.2, -- cada Eco
	AutoFireIdleSeconds = 6, -- sem Eco por perto, o programa age sozinho
	-- o programa sozinho: tudo sorteado dentro destas faixas
	AutoGapMin = 0.8, -- espera entre uma tentativa e outra
	AutoGapMax = 4.5,
	AutoBurstChance = 0.22, -- chance de tentar de novo quase em seguida
	AutoTelegraphMin = 0.35, -- aviso mais curto
	AutoTelegraphMax = 1.0, -- aviso mais longo
	AutoCooldownMin = 0.8,
	AutoCooldownMax = 2.6,
	AutoFeintChance = 0.25, -- acende e desiste
	CreditWindowSeconds = 4, -- até quanto tempo depois do golpe a queda conta para o Eco
}

-- Paleta do programa (pastel de auditório à noite). Os nomes antigos continuam valendo
-- e apontam para as cores novas, para não espalhar troca de nome pelo código.
Config.Colors = {
	Night = Color3.fromRGB(24, 14, 38),
	Velvet = Color3.fromRGB(58, 26, 78),
	Pink = Color3.fromRGB(255, 150, 196),
	HotPink = Color3.fromRGB(255, 72, 150),
	Mint = Color3.fromRGB(104, 232, 188),
	Butter = Color3.fromRGB(255, 214, 102),
	Lilac = Color3.fromRGB(186, 160, 255),
	Sky = Color3.fromRGB(116, 204, 255),
	Gold = Color3.fromRGB(255, 192, 56),
	-- nomes antigos
	Amber = Color3.fromRGB(255, 192, 56),
	AmberDeep = Color3.fromRGB(214, 132, 30),
	Teal = Color3.fromRGB(104, 232, 188),
	TealDeep = Color3.fromRGB(28, 128, 112),
	Ink = Color3.fromRGB(24, 14, 38),
	Cream = Color3.fromRGB(255, 247, 238),
	Stone = Color3.fromRGB(186, 160, 255),
	StoneDark = Color3.fromRGB(96, 76, 140),
	Brass = Color3.fromRGB(255, 72, 150),
	Danger = Color3.fromRGB(255, 56, 84),
	Eco = Color3.fromRGB(116, 228, 255),
}

return Config

--!strict
-- Formatos que cruzam a fronteira cliente/servidor ou o salvamento.

export type Role = "lobby" | "runner" | "eco" | "finished"

export type RoundState = "waiting" | "intermission" | "countdown" | "running" | "results"

-- Progresso salvo de cada jogador. Só tipos que viram JSON.
export type Profile = {
	version: number,
	faiscas: number, -- moeda do jogo
	xp: number,
	wins: number,
	takes: number, -- lugares tomados (Eco que derrubou e voltou)
	knocks: number, -- quedas causadas como Eco
	rounds: number,
	bestTime: number, -- segundos; 0 = nunca terminou
	owned: { [string]: boolean },
	equippedTrail: string,
	equippedAura: string,
	dailyStreak: number,
	dailyLastDay: number, -- dia UTC (os.time() // 86400) do último prêmio
	tutorialDone: boolean,
	receipts: { string }, -- últimas compras em Robux já entregues (evita entregar duas vezes)
}

-- O que o cliente recebe: o perfil mais o que é calculado no servidor.
export type ProfileView = {
	faiscas: number,
	xp: number,
	level: number,
	xpInLevel: number,
	xpForNext: number,
	wins: number,
	takes: number,
	knocks: number,
	rounds: number,
	bestTime: number,
	owned: { [string]: boolean },
	equippedTrail: string,
	equippedAura: string,
	dailyStreak: number,
	dailyReady: boolean,
	dailyNextReward: number,
	tutorialDone: boolean,
	vip: boolean,
}

export type ResultEntry = {
	name: string,
	place: number, -- 1..3 = pódio, 0 = não chegou
	bot: boolean,
	userId: number, -- 0 = bot
	takes: number,
	time: number,
}

return {}

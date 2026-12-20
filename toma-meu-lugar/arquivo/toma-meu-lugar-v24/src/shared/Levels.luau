--!strict
-- Curva de nível: os primeiros níveis vêm rápido (a pessoa sente progresso na primeira partida),
-- depois cada nível pede um pouco mais. Mesma conta nos dois lados; o servidor manda.

local Levels = {}

function Levels.xpFor(level: number): number
	-- XP para sair de `level` e ir para o próximo
	return math.floor(80 + (level - 1) * 40 + (level - 1) ^ 1.6 * 6)
end

function Levels.fromXp(totalXp: number): (number, number, number)
	local level = 1
	local remaining = math.max(0, totalXp)
	while remaining >= Levels.xpFor(level) and level < 999 do
		remaining -= Levels.xpFor(level)
		level += 1
	end
	return level, remaining, Levels.xpFor(level)
end

-- Prêmio do diário, dia 1 a 7 da sequência (o 7º repete enquanto a sequência durar)
Levels.DailyRewards = { 40, 60, 80, 110, 140, 180, 260 }

function Levels.dailyReward(streak: number): number
	local i = math.clamp(streak, 1, #Levels.DailyRewards)
	return Levels.DailyRewards[i]
end

return Levels

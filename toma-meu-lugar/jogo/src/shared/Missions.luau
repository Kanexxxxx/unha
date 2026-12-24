--!strict
-- Quadro de missões: sempre 3 na tela. Cumpriu, recebe e entra outra no lugar (com meta maior
-- conforme o número de renascimentos).

export type Stat = "hatch" | "steal" | "gamba" | "hit" | "collect" | "ring" | "king" | "pique" | "rare" | "mexe" | "favor"

export type Template = { id: string, stat: Stat, text: string, goal: number, reward: number, force: number }

local Missions = {}

Missions.Pool = {
	{ id = "chocar3", stat = "hatch", text = "Choque %d ovos", goal = 3, reward = 150, force = 40 },
	{ id = "chocar8", stat = "hatch", text = "Choque %d ovos", goal = 8, reward = 500, force = 120 },
	{ id = "gamba5", stat = "gamba", text = "Derrube %d gambás ladrões", goal = 5, reward = 220, force = 80 },
	{ id = "soco25", stat = "hit", text = "Acerte %d socos em qualquer coisa", goal = 25, reward = 180, force = 60 },
	{ id = "roubo1", stat = "steal", text = "Roube %d coisa de outro ninho", goal = 1, reward = 300, force = 100 },
	{ id = "roubo3", stat = "steal", text = "Roube %d coisas de outros ninhos", goal = 3, reward = 900, force = 250 },
	{ id = "cofre", stat = "collect", text = "Junte %d moedas no cofrinho", goal = 1000, reward = 250, force = 50 },
	{ id = "ringue", stat = "ring", text = "Fique de pé até o fim de %d ringue", goal = 1, reward = 600, force = 200 },
	{ id = "rei", stat = "king", text = "Vença %d Rei da Bacia", goal = 1, reward = 1200, force = 300 },
	{ id = "pique", stat = "pique", text = "Ganhe %d de Pique correndo", goal = 400, reward = 160, force = 40 },
	{ id = "mexe6", stat = "mexe", text = "Faça %d coisas do mundo soltarem prêmio", goal = 6, reward = 170, force = 50 },
	{ id = "favor2", stat = "favor", text = "Faça %d favores para quem mora no mapa", goal = 2, reward = 320, force = 90 },
	{ id = "raro", stat = "rare", text = "Choque %d ovo Raro ou melhor", goal = 1, reward = 350, force = 90 },
} :: { Template }

local byId: { [string]: Template } = {}
for _, t in Missions.Pool do
	byId[t.id] = t
end
function Missions.get(id: string): Template?
	return byId[id]
end

-- meta cresce com renascimentos (o prêmio também)
function Missions.scale(rebirths: number): number
	return 1 + rebirths * 0.6
end

function Missions.describe(t: Template, goal: number): string
	return string.format(t.text, goal)
end

return Missions

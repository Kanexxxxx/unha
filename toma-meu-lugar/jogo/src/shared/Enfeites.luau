--!strict
-- O que dá para pôr nos bichos e em você: acessórios, auras e nomes. O desenho dos acessórios fica em
-- server/World/AcessorioModels; o das auras, em client/Controllers/Aura.
-- `moeda` = preço em moedas; `robux` só aparece na loja (id 0 = "em breve").

export type Acessorio = { id: string, name: string, moeda: number, line: string, feito: string? } -- `feito`: não se compra, se ganha
export type Aura = { id: string, name: string, moeda: number, aura: string, forma: string, cor: Color3, cor2: Color3, line: string }

local rgb = Color3.fromRGB
local Enfeites = {}

Enfeites.Acessorios = {
	{ id = "palha", name = "Chapéu de palha", moeda = 1500, line = "De vô. Já espantou sol, chuva e marimbondo." },
	{ id = "laco", name = "Laço de chita", moeda = 2200, line = "Chita de florão. Bicho nenhum fica sério com ele." },
	{ id = "bone", name = "Boné de aba reta", moeda = 4000, line = "Aba reta, adesivo na aba e zero paciência." },
	{ id = "oculos", name = "Óculos de feira", moeda = 7500, line = "Três por dez na feira. Proteção: nenhuma. Estilo: todo." },
	{ id = "panela", name = "Panela na cabeça", moeda = 14000, line = "Boa para granizo e para soco de vizinho." },
	{ id = "flor", name = "Flor de ipê", moeda = 26000, line = "Caiu do ipê e resolveu ficar." },
	{ id = "antena", name = "Antena de palha de aço", moeda = 60000, line = "Pega três canais e uma rádio de Goiás." },
	{ id = "cangaceiro", name = "Chapéu de cangaceiro", moeda = 150000, line = "Estrela, moeda e costura. Impõe respeito até em pato." },
	{ id = "coroa", name = "Coroa de tampinha", moeda = 600000, line = "Doze tampinhas e um reino inteiro." },
	{ id = "caixa", name = "Caixa de mudança", moeda = 0, line = "Este lado para cima. Mais ou menos.", feito = "Vença o Bicho-Papelão" },
} :: { Acessorio }

Enfeites.Auras = {
	{ id = "varal", name = "Bolha de sabão", moeda = 9000, aura = "sabao", forma = "bolha", cor = rgb(190, 235, 255), cor2 = rgb(255, 190, 235), line = "Sobe, brilha e estoura." },
	{ id = "ipe", name = "Chuva de ipê", moeda = 24000, aura = "ipe", forma = "folha", cor = rgb(255, 214, 40), cor2 = rgb(240, 130, 190), line = "Pétala amarela que não acaba." },
	{ id = "junina", name = "Fogueira junina", moeda = 70000, aura = "fogo", forma = "brasa", cor = rgb(255, 140, 40), cor2 = rgb(255, 230, 120), line = "Brasa que sobe e não queima." },
	{ id = "serenata", name = "Serenata", moeda = 160000, aura = "pauta", forma = "nota", cor = rgb(120, 200, 255), cor2 = rgb(200, 150, 255), line = "Notas dançando em volta." },
	{ id = "gambiarra", name = "Gambiarra", moeda = 450000, aura = "raio", forma = "raio", cor = rgb(255, 232, 90), cor2 = rgb(90, 220, 255), line = "Faísca de fio desencapado." },
	{ id = "geada", name = "Geada", moeda = 1200000, aura = "gelo", forma = "floco", cor = rgb(200, 240, 255), cor2 = rgb(255, 255, 255), line = "O chão esbranquiça por onde passa." },
	{ id = "ceu", name = "Céu de São João", moeda = 4000000, aura = "noite", forma = "estrela", cor = rgb(255, 214, 90), cor2 = rgb(255, 90, 130), line = "Estrela, balão e saudade." },
} :: { Aura }

local ac: { [string]: Acessorio } = {}
for _, a in Enfeites.Acessorios do
	ac[a.id] = a
end
local au: { [string]: Aura } = {}
for _, a in Enfeites.Auras do
	au[a.id] = a
end
function Enfeites.acessorio(id: string): Acessorio?
	return ac[id]
end
function Enfeites.aura(id: string): Aura?
	return au[id]
end

Enfeites.NOME_MAX = 16

return Enfeites

--!strict
-- Fama: o número que põe a sua cara na parede de retratos da Dona Chica.
--   MUNDO e BRASIL  soma tudo que você já fez (bicho achado vale mais quanto mais raro; repetido vale um pouquinho)
--   CADA LUGAR      conta só o que você fez ALI nesta semana. Segunda-feira zera e quem ficou na frente ganha fichas
-- Não existe ponto de fama à venda: ele vem de chocar, completar página, ganhar na bacia e interceptar.

local Trecos = require(script.Parent.Trecos)

local Fama = {}

Fama.PONTOS = { comum = 1, raro = 4, epico = 20, lendario = 120, mitico = 700 } :: { [string]: number }
Fama.PAGINA = 40
Fama.BACIA = 8
Fama.INTERCEPTA = 5
Fama.PREMIO = { 12, 8, 5 } -- fichas para o 1º, o 2º e o 3º de cada lugar
Fama.LINHAS = 10

export type Lugar = { id: string, nome: string, manda: string, conta: string }
-- a ordem é a mesma dos panos em Arte.rk_panos
Fama.Lugares = {
	{ id = "mundo", nome = "O MUNDO TODO", manda = "XODÓ DO MUNDO", conta = "soma de tudo que já fez" },
	{ id = "brasil", nome = "BRASIL", manda = "XODÓ DO BRASIL", conta = "soma de tudo que já fez" },
	{ id = "quintal", nome = "QUINTAL", manda = "MANDA NO QUINTAL", conta = "fama feita nesta semana" },
	{ id = "feira", nome = "FEIRA", manda = "MANDA NA FEIRA", conta = "fama feita nesta semana" },
	{ id = "mata", nome = "MATA", manda = "MANDA NA MATA", conta = "fama feita nesta semana" },
	{ id = "igarape", nome = "IGARAPÉ", manda = "MANDA NO IGARAPÉ", conta = "fama feita nesta semana" },
	{ id = "serra", nome = "SERRA", manda = "MANDA NA SERRA", conta = "fama feita nesta semana" },
	{ id = "freezer", nome = "FREEZER", manda = "MANDA NO FREEZER", conta = "fama feita nesta semana" },
	{ id = "panelao", nome = "PANELÃO", manda = "MANDA NO PANELÃO", conta = "fama feita nesta semana" },
	{ id = "sertao", nome = "SERTÃO", manda = "MANDA NO SERTÃO", conta = "fama feita nesta semana" },
	{ id = "milharal", nome = "MILHARAL", manda = "MANDA NO MILHARAL", conta = "fama feita nesta semana" },
} :: { Lugar }

local indice: { [string]: number } = {}
for i, l in Fama.Lugares do
	indice[l.id] = i
end
function Fama.get(id: string): Lugar?
	local i = indice[id]
	return if i then Fama.Lugares[i] else nil
end
-- é um lugar do mapa (com placar da semana)?
function Fama.semanal(id: string): boolean
	return (indice[id] or 0) > 2
end
-- recorte do pano na folha pintada
function Fama.recorte(id: string): (Vector2, Vector2)
	local i = (indice[id] or 1) - 1
	return Vector2.new(i % 4 * 256, i // 4 * 320), Vector2.new(256, 320)
end

function Fama.total(album: { [string]: number }, paginas: { [string]: boolean }, stats: { [string]: number }): number
	local soma = 0
	for id, n in album do
		local def = Trecos.get(id)
		if def and n > 0 then
			soma += (Fama.PONTOS[def.rarity] or 1) * (1 + math.min(n - 1, 20) * 0.1)
		end
	end
	for _, feita in paginas do
		if feita then
			soma += Fama.PAGINA
		end
	end
	soma += (stats.kings or 0) * Fama.BACIA + (stats.intercepts or 0) * Fama.INTERCEPTA
	return math.floor(soma)
end

-- semana número tal: vira na segunda-feira, meia-noite de Brasília
local ZERO = 4 * 86400 + 3 * 3600
function Fama.semana(agora: number): number
	return (agora - ZERO) // 604800
end
function Fama.falta(agora: number): number -- segundos até virar
	return 604800 - (agora - ZERO) % 604800
end

return Fama

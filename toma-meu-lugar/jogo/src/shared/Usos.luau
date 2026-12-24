--!strict
-- Para que serve cada achado do mundo. O que se acha vai para a cesta e fica guardado até a pessoa querer usar.
-- O servidor faz acontecer (server/Systems/Usos); o cliente desenha (client/Controllers/Usos) e mostra na Cesta.
-- Comprado e achado são contas separadas: comprado serve para usar, mas morador nenhum aceita. Assim ficha da
-- quermesse continua saindo só de quem joga.

export type Uso = {
	id: string,
	verbo: string, -- o que o botão diz
	faz: string, -- explicação de uma frase
	segundos: number?, -- quanto dura
	onde: string, -- de que coisa do mundo ele cai
	espera: number, -- até poder usar outro igual
}
export type Cesta = { key: string, nome: string, frase: string, robux: number, productId: number, arte: string, cor: Color3, leva: { [string]: number } }

local rgb = Color3.fromRGB
local Usos = {}

Usos.List = {
	{ id = "banana", verbo = "JOGAR A CASCA", faz = "Deixa uma casca no chão. Quem vier atrás escorrega e solta o ovo, gente ou gambá.", segundos = 45, onde = "nas bananeiras da Feira", espera = 6 },
	{ id = "manga", verbo = "CHUPAR A MANGA", faz = "O cofrinho do seu ninho se esvazia no seu bolso, de qualquer lugar do mapa.", onde = "nas mangueiras e bancas da Feira", espera = 20 },
	{ id = "abacaxi", verbo = "VESTIR A COROA", faz = "Os próximos 2 socos que te derem espetam: quem voa é quem bateu.", segundos = 60, onde = "no abacaxizão e nos caixotes da Feira", espera = 45 },
	{ id = "garapa", verbo = "BEBER", faz = "Perna ligeira por 25 segundos.", segundos = 25, onde = "na máquina de garapa da Feira", espera = 10 },
	{ id = "feijao", verbo = "PLANTAR", faz = "Um pé de feijão brota embaixo de você, te joga lá no alto e você desce planando.", segundos = 5, onde = "nos sacos da Feira e no feijãozão do Panelão", espera = 15 },
	{ id = "cogumelo", verbo = "FINCAR NO CHÃO", faz = "Vira cama elástica por 45 segundos. Serve para quem quiser pular.", segundos = 45, onde = "nos troncos com cogumelo da Mata", espera = 15 },
	{ id = "acai", verbo = "TOMAR", faz = "Seus próximos 3 socos saem roxos e jogam bem mais longe.", segundos = 60, onde = "nos açaizeiros do Igarapé", espera = 30 },
	{ id = "pinhao", verbo = "ATIRAR", faz = "Acerta o gambá mais perto, mesmo longe. Ele larga o que estiver levando.", onde = "nas araucárias da Serra", espera = 8 },
	{ id = "lasca", verbo = "OLHAR POR ELA", faz = "Todos os ovos caídos aparecem no mapinha por 40 segundos.", segundos = 40, onde = "nos cristais da Serra e do Freezer", espera = 40 },
	{ id = "sempreviva", verbo = "PRENDER NA MÃO", faz = "No próximo tombo você não solta o ovo nem a sacola. Espera até 3 minutos.", segundos = 180, onde = "no campo da Serra", espera = 30 },
	{ id = "ipe", verbo = "ENFEITAR O NINHO", faz = "Seu ninho floresce e rende o dobro por 1 minuto.", segundos = 60, onde = "nos ipês do Igarapé e da Serra", espera = 60 },
	{ id = "palito", verbo = "TROCAR POR PICOLÉ", faz = "+8 de Pique na hora: você corre mais para sempre.", onde = "nos picolezões do Freezer", espera = 10 },
	{ id = "ervilha", verbo = "ESTOURAR A VAGEM", faz = "Empurra para longe todo mundo que estiver colado em você.", onde = "nas ervilhas congeladas do Freezer", espera = 20 },
	{ id = "dente", verbo = "PENDURAR", faz = "Gambá nenhum mexe no seu ninho por 1 minuto.", segundos = 60, onde = "nas cabeças de alho do Panelão", espera = 30 },
	{ id = "cebola", verbo = "DESCASCAR", faz = "Todo mundo em volta chora e fica mais lento por 7 segundos. Você não.", segundos = 7, onde = "nas cebolas do Panelão", espera = 25 },
	{ id = "pimenta", verbo = "MORDER", faz = "Fogo pela boca e a corrida mais rápida do quintal por 8 segundos.", segundos = 8, onde = "nas pimenteiras do Panelão", espera = 15 },
	{ id = "figo", verbo = "PÔR NO NINHO", faz = "O calor do sertão adianta 45 segundos de cada ovo do seu ninho.", onde = "nas palmas do Sertão", espera = 30 },
	{ id = "caco", verbo = "EMPERRAR O PORTÃO", faz = "Fecha seu ninho agora, mesmo com o cadeado recarregando.", onde = "nos potes de barro do Sertão", espera = 60 },
	{ id = "semente", verbo = "VIRAR ABÓBORA", faz = "Você se esconde dentro de uma abóbora por 14 segundos. Ninguém consegue te socar.", segundos = 14, onde = "nas abóboras do Milharal", espera = 45 },
	{ id = "pipoca", verbo = "ESPALHAR", faz = "Isca: os gambás largam tudo para vir comer aqui por 25 segundos.", segundos = 25, onde = "no milho do Milharal e no fogãozinho do Panelão", espera = 30 },
	{ id = "agulha", verbo = "SOLTAR A LINHA", faz = "A linha vermelha aponta para o ovo mais raro caído no mundo.", onde = "nos fardos de feno do Milharal, com muita sorte", espera = 10 },
} :: { Uso }

local porId: { [string]: Uso } = {}
local lugar: { [string]: number } = {}
for i, u in Usos.List do
	porId[u.id] = u
	lugar[u.id] = i - 1
end
function Usos.get(id: string): Uso?
	return porId[id]
end

-- recorte do achado na folha de retratos (5 por linha, 204 px)
function Usos.recorte(id: string): (Vector2, Vector2)
	local i = lugar[id] or 0
	return Vector2.new(i % 5 * 204, math.floor(i / 5) * 204), Vector2.new(204, 204)
end

-- à venda por Robux: sem sorteio, o que está na cesta é o que chega. productId 0 = ainda não criado.
Usos.PUNHADO = 5
Usos.Punhado = { key = "punhado", robux = 19, productId = 0 } -- 5 do achado que a pessoa escolher
Usos.Cestas = {
	{ key = "cesta_corre", nome = "Cesta de Quem Tem Pressa", frase = "Para ir longe e voltar antes de todo mundo.", robux = 49, productId = 0, arte = "ce_corre", cor = rgb(232, 67, 46), leva = { pimenta = 5, garapa = 5, feijao = 4, cogumelo = 4 } },
	{ key = "cesta_dono", nome = "Cesta do Dono do Ninho", frase = "Portão fechado, ovo adiantado e cofrinho cheio.", robux = 59, productId = 0, arte = "ce_dono", cor = rgb(47, 125, 90), leva = { caco = 4, dente = 4, figo = 4, ipe = 4, manga = 4 } },
	{ key = "cesta_briga", nome = "Cesta da Encrenca", frase = "Casca no chão, espinho no soco e muita cebola.", robux = 59, productId = 0, arte = "ce_briga", cor = rgb(92, 58, 156), leva = { banana = 5, abacaxi = 4, acai = 4, ervilha = 4, cebola = 3 } },
	{ key = "cesta_feira", nome = "A Feira Inteira", frase = "Três de cada um dos 21 achados do mundo.", robux = 149, productId = 0, arte = "ce_feira", cor = rgb(217, 162, 28), leva = {} },
} :: { Cesta }
for _, u in Usos.List do
	Usos.Cestas[4].leva[u.id] = 3
end

return Usos

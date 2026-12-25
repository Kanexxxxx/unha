--!strict
-- Formatos que cruzam a fronteira cliente/servidor ou o salvamento.

-- Uma vaga do ninho: vazia, um ovo chocando ou um Treco rendendo
export type SlotSave = {
	kind: string, -- "egg" | "treco"
	id: string, -- id do ovo (shared/Ovos) ou id do Treco
	left: number, -- segundos que faltam para chocar (ovo); 0 para Treco
}

export type MissionSave = { id: string, progress: number, goal: number, reward: number, force: number }

-- Progresso salvo de cada jogador. Só tipos que viram JSON.
-- fama feita em cada lugar nesta semana; `velha` é a semana que acabou e ainda não teve o prêmio conferido
export type Semana = { n: number, pontos: { [string]: number }, velhaN: number, velha: { [string]: number } }
export type PremioSave = { kind: string, n: number, egg: string? }

export type Profile = {
	version: number,
	coins: number,
	force: number,
	pique: number,
	rebirths: number,
	nest: { [string]: SlotSave }, -- chave = número da vaga em texto ("1".."10"); vaga vazia não aparece
	glove: string,
	shoe: string,
	owned: { [string]: boolean }, -- luvas e tênis comprados
	album: { [string]: number }, -- Trecos já chocados (quantas vezes)
	paginas: { [string]: boolean }, -- páginas do álbum já completadas
	semana: Semana,
	missions: { MissionSave },
	stats: { [string]: number },
	dailyStreak: number,
	dailyLastDay: number,
	tutorialDone: boolean,
	receipts: { string },
	islands: { [string]: boolean }, -- luvas de mola já liberadas
	doors: { [string]: boolean }, -- portas que já acordaram
	mate: string, -- Treco que anda com a pessoa ("" = ninguém)
	porao: { dia: number, abertas: { string }, ovo: boolean }, -- canastras abertas no dia
	fichas: number, -- fichas da quermesse: só se ganha jogando
	bag: { SlotSave }, -- mochila: ovos e Trecos fora do ninho
	depois: { SlotSave }, -- guardado: não coube, ou esta versão ainda não conhece
	nestLevel: number, -- nível do ninho (mais vagas e outra cara)
	sack: number, -- nível da sacola: quantos ovos a mais cabem na caminhada
	pets: { [string]: PetSave }, -- nome, acessório e aura de cada bicho seu
	aura: string, -- aura do seu boneco ("" = nenhuma)
	achados: { [string]: number },
	cesta: { [string]: number }, -- achados comprados: servem para usar, não para trocar
	escolha: string, -- achado escolhido na última compra de punhado
	moradores: { [string]: number }, -- favores feitos a cada morador
	marcos: { [string]: number }, -- quando cada marco do mapa pagou pela última vez
	pendente: { PremioSave }, -- prêmio sorteado que a roleta ainda está mostrando
	gratis: { [string]: number }, -- hora (os.time do servidor) do último giro de graça em cada roda
	correio: number, -- pombos-correio: mandam o que você carrega direto para casa
	seen: number, -- última vez no jogo (os.time): os ovos continuam chocando enquanto você dorme
}

export type PetSave = { nome: string, acess: string, aura: string }

-- O que o cliente recebe do próprio perfil
export type ProfileView = {
	coins: number,
	force: number,
	pique: number,
	rebirths: number,
	rebirthCost: number,
	mult: number, -- multiplicador total de Força
	piqueMult: number,
	slotCount: number,
	glove: string,
	shoe: string,
	owned: { [string]: boolean },
	album: { [string]: number },
	paginas: { [string]: boolean },
	semana: Semana,
	missions: { MissionSave },
	stats: { [string]: number },
	dailyStreak: number,
	dailyReady: boolean,
	dailyNext: number?, -- o dia da sequência que abre agora (quebrou, volta para 1)
	dailyNextReward: number,
	tutorialDone: boolean,
	passes: { [string]: boolean },
	islands: { [string]: boolean },
	doors: { [string]: boolean },
	mate: string,
	fichas: number,
	gratis: { [string]: number },
	bag: { SlotSave },
	bagSize: number,
	nestLevel: number,
	nestCost: number, -- 0 = já está no máximo
	sack: number,
	sackCost: number,
	carryMax: number,
	pets: { [string]: PetSave },
	aura: string,
	correio: number,
	moradores: { [string]: number },
	marcos: { [string]: number },
	achados: { [string]: number }, -- o que o mundo soltou e você pegou
	cesta: { [string]: number },
	nestIndex: number, -- qual ninho do quintal é seu (0 = nenhum)
}

return {}

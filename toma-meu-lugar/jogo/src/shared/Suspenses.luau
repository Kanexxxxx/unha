--!strict
-- O que se ouve no escuro antes de um lendário ou mítico aparecer: três frases só dele e o jeito só dele de abrir a cena
-- (client/Lib/Abertura). Frase curta, falada, sem entregar o nome: quem descobre primeiro é a pessoa.

export type Suspense = { abre: string, frases: { string } }
local S: { [string]: Suspense } = {
	saci = { abre = "redemoinho", frases = { "Deram nó na cortina.", "Sumiu um chinelo. Só um pé.", "Olha o vento." } },
	boto = { abre = "chapeu", frases = { "Noite de festa na beira do rio.", "Chegou um moço de chapéu.", "Ele não tira o chapéu." } },
	caixadagua = { abre = "enchente", frases = { "Pinga.", "Pinga mais.", "Fecha o registro!" } },
	feijoada = { abre = "vapor", frases = { "Tem uma panela no escuro.", "Ninguém acendeu o fogo.", "Ela ferveu sozinha." } },
	potefeijao = { abre = "tampa", frases = { "Está escrito sorvete.", "Você acreditou.", "De novo." } },
	sanfona = { abre = "fole", frases = { "Puxaram o ar da sala.", "Seguraram.", "Agora dança." } },
	rasgamortalha = { abre = "pano", frases = { "Não olhe para o telhado.", "Ouviu? Pano rasgando.", "Ela já viu você." } },
	oncapreta = { abre = "olho", frases = { "As estrelas foram apagando.", "Uma por uma.", "Duas ficaram olhando." } },
	lobisomem = { abre = "calendario", frases = { "Ele é contador. Muito calmo.", "Segunda, terça, quarta, quinta…", "Que dia é hoje?" } },
	lua = { abre = "mordida", frases = { "Hoje não tem lua no céu.", "Alguém pôs na brasa.", "Que cheiro de queijo." } },
	nuvem = { abre = "chuva", frases = { "Uma gota.", "Outra gota.", "Ih. Vai chorar." } },
	curupira = { abre = "folhas", frases = { "As pegadas vão para lá.", "Quem pisou veio de lá.", "Atrás de você." } },
	galotempo = { abre = "raio", frases = { "O vento parou de repente.", "O cata-vento apontou para cá.", "Segura o telhado." } },
	cabriola = { abre = "porta", frases = { "Toc, toc, toc.", "“Abre, filhinho. É a mamãe.”", "A mamãe está do seu lado." } },
	arraia = { abre = "colcha", frases = { "Apagaram a fogueira do arraial.", "As lanterninhas acenderam sozinhas.", "Um pedaço do céu mexeu." } },
	boifitas = { abre = "fitas", frases = { "Matraca batendo na rua vazia.", "As fitas mexeram. Não tem vento.", "Levanta, meu boi." } },
	mula = { abre = "fogo", frases = { "Cheiro de cana queimada.", "Um galope, e cavalo nenhum.", "A noite clareou." } },
	boitata = { abre = "cinema", frases = { "Apagaram a luz da sala.", "Tem alguém na última fila.", "Ele também tem medo do escuro." } },
	mapinguari = { abre = "garra", frases = { "A mata ficou quieta.", "Um olho. Só um.", "A boca não fica no rosto." } },
	teju = { abre = "gruta", frases = { "Tem luz no fundo da caverna.", "Dois olhos. Quatro. Quatorze.", "Ele só quer um pouco de mel." } },
	boiuna = { abre = "mare", frases = { "Tem um barco no meio do rio.", "O barco piscou.", "Não é barco." } },
}
local Suspenses = {}
function Suspenses.get(id: string): Suspense?
	return S[id]
end
return Suspenses

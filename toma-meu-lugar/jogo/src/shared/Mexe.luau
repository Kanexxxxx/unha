--!strict
-- O mundo reage: o que cada coisa do mapa faz quando você mexe nela e o que ela solta.
-- O servidor lê `golpes`, `espera`, `solta` e `chance`; o cliente lê `ato` (a animação), `grito` e `som`.
-- Coisa que não está aqui só treme (nem tudo precisa dar prêmio).

export type Achado = {
	nome: string,
	cor: Color3,
	moedas: number,
	forca: number?,
	ficha: boolean?, -- dá 1 ficha da quermesse
	efeito: string?, -- pimenta | garapa | cebola | alho
	segundos: number?,
	molde: string?, -- malha, quando não é "ach_<id>"
}
export type Coisa = {
	ato: string,
	golpes: number, -- socos até soltar
	espera: number, -- segundos até encher de novo
	solta: string?,
	n: number?, -- quantos caem
	chance: number?, -- 0 a 1; sem isto, sempre
	azar: string?, -- o que aparece quando não veio
	moedas: number?, -- troco que vem junto
	some: boolean?, -- desaparece e brota de novo
	anda: number?, -- quantos passos o soco empurra
	grito: string,
	som: string,
	falas: { string }?,
}

local rgb = Color3.fromRGB
local Mexe = {}

Mexe.Achados = {
	banana = { nome = "Penca de banana", cor = rgb(255, 210, 60), moedas = 5 },
	manga = { nome = "Manga madura", cor = rgb(255, 160, 50), moedas = 5, molde = "ilha_manga" },
	abacaxi = { nome = "Abacaxi invocado", cor = rgb(242, 169, 44), moedas = 8 },
	garapa = { nome = "Garapa gelada", cor = rgb(169, 194, 60), moedas = 3, efeito = "garapa", segundos = 20 },
	feijao = { nome = "Feijão brotado", cor = rgb(150, 60, 44), moedas = 6 },
	cogumelo = { nome = "Cogumelo pintado", cor = rgb(226, 64, 47), moedas = 7 },
	acai = { nome = "Cacho de açaí", cor = rgb(92, 36, 112), moedas = 5, forca = 3 },
	pinhao = { nome = "Pinhão", cor = rgb(156, 74, 34), moedas = 6 },
	lasca = { nome = "Lasca de cristal", cor = rgb(127, 227, 255), moedas = 22 },
	sempreviva = { nome = "Sempre-viva", cor = rgb(255, 236, 200), moedas = 5 },
	ipe = { nome = "Flor de ipê", cor = rgb(255, 207, 38), moedas = 5 },
	palito = { nome = "Palito premiado", cor = rgb(255, 111, 168), moedas = 10, ficha = true },
	ervilha = { nome = "Vagem recheada", cor = rgb(134, 216, 74), moedas = 7 },
	dente = { nome = "Dente de alho", cor = rgb(251, 243, 228), moedas = 4, efeito = "alho", segundos = 60 },
	cebola = { nome = "Cebola roxa", cor = rgb(176, 74, 134), moedas = 12, efeito = "cebola", segundos = 7 },
	pimenta = { nome = "Pimenta brava", cor = rgb(232, 38, 30), moedas = 3, efeito = "pimenta", segundos = 8 },
	figo = { nome = "Figo-da-índia", cor = rgb(226, 71, 106), moedas = 8 },
	caco = { nome = "Caco antigo", cor = rgb(201, 105, 60), moedas = 9 },
	semente = { nome = "Semente de abóbora", cor = rgb(251, 238, 203), moedas = 6 },
	pipoca = { nome = "Pipoca gigante", cor = rgb(255, 246, 214), moedas = 4 },
	agulha = { nome = "A agulha do palheiro", cor = rgb(223, 232, 242), moedas = 60, ficha = true },
} :: { [string]: Achado }

Mexe.Coisas = {
	-- Feira
	bananeira = { ato = "estilingue", golpes = 1, espera = 70, solta = "banana", grito = "TÓIIIM!", som = "galho" },
	mangueira = { ato = "sacode", golpes = 1, espera = 60, solta = "manga", n = 2, grito = "CHUÁ!", som = "galho" },
	caixote = { ato = "estoura", golpes = 3, espera = 90, solta = "abacaxi", moedas = 6, some = true, grito = "CRÁS!", som = "bate_madeira" },
	sacofeijao = { ato = "murcha", golpes = 2, espera = 70, solta = "feijao", grito = "PFFFF…", som = "bate_palha" },
	abacaxizao = { ato = "piao", golpes = 2, espera = 80, solta = "abacaxi", grito = "VRUUUM!", som = "bate_fruta" },
	garapa = { ato = "moenda", golpes = 3, espera = 60, solta = "garapa", grito = "NHÉC!", som = "bate_metal" },
	frutas = { ato = "pulo", golpes = 1, espera = 70, solta = "manga", grito = "OPA!", som = "bate_palha" },
	-- Mata
	embauba = { ato = "estilingue", golpes = 1, espera = 60, moedas = 2, grito = "FLOP!", som = "galho" },
	samambaiacu = { ato = "caracol", golpes = 1, espera = 45, moedas = 2, grito = "ENROLOU!", som = "bate_planta" },
	pedracara = {
		ato = "resmungo", golpes = 1, espera = 25, grito = "HUMPF.", som = "bate_pedra",
		falas = { "Tem ovo {lado}. Uns {n} passos. Agora me deixa.", "Ai! {n} passos {lado}. Vai lá e me esquece.", "Eu vi cair um {ovo} {lado}. Não fui eu que contei.", "Trezentos anos parada e me dão soco. {n} passos {lado}!" },
	},
	troncocogumelo = { ato = "caracol", golpes = 2, espera = 60, solta = "cogumelo", grito = "PLOC!", som = "bate_madeira" },
	-- Igarapé
	acaizeiro = { ato = "estilingue", golpes = 1, espera = 70, solta = "acai", grito = "CHICOTE!", som = "galho" },
	sapo = { ato = "sapo", golpes = 1, espera = 40, moedas = 7, grito = "CROAC!", som = "bate_borracha" },
	iperoxo = { ato = "sacode", golpes = 1, espera = 50, solta = "ipe", grito = "FLORIU!", som = "galho" },
	-- Serra
	araucaria = { ato = "sacode", golpes = 2, espera = 70, solta = "pinhao", n = 2, grito = "POC! POC!", som = "galho" },
	cristalraio = { ato = "nota", golpes = 1, espera = 6, solta = "lasca", grito = "TIIIM!", som = "bate_vidro" },
	pedraequilibrio = { ato = "equilibra", golpes = 3, espera = 80, moedas = 16, grito = "SEGURA!", som = "bate_pedra" },
	sempreviva = { ato = "abre", golpes = 1, espera = 60, solta = "sempreviva", grito = "NÃO MORRE!", som = "bate_planta" },
	ipeamarelo = { ato = "sacode", golpes = 1, espera = 50, solta = "ipe", grito = "FLORIU!", som = "galho" },
	-- Freezer
	picolezao = { ato = "derrete", golpes = 3, espera = 110, solta = "palito", chance = 0.2, azar = "NÃO FOI DESSA VEZ", moedas = 6, some = true, grito = "NHAC!", som = "bate_vidro" },
	cristais = { ato = "nota", golpes = 1, espera = 6, solta = "lasca", grito = "TUUUM!", som = "bate_vidro" },
	bonecodeneve = { ato = "cabeca", golpes = 2, espera = 60, moedas = 9, grito = "TOMA!", som = "p_neve1", falas = { "Minha cenoura não!", "Quem ri por último ri gelado.", "Devolvo com juros!" } },
	ervilhas = { ato = "estoura", golpes = 2, espera = 80, solta = "ervilha", n = 2, some = true, grito = "PÁ-PÁ-PÁ!", som = "bate_borracha" },
	formagelo = { ato = "moenda", golpes = 2, espera = 70, moedas = 8, grito = "CREC!", som = "bate_vidro" },
	potao = { ato = "tampa", golpes = 2, espera = 90, solta = "feijao", n = 2, grito = "ERA FEIJÃO!", som = "bate_borracha" },
	cubogelo = { ato = "desliza", golpes = 3, espera = 90, solta = "lasca", chance = 0.35, azar = "SÓ GELO", moedas = 5, some = true, anda = 10, grito = "VUUUSH!", som = "bate_vidro" },
	-- Panelão
	loureiro = { ato = "estilingue", golpes = 1, espera = 60, moedas = 3, grito = "TEMPEROU!", som = "galho" },
	alho = { ato = "estoura", golpes = 2, espera = 100, solta = "dente", some = true, grito = "ALHO!", som = "bate_fruta" },
	cebola = { ato = "descasca", golpes = 3, espera = 100, solta = "cebola", some = true, grito = "BUÁÁÁ!", som = "bate_fruta" },
	feijaozao = { ato = "pulo", golpes = 2, espera = 70, solta = "feijao", grito = "PULA!", som = "bate_fruta" },
	pimenta = { ato = "caracol", golpes = 1, espera = 90, solta = "pimenta", grito = "ARDEU!", som = "bate_planta" },
	couve = { ato = "abre", golpes = 1, espera = 40, moedas = 2, grito = "FOFA!", som = "bate_planta" },
	colherpau = { ato = "mexe", golpes = 1, espera = 45, moedas = 5, grito = "MEXE, MEXE!", som = "bate_madeira" },
	fogaozinho = { ato = "tampa", golpes = 2, espera = 60, solta = "pipoca", n = 2, grito = "FERVEU!", som = "bate_metal" },
	-- Sertão
	cactao = { ato = "espinha", golpes = 2, espera = 60, moedas = 6, grito = "AI! AI!", som = "bate_planta" },
	palma = { ato = "espinha", golpes = 1, espera = 70, solta = "figo", grito = "ESPETOU!", som = "bate_planta" },
	potebarro = { ato = "estoura", golpes = 1, espera = 90, solta = "caco", moedas = 5, some = true, grito = "CATAPLOFT!", som = "bate_pedra" },
	bode = { ato = "chifra", golpes = 3, espera = 50, moedas = 18, grito = "BÉÉÉÉ!", som = "bate_borracha", falas = { "Béé. (Isso foi um aviso.)", "Béééé! (Conta até três.)" } },
	boicaveira = { ato = "resmungo", golpes = 1, espera = 40, moedas = 5, grito = "MUUU…", som = "bate_pedra", falas = { "Já fui bonito. Tinha até franja.", "Vai chover? Meu osso está doendo.", "Se achar minha língua, me avisa." } },
	-- Milharal
	abobora = { ato = "estoura", golpes = 2, espera = 90, solta = "semente", some = true, grito = "RACHOU!", som = "bate_fruta" },
	fardofeno = { ato = "rola", golpes = 3, espera = 100, solta = "agulha", chance = 0.1, azar = "SÓ PALHA…", moedas = 7, some = true, anda = 9, grito = "LÁ VAI!", som = "bate_palha" },
	milho = { ato = "treme", golpes = 1, espera = 90, solta = "pipoca", grito = "POP! POP!", som = "bate_palha" },
} :: { [string]: Coisa }

Mexe.Pula = { troncocogumelo = 74, feijaozao = 62, cebola = 50 } :: { [string]: number } -- cair em cima joga para o alto

-- quatro cristais diferentes tocados em seguida viram melodia: a lasca só cai na quarta nota
Mexe.MELODIA = 4
Mexe.TEMPO_MELODIA = 14
Mexe.VIDA = 25 -- segundos que um achado fica no chão
Mexe.DONO = 7 -- segundos em que só quem fez cair pode pegar

-- escala pentatônica: qualquer ordem soa bem
local PENTA = { 0, 2, 4, 7, 9, 12, 14, 16 }
function Mexe.nota(at: Vector3): number
	local i = math.floor(math.abs(at.X * 3.7 + at.Z * 5.3)) % #PENTA + 1
	return 2 ^ (PENTA[i] / 12)
end

return Mexe

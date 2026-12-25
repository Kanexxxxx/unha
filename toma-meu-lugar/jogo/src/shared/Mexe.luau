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
	molde: string?, -- malha, quando não é "ach_<id>"
	come: string?, -- fruta de comer na hora: o que a pessoa grita (não vai para a cesta)
	corre: { number }?, -- {segundos, quanto} de perna ligeira de quem comeu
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
	livre: boolean?, -- só anda; quem termina a jogada é o gol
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
	garapa = { nome = "Garapa gelada", cor = rgb(169, 194, 60), moedas = 3 },
	feijao = { nome = "Feijão brotado", cor = rgb(150, 60, 44), moedas = 6 },
	cogumelo = { nome = "Cogumelo pintado", cor = rgb(226, 64, 47), moedas = 7 },
	acai = { nome = "Cacho de açaí", cor = rgb(92, 36, 112), moedas = 5, forca = 3 },
	pinhao = { nome = "Pinhão", cor = rgb(156, 74, 34), moedas = 6 },
	lasca = { nome = "Lasca de cristal", cor = rgb(127, 227, 255), moedas = 22 },
	sempreviva = { nome = "Sempre-viva", cor = rgb(255, 236, 200), moedas = 5 },
	ipe = { nome = "Flor de ipê", cor = rgb(255, 207, 38), moedas = 5 },
	palito = { nome = "Palito premiado", cor = rgb(255, 111, 168), moedas = 10, ficha = true },
	ervilha = { nome = "Vagem recheada", cor = rgb(134, 216, 74), moedas = 7 },
	dente = { nome = "Dente de alho", cor = rgb(251, 243, 228), moedas = 4 },
	cebola = { nome = "Cebola roxa", cor = rgb(176, 74, 134), moedas = 12 },
	pimenta = { nome = "Pimenta brava", cor = rgb(232, 38, 30), moedas = 3 },
	figo = { nome = "Figo-da-índia", cor = rgb(226, 71, 106), moedas = 8 },
	caco = { nome = "Caco antigo", cor = rgb(201, 105, 60), moedas = 9 },
	semente = { nome = "Semente de abóbora", cor = rgb(251, 238, 203), moedas = 6 },
	pipoca = { nome = "Pipoca gigante", cor = rgb(255, 246, 214), moedas = 4 },
	agulha = { nome = "A agulha do palheiro", cor = rgb(223, 232, 242), moedas = 60, ficha = true },
	-- fruta de comer na hora
	jaca = { nome = "Jaca mole", cor = rgb(200, 192, 82), moedas = 26, come = "GRUDOU TUDO!", corre = { 6, 0.85 } }, -- pesa, mas paga
	caju = { nome = "Caju com castanha", cor = rgb(255, 90, 42), moedas = 7, come = "AMARROU A BOCA!", corre = { 10, 1.2 } },
	laranja = { nome = "Laranja chupada", cor = rgb(255, 140, 26), moedas = 5, come = "SLUUURP!", corre = { 12, 1.15 } },
	coco = { nome = "Coco gelado", cor = rgb(111, 174, 58), moedas = 6, come = "AAAH, GELADINHA!", corre = { 18, 1.15 } },
	jabuticaba = { nome = "Jabuticaba no pé", cor = rgb(74, 42, 104), moedas = 3, come = "PLOC! PLOC!" },
	jatoba = { nome = "Jatobá", cor = rgb(138, 82, 48), moedas = 8, come = "CHEIRO DE CHULÉ!", forca = 5 },
	cacau = { nome = "Cacau maduro", cor = rgb(245, 165, 36), moedas = 9, come = "FUTURO CHOCOLATE!", forca = 4 },
	buriti = { nome = "Buriti de escama", cor = rgb(200, 72, 44), moedas = 8, come = "CROC, CROC!", forca = 3 },
	pessego = { nome = "Pêssego da Serra", cor = rgb(255, 140, 90), moedas = 8, come = "ESCORREU NO QUEIXO!", corre = { 8, 1.25 } },
	geladinho = { nome = "Geladinho de três sabores", cor = rgb(255, 111, 168), moedas = 9, come = "CONGELOU O CÉREBRO!", corre = { 9, 1.3 } },
	coxinha = { nome = "Coxinha do pé", cor = rgb(224, 150, 58), moedas = 10, come = "TÁ PELANDO!", forca = 6 },
	umbu = { nome = "Umbu azedinho", cor = rgb(184, 204, 74), moedas = 5, come = "AZEDO QUE SÓ!", corre = { 14, 1.18 } },
	abacate = { nome = "Abacate manteiga", cor = rgb(108, 172, 60), moedas = 8, come = "VIROU BIGODE!", forca = 5 },
} :: { [string]: Achado }

-- o caderno de frutas: uma de cada árvore do mapa. Quem prova todas ganha a festa (Systems/Achados).
Mexe.Pomar = { "banana", "manga", "jaca", "caju", "laranja", "coco", "jabuticaba", "jatoba", "cacau", "acai", "buriti", "pinhao", "pessego", "geladinho", "coxinha", "umbu", "abacate", "pipoca" }
Mexe.POMAR_FICHAS, Mexe.POMAR_MOEDAS = 15, 600
Mexe.MADURA = { 16, 30 } -- de quantos em quantos segundos uma fruta cai de madura perto de quem passa

Mexe.Coisas = {
	-- Feira
	bananeira = { ato = "estilingue", golpes = 1, espera = 70, solta = "banana", grito = "TÓIIIM!", som = "galho" },
	mangueira = { ato = "sacode", golpes = 1, espera = 60, solta = "manga", n = 2, grito = "CHUÁ!", som = "galho" },
	caixote = { ato = "estoura", golpes = 3, espera = 90, solta = "abacaxi", moedas = 6, some = true, grito = "CRÁS!", som = "bate_madeira" },
	sacofeijao = { ato = "murcha", golpes = 2, espera = 70, solta = "feijao", grito = "PFFFF…", som = "bate_palha" },
	abacaxizao = { ato = "piao", golpes = 2, espera = 80, solta = "abacaxi", grito = "VRUUUM!", som = "bate_fruta" },
	garapa = { ato = "moenda", golpes = 3, espera = 60, solta = "garapa", grito = "NHÉC!", som = "bate_metal" },
	frutas = { ato = "pulo", golpes = 1, espera = 70, solta = "manga", grito = "OPA!", som = "bate_palha" },
	jaqueira = { ato = "sacode", golpes = 3, espera = 90, solta = "jaca", grito = "SAI DE BAIXO!", som = "galho" },
	cajueiro = { ato = "sacode", golpes = 1, espera = 60, solta = "caju", n = 2, grito = "CHACOALHOU!", som = "galho" },
	laranjeira = { ato = "sacode", golpes = 1, espera = 55, solta = "laranja", n = 3, grito = "TOC, TOC, TOC!", som = "galho" },
	coqueiro = { ato = "estilingue", golpes = 2, espera = 75, solta = "coco", n = 2, grito = "OLHA O COCO!", som = "galho" },
	-- Mata
	jatobao = { ato = "sacode", golpes = 3, espera = 90, solta = "jatoba", n = 2, grito = "UUUUH…", som = "bate_madeira" },
	cacaueiro = { ato = "sacode", golpes = 1, espera = 65, solta = "cacau", grito = "DESPENCOU!", som = "galho" },
	jabuticabeira = { ato = "sacode", golpes = 1, espera = 55, solta = "jabuticaba", n = 5, grito = "CHOVEU PRETINHA!", som = "galho" },
	embauba = { ato = "estilingue", golpes = 1, espera = 60, moedas = 2, grito = "FLOP!", som = "galho" },
	samambaiacu = { ato = "caracol", golpes = 1, espera = 45, moedas = 2, grito = "ENROLOU!", som = "bate_planta" },
	pedracara = {
		ato = "resmungo", golpes = 1, espera = 25, grito = "HUMPF.", som = "bate_pedra",
		falas = { "Tem ovo {lado}. Uns {n} passos. Agora me deixa.", "Ai! {n} passos {lado}. Vai lá e me esquece.", "Eu vi cair um {ovo} {lado}. Não fui eu que contei.", "Trezentos anos parada e me dão soco. {n} passos {lado}!" },
	},
	troncocogumelo = { ato = "caracol", golpes = 2, espera = 60, solta = "cogumelo", grito = "PLOC!", som = "bate_madeira" },
	-- Igarapé
	buriti = { ato = "estilingue", golpes = 2, espera = 70, solta = "buriti", n = 2, grito = "BALANÇOU O LEQUE!", som = "galho" },
	-- os tapa-vistas também respondem
	tapacaixote = { ato = "equilibra", golpes = 3, espera = 90, solta = "laranja", n = 3, grito = "OLHA A FRUTA!", som = "bate_madeira" },
	tapabalaio = { ato = "equilibra", golpes = 2, espera = 80, solta = "caju", n = 2, grito = "QUASE CAIU!", som = "bate_palha" },
	bambuzal = { ato = "estilingue", golpes = 2, espera = 60, moedas = 5, grito = "RÉÉÉC!", som = "galho" },
	raizama = { ato = "sacode", golpes = 2, espera = 70, solta = "cogumelo", grito = "ACORDOU A RAIZ!", som = "bate_madeira" },
	aningal = { ato = "caracol", golpes = 1, espera = 60, moedas = 4, grito = "ABAIXA!", som = "bate_planta" },
	canoasempe = { ato = "equilibra", golpes = 2, espera = 80, moedas = 9, grito = "NÃO VIRA!", som = "bate_madeira" },
	pedraria = { ato = "equilibra", golpes = 3, espera = 90, moedas = 14, grito = "SEGURA AÍ!", som = "bate_pedra" },
	orgaos = { ato = "nota", golpes = 1, espera = 8, solta = "lasca", chance = 0.3, azar = "SÓ MÚSICA", grito = "TUUUM!", som = "bate_pedra" },
	formaspilha = { ato = "moenda", golpes = 2, espera = 80, solta = "geladinho", grito = "CREC, CREC!", som = "bate_vidro" },
	potesorvete = { ato = "equilibra", golpes = 3, espera = 90, solta = "feijao", n = 3, grito = "ERA FEIJÃO DE NOVO!", som = "bate_borracha" },
	torrepanela = { ato = "equilibra", golpes = 2, espera = 80, moedas = 11, grito = "BLÉIM, BLÉIM!", som = "bate_metal" },
	lenheira = { ato = "sacode", golpes = 3, espera = 90, solta = "dente", grito = "CAIU A RÉSTIA!", som = "bate_madeira" },
	mandacaruzal = { ato = "estilingue", golpes = 1, espera = 70, moedas = 8, grito = "AI, ESPINHO!", som = "bate_planta" },
	lajedo = { ato = "resmungo", golpes = 1, espera = 25, grito = "PSIU.", som = "bate_pedra", falas = { "Quem me pintou jurou que um {ovo} caía {lado}. Uns {n} passos.", "Dez mil anos e ninguém lê o desenho: ovo {lado}, {n} passos.", "O bicho pintado aqui virou de cabeça. Aponta {lado}. {n} passos." } },
	medapalha = { ato = "pulo", golpes = 2, espera = 80, solta = "pipoca", chance = 0.7, azar = "SÓ PALHA", moedas = 5, grito = "FOFO!", som = "bate_palha" },
	tulhamilho = { ato = "sacode", golpes = 2, espera = 80, solta = "pipoca", n = 3, grito = "TRANSBORDOU!", som = "bate_madeira" },
	-- novas dos outros reinos
	pessegueiro = { ato = "sacode", golpes = 1, espera = 60, solta = "pessego", n = 2, grito = "CHUVA DE PÉTALA!", som = "galho" },
	geladinheira = { ato = "sacode", golpes = 2, espera = 70, solta = "geladinho", grito = "TLIM, TLIM!", som = "trinca2" },
	coxinheira = { ato = "sacode", golpes = 2, espera = 70, solta = "coxinha", n = 2, grito = "SAIU QUENTINHA!", som = "bate_palha" },
	umbuzeiro = { ato = "sacode", golpes = 1, espera = 60, solta = "umbu", n = 3, grito = "SOMBRA BOA!", som = "galho" },
	abacateiro = { ato = "sacode", golpes = 2, espera = 70, solta = "abacate", n = 2, grito = "PLOFT!", som = "galho" },
	pipoqueira = { ato = "sacode", golpes = 1, espera = 60, solta = "pipoca", n = 3, grito = "POC POC POC!", som = "bate_palha" },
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
	-- Centro: o gato do motor e a tomada da Chocadeira
	gatomotor = { ato = "susto", golpes = 1, espera = 50, moedas = 4, grito = "MIAAAU!", som = "bate_palha", falas = { "Cinco minutinhos…", "Aqui é quentinho. Não conta pra ninguém.", "Eu não durmo. Eu vigio de olho fechado.", "A meia azul? Nunca vi. (Tô deitado nela.)" } },
	-- Quintal
	galinheiro = { ato = "treme", golpes = 2, espera = 70, moedas = 7, grito = "CÓ-CÓ-RICÓ!", som = "bate_madeira", falas = { "Aluga-se vaga. Só pra quem bota.", "Bate antes de entrar! Tem gente se trocando.", "Isto já foi guarda-roupa de madame.", "A preta não bota. Ela administra." } },
	fornobarro = { ato = "treme", golpes = 1, espera = 60, moedas = 6, grito = "TÁ QUENTE!", som = "bate_pedra", falas = { "Pão saindo! Quem sopra, queima.", "O segredo é lenha de goiabeira.", "Abriu o forno, murchou o bolo. A culpa é sua." } },
	pocosapo = { ato = "resmungo", golpes = 1, espera = 40, moedas = 4, grito = "CROAC!", som = "bate_pedra", falas = { "Ocupado! Volta depois do enxágue.", "Joga moeda não. Joga sabonete.", "Falei que era poço dos desejos? Falei que era banho." } },
	banheiraflor = { ato = "treme", golpes = 1, espera = 60, moedas = 5, grito = "SPLOSH!", som = "bate_metal", falas = { "Quem pisou no meu gerânio?", "Aqui se rega de chuveiro. É chique.", "O patinho é o salva-vidas." } },
	pneugalinha = { ato = "equilibra", golpes = 2, espera = 60, moedas = 5, grito = "BOING!", som = "bate_borracha", falas = { "Rodei muito antes de criar raiz.", "Eu sou tucano. Ela diz que é galinha. Deixa." } },
	rocamelancia = { ato = "treme", golpes = 2, espera = 70, moedas = 7, grito = "TOC, TOC!", som = "bate_fruta", falas = { "Shhh… o corvo pegou meu turno.", "Melancia não se bate. Se escuta.", "Assusta você, que eu tô no intervalo." } },
	campinho = { ato = "sacode", golpes = 1, espera = 20, moedas = 1, grito = "NA TRAVE!", som = "bate_madeira", falas = { "Vale dois passos sem quicar.", "Quem fura o gol busca a bola na vizinha.", "A bola é de meia. A meia é de quem?" } },
	bolameia = { ato = "rola", golpes = 99, espera = 3, anda = 9, livre = true, grito = "GOOOL!", som = "bate_borracha" },
	tomadao = { ato = "treme", golpes = 1, espera = 45, moedas = 4, grito = "ZZZZT!", som = "bate_metal", falas = { "UI! Avisa antes!", "Eu já tomo susto a cada ovo…", "110 ou 220? Depende do meu humor.", "Quem me desligar fica sem ovo!" } },
	-- As casas: quem mora responde lá de dentro
	casachica = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "QUEM É?", som = "bate_madeira", falas = { "Se for cobrador, eu mudei.", "O bolo é de fubá. A ladra é a Pintada.", "Limpa o pé antes de bater. E a mão também." } },
	lajefesta = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "SOBE AÍ!", som = "bate_metal", falas = { "Traz gelo! Traz mais gelo!", "O som tá baixo. Quem reclama é a padaria.", "Churrasco às duas. Bate de novo às três." } },
	barbearia = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "FICA QUIETO!", som = "bate_madeira", falas = { "Só a pontinha? Todo mundo diz isso.", "Não mexe a cabeça! A casa É a cabeça.", "O pintinho corta melhor que eu. Não espalha." } },
	casamelancia = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "TOC, TOC!", som = "bate_fruta", falas = { "Caroço é na placa, não no chão!", "Meu recorde é sete metros. O vento ajudou.", "Liquidificador ligado! Grita mais alto!" } },
	casaarvore = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "CAIU O PRIMO!", som = "bate_madeira", falas = { "Banana não pula sozinha. A gente ajuda.", "Quem balançou? A gente tava em reunião!", "A coruja paga o aluguel em conselho." } },
	casabarco = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "HOMEM AO MATO!", som = "bate_madeira", falas = { "Este barco nunca saiu do lugar. E nunca atrasou.", "Cuidado com a rede! Já pesquei meu tio nela.", "O rio secou? Eu espero." } },
	casaqueijo = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "SHHH!", som = "bate_fruta", falas = { "O jornal tá na melhor parte!", "Mordeu a parede? Aqui mordida é reforma.", "A ratoeira? Comprei pra tomar sol." } },
	casapicole = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "FECHA A PORTA!", som = "bate_vidro", falas = { "Rápido! A sala já tá pingando!", "Vale outro o quê? Outra casa, uai.", "Minha língua grudou na parede. De novo." } },
	casacuscuz = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "VAI MURCHAR!", som = "bate_metal", falas = { "Não abre a tampa que o cuscuz murcha!", "Tá no ponto quando o ponteiro faz careta.", "Quem vem com fome entra sem bater." } },
	casacordel = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "Ô DE CASA!", som = "bate_pedra", falas = { "Quem bate na minha porta / ou traz verso ou traz farinha.", "O boi comeu a lua cheia / e arrotou uma estrelinha.", "Bata manso, criatura, / que a parede é de poesia." } },
	casaespiga = { ato = "casa", golpes = 2, espera = 90, moedas = 7, grito = "POC!", som = "bate_palha", falas = { "Hoje tem pipoca. Ontem também tinha.", "Caiu no cesto, é do pintinho. Regra dele.", "Eu vigio o milho. Quem me vigia é o corvo." } },
	casatatu = { ato = "casa", golpes = 2, espera = 90, moedas = 6, grito = "ZZZ… HÃ?", som = "bate_borracha", falas = { "Só mais cinco anos…", "No casco não, que faz cócega.", "Se eu rolar, segura a mobília." } },
	casamoringa = { ato = "casa", golpes = 2, espera = 90, moedas = 6, grito = "TÓIM!", som = "bate_pedra", falas = { "Quem bebe no gargalo lava a casa!", "O sapo do copo é o síndico. Fala com ele.", "Aqui dentro faz fresquinho. É o barro." } },
	casalampiao = { ato = "casa", golpes = 2, espera = 90, moedas = 6, grito = "APAGA NÃO!", som = "bate_metal", falas = { "Tô lendo! Falta uma página!", "A mariposa tá namorando a luz. Respeita.", "O rádio só pega forró. Ninguém reclamou." } },
	-- Inquilinos das árvores: pendurados, balançam pela corda e reclamam do síndico
	inqpipa = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "ENROSCOU!", som = "bate_palha", falas = { "Foi o vento. Juro que foi o vento.", "Puxa a linha! Não, a outra!", "Aqui de cima vejo a rua toda. Vou ficar." } },
	inqsacola = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "MIAU, FREGUÊS!", som = "bate_planta", falas = { "Um tomate, uma couve e um gato. Tá na lista.", "A dona da sacola volta já. Faz três dias.", "O abacaxi é meu travesseiro. Não aperta." } },
	inqonca = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "GRRR… ZZZ", som = "bate_planta", falas = { "Hoje não tô braba. Volta amanhã.", "Onça-pintada não acorda antes do almoço.", "Se eu cair, você não viu nada." } },
	inqjatai = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "BZZZ! TEM SENHA?", som = "bate_madeira", falas = { "Apartamento lotado! Só no próximo cacho.", "A síndica é a rainha. O resto é entregador.", "Jataí não ferroa. Jataí reclama." } },
	inqmartim = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "ESPANTOU O PEIXE!", som = "bate_madeira", falas = { "Shhh. O grandão tá quase mordendo.", "Tô de férias. Pesco sentado.", "Isca de farinha não falha. Falhou." } },
	inqjabuti = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "CALMA, SÔ!", som = "bate_planta", falas = { "Marquei de levantar em março.", "A pressa é inimiga da rede.", "Empurra devagarinho. Isso. Zzz…" } },
	inqgralha = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "MEU PINHÃO!", som = "bate_madeira", falas = { "Vou plantar. Só esqueci onde era.", "Cada araucária dessas fui eu. Quase todas.", "Tira o olho do laço!" } },
	inqmorcego = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "É DE DIA!", som = "bate_planta", falas = { "Você que tá de cabeça para baixo.", "Volta quando escurecer, com queijo.", "Pijama novo. Fecho os olhos e nem vejo." } },
	inqmeia = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "TÁ QUENTINHO!", som = "bate_planta", falas = { "Meia de lã, um quarto, sem banheiro.", "A outra meia? Ninguém nunca acha.", "Balança que o frio não me pega!" } },
	inqsino = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "TLIM-TLIM!", som = "bate_vidro", falas = { "Cada pingente é uma nota. Bate de novo!", "Não me põe no sol, por favor.", "Toquei certo? Eu improviso." } },
	inqtalher = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "E UM, E DOIS!", som = "bate_metal", falas = { "O garfo desafina, mas é da família.", "Show hoje, louça amanhã.", "Quem bate na tampa vira baterista." } },
	inqescorredor = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "OLHA O FIO!", som = "bate_metal", falas = { "Moro no macarrão. Aluguel al dente.", "Se cair molho, avisa. Eu trago pão.", "Cada fio que você puxa é um cômodo meu." } },
	inqjoao = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "EU MESMO FIZ!", som = "bate_pedra", falas = { "Dois andares, barro de primeira. Sem engenheiro.", "Porta virada contra o vento. Isso é estudo.", "Bate na porta, não na parede!" } },
	inqcalango = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "TÁ TAPANDO O SOL!", som = "bate_madeira", falas = { "Tô carregando a bateria. Falta metade.", "Água de coco e nenhum compromisso.", "Se correr o bicho pega. Se deitar, bronzeia." } },
	inqcorvo = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "NÃO ME VIU!", som = "bate_madeira", falas = { "Anotado: soco às e quarenta.", "O espantalho piscou. Tenho provas.", "O milho? Que milho? Isto é um lápis." } },
	inqbalao = { ato = "pendulo", golpes = 2, espera = 60, moedas = 5, grito = "VIVA SÃO JOÃO!", som = "bate_palha", falas = { "Balão bonito é balão que não voa.", "Sem fogo, sem susto, só charme.", "Me gira que eu mostro as outras cores!" } },
	-- Milharal
	abobora = { ato = "estoura", golpes = 2, espera = 90, solta = "semente", some = true, grito = "RACHOU!", som = "bate_fruta" },
	fardofeno = { ato = "rola", golpes = 3, espera = 100, solta = "agulha", chance = 0.1, azar = "SÓ PALHA…", moedas = 7, some = true, anda = 9, grito = "LÁ VAI!", som = "bate_palha" },
	milho = { ato = "treme", golpes = 1, espera = 90, solta = "pipoca", grito = "POP! POP!", som = "bate_palha" },
} :: { [string]: Coisa }

Mexe.Pula = { troncocogumelo = 74, feijaozao = 62, cebola = 50, cogumelo_plantado = 82 } :: { [string]: number } -- cair em cima joga para o alto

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

--!strict
-- Quem mora no mapa. Cada um tem garganta, ofício, bichinho, pedido e agrado próprios.
-- O servidor lê `quer`, `agrado` e o lugar; o cliente lê as falas e as articulações.
-- Nas falas: {nome} = quem joga, {bicho} = o companheiro, {item} e {n} = o pedido, {falta} = quanto falta.

export type Pedido = { string | number } -- { achado, quantos }
export type Morador = {
	id: string,
	nome: string,
	oficio: string,
	regiao: string, -- id da região ou "quintal"
	raio: number, -- distância do centro do mapa (na região) onde procurar lugar
	lado: number, -- para que lado da estrada
	agua: boolean?, -- mora na beira d'água
	tam: number,
	cor: Color3,
	tom: number,
	ombro: Vector3,
	cabeca: Vector3,
	extra: Vector3?, -- pivô da peça grande (pipa, tina, carrinho…)
	pet: Vector3, -- onde o bichinho pisa
	petNome: string,
	corpo: Vector3, -- caixa sólida
	quer: { Pedido },
	agrado: string,
	premio: string, -- como o balão conta o agrado
	oi: { string },
	pede: { string },
	falta: { string },
	obrigado: { string },
	descansa: { string },
	chuva: string,
	noite: string,
	bicho: string,
	amigo: { string }, -- histórias que só amigo ouve (3, 8 e 15 favores)
}

local rgb = Color3.fromRGB
local v = Vector3.new
local Moradores = {}

Moradores.PLURAL = {
	banana = "pencas de banana", manga = "mangas maduras", abacaxi = "abacaxis invocados", feijao = "feijões brotados", cogumelo = "cogumelos pintados", acai = "cachos de açaí",
	pinhao = "pinhões", lasca = "lascas de cristal", sempreviva = "sempre-vivas", ipe = "flores de ipê", palito = "palitos premiados", ervilha = "vagens recheadas", dente = "dentes de alho",
	cebola = "cebolas roxas", pimenta = "pimentas bravas", figo = "figos-da-índia", caco = "cacos antigos", semente = "sementes de abóbora", pipoca = "pipocas gigantes",
} :: { [string]: string }
Moradores.DESCANSO = 240 -- segundos entre um pedido e outro, por morador
Moradores.AMIZADE = { 3, 8, 15 }

Moradores.List = {
	{
		id = "chica", nome = "Dona Chica", oficio = "dona do quintal", regiao = "quintal", raio = 40, lado = 1, tam = 0.92, cor = rgb(210, 69, 58), tom = 1,
		ombro = v(0.86, 2.62, 0), cabeca = v(0, 3.3, 0), pet = v(-1.12, 2.85, 0.12), petNome = "Marilda", corpo = v(2.6, 5, 2.2),
		quer = { { "feijao", 2 }, { "cebola", 1 }, { "ipe", 3 } }, agrado = "choca", premio = "todo ovo do seu ninho adianta 1 minuto",
		oi = { "Ô {nome}, limpa o pé antes de pisar no capim.", "Essa geladeira era boa. Gelava, fazia gelo. Agora bota ovo.", "A Marilda aqui botava ovo antes de ser moda." },
		pede = { "Tô com a panela no fogo e me falta {n} {item}. Me traz?", "Vê se me arruma {n} {item}. Eu converso com teus ovos enquanto isso." },
		falta = { "Falta {falta} ainda. Eu espero, a panela é que não.", "Contei aqui: falta {falta}. Marilda contou também." },
		obrigado = { "Deus te pague! Fui lá no teu ninho e cochichei nos ovos. Vão nascer mais cedo.", "Isso! Agora senta… não, não senta não. Teus ovos já tão mexendo." },
		descansa = { "Já tem de tudo na despensa. Volta mais tarde, {nome}.", "Deixa eu varrer esse canto primeiro." },
		chuva = "Recolhe a roupa! Recolhe a… ai, já molhou.", noite = "De noite a geladeira ronca. Não chuta que ela acorda.", bicho = "Cadê, deixa eu ver… {bicho} tá magrinho. Tu dá comida pra esse bicho?",
		amigo = { "Vou te contar: na noite que a geladeira morreu, eu deixei a porta aberta. Alguém entrou.", "O primeiro ovo que saiu eu não choquei. Tá enterrado. Não pergunta onde.", "Escuta bem, {nome}: tem ovo que não quer ser achado. Esses são os que valem." },
	},
	{
		id = "toninho", nome = "Toninho Pipa", oficio = "o dono do céu", regiao = "quintal", raio = 78, lado = -1, tam = 0.78, cor = rgb(42, 157, 143), tom = 1,
		ombro = v(0.58, 2.42, 0), cabeca = v(0, 3.0, 0), extra = v(0, 3, 0), pet = v(0.74, 0.42, -0.12), petNome = "Seu Lagarto", corpo = v(2, 4.4, 1.8),
		quer = { { "semente", 2 }, { "pipoca", 2 }, { "palito", 1 } }, agrado = "vento", premio = "45 segundos com o vento empurrando você",
		oi = { "Olha lá em cima! É a minha. Ela me obedece.", "Eu já empinei com trovão. Minha vó não sabe.", "Tá vendo o Seu Lagarto? Ele que segura a linha quando eu espirro." },
		pede = { "A rabiola tá curta. Consegue {n} {item}?", "Com {n} {item} eu faço uma pipa que passa da nuvem!" },
		falta = { "Falta {falta}! Vai, vai, que o vento tá bom!", "Quase! Mais {falta}." },
		obrigado = { "SEGURA! Tô mandando o vento pras tuas costas. Corre!", "Boa! Pega esse vento aí, é emprestado, viu?" },
		descansa = { "Tô ocupado cortando a pipa do outro. Já já.", "Agora não, que ela tá quase na lua." },
		chuva = "Pipa molhada é só papel. Que raiva.", noite = "De noite eu empino pelo barulho.", bicho = "Seu {bicho} sabe voar? O meu lagarto sabe cair.",
		amigo = { "Uma vez a linha puxou de volta. Tinha alguém lá em cima brincando comigo.", "Se tu seguir a sombra da pipa ao meio-dia, dá num lugar esquisito.", "Tu é o único que eu deixo segurar a linha. Mas não hoje." },
	},
	{
		id = "dirce", nome = "Dirce do Turbante", oficio = "malabarista de feira", regiao = "feira", raio = 268, lado = 1, tam = 0.92, cor = rgb(255, 122, 40), tom = 1,
		ombro = v(0.92, 2.68, 0), cabeca = v(0, 3.35, 0), pet = v(-1.05, 2.92, 0.1), petNome = "Troco", corpo = v(2.7, 5, 2.2),
		quer = { { "banana", 3 }, { "manga", 3 }, { "abacaxi", 2 } }, agrado = "garapa", premio = "garapa: pernas rápidas e 90 moedas",
		oi = { "Moça bonita não paga! Moço bonito também não. Mas tu paga.", "Três no ar, uma na mão, e o Troco rouba a quinta!", "Olha a fruta! Olha a… TROCO, DEVOLVE A BANANA!" },
		pede = { "Freguesia, preciso de {n} {item} pro número novo!", "Me arranja {n} {item} que eu te pago em caldo e em moeda." },
		falta = { "Conta comigo, freguês: ainda falta {falta}.", "Com isso aí eu faço metade do número. Falta {falta}." },
		obrigado = { "Segura a garapa! Bebe de uma vez e sai de perto que a perna corre sozinha.", "Fechou! Moeda pra ti, casca pro Troco." },
		descansa = { "Tô ensaiando com cinco. Me distrai não.", "Banca cheia, coração cheio. Volta depois." },
		chuva = "Chuva é bom: lava a fruta e espanta quem só pergunta o preço.", noite = "De noite a fruta fala mais alto. Escuta só.", bicho = "O Troco tá de olho no {bicho}. Segura a carteira.",
		amigo = { "O Troco não é meu. Eu que sou dele. Ele me achou na feira.", "Já derrubei uma fruta só na vida. No dia que a geladeira botou o primeiro ovo.", "Meu turbante tem um segredo embaixo. É outro turbante." },
	},
	{
		id = "assobio", nome = "Seu Assobio", oficio = "o mais velho da mata", regiao = "mata", raio = 300, lado = -1, tam = 1, cor = rgb(94, 158, 58), tom = 1,
		ombro = v(0.68, 3.35, 0.05), cabeca = v(0, 3.85, -0.1), pet = v(0.3, 3.32, -1.05), petNome = "Brasa", corpo = v(2.6, 6, 2.4),
		quer = { { "cogumelo", 2 }, { "pinhao", 2 }, { "acai", 2 } }, agrado = "rastro", premio = "ele chama o rastro do melhor ovo caído no mapa",
		oi = { "…", "Eu era árvore. Cansei de ficar em pé e resolvi ficar em pé andando.", "Fala baixo. A Brasa tá chocando na minha barba." },
		pede = { "A mata me pediu {n} {item}. Eu peço a você.", "{n} {item}. Sem pressa. Eu espero desde mil e setecentos." },
		falta = { "Falta {falta}. A mata sabe contar.", "Ainda não. {falta} a mais." },
		obrigado = { "Escuta o assobio… agora olha pro chão. Segue as luzes.", "A mata te viu. Ela mostra o caminho: vai." },
		descansa = { "Agora eu escuto. Depois eu falo.", "Volta quando a sombra mudar de lado." },
		chuva = "Isso. Isso é bom. Bebe também.", noite = "De noite quem assobia não sou eu.", bicho = "{bicho} tem cheiro de coisa antiga. Cuida.",
		amigo = { "Tem um bicho com boca na barriga que passa aqui quando ninguém olha. Ele me cumprimenta.", "Quem corta árvore à toa anda em círculo três dias. Fui eu que ensinei.", "Quando eu cansar de novo, senta do meu lado. Vou dar uma boa sombra." },
	},
	{
		id = "lume", nome = "Lume", oficio = "fada que acende a noite", regiao = "mata", raio = 372, lado = 1, tam = 0.8, cor = rgb(255, 210, 58), tom = 1,
		ombro = v(0.5, 2.38, 0), cabeca = v(0, 3.15, 0), extra = v(0, 2.15, 0.45), pet = v(-1.3, 3, -0.4), petNome = "Pisca", corpo = v(2, 5, 2),
		quer = { { "sempreviva", 2 }, { "ipe", 2 }, { "lasca", 1 } }, agrado = "luz", premio = "1 ficha da quermesse (2 se for noite)",
		oi = { "Oi! Cada estrela que cai eu guardo num vidro. Já tenho três e meia.", "Shhh, o Pisca tá aprendendo a apagar.", "Você também brilha um pouquinho. Atrás da orelha." },
		pede = { "Pra acender a noite eu preciso de {n} {item}!", "{n} {item}, por favor? É pro lampião não ter medo." },
		falta = { "Falta {falta}… a noite vai ficar meio torta.", "Só mais {falta}!" },
		obrigado = { "Acendeu! Toma, isso caiu do céu e eu não sei gastar.", "Olha como ficou claro! Isso aqui é seu." },
		descansa = { "Meu vidro tá cheio. Volta quando esvaziar.", "Tô contando vaga-lume. Perdi a conta. De novo." },
		chuva = "Vaga-lume não gosta de chuva. Eu faço guarda-chuva com a asa.", noite = "AGORA sim! Olha quantos!", bicho = "O Pisca se apaixonou pelo {bicho}. Ele tá piscando em código.",
		amigo = { "Eu não nasci fada. Eu apaguei, e alguém me acendeu de novo.", "Se você vir uma luz roxa, não segue. Essa não é minha.", "Guardei uma estrela com seu nome. Tá no vidro do fundo." },
	},
	{
		id = "zefa", nome = "Zefa Lavadeira", oficio = "lava até assombração", regiao = "igarape", raio = 300, lado = -1, agua = true, tam = 0.92, cor = rgb(255, 111, 97), tom = 1,
		ombro = v(0.82, 2.6, 0), cabeca = v(0, 3.25, -0.05), extra = v(0, 0, -1.75), pet = v(0.55, 1.12, -1.75), petNome = "Sabão", corpo = v(3, 4.8, 4.4),
		quer = { { "dente", 1 }, { "sempreviva", 3 }, { "cogumelo", 2 } }, agrado = "banho", premio = "banho de cheiro: bolhas que dobram a Força do treino por 1 minuto",
		oi = { "Já lavei camisa de gente que não existia mais.", "Tira o Sabão da tina? Não. Ele paga aluguel em quá.", "Essa meia aqui é órfã. Achou o par, me avisa." },
		pede = { "Tem mancha que só sai com {n} {item}. Traz pra mim?", "Me vê {n} {item} e eu te dou um banho que até alma sai limpa." },
		falta = { "Falta {falta}. Mancha não perdoa.", "Esfreguei com o que tinha. Falta {falta}." },
		obrigado = { "Vem cá! ESFREGA, ESFREGA! Pronto, até o braço ficou leve.", "Cheiroso! Agora soca um saco de areia pra tu ver." },
		descansa = { "Roupa no varal. Agora é com o sol.", "Já lavei, já enxaguei. Volta amanhã, ou daqui a pouco." },
		chuva = "Ah, claro. Agora que eu estendi.", noite = "De noite aparece roupa na tina que eu não botei.", bicho = "{bicho} tá precisando de um banho, viu? Não ri não, tu também.",
		amigo = { "Lavei um lençol uma vez e ele me agradeceu. Era de um fantasma educado.", "O rio leva a sujeira pra uma casa lá embaixo. Alguém mora nela.", "Tu é da família agora. Isso quer dizer que tu também estende roupa." },
	},
	{
		id = "tiao", nome = "Tião da Bica", oficio = "gente do rio", regiao = "igarape", raio = 340, lado = 1, agua = true, tam = 0.92, cor = rgb(74, 160, 140), tom = 1,
		ombro = v(0.82, 2.62, 0), cabeca = v(0, 3.25, 0), extra = v(0, 0.9, 0), pet = v(0.05, 4.7, 0.02), petNome = "Coronel", corpo = v(2.5, 5, 2.2),
		quer = { { "acai", 3 }, { "banana", 2 }, { "pimenta", 1 } }, agrado = "pesca", premio = "ele puxa do fundo três achados e joga no seu pé",
		oi = { "Eu moro embaixo. Só subo pra pescar os parentes. É brincadeira.", "Psiu. O peixe tá me olhando.", "O Coronel acha que o chapéu é dele. Eu acho que o chapéu sou eu." },
		pede = { "Peixe daqui só morde com {n} {item}. Tem aí?", "Isca boa é {n} {item}. Minhoca eu não uso, é minha prima." },
		falta = { "Falta {falta}. O peixe viu e riu.", "Isso dá meia isca. {falta} a mais." },
		obrigado = { "FISGOU! Sai da frente que vem coisa grande!", "Olha a linha… olha a linha… PUXA!" },
		descansa = { "Tá descansando a linha. Eu também.", "O rio fechou pra almoço." },
		chuva = "Aaah. Agora sim, tempo bom.", noite = "De noite uma cobra enorme passa aqui. Ela é tímida.", bicho = "{bicho} sabe nadar? Não? Vai aprender. Um dia.",
		amigo = { "Lá no fundo tem uma cidade. Tem até quermesse. O bolo é molhado.", "A cobra grande guarda um ovo que não abre. Eu já bati na casca. Bateram de volta.", "Se tu cair no rio e ouvir teu nome, sou eu. Provavelmente." },
	},
	{
		id = "astro", nome = "Astrogildo Para-Raio", oficio = "caçador de trovão", regiao = "serra", raio = 300, lado = 1, tam = 0.98, cor = rgb(242, 192, 44), tom = 1,
		ombro = v(0.62, 2.98, 0), cabeca = v(0, 3.75, 0), extra = v(0, 6.32, 0), pet = v(-1.25, 0, -0.35), petNome = "Volt", corpo = v(2.4, 6.2, 2.2),
		quer = { { "lasca", 2 }, { "caco", 2 }, { "cebola", 2 } }, agrado = "choque", premio = "um choquinho: ganha Força na hora e a previsão da tempestade",
		oi = { "Fui atingido onze vezes! Doze, se contar o casamento.", "Meu cabelo ERA liso. Foi ontem.", "Não encosta no Volt. Encosta, vai. É engraçado." },
		pede = { "A antena pede {n} {item}! Ela que pede, não eu!", "Com {n} {item} eu ligo a tempestade na tomada!" },
		falta = { "Falta {falta}! O circuito tá aberto!", "Faísca fraca. Mais {falta}." },
		obrigado = { "CONTATO! Sentiu? SENTIU? Agora teu soco tem tomada!", "Hahaha! Tua sobrancelha tá soltando fumaça. Parabéns!" },
		descansa = { "Recarregando. Eu, não a máquina.", "Calma, calma. Ainda tô vendo dois de você." },
		chuva = "VEM! VEM! AQUI EM CIMA, Ó!", noite = "De noite dá pra ver a eletricidade respirando.", bicho = "Posso ligar o {bicho} na tomada? Só um pouquinho?",
		amigo = { "Tem um galo que só pousa no raio. Eu quase peguei. Ele quase me pegou.", "Raio não cai duas vezes no mesmo lugar porque ele fica com vergonha.", "Meu irmão gêmeo também caçava trovão. Hoje ele É o trovão. Oi, Astolfo!" },
	},
	{
		id = "nevinha", nome = "Nevinha", oficio = "yeti do picolé", regiao = "freezer", raio = 290, lado = -1, tam = 0.92, cor = rgb(240, 122, 176), tom = 1,
		ombro = v(0.74, 2.55, 0), cabeca = v(0, 3.3, 0), extra = v(0, 0, -2.45), pet = v(-0.62, 2.12, -2.45), petNome = "Gelinho", corpo = v(3, 5.2, 5.4),
		quer = { { "palito", 1 }, { "acai", 3 }, { "ervilha", 3 } }, agrado = "picole", premio = "picolé da casa: enche seu Pique de corrida",
		oi = { "Tem de limão, de milho e de susto.", "Todo mundo foge quando eu dou oi. Aí o picolé derrete e eu choro.", "O Gelinho dirige. Eu só empurro. Ele não tem carteira." },
		pede = { "Tô criando um sabor novo! Preciso de {n} {item}.", "Me ajuda? {n} {item}. Prometo que não é estranho. É um pouco." },
		falta = { "Falta {falta}. O sabor tá com gosto de quase.", "Hmmm… mais {falta}." },
		obrigado = { "Prova! Prova! Cuidado que gela o pensamento.", "Sabor '{nome}'! Tem gosto de correr." },
		descansa = { "A máquina tá fazendo brrrr. Eu também.", "Espera gelar. Isso é a parte difícil." },
		chuva = "Chuva aqui já chega com casquinha.", noite = "De noite eu deito na neve e finjo que sou morro.", bicho = "O {bicho} pode lamber de graça. Você, não.",
		amigo = { "Eu tenho pé grande. Eu sei. Já tiraram foto. Saí tremida.", "Embaixo do gelo tem uma luz que acende às seis. É a lâmpada da geladeira.", "Você foi o primeiro que não correu. Guardei um picolé pra você. Há quatro anos." },
	},
	{
		id = "caldo", nome = "Mestre Caldo", oficio = "bicho-papão aposentado", regiao = "panelao", raio = 290, lado = 1, tam = 1, cor = rgb(138, 106, 176), tom = 1,
		ombro = v(0.98, 2.65, 0), cabeca = v(0, 3.35, 0), extra = v(0, 0, -2.15), pet = v(-1, 2.92, -0.05), petNome = "Pitada", corpo = v(3.4, 5.4, 5),
		quer = { { "feijao", 3 }, { "dente", 2 }, { "pimenta", 2 } }, agrado = "caldo", premio = "caldo de sustança: Força de verdade, na hora",
		oi = { "Eu assustava criança. Aí uma pediu pra eu cozinhar. Chorei.", "Minha receita tem um ingrediente secreto. É o Pitada. Ele só mexe, calma.", "Senta. Não tem cadeira. Senta assim mesmo." },
		pede = { "O tacho tá triste. Quer {n} {item}. Eu também.", "Traz {n} {item} e tu nunca mais apanha de vento." },
		falta = { "Falta {falta}. Tacho não gosta de metade.", "Hmpf. Mais {falta}." },
		obrigado = { "BEBE. Tudo. Raspa o fundo. Isso é sustança.", "Hohoho! Olha o muque aparecendo!" },
		descansa = { "Tá apurando. Caldo bom não olha relógio.", "Barriga cheia, fogo baixo. Depois a gente conversa." },
		chuva = "Tampa o tacho! Caldo com chuva vira sopa!", noite = "De noite eu ainda olho embaixo da cama. Costume.", bicho = "Relaxa, {bicho}. Eu só cozinho vegetal. Hoje.",
		amigo = { "Meu último susto foi num espelho. Me aposentei no dia seguinte.", "Tem uma panela aqui que ninguém abre. Ela é que abre a gente.", "O Pitada um dia vai ser chef. Já me manda calar a boca igualzinho." },
	},
	{
		id = "severino", nome = "Severino Goiva", oficio = "saiu de um cordel", regiao = "sertao", raio = 290, lado = -1, tam = 0.95, cor = rgb(210, 69, 46), tom = 1,
		ombro = v(0.74, 2.85, 0), cabeca = v(0, 3.5, 0), extra = v(0.28, 1.95, -0.82), pet = v(-1.3, 0, -0.45), petNome = "Triângulo", corpo = v(2.5, 5.6, 2.2),
		quer = { { "caco", 2 }, { "figo", 3 }, { "ipe", 3 } }, agrado = "verso", premio = "um verso com o seu nome e 1 ficha da quermesse",
		oi = { "Fui cortado na madeira e impresso torto. Mas canto reto.", "Me falta cor, me sobra corda.", "O Triângulo é tatu e é músico. Nas duas coisas ele se enrola." },
		pede = { "Verso bom custa {n} {item}. Verso ruim eu dou de graça.", "Traz {n} {item} que eu boto teu nome na rima." },
		falta = { "Falta {falta} pra fechar a estrofe.", "Rimou, mas não fechou. {falta} a mais." },
		obrigado = { "{nome} saiu do quintal / com a luva e a coragem. / Quem quiser roubar teu ovo / vai voltar sem a bagagem!", "Vinha {nome} pela estrada, / o gambá vinha também. / Um soco só, bem no meio: / o gambá não veio, não vem!", "{bicho} mais {nome}, juntos, / é dupla de respeitar: / um choca, o outro derruba, / e a poeira vai cantar!" },
		descansa = { "Tô afinando. A viola e eu.", "A rima foi tomar água." },
		chuva = "Chuva no sertão! Pera, deixa eu chorar e tocar ao mesmo tempo.", noite = "Lua cheia, corda bamba: é hora de moda triste.", bicho = "{bicho}… {bicho}… rima com quê? Me dá um tempo.",
		amigo = { "Quem me cortou na madeira esqueceu de fazer minha sombra. Repara.", "Existe um cordel que conta teu fim. Rasguei a última página pra ti.", "Um dia tu também vira folheto. Eu já escolhi a capa." },
	},
	{
		id = "genaro", nome = "Genaro", oficio = "espantalho com medo de corvo", regiao = "milharal", raio = 290, lado = 1, tam = 0.98, cor = rgb(184, 67, 46), tom = 1,
		ombro = v(0.78, 2.8, 0), cabeca = v(0, 3.4, 0), pet = v(-1.35, 3.12, -0.06), petNome = "Não", corpo = v(2.4, 5.8, 2),
		quer = { { "semente", 3 }, { "pipoca", 3 }, { "agulha", 1 } }, agrado = "guarda", premio = "gambá nenhum chega perto do seu ninho por 2 minutos",
		oi = { "Ele tá no meu braço? Não fala. Só pisca. ELE TÁ, NÉ?", "O nome dele é Não. Porque é o que eu grito.", "Trabalhei trinta anos espantando passarinho. Nunca espantei um." },
		pede = { "Se eu der {n} {item} pro Não, ele me deixa em paz. Me ajuda!", "{n} {item}. Rápido. Ele tá me olhando." },
		falta = { "Falta {falta}! Ele percebeu! ELE PERCEBEU!", "Só isso? Falta {falta}. Ai, ai, ai." },
		obrigado = { "Ele aceitou! Como agrado, vou ficar de olho no teu ninho. De um olho só.", "Ufa. Deixa teu ninho comigo: gambá eu não tenho medo. Muito." },
		descansa = { "Ele dormiu. Fala baixo. FALA BAIXO.", "Tô de folga. Espantalho de folga é só um casaco." },
		chuva = "Palha molhada pesa! Me ajuda a levantar! Não? Tá bom.", noite = "De noite ele abre os olhos. Os dois. Todos.", bicho = "O {bicho} morde? Não? Ele podia morder o corvo? Só uma vez?",
		amigo = { "Um botão do meu olho veio de um casaco. O casaco ainda me procura.", "Uma coruja branca passa rasgando pano. Quando ela passa, o Não me abraça.", "Tá bom, eu confesso: se ele for embora eu vou sentir falta. Não conta pra ele." },
	},
} :: { Morador }

local por: { [string]: Morador } = {}
for _, m in Moradores.List do
	por[m.id] = m
end
function Moradores.get(id: string): Morador?
	return por[id]
end

-- pedido da vez: roda conforme os favores já feitos
function Moradores.pedido(m: Morador, favores: number): (string, number)
	local q = m.quer[favores % #m.quer + 1]
	return q[1] :: string, q[2] :: number
end

-- 0 a 3 corações
function Moradores.amizade(favores: number): number
	local n = 0
	for _, k in Moradores.AMIZADE do
		if favores >= k then
			n += 1
		end
	end
	return n
end

return Moradores

--!strict
-- Bichos novos: UMA ficha por bicho. Daqui saem o álbum (Trecos), a aura e o poder (Poderes), o jeito de andar,
-- as manias (Vida), a palavra do carinho e o que cada mania solta (Fx). Para criar outro bicho: esculpir,
-- subir a malha e escrever a ficha aqui. Quem nasce de qual ovo fica em shared/Ovos.

export type Solta = { f: string, c: Color3, n: number, y: number, c2: Color3?, som: string? }
export type Ficha = {
	id: string, name: string, rarity: string, income: number, blurb: string,
	aura: string, forma: string, cor: Color3, cor2: Color3,
	poder: { kind: string, value: number, text: string }?,
	gait: string, speed: number, beat: number, height: number,
	idle: string, more: { string }, -- mania principal e as outras
	pet: string, word: string, -- o que faz e o que diz quando ganha carinho
	night: boolean?, -- não dorme de noite
	wet: string?, -- o que faz na chuva
	brave: string?, -- o que faz quando troveja (nil = se assusta)
	mania: { [string]: Solta }?,
}
local rgb = Color3.fromRGB

local LIST: { Ficha } = {
	-- comuns
	{ id = "calango", name = "Calango de Varal", rarity = "comum", income = 2, blurb = "Toma sol até a roupa secar.",
		aura = "mata", forma = "folha", cor = rgb(120, 200, 90), cor2 = rgb(240, 220, 120),
		gait = "prowl", speed = 4.6, beat = 15, height = 0.06, idle = "sway", more = { "proud", "chase", "yawn" }, pet = "stretch", word = "BALANÇA A CABEÇA", wet = "scared" },
	{ id = "sapo", name = "Sapo Seresteiro", rarity = "comum", income = 2, blurb = "Desafina com sentimento.",
		aura = "sabao", forma = "nota", cor = rgb(150, 180, 80), cor2 = rgb(240, 220, 140),
		gait = "hop", speed = 2.6, beat = 4.5, height = 1.7, idle = "dance", more = { "gossip", "cry", "puddle" }, pet = "melt", word = "FOI, NÃO FOI!", night = true, wet = "dance",
		mania = { dance = { f = "nota", c = rgb(150, 190, 70), n = 6, y = 4 } } },
	{ id = "joaninha", name = "Joaninha Dominó", rarity = "comum", income = 2, blurb = "Conta as pintas. Bateu.",
		aura = "encanto", forma = "coracao", cor = rgb(230, 60, 60), cor2 = rgb(40, 30, 40),
		gait = "inch", speed = 2.2, beat = 7, height = 0, idle = "spin", more = { "shy", "loop", "tickle" }, pet = "shy", word = "BATI!", wet = "peek" },
	{ id = "caramelo", name = "Caramelo", rarity = "comum", income = 3, blurb = "É de todo mundo. Agora é seu.",
		aura = "encanto", forma = "coracao", cor = rgb(230, 160, 80), cor2 = rgb(230, 60, 70),
		gait = "gallop", speed = 4.8, beat = 12, height = 0.4, idle = "chase", more = { "lick", "cheer", "pounce", "yawn" }, pet = "cheer", word = "AU AU! ♥", wet = "shake",
		mania = { cheer = { f = "coracao", c = rgb(240, 120, 90), n = 5, y = 4.4 }, chase = { f = "fumaca", c = rgb(226, 206, 170), n = 5, y = 0.3 } } },
	{ id = "sagui", name = "Sagui Ladrão de Banana", rarity = "comum", income = 3, blurb = "Se sumiu fruta, foi ele.",
		aura = "mata", forma = "folha", cor = rgb(255, 214, 60), cor2 = rgb(110, 190, 90),
		gait = "hop", speed = 4.4, beat = 11, height = 1.1, idle = "peek", more = { "laugh", "hang", "shake" }, pet = "laugh", word = "CADÊ A BANANA?", wet = "hang",
		mania = { peek = { f = "semente", c = rgb(255, 214, 60), n = 4, y = 3 } } },
	-- raros
	{ id = "preguica", name = "Preguiça Pontual", rarity = "raro", income = 5, blurb = "Chega sempre. Amanhã.",
		aura = "mata", forma = "folha", cor = rgb(140, 190, 90), cor2 = rgb(200, 180, 140),
		gait = "waddle", speed = 0.5, beat = 1.2, height = 0.06, idle = "yawn", more = { "sigh", "hang", "stretch" }, pet = "hug", word = "JÁ… VOU… GOSTAR…", wet = "yawn", brave = "yawn" },
	{ id = "queroquero", name = "Quero-Quero Juiz", rarity = "raro", income = 8, blurb = "Apita tudo. Até espirro.",
		aura = "vento", forma = "pena", cor = rgb(255, 255, 255), cor2 = rgb(230, 40, 50),
		gait = "waddle", speed = 4.0, beat = 14, height = 0.1, idle = "proud", more = { "tantrum", "peck", "crow" }, pet = "proud", word = "FALTA! …DE CARINHO", wet = "tantrum", brave = "tantrum",
		mania = { tantrum = { f = "pena", c = rgb(230, 40, 50), n = 6, y = 4 } } },
	{ id = "tatubola", name = "Tatu-Bola Craque", rarity = "raro", income = 9, blurb = "Joga em todas. É a bola.",
		aura = "encanto", forma = "estrela", cor = rgb(255, 214, 60), cor2 = rgb(40, 160, 80),
		gait = "roll", speed = 4.2, beat = 1.4, height = 0, idle = "shy", more = { "spin", "chase", "cheer" }, pet = "tickle", word = "GOOOL!", wet = "spin" },
	{ id = "maritaca", name = "Maritaca Fofoqueira", rarity = "raro", income = 9, blurb = "Ela viu. Ela ouviu. Ela contou.",
		aura = "ipe", forma = "pena", cor = rgb(255, 120, 180), cor2 = rgb(100, 200, 90),
		gait = "fly", speed = 3.4, beat = 11, height = 0.8, idle = "gossip", more = { "laugh", "peek", "gossip" }, pet = "gossip", word = "MENINA, NEM TE CONTO!", wet = "tantrum",
		mania = { gossip = { f = "nota", c = rgb(255, 110, 170), n = 6, y = 4.4 } } },
	{ id = "tamandua", name = "Tamanduá de Cachecol", rarity = "raro", income = 12, blurb = "Aspira formiga e guarda rancor.",
		aura = "vento", forma = "semente", cor = rgb(60, 40, 36), cor2 = rgb(230, 70, 60),
		gait = "waddle", speed = 1.8, beat = 4, height = 0.12, idle = "peck", more = { "hug", "arch", "sigh" }, pet = "hug", word = "SNIF… AMIGO", wet = "shiver",
		mania = { peck = { f = "semente", c = rgb(50, 34, 30), n = 9, y = 0.5 } } },
	-- épicos
	{ id = "urubu", name = "Sr. Urubu de Fraque", rarity = "epico", income = 42, blurb = "Antiguidades e assuntos encerrados.",
		aura = "sombra", forma = "pena", cor = rgb(46, 38, 54), cor2 = rgb(200, 162, 74),
		gait = "stomp", speed = 1.3, beat = 3.2, height = 0.1, idle = "proud", more = { "zen", "stretch", "peek" }, pet = "proud", word = "SEUS SENTIMENTOS.", night = true, wet = "stretch", brave = "proud" },
	{ id = "loboguara", name = "Lobo-Guará", rarity = "epico", income = 44, blurb = "Pernas demais, uivo de menos.",
		aura = "fogo", forma = "brasa", cor = rgb(255, 130, 50), cor2 = rgb(255, 214, 120),
		gait = "gallop", speed = 5.4, beat = 7, height = 0.5, idle = "stretch", more = { "sway", "pounce", "crow" }, pet = "nuzzle", word = "UHF…", night = true, wet = "shake" },
	{ id = "arara", name = "Arara Rainha", rarity = "epico", income = 48, blurb = "A avenida é dela. O resto é calçada.",
		aura = "ipe", forma = "pena", cor = rgb(255, 60, 140), cor2 = rgb(255, 210, 60),
		gait = "frevo", speed = 2.6, beat = 8, height = 0.7, idle = "dance", more = { "proud", "spin", "frevo" }, pet = "frevo", word = "NOTA DEZ!", wet = "proud",
		mania = { dance = { f = "estrela", c = rgb(255, 60, 140), n = 9, y = 4.4, c2 = rgb(60, 200, 255) }, frevo = { f = "pena", c = rgb(60, 120, 255), n = 7, y = 4, c2 = rgb(255, 210, 60) } } },
	{ id = "jacare", name = "Jacaré do Breu", rarity = "epico", income = 50, blurb = "Você achou que era um tronco.",
		aura = "peconha", forma = "bolha", cor = rgb(120, 210, 70), cor2 = rgb(20, 60, 40),
		gait = "slither", speed = 1.6, beat = 2.6, height = 0.05, idle = "yawn", more = { "zen", "pounce", "peek" }, pet = "yawn", word = "CLAC. (QUASE)", night = true, wet = "melt", brave = "zen",
		mania = { yawn = { f = "bolha", c = rgb(130, 220, 80), n = 7, y = 2.4 } } },
	{ id = "mariposa", name = "Mariposa Bruxa", rarity = "epico", income = 58, blurb = "Pousou na parede. Alguém se arrepiou.",
		aura = "noite", forma = "estrela", cor = rgb(170, 110, 230), cor2 = rgb(90, 60, 120),
		gait = "fly", speed = 1.8, beat = 3, height = 1.9, idle = "phase", more = { "hang", "spin", "shy" }, pet = "shy", word = "PÓ DE LUA", night = true, wet = "hang",
		mania = { phase = { f = "estrela", c = rgb(180, 120, 240), n = 9, y = 4 } } },
	-- lendários
	{ id = "rasgamortalha", name = "Rasga-Mortalha", rarity = "lendario", income = 220, blurb = "Ouviu pano rasgando? Era ela.",
		aura = "maldito", forma = "pena", cor = rgb(150, 40, 60), cor2 = rgb(30, 22, 40),
		poder = { kind = "cadeado", value = 25, text = "Ninguém chega perto do ninho dela: cadeado dura +25 s" },
		gait = "float", speed = 2.0, beat = 1.4, height = 1.6, idle = "arch", more = { "peek", "phase", "crow" }, pet = "zen", word = "…CRÁÁÁSH.", night = true, wet = "arch", brave = "crow",
		mania = { arch = { f = "pena", c = rgb(40, 30, 50), n = 8, y = 4, c2 = rgb(150, 40, 60) } } },
	{ id = "oncapreta", name = "Onça da Meia-Noite", rarity = "lendario", income = 230, blurb = "O céu apagou. Era ela passando.",
		aura = "noite", forma = "estrela", cor = rgb(140, 240, 210), cor2 = rgb(40, 40, 110),
		poder = { kind = "choca", value = 0.3, text = "Noite sem fim no ninho: ovos chocam 30% mais rápido" },
		gait = "prowl", speed = 3.0, beat = 5, height = 0.1, idle = "pounce", more = { "lick", "arch", "stretch" }, pet = "purr", word = "RRRRON…", night = true, wet = "lick", brave = "arch",
		mania = { arch = { f = "estrela", c = rgb(140, 240, 210), n = 8, y = 4 } } },
	{ id = "lobisomem", name = "Lobisomem de Sexta", rarity = "lendario", income = 240, blurb = "Segunda a quinta é contador.",
		aura = "sangue", forma = "vento", cor = rgb(190, 40, 40), cor2 = rgb(255, 230, 160),
		poder = { kind = "forca", value = 5, text = "Lua cheia no sangue: +5 de Força por segundo" },
		gait = "stomp", speed = 3.6, beat = 6, height = 0.3, idle = "crow", more = { "tantrum", "shake", "chase" }, pet = "nuzzle", word = "NÃO CONTA PRA NINGUÉM", night = true, wet = "shake", brave = "crow",
		mania = { crow = { f = "vento", c = rgb(255, 230, 160), n = 8, y = 5 } } },
	-- míticos
	{ id = "mapinguari", name = "Mapinguari", rarity = "mitico", income = 1200, blurb = "Um olho te vê. A boca, na barriga, te espera.",
		aura = "peconha", forma = "folha", cor = rgb(120, 170, 50), cor2 = rgb(170, 40, 30),
		poder = { kind = "forca", value = 14, text = "Braço de árvore: +14 de Força por segundo" },
		gait = "stomp", speed = 1.5, beat = 2.6, height = 0.7, idle = "tantrum", more = { "yawn", "proud", "arch" }, pet = "proud", word = "GRRRUUUM. (GOSTOU)", night = true, wet = "proud", brave = "tantrum",
		mania = { tantrum = { f = "folha", c = rgb(110, 150, 50), n = 12, y = 1 }, yawn = { f = "fumaca", c = rgb(150, 190, 90), n = 10, y = 2.6 } } },
	{ id = "boiuna", name = "Boiúna", rarity = "mitico", income = 1500, blurb = "O barco com luz no meio do rio não é barco.",
		aura = "agua", forma = "gota", cor = rgb(60, 220, 190), cor2 = rgb(10, 60, 70),
		poder = { kind = "renda", value = 0.4, text = "O rio inteiro trabalha: o ninho rende 40% a mais" },
		gait = "slither", speed = 3.0, beat = 1.6, height = 0.25, idle = "phase", more = { "sway", "arch", "zen" }, pet = "sway", word = "SSSSUBA A BORDO", night = true, wet = "sway", brave = "phase",
		mania = { sway = { f = "gota", c = rgb(80, 230, 200), n = 12, y = 4.4 }, phase = { f = "bolha", c = rgb(160, 255, 230), n = 10, y = 3 } } },
}

local Novos = {}
Novos.list = LIST
return Novos

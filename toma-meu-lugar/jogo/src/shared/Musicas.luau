--!strict
-- As músicas do jogo: faixas gravadas por músicos de verdade, do acervo da APM Music que o Roblox
-- libera para qualquer jogo (criador APMOfficial). Nenhuma foi copiada para cá: só o número dela.
-- Todas sem voz: cada uma passou pelo detector (ferramentas-teste/canta.py; acima de 1% não entra).
-- `volume` já deixa todas com a mesma altura (medidas uma a uma; alvo de fundo: -27 dB).

export type Faixa = { id: number, nome: string, disco: string, volume: number }

local Musicas: { [string]: { Faixa } } = {
	quintal = {
		{ id = 1836174971, nome = "Delicate Choro", disco = "Sound of Rio", volume = 0.45 },
		{ id = 1837233997, nome = "Guaranha", disco = "Brazilian Miniatures", volume = 0.16 },
	},
	feira = {
		{ id = 1836174667, nome = "Soothing Bossa", disco = "Sound of Rio", volume = 0.25 },
		{ id = 1837070127, nome = "Prima Bossa Nova", disco = "Kitsch Lush Strings", volume = 0.18 },
	},
	mata = {
		{ id = 1837234016, nome = "Florestada", disco = "Brazilian Miniatures", volume = 0.25 },
		{ id = 1845925642, nome = "The Enigmatic Amazon", disco = "The Ethnic Sampler 6", volume = 0.28 },
	},
	igarape = {
		{ id = 1836174914, nome = "Reflective Nature", disco = "Sound of Rio", volume = 0.56 },
		{ id = 1837234090, nome = "Horizonte", disco = "Brazilian Miniatures", volume = 0.16 },
	},
	serra = {
		{ id = 1836426865, nome = "High Andes", disco = "South America", volume = 0.35 },
		{ id = 1846072471, nome = "Contre Jour B", disco = "Scenic Panpipe", volume = 0.25 },
	},
	freezer = {
		{ id = 1838649967, nome = "Music Box", disco = "Kids Story", volume = 0.32 },
		{ id = 9045483176, nome = "Spinning Mobile (a)", disco = "Baby Acoustic", volume = 0.40 },
	},
	panelao = {
		{ id = 89526375621825, nome = "Lazy Swing", disco = "Gypsy Jazz Bounce", volume = 0.20 },
		{ id = 121931626608554, nome = "Drifting Home", disco = "Gypsy Jazz Bounce", volume = 0.20 },
	},
	sertao = {
		{ id = 1847532986, nome = "Soft Levitation A", disco = "Open Spaces: Dobro & Swiss Hang", volume = 0.18 },
		{ id = 1847533682, nome = "Solitary Mood A", disco = "Open Spaces: Dobro & Swiss Hang", volume = 0.20 },
	},
	milharal = {
		{ id = 9043323476, nome = "Woodland Walks", disco = "Playful Pizzicato Vol. 2", volume = 0.40 },
		{ id = 1836981663, nome = "Out Of The Woods", disco = "Folky Tunes", volume = 0.50 },
	},
	noite = {
		{ id = 9045483584, nome = "Nightlight (a)", disco = "Baby Acoustic", volume = 0.40 },
		{ id = 9045485263, nome = "Sleepy Head (b)", disco = "Baby Acoustic", volume = 0.40 },
	},
	chuva = {
		{ id = 1846357110, nome = "Rainy Season", disco = "Guitar Textures", volume = 0.35 },
		{ id = 1840439619, nome = "The Gentle Rain", disco = "Screenplay 3", volume = 0.45 },
	},
	ringue = {
		{ id = 9047433275, nome = "Capoeira de Biriba", disco = "Brazil States of Mind", volume = 0.20 },
	},
}

return Musicas

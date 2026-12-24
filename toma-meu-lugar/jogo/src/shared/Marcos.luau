--!strict
-- Os MARCOS: um lugar inesquecível em cada canto vazio do mundo, cada um com a brincadeira dele.
-- Aqui ficam só endereço, medida e conta. O servidor (Systems/Marcos) confere e paga; o celular (Controllers/Marcos)
-- desenha com a mesma conta, então telefone, chaleira e pinguim funcionam igual para todo mundo sem gastar rede.
--   orelhão que cacareja · pinguim do "batatinha frita" · galinhossauro que vira xilofone · chaleira que atira para o alto
--   disco de tampa de panela · jacaré que engole e cospe · pau de sebo com sino na ponta · gruta em que o soco é lanterna (shared/Gruta)

local Marcos = {}

export type Marco = { id: string, regiao: string, nome: string, frase: string, x: number, z: number, y: number, raio: number, faixa: number }

Marcos.List = {
	{ id = "orelhao", regiao = "mata", nome = "Orelhão Choco", frase = "Se tocar, atenda. Sempre é para você.", x = 380, z = 830, y = 17, raio = 13, faixa = 12 },
	{ id = "pinguim", regiao = "freezer", nome = "Pinguim da Batatinha", frase = "Ande enquanto ele canta. Vire estátua quando ele olhar.", x = -670, z = -490, y = 63, raio = 37, faixa = 18 },
	{ id = "osso", regiao = "sertao", nome = "Galinhossauro", frase = "Cada costela é uma nota. Soque para tocar.", x = 420, z = -780, y = 32, raio = 32, faixa = 14 },
	{ id = "chaleira", regiao = "panelao", nome = "Chaleira Nervosa", frase = "Quando apitar, esteja em cima da tampa.", x = -190, z = -800, y = 91, raio = 17, faixa = 14 },
	{ id = "disco", regiao = "milharal", nome = "Tampa Voadora", frase = "Fique parado na luz. Ela sabe onde tem ovo bom.", x = 840, z = -370, y = 19, raio = 20, faixa = 12 },
	{ id = "jacare", regiao = "igarape", nome = "Jacaré Escorregador", frase = "Entra pela boca e sai pela língua.", x = -450, z = 830, y = 2, raio = 24, faixa = 14 },
	{ id = "sebo", regiao = "feira", nome = "Pau de Sebo", frase = "Bata no SOCO sem parar para subir. O sino está lá em cima.", x = 830, z = 330, y = 20, raio = 15, faixa = 12 },
	{ id = "gruta", regiao = "serra", nome = "Gruta do Eco", frase = "No escuro, o soco é lanterna. Mas não acorde ninguém.", x = -640, z = 500, y = 43, raio = 12, faixa = 10 },
} :: { Marco }

local porId: { [string]: Marco } = {}
for _, m in Marcos.List do
	porId[m.id] = m
end
function Marcos.get(id: string): Marco?
	return porId[id]
end

-- de frente para o centro do mundo: quem chega andando do quintal vê o rosto
function Marcos.frame(m: Marco): CFrame
	local at = Vector3.new(m.x, m.y, m.z)
	return CFrame.lookAt(at, Vector3.new(0, m.y, 0))
end

Marcos.ACHOU = 34 -- a essa distância da beirada o lugar conta como descoberto
Marcos.DESCANSO = 300 -- segundos até o mesmo marco pagar moedas de novo; a ficha é uma por dia em cada um

------------------------------------------------------------------ medidas das peças
Marcos.K = { orelhao = 2.6, pinguim = 5.2, osso = 3, chaleira = 3.2, disco = 4, jacare = 4, sebo = 2.1, gruta = 4.7 } :: { [string]: number }

------------------------------------------------------------------ pinguim: a música sai da hora do servidor
-- blocos de 40 s sempre completos; dentro de cada um as cantorias têm tamanhos sorteados pelo número do bloco
Marcos.PINGUIM = { BLOCO = 40, VOLTAS = 8, VIRA = 0.55, OLHA = 1.7, FOLGA = 0.45, LARG = 13, PARTIDA = -29, CHEGADA = 12, PASSO = 0.42 }
local blocos: { [number]: { number } } = {}
local function cantos(n: number): { number }
	local b = blocos[n]
	if not b then
		local Q = Marcos.PINGUIM
		local rng = Random.new(n * 7919 + 13)
		local livre = Q.BLOCO - Q.VOLTAS * (Q.VIRA * 2 + Q.OLHA)
		b = {}
		local soma = 0
		for i = 1, Q.VOLTAS do
			b[i] = rng:NextNumber(0.6, 1.5)
			soma += b[i]
		end
		for i = 1, Q.VOLTAS do
			b[i] *= livre / soma
		end
		table.clear(blocos)
		blocos[n] = b
	end
	return b
end
-- fase, quanto já passou dela, quanto ela dura, número da volta
function Marcos.pinguim(t: number): (string, number, number, number)
	local Q = Marcos.PINGUIM
	local n = math.floor(t / Q.BLOCO)
	local x = t - n * Q.BLOCO
	for i, canta in cantos(n) do
		local volta = n * Q.VOLTAS + i
		if x < canta then
			return "canta", x, canta, volta
		end
		x -= canta
		if x < Q.VIRA then
			return "vira", x, Q.VIRA, volta
		end
		x -= Q.VIRA
		if x < Q.OLHA then
			return "olha", x, Q.OLHA, volta
		end
		x -= Q.OLHA
		if x < Q.VIRA then
			return "desvira", x, Q.VIRA, volta
		end
		x -= Q.VIRA
	end
	return "canta", 0, 1, (n + 1) * Q.VOLTAS
end
-- 0 = de costas, 1 = encarando a pista
function Marcos.cara(t: number): number
	local f, u, d = Marcos.pinguim(t)
	if f == "olha" then
		return 1
	elseif f == "canta" then
		return 0
	end
	local k = u / d
	k = k * k * (3 - 2 * k)
	return if f == "vira" then k else 1 - k
end
-- onde a pessoa está na pista (ponto já no referencial do marco)
function Marcos.naPista(p: Vector3): string?
	local Q = Marcos.PINGUIM
	if math.abs(p.X) > Q.LARG or p.Y < -4 or p.Y > 16 then
		return nil
	elseif p.Z < Q.PARTIDA and p.Z > Q.PARTIDA - 12 then
		return "partida"
	elseif p.Z >= Q.CHEGADA and p.Z < Q.CHEGADA + 6 then
		return "chegada"
	elseif p.Z >= Q.PARTIDA and p.Z < Q.CHEGADA then
		return "pista"
	end
	return nil
end

------------------------------------------------------------------ chaleira
Marcos.CHALEIRA = { VOLTA = 18, APITA = 13.6, SOLTA = 16, TOPO = 9.4, RAIO = 4.6, FORCA = 118, DESCE = -16 }
-- "ferve" | "apita" | "solta", e quantos segundos faltam para soltar
function Marcos.chaleira(t: number): (string, number, number)
	local Q = Marcos.CHALEIRA
	local n = math.floor(t / Q.VOLTA)
	local x = t - n * Q.VOLTA
	return if x < Q.APITA then "ferve" elseif x < Q.SOLTA then "apita" else "solta", Q.SOLTA - x, n
end
function Marcos.naTampa(p: Vector3): boolean
	local Q = Marcos.CHALEIRA
	return p.X * p.X + p.Z * p.Z < Q.RAIO * Q.RAIO and p.Y > Q.TOPO - 1.5 and p.Y < Q.TOPO + 7
end

------------------------------------------------------------------ galinhossauro
Marcos.OSSO = { COMECO = 3, FIM = 6, ENTRE = 0.62, ANTES = 0.9, PRAZO = 9, LONGE = 48 }
-- costelas no referencial do marco: { altura da vértebra, z, tamanho }
Marcos.COSTELAS = { { 3, -4.2, 1.25 }, { 3.15, -2.4, 1.35 }, { 3.15, -0.6, 1.35 }, { 3, 1.2, 1.25 }, { 2.6, 3, 1.1 } }
Marcos.CORES = { Color3.fromRGB(236, 74, 62), Color3.fromRGB(250, 176, 44), Color3.fromRGB(96, 190, 92), Color3.fromRGB(58, 160, 214), Color3.fromRGB(170, 104, 206) }
-- quanto dura mostrar uma sequência de n notas
function Marcos.mostra(n: number): number
	return Marcos.OSSO.ANTES + n * Marcos.OSSO.ENTRE
end

------------------------------------------------------------------ disco
Marcos.DISCO = { ALTO = 25, RAIO = 6, ESPERA = 1.1, SOBE = 1.7, DESCANSO = 90 }

------------------------------------------------------------------ jacaré: o caminho de quem foi engolido (referencial do marco)
Marcos.JACARE = { TOPO = Vector3.new(0, 13.2, -1.5), BOCA = Vector3.new(0, 5.4, -13), GOELA = Vector3.new(0, 6.4, 0), RABO = Vector3.new(0, 6, 9), TEMPO = 3.1, CUSPE = 1.9, DESCANSO = 3 }
function Marcos.engolido(de: Vector3, t: number): Vector3
	local Q = Marcos.JACARE
	local function reta(a: Vector3, b: Vector3, u: number): Vector3
		return a:Lerp(b, u * u * (3 - 2 * u))
	end
	if t < 0.55 then -- pulo para a boca
		local u = t / 0.55
		return de:Lerp(Q.BOCA, u) + Vector3.new(0, 7 * u * (1 - u), 0)
	elseif t < 1 then -- goela adentro
		return reta(Q.BOCA, Q.GOELA, (t - 0.55) / 0.45)
	elseif t < 1.45 then -- até o rabo
		return reta(Q.GOELA, Q.RABO, (t - 1) / 0.45) + Vector3.new(0, math.sin((t - 1) * 24) * 0.6, 0)
	elseif t < Q.CUSPE then -- soluço: volta tudo
		return reta(Q.RABO, Q.BOCA, (t - 1.45) / (Q.CUSPE - 1.45))
	end
	return Q.BOCA
end

------------------------------------------------------------------ pau de sebo
Marcos.SEBO = { TOPO = 17.5, PUXA = 0.85, DESLIZA = 1.5, PESA = 0.12, RAIO = 1.5, PEGA = 9, FESTA = 2.6 }
-- escorrega mais quanto mais alto: lá em cima o sebo é fresco
function Marcos.desliza(h: number, dt: number): number
	local Q = Marcos.SEBO
	return math.max(0, h - (Q.DESLIZA + h * Q.PESA) * dt)
end

------------------------------------------------------------------ quem liga no orelhão ({ovo} e {onde} são trocados)
Marcos.LIGACOES = {
	"Alô? É da granja? Não? Então anota aí: caiu {ovo} {onde}. Eu ia buscar, mas meu ônibus passou.",
	"Có… quer dizer, bom dia! Aqui é uma pessoa normal, sem pena nenhuma. Tem {ovo} dando sopa {onde}.",
	"Mãe, tô bem, já almocei. Ah, não é a mãe? Já que atendeu: vi {ovo} {onde}.",
	"Pesquisa rápida, uma pergunta só: você sabia que tem {ovo} {onde}? Obrigado pela participação.",
	"Fala baixo que a Geladeira escuta. {ovo}, {onde}. Eu nunca liguei.",
	"Aqui é da central de ovos perdidos. Perderam {ovo} {onde}. Quem achar primeiro assina o recibo.",
	"Trote! …Tá, desculpa, agora é sério: {ovo}, {onde}. Pode ir que eu espero na linha.",
	"Deixe seu recado depois do cocoricó. Mentira, o recado é meu: {ovo} {onde}.",
}
Marcos.OCUPADO = {
	"Tu… tu… tu… Ocupado. A galinha está fofocando com a tia do interior.",
	"Suas fichas de telefone acabaram. Nem existe ficha de telefone. Tente daqui a pouco.",
	"Sua ligação é muito importante para nós. Continue na linha até o ovo chocar.",
}

return Marcos

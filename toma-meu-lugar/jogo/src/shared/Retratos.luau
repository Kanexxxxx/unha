--!strict
-- GERADO por ferramentas-teste/esculpir/retratos_album.py. Retrato de cada bicho, 36 por folha (6 x 6, 168 px).
-- Uma imagem só no lugar de dezenas de quadros 3D: o álbum abre na hora no celular.
local FOLHAS = { "rbxassetid://139437205685172", "rbxassetid://94780748115746", "rbxassetid://75495678496892" }
local LADO = 168
local ONDE: { [string]: { number } } = {
	anta = { 1, 0, 0 },
	arara = { 1, 168, 0 },
	arraia = { 1, 336, 0 },
	barata = { 1, 504, 0 },
	boifitas = { 1, 672, 0 },
	boitata = { 1, 840, 0 },
	boiuna = { 1, 0, 168 },
	boto = { 1, 168, 168 },
	brigadeiro = { 1, 336, 168 },
	cabriola = { 1, 504, 168 },
	caixadagua = { 1, 672, 168 },
	calango = { 1, 840, 168 },
	calhambeque = { 1, 0, 336 },
	capivara = { 1, 168, 336 },
	caramelo = { 1, 336, 336 },
	chinelo = { 1, 504, 336 },
	coruja = { 1, 672, 336 },
	coxinha = { 1, 840, 336 },
	curupira = { 1, 0, 504 },
	feijoada = { 1, 168, 504 },
	frevo = { 1, 336, 504 },
	galinha = { 1, 504, 504 },
	galocha = { 1, 672, 504 },
	galotempo = { 1, 840, 504 },
	gamba_head = { 1, 0, 672 },
	gatochoque = { 1, 168, 672 },
	jabuti = { 1, 336, 672 },
	jacare = { 1, 504, 672 },
	jegue = { 1, 672, 672 },
	joaninha = { 1, 840, 672 },
	lobisomem = { 1, 0, 840 },
	loboguara = { 1, 168, 840 },
	lua = { 1, 336, 840 },
	mandacaru = { 1, 504, 840 },
	mapinguari = { 1, 672, 840 },
	mariposa = { 1, 840, 840 },
	maritaca = { 2, 0, 0 },
	melancia = { 2, 168, 0 },
	morcego = { 2, 336, 0 },
	morsa = { 2, 504, 0 },
	mula = { 2, 672, 0 },
	nuvem = { 2, 840, 0 },
	oncapreta = { 2, 0, 168 },
	orelhao = { 2, 168, 168 },
	ourico = { 2, 336, 168 },
	panela = { 2, 504, 168 },
	paodequeijo = { 2, 672, 168 },
	pastel = { 2, 840, 168 },
	peixeboi = { 2, 0, 336 },
	picole = { 2, 168, 336 },
	pintolixo = { 2, 336, 336 },
	piranha = { 2, 504, 336 },
	polvo = { 2, 672, 336 },
	porcoespiga = { 2, 840, 336 },
	potefeijao = { 2, 0, 504 },
	preguica = { 2, 168, 504 },
	quati = { 2, 336, 504 },
	queroquero = { 2, 504, 504 },
	rasgamortalha = { 2, 672, 504 },
	saci = { 2, 840, 504 },
	sagui = { 2, 0, 672 },
	sanfona = { 2, 168, 672 },
	sapo = { 2, 336, 672 },
	siri = { 2, 504, 672 },
	tamandua = { 2, 672, 672 },
	tanajura = { 2, 840, 672 },
	tartaruga = { 2, 0, 840 },
	tatubola = { 2, 168, 840 },
	teju = { 2, 336, 840 },
	tucano = { 2, 504, 840 },
	ursoisopor = { 2, 672, 840 },
	urubu = { 2, 840, 840 },
	vagalume = { 3, 0, 0 },
	ventilador = { 3, 168, 0 },
}

local Retratos = {}
-- põe o retrato num ImageLabel; devolve false se o bicho ainda não tem retrato
function Retratos.poe(l: ImageLabel | ImageButton, id: string): boolean
	local q = ONDE[id]
	if not q then
		return false
	end
	l.Image = FOLHAS[q[1]]
	l.ImageRectOffset = Vector2.new(q[2], q[3])
	l.ImageRectSize = Vector2.new(LADO, LADO)
	return true
end

return Retratos

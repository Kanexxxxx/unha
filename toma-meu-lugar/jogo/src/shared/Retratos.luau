--!strict
-- GERADO por ferramentas-teste/esculpir/retratos_album.py. Retrato de cada bicho, 36 por folha (6 x 6, 168 px).
-- Uma imagem só no lugar de dezenas de quadros 3D: o álbum abre na hora no celular.
local FOLHAS = { "rbxassetid://82651590654353", "rbxassetid://122373765976206" }
local LADO = 168
local ONDE: { [string]: { number } } = {
	arara = { 1, 0, 0 },
	barata = { 1, 168, 0 },
	boitata = { 1, 336, 0 },
	boiuna = { 1, 504, 0 },
	boto = { 1, 672, 0 },
	brigadeiro = { 1, 840, 0 },
	cabriola = { 1, 0, 168 },
	caixadagua = { 1, 168, 168 },
	calango = { 1, 336, 168 },
	calhambeque = { 1, 504, 168 },
	capivara = { 1, 672, 168 },
	caramelo = { 1, 840, 168 },
	chinelo = { 1, 0, 336 },
	coxinha = { 1, 168, 336 },
	curupira = { 1, 336, 336 },
	feijoada = { 1, 504, 336 },
	frevo = { 1, 672, 336 },
	galinha = { 1, 840, 336 },
	galocha = { 1, 0, 504 },
	galotempo = { 1, 168, 504 },
	gamba_head = { 1, 336, 504 },
	gatochoque = { 1, 504, 504 },
	jacare = { 1, 672, 504 },
	jegue = { 1, 840, 504 },
	joaninha = { 1, 0, 672 },
	lobisomem = { 1, 168, 672 },
	loboguara = { 1, 336, 672 },
	lua = { 1, 504, 672 },
	mandacaru = { 1, 672, 672 },
	mapinguari = { 1, 840, 672 },
	mariposa = { 1, 0, 840 },
	maritaca = { 1, 168, 840 },
	melancia = { 1, 336, 840 },
	morcego = { 1, 504, 840 },
	morsa = { 1, 672, 840 },
	mula = { 1, 840, 840 },
	nuvem = { 2, 0, 0 },
	oncapreta = { 2, 168, 0 },
	orelhao = { 2, 336, 0 },
	panela = { 2, 504, 0 },
	paodequeijo = { 2, 672, 0 },
	pastel = { 2, 840, 0 },
	picole = { 2, 0, 168 },
	pintolixo = { 2, 168, 168 },
	piranha = { 2, 336, 168 },
	polvo = { 2, 504, 168 },
	porcoespiga = { 2, 672, 168 },
	potefeijao = { 2, 840, 168 },
	preguica = { 2, 0, 336 },
	quati = { 2, 168, 336 },
	queroquero = { 2, 336, 336 },
	rasgamortalha = { 2, 504, 336 },
	saci = { 2, 672, 336 },
	sagui = { 2, 840, 336 },
	sanfona = { 2, 0, 504 },
	sapo = { 2, 168, 504 },
	tamandua = { 2, 336, 504 },
	tanajura = { 2, 504, 504 },
	tartaruga = { 2, 672, 504 },
	tatubola = { 2, 840, 504 },
	teju = { 2, 0, 672 },
	tucano = { 2, 168, 672 },
	ursoisopor = { 2, 336, 672 },
	urubu = { 2, 504, 672 },
	vagalume = { 2, 672, 672 },
	ventilador = { 2, 840, 672 },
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

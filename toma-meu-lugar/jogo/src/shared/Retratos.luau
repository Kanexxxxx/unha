--!strict
-- GERADO por ferramentas-teste/esculpir/retratos_album.py. Retrato de cada bicho, 64 por folha (8 x 8, 128 px).
-- Uma imagem só no lugar de dezenas de quadros 3D: o álbum abre na hora no celular.
local FOLHAS = { "rbxassetid://75575570874937" }
local ONDE: { [string]: { number } } = {
	arara = { 1, 0, 0 },
	boitata = { 1, 128, 0 },
	boiuna = { 1, 256, 0 },
	boto = { 1, 384, 0 },
	brigadeiro = { 1, 512, 0 },
	caixadagua = { 1, 640, 0 },
	calango = { 1, 768, 0 },
	calhambeque = { 1, 896, 0 },
	capivara = { 1, 0, 128 },
	caramelo = { 1, 128, 128 },
	chinelo = { 1, 256, 128 },
	coxinha = { 1, 384, 128 },
	curupira = { 1, 512, 128 },
	feijoada = { 1, 640, 128 },
	frevo = { 1, 768, 128 },
	galinha = { 1, 896, 128 },
	galocha = { 1, 0, 256 },
	galotempo = { 1, 128, 256 },
	gatochoque = { 1, 256, 256 },
	jacare = { 1, 384, 256 },
	joaninha = { 1, 512, 256 },
	lobisomem = { 1, 640, 256 },
	loboguara = { 1, 768, 256 },
	lua = { 1, 896, 256 },
	mandacaru = { 1, 0, 384 },
	mapinguari = { 1, 128, 384 },
	mariposa = { 1, 256, 384 },
	maritaca = { 1, 384, 384 },
	melancia = { 1, 512, 384 },
	morcego = { 1, 640, 384 },
	mula = { 1, 768, 384 },
	nuvem = { 1, 896, 384 },
	oncapreta = { 1, 0, 512 },
	orelhao = { 1, 128, 512 },
	panela = { 1, 256, 512 },
	paodequeijo = { 1, 384, 512 },
	pastel = { 1, 512, 512 },
	picole = { 1, 640, 512 },
	piranha = { 1, 768, 512 },
	potefeijao = { 1, 896, 512 },
	preguica = { 1, 0, 640 },
	queroquero = { 1, 128, 640 },
	rasgamortalha = { 1, 256, 640 },
	saci = { 1, 384, 640 },
	sagui = { 1, 512, 640 },
	sanfona = { 1, 640, 640 },
	sapo = { 1, 768, 640 },
	tamandua = { 1, 896, 640 },
	tatubola = { 1, 0, 768 },
	tucano = { 1, 128, 768 },
	urubu = { 1, 256, 768 },
	vagalume = { 1, 384, 768 },
	ventilador = { 1, 512, 768 },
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
	l.ImageRectSize = Vector2.new(128, 128)
	return true
end

return Retratos

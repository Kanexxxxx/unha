--!strict
-- As páginas do álbum: cada lugar (ou hora, ou clima) tem a sua, e cada bicho mora em UMA. Quem não estiver em
-- nenhuma lista aparece sozinho no Terreiro, então um bicho novo nunca some do álbum.
-- Página completa: fichas na hora e o ninho rende mais para sempre (mesmo que depois nasçam bichos novos nela).

local Trecos = require(script.Parent.Trecos)

export type Pagina = { id: string, nome: string, cor: Color3, bichos: { string }, claro: boolean }
local rgb = Color3.fromRGB

local LIST: { Pagina } = {
	{ id = "terreiro", nome = "O Terreiro", cor = rgb(201, 101, 63), claro = true, bichos = { "chinelo", "calango", "coxinha", "joaninha", "sapo", "caramelo", "sagui", "brigadeiro" } },
	{ id = "varanda", nome = "Varanda", cor = rgb(38, 88, 156), claro = true, bichos = { "ventilador", "panela", "orelhao", "tatubola", "tamandua", "urubu", "preguica", "jabuti" } },
	{ id = "feira", nome = "Feira de Domingo", cor = rgb(226, 70, 44), claro = true, bichos = { "galinha", "melancia", "maritaca", "pastel", "calhambeque", "pintolixo", "polvo", "ourico" } },
	{ id = "igarape", nome = "Igarapé do Boto", cor = rgb(30, 122, 94), claro = false, bichos = { "capivara", "piranha", "tartaruga", "jacare", "anta", "boto", "boiuna" } },
	{ id = "freezer", nome = "Freezer Esquecido", cor = rgb(92, 172, 222), claro = true, bichos = { "picole", "potefeijao", "ursoisopor", "morsa", "caixadagua" } },
	{ id = "sertao", nome = "Sertão e Milharal", cor = rgb(230, 160, 60), claro = true, bichos = { "loboguara", "mandacaru", "queroquero", "porcoespiga", "jegue", "sanfona", "cabriola", "boifitas" } },
	{ id = "mata", nome = "Mata e Serra", cor = rgb(38, 104, 58), claro = false, bichos = { "tucano", "arara", "quati", "saci", "oncapreta", "curupira", "mapinguari", "teju" } },
	{ id = "panelao", nome = "Panelão", cor = rgb(120, 34, 26), claro = false, bichos = { "paodequeijo", "barata", "feijoada", "tanajura", "siri", "mula", "boitata" } },
	{ id = "noite", nome = "Bichos da Noite", cor = rgb(32, 44, 108), claro = false, bichos = { "vagalume", "coruja", "mariposa", "morcego", "rasgamortalha", "lua", "arraia", "lobisomem" } },
	{ id = "chuva", nome = "Chuva e Trovoada", cor = rgb(78, 104, 130), claro = false, bichos = { "galocha", "frevo", "peixeboi", "gatochoque", "nuvem", "galotempo" } },
}

local Paginas = {}
Paginas.List = LIST
Paginas.BONUS = 0.05 -- quanto cada página completa soma na renda do ninho

local de: { [string]: number } = {}
for i, p in LIST do
	for _, id in p.bichos do
		de[id] = i
	end
end
for _, d in Trecos.List do
	if not de[d.id] then
		table.insert(LIST[1].bichos, d.id)
		de[d.id] = 1
	end
end

function Paginas.de(id: string): number
	return de[id] or 1
end

-- quantos desta página você já tem
function Paginas.tem(p: Pagina, album: { [string]: number }): number
	local n = 0
	for _, id in p.bichos do
		if (album[id] or 0) > 0 then
			n += 1
		end
	end
	return n
end

function Paginas.fichas(p: Pagina): number
	return #p.bichos
end

function Paginas.bonus(feitas: { [string]: boolean }?): number
	local n = 0
	if feitas then
		for _, p in LIST do
			if feitas[p.id] then
				n += 1
			end
		end
	end
	return n * Paginas.BONUS
end

return Paginas

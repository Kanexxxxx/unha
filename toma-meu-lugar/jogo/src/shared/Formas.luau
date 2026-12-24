--!strict
-- Desenhos próprios usados nas auras, rastros e efeitos (feitos por ferramentas-teste/esculpir/formas.py).

local T: { [string]: string } = {
	respingo = "rbxassetid://137371675172242",
	raio = "rbxassetid://118572181911701",
	pingo = "rbxassetid://109278721461148",
	brilho = "rbxassetid://123087912216221",
	anel = "rbxassetid://91838878993719",
	bolha = "rbxassetid://81129176253337",
	brasa = "rbxassetid://92014552362530",
	chama = "rbxassetid://76461455637278",
	coracao = "rbxassetid://108697535030746",
	estrela = "rbxassetid://121568222985257",
	floco = "rbxassetid://137752915359764",
	folha = "rbxassetid://131608012850257",
	fumaca = "rbxassetid://78800228878251",
	gota = "rbxassetid://122272561257864",
	nota = "rbxassetid://116762779882466",
	pena = "rbxassetid://124740055739980",
	semente = "rbxassetid://73997798047070",
	vento = "rbxassetid://122138351262911",
	mordida = "rbxassetid://76237594395526", -- ferramentas-teste/fundos/mordida.py
	-- pedaço rasgado do chefe e pipoca (ferramentas-teste/esculpir/peda.py)
	papelao = "rbxassetid://95956788814597",
	pipoca = "rbxassetid://81035261527346",
	-- pinturas da Gruta do Eco (ferramentas-teste/esculpir/rupestre.js)
	rupestre1 = "rbxassetid://93960691443009",
	rupestre2 = "rbxassetid://137573815118277",
	rupestre3 = "rbxassetid://124033876288076",
	-- clima (ferramentas-teste/esculpir/climaimg.py)
	risco = "rbxassetid://126410167016918",
	-- poça de chuva (ferramentas-teste/esculpir/pocaimg.py)
	poca1 = "rbxassetid://97670514294557",
	poca2 = "rbxassetid://136291981428946",
	poca3 = "rbxassetid://139457905224574",
	cortina = "rbxassetid://139451778833674",
	geada1 = "rbxassetid://101717013513274",
	geada2 = "rbxassetid://121646644654600",
	halo = "rbxassetid://94989284909506",
	-- nascimento
	furo = "rbxassetid://103511108895310",
	luzmole = "rbxassetid://137842065474480",
}
local Formas = {}
Formas.list = T
function Formas.get(id: string): string
	return T[id] or T.brasa
end
-- placas do relógio e o mapa desenhado (feitos por ferramentas-teste/esculpir/icones.py)
local P: { [string]: string } = {
	sol_riso1 = "rbxassetid://83833674244829",
	sol_riso2 = "rbxassetid://114334013479236",
	sol_pisca = "rbxassetid://87445275528025",
	sol_sono = "rbxassetid://116120514930748",
	sol_oculos = "rbxassetid://131613942504514",
	sol_bocejo = "rbxassetid://136523460214709",
	sol_noiva = "rbxassetid://123093980651376",
	lua_0 = "rbxassetid://109558155871712",
	lua_1 = "rbxassetid://121444577534449",
	lua_2 = "rbxassetid://107427592115897",
	lua_3 = "rbxassetid://75781433949864",
	lua_4 = "rbxassetid://72158146571745",
	lua_5 = "rbxassetid://131441290289273",
	lua_6 = "rbxassetid://82051025195955",
	lua_7 = "rbxassetid://124470660048135",
	casca_cima = "rbxassetid://123776949101354",
	casca_baixo = "rbxassetid://136926564807451",
	roda = "rbxassetid://72112677204967",
	ficha = "rbxassetid://137797691415409",
	moedas = "rbxassetid://107975215342452",
	luva = "rbxassetid://125093410206045",
	chuva = "rbxassetid://110828228578735",
	lua = "rbxassetid://75386731161425",
	mapa = "rbxassetid://76020515565568",
	neve = "rbxassetid://122643098162057",
	sol = "rbxassetid://79719113612653",
	tempestade = "rbxassetid://95636244042088",
	vento = "rbxassetid://129371743497377",
	-- selos dos marcos (ferramentas-teste/esculpir/selo.py)
	mc_orelhao = "rbxassetid://87333101511283",
	mc_pinguim = "rbxassetid://79647069285097",
	mc_osso = "rbxassetid://110656952891118",
	mc_chaleira = "rbxassetid://137288642153412",
	mc_disco = "rbxassetid://123262588652043",
	mc_jacare = "rbxassetid://73384325850715",
	mc_sebo = "rbxassetid://109834420288904",
	mc_gruta = "rbxassetid://115112517948115",
}
-- peças das passagens das portas (ferramentas-teste/esculpir/portais.py)
local Q: { [string]: string } = {
	folhetos = "rbxassetid://106658769838126",
	folhona = "rbxassetid://73137729328927",
	frutas = "rbxassetid://130107944794042",
	geladeira = "rbxassetid://85402064086512",
	nuvem = "rbxassetid://99227601473962",
	olhos = "rbxassetid://84841080270449",
	onda = "rbxassetid://128932241410972",
	palha = "rbxassetid://70399787857483",
	peixe = "rbxassetid://103762327719059",
	pipoca = "rbxassetid://101510733613240",
	pregador = "rbxassetid://85503755027282",
	raio = "rbxassetid://97413846883704",
	regia = "rbxassetid://136599992393533",
	tampa = "rbxassetid://85191695793091",
	toldo = "rbxassetid://122905798417596",
}
Formas.portal = Q
function Formas.icon(id: string): string
	return P[id] or P.sol
end
Formas.icons = P
-- gravuras do filminho de abertura (ferramentas-teste/esculpir/filme.py)
Formas.filme = {
	geladeira = "rbxassetid://132709086567744",
	porta = "rbxassetid://139927776299770",
	cara1 = "rbxassetid://113637910206292",
	cara2 = "rbxassetid://76097694730440",
	quintal = "rbxassetid://85021665885798",
	ovo = "rbxassetid://129956418576626",
	casca1 = "rbxassetid://119554311787736",
	casca2 = "rbxassetid://139700973887320",
	bicho1 = "rbxassetid://84985904756490",
	bicho2 = "rbxassetid://139415356449189",
	bicho3 = "rbxassetid://82816620666345",
	bicho4 = "rbxassetid://111561266329578",
	bicho5 = "rbxassetid://136094638741417",
	corre1 = "rbxassetid://102849537590596",
	corre2 = "rbxassetid://107424877075706",
	gamba1 = "rbxassetid://139339482935044",
	gamba2 = "rbxassetid://108468932829766",
	gamba3 = "rbxassetid://123720359993197",
	luva = "rbxassetid://122919170365369",
	pof = "rbxassetid://100901582880192",
	mundo = "rbxassetid://91617643329468",
	ninho = "rbxassetid://124080513122222",
	cauda = "rbxassetid://73172385348850",
	estrela = "rbxassetid://87890424535479",
	titulo = "rbxassetid://107997709811640",
}
return Formas

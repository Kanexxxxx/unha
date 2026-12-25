--!strict
-- GERADO por ferramentas-teste/fundos (gen_cenas.py). O cenário de cada Treco: um lugar pintado só para ele.
-- 1024 x 512. fundo = a paisagem inteira; frente = o que passa na frente dele (transparente), para dar profundidade.
-- O bicho pisa em PE; o documento cai na metade direita, que foi pintada mais calma de propósito.

export type Cenario = { fundo: string, frente: string }
local Cenarios = {}
Cenarios.W, Cenarios.H = 1024, 512
Cenarios.PE = Vector2.new(318, 381)

local C: { [string]: Cenario } = {
	arara = { fundo = "rbxassetid://130940978433519", frente = "rbxassetid://78059240041083" },
	barata = { fundo = "rbxassetid://126470628047776", frente = "rbxassetid://71739371457970" },
	boitata = { fundo = "rbxassetid://71419965164170", frente = "rbxassetid://120868270169978" },
	boiuna = { fundo = "rbxassetid://110222138135242", frente = "rbxassetid://135387793437786" },
	boto = { fundo = "rbxassetid://138445078299253", frente = "rbxassetid://95898064002384" },
	brigadeiro = { fundo = "rbxassetid://82438054740913", frente = "rbxassetid://97355888664251" },
	cabriola = { fundo = "rbxassetid://110746859435083", frente = "rbxassetid://100117688637772" },
	caixadagua = { fundo = "rbxassetid://109638531298591", frente = "rbxassetid://109496190175023" },
	calango = { fundo = "rbxassetid://107441252295868", frente = "rbxassetid://70677788231016" },
	calhambeque = { fundo = "rbxassetid://99557775368778", frente = "rbxassetid://79669643843172" },
	capivara = { fundo = "rbxassetid://133540621366364", frente = "rbxassetid://83596291525837" },
	caramelo = { fundo = "rbxassetid://100176643210361", frente = "rbxassetid://82632344976159" },
	chinelo = { fundo = "rbxassetid://136263564986557", frente = "rbxassetid://102541110100459" },
	coxinha = { fundo = "rbxassetid://74189381963846", frente = "rbxassetid://78223883439376" },
	curupira = { fundo = "rbxassetid://137796138013322", frente = "rbxassetid://108521535557462" },
	feijoada = { fundo = "rbxassetid://100860872208714", frente = "rbxassetid://93587794362003" },
	frevo = { fundo = "rbxassetid://90878629244888", frente = "rbxassetid://75309571809281" },
	galinha = { fundo = "rbxassetid://94908850331756", frente = "rbxassetid://106008295076480" },
	galocha = { fundo = "rbxassetid://132798799069485", frente = "rbxassetid://97735565026566" },
	galotempo = { fundo = "rbxassetid://128404502582255", frente = "rbxassetid://104164672012345" },
	gatochoque = { fundo = "rbxassetid://130868310219092", frente = "rbxassetid://96728033757604" },
	jacare = { fundo = "rbxassetid://93889960374898", frente = "rbxassetid://86591861765088" },
	jegue = { fundo = "rbxassetid://123736678313845", frente = "rbxassetid://101687457715017" },
	joaninha = { fundo = "rbxassetid://88877494942049", frente = "rbxassetid://111440139203836" },
	lobisomem = { fundo = "rbxassetid://129474769758171", frente = "rbxassetid://137491681995005" },
	loboguara = { fundo = "rbxassetid://110586253980370", frente = "rbxassetid://101781784425783" },
	lua = { fundo = "rbxassetid://139444337220349", frente = "rbxassetid://110494782382072" },
	mandacaru = { fundo = "rbxassetid://91288072047877", frente = "rbxassetid://85237739839661" },
	mapinguari = { fundo = "rbxassetid://96884777004398", frente = "rbxassetid://135296455017108" },
	mariposa = { fundo = "rbxassetid://70552124614475", frente = "rbxassetid://83689962251466" },
	maritaca = { fundo = "rbxassetid://81631500935060", frente = "rbxassetid://74756234943076" },
	melancia = { fundo = "rbxassetid://110942855943599", frente = "rbxassetid://90406792784042" },
	morcego = { fundo = "rbxassetid://123199555461293", frente = "rbxassetid://134046839706998" },
	morsa = { fundo = "rbxassetid://74017921391281", frente = "rbxassetid://113407488765672" },
	mula = { fundo = "rbxassetid://102465938629247", frente = "rbxassetid://115021070725734" },
	nuvem = { fundo = "rbxassetid://93672863014559", frente = "rbxassetid://101462265468659" },
	oncapreta = { fundo = "rbxassetid://118684348855056", frente = "rbxassetid://117060636376259" },
	orelhao = { fundo = "rbxassetid://125480419483551", frente = "rbxassetid://79119239361370" },
	panela = { fundo = "rbxassetid://140009420698560", frente = "rbxassetid://88284995144523" },
	paodequeijo = { fundo = "rbxassetid://86939557794300", frente = "rbxassetid://127037852605810" },
	pastel = { fundo = "rbxassetid://136115338230938", frente = "rbxassetid://125787100516952" },
	picole = { fundo = "rbxassetid://119077491749756", frente = "rbxassetid://74853544998842" },
	pintolixo = { fundo = "rbxassetid://93250354589244", frente = "rbxassetid://114269223268466" },
	piranha = { fundo = "rbxassetid://104865290400189", frente = "rbxassetid://71441835088047" },
	polvo = { fundo = "rbxassetid://131895036708556", frente = "rbxassetid://135287863067326" },
	porcoespiga = { fundo = "rbxassetid://122918748619639", frente = "rbxassetid://100940500665019" },
	potefeijao = { fundo = "rbxassetid://86717948571290", frente = "rbxassetid://75818055743809" },
	preguica = { fundo = "rbxassetid://117114544340190", frente = "rbxassetid://136160051186818" },
	quati = { fundo = "rbxassetid://107347554107890", frente = "rbxassetid://102128075611740" },
	queroquero = { fundo = "rbxassetid://80858519898987", frente = "rbxassetid://86978300132801" },
	rasgamortalha = { fundo = "rbxassetid://113130613588968", frente = "rbxassetid://126087111383291" },
	saci = { fundo = "rbxassetid://102320675610568", frente = "rbxassetid://73916714126259" },
	sagui = { fundo = "rbxassetid://130455020948849", frente = "rbxassetid://78463731364701" },
	sanfona = { fundo = "rbxassetid://82170326024534", frente = "rbxassetid://97666431300990" },
	sapo = { fundo = "rbxassetid://112770148885423", frente = "rbxassetid://75653497335890" },
	tamandua = { fundo = "rbxassetid://109309864518153", frente = "rbxassetid://105350735733903" },
	tanajura = { fundo = "rbxassetid://103373371418961", frente = "rbxassetid://70726641641323" },
	tartaruga = { fundo = "rbxassetid://113066759191114", frente = "rbxassetid://105266991549821" },
	tatubola = { fundo = "rbxassetid://125689025193757", frente = "rbxassetid://136865176252936" },
	teju = { fundo = "rbxassetid://138040748688403", frente = "rbxassetid://96470568636215" },
	tucano = { fundo = "rbxassetid://139885661647711", frente = "rbxassetid://76125229883947" },
	ursoisopor = { fundo = "rbxassetid://132851397853470", frente = "rbxassetid://92713280388465" },
	urubu = { fundo = "rbxassetid://74149676199080", frente = "rbxassetid://81345407768109" },
	vagalume = { fundo = "rbxassetid://134810178366868", frente = "rbxassetid://84459239350397" },
	ventilador = { fundo = "rbxassetid://117126598368512", frente = "rbxassetid://119084189413840" },
}
function Cenarios.get(id: string): Cenario?
	return C[id]
end

return Cenarios

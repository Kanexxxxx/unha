--!strict
-- A rotina de quem mora no mapa: para onde cada um passeia, como anda e o que diz quando chega.
-- O servidor decide QUANDO sai e para; a posição sai desta conta, igual para todo mundo, sem mandar nada a cada passo.

export type Jeito = {
	vel: number, -- studs por segundo
	longe: number, -- até onde gosta de ir
	casa: number, -- segundos trabalhando antes de sair
	la: number, -- segundos no destino
	passo: number, -- passos por segundo
	pulo: number, -- altura de cada passo
	rola: number, -- quanto balança para os lados
	inclina: number, -- corpo para a frente
	dorme: boolean?, -- à noite fecha os olhos em casa
	estrada: boolean?, -- quer parar perto de quem passa
	olha: string?, -- "centro" = de frente para a geladeira
	agua: boolean?, -- o passeio dele é dentro do rio
	diz: { string },
}
export type Andar = { s: number, t: number, dir: number }

local Rotina = {}

Rotina.JEITO = {
	-- passinho curto de quem tem pressa e joelho ruim; vai tirar satisfação com a geladeira
	chica = { vel = 3.6, longe = 20, casa = 55, la = 22, passo = 2.6, pulo = 0.1, rola = 0.09, inclina = 0.1, dorme = true, olha = "centro", diz = { "Ô geladeira! Bota direito, que criança não é goleiro!", "Dezoito anos te limpando e tu me bota ovo no quintal limpo." } },
	-- corre de costas para o vento
	toninho = { vel = 9, longe = 40, casa = 34, la = 12, passo = 3.2, pulo = 0.42, rola = 0.06, inclina = 0.22, dorme = true, diz = { "SOBE! SOBE! Ela subiu, vocês viram?!", "Daqui o vento é outro. É primo do de lá." } },
	-- rebola e não deixa cair nenhuma
	dirce = { vel = 4.2, longe = 30, casa = 48, la = 26, passo = 1.7, pulo = 0.12, rola = 0.17, inclina = 0, dorme = true, estrada = true, diz = { "Olha a fruta que voa! Quem pegar, paga. Quem não pegar, também!", "Moço, ô moço! Quer comprar um mico? É só a frete." } },
	-- uma árvore não tem pressa
	assobio = { vel = 1.7, longe = 18, casa = 70, la = 34, passo = 0.55, pulo = 0.05, rola = 0.11, inclina = 0.05, dorme = true, diz = { "Cresce devagar. Eu te ensino.", "Aqui. Daqui a cem anos, aqui vai ter sombra." } },
	-- à noite ela não para em casa
	lume = { vel = 6.5, longe = 36, casa = 24, la = 16, passo = 0.6, pulo = 0.5, rola = 0.12, inclina = 0.35, diz = { "Achei uma! Vem cá, estrelinha, vem no vidro.", "Pronto. Este cantinho não tem mais medo." } },
	zefa = { vel = 4.4, longe = 20, casa = 50, la = 24, passo = 2, pulo = 0.12, rola = 0.12, inclina = 0.06, dorme = true, diz = { "Ei, nuvem! Passa reto, que eu tenho roupa no varal!", "Aquela ali é de chuva ou é só gorda?" } },
	-- entra no rio e fica só o chapéu
	tiao = { vel = 3.4, longe = 13, casa = 60, la = 30, passo = 1.3, pulo = 0.1, rola = 0.09, inclina = 0, dorme = true, agua = true, diz = { "Glub.", "Tô em casa. Pode falar que eu escuto por bolha." } },
	-- não sabe andar reto
	astro = { vel = 6, longe = 30, casa = 40, la = 18, passo = 3.6, pulo = 0.18, rola = 0.15, inclina = 0.14, dorme = true, diz = { "É AQUI! O raio vai cair… não. É ALI!", "Tá formigando! TÁ FORMIGANDO! Ah, sentei no Volt." } },
	-- empurra o carrinho e o carrinho empurra de volta
	nevinha = { vel = 3.8, longe = 34, casa = 38, la = 26, passo = 1.8, pulo = 0.1, rola = 0.07, inclina = 0.12, dorme = true, estrada = true, diz = { "PICOLÉ! Tem de limão, de milho e de susto!", "Freguês, não corre! …Eles sempre correm." } },
	-- o chão sente
	caldo = { vel = 2.8, longe = 20, casa = 62, la = 22, passo = 1.05, pulo = 0.2, rola = 0.14, inclina = 0.04, dorme = true, diz = { "Snif. Snif. Coentro. Ou pé de alguém.", "Falta um matinho. Não esse. Esse é o Pitada." } },
	-- anda no compasso, dois pra lá, dois pra cá
	severino = { vel = 3, longe = 28, casa = 52, la = 28, passo = 1.65, pulo = 0.08, rola = 0.13, inclina = 0, estrada = true, diz = { "Este aqui eu dedico ao cacto, que é bom ouvinte.", "Plateia pequena, coração grande. Pode sentar no espinho." } },
	-- pula numa perna só, fugindo de quem está no braço dele
	genaro = { vel = 5.4, longe = 24, casa = 44, la = 14, passo = 1.5, pulo = 1.1, rola = 0.05, inclina = 0.1, diz = { "Despistei! …Ele veio no braço. ELE VEIO NO BRAÇO!", "Corri tanto e ele nem despenteou." } },
} :: { [string]: Jeito }

-- os pontos viajam num atributo de texto, uma vez só
function Rotina.escreve(pontos: { Vector3 }): string
	local l = {}
	for _, p in pontos do
		table.insert(l, string.format("%.2f,%.2f,%.2f", p.X, p.Y, p.Z))
	end
	return table.concat(l, ";")
end
function Rotina.le(texto: string): { Vector3 }
	local l = {}
	for x, y, z in string.gmatch(texto, "([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)") do
		table.insert(l, Vector3.new(tonumber(x) :: number, tonumber(y) :: number, tonumber(z) :: number))
	end
	return l
end
function Rotina.andarTexto(a: Andar): string
	return string.format("%.3f|%.3f|%d", a.s, a.t, a.dir)
end
function Rotina.leAndar(texto: string): Andar?
	local s, t, d = string.match(texto, "^([%-%d%.]+)|([%-%d%.]+)|(%-?%d+)$")
	if not s or not t or not d then
		return nil
	end
	return { s = tonumber(s) :: number, t = tonumber(t) :: number, dir = tonumber(d) :: number }
end

function Rotina.comprimento(pontos: { Vector3 }): number
	local n = 0
	for i = 2, #pontos do
		n += (pontos[i] - pontos[i - 1]).Magnitude
	end
	return n
end

-- quanto do caminho já foi andado agora
function Rotina.quanto(a: Andar, vel: number, total: number, agora: number): number
	return math.clamp(a.s + a.dir * vel * math.max(0, agora - a.t), 0, total)
end

-- ponto do caminho e para que lado ele segue
function Rotina.ponto(pontos: { Vector3 }, s: number): (Vector3, Vector3)
	local dir = Vector3.new(0, 0, -1)
	for i = 2, #pontos do
		local d = pontos[i] - pontos[i - 1]
		local m = d.Magnitude
		if m > 0.001 then
			dir = d / m
			if s <= m or i == #pontos then
				return pontos[i - 1] + dir * math.min(s, m), dir
			end
			s -= m
		end
	end
	return pontos[1], dir
end

return Rotina

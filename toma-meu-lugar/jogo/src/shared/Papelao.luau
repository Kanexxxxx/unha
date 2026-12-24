--!strict
-- O BICHO-PAPELÃO, chefe da noite. Aqui mora só a conta: onde ele está, o que faz em cada segundo e onde caem as
-- coisas. O servidor (Systems/Chefe) decide e confere; o celular (Controllers/Chefe) desenha com a MESMA conta, então
-- ninguém precisa mandar posição pela rede a cada quadro.

local Papelao = {}

Papelao.CENTRO = Vector3.new(-100, 1, 220) -- Largo da Mudança, atrás dos ninhos
Papelao.RAIO = 30 -- até onde ele anda e onde vale a briga
Papelao.CASA = Vector3.new(-100, 1, 236) -- onde a pilha de caixas dorme
Papelao.K = 3 -- tamanho das peças esculpidas
Papelao.CORPO = 5.2 -- raio do corpo para soco e colisão
Papelao.ESPERA = 25 -- segundos de noite antes de ele acordar
Papelao.LUTA = 200 -- a briga cabe na noite; depois disso ele vai embora
Papelao.VIDA, Papelao.VIDA_POR = 130, 105 -- vida para uma pessoa e o tanto a mais por ajudante

Papelao.PISAO = { bate = 1.25, fim = 2.6, raio = 13, pulo = 2.2 } -- quem está no ar nessa altura escapa
Papelao.JOGA = { solta = 0.75, voo = 1.35, entre = 0.28, fim = 2.6, raio = 5 }
Papelao.CAIXA_VIVE = 9 -- segundos que a caixa jogada fica no chão, esperando alguém socar de volta
Papelao.CAIXA_VOLTA = 0.45
Papelao.CAIXA_DANO = 6
Papelao.CERTA_DANO = 10
Papelao.COPOS = { some = 1.3, dist = 11 }

export type Marca = { x: number, z: number }
export type Estado = {
	f: string, -- dorme | monta | espera | anda | pisao | joga | esconde | embaralha | escolhe | tonto | ri | desmonta | foge
	t0: number, -- hora do servidor em que começou e em que acaba
	t1: number,
	n: number, -- número da jogada (para o celular saber que mudou)
	a: { number }, -- x, z, giro no começo
	b: { number }, -- x, z, giro no fim
	m: { Marca }?, -- onde caem as caixas
	tr: { { number } }?, -- trocas dos copos
	passo: number?, -- segundos de cada troca
	abertas: { number }?, -- caixas que já foram abertas
}

local function sm(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
Papelao.sm = sm

-- posição no chão e giro (0 = olhando para -Z)
function Papelao.onde(e: Estado, t: number): (Vector3, number)
	local u = if e.t1 > e.t0 then sm((t - e.t0) / (e.t1 - e.t0)) else 1
	if e.f ~= "anda" then
		u = sm((t - e.t0) / 0.35) -- parado: só termina de virar
	end
	local a, b = e.a, e.b
	local d = (b[3] - a[3] + math.pi) % (2 * math.pi) - math.pi
	return Vector3.new(a[1] + (b[1] - a[1]) * u, Papelao.CENTRO.Y, a[2] + (b[2] - a[2]) * u), a[3] + d * u
end

-- giro para olhar de um ponto a outro
function Papelao.mira(de: Vector3, para: Vector3): number
	return math.atan2(-(para.X - de.X), -(para.Z - de.Z))
end

function Papelao.dentro(p: Vector3, folga: number?): boolean
	local d = (p - Papelao.CENTRO) * Vector3.new(1, 0, 1)
	return d.Magnitude < Papelao.RAIO + (folga or 0)
end

-- quando a caixa i cai (hora do servidor)
function Papelao.queda(e: Estado, i: number): number
	return e.t0 + Papelao.JOGA.solta + Papelao.JOGA.voo + (i - 1) * Papelao.JOGA.entre
end

-- OS TRÊS COPOS: onde está a caixa `i` agora. `tr` = pares de lugares que trocam; quem troca passa um por cada lado
local function lugar(e: Estado, s: number): Vector3
	local c = Vector3.new(e.a[1], Papelao.CENTRO.Y, e.a[2])
	local g = CFrame.Angles(0, e.b[3], 0)
	return c + g:VectorToWorldSpace(Vector3.new((s - 2) * Papelao.COPOS.dist, 0, 0))
end
Papelao.lugar = lugar
function Papelao.copo(e: Estado, i: number, t: number): Vector3
	local s = i -- lugar onde a caixa i está
	local passo = e.passo or 0.5
	local tr = if e.f == "esconde" then {} else e.tr or {}
	local ini = if e.f == "embaralha" then e.t0 else -1e9 -- na hora de escolher, tudo já parou
	for k, par in tr do
		local u = (t - ini - (k - 1) * passo) / passo
		if u <= 0 then
			break
		end
		local vai = if par[1] == s then par[2] elseif par[2] == s then par[1] else s
		if vai ~= s then
			if u >= 1 then
				s = vai
			else
				local a, b = lugar(e, s), lugar(e, vai)
				local lado = (b - a).Unit:Cross(Vector3.yAxis) * (math.sin(u * math.pi) * 4.2)
				return a:Lerp(b, sm(u)) + lado
			end
		end
	end
	return lugar(e, s)
end

-- vida cheia conforme quanta gente está no largo
function Papelao.vida(gente: number): number
	return Papelao.VIDA + Papelao.VIDA_POR * (math.max(1, gente) - 1)
end

-- força ajuda, mas pouco: a briga é de desviar, não de treinar
function Papelao.dano(forca: number, forte: boolean): number
	local k = 1 + 0.18 * math.clamp(math.log10(math.max(1, forca)), 0, 5)
	return k * (if forte then 2 else 1)
end

return Papelao

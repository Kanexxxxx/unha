--!strict
-- Como cada pedaço do corpo se mexe: cabeça que olha em volta, orelha que treme, rabo que chicoteia, papo que enche,
-- tampa que bate, roda que roda. A ficha de cada bicho (que pedaço, onde dobra, que jeito) está em shared/Juntas.
-- Tudo é função do tempo e do que o corpo está fazendo (Lib não guarda nada): dá para fotografar qualquer instante.
-- Convenção: cara para -Z; girar X positivo levanta a frente; Z positivo levanta o lado L (x > 0).

local Jeitos = {}

export type Corpo = {
	t: number,
	fase: number,
	passo: number, -- fase da passada (radianos)
	anda: number, -- 0 parado, 1 andando
	andar: string, -- gait
	alto: number, -- quanto saiu do chão
	mola: number, -- sobra de movimento: o que é mole chega atrasado
	giro: number, -- virando para qual lado
	mania: string,
	forca: number, -- 0..1: quanto a mania está valendo agora
	sono: number, -- 0..1
	feliz: boolean,
	estrada: number, -- quanto já rodou
}
export type Peca = { n: string, j: string, pai: number, hub: Vector3, lado: number, a: number?, b: number?, d: number? }

local sin, cos, abs, floor, max, min, clamp, rad = math.sin, math.cos, math.abs, math.floor, math.max, math.min, math.clamp, math.rad
local PI = math.pi
local ang = CFrame.Angles
local PARADO = CFrame.identity

local function hash(n: number): number
	local x = sin(n * 127.1 + 11.7) * 43758.5453
	return x - floor(x)
end
local function macio(x: number): number
	local u = clamp(x, 0, 1)
	return u * u * (3 - 2 * u)
end
-- de tempos em tempos acontece uma coisa: devolve 0 fora dela e sobe e desce dentro. `chance` por janela de `cada` s
local function surto(c: Corpo, semente: number, cada: number, dura: number, chance: number): number
	local x = c.t / cada + c.fase + semente * 0.37
	local n = floor(x)
	if hash(n * 1.7 + semente * 5.3) > chance then
		return 0
	end
	local u = (x - n) * cada / dura
	return if u < 1 then macio(u * 5) * macio((1 - u) * 5) else 0
end
-- olhar de bicho: vira rápido, para, vira de novo (nunca fica indo e voltando igual ventilador)
local function olhar(c: Corpo, cada: number): (number, number)
	local x = c.t / cada + c.fase * 1.3
	local n = floor(x)
	local u = macio((x - n) * cada / 0.24)
	local function alvo(k: number): (number, number)
		local h = hash(k * 3.1 + 2)
		return if h < 0.3 then 0 else hash(k * 7.7) * 2 - 1, hash(k * 5.9 + 1) * 2 - 1
	end
	local y0, p0 = alvo(n - 1)
	local y1, p1 = alvo(n)
	return y0 + (y1 - y0) * u, p0 + (p1 - p0) * u
end

type Fn = (c: Corpo, p: Peca) -> (CFrame, number)
local J: { [string]: Fn } = {}
Jeitos.lista = J

------------------------------------------------------------------ cabeça
-- o que cada mania faz com a cabeça: levanta, vira, inclina
local function humor(c: Corpo): (number, number, number)
	local m, e, t = c.mania, c.forca, c.t
	if e <= 0 or m == "" then
		return 0, 0, 0
	elseif m == "peck" then
		return -max(0, sin(t * 13)) * 0.55 * e, 0, 0
	elseif m == "gossip" then
		return sin(t * 11) * 0.07 * e, sin(t * 2.4) * 0.45 * e, 0.1 * e
	elseif m == "laugh" or m == "tickle" then
		return (0.24 + sin(t * 26) * 0.07) * e, 0, sin(t * 7) * 0.12 * e
	elseif m == "yawn" or m == "stretch" then
		return 0.36 * e, 0, 0.1 * e
	elseif m == "nuzzle" or m == "purr" then
		return -0.12 * e, sin(t * 3.4) * 0.2 * e, sin(t * 6.4) * 0.3 * e
	elseif m == "shake" then
		return 0, sin(t * 40) * 0.42 * e, sin(t * 40 + 1) * 0.16 * e
	elseif m == "crow" then
		return 0.5 * e, 0, sin(t * 30) * 0.05 * e
	elseif m == "cry" or m == "sigh" then
		return -0.26 * e, sin(t * 2.2) * 0.12 * e, 0.08 * e
	elseif m == "proud" then
		return 0.2 * e, 0.3 * e, 0
	elseif m == "lick" then
		return (-0.28 + max(0, sin(t * 11)) * 0.2) * e, 0.5 * e, 0.2 * e
	elseif m == "tantrum" or m == "boil" then
		return -0.1 * e, sin(t * 21) * 0.28 * e, 0
	elseif m == "scared" or m == "shiver" then
		return -0.16 * e + sin(t * 50) * 0.03 * e, sin(t * 44) * 0.05 * e, 0
	elseif m == "dance" or m == "frevo" or m == "sway" or m == "cheer" then
		return sin(t * 15.6) * 0.09 * e, 0, sin(t * 7.8) * 0.24 * e
	elseif m == "pounce" then
		return -0.2 * e, sin(t * 9) * 0.1 * e, 0
	elseif m == "zen" or m == "melt" then
		return -0.1 * e, 0, sin(t * 1.6) * 0.16 * e
	end
	return 0, 0, 0
end

J.cabeca = function(c: Corpo, p: Peca): (CFrame, number)
	local a = p.a or 1
	local y, x = olhar(c, 1.9)
	local hx, hy, hz = humor(c)
	local v = 1 - c.sono
	local calmo = 1 - 0.7 * c.forca
	local rx = (x * 0.11 * calmo + sin(c.t * 2.6 + c.fase - 0.6) * 0.025 + hx + sin(c.passo * 2) * 0.05 * c.anda) * v - 0.3 * c.sono + c.mola * 0.22
	local ry = (y * 0.4 * calmo * (1 - 0.6 * c.anda) + hy + c.giro * 0.22) * v
	local rz = (y * x * 0.14 * calmo + hz + sin(c.passo) * 0.05 * c.anda) * v + 0.1 * c.sono
	return ang(0, ry * a, 0) * ang(rx * a, 0, rz * a), 1
end
-- jacaré: a cabeça de cima é a boca. Fica de boca aberta tomando ar e fecha de estalo
J.cabecao = function(c: Corpo, p: Peca): (CFrame, number)
	local a = rad(p.a or 9)
	local x = (c.t / 5.2 + c.fase) % 1
	local boca = if x < 0.5 then macio(x / 0.3) else max(0, 1 - (x - 0.5) / 0.018)
	if c.mania == "yawn" or c.mania == "laugh" or c.mania == "tantrum" then
		boca = max(boca, c.forca * (1.6 + 0.5 * sin(c.t * 17)))
	end
	return ang((boca * a + sin(c.t * 2) * 0.012) * (1 - c.sono) - c.sono * 0.02, 0, 0), 1
end
-- coruja de rasga-mortalha: o corpo parado e a cabeça dando quase a volta inteira, de estalo
J.coruja = function(c: Corpo, _p: Peca): (CFrame, number)
	local y, x = olhar(c, 2.3)
	local longe = if hash(floor(c.t / 2.3 + c.fase * 1.3) * 9.1) > 0.7 then 1 else 0.35
	local hx, hy, hz = humor(c)
	local v = 1 - c.sono
	return ang(0, (y * 2.5 * longe * (1 - c.anda) * (1 - c.forca) + hy) * v, 0) * ang((x * 0.06 + hx) * v - 0.16 * c.sono, 0, (x * 0.34 * (1 - c.forca) + hz) * v), 1
end

------------------------------------------------------------------ cara
J.orelha = function(c: Corpo, p: Peca): (CFrame, number)
	local a = p.a or 1
	local s = p.lado
	local treme = surto(c, 3 + s, 1.7, 0.34, 0.42)
	local medo = if c.mania == "scared" or c.mania == "arch" then c.forca else 0
	local fora = (sin(c.t * 1.9 + s + c.fase) * 0.05 + treme * sin(c.t * 46) * 0.24 + c.sono * 0.42 + c.mola * 0.5 + medo * 0.5) * a
	local tras = (sin(c.t * 1.3 + s * 2) * 0.04 + medo * 0.55 + c.mola * 0.35 - (if c.feliz then 0.12 else 0)) * a
	return ang(tras, 0, -s * fora), 1
end
J.bigode = function(c: Corpo, p: Peca): (CFrame, number)
	local q = surto(c, 9, 2.1, 0.5, 0.6)
	return ang(0, p.lado * (0.08 * sin(c.t * 2.1) + q * sin(c.t * 34) * 0.16), p.lado * (0.05 * sin(c.t * 1.7) + q * 0.14)), 1
end
J.mandibula = function(c: Corpo, p: Peca): (CFrame, number)
	local a = rad(p.a or 9)
	local abre = 0.35 + 0.3 * sin(c.t * 2.2 + c.fase) + surto(c, 4, 3.1, 0.7, 0.5) * abs(sin(c.t * 15)) * 1.1
	if c.forca > 0 then
		local m = c.mania
		if m == "yawn" or m == "crow" then
			abre = max(abre, 2.3 * c.forca)
		elseif m == "laugh" or m == "tantrum" or m == "tickle" or m == "boil" then
			abre = max(abre, (0.8 + abs(sin(c.t * 14)) * 1.2) * c.forca)
		end
	end
	return ang(-abre * a * (1 - 0.8 * c.sono), 0, 0), 1
end
J.bico = function(c: Corpo, p: Peca): (CFrame, number)
	local fala = surto(c, 6, 2.6, 0.9, 0.55) + (if c.mania == "dance" or c.mania == "gossip" or c.mania == "crow" then c.forca else 0)
	return ang(rad(p.a or 8) * fala * abs(sin(c.t * 9)), rad(4) * sin(c.t * 1.3 + c.fase), 0), 1
end
J.lingua = function(c: Corpo, p: Peca): (CFrame, number)
	local a = rad(p.a or 10)
	local ofega = if c.feliz or c.anda > 0.4 then 13 else 6.5
	return ang((sin(c.t * ofega) * 0.5 - 0.2 + c.mola) * a * (1 - c.sono), 0, sin(c.t * 1.7 + c.fase) * a * 0.7), 1
end
J.mastiga = function(c: Corpo, p: Peca): (CFrame, number)
	local q = 0.25 + 0.75 * surto(c, 8, 3.3, 2.1, 0.75)
	local a = rad(p.a or 9)
	return ang(sin(c.t * 7) * a * q, cos(c.t * 3.5) * a * 0.8 * q, 0), 1
end
J.papo = function(c: Corpo, p: Peca): (CFrame, number)
	-- sapo: respira miúdo; de repente enche o papo e solta
	local coaxa = surto(c, 2, 3.4, 1.5, 0.65)
	local a = p.a or 0.1
	return PARADO, 1 + a * (0.22 * sin(c.t * 7) * (1 - coaxa) + coaxa * (0.75 + 0.4 * sin(c.t * 12)))
end
J.crista = function(c: Corpo, p: Peca): (CFrame, number)
	local a = rad(p.a or 9)
	return ang((c.mola * 2.2 + sin(c.t * 2.3 + c.fase) * 0.4) * a, 0, (sin(c.passo) * 0.9 * c.anda + sin(c.t * 1.6) * 0.35) * a), 1
end

------------------------------------------------------------------ rabo, pescoço de cobra
J.rabo = function(c: Corpo, p: Peca): (CFrame, number)
	local a = p.a or 1
	local festa = c.feliz or c.mania == "pounce" or c.mania == "chase" or c.mania == "cheer" or c.mania == "nuzzle"
	local f = if festa then 12 else 2.9
	local forte = (if festa then 0.52 else 0.3) * (1 - 0.75 * c.sono)
	local medo = if c.mania == "scared" or c.mania == "arch" then c.forca else 0
	local chicote = surto(c, 5, 2.4, 0.5, 0.4) * sin(c.t * 19) * 0.35
	return ang((sin(c.t * f * 0.6 + 1) * 0.12 + c.mola * 0.4 - medo * 0.3) * a, (sin(c.t * f * 0.8 + c.fase) * 0.45 * forte / 0.3 + chicote - c.giro * 0.4) * a, sin(c.t * f + c.fase) * forte * 0.6 * a), 1
end
J.rabinho = function(c: Corpo, p: Peca): (CFrame, number)
	local a = rad(p.a or 14)
	local q = 0.2 + surto(c, 7, 1.9, 0.6, 0.55) + (if c.feliz then 0.8 else 0)
	return ang((sin(c.t * 2) * 0.3 + c.mola * 1.6) * a, sin(c.t * 22) * a * min(q, 1), sin(c.passo) * a * 0.6 * c.anda), 1
end
J.cobra = function(c: Corpo, p: Peca): (CFrame, number)
	local a, d = rad(p.a or 5), p.d or 0
	local v = 1 - 0.6 * c.sono
	return ang((sin(c.t * 1.5 - d + c.fase) * 0.8 + c.mola * 2) * a * v, sin(c.t * 1.1 - d * 1.4 + c.fase) * a * 1.3 * v, (sin(c.t * 1.9 - d) + sin(c.passo - d) * c.anda) * a * v), 1
end
J.bate = function(c: Corpo, p: Peca): (CFrame, number)
	local q = surto(c, 3, 2.2, 1.0, 0.7) + (if c.mania == "dance" or c.feliz then 1 else 0)
	return ang(rad(p.a or 14) * abs(sin(c.t * 8)) * min(q, 1), rad(5) * sin(c.t * 1.4), 0), 1
end

------------------------------------------------------------------ pés e pernas
local function lance(c: Corpo, p: Peca): number -- em que ponto da passada está este pé
	local d = (p.d or 0) * PI
	if c.andar == "gallop" then
		return c.passo + d * 0.75 + p.lado * 0.25
	elseif c.andar == "hop" then
		return c.passo + d * 0.3
	end
	return c.passo + d + (if p.lado > 0 then 0 else PI)
end
local function noAr(c: Corpo): number
	return clamp(c.alto * 1.4, 0, 1)
end
J.pe = function(c: Corpo, p: Peca): (CFrame, number)
	local s = lance(c, p)
	local k = c.anda * (if c.andar == "hop" then 0 else 1)
	local ar = noAr(c)
	local batuque = surto(c, 11 + (if p.lado > 0 then 0 else 2), 3.2, 1.3, 0.35) * (1 - c.anda) * (1 - ar)
	return CFrame.new(0, max(0, sin(s)) * 0.3 * k - 0.1 * ar, -cos(s) * 0.26 * k + 0.1 * ar) * ang(sin(s) * 0.45 * k - 0.6 * ar + batuque * max(0, sin(c.t * 13)) * 0.32, 0, 0), 1
end
J.perna = function(c: Corpo, p: Peca): (CFrame, number)
	local a = p.a or 1
	local s = lance(c, p)
	local ar = noAr(c) * (if c.andar == "hop" or c.andar == "gallop" then 1 else 0.6)
	local chuta = if c.mania == "frevo" then sin(c.t * 9 + (if p.lado > 0 then 0 else PI)) * 0.7 * c.forca else 0
	return ang((sin(s) * 0.55 * c.anda + ar * (if (p.d or 0) > 0 then -0.5 else 0.5) + max(0, chuta) + sin(c.t * 1.1 + p.lado) * 0.02) * a, 0, p.lado * max(0, chuta) * 0.4 * a), 1
end
J.canela = function(c: Corpo, p: Peca): (CFrame, number)
	local s = lance(c, p)
	return ang(-max(0, cos(s)) * 0.8 * c.anda - noAr(c) * 0.5, 0, 0), 1
end
J.pata = function(c: Corpo, p: Peca): (CFrame, number)
	-- gato e cachorro sentados: uma pata sobe para lamber ou pedir; as duas amassam pãozinho
	local lambe = if (c.mania == "lick" and p.lado > 0) then c.forca * (1.15 + 0.25 * sin(c.t * 11)) else 0
	local pede = if p.lado < 0 then surto(c, 13, 4.6, 1.6, 0.4) * (0.55 + 0.22 * sin(c.t * 9)) * (1 - c.anda) else 0
	local amassa = if c.mania == "purr" or c.mania == "nuzzle" then max(0, sin(c.t * 7 + (if p.lado > 0 then 0 else PI))) * 0.3 * c.forca else 0
	return ang(sin(lance(c, p)) * 0.5 * c.anda + noAr(c) * 0.5 + lambe + pede + amassa, 0, 0), 1
end
J.patinha = function(c: Corpo, p: Peca): (CFrame, number)
	local s = lance(c, p) * 1.6
	local q = surto(c, 14 + p.lado + (p.d or 0), 2.7, 0.8, 0.4) * (1 - c.anda)
	return ang(sin(s) * 0.34 * c.anda + noAr(c) * 0.3, 0, p.lado * (max(0, cos(s)) * 0.22 * c.anda + q * abs(sin(c.t * 10)) * 0.2)), 1
end
J.pula = function(c: Corpo, _p: Peca): (CFrame, number)
	local ar = noAr(c)
	return ang(ar * 0.5 - 0.12 * c.anda, 0, sin(c.t * 1.2) * 0.03), 1
end
J.balanga = function(c: Corpo, p: Peca): (CFrame, number)
	local a = rad(p.a or 14)
	return ang((sin(c.t * 2.7 + p.lado * 0.9 + c.fase) * 0.7 + c.mola * 2 - c.anda * 0.9) * a, 0, sin(c.t * 1.9 + p.lado) * 0.4 * a), 1
end

------------------------------------------------------------------ braços e asas
J.braco = function(c: Corpo, p: Peca): (CFrame, number)
	local a, s, t = p.a or 1, p.lado, c.t
	s = if s == 0 then (if p.hub.X >= 0 then 1 else -1) else s
	local x = sin(t * 1.9 + s * 1.3 + c.fase) * 0.09 - sin(c.passo + (if s > 0 then 0 else PI)) * 0.5 * c.anda + c.mola * 0.3
	local z = 0.05 * sin(t * 2.6 + c.fase - 0.8) + noAr(c) * 0.35
	-- de vez em quando dá tchau com um braço só
	z += surto(c, 15 + s, 4.3, 1.5, 0.3) * (0.75 + 0.3 * sin(t * 12)) * (1 - c.anda) * (1 - c.sono)
	local m, e = c.mania, c.forca
	if e > 0 then
		if m == "cheer" or m == "laugh" or m == "dance" or m == "frevo" or m == "tickle" then
			z += (0.8 + 0.4 * sin(t * 13 + s)) * e
		elseif m == "stretch" or m == "yawn" or m == "proud" then
			z += 1.0 * e
		elseif m == "hug" or m == "scared" or m == "shiver" or m == "cry" or m == "purr" then
			x += (0.7 + (if m == "hug" then 0 else sin(t * 40) * 0.05)) * e
		elseif m == "tantrum" or m == "boil" then
			x += sin(t * 24 + (if s > 0 then 0 else PI)) * 0.6 * e
		elseif m == "peck" or m == "lick" then
			x += 0.5 * e
		end
	end
	return ang(x * a, 0, s * z * a), 1
end
J.abraca = function(c: Corpo, p: Peca): (CFrame, number)
	local frio = if c.mania == "shiver" or c.mania == "scared" then c.forca else 0
	return ang((sin(c.t * 2.6 + c.fase - 0.5) * 0.045 + frio * sin(c.t * 48) * 0.05 + c.mola * 0.15) * (p.a or 1), 0, p.lado * 0.05 * sin(c.t * 1.7) + frio * p.lado * 0.08), 1
end
J.asinha = function(c: Corpo, p: Peca): (CFrame, number)
	local a = p.a or 1
	local bate = max(noAr(c), surto(c, 16, 2.8, 0.7, 0.45))
	if c.mania == "cheer" or c.mania == "dance" or c.mania == "scared" or c.mania == "shake" or c.mania == "crow" then
		bate = max(bate, c.forca)
	end
	return ang(sin(c.passo) * 0.12 * c.anda, 0, p.lado * (0.04 + 0.04 * sin(c.t * 2.6 + c.fase) + abs(sin(c.passo)) * 0.1 * c.anda + bate * (0.35 + 0.35 * sin(c.t * 24))) * a), 1
end
local function asa(c: Corpo, p: Peca, s: number): CFrame
	-- voando bate forte; no chão só ajeita de vez em quando
	local ar = c.andar == "fly" or c.alto > 0.9 or c.mania == "crow" or c.mania == "cheer"
	local v = if c.sono > 0.5 then -0.5 elseif ar then sin(c.t * (p.a or 15) + c.fase) * 0.62 + 0.12 else surto(c, 17, 2.3, 0.7, 0.5) * sin(c.t * 24) * 0.42 + 0.03 * sin(c.t * 2.6)
	return ang(0, 0, s * v)
end
J.wingL = function(c: Corpo, p: Peca): (CFrame, number)
	return asa(c, p, 1), 1
end
J.wingR = function(c: Corpo, p: Peca): (CFrame, number)
	return asa(c, p, -1), 1
end
J.asona = function(c: Corpo, _p: Peca): (CFrame, number)
	return ang(sin(c.t * 11 + c.fase) * 0.34, 0, cos(c.t * 2.3) * 0.08), 1
end
J.elitro = function(c: Corpo, p: Peca): (CFrame, number)
	-- joaninha: a casca abre, as asas aparecem embaixo, e fecha de novo
	local abre = max(surto(c, 18, 3.6, 1.4, 0.5), if c.mania == "cheer" or c.mania == "scared" or c.mania == "stretch" or c.mania == "spin" or c.mania == "loop" then c.forca else 0) * (1 - c.sono)
	local v = rad(p.a or 24) * abre
	return ang(-v * 0.9 + abre * sin(c.t * 40) * 0.03, p.lado * v, p.lado * v * 0.3), 1
end
J.capa = function(c: Corpo, p: Peca): (CFrame, number)
	return ang(rad(p.a or 3) * (sin(c.t * 1.5) - 2.4 * c.anda + c.mola * 3), 0, rad(1.4) * sin(c.t * 1.1 + c.fase)), 1
end

------------------------------------------------------------------ coisas moles e penduradas
J.antena = function(c: Corpo, p: Peca): (CFrame, number)
	local a, s = rad(p.a or 14), p.lado
	local q = surto(c, 19 + s, 2, 0.45, 0.5) * sin(c.t * 30) * 0.7
	return ang((sin(c.t * 2.5 + s + c.fase) * 0.5 + c.mola * 2.6 - c.anda * 0.4 + q) * a, 0, (sin(c.t * 1.8 + s * 1.7) * 0.45 + sin(c.passo) * 0.7 * c.anda - c.giro) * a), 1
end
J.pendulo = function(c: Corpo, p: Peca): (CFrame, number)
	local a = rad(p.a or 14)
	return ang((sin(c.t * 2.2 + c.fase) * 0.3 + c.mola * 2) * a, 0, (sin(c.t * 3.1 + c.fase) * 0.45 + sin(c.passo - 0.7) * c.anda + c.giro) * a), 1
end
J.equilibra = function(c: Corpo, p: Peca): (CFrame, number)
	local a = rad(p.a or 8)
	return CFrame.new(sin(c.t * 1.5) * 0.05, max(0, c.mola) * 0.5, 0) * ang(cos(c.t * 1.9) * a * 0.6, sin(c.t * 0.7) * 0.5, sin(c.t * 1.5 + 1) * a), 1
end
J.saia = function(c: Corpo, p: Peca): (CFrame, number)
	local a, b = rad(p.a or 7), rad(p.b or 2)
	return ang(0, (sin(c.t * 2.2 + c.fase) * 0.6 + sin(c.passo - 0.5) * c.anda + c.giro) * a, (sin(c.t * 2.9) * 0.6 + sin(c.passo) * c.anda) * b), 1
end
J.sola = function(c: Corpo, p: Peca): (CFrame, number)
	return ang(rad(p.a or 18) * (sin(c.t * (4 + 5 * c.anda) + c.fase) * (0.45 + 0.55 * c.anda) + c.mola), 0, 0), 1
end
J.chapeu = function(c: Corpo, p: Peca): (CFrame, number)
	-- tira o chapéu para cumprimentar
	local q = max(surto(c, 20, 4.8, 1.2, 0.5), if c.mania == "proud" or c.mania == "cheer" then c.forca else 0)
	return CFrame.new(0, q * 0.45 + max(0, c.mola) * 0.4, 0) * ang(-q * 0.3, 0, rad(p.a or 8) * sin(c.t * 1.7 + c.fase) * (0.4 + q)), 1
end
J.leque = function(c: Corpo, p: Peca): (CFrame, number)
	local mostra = max(surto(c, 21, 5.2, 2.2, 0.5), if c.mania == "proud" or c.mania == "dance" or c.mania == "cheer" then c.forca else 0)
	return ang((-0.12 + 0.12 * mostra + c.mola * 0.4), 0, rad(p.a or 7) * sin(c.t * 1.4 + c.fase) + mostra * sin(c.t * 28) * 0.03), 0.94 + 0.12 * mostra
end
J.chama = function(c: Corpo, p: Peca): (CFrame, number)
	local d = (p.d or 0) * 6 + p.lado * 1.9
	return ang((sin(c.t * 6.3 + d) * 0.1 - 0.14 * c.anda + c.mola * 0.5), 0, sin(c.t * 5.1 + d + 1) * 0.13), 1 + 0.07 * sin(c.t * 13 + d) + 0.05 * sin(c.t * 7.7 + d)
end
J.flor = function(c: Corpo, _p: Peca): (CFrame, number)
	return ang(0, sin(c.t * 0.7) * 0.5, sin(c.t * 1.9 + c.fase) * 0.08), (0.94 + 0.12 * sin(c.t * 1.5 + c.fase)) * (1 - 0.35 * c.sono)
end
J.pulsa = function(c: Corpo, p: Peca): (CFrame, number)
	return PARADO, 1 + (p.a or 0.08) * sin(c.t * 1.9 + p.lado * 1.4 + c.fase)
end

------------------------------------------------------------------ coisa que é coisa
J.spin = function(c: Corpo, _p: Peca): (CFrame, number)
	return ang(0, c.t * 7 + c.fase, 0), 1
end
J.valve = function(c: Corpo, _p: Peca): (CFrame, number)
	return CFrame.new(0, abs(sin(c.t * 5)) * 0.15, 0) * ang(0, c.t * 11, 0), 1
end
J.swirl = function(c: Corpo, _p: Peca): (CFrame, number)
	return ang(0, -c.t * 4, 0), 1
end
J.parasol = function(c: Corpo, _p: Peca): (CFrame, number)
	-- a sombrinha gira para um lado, freia e volta
	return ang(0, sin(c.t * 2.2 + c.fase) * 3.2, 0) * ang(sin(c.t * 4.4) * 0.14, 0, cos(c.t * 4.4) * 0.14), 1
end
J.tontas = function(c: Corpo, _p: Peca): (CFrame, number)
	return CFrame.new(0, sin(c.t * 2.4) * 0.12, 0) * ang(0, c.t * 2.1, 0) * ang(sin(c.t * 1.3) * 0.12, 0, cos(c.t * 1.3) * 0.12), 1
end
J.roda = function(c: Corpo, p: Peca): (CFrame, number)
	-- roda bamba de carro velho
	return ang(-c.estrada, 0, 0) * ang(0, 0, 0.03 * sin(c.t * 19 + p.lado)), 1
end
J.mola = function(c: Corpo, p: Peca): (CFrame, number)
	local a = rad(p.a or 2)
	local motor = sin(c.t * 31) * 0.4 * (1 - c.sono)
	return CFrame.new(0, (motor * 0.05 + max(0, c.mola) * 0.25), 0) * ang((sin(c.t * 3.1) * 0.5 + motor * 0.4 + c.mola * 2) * a, 0, (sin(c.t * 2.3 + c.fase) + motor * 0.5) * a), 1
end
J.tampa = function(c: Corpo, p: Peca): (CFrame, number)
	-- o que tem dentro empurra: bate a tampa em rajada
	local a = rad(p.a or 8)
	local q = 0.12 + surto(c, 22, 2.6, 1.2, 0.6)
	if c.mania == "boil" or c.mania == "laugh" or c.mania == "peek" or c.mania == "slosh" or c.mania == "gossip" or c.mania == "yawn" then
		q = max(q, c.forca * 1.5)
	end
	return ang(a * (q * abs(sin(c.t * 12)) + max(0, c.mola)) * (1 - 0.8 * c.sono), 0, a * 0.12 * sin(c.t * 23) * q), 1
end
J.toca = function(c: Corpo, p: Peca): (CFrame, number)
	-- telefone: trim-trim, pausa, trim-trim
	local x = (c.t / 4.6 + c.fase) % 1 * 4.6
	local trim = (if x < 0.45 or (x > 0.65 and x < 1.1) then 1 else 0) * (1 - c.sono)
	return CFrame.new(0, trim * abs(sin(c.t * 30)) * 0.12, 0) * ang(0, 0, trim * sin(c.t * 62) * 0.09 + rad(p.a or 14) * (sin(c.t * 2.1 + c.fase) * 0.3 + c.mola)), 1
end
J.colher = function(c: Corpo, p: Peca): (CFrame, number)
	local a, f = rad(p.a or 12), if c.mania == "boil" then 7 else 2.4
	return ang(sin(c.t * f) * a, 0, cos(c.t * f) * a), 1
end
J.boia = function(c: Corpo, p: Peca): (CFrame, number)
	local ferve = if c.mania == "boil" then c.forca else 0
	return CFrame.new(0, (p.a or 0.08) * (sin(c.t * 2.8 + c.fase) + ferve * sin(c.t * 19)) + max(0, c.mola) * 0.3, 0) * ang(sin(c.t * 1.9) * 0.03, sin(c.t * 0.8) * 0.12, cos(c.t * 1.6) * 0.03), 1
end
J.fole = function(c: Corpo, p: Peca): (CFrame, number)
	local ar = sin(c.t * 2.6 + c.fase) * (1 - c.anda) + sin(c.passo) * c.anda + (if c.mania == "yawn" then c.forca else 0)
	return CFrame.new(p.lado * 0.09 * ar, 0, 0) * ang(0, 0, p.lado * rad(p.a or 7) * ar), 1
end
J.espia = function(c: Corpo, p: Peca): (CFrame, number)
	-- some para dentro, espera, e pula para fora
	local fundo = surto(c, 23, 3.8, 1.5, 0.55) * (1 - c.sono) + c.sono * 0.5
	local y, x = olhar(c, 1.4)
	local pulo = max(0, c.mola) * 0.6 + surto(c, 24, 2.9, 0.4, 0.4) * 0.18
	return CFrame.new(0, -(p.a or 0.6) * fundo + pulo, 0) * ang(x * 0.05, y * rad(p.b or 10) * 1.6, sin(c.t * 2.1) * 0.05), 1
end
J.pinga = function(c: Corpo, p: Peca): (CFrame, number)
	-- incha na beirada, segura, despenca, nasce outra
	local u = (c.t * 0.52 + (p.d or 0) + c.fase) % 1
	if u < 0.42 then
		return CFrame.new(0, (1 - macio(u / 0.42)) * 0.5, 0), max(0.02, macio(u / 0.42))
	elseif u < 0.6 then
		return ang(0, 0, sin(c.t * 13) * 0.05), 1
	end
	local q = (u - 0.6) / 0.4
	return CFrame.new(0, -(p.a or 1.4) * q * q * 1.4, 0), max(0.02, 1 - macio((q - 0.55) / 0.45))
end

-- deltas: para onde cada peça foi, no espaço do bicho (tamanho 1), já somando o pai. Reaproveita as tabelas dadas.
function Jeitos.mover(pecas: { Peca }, c: Corpo, deltas: { CFrame }, escalas: { number })
	for i, p in pecas do
		local fn = J[p.j]
		local rot, s = PARADO, 1
		if fn then
			rot, s = fn(c, p)
		end
		local d = CFrame.new(p.hub) * rot * CFrame.new(-p.hub)
		deltas[i] = if p.pai > 0 then deltas[p.pai] * d else d
		escalas[i] = s
	end
end

return Jeitos

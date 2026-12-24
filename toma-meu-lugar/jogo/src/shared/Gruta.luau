--!strict
-- A GRUTA DO ECO: forma, medida e regra. Um corredor torto que entra na serra, um salão com o ovo de pedra e três túneis,
-- cada um com um ninho de cristal no fundo. É escuro: o SOCO vira lanterna (a onda do som acende as paredes por um instante)
-- e o eco responde de um túnel só. Barulho demais acorda os morcegos.
-- Tudo no referencial do marco: +Z entra na montanha, y = 0 é o chão da porta.

local Gruta = {}

-- cada trecho: ponto a e ponto b = { x, z, chão, raio, altura }
type Ponto = { number }
export type Trecho = { a: Ponto, b: Ponto, onde: string }
Gruta.TRECHOS = {
	{ a = { 0, 10, 0, 9.6, 14 }, b = { -5, 31, -1, 6.8, 10.5 }, onde = "corredor" },
	{ a = { -5, 31, -1, 6.8, 10.5 }, b = { 5, 47, -3, 6.8, 10.5 }, onde = "corredor" },
	{ a = { 5, 47, -3, 6.8, 10.5 }, b = { 0, 60, -5, 7.5, 12 }, onde = "corredor" },
	{ a = { 0, 67, -5, 18, 17 }, b = { 0, 68, -5, 18, 17 }, onde = "salao" },
	{ a = { -13, 76, -5, 6.4, 10 }, b = { -28, 82, -6, 6.4, 10 }, onde = "tunel1" },
	{ a = { -28, 82, -6, 6.4, 10 }, b = { -38, 94, -7, 6.4, 10 }, onde = "tunel1" },
	{ a = { 0, 82, -5, 6.4, 10 }, b = { -4, 98, -6.5, 6.4, 10 }, onde = "tunel2" },
	{ a = { -4, 98, -6.5, 6.4, 10 }, b = { 2, 113, -8, 6.4, 10 }, onde = "tunel2" },
	{ a = { 13, 76, -5, 6.4, 10 }, b = { 28, 83, -6, 6.4, 10 }, onde = "tunel3" },
	{ a = { 28, 83, -6, 6.4, 10 }, b = { 32, 100, -7, 6.4, 10 }, onde = "tunel3" },
	{ a = { -41, 99, -7, 9.5, 12 }, b = { -41, 100, -7, 9.5, 12 }, onde = "nicho1" },
	{ a = { 2, 118, -8, 9.5, 12 }, b = { 2, 119, -8, 9.5, 12 }, onde = "nicho2" },
	{ a = { 33, 105, -7, 9.5, 12 }, b = { 33, 106, -7, 9.5, 12 }, onde = "nicho3" },
} :: { Trecho }

Gruta.OVO = Vector3.new(0, -5, 69)
Gruta.NICHOS = { Vector3.new(-43, -7, 103), Vector3.new(2, -8, 122), Vector3.new(34, -7, 109) } -- onde fica cada ninho de cristal
Gruta.BOCAS = { Vector3.new(-16, -1, 77), Vector3.new(0, -1, 85), Vector3.new(16, -1, 77) } -- de onde o eco responde
-- caminho de volta do fundo até a rua: é por aqui que os morcegos levam
Gruta.VOLTA = {
	{ Vector3.new(-41, 0, 98), Vector3.new(-28, 0, 82), Vector3.new(-13, 1, 75) },
	{ Vector3.new(2, -1, 117), Vector3.new(-4, 0, 98), Vector3.new(-3, 1, 80) },
	{ Vector3.new(33, 0, 104), Vector3.new(28, 0, 83), Vector3.new(13, 1, 75) },
} :: { { Vector3 } }
Gruta.SAIDA = { Vector3.new(4, 1, 58), Vector3.new(5, 2, 47), Vector3.new(-5, 4, 31), Vector3.new(0, 5, 14), Vector3.new(0, 9, -8) }

Gruta.ACERTOS = 3
Gruta.ACORDA = 5 -- socos de barulho até a revoada
Gruta.ESPIA = 3 -- daqui para cima eles abrem o olho
Gruta.CALMA = 0.45 -- quanto o barulho baixa por segundo
Gruta.PEGA = 7.5 -- distância para socar o cristal ou o ovo
Gruta.RESPONDE = 0.75 -- segundos até o eco voltar
Gruta.VELOZ = 46 -- velocidade de quem vai embora de morcego
Gruta.ONDA = 52 -- velocidade da luz do soco

-- quanto falta para a parede (positivo = ar), o chão e o teto naquele ponto, e o nome do lugar
function Gruta.ar(x: number, z: number): (number, number, number, string)
	local melhor, chao, teto, onde = -math.huge, 0, 0, ""
	for _, t in Gruta.TRECHOS do
		local a, b = t.a, t.b
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local u = math.clamp(((x - a[1]) * dx + (z - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
		local px, pz = x - a[1] - dx * u, z - a[2] - dz * u
		local d = math.sqrt(px * px + pz * pz)
		local r = a[4] + (b[4] - a[4]) * u
		local s = r - d
		if s > melhor then
			melhor, onde = s, t.onde
			chao = a[3] + (b[3] - a[3]) * u
			local k = math.clamp(d / r, 0, 1)
			teto = chao + (a[5] + (b[5] - a[5]) * u) * math.max(0.15, math.sqrt(1 - k * k * 0.86))
		end
	end
	return melhor, chao, teto, onde
end

-- em que parte a pessoa está ("corredor", "salao", "tunel1", "nicho3"…), ou nada se está fora
function Gruta.lugar(p: Vector3): string?
	if p.Z < 14 or p.Z > 135 or math.abs(p.X) > 60 then
		return nil
	end
	local s, chao, teto, onde = Gruta.ar(p.X, p.Z)
	if s < -3 or p.Y < chao - 4 or p.Y > teto + 4 then
		return nil
	end
	return onde
end

-- pontos da viagem de volta a partir de onde a pessoa está
function Gruta.fuga(p: Vector3): { Vector3 }
	local onde = Gruta.lugar(p) or ""
	local n = tonumber(string.match(onde, "%d"))
	local pts = { p }
	if n and Gruta.VOLTA[n] then
		for _, q in Gruta.VOLTA[n] do
			if q.Z < p.Z - 2 or string.sub(onde, 1, 5) == "nicho" then
				table.insert(pts, q)
			end
		end
	end
	for _, q in Gruta.SAIDA do
		if q.Z < p.Z - 2 then
			table.insert(pts, q)
		end
	end
	return pts
end
-- onde está quem saiu voando há t segundos, e se já chegou
function Gruta.voa(pts: { Vector3 }, t: number): (Vector3, boolean)
	local anda = Gruta.VELOZ * math.max(0, t - 0.35)
	for i = 1, #pts - 1 do
		local d = (pts[i + 1] - pts[i]).Magnitude
		if anda <= d then
			return pts[i]:Lerp(pts[i + 1], if d > 0 then anda / d else 1), false
		end
		anda -= d
	end
	return pts[#pts], true
end

-- barulho que ainda ecoa depois de dt segundos
function Gruta.acalma(barulho: number, dt: number): number
	return math.max(0, barulho - Gruta.CALMA * dt)
end

return Gruta

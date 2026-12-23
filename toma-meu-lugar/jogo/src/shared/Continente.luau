--!strict
--!native
--!optimize 2
-- O mundo inteiro numa conta só: dá a altura do chão, a região, a distância da estrada e o nível da água
-- em qualquer ponto. O servidor esculpe o terreno com isto; clima, passos e plantio leem os mesmos números.
--
-- O quintal da Dona Chica fica no meio (raio 184, plano). Em volta, oito regiões em fatias de 45 graus,
-- com fronteira torta. As que têm "coração" (feira, igarapé, freezer, sertão, panelão) usam o relevo
-- próprio de shared/Relevo ali dentro e se emendam no resto do continente.

local Ilhas = require(script.Parent.Ilhas)
local Relevo = require(script.Parent.Relevo)

local noise, sin, cos, sqrt, abs, max, min, floor = math.noise, math.sin, math.cos, math.sqrt, math.abs, math.max, math.min, math.floor
local clamp, atan2 = math.clamp, math.atan2

local Continente = {}
Continente.R = 1000 -- raio médio da borda
Continente.YARD = 184

export type Regiao = { id: string, name: string, blurb: string, base: number }
local REG: { Regiao } = {
	{ id = "feira", name = "FEIRA DE DOMINGO", blurb = "a xepa nunca acaba", base = 20 },
	{ id = "mata", name = "MATA DO ASSOBIO", blurb = "se alguém assobiar, não responda", base = 16 },
	{ id = "igarape", name = "IGARAPÉ DO BOTO", blurb = "pise só na vitória-régia", base = 4 },
	{ id = "serra", name = "SERRA DO TROVÃO", blurb = "o raio mora aqui em cima", base = 60 },
	{ id = "freezer", name = "FREEZER ESQUECIDO", blurb = "alguém deixou a porta aberta", base = 58 },
	{ id = "panelao", name = "PANELÃO", blurb = "a feijoada está quase no ponto", base = 46 },
	{ id = "sertao", name = "SERTÃO DE CORDEL", blurb = "onde o desenho virou chão", base = 34 },
	{ id = "milharal", name = "MILHARAL DO ESPANTO", blurb = "o espantalho mudou de lugar?", base = 15 },
}
Continente.List = REG

local function sm(x: number): number
	x = clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

------------------------------------------------------------------ rio
-- nasce num lago na Serra, despenca numa cachoeira, atravessa o Igarapé e cai da borda do mundo
local function polar(deg: number, r: number): Vector3
	local a = math.rad(deg)
	return Vector3.new(cos(a) * r, 0, sin(a) * r)
end
Continente.SPRING = polar(151, 585) -- lago de cima
Continente.LIP = polar(143.5, 572) -- onde a água despenca
Continente.TOP_LEVEL = 58
Continente.LOW_LEVEL = -1.6
local LIP, SPRING = Continente.LIP, Continente.SPRING
local LIPDIR = (LIP - SPRING).Unit
local RIVER: { Vector3 } = { LIP + LIPDIR * 6, polar(136, 590), polar(129, 560), polar(121, 540), polar(113, 540), polar(112, 640), polar(108.5, 720), polar(113, 850), polar(109, 1100) }
local HW = 13
local LAKE = polar(112.5, 520) -- o coração do Igarapé já é um lago

local function segd(x: number, z: number, a: Vector3, b: Vector3): number
	local dx, dz = b.X - a.X, b.Z - a.Z
	local t = clamp(((x - a.X) * dx + (z - a.Z) * dz) / (dx * dx + dz * dz), 0, 1)
	local ex, ez = x - a.X - dx * t, z - a.Z - dz * t
	return sqrt(ex * ex + ez * ez)
end
function Continente.river(x: number, z: number): number
	if z < 100 then
		return 999
	end
	local d = 999
	for i = 1, #RIVER - 1 do
		d = min(d, segd(x, z, RIVER[i], RIVER[i + 1]))
	end
	return d + noise(x / 34, z / 34, 41) * 9
end

------------------------------------------------------------------ estrada
-- anel de dentro liga as oito regiões; um raio leva a cada coração; o anel de fora dá a volta por trás
local SPOKES: { { ca: number, sa: number, from: number, to: number, k: number } } = {}
for i, r in REG do
	local a = math.rad(22.5 + (i - 1) * 45)
	local isle = Ilhas.get(r.id)
	table.insert(SPOKES, {
		ca = cos(a),
		sa = sin(a),
		from = if isle then 186 else 322,
		to = if isle then isle.dist - isle.radius + 40 else 690,
		k = i * 1.7,
	})
end
local function ringIn(a: number): number
	return 322 + 15 * sin(3 * a + 1) + 9 * sin(7 * a)
end
local function ringOut(a: number): number
	return 700 + 14 * sin(4 * a + 0.6) + 8 * sin(9 * a)
end
function Continente.road(x: number, z: number): number
	local r = sqrt(x * x + z * z)
	if r < 180 or r > 760 then
		return 999
	end
	local a = atan2(z, x)
	local d = min(abs(r - ringIn(a)), abs(r - ringOut(a)))
	for _, s in SPOKES do
		local u = x * s.ca + z * s.sa
		if u > 0 then
			local v = -x * s.sa + z * s.ca
			local lat = 13 * sin(u / 58 + s.k) * sm((u - s.from - 6) / 60) * sm((s.to - u) / 60)
			local over = max(0, s.from - u) + max(0, u - s.to)
			d = min(d, sqrt((v - lat) ^ 2 + over * over))
		end
	end
	return d
end

------------------------------------------------------------------ região
-- devolve o índice da região mais perto, o da vizinha e quanto a vizinha pesa (0..0.5)
local function sector(x: number, z: number): (number, number, number)
	local warp = noise(x / 120, z / 120, 3.3) * 12 + noise(x / 38, z / 38, 8.1) * 4
	local f = ((math.deg(atan2(z, x)) + warp - 22.5) / 45) % 8
	local i = floor(f)
	local t = f - i
	if t < 0.5 then
		return i % 8 + 1, (i + 1) % 8 + 1, t
	end
	return (i + 1) % 8 + 1, i % 8 + 1, 1 - t
end
Continente.sector = sector
function Continente.edge(x: number, z: number): number
	local r = max(1, sqrt(x * x + z * z))
	local c, s = x / r, z / r
	return Continente.R + noise(c * 2.6, s * 2.6, 12) * 90 + noise(c * 9, s * 9, 13) * 26
end
function Continente.region(x: number, z: number): Regiao?
	local r = sqrt(x * x + z * z)
	if r < 196 or r > Continente.edge(x, z) + 8 then
		return nil
	end
	-- dentro de um coração, vale o coração
	for _, i in Ilhas.List do
		local c = Ilhas.center(i)
		if (x - c.X) ^ 2 + (z - c.Z) ^ 2 < (i.radius + 10) ^ 2 then
			for _, g in REG do
				if g.id == i.id then
					return g
				end
			end
		end
	end
	return REG[(sector(x, z))]
end

------------------------------------------------------------------ altura
-- o jeito do chão de cada região, por cima da altura base
local function shape(id: string, x: number, z: number, r: number): number
	if id == "feira" then
		return noise(x / 62, z / 62, 1) * 13 + noise(x / 24, z / 24, 2) * 3
	elseif id == "mata" then
		return noise(x / 58, z / 58, 4) * 24 + noise(x / 21, z / 21, 5) * 6
	elseif id == "igarape" then
		return max(-2.6, noise(x / 50, z / 50, 6) * 11 + noise(x / 18, z / 18, 7) * 2.4)
	elseif id == "serra" then
		-- lombadas largas; o topo é achatado (dá para andar em cima) e o pé desce em rampa
		local ridge = sm(1.15 - abs(noise(x / 190, z / 190, 9)) * 2.7)
		local peak = sm(noise(x / 84, z / 84, 10) * 1.5 + 0.35)
		return (ridge * 58 + ridge * peak * 44 - 18) * sm((r - 390) / 230) + noise(x / 30, z / 30, 11) * 7
	elseif id == "freezer" then
		local ridge = (1 - min(1, abs(noise(x / 90, z / 90, 14)) * 2.4)) ^ 2
		return noise(x / 70, z / 70, 15) * 24 + noise(x / 17, z / 17, 16) * 3 + sm(ridge * 1.3) * 52 * sm((r - 690) / 170)
	elseif id == "panelao" then
		return 46 * sm((r - 460) / 190) + noise(x / 52, z / 52, 18) * 22 + noise(x / 15, z / 15, 19) * 4
	elseif id == "sertao" then
		local m = noise(x / 88, z / 88, 21) + 0.45 * noise(x / 34, z / 34, 22)
		return 30 * sm((m - 0.16) / 0.06) + 22 * sm((m - 0.36) / 0.05) + noise(x / 40, z / 40, 23) * 4
	else -- milharal: patamares baixos
		local t = (noise(x / 100, z / 100, 25) + 0.6) * 4
		local k = floor(t)
		return 6 * (k + sm((t - k - 0.72) / 0.28)) - 14
	end
end

function Continente.height(x: number, z: number): number
	local r = sqrt(x * x + z * z)
	if r <= Continente.YARD then
		return 0
	end
	local i, j, w = sector(x, z)
	-- mistura larga perto da fronteira: nada de degrau entre regiões
	local t = sm((w - 0.26) / 0.48) -- em w = 0.5 dá 0.5
	local gi, gj = REG[i], REG[j]
	local base = lerp(gi.base, gj.base, t)
	local form = shape(gi.id, x, z, r)
	if t > 0.001 then
		form = lerp(form, shape(gj.id, x, z, r), t)
	end
	local rd = Continente.road(x, z)
	-- na Serra o corte da estrada abre bem mais: ladeira dos dois lados, não paredão
	local wide = lerp(if gi.id == "serra" then 58 else 22, if gj.id == "serra" then 58 else 22, t)
	local flat = sm((wide - rd) / (wide - 7))
	form *= 1 - 0.8 * flat
	local h = base * sm((r - 190) / 230) + form * sm((r - 200) / 150)

	-- coração da região
	for _, isle in Ilhas.List do
		local c = Ilhas.center(isle)
		local dx, dz = x - c.X, z - c.Z
		local d2 = dx * dx + dz * dz
		local R = isle.radius
		if d2 < (R + 40) ^ 2 then
			local a = math.rad(isle.angle)
			-- mesmo referencial de Ilhas.frame: -Z aponta para o quintal
			local lz = dx * cos(a) + dz * sin(a)
			local lx = dx * sin(a) - dz * cos(a)
			h = lerp(h, isle.y + Relevo.height(isle.id, lx, lz), sm((R + 38 - sqrt(d2)) / 44))
			break
		end
	end

	-- rio e cachoeira
	if z > 100 then
		local ds = sqrt((x - SPRING.X) ^ 2 + (z - SPRING.Z) ^ 2)
		local top = Continente.TOP_LEVEL
		local along = (x - LIP.X) * LIPDIR.X + (z - LIP.Z) * LIPDIR.Z
		if ds < 90 and along <= 0 then
			local pool = min(ds - 24, segd(x, z, SPRING, LIP + LIPDIR * 4) - 7)
			local want = top - 6 + 8 * sm((pool + 5) / 9)
			h = lerp(want, max(h, top + 1.5), sm((pool - 6) / 22))
		else
			local d = Continente.river(x, z)
			if d < 104 and (x - LAKE.X) ^ 2 + (z - LAKE.Z) ^ 2 > 92 ^ 2 then
				local low = Continente.LOW_LEVEL
				local bank = low - 6.5 + 9 * sm((d - HW + 6) / 11) + max(0, d - HW - 6) * 0.62 + max(0, d - HW - 6) ^ 2 * 0.014
				h = min(h, bank)
				if d > HW then
					h = max(h, low + 1.4)
				end
			end
		end
	end
	local e = Continente.edge(x, z)
	if r > e - 14 then
		h -= max(0, r - (e - 14)) ^ 1.5 * 0.3
	end
	return h
end

-- nível da água neste ponto, ou nil (h = altura do chão, já calculada)
function Continente.water(x: number, z: number, h: number): number?
	if z > 100 then
		local along = (x - LIP.X) * LIPDIR.X + (z - LIP.Z) * LIPDIR.Z
		if along <= 0 then
			if h < Continente.TOP_LEVEL and (x - SPRING.X) ^ 2 + (z - SPRING.Z) ^ 2 < 44 ^ 2 and h > 45 then
				return Continente.TOP_LEVEL
			end
		end
		if h < Continente.LOW_LEVEL and along > 2 and Continente.river(x, z) < HW + 8 then
			return Continente.LOW_LEVEL
		end
	end
	local ig = Ilhas.get("igarape")
	if ig and h < Relevo.WATER then
		local c = Ilhas.center(ig)
		if (x - c.X) ^ 2 + (z - c.Z) ^ 2 < 104 ^ 2 then
			return Relevo.WATER
		end
	end
	return nil
end

-- lugar para letreiro, luz e som: "quintal", id da região ou "" (fora do mundo)
function Continente.at(p: Vector3): string
	if p.X * p.X + p.Z * p.Z < 196 * 196 then
		return "quintal"
	end
	local g = Continente.region(p.X, p.Z)
	return if g then g.id else ""
end
function Continente.get(id: string): Regiao?
	for _, g in REG do
		if g.id == id then
			return g
		end
	end
	return nil
end
Continente.RIVER = RIVER

return Continente

--!strict
-- O relevo de cada ilha, em coordenadas da ilha (x para a direita, z para o fundo, -z para o quintal).
-- Altura relativa ao chão da ilha. O servidor esculpe o terreno com isto e os perigos usam o mesmo
-- número para rolar em cima do chão, sem flutuar nem afundar.

local Relevo = {}

local function sm(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
local function hill(x: number, z: number, cx: number, cz: number, r: number, h: number, edge: number): number
	local d = math.sqrt((x - cx) ^ 2 + (z - cz) ^ 2)
	return h * sm((r - d) / edge)
end
local function rough(x: number, z: number, s: number, seed: number): number
	return math.noise(x / s, z / s, seed)
end

Relevo.WATER = -1.6 -- nível da água do igarapé
Relevo.MOAT = { 36, 52 } -- fosso de caldo do Panelão (raio de dentro e de fora)

-- onde fica a luva de volta: ao lado da chegada, com o chão aplainado (não tampa a vista de quem chega)
Relevo.PAD = {
	feira = { 44, -85 },
	igarape = { 44, -92 },
	freezer = { 44, -83 },
	sertao = { 44, -90 },
	panelao = { 44, -96 },
} :: { [string]: { number } }

local function raw(id: string, x: number, z: number): number
	local r = math.sqrt(x * x + z * z)
	if id == "feira" then
		-- ladeira: a rua sobe do desembarque até o pórtico de melancia
		local y = 24 * sm((z + 66) / 128)
		local side = sm((math.abs(x) - 16) / 10)
		return y + side * (1.2 + rough(x, z, 26, 3) * 2.4) + hill(x, z, 74, 56, 34, 9, 24) + hill(x, z, -70, 30, 30, 7, 22)
	elseif id == "igarape" then
		local bank = sm((r - 84) / 14)
		local y = -8.5 + bank * 12 + rough(x, z, 20, 7) * 1.4
		y = math.max(y, -9 + hill(x, z, 0, 22, 38, 14, 20))
		y = math.max(y, -9 + hill(x, z, -56, -14, 22, 12.4, 13))
		y = math.max(y, -9 + hill(x, z, 56, 4, 24, 12.4, 14))
		y = math.max(y, -9 + hill(x, z, 40, 66, 20, 12, 12))
		return y
	elseif id == "freezer" then
		local lake = 1 - sm((r - 40) / 14)
		local y = (rough(x, z, 24, 11) + 0.3) * 6 + rough(x, z, 9, 12) * 1.2
		y = y * (1 - lake) + 0 * lake
		y += 13 * sm((z - 48) / 20)
		local path = sm((12 - math.abs(x)) / 8) * sm((-z - 30) / 12)
		return y * (1 - path)
	elseif id == "sertao" then
		local y = rough(x, z, 30, 21) * 1.6
		y = math.max(y, hill(x, z, -50, 6, 34, 14, 9))
		y = math.max(y, hill(x, z, 46, 34, 38, 24, 11))
		y = math.max(y, hill(x, z, -6, 74, 34, 36, 13))
		y = math.max(y, hill(x, z, 60, -40, 20, 8, 8))
		return y
	elseif id == "panelao" then
		local rim = 27 * sm((r - 60) / 16) * (1 - sm((r - 88) / 26)) + rough(x, z, 16, 31) * 2.4 * sm((r - 56) / 10)
		-- a boca da cratera, virada para quem chega
		local notch = sm((17 + math.max(0, r - 84) * 1.7 - math.abs(x)) / 9) * (if z < 0 then 1 else 0)
		local y = rim * (1 - notch)
		if r > Relevo.MOAT[1] and r < Relevo.MOAT[2] then
			y = -5
		end
		return y
	end
	return 0
end

function Relevo.height(id: string, x: number, z: number): number
	local h = raw(id, x, z)
	local p = Relevo.PAD[id]
	if p then
		local d = math.sqrt((x - p[1]) ^ 2 + (z - p[2]) ^ 2)
		if d < 22 then
			h *= 1 - sm((22 - d) / 9)
		end
	end
	return h
end

return Relevo

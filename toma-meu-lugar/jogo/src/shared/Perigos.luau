--!strict
-- Perigos das ilhas. Tudo é conta em cima da hora do servidor: cliente e servidor calculam o mesmo
-- lugar sem trocar mensagem. O cliente desenha; o servidor confere quem foi atingido.
-- Posições em coordenadas da ilha (use Ilhas.frame).

local Relevo = require(script.Parent.Relevo)

export type Perigo = {
	key: string,
	kind: string, -- melancia | piranha | gelo | redemoinho | feijao
	pos: Vector3,
	radius: number,
	live: boolean, -- está valendo agora (machuca)
	u: number, -- 0..1 dentro do ciclo
	push: Vector3, -- para onde joga (local)
	mark: Vector3?, -- aviso no chão
}

local Perigos = {}

local function h01(n: number): number
	local v = math.sin(n * 127.1 + 11.7) * 43758.5453
	return v - math.floor(v)
end

local MELON = { { x = -7, off = 0, per = 7.5 }, { x = 2, off = 0.36, per = 8.6 }, { x = 9, off = 0.7, per = 6.9 } }
local FISH = { { -14, -52 }, { 12, -34 }, { -30, 10 }, { 30, -10 }, { 22, 52 }, { -28, 46 } }
local ICE: { { a: Vector3, b: Vector3, per: number } } = {
	{ a = Vector3.new(-34, 0, -8), b = Vector3.new(34, 0, -8), per = 5.2 },
	{ a = Vector3.new(30, 0, 12), b = Vector3.new(-30, 0, 12), per = 4.4 },
	{ a = Vector3.new(0, 0, 32), b = Vector3.new(0, 0, -30), per = 6.1 },
}
local BEAN_SLOT = 2.4
local BEAN_FALL = 1.5

function Perigos.at(ilha: string, t: number): { Perigo }
	local out: { Perigo } = {}
	if ilha == "feira" then
		for i, m in MELON do
			local u = (t / m.per + m.off) % 1
			local z = 62 - 132 * u
			local bounce = math.abs(math.sin(u * 34)) * 2.2 * (0.3 + u)
			local x = m.x + math.sin(u * 9 + i) * 2.4
			table.insert(out, { key = "m" .. i, kind = "melancia", pos = Vector3.new(x, Relevo.height(ilha, x, z) + 3.4 + bounce, z), radius = 4.6, live = u > 0.02 and u < 0.97, u = u, push = Vector3.new(x * 0.06, 0.8, -1), mark = nil })
		end
	elseif ilha == "igarape" then
		for i, f in FISH do
			local per = 3.1 + i * 0.27
			local u = (t / per + i * 0.31) % 1
			local k = math.clamp(u / 0.42, 0, 1)
			local dir = (if i % 2 == 0 then 1 else -1)
			local x = f[1] + dir * (k * 16 - 8)
			local y = Relevo.WATER - 2 + math.sin(k * math.pi) * 13
			table.insert(out, { key = "p" .. i, kind = "piranha", pos = Vector3.new(x, y, f[2]), radius = 4, live = u < 0.42, u = u, push = Vector3.new(dir, 0.7, 0), mark = Vector3.new(f[1] - dir * 8, Relevo.WATER, f[2]) })
		end
	elseif ilha == "freezer" then
		for i, c in ICE do
			local u = (t / c.per + i * 0.27) % 1
			-- vai, bate, volta: acelera e freia
			local k = 0.5 - 0.5 * math.cos(u * 2 * math.pi)
			local p = c.a:Lerp(c.b, k)
			local d = ((c.b - c.a) :: Vector3).Unit * (if u < 0.5 then 1 else -1)
			table.insert(out, { key = "g" .. i, kind = "gelo", pos = p + Vector3.new(0, 3, 0), radius = 4.4, live = math.abs(math.sin(u * 2 * math.pi)) > 0.25, u = u, push = d + Vector3.new(0, 0.6, 0), mark = nil })
		end
	elseif ilha == "sertao" then
		for i = 1, 2 do
			local a = t * 0.23 + i * 3.1
			local x = math.sin(a) * 58 + math.sin(a * 2.7) * 14
			local z = math.cos(a * 0.8 + i) * 52 - 8
			table.insert(out, { key = "r" .. i, kind = "redemoinho", pos = Vector3.new(x, Relevo.height(ilha, x, z) + 5, z), radius = 6.2, live = true, u = (t * 0.5) % 1, push = Vector3.new(math.cos(t * 3), 1.7, math.sin(t * 3)), mark = nil })
		end
	elseif ilha == "panelao" then
		for i = 0, 5 do
			local tt = t / BEAN_SLOT + i / 6
			local n = math.floor(tt)
			local u = tt - n
			local a = h01(n * 6 + i) * math.pi * 2
			local r = if i % 2 == 0 then 54 + h01(n * 3 + i * 7) * 50 else 26 + h01(n * 5 + i) * 9
			local x, z = math.cos(a) * r, math.sin(a) * r
			local g = Relevo.height(ilha, x, z)
			local fall = u * BEAN_SLOT / BEAN_FALL
			local y = g + 2 + math.max(0, 1 - fall) * 95
			table.insert(out, { key = "f" .. i, kind = "feijao", pos = Vector3.new(x, y, z), radius = 6, live = fall > 0.94 and fall < 1.12, u = math.min(1.6, fall), push = Vector3.new(math.cos(a), 1, math.sin(a)), mark = Vector3.new(x, g, z) })
		end
	end
	return out
end

return Perigos

--!strict
-- As ilhas em volta do quintal. Tudo aqui é medida e preço; o desenho fica em server/World/Ilhas.
-- `angle` em graus (mesma conta dos ninhos: 0 = +X, 90 = +Z). Os ângulos caem ENTRE dois ninhos,
-- que é onde fica a luva de mola que arremessa para lá.

local Relevo = require(script.Parent.Relevo)

export type Ilha = {
	id: string,
	name: string,
	blurb: string,
	angle: number,
	dist: number,
	y: number, -- altura do chão
	radius: number,
	pad: number, -- distância da luva até o centro do quintal
	price: number, -- moedas para liberar a luva (0 = aberta)
	color: Color3,
	danger: string, -- o que tem de perigoso, em uma linha (aparece na placa)
}

local LIST: { Ilha } = {
	{ id = "feira", name = "FEIRA DE DOMINGO", blurb = "a xepa nunca acaba", angle = 22.5, dist = 455, y = 20, radius = 122, pad = 146, price = 0, color = Color3.fromRGB(232, 106, 42), danger = "melancia rolando ladeira abaixo" },
	{ id = "igarape", name = "IGARAPÉ DO BOTO", blurb = "pise só na vitória-régia", angle = 112.5, dist = 470, y = 0, radius = 128, pad = 146, price = 400, color = Color3.fromRGB(38, 128, 104), danger = "piranha que pula" },
	{ id = "freezer", name = "FREEZER ESQUECIDO", blurb = "alguém deixou a porta aberta", angle = 202.5, dist = 480, y = 58, radius = 120, pad = 146, price = 2500, color = Color3.fromRGB(74, 160, 214), danger = "cubo de gelo deslizando" },
	{ id = "sertao", name = "SERTÃO DE CORDEL", blurb = "onde o desenho virou chão", angle = 292.5, dist = 470, y = 34, radius = 126, pad = 146, price = 9000, color = Color3.fromRGB(196, 84, 40), danger = "redemoinho que arranca do chão" },
	{ id = "panelao", name = "PANELÃO", blurb = "a feijoada está quase no ponto", angle = 247.5, dist = 690, y = 92, radius = 132, pad = 120, price = 35000, color = Color3.fromRGB(196, 44, 32), danger = "feijão em brasa caindo do céu" },
}

local Ilhas = {}
Ilhas.List = LIST

local byId: { [string]: Ilha } = {}
for _, i in LIST do
	byId[i.id] = i
end

function Ilhas.get(id: string): Ilha?
	return byId[id]
end

function Ilhas.center(i: Ilha): Vector3
	local a = math.rad(i.angle)
	return Vector3.new(math.cos(a) * i.dist, i.y, math.sin(a) * i.dist)
end

-- referencial da ilha: -Z aponta para o quintal
function Ilhas.frame(i: Ilha): CFrame
	local c = Ilhas.center(i)
	return CFrame.lookAt(c, Vector3.new(0, i.y, 0))
end

-- luva do quintal que manda para a ilha / luva da ilha que manda de volta
function Ilhas.padOut(i: Ilha): CFrame
	local a = math.rad(i.angle)
	local dir = Vector3.new(math.cos(a), 0, math.sin(a))
	return CFrame.lookAt(dir * i.pad, dir * (i.pad + 10))
end
function Ilhas.padBack(i: Ilha): CFrame
	local p = Relevo.PAD[i.id]
	return Ilhas.frame(i) * CFrame.new(p[1], 0, p[2])
end
function Ilhas.landOut(i: Ilha): Vector3
	return (Ilhas.frame(i) * CFrame.new(0, 4, -(i.radius - 30))).Position
end
function Ilhas.landBack(i: Ilha): Vector3
	local a = math.rad(i.angle)
	return Vector3.new(math.cos(a), 0, math.sin(a)) * 66 + Vector3.new(0, 4, 0)
end

-- em qual ilha está este ponto ("quintal" = a do meio; "" = no ar entre elas)
function Ilhas.at(p: Vector3): string
	if Vector2.new(p.X, p.Z).Magnitude < 196 then
		return "quintal"
	end
	for _, i in LIST do
		local c = Ilhas.center(i)
		if Vector2.new(p.X - c.X, p.Z - c.Z).Magnitude < i.radius + 14 then
			return i.id
		end
	end
	return ""
end

-- Arremesso: posição no instante u (0..1). Mesma conta no cliente e no servidor.
function Ilhas.flightTime(from: Vector3, to: Vector3): number
	return 1.5 + (to - from).Magnitude / 260
end
function Ilhas.flight(from: Vector3, to: Vector3, u: number): Vector3
	local apex = 46 + (to - from).Magnitude * 0.16
	return from:Lerp(to, u) + Vector3.new(0, 4 * apex * u * (1 - u), 0)
end

return Ilhas

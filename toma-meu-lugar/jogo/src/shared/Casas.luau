--!strict
-- As cinco casas em que se entra: quem mora, onde fica e o que o baú do porão dá por dia.
-- Medidas em unidades da escultura; K transforma em studs.

export type Casa = {
	id: string,
	ilha: string,
	name: string, -- aparece ao entrar
	line: string,
	cellar: string, -- nome do porão
	coins: number, -- moedas do baú, por dia (antes do multiplicador)
	door: number, -- z da folha da porta
	rx: number, -- meia largura e meio comprimento da sala
	rz: number,
	top: number, -- altura do teto
	floor: Enum.Material, -- manda no som do passo
	below: Enum.Material,
	light: Color3,
	lightBelow: Color3,
}

local M = Enum.Material
local LIST: { Casa } = {
	{ id = "jaca", ilha = "feira", name = "CASA NA JACA", line = "Doce de dentro para fora.", cellar = "PORÃO DA COMPOTA", coins = 90, door = -3.8, rx = 3.4, rz = 3.4, top = 5.8, floor = M.Wood, below = M.WoodPlanks, light = Color3.fromRGB(255, 214, 120), lightBelow = Color3.fromRGB(255, 176, 96) },
	{ id = "peixe", ilha = "igarape", name = "CASA DO PEIXE", line = "Entre pela boca, cuidado com a língua.", cellar = "PORÃO DE AZULEJO", coins = 220, door = -4.6, rx = 3.2, rz = 4.2, top = 5.2, floor = M.WoodPlanks, below = M.Marble, light = Color3.fromRGB(255, 226, 170), lightBelow = Color3.fromRGB(120, 220, 240) },
	{ id = "iglu", ilha = "freezer", name = "IGLU-GELADEIRA", line = "Feche a porta para não perder o frio.", cellar = "SORVETERIA SECRETA", coins = 650, door = -4.7, rx = 3.8, rz = 3.8, top = 4.2, floor = M.Wood, below = M.Marble, light = Color3.fromRGB(214, 238, 255), lightBelow = Color3.fromRGB(255, 190, 220) },
	{ id = "chapeu", ilha = "sertao", name = "CASA DO CHAPÉU", line = "O teto é de couro e o chão é de ladrilho.", cellar = "CISTERNA", coins = 1800, door = -3.7, rx = 3.6, rz = 3.6, top = 3.9, floor = M.Marble, below = M.Brick, light = Color3.fromRGB(255, 200, 120), lightBelow = Color3.fromRGB(130, 220, 230) },
	{ id = "bule", ilha = "panelao", name = "CASA NO BULE", line = "Café passado agora mesmo.", cellar = "FORNO DO TEMPERO", coins = 5000, door = -3.85, rx = 3.6, rz = 3.6, top = 5.2, floor = M.Marble, below = M.Brick, light = Color3.fromRGB(255, 232, 196), lightBelow = Color3.fromRGB(255, 130, 60) },
}

local Casas = {}
Casas.List = LIST
Casas.K = 3.2
Casas.DOOR_W = 0.74 -- meia largura do vão
Casas.HOLE = { x0 = 0.85, x1 = 2.15, z0 = -1.45, z1 = 1.15 } -- buraco da escada
Casas.CEIL, Casas.DEEP, Casas.RUN, Casas.R = -1.1, -3.9, 3.2, 2.95 -- porão
Casas.CHEST = { -0.1, 2.42 }
Casas.FICHA = 1

function Casas.get(id: string): Casa?
	for _, c in LIST do
		if c.id == id then
			return c
		end
	end
	return nil
end

-- onde está um ponto local da casa (já dividido por K): "sala", "porao" ou nada
function Casas.where(c: Casa, p: Vector3): string?
	if p.Y < -0.55 and p.Y > Casas.DEEP - 0.8 and p.X * p.X + p.Z * p.Z < (Casas.R + 0.2) ^ 2 then
		return "porao"
	elseif p.Y >= -0.55 and p.Y < c.top + 0.6 and (p.X / (c.rx + 0.15)) ^ 2 + (p.Z / (c.rz + 0.15)) ^ 2 < 1 then
		return "sala"
	end
	return nil
end

return Casas

--!strict
-- A Chocadeira: a geladeira de vó da Dona Chica que virou galinha choca. O corpo (com o visor de ovos na
-- barriga, asas de pano de prato e o botijão do lado) é uma peça esculpida; atrás ficam a grade quente onde a
-- casa seca meia, o motor com o gato em cima e o rabo de espanador, que abana a cada ovo; a cabeça é
-- outra, que gira, mira e cospe o ovo pelo bico. Aqui ficam também as partes que o jogo mexe.
-- O cliente anima: giro da cabeça (atributo AimYaw), coice, ponteiro do termômetro, fumaça, luz do visor.

local Kit = require(script.Parent.Kit)
local Peca = require(script.Parent.Peca)

local P = Kit.P

local Chocadeira = {}

Chocadeira.Scale = 1.7
local RABO = Vector3.new(0, 6.45, 2.2) -- pé do leque de espanadores, na medida da escultura

export type Info = { model: Model, turret: Model, muzzle: BasePart, turretPivot: CFrame }

local function nc(props: Kit.Props?): Kit.Props
	local t: Kit.Props = { CanCollide = false, CanQuery = false, CanTouch = false }
	if props then
		for k, v in props do
			t[k] = v
		end
	end
	return t
end

function Chocadeira.build(parent: Instance): Info
	local m = Kit.model(parent, "Chocadeira")
	m:SetAttribute("Chocadeira", true)
	Peca.poe(m, "geladeira", CFrame.new(), 2.5, "Geladeira")
	Peca.poe(m, "visorchoca", CFrame.new(), 2.5, "Visor")
	Peca.poe(m, "costaschoca", CFrame.new(), 2.5, "Costas")
	local rabo = Peca.poe(m, "rabochoca", CFrame.new(RABO * 2.5), 2.5, "Rabo")
	-- corpo sólido: tijolos + geladeira, e o botijão
	Peca.corpo(m, Vector3.new(15.4, 25.6, 11.8), CFrame.new(0, 12.8, 0))
	Peca.corpo(m, Vector3.new(4.4, 6, 4.4), CFrame.new(10.6, 3, 2.25))

	Peca.corpo(m, Vector3.new(6.2, 3.6, 4.3), CFrame.new(2.9, 1.8, 8.4)) -- o motor no caixote

	-- vidro da barriga, com a lâmpada que choca os ovos
	local glass = Kit.part(m, Vector3.new(8.7, 6.7, 0.12), CFrame.new(0, 16.5, -6.32), Color3.fromRGB(255, 196, 110), Enum.Material.Glass, nc({ Name = "Window", Transparency = 0.72, Reflectance = 0.12 }))
	Kit.light(glass, "SurfaceLight", { Face = Enum.NormalId.Front, Color = Color3.fromRGB(255, 190, 110), Brightness = 1.6, Range = 14, Angle = 110 })
	Kit.light(glass, "PointLight", { Color = Color3.fromRGB(255, 176, 90), Brightness = 0.8, Range = 9 })

	-- ponteiro do termômetro (o mostrador é pintado na porta; o cliente faz o ponteiro tremer)
	local dialCF = CFrame.new(-3, 9.375, -6.72)
	local needle = Kit.part(m, Vector3.new(0.2, 1.5, 0.1), dialCF * CFrame.new(0, 0.65, 0), P.Tomato, Enum.Material.SmoothPlastic, nc({ Name = "Needle" }))
	needle:SetAttribute("Pivot", dialCF)
	Kit.ball(m, 0.5, dialCF.Position, P.Ink, Enum.Material.Metal, nc({ Name = "DialFace" }))

	-- extensão laranja saindo de trás e indo até a tomada da praça
	local cord = { Vector3.new(-3, 4, 5.9), Vector3.new(-3, 3.7, 6.6), Vector3.new(-3.1, 0.35, 7.6), Vector3.new(-4.6, 0.35, 9), Vector3.new(-6.4, 0.35, 10.6), Vector3.new(-5.9, 0.3, 12.4), Vector3.new(-4.95, 0.2, 13.9) }
	local antes = cord[1]
	for i = 1, #cord - 1 do
		-- curva que passa por todos os pontos: fio de verdade não dobra em quina
		local p0, p1, p2, p3 = cord[math.max(i - 1, 1)], cord[i], cord[i + 1], cord[math.min(i + 2, #cord)]
		for k = 1, 5 do
			local t = k / 5
			local p = 0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t * t * t)
			p = Vector3.new(p.X, math.max(p.Y, 0.2), p.Z)
			Kit.tube(m, antes, p, 0.3, Color3.fromRGB(230, 110, 30), Enum.Material.SmoothPlastic, nc())
			antes = p
		end
	end

	-- cabeça giratória (o cliente gira pelo atributo AimYaw, sempre em volta do eixo em pé)
	local turret = Kit.model(m, "Turret")
	local pivotCF = CFrame.new(0, 26.1, 0)
	local hub = Kit.cyl(turret, 0.9, 2.2, pivotCF * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(70, 70, 74), Enum.Material.SmoothPlastic, nc({ Name = "Hub", Transparency = 1, CastShadow = false }))
	hub.PivotOffset = CFrame.Angles(0, 0, math.rad(-90))
	turret.PrimaryPart = hub
	Peca.poe(turret, "cabecachoca", pivotCF, 2, "Cabeca")
	-- a ponta do bico: um tubo que aponta para a frente e uns 29 graus para cima
	local muzzle = Kit.part(turret, Vector3.new(1, 1, 1), pivotCF * CFrame.new(0, 5.72, -6.48) * CFrame.Angles(math.atan(0.55), 0, 0), P.Ink, Enum.Material.SmoothPlastic, nc({ Name = "Muzzle", Transparency = 1, CastShadow = false }))

	-- a Chocadeira é o marco do quintal: precisa ser vista de qualquer ninho
	m.WorldPivot = CFrame.new(0, 0, 0)
	m:ScaleTo(Chocadeira.Scale)
	-- o leque gira no pé, onde os cabos se juntam
	rabo.PivotOffset = rabo.CFrame:ToObjectSpace(CFrame.new(RABO * 2.5 * Chocadeira.Scale))
	return { model = m, turret = turret, muzzle = muzzle, turretPivot = turret:GetPivot() }
end

-- A tomada onde a Chocadeira é ligada, na beira da praça: três furos fazem uma cara de susto.
-- O fio sai do lado dela exatamente onde a extensão laranja termina.
function Chocadeira.tomada(parent: Instance): BasePart
	local k = 1.2 * Chocadeira.Scale
	local fim = Vector3.new(-5, 0, 13.8) * Chocadeira.Scale
	return Peca.poe(parent, "tomadao", CFrame.new(fim + Vector3.new(1.72, 0, 1) * k) * CFrame.Angles(0, math.pi, 0), k)
end

-- O gato que mora em cima do motor, no quentinho: respira, ronca e leva susto (client/Mexe)
function Chocadeira.gato(parent: Instance): BasePart
	local k = 2.5 * Chocadeira.Scale
	return Peca.poe(parent, "gatomotor", CFrame.new(Vector3.new(1.15, 1.44, 3.35) * k) * CFrame.Angles(0, math.pi, 0), 0.7 * k)
end

-- Para onde a cabeça precisa girar para mirar num ponto do chão
function Chocadeira.yawTo(target: Vector3): number
	return math.atan2(-target.X, -target.Z)
end

return Chocadeira

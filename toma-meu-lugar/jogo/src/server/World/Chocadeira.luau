--!strict
-- A Chocadeira: geladeira antiga turquesa virada chocadeira. Porta com visor quentinho cheio de
-- ovos, termômetro de ponteiro, botijão de gás do lado e, em cima, uma cúpula de vidro e um canhão
-- feito de lata de leite em pó que gira e atira ovos pelo quintal.
-- O cliente anima: giro do canhão (atributo AimYaw), coice, ponteiro, fumaça, luz do visor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)

local P = Kit.P

local Chocadeira = {}

Chocadeira.Scale = 1.7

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

local function label(part: BasePart, face: Enum.NormalId, text: string, color: Color3, font: Enum.Font, ppu: number, props: { [string]: any }?)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppu
	sg.LightInfluence = 0.6
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Text = text
	t.TextScaled = true
	t.Font = font
	t.TextColor3 = color
	if props then
		for k, v in props do
			(t :: any)[k] = v
		end
	end
	t.Parent = sg
	sg.Parent = part
	return t
end

function Chocadeira.build(parent: Instance): Info
	local m = Kit.model(parent, "Chocadeira")
	m:SetAttribute("Chocadeira", true)
	local W, H, D = 16, 22, 12
	local baseY = 2.2 -- pés
	local body = CFrame.new(0, baseY + H / 2, 0) -- frente para -Z

	-- pés cromados e base
	for _, x in { -6, 6 } do
		for _, z in { -4, 4 } do
			Kit.cyl(m, baseY, 1.6, CFrame.new(x, baseY / 2, z) * CFrame.Angles(0, 0, math.rad(90)), P.Chrome, Enum.Material.Metal)
		end
	end
	-- corpo: metade de cima turquesa, rodapé creme (geladeira dos anos 60)
	Kit.pillBox(m, Vector3.new(W, H, D), body, 2.6, P.Turquoise, Enum.Material.SmoothPlastic)
	Kit.pillBox(m, Vector3.new(W + 0.1, 3, D + 0.1), CFrame.new(0, baseY + 1.6, 0), 1.2, P.Cream, Enum.Material.SmoothPlastic, nc())
	-- vinco da porta e dobradiças
	Kit.part(m, Vector3.new(W - 2, 0.25, 0.2), body * CFrame.new(0, -3, -D / 2 - 0.02), P.TurquoiseDeep, Enum.Material.SmoothPlastic, nc())
	for _, y in { 6, -7 } do
		Kit.cyl(m, 1.4, 0.9, body * CFrame.new(-W / 2 + 0.2, y, -D / 2 + 0.4) * CFrame.Angles(0, 0, math.rad(90)), P.Chrome, Enum.Material.Metal, nc())
	end
	-- puxador cromado vertical
	local hx = W / 2 - 2
	Kit.tube(m, (body * CFrame.new(hx, 5.5, -D / 2 - 1)).Position, (body * CFrame.new(hx, -1.5, -D / 2 - 1)).Position, 0.7, P.Chrome, Enum.Material.Metal, nc({ Reflectance = 0.3 }))
	for _, y in { 5.5, -1.5 } do
		Kit.tube(m, (body * CFrame.new(hx, y, -D / 2 - 1)).Position, (body * CFrame.new(hx, y, -D / 2)).Position, 0.5, P.Chrome, Enum.Material.Metal, nc())
	end
	-- visor redondo com ovos quentinhos dentro (luz laranja)
	local win = body * CFrame.new(-1.5, 2.5, -D / 2 - 0.1)
	Kit.cyl(m, 0.5, 9, win * CFrame.Angles(0, math.rad(90), 0), P.Chrome, Enum.Material.Metal, nc({ Reflectance = 0.25 }))
	local glass = Kit.cyl(m, 0.55, 7.8, win * CFrame.new(0, 0, -0.05) * CFrame.Angles(0, math.rad(90), 0), P.EggDeep, Enum.Material.Neon, nc({ Name = "Window", Transparency = 0.15 }))
	Kit.light(glass, "SurfaceLight", { Face = Enum.NormalId.Left, Color = P.EggDeep, Brightness = 2.4, Range = 14, Angle = 120 })
	local eggColors = { P.Cream, P.Paper, P.White, P.Sky, P.Cream }
	for i = 1, 5 do
		local a = i / 5 * math.pi * 2
		Kit.ellipsoid(m, Vector3.new(1.4, 1.8, 1.4), win * CFrame.new(math.cos(a) * 2, math.sin(a) * 2 - 0.4, -0.5), eggColors[i], Enum.Material.SmoothPlastic, nc())
	end
	-- termômetro de ponteiro (o cliente faz o ponteiro tremer)
	local dialCF = body * CFrame.new(-1.5, -6.4, -D / 2 - 0.15)
	Kit.cyl(m, 0.3, 4.6, dialCF * CFrame.Angles(0, math.rad(90), 0), P.Chrome, Enum.Material.Metal, nc())
	local face = Kit.cyl(m, 0.32, 4, dialCF * CFrame.new(0, 0, -0.03) * CFrame.Angles(0, math.rad(90), 0), P.White, Enum.Material.SmoothPlastic, nc({ Name = "DialFace" }))
	label(face, Enum.NormalId.Left, "°C", P.Ink, Enum.Font.FredokaOne, 30, { Size = UDim2.fromScale(0.4, 0.25), Position = UDim2.fromScale(0.3, 0.62) })
	for i = 0, 6 do
		local a = math.rad(-120 + i * 40)
		Kit.part(m, Vector3.new(0.12, 0.5, 0.1), dialCF * CFrame.new(math.sin(a) * 1.6, math.cos(a) * 1.6, -0.22) * CFrame.Angles(0, 0, -a), if i >= 5 then P.Tomato else P.Ink, Enum.Material.SmoothPlastic, nc())
	end
	local needle = Kit.part(m, Vector3.new(0.14, 1.6, 0.08), dialCF * CFrame.new(0, 0.7, -0.28), P.Tomato, Enum.Material.SmoothPlastic, nc({ Name = "Needle" }))
	needle:SetAttribute("Pivot", dialCF * CFrame.new(0, 0, -0.28))
	Kit.ball(m, 0.4, (dialCF * CFrame.new(0, 0, -0.3)).Position, P.Ink, Enum.Material.SmoothPlastic, nc())
	-- plaquinha cromada com o nome
	local plate = Kit.part(m, Vector3.new(8, 1.6, 0.2), body * CFrame.new(0, 8.6, -D / 2 - 0.05), P.Chrome, Enum.Material.Metal, nc({ Reflectance = 0.2 }))
	label(plate, Enum.NormalId.Front, "Chocadeira", P.TomatoDeep, Enum.Font.Fondamento, 40)

	-- botijão de gás do lado direito com mangueira laranja
	local bj = Vector3.new(W / 2 + 3.4, 0, 2)
	Kit.cyl(m, 5, 3.6, CFrame.new(bj + Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.SkyDeep, Enum.Material.SmoothPlastic)
	Kit.ball(m, 3.6, bj + Vector3.new(0, 5, 0), P.SkyDeep, Enum.Material.SmoothPlastic, nc())
	Kit.cyl(m, 0.8, 1.8, CFrame.new(bj + Vector3.new(0, 6.8, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Chrome, Enum.Material.Metal, nc())
	Kit.ball(m, 0.8, bj + Vector3.new(0, 7.4, 0), P.Tomato, Enum.Material.SmoothPlastic, nc())
	local hose = { bj + Vector3.new(0, 7.2, 0), bj + Vector3.new(-1.4, 6, -1), Vector3.new(W / 2 + 0.6, 4.5, 1) }
	for i = 1, #hose - 1 do
		Kit.tube(m, hose[i], hose[i + 1], 0.45, P.EggDeep, Enum.Material.Rubber, nc())
	end
	-- placa de aviso pendurada com barbante
	local warn = Kit.part(m, Vector3.new(6, 2.6, 0.2), CFrame.new(-W / 2 - 0.2, baseY + 11, 0) * CFrame.Angles(0, math.rad(-90), 0) * CFrame.Angles(0, 0, math.rad(4)), P.Paper, Enum.Material.Wood, nc())
	label(warn, Enum.NormalId.Front, "NÃO MEXA!\n— Dona Chica", P.TomatoDeep, Enum.Font.PermanentMarker, 30)

	-- tampo: cúpula de vidro com ovos e o canhão em cima
	local topY = baseY + H
	Kit.cyl(m, 1, 12, CFrame.new(0, topY + 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)), P.Chrome, Enum.Material.Metal)
	Kit.ellipsoid(m, Vector3.new(11, 8, 11), CFrame.new(0, topY + 1.5, 0), P.Sky, Enum.Material.Glass, nc({ Transparency = 0.6, Reflectance = 0.15 }))
	for i = 1, 7 do
		local a = i / 7 * math.pi * 2
		Kit.ellipsoid(m, Vector3.new(1.5, 1.9, 1.5), CFrame.new(math.cos(a) * 2.8, topY + 2.2, math.sin(a) * 2.8), eggColors[(i % 5) + 1], Enum.Material.SmoothPlastic, nc())
	end
	-- torre giratória (o cliente gira pelo atributo AimYaw)
	local turret = Kit.model(m, "Turret")
	local pivotCF = CFrame.new(0, topY + 5.8, 0)
	local hub = Kit.cyl(turret, 1.6, 5, pivotCF * CFrame.Angles(0, 0, math.rad(90)), P.Tomato, Enum.Material.SmoothPlastic, { Name = "Hub" })
	turret.PrimaryPart = hub
	-- lata de leite em pó (canhão) inclinada 35° para cima
	local can = pivotCF * CFrame.new(0, 2.2, 0) * CFrame.Angles(math.rad(35), 0, 0)
	Kit.cyl(turret, 8, 4.4, can * CFrame.new(0, 0, -2.4) * CFrame.Angles(0, math.rad(90), 0), P.Egg, Enum.Material.Metal, { Name = "Barrel" })
	for _, z in { 0.6, -2.4, -5.6 } do
		Kit.cyl(turret, 0.35, 4.6, can * CFrame.new(0, 0, z) * CFrame.Angles(0, math.rad(90), 0), P.Chrome, Enum.Material.Metal, nc())
	end
	local labelBand = Kit.cyl(turret, 3.4, 4.5, can * CFrame.new(0, 0, -2.4) * CFrame.Angles(0, math.rad(90), 0), P.Tomato, Enum.Material.SmoothPlastic, nc())
	local _ = labelBand
	local muzzle = Kit.part(turret, Vector3.new(1, 1, 1), can * CFrame.new(0, 0, -6.6), P.Ink, Enum.Material.SmoothPlastic, nc({ Name = "Muzzle", Transparency = 1 }))
	-- boca escura da lata
	Kit.cyl(turret, 0.2, 3.8, can * CFrame.new(0, 0, -6.45) * CFrame.Angles(0, math.rad(90), 0), P.Ink, Enum.Material.SmoothPlastic, nc())
	-- suportes
	for _, x in { -2.6, 2.6 } do
		Kit.part(turret, Vector3.new(0.5, 3.4, 1.4), pivotCF * CFrame.new(x, 1.4, 0), P.TomatoDeep, Enum.Material.Metal, nc())
	end
	-- antena com bandeirinha
	Kit.tube(m, Vector3.new(4.5, topY + 1, 4.5), Vector3.new(4.5, topY + 12, 4.5), 0.25, P.Chrome, Enum.Material.Metal, nc())
	Kit.wedge(m, Vector3.new(0.1, 1.6, 2.6), CFrame.new(4.5, topY + 11.2, 5.8) * CFrame.Angles(0, math.rad(90), 0), P.Tomato, Enum.Material.Fabric, nc({ Name = "Flag" }))
	-- cabos de luz de festa saindo do topo (as bandeirinhas do quintal amarram aqui)
	Kit.ring(m, CFrame.new(0, topY + 1.1, 0) * CFrame.Angles(0, 0, math.rad(90)), 6.2, 0.4, P.Egg, Enum.Material.Neon, 24)

	-- a Chocadeira é o marco do quintal: precisa ser vista de qualquer ninho
	m.WorldPivot = CFrame.new(0, 0, 0)
	m:ScaleTo(Chocadeira.Scale)
	return { model = m, turret = turret, muzzle = muzzle, turretPivot = turret:GetPivot() }
end

-- Para onde a lata precisa girar para mirar num ponto do chão
function Chocadeira.yawTo(target: Vector3): number
	return math.atan2(-target.X, -target.Z)
end

local _ = Config
return Chocadeira

--!strict
-- A Chocadeira: geladeira de vó (verde-água desbotado, puxador de alavanca) calçada em tijolo
-- baiano, virada chocadeira. Visor com prateleira de ovos, termômetro de ponteiro, ímãs, calendário
-- do mercadinho, botijão do lado e, em cima, um canhão de cano de PVC num aro de bicicleta.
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

local OSWALD = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
local MONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)

local function label(part: BasePart, face: Enum.NormalId, text: string, color: Color3, font: Font, ppu: number, props: { [string]: any }?)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppu
	sg.LightInfluence = 0.8
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Text = text
	t.TextScaled = true
	t.FontFace = font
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

-- cores próprias: esmalte de geladeira dos anos 60, já amarelado, cromo gasto e ferrugem
local ENAMEL = Color3.fromRGB(156, 196, 176) -- verde-água desbotado
local ENAMEL_SHADE = Color3.fromRGB(128, 168, 150)
local CHROME = Color3.fromRGB(196, 198, 196)
local RUST = Color3.fromRGB(156, 96, 58)
local GASKET = Color3.fromRGB(58, 60, 62)
local BRICK = Color3.fromRGB(168, 84, 52)
local PVC = Color3.fromRGB(232, 230, 222)
local TAPE = Color3.fromRGB(150, 152, 156)

-- tijolo baiano de 8 furos (o calço clássico de tudo que fica no quintal)
local function brick(m: Model, cf: CFrame)
	Kit.part(m, Vector3.new(3.6, 1.6, 2.2), cf, BRICK, Enum.Material.Sandstone)
	for ix = 0, 3 do
		for iy = 0, 1 do
			Kit.part(m, Vector3.new(0.6, 0.45, 0.05), cf * CFrame.new(-1.2 + ix * 0.8, -0.35 + iy * 0.7, -1.11), Color3.fromRGB(70, 34, 22), Enum.Material.SmoothPlastic, nc())
		end
	end
end

function Chocadeira.build(parent: Instance): Info
	local m = Kit.model(parent, "Chocadeira")
	m:SetAttribute("Chocadeira", true)
	local W, H, D = 15, 22, 11.5
	local baseY = 3.2 -- dois tijolos
	local body = CFrame.new(0, baseY + H / 2, 0) -- frente para -Z
	local front = -D / 2

	-- calços: pilhas de tijolo baiano, uma delas torta
	for _, x in { -5.2, 5.2 } do
		for _, z in { -3.6, 3.6 } do
			local tw = if x > 0 and z < 0 then 0.12 else 0
			brick(m, CFrame.new(x, 0.8, z) * CFrame.Angles(0, tw, 0))
			brick(m, CFrame.new(x + 0.15, 2.4, z) * CFrame.Angles(0, -tw * 0.5 + 0.04, 0))
		end
	end

	-- corpo: cantos bem redondos em cima (geladeira de vó), base mais reta
	Kit.pillBox(m, Vector3.new(W, H, D), body, 2.4, ENAMEL, Enum.Material.SmoothPlastic, { Reflectance = 0.04 })
	-- rodapé mais escuro com grade cromada
	local kick = body * CFrame.new(0, -H / 2 + 1.6, front - 0.02)
	Kit.part(m, Vector3.new(W - 3, 2.2, 0.2), kick, GASKET, Enum.Material.Metal, nc())
	for i = 0, 3 do
		Kit.part(m, Vector3.new(W - 3.4, 0.18, 0.12), kick * CFrame.new(0, -0.75 + i * 0.5, -0.12), CHROME, Enum.Material.Metal, nc())
	end
	-- porta: borracha escura em volta e a porta saltada
	local door = body * CFrame.new(0, 1.4, front)
	local dw, dh = W - 1.6, H - 5.2
	Kit.pillBox(m, Vector3.new(dw, dh, 0.8), door * CFrame.new(0, 0, -0.2), 1.6, ENAMEL, Enum.Material.SmoothPlastic, nc({ Reflectance = 0.05 }))
	for _, sy in { -1, 1 } do
		Kit.part(m, Vector3.new(dw - 2.6, 0.16, 0.5), door * CFrame.new(0, sy * (dh / 2 + 0.1), 0.05), GASKET, Enum.Material.Rubber, nc())
	end
	for _, sx in { -1, 1 } do
		Kit.part(m, Vector3.new(0.16, dh - 2.6, 0.5), door * CFrame.new(sx * (dw / 2 + 0.1), 0, 0.05), GASKET, Enum.Material.Rubber, nc())
	end
	-- dobradiças cromadas à esquerda
	for _, y in { dh / 2 - 1.6, -dh / 2 + 1.6 } do
		Kit.part(m, Vector3.new(0.9, 1.8, 1.2), door * CFrame.new(-dw / 2 - 0.2, y, -0.3), CHROME, Enum.Material.Metal, nc())
	end
	-- puxador de alavanca (a peça mais reconhecível dessas geladeiras)
	local hcf = door * CFrame.new(dw / 2 - 1.6, 0.6, -0.65)
	Kit.pillBox(m, Vector3.new(1.4, 4.2, 0.4), hcf, 0.3, CHROME, Enum.Material.Metal, nc({ Reflectance = 0.25 }))
	Kit.pillBox(m, Vector3.new(0.9, 3.4, 0.9), hcf * CFrame.new(0.2, -0.3, -0.6) * CFrame.Angles(0, 0, math.rad(-8)), 0.4, CHROME, Enum.Material.Metal, nc({ Reflectance = 0.3 }))

	-- visor retangular no alto da porta: prateleira de arame com ovos e luz de lâmpada
	local win = door * CFrame.new(-1.4, 3.6, -0.62)
	Kit.pillBox(m, Vector3.new(8.4, 5.4, 0.35), win, 0.6, CHROME, Enum.Material.Metal, nc({ Reflectance = 0.2 }))
	Kit.part(m, Vector3.new(7.6, 4.6, 0.1), win * CFrame.new(0, 0, -0.1), Color3.fromRGB(64, 40, 22), Enum.Material.SmoothPlastic, nc())
	local glass = Kit.part(m, Vector3.new(7.6, 4.6, 0.12), win * CFrame.new(0, 0, -0.32), Color3.fromRGB(255, 196, 110), Enum.Material.Glass, nc({ Name = "Window", Transparency = 0.55, Reflectance = 0.15 }))
	Kit.light(glass, "SurfaceLight", { Face = Enum.NormalId.Front, Color = Color3.fromRGB(255, 190, 110), Brightness = 1.6, Range = 10, Angle = 100 })
	local eggTints = { Color3.fromRGB(240, 226, 200), Color3.fromRGB(214, 170, 120), Color3.fromRGB(246, 238, 222), Color3.fromRGB(200, 150, 104) }
	for row = 0, 1 do
		Kit.part(m, Vector3.new(7.4, 0.12, 0.6), win * CFrame.new(0, -1.7 + row * 2.2, -0.05), CHROME, Enum.Material.Metal, nc())
		for i = 0, 4 do
			Kit.ellipsoid(m, Vector3.new(1.05, 1.35, 1.05), win * CFrame.new(-2.9 + i * 1.45, -1.05 + row * 2.2, -0.1), eggTints[(i + row) % #eggTints + 1], Enum.Material.SmoothPlastic, nc())
		end
	end

	-- termômetro de ponteiro (o cliente faz o ponteiro tremer)
	local dialCF = door * CFrame.new(-2.2, -3.6, -0.66)
	Kit.cyl(m, 0.35, 4.4, dialCF * CFrame.Angles(0, math.rad(90), 0), CHROME, Enum.Material.Metal, nc({ Reflectance = 0.2 }))
	local face = Kit.cyl(m, 0.38, 3.8, dialCF * CFrame.new(0, 0, -0.04) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(240, 232, 210), Enum.Material.SmoothPlastic, nc({ Name = "DialFace" }))
	label(face, Enum.NormalId.Left, "°C", P.Ink, OSWALD, 30, { Size = UDim2.fromScale(0.36, 0.22), Position = UDim2.fromScale(0.32, 0.64) })
	for i = 0, 6 do
		local a = math.rad(-120 + i * 40)
		Kit.part(m, Vector3.new(0.1, 0.45, 0.1), dialCF * CFrame.new(math.sin(a) * 1.5, math.cos(a) * 1.5, -0.24) * CFrame.Angles(0, 0, -a), if i >= 5 then P.Tomato else P.Ink, Enum.Material.SmoothPlastic, nc())
	end
	local needle = Kit.part(m, Vector3.new(0.12, 1.5, 0.08), dialCF * CFrame.new(0, 0.65, -0.3), P.Tomato, Enum.Material.SmoothPlastic, nc({ Name = "Needle" }))
	needle:SetAttribute("Pivot", dialCF * CFrame.new(0, 0, -0.3))
	Kit.ball(m, 0.36, (dialCF * CFrame.new(0, 0, -0.32)).Position, P.Ink, Enum.Material.Metal, nc())

	-- emblema cromado
	local plate = Kit.part(m, Vector3.new(6.4, 1.1, 0.16), body * CFrame.new(0, H / 2 - 2.4, front - 0.05), CHROME, Enum.Material.Metal, nc({ Reflectance = 0.25 }))
	label(plate, Enum.NormalId.Front, "CHOCADEIRA", Color3.fromRGB(150, 38, 32), OSWALD, 44)

	-- ímãs de geladeira e o calendário do mercadinho (a geladeira é da Dona Chica, ora)
	local cal = Kit.part(m, Vector3.new(3.2, 4.4, 0.05), door * CFrame.new(3.6, -3.2, -0.66) * CFrame.Angles(0, 0, math.rad(-3)), Color3.fromRGB(242, 236, 222), Enum.Material.Cardboard, nc())
	label(cal, Enum.NormalId.Front, "MERCADINHO\nDO ZÉ", Color3.fromRGB(170, 40, 34), OSWALD, 60, { Size = UDim2.fromScale(0.9, 0.24), Position = UDim2.fromScale(0.05, 0.03) })
	label(cal, Enum.NormalId.Front, "JULHO\n1 2 3 4 5 6 7\n8 9 10 11 12 13 14\n15 16 17 18 19 20 21\n22 23 24 25 26 27 28", Color3.fromRGB(60, 60, 64), MONT, 60, { Size = UDim2.fromScale(0.9, 0.62), Position = UDim2.fromScale(0.05, 0.32) })
	Kit.ball(m, 0.5, (door * CFrame.new(3.6, -1.1, -0.72)).Position, P.Tomato, Enum.Material.SmoothPlastic, nc())
	-- banana, abacaxi e um morango de ímã
	Kit.ellipsoid(m, Vector3.new(1.8, 0.55, 0.35), door * CFrame.new(-4.6, 0.4, -0.7) * CFrame.Angles(0, 0, math.rad(25)), Color3.fromRGB(236, 196, 60), Enum.Material.SmoothPlastic, nc())
	Kit.ellipsoid(m, Vector3.new(0.8, 1.1, 0.35), door * CFrame.new(-4.4, -1.6, -0.7), Color3.fromRGB(214, 150, 40), Enum.Material.SmoothPlastic, nc())
	Kit.wedge(m, Vector3.new(0.2, 0.7, 0.6), door * CFrame.new(-4.4, -0.85, -0.7), Color3.fromRGB(70, 120, 50), Enum.Material.SmoothPlastic, nc())
	Kit.ellipsoid(m, Vector3.new(0.7, 0.85, 0.35), door * CFrame.new(-3.2, -6.4, -0.7), Color3.fromRGB(196, 40, 50), Enum.Material.SmoothPlastic, nc())
	-- desenho de criança preso com ímã: um ovo de giz de cera
	local draw = Kit.part(m, Vector3.new(2.6, 2, 0.05), door * CFrame.new(1.2, -6.2, -0.66) * CFrame.Angles(0, 0, math.rad(4)), Color3.fromRGB(250, 248, 240), Enum.Material.Cardboard, nc())
	label(draw, Enum.NormalId.Front, "🥚", P.Ink, MONT, 50)

	-- ferrugem nas quinas de baixo e escorrida debaixo do puxador
	local rng = Random.new(7)
	for i = 1, 4 do
		local sx = if i % 2 == 0 then 1 else -1
		local y = -H / 2 + rng:NextNumber(3.2, 5.6)
		Kit.part(m, Vector3.new(rng:NextNumber(0.8, 2), rng:NextNumber(0.5, 1.4), 0.06), body * CFrame.new(sx * (W / 2 - rng:NextNumber(1.4, 3)), y, front - 0.62) * CFrame.Angles(0, 0, rng:NextNumber(-0.4, 0.4)), RUST, Enum.Material.CorrodedMetal, nc())
	end
	Kit.part(m, Vector3.new(0.35, 3.2, 0.06), door * CFrame.new(dw / 2 - 1.5, -3, -0.62), RUST, Enum.Material.CorrodedMetal, nc({ Transparency = 0.25 }))
	-- lateral um tom mais escura (sol batendo só na frente durante anos)
	for _, sx in { -1, 1 } do
		Kit.part(m, Vector3.new(0.06, H - 6, D - 5), body * CFrame.new(sx * (W / 2 + 0.01), -0.6, 0), ENAMEL_SHADE, Enum.Material.SmoothPlastic, nc())
	end

	-- botijão de gás (P13) do lado, com mangueira laranja e abraçadeira
	local bj = Vector3.new(W / 2 + 3.6, 0, 1.6)
	local gas = Color3.fromRGB(72, 104, 140)
	Kit.cyl(m, 0.9, 3.9, CFrame.new(bj + Vector3.new(0, 0.45, 0)) * CFrame.Angles(0, 0, math.rad(90)), gas:Lerp(P.Ink, 0.3), Enum.Material.Metal)
	Kit.cyl(m, 4.4, 4.2, CFrame.new(bj + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.rad(90)), gas, Enum.Material.Metal, { Reflectance = 0.05 })
	Kit.ellipsoid(m, Vector3.new(4.2, 1.8, 4.2), CFrame.new(bj + Vector3.new(0, 5.2, 0)), gas, Enum.Material.Metal, nc())
	Kit.ring(m, CFrame.new(bj + Vector3.new(0, 6.6, 0)) * CFrame.Angles(0, 0, math.rad(90)), 1.3, 0.3, gas, Enum.Material.Metal, 12)
	Kit.cyl(m, 0.8, 0.9, CFrame.new(bj + Vector3.new(0, 6.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(196, 150, 40), Enum.Material.Metal, nc())
	local hose = { bj + Vector3.new(0, 6.5, 0), bj + Vector3.new(-1.2, 6.9, -0.6), bj + Vector3.new(-2.6, 5.6, -0.4), Vector3.new(W / 2 + 0.1, 5.2, 0.6) }
	for i = 1, #hose - 1 do
		Kit.tube(m, hose[i], hose[i + 1], 0.42, Color3.fromRGB(222, 120, 40), Enum.Material.Rubber, nc())
	end

	-- extensão laranja saindo de trás e indo até a tomada do pátio
	local cord = { Vector3.new(-3, baseY + 2, D / 2 + 0.1), Vector3.new(-3.4, 0.2, D / 2 + 1.6), Vector3.new(-6, 0.2, D / 2 + 5), Vector3.new(-5, 0.2, D / 2 + 9) }
	for i = 1, #cord - 1 do
		Kit.tube(m, cord[i], cord[i + 1], 0.3, Color3.fromRGB(230, 110, 30), Enum.Material.Rubber, nc())
	end
	Kit.part(m, Vector3.new(1.4, 0.7, 2), CFrame.new(-5, 0.35, D / 2 + 10), Color3.fromRGB(236, 232, 222), Enum.Material.SmoothPlastic, nc())

	-- recado de papelão amarrado na lateral
	local warn = Kit.part(m, Vector3.new(6, 3, 0.12), CFrame.new(-W / 2 - 0.15, baseY + 12, 0.4) * CFrame.Angles(0, math.rad(-90), 0) * CFrame.Angles(0, 0, math.rad(3)), Color3.fromRGB(178, 140, 96), Enum.Material.Cardboard, nc())
	label(warn, Enum.NormalId.Front, "NÃO MEXA\nNOS OVOS", Color3.fromRGB(40, 36, 34), OSWALD, 32, { Size = UDim2.fromScale(0.9, 0.62), Position = UDim2.fromScale(0.05, 0.06) })
	label(warn, Enum.NormalId.Front, "— Dona Chica", Color3.fromRGB(40, 36, 34), MONT, 32, { Size = UDim2.fromScale(0.6, 0.22), Position = UDim2.fromScale(0.36, 0.72) })
	Kit.tube(m, Vector3.new(-W / 2 - 0.1, baseY + 13.4, -2), Vector3.new(-W / 2 - 0.1, baseY + 15.6, 0.4), 0.1, Color3.fromRGB(200, 190, 160), Enum.Material.Fabric, nc())
	Kit.tube(m, Vector3.new(-W / 2 - 0.1, baseY + 13.4, 2.8), Vector3.new(-W / 2 - 0.1, baseY + 15.6, 0.4), 0.1, Color3.fromRGB(200, 190, 160), Enum.Material.Fabric, nc())

	-- tampo: balde de zinco com a munição e o canhão de cano de PVC em cima de um aro de bicicleta
	local topY = baseY + H
	local bucket = CFrame.new(-4.2, topY, 2.6)
	Kit.cyl(m, 3, 3.6, bucket * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(150, 156, 160), Enum.Material.Metal, nc({ Reflectance = 0.1 }))
	Kit.ring(m, bucket * CFrame.new(0, 3, 0) * CFrame.Angles(0, 0, math.rad(90)), 1.85, 0.25, Color3.fromRGB(170, 176, 180), Enum.Material.Metal, 12)
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		Kit.ellipsoid(m, Vector3.new(1, 1.3, 1), bucket * CFrame.new(math.cos(a) * 0.9, 3.1, math.sin(a) * 0.9) * CFrame.Angles(0.3 * math.cos(a), 0, 0.3 * math.sin(a)), eggTints[i % #eggTints + 1], Enum.Material.SmoothPlastic, nc())
	end
	Kit.tube(m, (bucket * CFrame.new(-1.8, 2.6, 0)).Position, (bucket * CFrame.new(0, 4.8, 0)).Position, 0.12, Color3.fromRGB(120, 120, 124), Enum.Material.Metal, nc())
	Kit.tube(m, (bucket * CFrame.new(1.8, 2.6, 0)).Position, (bucket * CFrame.new(0, 4.8, 0)).Position, 0.12, Color3.fromRGB(120, 120, 124), Enum.Material.Metal, nc())

	-- antena espinha de peixe (fica de pé numa lata de tinta)
	local ant = Vector3.new(4.6, topY, 3.4)
	Kit.cyl(m, 1.6, 1.8, CFrame.new(ant + Vector3.new(0, 0.8, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(220, 214, 196), Enum.Material.Metal, nc())
	Kit.tube(m, ant, ant + Vector3.new(0, 12, 0), 0.22, CHROME, Enum.Material.Metal, nc())
	Kit.tube(m, ant + Vector3.new(0, 11, -2.6), ant + Vector3.new(0, 11, 2.6), 0.16, CHROME, Enum.Material.Metal, nc())
	for i = 0, 5 do
		local z = -2.2 + i * 0.88
		local w = 3.2 - math.abs(i - 2.5) * 0.5
		Kit.tube(m, ant + Vector3.new(-w / 2, 11, z), ant + Vector3.new(w / 2, 11, z), 0.1, CHROME, Enum.Material.Metal, nc())
	end
	Kit.tube(m, ant + Vector3.new(0, 10.6, 0), Vector3.new(W / 2 - 0.2, topY - 3, D / 2 - 1), 0.12, Color3.fromRGB(40, 40, 40), Enum.Material.Rubber, nc())

	-- torre giratória (o cliente gira pelo atributo AimYaw)
	local turret = Kit.model(m, "Turret")
	local pivotCF = CFrame.new(0, topY + 1.2, -0.6)
	local hub = Kit.cyl(turret, 0.9, 2.2, pivotCF * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(70, 70, 74), Enum.Material.Metal, { Name = "Hub" })
	-- o pivô da torre fica em pé (Y para cima), para o giro AimYaw ser em volta do eixo vertical
	hub.PivotOffset = CFrame.Angles(0, 0, math.rad(-90))
	turret.PrimaryPart = hub
	-- aro de bicicleta deitado, com raios
	Kit.ring(turret, pivotCF * CFrame.Angles(0, 0, math.rad(90)), 3.4, 0.32, Color3.fromRGB(170, 172, 176), Enum.Material.Metal, 20)
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		Kit.tube(turret, (pivotCF * CFrame.new(0, 0.1, 0)).Position, (pivotCF * CFrame.new(math.cos(a) * 3.3, 0.05, math.sin(a) * 3.3)).Position, 0.06, CHROME, Enum.Material.Metal, nc())
	end
	-- duas tábuas de pinho seguram o cano
	for _, x in { -1.6, 1.6 } do
		Kit.part(turret, Vector3.new(0.5, 3, 1.5), pivotCF * CFrame.new(x, 1.6, 0), Color3.fromRGB(186, 150, 104), Enum.Material.WoodPlanks, nc())
	end
	-- cano de PVC branco com joelho marrom e duas voltas de fita prata, inclinado 35°
	local can = pivotCF * CFrame.new(0, 2.6, 0) * CFrame.Angles(math.rad(35), 0, 0)
	Kit.cyl(turret, 9, 2.6, can * CFrame.new(0, 0, -3) * CFrame.Angles(0, math.rad(90), 0), PVC, Enum.Material.SmoothPlastic, { Name = "Barrel" })
	Kit.cyl(turret, 1.4, 3, can * CFrame.new(0, 0, 1.6) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(150, 92, 50), Enum.Material.SmoothPlastic, nc())
	for _, z in { -1.2, -5.2 } do
		Kit.cyl(turret, 0.9, 2.75, can * CFrame.new(0, 0, z) * CFrame.Angles(0, math.rad(90), 0), TAPE, Enum.Material.Fabric, nc({ Reflectance = 0.15 }))
	end
	Kit.cyl(turret, 0.5, 2.9, can * CFrame.new(0, 0, -7.3) * CFrame.Angles(0, math.rad(90), 0), PVC:Lerp(P.Ink, 0.08), Enum.Material.SmoothPlastic, nc())
	local muzzle = Kit.part(turret, Vector3.new(1, 1, 1), can * CFrame.new(0, 0, -7.8), P.Ink, Enum.Material.SmoothPlastic, nc({ Name = "Muzzle", Transparency = 1 }))
	Kit.cyl(turret, 0.2, 2.1, can * CFrame.new(0, 0, -7.5) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(36, 30, 28), Enum.Material.SmoothPlastic, nc())
	-- a mira: um prego e uma tampinha de garrafa
	Kit.cyl(turret, 0.15, 0.7, can * CFrame.new(0, 1.35, -6.6) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(196, 40, 40), Enum.Material.Metal, nc())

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

--!strict
-- A bacia de alumínio gigante do "Rei da Bacia", flutuando acima do quintal, e a cama elástica do pátio
-- que leva até ela. O fundo é liso de sabão (atrito quase zero); a borda é baixa e inclinada, para quem
-- leva soco voar por cima dela e cair no quintal lá embaixo.

local Kit = require(script.Parent.Kit)

local P = Kit.P

local Bacia = {}

export type Info = {
	model: Model,
	center: Vector3, -- centro do fundo, na altura em que se pisa
	radius: number,
	pad: Vector3, -- centro da cama elástica (em cima da lona)
}

local ALU = Color3.fromRGB(186, 190, 194)
local ALU_DARK = Color3.fromRGB(150, 154, 160)

local function deco(): Kit.Props
	return { CanCollide = false, CanQuery = false, CanTouch = false }
end

local function basin(parent: Instance, center: Vector3, R: number)
	local m = Kit.model(parent, "BaciaDoRei")
	-- fundo: disco grosso e liso de sabão
	local floor = Kit.cyl(m, 2, R * 2, CFrame.new(center - Vector3.new(0, 1, 0)) * CFrame.Angles(0, 0, math.rad(90)), ALU, Enum.Material.Metal, { Name = "Fundo" })
	floor.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.03, 0.2, 100, 1)
	-- marcas de martelo do alumínio batido e a película de sabão por cima
	for _, r in { R * 0.28, R * 0.55, R * 0.8 } do
		Kit.ring(m, CFrame.new(center + Vector3.new(0, 0.03, 0)) * CFrame.Angles(0, 0, math.rad(90)), r, 0.35, ALU_DARK, Enum.Material.Metal, 36)
	end
	local film = Kit.cyl(m, 0.08, R * 1.9, CFrame.new(center + Vector3.new(0, 0.06, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(210, 236, 244), Enum.Material.SmoothPlastic, deco())
	film.Transparency = 0.6
	film.Reflectance = 0.25
	-- parede inclinada (40 gomos) e a borda enrolada
	local n = 40
	local lean = math.rad(48)
	local slant = 4.4
	for i = 0, n - 1 do
		local a = (i + 0.5) / n * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local segLen = 2 * math.pi * (R + 1.5) / n + 0.35
		local base = center + dir * (R - 0.2)
		local mid = base + dir * (math.sin(lean) * slant / 2) + Vector3.new(0, math.cos(lean) * slant / 2, 0)
		local tangent = Vector3.new(-math.sin(a), 0, math.cos(a))
		local up = dir * math.sin(lean) + Vector3.new(0, math.cos(lean), 0)
		Kit.part(m, Vector3.new(segLen, slant, 0.7), CFrame.fromMatrix(mid, tangent, up), if i % 5 == 0 then ALU_DARK else ALU, Enum.Material.Metal)
	end
	local rimY = math.cos(lean) * slant
	local rimR = R - 0.2 + math.sin(lean) * slant
	Kit.ring(m, CFrame.new(center + Vector3.new(0, rimY, 0)) * CFrame.Angles(0, 0, math.rad(90)), rimR, 1.3, ALU, Enum.Material.Metal, 48)
	-- por baixo: o "pé" da bacia e o fundo visto do quintal
	Kit.cyl(m, 1.4, R * 1.55, CFrame.new(center - Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, math.rad(90)), ALU_DARK, Enum.Material.Metal, deco())
	Kit.ring(m, CFrame.new(center - Vector3.new(0, 3.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), R * 0.78, 0.9, ALU, Enum.Material.Metal, 36)
	-- alças dos dois lados
	for _, sx in { -1, 1 } do
		local at = center + Vector3.new(sx * (rimR + 2.4), rimY - 0.6, 0)
		Kit.ring(m, CFrame.new(at), 2.4, 0.6, ALU_DARK, Enum.Material.Metal, 16)
	end
	-- barra de sabão gigante encostada na borda, espuma e bolhas
	local soapAt = center + Vector3.new(rimR * 0.62, rimY + 2.6, rimR * 0.78)
	local soap = CFrame.lookAt(soapAt, center + Vector3.new(0, rimY + 2.6, 0)) * CFrame.Angles(math.rad(-28), 0, 0)
	Kit.pillBox(m, Vector3.new(9, 4.2, 5), soap, 1.2, Color3.fromRGB(150, 196, 176), Enum.Material.SmoothPlastic, deco())
	Kit.pillBox(m, Vector3.new(6.2, 0.5, 2.6), soap * CFrame.new(0, 2.15, 0), 0.24, Color3.fromRGB(130, 178, 158), Enum.Material.SmoothPlastic, deco())
	local rng = Random.new(77)
	for i = 1, 26 do
		local a = rng:NextNumber(0, math.pi * 2)
		local d = rng:NextNumber(1.2, 2.6)
		Kit.ball(m, d, center + Vector3.new(math.cos(a) * (R - 1.2), d * 0.3, math.sin(a) * (R - 1.2)), Color3.fromRGB(246, 248, 250), Enum.Material.SmoothPlastic, deco())
		if i <= 14 then
			local b = Kit.ball(m, rng:NextNumber(1.5, 4.5), center + Vector3.new(rng:NextNumber(-R, R) * 0.9, rng:NextNumber(5, 22), rng:NextNumber(-R, R) * 0.9), Color3.fromRGB(220, 236, 255), Enum.Material.Glass, deco())
			b.Transparency = 0.7
			b.Reflectance = 0.3
			b.Name = "Bolha"
		end
	end
	return m
end

-- cama elástica do pátio: pés de ferro, lona preta, capa azul de espuma nas molas e a placa
local function trampoline(parent: Instance, pad: CFrame)
	local m = Kit.model(parent, "CamaElastica")
	local r = 5.2
	local top = 2.4
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		local p = (pad * CFrame.new(math.cos(a) * (r - 0.3), 0, math.sin(a) * (r - 0.3))).Position
		Kit.tube(m, p, p + Vector3.new(0, top, 0), 0.32, P.Graphite, Enum.Material.Metal)
	end
	Kit.ring(m, pad * CFrame.new(0, top, 0) * CFrame.Angles(0, 0, math.rad(90)), r, 0.4, P.Graphite, Enum.Material.Metal, 24)
	Kit.ring(m, pad * CFrame.new(0, top + 0.1, 0) * CFrame.Angles(0, 0, math.rad(90)), r - 0.4, 1.1, Color3.fromRGB(46, 104, 170), Enum.Material.Fabric, 24)
	local mat = Kit.cyl(m, 0.2, (r - 0.9) * 2, pad * CFrame.new(0, top - 0.05, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(24, 24, 28), Enum.Material.Fabric, { Name = "Lona" })
	mat.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.9, 1, 100)
	-- placa esmaltada num poste: "REI DA BACIA"
	local post = (pad * CFrame.new(0, 0, r + 1.5)).Position
	Kit.tube(m, post, post + Vector3.new(0, 8, 0), 0.35, P.Graphite, Enum.Material.Metal)
	local plate = Kit.part(m, Vector3.new(6.4, 2.6, 0.2), CFrame.lookAt(post + Vector3.new(0, 7.6, 0.2), post + Vector3.new(0, 7.6, 5)), Color3.fromRGB(31, 62, 122), Enum.Material.SmoothPlastic, { Name = "Placa" })
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.CanvasSize = Vector2.new(320, 130)
	sg.LightInfluence = 0.6
	sg.Parent = plate
	local function line(text: string, y: number, h: number, weight: Enum.FontWeight, family: string)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position = UDim2.fromOffset(10, y)
		l.Size = UDim2.new(1, -20, 0, h)
		l.Text = text
		l.TextScaled = true
		l.TextColor3 = Color3.fromRGB(243, 238, 226)
		l.FontFace = Font.new(family, weight)
		l.Parent = sg
	end
	line("REI DA BACIA", 14, 64, Enum.FontWeight.Bold, "rbxasset://fonts/families/Oswald.json")
	line("PULE NA CAMA ELÁSTICA NA HORA DA CHAMADA", 84, 30, Enum.FontWeight.SemiBold, "rbxasset://fonts/families/Montserrat.json")
	return m
end

function Bacia.build(parent: Instance, pad: CFrame): Info
	local center = Vector3.new(0, 64, -66)
	local R = 30
	local m = basin(parent, center, R)
	trampoline(parent, pad)
	return { model = m, center = center, radius = R, pad = (pad * CFrame.new(0, 2.5, 0)).Position }
end

return Bacia

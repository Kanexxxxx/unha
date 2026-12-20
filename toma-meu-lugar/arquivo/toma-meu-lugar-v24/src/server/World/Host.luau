--!strict
-- TELÃO, o apresentador: um robô com cabeça de televisão antiga, terno pastel e microfone,
-- pendurado num carrinho que corre num trilho do teto ao lado da pista. O servidor só monta;
-- quem move, vira o rosto e troca as expressões é o cliente (cosmético, não precisa replicar).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)

local P = Kit.P
local Y = Config.Course.BaseY

local Host = {}

Host.RailX = -15
Host.RailY = Y + 40
Host.HangY = Y + 17 -- altura do centro da cabeça

local function deco(x: BasePart): BasePart
	x.CanCollide = false
	x.CanQuery = false
	x.CanTouch = false
	return x
end

-- Rosto desenhado na tela da TV. Nomes fixos para o cliente trocar a expressão.
local function face(sg: SurfaceGui)
	local bg = Instance.new("Frame")
	bg.Name = "Face"
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(18, 40, 46)
	bg.BorderSizePixel = 0
	bg.Parent = sg
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.fromRGB(60, 120, 120), Color3.fromRGB(10, 22, 30))
	grad.Rotation = 90
	grad.Parent = bg
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.16, 0)
	corner.Parent = bg
	-- linhas de varredura
	for i = 0, 19 do
		local line = Instance.new("Frame")
		line.BackgroundColor3 = Color3.new(0, 0, 0)
		line.BackgroundTransparency = 0.8
		line.BorderSizePixel = 0
		line.Position = UDim2.fromScale(0, i / 20)
		line.Size = UDim2.new(1, 0, 0, 3)
		line.Parent = bg
	end
	for _, side in { "L", "R" } do
		local x = if side == "L" then 0.3 else 0.7
		local eye = Instance.new("Frame")
		eye.Name = "Eye" .. side
		eye.AnchorPoint = Vector2.new(0.5, 0.5)
		eye.Position = UDim2.fromScale(x, 0.4)
		eye.Size = UDim2.fromScale(0.2, 0.36)
		eye.BackgroundColor3 = P.White
		eye.BorderSizePixel = 0
		eye.Parent = bg
		local ec = Instance.new("UICorner")
		ec.CornerRadius = UDim.new(0.5, 0)
		ec.Parent = eye
		local pupil = Instance.new("Frame")
		pupil.Name = "Pupil"
		pupil.AnchorPoint = Vector2.new(0.5, 0.5)
		pupil.Position = UDim2.fromScale(0.5, 0.55)
		pupil.Size = UDim2.fromScale(0.5, 0.42)
		pupil.BackgroundColor3 = P.Deep
		pupil.BorderSizePixel = 0
		pupil.Parent = eye
		local pc = Instance.new("UICorner")
		pc.CornerRadius = UDim.new(0.5, 0)
		pc.Parent = pupil
		local shine = Instance.new("Frame")
		shine.AnchorPoint = Vector2.new(0.5, 0.5)
		shine.Position = UDim2.fromScale(0.68, 0.3)
		shine.Size = UDim2.fromScale(0.3, 0.3)
		shine.BackgroundColor3 = P.White
		shine.BorderSizePixel = 0
		shine.Parent = pupil
		local sc = Instance.new("UICorner")
		sc.CornerRadius = UDim.new(0.5, 0)
		sc.Parent = shine
		-- bochecha rosada
		local cheek = Instance.new("Frame")
		cheek.Name = "Cheek" .. side
		cheek.AnchorPoint = Vector2.new(0.5, 0.5)
		cheek.Position = UDim2.fromScale(if side == "L" then 0.16 else 0.84, 0.66)
		cheek.Size = UDim2.fromScale(0.12, 0.08)
		cheek.BackgroundColor3 = P.HotPink
		cheek.BackgroundTransparency = 0.3
		cheek.BorderSizePixel = 0
		cheek.Parent = bg
		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(0.5, 0)
		cc.Parent = cheek
	end
	-- sorriso largo demais (o lado sinistro do programa)
	local mouth = Instance.new("Frame")
	mouth.Name = "Mouth"
	mouth.AnchorPoint = Vector2.new(0.5, 0.5)
	mouth.Position = UDim2.fromScale(0.5, 0.76)
	mouth.Size = UDim2.fromScale(0.56, 0.2)
	mouth.BackgroundColor3 = P.Deep
	mouth.BorderSizePixel = 0
	mouth.Parent = bg
	local mc = Instance.new("UICorner")
	mc.CornerRadius = UDim.new(0.5, 0)
	mc.Parent = mouth
	local teeth = Instance.new("Frame")
	teeth.Name = "Teeth"
	teeth.Position = UDim2.fromScale(0.12, 0)
	teeth.Size = UDim2.fromScale(0.76, 0.4)
	teeth.BackgroundColor3 = P.White
	teeth.BorderSizePixel = 0
	teeth.Parent = mouth
	local tc = Instance.new("UICorner")
	tc.CornerRadius = UDim.new(0.3, 0)
	tc.Parent = teeth
end

-- Monta o apresentador em `z`. A âncora (PrimaryPart, invisível) fica no centro da cabeça.
function Host.build(parent: Instance, z0: number, z1: number): Model
	local f = Kit.folder(parent, "Apresentador")
	-- trilho do teto (fixo)
	local rail = Kit.part(f, Vector3.new(1.4, 1.8, z1 - z0), CFrame.new(Host.RailX, Host.RailY, (z0 + z1) / 2), P.Graphite, Enum.Material.Metal, { Name = "HostRail" })
	deco(rail)
	Kit.deco(f, Vector3.new(0.3, 0.3, z1 - z0), CFrame.new(Host.RailX, Host.RailY - 1, (z0 + z1) / 2), P.Butter, Enum.Material.Neon)
	for z = z0, z1, 80 do
		Kit.tube(f, Vector3.new(Host.RailX, Host.RailY, z), Vector3.new(Host.RailX, Host.RailY + 60, z), 0.2, P.Steel, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
	end

	local m = Kit.model(f, "TELAO")
	local R = CFrame.new(Host.RailX, Host.HangY, z0 + 50)
	local anchor = deco(Kit.part(m, Vector3.new(1, 1, 1), R, P.White, Enum.Material.SmoothPlastic, { Name = "Anchor", Transparency = 1 }))
	m.PrimaryPart = anchor

	-- carrinho do trilho e cabo (o cliente estica o cabo se precisar)
	deco(Kit.part(m, Vector3.new(3, 2, 4), CFrame.new(Host.RailX, Host.RailY - 2, R.Position.Z), P.Steel, Enum.Material.Metal, { Name = "Trolley" }))
	Kit.tube(m, Vector3.new(Host.RailX, Host.RailY - 3, R.Position.Z), (R * CFrame.new(0, 3.6, 0.6)).Position, 0.25, P.Deep, Enum.Material.Metal, { CanCollide = false, CastShadow = false, Name = "Cable" })

	-- CABEÇA: televisão antiga, caixa creme com cantos redondos, tela abaulada à frente
	local body = Kit.roundSlab(m, R * CFrame.new(0, 0, -2.6) * CFrame.Angles(math.rad(-90), 0, 0), 7.4, 6, 5.4, 1.4, P.Mint, Enum.Material.SmoothPlastic)
	for _, b in body do
		deco(b)
	end
	-- moldura da tela
	local bezel = Kit.roundSlab(m, R * CFrame.new(-0.8, 0.1, -2.75) * CFrame.Angles(math.rad(-90), 0, 0), 5.2, 4.6, 0.3, 1.1, P.Graphite, Enum.Material.SmoothPlastic)
	for _, b in bezel do
		deco(b)
	end
	local screen, sg = Kit.screen(m, R * CFrame.new(-0.8, 0.1, -2.95), 4.6, 4, 60)
	screen.Name = "FaceScreen"
	deco(screen)
	sg.Brightness = 2.2
	face(sg)
	-- painel lateral da TV: dois botões giratórios e grade de alto-falante
	for i, y in { 1.2, -0.4 } do
		Kit.cyl(m, 0.5, 0.9, R * CFrame.new(2.6, y, -2.95) * CFrame.Angles(0, math.rad(90), 0), if i == 1 then P.HotPink else P.Mint, Enum.Material.SmoothPlastic, { CanCollide = false, Name = "Knob" })
	end
	for i = 0, 3 do
		Kit.deco(m, Vector3.new(1.3, 0.16, 0.1), R * CFrame.new(2.6, -1.4 - i * 0.36, -2.82), P.Graphite, Enum.Material.SmoothPlastic)
	end
	-- antena em V com pontas acesas
	for _, sx in { -1, 1 } do
		local a = (R * CFrame.new(sx * 0.4, 2.9, 0)).Position
		local b = (R * CFrame.new(sx * 2.6, 6.6, 0.4)).Position
		Kit.tube(m, a, b, 0.18, P.Steel, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		Kit.ball(m, 0.6, b, P.HotPink, Enum.Material.Neon, { CanCollide = false, CastShadow = false, Name = "AntennaTip" })
	end
	Kit.ball(m, 1.3, (R * CFrame.new(0, 2.9, 0)).Position, P.Graphite, Enum.Material.Metal, { CanCollide = false })

	-- CORPO: cápsula de terno rosa, lapelas, gravata-borboleta, crachá
	local neck = (R * CFrame.new(0, -3, 0)).Position
	Kit.tube(m, neck, neck + Vector3.new(0, -1, 0), 1.2, P.Graphite, Enum.Material.Metal, { CanCollide = false })
	local torsoTop = R * CFrame.new(0, -5.2, 0)
	Kit.tube(m, torsoTop.Position, (torsoTop * CFrame.new(0, -3.4, 0)).Position, 4.6, P.HotPink, Enum.Material.Fabric, { CanCollide = false })
	Kit.ball(m, 4.6, (torsoTop * CFrame.new(0, -3.4, 0)).Position, P.HotPink, Enum.Material.Fabric, { CanCollide = false })
	Kit.cyl(m, 6.4, 2, torsoTop * CFrame.new(0, 0.2, 0), P.HotPink, Enum.Material.Fabric, { CanCollide = false })
	-- camisa (triângulo branco virado) e lapelas
	Kit.wedge(m, Vector3.new(0.2, 2.4, 1.8), torsoTop * CFrame.new(0, -0.6, -2.3) * CFrame.Angles(0, math.rad(90), math.rad(180)), P.White, Enum.Material.SmoothPlastic, { CanCollide = false })
	for _, sx in { -1, 1 } do
		Kit.deco(m, Vector3.new(0.6, 2.6, 0.2), torsoTop * CFrame.new(sx * 1.1, -0.7, -2.32) * CFrame.Angles(0, 0, math.rad(sx * 20)), P.Velvet, Enum.Material.Fabric)
	end
	-- gravata-borboleta
	for _, sx in { -1, 1 } do
		Kit.ball(m, 1, (torsoTop * CFrame.new(sx * 0.55, 0.4, -2.45)).Position, P.Butter, Enum.Material.SmoothPlastic, { CanCollide = false })
	end
	Kit.ball(m, 0.5, (torsoTop * CFrame.new(0, 0.4, -2.6)).Position, P.Gold, Enum.Material.Metal, { CanCollide = false })
	-- botões
	for i = 0, 1 do
		Kit.ball(m, 0.45, (torsoTop * CFrame.new(0, -2.3 - i * 1, -2.28)).Position, P.Butter, Enum.Material.SmoothPlastic, { CanCollide = false })
	end
	-- crachá com o nome
	local badge = Kit.deco(m, Vector3.new(1.8, 0.8, 0.1), torsoTop * CFrame.new(-1.4, -1.6, -2.2) * CFrame.Angles(0, math.rad(-14), 0), P.Cream, Enum.Material.SmoothPlastic)
	local bsg = Instance.new("SurfaceGui")
	bsg.Face = Enum.NormalId.Front
	bsg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	bsg.PixelsPerStud = 60
	bsg.LightInfluence = 0.3
	bsg.Parent = badge
	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Size = UDim2.fromScale(1, 1)
	name.Text = "TELÃO"
	name.TextScaled = true
	name.TextWrapped = true
	name.TextColor3 = P.HotPink
	name.Font = Enum.Font.FredokaOne
	name.Parent = bsg

	-- BRAÇOS: o direito segura o microfone na frente da tela, o esquerdo acena
	local shR = (torsoTop * CFrame.new(3.2, 0, 0)).Position
	local elR = (torsoTop * CFrame.new(3.6, -2.6, -1.4)).Position
	local hdR = (torsoTop * CFrame.new(1.8, -1.4, -3.4)).Position
	Kit.tube(m, shR, elR, 1, P.HotPink, Enum.Material.Fabric, { CanCollide = false, Name = "ArmR" })
	Kit.tube(m, elR, hdR, 0.9, P.HotPink, Enum.Material.Fabric, { CanCollide = false, Name = "ForeR" })
	Kit.ball(m, 1.3, hdR, P.White, Enum.Material.SmoothPlastic, { CanCollide = false, Name = "HandR" })
	-- microfone
	local micBase = hdR + Vector3.new(0, -0.6, 0)
	local micTop = hdR + Vector3.new(-0.4, 1.6, -0.5)
	Kit.tube(m, micBase, micTop, 0.5, P.Graphite, Enum.Material.Metal, { CanCollide = false, Name = "Mic" })
	Kit.ball(m, 1.1, micTop, P.Steel, Enum.Material.DiamondPlate, { CanCollide = false, Name = "MicHead" })
	Kit.cyl(m, 0.25, 1.15, CFrame.new(micTop + Vector3.new(0, -0.45, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.HotPink, Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	local shL = (torsoTop * CFrame.new(-3.2, 0, 0)).Position
	local elL = (torsoTop * CFrame.new(-4.8, 1.2, -0.6)).Position
	local hdL = (torsoTop * CFrame.new(-5.2, 3.4, -1)).Position
	Kit.tube(m, shL, elL, 1, P.HotPink, Enum.Material.Fabric, { CanCollide = false, Name = "ArmL" })
	Kit.tube(m, elL, hdL, 0.9, P.HotPink, Enum.Material.Fabric, { CanCollide = false, Name = "ForeL" })
	Kit.ball(m, 1.3, hdL, P.White, Enum.Material.SmoothPlastic, { CanCollide = false, Name = "HandL" })

	-- luz própria (ele sempre está "no ar")
	Kit.light(screen, "SurfaceLight", { Face = Enum.NormalId.Front, Color = P.Mint, Range = 14, Brightness = 1.4, Angle = 70 })
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
	m:SetAttribute("Host", true)
	return m
end

return Host

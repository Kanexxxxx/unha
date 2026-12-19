--!strict
-- O percurso do programa: largada com cortina, oito quadros e o palco principal.
-- Aqui fica só o que não se mexe (chão, grades, letreiros, cenário de cada quadro).
-- As armadilhas leem `Course.Layout` para saber onde montar suas peças.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)
local Studio = require(script.Parent.Studio)
local Host = require(script.Parent.Host)

local P = Kit.P
local Y = Config.Course.BaseY

export type Waypoint = { pos: Vector3, jump: boolean }

export type Course = {
	root: Folder,
	lobbySpawn: CFrame,
	startSpawns: { CFrame },
	checkpoints: { CFrame }, -- índice 1 = largada, depois o começo de cada quadro
	checkpointZ: { number },
	finishZ: number,
	startBarrier: BasePart,
	ecoPark: CFrame,
	waypoints: { Waypoint },
	screens: { SurfaceGui },
}

-- Onde cada quadro começa e termina (z). As armadilhas usam estes números.
local L = {
	StartZ0 = -10,
	StartZ1 = 22, -- cortina da largada
	StairsZ0 = 28,
	StairsZ1 = 124,
	MicsZ0 = 130,
	MicsZ1 = 210,
	QuizZ0 = 216,
	QuizZ1 = 280,
	BeltZ0 = 286,
	BeltZ1 = 346,
	FansZ0 = 352,
	FansZ1 = 422,
	ClapZ0 = 428,
	ClapZ1 = 498,
	SlideZ0 = 504,
	SlideZ1 = 562,
	WheelZ = 598, -- centro da roleta
	WheelR = 26,
	FinalZ0 = 630,
	FinishZ = 646,
	FinalZ1 = 700,
	LobbyZ = -80,
}

local Course = {}
Course.Layout = L

-- Seções que viram quadros com título, na ordem do percurso
local SECTIONS = {
	{ n = 1, z0 = L.StairsZ0, title = "ESCADARIA PASTEL", sub = "um degrau de cada vez", color = P.Pink },
	{ n = 2, z0 = L.MicsZ0, title = "MICROFONES", sub = "não fique no caminho do som", color = P.Mint },
	{ n = 3, z0 = L.QuizZ0, title = "PISO DO QUIZ", sub = "resposta errada some", color = P.Butter },
	{ n = 4, z0 = L.BeltZ0, title = "ESTEIRA DO INTERVALO", sub = "o comercial te puxa de volta", color = P.Sky },
	{ n = 5, z0 = L.FansZ0, title = "VENTILADORES", sub = "segure o cabelo", color = P.Lilac },
	{ n = 6, z0 = L.ClapZ0, title = "CLAQUETES", sub = "corta! e você voa", color = P.HotPink },
	{ n = 7, z0 = L.SlideZ0, title = "ESCORREGADOR DE CONFETE", sub = "sobe, desce, comemora", color = P.Mint },
	{ n = 8, z0 = L.WheelZ - L.WheelR - 6, title = "A ROLETA", sub = "pule quando o ponteiro passar", color = P.Butter },
}
Course.Sections = SECTIONS

local function surface(part: BasePart, face: Enum.NormalId, ppu: number): SurfaceGui
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppu
	sg.LightInfluence = 0.15
	sg.Brightness = 1.2
	sg.Parent = part
	return sg
end

local function label(parent: Instance, text: string, color: Color3, pos: UDim2, size: UDim2, weight: Enum.FontWeight?, family: string?): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = pos
	t.Size = size
	t.Text = text
	t.TextScaled = true
	t.TextWrapped = true
	t.TextColor3 = color
	t.FontFace = Font.new(family or "rbxasset://fonts/families/FredokaOne.json", weight or Enum.FontWeight.Regular)
	t.Parent = parent
	return t
end

-- Setas pintadas no chão apontando para a frente (+Z). Colocadas numa película fina sobre o piso.
local function arrows(parent: Instance, center: Vector3, w: number, d: number, color: Color3)
	local film = Kit.deco(parent, Vector3.new(w, 0.05, d), CFrame.new(center + Vector3.new(0, 0.03, 0)), P.White, Enum.Material.SmoothPlastic, { Transparency = 1, Name = "FloorArt" })
	local sg = surface(film, Enum.NormalId.Top, 12)
	sg.LightInfluence = 1
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Vertical
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, 18)
	list.Parent = sg
	local count = math.max(1, math.floor(d / 6))
	for _ = 1, count do
		local a = Instance.new("TextLabel")
		a.BackgroundTransparency = 1
		a.Size = UDim2.new(0, math.floor(w * 12 * 0.6), 0, 50)
		a.Text = "︿︿︿"
		a.TextScaled = true
		a.TextWrapped = true
		a.TextColor3 = color
		a.TextTransparency = 0.25
		a.Font = Enum.Font.FredokaOne
		a.Parent = sg
	end
end

-- Faixa de chão com borda chanfrada nas pontas (pistas e passarelas)
local function deck(parent: Instance, z0: number, z1: number, w: number, y: number, color: Color3, led: Color3, x: number?): { BasePart }
	local cx = x or 0
	local d = z1 - z0
	local tops = Kit.stage(parent, CFrame.new(cx, y, (z0 + z1) / 2), w, d, { top = color, led = led, radius = 1.6, depth = 3.2 })
	-- andaimes até o fosso, um a cada ~26 studs
	local n = math.max(1, math.floor(d / 26))
	for i = 1, n do
		local z = z0 + d * i / (n + 1)
		Kit.scaffold(parent, cx - w / 2 + 2, cx + w / 2 - 2, z, Studio.Bounds.floorY, y - 3.2, led)
	end
	return tops
end

-- Grade dos dois lados de um trecho, ou só de um
local function rails(parent: Instance, z0: number, z1: number, halfW: number, y: number, which: string?, glow: Color3?)
	if which ~= "right" then
		Kit.rail(parent, Vector3.new(-halfW, y, z0), Vector3.new(-halfW, y, z1), P.Gold, glow)
	end
	if which ~= "left" then
		Kit.rail(parent, Vector3.new(halfW, y, z0), Vector3.new(halfW, y, z1), P.Gold, glow)
	end
end

-- Faixa de perigo na borda aberta: listras amarelas e pretas, avisando "daqui se cai"
local function hazardEdge(parent: Instance, x: number, z0: number, z1: number, y: number)
	local n = math.floor((z1 - z0) / 2)
	for i = 0, n - 1 do
		local z = z0 + 1 + i * 2
		Kit.deco(parent, Vector3.new(0.9, 0.06, 1.95), CFrame.new(x, y + 0.03, z), if i % 2 == 0 then P.Butter else P.Deep, Enum.Material.SmoothPlastic)
	end
end

-- Quadro com o título do trecho, pendurado por cabos sobre a entrada
local function titleCard(parent: Instance, s: { n: number, z0: number, title: string, sub: string, color: Color3 }, y: number)
	local m = Kit.model(parent, "Quadro" .. s.n)
	local cf = CFrame.new(0, y + 17, s.z0 - 1) * CFrame.Angles(0, math.pi, 0) -- face da frente olha para quem vem
	local w, h = math.max(24, #s.title * 1.15 + 9), 8
	-- corpo do quadro: laje arredondada em pé
	local body = Kit.roundSlab(m, cf * CFrame.new(0, 0, -0.6) * CFrame.Angles(math.rad(90), 0, 0), w, h, 1.2, 2, P.Night, Enum.Material.SmoothPlastic)
	for _, b in body do
		b.CanCollide = false
	end
	Kit.marquee(m, cf * CFrame.new(0, 0, 0.1), w - 1.4, h - 1.4, 1.6, s.color)
	-- tela com o texto
	local screen = Kit.deco(m, Vector3.new(w - 3.4, h - 3, 0.1), cf * CFrame.new(0, 0, 0.12), P.Night, Enum.Material.SmoothPlastic, { Name = "CardFace" })
	local sg = surface(screen, Enum.NormalId.Back, 24)
	sg.LightInfluence = 0
	-- número em círculo
	local badge = Instance.new("Frame")
	badge.BackgroundColor3 = s.color
	badge.Position = UDim2.fromScale(0.015, 0.1)
	badge.Size = UDim2.fromScale(0.16, 0.8)
	badge.Parent = sg
	local ar = Instance.new("UIAspectRatioConstraint")
	ar.AspectRatio = 1
	ar.Parent = badge
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = badge
	label(badge, tostring(s.n), P.Night, UDim2.fromScale(0.15, 0.12), UDim2.fromScale(0.7, 0.76))
	label(sg, s.title, P.White, UDim2.fromScale(0.2, 0.06), UDim2.fromScale(0.78, 0.56)).TextXAlignment = Enum.TextXAlignment.Left
	label(sg, s.sub, s.color, UDim2.fromScale(0.2, 0.62), UDim2.fromScale(0.78, 0.3), Enum.FontWeight.Bold, "rbxasset://fonts/families/Montserrat.json").TextXAlignment = Enum.TextXAlignment.Left
	-- cabos até o alto
	for _, x in { -w / 2 + 2, w / 2 - 2 } do
		local top = (cf * CFrame.new(x, h / 2, -0.6)).Position
		Kit.tube(m, top, top + Vector3.new(0, 40, 0), 0.14, P.Steel, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
	end
	m:SetAttribute("TitleCard", s.n)
end

-- Pódio de concorrente na largada: cilindro com número e anel de luz
local function podium(parent: Instance, pos: Vector3, n: number, color: Color3)
	local m = Kit.model(parent, "Podio" .. n)
	Kit.cyl(m, 1.2, 5.2, CFrame.new(pos + Vector3.new(0, -0.6, 0)) * CFrame.Angles(0, 0, math.rad(90)), color, Enum.Material.SmoothPlastic)
	Kit.cyl(m, 0.3, 5.6, CFrame.new(pos + Vector3.new(0, -1.1, 0)) * CFrame.Angles(0, 0, math.rad(90)), color, Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	-- número pintado em cima
	local film = Kit.deco(m, Vector3.new(3.4, 0.05, 3.4), CFrame.new(pos + Vector3.new(0, 0.03, 0)), P.White, Enum.Material.SmoothPlastic, { Transparency = 1 })
	local sg = surface(film, Enum.NormalId.Top, 30)
	label(sg, tostring(n), P.Night, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)).Rotation = 180
end

----------------------------------------------------------------------------------------------------
-- Largada: palco com pódios numerados, arco de lâmpadas e cortina que abre no "VALENDO"
----------------------------------------------------------------------------------------------------
local function buildStart(parent: Instance): (BasePart, { CFrame })
	local f = Kit.folder(parent, "Largada")
	local z0, z1 = L.StartZ0, L.StartZ1
	local zc = (z0 + z1) / 2
	Kit.stage(f, CFrame.new(0, Y, zc), 44, z1 - z0, { top = P.Lilac:Lerp(P.White, 0.55), led = P.HotPink, radius = 4, depth = 4 })
	-- tapete central
	Kit.deco(f, Vector3.new(10, 0.1, z1 - z0 - 4), CFrame.new(0, Y + 0.05, zc), P.HotPink, Enum.Material.Fabric)
	local spawns: { CFrame } = {}
	local colors = { P.Pink, P.Mint, P.Butter, P.Sky, P.Lilac, P.HotPink, P.Mint, P.Butter }
	for i = 0, 7 do
		local x = 15 - (i % 4) * 10 -- câmera olha para +Z: +X fica à esquerda da tela
		local z = if i < 4 then 6 else -2
		podium(f, Vector3.new(x, Y + 1.2, z), i + 1, colors[i + 1])
		table.insert(spawns, CFrame.new(x, Y + 4.4, z))
	end
	-- grade em volta (menos na frente, onde fica a cortina): ninguém cai antes do "VALENDO"
	Kit.rail(f, Vector3.new(-21.5, Y, z0 + 1), Vector3.new(-21.5, Y, z1 - 2), P.Gold, P.HotPink)
	Kit.rail(f, Vector3.new(21.5, Y, z0 + 1), Vector3.new(21.5, Y, z1 - 2), P.Gold, P.HotPink)
	Kit.rail(f, Vector3.new(-21.5, Y, z0 + 1), Vector3.new(21.5, Y, z0 + 1), P.Gold, P.HotPink)
	-- arco do portal: duas torres com lâmpadas + viga com letreiro
	for _, side in { -1, 1 } do
		local x = side * 19
		Kit.roundSlab(f, CFrame.new(x, Y + 22, z1), 4, 4, 22, 1.2, P.Night, Enum.Material.SmoothPlastic)
		Kit.bulbs(f, Vector3.new(x - side * 2.1, Y + 1, z1 - 2.1), Vector3.new(x - side * 2.1, Y + 21, z1 - 2.1), 1.6, P.Butter)
		Kit.ball(f, 3, Vector3.new(x, Y + 23.6, z1), P.HotPink, Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	end
	local beamCF = CFrame.new(0, Y + 19, z1)
	Kit.part(f, Vector3.new(36, 5, 3), beamCF, P.Night, Enum.Material.SmoothPlastic, { CanCollide = false })
	Kit.marquee(f, beamCF * CFrame.new(0, 0, -1.6), 35, 4.4, 1.4, P.Butter)
	local sign = Kit.deco(f, Vector3.new(32, 3.6, 0.1), beamCF * CFrame.new(0, 0, -1.56), P.Night, Enum.Material.SmoothPlastic)
	local sg = surface(sign, Enum.NormalId.Front, 20)
	sg.LightInfluence = 0
	-- o letreiro é lido de dentro da largada (olhando para +Z): face de trás do cf sem rotação
	sg.Face = Enum.NormalId.Front
	label(sg, "LARGADA", P.Butter, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
	-- cortina: a "barreira" de verdade é uma placa invisível; as duas folhas são cenário que o cliente abre
	local barrier = Kit.part(f, Vector3.new(36, 16, 0.6), CFrame.new(0, Y + 8, z1 + 0.6), P.Velvet, Enum.Material.Fabric, { Name = "StartBarrier", Transparency = 1, CastShadow = false, CanCollide = false, CanQuery = false, CanTouch = false })
	for _, side in { -1, 1 } do
		local leaf = Kit.curtain(f, CFrame.new(side * 9, Y + 8.4, z1 + 1.4), 18, 16.8, P.HotPink:Lerp(P.Velvet, 0.25), 9)
		leaf.Name = if side < 0 then "CurtainL" else "CurtainR"
		leaf:SetAttribute("Side", side)
	end
	-- câmeras apontadas para os concorrentes
	Studio.camera(f, Vector3.new(-26, Y, -6), Vector3.new(0, Y + 3, 2))
	Studio.camera(f, Vector3.new(26, Y, -6), Vector3.new(0, Y + 3, 2))
	return barrier, spawns
end

----------------------------------------------------------------------------------------------------
-- 1. Escadaria pastel: blocos que sobem em zigue-zague, patamar no alto e rampa listrada para descer
----------------------------------------------------------------------------------------------------
local STAIR_COLORS = { P.Pink, P.Butter, P.Mint, P.Sky, P.Lilac, P.Pink }
local function buildStairs(parent: Instance, wp: { Waypoint })
	local f = Kit.folder(parent, "Escadaria")
	-- ponte da largada até o primeiro degrau
	deck(f, L.StartZ1, L.StairsZ0 + 2, 16, Y, P.Cream, P.Pink)
	rails(f, L.StartZ1 + 1, L.StairsZ0 + 1, 8, Y)
	local zStep = 10
	local y = Y
	for i = 1, 6 do
		local z = L.StairsZ0 + 6 + (i - 1) * zStep
		y = Y + i * 2
		local x = if i % 2 == 0 then 2.5 else -2.5
		Kit.stage(f, CFrame.new(x, y, z), 14, 7, { top = STAIR_COLORS[i], led = P.White, radius = 2.4, depth = 3 + i * 2 })
		-- coluna que segura o bloco até o fosso (não flutua sem motivo)
		Kit.column(f, y - 3 - (Studio.Bounds.floorY), 2.4, Vector3.new(x, Studio.Bounds.floorY, z), P.Graphite, Enum.Material.Metal, { CanCollide = false })
		table.insert(wp, { pos = Vector3.new(x, y, z), jump = true })
	end
	-- patamar no alto
	local landZ0 = L.StairsZ0 + 6 + 5 * zStep + 6
	local landZ1 = landZ0 + 14
	local top = Y + 12
	deck(f, landZ0, landZ1, 18, top, P.Cream, P.HotPink)
	rails(f, landZ0 + 1, landZ1, 9, top)
	arrows(f, Vector3.new(0, top, (landZ0 + landZ1) / 2), 10, 12, P.Pink)
	Studio.camera(f, Vector3.new(-6.5, top, landZ0 + 3), Vector3.new(0, Y + 8, L.StairsZ0))
	table.insert(wp, { pos = Vector3.new(0, top, landZ0 + 4), jump = false })
	-- rampa de descida, listrada como bala
	local rampZ0, rampZ1 = landZ1, L.StairsZ1
	local rampLen = rampZ1 - rampZ0
	local drop = top - Y
	local slope = math.atan2(drop, rampLen)
	local hyp = math.sqrt(rampLen * rampLen + drop * drop)
	local mid = Vector3.new(0, (top + Y) / 2, (rampZ0 + rampZ1) / 2)
	local rampCF = CFrame.new(mid) * CFrame.Angles(slope, 0, 0)
	local stripes = math.floor(hyp / 2.4)
	for i = 0, stripes - 1 do
		local t = -hyp / 2 + (i + 0.5) * hyp / stripes
		Kit.part(f, Vector3.new(16, 1, hyp / stripes + 0.02), rampCF * CFrame.new(0, -0.5, t), if i % 2 == 0 then P.Pink else P.White, Enum.Material.SmoothPlastic)
	end
	Kit.part(f, Vector3.new(15, 2.4, hyp), rampCF * CFrame.new(0, -2.2, 0), P.Graphite, Enum.Material.Metal, { CanCollide = false })
	for _, side in { -1, 1 } do
		Kit.rail(f, Vector3.new(side * 8, top, rampZ0), Vector3.new(side * 8, Y, rampZ1), P.Gold, P.Pink)
	end
	table.insert(wp, { pos = Vector3.new(0, Y, rampZ1 + 2), jump = false })
end

----------------------------------------------------------------------------------------------------
-- 2. Microfones: passarela larga, sem grade nas laterais (os microfones empurram para fora)
----------------------------------------------------------------------------------------------------
local function buildMics(parent: Instance, wp: { Waypoint })
	local f = Kit.folder(parent, "Microfones")
	deck(f, L.StairsZ1, L.MicsZ1, 20, Y, P.Mint:Lerp(P.White, 0.45), P.Mint)
	-- tabuado de palco: tábuas em tom alternado
	for i = 0, 9 do
		local x = -9 + i * 2 + 1
		Kit.deco(f, Vector3.new(1.9, 0.06, L.MicsZ1 - L.StairsZ1 - 4), CFrame.new(x, Y + 0.03, (L.StairsZ1 + L.MicsZ1) / 2), if i % 2 == 0 then P.Mint:Lerp(P.White, 0.3) else P.Mint:Lerp(P.White, 0.6), Enum.Material.Wood)
	end
	for _, side in { -1, 1 } do
		hazardEdge(f, side * 9.4, L.MicsZ0 + 2, L.MicsZ1 - 2, Y)
	end
	rails(f, L.StairsZ1, L.MicsZ0, 10, Y)
	table.insert(wp, { pos = Vector3.new(0, Y, L.MicsZ0 + 4), jump = false })
	table.insert(wp, { pos = Vector3.new(0, Y, (L.MicsZ0 + L.MicsZ1) / 2), jump = false })
	table.insert(wp, { pos = Vector3.new(0, Y, L.MicsZ1 - 3), jump = true })
end

----------------------------------------------------------------------------------------------------
-- 3. Piso do quiz: o piso é a armadilha (montado em Traps); aqui ficam a moldura e os painéis de resposta
----------------------------------------------------------------------------------------------------
local function buildQuiz(parent: Instance, wp: { Waypoint })
	local f = Kit.folder(parent, "Quiz")
	deck(f, L.MicsZ1, L.QuizZ0 + 1, 20, Y, P.Cream, P.Butter)
	rails(f, L.MicsZ1, L.QuizZ0, 10, Y, nil, P.Butter)
	-- moldura em volta do vão dos ladrilhos
	local zc = (L.QuizZ0 + L.QuizZ1) / 2
	local len = L.QuizZ1 - L.QuizZ0
	for _, side in { -1, 1 } do
		Kit.part(f, Vector3.new(2, 3, len), CFrame.new(side * 10.4, Y - 1.5, zc), P.Butter, Enum.Material.SmoothPlastic)
		Kit.deco(f, Vector3.new(0.3, 0.3, len), CFrame.new(side * 10.4, Y - 0.6, zc - 0), P.HotPink, Enum.Material.Neon)
	end
	rails(f, L.QuizZ0, L.QuizZ1, 11.2, Y)
	-- painéis "A B C" de resposta dos lados
	for i, letter in { "A", "B", "C" } do
		for _, side in { -1, 1 } do
			local z = L.QuizZ0 + 10 + (i - 1) * 22
			local cf = CFrame.new(side * 16, Y + 6, z) * CFrame.Angles(0, if side > 0 then math.rad(90) else math.rad(-90), 0)
			local box = Kit.part(f, Vector3.new(7, 7, 1.2), cf, P.Night, Enum.Material.SmoothPlastic, { CanCollide = false })
			local sg = surface(box, Enum.NormalId.Front, 20)
			sg.LightInfluence = 0
			local bg = Instance.new("Frame")
			bg.Size = UDim2.fromScale(1, 1)
			bg.BackgroundColor3 = ({ P.HotPink, P.Sky, P.Butter })[i]
			bg.Parent = sg
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.18, 0)
			c.Parent = bg
			label(bg, letter, P.Night, UDim2.fromScale(0.1, 0.1), UDim2.fromScale(0.8, 0.8))
			Kit.column(f, 6, 0.6, Vector3.new(side * 16, Y - 3.5, z), P.Steel, Enum.Material.Metal, { CanCollide = false })
		end
	end
	table.insert(wp, { pos = Vector3.new(0, Y, L.QuizZ0 + 3), jump = false })
	table.insert(wp, { pos = Vector3.new(0, Y, zc), jump = false })
	table.insert(wp, { pos = Vector3.new(0, Y, L.QuizZ1 + 2), jump = false })
end

----------------------------------------------------------------------------------------------------
-- 4. Esteira do intervalo: duas esteiras andando para trás, com rolos e placas de "COMERCIAL"
----------------------------------------------------------------------------------------------------
local function buildBelt(parent: Instance, wp: { Waypoint })
	local f = Kit.folder(parent, "Esteira")
	deck(f, L.QuizZ1, L.BeltZ0 + 2, 18, Y, P.Cream, P.Sky)
	local segs = { { L.BeltZ0 + 2, L.BeltZ0 + 28 }, { L.BeltZ0 + 32, L.BeltZ1 - 2 } }
	for k, s in segs do
		local z0, z1 = s[1], s[2]
		local zc = (z0 + z1) / 2
		local belt = Kit.part(f, Vector3.new(14, 1, z1 - z0), CFrame.new(0, Y - 0.5, zc), P.Graphite, Enum.Material.Rubber, { Name = "Belt" })
		belt.AssemblyLinearVelocity = Vector3.new(0, 0, -7)
		belt:SetAttribute("BeltSpeed", -7)
		-- listras de borracha (o cliente desliza a textura para dar a ideia de movimento)
		local film = Kit.deco(f, Vector3.new(14, 0.05, z1 - z0), CFrame.new(0, Y + 0.03, zc), P.White, Enum.Material.SmoothPlastic, { Transparency = 1, Name = "BeltArt" })
		local sg = surface(film, Enum.NormalId.Top, 8)
		sg.LightInfluence = 1
		local stripes = Instance.new("Frame")
		stripes.Name = "Stripes"
		stripes.BackgroundTransparency = 1
		stripes.Size = UDim2.fromScale(1, 1)
		stripes.Parent = sg
		for i = 0, math.floor((z1 - z0) / 3) do
			local bar = Instance.new("Frame")
			bar.BackgroundColor3 = if i % 2 == 0 then P.Sky else P.Steel
			bar.BackgroundTransparency = 0.2
			bar.BorderSizePixel = 0
			bar.Position = UDim2.new(0, 0, 0, i * 24)
			bar.Size = UDim2.new(1, 0, 0, 6)
			bar.Parent = stripes
		end
		-- rolos nas pontas e laterais metálicas
		for _, z in { z0, z1 } do
			Kit.cyl(f, 14.4, 2.2, CFrame.new(0, Y - 1.1, z), P.Steel, Enum.Material.Metal, { CanCollide = false })
		end
		for _, side in { -1, 1 } do
			Kit.part(f, Vector3.new(1.2, 2.6, z1 - z0 + 2), CFrame.new(side * 7.6, Y - 0.4, zc), P.Sky, Enum.Material.SmoothPlastic)
			Kit.deco(f, Vector3.new(0.2, 0.3, z1 - z0), CFrame.new(side * 8.25, Y + 0.2, zc), P.Sky, Enum.Material.Neon)
		end
		-- placa "COMERCIAL" pendurada
		local cf = CFrame.new(0, Y + 13, zc)
		local plate = Kit.part(f, Vector3.new(14, 3.2, 0.4), cf, P.Sky, Enum.Material.SmoothPlastic, { CanCollide = false })
		local psg = surface(plate, Enum.NormalId.Front, 20)
		psg.LightInfluence = 0
		label(psg, if k == 1 then "VOLTAMOS JÁ" else "NÃO SAIA DAÍ", P.Night, UDim2.fromScale(0.05, 0.1), UDim2.fromScale(0.9, 0.8))
		for _, x in { -6, 6 } do
			Kit.tube(f, (cf * CFrame.new(x, 1.6, 0)).Position, (cf * CFrame.new(x, 40, 0)).Position, 0.12, P.Steel, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		end
		table.insert(wp, { pos = Vector3.new(0, Y, z0 + 2), jump = false })
		table.insert(wp, { pos = Vector3.new(0, Y, z1 - 1), jump = false })
	end
	-- degrau entre as esteiras
	deck(f, L.BeltZ0 + 28, L.BeltZ0 + 32, 18, Y, P.Butter, P.Sky)
	rails(f, L.BeltZ0 - 4, L.BeltZ1, 9, Y, nil, P.Sky)
end

----------------------------------------------------------------------------------------------------
-- 5. Ventiladores: passarela estreita; ventiladores do lado esquerdo, borda direita aberta
----------------------------------------------------------------------------------------------------
local function buildFans(parent: Instance, wp: { Waypoint })
	local f = Kit.folder(parent, "Ventiladores")
	deck(f, L.BeltZ1, L.FansZ0 + 2, 18, Y, P.Cream, P.Lilac)
	deck(f, L.FansZ0 + 2, L.FansZ1, 12, Y, P.Lilac:Lerp(P.White, 0.5), P.Lilac)
	Kit.rail(f, Vector3.new(-6, Y, L.FansZ0 + 2), Vector3.new(-6, Y, L.FansZ1), P.Gold, P.Lilac)
	hazardEdge(f, 5.4, L.FansZ0 + 3, L.FansZ1 - 1, Y)
	-- treliça de baixo, a passarela parece uma ponte de verdade
	Kit.truss(f, Vector3.new(0, Y - 5, L.FansZ0 + 2), Vector3.new(0, Y - 5, L.FansZ1), 4, P.Steel)
	table.insert(wp, { pos = Vector3.new(-2, Y, L.FansZ0 + 4), jump = false })
	table.insert(wp, { pos = Vector3.new(-3, Y, (L.FansZ0 + L.FansZ1) / 2), jump = false })
	table.insert(wp, { pos = Vector3.new(-2, Y, L.FansZ1 - 2), jump = false })
end

----------------------------------------------------------------------------------------------------
-- 6. Claquetes: corredor largo, bordas abertas, faixas listradas nos dois lados
----------------------------------------------------------------------------------------------------
local function buildClap(parent: Instance, wp: { Waypoint })
	local f = Kit.folder(parent, "Claquetes")
	deck(f, L.FansZ1, L.ClapZ1, 22, Y, P.White, P.HotPink)
	-- piso em xadrez preto e branco (claquete!)
	local zc = (L.ClapZ0 + L.ClapZ1) / 2
	local film = Kit.deco(f, Vector3.new(20, 0.05, L.ClapZ1 - L.ClapZ0 - 2), CFrame.new(0, Y + 0.03, zc), P.White, Enum.Material.SmoothPlastic, { Transparency = 1, Name = "FloorArt" })
	local sg = surface(film, Enum.NormalId.Top, 4)
	sg.LightInfluence = 1
	sg.Brightness = 1
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0, 16, 0, 16)
	grid.CellPadding = UDim2.new(0, 0, 0, 0)
	grid.Parent = sg
	local cols = 5
	local rows = math.floor((L.ClapZ1 - L.ClapZ0 - 2) / 4)
	for r = 0, rows - 1 do
		for c = 0, cols - 1 do
			local cell = Instance.new("Frame")
			cell.BorderSizePixel = 0
			cell.BackgroundColor3 = if (r + c) % 2 == 0 then P.Night else Color3.fromRGB(150, 140, 168)
			cell.Parent = sg
		end
	end
	for _, side in { -1, 1 } do
		hazardEdge(f, side * 10.4, L.ClapZ0 + 1, L.ClapZ1 - 1, Y)
	end
	rails(f, L.FansZ1, L.ClapZ0, 11, Y, nil, P.HotPink)
	table.insert(wp, { pos = Vector3.new(0, Y, L.ClapZ0 + 2), jump = false })
	table.insert(wp, { pos = Vector3.new(0, Y, zc), jump = false })
	table.insert(wp, { pos = Vector3.new(0, Y, L.ClapZ1 - 2), jump = false })
end

----------------------------------------------------------------------------------------------------
-- 7. Escorregador de confete: escada larga, topo com canhões e um tobogã listrado até embaixo
----------------------------------------------------------------------------------------------------
local function buildSlide(parent: Instance, wp: { Waypoint })
	local f = Kit.folder(parent, "Escorregador")
	deck(f, L.ClapZ1, L.SlideZ0 + 2, 18, Y, P.Cream, P.Mint)
	local stepD = 3.6
	local y = Y
	for i = 1, 5 do
		y = Y + i * 2
		local z = L.SlideZ0 + 2 + (i - 0.5) * stepD
		Kit.part(f, Vector3.new(16, y - Y + 3, stepD), CFrame.new(0, (y + Y - 3) / 2, z), if i % 2 == 0 then P.Mint else P.Butter, Enum.Material.SmoothPlastic)
		Kit.deco(f, Vector3.new(16, 0.3, 0.3), CFrame.new(0, y - 0.1, z - stepD / 2), P.White, Enum.Material.Neon)
	end
	local topY = y
	local topZ0 = L.SlideZ0 + 2 + 5 * stepD
	local topZ1 = topZ0 + 8
	deck(f, topZ0, topZ1, 18, topY, P.Mint:Lerp(P.White, 0.5), P.Mint)
	rails(f, L.SlideZ0 + 2, topZ1, 9, topY, nil, P.Mint)
	-- canhões de confete no topo (o cliente dispara partículas quando alguém passa)
	for _, side in { -1, 1 } do
		local base = Vector3.new(side * 11, topY, (topZ0 + topZ1) / 2)
		local m = Kit.model(f, "CanhaoConfete")
		Kit.cyl(m, 1.4, 3.2, CFrame.new(base + Vector3.new(0, 0.7, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Graphite, Enum.Material.Metal)
		local barrel = Kit.cyl(m, 5, 2.2, CFrame.lookAt(base + Vector3.new(0, 3, 0), base + Vector3.new(-side * 4, 8, 4)) * CFrame.Angles(0, math.rad(90), 0), P.HotPink, Enum.Material.SmoothPlastic, { CanCollide = false, Name = "Barrel" })
		Kit.cyl(m, 0.4, 2.5, barrel.CFrame * CFrame.new(-2.5, 0, 0), P.Gold, Enum.Material.Metal, { CanCollide = false })
		m:SetAttribute("Confetti", true)
	end
	-- tobogã
	local z0, z1 = topZ1, L.SlideZ1
	local len = z1 - z0
	local drop = topY - Y
	local slope = math.atan2(drop, len)
	local hyp = math.sqrt(len * len + drop * drop)
	local cf = CFrame.new(0, (topY + Y) / 2, (z0 + z1) / 2) * CFrame.Angles(slope, 0, 0)
	local lanes = { P.Pink, P.Butter, P.Mint, P.Sky }
	for i = 0, 3 do
		Kit.part(f, Vector3.new(4, 1, hyp), cf * CFrame.new(-6 + i * 4, -0.5, 0), lanes[i + 1], Enum.Material.SmoothPlastic, { Name = "Slide" })
	end
	for _, side in { -1, 1 } do
		Kit.part(f, Vector3.new(1, 3, hyp), cf * CFrame.new(side * 8.5, 1, 0), P.White, Enum.Material.SmoothPlastic)
		Kit.deco(f, Vector3.new(0.3, 0.3, hyp), cf * CFrame.new(side * 8.5, 2.6, 0), P.HotPink, Enum.Material.Neon)
	end
	Kit.part(f, Vector3.new(16, 3, hyp), cf * CFrame.new(0, -2.5, 0), P.Graphite, Enum.Material.Metal, { CanCollide = false })
	-- pés de apoio
	for t = 0.25, 0.75, 0.5 do
		local p = (cf * CFrame.new(0, -4, -hyp / 2 + hyp * t)).Position
		Kit.column(f, p.Y - Studio.Bounds.floorY, 2, Vector3.new(0, Studio.Bounds.floorY, p.Z), P.Graphite, Enum.Material.Metal, { CanCollide = false })
	end
	table.insert(wp, { pos = Vector3.new(0, topY, topZ0 + 2), jump = false })
	table.insert(wp, { pos = Vector3.new(0, Y, z1 + 1), jump = false })
end

----------------------------------------------------------------------------------------------------
-- 8. Roleta: ponte até o disco (o disco e o ponteiro giratório estão em Traps) e a moldura de lâmpadas
----------------------------------------------------------------------------------------------------
local function buildWheel(parent: Instance, wp: { Waypoint })
	local f = Kit.folder(parent, "Roleta")
	local zIn = L.WheelZ - L.WheelR
	local zOut = L.WheelZ + L.WheelR
	deck(f, L.SlideZ1, zIn + 3, 16, Y, P.Cream, P.Butter)
	rails(f, L.SlideZ1, zIn - 1, 8, Y, nil, P.Butter)
	deck(f, zOut - 3, L.FinalZ0 + 2, 16, Y, P.Cream, P.Butter)
	rails(f, zOut + 1, L.FinalZ0, 8, Y, nil, P.Butter)
	-- anel de lâmpadas em volta do disco, um pouco abaixo da borda
	local n = 48
	for i = 0, n - 1 do
		local a = i / n * math.pi * 2
		local p = Vector3.new(math.cos(a) * (L.WheelR + 1.4), Y - 1.2, L.WheelZ + math.sin(a) * (L.WheelR + 1.4))
		Kit.ball(f, 0.8, p, if i % 2 == 0 then P.Butter else P.HotPink, Enum.Material.Neon, { CanCollide = false, CastShadow = false, Name = "Bulb" }):SetAttribute("Bulb", i)
	end
	table.insert(wp, { pos = Vector3.new(0, Y, zIn - 2), jump = true })
	table.insert(wp, { pos = Vector3.new(14, Y, L.WheelZ - 10), jump = false })
	table.insert(wp, { pos = Vector3.new(16, Y, L.WheelZ + 6), jump = false })
	table.insert(wp, { pos = Vector3.new(0, Y, zOut + 2), jump = true })
end

----------------------------------------------------------------------------------------------------
-- Palco principal: chegada com arco, troféu gigante, escadaria de pódio e canhões de confete
----------------------------------------------------------------------------------------------------
local function buildFinal(parent: Instance, wp: { Waypoint })
	local f = Kit.folder(parent, "PalcoPrincipal")
	local z0, z1 = L.FinalZ0, L.FinalZ1
	local zc = (z0 + z1) / 2
	Kit.stage(f, CFrame.new(0, Y, zc), 56, z1 - z0, { top = P.Butter:Lerp(P.White, 0.5), led = P.Butter, radius = 6, depth = 5 })
	-- linha de chegada em xadrez de lâmpadas
	for i = 0, 13 do
		Kit.deco(f, Vector3.new(2, 0.1, 2), CFrame.new(-13 + i * 2, Y + 0.06, L.FinishZ - 1), if i % 2 == 0 then P.Night else P.White, Enum.Material.SmoothPlastic)
		Kit.deco(f, Vector3.new(2, 0.1, 2), CFrame.new(-13 + i * 2, Y + 0.06, L.FinishZ + 1), if i % 2 == 1 then P.Night else P.White, Enum.Material.SmoothPlastic)
	end
	-- arco de chegada: meia-lua de lâmpadas
	local arcN = 28
	for i = 0, arcN do
		local a = math.pi * i / arcN
		local p = Vector3.new(math.cos(a) * 17, Y + math.sin(a) * 17, L.FinishZ)
		Kit.ball(f, 1.6, p, P.Night, Enum.Material.SmoothPlastic, { CanCollide = false })
		Kit.ball(f, 0.9, p + Vector3.new(0, 0, -0.7), if i % 2 == 0 then P.Butter else P.HotPink, Enum.Material.Neon, { CanCollide = false, CastShadow = false, Name = "Bulb" }):SetAttribute("Bulb", i)
	end
	local sign = Kit.part(f, Vector3.new(22, 4.4, 0.6), CFrame.new(0, Y + 19.5, L.FinishZ - 0.6), P.HotPink, Enum.Material.SmoothPlastic, { CanCollide = false })
	local sg = surface(sign, Enum.NormalId.Front, 20)
	sg.LightInfluence = 0
	label(sg, "CHEGADA", P.White, UDim2.fromScale(0.03, 0.08), UDim2.fromScale(0.94, 0.84))
	-- pódio de três degraus no fundo
	local steps = { { x = 0, h = 4.5, c = P.Butter, n = "1" }, { x = 9, h = 3, c = P.Sky, n = "2" }, { x = -9, h = 1.8, c = P.Pink, n = "3" } }
	for _, s in steps do
		local cf = CFrame.new(s.x, Y + s.h, z1 - 14)
		Kit.roundSlab(f, cf, 8.6, 8, s.h, 1, s.c, Enum.Material.SmoothPlastic)
		local front = Kit.deco(f, Vector3.new(4, 2.4, 0.1), cf * CFrame.new(0, -s.h / 2, -4.06), s.c, Enum.Material.SmoothPlastic, { Transparency = 1 })
		local psg = surface(front, Enum.NormalId.Front, 20)
		psg.Face = Enum.NormalId.Front
		label(psg, s.n, P.Night, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
	end
	-- troféu gigante atrás do pódio: base, haste, taça com alças, estrela no topo
	local tz = z1 - 4
	local base = Vector3.new(0, Y + 4, tz)
	Kit.part(f, Vector3.new(12, 4, 8), CFrame.new(0, Y + 2, tz), P.Night, Enum.Material.SmoothPlastic)
	Kit.ledRing(f, CFrame.new(0, Y + 3.6, tz), 12.2, 8.2, P.Butter, 0.3)
	for _, side in { -1, 1 } do
		Kit.spot(f, Vector3.new(side * 13, Y + 1.6, tz - 10), base + Vector3.new(0, 14, 0), P.Butter, 5, 30, false)
	end
	Kit.roundSlab(f, CFrame.new(base + Vector3.new(0, 3, 0)), 10, 6, 3, 1.2, P.Night, Enum.Material.Marble)
	Kit.column(f, 6, 2.2, base + Vector3.new(0, 3, 0), P.Gold, Enum.Material.Metal)
	Kit.ball(f, 4, base + Vector3.new(0, 9.5, 0), P.Gold, Enum.Material.Metal)
	Kit.cyl(f, 8, 9, CFrame.new(base + Vector3.new(0, 15, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Gold, Enum.Material.Metal)
	Kit.ball(f, 9, base + Vector3.new(0, 11, 0), P.Gold, Enum.Material.Metal)
	Kit.cyl(f, 0.6, 9.8, CFrame.new(base + Vector3.new(0, 19, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Butter, Enum.Material.Metal, { CanCollide = false })
	for _, side in { -1, 1 } do
		-- alça: arco de três tubos
		local a = base + Vector3.new(side * 4.5, 17, 0)
		local b = base + Vector3.new(side * 7.5, 15, 0)
		local c = base + Vector3.new(side * 4.2, 12, 0)
		Kit.tube(f, a, b, 0.9, P.Gold, Enum.Material.Metal, { CanCollide = false })
		Kit.tube(f, b, c, 0.9, P.Gold, Enum.Material.Metal, { CanCollide = false })
	end
	local star = Kit.ball(f, 3.2, base + Vector3.new(0, 22, 0), P.Butter, Enum.Material.Neon, { CanCollide = false, CastShadow = false, Name = "TrophyStar" })
	Kit.light(star, "PointLight", { Color = P.Butter, Range = 30, Brightness = 3 })
	-- cortina de fundo
	Kit.curtain(f, CFrame.new(0, Y + 14, z1 + 1), 56, 28, P.Velvet, 30)
	-- câmeras
	Studio.camera(f, Vector3.new(-22, Y, L.FinishZ + 10), Vector3.new(0, Y + 3, L.FinishZ - 6))
	Studio.camera(f, Vector3.new(22, Y, L.FinishZ + 10), Vector3.new(0, Y + 3, L.FinishZ - 6))
	table.insert(wp, { pos = Vector3.new(0, Y, L.FinishZ + 6), jump = false })
end

----------------------------------------------------------------------------------------------------
-- Sala de espera (lobby): camarim coletivo atrás da largada
----------------------------------------------------------------------------------------------------
local function buildLobby(parent: Instance): CFrame
	local f = Kit.folder(parent, "SalaDeEspera")
	local zc = L.LobbyZ
	Kit.stage(f, CFrame.new(0, Y, zc), 60, 44, { top = P.Night:Lerp(P.Lilac, 0.25), led = P.Lilac, radius = 5, depth = 4 })
	-- piso xadrez pastel
	local film = Kit.deco(f, Vector3.new(52, 0.05, 36), CFrame.new(0, Y + 0.03, zc), P.White, Enum.Material.SmoothPlastic, { Transparency = 1, Name = "FloorArt" })
	local sg = surface(film, Enum.NormalId.Top, 2)
	sg.LightInfluence = 1
	sg.Brightness = 1
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0, 8, 0, 8)
	grid.CellPadding = UDim2.new(0, 0, 0, 0)
	grid.Parent = sg
	for r = 0, 8 do
		for c = 0, 12 do
			local cell = Instance.new("Frame")
			cell.BorderSizePixel = 0
			cell.BackgroundColor3 = if (r + c) % 2 == 0 then P.Pink:Lerp(P.White, 0.3) else P.Lilac:Lerp(P.White, 0.2)
			cell.Parent = sg
		end
	end
	-- paredes baixas com espelhos de camarim (lâmpadas em volta)
	for _, side in { -1, 1 } do
		local x = side * 29
		Kit.part(f, Vector3.new(1.2, 14, 40), CFrame.new(x, Y + 7, zc), P.Velvet, Enum.Material.Fabric)
		for i = 0, 3 do
			local z = zc - 14 + i * 9.4
			local cf = CFrame.new(x - side * 0.7, Y + 7, z) * CFrame.Angles(0, if side > 0 then math.rad(-90) else math.rad(90), 0)
			Kit.part(f, Vector3.new(6, 7, 0.2), cf, P.Sky:Lerp(P.White, 0.6), Enum.Material.Glass, { CanCollide = false, Reflectance = 0.5 })
			Kit.marquee(f, cf * CFrame.new(0, 0, -0.2), 6.8, 7.8, 1.3, P.Butter)
			-- bancada
			Kit.part(f, Vector3.new(2.4, 0.5, 7.4), CFrame.new(x - side * 1.6, Y + 3, z), P.Cream, Enum.Material.Wood)
		end
	end
	-- fundo da sala fechado e luz quente de camarim
	Kit.part(f, Vector3.new(60, 16, 1.2), CFrame.new(0, Y + 8, zc - 22), P.Velvet, Enum.Material.Fabric, { Name = "LobbyBack" })
	for _, x in { -16, 0, 16 } do
		local lamp = Kit.ball(f, 1.6, Vector3.new(x, Y + 15, zc), P.Butter, Enum.Material.Neon, { CanCollide = false, CastShadow = false })
		Kit.light(lamp, "PointLight", { Color = Color3.fromRGB(255, 214, 170), Range = 30, Brightness = 1.6, Shadows = false })
		Kit.tube(f, Vector3.new(x, Y + 15.8, zc), Vector3.new(x, Y + 40, zc), 0.12, P.Steel, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
	end
	-- arco da porta para a largada com placa "NO AR"
	local doorZ = zc + 22
	Kit.part(f, Vector3.new(60, 16, 1.2), CFrame.new(0, Y + 8, doorZ), P.Velvet, Enum.Material.Fabric, { Name = "LobbyWall" })
	local onAir = Kit.part(f, Vector3.new(10, 3, 0.8), CFrame.new(0, Y + 13, doorZ - 1), P.Danger, Enum.Material.Neon, { CanCollide = false, Name = "OnAir" })
	local osg = surface(onAir, Enum.NormalId.Front, 20)
	osg.LightInfluence = 0
	label(osg, "NO AR", P.White, UDim2.fromScale(0.05, 0.08), UDim2.fromScale(0.9, 0.84))
	-- telão da sala com o logo
	local lsg = Studio.wallScreen(f, CFrame.new(0, Y + 6.5, doorZ - 1.6), 14, 7)
	Studio.logoCard(lsg, "● SUA VEZ JÁ JÁ")
	-- sofás
	for _, x in { -12, 12 } do
		local m = Kit.model(f, "Sofa")
		Kit.roundSlab(m, CFrame.new(x, Y + 1.8, zc - 10), 10, 4, 1.8, 0.8, P.Pink, Enum.Material.Fabric)
		Kit.roundSlab(m, CFrame.new(x, Y + 4.6, zc - 11.8), 10, 1.4, 2.8, 0.6, P.HotPink, Enum.Material.Fabric)
		for _, sx in { -5.2, 5.2 } do
			Kit.roundSlab(m, CFrame.new(x + sx, Y + 3, zc - 10.4), 1.4, 4.8, 3, 0.6, P.HotPink, Enum.Material.Fabric)
		end
	end
	return CFrame.new(0, Y + 3, zc - 4)
end

----------------------------------------------------------------------------------------------------
-- Cabine de controle dos Ecos: sala envidraçada suspensa na parede, vê a pista inteira
----------------------------------------------------------------------------------------------------
local function buildBooth(parent: Instance): CFrame
	local f = Kit.folder(parent, "CabineDosEcos")
	local x = -112
	local yb = Y + 30
	local zc = 340
	local cf = CFrame.new(x, yb, zc)
	Kit.part(f, Vector3.new(28, 2, 60), cf, P.Graphite, Enum.Material.Metal, { Name = "BoothFloor" })
	Kit.part(f, Vector3.new(28, 2, 60), cf * CFrame.new(0, 14, 0), P.Graphite, Enum.Material.Metal)
	Kit.part(f, Vector3.new(2, 14, 60), cf * CFrame.new(-13, 7, 0), P.Night, Enum.Material.Metal)
	for _, dz in { -29, 29 } do
		Kit.part(f, Vector3.new(28, 14, 2), cf * CFrame.new(0, 7, dz), P.Night, Enum.Material.Metal)
	end
	-- vidro da frente (vê a pista)
	Kit.part(f, Vector3.new(0.4, 12, 56), cf * CFrame.new(13.8, 7, 0), P.Mint, Enum.Material.Glass, { Transparency = 0.55, Reflectance = 0.2 })
	-- mesa de controle com botões e monitores
	Kit.part(f, Vector3.new(4, 3, 50), cf * CFrame.new(10, 2.5, 0), P.Steel, Enum.Material.Metal)
	for i = 0, 7 do
		local z = -21 + i * 6
		Kit.ball(f, 1.1, (cf * CFrame.new(10, 4.2, z)).Position, P.Danger, Enum.Material.Neon, { CanCollide = false, CastShadow = false })
		local _, msg = Kit.screen(f, cf * CFrame.new(11.4, 7.6, z) * CFrame.Angles(0, math.rad(-90), 0) * CFrame.Angles(math.rad(-12), 0, 0), 4.6, 3, 30)
		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(1, 1)
		bg.BackgroundColor3 = P.Night
		bg.Parent = msg
		label(bg, "CANAL " .. (i + 1), P.Mint, UDim2.fromScale(0.05, 0.3), UDim2.fromScale(0.9, 0.4), Enum.FontWeight.Bold, "rbxasset://fonts/families/Montserrat.json")
	end
	-- placa na frente da cabine
	local plate = Kit.part(f, Vector3.new(0.6, 4, 30), cf * CFrame.new(14.2, 16.5, 0), P.Danger, Enum.Material.SmoothPlastic, { CanCollide = false })
	local psg = surface(plate, Enum.NormalId.Right, 16)
	psg.LightInfluence = 0
	label(psg, "CABINE DOS ECOS", P.White, UDim2.fromScale(0.04, 0.1), UDim2.fromScale(0.92, 0.8))
	Kit.light(plate, "SurfaceLight", { Face = Enum.NormalId.Right, Color = P.Danger, Range = 16, Brightness = 2, Angle = 80 })
	-- mão-francesa até a parede
	for _, dz in { -24, 0, 24 } do
		Kit.tube(f, (cf * CFrame.new(-14, -1, dz)).Position, (cf * CFrame.new(-14, -22, dz)).Position + Vector3.new(-12, 0, 0), 1.2, P.Steel, Enum.Material.Metal, { CanCollide = false })
	end
	return cf * CFrame.new(-2, 3, 0)
end

----------------------------------------------------------------------------------------------------
function Course.build(): Course
	local existing = Workspace:FindFirstChild("Course")
	if existing then
		existing:Destroy()
	end
	local root = Kit.folder(Workspace, "Course")
	local static = Kit.folder(root, "Static")
	Kit.folder(root, "Traps")

	local lobbySpawn = buildLobby(static)
	local barrier, startSpawns = buildStart(static)
	local wp: { Waypoint } = {}
	table.insert(wp, { pos = Vector3.new(0, Y, L.StartZ1 + 3), jump = false })
	buildStairs(static, wp)
	buildMics(static, wp)
	buildQuiz(static, wp)
	buildBelt(static, wp)
	buildFans(static, wp)
	buildClap(static, wp)
	buildSlide(static, wp)
	buildWheel(static, wp)
	buildFinal(static, wp)
	local ecoPark = buildBooth(static)
	Host.build(static, L.StartZ0, L.FinalZ1)

	-- o cliente usa a lista de quadros para mostrar "QUADRO n" no placar
	local list = {}
	for _, s in SECTIONS do
		table.insert(list, { title = s.title, z0 = s.z0 })
	end
	game:GetService("ReplicatedStorage"):SetAttribute("Sections", game:GetService("HttpService"):JSONEncode(list))

	local cards = Kit.folder(static, "Quadros")
	for _, s in SECTIONS do
		local cardY = Y + 5
		titleCard(cards, s, cardY)
	end

	-- refletores: um por quadro + largada + chegada, mais alguns extras no meio
	local targets: { Vector3 } = { Vector3.new(0, Y, 6) }
	for _, s in SECTIONS do
		table.insert(targets, Vector3.new(0, Y, s.z0 + 20))
		table.insert(targets, Vector3.new(0, Y, s.z0 + 45))
	end
	table.insert(targets, Vector3.new(0, Y, L.FinishZ))
	table.insert(targets, Vector3.new(0, Y, L.FinishZ + 20))
	local studio = Studio.build(static, targets, {
		{ z0 = -20, z1 = 160, rows = 3, crowdEvery = 14 },
		{ z0 = 170, z1 = 340, rows = 3, crowdEvery = 8 },
		{ z0 = 350, z1 = 520, rows = 3, crowdEvery = 8 },
		{ z0 = 530, z1 = 700, rows = 3, crowdEvery = 14 },
	})

	-- pontos de retorno: começo de cada quadro (altura certa de cada um)
	local checkpointZ = { 0, L.StairsZ0 - 2, L.MicsZ0, L.QuizZ0 - 3, L.BeltZ0 - 2, L.FansZ0, L.ClapZ0, L.SlideZ0 - 2, L.WheelZ - L.WheelR - 6, L.FinalZ0 + 2 }
	local checkpoints: { CFrame } = {}
	for _, z in checkpointZ do
		table.insert(checkpoints, CFrame.new(0, Y + 3, z))
	end

	return {
		root = root,
		lobbySpawn = lobbySpawn,
		startSpawns = startSpawns,
		checkpoints = checkpoints,
		checkpointZ = checkpointZ,
		finishZ = L.FinishZ,
		startBarrier = barrier,
		ecoPark = ecoPark,
		waypoints = wp,
		screens = studio.screens,
	}
end

return Course

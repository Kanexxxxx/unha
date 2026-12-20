--!strict
-- Kit de modelagem: peças pequenas e reutilizáveis (bolas, tubos, cunhas, anéis, caixas arredondadas).
-- Regra da casa: nada de caixa crua à vista. Toda forma tem borda arredondada, friso ou contraste.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Kit = {}

-- Paleta do Quintal (vem de Config.Colors) mais os tons de material de construção
local CC = Config.Colors
local P = {
	Ink = CC.Ink,
	Cream = CC.Cream,
	Paper = CC.Paper,
	Egg = CC.Egg,
	EggDeep = CC.EggDeep,
	Tomato = CC.Tomato,
	TomatoDeep = CC.TomatoDeep,
	Turquoise = CC.Turquoise,
	TurquoiseDeep = CC.TurquoiseDeep,
	Grass = CC.Grass,
	GrassDeep = CC.GrassDeep,
	Sky = CC.Sky,
	SkyDeep = CC.SkyDeep,
	Tile = CC.Tile,
	Lilac = CC.Lilac,
	Pink = CC.Pink,
	Gold = CC.Gold,
	White = Color3.fromRGB(250, 250, 246),
	Wood = Color3.fromRGB(196, 132, 78),
	WoodDark = Color3.fromRGB(132, 82, 48),
	WoodLight = Color3.fromRGB(232, 184, 120),
	Straw = Color3.fromRGB(236, 196, 104),
	StrawDark = Color3.fromRGB(196, 146, 62),
	Dirt = Color3.fromRGB(150, 98, 62),
	DirtDark = Color3.fromRGB(104, 66, 44),
	Rock = Color3.fromRGB(150, 132, 120),
	Concrete = Color3.fromRGB(214, 206, 194),
	Plaster = Color3.fromRGB(246, 226, 196),
	Steel = Color3.fromRGB(176, 182, 196),
	Chrome = Color3.fromRGB(226, 232, 240),
	Graphite = Color3.fromRGB(62, 58, 74),
	Leaf = Color3.fromRGB(74, 176, 70),
	LeafDeep = Color3.fromRGB(38, 120, 56),
	Mango = Color3.fromRGB(255, 170, 40),
	Water = Color3.fromRGB(80, 190, 240),
	-- nomes antigos usados por peças do kit
	Night = CC.Ink,
	Deep = CC.Ink,
	Velvet = CC.InkSoft,
	HotPink = CC.Pink,
	Mint = CC.Turquoise,
	Butter = CC.Egg,
	Danger = CC.Tomato,
}
Kit.P = P

export type Props = { [string]: any }

local function apply(inst: Instance, props: Props?)
	if not props then
		return
	end
	for k, v in props do
		(inst :: any)[k] = v
	end
end

function Kit.folder(parent: Instance, name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

function Kit.model(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

-- peça ancorada com superfícies lisas
function Kit.part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, props: Props?): Part
	local x = Instance.new("Part")
	x.Anchored = true
	x.Size = size
	x.CFrame = cf
	x.Color = color
	x.Material = material or Enum.Material.SmoothPlastic
	x.TopSurface = Enum.SurfaceType.Smooth
	x.BottomSurface = Enum.SurfaceType.Smooth
	apply(x, props)
	x.Parent = parent
	return x
end

-- detalhe que não precisa de colisão nem sombra (economiza no celular)
function Kit.deco(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, props: Props?): Part
	local x = Kit.part(parent, size, cf, color, material, props)
	x.CanCollide = false
	x.CanQuery = false
	x.CanTouch = false
	if x.Material == Enum.Material.Neon then
		x.CastShadow = false
	end
	return x
end

-- cilindro ao longo do eixo X local do cf
function Kit.cyl(parent: Instance, length: number, diameter: number, cf: CFrame, color: Color3, material: Enum.Material?, props: Props?): Part
	local x = Kit.part(parent, Vector3.new(length, diameter, diameter), cf, color, material, props)
	x.Shape = Enum.PartType.Cylinder
	return x
end

-- cilindro em pé (eixo Y do mundo)
function Kit.column(parent: Instance, height: number, diameter: number, base: Vector3, color: Color3, material: Enum.Material?, props: Props?): Part
	return Kit.cyl(parent, height, diameter, CFrame.new(base + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)), color, material, props)
end

-- cilindro entre dois pontos
function Kit.tube(parent: Instance, a: Vector3, b: Vector3, diameter: number, color: Color3, material: Enum.Material?, props: Props?): Part
	local d = b - a
	local len = d.Magnitude
	local cf = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0)
	return Kit.cyl(parent, len, diameter, cf, color, material, props)
end

function Kit.ball(parent: Instance, diameter: number, pos: Vector3, color: Color3, material: Enum.Material?, props: Props?): Part
	local x = Kit.part(parent, Vector3.new(diameter, diameter, diameter), CFrame.new(pos), color, material, props)
	x.Shape = Enum.PartType.Ball
	return x
end

function Kit.wedge(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, props: Props?): WedgePart
	local x = Instance.new("WedgePart")
	x.Anchored = true
	x.Size = size
	x.CFrame = cf
	x.Color = color
	x.Material = material or Enum.Material.SmoothPlastic
	apply(x, props)
	x.Parent = parent
	return x
end

function Kit.light(parent: Instance, kind: string, props: Props): Light
	local l = Instance.new(kind :: any) :: Light
	apply(l, props)
	l.Parent = parent
	return l
end

-- Laje com cantos arredondados vista de cima: miolo em cruz + quatro cilindros nos cantos.
-- `cf` é o centro do TOPO da laje.
function Kit.roundSlab(parent: Instance, cf: CFrame, w: number, d: number, h: number, r: number, color: Color3, material: Enum.Material?, props: Props?): { BasePart }
	r = math.min(r, w / 2 - 0.05, d / 2 - 0.05)
	local mid = cf * CFrame.new(0, -h / 2, 0)
	local parts: { BasePart } = {}
	table.insert(parts, Kit.part(parent, Vector3.new(w - 2 * r, h, d), mid, color, material, props))
	table.insert(parts, Kit.part(parent, Vector3.new(w, h, d - 2 * r), mid, color, material, props))
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local c = mid * CFrame.new(sx * (w / 2 - r), 0, sz * (d / 2 - r)) * CFrame.Angles(0, 0, math.rad(90))
			table.insert(parts, Kit.cyl(parent, h, 2 * r, c, color, material, props))
		end
	end
	return parts
end

-- Fita de LED em volta de uma laje retangular (contorno), no topo.
function Kit.ledRing(parent: Instance, cf: CFrame, w: number, d: number, color: Color3, thick: number?)
	local t = thick or 0.35
	Kit.deco(parent, Vector3.new(w, t, t), cf * CFrame.new(0, 0, -d / 2), color, Enum.Material.Neon)
	Kit.deco(parent, Vector3.new(w, t, t), cf * CFrame.new(0, 0, d / 2), color, Enum.Material.Neon)
	Kit.deco(parent, Vector3.new(t, t, d), cf * CFrame.new(-w / 2, 0, 0), color, Enum.Material.Neon)
	Kit.deco(parent, Vector3.new(t, t, d), cf * CFrame.new(w / 2, 0, 0), color, Enum.Material.Neon)
end

-- Plataforma de palco: tampo colorido arredondado, saia escura com fita de LED, sapata metálica.
-- `top` = centro do topo. Retorna o tampo (para colisão e referência).
export type StageOpts = { top: Color3?, skirt: Color3?, led: Color3?, radius: number?, depth: number?, material: Enum.Material? }
function Kit.stage(parent: Instance, top: CFrame, w: number, d: number, o: StageOpts?): { BasePart }
	local opts: StageOpts = o or {}
	local radius = opts.radius or 2.2
	local depth = opts.depth or 3
	local skirt = opts.skirt or P.Graphite
	local tops = Kit.roundSlab(parent, top, w, d, 0.6, radius, opts.top or P.Cream, opts.material or Enum.Material.SmoothPlastic)
	Kit.roundSlab(parent, top * CFrame.new(0, -0.6, 0), w - 0.6, d - 0.6, depth - 0.6, math.max(0.3, radius - 0.3), skirt, Enum.Material.Metal)
	-- fita de LED no meio da saia (vista de longe, desenha a pista no escuro)
	Kit.ledRing(parent, top * CFrame.new(0, -1.3, 0), w - 0.4, d - 0.4 - 2 * radius, opts.led or P.Pink, 0.3)
	Kit.ledRing(parent, top * CFrame.new(0, -1.3, 0), w - 0.4 - 2 * radius, d - 0.4, opts.led or P.Pink, 0.3)
	return tops
end

-- Grade de proteção entre dois pontos (no chão): postes, corrimão redondo e cordão de luz.
function Kit.rail(parent: Instance, a: Vector3, b: Vector3, color: Color3?, glow: Color3?)
	local c = color or P.Gold
	local len = (b - a).Magnitude
	local n = math.max(1, math.floor(len / 6))
	for i = 0, n do
		local p = a:Lerp(b, i / n)
		Kit.column(parent, 3.2, 0.45, p, c, Enum.Material.Metal)
		Kit.ball(parent, 0.75, p + Vector3.new(0, 3.3, 0), c, Enum.Material.Metal, { CanCollide = false })
	end
	-- corrimão: colide (é ele que segura o corredor)
	Kit.tube(parent, a + Vector3.new(0, 3.2, 0), b + Vector3.new(0, 3.2, 0), 0.5, c, Enum.Material.Metal)
	Kit.tube(parent, a + Vector3.new(0, 1.6, 0), b + Vector3.new(0, 1.6, 0), 0.22, glow or P.Pink, Enum.Material.Neon, { CanCollide = false, CastShadow = false })
	-- parede invisível de 3,4 studs: ninguém escorrega por baixo do corrimão
	local mid = (a + b) / 2 + Vector3.new(0, 1.7, 0)
	local wall = Kit.part(parent, Vector3.new(0.4, 3.4, len), CFrame.lookAt(mid, b + Vector3.new(0, 1.7, 0)), P.White)
	wall.Transparency = 1
	wall.Name = "RailBlock"
end

-- Lâmpadas de letreiro (marquee) ao longo de um segmento
function Kit.bulbs(parent: Instance, a: Vector3, b: Vector3, spacing: number, color: Color3?, size: number?): { BasePart }
	local list = {}
	local len = (b - a).Magnitude
	local n = math.max(1, math.floor(len / spacing))
	for i = 0, n do
		local bulb = Kit.ball(parent, size or 0.7, a:Lerp(b, i / n), color or P.Butter, Enum.Material.Neon, { CanCollide = false, CastShadow = false, Name = "Bulb" })
		bulb:SetAttribute("Bulb", i)
		table.insert(list, bulb)
	end
	return list
end

-- Moldura de lâmpadas em volta de um retângulo vertical (plano do cf, X largura, Y altura)
function Kit.marquee(parent: Instance, cf: CFrame, w: number, h: number, spacing: number, color: Color3?)
	local corners = {
		(cf * CFrame.new(-w / 2, -h / 2, 0)).Position,
		(cf * CFrame.new(w / 2, -h / 2, 0)).Position,
		(cf * CFrame.new(w / 2, h / 2, 0)).Position,
		(cf * CFrame.new(-w / 2, h / 2, 0)).Position,
	}
	for i = 1, 4 do
		Kit.bulbs(parent, corners[i], corners[i % 4 + 1], spacing, color)
	end
end

-- Treliça quadrada de metal entre dois pontos (vigas de iluminação do estúdio)
function Kit.truss(parent: Instance, a: Vector3, b: Vector3, width: number, color: Color3?)
	local c = color or P.Steel
	local cf = CFrame.lookAt(a, b)
	local len = (b - a).Magnitude
	local hw = width / 2
	for _, ox in { -hw, hw } do
		for _, oy in { -hw, hw } do
			Kit.tube(parent, (cf * CFrame.new(ox, oy, 0)).Position, (cf * CFrame.new(ox, oy, -len)).Position, 0.35, c, Enum.Material.Metal, { CanCollide = false })
		end
	end
	local steps = math.max(1, math.floor(len / width))
	for i = 0, steps - 1 do
		local z0 = -len * i / steps
		local z1 = -len * (i + 1) / steps
		Kit.tube(parent, (cf * CFrame.new(-hw, -hw, z0)).Position, (cf * CFrame.new(hw, -hw, z1)).Position, 0.2, c, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		Kit.tube(parent, (cf * CFrame.new(-hw, hw, z1)).Position, (cf * CFrame.new(hw, hw, z0)).Position, 0.2, c, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
	end
end

-- Refletor de palco: corpo cilíndrico, garfo, lente acesa e SpotLight de verdade
function Kit.spot(parent: Instance, pos: Vector3, aim: Vector3, color: Color3, brightness: number?, angle: number?, shadows: boolean?): Model
	local m = Kit.model(parent, "Refletor")
	local dir = CFrame.lookAt(pos, aim)
	local body = Kit.cyl(m, 3, 2.2, dir * CFrame.Angles(0, math.rad(90), 0), P.Graphite, Enum.Material.Metal, { CanCollide = false })
	Kit.cyl(m, 0.5, 2.5, dir * CFrame.new(0, 0, 1.4) * CFrame.Angles(0, math.rad(90), 0), P.Steel, Enum.Material.Metal, { CanCollide = false })
	local lens = Kit.cyl(m, 0.2, 1.9, dir * CFrame.new(0, 0, -1.55) * CFrame.Angles(0, math.rad(90), 0), color, Enum.Material.Neon, { CanCollide = false, CastShadow = false, Name = "Lens" })
	-- garfo
	Kit.deco(m, Vector3.new(0.3, 2.4, 0.3), dir * CFrame.new(1.25, 0.8, 0), P.Steel, Enum.Material.Metal)
	Kit.deco(m, Vector3.new(0.3, 2.4, 0.3), dir * CFrame.new(-1.25, 0.8, 0), P.Steel, Enum.Material.Metal)
	local light = Kit.light(lens, "SpotLight", {
		Face = Enum.NormalId.Right, -- cilindro girado: o eixo X local aponta para o alvo
		Color = color,
		Brightness = brightness or 3,
		Range = 60,
		Angle = angle or 40,
		Shadows = shadows == true,
	})
	light.Name = "Beam"
	m.PrimaryPart = body
	return m
end

-- Superfície com tela (SurfaceGui) em pixels fixos; devolve o SurfaceGui para desenhar
function Kit.screen(parent: Instance, cf: CFrame, w: number, h: number, ppu: number?, props: Props?): (Part, SurfaceGui)
	local p = Kit.part(parent, Vector3.new(w, h, 0.3), cf, Color3.new(0, 0, 0), Enum.Material.SmoothPlastic, { CanCollide = false, Name = "Screen" })
	apply(p, props)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = ppu or 40
	sg.LightInfluence = 0
	sg.Brightness = 1.6
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Parent = p
	return p, sg
end

-- Moldura de telão (aro grosso + parafusos de luz)
function Kit.bezel(parent: Instance, cf: CFrame, w: number, h: number, color: Color3, depth: number?)
	local t = 0.9
	local dz = depth or 0.8
	Kit.deco(parent, Vector3.new(w + 2 * t, t, dz), cf * CFrame.new(0, h / 2 + t / 2, 0), color, Enum.Material.SmoothPlastic)
	Kit.deco(parent, Vector3.new(w + 2 * t, t, dz), cf * CFrame.new(0, -h / 2 - t / 2, 0), color, Enum.Material.SmoothPlastic)
	Kit.deco(parent, Vector3.new(t, h, dz), cf * CFrame.new(-w / 2 - t / 2, 0, 0), color, Enum.Material.SmoothPlastic)
	Kit.deco(parent, Vector3.new(t, h, dz), cf * CFrame.new(w / 2 + t / 2, 0, 0), color, Enum.Material.SmoothPlastic)
	Kit.deco(parent, Vector3.new(w + 2 * t, h + 2 * t, 0.4), cf * CFrame.new(0, 0, dz / 2 + 0.2), P.Deep, Enum.Material.Metal)
end

-- Cortina de veludo: pregas em cilindros alternando dois tons
function Kit.curtain(parent: Instance, cf: CFrame, w: number, h: number, color: Color3, folds: number?): Model
	local m = Kit.model(parent, "Cortina")
	local n = folds or math.max(4, math.floor(w / 1.6))
	local fw = w / n
	local dark = color:Lerp(Color3.new(0, 0, 0), 0.35)
	for i = 0, n - 1 do
		local x = -w / 2 + fw * (i + 0.5)
		local c = cf * CFrame.new(x, 0, if i % 2 == 0 then 0 else 0.35) * CFrame.Angles(0, 0, math.rad(90))
		Kit.cyl(m, h, fw * 1.25, c, if i % 2 == 0 then color else dark, Enum.Material.Fabric, { CanCollide = false })
	end
	-- barra dourada em cima
	Kit.cyl(m, w + 2, 0.6, cf * CFrame.new(0, h / 2 + 0.4, 0), P.Gold, Enum.Material.Metal, { CanCollide = false })
	return m
end

-- Manequim de plateia: liso como boneco de vitrine, sem rosto, sentado. Membros redondos (nada de bloco).
-- A cabeça fica num modelo próprio ("HeadRig") para o cliente girar na direção de quem corre.
local function limb(parent: Instance, a: Vector3, b: Vector3, d: number, color: Color3, material: Enum.Material)
	local x = Kit.tube(parent, a, b, d, color, material)
	x.CanCollide = false
	x.CanQuery = false
	x.CanTouch = false
	return x
end

function Kit.mannequin(parent: Instance, seat: CFrame, tint: Color3): Model
	local m = Kit.model(parent, "Manequim")
	local skin = P.Cream:Lerp(tint, 0.08)
	local mat = Enum.Material.SmoothPlastic
	local function at(x: number, y: number, z: number): Vector3
		return (seat * CFrame.new(x, y, z)).Position
	end
	-- coxas para a frente, canelas para baixo
	for _, sx in { -0.48, 0.48 } do
		limb(m, at(sx, 1.25, 0.3), at(sx, 1.25, -1.9), 0.9, skin, mat)
		limb(m, at(sx, 1.25, -1.9), at(sx, -0.9, -2.0), 0.78, skin, mat)
	end
	-- cintura (cilindro) + peito (esfera) com a blusa da cor do setor
	limb(m, at(0, 1.5, 0.3), at(0, 3.4, 0.3), 1.8, tint, Enum.Material.Fabric)
	Kit.ball(m, 2.2, at(0, 3.75, 0.3), tint, Enum.Material.Fabric, { CanCollide = false, CanQuery = false, CanTouch = false })
	-- braços descem até os joelhos
	for _, sx in { -1.15, 1.15 } do
		limb(m, at(sx, 4.1, 0.3), at(sx * 0.75, 1.9, -1.3), 0.62, skin, mat)
	end
	-- pescoço
	limb(m, at(0, 4.5, 0.3), at(0, 5.1, 0.3), 0.55, skin, mat)
	-- cabeça lisa: o susto está em todos olharem para você
	local headRig = Kit.model(m, "HeadRig")
	local head = Kit.ball(headRig, 1.75, at(0, 5.75, 0.3), skin, mat, { Name = "Head", CanCollide = false, CanQuery = false, CanTouch = false })
	head.CFrame = seat * CFrame.new(0, 5.75, 0.3)
	-- único traço do rosto: uma fenda escura onde seriam os olhos
	Kit.deco(headRig, Vector3.new(0.95, 0.15, 0.4), seat * CFrame.new(0, 5.9, -0.42), P.Deep, mat, { Name = "Eyes" })
	headRig.PrimaryPart = head
	m:SetAttribute("Watcher", true)
	return m
end

-- Torre de andaime sob uma plataforma: dois pilares, travessa e X. Faz a pista parecer apoiada.
function Kit.scaffold(parent: Instance, x0: number, x1: number, z: number, fromY: number, toY: number, glow: Color3?)
	local c = P.Steel
	for _, x in { x0, x1 } do
		Kit.tube(parent, Vector3.new(x, fromY, z), Vector3.new(x, toY, z), 0.7, c, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
		Kit.deco(parent, Vector3.new(1.6, 0.4, 1.6), CFrame.new(x, fromY + 0.2, z), glow or P.HotPink, Enum.Material.Neon)
	end
	local yb = toY - 1
	Kit.tube(parent, Vector3.new(x0, yb, z), Vector3.new(x1, yb, z), 0.5, c, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
	local ym = (fromY + toY) / 2
	Kit.tube(parent, Vector3.new(x0, ym - 8, z), Vector3.new(x1, ym + 8, z), 0.35, c, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
	Kit.tube(parent, Vector3.new(x1, ym - 8, z), Vector3.new(x0, ym + 8, z), 0.35, c, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
end

-- Anel feito de segmentos (o cilindro do Roblox é sempre cheio). O eixo do anel é o X local do cf.
function Kit.ring(parent: Instance, cf: CFrame, radius: number, thick: number, color: Color3, material: Enum.Material?, segments: number?): { BasePart }
	local n = segments or 16
	local list = {}
	for i = 0, n - 1 do
		local a0 = i / n * math.pi * 2
		local a1 = (i + 1) / n * math.pi * 2
		local p0 = (cf * CFrame.new(0, math.cos(a0) * radius, math.sin(a0) * radius)).Position
		local p1 = (cf * CFrame.new(0, math.cos(a1) * radius, math.sin(a1) * radius)).Position
		local seg = Kit.tube(parent, p0, p1, thick, color, material, { CanCollide = false })
		seg.Size = Vector3.new(seg.Size.X + thick * 0.6, thick, thick)
		table.insert(list, seg)
	end
	return list
end

-- Triângulo plano (duas cunhas). Usado nas fatias da roleta.
function Kit.triangle(parent: Instance, a: Vector3, b: Vector3, c: Vector3, thick: number, color: Color3, material: Enum.Material?, props: Props?): { WedgePart }
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	local w1 = Kit.wedge(parent, Vector3.new(thick, height, math.abs(ab:Dot(back))), CFrame.fromMatrix((a + b) / 2, right, up, back), color, material, props)
	local w2 = Kit.wedge(parent, Vector3.new(thick, height, math.abs(ac:Dot(back))), CFrame.fromMatrix((a + c) / 2, -right, up, -back), color, material, props)
	return { w1, w2 }
end

-- Elipsoide (bola esticada): peça com SpecialMesh de esfera. Colisão é a caixa da peça.
function Kit.ellipsoid(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, props: Props?): Part
	local x = Kit.part(parent, size, cf, color, material, props)
	local m = Instance.new("SpecialMesh")
	m.MeshType = Enum.MeshType.Sphere
	m.Parent = x
	return x
end

-- Caixa com todas as arestas arredondadas (raio r). `cf` é o centro.
function Kit.pillBox(parent: Instance, size: Vector3, cf: CFrame, r: number, color: Color3, material: Enum.Material?, props: Props?): { BasePart }
	local out: { BasePart } = {}
	r = math.min(r, size.X / 2 - 0.01, size.Y / 2 - 0.01, size.Z / 2 - 0.01)
	local hx, hy, hz = size.X / 2 - r, size.Y / 2 - r, size.Z / 2 - r
	local mat = material or Enum.Material.SmoothPlastic
	table.insert(out, Kit.part(parent, Vector3.new(size.X, hy * 2, hz * 2), cf, color, mat, props))
	table.insert(out, Kit.part(parent, Vector3.new(hx * 2, size.Y, hz * 2), cf, color, mat, props))
	table.insert(out, Kit.part(parent, Vector3.new(hx * 2, hy * 2, size.Z), cf, color, mat, props))
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				table.insert(out, Kit.ball(parent, r * 2, (cf * CFrame.new(sx * hx, sy * hy, sz * hz)).Position, color, mat, props))
			end
			-- arestas ao longo de Z
			table.insert(out, Kit.cyl(parent, hz * 2, r * 2, cf * CFrame.new(sx * hx, sy * hy, 0) * CFrame.Angles(0, math.rad(90), 0), color, mat, props))
			-- ao longo de X
			table.insert(out, Kit.cyl(parent, hx * 2, r * 2, cf * CFrame.new(0, sx * hy, sy * hz), color, mat, props))
			-- ao longo de Y
			table.insert(out, Kit.cyl(parent, hy * 2, r * 2, cf * CFrame.new(sx * hx, 0, sy * hz) * CFrame.Angles(0, 0, math.rad(90)), color, mat, props))
		end
	end
	return out
end

-- Solda rígida que segue na hora (Weld com C0), sem esperar a física; `part` fica presa em `to`
function Kit.weld(part: BasePart, to: BasePart): Weld
	local w = Instance.new("Weld")
	w.Part0 = to
	w.Part1 = part
	w.C0 = to.CFrame:Inverse() * part.CFrame
	w.Parent = part
	return w
end

-- Olho de desenho animado olhando para -Z local de `cf` (frente): branco, pupila e brilho.
-- `look` desloca a pupila (-1..1 em X e Y).
function Kit.eye(parent: Instance, cf: CFrame, d: number, look: Vector2?, pupilColor: Color3?): Model
	local m = Kit.model(parent, "Eye")
	local lk = look or Vector2.zero
	local white = Kit.ellipsoid(m, Vector3.new(d, d * 1.12, d * 0.55), cf, P.White, Enum.Material.SmoothPlastic, { Name = "White", CanCollide = false, CanQuery = false, CanTouch = false })
	local pupilCF = cf * CFrame.new(lk.X * d * 0.16, lk.Y * d * 0.16, -d * 0.2)
	Kit.ellipsoid(m, Vector3.new(d * 0.56, d * 0.66, d * 0.3), pupilCF, pupilColor or P.Ink, Enum.Material.SmoothPlastic, { Name = "Pupil", CanCollide = false, CanQuery = false, CanTouch = false })
	Kit.ball(m, d * 0.2, (pupilCF * CFrame.new(d * 0.1, d * 0.14, -d * 0.1)).Position, P.White, Enum.Material.Neon, { Name = "Shine", CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
	m.PrimaryPart = white
	return m
end

return Kit

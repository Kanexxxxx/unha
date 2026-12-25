--!strict
-- O palco de energia da aura. O Veu põe a cena (pipa, onda, fogueira…); o Fulgor acende o lugar em volta dela:
--   chão     rasgo de energia + uma roda desenhada que é só daquele tipo, em dois discos que giram ao contrário
--   emblema  o desenho grande, sempre do outro lado do corpo em relação a quem olha: nunca tampa o bicho
--   anéis    fitas de luz dando volta no corpo, inclinadas
--   energia  labareda, faísca, poeira e fio de luz na borda da roda
-- Desenhos: ferramentas-teste/emblema. Na tela (vitrine) não existe partícula nem SurfaceGui, então lá as mesmas
-- figuras viram Decal e Texture em peças invisíveis.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Fulgores = require(ReplicatedStorage.Shared.Fulgores)

local Fulgor = {}
local TAU, PI = math.pi * 2, math.pi
local sin, cos, floor, max, min = math.sin, math.cos, math.floor, math.max, math.min
local E: { [string]: string } = Fulgores.energia
local ok, calmo = pcall(function(): boolean
	return GuiService.ReducedMotionEnabled
end)
local POUPA = ok and calmo == true -- a pessoa pediu menos movimento no aparelho

-- uma figura: no mundo é ImageLabel dentro de um quadro; na vitrine é uma peça com Decal
type Figura = { img: ImageLabel?, peca: BasePart?, decal: Decal?, lado: number, alfa: number, k: number, tam: Vector3 }
type Quadro = { peca: Part?, figs: { [string]: Figura } }
export type Jogo = {
	vp: ViewportFrame?, pasta: Instance, aura: string, rank: number, R: number, H: number, D: number, L: number,
	chao: Quadro, emblema: Quadro?, feixe: Quadro?, aneis: { Quadro },
	fonte: Part?, emis: { { e: ParticleEmitter, rate: number } }, fios: { { b: Beam, a0: Attachment, a1: Attachment } }, chamas: { { p: Part, x: Texture, lado: number } },
	ligado: number, calma: number,
}

------------------------------------------------------------------ o jeito de cada aura
-- gira: "liso" roda sem parar; "ponteiro" anda em estalos; "treme" pula de lugar; "balanca" vai e volta
type Jeito = { chao: string, gira: string, vel: number, chama: number, sobe: number, po: number, cai: number, pulso: number, arco: number? }
local JEITO: { [string]: Jeito } = {
	fogo = { chao = "rasgo", gira = "liso", vel = 0.5, chama = 1.25, sobe = 2.4, po = 16, cai = 5, pulso = 7 },
	fatuo = { chao = "nevoa", gira = "balanca", vel = 0.7, chama = 1, sobe = 1.2, po = 8, cai = 1.2, pulso = 2.2 },
	gelo = { chao = "nevoa", gira = "ponteiro", vel = 0.55, chama = 0.35, sobe = 0.4, po = 14, cai = -1.2, pulso = 1.4 },
	agua = { chao = "nevoa", gira = "liso", vel = 0.8, chama = 0.7, sobe = 1.6, po = 14, cai = -5, pulso = 2 },
	raio = { chao = "rasgo", gira = "treme", vel = 1, chama = 0.7, sobe = 3, po = 18, cai = 0, pulso = 15, arco = 13 },
	sombra = { chao = "nevoa", gira = "balanca", vel = 0.4, chama = 1.1, sobe = 1, po = 7, cai = 0.8, pulso = 1.2 },
	maldito = { chao = "rasgo", gira = "balanca", vel = 0.9, chama = 1, sobe = 1.8, po = 9, cai = 2, pulso = 1.8 },
	peconha = { chao = "rasgo", gira = "liso", vel = 0.35, chama = 0.8, sobe = 0.8, po = 10, cai = 1.6, pulso = 1.6 },
	sangue = { chao = "rasgo", gira = "balanca", vel = 0.5, chama = 0.9, sobe = 1.4, po = 9, cai = 1.4, pulso = 3 },
	noite = { chao = "nevoa", gira = "ponteiro", vel = 0.3, chama = 0.5, sobe = 0.6, po = 20, cai = 0.3, pulso = 1 },
	vento = { chao = "nevoa", gira = "liso", vel = 2.1, chama = 0.5, sobe = 3, po = 14, cai = 3, pulso = 3 },
	encanto = { chao = "nevoa", gira = "liso", vel = 0.35, chama = 0.7, sobe = 1.2, po = 12, cai = 1.2, pulso = 6.6 },
	mata = { chao = "rasgo", gira = "balanca", vel = 0.6, chama = 0.6, sobe = 1, po = 14, cai = 0.9, pulso = 1.3 },
	ipe = { chao = "nevoa", gira = "liso", vel = 0.45, chama = 0.5, sobe = 1, po = 12, cai = -0.8, pulso = 1.6 },
	luz = { chao = "nevoa", gira = "liso", vel = 0.28, chama = 0.7, sobe = 1.6, po = 18, cai = 1, pulso = 1.8 },
	sabao = { chao = "nevoa", gira = "balanca", vel = 0.8, chama = 0.4, sobe = 0.8, po = 10, cai = 0.9, pulso = 2.4 },
	fitas = { chao = "nevoa", gira = "balanca", vel = 0.9, chama = 0.4, sobe = 1.2, po = 14, cai = -1.6, pulso = 6.6 },
	pauta = { chao = "nevoa", gira = "ponteiro", vel = 1.1, chama = 0.6, sobe = 1.6, po = 10, cai = 1.4, pulso = 12 },
}
local function angulo(j: Jeito, t: number, k: number): number
	local v = t * j.vel * k
	if POUPA then
		return v * 0.25
	elseif j.gira == "ponteiro" then
		local c = t * 0.95 * math.sign(k)
		local u = min((c % 1) * 5, 1)
		return (floor(c) + u * u * (3 - 2 * u)) * PI / 12 * (1 + math.abs(k))
	elseif j.gira == "treme" then
		return v * 0.4 + floor(t * 11 * math.abs(k)) * 1.7
	elseif j.gira == "balanca" then
		return v * 0.35 + 0.5 * sin(v * 1.3)
	end
	return v
end

------------------------------------------------------------------ montar
local function quieta(nome: string, tam: Vector3): Part
	local p = Instance.new("Part")
	p.Name = nome
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = tam
	return p
end
type Pedido = { nome: string, img: string, cor: Color3, alfa: number, lado: number, brilho: number? }
-- quadro que olha para a frente dele (-Z); `duas` = dá para ver dos dois lados
local function quadro(vp: ViewportFrame?, larg: number, alt: number, brilho: number, pedidos: { Pedido }, duas: boolean?): { Quadro }
	if vp then
		local q: Quadro = { peca = nil, figs = {} }
		for _, o in pedidos do
			local p = quieta("Fulgor", Vector3.new(larg * o.lado, alt * o.lado, 0.05))
			for _, f in if duas then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Front } do
				local d = Instance.new("Decal")
				d.Face = f
				d.Texture = o.img
				d.Color3 = Color3.new(o.cor.R * 1.35, o.cor.G * 1.35, o.cor.B * 1.35)
				d.Transparency = o.alfa
				d.Parent = p
				q.figs[o.nome] = { img = nil, peca = p, decal = d, lado = o.lado, alfa = o.alfa, k = 1, tam = p.Size }
			end
			p.Parent = vp
		end
		return { q }
	end
	local p = quieta("Fulgor", Vector3.new(larg, alt, 0.05))
	local saida: { Quadro } = {}
	for _, face in if duas then { Enum.NormalId.Front, Enum.NormalId.Back } else { Enum.NormalId.Front } do
		local sg = Instance.new("SurfaceGui")
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(512, 512 * alt / larg)
		sg.LightInfluence = 0
		sg.Brightness = brilho
		sg.MaxDistance = 260
		sg.Parent = p
		local q: Quadro = { peca = p, figs = {} }
		for i, o in pedidos do
			local im = Instance.new("ImageLabel")
			im.Name = o.nome
			im.BackgroundTransparency = 1
			im.AnchorPoint = Vector2.new(0.5, 0.5)
			im.Position = UDim2.fromScale(0.5, 0.5)
			im.Size = UDim2.fromScale(o.lado, o.lado)
			im.Image = o.img
			im.ImageColor3 = o.cor
			im.ImageTransparency = o.alfa
			im.ZIndex = i
			im.Parent = sg
			q.figs[o.nome] = { img = im, peca = nil, decal = nil, lado = o.lado, alfa = o.alfa, k = 1, tam = Vector3.zero }
		end
		table.insert(saida, q)
	end
	return saida
end

local function seq(...: number): NumberSequence
	local v = { ... }
	local k = {}
	for i = 1, #v, 2 do
		table.insert(k, NumberSequenceKeypoint.new(v[i], v[i + 1]))
	end
	return NumberSequence.new(k)
end

-- `tons` = borda, meio e miolo; `larg` = meio corpo; `alt` = altura de quem veste; `forma` = figura solta só daquele bicho
function Fulgor.novo(parent: Instance, aura: string, rank: number, larg: number, alt: number, tons: { Color3 }, forma: string?): Jogo?
	local des, jeito = Fulgores.list[aura], JEITO[aura]
	if not des or not jeito or rank < 3 then
		return nil
	end
	local vp = if parent:IsA("ViewportFrame") then parent else nil
	local n = min(rank, 5) - 2 -- 1, 2 ou 3
	local H = alt * (if n == 3 then 1.12 elseif n == 2 then 1 else 0.86)
	local corpo = max(larg * 2, alt * 0.6)
	local D = corpo * (if n == 3 then 3.7 elseif n == 2 then 3.1 else 2.5)
	local L = max(alt, corpo * 0.9) * (if n == 3 then 2.6 elseif n == 2 then 2.15 else 1.7)
	local breu = tons[1]:Lerp(Color3.new(0.02, 0, 0.05), 0.86)
	local BR = Color3.new(1, 1, 1)
	local pasta: Instance = vp or Instance.new("Folder")
	if not vp then
		pasta.Name = "Fulgor"
		pasta.Parent = parent
	end
	local j: Jogo = {
		vp = vp, pasta = pasta, aura = aura, rank = rank, R = larg, H = H, D = D, L = L, emblema = nil, feixe = nil, aneis = {}, fonte = nil, emis = {}, fios = {}, chamas = {}, ligado = -1, calma = 1,
		chao = quadro(vp, D, D, 1.25, {
			{ nome = "breu", img = E.breu, cor = breu, alfa = 0.08, lado = 1.16 },
			{ nome = "energia", img = E[jeito.chao], cor = tons[2]:Lerp(tons[1], 0.45), alfa = 0.1, lado = 0.98 },
			{ nome = "miolo", img = E[jeito.chao], cor = tons[2]:Lerp(tons[3], 0.5), alfa = 0.25, lado = 0.46 },
			{ nome = "fora", img = des.c1, cor = BR, alfa = 0, lado = 1 },
			{ nome = "dentro", img = des.c2, cor = BR, alfa = 0.05, lado = 0.68 },
		})[1],
	}
	j.emblema = quadro(vp, L, L, 1.1, {
		{ nome = "breu", img = E.breu, cor = breu, alfa = if n == 1 then 0.2 else 0.06, lado = 1.2 },
		{ nome = "clarao", img = E.nevoa, cor = tons[1], alfa = 0.5, lado = 1.1 },
		{ nome = "e2", img = des.e2, cor = BR, alfa = if n == 1 then 0.25 else 0.05, lado = if n == 3 then 1 else 0.96 },
		{ nome = "e1", img = des.e1, cor = BR, alfa = 0, lado = if aura == "sangue" or aura == "sabao" or aura == "noite" then 0.72 else 0.62 },
	})[1]
	if n == 1 then -- épico: um emblema só, sem a roda de fora
		local f = (j.emblema :: Quadro).figs
		f.e1.lado, f.e2.alfa = 0.95, 1
	end
	if n == 3 then
		j.feixe = quadro(vp, L * 0.62, L * 1.9, 1, { { nome = "f", img = E.feixe, cor = tons[2]:Lerp(tons[3], 0.35), alfa = 0.6, lado = 1 } })[1]
	end
	for i = 1, n do
		local s = corpo * (1.55 + 0.32 * i)
		for _, q in quadro(vp, s, s, 1.5, { { nome = "anel", img = E.anel, cor = if i % 2 == 1 then tons[3]:Lerp(tons[2], 0.35) else tons[2], alfa = 0, lado = 1 } }, true) do
			table.insert(j.aneis, q)
		end
	end
	if vp then -- labareda da vitrine: folha de quadros passando numa Texture
		for i = 1, 4 + n * 2 do
			local s = H * (0.55 + 0.3 * (i % 3)) * (0.7 + 0.4 * jeito.chama)
			local p = quieta("FulgorChama", Vector3.new(s, s, 0.05))
			local x = Instance.new("Texture")
			x.Face = Enum.NormalId.Front
			x.Texture = E.labareda
			x.StudsPerTileU, x.StudsPerTileV = s * 4, s * 4
			local c = tons[2]:Lerp(if i % 3 == 0 then tons[3] else tons[1], 0.4)
			x.Color3 = Color3.new(c.R * 1.3, c.G * 1.3, c.B * 1.3)
			x.Parent = p
			p.Parent = vp
			table.insert(j.chamas, { p = p, x = x, lado = s })
		end
		return j
	end

	local fonte = quieta("Fonte", Vector3.new(corpo * 1.25, 0.1, corpo * 1.25))
	fonte.Parent = pasta
	j.fonte = fonte
	local function solta(rate: number, tex: string, ca: Color3, cb: Color3): ParticleEmitter
		local e = Instance.new("ParticleEmitter")
		e.Texture = tex
		e.Color = ColorSequence.new(ca, cb)
		e.LightEmission = 0.7
		e.LightInfluence = 0
		e.Brightness = 1
		e.EmissionDirection = Enum.NormalId.Top
		e.Shape = Enum.ParticleEmitterShape.Cylinder
		e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
		e.Rate = rate
		e.Enabled = false
		e.Parent = fonte
		table.insert(j.emis, { e = e, rate = rate })
		return e
	end
	local function chama(rate: number, tam: number, ca: Color3, cb: Color3, z: number, opaca: number)
		local e = solta(rate, E.labareda, ca, cb)
		e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		e.Lifetime = NumberRange.new(0.65, 1.1)
		e.Speed = NumberRange.new(jeito.sobe * 0.4, jeito.sobe)
		e.SpreadAngle = Vector2.new(12, 12)
		e.Size = seq(0, tam * 0.75, 0.5, tam, 1, tam * 1.25)
		e.Transparency = seq(0, opaca, 0.6, opaca, 1, 1)
		e.Rotation = NumberRange.new(-16, 16)
		e.ZOffset = z
	end
	chama(5 + 3 * n * jeito.chama, H * 0.95 * (0.65 + 0.45 * jeito.chama), tons[2], tons[1], -larg * 1.6, 0.1) -- atrás do corpo, alta
	chama(4 + 3 * n * jeito.chama, H * 0.4, tons[2], tons[1], 0, 0.35) -- no pé, clara e baixa
	local faisca = solta(jeito.po * (0.5 + 0.35 * n), E.cintila, tons[3], tons[2])
	faisca.Lifetime = NumberRange.new(0.9, 1.9)
	faisca.Speed = NumberRange.new(1.5, 4.5)
	faisca.SpreadAngle = Vector2.new(48, 48)
	faisca.Drag = 1.4
	faisca.Acceleration = Vector3.new(0, jeito.cai, 0)
	faisca.Size = seq(0, 0, 0.12, H * 0.115, 0.6, H * 0.07, 1, 0)
	faisca.RotSpeed = NumberRange.new(-120, 120)
	if forma and forma ~= "" then
		local f = solta(2 + 2 * n, forma, tons[3]:Lerp(tons[2], 0.6), tons[2])
		f.LightEmission, f.Brightness = 0.25, 1.4
		f.ZOffset = -larg * 1.1 -- a forma do bicho passa por trás dele, nunca na frente do rosto
		f.Lifetime = NumberRange.new(1.4, 2.4)
		f.Speed = NumberRange.new(1, 3)
		f.SpreadAngle = Vector2.new(35, 35)
		f.Drag = 0.8
		f.Acceleration = Vector3.new(0, jeito.cai * 0.5, 0)
		f.Size = seq(0, 0, 0.15, H * 0.16, 0.7, H * 0.14, 1, 0)
		f.Rotation, f.RotSpeed = NumberRange.new(-30, 30), NumberRange.new(-70, 70)
	end
	if jeito.arco then
		local a = solta(jeito.arco * (0.4 + 0.3 * n), E.arco, tons[3], tons[2])
		a.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		a.FlipbookMode = Enum.ParticleFlipbookMode.Random
		a.FlipbookFramerate = NumberRange.new(24, 24)
		a.FlipbookStartRandom = true
		a.Lifetime = NumberRange.new(0.1, 0.22)
		a.Speed = NumberRange.new(0, 3)
		a.Size = seq(0, H * 0.9, 1, H * 1.15)
		a.Rotation = NumberRange.new(0, 360)
		a.Brightness = 1.8
	end
	if n >= 2 then
		for i = 1, 3 + n * 2 do
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Parent, a1.Parent = fonte, fonte
			local b = Instance.new("Beam")
			b.FaceCamera = true
			b.Attachment0, b.Attachment1 = a0, a1
			b.Width0, b.Width1 = 0.12, 0.03
			b.Segments = 1
			b.LightEmission, b.LightInfluence, b.Brightness = 0.8, 0, 1.4
			b.Color = ColorSequence.new(tons[2]:Lerp(tons[3], 0.4), tons[1])
			b.Transparency = seq(0, 0.05, 0.6, 0.35, 1, 1)
			b.Enabled = false
			b.Parent = fonte
			table.insert(j.fios, { b = b, a0 = a0, a1 = a1 })
		end
	end
	return j
end

------------------------------------------------------------------ mover
-- `cf` = centro do quadro, olhando para a frente dele. Na vitrine cada figura é uma peça e gira ela mesma
local function poe(j: Jogo, q: Quadro, cf: CFrame, visivel: boolean)
	if j.vp then
		if not visivel then
			for _, f in q.figs do
				if f.peca then
					for _, d in f.peca:GetChildren() do
						(d :: Decal).Transparency = 1
					end
				end
			end
		end
		return
	end
	local p = q.peca :: Part
	if visivel then
		p.CFrame = cf
		if p.Parent ~= j.pasta then
			p.Parent = j.pasta
		end
	elseif p.Parent then
		p.Parent = nil
	end
end
local ORDEM: { [string]: number } = { breu = 0, clarao = 1, energia = 1, miolo = 2, fora = 3, e2 = 3, dentro = 4, e1 = 4, anel = 0, f = 0 }
local function figura(j: Jogo, q: Quadro, nome: string, cf: CFrame, ang: number, k: number, some: number)
	local f = q.figs[nome]
	local alfa = 1 - (1 - f.alfa) * (1 - math.clamp(some, 0, 1))
	if f.img then
		f.img.Rotation = math.deg(ang) % 360
		f.img.Size = UDim2.fromScale(f.lado * k, f.lado * k)
		f.img.ImageTransparency = alfa
	elseif f.peca and f.decal then
		if math.abs(k - f.k) > 0.02 then
			f.k = k
			f.peca.Size = Vector3.new(f.tam.X * k, f.tam.Y * k, 0.05)
		end
		f.peca.CFrame = cf * CFrame.new(0, 0, -0.03 * ORDEM[nome]) * CFrame.Angles(0, 0, -ang)
		for _, d in f.peca:GetChildren() do
			(d :: Decal).Transparency = alfa
		end
	end
end

-- `aperto` = maior roda que cabe ali (no ninho os vizinhos são colados); `alto` = altura da roda sobre o chão
function Fulgor.mover(j: Jogo, t: number, chao: CFrame, vel: Vector3, forca: number, nivel: number, aperto: number?)
	local cam = if j.vp then j.vp.CurrentCamera else Workspace.CurrentCamera
	local on = if forca <= 0.02 or nivel <= 0 or not cam then 0 elseif nivel < 1 then 0.5 else 1
	if on ~= j.ligado then
		j.ligado = on
		for _, x in j.emis do
			x.e.Enabled = on > 0
			x.e.Rate = x.rate * on
		end
		for _, x in j.fios do
			x.b.Enabled = on == 1
		end
	end
	local emb = j.emblema :: Quadro
	if on == 0 or not cam then
		poe(j, j.chao, CFrame.identity, false)
		poe(j, emb, CFrame.identity, false)
		for _, a in j.aneis do
			poe(j, a, CFrame.identity, false)
		end
		if j.feixe then
			poe(j, j.feixe, CFrame.identity, false)
		end
		for _, c in j.chamas do
			c.x.Transparency = 1
		end
		return
	end
	local je = JEITO[j.aura]
	local f = min(forca, 1.25)
	local corre = math.clamp(Vector3.new(vel.X, 0, vel.Z).Magnitude / 14, 0, 1)
	j.calma += ((1 - corre) - j.calma) * 0.08
	local calma = j.calma -- correndo o emblema encolhe e clareia, para não tampar o caminho
	local pulso = 0.5 + 0.5 * sin(t * je.pulso)
	if j.aura == "encanto" then -- tum-tum
		local c = (t * 1.05) % 1
		pulso = min(1, math.exp(-((c - 0.08) / 0.06) ^ 2) + 0.7 * math.exp(-((c - 0.28) / 0.07) ^ 2))
	end
	local pe = chao.Position
	local cabe = if aperto then min(1, aperto / j.D) else 1

	-- a roda no chão
	local base = CFrame.new(pe + Vector3.new(0, if aperto or j.vp then 0.14 else 0.6, 0)) * CFrame.Angles(PI / 2, 0, 0)
	poe(j, j.chao, base, true)
	local k = f * cabe
	figura(j, j.chao, "breu", base, 0, k, 0)
	figura(j, j.chao, "energia", base, angulo(je, t, 0.35), k * (0.97 + 0.05 * pulso), 0.25 * (1 - pulso))
	figura(j, j.chao, "miolo", base, angulo(je, t, -0.6), k * (0.9 + 0.2 * pulso), 0)
	figura(j, j.chao, "fora", base, angulo(je, t, 0.55), k, 0)
	figura(j, j.chao, "dentro", base, angulo(je, t, -0.9), k * (1 + 0.03 * pulso), 0)

	-- o emblema fica do outro lado do corpo em relação a quem olha
	local meio = pe + Vector3.new(0, j.H * 0.8, 0)
	local olho = cam.CFrame.Position
	local rumo = Vector3.new(meio.X - olho.X, (meio.Y - olho.Y) * 0.45, meio.Z - olho.Z)
	rumo = if rumo.Magnitude > 0.5 then rumo.Unit else Vector3.zAxis
	local ap = (if aperto then 0.72 else 1) * f * (0.62 + 0.38 * calma)
	local centro = meio + rumo * (j.R * 1.5 + 0.25 * j.H) + Vector3.new(0, 0.12 * j.L * ap + 0.03 * j.H * sin(t * 1.1), 0)
	local cf = CFrame.lookAt(centro, centro - rumo)
	poe(j, emb, cf, on == 1)
	local apaga = 0.45 * (1 - calma)
	figura(j, emb, "breu", cf, 0, ap, apaga)
	figura(j, emb, "clarao", cf, angulo(je, t, 0.2), ap * (0.95 + 0.08 * pulso), apaga + 0.2 * (1 - pulso))
	figura(j, emb, "e2", cf, angulo(je, t, -0.4), ap, apaga)
	figura(j, emb, "e1", cf, if j.aura == "noite" then 0.08 * sin(t * 0.6) elseif j.aura == "sangue" then 0 elseif j.aura == "encanto" then 0.05 * sin(t * 1.4) else angulo(je, t, 0.6), ap * (1 + (if j.aura == "encanto" then 0.13 else 0.035) * pulso), apaga)
	if j.feixe then
		local c2 = CFrame.lookAt(centro + rumo * 0.3 + Vector3.new(0, j.L * 0.72, 0), Vector3.new(olho.X, centro.Y + j.L * 0.72, olho.Z))
		poe(j, j.feixe, c2, on == 1)
		figura(j, j.feixe, "f", c2, 0, 1, max(apaga, 1 - f) + 0.15 * (1 - pulso))
	end

	-- fitas em volta do corpo: cada uma num tombo, duas faces por fita
	local faces = if j.vp then 1 else 2
	for i, q in j.aneis do
		local w = (i - 1) // faces + 1
		local tomba = CFrame.Angles(0, w * 2.1 + t * 0.35, 0) * CFrame.Angles(PI / 2 + 0.28 + 0.13 * w + 0.08 * sin(t * 0.9 + w), 0, 0)
		local c3 = CFrame.new(pe + Vector3.new(0, j.H * (0.13 + 0.16 * w), 0)) * tomba
		poe(j, q, c3, on == 1)
		local verso = faces == 2 and i % 2 == 0
		figura(j, q, "anel", c3, t * (2.6 + 0.5 * w) * (if w % 2 == 0 then -1 else 1) * (if verso then -1 else 1), f * (if aperto then 0.85 else 1), 0)
	end

	if j.fonte then
		j.fonte.CFrame = CFrame.new(pe + Vector3.new(0, 0.2, 0))
		for i, x in j.fios do
			local a = i / #j.fios * TAU + t * 0.25
			local r = j.D * cabe * 0.485 * f
			x.a0.Position = Vector3.new(cos(a) * r, 0, sin(a) * r)
			x.a1.Position = Vector3.new(cos(a) * r, j.H * (0.5 + 0.55 * (0.5 + 0.5 * sin(t * 1.9 + i * 2.4))) * f, sin(a) * r)
		end
	end
	for i, c in j.chamas do
		local u = (t * (0.85 + 0.1 * (i % 3)) + i * 0.37) % 1
		local q = floor(u * 16)
		c.x.OffsetStudsU, c.x.OffsetStudsV = (q % 4) * c.lado, (q // 4) * c.lado
		local a = i / #j.chamas * TAU + floor(t * 0.9 + i * 0.37) * 2.4
		local p = pe + Vector3.new(cos(a) * j.R * 1.15, c.lado * 0.46, sin(a) * j.R * 1.15) + rumo * (if i % 3 == 0 then -0.2 else j.R * 0.8)
		c.p.CFrame = CFrame.lookAt(p, Vector3.new(olho.X, p.Y, olho.Z))
		c.x.Transparency = if f < 0.3 then 1 else 0.1
	end
end

function Fulgor.conta(j: Jogo): number
	return #j.emis + #j.fios + #j.aneis + 3
end

function Fulgor.fim(j: Jogo)
	if j.vp then
		for _, q in { j.chao, j.emblema :: any, j.feixe :: any } do
			for _, f in (q :: Quadro).figs do
				if f.peca then
					f.peca:Destroy()
				end
			end
		end
		for _, q in j.aneis do
			for _, f in q.figs do
				if f.peca then
					f.peca:Destroy()
				end
			end
		end
		for _, c in j.chamas do
			c.p:Destroy()
		end
		return
	end
	for _, q in { j.chao, j.emblema :: any, j.feixe :: any } do
		if q.peca then
			q.peca:Destroy()
		end
	end
	for _, q in j.aneis do
		if q.peca then
			q.peca:Destroy()
		end
	end
	j.pasta:Destroy()
end

return Fulgor

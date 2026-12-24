--!strict
-- Os oito ninhos do quintal. Cada um é um LUGAR diferente, com portão, cerca, berço de ovo, cofre e chão
-- pintado só dele: circo, colmeia, cais do polvo, igarapé, confeitaria, salão de forró, horta e olaria.
-- As peças são esculpidas (mesh/centro*.py) e o chão é pintura (album/chaos.js). O que o jogo usa fica
-- igual para todos: vagas em volta, cofre no meio, saco de pancada, cadeado e a corrente que fecha o portão.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Arte = require(ReplicatedStorage.Shared.Arte)
local Kit = require(script.Parent.Kit)
local Peca = require(script.Parent.Peca)

local P = Kit.P

local NestModel = {}

NestModel.Colors = { P.Tomato, P.Egg, P.Sky, P.Turquoise, P.Pink, P.Lilac, P.Grass, P.Tile }

export type Info = {
	model: Model,
	frame: CFrame,
	color: Color3,
	slots: { CFrame }, -- onde o ovo/Treco fica (base apoiada)
	slotParts: { BasePart },
	cups: { Model }, -- o ninho de graveto de cada vaga (some enquanto a vaga não abre)
	piggy: BasePart,
	bag: BasePart,
	lockButton: BasePart,
	barrier: { BasePart },
	nameLabel: TextLabel,
	subLabel: TextLabel,
	spawn: CFrame,
	floorY: number,
}

local FENCE_R = 21.4
local DECK_R = 23
local FLOOR = 1.2
local GATE_HALF = 5.2 -- metade da abertura do portão (studs)
local KP = 2.3 -- tamanho do portão esculpido
local CERCAS = 16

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

local SAIDA = { "VOLTE COM OVO", "TRANCOU O PORTÃO?", "OVO BOM MORA LONGE", "OLHA O GAMBÁ!", "LEVOU A LUVA?", "QUEM DORME PERDE OVO", "JÁ FEZ CARINHO HOJE?", "NÃO CORRA COM OVO. CORRA!" }

type Tema = { chao: string, terra: Color3, letra: Color3, k: number } -- k = tamanho do cofre
local TEMAS: { Tema } = {
	{ chao = Arte.ch_circo, terra = Color3.fromRGB(217, 164, 88), letra = Color3.fromRGB(255, 240, 200), k = 1.95 },
	{ chao = Arte.ch_colmeia, terra = Color3.fromRGB(165, 98, 26), letra = Color3.fromRGB(74, 38, 8), k = 2.15 },
	{ chao = Arte.ch_cais, terra = Color3.fromRGB(106, 80, 48), letra = Color3.fromRGB(255, 246, 226), k = 1.9 },
	{ chao = Arte.ch_igarape, terra = Color3.fromRGB(196, 168, 112), letra = Color3.fromRGB(240, 255, 226), k = 1.95 },
	{ chao = Arte.ch_confeito, terra = Color3.fromRGB(240, 128, 172), letra = Color3.fromRGB(255, 248, 238), k = 1.95 },
	{ chao = Arte.ch_forro, terra = Color3.fromRGB(112, 56, 32), letra = Color3.fromRGB(255, 226, 140), k = 2 },
	{ chao = Arte.ch_horta, terra = Color3.fromRGB(98, 64, 36), letra = Color3.fromRGB(240, 250, 200), k = 2.1 },
	{ chao = Arte.ch_barro, terra = Color3.fromRGB(176, 88, 52), letra = Color3.fromRGB(250, 234, 206), k = 2 },
}

local peca = Peca.poe
local corpo = Peca.corpo

function NestModel.build(parent: Instance, index: number, frame: CFrame): Info
	local m = Kit.model(parent, "Ninho" .. index)
	m:SetAttribute("NestIndex", index)
	local color = NestModel.Colors[(index - 1) % #NestModel.Colors + 1]
	m:SetAttribute("NestColor", color)
	local n = (index - 1) % #TEMAS + 1
	local tema = TEMAS[n]

	-- terreiro: a laje segura os pés; a pintura do lugar vai por cima, numa folha
	Kit.cyl(m, FLOOR, DECK_R * 2, frame * CFrame.new(0, FLOOR / 2, 0) * CFrame.Angles(0, 0, math.rad(90)), tema.terra, Enum.Material.SmoothPlastic, { Name = "Deck" })
	Kit.cyl(m, 0.7, DECK_R * 2 + 1.8, frame * CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.rad(90)), tema.terra:Lerp(P.Ink, 0.35), Enum.Material.SmoothPlastic, nc())
	Peca.chao(m, tema.chao, frame * CFrame.new(0, FLOOR + 0.04, 0), DECK_R * 2)

	-- cerca: dezesseis pedaços esculpidos em roda, deixando o portão livre
	local vao = math.asin((GATE_HALF + 3) / FENCE_R)
	local passo = (math.pi * 2 - vao * 2) / CERCAS
	local kc = 2 * FENCE_R * math.sin(passo / 2) / 4.24
	for i = 0, CERCAS - 1 do
		local a = vao + (i + 0.5) * passo
		peca(m, `n{n}cerca`, frame * CFrame.new(math.sin(a) * FENCE_R, FLOOR - 0.1, -math.cos(a) * FENCE_R) * CFrame.Angles(0, -a, 0), kc, "Cerca")
	end
	-- parede invisível alta por trás da cerca (não dá para pular)
	local segs = 32
	for i = 0, segs - 1 do
		local mid = (i + 0.5) / segs * math.pi * 2
		local mx, mz = math.sin(mid) * FENCE_R, -math.cos(mid) * FENCE_R
		if mz < 0 and math.abs(mx) < GATE_HALF + 0.8 then
			continue
		end
		Kit.part(m, Vector3.new(FENCE_R * 2 * math.pi / segs + 0.6, 12, 1), frame * CFrame.new(mx, FLOOR + 6, mz) * CFrame.Angles(0, -mid, 0), P.White, Enum.Material.SmoothPlastic, { Transparency = 1, CanQuery = false, CanTouch = false, Name = "FenceWall" })
	end

	-- portão do lugar, com a placa onde o jogo escreve o nome de quem mora
	local gateZ = -FENCE_R
	peca(m, `n{n}portao`, frame * CFrame.new(0, FLOOR - 0.1, gateZ), KP, "Portao")
	for _, sx in { -1, 1 } do
		corpo(m, Vector3.new(2.4, 13, 2.4), frame * CFrame.new(sx * (GATE_HALF + 1.5), 6.5, gateZ))
	end
	local placa = Kit.part(m, Vector3.new(5.1 * KP, 1.24 * KP, 0.05), frame * CFrame.new(0, FLOOR - 0.1 + 4 * KP, gateZ - 0.59 * KP), P.White, Enum.Material.SmoothPlastic, nc({ Transparency = 1, CastShadow = false, Name = "Placa" }))
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 28
	sg.LightInfluence = 0.6
	sg.Parent = placa
	local function letreiro(y: number, h: number, font: Font, text: string, onde: SurfaceGui?): TextLabel
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(0.9, h)
		t.Position = UDim2.fromScale(0.05, y)
		t.TextScaled = true
		t.FontFace = font
		t.TextColor3 = tema.letra
		t.Text = text
		t.Parent = onde or sg
		return t
	end
	local nameLabel = letreiro(0.04, 0.62, OSWALD, "NINHO VAGO")
	local subLabel = letreiro(0.68, 0.26, MONT, "entre e é seu")
	-- por dentro, o recado de quem está saindo (antes o verso da placa era liso)
	local verso = placa:Clone()
	verso.Name = "Verso"
	verso.CFrame = frame * CFrame.new(0, FLOOR - 0.1 + 4 * KP, gateZ + 0.62 * KP) * CFrame.Angles(0, math.pi, 0)
	verso:ClearAllChildren()
	local sg2 = sg:Clone()
	sg2:ClearAllChildren()
	sg2.Parent = verso
	verso.Parent = m
	letreiro(0.2, 0.6, OSWALD, SAIDA[(index - 1) % #SAIDA + 1], sg2)

	-- corrente com cadeado bravo, escondida até trancar (e a parede que segura quem tenta entrar)
	local barrier: { BasePart } = {}
	local corrente = peca(m, "correntao", frame * CFrame.new(0, FLOOR + 0.6, gateZ), GATE_HALF / 2.26, "Barrier")
	corrente.Transparency = 1
	table.insert(barrier, corrente)
	table.insert(barrier, Kit.part(m, Vector3.new(GATE_HALF * 2, 12, 1), frame * CFrame.new(0, FLOOR + 6, gateZ), P.Tomato, Enum.Material.SmoothPlastic, { Name = "BarrierWall", Transparency = 1, CanCollide = false, CanQuery = false }))

	-- vagas em volta do cofre, deixando livre a frente (caminho do portão)
	local slots: { CFrame } = {}
	local slotParts: { BasePart } = {}
	local cups: { Model } = {}
	local maxSlots = Config.Nest.MaxSlots
	for i = 1, maxSlots do
		local a = math.rad(48 + (i - 1) * (264 / (maxSlots - 1)))
		local cf = frame * CFrame.new(math.sin(a) * 13.2, FLOOR, -math.cos(a) * 13.2) * CFrame.Angles(0, -a + math.pi, 0)
		local cup = Kit.model(m, "Vaga" .. i)
		peca(cup, `n{n}berco`, cf * CFrame.Angles(0, i * 1.3, 0), 1.55, "Berco")
		local pad = Kit.cyl(cup, 0.5, 4.4, cf * CFrame.new(0, 0.25, 0) * CFrame.Angles(0, 0, math.rad(90)), P.White, Enum.Material.SmoothPlastic, { Name = "Pad", Transparency = 1, CastShadow = false })
		pad:SetAttribute("Slot", i)
		table.insert(cups, cup)
		table.insert(slotParts, pad)
		table.insert(slots, cf * CFrame.new(0, 0.6, 0))
	end

	local cofre = frame * CFrame.new(0, FLOOR, 1)
	local piggy = peca(m, `n{n}cofre`, cofre, tema.k, "PiggyBody")
	corpo(m, Vector3.new(5.4, 5.6, 4.8), cofre * CFrame.new(0, 2.8, 0.4))

	local forca = frame * CFrame.new(10.5, FLOOR, -13) * CFrame.Angles(0, math.rad(30), 0)
	peca(m, "forcasaco", forca, 2, "Forca")
	corpo(m, Vector3.new(1, 8, 1), forca * CFrame.new(2.7, 4, 0))
	local bag = peca(m, "sacopancada", forca * CFrame.new(0, 2.35, 0), 1.8, "Bag")
	bag:SetAttribute("Bag", true)
	corpo(m, Vector3.new(2.6, 5, 2.6), forca * CFrame.new(0, 5, 0))

	local mourao = frame * CFrame.new(-10, FLOOR, -14) * CFrame.Angles(0, math.rad(-30), 0)
	local lock = peca(m, "cadeadao", mourao, 1.75, "LockButton")
	corpo(m, Vector3.new(1.4, 4.6, 1.4), mourao * CFrame.new(0, 2.3, 0.6))

	-- lampião nas bordas (acende de noite)
	for i = 0, 4 do
		local a = math.rad(76 + i * 52)
		local at = frame * CFrame.new(math.sin(a) * (FENCE_R - 2), FLOOR, -math.cos(a) * (FENCE_R - 2)) * CFrame.Angles(0, -a, 0)
		peca(m, "lampiao", at, 1.5, "Lampiao")
		Kit.ellipsoid(m, Vector3.new(0.3, 0.5, 0.3), at * CFrame.new(-0.9, 3.35, -0.3), Color3.fromRGB(255, 176, 70), Enum.Material.Neon, nc({ CastShadow = false, Name = "Chama" }))
	end

	return {
		model = m,
		frame = frame,
		color = color,
		slots = slots,
		slotParts = slotParts,
		cups = cups,
		piggy = piggy,
		bag = bag,
		lockButton = lock,
		barrier = barrier,
		nameLabel = nameLabel,
		subLabel = subLabel,
		spawn = frame * CFrame.new(0, FLOOR + 3, -9) * CFrame.Angles(0, 0, 0),
		floorY = (frame * CFrame.new(0, FLOOR, 0)).Position.Y,
	}
end

------------------------------------------------------------------ níveis
-- Cada nível acrescenta uma camada à anterior. Quem passa na frente vê até onde a pessoa chegou:
--   2 CHITA      mastros de fita com varal de bandeirinha
--   3 AZULEJO    três bancos de azulejo pintado (o gato dorme num deles)
--   4 MADEIRA    vasos de ipê anão com cara
--   5 JUNINO     cordão de luz cruzando por cima e balões de gomo
--   6 BARROCO    colunas tortas douradas com videira e pintinho-anjo
--   7 PALÁCIO    o ovo de ouro coroado em cima do portão
local CHITA = { Color3.fromRGB(214, 52, 70), Color3.fromRGB(244, 190, 40), Color3.fromRGB(40, 120, 176), Color3.fromRGB(230, 110, 160), Color3.fromRGB(58, 150, 84) }

local function rim(frame: CFrame, deg: number, r: number, y: number): CFrame
	local a = math.rad(deg)
	return frame * CFrame.new(math.sin(a) * r, y, -math.cos(a) * r) * CFrame.Angles(0, -a, 0)
end

local CREAM = Color3.fromRGB(243, 238, 226)
local function bunting(m: Instance, a: Vector3, b: Vector3, sag: number, n: number, seed: number, bulbs: boolean)
	local last = a
	for k = 1, n do
		local t = k / n
		local p = a:Lerp(b, t) - Vector3.new(0, math.sin(t * math.pi) * sag, 0)
		Kit.tube(m, last, p, 0.07, Color3.fromRGB(230, 222, 200), Enum.Material.Fabric, nc({ CastShadow = false }))
		local mid = (last + p) / 2
		local c = CHITA[(k + seed) % #CHITA + 1]
		if bulbs then
			Kit.ellipsoid(m, Vector3.new(0.42, 0.55, 0.42), CFrame.new(mid - Vector3.new(0, 0.35, 0)), c:Lerp(Color3.new(1, 0.95, 0.8), 0.55), Enum.Material.Neon, nc({ CastShadow = false }))
		else
			-- bandeirinha com o corte em V de festa: duas metades
			local face = CFrame.lookAt(mid, p)
			for _, s in { -1, 1 } do
				Kit.wedge(m, Vector3.new(0.05, 0.42, 0.36), face * CFrame.new(0, -0.86, s * 0.18) * CFrame.Angles(0, if s > 0 then 0 else math.pi, 0) * CFrame.Angles(math.pi, 0, 0), c, Enum.Material.Fabric, nc({ CastShadow = false }))
				Kit.part(m, Vector3.new(0.05, 0.62, 0.36), face * CFrame.new(0, -0.35, s * 0.18), if (k + seed) % 2 == 0 then c else c:Lerp(CREAM, 0.12), Enum.Material.Fabric, nc({ CastShadow = false }))
			end
		end
		last = p
	end
end

function NestModel.level(info: Info, level: number)
	if info.model:GetAttribute("Nivel") == level then
		return
	end
	info.model:SetAttribute("Nivel", level)
	local old = info.model:FindFirstChild("Enfeite")
	if old then
		old:Destroy()
	end
	if level < 2 then
		return
	end
	local m = Instance.new("Model")
	m.Name = "Enfeite"
	local f = info.frame
	local posts: { Vector3 } = {}
	for i = 0, 7 do
		local at = rim(f, 32 + i * 42.3, FENCE_R - 0.7, FLOOR)
		peca(m, "nvmastro", at * CFrame.Angles(0, i * 0.8, 0), 1.3, "Mastro")
		table.insert(posts, (at * CFrame.new(0, 8.9, 0)).Position)
	end
	for i = 1, #posts - 1 do
		bunting(m, posts[i], posts[i + 1], 1.5, 8, i, false)
	end
	if level >= 3 then
		for _, d in { 118, 180, 242 } do
			local at = rim(f, d, 18.4, FLOOR)
			peca(m, "nvbanco", at, 1.25, "Banco")
			corpo(m, Vector3.new(6.6, 1.5, 1.9), at * CFrame.new(0, 0.75, 0))
		end
	end
	if level >= 4 then
		for _, d in { 58, 149, 211, 302 } do
			peca(m, "nvvaso", rim(f, d, 18.2, FLOOR), 1.7, "Vaso")
		end
	end
	if level >= 5 then
		for i, pair in { { 1, 5 }, { 2, 7 }, { 4, 8 } } do
			bunting(m, posts[pair[1]] + Vector3.new(0, 0.8, 0), posts[pair[2]] + Vector3.new(0, 0.8, 0), 2.2, 16, i, true)
		end
		for i, d in { 70, 180, 290 } do
			local b = peca(m, "nvbalao", rim(f, d, 15, FLOOR + 14 + i * 1.4) * CFrame.Angles(0, i, 0), 1.15, "Balao")
			b:SetAttribute("Bob", "balao")
		end
	end
	if level >= 6 then
		for _, sx in { -1, 1 } do
			local at = f * CFrame.new(sx * (GATE_HALF + 4.6), 0, -FENCE_R - 1.6)
			peca(m, "nvcoluna", at, 2, "Coluna")
			corpo(m, Vector3.new(2, 12, 2), at * CFrame.new(0, 6, 0))
		end
	end
	if level >= 7 then
		local coroa = peca(m, "nvcoroa", f * CFrame.new(0, 17.4, -FENCE_R - 0.2), 1.7, "Coroa")
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 206, 110)
		l.Range = 18
		l.Brightness = 1
		l.Parent = coroa
	end
	m.Parent = info.model
end

return NestModel

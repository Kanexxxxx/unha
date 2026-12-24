--!strict
-- A historinha de abertura, filmada DENTRO do mundo do jogo: nada de tela parada. A geladeira soluça de noite, cospe os
-- ovos, três racham na grama, o raro cruza o continente enquanto amanhece, e aí é a própria pessoa correndo para o
-- ninho com o gambá atrás. No fim a câmera pousa atrás de quem vai jogar.
-- Tudo sai de `set(t)`: qualquer instante pode ser fotografado, e pular é só mudar o relógio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Cascas = require(ReplicatedStorage.Shared.Cascas)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Animate = require(script.Parent.Parent.Controllers.Animate)
local Fx = require(script.Parent.Parent.Controllers.Fx)
local Vida = require(script.Parent.Parent.Controllers.Vida)
local Ui = require(script.Parent.Ui)

local Q = Formas.filme :: { [string]: string }
local V, CF = Vector3.new, CFrame.new
local WHITE = Color3.new(1, 1, 1)
local TINTA = Color3.fromHex("1d1713")
local PAPEL = Color3.fromHex("f6e9cc")

local Historia = {}

-- onde cada cena começa
Historia.A, Historia.B, Historia.C, Historia.D, Historia.E = 0, 8.2, 13.2, 18.4, 24.9
Historia.FIM = 30.4
Historia.PISO = 23 -- raio do piso do ninho
local B, C, D, E, FIM = Historia.B, Historia.C, Historia.D, Historia.E, Historia.FIM
Historia.VOLTA = FIM - 1.7 -- daqui em diante a câmera vai para trás de quem joga (é para cá que o PULAR salta)

export type Deixa = { t: number, n: string?, v: number?, f: (() -> ())? }
export type Fita = { set: (t: number) -> (CFrame, number, number, number), dura: number, deixas: { Deixa }, limpa: () -> () }
export type Pedido = {
	ninho: CFrame, -- centro do piso do ninho, -Z para o meio do quintal
	corpo: Model?, -- o boneco de quem está jogando (é copiado)
	gamba: Model?,
	volta: () -> CFrame, -- onde a câmera do jogo vai estar
}

------------------------------------------------------------------ curvas
local function fatia(t: number, a: number, b: number): number
	return math.clamp((t - a) / (b - a), 0, 1)
end
local function macio(x: number): number
	return x * x * (3 - 2 * x)
end
local function passa(x: number): number
	local u = x - 1
	return 1 + 2.7 * u * u * u + 1.7 * u * u
end
local function toco(t: number, em: number, dura: number): number
	local u = (t - em) / dura
	return if u < 0 or u > 1 then 0 else math.sin(u * math.pi) * (1 - u * 0.5)
end
local function mira(de: Vector3, para: Vector3, tomba: number?): CFrame
	return CFrame.lookAt(de, para) * CFrame.Angles(0, 0, math.rad(tomba or 0))
end

------------------------------------------------------------------ peças
type Peca = { p: BasePart, rel: CFrame, size: Vector3 }
type Boneco = { root: Instance, pecas: { Peca } }

local function quieta(p: BasePart)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
end

-- copia uma peça ou modelo; `origem` é o ponto que vira (0,0,0)
local function copia(src: Instance, pai: Instance, origem: CFrame, k: number): Boneco
	local c = src:Clone()
	local r: { Peca } = {}
	local inv = origem:Inverse()
	local function um(d: Instance)
		if d:IsA("BasePart") then
			quieta(d)
			local rel = inv * d.CFrame
			d.Size *= k
			table.insert(r, { p = d, rel = rel.Rotation + rel.Position * k, size = d.Size })
		end
	end
	um(c)
	for _, d in c:GetDescendants() do
		um(d)
	end
	c.Parent = pai
	return { root = c, pecas = r }
end
local function poe(b: Boneco, cf: CFrame, ex: number?, ey: number?)
	local x, y = ex or 1, ey or 1
	for _, e in b.pecas do
		e.p.Size = V(e.size.X * x, e.size.Y * y, e.size.Z * x)
		e.p.CFrame = cf * (e.rel.Rotation + V(e.rel.X * x, e.rel.Y * y, e.rel.Z * x))
	end
end
local FORA = CF(0, -900, 0)

-- ovo do mundo, em pé na origem, com as três rachaduras e as duas metades da casca
type Ovo = { inteiro: Boneco, racha: { Boneco }, topo: Boneco?, base: Boneco?, alto: number }
local function fazOvo(pai: Instance, id: string, alto: number): Ovo?
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local m = moldes and moldes:FindFirstChild("Ovo_" .. id)
	if not moldes or not m or not m:IsA("Model") then
		return nil
	end
	local pose, tam = m:GetBoundingBox()
	local chao = CF(pose.Position - V(0, tam.Y / 2, 0))
	local k = alto / tam.Y
	local o: Ovo = { inteiro = copia(m, pai, chao, k), racha = {}, topo = nil, base = nil, alto = alto }
	local cq = Cascas[id]
	local function solta(nome: string): Boneco?
		local s = moldes:FindFirstChild(nome)
		if not s or not s:IsA("BasePart") then
			return nil
		end
		local centro = s:GetAttribute("Center")
		local c = typeof(centro) == "Vector3" and centro or V(0, 1.6, 0)
		return copia(s, pai, s.CFrame.Rotation + (s.CFrame.Position - c), k)
	end
	for i = 1, 3 do
		local r = solta("racha" .. i)
		if r then
			local p = r.pecas[1].p
			p.Color = if i == 1 then Color3.fromRGB(60, 40, 34) else Color3.fromRGB(255, 226, 150)
			p.Material = if i == 1 then Enum.Material.SmoothPlastic else Enum.Material.Neon
			p.CastShadow = false
			table.insert(o.racha, r)
		end
	end
	for _, qual in { "topo", "base" } do
		local r = solta("casca_" .. qual)
		if r then
			local p = r.pecas[1].p
			local pintura = if cq then (cq :: any)[qual] else ""
			p.Color = if pintura ~= "" then WHITE elseif cq then cq.cor else PAPEL
			if p:IsA("MeshPart") then
				p.TextureID = pintura
			end
			(o :: any)[qual] = r
		end
	end
	return o
end
local function poeOvo(o: Ovo, cf: CFrame, s: number, racha: number, aberto: number?)
	local ex, ey = 2 - s, s
	local ab = aberto or -1
	poe(o.inteiro, if ab >= 0 then FORA else cf, ex, ey)
	for i, r in o.racha do
		poe(r, if ab < 0 and i == racha then cf else FORA, ex * 1.012, ey * 1.004)
	end
	if o.topo then
		-- a tampa sobe girando e cai para trás
		local u = math.max(0, ab)
		poe(o.topo, if ab >= 0 and ab < 1.5 then cf * CF(1.6 * u, 15 * u - 17 * u * u, 3.4 * u) * CFrame.Angles(u * 7, u * 3, u * 4) else FORA)
	end
	if o.base then
		poe(o.base, if ab >= 0 then cf * CFrame.Angles(0, 0, math.sin(ab * 11) * 0.16 * math.exp(-ab * 2.4)) else FORA)
	end
end

------------------------------------------------------------------ bichos
type Bicho = { b: any, m: Model, k: number }
local function fazBicho(pai: Instance, id: string, k: number): Bicho?
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild(id)
	if not src or not src:IsA("Model") then
		return nil
	end
	local m = src:Clone()
	m:ScaleTo(m:GetScale() * k)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			quieta(d)
		end
	end
	m:PivotTo(CF(0, 0, 0))
	m.Parent = pai
	local b = Vida.vitrine(m, id)
	return if b then { b = b, m = m, k = k } else nil
end
local function poeBicho(x: Bicho, cf: CFrame, t: number, dt: number, anda: boolean, manias: boolean)
	local core: BasePart = x.b.core
	local pivo = x.m:GetPivot()
	core.CFrame = cf * pivo:ToObjectSpace(core.CFrame)
	x.b.walking = anda
	Vida.posa(x.b, t, dt, manias)
end

------------------------------------------------------------------ gente
local function fazGente(pai: Instance, src: Model, nome: string): Model?
	local era = src.Archivable
	src.Archivable = true
	local m = src:Clone()
	src.Archivable = era
	if not m then
		return nil
	end
	m.Name = nome
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("ProximityPrompt") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			d.LocalTransparencyModifier = 0
		end
	end
	for a in m:GetAttributes() do
		if a ~= "Gamba" then
			m:SetAttribute(a, nil)
		end
	end
	local root = m:FindFirstChild("HumanoidRootPart")
	local hum = m:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not hum then
		m:Destroy()
		return nil
	end
	root.Anchored = true
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	hum.EvaluateStateMachine = false
	m.Parent = pai
	Animate.track(m)
	return m
end
local function andaGente(m: Model?, pe: Vector3, frente: Vector3, vel: number, gira: CFrame?)
	local root = m and m:FindFirstChild("HumanoidRootPart")
	local hum = m and m:FindFirstChildOfClass("Humanoid")
	if not m or not root or not root:IsA("BasePart") or not hum then
		return
	end
	local alto = hum.HipHeight + root.Size.Y / 2
	local em = pe + V(0, alto, 0)
	root.CFrame = CFrame.lookAt(em, em + frente) * (gira or CFrame.identity)
	root.AssemblyLinearVelocity = frente * vel
end

------------------------------------------------------------------ montar
function Historia.monta(host: GuiObject, pede: Pedido): Fita
	local set3 = Instance.new("Folder")
	set3.Name = "Historinha"
	set3.Parent = Workspace

	local raio = RaycastParams.new()
	raio.FilterType = Enum.RaycastFilterType.Include
	raio.FilterDescendantsInstances = { Workspace.Terrain }
	local piso = pede.ninho.Position
	local function chao(x: number, z: number): Vector3
		local h = Workspace:Raycast(V(x, 400, z), V(0, -600, 0), raio)
		local y = if h then h.Position.Y else 1
		if (V(x, 0, z) - V(piso.X, 0, piso.Z)).Magnitude < Historia.PISO then
			y = math.max(y, piso.Y)
		end
		return V(x, y, z)
	end

	------------------------------------------------ a geladeira de mentira (a de verdade some só aqui, só nesta tela)
	local quintal = Workspace:FindFirstChild("Quintal")
	local choca = quintal and quintal:FindFirstChild("Chocadeira")
	local gel: Boneco? = nil
	local bico = V(0, 54, -11)
	local escondidas: { [Instance]: any } = {}
	local luz: { Light } = {}
	local brilhoDe: { number } = {}
	if choca then
		local g = copia(choca, set3, CF(), 1)
		gel = g
		for _, d in g.root:GetDescendants() do
			if d:IsA("Light") then
				table.insert(luz, d)
				table.insert(brilhoDe, d.Brightness)
			elseif d.Name == "Muzzle" and d:IsA("BasePart") then
				bico = d.Position
			end
		end
		for _, d in choca:GetDescendants() do
			if d:IsA("BasePart") then
				escondidas[d] = true
				d.LocalTransparencyModifier = 1
			elseif d:IsA("Light") or d:IsA("ParticleEmitter") then
				if (d :: any).Enabled then
					escondidas[d] = true;
					(d :: any).Enabled = false
				end
			end
		end
	end

	------------------------------------------------ elenco
	local cuspidos: { Ovo } = {}
	local CUSPE = { "comum", "raro", "epico", "comum", "raro", "melancia", "epico" }
	for i, id in CUSPE do
		local o = fazOvo(set3, id, 4.4)
		if o then
			cuspidos[i] = o
		end
	end
	-- os três da grama: de frente para a barriga acesa da geladeira
	local dirB = V(math.cos(math.rad(263)), 0, math.sin(math.rad(263)))
	local ladoB = V(-dirB.Z, 0, dirB.X)
	local NASCE = {
		{ ovo = "comum", bicho = "coxinha", lado = -6.4, frente = 1.4, cai = B + 0.12, abre = B + 1.75 },
		{ ovo = "epico", bicho = "capivara", lado = 0, frente = 0, cai = B + 0.4, abre = B + 2.2 },
		{ ovo = "raro", bicho = "orelhao", lado = 6.2, frente = 2, cai = B + 0.7, abre = B + 2.7 },
	}
	local ninhada: { { o: Ovo?, x: Bicho?, luz: PointLight, host: Part, em: Vector3, d: any } } = {}
	for _, d in NASCE do
		local em = dirB * (50 + d.frente) + ladoB * d.lado
		local h = Instance.new("Part")
		h.Size = Vector3.one
		h.Transparency = 1
		quieta(h)
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 214, 140)
		l.Range = 20
		l.Brightness = 0
		l.Parent = h
		h.Parent = set3
		em = chao(em.X, em.Z)
		h.CFrame = CF(em + V(0, 7, 0) + dirB * 8)
		table.insert(ninhada, { o = fazOvo(set3, d.ovo, 4.2), x = fazBicho(set3, d.bicho, 1), luz = l, host = h, em = em, d = d })
	end
	-- o raro
	local cometa = fazOvo(set3, "lendario", 6)
	local puxa = Instance.new("Part")
	puxa.Size = Vector3.one
	puxa.Transparency = 1
	quieta(puxa)
	puxa.Parent = set3
	local rastros: { Trail } = {}
	for i, w in { 2.6, 1 } do
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position = V(0, w, 0), V(0, -w, 0)
		a0.Parent, a1.Parent = puxa, puxa
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.Color = if i == 1 then ColorSequence.new(Color3.fromRGB(255, 196, 70), Color3.fromRGB(226, 74, 40)) else ColorSequence.new(WHITE, Color3.fromRGB(255, 226, 130))
		tr.Transparency = if i == 1 then NumberSequence.new(0.35, 1) else NumberSequence.new(0.05, 1)
		tr.Lifetime = if i == 1 then 1.1 else 0.6
		tr.LightEmission = 0.8
		tr.FaceCamera = true
		tr.WidthScale = NumberSequence.new(1, 0)
		tr.Enabled = false
		tr.Parent = puxa
		table.insert(rastros, tr)
	end
	local facho = Instance.new("PointLight")
	facho.Color = Color3.fromRGB(255, 206, 110)
	facho.Range, facho.Brightness = 46, 0
	facho.Parent = puxa

	-- quem joga, o gambá e o ovo da corrida
	local eu = if pede.corpo then fazGente(set3, pede.corpo, "Ator") else nil
	local ladrao = if pede.gamba then fazGente(set3, pede.gamba, "Ladrao") else nil
	local levado = fazOvo(set3, "epico", 3)
	local pof: BillboardGui = Ui.new("BillboardGui", { Name = "Pof", Size = UDim2.fromScale(11, 11), AlwaysOnTop = true, LightInfluence = 0, Enabled = false, Parent = puxa })
	local pofImg: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Q.pof, Parent = pof })
	-- a torcida do ninho, no fim
	local torcida: { Bicho } = {}
	for _, id in { "coxinha", "capivara", "orelhao", "tucano", "galinha" } do
		local x = fazBicho(set3, id, 1)
		if x then
			table.insert(torcida, x)
		end
	end

	------------------------------------------------ papel: os versos e o nome do jogo
	local tira: Frame = Ui.new("Frame", { Name = "Tira", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromScale(0.64, 0.23), BackgroundColor3 = PAPEL, BorderSizePixel = 0, ZIndex = 5, Parent = host })
	Ui.new("UISizeConstraint", { MaxSize = Vector2.new(820, 150), Parent = tira })
	Ui.gradient(tira, Color3.fromHex("fff6de"), Color3.fromHex("ead6ab"), 90)
	for i, y in { 0.055, 0.945 } do
		Ui.new("Frame", { Name = "Fio" .. i, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, y), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = TINTA, BorderSizePixel = 0, ZIndex = 6, Parent = tira })
	end
	local gravura: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.09, 0.42), Size = UDim2.fromScale(0.2, 1.36), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ZIndex = 8, Parent = tira })
	local linhas: { TextLabel } = {}
	for i = 1, 2 do
		linhas[i] = Ui.label(tira, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.19, 0.31 + (i - 1) * 0.38), Size = UDim2.fromScale(0.78, 0.36), Font = Ui.Display, TextScaled = true, TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = TINTA, ZIndex = 7, Text = "" })
	end
	local VERSOS = {
		{ t = 0.5, ate = 4.0, g = "geladeira", "A geladeira da Dona Chica", "morreu de velha no quintal." },
		{ t = 4.15, ate = 8.1, g = "cara2", "Um dia deu três soluços", "e botou ovo. Coisa normal." },
		{ t = B + 0.35, ate = C - 0.15, g = "bicho1", "De cada ovo sai um bicho", "que ninguém sabe explicar." },
		{ t = C + 0.3, ate = D - 0.2, g = "estrela", "Os mais raros caem longe:", "você vai ter que buscar." },
		{ t = D + 0.25, ate = D + 3.25, g = "gamba1", "Leve o ovo pro seu ninho", "antes que alguém passe a mão." },
		{ t = D + 3.4, ate = E - 0.1, g = "luva", "Se o gambá for mais esperto,", "a luva é a solução." },
	}
	-- o nome vem impresso numa folha de cordel: tinta preta direto no mundo sumia em cima das árvores
	local folha: CanvasGroup = Ui.new("CanvasGroup", { Name = "Titulo", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 9, Visible = false, Parent = host })
	Ui.new("UIAspectRatioConstraint", { AspectRatio = 2.05, Parent = folha })
	Ui.gradient(folha, Color3.fromHex("f7d98c"), Color3.fromHex("ecb95c"), 90)
	for i, m in { { 0.025, 5 }, { 0.045, 1.6 } } do
		local q: Frame = Ui.new("Frame", { Name = "Moldura" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1 - m[1], 1 - 2.05 * m[1]), BackgroundTransparency = 1, ZIndex = 9 + i, Parent = folha })
		Ui.stroke(q, TINTA, m[2])
	end
	Ui.new("ImageLabel", { Name = "Nome", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.9, 0.86), BackgroundTransparency = 1, Image = Q.titulo, ScaleType = Enum.ScaleType.Fit, ZIndex = 12, Parent = folha })
	local clarao: Frame = Ui.new("Frame", { Name = "Clarao", Size = UDim2.fromScale(1, 1), BackgroundColor3 = PAPEL, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4, Parent = host })
	local breu: Frame = Ui.new("Frame", { Name = "Breu", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(12, 10, 20), BorderSizePixel = 0, ZIndex = 3, Parent = host })

	local function papeis(t: number)
		local v: any = nil
		for _, x in VERSOS do
			if t >= x.t and t < x.ate then
				v = x
			end
		end
		tira.Visible = v ~= nil
		if v then
			local entra, sai = passa(fatia(t, v.t, v.t + 0.35)), fatia(t, v.ate - 0.22, v.ate)
			tira.Position = UDim2.new(0.5, 0, 1.3 - 0.325 * entra + 0.4 * sai * sai, 0)
			tira.Rotation = -0.9 + (1 - entra) * 4
			gravura.Image = Q[v.g]
			gravura.Rotation = -6 + 5 * math.sin(t * 4.2)
			for i, l in linhas do
				local s: string = v[i]
				l.Text = s
				l.MaxVisibleGraphemes = math.floor(fatia(t, v.t + 0.2 + (i - 1) * 0.75, v.t + 0.95 + (i - 1) * 0.75) * (utf8.len(s) :: number) + 0.5)
			end
		end
		local k = fatia(t, E + 0.75, E + 0.89)
		local vai = fatia(t, Historia.VOLTA - 0.1, Historia.VOLTA + 0.4)
		folha.Visible = k > 0 and vai < 1
		if folha.Visible then
			local h = 0.56 * (1.9 - 0.9 * k) * (1 + 0.035 * toco(t, E + 0.89, 0.32)) * (1 - 0.2 * vai * vai)
			folha.Size = UDim2.fromScale(1, h)
			folha.Position = UDim2.fromScale(0.5, 0.35 - 1.1 * vai * vai)
			folha.Rotation = -2.5 + (1 - k) * -9 + 0.5 * math.sin(t * 2.2)
			folha.GroupTransparency = 1 - k
		end
		clarao.BackgroundTransparency = 1 - math.max(toco(t, D - 0.2, 0.42) * 0.9, 0)
		breu.BackgroundTransparency = fatia(t, 0.1, 1.1)
	end

	------------------------------------------------ as cinco cenas
	local ninho = pede.ninho
	local function nin(x: number, y: number, z: number): Vector3
		return ninho * V(x, y, z)
	end
	local paraNinho = ninho.LookVector * -1
	local dirC = Continente.SPRING
	dirC = V(dirC.X, 0, dirC.Z).Unit
	local pouso = chao(dirC.X * 560, dirC.Z * 560)
	local sai = bico
	local function rota(q: number): Vector3
		local p = sai:Lerp(pouso, q)
		return V(p.X, sai.Y + (pouso.Y - sai.Y) * q + 4 * 92 * q * (1 - q), p.Z)
	end
	local ultimo = 0
	local function dentro(t: number, a: number, b: number): boolean
		return t >= a and t < b
	end

	local function set(t: number): (CFrame, number, number, number)
		local dt = math.clamp(t - ultimo, 1 / 240, 1 / 12)
		ultimo = t
		papeis(t)
		local cam, fov, hora = CF(0, 30, -80), 60, 22.6
		------------------------------ soluço e cuspe
		local sol, tranco = 0, 0
		for i, h in { 4.3, 4.95, 5.6 } do
			sol += toco(t, h, 0.46) * (0.7 + 0.25 * i)
		end
		for i = 1, 7 do
			tranco += toco(t, 6.1 + i * 0.25, 0.22)
		end
		if gel then
			local pulo = 1.6 * sol * math.abs(math.sin(t * 26))
			poe(gel, CF(0, pulo * 0.35, tranco * 0.9) * CFrame.Angles(math.rad(-2.2 * tranco), 0, math.rad(math.sin(t * 34) * sol * 1.7)), 1 + 0.07 * sol - 0.03 * tranco, 1 - 0.075 * sol + 0.05 * tranco)
			for i, l in luz do
				local vela = 0.86 + 0.14 * math.sin(t * 7.3 + i) * math.sin(t * 2.9)
				l.Brightness = brilhoDe[i] * (vela + 1.5 * sol + tranco)
			end
		end
		for i, o in cuspidos do
			local u = t - (6.1 + i * 0.25)
			if u < 0 or u > 3 or t >= B then
				poeOvo(o, FORA, 1, 0)
				continue
			end
			local az = math.rad(({ -34, 28, -12, 44, -52, 14, -17 })[i])
			local vel = V(math.sin(az) * 26, 17 + 5 * (i % 3), -math.cos(az) * 26)
			local g = 34
			if i == 7 then -- o último vem na lente
				vel, g = V(-8, -2, -56), 30
			end
			poeOvo(o, CF(bico + vel * u + V(0, -g / 2 * u * u, 0)) * CFrame.Angles(u * 5, u * 3, i), 1, 0)
		end

		------------------------------ A: noite no quintal
		if t < B then
			local u = macio(fatia(t, 0, 6))
			local perto = macio(fatia(t, 5.8, 7.6))
			local de = V(-9, 5.5, -90):Lerp(V(-13, 12, -60), u):Lerp(V(12, 15, -74), perto)
			local para = V(0, 20, -6):Lerp(V(0, 24, -8), u):Lerp(V(-2, 43, -10), perto)
			cam, fov = mira(de, para, 0), 52
			hora = 22.2 + t * 0.06
		end

		------------------------------ B: três ovos na grama
		for i, n in ninhada do
			local d = n.d
			local o, x = n.o, n.x
			local viva = dentro(t, B, C)
			local u = t - d.cai
			local ab = t - d.abre
			if o then
				if not viva or u < -0.4 then
					poeOvo(o, FORA, 1, 0)
				else
					local y, s, rot = 0, 1, 0
					if u < 0 then
						y, rot = 60 * u * u - 75 * u, u * 6
					else
						local q = { 0.42, 0.24, 0.12 }
						local v, r = u, 1
						while r <= 3 and v > q[r] do
							v -= q[r]
							r += 1
						end
						if r <= 3 then
							y = 4 * (({ 2.6, 0.9, 0.2 })[r]) * (v / q[r]) * (1 - v / q[r])
						end
						s = 1 - 0.2 * math.exp(-v * 14) / r
						rot = 0.2 * math.sin(u * 11) * math.exp(-u * 2)
					end
					local falta = d.abre - t
					local treme = if u > 0.8 then math.clamp(1 - falta / 0.9, 0, 1) else 0
					-- a pausa antes de abrir: tudo para
					if falta < 0.16 then
						treme = 0
						s = 0.94
					end
					local racha = if falta < 0.3 then 3 elseif falta < 0.6 then 2 elseif falta < 0.9 then 1 else 0
					poeOvo(o, CF(n.em + V(0, y, 0)) * CFrame.Angles(0, i * 1.3, rot + math.sin(t * 52) * 0.1 * treme), s, racha, if ab >= 0 then ab else nil)
				end
			end
			n.luz.Brightness = if viva then 0.25 + 0.9 * math.clamp(1 - math.abs(ab) / 0.4, 0, 1) + (if ab > 0 then 0.35 else 0) else 0
			if x then
				if viva and ab >= 0 then
					local v = math.min(1, ab / 0.62)
					local alvo = n.em + dirB * 4.6
					local p = n.em:Lerp(alvo, v) + V(0, 1.4 * (1 - v) + 13 * v * (1 - v), 0)
					local olha = CFrame.lookAt(Vector3.zero, dirB + ladoB * (-d.lado * 0.05))
					-- todo mundo vira para ver o raro passar
					local vira = macio(fatia(t, C - 0.75, C - 0.4)) * math.pi * 0.85
					poeBicho(x, CF(chao(p.X, p.Z)) * CF(0, p.Y - n.em.Y, 0) * olha * CFrame.Angles(0, vira + (1 - v) * 6, 0), t, dt, false, v >= 1)
					if ab < 0.7 then
						x.b.sq = 0.3 * (1 - v)
					end
				else
					x.m:PivotTo(FORA)
				end
			end
		end
		if dentro(t, B, C) then
			local u = fatia(t, B, C)
			local de = dirB * (69 - 3.5 * macio(u)) + ladoB * (5 - 5 * u)
			local g = chao(de.X, de.Z)
			local ergue = macio(fatia(t, C - 0.8, C))
			local centro = ninhada[2].em
			cam = mira(g + V(0, 3.2 + 1.2 * u, 0), centro + V(0, 0.4 + 18 * ergue, 0), -1.5)
			fov, hora = 54, 22.9
		end

		------------------------------ C: o raro atravessa o mundo e amanhece
		local q = fatia(t, C - 0.62, D - 0.35)
		local voa = t > C - 0.62 and t < D
		for _, tr in rastros do
			tr.Enabled = voa and q < 1
		end
		if cometa then
			if voa and q < 1 then
				local p = rota(q)
				local f = rota(math.min(1, q + 0.01)) - p
				local cf = CFrame.lookAt(p, p + f)
				puxa.CFrame = cf
				facho.Brightness = 3
				poeOvo(cometa, cf * CFrame.Angles(t * 7, 0, 0) * CF(0, -3, 0), 1, 0)
			else
				facho.Brightness = 0
				poeOvo(cometa, FORA, 1, 0)
			end
		end
		if dentro(t, C, D) then
			local u = fatia(t, C, D)
			local p = rota(q)
			local f = rota(math.min(1, q + 0.02)) - rota(math.max(0, q - 0.02))
			local plano = V(f.X, 0, f.Z).Unit
			local lado = V(-plano.Z, 0, plano.X)
			local longe = 26 + 20 * macio(fatia(u, 0.6, 1))
			local de = p - plano * longe + V(0, 9 + 16 * u, 0) + lado * (13 * math.cos(u * 2.6))
			-- quase no chão a câmera para de descer: fica vendo o clarão lá embaixo
			de = V(de.X, math.max(de.Y, chao(de.X, de.Z).Y + 36), de.Z)
			cam = mira(de, p + plano * 14 + V(0, -4, 0), 7 * math.cos(u * 2.6))
			fov = 66
			hora = 4.7 + 2.3 * fatia(t, C, D - 0.4)
		end

		------------------------------ D: corre para o ninho
		local corre = dentro(t, D, FIM)
		local SOCO = D + 4.55
		if corre then
			local u = t - D
			local z = -78 + 17.5 * math.min(u, 4.05)
			local parou = u > 4.05
			local pe = nin(math.sin(u * 1.7) * 1.2, 0, z)
			pe = chao(pe.X, pe.Z)
			local vira = macio(fatia(t, D + 4.12, D + 4.34)) * math.pi
			andaGente(eu, pe, (CFrame.Angles(0, vira, 0) * paraNinho).Unit, if parou then 0 else 17.5)
			if eu then
				eu:SetAttribute("Carrying", if u < 3.98 then "egg" else nil)
			end
			-- o ovo: em cima da cabeça; depois faz o arco até a palha
			if levado then
				local cabeca = pe + V(0, 4.9, 0)
				local v = fatia(t, D + 4.0, D + 4.75)
				local alvo = nin(12.9, 0.5, -2.9) -- a segunda vaga
				if v <= 0 then
					poeOvo(levado, CF(cabeca + V(0, math.abs(math.sin(t * 11)) * 0.25, 0)) * CFrame.Angles(0, 0, math.sin(t * 11) * 0.1), 1, 0)
				else
					local p = cabeca:Lerp(alvo, v) + V(0, 22 * v * (1 - v), 0)
					poeOvo(levado, CF(p) * CFrame.Angles(v * 6.28 * (1 - 0), 0, 0), 1 - 0.18 * toco(t, D + 4.75, 0.3), 0)
				end
			end
			-- o gambá: na ponta do pé, depois dispara; leva a luva e some no céu
			if ladrao then
				local gz = -100 + 17.5 * u + 10 * macio(fatia(u, 1.6, 4.3))
				gz = math.min(gz, z - 3.4)
				local base = nin(2.6 * math.sin(u * 2.3), 0, gz)
				base = chao(base.X, base.Z)
				local w = t - SOCO
				if w < 0 then
					local salto = fatia(t, SOCO - 0.36, SOCO)
					andaGente(ladrao, base + V(0, 3.2 * math.sin(salto * math.pi * 0.62), 0), paraNinho, 21)
				elseif w < 2.2 then
					w = math.max(0, w - 0.13) -- a pancada segura um instante antes de mandar longe
					local p = base + V(0, 2.9, 0) - paraNinho * (40 * w) + V(0, 72 * w - 14 * w * w, 0)
					andaGente(ladrao, p, paraNinho, 0, CFrame.Angles(w * 15, 0, w * 4))
				else
					andaGente(ladrao, FORA.Position, paraNinho, 0)
				end
			end
			local w = t - SOCO
			pof.Enabled = w >= 0 and w < 0.75
			if pof.Enabled then
				puxa.CFrame = CF(pe - paraNinho * 3 + V(0, 4.4, 0))
				local k = passa(fatia(w, 0, 0.13)) * (1 - macio(fatia(w, 0.52, 0.75)))
				pofImg.Size = UDim2.fromScale(k, k)
				pofImg.Rotation = -8 + 9 * math.sin(w * 34) * math.exp(-w * 6)
			end
			hora = 8.2
			-- a câmera vai na frente, de costas para o ninho: dá para ver a pessoa, o gambá e a geladeira
			-- (passa pelo meio do portão, junto com a pessoa)
			local seg = nin(-9 + 7 * macio(fatia(u, 1.1, 2)) - 4 * macio(fatia(u, 2.7, 3.9)), 0, z + 15)
			local g = chao(seg.X, seg.Z)
			local a = mira(V(seg.X, math.max(g.Y, ninho.Y) + 5.2, seg.Z), pe + V(0, 1.4, 0) - paraNinho * 3, 1.5)
			local b = mira(nin(-14, 5.6, -5), nin(0, 2.6, -9), -2)
			-- depois do soco ela acompanha quem voou
			b = b:Lerp(mira(nin(-14, 4.4, -4), nin(4, 21, -34), 3), macio(fatia(t, SOCO + 0.16, SOCO + 0.8)))
			b = b:Lerp(mira(nin(-13, 6.5, 2), nin(5, 3.6, -8), 0), macio(fatia(t, SOCO + 1.05, SOCO + 1.7)))
			cam = a:Lerp(b, macio(fatia(t, D + 3.75, D + 4.35)))
			fov = 58 - 7 * toco(t, SOCO - 0.02, 0.5)
		else
			pof.Enabled = false
			andaGente(eu, FORA.Position, V(0, 0, -1), 0)
			andaGente(ladrao, FORA.Position, V(0, 0, -1), 0)
			if levado then
				poeOvo(levado, FORA, 1, 0)
			end
		end

		------------------------------ E: sobe, carimba o nome e entrega o jogo
		for i, x in torcida do
			local v = t - (E + 0.5 + i * 0.13)
			if t >= E - 0.2 and v > 0 then
				local ang = math.rad(-64 + (i - 1) * 32)
				local em = nin(math.sin(ang) * 12.5, 1, -math.cos(ang) * 12.5 + 4)
				em = V(em.X, ninho.Y + 0.9, em.Z)
				local s = passa(fatia(v, 0, 0.35))
				local pulo = math.abs(math.sin(t * 6.4 + i * 1.3)) * 2.1 * (1 - fatia(t, Historia.VOLTA, FIM))
				poeBicho(x, CF(em + V(0, pulo + (1 - s) * -5, 0)) * ninho.Rotation * CFrame.Angles(0, math.sin(t * 3 + i) * 0.4, 0), t, dt, false, false)
			else
				x.m:PivotTo(FORA)
			end
		end
		if t >= E then
			local u = macio(fatia(t, E, E + 1.7))
			local de = cam
			local alto = CFrame.lookAt(nin(-5, 21, 32), nin(0, 15.5, -60))
			local giro = CFrame.lookAt(nin(0, 23.5, 35), nin(0, 17, -66))
			cam = de:Lerp(alto:Lerp(giro, fatia(t, E + 1.7, Historia.VOLTA)), u)
			fov = 58 + 6 * u
			hora = 8.2 + 0.25 * (t - E)
			local w = macio(fatia(t, Historia.VOLTA, FIM - 0.05))
			if w > 0 then
				-- passa por cima do quintal em vez de cortar reto por dentro das coisas
				local fim = pede.volta()
				local m = cam:Lerp(fim, w)
				cam = m + V(0, 16 * math.sin(w * math.pi), 0)
				fov += (70 - fov) * w
			end
		end
		return cam, fov, hora, fatia(t, Historia.VOLTA, FIM)
	end

	------------------------------------------------ sons e estouros, cada um uma vez
	local deixas: { Deixa } = {}
	local function em(t: number, n: string?, v: number?, f: (() -> ())?)
		table.insert(deixas, { t = t, n = n, v = v, f = f })
	end
	for _, x in VERSOS do
		em(x.t, "fi_papel", 0.32)
	end
	for i, h in { 4.3, 4.95, 5.6 } do
		em(h, "fi_soluco", 0.62 + i * 0.1, function()
			Fx.puff(V(10, 2, -9), 6)
		end)
	end
	em(6.1, "fi_porta", 0.7)
	for i = 1, 7 do
		em(6.1 + i * 0.25, "fi_ovo", 0.6, function()
			Fx.puff(bico, 7)
		end)
	end
	for _, n in ninhada do
		em(n.d.cai, "ov_quica", 0.8)
		em(n.d.abre - 0.9, "ov_racha1", 0.6)
		em(n.d.abre - 0.3, "ov_racha2", 0.7)
		em(n.d.abre, "fi_racha", 0.75, function()
			Fx.shapes(n.em + V(0, 3, 0), "pena", Color3.fromRGB(255, 236, 190), 10)
			Fx.puff(n.em, 6)
		end)
	end
	em(C - 0.62, "fi_longe", 0.9)
	em(D - 0.35, "fi_pof", 0.4, function()
		Fx.boom(pouso, Color3.fromRGB(255, 206, 110))
	end)
	em(D + 0.2, "fi_corre", 0.45)
	em(D + 4.0, "fi_ovo", 0.7, function()
		if eu then
			Animate.toss(eu)
		end
	end)
	em(D + 4.38, nil, nil, function()
		if eu then
			Animate.punch(eu, true)
		end
	end)
	em(D + 4.55, "fi_pof", 0.95)
	em(D + 4.95, "torcida", 0.5, function()
		if eu then
			Animate.cheer(eu)
		end
	end)
	em(E + 0.89, "fi_carimbo", 1)
	table.sort(deixas, function(a: Deixa, b: Deixa): boolean
		return a.t < b.t
	end)

	return {
		set = set,
		dura = FIM,
		deixas = deixas,
		limpa = function()
			for d in escondidas do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = 0
				else
					(d :: any).Enabled = true
				end
			end
			for _, x in torcida do
				Vida.solta(x.b)
			end
			for _, n in ninhada do
				if n.x then
					Vida.solta(n.x.b)
				end
			end
			set3:Destroy()
		end,
	}
end

return Historia

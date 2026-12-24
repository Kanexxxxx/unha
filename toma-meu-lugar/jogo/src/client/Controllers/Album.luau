--!strict
-- O álbum da Dona Chica: um livro de couro com uma página dupla para cada lugar do mundo.
-- Quem você já chocou é uma figurinha com o bicho VIVO saindo da moldura, no cenário dele. Quem falta é a
-- marca de "cole aqui", com a sombra dele. Bicho novo é colado na sua frente. Página completa rende para sempre.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Config = require(ReplicatedStorage.Shared.Config)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Paginas = require(ReplicatedStorage.Shared.Paginas)
local Retratos = require(ReplicatedStorage.Shared.Retratos)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Vitrine = require(script.Parent.Parent.Lib.Vitrine)
local Ficha = require(script.Parent.Ficha)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)

local C = Config.Colors
local ORDER = Config.RarityOrder
local Album = {}

local LIVRO = Vector2.new(872, 436)
local PG = Vector2.new(834, 391) -- a página dupla (pintada em 1024 x 480)
local K = PG.X / 1024
-- canto da figurinha por raridade: selo, azulejo, chita, talha, resplendor
local CANTO: { [string]: number } = { comum = 0.02, raro = 0.12, epico = 1, lendario = 0.28, mitico = 1 }
local MOLDURA: { [string]: string } = { comum = Arte.mo_comum, raro = Arte.mo_raro, epico = Arte.mo_epico, lendario = Arte.mo_lendario, mitico = Arte.mo_mitico }
-- onde as figurinhas caem numa página simples (centro x, centro y, tamanho), conforme quantas são
local LUGAR: { { { number } } } = {
	{ { 256, 262, 300 } },
	{ { 140, 256, 220 }, { 372, 280, 220 } },
	{ { 126, 178, 172 }, { 386, 184, 172 }, { 256, 350, 172 } },
	{ { 142, 178, 182 }, { 366, 184, 182 }, { 138, 344, 182 }, { 370, 340, 182 } },
	{ { 92, 180, 158 }, { 256, 176, 158 }, { 420, 180, 158 }, { 166, 338, 168 }, { 348, 340, 168 } },
}

local panel: Ui.Panel
local livro: Frame
local esquerda: ImageLabel
local direita: ImageLabel
local cola: Frame -- onde moram as figurinhas da página aberta
local rodape: TextLabel
local faixa: Frame
local marcas: { { root: Frame, conta: TextLabel, icone: ImageLabel, selo: Frame } } = {}
local pagina = 1
local virando = false
local vez = 0 -- cada página aberta tem um número: figurinha atrasada de outra página não é colada
local vistos: { [string]: boolean }? = nil -- quem já foi visto no álbum (os outros ganham "NOVA!")
local brilhos: { UIGradient } = {}
local brilhando = false
type Figura = { id: string, nome: TextLabel, conta: TextLabel, com: Frame }
local figuras: { Figura } = {}

local function folha(l: ImageLabel, i: number, lado: number)
	l.Image = (Arte :: any)["pg_" .. Paginas.List[i].id]
	l.ImageRectOffset = Vector2.new(lado * 512, 0)
	l.ImageRectSize = Vector2.new(512, 480)
end

-- de onde ele vem, sem entregar conta nenhuma: quanto mais raro, menos o álbum conta
local function pista(def: Trecos.TrecoDef): string
	if def.rarity == "mitico" then
		return "dizem que existe"
	elseif def.rarity == "lendario" then
		return "pouca gente viu"
	end
	local melhor, peso = "", 0
	for _, o in Ovos.List do
		for _, q in o.pool do
			if q.id == def.id and q.w > peso then
				melhor, peso = o.name, q.w
			end
		end
	end
	return melhor
end

local function textos()
	local v = State.profile
	if not v then
		return
	end
	for _, f in figuras do
		local def = Trecos.get(f.id) :: Trecos.TrecoDef
		local n = v.album[f.id] or 0
		local pet = v.pets[f.id]
		f.nome.Text = if n < 1 then "?" elseif pet and pet.nome ~= "" then pet.nome else def.name
		f.conta.Text = if n < 1 then pista(def) else `chocou ×{n}`
		f.com.Visible = n > 0 and v.mate == f.id
	end
	local pg = Paginas.List[pagina]
	local tem, todos = Paginas.tem(pg, v.album), #pg.bichos
	local feita = v.paginas ~= nil and v.paginas[pg.id] == true
	rodape.Text = if feita then "PÁGINA COMPLETA  ·  seu ninho rende +5% para sempre" elseif tem == todos then "FECHOU A PÁGINA!  ·  a Dona Chica está contando suas fichas" else `{tem} de {todos}  ·  complete e ganhe {Paginas.fichas(pg)} fichas e +5% no ninho para sempre`
	faixa.BackgroundColor3 = if feita then C.Egg else C.Cream
	for i, m in marcas do
		local p = Paginas.List[i]
		local t = Paginas.tem(p, v.album)
		m.conta.Text = `{t}/{#p.bichos}`
		m.selo.Visible = v.paginas ~= nil and v.paginas[p.id] == true
		m.icone.ImageTransparency = if t == 0 then 0.45 else 0
		Ui.tween(m.root, Ui.FAST, { Position = UDim2.fromOffset(m.root.Position.X.Offset, if i == pagina then -34 else -24) })
	end
end

------------------------------------------------------------------ uma figurinha
local function figura(id: string, cx: number, cy: number, tam: number, ordem: number): Figura
	local def = Trecos.get(id) :: Trecos.TrecoDef
	local v = State.profile
	local tenho = v ~= nil and (v.album[id] or 0) > 0
	local nova = tenho and vistos ~= nil and not vistos[id]
	local rank = ORDER[def.rarity] or 1
	local cor = (Config.RarityColor :: any)[def.rarity] :: Color3
	local T = tam * K
	local giro = ({ -2.6, 1.8, -1.2, 2.4, 0.8 })[(ordem * 3 + #id) % 5 + 1]
	local raiz: Frame = Ui.new("Frame", { Name = id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx * K, cy * K), Size = UDim2.fromOffset(T, T), BackgroundTransparency = 1, Rotation = giro, ZIndex = 20, Parent = cola })
	local furo = T * 0.68 -- o vazado da moldura, com uma sobra que ela tampa
	local ini = (T - furo) / 2
	if tenho then
		local jan = Vitrine.janela(raiz, id, UDim2.fromOffset(furo, furo), UDim2.fromOffset(ini, ini), 21, CANTO[def.rarity], if rank >= 4 then 372 else 320, {
			aura = if rank >= 4 then nil else "", folga = if rank >= 4 then 1.42 else 1.02, gira = 0.4,
			props = { ZIndex = 25, Size = UDim2.fromScale(if rank >= 4 then 1.62 else 1.16, if rank >= 4 then 1.62 else 1.16) },
		})
		if rank >= 3 then -- figurinha brilhante: o reflexo passa por cima do cenário
			local luz: Frame = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = if rank == 5 then Color3.fromRGB(255, 190, 210) else C.White, BorderSizePixel = 0, ZIndex = 22, Parent = jan.raiz })
			Ui.new("UICorner", { CornerRadius = UDim.new(math.min(0.5, CANTO[def.rarity]), 0), Parent = luz })
			local g: UIGradient = Ui.new("UIGradient", { Rotation = 28, Offset = Vector2.new(-1, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.48, 0.35), NumberSequenceKeypoint.new(0.53, 0.6), NumberSequenceKeypoint.new(0.57, 0.3), NumberSequenceKeypoint.new(0.64, 1), NumberSequenceKeypoint.new(1, 1) }), Parent = luz })
			table.insert(brilhos, g)
		end
	else
		-- o lugar vazio: papel escuro com a sombra de quem falta
		local vago: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(ini, ini), Size = UDim2.fromOffset(furo, furo), BackgroundColor3 = cor:Lerp(C.Ink, 0.78), BackgroundTransparency = 0.12, BorderSizePixel = 0, ZIndex = 21, Parent = raiz })
		Ui.new("UICorner", { CornerRadius = UDim.new(math.min(0.5, CANTO[def.rarity]), 0), Parent = vago })
		local s: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.8, 0.8), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.35, ZIndex = 22, Parent = vago })
		Retratos.poe(s, id)
		local q = Ui.label(vago, { Size = UDim2.fromScale(1, 1), Text = "?", Font = Ui.Display, TextSize = math.floor(T * 0.3), TextColor3 = cor:Lerp(C.White, 0.35), TextTransparency = 0.15, ZIndex = 23 })
		Ui.textStroke(q, C.Ink, 2)
	end
	Ui.new("ImageLabel", { Name = "Moldura", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = MOLDURA[def.rarity], ImageTransparency = if tenho then 0 else 0.42, ImageColor3 = if tenho then C.White else Color3.fromRGB(190, 180, 170), ZIndex = 24, Parent = raiz })
	-- tira de papel com o nome
	local larg = math.max(96, T * 0.86, math.min(146, (utf8.len(def.name) or #def.name) * 5.4 + 18))
	-- irmã da figurinha, não filha: fica na frente de TODAS as molduras e auras da página
	local tira: Frame = Ui.new("Frame", { Name = "Nome_" .. id, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(cx * K, cy * K + T * 0.365), Size = UDim2.fromOffset(larg, 33), BackgroundColor3 = if tenho then C.Cream else Color3.fromRGB(206, 196, 176), BorderSizePixel = 0, Rotation = giro * 0.4, ZIndex = 45, Parent = cola })
	Ui.corner(tira, 3)
	Ui.new("Frame", { Size = UDim2.new(0, 5, 1, 0), BackgroundColor3 = cor, BorderSizePixel = 0, ZIndex = 31, Parent = tira })
	local nome = Ui.label(tira, { Position = UDim2.fromOffset(8, 1), Size = UDim2.new(1, -12, 0, 17), Text = "", Font = Ui.Display, TextSize = 15, TextColor3 = C.Ink, ZIndex = 31 })
	Ui.fit(nome, 15, 11)
	local conta = Ui.label(tira, { Position = UDim2.fromOffset(8, 17), Size = UDim2.new(1, -12, 0, 15), Text = "", Font = Ui.BodyBold, TextSize = 12, TextColor3 = C.InkSoft, ZIndex = 31 })
	Ui.fit(conta, 12, 10)
	local com: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.2, 0.3), Size = UDim2.fromOffset(70, 20), Rotation = -18, BackgroundColor3 = C.Tomato, BorderSizePixel = 0, Visible = false, ZIndex = 32, Parent = raiz })
	Ui.corner(com, 4)
	Ui.stroke(com, C.White, 1.5, 0)
	Ui.label(com, { Size = UDim2.fromScale(1, 1), Text = "COM VOCÊ", Font = Ui.Display, TextSize = 13, TextColor3 = C.White, ZIndex = 33 })
	if nova then
		local selo: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.88, 0.16), Size = UDim2.fromOffset(52, 22), Rotation = 14, BackgroundColor3 = C.Egg, BorderSizePixel = 0, ZIndex = 32, Parent = raiz })
		Ui.corner(selo, 4)
		Ui.stroke(selo, C.Ink, 2, 0)
		Ui.label(selo, { Size = UDim2.fromScale(1, 1), Text = "NOVA!", Font = Ui.Display, TextSize = 14, TextColor3 = C.Ink, ZIndex = 33 })
	end
	local press: TextButton = Ui.new("TextButton", { Size = UDim2.new(1, 0, 1, 16), BackgroundTransparency = 1, Text = "", ZIndex = 40, Parent = raiz })
	press.Activated:Connect(function()
		if virando then
			return
		elseif not tenho then
			Ui.wiggle(raiz, 3)
			Ui.sfx("nao")
			return
		end
		Ui.pop(raiz, 1.08)
		Ficha.open(id)
	end)
	-- a figurinha é colada: vem de cima, grande, e bate no papel
	local s = Ui.scaleOf(raiz)
	local st = Ui.scaleOf(tira)
	st.Scale = 0.4
	task.delay(if nova then 0.34 else 0.06, function()
		Ui.tween(st, Ui.BOUNCY, { Scale = 1 })
	end)
	if nova then
		s.Scale = 1.9
		raiz.Rotation = giro + 22
		Ui.tween(s, TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 1 })
		Ui.tween(raiz, TweenInfo.new(0.34, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Rotation = giro })
		task.delay(0.32, Ui.sfx, "sus_nome")
		if vistos then
			vistos[id] = true
		end
	else
		s.Scale = 0.72
		Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
	end
	return { id = id, nome = nome, conta = conta, com = com }
end

local function colar()
	vez += 1
	local minha = vez
	for _, ch in cola:GetChildren() do
		ch:Destroy()
	end
	table.clear(figuras)
	table.clear(brilhos)
	local bichos = Paginas.List[pagina].bichos
	local nEsq = math.min(5, #bichos // 2)
	textos()
	task.spawn(function()
		-- uma de cada vez: monta sem engasgar o celular, e fica bonito de ver
		for i, id in bichos do
			if minha ~= vez or not Ui.isOpen(panel) then
				return
			end
			local lado = if i <= nEsq then 0 else 1
			local grade = LUGAR[math.clamp(if lado == 0 then nEsq else #bichos - nEsq, 1, #LUGAR)]
			local q = grade[if lado == 0 then i else i - nEsq]
			if q then
				table.insert(figuras, figura(id, q[1] + lado * 512, q[2], q[3], i))
				textos()
			end
			task.wait(0.035)
		end
	end)
end

------------------------------------------------------------------ virar a folha
local function abrir(i: number, anima: boolean)
	i = (i - 1) % #Paginas.List + 1
	if virando or (i == pagina and anima) then
		return
	end
	local antes = pagina
	pagina = i
	-- a folha seguinte e a anterior já ficam prontas para virar
	local vizinhas = {}
	for _, d in { 1, -1 } do
		table.insert(vizinhas, (Arte :: any)["pg_" .. Paginas.List[(i + d - 1) % #Paginas.List + 1].id])
	end
	Ui.adianta(vizinhas)
	if not anima then
		folha(esquerda, i, 0)
		folha(direita, i, 1)
		colar()
		return
	end
	virando = true
	Ui.sfx("vira_papel")
	vez += 1
	for _, ch in cola:GetChildren() do
		ch:Destroy()
	end
	table.clear(figuras)
	local vai = i > antes
	-- a folha que levanta mostra a página de antes; a que desce, a nova
	local sobe, fica = if vai then direita else esquerda, if vai then esquerda else direita
	local function solta(pg: number, lado: number, largura: number): (ImageLabel, Frame)
		local l: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(if lado == 1 then 0 else 1, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromScale(largura, 1), BackgroundTransparency = 1, ZIndex = 50, Parent = sobe.Parent })
		folha(l, pg, lado)
		local sombra: Frame = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 51, Parent = l })
		return l, sombra
	end
	local ladoSobe = if vai then 1 else 0
	local a, sa = solta(antes, ladoSobe, 0.5)
	folha(sobe, i, ladoSobe)
	local ida = TweenInfo.new(0.17, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
	Ui.tween(sa, ida, { BackgroundTransparency = 0.45 })
	Ui.tween(a, ida, { Size = UDim2.fromScale(0, 1.05), Position = UDim2.new(0.5, 0, -0.025, 0) })
	task.delay(0.17, function()
		a:Destroy()
		local b, sb = solta(i, 1 - ladoSobe, 0)
		b.Size, b.Position = UDim2.fromScale(0, 1.05), UDim2.new(0.5, 0, -0.025, 0)
		sb.BackgroundTransparency = 0.45
		local volta = TweenInfo.new(0.21, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
		Ui.tween(sb, volta, { BackgroundTransparency = 1 })
		Ui.tween(b, volta, { Size = UDim2.fromScale(0.5, 1), Position = UDim2.new(0.5, 0, 0, 0) })
		task.wait(0.22)
		folha(fica, i, 1 - ladoSobe)
		b:Destroy()
		virando = false
		colar()
	end)
end
Album.abrir = abrir

function Album.open()
	local v = State.profile
	if not v then
		return
	end
	Hud.badge("album", false)
	-- abre na página de quem é novo; sem novidade, onde você parou
	if vistos then
		for i, pg in Paginas.List do
			for _, id in pg.bichos do
				if (v.album[id] or 0) > 0 and not vistos[id] then
					pagina = i
				end
			end
		end
	end
	Ui.openModal(panel)
	Ui.sfx("livro_abre")
	virando = false
	abrir(pagina, false)
	if not brilhando then
		brilhando = true
		task.spawn(function()
			while Ui.isOpen(panel) do
				local t = os.clock()
				for i, g in brilhos do
					g.Offset = Vector2.new(((t * 0.42 + i * 0.37) % 2.6) - 1.1, 0)
				end
				Ui.renderStep():Wait()
			end
			brilhando = false
		end)
	end
end

function Album.init()
	panel = Ui.quadro("Album", LIVRO, UDim2.new(1, 8, 0, -8), function()
		vez += 1
		Ui.sfx("livro_fecha")
		-- as figurinhas vivas param de custar assim que o livro fecha
		task.delay(0.2, function()
			if not Ui.isOpen(panel) then
				for _, ch in cola:GetChildren() do
					ch:Destroy()
				end
				table.clear(brilhos)
				table.clear(figuras)
			end
		end)
	end)
	panel.frame.Position = UDim2.new(0.5, 0, 0.5, 14)
	local b = panel.body
	-- marcas de pano saindo do livro: uma por lugar
	for i, pg in Paginas.List do
		local x = 62 + (i - 1) * 73
		local root: Frame = Ui.new("Frame", { Name = "Marca_" .. pg.id, Position = UDim2.fromOffset(x, -24), Size = UDim2.fromOffset(66, 70), BackgroundColor3 = pg.cor, BorderSizePixel = 0, ZIndex = 2, Parent = b })
		Ui.corner(root, 9)
		Ui.stroke(root, Ui.darker(pg.cor, 0.5), 2, 0)
		local icone: ImageLabel = Ui.new("ImageLabel", { Position = UDim2.fromOffset(2, 1), Size = UDim2.fromOffset(33, 33), BackgroundTransparency = 1, Image = Arte.al_marcas, ImageRectOffset = Vector2.new(((i - 1) % 5) * 96, (i - 1) // 5 * 96), ImageRectSize = Vector2.new(96, 96), ZIndex = 3, Parent = root })
		local conta = Ui.label(root, { Position = UDim2.fromOffset(33, 7), Size = UDim2.fromOffset(31, 20), Text = "", Font = Ui.Display, TextSize = 14, TextColor3 = C.White, ZIndex = 3 })
		Ui.textStroke(conta, Ui.darker(pg.cor, 0.4), 2)
		local selo: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(60, 3), Size = UDim2.fromOffset(17, 17), BackgroundColor3 = C.Egg, Visible = false, ZIndex = 5, Parent = root })
		Ui.round(selo)
		Ui.stroke(selo, C.Ink, 1.5, 0)
		Ui.label(selo, { Size = UDim2.fromScale(1, 1), Text = "✓", Font = Ui.BodyBold, TextSize = 12, TextColor3 = C.Ink, ZIndex = 6 })
		local press: TextButton = Ui.new("TextButton", { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Text = "", ZIndex = 6, Parent = root })
		press.Activated:Connect(function()
			abrir(i, true)
		end)
		marcas[i] = { root = root, conta = conta, icone = icone, selo = selo }
	end
	Ui.new("ImageLabel", { Name = "Capa", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Arte.al_capa, ZIndex = 7, Parent = b })
	livro = Ui.new("Frame", { Name = "Folhas", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.493), Size = UDim2.fromOffset(PG.X, PG.Y), BackgroundTransparency = 1, ZIndex = 8, Parent = b })
	esquerda = Ui.new("ImageLabel", { Size = UDim2.fromScale(0.5, 1), BackgroundTransparency = 1, ZIndex = 8, Parent = livro })
	direita = Ui.new("ImageLabel", { Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1), BackgroundTransparency = 1, ZIndex = 8, Parent = livro })
	cola = Ui.new("Frame", { Name = "Figurinhas", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 20, Parent = livro })
	faixa = Ui.new("Frame", { Name = "Rodape", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 14), Size = UDim2.fromOffset(436, 26), Rotation = -0.6, BackgroundColor3 = C.Cream, BorderSizePixel = 0, ZIndex = 44, Parent = livro })
	Ui.corner(faixa, 4)
	Ui.stroke(faixa, C.Ink, 1.5, 0.2)
	rodape = Ui.label(faixa, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Text = "", Font = Ui.BodyBold, TextSize = 13, TextColor3 = C.Ink, ZIndex = 45 })
	Ui.fit(rodape, 13, 8)
	for _, d in { -1, 1 } do
		Ui.button(b, { text = if d < 0 then "‹" else "›", color = C.Tomato, size = UDim2.fromOffset(40, 58), position = UDim2.new(if d < 0 then 0 else 1, if d < 0 then -22 else 22, 0.5, 0), anchor = Vector2.new(if d < 0 then 0 else 1, 0.5), textSize = 34, zindex = 46, sound = "None", onClick = function()
			abrir(pagina + d, true)
		end })
	end
	Hud.menu.album = Album.open
	State.ProfileChanged:connect(function(v)
		if not vistos then
			local ja: { [string]: boolean } = {}
			for id, n in (v :: any).album do
				ja[id] = n > 0
			end
			vistos = ja
		elseif not Ui.isOpen(panel) then
			for id, n in (v :: any).album do
				if n > 0 and not vistos[id] then
					Hud.badge("album", true)
				end
			end
		end
		if Ui.isOpen(panel) then
			textos()
		end
	end)
	Fx.also("pagina", function(d)
		local pg: Paginas.Pagina? = nil
		for _, p in Paginas.List do
			if p.id == d.id then
				pg = p
			end
		end
		if pg then
			Fx.banner("PÁGINA COMPLETA!", `{pg.nome}: {Paginas.fichas(pg)} fichas e o ninho rende +5% para sempre`, C.Egg, 6)
		end
	end)
end

return Album

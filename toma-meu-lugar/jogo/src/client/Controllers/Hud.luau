--!strict
-- O que fica sempre na tela, no estilo "adesivo colado no caderno":
--   canto esquerdo: uma linha só com moedas, Força e Pique; embaixo, a tarefa da vez (toque abre as três)
--   canto direito em cima: mapinha e relógio (controlador Mapa) e, ao lado, Loja, Álbum e o "+" (Renascer, Presente, Som)
--   canto direito embaixo: SOCO (com as 3 bolinhas do Cruzado) e PEGAR/ROUBAR/SOLTAR
--   no meio, em cima: recadinhos de uma linha, no máximo dois
-- Regra da casa: nada fica por cima do personagem. O meio da tela é do jogo.
--   quando você carrega algo: uma seta aponta para o seu ninho

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Arte = require(ReplicatedStorage.Shared.Arte)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Missions = require(ReplicatedStorage.Shared.Missions)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Recados = require(script.Parent.Parent.Lib.Recados)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)

local C = Config.Colors

local Hud = {}

-- Outros controladores registram aqui o que cada botão do menu abre
Hud.menu = {} :: { [string]: () -> () }
-- Combat registra o que os botões de ação fazem
Hud.onPunch = nil :: (() -> ())?
Hud.onAction = nil :: (() -> ())?
Hud.closeDrawer = nil :: (() -> ())?
Hud.acoes = nil :: Frame? -- canto dos botões de ação (a Cesta pendura o atalho aqui)
Hud.onPigeon = nil :: (() -> ())? -- pombo-correio (Mochila)
Hud.onDrawer = nil :: ((boolean) -> ())? -- Mapa recolhe os avisos enquanto a gaveta está aberta

local screen: Ui.Screen
local layer: Frame -- camada de efeitos de interface por cima de tudo (moedas voando etc.)

------------------------------------------------------------------ números que contam
type Counter = { label: TextLabel, value: number, shown: number, format: (n: number) -> string, holder: GuiObject, soma: number, chip: TextLabel?, vez: number }
local counters: { [string]: Counter } = {}

local function counter(key: string, label: TextLabel, holder: GuiObject, format: ((n: number) -> string)?): Counter
	local c: Counter = { label = label, value = 0, shown = 0, format = format or Formula.placar, holder = holder, soma = 0, chip = nil, vez = 0 }
	counters[key] = c
	return c
end

-- "+16" embaixo do número, somando o que chega junto. O saldo nunca é tampado
local function ganhou(c: Counter, quanto: number)
	c.soma += quanto
	c.vez += 1
	local minha = c.vez
	local l = c.chip
	if not l then
		l = Ui.label(c.holder, { Name = "Ganho", AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0, 32, 1, -3), Size = UDim2.new(1, -30, 0, 19), Text = "", Font = Ui.Display, TextSize = 17, TextColor3 = C.Egg, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
		Ui.textStroke(l :: TextLabel, C.Ink, 2.4)
		c.chip = l
	end
	local chip = l :: TextLabel
	if c.soma < 0.95 then
		return -- pinguinho de Pique correndo não vira aviso
	end
	chip.Text = "+" .. Formula.placar(c.soma)
	chip.Visible = true
	Ui.pop(chip, 1.2)
	task.delay(1.6, function()
		if c.vez == minha then
			c.soma = 0
			chip.Visible = false
		end
	end)
end

local function setCounter(key: string, value: number, instant: boolean?)
	local c = counters[key]
	if not c then
		return
	end
	local antes = c.value
	local up = value > antes + 0.001
	c.value = value
	if instant then
		c.shown = value
		c.label.Text = c.format(value)
	end
	if up and not instant then
		Ui.pop(c.holder, 1.06)
		ganhou(c, value - antes)
	end
end

------------------------------------------------------------------ placar (moedas, Força, Pique)
local pills: { [string]: Frame } = {}
local rateText = ""
local speedNote = ""
local multNote = ""

-- plaquinha de uma linha: desenho e número. Tocar nela explica o que é, por 3 segundos
local function pill(row: Frame, key: string, width: number, order: number, icon: (parent: Frame) -> (), size: number): TextLabel
	local holder: Frame = Ui.new("Frame", { Name = key, BackgroundTransparency = 1, Size = UDim2.fromOffset(width, 34), LayoutOrder = order, Parent = row })
	local p = Ui.sticker(holder, { size = UDim2.fromScale(1, 1), color = C.Cream, radius = 9, shadow = 3 })
	icon(p)
	local text = Ui.label(p, { Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -38, 1, 0), Text = "0", Font = Ui.Display, TextSize = size, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	Ui.fit(text, size, 12)
	counter(key, text, holder)
	pills[key] = holder
	local press: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 8, Parent = holder })
	press.Activated:Connect(function()
		Ui.sfx("clique")
		if key == "coins" then
			Hud.toast(`{Formula.pontos(counters.coins.value)} moedas. Vêm do cofrinho do ninho e dos Trecos vendidos.`, C.Egg)
		elseif key == "force" then
			Hud.toast(`Força {Formula.pontos(counters.force.value)}, {rateText}{multNote}: empurra mais longe quem você socar.`, C.Cream)
		else
			Hud.toast(`Pique: você corre a {speedNote}. Sobe enquanto você corre.`, C.Cream)
		end
	end)
	return text
end

local function buildScore(root: Frame)
	local row: Frame = Ui.new("Frame", { Name = "Placar", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.fromOffset(330, 36), Parent = root })
	Ui.list(row, Enum.FillDirection.Horizontal, 6)
	pill(row, "coins", 116, 1, function(p)
		Ui.coin(p, 26, { Position = UDim2.fromOffset(3, 4), ZIndex = 4 })
	end, 22)
	pill(row, "force", 100, 2, function(p)
		Ui.fist(p, 24, C.Tomato, { Position = UDim2.fromOffset(4, 5), ZIndex = 4 })
	end, 20)
	pill(row, "pique", 90, 3, function(p)
		Ui.bolt(p, 24, C.Sky, { Position = UDim2.fromOffset(4, 5), ZIndex = 4 })
	end, 20)
end

------------------------------------------------------------------ tarefas: uma linha; o toque abre as três
type MissionRow = { frame: Frame, tick: TextLabel, text: TextLabel, prog: TextLabel, fill: Frame, id: string }
local missionRows: { MissionRow } = {}
local missionHolder: Frame
local missionsOpen = false
local openTurn = 0
local ROW_H = 30

local function layoutMissions()
	Ui.tween(missionHolder, Ui.SMOOTH, { Size = UDim2.fromOffset(222, if missionsOpen then ROW_H * 3 + 4 else ROW_H) })
	for i, r in missionRows do
		r.frame.Visible = r.id ~= "" and (missionsOpen or i == 1)
	end
end

local function buildMissions(root: Frame)
	missionHolder = Ui.new("Frame", { Name = "Tarefas", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 47), Size = UDim2.fromOffset(222, ROW_H), Parent = root })
	local paper = Ui.sticker(missionHolder, { size = UDim2.fromScale(1, 1), color = C.Ink, radius = 8, shadow = 0, name = "Lista" })
	paper.BackgroundTransparency = 0.25
	for i = 1, 3 do
		local row: Frame = Ui.new("Frame", { Name = "Tarefa" .. i, BackgroundTransparency = 1, Position = UDim2.fromOffset(8, (i - 1) * ROW_H), Size = UDim2.new(1, -16, 0, ROW_H), Visible = false, ZIndex = 6, Parent = paper })
		local tick = Ui.label(row, { Position = UDim2.fromOffset(-2, 2), Size = UDim2.fromOffset(16, 20), Text = "•", Font = Ui.Display, TextSize = 20, TextColor3 = C.Egg, ZIndex = 7 })
		local text = Ui.label(row, { Position = UDim2.fromOffset(16, 2), Size = UDim2.new(1, -68, 0, 20), Text = "", Font = Ui.BodyBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.Cream, ZIndex = 6 })
		Ui.fit(text, 13, 9)
		local prog = Ui.label(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 2), Size = UDim2.fromOffset(50, 20), Text = "0/3", Font = Ui.Display, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.Egg, ZIndex = 6 })
		local track: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(16, 23), Size = UDim2.new(1, -16, 0, 3), BackgroundColor3 = C.Cream, BackgroundTransparency = 0.75, BorderSizePixel = 0, ZIndex = 5, Parent = row })
		Ui.corner(track, 2)
		local fill: Frame = Ui.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Egg, BorderSizePixel = 0, ZIndex = 6, Parent = track })
		Ui.corner(fill, 2)
		missionRows[i] = { frame = row, tick = tick, text = text, prog = prog, fill = fill, id = "" }
	end
	local press: TextButton = Ui.new("TextButton", { Name = "Abrir", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 9, Parent = missionHolder })
	press.Activated:Connect(function()
		missionsOpen = not missionsOpen
		openTurn += 1
		local mine = openTurn
		Ui.sfx(if missionsOpen then "abre" else "fecha")
		layoutMissions()
		task.delay(7, function() -- fecha sozinha: ninguém precisa arrumar a tela
			if missionsOpen and openTurn == mine then
				missionsOpen = false
				layoutMissions()
			end
		end)
	end)
end

local function refreshMissions(view: Types.ProfileView)
	-- a mais perto de acabar fica na linha de cima: é a que puxa a pessoa
	local order: { any } = {}
	for _, m in view.missions do
		table.insert(order, m)
	end
	table.sort(order, function(a: any, b: any): boolean
		return a.progress / math.max(1, a.goal) > b.progress / math.max(1, b.goal)
	end)
	for i, row in missionRows do
		local m = order[i]
		if not m then
			row.id = ""
			row.frame.Visible = false
			continue
		end
		local t = Missions.get(m.id)
		local changed = row.id ~= m.id
		row.id = m.id
		row.text.Text = if t then Missions.describe(t, m.goal) else m.id
		row.prog.Text = `{Formula.short(m.progress)}/{Formula.short(m.goal)}`
		local k = math.clamp(m.progress / math.max(1, m.goal), 0, 1)
		Ui.tween(row.fill, Ui.SMOOTH, { Size = UDim2.fromScale(k, 1) })
		row.frame.Visible = missionsOpen or i == 1
		if changed then
			row.frame.Position = UDim2.fromOffset(-24, (i - 1) * ROW_H)
			Ui.tween(row.frame, Ui.BOUNCY, { Position = UDim2.fromOffset(8, (i - 1) * ROW_H) })
		end
	end
end

-- Carimbo "FEITO!" sobre a lista quando uma tarefa é cumprida
function Hud.missionDone(text: string, coins: number, force: number)
	local stamp = Ui.sticker(layer, {
		size = UDim2.fromOffset(214, 60),
		position = UDim2.fromOffset(10 + 111, 116),
		anchor = Vector2.new(0.5, 0.5),
		rotation = -4,
		color = C.Grass,
		radius = 10,
		shadow = 6,
		zindex = 40,
	})
	local holder = stamp.Parent :: Frame
	local title = Ui.label(stamp, { Position = UDim2.fromOffset(0, 2), Size = UDim2.new(1, 0, 0, 26), Text = "FEITO!", Font = Ui.Comic, TextSize = 27, TextColor3 = C.White, ZIndex = 42 })
	Ui.textStroke(title, C.Ink, 3)
	local sub = Ui.label(stamp, { Position = UDim2.fromOffset(8, 26), Size = UDim2.new(1, -16, 0, 15), Text = text, Font = Ui.BodyBold, TextSize = 12, TextColor3 = C.Cream, ZIndex = 42 })
	Ui.fit(sub, 13, 9)
	local prize = Ui.label(stamp, { Position = UDim2.fromOffset(8, 40), Size = UDim2.new(1, -16, 0, 17), Text = `+{Formula.short(coins)} moedas   +{Formula.short(force)} Força`, Font = Ui.Display, TextSize = 15, TextColor3 = C.Egg, ZIndex = 42 })
	Ui.fit(prize, 15, 10)
	local s = Ui.scaleOf(holder)
	s.Scale = 2.4
	holder.Rotation = -20
	Ui.tween(s, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	Ui.tween(holder, TweenInfo.new(0.22), { Rotation = -4 })
	Ui.sfx("missao")
	task.delay(0.22, function()
		Ui.wiggle(missionHolder, 3)
	end)
	task.delay(2.4, function()
		Ui.tween(s, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 })
		task.wait(0.3)
		holder:Destroy()
	end)
end

------------------------------------------------------------------ menu (canto direito)
type MenuButton = { button: Ui.Button, badge: Frame, holder: Frame }
local menuButtons: { [string]: MenuButton } = {}
local rebirthMultText: TextLabel

local function giftIcon(parent: Instance, size: number)
	local box: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.58), Size = UDim2.fromOffset(size, size * 0.72), BackgroundColor3 = C.Tomato, ZIndex = 6, Parent = parent })
	Ui.corner(box, 3)
	Ui.stroke(box, C.Ink, 1.5, 0.3)
	Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, size * 0.2, 1, 0), BackgroundColor3 = C.Egg, BorderSizePixel = 0, ZIndex = 7, Parent = box })
	for _, r in { -35, 35 } do
		local bow: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, r * 0.12, 0, 2),
			Size = UDim2.fromOffset(size * 0.32, size * 0.3),
			Rotation = r,
			BackgroundColor3 = C.Egg,
			ZIndex = 7,
			Parent = box,
		})
		Ui.corner(bow, 6)
		Ui.stroke(bow, C.Ink, 1.5, 0.3)
	end
end

local function noteIcon(parent: Instance, size: number): Frame
	local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = 6, Parent = parent })
	local head: Frame = Ui.new("Frame", { Position = UDim2.fromScale(0.08, 0.62), Size = UDim2.fromScale(0.42, 0.32), Rotation = -20, BackgroundColor3 = C.White, ZIndex = 7, Parent = f })
	Ui.round(head)
	Ui.stroke(head, C.Ink, 1.5, 0.3)
	local stem: Frame = Ui.new("Frame", { Position = UDim2.fromScale(0.42, 0.08), Size = UDim2.fromScale(0.1, 0.68), BackgroundColor3 = C.White, ZIndex = 6, Parent = f })
	Ui.stroke(stem, C.Ink, 1.5, 0.3)
	local flag: Frame = Ui.new("Frame", { Position = UDim2.fromScale(0.48, 0.06), Size = UDim2.fromScale(0.36, 0.2), Rotation = 25, BackgroundColor3 = C.White, ZIndex = 6, Parent = f })
	Ui.corner(flag, 4)
	Ui.stroke(flag, C.Ink, 1.5, 0.3)
	return f
end

-- sacola de feira: corpo listrado e duas alças
function Hud.sackIcon(parent: Instance, size: number, props: { [string]: any }): Frame
	local f: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = 6, Parent = parent })
	for k, v in props do
		(f :: any)[k] = v
	end
	for _, x in { 0.3, 0.7 } do
		local h: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(x, 0), Size = UDim2.fromScale(0.3, 0.5), BackgroundTransparency = 1, ZIndex = 6, Parent = f })
		Ui.corner(h, 6)
		Ui.stroke(h, C.Cream, 2, 0)
	end
	local body: Frame = Ui.new("Frame", { Position = UDim2.fromScale(0.04, 0.32), Size = UDim2.fromScale(0.92, 0.66), BackgroundColor3 = C.Egg, ClipsDescendants = true, ZIndex = 7, Parent = f })
	Ui.corner(body, 4)
	Ui.stroke(body, C.Ink, 1.5, 0.3)
	for i = 0, 2 do
		Ui.new("Frame", { Position = UDim2.fromScale(0.12 + i * 0.32, 0), Size = UDim2.fromScale(0.13, 1), BackgroundColor3 = C.Tomato, BorderSizePixel = 0, ZIndex = 8, Parent = body })
	end
	return f
end

-- cada botão é pequeno e só com o desenho; o nome aparece nos que ficam dentro do "+"
local function menuButton(parent: Frame, key: string, text: string?, order: number, color: Color3?): MenuButton
	local wide = text ~= nil
	local holder: Frame = Ui.new("Frame", { Name = "Menu_" .. key, BackgroundTransparency = 1, Size = UDim2.fromOffset(if wide then 138 else 44, 46), LayoutOrder = order, Parent = parent })
	local b = Ui.button(holder, {
		text = "",
		color = color or C.Sky,
		size = UDim2.fromOffset(if wide then 138 else 44, 44),
		radius = 10,
		depth = 4,
		onClick = function()
			local fn = Hud.menu[key]
			if fn then
				fn()
			end
			if text and Hud.closeDrawer then
				Hud.closeDrawer()
			end
		end,
	})
	if text then
		local caption = Ui.label(b.face, { Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -48, 1, 0), Text = text, Font = Ui.Display, TextSize = 17, TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
		Ui.fit(caption, 17, 11)
	end
	local badge: Frame = Ui.new("Frame", { Name = "Badge", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = C.Tomato, Visible = false, ZIndex = 10, Parent = holder })
	Ui.round(badge)
	Ui.stroke(badge, C.White, 1.5)
	Ui.label(badge, { Size = UDim2.fromScale(1, 1), Text = "!", Font = Ui.Display, TextSize = 14, TextColor3 = C.White, ZIndex = 11 })
	local mb: MenuButton = { button = b, badge = badge, holder = holder }
	menuButtons[key] = mb
	return mb
end

local drawer: Frame
local drawerOpen = false
local drawerTurn = 0
local function setDrawer(on: boolean)
	drawerOpen = on
	drawerTurn += 1
	local mine = drawerTurn
	if on then
		task.delay(5, function() -- esqueceu aberta? fecha sozinha
			if drawerOpen and drawerTurn == mine then
				setDrawer(false)
			end
		end)
	end
	if Hud.onDrawer then
		Hud.onDrawer(on)
	end
	local s = Ui.scaleOf(drawer)
	if on then
		drawer.Visible = true
		s.Scale = 0.6
		Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
	else
		Ui.tween(s, TweenInfo.new(0.12), { Scale = 0 })
		task.delay(0.13, function()
			if not drawerOpen then
				drawer.Visible = false
			end
		end)
	end
end

local MID = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 6 }
local SIDE = { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 22, 0.5, 0), ZIndex = 6 }
local function buildMenu(root: Frame)
	local row: Frame = Ui.new("Frame", { Name = "Menu", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -122, 0, 6), Size = UDim2.fromOffset(200, 48), BackgroundTransparency = 1, Parent = root })
	Ui.list(row, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right)
	Hud.closeDrawer = function()
		if drawerOpen then
			setDrawer(false)
		end
	end
	local shop = menuButton(row, "shop", nil, 1)
	Ui.fist(shop.button.face, 26, C.Tomato, MID)
	local album = menuButton(row, "album", nil, 2)
	Ui.egg(album.button.face, 26, C.Cream, MID)
	local bag = menuButton(row, "bag", nil, 3, C.Turquoise)
	Hud.sackIcon(bag.button.face, 24, MID)
	local more = menuButton(row, "more", nil, 4, C.Ink)
	Ui.label(more.button.face, { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, -2), Text = "+", Font = Ui.Display, TextSize = 32, TextColor3 = C.Cream, ZIndex = 7 })
	Hud.menu.more = function()
		setDrawer(not drawerOpen)
	end
	drawer = Ui.new("Frame", { Name = "Gaveta", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -122, 0, 58), Size = UDim2.fromOffset(138, 253), BackgroundTransparency = 1, Visible = false, ZIndex = 20, Parent = root })
	Ui.list(drawer, Enum.FillDirection.Vertical, 5, Enum.HorizontalAlignment.Right)
	local reb = menuButton(drawer, "rebirth", "RENASCER", 1, C.Tomato)
	rebirthMultText = Ui.label(reb.button.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 22, 0.5, 0), Size = UDim2.fromOffset(36, 24), Text = "×1.5", Font = Ui.Display, TextSize = 16, TextColor3 = C.Egg, ZIndex = 7 })
	local gift = menuButton(drawer, "daily", "PRESENTE", 2)
	local gi: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(42, 42), BackgroundTransparency = 1, ZIndex = 6, Parent = gift.button.face })
	giftIcon(gi, 22)
	local sound = menuButton(drawer, "sound", "MÚSICA", 3)
	local ni: Frame = Ui.new("Frame", { AnchorPoint = SIDE.AnchorPoint, Position = SIDE.Position, Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, ZIndex = 6, Parent = sound.button.face })
	noteIcon(ni, 24)
	-- o filminho de abertura, para ver de novo: um cordel pendurado
	local film = menuButton(drawer, "film", "FILMINHO", 4)
	local cd: Frame = Ui.new("Frame", { AnchorPoint = SIDE.AnchorPoint, Position = SIDE.Position, Size = UDim2.fromOffset(22, 26), Rotation = -6, BackgroundColor3 = Color3.fromHex("f3d27e"), ZIndex = 6, Parent = film.button.face })
	Ui.stroke(cd, C.Ink, 2)
	Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.54), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, Image = Formas.filme.bicho1, ZIndex = 7, Parent = cd })
	-- os rankings: a moldura dourada da parede de retratos
	local tops = menuButton(drawer, "tops", "OS TOPS", 5, C.Lilac)
	Ui.new("ImageLabel", { AnchorPoint = SIDE.AnchorPoint, Position = SIDE.Position, Size = UDim2.fromOffset(30, 38), BackgroundTransparency = 1, Image = Arte.rk_ouro, ZIndex = 7, Parent = tops.button.face })
end

function Hud.badge(key: string, on: boolean)
	local mb = menuButtons[key]
	if not mb then
		return
	end
	if mb.badge.Visible ~= on then
		mb.badge.Visible = on
		if on then
			Ui.pop(mb.badge, 1.4)
		end
	end
	-- o "+" avisa quando há algo esperando dentro dele
	if key ~= "more" then
		Hud.badge("more", menuButtons.rebirth.badge.Visible or menuButtons.daily.badge.Visible)
	end
end

function Hud.menuButton(key: string): GuiObject?
	local mb = menuButtons[key]
	return if mb then mb.holder else nil
end

------------------------------------------------------------------ botões de ação
local punchButton: Ui.Button
local actionButton: Ui.Button
local actionHolder: Frame
local comboPips: { Frame } = {}
local actionMode: string? = nil
local keyHints: { GuiObject } = {}
local pigeonHolder: Frame
local pigeonText: TextLabel

local function pigeonIcon(parent: Instance)
	local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.38), Size = UDim2.fromOffset(34, 26), BackgroundTransparency = 1, ZIndex = 6, Parent = parent })
	local function blob(x: number, y: number, w: number, h: number, c: Color3, r: number, z: number)
		local b: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), Rotation = r, BackgroundColor3 = c, ZIndex = z, Parent = f })
		Ui.round(b)
		Ui.stroke(b, C.Ink, 1.2, 0.2)
	end
	local cinza = Color3.fromRGB(150, 160, 178)
	blob(0.2, 0.62, 0.42, 0.2, cinza, -12, 6)
	blob(0.52, 0.6, 0.62, 0.52, C.Cream, -8, 7)
	blob(0.48, 0.34, 0.24, 0.7, cinza, -30, 8)
	blob(0.94, 0.4, 0.18, 0.13, C.Egg, 8, 6)
	blob(0.8, 0.34, 0.27, 0.36, Color3.fromRGB(96, 150, 138), 0, 8)
	Ui.new("Frame", { Position = UDim2.fromScale(0.8, 0.26), Size = UDim2.fromOffset(3, 3), BackgroundColor3 = C.Ink, BorderSizePixel = 0, ZIndex = 9, Parent = f })
end

-- n = quantos pombos restam; nil = esconde; math.huge = passe Pombal
function Hud.setPigeon(n: number?)
	pigeonHolder.Visible = n ~= nil
	if n then
		pigeonText.Text = if n == math.huge then "∞" else tostring(n)
	end
end

local function keyCap(parent: Instance, key: string, position: UDim2)
	local cap = Ui.sticker(parent, { size = UDim2.fromOffset(26, 26), position = position, color = C.Cream, radius = 6, shadow = 3, stroke = 2, zindex = 12 })
	Ui.label(cap, { Size = UDim2.fromScale(1, 1), Text = key, Font = Ui.Display, TextSize = 16, ZIndex = 14 })
	table.insert(keyHints, cap.Parent :: Frame)
end

local function buildActions(root: Frame)
	local corner: Frame = Ui.new("Frame", {
		Name = "Acoes",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -14, 1, -112),
		Size = UDim2.fromOffset(250, 160),
		BackgroundTransparency = 1,
		Parent = root,
	})
	Hud.acoes = corner
	punchButton = Ui.button(corner, {
		text = "",
		color = C.Tomato,
		size = UDim2.fromOffset(88, 92),
		anchor = Vector2.new(1, 1),
		position = UDim2.new(1, 0, 1, 0),
		radius = 44,
		depth = 6,
		sound = "None", -- o som do soco sai do Combat
		onDown = function()
			local fn = Hud.onPunch
			if fn then
				fn()
			end
		end,
	})
	Ui.fist(punchButton.face, 44, C.Cream, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Rotation = -18, ZIndex = 6 })
	local word = Ui.label(punchButton.face, { Position = UDim2.fromScale(0, 0.62), Size = UDim2.fromScale(1, 0.32), Text = "SOCO", Font = Ui.Comic, TextSize = 20, TextColor3 = C.White, ZIndex = 7 })
	Ui.textStroke(word, C.Ink, 2.5)
	-- três bolinhas do combo: na terceira, sai o Cruzado
	local pips: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(1, -44, 1, -94), Size = UDim2.fromOffset(60, 14), BackgroundTransparency = 1, Parent = corner })
	Ui.list(pips, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	for i = 1, 3 do
		local p: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(10, 10), BackgroundColor3 = C.Cream, BackgroundTransparency = 0.3, LayoutOrder = i, Parent = pips })
		Ui.round(p)
		Ui.stroke(p, C.Ink, 1.5, 0.3)
		comboPips[i] = p
	end

	actionHolder = Ui.new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -98, 1, 0), Size = UDim2.fromOffset(74, 78), BackgroundTransparency = 1, Visible = false, Parent = corner })
	actionButton = Ui.button(actionHolder, {
		text = "PEGAR",
		color = C.Egg,
		size = UDim2.fromOffset(72, 76),
		radius = 36,
		depth = 5,
		textSize = 18,
		sound = "None",
		onClick = function()
			local fn = Hud.onAction
			if fn then
				fn()
			end
		end,
	})
	actionButton.label.Position = UDim2.new(0, 6, 0.18, 0)
	actionButton.label.Size = UDim2.new(1, -12, 0.64, 0)

	-- pombo-correio: só aparece com as mãos ocupadas, ao lado do SOLTAR
	pigeonHolder = Ui.new("Frame", { Name = "Pombo", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -182, 1, -6), Size = UDim2.fromOffset(58, 54), BackgroundTransparency = 1, Visible = false, Parent = corner })
	local pg = Ui.button(pigeonHolder, { text = "", color = C.Sky, size = UDim2.fromOffset(56, 52), radius = 26, depth = 4, sound = "None", onClick = function()
		if Hud.onPigeon then
			Hud.onPigeon()
		end
	end })
	pigeonIcon(pg.face)
	pigeonText = Ui.label(pg.face, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.fromOffset(40, 15), Text = "", Font = Ui.Display, TextSize = 13, TextColor3 = C.White, ZIndex = 9 })
	Ui.textStroke(pigeonText, C.Ink, 1.8)

	if UserInputService.KeyboardEnabled then
		keyCap(punchButton.root, "F", UDim2.new(0, -6, 0, -6))
		keyCap(actionButton.root, "E", UDim2.new(0, -6, 0, -6))
	end
end

function Hud.setCombo(n: number)
	for i, p in comboPips do
		local on = i <= n
		p.BackgroundColor3 = if on then (if n >= 3 then C.Gold else C.Egg) else C.Cream
		p.BackgroundTransparency = if on then 0 else 0.3
		if on and i == n then
			Ui.pop(p, 1.5)
		end
	end
end

-- "pick" | "sack" | "steal" | "drop" | "pet" | nil
function Hud.setActionMode(mode: string?)
	if mode == actionMode then
		return
	end
	actionMode = mode
	if not mode then
		local t = Ui.tween(Ui.scaleOf(actionHolder), TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0 })
		t.Completed:Once(function()
			if not actionMode then
				actionHolder.Visible = false
			end
		end)
		return
	end
	local text, color = "PEGAR", C.Egg
	if mode == "steal" then
		text, color = "ROUBAR!", C.Lilac
	elseif mode == "drop" then
		text, color = "SOLTAR", C.Cream
	elseif mode == "sack" then
		text, color = "ENSACAR", C.Egg
	elseif mode == "pet" then
		text, color = "CARINHO", C.Pink
	end
	actionButton.setText(text)
	actionButton.setColor(color)
	actionButton.label.TextColor3 = if Ui.luminance(color) > 0.55 then C.Ink else C.White
	actionHolder.Visible = true
	local s = Ui.scaleOf(actionHolder)
	s.Scale = 0.3
	Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
	Ui.wiggle(actionHolder, 6)
end

function Hud.setPunchEnabled(on: boolean)
	punchButton.setEnabled(on)
end

function Hud.punchFeedback()
	Ui.pop(punchButton.root, 0.9)
end

------------------------------------------------------------------ recadinhos: Lib/Recados cuida da fila
function Hud.toast(text: string, color: Color3?)
	Recados.recado(text, color)
end

------------------------------------------------------------------ seta para o ninho
local compass: Frame
local compassArrow: Frame
local compassText: TextLabel
local compassTabua: ImageLabel
local compassIcone: ImageLabel

local function buildCompass(root: Frame)
	compass = Ui.new("Frame", { Name = "SetaNinho", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(120, 112), BackgroundTransparency = 1, Visible = false, Parent = root })
	compassArrow = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromOffset(56, 56), BackgroundTransparency = 1, ZIndex = 20, Parent = compass })
	-- a tábua gira para o ninho; o desenho em cima dela fica sempre em pé
	local function casa(n: number, tam: number, z: number, pai: Frame): ImageLabel
		return Ui.new("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(tam, tam), BackgroundTransparency = 1, Image = Arte.ef_seta,
			ImageRectOffset = Vector2.new(n * 256, 0), ImageRectSize = Vector2.new(256, 256), ZIndex = z, Parent = pai,
		})
	end
	compassTabua = casa(0, 76, 20, compassArrow)
	compassIcone = casa(2, 32, 22, compass)
	compassIcone.Position = compassArrow.Position
	local tag = Ui.sticker(compass, { size = UDim2.fromOffset(186, 34), position = UDim2.new(0.5, -93, 1, -34), color = C.Cream, radius = 8, shadow = 3, stroke = 2, zindex = 20 })
	compassText = Ui.label(tag, { Size = UDim2.fromScale(1, 1), Text = "SEU NINHO", Font = Ui.Display, TextSize = 20, ZIndex = 22 })
	Ui.scaleOf(compass).Scale = 0.86
end

local function nestCenter(): Vector3?
	local nest = State.myNest()
	local deck = nest and nest:FindFirstChild("Deck")
	return if deck and deck:IsA("BasePart") then deck.Position else nil
end

-- Onde a seta cabe inteira: anda do meio da tela na direção do ninho e para antes da borda ou de qualquer botão.
-- `livre` = { x, y, largura, altura } das coisas que já estão na tela. Tudo na medida da tela, já sem o recorte.
export type Caixa = { number }
Hud.SETA = Vector2.new(162, 98)
function Hud.setaNaBorda(w: number, h: number, dir: Vector2, ocupado: { Caixa }): Vector2
	local mx, my = Hud.SETA.X / 2 + 6, Hud.SETA.Y / 2 + 6
	local function bate(x: number, y: number): boolean
		if x < mx or y < my or x > w - mx or y > h - my then
			return true
		end
		for _, r in ocupado do
			if x + mx > r[1] and x - mx < r[1] + r[3] and y + my > r[2] and y - my < r[2] + r[4] then
				return true
			end
		end
		return false
	end
	local ok = Vector2.new(w / 2, h / 2)
	for k = 6, math.max(w, h), 6 do
		local x, y = w / 2 + dir.X * k, h / 2 + dir.Y * k
		if bate(x, y) then
			break
		end
		ok = Vector2.new(x, y)
	end
	return ok
end

-- o que está ocupando a tela agora: placar, tarefas, menu, mapinha, botões, bilhete e o botão de pular do Roblox
local function ocupados(w: number, h: number): { Caixa }
	return {
		{ 0, 0, 340, 84 }, -- placar e tarefas
		{ w - 330, 0, 330, 58 }, -- menu
		{ w - 122, 0, 122, 158 }, -- mapinha e nome do lugar
		{ w - 208, h - 206, 208, 206 }, -- botões de ação e o de pular
		{ w / 2 - 220, h - 66, 390, 66 }, -- bilhete e falas
	}
end

-- um ponto do mundo está caindo atrás de algum botão, do mapinha ou do placar?
function Hud.tapado(em: Vector3): boolean
	local cam = Workspace.CurrentCamera
	if not cam then
		return false
	end
	local sp = cam:WorldToViewportPoint(em)
	local s = screen.scale()
	local o, tam = screen.root.AbsolutePosition + game:GetService("GuiService"):GetGuiInset(), screen.root.AbsoluteSize
	local x, y = (sp.X - o.X) / s, (sp.Y - o.Y) / s
	for _, r in ocupados(tam.X / s, tam.Y / s) do
		if x > r[1] - 46 and x < r[1] + r[3] + 46 and y > r[2] - 14 and y < r[2] + r[4] + 14 then
			return true
		end
	end
	return false
end

-- o que a plaquinha da seta diz, e se há risco. `falta` = segundos de caça que ainda restam
function Hud.estadoDaCarga(tipo: string?, falta: number, roubado: boolean): (string, boolean)
	if falta > 0 then
		return `CORRA! {math.ceil(falta)}s`, true
	end
	if roubado then
		return "FUJA COM ELE", true
	end
	return if tipo == "egg" then "LEVE O OVO" else "LEVE PARA CASA", false
end

function Hud.pintaSeta(risco: boolean)
	compassTabua.ImageRectOffset = Vector2.new(if risco then 256 else 0, 0)
	compassIcone.ImageRectOffset = Vector2.new(if risco then 768 else 512, 0)
end

local function updateCompass()
	local carrying = State.carrying()
	local target = if carrying then nestCenter() else nil
	local _, _, root = State.character()
	local cam = Workspace.CurrentCamera
	if not target or not root or not cam then
		compass.Visible = false
		return
	end
	local dist = (Vector3.new(target.X, 0, target.Z) - Vector3.new(root.Position.X, 0, root.Position.Z)).Magnitude
	if dist < 16 then
		compass.Visible = false
		return
	end
	compass.Visible = true
	local estado, risco = Hud.estadoDaCarga(carrying, State.cacado(), State.roubado())
	compassText.Text = `{estado} · {math.floor(dist * 0.28)} m`
	-- risco muda a cor E a palavra: quem não distingue vermelho de amarelo lê "CORRA"
	Hud.pintaSeta(risco)
	local sp = cam:WorldToViewportPoint(target + Vector3.new(0, 10, 0))
	local s = screen.scale()
	-- a tela do placar começa depois do recorte da câmera e da barra do Roblox: tudo é contado a partir dela
	local inset, tam = screen.root.AbsolutePosition + game:GetService("GuiService"):GetGuiInset(), screen.root.AbsoluteSize
	local w, h = tam.X / s, tam.Y / s
	local x, y = (sp.X - inset.X) / s, (sp.Y - inset.Y) / s
	local dir = Vector2.new(x - w / 2, y - h / 2)
	if sp.Z < 0 then
		dir = -dir
	end
	dir = if dir.Magnitude < 1 then Vector2.new(0, -1) else dir.Unit
	local borda = Hud.setaNaBorda(w, h, dir, ocupados(w, h))
	if sp.Z > 0 and (Vector2.new(x, y - 30) - Vector2.new(w / 2, h / 2)).Magnitude < (borda - Vector2.new(w / 2, h / 2)).Magnitude then
		-- o ninho está à vista: em cima dele, quicando, apontando para baixo
		compass.Position = UDim2.fromOffset(x, y - 30 + math.sin(os.clock() * 6) * 6)
		compassArrow.Rotation = 180
	else
		compass.Position = UDim2.fromOffset(borda.X, borda.Y)
		compassArrow.Rotation = math.deg(math.atan2(dir.X, -dir.Y))
	end
end

------------------------------------------------------------------ voo de moedinhas até o placar
-- De um ponto da tela (pixels) até o contador. Usado pelo Fx.
function Hud.counterCenter(key: string): Vector2?
	local c = counters[key]
	if not c then
		return nil
	end
	local abs = c.holder.AbsolutePosition + c.holder.AbsoluteSize * Vector2.new(0.15, 0.5)
	return abs
end

function Hud.layer(): Frame
	return layer
end

function Hud.screen(): Ui.Screen
	return screen
end

------------------------------------------------------------------ dados
-- 1.5 -> "1.5", 2 -> "2", 1.25 -> "1.25"
local function multText(n: number): string
	local t = string.format("%.2f", n)
	t = string.gsub(t, "0+$", "")
	t = string.gsub(t, "%.$", "")
	return t
end

local lastView: Types.ProfileView? = nil

local function apply(view: Types.ProfileView)
	local first = lastView == nil
	setCounter("coins", view.coins, first)
	setCounter("force", view.force, first)
	setCounter("pique", view.pique, first)
	rateText = if view.mult < 1000 then `+{multText(view.mult)}/s` else `+{Formula.short(view.mult)}/s`
	multNote = if view.mult > 1.01 then ` (×{multText(view.mult)})` else ""
	refreshMissions(view)
	Hud.badge("daily", view.dailyReady)
	Hud.badge("rebirth", view.coins >= view.rebirthCost)
	rebirthMultText.Text = "×" .. multText(1 + (view.rebirths + 1) * Config.Rebirth.MultPerRebirth)
	lastView = view
end

function Hud.init()
	screen = Ui.screen("Hud", 10)
	local root = screen.root
	buildScore(root)
	buildMissions(root)
	buildMenu(root)
	buildActions(root)
	local alto: Frame = Ui.new("Frame", { Name = "Recados", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 45, Parent = root })
	Recados.monta(alto)
	buildCompass(root)
	layer = Ui.new("Frame", { Name = "Camada", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 50, Parent = root })

	-- janelas (loja, álbum…) numa tela própria por cima
	local modal = Ui.screen("Janelas", 20)
	Ui.setModalLayer(modal.root)

	State.ProfileChanged:connect(function(view: Types.ProfileView)
		apply(view)
	end)
	local localPlayer = Players.LocalPlayer
	if not RunService:IsClient() or not localPlayer then
		return -- teste de foto rodando no servidor: só a parte visual
	end
	Net.event("Notify").OnClientEvent:Connect(function(text: unknown, color: unknown)
		if typeof(text) == "string" then
			Hud.toast(text, if typeof(color) == "Color3" then color else nil)
		end
	end)
	local function speedChanged()
		local sp = localPlayer:GetAttribute("Speed")
		local v = if typeof(sp) == "number" then sp else Config.Growth.BaseWalkSpeed
		-- 1 stud ≈ 0,28 m: o número em km/h fica divertido sem ser absurdo
		speedNote = `{math.floor(v * 1.8)} km/h`
	end
	localPlayer:GetAttributeChangedSignal("Speed"):Connect(speedChanged)
	speedChanged()
end

function Hud.start()
	Ui.renderStep():Connect(function(dt)
		-- contadores sobem rolando, como bomba de gasolina
		for _, c in counters do
			if c.shown ~= c.value then
				local diff = c.value - c.shown
				local step = diff * math.min(1, dt * 9)
				if math.abs(diff) < 0.6 or math.abs(step) < 0.05 then
					c.shown = c.value
				else
					c.shown += step
				end
				c.label.Text = c.format(if math.abs(c.value - c.shown) < 0.5 then c.value else math.floor(c.shown))
			end
		end
		updateCompass()
	end)
end

return Hud

--!strict
-- O que fica sempre na tela, no estilo "adesivo colado no caderno":
--   canto esquerdo: moedas, Força e Pique (números que sobem contando) + lista de tarefas
--   canto direito em cima: Loja, Álbum, Renascer, Presente e Som
--   canto direito embaixo: botão SOCO (com as 3 bolinhas do Cruzado) e o botão de PEGAR/ROUBAR/SOLTAR
--   no meio, em cima: recadinhos (avisos do servidor)
--   quando você carrega algo: uma seta aponta para o seu ninho

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Missions = require(ReplicatedStorage.Shared.Missions)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)

local C = Config.Colors

local Hud = {}

-- Outros controladores registram aqui o que cada botão do menu abre
Hud.menu = {} :: { [string]: () -> () }
-- Combat registra o que os botões de ação fazem
Hud.onPunch = nil :: (() -> ())?
Hud.onAction = nil :: (() -> ())?

local screen: Ui.Screen
local layer: Frame -- camada de efeitos de interface por cima de tudo (moedas voando etc.)

------------------------------------------------------------------ números que contam
type Counter = { label: TextLabel, value: number, shown: number, format: (n: number) -> string, holder: GuiObject }
local counters: { [string]: Counter } = {}

local function counter(key: string, label: TextLabel, holder: GuiObject, format: ((n: number) -> string)?): Counter
	local c: Counter = { label = label, value = 0, shown = 0, format = format or Formula.short, holder = holder }
	counters[key] = c
	return c
end

local function setCounter(key: string, value: number, instant: boolean?)
	local c = counters[key]
	if not c then
		return
	end
	local up = value > c.value + 0.001
	c.value = value
	if instant then
		c.shown = value
		c.label.Text = c.format(value)
	end
	if up and not instant then
		Ui.pop(c.holder, 1.06)
	end
end

------------------------------------------------------------------ placar (moedas, Força, Pique)
local speedBar: Frame
local speedText: TextLabel
local forceRate: TextLabel
local forceMultBadge: Frame
local forceMultText: TextLabel

local function buildScore(root: Frame)
	local col: Frame = Ui.new("Frame", { Name = "Placar", BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(210, 160), Parent = root })

	-- moedas: o adesivo maior, dourado
	local coins = Ui.sticker(col, { size = UDim2.fromOffset(196, 52), rotation = -2, color = C.Cream, radius = 14, shadow = 5, name = "Moedas" })
	Ui.coin(coins, 40, { Position = UDim2.fromOffset(-8, 2), ZIndex = 4 })
	local coinsText = Ui.label(coins, {
		Position = UDim2.fromOffset(40, 0),
		Size = UDim2.new(1, -48, 1, 0),
		Text = "0",
		Font = Ui.Display,
		TextSize = 32,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	})
	counter("coins", coinsText, coins.Parent :: Frame)

	-- Força: punho + número + quanto sobe por segundo
	local force = Ui.sticker(col, { size = UDim2.fromOffset(176, 44), position = UDim2.fromOffset(6, 61), rotation = 1.5, color = C.Cream, radius = 12, shadow = 4, name = "Forca" })
	Ui.fist(force, 34, C.Tomato, { Position = UDim2.fromOffset(-6, 2), ZIndex = 4 })
	local forceText = Ui.label(force, {
		Position = UDim2.fromOffset(34, -2),
		Size = UDim2.new(1, -80, 1, 0),
		Text = "1",
		Font = Ui.Display,
		TextSize = 26,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	})
	counter("force", forceText, force.Parent :: Frame)
	forceRate = Ui.label(force, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(44, 20),
		Text = "+1/s",
		Font = Ui.Display,
		TextSize = 15,
		TextColor3 = C.GrassDeep,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 4,
	})
	forceMultBadge = Ui.sticker(force.Parent :: Frame, { size = UDim2.fromOffset(46, 24), position = UDim2.new(1, 2, 0.5, -12), rotation = 8, color = C.Pink, radius = 12, shadow = 3, stroke = 2, zindex = 6 })
	forceMultText = Ui.label(forceMultBadge, { Size = UDim2.fromScale(1, 1), Text = "×1", Font = Ui.Display, TextSize = 16, TextColor3 = C.White, ZIndex = 8 })
	Ui.textStroke(forceMultText, C.Ink, 1.5)
	;(forceMultBadge.Parent :: Frame).Visible = false

	-- Pique: raio + régua de velocidade pintada de marca-texto
	local pique = Ui.sticker(col, { size = UDim2.fromOffset(176, 44), position = UDim2.fromOffset(2, 112), rotation = -1, color = C.Cream, radius = 12, shadow = 4, name = "Pique" })
	Ui.bolt(pique, 34, C.Sky, { Position = UDim2.fromOffset(-6, 3), ZIndex = 4 })
	local piqueText = Ui.label(pique, {
		Position = UDim2.fromOffset(32, 1),
		Size = UDim2.new(0, 70, 0, 26),
		Text = "0",
		Font = Ui.Display,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	})
	counter("pique", piqueText, pique.Parent :: Frame)
	speedText = Ui.label(pique, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 4),
		Size = UDim2.fromOffset(66, 18),
		Text = "16 km/h",
		Font = Ui.BodyBold,
		TextSize = 13,
		TextColor3 = C.SkyDeep,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 4,
	})
	local track: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(34, 29), Size = UDim2.new(1, -44, 0, 8), BackgroundColor3 = C.Paper, ZIndex = 4, Parent = pique })
	Ui.corner(track, 4)
	Ui.stroke(track, C.Ink, 1.5)
	speedBar = Ui.new("Frame", { Size = UDim2.fromScale(0.05, 1), BackgroundColor3 = C.Sky, ZIndex = 5, Parent = track })
	Ui.corner(speedBar, 4)
	-- tracinhos de régua
	for i = 1, 5 do
		Ui.new("Frame", { Position = UDim2.new(i / 6, 0, 0, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 6, Parent = track })
	end
end

------------------------------------------------------------------ lista de tarefas
type MissionRow = { frame: Frame, check: Frame, tick: TextLabel, text: TextLabel, prog: TextLabel, fill: Frame, id: string }
local missionRows: { MissionRow } = {}
local missionPaper: Frame
local missionsOpen = true

local function buildMissions(root: Frame)
	local holder: Frame = Ui.new("Frame", { Name = "Tarefas", BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 176), Size = UDim2.fromOffset(222, 140), Parent = root })
	missionPaper = Ui.sticker(holder, { size = UDim2.fromScale(1, 1), rotation = 0.8, color = C.Paper, radius = 10, shadow = 4, name = "Lista" })
	Ui.notebook(missionPaper, 34)
	Ui.tape(missionPaper, UDim2.new(0.5, 0, 0, -2), -4, C.Turquoise)
	local header: TextButton = Ui.new("TextButton", {
		Name = "Titulo",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(32, 4),
		Size = UDim2.new(1, -40, 0, 26),
		Text = "TAREFAS DO QUINTAL",
		Font = Ui.Hand,
		TextSize = 17,
		TextColor3 = C.TomatoDeep,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 6,
		Parent = missionPaper,
	})
	Ui.fit(header, 17, 10)
	header.Activated:Connect(function()
		missionsOpen = not missionsOpen
		Ui.sfx("Click")
		Ui.tween(holder, Ui.SMOOTH, { Size = UDim2.fromOffset(222, if missionsOpen then 140 else 32) })
		for _, r in missionRows do
			r.frame.Visible = missionsOpen
		end
	end)
	for i = 1, 3 do
		local row: Frame = Ui.new("Frame", { Name = "Tarefa" .. i, BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 4 + i * 34), Size = UDim2.new(1, -12, 0, 32), ZIndex = 6, Parent = missionPaper })
		local check: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(2, 5), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = C.Cream, ZIndex = 6, Parent = row })
		Ui.corner(check, 4)
		Ui.stroke(check, C.Ink, 1.5, 0.3)
		local tick = Ui.label(check, { Size = UDim2.fromScale(1.6, 1.6), Position = UDim2.fromScale(-0.1, -0.45), Text = "V", Font = Ui.Hand, TextSize = 26, TextColor3 = C.GrassDeep, ZIndex = 7, Visible = false })
		local text = Ui.label(row, {
			Position = UDim2.fromOffset(28, 0),
			Size = UDim2.new(1, -78, 0, 20),
			Text = "",
			Font = Ui.Body,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = C.Ink,
			ZIndex = 6,
		})
		Ui.fit(text, 13, 9)
		local prog = Ui.label(row, {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 0),
			Size = UDim2.fromOffset(48, 20),
			Text = "0/3",
			Font = Ui.Display,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextColor3 = C.InkSoft,
			ZIndex = 6,
		})
		-- marca-texto amarelo por baixo do texto mostra o quanto falta
		local track: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(28, 21), Size = UDim2.new(1, -30, 0, 6), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.88, ZIndex = 5, Parent = row })
		Ui.corner(track, 3)
		local fill: Frame = Ui.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Egg, ZIndex = 5, Parent = track })
		Ui.corner(fill, 3)
		missionRows[i] = { frame = row, check = check, tick = tick, text = text, prog = prog, fill = fill, id = "" }
	end
end

local function refreshMissions(view: Types.ProfileView)
	for i, row in missionRows do
		local m = view.missions[i]
		if not m then
			row.frame.Visible = false
			continue
		end
		row.frame.Visible = missionsOpen
		local t = Missions.get(m.id)
		local changed = row.id ~= m.id
		row.id = m.id
		row.text.Text = if t then Missions.describe(t, m.goal) else m.id
		row.prog.Text = `{Formula.short(m.progress)}/{Formula.short(m.goal)}`
		local k = math.clamp(m.progress / math.max(1, m.goal), 0, 1)
		Ui.tween(row.fill, Ui.SMOOTH, { Size = UDim2.fromScale(k, 1) })
		if changed then
			-- tarefa nova entra deslizando da margem
			row.frame.Position = UDim2.fromOffset(-30, 4 + i * 34)
			Ui.tween(row.frame, Ui.BOUNCY, { Position = UDim2.fromOffset(6, 4 + i * 34) })
			row.tick.Visible = false
		end
	end
end

-- Carimbo "FEITO!" sobre a lista quando uma tarefa é cumprida
function Hud.missionDone(text: string, coins: number, force: number)
	local stamp = Ui.sticker(layer, {
		size = UDim2.fromOffset(250, 76),
		position = UDim2.fromOffset(12 + 111, 176 + 60),
		anchor = Vector2.new(0.5, 0.5),
		rotation = -8,
		color = C.Grass,
		radius = 10,
		shadow = 6,
		zindex = 40,
	})
	local holder = stamp.Parent :: Frame
	local title = Ui.label(stamp, { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 34), Text = "FEITO!", Font = Ui.Comic, TextSize = 36, TextColor3 = C.White, ZIndex = 42 })
	Ui.textStroke(title, C.Ink, 3)
	local sub = Ui.label(stamp, { Position = UDim2.fromOffset(8, 38), Size = UDim2.new(1, -16, 0, 16), Text = text, Font = Ui.Body, TextSize = 13, TextColor3 = C.Ink, ZIndex = 42 })
	Ui.fit(sub, 13, 9)
	local prize = Ui.label(stamp, { Position = UDim2.fromOffset(8, 54), Size = UDim2.new(1, -16, 0, 18), Text = `+{Formula.short(coins)} moedas   +{Formula.short(force)} Força`, Font = Ui.Display, TextSize = 15, TextColor3 = C.Ink, ZIndex = 42 })
	Ui.fit(prize, 15, 10)
	local s = Ui.scaleOf(holder)
	s.Scale = 2.4
	holder.Rotation = -20
	Ui.tween(s, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	Ui.tween(holder, TweenInfo.new(0.22), { Rotation = -8 })
	Ui.sfx("Stinger")
	task.delay(0.22, function()
		Ui.wiggle(missionPaper.Parent :: Frame, 3)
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

local function menuButton(parent: Frame, key: string, text: string, _color: Color3, order: number, _rotation: number): MenuButton
	local holder: Frame = Ui.new("Frame", { Name = "Menu_" .. key, BackgroundTransparency = 1, Size = UDim2.fromOffset(60, 76), LayoutOrder = order, Parent = parent })
	local b = Ui.button(holder, {
		text = "",
		-- todas as placas do menu na mesma cor (azul de placa de rua): a cor própria fica só no ícone
		color = if key == "rebirth" then C.Tomato else C.Sky,
		size = UDim2.fromOffset(56, 58),
		position = UDim2.fromOffset(2, 0),
		radius = 8,
		depth = 5,
		onClick = function()
			local fn = Hud.menu[key]
			if fn then
				fn()
			end
		end,
	})
	local caption = Ui.label(holder, {
		Position = UDim2.fromOffset(-1, 57),
		Size = UDim2.new(1, 2, 0, 16),
		Text = text,
		Font = Ui.Display,
		TextSize = 14,
		TextColor3 = C.White,
		ZIndex = 4,
	})
	Ui.fit(caption, 14, 8)
	Ui.textStroke(caption, C.Ink, 2.5)
	local badge: Frame = Ui.new("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -6, 0, 6),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = C.Tomato,
		Visible = false,
		ZIndex = 10,
		Parent = holder,
	})
	Ui.round(badge)
	Ui.stroke(badge, C.Ink, 1.5, 0.3)
	local bang = Ui.label(badge, { Size = UDim2.fromScale(1, 1), Text = "!", Font = Ui.Display, TextSize = 17, TextColor3 = C.White, ZIndex = 11 })
	Ui.textStroke(bang, C.Ink, 1.5)
	local mb: MenuButton = { button = b, badge = badge, holder = holder }
	menuButtons[key] = mb
	return mb
end

local function buildMenu(root: Frame)
	local row: Frame = Ui.new("Frame", {
		Name = "Menu",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 8),
		Size = UDim2.fromOffset(5 * 64, 80),
		BackgroundTransparency = 1,
		Parent = root,
	})
	Ui.list(row, Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Right)
	local shop = menuButton(row, "shop", "LOJA", C.Egg, 1, -4)
	Ui.fist(shop.button.face, 32, C.Tomato, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), ZIndex = 6 })
	local album = menuButton(row, "album", "ÁLBUM", C.Lilac, 2, 3)
	Ui.egg(album.button.face, 32, C.Cream, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), ZIndex = 6 })
	local reb = menuButton(row, "rebirth", "RENASCER", C.Pink, 3, -2)
	rebirthMultText = Ui.label(reb.button.face, { Size = UDim2.fromScale(1, 1), Text = "×1.5", Font = Ui.Display, TextSize = 19, TextColor3 = C.White, ZIndex = 6 })
	Ui.textStroke(rebirthMultText, C.Ink, 2)
	local gift = menuButton(row, "daily", "PRESENTE", C.Grass, 4, 4)
	giftIcon(gift.button.face, 28)
	local sound = menuButton(row, "sound", "SOM", C.Turquoise, 5, -3)
	noteIcon(sound.button.face, 30)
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
		Size = UDim2.fromOffset(220, 150),
		BackgroundTransparency = 1,
		Parent = root,
	})
	punchButton = Ui.button(corner, {
		text = "",
		color = C.Tomato,
		size = UDim2.fromOffset(104, 110),
		anchor = Vector2.new(1, 1),
		position = UDim2.new(1, 0, 1, 0),
		radius = 52,
		depth = 8,
		sound = "None", -- o som do soco sai do Combat
		onDown = function()
			local fn = Hud.onPunch
			if fn then
				fn()
			end
		end,
	})
	Ui.fist(punchButton.face, 50, C.Cream, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Rotation = -18, ZIndex = 6 })
	local word = Ui.label(punchButton.face, { Position = UDim2.fromScale(0, 0.62), Size = UDim2.fromScale(1, 0.32), Text = "SOCO!", Font = Ui.Comic, TextSize = 26, TextColor3 = C.White, ZIndex = 7 })
	Ui.textStroke(word, C.Ink, 2.5)
	-- três bolinhas do combo: na terceira, sai o Cruzado
	local pips: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(1, -52, 1, -114), Size = UDim2.fromOffset(70, 18), BackgroundTransparency = 1, Parent = corner })
	Ui.list(pips, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	for i = 1, 3 do
		local p: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(14, 14), BackgroundColor3 = C.Cream, BackgroundTransparency = 0.3, LayoutOrder = i, Parent = pips })
		Ui.round(p)
		Ui.stroke(p, C.Ink, 1.5, 0.3)
		comboPips[i] = p
	end

	actionHolder = Ui.new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -112, 1, 4), Size = UDim2.fromOffset(86, 92), BackgroundTransparency = 1, Visible = false, Parent = corner })
	actionButton = Ui.button(actionHolder, {
		text = "PEGAR",
		color = C.Egg,
		size = UDim2.fromOffset(84, 88),
		radius = 42,
		depth = 7,
		textSize = 20,
		sound = "Pick",
		onClick = function()
			local fn = Hud.onAction
			if fn then
				fn()
			end
		end,
	})
	actionButton.label.Position = UDim2.new(0, 6, 0.18, 0)
	actionButton.label.Size = UDim2.new(1, -12, 0.64, 0)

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

-- "pick" | "steal" | "drop" | nil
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
	elseif mode == "pet" then
		text, color = "CARINHO", C.Pink
	end
	actionButton.setText(text)
	actionButton.setColor(color)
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

------------------------------------------------------------------ recadinhos
local toastColumn: Frame
local toastCount = 0

function Hud.toast(text: string, color: Color3?)
	toastCount += 1
	local id = toastCount
	local col = color or C.Egg
	local lightText = col == C.Tomato or col == C.Lilac or col == C.SkyDeep or col == C.TurquoiseDeep
	local width = math.clamp(80 + utf8.len(text) :: number * 8, 180, 460)
	local holder: Frame = Ui.new("Frame", { Name = "Recado" .. id, BackgroundTransparency = 1, Size = UDim2.fromOffset(width, 42), LayoutOrder = -id, Parent = toastColumn })
	local paper = Ui.sticker(holder, {
		size = UDim2.fromScale(1, 1),
		color = col,
		rotation = (math.random() - 0.5) * 4,
		radius = 10,
		shadow = 4,
	})
	Ui.tape(paper, UDim2.new(0, 10, 0, 2), -30, C.Cream)
	local l = Ui.label(paper, {
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Text = text,
		Font = Ui.Display,
		TextSize = 18,
		TextColor3 = if lightText then C.White else C.Ink,
		ZIndex = 4,
	})
	Ui.fit(l, 18, 11)
	if lightText then
		Ui.textStroke(l, C.Ink, 2)
	end
	local s = Ui.scaleOf(holder)
	s.Scale = 0.4
	Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
	-- no máximo 3 na tela
	local all: { Frame } = {}
	for _, ch in toastColumn:GetChildren() do
		if ch:IsA("Frame") then
			table.insert(all, ch)
		end
	end
	table.sort(all, function(a: Frame, b: Frame)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for i = 4, #all do
		all[i]:Destroy()
	end
	task.delay(3.2, function()
		if holder.Parent then
			local t = Ui.tween(s, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0 })
			t.Completed:Wait()
			holder:Destroy()
		end
	end)
end

------------------------------------------------------------------ seta para o ninho
local compass: Frame
local compassArrow: Frame
local compassText: TextLabel

local function buildCompass(root: Frame)
	compass = Ui.new("Frame", { Name = "SetaNinho", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(120, 96), BackgroundTransparency = 1, Visible = false, Parent = root })
	compassArrow = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromOffset(56, 56), BackgroundTransparency = 1, ZIndex = 20, Parent = compass })
	-- seta desenhada: haste + duas pontas
	local stem: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromOffset(14, 34), BackgroundColor3 = C.Egg, ZIndex = 20, Parent = compassArrow })
	Ui.corner(stem, 4)
	Ui.stroke(stem, C.Ink, 1.5, 0.3)
	for _, r in { 45, -45 } do
		local wing: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, if r > 0 then -9 else 9, 0, 2),
			Size = UDim2.fromOffset(14, 32),
			Rotation = r,
			BackgroundColor3 = C.Egg,
			ZIndex = 21,
			Parent = compassArrow,
		})
		Ui.corner(wing, 4)
		Ui.stroke(wing, C.Ink, 1.5, 0.3)
	end
	local tag = Ui.sticker(compass, { size = UDim2.fromOffset(116, 30), position = UDim2.new(0, 2, 1, -32), color = C.Cream, radius = 8, shadow = 3, stroke = 2, zindex = 20 })
	compassText = Ui.label(tag, { Size = UDim2.fromScale(1, 1), Text = "SEU NINHO", Font = Ui.Display, TextSize = 15, ZIndex = 22 })
end

local function nestCenter(): Vector3?
	local nest = State.myNest()
	local deck = nest and nest:FindFirstChild("Deck")
	return if deck and deck:IsA("BasePart") then deck.Position else nil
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
	compassText.Text = `SEU NINHO · {math.floor(dist)}m`
	local vp = cam.ViewportSize
	local sp, onScreen = cam:WorldToViewportPoint(target + Vector3.new(0, 10, 0))
	local s = screen.scale()
	local inset = screen.gui.AbsolutePosition
	local w, h = vp.X / s, vp.Y / s
	local t = os.clock()
	if onScreen and sp.X > 40 and sp.X < vp.X - 40 and sp.Y > 60 and sp.Y < vp.Y - 60 then
		-- em cima do ninho, quicando, apontando para baixo
		compass.Position = UDim2.fromOffset((sp.X - inset.X) / s, (sp.Y - inset.Y) / s - 30 + math.sin(t * 6) * 6)
		compassArrow.Rotation = 180
	else
		-- na borda da tela, apontando para onde ele está
		local center = Vector2.new(w / 2, h / 2)
		local dir = Vector2.new(sp.X / s - center.X, sp.Y / s - center.Y)
		if sp.Z < 0 then
			dir = -dir
		end
		if dir.Magnitude < 1 then
			dir = Vector2.new(0, -1)
		end
		dir = dir.Unit
		local rx, ry = w / 2 - 90, h / 2 - 80
		local k = math.min(rx / math.max(math.abs(dir.X), 0.001), ry / math.max(math.abs(dir.Y), 0.001))
		local pos = center + dir * k
		compass.Position = UDim2.fromOffset(pos.X, pos.Y)
		compassArrow.Rotation = math.deg(math.atan2(dir.X, -dir.Y)) + 180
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
	forceRate.Text = if view.mult < 1000 then `+{multText(view.mult)}/s` else `+{Formula.short(view.mult)}/s`
	local multHolder = forceMultBadge.Parent :: Frame
	multHolder.Visible = view.mult > 1.01
	forceMultText.Text = "×" .. multText(view.mult)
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
	toastColumn = Ui.new("Frame", {
		Name = "Recados",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 90),
		Size = UDim2.fromOffset(460, 150),
		BackgroundTransparency = 1,
		Parent = root,
	})
	Ui.list(toastColumn, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center)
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
		local G = Config.Growth
		local k = (v - G.BaseWalkSpeed * G.CarrySpeedFactor) / (G.BaseWalkSpeed + G.MaxExtraSpeed - G.BaseWalkSpeed * G.CarrySpeedFactor)
		Ui.tween(speedBar, Ui.SMOOTH, { Size = UDim2.fromScale(math.clamp(k, 0.05, 1), 1) })
		speedBar.BackgroundColor3 = if k > 0.75 then C.Tomato elseif k > 0.4 then C.Egg else C.Sky
		-- 1 stud ≈ 0,28 m: o número em km/h fica divertido sem ser absurdo
		speedText.Text = `{math.floor(v * 1.8)} km/h`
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

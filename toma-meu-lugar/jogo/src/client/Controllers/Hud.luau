--!strict
-- A tela durante o programa, como uma transmissão de TV: placar com o relógio no topo,
-- crachá de participante pendurado, seu nível e Aplausos, botões de auditório na lateral,
-- tarjas de notícia (o que acabou de acontecer), avisos, faixas grandes e o voo dos Aplausos.
--
-- Hud.mount monta tudo sem depender de jogador nem de rede (dá para fotografar no servidor);
-- Hud.init liga os sinais de verdade.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local Net = require(ReplicatedStorage.Shared.Net)
local Config = require(ReplicatedStorage.Shared.Config)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)

local C = Ui.Colors

local Hud = {}

local screen: Ui.Screen
local overlay: Ui.Screen
Hud.screen = nil :: Ui.Screen?
Hud.overlay = nil :: Ui.Screen?

-- o que a tela mostra; no jogo vem do State, nas fotos vem de Hud.preview
export type Snapshot = {
	round: string,
	timeLeft: number,
	alive: number,
	finishers: number,
	role: string,
	section: string,
	bib: number,
}

local STATE_TEXT: { [string]: string } = {
	waiting = "ESPERANDO",
	intermission = "INTERVALO",
	countdown = "PREPARA…",
	running = "VALENDO",
	results = "RESULTADO",
}
local STATE_COLOR: { [string]: Color3 } = {
	waiting = C.Lilac,
	intermission = C.Butter,
	countdown = C.HotPink,
	running = C.Danger,
	results = C.Gold,
}

local ROLE_INFO: { [string]: { title: string, sub: string, color: Color3 } } = {
	lobby = { title = "PLATEIA", sub = "a próxima já vem", color = C.Lilac },
	runner = { title = "CORREDOR", sub = "vá até o troféu", color = C.HotPink },
	eco = { title = "ECO", sub = "derrube e tome o lugar", color = C.Eco },
	finished = { title = "CHEGOU!", sub = "assista do camarote", color = C.Gold },
}

-- ===================== placar (relógio) =====================
local board: Frame
local boardState: TextLabel
local boardStateTab: Frame
local boardTime: TextLabel
local boardBar: Frame
local aliveText: TextLabel
local finText: TextLabel
local sectionText: TextLabel
local sectionPill: Frame
local lastTickSecond = -1
local wasUrgent = false
local lastSection = ""

local function statChip(parent: Instance, y: number, color: Color3): TextLabel
	local chip: Frame = Ui.new("Frame", {
		Position = UDim2.new(1, -112, 0, y),
		Size = UDim2.fromOffset(102, 24),
		BackgroundColor3 = color,
		Parent = parent,
	})
	Ui.round(chip)
	Ui.stroke(chip, C.Night, 2)
	local label = Ui.label(chip, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -12, 1, -6),
		Font = Ui.BodyBold,
		TextSize = 14,
		TextColor3 = C.Night,
		Text = "",
	})
	Ui.fit(label, 14)
	return label
end

local function buildBoard()
	local holder: Frame = Ui.new("Frame", {
		Name = "Placar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 22),
		Size = UDim2.fromOffset(310, 74),
		BackgroundTransparency = 1,
		Parent = screen.root,
	})
	board = Ui.new("Frame", {
		Name = "Board",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.Night,
		BackgroundTransparency = 0.04,
		ClipsDescendants = false,
		Parent = holder,
	})
	Ui.corner(board, 18)
	Ui.stroke(board, C.HotPink, 3)
	Ui.gradient(board, Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 130, 170), 90)
	-- abas presas no topo: AO VIVO + estado da rodada
	Ui.liveTag(holder, { Position = UDim2.fromOffset(14, -14), ZIndex = 4 })
	boardStateTab = Ui.new("Frame", {
		Name = "StateTab",
		Position = UDim2.fromOffset(114, -14),
		Size = UDim2.fromOffset(132, 24),
		BackgroundColor3 = C.Danger,
		ZIndex = 4,
		Parent = holder,
	})
	Ui.round(boardStateTab)
	Ui.stroke(boardStateTab, C.Night, 2.5)
	boardState = Ui.label(boardStateTab, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -14, 1, -4),
		Font = Ui.Display,
		TextSize = 16,
		TextColor3 = C.Night,
		Text = "…",
		ZIndex = 5,
	})
	Ui.fit(boardState, 16)
	boardTime = Ui.label(board, {
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(1, -120, 0, 50),
		Font = Ui.Display,
		TextSize = 50,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "0:00",
	})
	Ui.textStroke(boardTime, C.Night, 3)
	aliveText = statChip(board, 12, C.Mint)
	finText = statChip(board, 40, C.Butter)
	-- barra de tempo: encolhe até o fim da rodada
	local track: Frame = Ui.new("Frame", {
		Name = "TimeTrack",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.new(1, -28, 0, 5),
		BackgroundColor3 = Color3.fromRGB(60, 40, 80),
		Parent = board,
	})
	Ui.round(track)
	boardBar = Ui.new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.HotPink,
		Parent = track,
	})
	Ui.round(boardBar)
	Ui.gradient(boardBar, C.Butter, C.HotPink, 0)
	-- faixa do quadro atual, pendurada embaixo do placar
	sectionPill = Ui.new("Frame", {
		Name = "Quadro",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, -2),
		Size = UDim2.fromOffset(250, 26),
		BackgroundColor3 = C.Lilac,
		Parent = holder,
	})
	Ui.corner(sectionPill, 10)
	Ui.stroke(sectionPill, C.Night, 2.5)
	sectionText = Ui.label(sectionPill, {
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.fromOffset(6, 0),
		Font = Ui.BodyBold,
		TextSize = 14,
		TextColor3 = C.Night,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = "",
	})
end

-- ===================== crachá de participante =====================
local badge: Frame
local badgeTitle: TextLabel
local badgeSub: TextLabel
local badgeNumber: TextLabel
local badgeTop: Frame

local function buildBadge()
	local hanger: Frame = Ui.new("Frame", {
		Name = "Cracha",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 4),
		Size = UDim2.fromOffset(184, 112),
		BackgroundTransparency = 1,
		Parent = screen.root,
	})
	-- cordão
	for _, x in { 0.32, 0.68 } do
		Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(x, 0),
			Size = UDim2.fromOffset(4, 22),
			BackgroundColor3 = C.HotPink,
			BorderSizePixel = 0,
			Parent = hanger,
		})
	end
	badge = Ui.new("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 18),
		Size = UDim2.fromOffset(176, 88),
		BackgroundColor3 = C.Cream,
		Rotation = 3,
		Parent = hanger,
	})
	Ui.corner(badge, 12)
	Ui.stroke(badge, C.Night, 3)
	badgeTop = Ui.new("Frame", {
		Name = "Top",
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = C.HotPink,
		Parent = badge,
	})
	Ui.corner(badgeTop, 12)
	-- esconde o arredondado de baixo da faixa
	Ui.new("Frame", {
		Position = UDim2.new(0, 0, 1, -10),
		Size = UDim2.new(1, 0, 0, 10),
		BackgroundColor3 = C.HotPink,
		BorderSizePixel = 0,
		Name = "Fill",
		Parent = badgeTop,
	})
	-- furo do crachá
	local hole: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.33),
		Size = UDim2.fromOffset(26, 7),
		BackgroundColor3 = C.Night,
		ZIndex = 3,
		Parent = badgeTop,
	})
	Ui.round(hole)
	badgeTitle = Ui.label(badge, {
		Position = UDim2.fromOffset(10, 34),
		Size = UDim2.new(1, -72, 0, 26),
		Font = Ui.Display,
		TextSize = 24,
		TextColor3 = C.Night,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextScaled = true,
		TextWrapped = true,
		Text = "PLATEIA",
	})
	badgeSub = Ui.label(badge, {
		Position = UDim2.fromOffset(10, 61),
		Size = UDim2.new(1, -70, 0, 22),
		Font = Ui.BodyBold,
		TextSize = 11,
		TextColor3 = C.StoneDark,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "",
	})
	Ui.fit(badgeSub, 11, 7)
	-- número do participante, grande, à direita
	local numBox: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 36),
		Size = UDim2.fromOffset(48, 44),
		BackgroundColor3 = C.Night,
		Parent = badge,
	})
	Ui.corner(numBox, 10)
	Ui.label(numBox, {
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(1, 0, 0, 12),
		Font = Ui.BodyBold,
		TextSize = 9,
		TextColor3 = C.Pink,
		Text = "Nº",
	})
	badgeNumber = Ui.label(numBox, {
		Position = UDim2.fromOffset(0, 12),
		Size = UDim2.new(1, 0, 1, -14),
		Font = Ui.Display,
		TextSize = 26,
		TextColor3 = C.Cream,
		Text = "00",
	})
	-- balança devagar, como se estivesse pendurado
	TweenService:Create(badge, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Rotation = -2 }):Play()
end

local function showRole(role: string, bib: number)
	local info = ROLE_INFO[role] or ROLE_INFO.lobby
	badgeTitle.Text = info.title
	badgeSub.Text = info.sub
	badgeNumber.Text = string.format("%02d", bib % 100)
	badgeTop.BackgroundColor3 = info.color
	local fill = badgeTop:FindFirstChild("Fill")
	if fill and fill:IsA("Frame") then
		fill.BackgroundColor3 = info.color
	end
end

-- ===================== perfil (nível + Aplausos) =====================
local levelLabel: TextLabel
local xpFill: Frame
local xpText: TextLabel
local coinLabel: TextLabel
local coinPill: Frame
local coinIcon: Frame
local vipTag: Frame
local shownCoins = 0
local coinValue: NumberValue

local function buildProfile(displayName: string)
	local card = Ui.plaque(screen.root, UDim2.fromOffset(236, 62), {
		Name = "Perfil",
		Position = UDim2.fromOffset(12, 10),
		Rotation = -1.5,
	})
	-- estrela de nível: um quadrado girado (losango) com o número
	local star: Frame = Ui.new("Frame", {
		Name = "Nivel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(34, 31),
		Size = UDim2.fromOffset(44, 44),
		Rotation = 45,
		BackgroundColor3 = C.Mint,
		Parent = card,
	})
	Ui.corner(star, 10)
	Ui.stroke(star, C.Night, 3)
	Ui.gradient(star, Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 200, 190), 45)
	levelLabel = Ui.label(card, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(34, 31),
		Size = UDim2.fromOffset(44, 44),
		Font = Ui.Display,
		TextSize = 24,
		TextColor3 = C.Cream,
		Text = "1",
		ZIndex = 3,
	})
	Ui.textStroke(levelLabel, C.Night, 2.5)
	Ui.label(card, {
		Position = UDim2.fromOffset(66, 8),
		Size = UDim2.new(1, -120, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Ui.BodyBold,
		TextSize = 15,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = displayName,
	})
	vipTag = Ui.new("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 8),
		Size = UDim2.fromOffset(46, 18),
		BackgroundColor3 = C.Gold,
		Visible = false,
		Parent = card,
	})
	Ui.round(vipTag)
	Ui.stroke(vipTag, C.Night, 2)
	Ui.label(vipTag, { Size = UDim2.fromScale(1, 1), Font = Ui.BodyBold, TextSize = 10, TextColor3 = C.Night, Text = "VIP" })
	local bar: Frame = Ui.new("Frame", {
		Name = "XpBar",
		Position = UDim2.fromOffset(66, 32),
		Size = UDim2.new(1, -78, 0, 18),
		BackgroundColor3 = C.Night,
		ClipsDescendants = true,
		Parent = card,
	})
	Ui.round(bar)
	Ui.stroke(bar, C.Night, 2)
	xpFill = Ui.new("Frame", {
		Size = UDim2.fromScale(0.3, 1),
		BackgroundColor3 = C.HotPink,
		Parent = bar,
	})
	Ui.round(xpFill)
	Ui.gradient(xpFill, C.Pink, C.HotPink, 0)
	xpText = Ui.label(bar, {
		Size = UDim2.fromScale(1, 1),
		Font = Ui.BodyBold,
		TextSize = 11,
		Text = "",
		ZIndex = 3,
	})
	Ui.textStroke(xpText, C.Night, 1.5)

	coinPill = Ui.new("Frame", {
		Name = "Aplausos",
		Position = UDim2.fromOffset(14, 80),
		Size = UDim2.fromOffset(150, 38),
		BackgroundColor3 = C.Night,
		BackgroundTransparency = 0.04,
		Parent = screen.root,
	})
	Ui.round(coinPill)
	Ui.stroke(coinPill, C.Gold, 3)
	coinIcon = Ui.spark(coinPill, 34, { Position = UDim2.fromOffset(3, 2) })
	coinLabel = Ui.label(coinPill, {
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Font = Ui.Display,
		TextSize = 24,
		TextColor3 = C.Butter,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "0",
	})
	Ui.textStroke(coinLabel, C.Night, 2)

	-- número que "conta" até o valor novo, em vez de pular
	coinValue = Ui.new("NumberValue", { Value = 0 })
	coinValue.Changed:Connect(function(v)
		coinLabel.Text = Ui.fmt(v)
	end)
end

local function refreshProfile(view: any, old: any)
	levelLabel.Text = tostring(view.level)
	local ratio = if view.xpForNext > 0 then view.xpInLevel / view.xpForNext else 0
	Ui.tween(xpFill, Ui.SMOOTH, { Size = UDim2.fromScale(math.clamp(ratio, 0.06, 1), 1) })
	xpText.Text = `{view.xpInLevel}/{view.xpForNext} XP`
	vipTag.Visible = view.vip == true
	if view.faiscas ~= shownCoins then
		local up = view.faiscas > shownCoins
		shownCoins = view.faiscas
		local info = TweenInfo.new(if old then 0.9 else 0.01, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(coinValue, info, { Value = view.faiscas }):Play()
		if not old then
			coinLabel.Text = Ui.fmt(view.faiscas)
		end
		if old then
			Ui.pop(coinPill, if up then 1.15 else 0.92)
		end
	end
	if old and view.level > old.level then
		Ui.pop(levelLabel, 1.5)
	end
end

-- ===================== botões laterais =====================
local sideColumn: Frame
export type SideButton = { button: Ui.Button, setBadge: (on: boolean) -> () }

function Hud.addSideButton(text: string, color: Color3, order: number, onClick: () -> ()): SideButton
	local btn = Ui.button(sideColumn, {
		text = text,
		color = color,
		size = UDim2.fromOffset(112, 48),
		textSize = 18,
		layoutOrder = order,
		onClick = onClick,
	})
	local dot: Frame = Ui.new("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0, 4, 0, 4),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = C.Danger,
		Visible = false,
		ZIndex = 5,
		Parent = btn.root,
	})
	Ui.round(dot)
	Ui.stroke(dot, C.Cream, 2)
	Ui.label(dot, { Size = UDim2.fromScale(1, 1), Text = "!", Font = Ui.Display, TextSize = 15, ZIndex = 6 })
	local pulse: Tween? = nil
	return {
		button = btn,
		setBadge = function(on: boolean)
			dot.Visible = on
			if on and not pulse then
				local s = Ui.scaleOf(dot)
				local t = TweenService:Create(s, TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.25 })
				t:Play()
				pulse = t
			elseif not on and pulse then
				pulse:Cancel()
				pulse = nil
			end
		end,
	}
end

local musicBtn: Ui.Button

local function buildSide()
	sideColumn = Ui.new("Frame", {
		Name = "Side",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.56, 0),
		Size = UDim2.fromOffset(116, 200),
		BackgroundTransparency = 1,
		Parent = screen.root,
	})
	Ui.list(sideColumn, Enum.FillDirection.Vertical, 10, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	-- liga/desliga música (ao lado dos Aplausos)
	musicBtn = Ui.button(screen.root, {
		text = "♪",
		color = C.Lilac,
		size = UDim2.fromOffset(42, 42),
		position = UDim2.fromOffset(172, 78),
		textSize = 22,
		radius = 21,
		depth = 4,
	})
	musicBtn.face.Activated:Connect(function()
		local on = not Audio.musicOn()
		Audio.setMusic(on)
		musicBtn.setColor(if on then C.Lilac else Color3.fromRGB(100, 92, 110))
		musicBtn.setText(if on then "♪" else "×")
	end)
end

function Hud.setSideVisible(on: boolean)
	sideColumn.Visible = on
end

-- ===================== tarjas (acontecimentos) =====================
local feed: Frame
local feedCount = 0

-- Tarja de telejornal: bloco colorido com a "editoria" e a frase no creme
function Hud.feed(text: string, color: Color3?)
	feedCount += 1
	local row: Frame = Ui.new("Frame", {
		Name = "Tarja",
		Size = UDim2.fromOffset(256, 26),
		BackgroundTransparency = 1,
		LayoutOrder = -feedCount,
		Parent = feed,
	})
	local body: Frame = Ui.new("Frame", {
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.Cream,
		BackgroundTransparency = 0.04,
		Parent = row,
	})
	Ui.corner(body, 8)
	Ui.stroke(body, C.Night, 2)
	local tag: Frame = Ui.new("Frame", {
		Size = UDim2.new(0, 10, 1, 0),
		BackgroundColor3 = color or C.HotPink,
		Parent = body,
	})
	Ui.corner(tag, 8)
	local label = Ui.label(body, {
		Position = UDim2.fromOffset(16, 3),
		Size = UDim2.new(1, -24, 1, -6),
		Font = Ui.Body,
		TextSize = 13,
		TextColor3 = C.Night,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = text,
	})
	Ui.fit(label, 13, 9)
	-- entra deslizando da esquerda, como tarja de TV
	body.Position = UDim2.fromOffset(-280, 0)
	Ui.tween(body, Ui.SMOOTH, { Position = UDim2.fromOffset(0, 0) })
	local rows: { Frame } = {}
	for _, child in feed:GetChildren() do
		if child:IsA("Frame") then
			table.insert(rows, child)
		end
	end
	table.sort(rows, function(a: Frame, b: Frame)
		return a.LayoutOrder > b.LayoutOrder
	end)
	for i = 4, #rows do
		rows[i]:Destroy()
	end
	task.delay(7, function()
		if row.Parent then
			local t = Ui.tween(body, Ui.SMOOTH, { Position = UDim2.fromOffset(-280, 0) })
			Ui.tween(label, Ui.SMOOTH, { TextTransparency = 1 })
			t.Completed:Wait()
			row:Destroy()
		end
	end)
end

local function buildFeed()
	feed = Ui.new("Frame", {
		Name = "Tarjas",
		Position = UDim2.new(0, 14, 0, 128),
		Size = UDim2.fromOffset(260, 100),
		BackgroundTransparency = 1,
		Parent = screen.root,
	})
	Ui.list(feed, Enum.FillDirection.Vertical, 5, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
end

-- ===================== avisos curtos =====================
local toastHolder: Frame

function Hud.toast(text: string, color: Color3?)
	local c = color or C.HotPink
	local t: Frame = Ui.new("Frame", {
		Name = "Aviso",
		Size = UDim2.fromOffset(340, 40),
		BackgroundColor3 = C.Night,
		BackgroundTransparency = 0.04,
		Parent = toastHolder,
	})
	Ui.corner(t, 14)
	Ui.stroke(t, c, 3)
	local stripe: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.new(0, 6, 1, -14),
		BackgroundColor3 = c,
		Parent = t,
	})
	Ui.round(stripe)
	local label = Ui.label(t, {
		Size = UDim2.new(1, -34, 1, 0),
		Position = UDim2.fromOffset(22, 0),
		Font = Ui.BodyBold,
		TextSize = 15,
		TextColor3 = C.Cream,
		TextWrapped = true,
		Text = text,
	})
	local s = Ui.scaleOf(t)
	s.Scale = 0.5
	Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
	Audio.play("Indicator", 0.35)
	task.delay(3.2, function()
		local out = Ui.tween(s, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.6 })
		Ui.tween(label, Ui.FAST, { TextTransparency = 1 })
		out.Completed:Wait()
		t:Destroy()
	end)
end

-- ===================== faixa central (cartela de programa) =====================
local bannerHolder: Frame
local bannerSeq = 0

export type BannerOptions = { sub: string?, color: Color3?, size: number?, duration: number?, rays: boolean? }

function Hud.banner(text: string, opt: BannerOptions?)
	local o: BannerOptions = opt or {}
	bannerSeq += 1
	local mySeq = bannerSeq
	for _, child in bannerHolder:GetChildren() do
		child:Destroy()
	end
	local color = o.color or C.HotPink
	local size = o.size or 72
	local group: CanvasGroup = Ui.new("CanvasGroup", {
		Name = "Cartela",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.46),
		Size = UDim2.fromOffset(760, 300),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		Parent = bannerHolder,
	})
	if o.rays then
		-- raios de palco girando atrás do texto (vitória, nível novo)
		for i = 0, 7 do
			local ray: Frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(700, 30),
				BackgroundColor3 = if i % 2 == 0 then color else C.Cream,
				BackgroundTransparency = 0.5,
				Rotation = i * 22.5,
				Parent = group,
			})
			local g = Ui.gradient(ray, Color3.new(1, 1, 1), Color3.new(1, 1, 1), 0)
			g.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1),
			})
			TweenService:Create(ray, TweenInfo.new(6, Enum.EasingStyle.Linear), { Rotation = ray.Rotation + 90 }):Play()
		end
	end
	-- placa torta atrás do texto, como cartela de abertura de quadro
	local plate: Frame = Ui.new("Frame", {
		Name = "Placa",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, if o.sub then 0.43 else 0.5),
		Size = UDim2.fromOffset(math.min(720, 120 + #text * size * 0.55), size + 26),
		Rotation = -3,
		BackgroundColor3 = C.Night,
		BackgroundTransparency = 0.12,
		Parent = group,
	})
	Ui.corner(plate, 20)
	Ui.stroke(plate, color, 4)
	local main = Ui.label(group, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, if o.sub then 0.43 else 0.5),
		Size = UDim2.fromOffset(720, size + 10),
		Rotation = -3,
		Font = Ui.Display,
		TextSize = size,
		TextColor3 = color,
		Text = text,
		ZIndex = 3,
	})
	Ui.textStroke(main, C.Night, 5)
	if o.sub then
		local subBox: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.43, size / 2 + 18),
			Size = UDim2.fromOffset(math.min(640, 60 + #o.sub * 11), 36),
			BackgroundColor3 = C.Cream,
			ZIndex = 3,
			Parent = group,
		})
		Ui.corner(subBox, 12)
		Ui.stroke(subBox, C.Night, 3)
		Ui.label(subBox, {
			Size = UDim2.new(1, -16, 1, 0),
			Position = UDim2.fromOffset(8, 0),
			Font = Ui.BodyBold,
			TextSize = 17,
			TextColor3 = C.Night,
			TextWrapped = true,
			Text = o.sub,
			ZIndex = 4,
		})
	end
	local s = Ui.scaleOf(group)
	s.Scale = 2.2
	group.GroupTransparency = 1
	Ui.tween(s, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	Ui.tween(group, TweenInfo.new(0.2), { GroupTransparency = 0 })
	task.delay(o.duration or 1.6, function()
		if bannerSeq ~= mySeq or not group.Parent then
			return
		end
		Ui.tween(s, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.7 })
		local t = Ui.tween(group, TweenInfo.new(0.25), { GroupTransparency = 1 })
		t.Completed:Wait()
		if group.Parent then
			group:Destroy()
		end
	end)
end

-- ===================== flash de borda =====================
local vignette: Frame
local vignetteTween: Tween? = nil

function Hud.flash(color: Color3, strength: number?)
	local running = vignetteTween
	if running then
		running:Cancel()
	end
	vignette.BackgroundColor3 = color
	vignette.BackgroundTransparency = 1 - (strength or 0.5)
	local t = TweenService:Create(vignette, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
	vignetteTween = t
	t:Play()
end

-- ===================== Aplausos voando até o contador =====================
function Hud.flyReward(amount: number, fromScreen: Vector2?)
	if amount <= 0 then
		return
	end
	local scale = screen.scale()
	local origin = screen.root.AbsolutePosition
	local viewport = screen.gui.AbsoluteSize
	local start = ((fromScreen or Vector2.new(viewport.X * 0.5, viewport.Y * 0.55)) - origin) / scale
	local target = (coinIcon.AbsolutePosition + coinIcon.AbsoluteSize / 2 - origin) / scale
	local count = math.clamp(math.floor(amount / 8), 4, 12)
	for i = 1, count do
		task.delay(i * 0.045, function()
			local coin = Ui.spark(screen.root, 28, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(start.X, start.Y),
				ZIndex = 50,
			})
			local scatter = start + Vector2.new(math.random(-110, 110), math.random(-90, 40))
			local t1 = Ui.tween(coin, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(scatter.X, scatter.Y) })
			t1.Completed:Wait()
			local t2 = Ui.tween(coin, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromOffset(target.X, target.Y),
				Size = UDim2.fromOffset(18, 18),
			})
			t2.Completed:Wait()
			coin:Destroy()
			if i % 2 == 0 then
				Audio.play("Coin", 0.25, 1 + i * 0.03)
			end
		end)
	end
	local plus = Ui.label(screen.root, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(start.X, start.Y - 30),
		Size = UDim2.fromOffset(240, 50),
		Font = Ui.Display,
		TextSize = 42,
		TextColor3 = C.Butter,
		Text = "+" .. Ui.fmt(amount),
		ZIndex = 51,
	})
	Ui.textStroke(plus, C.Night, 3)
	Ui.pop(plus, 1.6)
	Ui.tween(plus, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(start.X, start.Y - 110), TextTransparency = 1 })
	local st = plus:FindFirstChildOfClass("UIStroke")
	if st then
		Ui.tween(st, TweenInfo.new(1.1), { Transparency = 1 })
	end
	task.delay(1.2, function()
		plus:Destroy()
	end)
end

-- ===================== quadro atual (pela posição na pista) =====================
type Section = { title: string, z0: number }
local sections: { Section } = {}

local function loadSections()
	local raw = ReplicatedStorage:GetAttribute("Sections")
	if typeof(raw) ~= "string" then
		return
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if ok and typeof(data) == "table" then
		local list: { Section } = {}
		for _, s in data do
			if typeof(s) == "table" and typeof(s.title) == "string" and typeof(s.z0) == "number" then
				table.insert(list, { title = s.title, z0 = s.z0 })
			end
		end
		table.sort(list, function(a: Section, b: Section): boolean
			return a.z0 < b.z0
		end)
		sections = list
	end
end

local function sectionAt(z: number): string
	local found = ""
	for i, s in sections do
		if z >= s.z0 - 4 then
			found = `QUADRO {i} · {string.upper(s.title)}`
		end
	end
	return found
end

-- ===================== desenho a partir de um retrato =====================
local lastRole = ""
local roundTotal = Config.Round.RunSeconds

function Hud.render(snap: Snapshot)
	local s = snap.round
	local left = snap.timeLeft
	boardState.Text = STATE_TEXT[s] or string.upper(s)
	boardStateTab.BackgroundColor3 = STATE_COLOR[s] or C.Lilac
	boardTime.Text = if left > 0 then Ui.clock(left) else "--:--"
	local total = if s == "running" then roundTotal elseif s == "intermission" then Config.Round.IntermissionSeconds else math.max(left, 1)
	boardBar.Size = UDim2.fromScale(math.clamp(left / total, 0, 1), 1)
	local urgent = s == "running" and left > 0 and left <= 10
	boardTime.TextColor3 = if urgent then C.Danger else C.Cream
	if urgent and not wasUrgent then
		Audio.play("Hurry", 0.6)
	end
	wasUrgent = urgent
	if urgent then
		local sec = math.ceil(left)
		if sec ~= lastTickSecond then
			lastTickSecond = sec
			Audio.play("Tick", 0.35, 1.2)
			Ui.pop(boardTime, 1.25)
		end
	end
	aliveText.Text = `{snap.alive} NA PISTA`
	finText.Text = if snap.finishers == 1 then "1 CHEGOU" else `{snap.finishers} CHEGARAM`
	local sec = snap.section
	if sec == "" then
		sec = if snap.role == "eco" and s == "running"
			then "CABINE DOS ECOS · escolha o canal"
			elseif snap.role == "finished" and s == "running" then "CAMAROTE · torça ou vaie"
			elseif s == "intermission" then "CAMARIM ABERTO · troque o visual"
			elseif s == "results" then "PÓDIO · aplausos para quem chegou"
			elseif s == "countdown" then "LUZES, CÂMERA…"
			else "BASTIDORES · chame mais gente"
	end
	if sec ~= lastSection then
		lastSection = sec
		sectionText.Text = sec
		Ui.pop(sectionPill, 1.12)
	end
	if snap.role ~= lastRole then
		lastRole = snap.role
		showRole(snap.role, snap.bib)
		Ui.pop(badge, 1.2)
	end
end

local function liveSnapshot(): Snapshot
	local _, _, root = State.character()
	local section = ""
	local role = State.role()
	if root and (role == "runner") then
		section = sectionAt(root.Position.Z)
	end
	local lp = Players.LocalPlayer
	return {
		round = State.round(),
		timeLeft = State.timeLeft(),
		alive = State.alive(),
		finishers = State.finishers(),
		role = role,
		section = section,
		bib = if lp then lp.UserId % 97 + 1 else 7,
	}
end

-- Monta a tela inteira (sem sinais de jogo). Usado pelo init e pelas fotos.
function Hud.mount(displayName: string)
	shownCoins = -1
	screen = Ui.screen("Programa_HUD", 5)
	overlay = Ui.screen("Programa_Overlay", 20, true)
	Hud.screen = screen
	Hud.overlay = overlay
	local modal = Ui.screen("Programa_Janelas", 30)
	Ui.setModalLayer(modal.root)

	vignette = Ui.new("Frame", {
		Name = "Vignette",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.Danger,
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = overlay.gui, -- fora da raiz escalada: cobre a tela toda
	})
	local vg = Ui.gradient(vignette, Color3.new(1, 1, 1), Color3.new(1, 1, 1), 0)
	vg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.22, 0.85),
		NumberSequenceKeypoint.new(0.78, 0.85),
		NumberSequenceKeypoint.new(1, 0),
	})

	buildBoard()
	buildBadge()
	buildProfile(displayName)
	buildSide()
	buildFeed()
	toastHolder = Ui.new("Frame", {
		Name = "Avisos",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 136),
		Size = UDim2.fromOffset(360, 140),
		BackgroundTransparency = 1,
		Parent = screen.root,
	})
	Ui.list(toastHolder, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	bannerHolder = Ui.new("Frame", {
		Name = "Cartelas",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = overlay.root,
	})
end

-- Para as fotos: desenha um retrato inventado e um perfil.
function Hud.preview(snap: Snapshot, profile: any)
	Hud.render(snap)
	refreshProfile(profile, nil)
end

function Hud.init()
	local lp = Players.LocalPlayer
	Hud.mount(lp.DisplayName)
	State.ProfileChanged:connect(refreshProfile)
	State.RoundChanged:connect(function()
		Ui.pop(board, 1.06)
	end)
	Net.event("Notify").OnClientEvent:Connect(function(text: any, color: any)
		if typeof(text) == "string" then
			Hud.toast(text, if typeof(color) == "Color3" then color else nil)
		end
	end)
	loadSections()
	ReplicatedStorage:GetAttributeChangedSignal("Sections"):Connect(loadSections)
end

function Hud.start()
	local p = State.profile
	if p then
		refreshProfile(p, nil)
	end
	Hud.render(liveSnapshot())
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc >= 0.1 then
			acc = 0
			Hud.render(liveSnapshot())
		end
	end)
end

return Hud

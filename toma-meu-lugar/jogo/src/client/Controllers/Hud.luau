--!strict
-- A tela durante o jogo: relógio de latão no topo, seu nível e Faíscas, botões laterais,
-- o mural de acontecimentos, avisos, faixas grandes no centro e o voo das Faíscas ganhas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)

local C = Ui.Colors
local localPlayer = Players.LocalPlayer

local Hud = {}

local screen: Ui.Screen
local overlay: Ui.Screen
Hud.screen = nil :: Ui.Screen?
Hud.overlay = nil :: Ui.Screen?

local STATE_TEXT: { [string]: string } = {
	waiting = "ESPERANDO GENTE",
	intermission = "PRÓXIMA RODADA",
	countdown = "PREPARAR",
	running = "CORRIDA",
	results = "RESULTADO",
}

local ROLE_TEXT: { [string]: { text: string, color: Color3 } } = {
	lobby = { text = "NO SAGUÃO", color = C.Stone },
	runner = { text = "VOCÊ CORRE", color = C.Amber },
	eco = { text = "VOCÊ É ECO", color = C.Eco },
	finished = { text = "CHEGOU!", color = Color3.fromRGB(255, 214, 92) },
}

-- ===================== relógio =====================
local clockFrame: Frame
local clockState: TextLabel
local clockTime: TextLabel
local clockSub: TextLabel
local clockNeedle: Frame
local roleChip: Frame
local roleText: TextLabel
local lastTickSecond = -1

local function buildClock()
	clockFrame = Ui.plaque(screen.root, UDim2.fromOffset(250, 92), {
		Name = "Clock",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
	})
	-- mostrador redondo à esquerda com ponteiro que gira com o tempo
	local dial: Frame = Ui.new("Frame", {
		Name = "Dial",
		Size = UDim2.fromOffset(66, 66),
		Position = UDim2.fromOffset(12, 13),
		BackgroundColor3 = C.Cream,
		Parent = clockFrame,
	})
	Ui.round(dial)
	Ui.stroke(dial, C.Brass, 3)
	Ui.gradient(dial, Color3.new(1, 1, 1), C.Stone, 90)
	for i = 0, 11 do
		local tick: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(2, if i % 3 == 0 then 30 else 29),
			BackgroundTransparency = 1,
			Rotation = i * 30,
			Parent = dial,
		})
		Ui.new("Frame", {
			Size = UDim2.new(1, 0, 0, if i % 3 == 0 then 7 else 4),
			BackgroundColor3 = C.Ink,
			BorderSizePixel = 0,
			Parent = tick,
		})
	end
	clockNeedle = Ui.new("Frame", {
		Name = "Needle",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(4, 26),
		BackgroundTransparency = 1,
		Parent = dial,
	})
	local needleBar: Frame = Ui.new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.Danger,
		BorderSizePixel = 0,
		Parent = clockNeedle,
	})
	Ui.round(needleBar)
	local hub: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = C.Brass,
		Parent = dial,
	})
	Ui.round(hub)

	clockState = Ui.label(clockFrame, {
		Position = UDim2.fromOffset(88, 10),
		Size = UDim2.new(1, -98, 0, 20),
		Font = Ui.Body,
		TextSize = 17,
		TextColor3 = C.Amber,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "…",
	})
	clockTime = Ui.label(clockFrame, {
		Position = UDim2.fromOffset(88, 26),
		Size = UDim2.new(1, -98, 0, 40),
		Font = Ui.Display,
		TextSize = 40,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "0:00",
	})
	Ui.textStroke(clockTime, C.Ink, 2)
	clockSub = Ui.label(clockFrame, {
		Position = UDim2.fromOffset(88, 64),
		Size = UDim2.new(1, -98, 0, 18),
		TextSize = 15,
		TextColor3 = C.Stone,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	})

	roleChip = Ui.new("Frame", {
		Name = "RoleChip",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 104),
		Size = UDim2.fromOffset(170, 30),
		BackgroundColor3 = C.Stone,
		Parent = screen.root,
	})
	Ui.round(roleChip)
	Ui.stroke(roleChip, C.Ink, 2.5)
	roleText = Ui.label(roleChip, {
		Size = UDim2.fromScale(1, 1),
		Font = Ui.Display,
		TextSize = 19,
		TextColor3 = C.Ink,
		Text = "NO SAGUÃO",
	})
end

local function refreshRole()
	local r = State.role()
	local info = ROLE_TEXT[r] or ROLE_TEXT.lobby
	roleText.Text = info.text
	Ui.tween(roleChip, Ui.SMOOTH, { BackgroundColor3 = info.color })
	Ui.pop(roleChip, 1.25)
end

local function refreshCounts()
	local s = State.round()
	if s == "running" or s == "countdown" then
		local fin = State.finishers()
		clockSub.Text = `{State.alive()} correndo` .. (if fin > 0 then ` · {fin} chegou` else "")
	elseif s == "intermission" then
		clockSub.Text = "toque na LOJA enquanto espera"
	elseif s == "results" then
		clockSub.Text = "pódio do observatório"
	else
		clockSub.Text = ""
	end
end

local function updateClock()
	local s = State.round()
	local left = State.timeLeft()
	clockState.Text = STATE_TEXT[s] or s
	clockTime.Text = if left > 0 then Ui.clock(left) else "—"
	-- ponteiro: uma volta por minuto
	clockNeedle.Rotation = (60 - (left % 60)) * 6
	local urgent = s == "running" and left > 0 and left <= 10
	clockTime.TextColor3 = if urgent then C.Danger else C.Cream
	if urgent then
		local sec = math.ceil(left)
		if sec ~= lastTickSecond then
			lastTickSecond = sec
			Audio.play("Tick", 0.35, 1.2)
			Ui.pop(clockTime, 1.25)
		end
	end
end

-- ===================== perfil (nível + Faíscas) =====================
local levelBadge: TextLabel
local xpFill: Frame
local xpText: TextLabel
local faiscasLabel: TextLabel
local faiscasPill: Frame
local faiscasSpark: Frame
local vipTag: TextLabel
local shownFaiscas = 0
local faiscasValue: NumberValue

local function buildProfile()
	local card = Ui.plaque(screen.root, UDim2.fromOffset(236, 64), {
		Name = "Profile",
		Position = UDim2.fromOffset(10, 8),
	})
	local badge: Frame = Ui.new("Frame", {
		Name = "Level",
		Size = UDim2.fromOffset(50, 50),
		Position = UDim2.fromOffset(8, 7),
		BackgroundColor3 = C.Teal,
		Parent = card,
	})
	Ui.round(badge)
	Ui.stroke(badge, C.Cream, 3)
	Ui.gradient(badge, Color3.fromRGB(130, 255, 240), C.TealDeep, 90)
	levelBadge = Ui.label(badge, {
		Size = UDim2.fromScale(1, 1),
		Font = Ui.Display,
		TextSize = 26,
		Text = "1",
	})
	Ui.textStroke(levelBadge, C.Ink, 2)
	Ui.label(card, {
		Position = UDim2.fromOffset(66, 7),
		Size = UDim2.new(1, -74, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 17,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = localPlayer.DisplayName,
	})
	vipTag = Ui.label(card, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 6),
		Size = UDim2.fromOffset(40, 18),
		Font = Ui.Display,
		TextSize = 14,
		TextColor3 = Color3.fromRGB(255, 214, 92),
		Text = "PASSE",
		Visible = false,
	})
	local bar: Frame = Ui.new("Frame", {
		Name = "XpBar",
		Position = UDim2.fromOffset(66, 32),
		Size = UDim2.new(1, -76, 0, 16),
		BackgroundColor3 = Color3.fromRGB(14, 20, 28),
		ClipsDescendants = true,
		Parent = card,
	})
	Ui.round(bar)
	Ui.stroke(bar, C.Brass, 1.5)
	xpFill = Ui.new("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.Teal,
		Parent = bar,
	})
	Ui.round(xpFill)
	Ui.gradient(xpFill, C.Eco, C.Teal, 0)
	xpText = Ui.label(bar, {
		Size = UDim2.fromScale(1, 1),
		TextSize = 13,
		Text = "",
		ZIndex = 3,
	})
	Ui.textStroke(xpText, C.Ink, 1.5)

	faiscasPill = Ui.new("Frame", {
		Name = "Faiscas",
		Position = UDim2.fromOffset(10, 78),
		Size = UDim2.fromOffset(150, 38),
		BackgroundColor3 = C.Ink,
		BackgroundTransparency = 0.1,
		Parent = screen.root,
	})
	Ui.round(faiscasPill)
	Ui.stroke(faiscasPill, C.Amber, 2.5)
	faiscasSpark = Ui.spark(faiscasPill, 34, { Position = UDim2.fromOffset(4, 2) })
	faiscasLabel = Ui.label(faiscasPill, {
		Position = UDim2.fromOffset(42, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Font = Ui.Display,
		TextSize = 24,
		TextColor3 = Color3.fromRGB(255, 226, 160),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "0",
	})
	Ui.textStroke(faiscasLabel, C.Ink, 2)

	-- número que "conta" até o valor novo, em vez de pular
	faiscasValue = Ui.new("NumberValue", { Value = 0 })
	faiscasValue.Changed:Connect(function(v)
		faiscasLabel.Text = Ui.fmt(v)
	end)
end

local function refreshProfile(view: any, old: any)
	levelBadge.Text = tostring(view.level)
	local ratio = if view.xpForNext > 0 then view.xpInLevel / view.xpForNext else 0
	Ui.tween(xpFill, Ui.SMOOTH, { Size = UDim2.fromScale(math.clamp(ratio, 0.04, 1), 1) })
	xpText.Text = `{view.xpInLevel}/{view.xpForNext} XP`
	vipTag.Visible = view.vip == true
	if view.faiscas ~= shownFaiscas then
		local up = view.faiscas > shownFaiscas
		shownFaiscas = view.faiscas
		local info = TweenInfo.new(if old then 0.9 else 0.01, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(faiscasValue, info, { Value = view.faiscas }):Play()
		if old then
			Ui.pop(faiscasPill, if up then 1.15 else 0.92)
		end
	end
	if old and view.level > old.level then
		Ui.pop(levelBadge.Parent :: GuiObject, 1.4)
	end
end

-- ===================== botões laterais =====================
local sideColumn: Frame
export type SideButton = { button: Ui.Button, setBadge: (on: boolean) -> () }

function Hud.addSideButton(text: string, color: Color3, order: number, onClick: () -> ()): SideButton
	local btn = Ui.button(sideColumn, {
		text = text,
		color = color,
		size = UDim2.fromOffset(96, 52),
		textSize = 20,
		layoutOrder = order,
		onClick = onClick,
	})
	local badge: Frame = Ui.new("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = C.Danger,
		Visible = false,
		ZIndex = 5,
		Parent = btn.root,
	})
	Ui.round(badge)
	Ui.stroke(badge, C.Cream, 2)
	Ui.label(badge, { Size = UDim2.fromScale(1, 1), Text = "!", Font = Ui.Display, TextSize = 15, ZIndex = 6 })
	local pulse: Tween? = nil
	return {
		button = btn,
		setBadge = function(on: boolean)
			badge.Visible = on
			if on and not pulse then
				local s = Ui.scaleOf(badge)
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

local function buildSide()
	sideColumn = Ui.new("Frame", {
		Name = "Side",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.4, 0),
		Size = UDim2.fromOffset(100, 240),
		BackgroundTransparency = 1,
		Parent = screen.root,
	})
	Ui.list(sideColumn, Enum.FillDirection.Vertical, 10, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	-- liga/desliga música (canto, discreto)
	local music = Ui.button(screen.root, {
		text = "♪",
		color = C.TealDeep,
		size = UDim2.fromOffset(44, 44),
		position = UDim2.fromOffset(168, 76),
		textSize = 24,
		radius = 22,
		depth = 4,
	})
	music.face.Activated:Connect(function()
		local on = not Audio.musicOn()
		Audio.setMusic(on)
		music.setColor(if on then C.TealDeep else Color3.fromRGB(90, 90, 96))
		music.setText(if on then "♪" else "×")
	end)
end

function Hud.setSideVisible(on: boolean)
	sideColumn.Visible = on
end

-- ===================== mural (acontecimentos) =====================
local feed: Frame
local feedCount = 0

function Hud.feed(text: string, color: Color3?)
	feedCount += 1
	local row: Frame = Ui.new("Frame", {
		Name = "Row",
		Size = UDim2.fromOffset(300, 28),
		BackgroundColor3 = C.Ink,
		BackgroundTransparency = 0.25,
		LayoutOrder = -feedCount,
		Parent = feed,
	})
	Ui.corner(row, 8)
	local bar: Frame = Ui.new("Frame", {
		Size = UDim2.new(0, 5, 1, 0),
		BackgroundColor3 = color or C.Amber,
		BorderSizePixel = 0,
		Parent = row,
	})
	Ui.corner(bar, 3)
	local label = Ui.label(row, {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -16, 1, 0),
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = text,
	})
	local s = Ui.scaleOf(row)
	s.Scale = 0.6
	Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
	-- só os 5 mais recentes
	local rows: { Frame } = {}
	for _, child in feed:GetChildren() do
		if child:IsA("Frame") then
			table.insert(rows, child)
		end
	end
	table.sort(rows, function(a: Frame, b: Frame)
		return a.LayoutOrder > b.LayoutOrder
	end)
	for i = 6, #rows do
		rows[i]:Destroy()
	end
	task.delay(7, function()
		if row.Parent then
			Ui.tween(row, Ui.SMOOTH, { BackgroundTransparency = 1 })
			Ui.tween(label, Ui.SMOOTH, { TextTransparency = 1 })
			Ui.tween(bar, Ui.SMOOTH, { BackgroundTransparency = 1 })
			task.wait(0.3)
			row:Destroy()
		end
	end)
end

local function buildFeed()
	feed = Ui.new("Frame", {
		Name = "Feed",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 10, 0, 128),
		Size = UDim2.fromOffset(300, 170),
		BackgroundTransparency = 1,
		Parent = screen.root,
	})
	Ui.list(feed, Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top)
end

-- ===================== avisos curtos =====================
local toastHolder: Frame

function Hud.toast(text: string, color: Color3?)
	local c = color or C.Amber
	local t: Frame = Ui.new("Frame", {
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(360, 40),
		BackgroundColor3 = C.Ink,
		BackgroundTransparency = 0.05,
		Parent = toastHolder,
	})
	Ui.corner(t, 12)
	Ui.stroke(t, c, 2.5)
	local label = Ui.label(t, {
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		TextSize = 18,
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

-- ===================== faixa central =====================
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
	local color = o.color or C.Amber
	local group: CanvasGroup = Ui.new("CanvasGroup", {
		Name = "Banner",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(700, 260),
		BackgroundTransparency = 1,
		GroupTransparency = 0,
		Parent = bannerHolder,
	})
	if o.rays then
		-- raios girando atrás do texto (vitória, nível novo)
		for i = 0, 5 do
			local ray: Frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(620, 34),
				BackgroundColor3 = color,
				BackgroundTransparency = 0.55,
				Rotation = i * 30,
				Parent = group,
			})
			local g = Ui.gradient(ray, color, color, 0)
			g.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1),
			})
			TweenService:Create(ray, TweenInfo.new(6, Enum.EasingStyle.Linear), { Rotation = ray.Rotation + 120 }):Play()
		end
	end
	local main = Ui.label(group, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, if o.sub then 0.44 else 0.5),
		Size = UDim2.fromOffset(680, (o.size or 72) + 10),
		Font = Ui.Display,
		TextSize = o.size or 72,
		TextColor3 = color,
		Text = text,
	})
	Ui.textStroke(main, C.Ink, 5)
	local g = Ui.gradient(main, Color3.new(1, 1, 1), Color3.fromRGB(220, 210, 200), 90)
	g.Enabled = true
	if o.sub then
		local sub = Ui.label(group, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0.44, (o.size or 72) / 2 + 6),
			Size = UDim2.fromOffset(620, 30),
			Font = Ui.Body,
			TextSize = 24,
			TextWrapped = true,
			Text = o.sub,
		})
		Ui.textStroke(sub, C.Ink, 2.5)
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
	local g = vignette:FindFirstChildOfClass("UIGradient")
	if g then
		g.Color = ColorSequence.new(color)
	end
	vignette.BackgroundTransparency = 1 - (strength or 0.5)
	local t = TweenService:Create(vignette, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
	vignetteTween = t
	t:Play()
end

-- ===================== Faíscas voando até o contador =====================
function Hud.flyReward(amount: number, fromScreen: Vector2?)
	if amount <= 0 then
		return
	end
	-- tudo no sistema de coordenadas da própria tela do HUD (mesma origem do contador)
	local scale = screen.scale()
	local origin = screen.root.AbsolutePosition
	local viewport = screen.gui.AbsoluteSize
	local start = ((fromScreen or Vector2.new(viewport.X * 0.5, viewport.Y * 0.55)) - origin) / scale
	local target = (faiscasSpark.AbsolutePosition + faiscasSpark.AbsoluteSize / 2 - origin) / scale
	local count = math.clamp(math.floor(amount / 8), 4, 12)
	for i = 1, count do
		task.delay(i * 0.045, function()
			local spark = Ui.spark(screen.root, 28, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(start.X, start.Y),
				ZIndex = 50,
			})
			local scatter = start + Vector2.new(math.random(-110, 110), math.random(-90, 40))
			local t1 = Ui.tween(spark, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(scatter.X, scatter.Y) })
			t1.Completed:Wait()
			local t2 = Ui.tween(spark, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromOffset(target.X, target.Y),
				Size = UDim2.fromOffset(18, 18),
			})
			t2.Completed:Wait()
			spark:Destroy()
			if i % 2 == 0 then
				Audio.play("Coin", 0.25, 1 + i * 0.03)
			end
		end)
	end
	-- "+N" que sobe
	local plus = Ui.label(screen.root, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(start.X, start.Y - 30),
		Size = UDim2.fromOffset(240, 50),
		Font = Ui.Display,
		TextSize = 42,
		TextColor3 = Color3.fromRGB(255, 226, 140),
		Text = "+" .. Ui.fmt(amount),
		ZIndex = 51,
	})
	Ui.textStroke(plus, C.Ink, 3)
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

function Hud.init()
	screen = Ui.screen("Observatorio_HUD", 5)
	overlay = Ui.screen("Observatorio_Overlay", 20, true)
	Hud.screen = screen
	Hud.overlay = overlay
	local modal = Ui.screen("Observatorio_Janelas", 30)
	Ui.setModalLayer(modal.root)

	vignette = Ui.new("Frame", {
		Name = "Vignette",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.Danger,
		BackgroundTransparency = 1,
		ZIndex = 1,
		Parent = overlay.gui, -- fora da raiz escalada: cobre a tela toda
	})
	local vg = Ui.gradient(vignette, C.Danger, C.Danger, 0)
	vg.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.22, 0.85),
		NumberSequenceKeypoint.new(0.78, 0.85),
		NumberSequenceKeypoint.new(1, 0),
	})

	buildClock()
	buildProfile()
	buildSide()
	buildFeed()
	toastHolder = Ui.new("Frame", {
		Name = "Toasts",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 142),
		Size = UDim2.fromOffset(380, 140),
		BackgroundTransparency = 1,
		Parent = screen.root,
	})
	Ui.list(toastHolder, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	bannerHolder = Ui.new("Frame", {
		Name = "Banners",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 10,
		Parent = overlay.root,
	})

	State.ProfileChanged:connect(refreshProfile)
	State.RoleChanged:connect(refreshRole)
	State.RoundChanged:connect(function()
		refreshCounts()
		Ui.pop(clockFrame, 1.06)
	end)
	State.CountsChanged:connect(refreshCounts)
	Net.event("Notify").OnClientEvent:Connect(function(text: any, color: any)
		if typeof(text) == "string" then
			Hud.toast(text, if typeof(color) == "Color3" then color else nil)
		end
	end)
end

function Hud.start()
	refreshRole()
	refreshCounts()
	local p = State.profile
	if p then
		refreshProfile(p, nil)
	end
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc >= 0.1 then
			acc = 0
			updateClock()
		end
	end)
end

return Hud

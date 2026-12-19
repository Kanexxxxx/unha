--!strict
-- Oficina do Observatório: rastros (o que fica atrás de você correndo), cores de Eco
-- (o brilho do seu fantasma sobre a armadilha) e o Passe. Nada aleatório: você vê o que leva.
-- Compra com Faíscas pede dois toques (evita gastar sem querer); o servidor confere o preço.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)
local Hud = require(script.Parent.Hud)

local C = Ui.Colors
local localPlayer = Players.LocalPlayer

local Shop = {}

local panel: Ui.Panel
local tabs: { [string]: Ui.Button } = {}
local pages: { [string]: ScrollingFrame } = {}
local currentTab = "trails"
local balance: TextLabel
local refreshers: { () -> () } = {}
local sideButton: Hud.SideButton? = nil

local GOLD = Color3.fromRGB(255, 205, 80)

local function owned(id: string): boolean
	local p = State.profile
	return p ~= nil and p.owned[id] == true
end

local function isVip(): boolean
	local p = State.profile
	return p ~= nil and p.vip == true
end

local function equipped(kind: string, id: string): boolean
	local p = State.profile
	if not p then
		return false
	end
	return if kind == "trail" then p.equippedTrail == id else p.equippedAura == id
end

local function faiscas(): number
	local p = State.profile
	return if p then p.faiscas else 0
end

local function showTab(name: string)
	currentTab = name
	for key, page in pages do
		page.Visible = key == name
	end
	for key, btn in tabs do
		btn.setColor(if key == name then C.Amber else C.StoneDark)
	end
end

local function makePage(name: string): ScrollingFrame
	local page: ScrollingFrame = Ui.new("ScrollingFrame", {
		Name = name,
		Position = UDim2.fromOffset(0, 58),
		Size = UDim2.new(1, 0, 1, -58),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = C.Brass,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = panel.body,
	})
	Ui.padding(page, 6, 8)
	Ui.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(150, 196),
		CellPadding = UDim2.fromOffset(12, 12),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = page,
	})
	pages[name] = page
	return page
end

-- brilho diagonal que passa pela amostra de tempos em tempos
local function sheen(frame: GuiObject)
	local g: UIGradient = Ui.new("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1)),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.45, 1),
			NumberSequenceKeypoint.new(0.5, 0.35),
			NumberSequenceKeypoint.new(0.55, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Rotation = 25,
		Offset = Vector2.new(-1, 0),
	})
	local layer: Frame = Ui.new("Frame", {
		Name = "Sheen",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0,
		ZIndex = (frame.ZIndex or 1) + 1,
		Parent = frame,
	})
	Ui.corner(layer, 10)
	g.Parent = layer
	TweenService:Create(g, TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, math.random() * 1.5), {
		Offset = Vector2.new(1, 0),
	}):Play()
end

local function card(page: ScrollingFrame, order: number): Frame
	local f: Frame = Ui.new("Frame", {
		BackgroundColor3 = Color3.fromRGB(38, 48, 62),
		LayoutOrder = order,
		Parent = page,
	})
	Ui.corner(f, 14)
	Ui.stroke(f, C.Brass, 2)
	return f
end

local function actionButton(parent: Frame, onClick: () -> ()): Ui.Button
	return Ui.button(parent, {
		text = "…",
		color = C.Teal,
		size = UDim2.new(1, -16, 0, 42),
		position = UDim2.new(0.5, 0, 1, -8),
		anchor = Vector2.new(0.5, 1),
		textSize = 17,
		radius = 10,
		depth = 4,
		onClick = onClick,
	})
end

-- botão de comprar com confirmação no segundo toque
local function buyFlow(btn: Ui.Button, itemId: string, price: number, refresh: () -> ())
	local armed = false
	local armSeq = 0
	return function()
		if not armed then
			armed = true
			armSeq += 1
			local my = armSeq
			btn.setText("CONFIRMA?")
			btn.setColor(GOLD)
			task.delay(2.2, function()
				if armSeq == my and armed then
					armed = false
					refresh()
				end
			end)
			return
		end
		armed = false
		if faiscas() < price then
			Hud.toast(`Faltam {Ui.fmt(price - faiscas())} Faíscas. Corra, tome lugares e volte!`, C.Danger)
			refresh()
			return
		end
		Net.event("BuyItem"):FireServer(itemId)
		btn.setText("…")
	end
end

local function trailCard(page: ScrollingFrame, item: Catalog.Trail)
	local f = card(page, item.order)
	local sw = Ui.swatch(f, item.color0, item.color1, UDim2.new(1, -16, 0, 62))
	sw.Position = UDim2.fromOffset(8, 8)
	-- risco fino no meio: lembra o rastro de verdade
	local streak: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.06, 0.5),
		Size = UDim2.new(0.88, 0, 0, math.floor(item.width * 6)),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.2,
		Parent = sw,
	})
	Ui.round(streak)
	local sg = Ui.gradient(streak, item.color1, item.color0, 0)
	sg.Transparency = NumberSequence.new(1, 0)
	sheen(sw)
	local name = Ui.label(f, {
		Position = UDim2.fromOffset(8, 74),
		Size = UDim2.new(1, -16, 0, 24),
		Font = Ui.Display,
		TextSize = 18,
		Text = item.name,
		TextWrapped = true,
	})
	Ui.textStroke(name, C.Ink, 1.5)
	Ui.label(f, {
		Position = UDim2.fromOffset(8, 98),
		Size = UDim2.new(1, -16, 0, 40),
		TextSize = 13,
		TextColor3 = C.Stone,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = item.blurb,
	})
	local btn: Ui.Button
	local onBuy: (() -> ())? = nil
	local function refresh()
		if equipped("trail", item.id) then
			btn.setText("EM USO")
			btn.setColor(C.TealDeep)
		elseif owned(item.id) or (item.vipOnly and isVip()) then
			btn.setText("USAR")
			btn.setColor(C.Teal)
		elseif item.vipOnly then
			btn.setText("PASSE")
			btn.setColor(GOLD)
		else
			btn.setText(Ui.fmt(item.price) .. " ✦")
			btn.setColor(if faiscas() >= item.price then C.Amber else C.StoneDark)
		end
	end
	btn = actionButton(f, function()
		if equipped("trail", item.id) then
			return
		end
		if owned(item.id) or (item.vipOnly and isVip()) then
			Net.event("EquipItem"):FireServer(item.id)
			return
		end
		if item.vipOnly then
			showTab("pass")
			return
		end
		local cb = onBuy
		if cb then
			cb()
		end
	end)
	onBuy = buyFlow(btn, item.id, item.price, refresh)
	table.insert(refreshers, refresh)
	refresh()
end

local function auraCard(page: ScrollingFrame, item: Catalog.Aura)
	local f = card(page, item.order)
	local stage: Frame = Ui.new("Frame", {
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 0, 62),
		BackgroundColor3 = C.Ink,
		Parent = f,
	})
	Ui.corner(stage, 10)
	Ui.stroke(stage, C.Ink, 2)
	local glow: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(50, 50),
		BackgroundColor3 = item.color,
		BackgroundTransparency = 0.7,
		Parent = stage,
	})
	Ui.round(glow)
	local orb: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = item.color,
		Parent = stage,
	})
	Ui.round(orb)
	Ui.stroke(orb, Color3.new(1, 1, 1), 1.5, 0.3)
	Ui.gradient(orb, Color3.new(1, 1, 1), Color3.fromRGB(140, 140, 140), 90)
	for i = -1, 1, 2 do
		local eye: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, i * 6, 0.45, 0),
			Size = UDim2.fromOffset(5, 8),
			BackgroundColor3 = C.Ink,
			Parent = orb,
		})
		Ui.round(eye)
	end
	TweenService:Create(glow, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Size = UDim2.fromOffset(62, 62),
		BackgroundTransparency = 0.85,
	}):Play()
	local name = Ui.label(f, {
		Position = UDim2.fromOffset(8, 74),
		Size = UDim2.new(1, -16, 0, 24),
		Font = Ui.Display,
		TextSize = 18,
		TextColor3 = item.color,
		Text = item.name,
	})
	Ui.textStroke(name, C.Ink, 1.5)
	Ui.label(f, {
		Position = UDim2.fromOffset(8, 98),
		Size = UDim2.new(1, -16, 0, 40),
		TextSize = 13,
		TextColor3 = C.Stone,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = item.blurb,
	})
	local btn: Ui.Button
	local onBuy: (() -> ())? = nil
	local function refresh()
		if equipped("aura", item.id) then
			btn.setText("EM USO")
			btn.setColor(C.TealDeep)
		elseif owned(item.id) then
			btn.setText("USAR")
			btn.setColor(C.Teal)
		else
			btn.setText(Ui.fmt(item.price) .. " ✦")
			btn.setColor(if faiscas() >= item.price then C.Amber else C.StoneDark)
		end
	end
	btn = actionButton(f, function()
		if equipped("aura", item.id) then
			return
		end
		if owned(item.id) then
			Net.event("EquipItem"):FireServer(item.id)
			return
		end
		local cb = onBuy
		if cb then
			cb()
		end
	end)
	onBuy = buyFlow(btn, item.id, item.price, refresh)
	table.insert(refreshers, refresh)
	refresh()
end

local function passPage()
	local page = makePage("pass")
	local grid = page:FindFirstChildOfClass("UIGridLayout")
	if grid then
		grid:Destroy()
	end
	Ui.list(page, Enum.FillDirection.Vertical, 12, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

	local vip: Frame = Ui.new("Frame", {
		Size = UDim2.new(1, -12, 0, 150),
		BackgroundColor3 = Color3.fromRGB(46, 38, 30),
		LayoutOrder = 1,
		Parent = page,
	})
	Ui.corner(vip, 14)
	Ui.stroke(vip, GOLD, 3)
	Ui.gradient(vip, Color3.fromRGB(255, 240, 210), Color3.fromRGB(160, 140, 120), 90)
	sheen(vip)
	local title = Ui.label(vip, {
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(1, -190, 0, 32),
		Font = Ui.Display,
		TextSize = 26,
		TextColor3 = GOLD,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "PASSE DO OBSERVATÓRIO",
		ZIndex = 3,
	})
	Ui.textStroke(title, C.Ink, 2)
	Ui.label(vip, {
		Position = UDim2.fromOffset(16, 44),
		Size = UDim2.new(1, -190, 0, 96),
		TextSize = 16,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "• <b>Faíscas em dobro</b> em tudo: corrida, lugar tomado, diário\n• Rastro <b>Eclipse</b>, só de quem tem o passe\n• Selo PASSE ao lado do seu nível\nCompra única, vale para sempre.",
		ZIndex = 3,
	})
	local vipBtn: Ui.Button
	local function refreshVip()
		if isVip() then
			vipBtn.setText("VOCÊ TEM")
			vipBtn.setEnabled(false)
		elseif Catalog.VipPassId == 0 then
			vipBtn.setText("EM BREVE")
			vipBtn.setEnabled(false)
		else
			vipBtn.setText("QUERO")
			vipBtn.setEnabled(true)
		end
	end
	vipBtn = Ui.button(vip, {
		text = "…",
		color = GOLD,
		textColor = C.Ink,
		size = UDim2.fromOffset(150, 56),
		anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -16, 0.5, 0),
		textSize = 22,
		onClick = function()
			if Catalog.VipPassId ~= 0 and not isVip() then
				MarketplaceService:PromptGamePassPurchase(localPlayer, Catalog.VipPassId)
			end
		end,
	})
	vipBtn.root.ZIndex = 4
	table.insert(refreshers, refreshVip)
	refreshVip()

	local row: Frame = Ui.new("Frame", {
		Size = UDim2.new(1, -12, 0, 150),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = page,
	})
	Ui.list(row, Enum.FillDirection.Horizontal, 12)
	for i, pack in Catalog.FaiscaPacks do
		local f: Frame = Ui.new("Frame", {
			Size = UDim2.fromOffset(150, 146),
			BackgroundColor3 = Color3.fromRGB(38, 48, 62),
			LayoutOrder = i,
			Parent = row,
		})
		Ui.corner(f, 14)
		Ui.stroke(f, C.Amber, 2)
		-- pilha de faíscas: mais faíscas, mais losangos
		local pile: Frame = Ui.new("Frame", {
			Position = UDim2.fromOffset(0, 6),
			Size = UDim2.new(1, 0, 0, 40),
			BackgroundTransparency = 1,
			Parent = f,
		})
		Ui.list(pile, Enum.FillDirection.Horizontal, -10)
		for _ = 1, i + 1 do
			Ui.spark(pile, 34)
		end
		local amount = Ui.label(f, {
			Position = UDim2.fromOffset(0, 46),
			Size = UDim2.new(1, 0, 0, 30),
			Font = Ui.Display,
			TextSize = 26,
			TextColor3 = Color3.fromRGB(255, 226, 160),
			Text = Ui.fmt(pack.amount),
		})
		Ui.textStroke(amount, C.Ink, 2)
		Ui.label(f, {
			Position = UDim2.fromOffset(0, 74),
			Size = UDim2.new(1, 0, 0, 18),
			TextSize = 14,
			TextColor3 = C.Stone,
			Text = pack.label,
		})
		local b = Ui.button(f, {
			text = if pack.productId == 0 then "EM BREVE" else "COMPRAR",
			color = C.Amber,
			size = UDim2.new(1, -16, 0, 40),
			position = UDim2.new(0.5, 0, 1, -8),
			anchor = Vector2.new(0.5, 1),
			textSize = 16,
			radius = 10,
			depth = 4,
			onClick = function()
				if pack.productId ~= 0 then
					MarketplaceService:PromptProductPurchase(localPlayer, pack.productId)
				end
			end,
		})
		b.setEnabled(pack.productId ~= 0)
	end
end

local function refreshAll()
	balance.Text = Ui.fmt(faiscas())
	for _, fn in refreshers do
		fn()
	end
end

function Shop.open(tab: string?)
	refreshAll()
	showTab(tab or currentTab)
	Ui.openModal(panel)
end

function Shop.init()
	panel = Ui.panel("OFICINA", Vector2.new(600, 420), C.Amber)

	local tabRow: Frame = Ui.new("Frame", {
		Size = UDim2.new(1, -150, 0, 48),
		Position = UDim2.fromOffset(0, 6),
		BackgroundTransparency = 1,
		Parent = panel.body,
	})
	Ui.list(tabRow, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Left)
	for i, def in { { "trails", "RASTROS" }, { "auras", "ECOS" }, { "pass", "PASSE" } } do
		local key, label = def[1], def[2]
		tabs[key] = Ui.button(tabRow, {
			text = label,
			color = C.StoneDark,
			size = UDim2.fromOffset(118, 44),
			textSize = 18,
			radius = 10,
			depth = 4,
			layoutOrder = i,
			onClick = function()
				showTab(key)
			end,
		})
	end
	local wallet: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 10),
		Size = UDim2.fromOffset(140, 36),
		BackgroundColor3 = Color3.fromRGB(14, 20, 28),
		Parent = panel.body,
	})
	Ui.round(wallet)
	Ui.stroke(wallet, C.Amber, 2)
	Ui.spark(wallet, 30, { Position = UDim2.fromOffset(4, 3) })
	balance = Ui.label(wallet, {
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -44, 1, 0),
		Font = Ui.Display,
		TextSize = 22,
		TextColor3 = Color3.fromRGB(255, 226, 160),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "0",
	})

	local trailsPage = makePage("trails")
	local trailList: { Catalog.Trail } = {}
	for _, t in Catalog.Trails do
		table.insert(trailList, t)
	end
	table.sort(trailList, function(a: Catalog.Trail, b: Catalog.Trail)
		return a.order < b.order
	end)
	for _, t in trailList do
		trailCard(trailsPage, t)
	end
	local aurasPage = makePage("auras")
	for _, a in Catalog.Auras do
		auraCard(aurasPage, a)
	end
	passPage()
	showTab("trails")

	State.ProfileChanged:connect(function()
		if Ui.isOpen(panel) then
			refreshAll()
		end
		local sb = sideButton
		if sb then
			-- aviso na loja quando dá para comprar algo novo
			local canBuy = false
			for _, t in Catalog.Trails do
				if not t.vipOnly and not owned(t.id) and t.price > 0 and faiscas() >= t.price then
					canBuy = true
				end
			end
			sb.setBadge(canBuy)
		end
	end)
	sideButton = Hud.addSideButton("LOJA", C.Amber, 1, function()
		Shop.open()
	end)
end

function Shop.start() end

return Shop

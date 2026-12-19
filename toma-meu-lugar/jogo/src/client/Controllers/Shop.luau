--!strict
-- O Camarim: um espelho com lâmpadas mostra você vestido com o que está escolhendo,
-- e ao lado ficam as etiquetas penduradas (rastros, brilhos de Eco e o Crachá VIP).
-- Toque numa etiqueta para provar no espelho; o botão embaixo do espelho veste ou compra.
-- Compra com Aplausos pede dois toques (evita gastar sem querer); o servidor confere o preço.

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

local Shop = {}

local panel: Ui.Panel
local tabs: { [string]: Ui.Button } = {}
local pages: { [string]: ScrollingFrame } = {}
local currentTab = "trails"
local balance: TextLabel
local refreshers: { () -> () } = {}
local sideButton: Hud.SideButton? = nil

-- espelho
local mirror: Frame
local mirrorArt: Frame
local itemName: TextLabel
local itemBlurb: TextLabel
local action: Ui.Button
local selectedKind = "trail"
local selectedId = Catalog.DefaultTrail
local armed = false
local armSeq = 0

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

local function coins(): number
	local p = State.profile
	return if p then p.faiscas else 0
end

local function hasIt(kind: string, id: string): boolean
	if owned(id) then
		return true
	end
	if kind == "trail" then
		local t = Catalog.Trails[id]
		return t ~= nil and (t.price == 0 and not t.vipOnly or (t.vipOnly == true and isVip()))
	end
	local a = Catalog.Auras[id]
	return a ~= nil and a.price == 0
end

-- ===================== desenho do espelho =====================
-- Boneco de silhueta correndo (cabeça, tronco, braços e pernas) feito só de quadros.
local function runner(parent: Instance, color: Color3, transparency: number): Frame
	local fig: Frame = Ui.new("Frame", {
		Name = "Boneco",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.56, 0, 1, -30),
		Size = UDim2.fromOffset(70, 120),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = parent,
	})
	local function limb(pos: UDim2, size: UDim2, rot: number, round: boolean?)
		local f: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = pos,
			Size = size,
			Rotation = rot,
			BackgroundColor3 = color,
			BackgroundTransparency = transparency,
			ZIndex = 4,
			Parent = fig,
		})
		if round then
			Ui.round(f)
		else
			Ui.corner(f, 8)
		end
		Ui.stroke(f, C.Night, 2, transparency)
	end
	limb(UDim2.fromOffset(28, 86), UDim2.fromOffset(13, 44), 28) -- perna de trás
	limb(UDim2.fromOffset(44, 88), UDim2.fromOffset(13, 44), -30) -- perna da frente
	limb(UDim2.fromOffset(22, 48), UDim2.fromOffset(11, 36), -48) -- braço de trás
	limb(UDim2.fromOffset(36, 54), UDim2.fromOffset(28, 46), 12) -- tronco
	limb(UDim2.fromOffset(52, 46), UDim2.fromOffset(11, 34), 52) -- braço da frente
	limb(UDim2.fromOffset(44, 20), UDim2.fromOffset(30, 30), 0, true) -- cabeça
	return fig
end

local function drawMirror()
	for _, child in mirrorArt:GetChildren() do
		child:Destroy()
	end
	-- chão do palco refletido
	local floor: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -16),
		Size = UDim2.fromOffset(150, 26),
		BackgroundColor3 = C.HotPink,
		BackgroundTransparency = 0.55,
		ZIndex = 2,
		Parent = mirrorArt,
	})
	Ui.round(floor)
	if selectedKind == "trail" then
		local item = Catalog.Trails[selectedId]
		if not item then
			return
		end
		-- rastro: faixas atrás do boneco, da cor 1 (longe) à cor 0 (perto), sumindo
		for k = 0, 5 do
			local band: Frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(0.52, -k * 2, 1, -78 + k * 7 - 18),
				Size = UDim2.fromOffset(130 - k * 12, math.floor(item.width * 7) - k),
				Rotation = -8 + k * 3,
				BackgroundColor3 = Color3.new(1, 1, 1),
				ZIndex = 3,
				Parent = mirrorArt,
			})
			Ui.round(band)
			local g = Ui.gradient(band, item.color1, item.color0, 0)
			g.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.6, 0.35 + k * 0.08),
				NumberSequenceKeypoint.new(1, 0.1 + k * 0.08),
			})
		end
		runner(mirrorArt, C.Cream, 0)
	else
		local item = Catalog.Auras[selectedId]
		if not item then
			return
		end
		-- brilho de Eco: halos atrás de uma silhueta translúcida com olhos vazios
		for k, size in { 150, 112, 80 } do
			local halo: Frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.55, 0, 0.5, 6),
				Size = UDim2.fromOffset(size, size),
				BackgroundColor3 = item.color,
				BackgroundTransparency = 0.55 + k * 0.08,
				ZIndex = 3,
				Parent = mirrorArt,
			})
			Ui.round(halo)
			TweenService:Create(halo, TweenInfo.new(1 + k * 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
				Size = UDim2.fromOffset(size + 14, size + 14),
			}):Play()
		end
		local fig = runner(mirrorArt, item.color, 0.25)
		for _, dx in { -6, 6 } do
			local eye: Frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromOffset(44 + dx, 19),
				Size = UDim2.fromOffset(6, 9),
				BackgroundColor3 = C.Night,
				ZIndex = 6,
				Parent = fig,
			})
			Ui.round(eye)
		end
	end
end

local function refreshAction()
	local kind, id = selectedKind, selectedId
	local item: any = if kind == "trail" then Catalog.Trails[id] else Catalog.Auras[id]
	if not item then
		return
	end
	itemName.Text = item.name
	itemBlurb.Text = item.blurb
	if armed then
		return
	end
	if equipped(kind, id) then
		action.setText("VESTINDO ✓")
		action.setColor(C.StoneDark)
	elseif hasIt(kind, id) then
		action.setText("VESTIR")
		action.setColor(C.Mint)
	elseif kind == "trail" and item.vipOnly then
		action.setText("SÓ COM VIP")
		action.setColor(C.Gold)
	else
		action.setText(`COMPRAR · {Ui.fmt(item.price)}`)
		action.setColor(if coins() >= item.price then C.HotPink else C.StoneDark)
	end
end

local function onAction()
	local kind, id = selectedKind, selectedId
	local item: any = if kind == "trail" then Catalog.Trails[id] else Catalog.Auras[id]
	if not item or equipped(kind, id) then
		return
	end
	if hasIt(kind, id) then
		Net.event("EquipItem"):FireServer(id)
		return
	end
	if kind == "trail" and item.vipOnly then
		Shop.showTab("vip")
		return
	end
	if not armed then
		armed = true
		armSeq += 1
		local my = armSeq
		action.setText("TOQUE DE NOVO")
		action.setColor(C.Gold)
		task.delay(2.2, function()
			if armSeq == my and armed then
				armed = false
				refreshAction()
			end
		end)
		return
	end
	armed = false
	if coins() < item.price then
		Hud.toast(`Faltam {Ui.fmt(item.price - coins())} Aplausos. Corra, tome lugares e volte!`, C.Danger)
		refreshAction()
		return
	end
	Net.event("BuyItem"):FireServer(id)
	action.setText("…")
end

-- ===================== etiquetas =====================
local tagCards: { { frame: Frame, kind: string, id: string } } = {}

local function select(kind: string, id: string)
	selectedKind, selectedId = kind, id
	armed = false
	for _, t in tagCards do
		local st = t.frame:FindFirstChildOfClass("UIStroke")
		local on = t.kind == kind and t.id == id
		if st then
			st.Color = if on then C.HotPink else C.Night
			st.Thickness = if on then 4 else 2.5
		end
	end
	drawMirror()
	refreshAction()
	Ui.pop(mirror, 1.04)
end

local function makePage(name: string): ScrollingFrame
	local page: ScrollingFrame = Ui.new("ScrollingFrame", {
		Name = name,
		Position = UDim2.fromOffset(0, 54),
		Size = UDim2.new(1, 0, 1, -54),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = C.HotPink,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		Parent = panel.body:FindFirstChild("Lado") :: Frame,
	})
	Ui.padding(page, 8, 10)
	Ui.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(112, 128),
		CellPadding = UDim2.fromOffset(10, 12),
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = page,
	})
	pages[name] = page
	return page
end

-- etiqueta de roupa: creme, furo no topo, um pouco torta (cada uma para um lado)
local function tag(page: ScrollingFrame, order: number, kind: string, id: string, title: string, art: (Frame) -> (), priceText: () -> (string, Color3)): Frame
	local cell: Frame = Ui.new("Frame", {
		Name = id,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Parent = page,
	})
	local f: Frame = Ui.new("TextButton", {
		Name = "Etiqueta",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -6, 1, -6),
		Rotation = if order % 2 == 0 then 2 else -2,
		BackgroundColor3 = C.Cream,
		AutoButtonColor = false,
		Text = "",
		Parent = cell,
	})
	Ui.corner(f, 12)
	Ui.stroke(f, C.Night, 2.5)
	local hole: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = C.Velvet,
		Parent = f,
	})
	Ui.round(hole)
	Ui.stroke(hole, C.Night, 2)
	local artBox: Frame = Ui.new("Frame", {
		Name = "Amostra",
		Position = UDim2.fromOffset(8, 22),
		Size = UDim2.new(1, -16, 0, 46),
		BackgroundColor3 = C.Night,
		ClipsDescendants = true,
		Parent = f,
	})
	Ui.corner(artBox, 8)
	art(artBox)
	local name = Ui.label(f, {
		Position = UDim2.fromOffset(6, 70),
		Size = UDim2.new(1, -12, 0, 24),
		Font = Ui.Display,
		TextSize = 14,
		TextColor3 = C.Night,
		TextWrapped = true,
		Text = title,
	})
	Ui.fit(name, 15, 9)
	local priceRow: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -6),
		Size = UDim2.new(1, -14, 0, 20),
		BackgroundColor3 = C.Night,
		Parent = f,
	})
	Ui.round(priceRow)
	-- moedinha só quando é preço; "SEU", "VESTINDO" e "VIP" ficam sozinhos
	local coin = Ui.spark(priceRow, 14, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0) })
	local price = Ui.label(priceRow, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, -12, 1, -4),
		Font = Ui.BodyBold,
		TextSize = 13,
		Text = "",
	})
	Ui.fit(price, 13, 8)
	local function refresh()
		local text, color = priceText()
		local isPrice = string.match(text, "^%d") ~= nil
		coin.Visible = isPrice
		price.Position = if isPrice then UDim2.new(0.5, 8, 0.5, 0) else UDim2.fromScale(0.5, 0.5)
		price.Size = if isPrice then UDim2.new(1, -30, 1, -4) else UDim2.new(1, -12, 1, -4)
		price.Text = text
		price.TextColor3 = color
	end
	table.insert(refreshers, refresh)
	refresh()
	;(f :: any).Activated:Connect(function()
		Ui.sfx("Click")
		select(kind, id)
	end)
	table.insert(tagCards, { frame = f, kind = kind, id = id })
	local _ = name
	return f
end

local function trailPrice(item: Catalog.Trail): () -> (string, Color3)
	return function()
		if equipped("trail", item.id) then
			return "VESTINDO", C.Mint
		elseif hasIt("trail", item.id) then
			return "SEU", C.Cream
		elseif item.vipOnly then
			return "VIP", C.Gold
		end
		return Ui.fmt(item.price), if coins() >= item.price then C.Butter else C.Lilac
	end
end

local function auraPrice(item: Catalog.Aura): () -> (string, Color3)
	return function()
		if equipped("aura", item.id) then
			return "VESTINDO", C.Mint
		elseif hasIt("aura", item.id) then
			return "SEU", C.Cream
		end
		return Ui.fmt(item.price), if coins() >= item.price then C.Butter else C.Lilac
	end
end

local function trailArt(item: Catalog.Trail): (Frame) -> ()
	return function(box: Frame)
		local band: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1.2, 0, 0, math.floor(item.width * 9)),
			Rotation = -12,
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = box,
		})
		Ui.round(band)
		local g = Ui.gradient(band, item.color1, item.color0, 0)
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(1, 0),
		})
	end
end

local function auraArt(item: Catalog.Aura): (Frame) -> ()
	return function(box: Frame)
		local glow: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(40, 40),
			BackgroundColor3 = item.color,
			BackgroundTransparency = 0.6,
			Parent = box,
		})
		Ui.round(glow)
		local orb: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = item.color,
			Parent = box,
		})
		Ui.round(orb)
		for _, dx in { -5, 5 } do
			local eye: Frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, dx, 0.45, 0),
				Size = UDim2.fromOffset(4, 7),
				BackgroundColor3 = C.Night,
				Parent = orb,
			})
			Ui.round(eye)
		end
	end
end

-- ===================== Crachá VIP e pacotes =====================
local function vipPage()
	local page = makePage("vip")
	local grid = page:FindFirstChildOfClass("UIGridLayout")
	if grid then
		grid:Destroy()
	end
	Ui.list(page, Enum.FillDirection.Vertical, 12, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)

	local vip: Frame = Ui.new("Frame", {
		Name = "CrachaVip",
		Size = UDim2.new(1, -16, 0, 128),
		BackgroundColor3 = C.Gold,
		Rotation = -1,
		LayoutOrder = 1,
		Parent = page,
	})
	Ui.corner(vip, 14)
	Ui.stroke(vip, C.Night, 3)
	Ui.gradient(vip, Color3.fromRGB(255, 250, 225), Color3.fromRGB(230, 170, 70), 90)
	local title = Ui.label(vip, {
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.new(1, -150, 0, 30),
		Font = Ui.Display,
		TextSize = 24,
		TextColor3 = C.Night,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "CRACHÁ VIP",
	})
	local _ = title
	Ui.fit(Ui.label(vip, {
		Position = UDim2.fromOffset(14, 38),
		Size = UDim2.new(1, -150, 0, 84),
		Font = Ui.Body,
		TextSize = 13,
		TextColor3 = C.Night,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "• <b>Aplausos em dobro</b> em tudo\n• Rastro <b>Tapete Vermelho</b>\n• Selo VIP no seu perfil\nCompra única, vale para sempre.",
	}), 13, 8)
	local vipBtn: Ui.Button
	local function refreshVip()
		if isVip() then
			vipBtn.setText("É SEU")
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
		color = C.HotPink,
		size = UDim2.fromOffset(124, 52),
		anchor = Vector2.new(1, 0.5),
		position = UDim2.new(1, -12, 0.5, 0),
		textSize = 20,
		onClick = function()
			local lp = Players.LocalPlayer
			if lp and Catalog.VipPassId ~= 0 and not isVip() then
				MarketplaceService:PromptGamePassPurchase(lp, Catalog.VipPassId)
			end
		end,
	})
	table.insert(refreshers, refreshVip)
	refreshVip()

	local row: Frame = Ui.new("Frame", {
		Size = UDim2.new(1, -16, 0, 132),
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = page,
	})
	Ui.list(row, Enum.FillDirection.Horizontal, 10)
	for i, pack in Catalog.FaiscaPacks do
		local f: Frame = Ui.new("Frame", {
			Size = UDim2.fromOffset(118, 128),
			BackgroundColor3 = C.Night,
			Rotation = if i % 2 == 0 then 1.5 else -1.5,
			LayoutOrder = i,
			Parent = row,
		})
		Ui.corner(f, 14)
		Ui.stroke(f, C.Gold, 2.5)
		local pile: Frame = Ui.new("Frame", {
			Position = UDim2.fromOffset(0, 6),
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			Parent = f,
		})
		Ui.list(pile, Enum.FillDirection.Horizontal, -12)
		for _ = 1, i + 1 do
			Ui.spark(pile, 30)
		end
		local amount = Ui.label(f, {
			Position = UDim2.fromOffset(0, 40),
			Size = UDim2.new(1, 0, 0, 26),
			Font = Ui.Display,
			TextSize = 24,
			TextColor3 = C.Butter,
			Text = Ui.fmt(pack.amount),
		})
		Ui.textStroke(amount, C.Night, 2)
		Ui.label(f, {
			Position = UDim2.fromOffset(0, 64),
			Size = UDim2.new(1, 0, 0, 16),
			Font = Ui.BodyBold,
			TextSize = 12,
			TextColor3 = C.Pink,
			Text = pack.label,
		})
		local b = Ui.button(f, {
			text = if pack.productId == 0 then "EM BREVE" else "COMPRAR",
			color = C.Gold,
			size = UDim2.new(1, -14, 0, 36),
			position = UDim2.new(0.5, 0, 1, -6),
			anchor = Vector2.new(0.5, 1),
			textSize = 15,
			radius = 10,
			depth = 4,
			onClick = function()
				local lp = Players.LocalPlayer
				if lp and pack.productId ~= 0 then
					MarketplaceService:PromptProductPurchase(lp, pack.productId)
				end
			end,
		})
		b.setEnabled(pack.productId ~= 0)
	end
end

-- ===================== montagem =====================
local function refreshAll()
	balance.Text = Ui.fmt(coins())
	for _, fn in refreshers do
		fn()
	end
	refreshAction()
end

function Shop.showTab(name: string)
	currentTab = name
	for key, page in pages do
		page.Visible = key == name
	end
	for key, btn in tabs do
		btn.setColor(if key == name then C.HotPink else C.StoneDark)
	end
end

function Shop.open(tab: string?)
	refreshAll()
	Shop.showTab(tab or currentTab)
	Ui.openModal(panel)
end

function Shop.mount()
	panel = Ui.panel("CAMARIM", Vector2.new(680, 400), C.HotPink)
	local body = panel.body

	-- espelho de camarim à esquerda
	local left: Frame = Ui.new("Frame", {
		Name = "Espelho",
		Size = UDim2.new(0, 230, 1, 0),
		BackgroundTransparency = 1,
		Parent = body,
	})
	mirror = Ui.new("Frame", {
		Name = "Vidro",
		Position = UDim2.fromOffset(14, 20),
		Size = UDim2.fromOffset(200, 196),
		BackgroundColor3 = C.Lilac,
		Parent = left,
	})
	Ui.corner(mirror, 26)
	Ui.stroke(mirror, C.Butter, 5)
	Ui.gradient(mirror, Color3.fromRGB(150, 120, 200), Color3.fromRGB(30, 18, 50), 90)
	local lamps = Ui.bulbs(mirror, C.Butter, 24, 10)
	Ui.chase(lamps, C.Butter, Color3.fromRGB(255, 250, 230), 0.5)
	mirrorArt = Ui.new("Frame", {
		Name = "Reflexo",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = mirror,
	})
	-- risco de brilho do vidro
	local glare: Frame = Ui.new("Frame", {
		Position = UDim2.fromOffset(26, 14),
		Size = UDim2.fromOffset(10, 70),
		Rotation = 24,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.75,
		ZIndex = 8,
		Parent = mirror,
	})
	Ui.round(glare)
	itemName = Ui.label(left, {
		Position = UDim2.fromOffset(0, 226),
		Size = UDim2.new(1, 0, 0, 26),
		Font = Ui.Display,
		TextSize = 22,
		TextColor3 = C.Cream,
		Text = "",
	})
	Ui.fit(itemName, 22, 12)
	Ui.textStroke(itemName, C.Night, 2)
	itemBlurb = Ui.label(left, {
		Position = UDim2.fromOffset(6, 252),
		Size = UDim2.new(1, -12, 0, 30),
		Font = Ui.Body,
		TextSize = 12,
		TextColor3 = C.Pink,
		TextWrapped = true,
		Text = "",
	})
	Ui.fit(itemBlurb, 12, 8)
	action = Ui.button(left, {
		text = "…",
		color = C.HotPink,
		size = UDim2.new(1, -20, 0, 50),
		position = UDim2.new(0.5, 0, 1, -4),
		anchor = Vector2.new(0.5, 1),
		textSize = 19,
		onClick = onAction,
	})

	-- etiquetas à direita
	local right: Frame = Ui.new("Frame", {
		Name = "Lado",
		Position = UDim2.fromOffset(240, 0),
		Size = UDim2.new(1, -240, 1, 0),
		BackgroundTransparency = 1,
		Parent = body,
	})
	local tabRow: Frame = Ui.new("Frame", {
		Size = UDim2.new(1, -140, 0, 46),
		Position = UDim2.fromOffset(0, 6),
		BackgroundTransparency = 1,
		Parent = right,
	})
	Ui.list(tabRow, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Left)
	for i, def in { { "trails", "RASTROS" }, { "auras", "ECO" }, { "vip", "VIP" } } do
		local key, label = def[1], def[2]
		tabs[key] = Ui.button(tabRow, {
			text = label,
			color = C.StoneDark,
			size = UDim2.fromOffset(if key == "trails" then 104 else 70, 42),
			textSize = 16,
			radius = 12,
			depth = 4,
			layoutOrder = i,
			onClick = function()
				Shop.showTab(key)
			end,
		})
	end
	local wallet: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 10),
		Size = UDim2.fromOffset(130, 34),
		BackgroundColor3 = C.Night,
		Parent = right,
	})
	Ui.round(wallet)
	Ui.stroke(wallet, C.Gold, 2.5)
	Ui.spark(wallet, 28, { Position = UDim2.fromOffset(4, 3) })
	balance = Ui.label(wallet, {
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(1, -42, 1, 0),
		Font = Ui.Display,
		TextSize = 20,
		TextColor3 = C.Butter,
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
		tag(trailsPage, t.order, "trail", t.id, t.name, trailArt(t), trailPrice(t))
	end
	local aurasPage = makePage("auras")
	for _, a in Catalog.Auras do
		tag(aurasPage, a.order, "aura", a.id, a.name, auraArt(a), auraPrice(a))
	end
	vipPage()
	Shop.showTab("trails")
	select("trail", Catalog.DefaultTrail)
end

-- Para as fotos: abre já numa aba com uma etiqueta escolhida.
function Shop.preview(tab: string, kind: string, id: string)
	refreshAll()
	Shop.showTab(tab)
	select(kind, id)
	Ui.openModal(panel)
end

function Shop.init()
	Shop.mount()
	State.ProfileChanged:connect(function()
		if Ui.isOpen(panel) then
			refreshAll()
		end
		local sb = sideButton
		if sb then
			-- aviso no camarim quando dá para comprar algo novo
			local canBuy = false
			for _, t in Catalog.Trails do
				if not t.vipOnly and not owned(t.id) and t.price > 0 and coins() >= t.price then
					canBuy = true
				end
			end
			sb.setBadge(canBuy)
		end
	end)
	sideButton = Hud.addSideButton("CAMARIM", C.HotPink, 1, function()
		Shop.open()
	end)
end

function Shop.start() end

return Shop

--!strict
-- A Vendinha da Dona Chica: luvas (soco mais forte), tênis (corre mais) e a aba de Robux.
-- O preço mostrado é o mesmo que o servidor confere. Robux com ID 0 aparece como "em breve".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)

local C = Config.Colors

local Shop = {}

local panel: Ui.Panel
local grid: ScrollingFrame
local tab = "glove"
local tabButtons: { [string]: Ui.Button } = {}

-- Desenho do tênis: sola + cabedal + cadarço (sem imagem)
local function shoeIcon(parent: Instance, color: Color3, trim: Color3, size: number): Frame
	local f: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(size, size * 0.7), BackgroundTransparency = 1, Parent = parent })
	local sole: Frame = Ui.new("Frame", { Position = UDim2.fromScale(0, 0.72), Size = UDim2.fromScale(1, 0.24), BackgroundColor3 = trim, ZIndex = 8, Parent = f })
	Ui.corner(sole, 6)
	Ui.stroke(sole, C.Ink, 1.5, 0.3)
	local body: Frame = Ui.new("Frame", { Position = UDim2.fromScale(0.04, 0.22), Size = UDim2.fromScale(0.62, 0.56), BackgroundColor3 = color, ZIndex = 9, Parent = f })
	Ui.corner(body, 10)
	Ui.stroke(body, C.Ink, 1.5, 0.3)
	local toe: Frame = Ui.new("Frame", { Position = UDim2.fromScale(0.4, 0.42), Size = UDim2.fromScale(0.58, 0.36), BackgroundColor3 = color, ZIndex = 9, Parent = f })
	Ui.corner(toe, 12)
	Ui.stroke(toe, C.Ink, 1.5, 0.3)
	for i = 0, 2 do
		Ui.new("Frame", { Position = UDim2.fromScale(0.22 + i * 0.12, 0.34 + i * 0.05), Size = UDim2.fromScale(0.14, 0.05), Rotation = -20, BackgroundColor3 = trim, BorderSizePixel = 0, ZIndex = 10, Parent = f })
	end
	return f
end

type Entry = { id: string, name: string, blurb: string, price: number, stat: string, color: Color3, trim: Color3 }

local function entries(kind: string): { Entry }
	local out: { Entry } = {}
	if kind == "glove" then
		for _, g in Catalog.Gloves do
			table.insert(out, { id = g.id, name = g.name, blurb = g.blurb, price = g.price, stat = `Soco ×{g.power}`, color = g.color, trim = g.trim })
		end
	else
		for _, s in Catalog.Shoes do
			table.insert(out, { id = s.id, name = s.name, blurb = s.blurb, price = s.price, stat = `Pique ×{s.pique}`, color = s.color, trim = s.trim })
		end
	end
	return out
end

local function itemCard(kind: string, e: Entry, view: Types.ProfileView, order: number)
	local holder: Frame = Ui.new("Frame", { Name = e.id, BackgroundTransparency = 1, LayoutOrder = order, Parent = grid })
	local equipped = (kind == "glove" and view.glove == e.id) or (kind == "shoe" and view.shoe == e.id)
	local owned = view.owned[e.id] == true or e.price == 0
	local paper = Ui.sticker(holder, { size = UDim2.new(1, -8, 1, -10), position = UDim2.fromOffset(4, 4), color = if equipped then C.Egg else C.Cream, rotation = ((order % 3) - 1) * 1.2, radius = 12, shadow = 4, zindex = 6 })
	-- vitrine
	local show: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(58, 58), BackgroundColor3 = e.color:Lerp(C.White, 0.7), ZIndex = 7, Parent = paper })
	Ui.corner(show, 12)
	Ui.stroke(show, C.Ink, 1.5, 0.3)
	if kind == "glove" then
		Ui.fist(show, 44, e.color, { Position = UDim2.fromOffset(7, 6), ZIndex = 8 })
	else
		local s = shoeIcon(show, e.color, e.trim, 48)
		s.Position = UDim2.fromOffset(5, 12)
	end
	local name = Ui.label(paper, { Position = UDim2.fromOffset(72, 6), Size = UDim2.new(1, -78, 0, 20), Text = e.name, Font = Ui.Display, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
	Ui.fit(name, 15, 9)
	local stat = Ui.label(paper, { Position = UDim2.fromOffset(72, 26), Size = UDim2.new(1, -78, 0, 18), Text = e.stat, Font = Ui.Display, TextSize = 15, TextColor3 = C.TomatoDeep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
	if kind == "shoe" then
		stat.TextColor3 = C.SkyDeep
	end
	local blurb = Ui.label(paper, { Position = UDim2.fromOffset(72, 44), Size = UDim2.new(1, -78, 0, 26), Text = e.blurb, Font = Ui.Hand, TextSize = 12, TextColor3 = C.InkSoft, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 7 })
	Ui.fit(blurb, 12, 8)
	local text, color, enabled = "", C.Grass, true
	if equipped then
		text, color, enabled = "USANDO", C.InkSoft, false
	elseif owned then
		text, color = "USAR", C.Turquoise
	else
		text = "$ " .. Formula.short(e.price)
		color = if view.coins >= e.price then C.Grass else C.Tomato
	end
	local b = Ui.button(paper, {
		text = text,
		color = color,
		size = UDim2.new(1, -16, 0, 34),
		position = UDim2.new(0, 8, 1, -42),
		textSize = 17,
		radius = 10,
		depth = 4,
		zindex = 8,
		sound = if owned then "Click" else "Purchase",
		onClick = function()
			if owned then
				Net.event("EquipItem"):FireServer(kind, e.id)
			elseif view.coins >= e.price then
				Net.event("BuyItem"):FireServer(kind, e.id)
			else
				Hud.toast(`Faltam {Formula.short(e.price - view.coins)} moedas.`, C.Tomato)
			end
		end,
	})
	if not enabled then
		b.setEnabled(false)
	end
end

local function robuxCard(name: string, blurb: string, robux: number, color: Color3, order: number)
	local holder: Frame = Ui.new("Frame", { Name = name, BackgroundTransparency = 1, LayoutOrder = order, Parent = grid })
	local paper = Ui.sticker(holder, { size = UDim2.new(1, -8, 1, -10), position = UDim2.fromOffset(4, 4), color = C.Cream, rotation = ((order % 3) - 1) * 1.2, radius = 12, shadow = 4, zindex = 6 })
	local band: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 26), BackgroundColor3 = color, ZIndex = 7, Parent = paper })
	Ui.corner(band, 8)
	Ui.stroke(band, C.Ink, 1.5, 0.3)
	local n = Ui.label(band, { Size = UDim2.fromScale(1, 1), Text = name, Font = Ui.Display, TextSize = 16, TextColor3 = C.White, ZIndex = 8 })
	Ui.textStroke(n, C.Ink, 2)
	Ui.fit(n, 16, 10)
	local bl = Ui.label(paper, { Position = UDim2.fromOffset(10, 38), Size = UDim2.new(1, -20, 0, 34), Text = blurb, Font = Ui.Body, TextSize = 12, TextWrapped = true, TextColor3 = C.InkSoft, ZIndex = 7 })
	Ui.fit(bl, 12, 8)
	local b = Ui.button(paper, { text = `R$ {robux} · em breve`, color = C.InkSoft, size = UDim2.new(1, -16, 0, 34), position = UDim2.new(0, 8, 1, -42), textSize = 14, radius = 10, depth = 4, zindex = 8 })
	b.setEnabled(false)
end

local function render()
	local view = State.profile
	if not view or not grid then
		return
	end
	for _, ch in grid:GetChildren() do
		if ch:IsA("Frame") then
			ch:Destroy()
		end
	end
	for k, b in tabButtons do
		b.setColor(if k == tab then C.Egg else C.Paper)
		b.label.TextColor3 = if k == tab then C.White else C.InkSoft
		b.root.Position = UDim2.fromOffset(b.root.Position.X.Offset, if k == tab then -6 else 0)
	end
	if tab == "robux" then
		for i, p in Catalog.Passes do
			robuxCard(p.name, p.blurb, p.robux, p.color, i)
		end
		for i, p in Catalog.Products do
			robuxCard(p.name, p.blurb, p.robux, p.color, 10 + i)
		end
		return
	end
	for i, e in entries(tab) do
		itemCard(tab, e, view, i)
	end
end

function Shop.open()
	render()
	Ui.openModal(panel)
end

function Shop.init()
	panel = Ui.panel("VENDINHA DA DONA CHICA", Vector2.new(620, 360), C.Egg)
	local body = panel.body
	-- abas: etiquetas de fichário
	local tabsRow: Frame = Ui.new("Frame", { Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 4), BackgroundTransparency = 1, ZIndex = 7, Parent = body })
	for i, spec in { { "glove", "LUVAS" }, { "shoe", "TÊNIS" }, { "robux", "ROBUX" } } do
		local key = spec[1]
		tabButtons[key] = Ui.button(tabsRow, {
			text = spec[2],
			color = C.Paper,
			textColor = C.InkSoft,
			size = UDim2.fromOffset(110, 38),
			position = UDim2.fromOffset((i - 1) * 118 + 20, 0),
			textSize = 18,
			radius = 10,
			depth = 4,
			zindex = 8,
			rotation = (i - 2) * 1.5,
			onClick = function()
				tab = key
				render()
			end,
		})
	end
	grid = Ui.new("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 1, -50),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = C.Ink,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 7,
		Parent = body,
	})
	Ui.new("UIGridLayout", {
		CellSize = UDim2.new(1 / 3, -4, 0, 128),
		CellPadding = UDim2.fromOffset(4, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	Ui.padding(grid, 4, 6)
	Hud.menu.shop = Shop.open
	State.ProfileChanged:connect(function()
		if Ui.isOpen(panel) then
			render()
		end
	end)
end

return Shop

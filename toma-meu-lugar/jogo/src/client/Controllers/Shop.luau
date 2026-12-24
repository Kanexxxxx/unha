--!strict
-- A Vendinha da Dona Chica: luvas, tênis, casa (ninho, sacola, pombo), enfeites, auras e a aba de Robux.
-- O preço mostrado é o mesmo que o servidor confere. Robux com ID 0 aparece como "em breve".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Enfeites = require(ReplicatedStorage.Shared.Enfeites)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Arte = require(ReplicatedStorage.Shared.Arte)
local Usos = require(ReplicatedStorage.Shared.Usos)
local Types = require(ReplicatedStorage.Shared.Types)
local Pintura = require(script.Parent.Parent.Lib.Pintura)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Vitrine = require(script.Parent.Parent.Lib.Vitrine)
local Ficha = require(script.Parent.Ficha)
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

-- cartão largo: faixa colorida, explicação e um botão
type Offer = { name: string, blurb: string, color: Color3, text: string, button: Color3, on: boolean, click: (() -> ())?, picture: ((parent: Frame) -> ())? }
local function offerCard(o: Offer, order: number)
	local holder: Frame = Ui.new("Frame", { Name = o.name, BackgroundTransparency = 1, LayoutOrder = order, Parent = grid })
	local paper = Ui.sticker(holder, { size = UDim2.new(1, -8, 1, -10), position = UDim2.fromOffset(4, 4), color = C.Cream, radius = 12, shadow = 4, zindex = 6 })
	local left = 10
	local pic = o.picture
	if pic then
		local show: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(62, 62), BackgroundColor3 = o.color:Lerp(C.White, 0.66), ClipsDescendants = true, ZIndex = 7, Parent = paper })
		Ui.corner(show, 10)
		Ui.stroke(show, C.Ink, 1.5, 0.3)
		pic(show)
		left = 78
	else
		local band: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(6, 8), Size = UDim2.new(0, 7, 0, 62), BackgroundColor3 = o.color, BorderSizePixel = 0, ZIndex = 7, Parent = paper })
		Ui.corner(band, 3)
		left = 20
	end
	local n = Ui.label(paper, { Position = UDim2.fromOffset(left, 6), Size = UDim2.new(1, -left - 8, 0, 20), Text = o.name, Font = Ui.Display, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 })
	Ui.fit(n, 16, 9)
	local bl = Ui.label(paper, { Position = UDim2.fromOffset(left, 26), Size = UDim2.new(1, -left - 8, 0, 46), Text = o.blurb, Font = Ui.Body, TextSize = 12, TextWrapped = true, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 7 })
	Ui.fit(bl, 12, 8)
	local b = Ui.button(paper, { text = o.text, color = o.button, size = UDim2.new(1, -16, 0, 34), position = UDim2.new(0, 8, 1, -42), textSize = 15, radius = 10, depth = 4, zindex = 8, onClick = o.click })
	b.setEnabled(o.on)
end

local function robuxOffer(name: string, blurb: string, robux: number, color: Color3, suffix: string): Offer
	return { name = name, blurb = blurb, color = color, text = `{robux} Robux{suffix} · em breve`, button = C.InkSoft, on = false, click = nil, picture = nil }
end

-- compra com moedas: o servidor confere tudo de novo
local function coinOffer(name: string, blurb: string, price: number, color: Color3, kind: string, id: string, coins: number, picture: ((Frame) -> ())?): Offer
	return {
		name = name,
		blurb = blurb,
		color = color,
		text = "$ " .. Formula.short(price),
		button = if coins >= price then C.Grass else C.Tomato,
		on = true,
		picture = picture,
		click = function()
			local v = State.profile
			if v and v.coins < price then
				Hud.toast(`Faltam {Formula.short(price - v.coins)} moedas.`, C.Tomato)
			else
				Net.event("BuyItem"):FireServer(kind, id)
			end
		end,
	}
end

local function drawCasa(view: Types.ProfileView)
	if view.nestCost > 0 then
		offerCard(coinOffer(Config.NestNames[view.nestLevel + 1] or "Ninho maior", `Reforma: +1 vaga e cara nova. Hoje: {Config.NestNames[view.nestLevel] or ""}.`, view.nestCost, C.Turquoise, "ninho", "", view.coins, function(p)
			-- casinha de tijolo
			Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.88), Size = UDim2.fromScale(0.6, 0.44), BackgroundColor3 = C.Cream, BorderSizePixel = 0, ZIndex = 8, Parent = p })
			local roof: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromScale(0.5, 0.5), Rotation = 45, BackgroundColor3 = C.Tomato, ZIndex = 7, Parent = p })
			Ui.corner(roof, 4)
			Ui.egg(p, 22, C.Egg, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.88), ZIndex = 9 })
		end), 1)
	else
		offerCard({ name = Config.NestNames[view.nestLevel] or "Ninho", blurb = "Seu ninho já chegou no topo. Não tem mais bonito no quintal.", color = C.Gold, text = "COMPLETO", button = C.InkSoft, on = false, click = nil, picture = nil }, 1)
	end
	local sack = function(p: Frame)
		Hud.sackIcon(p, 42, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 8 })
	end
	if view.sackCost > 0 then
		offerCard(coinOffer("Sacola maior", `Carregue {view.carryMax + 1} ovos por viagem. Hoje cabem {view.carryMax}.`, view.sackCost, C.Egg, "sacola", "", view.coins, sack), 2)
	else
		offerCard({ name = "Sacola maior", blurb = `A maior da feira: {view.carryMax} ovos por viagem.`, color = C.Egg, text = "COMPLETA", button = C.InkSoft, on = false, click = nil, picture = sack }, 2)
	end
	offerCard(coinOffer("Pombo-correio", `Com ovo na mão, solte o pombo: ele leva para casa e você continua. Você tem {view.correio}.`, Config.Courier.Price * (1 + view.rebirths), C.Sky, "pombo", "", view.coins, nil), 3)
end

local function drawAcess(view: Types.ProfileView)
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	for i, a in Enfeites.Acessorios do
		local picture = function(p: Frame)
			local src = moldes and moldes:FindFirstChild("ac_" .. a.id)
			if src then
				local m = Instance.new("Model")
				src:Clone().Parent = m
				Ui.viewport(p, m, { ZIndex = 8 }, false)
				m:Destroy()
			end
		end
		if view.owned["ac_" .. a.id] then
			offerCard({ name = a.name, blurb = "É seu. Vista pela ficha de qualquer bicho, no Álbum.", color = C.Pink, text = "JÁ É SEU", button = C.InkSoft, on = false, click = nil, picture = picture }, i)
		else
			offerCard(coinOffer(a.name, "Serve em todos os seus bichos.", a.moeda, C.Pink, "acess", a.id, view.coins, picture), i)
		end
	end
end

local function drawAuras(view: Types.ProfileView)
	for i, a in Enfeites.Auras do
		local picture = function(p: Frame)
			p.BackgroundColor3 = a.cor:Lerp(C.Ink, 0.7)
			-- o seu bicho (ou o Caramelo, que é de todo mundo) já vestido com ela, vivo
			if not Vitrine.viva(p, if view.mate ~= "" then view.mate else "caramelo", { aura = a.aura, cor = a.cor, rank = 4, folga = 1.24, props = { ZIndex = 8 } }) then
				Pintura.vestir(p, a.aura, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1.02, 1.02), 8, 9)
			end
		end
		if view.owned["au_" .. a.id] then
			offerCard({ name = a.name, blurb = a.line, color = a.cor, text = "USAR EM MIM", button = C.Turquoise, on = true, picture = picture, click = function()
				Ficha.open("")
			end }, i)
		else
			offerCard(coinOffer(a.name, a.line .. " Vale em você e nos bichos.", a.moeda, a.cor, "aura", a.id, view.coins, picture), i)
		end
	end
end

local drawn = ""
local function render()
	local view = State.profile
	if not view or not grid then
		return
	end
	-- só refaz quando algo que aparece aqui mudou: moeda pingando não pode apagar o botão embaixo do dedo
	local sig = `{tab}|{view.glove}|{view.shoe}|{view.nestLevel}|{view.sack}|{view.correio}|{view.rebirths}`
	for _, e in entries("glove") do
		sig ..= if view.coins >= e.price then "1" else "0"
	end
	for _, e in entries("shoe") do
		sig ..= if view.coins >= e.price then "1" else "0"
	end
	for _, a in Enfeites.Acessorios do
		sig ..= if view.coins >= a.moeda then "1" else "0"
	end
	for _, a in Enfeites.Auras do
		sig ..= if view.coins >= a.moeda then "1" else "0"
	end
	sig ..= (if view.coins >= view.nestCost then "a" else "b") .. (if view.coins >= view.sackCost then "a" else "b") .. (if view.coins >= Config.Courier.Price * (1 + view.rebirths) then "a" else "b")
	local keys = {}
	for k in view.owned do
		table.insert(keys, k)
	end
	table.sort(keys)
	sig ..= table.concat(keys, ",")
	if sig == drawn then
		return
	end
	if string.split(drawn, "|")[1] ~= tab then
		grid.CanvasPosition = Vector2.zero
	end
	drawn = sig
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
			offerCard(robuxOffer(p.name, p.blurb, p.robux, p.color, ""), i)
		end
		for i, p in Catalog.Products do
			offerCard(robuxOffer(p.name, p.blurb, p.robux, p.color, ""), 20 + i)
		end
		for i, c in Usos.Cestas do
			local of = robuxOffer(c.nome, c.frase, c.robux, c.cor, "")
			of.picture = function(p: Frame)
				Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.96, 0.96), BackgroundTransparency = 1, Image = (Arte :: any)[c.arte], ScaleType = Enum.ScaleType.Fit, ZIndex = 8, Parent = p })
			end
			offerCard(of, i)
		end
		local cl = Catalog.Clube
		offerCard(robuxOffer(cl.name, cl.blurb, cl.robux, cl.color, "/mês"), 0)
		return
	elseif tab == "casa" then
		drawCasa(view)
		return
	elseif tab == "acess" then
		drawAcess(view)
		return
	elseif tab == "aura" then
		drawAuras(view)
		return
	end
	for i, e in entries(tab) do
		itemCard(tab, e, view, i)
	end
end

function Shop.open(which: string?)
	if which then
		tab = which
	end
	render()
	Ui.openModal(panel)
end

function Shop.init()
	panel = Ui.panel("VENDINHA DA DONA CHICA", Vector2.new(660, 380), C.Egg)
	local body = panel.body
	-- abas: etiquetas de fichário
	local tabsRow: Frame = Ui.new("Frame", { Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 4), BackgroundTransparency = 1, ZIndex = 7, Parent = body })
	for i, spec in { { "glove", "LUVAS" }, { "shoe", "TÊNIS" }, { "casa", "CASA" }, { "acess", "ENFEITES" }, { "aura", "AURAS" }, { "robux", "ROBUX" } } do
		local key = spec[1]
		tabButtons[key] = Ui.button(tabsRow, {
			text = spec[2],
			color = C.Paper,
			textColor = C.InkSoft,
			size = UDim2.fromOffset(96, 38),
			position = UDim2.fromOffset((i - 1) * 103 + 2, 0),
			textSize = 16,
			radius = 10,
			depth = 4,
			zindex = 8,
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
	Hud.menu.shop = function()
		Shop.open()
	end
	State.ProfileChanged:connect(function()
		if Ui.isOpen(panel) then
			render()
		end
	end)
end

return Shop

--!strict
-- Mochila: em cima o ninho (o que está rendendo agora), embaixo tudo que você guardou.
-- Toque num bicho ou ovo: à direita aparece o que dá para fazer com ele.
-- Iguais ficam empilhados com ×N, para caber muita coisa sem pesar o celular.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Retratos = require(ReplicatedStorage.Shared.Retratos)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Types = require(ReplicatedStorage.Shared.Types)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Vitrine = require(script.Parent.Parent.Lib.Vitrine)
local Ficha = require(script.Parent.Ficha)
local Hud = require(script.Parent.Hud)
local Shop = require(script.Parent.Shop)
local State = require(script.Parent.State)

local C = Config.Colors
local Mochila = {}

type Cell = { from: "ninho" | "mochila", pos: number, kind: string, id: string, left: number, n: number }

local panel: Ui.Panel
local nestRow: Frame
local bagGrid: ScrollingFrame
local nestTitle: TextLabel
local bagTitle: TextLabel
local side: Frame
local picked: Cell? = nil
local drawn = ""

local function rarityOf(kind: string, id: string): (string, string)
	if kind == "egg" then
		local o = Ovos.get(id)
		return if o then o.rarity else "comum", if o then o.name else id
	end
	local d = Trecos.get(id)
	return if d then d.rarity else "comum", if d then d.name else id
end

local function molde(kind: string, id: string): Model?
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local m = moldes and moldes:FindFirstChild(if kind == "egg" then "Ovo_" .. id else id)
	return if m and m:IsA("Model") then m else nil
end

-- o que está nas vagas: lido do próprio mundo
local function nestCells(): { [number]: Cell }
	local out: { [number]: Cell } = {}
	local itens = State.items()
	local mine = State.nestIndex()
	if not itens or mine <= 0 then
		return out
	end
	for _, m in itens:GetChildren() do
		local slot = m:GetAttribute("Slot")
		if m:GetAttribute("State") == "slot" and m:GetAttribute("Nest") == mine and typeof(slot) == "number" then
			local at = m:GetAttribute("HatchAt")
			out[slot] = {
				from = "ninho",
				pos = slot,
				kind = tostring(m:GetAttribute("Kind")),
				id = tostring(m:GetAttribute("Id")),
				left = if typeof(at) == "number" then math.max(0, at - Ui.serverNow()) else 0,
				n = 1,
			}
		end
	end
	return out
end

local ORDER = Config.RarityOrder
local function bagCells(view: Types.ProfileView): { Cell }
	local by: { [string]: Cell } = {}
	local out: { Cell } = {}
	for i, s in view.bag do
		local key = s.kind .. ":" .. s.id
		local c = by[key]
		if c then
			c.n += 1
			if s.left < c.left then -- o mais perto de nascer vai na frente
				c.left, c.pos = s.left, i
			end
		else
			local new: Cell = { from = "mochila", pos = i, kind = s.kind, id = s.id, left = s.left, n = 1 }
			by[key] = new
			table.insert(out, new)
		end
	end
	table.sort(out, function(a: Cell, b: Cell): boolean
		local ra, rb = ORDER[(rarityOf(a.kind, a.id))] or 0, ORDER[(rarityOf(b.kind, b.id))] or 0
		if ra ~= rb then
			return ra > rb
		end
		return a.kind .. a.id < b.kind .. b.id
	end)
	return out
end

local function clear(f: Instance)
	for _, ch in f:GetChildren() do
		if ch:IsA("GuiObject") then
			ch:Destroy()
		end
	end
end

local function same(a: Cell?, b: Cell): boolean
	return a ~= nil and a.from == b.from and a.kind == b.kind and a.id == b.id and (a.from == "mochila" or a.pos == b.pos)
end

local render: (force: boolean?) -> ()

local function drawCell(parent: Instance, c: Cell, order: number)
	local rarity = rarityOf(c.kind, c.id)
	local color = (Config.RarityColor :: any)[rarity] :: Color3
	local on = same(picked, c)
	local f: Frame = Ui.new("Frame", { Name = c.id, Size = UDim2.fromOffset(62, 62), BackgroundColor3 = color:Lerp(C.White, 0.6), LayoutOrder = order, ZIndex = 8, Parent = parent })
	Ui.corner(f, 9)
	Ui.stroke(f, if on then C.Tomato else C.Ink, if on then 3 else 1.5, 0)
	-- bicho usa o retrato (leve); ovo continua em 3D
	local foto: ImageLabel = Ui.new("ImageLabel", { Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ZIndex = 9, Parent = f })
	if c.kind ~= "treco" or not Retratos.poe(foto, c.id) then
		foto:Destroy()
		Ui.viewport(f, molde(c.kind, c.id), { ZIndex = 9 }, false)
	end
	local band: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 5, 1, -4), Size = UDim2.new(1, -10, 0, 4), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 10, Parent = f })
	Ui.corner(band, 2)
	if c.n > 1 then
		local n = Ui.label(f, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 0), Size = UDim2.fromOffset(34, 18), Text = "×" .. c.n, Font = Ui.Display, TextSize = 15, TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 11 })
		Ui.textStroke(n, C.Ink, 2)
	end
	local press: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 12, Parent = f })
	press.Activated:Connect(function()
		Ui.sfx("clique")
		picked = c
		render(true)
	end)
end

local function drawSide(view: Types.ProfileView, free: boolean)
	clear(side)
	local c = picked
	if not c then
		Hud.sackIcon(side, 74, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 34), ZIndex = 9 })
		Ui.label(side, { Position = UDim2.fromOffset(10, 122), Size = UDim2.new(1, -20, 0, 70), Text = "Toque num bicho ou ovo para trocar, dar nome, enfeitar ou vender.", TextWrapped = true, Font = Ui.BodyBold, TextSize = 13, TextColor3 = C.InkSoft, ZIndex = 9 })
		return
	end
	local rarity, base = rarityOf(c.kind, c.id)
	local color = (Config.RarityColor :: any)[rarity] :: Color3
	local pet = view.pets[c.id]
	local show: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(10, 8), Size = UDim2.new(1, -20, 0, 104), BackgroundColor3 = color:Lerp(C.White, 0.6), ZIndex = 9, Parent = side })
	Ui.corner(show, 8)
	if c.kind == "treco" then
		Vitrine.viva(show, c.id, { props = { ZIndex = 10 }, folga = 1.3 })
	else
		Ui.viewport(show, molde(c.kind, c.id), { ZIndex = 10 }, true)
	end
	local own = if c.kind == "treco" and pet and pet.nome ~= "" then pet.nome else nil
	local n = Ui.label(side, { Position = UDim2.fromOffset(8, 114), Size = UDim2.new(1, -16, 0, 22), Text = own or base, Font = Ui.Display, TextSize = 17, ZIndex = 9 })
	Ui.fit(n, 17, 10)
	local def = Trecos.get(c.id)
	local sub = if c.kind == "egg" then `nasce em {Ui.clock(math.ceil(c.left))} no ninho` elseif def then `{if own then base .. " · " else ""}+{Formula.short(def.income)}/s` else ""
	local s = Ui.label(side, { Position = UDim2.fromOffset(8, 135), Size = UDim2.new(1, -16, 0, 16), Text = sub, Font = Ui.BodyBold, TextSize = 12, TextColor3 = C.InkSoft, ZIndex = 9 })
	Ui.fit(s, 12, 8)
	local y = 156
	local function act(text: string, col: Color3, fn: () -> ())
		Ui.button(side, { text = text, color = col, size = UDim2.new(1, -20, 0, 33), position = UDim2.fromOffset(10, y), textSize = 15, depth = 3, zindex = 10, onClick = fn })
		y += 37
	end
	if c.from == "mochila" then
		act(if free then "PÔR NO NINHO" else "TROCAR COM O PIOR", C.Turquoise, function()
			if free then
				Net.event("Mochila"):FireServer("por", c.pos, c.id)
			else
				-- sai a vaga que menos rende
				local worst, slot = math.huge, 0
				for at, q in nestCells() do
					local d = Trecos.get(q.id)
					local w = if q.kind == "treco" and d then d.income else math.huge
					if w < worst then
						worst, slot = w, at
					end
				end
				if slot == 0 then
					Hud.toast("O ninho só tem ovo chocando. Espere nascer ou guarde um.", C.Cream)
					return
				end
				Net.event("Mochila"):FireServer("trocar", c.pos, c.id, slot)
			end
			picked = nil
		end)
	else
		act("GUARDAR", C.Turquoise, function()
			Net.event("Mochila"):FireServer("guardar", c.pos)
			picked = nil
		end)
	end
	if c.kind == "treco" and def then
		act("NOME E ENFEITES", C.Lilac, function()
			Ficha.open(c.id)
		end)
		if c.from == "mochila" then
			act(`VENDER $ {Formula.short(Trecos.sellPrice(def))}`, C.Grass, function()
				Net.event("Mochila"):FireServer("vender", c.pos, c.id)
				if c.n <= 1 then
					picked = nil
				end
			end)
		end
	end
end

render = function(force: boolean?)
	local view = State.profile
	if not view then
		return
	end
	local nest = nestCells()
	local bag = bagCells(view)
	-- só redesenha quando algo mudou de verdade (moeda subindo não conta)
	local parts = { view.slotCount .. "/" .. view.nestLevel }
	for slot = 1, Config.Nest.MaxSlots do
		local c = nest[slot]
		table.insert(parts, if c then c.kind .. c.id else "-")
	end
	for _, c in bag do
		table.insert(parts, `{c.kind}{c.id}{c.n}@{c.pos}`)
	end
	local sig = table.concat(parts, "|")
	if sig == drawn and not force then
		return
	end
	drawn = sig
	clear(nestRow)
	clear(bagGrid)
	local used = 0
	for slot = 1, view.slotCount do
		local c = nest[slot]
		if c then
			used += 1
			drawCell(nestRow, c, slot)
		else
			local f: Frame = Ui.new("Frame", { Name = "Vaga", Size = UDim2.fromOffset(62, 62), BackgroundColor3 = C.Paper, LayoutOrder = slot, ZIndex = 8, Parent = nestRow })
			Ui.corner(f, 9)
			Ui.stroke(f, C.InkSoft, 1.5, 0.5)
			Ui.label(f, { Size = UDim2.fromScale(1, 1), Text = "vago", Font = Ui.Hand, TextSize = 13, TextColor3 = C.InkSoft, ZIndex = 9 })
		end
	end
	if view.slotCount < Config.Nest.MaxSlots and view.nestCost > 0 then
		local f: Frame = Ui.new("Frame", { Name = "Mais", Size = UDim2.fromOffset(62, 62), BackgroundTransparency = 1, LayoutOrder = 99, ZIndex = 8, Parent = nestRow })
		Ui.button(f, { text = "+1 VAGA", color = C.Egg, size = UDim2.fromScale(1, 1), textSize = 14, depth = 4, zindex = 9, onClick = function()
			Shop.open("casa")
		end })
	end
	-- com uma fileira só no ninho, a mochila sobe e ganha espaço
	local many = view.slotCount + (if view.slotCount < Config.Nest.MaxSlots and view.nestCost > 0 then 1 else 0)
	local top = 20 + math.ceil(many / 7) * 68
	bagTitle.Position = UDim2.fromOffset(0, top)
	bagGrid.Position = UDim2.fromOffset(-4, top + 22)
	bagGrid.Size = UDim2.new(0, 488, 1, -top - 20)
	for i, c in bag do
		drawCell(bagGrid, c, i)
	end
	nestTitle.Text = `NO NINHO  {used}/{view.slotCount}`
	bagTitle.Text = if #bag == 0 then `NA MOCHILA  0/{view.bagSize}  ·  o que não cabe no ninho vem para cá` else `NA MOCHILA  {#view.bag}/{view.bagSize}`
	local p = picked
	if p then -- quem estava escolhido ainda existe?
		local alive = false
		if p.from == "ninho" then
			local q = nest[p.pos]
			alive = q ~= nil and q.id == p.id
		else
			for _, q in bag do
				if same(p, q) then
					picked, alive = q, true
				end
			end
		end
		if not alive then
			picked = nil
		end
	end
	drawSide(view, used < view.slotCount)
end

function Mochila.open()
	picked = nil
	Hud.badge("bag", false)
	render(true)
	Ui.openModal(panel)
end

function Mochila.init()
	panel = Ui.panel("MOCHILA", Vector2.new(690, 392), C.Turquoise)
	local b = panel.body
	nestTitle = Ui.label(b, { Position = UDim2.fromOffset(0, -6), Size = UDim2.fromOffset(300, 20), Text = "", Font = Ui.Display, TextSize = 16, TextColor3 = C.TomatoDeep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 })
	Ui.button(b, { text = "ARRUMAR: OS MELHORES NO NINHO", color = C.Grass, size = UDim2.fromOffset(238, 28), position = UDim2.fromOffset(240, -12), textSize = 13, depth = 3, zindex = 9, onClick = function()
		Net.event("Mochila"):FireServer("arrumar")
	end })
	nestRow = Ui.new("Frame", { Position = UDim2.fromOffset(0, 20), Size = UDim2.fromOffset(480, 132), BackgroundTransparency = 1, ZIndex = 8, Parent = b })
	Ui.new("UIGridLayout", { CellSize = UDim2.fromOffset(62, 62), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = nestRow })
	bagTitle = Ui.label(b, { Position = UDim2.fromOffset(0, 154), Size = UDim2.fromOffset(480, 20), Text = "", Font = Ui.Display, TextSize = 16, TextColor3 = C.TomatoDeep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 })
	Ui.fit(bagTitle, 16, 10)
	bagGrid = Ui.new("ScrollingFrame", { Position = UDim2.fromOffset(-4, 176), Size = UDim2.new(0, 488, 1, -174), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.Ink, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 8, Parent = b })
	Ui.new("UIGridLayout", { CellSize = UDim2.fromOffset(62, 62), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = bagGrid })
	Ui.padding(bagGrid, 4, 4)
	side = Ui.new("Frame", { Name = "Escolhido", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -2), Size = UDim2.new(0, 160, 1, 2), BackgroundColor3 = C.Paper, ZIndex = 8, Parent = b })
	Ui.corner(side, 10)

	Hud.menu.bag = Mochila.open
	Hud.onPigeon = function()
		Net.event("Pombo"):FireServer()
	end
	State.ProfileChanged:connect(function()
		if Ui.isOpen(panel) then
			render()
		end
	end)
end

function Mochila.start()
	local acc = 0
	local me = Players.LocalPlayer
	Ui.renderStep():Connect(function(dt)
		acc += dt
		if acc < 0.4 then
			return
		end
		acc = 0
		-- a vaga muda no mundo um instante depois do perfil: confere de novo enquanto está aberta
		if Ui.isOpen(panel) then
			render()
		end
		local v = State.profile
		if me and v then
			local held = me:GetAttribute("Sacola")
			local busy = State.carrying() ~= nil or (typeof(held) == "number" and held > 0)
			Hud.setPigeon(if not busy then nil elseif v.passes.pombal then math.huge else v.correio)
		end
	end)
end

return Mochila

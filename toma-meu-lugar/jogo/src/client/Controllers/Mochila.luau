--!strict
-- A estante da Dona Chica: em cima os ninhos de palha (quem está rendendo), embaixo as prateleiras com tudo que
-- você guardou, cada um com sua etiqueta. Quem você toca aparece vivo no espelho do guarda-roupa, no lugar dele.
-- Iguais ficam juntos com ×N, para caber muita coisa sem pesar o celular.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Arte = require(ReplicatedStorage.Shared.Arte)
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
local nestCellsLayout: UIGridLayout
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
-- como a estante se arruma; tocar no botão passa para a próxima
local MODOS = { { id = "raridade", nome = "MAIS RAROS ANTES" }, { id = "renda", nome = "MAIS RENDA ANTES" }, { id = "ovos", nome = "OVOS ANTES" }, { id = "nome", nome = "DE A A Z" } }
local modo = 1
local botaoModo: Ui.Button
local function renda(c: Cell): number
	local d = if c.kind == "treco" then Trecos.get(c.id) else nil
	return if d then d.income else 0
end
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
		local m = MODOS[modo].id
		if m == "renda" and renda(a) ~= renda(b) then
			return renda(a) > renda(b)
		elseif m == "ovos" and a.kind ~= b.kind then
			return a.kind == "egg"
		elseif m == "ovos" and a.kind == "egg" and a.left ~= b.left then
			return a.left < b.left -- o mais perto de nascer primeiro
		elseif m == "nome" then
			local _, na = rarityOf(a.kind, a.id)
			local _, nb = rarityOf(b.kind, b.id)
			if na ~= nb then
				return na < nb
			end
		end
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

local relogios: { { l: TextLabel, slot: number, frase: string? } } = {} -- ovos chocando: o tempo corre na tela
local POR_FILA = 6 -- quantos cabem em cada prateleira
local FILA = 98 -- altura de uma prateleira

-- o bicho (retrato, leve) ou o ovo (3D), em pé no lugar
local function boneco(parent: Instance, c: Cell, size: UDim2, position: UDim2, z: number): GuiObject
	local foto: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = position, Size = size, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, ZIndex = z, Parent = parent })
	if c.kind == "treco" and Retratos.poe(foto, c.id) then
		return foto
	end
	foto:Destroy()
	return Ui.viewport(parent, molde(c.kind, c.id), { AnchorPoint = Vector2.new(0.5, 1), Position = position, Size = size, ZIndex = z }, false)
end

local function toca(f: GuiObject, corpo: GuiObject, c: Cell)
	local press: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 30, Parent = f })
	press.Activated:Connect(function()
		Ui.sfx("clique")
		picked = c
		render(true)
	end)
	if same(picked, c) then
		-- o escolhido dá um pulinho e fica com um clarão atrás
		local luz: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromScale(0.96, 0.9), BackgroundColor3 = C.Egg, BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 9, Parent = f })
		Ui.round(luz)
		Ui.stroke(luz, C.White, 2, 0.1)
		local pos = corpo.Position
		corpo.Position = pos - UDim2.fromOffset(0, 9)
		Ui.tween(corpo, TweenInfo.new(0.34, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { Position = pos })
	end
end

-- uma vaga do ninho: a palha de trás, quem está nela, a palha da frente
local function drawNinho(parent: Instance, c: Cell?, order: number, lado: number)
	local f: Frame = Ui.new("Frame", { Name = if c then c.id else "Vaga", Size = UDim2.fromOffset(lado, lado), BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 9, Parent = parent })
	local function palha(parte: number, z: number)
		Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, if parte == 0 then -lado * 0.18 else lado * 0.06), Size = UDim2.new(1, 0, 0, lado / 2), BackgroundTransparency = 1, Image = Arte.es_ninho, ImageRectOffset = Vector2.new(0, parte * 128), ImageRectSize = Vector2.new(256, 128), ZIndex = z, Parent = f })
	end
	palha(0, 10)
	palha(1, 13)
	if c then
		local corpo = boneco(f, c, UDim2.fromOffset(lado * 0.8, lado * 0.8), UDim2.new(0.5, 0, 1, -lado * 0.17), 12)
		if c.kind == "egg" then
			local t = Ui.label(f, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 2), Size = UDim2.new(1, 0, 0, 16), Text = Ui.clock(math.ceil(c.left)), Font = Ui.Display, TextSize = 14, TextColor3 = C.White, ZIndex = 15 })
			Ui.textStroke(t, C.Ink, 2)
			table.insert(relogios, { l = t, slot = c.pos })
		end
		toca(f, corpo, c)
	else
		local t = Ui.label(f, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -lado * 0.12), Size = UDim2.new(1, 0, 0, 16), Text = "vago", Font = Ui.BodyBold, TextSize = 12, TextColor3 = C.Cream, ZIndex = 15 })
		Ui.textStroke(t, C.Ink, 2)
	end
end

-- um lugar na prateleira: sombra, bicho e a etiqueta de papel amarrada, na cor da raridade
local function drawCell(parent: Instance, c: Cell, x: number)
	local rarity = rarityOf(c.kind, c.id)
	local color = (Config.RarityColor :: any)[rarity] :: Color3
	local f: Frame = Ui.new("Frame", { Name = c.id, Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(92, FILA - 4), BackgroundTransparency = 1, ZIndex = 9, Parent = parent })
	local sombra: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 74), Size = UDim2.fromOffset(56, 9), BackgroundColor3 = Color3.fromRGB(30, 12, 4), BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 9, Parent = f })
	Ui.round(sombra)
	local corpo = boneco(f, c, UDim2.fromOffset(76, 76), UDim2.new(0.5, 0, 0, 78), 11)
	local tag: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 6, 0, 73), Size = UDim2.fromOffset(52, 23), Rotation = ((c.pos * 7) % 9) - 4, BackgroundTransparency = 1, Image = Arte.es_etiqueta, ImageColor3 = color:Lerp(C.White, 0.25), ZIndex = 14, Parent = f })
	local txt = if c.kind == "egg" then Ui.clock(math.ceil(c.left)) else (function()
		local d = Trecos.get(c.id)
		return if d then "+" .. Formula.short(d.income) else ""
	end)()
	local l = Ui.label(tag, { Position = UDim2.fromScale(0.2, 0.16), Size = UDim2.fromScale(0.72, 0.74), Text = txt, Font = Ui.Display, TextSize = 13, TextColor3 = C.Ink, ZIndex = 15 })
	Ui.fit(l, 13, 8)
	if c.n > 1 then -- repetidos: a conta vai num selo no canto, sem tampar quanto cada um rende
		local selo: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2), Size = UDim2.fromOffset(32, 22), Rotation = 6, BackgroundColor3 = C.TomatoDeep, BorderSizePixel = 0, ZIndex = 16, Parent = f })
		Ui.corner(selo, 7)
		Ui.stroke(selo, C.Cream, 2)
		Ui.label(selo, { Size = UDim2.fromScale(1, 1), Text = "×" .. c.n, Font = Ui.Display, TextSize = 15, TextColor3 = C.White, ZIndex = 17 })
	end
	toca(f, corpo, c)
end

local function drawSide(view: Types.ProfileView, free: boolean)
	clear(side)
	local c = picked
	local ESP = 216 -- o espelho
	local function espelho()
		Ui.new("ImageLabel", { Name = "Espelho", Size = UDim2.fromOffset(ESP, ESP), Position = UDim2.fromOffset(4, 0), BackgroundTransparency = 1, Image = Arte.es_espelho, ZIndex = 14, Parent = side })
	end
	local dentro, borda = UDim2.fromOffset(ESP * 0.84, ESP * 0.84), UDim2.fromOffset(4 + ESP * 0.08, ESP * 0.08)
	if not c then
		local vidro: Frame = Ui.new("Frame", { Size = dentro, Position = borda, BackgroundColor3 = Color3.fromRGB(150, 196, 200), BorderSizePixel = 0, ZIndex = 9, Parent = side })
		Ui.corner(vidro, 14)
		Ui.gradient(vidro, Color3.fromRGB(226, 246, 246), Color3.fromRGB(120, 160, 170), 60)
		for i, w in { 26, 10 } do -- brilho do vidro
			Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.24 + i * 0.13, 0, 0.36, 0), Size = UDim2.fromOffset(w, 92), Rotation = 34, BackgroundColor3 = C.White, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 10, Parent = vidro })
		end
		Hud.sackIcon(side, 84, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 78), ZIndex = 11 })
		espelho()
		local papel: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(14, ESP + 14), Size = UDim2.new(1, -28, 0, 84), Rotation = -1.4, BackgroundColor3 = C.Cream, BorderSizePixel = 0, ZIndex = 9, Parent = side })
		Ui.corner(papel, 4)
		Ui.label(papel, { Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 1, -12), Text = "Toque em alguém da estante. Dá para trocar de ninho, dar nome, enfeitar ou vender.", TextWrapped = true, Font = Ui.BodyBold, TextSize = 14, TextColor3 = C.Ink, ZIndex = 10 })
		return
	end
	local rarity, base = rarityOf(c.kind, c.id)
	local color = (Config.RarityColor :: any)[rarity] :: Color3
	local pet = view.pets[c.id]
	if c.kind == "treco" then
		local forte = (ORDER[rarity] or 1) >= 3
		Vitrine.janela(side, c.id, dentro, borda, 9, 0.08, 330, { folga = if forte then 1.4 else 1.05, props = { ZIndex = 11, Size = if forte then UDim2.fromScale(1.5, 1.5) else UDim2.fromScale(1.12, 1.12) } })
	else
		local fundo: Frame = Ui.new("Frame", { Size = dentro, Position = borda, BackgroundColor3 = color:Lerp(Color3.fromRGB(255, 206, 120), if rarity == "comum" then 0.7 else 0.25), ClipsDescendants = true, BorderSizePixel = 0, ZIndex = 9, Parent = side })
		Ui.corner(fundo, 14)
		Ui.gradient(fundo, C.White, Color3.fromRGB(120, 90, 80), 90)
		for parte = 0, 1 do
			Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, if parte == 0 then 0.8 else 1.02), Size = UDim2.fromScale(1, 0.5), BackgroundTransparency = 1, Image = Arte.es_ninho, ImageRectOffset = Vector2.new(0, parte * 128), ImageRectSize = Vector2.new(256, 128), ZIndex = 10 + parte * 2, Parent = fundo })
		end
		Ui.viewport(fundo, molde(c.kind, c.id), { ZIndex = 11, Position = UDim2.fromScale(0, -0.06) }, true, 1.12)
	end
	espelho()
	-- plaqueta do nome, na cor da raridade
	local own = if c.kind == "treco" and pet and pet.nome ~= "" then pet.nome else nil
	local def = Trecos.get(c.id)
	local placa: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(10, ESP - 8), Size = UDim2.new(1, -20, 0, 46), BackgroundColor3 = C.Cream, BorderSizePixel = 0, ZIndex = 16, Parent = side })
	Ui.corner(placa, 6)
	Ui.stroke(placa, color, 3, 0)
	local n = Ui.label(placa, { Position = UDim2.fromOffset(8, 2), Size = UDim2.new(1, -16, 0, 25), Text = own or base, Font = Ui.Display, TextSize = 20, TextColor3 = C.Ink, ZIndex = 17 })
	Ui.fit(n, 20, 10)
	local sub = if c.kind == "egg" then `nasce em {Ui.clock(math.ceil(c.left))} no ninho` elseif def then `{if own then base .. " · " else ""}+{Formula.short(def.income)}/s` else ""
	local s = Ui.label(placa, { Position = UDim2.fromOffset(8, 26), Size = UDim2.new(1, -16, 0, 16), Text = sub, Font = Ui.BodyBold, TextSize = 14, TextColor3 = C.InkSoft, ZIndex = 17 })
	Ui.fit(s, 14, 10)
	if c.kind == "egg" and c.from == "ninho" then
		table.insert(relogios, { l = s, slot = c.pos, frase = "nasce em %s no ninho" })
	end
	local y = ESP + 46
	local function act(text: string, col: Color3, fn: () -> ())
		Ui.button(side, { text = text, color = col, size = UDim2.new(1, -20, 0, 42), position = UDim2.fromOffset(10, y), textSize = 17, depth = 4, zindex = 10, onClick = fn })
		y += 47
	end
	if c.from == "mochila" then
		-- diz com quem troca e quanto ganha antes da pessoa apertar
		local pior: Cell? = nil
		for _, q in nestCells() do
			if q.kind == "treco" and (not pior or renda(q) < renda(pior :: Cell)) then
				pior = q
			end
		end
		if not free and pior and c.kind == "treco" then
			local d = renda(c) - renda(pior)
			local _, nome = rarityOf("treco", pior.id)
			s.Text = if d > 0 then `+{Formula.short(d)}/s a mais que {nome}` elseif d < 0 then `rende {Formula.short(-d)}/s a menos que {nome}` else `rende igual a {nome}`
			s.TextColor3 = if d > 0 then C.Grass:Lerp(C.Ink, 0.45) elseif d < 0 then C.TomatoDeep else C.InkSoft
		end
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
	local parts = { view.slotCount .. "/" .. view.nestLevel .. "/" .. modo }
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
	table.clear(relogios)
	local used = 0
	local mais = view.slotCount < Config.Nest.MaxSlots and view.nestCost > 0
	local many = view.slotCount + (if mais then 1 else 0)
	local lado = if many <= 6 then 92 else math.floor(588 / math.min(many, 8)) - 4
	local filas = math.ceil(many / 8)
	if filas > 1 then
		lado = 66
	end
	nestCellsLayout.CellSize = UDim2.fromOffset(lado, lado)
	for slot = 1, view.slotCount do
		local c = nest[slot]
		if c then
			used += 1
		end
		drawNinho(nestRow, c, slot, lado)
	end
	if mais then
		local f: Frame = Ui.new("Frame", { Name = "Mais", BackgroundTransparency = 1, LayoutOrder = 99, ZIndex = 9, Parent = nestRow })
		Ui.button(f, { text = "+1 NINHO", color = C.Egg, size = UDim2.new(1, -8, 0, 46), position = UDim2.new(0, 4, 0.5, -16), textSize = 15, depth = 4, zindex = 10, onClick = function()
			Shop.open("casa")
		end })
	end
	-- as prateleiras começam logo abaixo do ninho e vão até embaixo; sempre sobra tábua para mostrar que cabe mais
	local top = 40 + filas * (lado + 4) + 2
	bagTitle.Position = UDim2.fromOffset(16, top)
	botaoModo.root.Position = UDim2.fromOffset(440, top - 5)
	bagGrid.Position = UDim2.fromOffset(8, top + 25)
	bagGrid.Size = UDim2.new(0, 604, 1, -top - 33)
	local rows = math.max(math.ceil(#bag / POR_FILA), math.ceil((panel.frame.Size.Y.Offset - top - 33) / FILA))
	for r = 1, rows do
		local fila: Frame = Ui.new("Frame", { Name = "Fila", Size = UDim2.new(1, -8, 0, FILA), BackgroundTransparency = 1, LayoutOrder = r, ZIndex = 8, Parent = bagGrid })
		Ui.new("ImageLabel", { Name = "Tabua", Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Image = Arte.es_prateleira, ZIndex = 8, Parent = fila })
		for k = 1, POR_FILA do
			local c = bag[(r - 1) * POR_FILA + k]
			if c then
				drawCell(fila, c, 6 + (k - 1) * 97)
			end
		end
	end
	nestTitle.Text = `NO NINHO  {used}/{view.slotCount}`
	bagTitle.Text = if #bag == 0 then `NA ESTANTE  0/{view.bagSize}  ·  o que não cabe no ninho vem para cá` else `NA ESTANTE  {#view.bag}/{view.bagSize}`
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

-- escolhe pelo código (testes e atalhos): "ninho" com a vaga, ou "mochila" com o id
function Mochila.escolhe(de: string, qual: string | number)
	local v = State.profile
	if not v then
		return
	end
	for _, c in if de == "ninho" then nestCells() else bagCells(v) :: any do
		if (c :: Cell).id == qual or (de == "ninho" and (c :: Cell).pos == qual) then
			picked = c
		end
	end
	render(true)
end

function Mochila.modo(n: number)
	modo = n
	botaoModo.setText(MODOS[n].nome)
	bagGrid.CanvasPosition = Vector2.zero
	render(true)
end
Mochila._ordem = bagCells
Mochila._modos = MODOS

function Mochila.init()
	panel = Ui.quadro("Mochila", Vector2.new(872, 448))
	local b = panel.body
	-- o quartinho: papel de parede, sanca de madeira e a luz da janela
	local parede: ImageLabel = Ui.new("ImageLabel", { Name = "Parede", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(35, 84, 79), Image = Arte.es_fundo, BorderSizePixel = 0, ZIndex = 5, Parent = b })
	Ui.corner(parede, 14)
	Ui.stroke(parede, Color3.fromRGB(58, 32, 14), 6, 0)
	local function titulo(y: number): TextLabel
		local l = Ui.label(b, { Position = UDim2.fromOffset(16, y), Size = UDim2.fromOffset(400, 24), Text = "", Font = Ui.Display, TextSize = 19, TextColor3 = C.Cream, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
		Ui.textStroke(l, Color3.fromRGB(16, 40, 38), 2.5)
		return l
	end
	nestTitle = titulo(16)
	Ui.button(b, { text = "NINHO: QUEM RENDE MAIS", color = C.Grass, size = UDim2.fromOffset(224, 34), position = UDim2.fromOffset(384, 8), textSize = 15, depth = 4, zindex = 16, onClick = function()
		Net.event("Mochila"):FireServer("arrumar")
	end })
	nestRow = Ui.new("Frame", { Position = UDim2.fromOffset(12, 40), Size = UDim2.fromOffset(596, 150), BackgroundTransparency = 1, ZIndex = 8, Parent = b })
	nestCellsLayout = Ui.new("UIGridLayout", { CellSize = UDim2.fromOffset(92, 92), CellPadding = UDim2.fromOffset(6, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = nestRow })
	bagTitle = titulo(154)
	Ui.fit(bagTitle, 19, 11)
	bagTitle.Size = UDim2.fromOffset(410, 24)
	botaoModo = Ui.button(b, { text = MODOS[modo].nome, color = C.Turquoise, size = UDim2.fromOffset(168, 30), position = UDim2.fromOffset(440, 150), textSize = 14, depth = 3, zindex = 16, sound = "vira_mapa", onClick = function()
		Mochila.modo(modo % #MODOS + 1)
	end })
	bagGrid = Ui.new("ScrollingFrame", { Position = UDim2.fromOffset(8, 176), Size = UDim2.new(0, 604, 1, -182), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = C.Cream, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 8, Parent = b })
	Ui.new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 0), Parent = bagGrid })
	Ui.rola(bagGrid)
	side = Ui.new("Frame", { Name = "Escolhido", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 16), Size = UDim2.new(0, 226, 1, -28), BackgroundTransparency = 1, ZIndex = 8, Parent = b })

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
			if #relogios > 0 then
				local nest = nestCells()
				for _, r in relogios do
					local c = nest[r.slot]
					if c then
						local quanto = Ui.clock(math.ceil(c.left))
						local frase = r.frase
						r.l.Text = if frase then string.format(frase, quanto) else quanto
					end
				end
			end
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

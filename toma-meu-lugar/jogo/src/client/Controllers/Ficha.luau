--!strict
-- Ficha de um bicho: ele girando na vitrine, o nome que você deu, o enfeite e a aura.
-- Tocar num enfeite prova na hora, mesmo sem ter: se gostar, o botão de comprar aparece embaixo.
-- Abre pelo Álbum e pela Mochila. Também serve para a sua própria aura (Ficha.open("")).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Enfeites = require(ReplicatedStorage.Shared.Enfeites)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)
local Vestir = require(script.Parent.Vestir)

local C = Config.Colors
local Ficha = {}

local RARITY_NAME: { [string]: string } = { comum = "Comum", raro = "Raro", epico = "Épico", lendario = "Lendário", mitico = "Mítico" }

local panel: Ui.Panel
local stage: Frame -- vitrine
local info: TextLabel
local nameBox: TextBox
local nameRow: Frame
local acessGrid: Frame
local acessTitle: TextLabel
local auraGrid: Frame
local auraTitle: TextLabel
local auraCells: UIGridLayout
local mainButton: Ui.Button
local mateButton: Ui.Button
local id = ""
local tryAcess = ""
local tryAura = ""
local last: "acess" | "aura" = "acess"
type Chip = { root: Frame, plate: Frame, price: TextLabel, item: string }
local acessChips: { Chip } = {}
local auraChips: { Chip } = {}
local sparks: { ImageLabel } = {}

local function petNow(): (string, string, string)
	local v = State.profile
	if not v then
		return "", "", ""
	end
	if id == "" then
		return "", "", v.aura
	end
	local pet = v.pets[id]
	return if pet then pet.nome else "", if pet then pet.acess else "", if pet then pet.aura else ""
end

local function owns(kind: string, item: string): boolean
	local v = State.profile
	return item == "" or (v ~= nil and v.owned[(if kind == "acess" then "ac_" else "au_") .. item] == true)
end

------------------------------------------------------------------ vitrine
local function showModel()
	for _, ch in stage:GetChildren() do
		if ch:IsA("ViewportFrame") then
			ch:Destroy()
		end
	end
	if id == "" then
		-- a vitrine da sua aura mostra você
		local char = if Players.LocalPlayer then Players.LocalPlayer.Character else nil
		if char then
			char.Archivable = true
			local me = char:Clone()
			for _, d in me:GetDescendants() do
				if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") then
					d:Destroy()
				end
			end
			Ui.viewport(stage, me, { ZIndex = 9 }, true)
			me:Destroy()
		end
		return
	end
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild(id)
	if not src or not src:IsA("Model") then
		return
	end
	local m = src:Clone()
	m:SetAttribute("Id", id)
	if tryAcess ~= "" then
		Vestir.put(m, tryAcess)
	end
	Ui.viewport(stage, m, { ZIndex = 9 }, true)
	m:Destroy()
end

local function paintAura()
	local a = Enfeites.aura(tryAura)
	for i, s in sparks do
		s.Visible = a ~= nil
		if a then
			s.Image = Formas.get(a.forma)
			s.ImageColor3 = if i % 2 == 0 then a.cor2 else a.cor
		end
	end
	local def = Trecos.get(id)
	local base = if def then (Config.RarityColor :: any)[def.rarity] :: Color3 else C.Sky
	stage.BackgroundColor3 = if a then a.cor:Lerp(C.Ink, 0.62) else base:Lerp(C.White, 0.62)
end

------------------------------------------------------------------ pintar
local function paint()
	local v = State.profile
	if not v then
		return
	end
	local def = Trecos.get(id)
	local _, acess, aura = petNow()
	for _, row in { { list = acessChips, kind = "acess", sel = tryAcess, on = acess }, { list = auraChips, kind = "aura", sel = tryAura, on = aura } } do
		for _, c in row.list do
			local mine = owns(row.kind, c.item)
			c.plate.BackgroundColor3 = if c.item == row.sel then C.Egg elseif c.item == row.on then C.Grass:Lerp(C.Cream, 0.5) else C.Paper
			c.price.Visible = not mine
		end
	end
	local ea, eu = Enfeites.acessorio(tryAcess), Enfeites.aura(tryAura)
	acessTitle.Text = if ea then `ENFEITE  ·  {ea.name}` else "ENFEITE"
	auraTitle.Text = if eu then `AURA  ·  {eu.name}` else "AURA"
	local kind = last
	local item = if kind == "acess" then tryAcess else tryAura
	local worn = if kind == "acess" then acess else aura
	local mine = owns(kind, item)
	local def2: any = if kind == "acess" then Enfeites.acessorio(item) else Enfeites.aura(item)
	if item == worn then
		mainButton.setText(if item == "" then (if kind == "aura" then "ESCOLHA UMA AURA" else "ESCOLHA UM ENFEITE") else "JÁ ESTÁ USANDO")
		mainButton.setEnabled(false)
	elseif mine then
		mainButton.setText(if item == "" then "TIRAR" else "VESTIR")
		mainButton.setColor(C.Turquoise)
		mainButton.setEnabled(true)
	else
		local price = def2.moeda :: number
		mainButton.setText(`COMPRAR $ {Formula.short(price)}`)
		mainButton.setColor(if v.coins >= price then C.Grass else C.Tomato)
		mainButton.setEnabled(true)
	end
	if def then
		local with = v.mate == id
		mateButton.setText(if with then "FICAR EM CASA" else "ANDAR COMIGO")
		mateButton.setColor(if with then C.InkSoft else C.Lilac)
		info.Text = `{RARITY_NAME[def.rarity]}  ·  +{Formula.short(def.income)}/s  ·  chocou ×{v.album[id] or 0}`
	else
		info.Text = "todo mundo no quintal vê"
	end
end

local function pick(kind: "acess" | "aura", item: string)
	last = kind
	if kind == "acess" then
		tryAcess = item
		showModel()
	else
		tryAura = item
		paintAura()
	end
	Ui.sfx("clique")
	paint()
end

local function pressMain()
	local v = State.profile
	if not v then
		return
	end
	local item = if last == "acess" then tryAcess else tryAura
	if owns(last, item) then
		Net.event("Bicho"):FireServer(id, last, item)
		Ui.sfx("vira_mapa")
		return
	end
	local def: any = if last == "acess" then Enfeites.acessorio(item) else Enfeites.aura(item)
	if v.coins < def.moeda then
		Ui.sfx("nao")
		Hud.toast(`Faltam {Formula.short(def.moeda - v.coins)} moedas para {def.name}.`, C.Tomato)
		return
	end
	-- compra e já veste: a ordem dos dois pedidos é garantida pelo canal do Roblox
	Net.event("BuyItem"):FireServer(last, item)
	Net.event("Bicho"):FireServer(id, last, item)
end

local function sendName()
	local text = string.gsub(nameBox.Text, "[%c]", "")
	local n = utf8.len(text) or 99
	if n > Enfeites.NOME_MAX then
		local cut = utf8.offset(text, Enfeites.NOME_MAX + 1)
		text = string.sub(text, 1, (cut or 1) - 1)
		nameBox.Text = text
	end
	local now = petNow()
	if text ~= now then
		Net.event("Bicho"):FireServer(id, "nome", text)
	end
end

------------------------------------------------------------------ montar
local function chip(grid: Frame, kind: "acess" | "aura", item: string, order: number, price: number): Chip
	local root: Frame = Ui.new("Frame", { Name = "Chip_" .. item, BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 8, Parent = grid })
	local plate: Frame = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Paper, ZIndex = 8, Parent = root })
	Ui.corner(plate, 9)
	Ui.stroke(plate, C.Ink, 1.5, 0.2)
	if item == "" then
		Ui.label(plate, { Size = UDim2.fromScale(1, 1), Text = "sem", Font = Ui.Display, TextSize = 15, TextColor3 = C.InkSoft, ZIndex = 9 })
	elseif kind == "acess" then
		local moldes = ReplicatedStorage:FindFirstChild("Moldes")
		local src = moldes and moldes:FindFirstChild("ac_" .. item)
		if src then
			local m = Instance.new("Model")
			src:Clone().Parent = m
			Ui.viewport(plate, m, { ZIndex = 9 }, false)
			m:Destroy()
		end
	else
		local a = Enfeites.aura(item) :: Enfeites.Aura
		local dark: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -8, 1, -8), BackgroundColor3 = a.cor:Lerp(C.Ink, 0.7), ZIndex = 9, Parent = plate })
		Ui.corner(dark, 7)
		for i, s in { { 0.3, 0.34, 0.5 }, { 0.68, 0.58, 0.62 }, { 0.7, 0.2, 0.3 } } do
			Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(s[1], s[2]), Size = UDim2.fromScale(s[3], s[3]), BackgroundTransparency = 1, Image = Formas.get(a.forma), ImageColor3 = if i == 2 then a.cor2 else a.cor, ZIndex = 10, Parent = dark })
		end
	end
	local tag = Ui.label(plate, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 1), Size = UDim2.new(1, -4, 0, 14), Text = "$" .. Formula.short(price), Font = Ui.Display, TextSize = 12, TextColor3 = C.Egg, Visible = false, ZIndex = 12 })
	Ui.textStroke(tag, C.Ink, 2)
	local press: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 13, Parent = plate })
	press.Activated:Connect(function()
		Ui.pop(plate, 1.1)
		pick(kind, item)
	end)
	return { root = root, plate = plate, price = tag, item = item }
end

local built = false
local function build()
	built = true
	for i, e in Enfeites.Acessorios do
		if i == 1 then
			table.insert(acessChips, chip(acessGrid, "acess", "", 0, 0))
		end
		table.insert(acessChips, chip(acessGrid, "acess", e.id, i, e.moeda))
	end
	for i, e in Enfeites.Auras do
		if i == 1 then
			table.insert(auraChips, chip(auraGrid, "aura", "", 0, 0))
		end
		table.insert(auraChips, chip(auraGrid, "aura", e.id, i, e.moeda))
	end
end

function Ficha.open(which: string)
	local def = Trecos.get(which)
	if which ~= "" and not def then
		return
	end
	if not built then
		build()
	end
	id = which
	local nome, acess, aura = petNow()
	tryAcess, tryAura = acess, aura
	last = if id == "" then "aura" else "acess"
	panel.title.Text = if def then Ui.upper(def.name) else "MINHA AURA"
	local tag = panel.title.Parent :: Frame
	local holder = tag.Parent :: Frame
	holder.Size = UDim2.fromOffset(math.min(520, 60 + (utf8.len(panel.title.Text) or 8) * 14), 44)
	nameBox.Text = nome
	nameBox.PlaceholderText = "Dê um nome"
	nameRow.Visible = id ~= ""
	acessGrid.Visible = id ~= ""
	acessTitle.Visible = id ~= ""
	mateButton.root.Visible = id ~= ""
	auraTitle.Position = UDim2.fromOffset(222, if id == "" then 0 else 172)
	auraGrid.Position = UDim2.fromOffset(222, if id == "" then 22 else 194)
	auraCells.CellSize = if id == "" then UDim2.fromOffset(88, 88) else UDim2.fromOffset(43, 46)
	showModel()
	paintAura()
	paint()
	Ui.openModal(panel)
end

function Ficha.init()
	panel = Ui.panel("FICHA", Vector2.new(640, 376), C.Lilac, function()
		sendName()
	end)
	local b = panel.body
	stage = Ui.new("Frame", { Name = "Vitrine", Position = UDim2.fromOffset(-4, -2), Size = UDim2.fromOffset(212, 200), BackgroundColor3 = C.Sky, ClipsDescendants = true, ZIndex = 7, Parent = b })
	Ui.corner(stage, 10)
	Ui.stroke(stage, C.Ink, 2, 0)
	-- chão da vitrine: tablado de madeira
	local floor: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.9), Size = UDim2.fromScale(1.3, 0.34), BackgroundColor3 = Color3.fromRGB(168, 112, 66), ZIndex = 8, Parent = stage })
	Ui.round(floor)
	for i = 1, 10 do
		sparks[i] = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Size = UDim2.fromOffset(26, 26), Visible = false, ZIndex = if i % 2 == 0 then 10 else 8, Parent = stage })
	end
	info = Ui.label(b, { Position = UDim2.fromOffset(-4, 202), Size = UDim2.fromOffset(212, 18), Text = "", Font = Ui.BodyBold, TextSize = 12, TextColor3 = C.InkSoft, ZIndex = 8 })
	Ui.fit(info, 12, 8)
	nameRow = Ui.new("Frame", { Name = "Nome", Position = UDim2.fromOffset(-4, 224), Size = UDim2.fromOffset(212, 34), BackgroundColor3 = C.White, ZIndex = 8, Parent = b })
	Ui.corner(nameRow, 8)
	Ui.stroke(nameRow, C.Ink, 1.5, 0)
	nameBox = Ui.new("TextBox", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1, FontFace = Ui.BodyBold, TextSize = 17, TextColor3 = C.Ink, PlaceholderColor3 = Color3.fromRGB(150, 146, 136), Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9, Parent = nameRow })
	nameBox.FocusLost:Connect(sendName)
	mateButton = Ui.button(b, { text = "ANDAR COMIGO", color = C.Lilac, size = UDim2.fromOffset(212, 46), position = UDim2.new(0, -4, 1, -52), textSize = 18, zindex = 8, onClick = function()
		local v = State.profile
		if v then
			Net.event("Mate"):FireServer(if v.mate == id then "" else id)
		end
	end })
	acessTitle = Ui.label(b, { Position = UDim2.fromOffset(222, -4), Size = UDim2.fromOffset(380, 20), Text = "ENFEITE", Font = Ui.Display, TextSize = 16, TextColor3 = C.TomatoDeep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 })
	acessGrid = Ui.new("Frame", { Position = UDim2.fromOffset(222, 18), Size = UDim2.fromOffset(384, 148), BackgroundTransparency = 1, ZIndex = 8, Parent = b })
	auraTitle = Ui.label(b, { Position = UDim2.fromOffset(222, 172), Size = UDim2.fromOffset(380, 20), Text = "AURA", Font = Ui.Display, TextSize = 16, TextColor3 = C.TomatoDeep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 })
	auraGrid = Ui.new("Frame", { Position = UDim2.fromOffset(222, 194), Size = UDim2.fromOffset(384, 48), BackgroundTransparency = 1, ZIndex = 8, Parent = b })
	Ui.new("UIGridLayout", { CellSize = UDim2.fromOffset(70, 70), CellPadding = UDim2.fromOffset(7, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = acessGrid })
	auraCells = Ui.new("UIGridLayout", { CellSize = UDim2.fromOffset(43, 46), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = auraGrid })
	mainButton = Ui.button(b, { text = "VESTIR", color = C.Turquoise, size = UDim2.fromOffset(378, 46), position = UDim2.new(0, 222, 1, -52), textSize = 20, zindex = 8, sound = "None", onClick = pressMain })

	State.ProfileChanged:connect(function()
		if Ui.isOpen(panel) then
			paint()
		end
	end)
	-- a aura gira na vitrine só enquanto a ficha está aberta
	Ui.renderStep():Connect(function()
		if not Ui.isOpen(panel) or tryAura == "" then
			return
		end
		local t = os.clock()
		for i, s in sparks do
			local a = t * 1.5 + i / #sparks * math.pi * 2
			local up = (t * 0.28 + i * 0.37) % 1
			s.Position = UDim2.fromScale(0.5 + math.cos(a) * (0.42 - up * 0.12), 0.86 - up * 0.8)
			s.ImageTransparency = 1 - math.sin(up * math.pi) * 0.95
			s.Rotation = math.deg(a) * 0.4
		end
	end)
end

return Ficha

--!strict
-- Ficha de um bicho: ele vivo no lugar onde nasceu, o nome que você deu, os enfeites no cabide e as auras em potes.
-- Tocar num enfeite prova na hora, mesmo sem ter: se gostar, o botão de comprar aparece embaixo.
-- Abre pelo Álbum e pela Mochila. Também serve para a sua própria aura (Ficha.open("")).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Cenarios = require(ReplicatedStorage.Shared.Cenarios)
local Config = require(ReplicatedStorage.Shared.Config)
local Enfeites = require(ReplicatedStorage.Shared.Enfeites)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Poderes = require(ReplicatedStorage.Shared.Poderes)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Boneco = require(script.Parent.Parent.Lib.Boneco)
local Pintura = require(script.Parent.Parent.Lib.Pintura)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Vitrine = require(script.Parent.Parent.Lib.Vitrine)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)
local Vestir = require(script.Parent.Vestir)

local C = Config.Colors
local Ficha = {}
local NAO = C.Nao

local RARITY_NAME: { [string]: string } = { comum = "Comum", raro = "Raro", epico = "Épico", lendario = "Lendário", mitico = "Mítico" }

local panel: Ui.Panel
local TAM = Vector2.new(880, 440) -- a mesma proporção da pintura do cenário
local FOLHA_X, FOLHA_W = 424, 434 -- a folha de papel da direita
local stage: Frame -- onde o bicho fica em pé
local cena: ImageLabel
local frente: ImageLabel
local letreiro: TextLabel
local faixaRar: Frame
local placa: Frame
local info: TextLabel
local nameBox: TextBox
local nameRow: Frame
local acessGrid: Frame
local acessTitle: TextLabel
local auraGrid: Frame
local auraTitle: TextLabel
local auraCells: UIGridLayout
local cabide: Frame
local mainButton: Ui.Button
local mateButton: Ui.Button
local id = ""
local tryAcess = ""
local tryAura = ""
local last: "acess" | "aura" = "acess"
type Chip = { root: Frame, plate: Frame, price: TextLabel, item: string }
local acessChips: { Chip } = {}
local auraChips: { Chip } = {}
local vivo: Vitrine.Jogo? = nil
local viva = false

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

-- enfeite que se ganha em vez de comprar
local function trofeu(item: string): boolean
	local a = Enfeites.acessorio(item)
	return a ~= nil and a.feito ~= nil
end

local function owns(kind: string, item: string): boolean
	local v = State.profile
	return item == "" or (v ~= nil and v.owned[(if kind == "acess" then "ac_" else "au_") .. item] == true)
end

------------------------------------------------------------------ vitrine
local function showModel()
	-- o de antes só sai quando o novo já está pintado: ninguém some na troca
	local velho = vivo
	if velho then
		velho.vp.ZIndex = 8
		task.delay(0.12, Vitrine.fim, velho)
		vivo = nil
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
			vivo = Vitrine.nova(stage, "", { pessoa = me, aura = "", props = { ZIndex = 9, Size = UDim2.fromOffset(400, 400) }, folga = 1.35 })
			if vivo then
				Vitrine.assenta(vivo, 0.5, 0.86)
			end
			me:Destroy()
		end
		return
	end
	vivo = Vitrine.nova(stage, id, {
		props = { ZIndex = 9, Size = UDim2.fromOffset(430, 430) }, folga = 1.42, aura = "",
		preparo = function(m)
			if tryAcess ~= "" then
				Vestir.put(m, tryAcess)
			end
		end,
	})
	if vivo then
		-- os pés caem no chão pintado
		Vitrine.assenta(vivo, 0.5, Cenarios.PE.Y / Cenarios.H)
	end
end

local function paintAura()
	local a = Enfeites.aura(tryAura)
	local def = Trecos.get(id)
	-- sem aura comprada, mostra a que o bicho já tem de nascença
	local own = Poderes.get(id)
	local qual = if a then a.aura elseif own then own.aura else ""
	local j = vivo
	local m = j and j.vp:FindFirstChildOfClass("Model")
	if j and m then
		local rank = if a then 5 elseif def then math.max(2, Config.RarityOrder[def.rarity] or 2) else 4
		Vitrine.vestir(j, id, m, qual, rank, if a then a.cor elseif own then own.cor else nil)
	end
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
			local on, sel = c.item == row.on, c.item == row.sel
			c.plate.BackgroundColor3 = if sel then C.Egg else C.Grass
			c.plate.BackgroundTransparency = if sel then 0.15 elseif on then 0.5 else 1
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
	elseif def2.feito then
		mainButton.setText(string.upper(def2.feito))
		mainButton.setColor(NAO)
		mainButton.setEnabled(true)
	else
		local price = def2.moeda :: number
		mainButton.setText(if v.coins >= price then `COMPRAR POR {Formula.pontos(price)}` else `FALTAM {Formula.pontos(price - v.coins)} MOEDAS`)
		mainButton.setColor(if v.coins >= price then C.Grass else NAO)
		mainButton.setEnabled(true)
	end
	if def then
		local with = v.mate == id
		mateButton.setText(if with then "FICAR EM CASA" else "ANDAR COMIGO")
		mateButton.setColor(if with then C.Sky else C.Lilac)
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
		paintAura()
	else
		tryAura = item
		paintAura()
		if vivo and vivo.gente then
			Boneco.mostra(vivo.gente, os.clock())
		end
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
	if def.feito then
		Ui.sfx("nao")
		Hud.toast("Não se compra: ele acorda toda noite no largo, atrás dos ninhos.", C.Gold)
		return
	end
	if v.coins < def.moeda then
		Ui.sfx("nao")
		Hud.toast(`Faltam {Formula.pontos(def.moeda - v.coins)} moedas para {def.name}.`, C.Tomato)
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
	local root: Frame = Ui.new("Frame", { Name = "Chip_" .. item, BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 16, Parent = grid })
	local plate: Frame = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Egg, BackgroundTransparency = 1, ZIndex = 16, Parent = root })
	Ui.corner(plate, 12)
	if kind == "acess" then
		-- pendurado no pino do cabide
		if item == "" then
			Ui.label(plate, { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 30), Text = "sem", Font = Ui.Display, TextSize = 17, TextColor3 = C.InkSoft, ZIndex = 17 })
		end
		local moldes = ReplicatedStorage:FindFirstChild("Moldes")
		local src = moldes and moldes:FindFirstChild("ac_" .. item)
		if item ~= "" and src then
			local m = Instance.new("Model")
			src:Clone().Parent = m
			Ui.viewport(plate, m, { ZIndex = 17, Position = UDim2.fromOffset(2, 8), Size = UDim2.new(1, -4, 1, -10) }, false, 0.9)
			m:Destroy()
		end
	else
		-- a aura mora num pote de conserva
		local a = Enfeites.aura(item)
		if a then
			local dentro: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(0.84, 0, 0.72, 0), BackgroundColor3 = a.cor:Lerp(C.Ink, 0.66), BorderSizePixel = 0, ZIndex = 17, Parent = plate })
			Ui.corner(dentro, 9)
			Pintura.vestir(dentro, a.aura, UDim2.fromScale(0.5, 0.52), UDim2.fromScale(0.92, 0.92), 18, 19)
		end
		Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Arte.fi_pote, ImageTransparency = if a then 0 else 0.25, ZIndex = 20, Parent = plate })
		if not a then
			Ui.label(plate, { Position = UDim2.fromScale(0, 0.3), Size = UDim2.fromScale(1, 0.6), Text = "sem", Font = Ui.Display, TextSize = 14, TextColor3 = C.InkSoft, ZIndex = 21 })
		end
	end
	local tag = Ui.label(plate, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 1), Size = UDim2.new(1, 0, 0, 15), Text = if kind == "acess" and trofeu(item) then "TROFÉU" else Formula.short(price), Font = Ui.Display, TextSize = 13, TextColor3 = C.Egg, Visible = false, ZIndex = 22 })
	Ui.textStroke(tag, C.Ink, 2)
	local press: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 24, Parent = plate })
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

-- `prova`: enfeite (bicho) ou aura (você) que já entra vestido, para quem veio da venda
function Ficha.open(which: string, prova: string?)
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
	if prova then
		if id == "" then
			tryAura = prova
		else
			tryAcess = prova
		end
	elseif id == "" and tryAura == "" then
		-- sem nenhuma vestida, mostra a primeira que já é sua, em vez de um boneco pelado
		for _, a in Enfeites.Auras do
			if owns("aura", a.id) then
				tryAura = a.id
			end
		end
	end
	letreiro.Text = if def then Ui.upper(def.name) else "MINHA AURA"
	placa.Size = UDim2.fromOffset(math.clamp((utf8.len(letreiro.Text) or 8) * 14.5 + 28, 130, 392), 44)
	local cor = if def then (Config.RarityColor :: any)[def.rarity] :: Color3 else C.Egg
	faixaRar.BackgroundColor3 = cor
	local c = Cenarios.get(which)
	cena.Image = if c then c.fundo else Arte.es_fundo
	frente.Image = if c then c.frente else ""
	nameBox.Text = nome
	nameBox.PlaceholderText = "Dê um nome"
	nameRow.Visible = id ~= ""
	acessGrid.Visible = id ~= ""
	acessTitle.Visible = id ~= ""
	mateButton.root.Visible = id ~= ""
	cabide.Visible = id ~= ""
	auraTitle.Position = UDim2.fromOffset(14, if id == "" then 12 else 218)
	auraGrid.Position = UDim2.fromOffset(12, if id == "" then 38 else 240)
	auraGrid.Size = UDim2.fromOffset(FOLHA_W - 22, if id == "" then 260 else 76)
	auraCells.CellSize = if id == "" then UDim2.fromOffset(96, 122) else UDim2.fromOffset(47, 66)
	showModel()
	paintAura()
	paint()
	Ui.openModal(panel)
	if not viva then
		viva = true
		task.spawn(function()
			while Ui.isOpen(panel) do
				local j = vivo
				if j then
					-- provando enfeite, a aura abaixa: quem tem que aparecer é o laço
					Vitrine.passo(j, os.clock(), if last == "acess" and tryAcess ~= "" then 0.4 else 1)
				end
				Ui.renderStep():Wait()
			end
			viva = false
		end)
	end
end

function Ficha.init()
	panel = Ui.quadro("Ficha", TAM, nil, function()
		sendName()
	end)
	local b = panel.body
	-- o cenário do bicho é a janela inteira: ele está em casa
	cena = Ui.new("ImageLabel", { Name = "Cena", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Ink, BorderSizePixel = 0, ZIndex = 5, Parent = b })
	Ui.corner(cena, 16)
	Ui.stroke(cena, C.Ink, 5, 0)
	local pe = Vector2.new(Cenarios.PE.X / Cenarios.W * TAM.X, 0)
	stage = Ui.new("Frame", { Name = "Vitrine", Position = UDim2.fromOffset(pe.X - 200 - 40, 0), Size = UDim2.new(0, 400, 1, 0), BackgroundTransparency = 1, ZIndex = 7, Parent = b })
	frente = Ui.new("ImageLabel", { Name = "Frente", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 12, Parent = b })
	Ui.corner(frente, 16)
	-- nome da espécie, pintado por cima da paisagem
	placa = Ui.new("Frame", { Name = "Placa", Position = UDim2.fromOffset(16, 12), Size = UDim2.fromOffset(200, 44), Rotation = -1, BackgroundColor3 = C.Ink, BorderSizePixel = 0, ZIndex = 14, Parent = b })
	Ui.corner(placa, 7)
	Ui.stroke(placa, C.Cream, 2, 0)
	letreiro = Ui.label(placa, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), Text = "", Font = Ui.Display, TextSize = 30, TextColor3 = C.Cream, ZIndex = 15 })
	Ui.fit(letreiro, 30, 14)
	faixaRar = Ui.new("Frame", { Position = UDim2.fromOffset(26, 53), Size = UDim2.fromOffset(236, 22), BackgroundColor3 = C.Egg, BorderSizePixel = 0, ZIndex = 15, Parent = b })
	Ui.corner(faixaRar, 5)
	Ui.stroke(faixaRar, C.Ink, 2, 0)
	info = Ui.label(faixaRar, { Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -12, 1, 0), Text = "", Font = Ui.BodyBold, TextSize = 13, TextColor3 = C.Ink, ZIndex = 16 })
	Ui.fit(info, 13, 8)
	nameRow = Ui.new("Frame", { Name = "Nome", Position = UDim2.new(0, 18, 1, -56), Size = UDim2.fromOffset(192, 42), BackgroundColor3 = C.White, ZIndex = 15, Parent = b })
	Ui.corner(nameRow, 8)
	Ui.stroke(nameRow, C.Ink, 2, 0)
	nameBox = Ui.new("TextBox", { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1, FontFace = Ui.BodyBold, TextSize = 18, TextColor3 = C.Ink, PlaceholderColor3 = Color3.fromRGB(150, 146, 136), Text = "", ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 16, Parent = nameRow })
	-- nome comprido encolhe em vez de sair pela beirada da caixinha
	nameBox.TextScaled = true
	Ui.new("UITextSizeConstraint", { MaxTextSize = 18, MinTextSize = Ui.LETRA - 1, Parent = nameBox })
	nameBox.FocusLost:Connect(sendName)
	mateButton = Ui.button(b, { text = "ANDAR COMIGO", color = C.Lilac, size = UDim2.fromOffset(190, 46), position = UDim2.new(0, 220, 1, -58), textSize = 18, zindex = 15, onClick = function()
		local v = State.profile
		if v then
			Net.event("Mate"):FireServer(if v.mate == id then "" else id)
		end
	end })
	-- a folha da direita: enfeites pendurados no cabide, auras em potes
	local papel: Frame = Ui.new("Frame", { Name = "Folha", Position = UDim2.fromOffset(FOLHA_X, 16), Size = UDim2.new(0, FOLHA_W, 1, -32), BackgroundColor3 = C.Cream, BackgroundTransparency = 0.06, BorderSizePixel = 0, ZIndex = 14, Parent = b })
	Ui.corner(papel, 10)
	Ui.stroke(papel, C.Ink, 2, 0.1)
	local function titulo(y: number, text: string): TextLabel
		return Ui.label(papel, { Position = UDim2.fromOffset(14, y), Size = UDim2.fromOffset(350, 22), Text = text, Font = Ui.Display, TextSize = 18, TextColor3 = C.TomatoDeep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 15 })
	end
	acessTitle = titulo(8, "ENFEITE")
	cabide = Ui.new("Frame", { Name = "Cabide", Position = UDim2.fromOffset(10, 30), Size = UDim2.fromOffset(FOLHA_W - 20, 186), BackgroundTransparency = 1, ZIndex = 14, Parent = papel })
	for i = 0, 1 do
		Ui.new("ImageLabel", { Position = UDim2.fromOffset(0, i * 94 - 6), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Image = Arte.fi_cabide, ZIndex = 14, Parent = cabide })
	end
	acessGrid = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 15, Parent = cabide })
	Ui.new("UIGridLayout", { CellSize = UDim2.fromOffset(78, 88), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = acessGrid })
	auraTitle = titulo(218, "AURA")
	auraGrid = Ui.new("Frame", { Position = UDim2.fromOffset(12, 240), Size = UDim2.fromOffset(FOLHA_W - 22, 76), BackgroundTransparency = 1, ZIndex = 15, Parent = papel })
	auraCells = Ui.new("UIGridLayout", { CellSize = UDim2.fromOffset(47, 66), CellPadding = UDim2.fromOffset(4, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = auraGrid })
	mainButton = Ui.button(papel, { text = "VESTIR", color = C.Turquoise, size = UDim2.new(1, -24, 0, 52), position = UDim2.new(0, 12, 1, -62), textSize = 22, zindex = 15, sound = "None", onClick = pressMain })

	State.ProfileChanged:connect(function()
		if Ui.isOpen(panel) then
			paint()
		end
	end)
end

return Ficha

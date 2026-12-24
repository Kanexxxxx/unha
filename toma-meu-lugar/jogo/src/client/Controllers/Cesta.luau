--!strict
-- A cesta de achados. Na tela de jogo ela é um botão redondo com UM achado, o do atalho: tocou, usou.
-- Tocando na cestinha ao lado abre a toalha xadrez: os 21 achados cada um no seu buraco do vime e, à direita,
-- o saco de pão com o que ele faz. Embaixo do saco, as cestas prontas (Robux, sem sorteio).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Config = require(ReplicatedStorage.Shared.Config)
local Lista = require(ReplicatedStorage.Shared.Usos)
local Mexe = require(ReplicatedStorage.Shared.Mexe)
local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)
local Usos = require(script.Parent.Usos)

local C = Config.Colors
local Cesta = {}

local W, H = 872, 436
local K = W / 1024 -- a pintura tem 1024 de largura
local MARROM = Color3.fromRGB(74, 44, 20)

type Vaga = { root: TextButton, icon: ImageLabel, conta: TextLabel, chapa: Frame, aro: UIStroke, frio: Frame }
local panel: Ui.Panel
local vagas: { [string]: Vaga } = {}
local escolhido = "banana" -- o que está no saco de pão
local vendo: Lista.Cesta? = nil
local atalho: string? = nil

local saco: { arte: ImageLabel, nome: TextLabel, faz: TextLabel, usar: Ui.Button, por: Ui.Button, mais: Ui.Button, leva: Frame, quanto: TextLabel, falta: TextLabel }
local prontas: { [string]: ImageButton } = {}

-- botão da tela de jogo
local holder: Frame
local slot: { b: Ui.Button, icon: ImageLabel, conta: TextLabel, frio: Frame, seg: TextLabel }
local fila: Frame
local ligados: { { root: Frame, icon: ImageLabel, barra: Frame } } = {}

local function quantos(id: string): number
	local v = State.profile :: any
	if not v then
		return 0
	end
	return ((v.achados or {})[id] or 0) + ((v.cesta or {})[id] or 0)
end
local function nomeDe(id: string): string
	return Mexe.Achados[id].nome
end
local function falta(id: string): number
	return math.max(0, (Usos.pronto[id] or 0) - os.clock())
end
local function pinta(img: ImageLabel, id: string)
	img.Image = Arte.ce_achados
	img.ImageRectOffset, img.ImageRectSize = Lista.recorte(id)
end
local function icone(pai: Instance, id: string, props: { [string]: any }): ImageLabel
	local i: ImageLabel = Ui.new("ImageLabel", { BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Parent = pai })
	for k, v in props do
		(i :: any)[k] = v
	end
	pinta(i, id)
	return i
end

------------------------------------------------------------------ o atalho
-- acabou o que estava nele? passa para o próximo que a pessoa tem, para o botão nunca ficar vazio à toa
local function acertaAtalho()
	if atalho and quantos(atalho) > 0 then
		return
	end
	atalho = nil
	for _, u in Lista.List do
		if quantos(u.id) > 0 then
			atalho = u.id
			return
		end
	end
end
local function usa(id: string)
	if quantos(id) < 1 then
		return
	end
	if falta(id) > 0 then
		Ui.wiggle(holder, 5)
		Ui.sfx("fecha")
		return
	end
	Net.event("Usar"):FireServer(id)
end

local function desenhaSlot()
	acertaAtalho()
	local id = atalho
	holder.Visible = id ~= nil
	if not id then
		return
	end
	pinta(slot.icon, id)
	slot.conta.Text = tostring(quantos(id))
	slot.b.setColor(Mexe.Achados[id].cor:Lerp(C.Cream, 0.45))
end

------------------------------------------------------------------ o saco de pão
local function limpaLeva()
	for _, ch in saco.leva:GetChildren() do
		if ch:IsA("GuiObject") then
			ch:Destroy()
		end
	end
end
-- só aparece à venda o que tem produto de verdade; `Cesta._mostraTudo` serve para as fotos de conferência
Cesta._mostraTudo = false
local function vende(produto: number): boolean
	return produto ~= 0 or Cesta._mostraTudo
end

local function desenhaSaco()
	limpaLeva()
	local c = vendo
	saco.leva.Visible = c ~= nil
	saco.faz.Position = UDim2.fromOffset(8, if c then 172 else 84)
	saco.falta.Visible = false
	saco.quanto.Visible = c == nil
	saco.por.root.Visible = false
	saco.mais.root.Visible = vende(if c then c.productId else Lista.Punhado.productId)
	for _, x in Lista.Cestas do
		prontas[x.key].Visible = vende(x.productId)
	end
	if c then
		saco.arte.Image = (Arte :: any)[c.arte]
		saco.arte.ImageRectOffset, saco.arte.ImageRectSize = Vector2.zero, Vector2.zero
		saco.arte.ImageTransparency = 0
		saco.nome.Text = c.nome
		saco.faz.Text = c.frase
		local n = 0
		for _, u in Lista.List do
			local q = c.leva[u.id]
			if q then
				n += 1
			end
		end
		local lado = if n > 7 then 26 else 40
		local grade = saco.leva:FindFirstChildOfClass("UIGridLayout") :: UIGridLayout
		grade.CellSize = UDim2.fromOffset(lado, if n > 7 then lado else lado + 14)
		for i, u in Lista.List do
			local q = c.leva[u.id]
			if q then
				local f: Frame = Ui.new("Frame", { BackgroundTransparency = 1, LayoutOrder = i, ZIndex = 9, Parent = saco.leva })
				icone(f, u.id, { Size = UDim2.fromOffset(lado, lado), ZIndex = 10 })
				if n <= 7 then
					Ui.label(f, { Position = UDim2.fromOffset(0, lado - 2), Size = UDim2.new(1, 0, 0, 16), Text = `×{q}`, Font = Ui.Display, TextSize = 14, TextColor3 = MARROM, ZIndex = 11 })
				end
			end
		end
		saco.usar.root.Visible = false
		saco.mais.setText(`{c.robux} ROBUX`)
		saco.mais.setColor(C.Grass)
		return
	end
	local u = Lista.get(escolhido) :: Lista.Uso
	local n = quantos(u.id)
	pinta(saco.arte, u.id)
	saco.arte.ImageTransparency = 0
	saco.nome.Text = nomeDe(u.id)
	saco.faz.Text = u.faz
	saco.quanto.Text = if n > 0 then `×{n}` else "ainda não tem"
	saco.usar.root.Visible = n > 0
	saco.por.root.Visible = n > 0
	-- quem já tem também precisa saber onde buscar mais: o recado desce para o fundo do saco, no lugar da venda
	local livre = not vende(Lista.Punhado.productId)
	saco.falta.Visible = n == 0 or livre
	saco.falta.Position = UDim2.fromOffset(10, if n == 0 then 158 else 258)
	saco.falta.TextColor3 = if n == 0 then C.Tomato else MARROM
	saco.falta.Text = if n == 0 then `Bata {u.onde}.` else `Para achar mais, bata {u.onde}.`
	saco.por.setText(if atalho == u.id then "NO ATALHO" else "PÔR NO ATALHO")
	saco.por.setColor(if atalho == u.id then C.Grass elseif n > 0 then C.Sky else C.InkSoft)
	saco.mais.setText(`+{Lista.PUNHADO} · {Lista.Punhado.robux} ROBUX`)
	saco.mais.setColor(C.Egg)
end

local function desenhaVagas()
	for _, u in Lista.List do
		local v = vagas[u.id]
		local n = quantos(u.id)
		local viu = ((State.profile :: any).achados or {})[u.id] ~= nil or n > 0
		-- nunca achou: sombra. Já achou e gastou: apagado. Tem: na cor.
		v.icon.ImageColor3 = if n > 0 then C.White elseif viu then Color3.fromRGB(150, 120, 96) else Color3.fromRGB(24, 12, 6)
		v.icon.ImageTransparency = if n > 0 then 0 elseif viu then 0.35 else 0.25
		v.chapa.Visible = n > 0
		v.conta.Text = tostring(n)
		v.aro.Enabled = vendo == nil and escolhido == u.id
	end
	local c = vendo
	local aberta = if c then c.key else ""
	for key, b in prontas do
		local s = b:FindFirstChildOfClass("UIStroke")
		if s then
			s.Enabled = aberta == key
		end
	end
end

local function desenha()
	desenhaSlot()
	if Ui.isOpen(panel) then
		desenhaVagas()
		desenhaSaco()
	end
end

-- o que muda sozinho com o tempo: descanso de cada achado e o que está valendo em você
local function relogio()
	local id = atalho
	if id then
		local u = Lista.get(id) :: Lista.Uso
		local f = falta(id)
		slot.frio.Visible = f > 0
		slot.seg.Visible = f > 0
		slot.frio.Size = UDim2.fromScale(1, math.clamp(f / u.espera, 0, 1))
		slot.seg.Text = tostring(math.ceil(f))
	end
	if Ui.isOpen(panel) then
		for _, u in Lista.List do
			local f = falta(u.id)
			vagas[u.id].frio.Visible = f > 0 and quantos(u.id) > 0
			vagas[u.id].frio.Size = UDim2.new(1, 0, math.clamp(f / u.espera, 0, 1), 0)
		end
		if not vendo then
			local u = Lista.get(escolhido) :: Lista.Uso
			local f, n = falta(u.id), quantos(u.id)
			saco.usar.setText(if n > 0 and f > 0 then `ESPERA {math.ceil(f)} s` else u.verbo)
			saco.usar.setColor(if n > 0 and f <= 0 then C.Tomato else C.InkSoft)
		end
	end
	local t = os.clock()
	local lista: { { id: string, k: number, ate: number } } = {}
	for k, a in Usos.ativo do
		if t >= a.ate then
			Usos.ativo[k] = nil
		else
			table.insert(lista, { id = k, k = (a.ate - t) / (a.ate - a.de), ate = a.ate })
		end
	end
	table.sort(lista, function(a: any, b: any): boolean
		return a.ate < b.ate
	end)
	for i, l in ligados do
		local x = lista[i]
		l.root.Visible = x ~= nil
		if x then
			pinta(l.icon, x.id)
			l.barra.Size = UDim2.fromScale(x.k, 1)
		end
	end
end

------------------------------------------------------------------ montar
local function montaSlot()
	local corner = Hud.acoes
	assert(corner, "HUD não montado")
	holder = Ui.new("Frame", { Name = "Atalho", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -112), Size = UDim2.fromOffset(104, 62), BackgroundTransparency = 1, Visible = false, Parent = corner })
	local b = Ui.button(holder, { text = "", color = C.Cream, size = UDim2.fromOffset(60, 62), anchor = Vector2.new(1, 1), position = UDim2.fromScale(1, 1), radius = 30, depth = 5, sound = "None", onClick = function()
		if atalho then
			usa(atalho)
		end
	end })
	local vidro: CanvasGroup = Ui.new("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 8, Parent = b.face })
	Ui.round(vidro)
	local icon = icone(vidro, "banana", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(48, 48), ZIndex = 8 })
	local frio: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.4, BorderSizePixel = 0, Visible = false, ZIndex = 9, Parent = vidro })
	local seg = Ui.label(b.face, { Size = UDim2.fromScale(1, 1), Text = "", Font = Ui.Display, TextSize = 24, TextColor3 = C.White, Visible = false, ZIndex = 11 })
	Ui.textStroke(seg, C.Ink, 2)
	local bola: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -7, 1, -7), Size = UDim2.fromOffset(24, 20), BackgroundColor3 = C.Ink, ZIndex = 12, Parent = b.face })
	Ui.round(bola)
	local conta = Ui.label(bola, { Size = UDim2.fromScale(1, 1), Text = "0", Font = Ui.Display, TextSize = 14, TextColor3 = C.Cream, ZIndex = 13 })
	slot = { b = b, icon = icon, conta = conta, frio = frio, seg = seg }
	-- a cestinha abre a janela
	local ces: ImageButton = Ui.new("ImageButton", { Name = "Abrir", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -4, 1, -4), Size = UDim2.fromOffset(44, 44), BackgroundTransparency = 1, Image = Arte.ce_botao, ScaleType = Enum.ScaleType.Fit, ZIndex = 8, Parent = holder })
	ces.Activated:Connect(function()
		Cesta.open()
	end)
	-- o que está valendo em você: até três, com a barrinha secando
	fila = Ui.new("Frame", { Name = "Valendo", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -182), Size = UDim2.fromOffset(112, 34), BackgroundTransparency = 1, Parent = corner })
	Ui.list(fila, Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Right)
	for i = 1, 3 do
		local f: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(30, 34), BackgroundTransparency = 1, LayoutOrder = -i, Visible = false, Parent = fila })
		local ic = icone(f, "banana", { Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(1, 0), ZIndex = 8 })
		local trilho: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(1, 29), Size = UDim2.fromOffset(28, 5), BackgroundColor3 = C.Ink, ZIndex = 8, Parent = f })
		Ui.round(trilho)
		local barra: Frame = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.Egg, ZIndex = 9, Parent = trilho })
		Ui.round(barra)
		ligados[i] = { root = f, icon = ic, barra = barra }
	end
end

local function montaJanela()
	panel = Ui.quadro("Cesta", Vector2.new(W, H), UDim2.new(1, 12, 0, -12))
	Ui.new("ImageLabel", { Name = "Toalha", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Arte.ce_fundo, ZIndex = 5, Parent = panel.body })
	for i, u in Lista.List do
		local cx, cy = (i - 1) % 7, math.floor((i - 1) / 7)
		local b: TextButton = Ui.new("TextButton", { Name = u.id, Position = UDim2.fromOffset((40 + cx * 90) * K, (72 + cy * 135) * K), Size = UDim2.fromOffset(84 * K, 129 * K), BackgroundTransparency = 1, Text = "", ZIndex = 7, Parent = panel.body })
		local aro = Ui.stroke(b, C.Egg, 4)
		aro.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		Ui.corner(b, 16)
		local frio: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.45, BorderSizePixel = 0, Visible = false, ZIndex = 10, Parent = b })
		Ui.corner(frio, 16)
		local ic = icone(b, u.id, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(68, 68), ZIndex = 8 })
		local chapa: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -5), Size = UDim2.fromOffset(28, 20), BackgroundColor3 = C.Cream, ZIndex = 11, Parent = b })
		Ui.corner(chapa, 5)
		local conta = Ui.label(chapa, { Size = UDim2.fromScale(1, 1), Text = "0", Font = Ui.Display, TextSize = 15, TextColor3 = C.Ink, ZIndex = 12 })
		vagas[u.id] = { root = b, icon = ic, conta = conta, chapa = chapa, aro = aro, frio = frio }
		b.Activated:Connect(function()
			vendo = nil
			escolhido = u.id
			Ui.sfx("passaro")
			Ui.pop(ic, 1.18)
			Ui.pop(saco.arte, 1.12)
			desenhaVagas()
			desenhaSaco()
			relogio()
		end)
	end
	-- saco de pão: em cima o achado, embaixo da dobra o que está à venda
	local s: Frame = Ui.new("Frame", { Name = "Saco", Position = UDim2.fromOffset(720 * K, 62 * K), Size = UDim2.fromOffset(278 * K, 430 * K), BackgroundTransparency = 1, ZIndex = 7, Parent = panel.body })
	local arte = icone(s, "banana", { Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(78, 78), ZIndex = 8 })
	local nome = Ui.label(s, { Position = UDim2.fromOffset(86, 6), Size = UDim2.new(1, -92, 0, 48), Text = "", Font = Ui.Display, TextSize = 22, TextColor3 = MARROM, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 9 })
	Ui.fit(nome, 22, 14)
	local quanto = Ui.label(s, { Position = UDim2.fromOffset(86, 56), Size = UDim2.new(1, -92, 0, 22), Text = "", Font = Ui.Display, TextSize = 19, TextColor3 = C.Tomato, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
	local faz = Ui.label(s, { Position = UDim2.fromOffset(8, 84), Size = UDim2.new(1, -16, 0, 66), Text = "", TextSize = 15, TextColor3 = MARROM, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 9 })
	Ui.fit(faz, 15, 11)
	local leva: Frame = Ui.new("Frame", { Name = "Leva", Position = UDim2.fromOffset(8, 86), Size = UDim2.new(1, -16, 0, 74), BackgroundTransparency = 1, Visible = false, ZIndex = 8, Parent = s })
	Ui.new("UIGridLayout", { CellSize = UDim2.fromOffset(40, 54), CellPadding = UDim2.fromOffset(4, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = leva })
	local larg = 278 * K - 12
	local usar = Ui.button(s, { text = "USAR", color = C.Tomato, size = UDim2.fromOffset(larg, 44), position = UDim2.fromOffset(6, 154), radius = 9, depth = 5, textSize = 20, sound = "None", zindex = 9, onClick = function()
		if quantos(escolhido) > 0 and falta(escolhido) <= 0 then
			local id = escolhido
			Ui.closeModal(true) -- some da frente: o bonito acontece no mundo
			usa(id)
		else
			Ui.sfx("fecha")
		end
	end })
	local por = Ui.button(s, { text = "PÔR NO ATALHO", color = C.Sky, size = UDim2.fromOffset(larg, 32), position = UDim2.fromOffset(6, 209), radius = 8, depth = 4, textSize = 15, zindex = 9, onClick = function()
		if quantos(escolhido) > 0 then
			atalho = escolhido
			desenha()
		end
	end })
	local mais = Ui.button(s, { text = "", color = C.InkSoft, size = UDim2.fromOffset(larg, 32), position = UDim2.fromOffset(6, 251), radius = 8, depth = 4, textSize = 14, zindex = 9, onClick = function()
		if vendo then
			Net.event("Usar"):FireServer("compra", vendo.key)
		else
			Net.event("Usar"):FireServer("compra", Lista.Punhado.key, escolhido)
		end
	end })
	-- não tem? em vez de botão morto, diz de que coisa do mundo ele cai
	local onde = Ui.label(s, { Position = UDim2.fromOffset(10, 158), Size = UDim2.new(1, -20, 0, 80), Text = "", Font = Ui.Display, TextSize = 20, TextColor3 = C.Tomato, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
	Ui.fit(onde, 20, 13)
	saco = { arte = arte, nome = nome, faz = faz, usar = usar, por = por, mais = mais, leva = leva, quanto = quanto, falta = onde }
	-- as quatro cestas prontas
	for i, c in Lista.Cestas do
		local lado = 54
		local b: ImageButton = Ui.new("ImageButton", { Name = c.key, Position = UDim2.fromOffset(5 + (i - 1) * (larg / 4 + 0.5), 298), Size = UDim2.fromOffset(lado, lado), BackgroundColor3 = c.cor, BackgroundTransparency = 0.55, Image = (Arte :: any)[c.arte], ScaleType = Enum.ScaleType.Fit, ZIndex = 9, Parent = s })
		Ui.corner(b, 10)
		local st = Ui.stroke(b, C.Egg, 3)
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Enabled = false
		prontas[c.key] = b
		b.Activated:Connect(function()
			vendo = c
			Ui.sfx("passaro")
			Ui.pop(saco.arte, 1.12)
			desenhaVagas()
			desenhaSaco()
		end)
	end
end

function Cesta.open(key: string?)
	vendo = nil
	for _, c in Lista.Cestas do
		if c.key == key then
			vendo = c
		end
	end
	if atalho then
		escolhido = atalho
	end
	Ui.openModal(panel)
	Audio.play("cesta_abre", { volume = 0.8 })
	desenha()
	relogio()
	-- os achados caem cada um no seu buraco, em onda
	for i, u in Lista.List do
		if quantos(u.id) > 0 then
			local ic = vagas[u.id].icon
			local fim = UDim2.fromScale(0.5, 0.48)
			ic.Position = UDim2.fromScale(0.5, 0.1)
			ic.Rotation = if i % 2 == 0 then 22 else -22
			task.delay(0.02 * ((i - 1) % 7 + math.floor((i - 1) / 7) * 2), function()
				Ui.tween(ic, Ui.BOUNCY, { Position = fim, Rotation = 0 })
			end)
		end
	end
end
-- usados pelos testes de foto
function Cesta.escolhe(id: string)
	vendo, escolhido = nil, id
	desenha()
	relogio()
end
function Cesta.poe(id: string)
	atalho = id
	desenha()
	relogio()
end

function Cesta.init()
	montaSlot()
	montaJanela()
	local antes: { [string]: number } = {}
	State.ProfileChanged:connect(function()
		-- achou coisa nova com o atalho vazio? ela vai para o botão, com um pulinho
		local novo: string? = nil
		for _, u in Lista.List do
			local n = quantos(u.id)
			if n > (antes[u.id] or 0) then
				novo = u.id
			end
			antes[u.id] = n
		end
		local vazio = atalho == nil
		desenha()
		if novo and (vazio or novo == atalho) then
			atalho = novo
			desenhaSlot()
			Ui.pop(slot.icon, 1.35)
		end
	end)
	Usos.mudou = function()
		relogio()
	end
	Fx.on("cestaChegou", function(d)
		Cesta.open()
		Audio.play("cesta_chega", { volume = 1 })
		if typeof(d.leva) == "table" then
			for id in d.leva do
				local v = vagas[id]
				if v then
					Ui.pop(v.icon, 1.5)
				end
			end
		end
	end)
end

function Cesta.start()
	if not Players.LocalPlayer then
		return
	end
	while true do
		task.wait(0.2)
		if State.profile then
			relogio()
		end
	end
end

return Cesta

--!strict
-- A Venda da Dona Chica. À esquerda, a estante: cada mercadoria em pé na tábua, com etiqueta de preço pendurada.
-- À direita, o balcão: a que você tocou aparece grande no nicho iluminado, e a lousa diz o que ela faz em número.
-- O preço mostrado é o mesmo que o servidor confere. Verde compra, cinza ainda não dá (e a lousa diz quanto falta).
-- A aba de Robux só existe quando houver algo à venda de verdade.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Enfeites = require(ReplicatedStorage.Shared.Enfeites)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Usos = require(ReplicatedStorage.Shared.Usos)
local Pintura = require(script.Parent.Parent.Lib.Pintura)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Vitrine = require(script.Parent.Parent.Lib.Vitrine)
local Ficha = require(script.Parent.Ficha)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)
local Vestir = require(script.Parent.Vestir)

local C = Config.Colors
local rgb = Color3.fromRGB
local arte: { [string]: string } = Arte :: any

local Shop = {}

-- um tamanho de letra para cada papel, igual em toda a venda
local T_NOME, T_NUM, T_FRASE, T_ETIQ, T_BOTAO = 24, 18, 16, 16, 19
local GIZ, GIZ_AMARELO, GIZ_ROSA = rgb(240, 244, 236), rgb(255, 219, 110), rgb(255, 168, 156)
local NAO = rgb(132, 134, 138) -- cinza: ainda não dá

-- o que está na prateleira
type Estado = "usando" | "tem" | "compra" | "ver" | "robux"
export type Item = {
	key: string,
	nome: string,
	numero: string, -- o que ele faz, em número
	frase: string,
	estado: Estado,
	preco: number,
	etiqueta: string?,
	botao: string?, -- texto do botão quando é seu
	pequena: (parent: Frame) -> (),
	grande: (parent: Frame) -> (),
	compra: (() -> ())?,
	usa: (() -> ())?,
	lotes: { number }?, -- pombo: de 1, 5 ou 10
	confirma: { string }?, -- reforma: pergunta antes (título, explicação)
}

local panel: Ui.Panel
local grade: ScrollingFrame
local nicho: Frame
local lousa: Frame
local moedas: TextLabel
local aba = "glove"
local escolhido: { [string]: string } = {}
local confirmando = false
local lote = 1
local abas: { [string]: { root: Frame, chapa: ImageLabel, texto: TextLabel } } = {}
local celulas: { [string]: { root: Frame, luz: Frame, item: Item } } = {}
local lista: { Item } = {}
local falta: TextLabel? = nil
local botao: Ui.Button? = nil

------------------------------------------------------------------ figuras
local GIRO: { [string]: number } = { ilha_pombo = 0.7, ilha_sacola3 = 0.3, ilha_patins = 0.9, ilha_mochilao = 0.3, ilha_carteirinha = 0.2 }

local function molde(key: string): BasePart?
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild(key)
	return if src and src:IsA("BasePart") then src else nil
end

-- peça esculpida numa janelinha. `roda` = vira devagar, como em prato de bolo
local function peca(parent: Frame, key: string, roda: boolean, z: number): ViewportFrame?
	local src = molde(key)
	if not src then
		return nil
	end
	local vp = Ui.viewport(parent, nil, { ZIndex = z, LightDirection = Vector3.new(0.6, -1.2, 1), Ambient = rgb(176, 168, 176) })
	local p = src:Clone()
	p.Parent = vp
	local centro = p.Position
	local lado = p.CFrame:VectorToWorldSpace(p.Size)
	lado = Vector3.new(math.abs(lado.X), math.abs(lado.Y), math.abs(lado.Z))
	local raio = math.max(lado.Y, math.sqrt(lado.X ^ 2 + lado.Z ^ 2)) / 2
	local dist = raio / math.tan(math.rad(15)) * 1.16
	local base = GIRO[key] or (if string.sub(key, 1, 7) == "ilha_te" then 1.05 else 0.4)
	local cam = vp.CurrentCamera :: Camera
	local function poe(a: number)
		cam.CFrame = CFrame.lookAt(centro + Vector3.new(math.sin(a), 0.26, -math.cos(a)).Unit * dist, centro)
	end
	poe(base)
	if roda then
		task.spawn(function()
			local t0 = os.clock()
			while vp:IsDescendantOf(game) do
				if Ui.isOpen(panel) then
					poe(base + (os.clock() - t0) * 0.7)
				end
				Ui.renderStep():Wait()
			end
		end)
	end
	return vp
end

local function retrato(parent: Frame, image: string, z: number, size: UDim2, pos: UDim2, rot: number): Frame
	local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = size, Rotation = rot, BackgroundColor3 = rgb(255, 250, 238), BorderSizePixel = 0, ZIndex = z, Parent = parent })
	Ui.stroke(f, rgb(92, 52, 24), 2, 0.1)
	Ui.new("ImageLabel", { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Crop, ZIndex = z + 1, Parent = f })
	return f
end

local function companheiro(view: Types.ProfileView): string
	return if view.mate ~= "" then view.mate else "caramelo"
end

------------------------------------------------------------------ mercadoria de cada aba
local function pede(kind: string, id: string): () -> ()
	return function()
		Net.event("BuyItem"):FireServer(kind, id)
	end
end

local function vezes(n: number): string
	return (string.gsub(string.format("%g", n), "%.", ","))
end

local function deVestir(view: Types.ProfileView, kind: "glove" | "shoe"): { Item }
	local out: { Item } = {}
	local atual = if kind == "glove" then view.glove else view.shoe
	local function poe(id: string, mesh: string, nome: string, frase: string, preco: number, valor: number, hoje: number)
		local estado: Estado = if id == atual then "usando" elseif view.owned[id] == true or preco == 0 then "tem" else "compra"
		local oque = if kind == "glove" then "Soco" else "Pique"
		table.insert(out, {
			key = id, nome = nome, frase = frase, preco = preco,
			numero = if id == atual then `{oque} ×{vezes(valor)}` else `{oque} ×{vezes(valor)}  (hoje ×{vezes(hoje)})`,
			estado = estado,
			botao = if kind == "glove" then "CALÇAR A LUVA" else "CALÇAR",
			pequena = function(p)
				peca(p, mesh, false, 8)
			end,
			grande = function(p)
				peca(p, mesh, true, 9)
			end,
			compra = pede(kind, id),
			usa = function()
				Net.event("EquipItem"):FireServer(kind, id)
			end,
		})
	end
	if kind == "glove" then
		local g = Catalog.glove(atual)
		for _, e in Catalog.Gloves do
			poe(e.id, e.mesh, e.name, e.blurb, e.price, e.power, if g then g.power else 1)
		end
	else
		local s = Catalog.shoe(atual)
		for _, e in Catalog.Shoes do
			poe(e.id, e.mesh, e.name, e.blurb, e.price, e.pique, if s then s.pique else 1)
		end
	end
	return out
end

-- o que entra em cada reforma, para a pessoa saber o que está pagando
local REFORMA = {
	"Palha, chão pintado e um portão que ninguém mais tem.",
	"Oito mastros de fita e bandeirinha em volta de tudo.",
	"Passeio de azulejo pintado e três bancos. O gato dorme num deles.",
	"Seis ipês amarelos em vaso com cara de poucos amigos.",
	"Cordão de luz por cima e três balões no céu.",
	"Colunas douradas tortas, com um pintinho-anjo em cada uma.",
	"Um ovo de ouro coroado em cima do portão. Fim da obra.",
}

local function daCasa(view: Types.ProfileView): { Item }
	local out: { Item } = {}
	local topo = #Config.NestNames
	local prox = if view.nestCost > 0 then view.nestLevel + 1 else 0
	local function ninho(n: number)
		local feita = n <= view.nestLevel
		local item: Item = {
			key = "ninho" .. n, nome = Config.NestNames[n] or "Ninho", frase = REFORMA[n] or "",
			numero = if n == prox then `+1 vaga  (hoje {view.slotCount})` elseif feita then "Obra feita" else `Depois do {Config.NestNames[n - 1] or ""}`,
			estado = if n == prox then "compra" else "ver",
			preco = if n == prox then view.nestCost else 0,
			etiqueta = if n == view.nestLevel then "HOJE" elseif feita then "FEITA" elseif n > prox then "DEPOIS" else nil,
			pequena = function(p)
				local f = retrato(p, arte["nf_" .. n] or "", 8, UDim2.fromOffset(122, 88), UDim2.new(0.5, 0, 1, -46), if n % 2 == 0 then 2 else -2)
				if n > prox and not feita then
					Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(20, 40, 44), BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 10, Parent = f })
				end
			end,
			grande = function(p)
				Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = arte["nf_" .. n] or "", ScaleType = Enum.ScaleType.Crop, ZIndex = 9, Parent = p })
				if n == prox then
					local antes = retrato(p, arte["nf_" .. math.max(1, view.nestLevel)] or "", 11, UDim2.fromOffset(92, 68), UDim2.new(0, 54, 1, -42), -4)
					local t = Ui.label(antes, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 2), Size = UDim2.fromOffset(62, 18), BackgroundTransparency = 0, BackgroundColor3 = rgb(92, 52, 24), Text = "HOJE", Font = Ui.Display, TextSize = 13, TextColor3 = C.Cream, ZIndex = 13 })
					Ui.corner(t, 5)
				end
			end,
			compra = pede("ninho", ""),
			confirma = if n == prox then { "Começar a obra?", `Saem {Formula.pontos(view.nestCost)} moedas e o ninho muda na hora.` } else nil,
		}
		table.insert(out, item)
	end
	if prox > 0 then
		ninho(prox)
	end
	-- sacola: cada tamanho é um objeto
	local s = Catalog.sacola(if view.sackCost > 0 then view.sack + 1 else view.sack)
	table.insert(out, {
		key = "sacola", nome = s.name, frase = s.blurb, preco = view.sackCost,
		numero = if view.sackCost > 0 then `{view.carryMax + 1} ovos por viagem  (hoje {view.carryMax})` else `{view.carryMax} ovos por viagem`,
		estado = if view.sackCost > 0 then "compra" else "usando",
		pequena = function(p)
			peca(p, s.mesh, false, 8)
		end,
		grande = function(p)
			peca(p, s.mesh, true, 9)
		end,
		compra = pede("sacola", ""),
	} :: Item)
	table.insert(out, {
		key = "pombo", nome = "Pombo-correio", frase = "Com ovo na mão, solte o pombo: ele leva para casa e você continua.",
		numero = `Você tem {view.correio}`, preco = Config.Courier.Price * (1 + view.rebirths) * lote, estado = "compra", lotes = { 1, 5, 10 },
		pequena = function(p)
			peca(p, "ilha_pombo", false, 8)
		end,
		grande = function(p)
			peca(p, "ilha_pombo", true, 9)
		end,
		compra = function()
			Net.event("BuyItem"):FireServer("pombo", tostring(lote))
		end,
	} :: Item)
	for n = 1, topo do
		if n ~= prox then
			ninho(n)
		end
	end
	return out
end

local function dosEnfeites(view: Types.ProfileView): { Item }
	local out: { Item } = {}
	local quem = companheiro(view)
	for _, a in Enfeites.Acessorios do
		local meu = view.owned["ac_" .. a.id] == true
		if a.feito and not meu then
			continue -- troféu não fica à venda
		end
		table.insert(out, {
			key = a.id, nome = a.name, frase = a.line, numero = "Serve em todos os seus bichos", preco = a.moeda,
			estado = if meu then "tem" else "compra", botao = "VESTIR NUM BICHO",
			pequena = function(p)
				peca(p, "ac_" .. a.id, false, 8)
			end,
			-- o seu companheiro já experimenta
			grande = function(p)
				Vitrine.viva(p, quem, { folga = 1.02, aura = "", props = { ZIndex = 9 }, preparo = function(m)
					Vestir.put(m, a.id)
				end })
			end,
			compra = pede("acess", a.id),
			usa = function()
				Ficha.open(quem, a.id)
			end,
		} :: Item)
	end
	return out
end

local function dasAuras(view: Types.ProfileView): { Item }
	local out: { Item } = {}
	for _, a in Enfeites.Auras do
		local meu = view.owned["au_" .. a.id] == true
		table.insert(out, {
			key = a.id, nome = a.name, frase = a.line, numero = "Vale em você e nos seus bichos", preco = a.moeda,
			estado = if meu then (if view.aura == a.id then "usando" else "tem") else "compra", botao = "USAR EM MIM",
			-- mora num pote de compota, com pano de chita na tampa
			pequena = function(p)
				local pote: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1.02), Size = UDim2.fromOffset(92, 105), BackgroundTransparency = 1, ZIndex = 8, Parent = p })
				local dentro: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.95), Size = UDim2.fromScale(0.76, 0.67), BackgroundColor3 = a.cor:Lerp(rgb(14, 30, 44), 0.72), ClipsDescendants = true, BorderSizePixel = 0, ZIndex = 8, Parent = pote })
				Ui.corner(dentro, 12)
				Pintura.vestir(dentro, a.aura, UDim2.fromScale(0.5, 0.52), UDim2.fromScale(1, 1), 9, 10)
				Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = arte.vd_pote, ZIndex = 12, Parent = pote })
			end,
			grande = function(p)
				Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = a.cor:Lerp(rgb(12, 18, 34), 0.8), BackgroundTransparency = 0.12, BorderSizePixel = 0, ZIndex = 8, Parent = p })
				Vitrine.viva(p, companheiro(view), { aura = a.aura, cor = a.cor, rank = 4, folga = 1.08, props = { ZIndex = 9 } })
			end,
			compra = pede("aura", a.id),
			usa = function()
				Ficha.open("", a.id)
			end,
		} :: Item)
	end
	return out
end

-- Robux: só entra o que tem ID de verdade. `Shop._mostraTudo` serve para as fotos de conferência
Shop._mostraTudo = false
local function deRobux(): { Item }
	local out: { Item } = {}
	local eu = Players.LocalPlayer
	local function poe(key: string, nome: string, frase: string, robux: number, figura: string, numero: string, vale: boolean, pagar: () -> ())
		if not vale and not Shop._mostraTudo then
			return
		end
		local function desenha(p: Frame, grande: boolean)
			if arte[figura] then
				Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.96, 0.96), BackgroundTransparency = 1, Image = arte[figura], ScaleType = Enum.ScaleType.Fit, ZIndex = 8, Parent = p })
			elseif figura ~= "" then
				peca(p, figura, grande, 9)
			else
				Vitrine.viva(p, if string.find(key, "lendario") then "saci" elseif string.find(key, "epico") then "ventilador" else "caramelo", { folga = 1.2, props = { ZIndex = 9 } })
			end
		end
		table.insert(out, {
			key = key, nome = nome, frase = frase, numero = numero, preco = robux, estado = "robux",
			pequena = function(p)
				desenha(p, false)
			end,
			grande = function(p)
				desenha(p, true)
			end,
			compra = pagar,
		} :: Item)
	end
	local cl = Catalog.Clube
	poe("clube", cl.name, cl.blurb, cl.robux, cl.figura, "Por mês, cancela quando quiser", cl.subId ~= "", function()
		if eu then
			MarketplaceService:PromptSubscriptionPurchase(eu, cl.subId)
		end
	end)
	for _, p in Catalog.Passes do
		poe(p.key, p.name, p.blurb, p.robux, p.figura, "Paga uma vez, é seu para sempre", p.passId ~= 0, function()
			if eu then
				MarketplaceService:PromptGamePassPurchase(eu, p.passId)
			end
		end)
	end
	local function produto(id: number): () -> ()
		return function()
			if eu then
				MarketplaceService:PromptProductPurchase(eu, id)
			end
		end
	end
	for _, p in Catalog.Products do
		poe(p.key, p.name, p.blurb, p.robux, p.figura, "Vale uma vez", p.productId ~= 0, produto(p.productId))
	end
	for _, c in Usos.Cestas do
		poe(c.key, c.nome, c.frase, c.robux, c.arte, "Cesta de achados", c.productId ~= 0, produto(c.productId))
	end
	return out
end

local function mercadoria(view: Types.ProfileView, qual: string): { Item }
	if qual == "glove" or qual == "shoe" then
		return deVestir(view, qual)
	elseif qual == "casa" then
		return daCasa(view)
	elseif qual == "acess" then
		return dosEnfeites(view)
	elseif qual == "aura" then
		return dasAuras(view)
	end
	return deRobux()
end

------------------------------------------------------------------ balcão
local function achado(): Item?
	local quero = escolhido[aba]
	for _, i in lista do
		if i.key == quero then
			return i
		end
	end
	return lista[1]
end

local function pode(i: Item, coins: number): boolean
	return i.estado ~= "compra" or coins >= i.preco
end

local function limpa(f: GuiObject)
	for _, ch in f:GetChildren() do
		if ch:IsA("GuiObject") then
			ch:Destroy()
		end
	end
end

local desenha: () -> ()
local desenhaLousa: () -> ()

local function compra(i: Item)
	local view = State.profile
	if not view then
		return
	end
	if i.estado == "compra" and view.coins < i.preco then
		Ui.sfx("nao")
		if falta then
			Ui.pop(falta, 1.12)
			Ui.wiggle(falta, 3)
		end
		return
	end
	if i.confirma and not confirmando then
		confirmando = true
		Ui.sfx("clique")
		desenhaLousa()
		return
	end
	confirmando = false
	local fn = i.compra
	if fn then
		fn()
	end
end

-- `falta` e o botão mudam sozinhos quando a moeda pinga, sem redesenhar a lousa embaixo do dedo
local function atualiza()
	local view = State.profile
	local i = achado()
	if not view or not i then
		return
	end
	moedas.Text = Formula.pontos(view.coins)
	local b = botao
	if b and i.estado == "compra" then
		b.setColor(if pode(i, view.coins) then C.Grass else NAO)
		b.label.TextColor3 = C.White
	end
	if falta then
		falta.Text = if i.estado == "compra" and not pode(i, view.coins) then `Faltam {Formula.pontos(i.preco - view.coins)} moedas.` else ""
	end
	for _, c in celulas do
		local tag = c.root:FindFirstChild("Etiqueta") :: ImageLabel?
		if tag and c.item.estado == "compra" then
			tag.ImageColor3 = if pode(c.item, view.coins) then rgb(255, 226, 110) else rgb(222, 218, 206)
		end
	end
end

desenhaLousa = function()
	limpa(lousa)
	falta, botao = nil, nil
	local i = achado()
	if not i then
		return
	end
	local function giz(y: number, h: number, text: string, font: Font, size: number, cor: Color3): TextLabel
		local t = Ui.label(lousa, { Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -24, 0, h), Text = text, Font = font, TextSize = size, TextColor3 = cor, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 12 })
		return t
	end
	local item: Item = i
	if confirmando and item.confirma then
		local q = item.confirma :: { string }
		giz(10, 30, q[1], Ui.Display, T_NOME, GIZ)
		giz(44, 50, q[2], Ui.Body, T_FRASE, GIZ_AMARELO)
		Ui.button(lousa, { text = "REFORMAR", color = C.Grass, size = UDim2.new(0.56, -14, 0, 48), position = UDim2.new(0, 10, 1, -58), textSize = T_BOTAO, zindex = 13, sound = "clique", onClick = function()
			compra(item) -- a cena da obra (Reforma) fecha a venda quando o servidor confirma
		end })
		Ui.button(lousa, { text = "AINDA NÃO", color = C.InkSoft, size = UDim2.new(0.44, -14, 0, 48), position = UDim2.new(0.56, 4, 1, -58), textSize = T_BOTAO, zindex = 13, onClick = function()
			confirmando = false
			desenhaLousa()
			atualiza()
		end })
		return
	end
	local nome = giz(8, 28, item.nome, Ui.Display, T_NOME, GIZ)
	nome.TextWrapped = false
	Ui.fit(nome, T_NOME, 15)
	local num = giz(37, 22, item.numero, Ui.BodyBold, T_NUM, GIZ_AMARELO)
	num.TextWrapped = false
	Ui.fit(num, T_NUM, 12)
	giz(61, 42, item.frase, Ui.Body, T_FRASE - 1, GIZ)
	if item.lotes then
		-- quantos levar
		for k, n in item.lotes :: { number } do
			local b = Ui.button(lousa, { text = `{n}`, color = if n == lote then C.Egg else C.InkSoft, size = UDim2.fromOffset(52, 48), position = UDim2.new(0, 10 + (k - 1) * 57, 1, -58), textSize = T_BOTAO, zindex = 13, onClick = function()
				lote = n
				desenha()
			end })
			b.root.Name = "Lote" .. n
		end
	end
	local x = if item.lotes then 182 else 10
	local aviso = giz(0, 20, "", Ui.BodyBold, T_FRASE - 1, GIZ_ROSA)
	aviso.Position = UDim2.new(0, 12, 1, -82)
	falta = aviso
	local texto, cor, on = "", C.Grass, true
	if item.estado == "usando" then
		texto, cor, on = if aba == "casa" then "A MAIOR QUE TEM" else "USANDO", NAO, false
	elseif item.estado == "tem" then
		texto, cor = item.botao or "USAR", C.Turquoise
	elseif item.estado == "ver" then
		return
	elseif item.estado == "robux" then
		texto = `{item.preco} Robux`
	else
		texto = `$ {Formula.pontos(item.preco)}`
	end
	local b = Ui.button(lousa, { text = texto, color = cor, size = UDim2.new(1, -x - 10, 0, 48), position = UDim2.new(0, x, 1, -58), textSize = T_BOTAO, zindex = 13, sound = if item.estado == "compra" then "None" else "clique", onClick = function()
		if item.estado == "tem" then
			local u = item.usa
			if u then
				u()
			end
		else
			compra(item)
		end
	end })
	b.root.Name = "Principal"
	b.setEnabled(on)
	botao = b
end

local function desenhaNicho()
	limpa(nicho)
	local i = achado()
	if i then
		i.grande(nicho)
	end
end

local function marca()
	local i = achado()
	for key, c in celulas do
		c.luz.Visible = i ~= nil and key == i.key
	end
end

local function toca(key: string)
	if escolhido[aba] == key and not confirmando then
		return
	end
	escolhido[aba] = key
	confirmando = false
	Ui.sfx("clique")
	local c = celulas[key]
	if c then
		Ui.pop(c.root, 1.08)
	end
	marca()
	desenhaNicho()
	desenhaLousa()
	atualiza()
end

------------------------------------------------------------------ estante
local COL, LIN = 3, 158 -- mercadorias por tábua e altura de cada andar
local LARG = 536

local function celula(item: Item, k: number)
	local c, l = (k - 1) % COL, (k - 1) // COL
	local w = LARG / COL
	local root: Frame = Ui.new("Frame", { Name = "M_" .. item.key, Position = UDim2.fromOffset(c * w, l * LIN), Size = UDim2.fromOffset(w, LIN), BackgroundTransparency = 1, ZIndex = 10, Parent = grade }) -- na frente da tábua
	-- clarão atrás do escolhido
	local luz: Frame = Ui.new("Frame", { Name = "Luz", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 105), Size = UDim2.fromOffset(150, 104), BackgroundColor3 = rgb(255, 236, 160), BackgroundTransparency = 0.45, BorderSizePixel = 0, Visible = false, ZIndex = 7, Parent = root })
	Ui.corner(luz, 14)
	Ui.stroke(luz, rgb(255, 240, 180), 3, 0.1)
	local pe: Frame = Ui.new("Frame", { Name = "Figura", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 110), Size = UDim2.fromOffset(112, 112), BackgroundTransparency = 1, ZIndex = 8, Parent = root })
	item.pequena(pe)
	-- etiqueta pendurada na tábua
	local e = item.estado
	local cor = if e == "usando" then rgb(150, 214, 120) elseif e == "tem" then rgb(150, 224, 214) elseif e == "ver" then rgb(236, 226, 204) else rgb(255, 226, 110)
	local tag: ImageLabel = Ui.new("ImageLabel", { Name = "Etiqueta", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 111), Size = UDim2.fromOffset(107, 42), Rotation = ((k % 3) - 1) * 1.6, BackgroundTransparency = 1, Image = arte.vd_preco, ImageColor3 = cor, ZIndex = 12, Parent = root })
	local texto = item.etiqueta or (if e == "usando" then "EM USO" elseif e == "tem" then "É SEU" elseif e == "robux" then `R$ {item.preco}` else "$ " .. Formula.short(item.preco))
	if e == "robux" then
		texto = `{item.preco} Rbx`
	end
	local t = Ui.label(tag, { Position = UDim2.fromScale(0.24, 0.1), Size = UDim2.fromScale(0.7, 0.72), Text = texto, Font = Ui.Display, TextSize = T_ETIQ, TextColor3 = rgb(66, 34, 14), ZIndex = 13 })
	if not item.etiqueta and e == "compra" then
		t.Text = Formula.short(item.preco)
		t.Position, t.Size = UDim2.fromScale(0.4, 0.1), UDim2.fromScale(0.54, 0.72)
		Ui.coin(tag, 16, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.31, 0.46), ZIndex = 13 })
	end
	Ui.fit(t, T_ETIQ, 11)
	local press: TextButton = Ui.new("TextButton", { Name = "Toque", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 14, Parent = root })
	press.Activated:Connect(function()
		toca(item.key)
	end)
	celulas[item.key] = { root = root, luz = luz, item = item }
end

local desenhado = ""
local function assinatura(view: Types.ProfileView): string
	local keys = {}
	for k in view.owned do
		table.insert(keys, k)
	end
	table.sort(keys)
	return `{aba}|{lote}|{view.glove}|{view.shoe}|{view.aura}|{view.mate}|{view.nestLevel}|{view.slotCount}|{view.sack}|{view.carryMax}|{view.correio}|{view.rebirths}|{table.concat(keys, ",")}`
end

desenha = function()
	local view = State.profile
	if not view or not grade then
		return
	end
	local sig = assinatura(view)
	if sig == desenhado then
		atualiza()
		return
	end
	local trocou = string.split(desenhado, "|")[1] ~= aba
	desenhado = sig
	confirmando = false
	lista = mercadoria(view, aba)
	limpa(grade)
	table.clear(celulas)
	local andares = math.max(2, math.ceil(#lista / COL))
	for l = 0, andares - 1 do
		Ui.new("ImageLabel", { Name = "Tabua", Position = UDim2.fromOffset(0, l * LIN + 100), Size = UDim2.fromOffset(LARG, 58), BackgroundTransparency = 1, Image = arte.vd_tabua, ZIndex = 9, Parent = grade })
	end
	for k, item in lista do
		celula(item, k)
	end
	grade.CanvasSize = UDim2.fromOffset(0, andares * LIN)
	if trocou then
		grade.CanvasPosition = Vector2.zero
	end
	for k, a in abas do
		local on = k == aba
		a.chapa.ImageColor3 = if on then rgb(255, 208, 74) else rgb(238, 226, 200)
		a.texto.TextColor3 = if on then rgb(74, 34, 8) else rgb(120, 92, 62)
		a.root.Position = UDim2.fromOffset(a.root.Position.X.Offset, if on then 0 else 5)
	end
	-- da primeira vez, o balcão mostra o próximo que vale a pena: o primeiro que ainda não é seu
	if not escolhido[aba] or not celulas[escolhido[aba]] then
		for _, i in lista do
			if i.estado == "compra" or i.estado == "robux" then
				escolhido[aba] = i.key
				break
			end
		end
	end
	marca()
	desenhaNicho()
	desenhaLousa()
	atualiza()
end

-- carimbo batido em cima do nicho quando a compra é confirmada pelo servidor
local function carimbo(texto: string)
	local f: Frame = Ui.new("Frame", { Name = "Carimbo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(190, 62), Rotation = -12, BackgroundTransparency = 1, ZIndex = 30, Parent = nicho })
	Ui.corner(f, 10)
	Ui.stroke(f, rgb(206, 34, 34), 5, 0)
	local t = Ui.label(f, { Size = UDim2.fromScale(1, 1), Text = texto, Font = Ui.Display, TextSize = 36, TextColor3 = rgb(206, 34, 34), ZIndex = 31 })
	Ui.fit(t, 36, 16)
	Ui.textStroke(t, C.Cream, 3)
	local s = Ui.scaleOf(f)
	s.Scale = 2.4
	Ui.tween(s, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 1 })
	Ui.sfx("fi_carimbo")
	task.delay(1.5, function()
		if f.Parent then
			f:Destroy()
		end
	end)
end
Shop._carimbo = carimbo

function Shop.temRobux(): boolean
	return #deRobux() > 0
end

function Shop.open(which: string?, item: string?)
	if which then
		aba = which
	end
	if aba == "robux" and not Shop.temRobux() then
		aba = "glove"
	end
	if item then
		escolhido[aba] = item
		desenhado = ""
	end
	lote = 1
	abas.robux.root.Visible = Shop.temRobux()
	desenha()
	Ui.openModal(panel)
end

local NOMES = { { "glove", "LUVAS" }, { "shoe", "CALÇADOS" }, { "casa", "CASA" }, { "acess", "ENFEITES" }, { "aura", "AURAS" }, { "robux", "ROBUX" } }

function Shop.init()
	panel = Ui.quadro("Shop", Vector2.new(906, 446), UDim2.new(1, 10, 0, -8))
	local b = panel.body
	local function pinta(nome: string, x: number, y: number, w: number, h: number, z: number): ImageLabel
		return Ui.new("ImageLabel", { Name = nome, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Image = arte[nome], ZIndex = z, Parent = b })
	end
	pinta("vd_esq", 0, 36, 566, 408, 5)
	pinta("vd_dir", 578, 36, 330, 412, 5)
	pinta("vd_toldo", -12, -12, 930, 82, 20)
	local placa = pinta("vd_placa", 14, -30, 330, 68, 22)
	placa.Rotation = -1
	-- quanto você tem, sempre à vista
	local bolsa: Frame = Ui.new("Frame", { Name = "Bolsa", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(852, -4), Size = UDim2.fromOffset(188, 34), BackgroundColor3 = rgb(74, 36, 12), BorderSizePixel = 0, ZIndex = 22, Parent = b })
	Ui.corner(bolsa, 17)
	Ui.stroke(bolsa, rgb(255, 214, 110), 2, 0)
	Ui.coin(bolsa, 24, { Position = UDim2.fromOffset(6, 5), ZIndex = 23 })
	moedas = Ui.label(bolsa, { Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -46, 1, 0), Text = "0", Font = Ui.Display, TextSize = 19, TextColor3 = rgb(255, 232, 160), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 23 })
	Ui.fit(moedas, 19, 11)
	-- abas: tabuletas penduradas embaixo do toldo
	local fila: Frame = Ui.new("Frame", { Name = "Abas", Position = UDim2.fromOffset(16, 66), Size = UDim2.fromOffset(LARG, 46), BackgroundTransparency = 1, ZIndex = 14, Parent = b })
	for i, spec in NOMES do
		local key = spec[1]
		local tem = Shop.temRobux()
		local w = LARG / (if tem then 6 else 5)
		local root: Frame = Ui.new("Frame", { Name = "Aba_" .. key, Position = UDim2.fromOffset((i - 1) * w + 2, 5), Size = UDim2.fromOffset(w - 4, 42), BackgroundTransparency = 1, Visible = key ~= "robux" or tem, ZIndex = 14, Parent = fila })
		local chapa: ImageLabel = Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = arte.vd_aba, ZIndex = 14, Parent = root })
		local texto = Ui.label(root, { Position = UDim2.fromOffset(12, 3), Size = UDim2.new(1, -24, 1, -10), Text = spec[2], Font = Ui.Display, TextSize = 17, ZIndex = 15 })
		Ui.fit(texto, 17, 10)
		local press: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 16, Parent = root })
		press.Activated:Connect(function()
			if aba ~= key then
				aba = key
				Ui.sfx("clique")
				Ui.pop(root, 1.08)
				desenha()
			end
		end)
		abas[key] = { root = root, chapa = chapa, texto = texto }
	end
	grade = Ui.new("ScrollingFrame", {
		Name = "Estante", Position = UDim2.fromOffset(15, 114), Size = UDim2.fromOffset(LARG, 318), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 7, ScrollBarImageColor3 = rgb(255, 226, 110), CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 7, Parent = b,
	})
	Ui.rola(grade)
	-- nicho e lousa ocupam os buracos da pintura da direita (640×800 para 330×412)
	nicho = Ui.new("Frame", { Name = "Nicho", Position = UDim2.fromOffset(578 + 18, 36 + 32), Size = UDim2.fromOffset(290, 148), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 8, Parent = b })
	lousa = Ui.new("Frame", { Name = "Lousa", Position = UDim2.fromOffset(578 + 21, 36 + 201), Size = UDim2.fromOffset(284, 186), BackgroundTransparency = 1, ZIndex = 11, Parent = b })
	Hud.menu.shop = function()
		Shop.open()
	end
	local tinha: { [string]: boolean } = {}
	local antes: Types.ProfileView? = nil
	State.ProfileChanged:connect(function()
		local v = State.profile
		if not v then
			return
		end
		if Ui.isOpen(panel) then
			desenha()
			local a = antes
			if a and v.owned ~= nil then
				for k in v.owned do
					if not tinha[k] then
						carimbo("É SEU!")
						break
					end
				end
				if v.sack > a.sack then
					carimbo("É SUA!")
				elseif v.correio > a.correio then
					carimbo(`+{v.correio - a.correio} POMBO{if v.correio - a.correio > 1 then "S" else ""}`)
				end
			end
		end
		antes = table.clone(v)
		table.clear(tinha)
		for k in v.owned do
			tinha[k] = true
		end
	end)
end

return Shop

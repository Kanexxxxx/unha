--!strict
-- A parede de retratos da Dona Chica: os rankings.
--   1º no oval dourado com coroa de tampinha, 2º na moldura entalhada, 3º na de conchinha, 4º ao 10º em pratos de parede.
--   Em cima, pendurados na sanca, os onze estandartes: o mundo, o Brasil e cada lugar do mapa.
--   No aparador, o SEU porta-retrato: quanto você tem e quanto falta para subir.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Config = require(ReplicatedStorage.Shared.Config)
local Fama = require(ReplicatedStorage.Shared.Fama)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)

local C = Config.Colors
local Ranking = {}

local W, H = 872, 436
local MARROM = Color3.fromRGB(84, 40, 16)
local CREME = Color3.fromRGB(255, 244, 220)

type Linha = { u: number, n: string, v: number }
type Quadro = { root: Frame, foto: ImageLabel, nome: TextLabel, valor: TextLabel, giro: number }
local quadros: { [string]: { Linha } } = {}
local lugar = "mundo"
local panel: Ui.Panel
local molduras: { Quadro } = {}
local abas: { [string]: { b: ImageButton, y: number } } = {}
local titulo: TextLabel
local contaTxt: TextLabel
local meu: { foto: ImageLabel, fama: TextLabel, falta: TextLabel, prazo: TextLabel }
local brilhos: { { img: ImageLabel, fase: number } } = {}
local vivo: RBXScriptConnection? = nil
local relogio = function(): number
	return os.time()
end

local function eu(): (number, string)
	local p = Players.LocalPlayer
	return if p then p.UserId else 0, if p then p.DisplayName else "Você"
end

-- 12.480 (ponto de milhar, como a gente escreve)
local function numero(v: number): string
	local s = tostring(math.floor(v))
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1.")))
	return if string.sub(out, 1, 1) == "." then string.sub(out, 2) else out
end

local function cara(img: ImageLabel, u: number?)
	if u then
		img.Image = `rbxthumb://type=AvatarHeadShot&id={u}&w=150&h=150`
		img.ImageRectOffset, img.ImageRectSize = Vector2.zero, Vector2.zero
		img.ImageTransparency = 0
	else -- ninguém ainda: a sombra de quem falta
		img.Image = (Arte :: any).rk_pratos
		img.ImageRectOffset, img.ImageRectSize = Vector2.new(812, 300), Vector2.new(168, 168)
		img.ImageTransparency = 0.35
	end
end

local function minha(id: string): number
	local p = State.profile :: any
	if not p then
		return 0
	end
	if Fama.semanal(id) then
		local s = p.semana
		return if s and s.n == Fama.semana(relogio()) then math.floor(s.pontos[id] or 0) else 0
	end
	return Fama.total(p.album or {}, p.paginas or {}, p.stats or {})
end

local function prazo(seg: number): string
	local d, h = seg // 86400, seg % 86400 // 3600
	if d > 0 then
		local dias = if d == 1 then "1 dia" else `{d} dias`
		return if h > 0 then `{dias} e {h} h` else dias
	end
	return if h > 0 then `{h} h e {seg % 3600 // 60} min` else `{math.max(1, seg // 60)} min`
end

------------------------------------------------------------------ desenhar
local function desenha()
	local l = Fama.get(lugar)
	if not l then
		return
	end
	local uid = eu()
	local lista = quadros[lugar] or {}
	local minhaPos: number? = nil
	for i, q in molduras do
		local e = lista[i]
		cara(q.foto, if e then e.u else nil)
		q.nome.Text = if e then e.n elseif i == 1 then "LUGAR VAGO" else "vago"
		q.valor.Text = if e then numero(e.v) else if i == 1 then "é só chegar primeiro" else `{i}º`
		q.nome.TextTransparency = if e or i <= 3 then 0 else 0.35
		if e and e.u == uid then
			minhaPos = i
		end
	end
	titulo.Text = l.manda
	contaTxt.Text = l.conta
	local v = minha(lugar)
	meu.fama.Text = if minhaPos then `Você está em {minhaPos}º, com {numero(v)}` else `Você: {numero(v)} de fama`
	local alvo: Linha? = if minhaPos then lista[minhaPos - 1] else lista[Fama.LINHAS]
	if minhaPos == 1 then
		meu.falta.Text = "A moldura dourada é sua. Segura ela aí"
	elseif alvo then
		meu.falta.Text = if minhaPos then `Faltam {numero(math.max(1, alvo.v - v + 1))} para passar {alvo.n}` else `Faltam {numero(math.max(1, alvo.v - v + 1))} para ganhar um prato na parede`
	elseif lugar == "brasil" then
		meu.falta.Text = "Vale para quem joga do Brasil"
	elseif v > 0 then
		meu.falta.Text = "Seu retrato já foi pendurar. Aparece daqui a pouco"
	elseif Fama.semanal(lugar) then
		meu.falta.Text = "Choque um ovo daqui e seu retrato entra na parede"
	else
		meu.falta.Text = "Choque seu primeiro ovo e entre na parede"
	end
	if Fama.semanal(lugar) then
		meu.prazo.Text = `Zera em {prazo(Fama.falta(relogio()))}. Fichas: 1º {Fama.PREMIO[1]}, 2º {Fama.PREMIO[2]}, 3º {Fama.PREMIO[3]}`
	else
		meu.prazo.Text = `Mítico vale {Fama.PONTOS.mitico}, lendário {Fama.PONTOS.lendario}, comum {Fama.PONTOS.comum}`
	end
end

-- trocou de lugar: as molduras levam um tranco na parede e assentam, uma depois da outra
local function assenta(entrada: boolean)
	for i, q in molduras do
		local s = Ui.scaleOf(q.root)
		s.Scale = if entrada then 0 else 0.86
		q.root.Rotation = q.giro + (if i % 2 == 0 then 13 else -13)
		task.delay(if entrada then 0.05 * (#molduras - i) else 0.018 * i, function()
			Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
			Ui.tween(q.root, TweenInfo.new(0.75, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Rotation = q.giro })
		end)
	end
end

local function escolhe(id: string, entrada: boolean?)
	lugar = id
	for k, a in abas do
		local on = k == id
		Ui.tween(a.b, Ui.BOUNCY, { Position = UDim2.new(a.b.Position.X.Scale, a.b.Position.X.Offset, 0, a.y + (if on then 10 else 0)), Size = if on then UDim2.fromOffset(58, 72) else UDim2.fromOffset(46, 58) })
		a.b.ZIndex = if on then 12 else 10
		a.b.ImageColor3 = if on then Color3.new(1, 1, 1) else Color3.fromRGB(206, 192, 182)
	end
	desenha()
	assenta(entrada == true)
end
Ranking.escolhe = escolhe

function Ranking.open(id: string?)
	Net.event("Top"):FireServer()
	Ui.openModal(panel)
	Audio.play("pa_abre", { volume = 0.75, vary = 0 })
	escolhe(if id and Fama.get(id) then id else lugar, true)
	if vivo then
		vivo:Disconnect()
	end
	local t = 0
	vivo = Ui.renderStep():Connect(function(dt: number)
		t += dt
		local i = 0
		for id2, a in abas do -- os panos respiram com o vento da janela
			i += 1
			a.b.Rotation = math.sin(t * 1.4 + a.b.Position.X.Offset * 0.02) * (if id2 == lugar then 3.4 else 1.6)
		end
		for _, b in brilhos do -- o ouro pisca
			local k = math.max(0, math.sin(t * 1.7 + b.fase))
			b.img.ImageTransparency = 1 - k * k * k
			b.img.Rotation = t * 40 + b.fase * 60
		end
	end)
end

------------------------------------------------------------------ montar
local function moldura(pai: Instance, i: number, x: number, y: number, w: number, h: number, giro: number): Frame
	return Ui.new("Frame", { Name = `Lugar{i}`, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Rotation = giro, BackgroundTransparency = 1, ZIndex = 6, Parent = pai })
end
local function retrato(pai: Frame, x: number, y: number, w: number, h: number, redondo: number, z: number): ImageLabel
	local f: ImageLabel = Ui.new("ImageLabel", { Name = "Foto", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h), BackgroundColor3 = Color3.fromRGB(196, 222, 214), ScaleType = Enum.ScaleType.Crop, ZIndex = z, Parent = pai })
	Ui.new("UICorner", { CornerRadius = UDim.new(redondo, 0), Parent = f })
	Ui.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(226, 206, 186)), Parent = f })
	return f
end
local function escrita(pai: Frame, y: number, h: number, w: number, tam: number, cor: Color3): TextLabel
	local t = Ui.label(pai, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, y), Size = UDim2.fromScale(w, h), Text = "", RichText = false, Font = Ui.Display, TextSize = tam, TextColor3 = cor, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 9 })
	Ui.fit(t, tam, 9)
	return t
end

-- papelzinho pendurado embaixo da moldura, com a fama
local function etiqueta(pai: Frame, y: number, w: number, giro: number): TextLabel
	local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, y), Size = UDim2.fromOffset(w, 17), Rotation = giro, BackgroundColor3 = Color3.fromRGB(255, 247, 226), ZIndex = 8, Parent = pai })
	Ui.corner(f, 3)
	Ui.stroke(f, Color3.fromRGB(150, 98, 56), 1.5)
	return escrita(f, 0.5, 0.94, 0.92, 13, Color3.fromRGB(190, 62, 36))
end

local function monta()
	panel = Ui.quadro("Ranking", Vector2.new(W, H), UDim2.new(1, 14, 0, -10), function()
		if vivo then
			vivo:Disconnect()
			vivo = nil
		end
	end)
	local b = panel.body
	Ui.new("ImageLabel", { Name = "Parede", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = (Arte :: any).rk_parede, ZIndex = 5, Parent = b })

	-- do 4º ao 10º primeiro, para as grandes ficarem por cima
	local pratos: { Frame } = {}
	for k, p in { { 626, 80 }, { 716, 74 }, { 806, 80 }, { 581, 164 }, { 671, 168 }, { 761, 164 }, { 716, 254 } } do
		pratos[k] = moldura(b, k + 3, p[1], p[2], 84, 84, if k % 2 == 0 then 3 else -3)
	end
	-- 1º: oval dourado
	local ouro = moldura(b, 1, 300, 70, 206, 260, 0)
	local f1 = retrato(ouro, 0.5, 238 / 504, 246 / 400, 308 / 504, 0.5, 7)
	Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = (Arte :: any).rk_ouro, ZIndex = 8, Parent = ouro })
	molduras[1] = { root = ouro, foto = f1, nome = escrita(ouro, 444 / 504, 0.09, 0.68, 20, CREME), valor = etiqueta(ouro, 476 / 504, 118, 0), giro = 0 }
	for i, p in { { 0.16, 0.24 }, { 0.86, 0.38 }, { 0.2, 0.7 }, { 0.78, 0.75 }, { 0.5, 0.05 } } do
		local s: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[1], p[2]), Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, Image = Formas.get("brilho"), ImageColor3 = Color3.fromRGB(255, 250, 214), ImageTransparency = 1, ZIndex = 9, Parent = ouro })
		table.insert(brilhos, { img = s, fase = i * 1.31 })
	end
	-- 2º: madeira entalhada
	local talha = moldura(b, 2, 104, 70, 158, 186, -2)
	local f2 = retrato(talha, 0.5, 172 / 400, 200 / 340, 244 / 400, 0.5, 7)
	Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = (Arte :: any).rk_talha, ZIndex = 8, Parent = talha })
	molduras[2] = { root = talha, foto = f2, nome = escrita(talha, 354 / 400, 0.1, 0.64, 16, MARROM), valor = etiqueta(talha, 374 / 400, 74, 1), giro = -2 }
	-- 3º: conchinha de praia
	local concha = moldura(b, 3, 480, 96, 148, 174, 2)
	Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = (Arte :: any).rk_concha, ZIndex = 7, Parent = concha })
	molduras[3] = { root = concha, foto = retrato(concha, 0.5, 170 / 400, 172 / 340, 172 / 400, 0.06, 8), nome = escrita(concha, 354 / 400, 0.105, 0.64, 16, Color3.fromRGB(16, 66, 74)), valor = etiqueta(concha, 374 / 400, 74, -2), giro = 2 }
	for k, f in pratos do
		local cx, cy = (k - 1) % 4, math.floor((k - 1) / 4)
		Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = (Arte :: any).rk_pratos, ImageRectOffset = Vector2.new(cx * 256, cy * 256), ImageRectSize = Vector2.new(256, 256), ZIndex = 6, Parent = f })
		local foto = retrato(f, 0.5, 0.5, 0.6, 0.6, 0.5, 7)
		-- papelzinho com o nome, colado na beirada de baixo
		local papel: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.72), Size = UDim2.fromOffset(82, 27), Rotation = if k % 2 == 0 then -3 else 2, BackgroundColor3 = Color3.fromRGB(255, 247, 226), ZIndex = 8, Parent = f })
		Ui.corner(papel, 3)
		Ui.stroke(papel, Color3.fromRGB(150, 98, 56), 1.5)
		molduras[k + 3] = { root = f, foto = foto, nome = escrita(papel, 0.3, 0.56, 0.92, 12, MARROM), valor = escrita(papel, 0.76, 0.44, 0.92, 10, Color3.fromRGB(190, 62, 36)), giro = f.Rotation }
	end

	-- os estandartes pendurados na sanca
	for i, l in Fama.Lugares do
		local de, tam = Fama.recorte(l.id)
		local bt: ImageButton = Ui.new("ImageButton", { Name = "Aba_" .. l.id, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(46 + (i - 1) * 76, 0), Size = UDim2.fromOffset(46, 58), BackgroundTransparency = 1, Image = (Arte :: any).rk_panos, ImageRectOffset = de, ImageRectSize = tam, AutoButtonColor = false, ZIndex = 10, Parent = b })
		abas[l.id] = { b = bt, y = 0 }
		bt.Activated:Connect(function()
			if lugar ~= l.id then
				Audio.play("pa_pano", { volume = 0.7 })
				escolhe(l.id)
			end
		end)
	end

	-- lambri da esquerda: de que lugar é esta parede
	local placa: Frame = Ui.new("Frame", { Name = "Placa", Position = UDim2.fromOffset(14, 352), Size = UDim2.fromOffset(234, 70), Rotation = -1, BackgroundColor3 = Color3.fromRGB(255, 240, 206), ZIndex = 7, Parent = b })
	Ui.corner(placa, 5)
	Ui.stroke(placa, Color3.fromRGB(70, 32, 10), 3)
	for _, x in { 0.04, 0.96 } do
		local prego: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Color3.fromRGB(140, 96, 54), ZIndex = 8, Parent = placa })
		Ui.round(prego)
	end
	titulo = Ui.label(placa, { Position = UDim2.new(0, 16, 0, 5), Size = UDim2.new(1, -32, 0, 36), Text = "", Font = Ui.Display, TextSize = 26, TextColor3 = C.Tomato, ZIndex = 8 })
	Ui.fit(titulo, 26, 14)
	contaTxt = Ui.label(placa, { Position = UDim2.new(0, 16, 0, 41), Size = UDim2.new(1, -32, 0, 22), Text = "", Font = Ui.BodyBold, TextSize = 15, TextColor3 = MARROM, ZIndex = 8 })

	-- o aparador: o seu porta-retrato em cima da toalhinha
	local porta: Frame = Ui.new("Frame", { Name = "Meu", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(326, 424), Size = UDim2.fromOffset(82, 90), Rotation = -4, BackgroundColor3 = Color3.fromRGB(226, 88, 62), ZIndex = 8, Parent = b })
	Ui.corner(porta, 9)
	Ui.stroke(porta, Color3.fromRGB(122, 32, 20), 3)
	for k = 0, 4 do -- moldura de bolinha
		for _, y in { 0.06, 0.94 } do
			local p: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.1 + k * 0.2, y), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = CREME, ZIndex = 9, Parent = porta })
			Ui.round(p)
		end
	end
	local foto = retrato(porta, 0.5, 0.5, 0.78, 0.78, 0.06, 9)
	local fama = Ui.label(b, { Position = UDim2.fromOffset(382, 345), Size = UDim2.fromOffset(430, 24), Text = "", RichText = false, Font = Ui.Display, TextSize = 21, TextColor3 = MARROM, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
	Ui.fit(fama, 21, 13)
	local falta = Ui.label(b, { Position = UDim2.fromOffset(382, 389), Size = UDim2.fromOffset(460, 21), Text = "", RichText = false, Font = Ui.BodyBold, TextSize = 16, TextColor3 = CREME, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
	Ui.fit(falta, 16, 11)
	local pz = Ui.label(b, { Position = UDim2.fromOffset(382, 409), Size = UDim2.fromOffset(460, 18), Text = "", RichText = false, Font = Ui.Body, TextSize = 14, TextColor3 = Color3.fromRGB(240, 200, 150), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
	Ui.fit(pz, 14, 10)
	meu = { foto = foto, fama = fama, falta = falta, prazo = pz }
	cara(foto, eu())
end

------------------------------------------------------------------ ligar
local function chegou(mudou: { [string]: { Linha } }, noticia: { id: string, u: number, n: string }?)
	for id, lista in mudou do
		quadros[id] = lista
	end
	if panel.frame.Visible and mudou[lugar] then
		desenha()
	end
	local l = noticia and Fama.get(noticia.id)
	if not noticia or not l then
		return
	end
	if noticia.u == eu() then
		Audio.play("topo", { volume = 0.9, vary = 0 })
		Fx.banner(if noticia.id == "mundo" then "XODÓ DO MUNDO!" elseif noticia.id == "brasil" then "XODÓ DO BRASIL!" else `VOCÊ {l.manda}!`, "Seu retrato foi para a moldura dourada", C.Egg, 3, "retrato")
	else
		Fx.banner(`{noticia.n} {string.lower(l.manda)}`, "Dá para tomar o lugar: é só fazer mais fama ali", C.Lilac, 2, "retrato")
	end
end
Ranking._chegou = chegou

function Ranking.init()
	monta()
	Hud.menu.tops = function()
		Ranking.open()
	end
	State.ProfileChanged:connect(function()
		if panel.frame.Visible then
			desenha()
		end
	end)
	Fx.on("semana", function(d)
		local partes: { string } = {}
		for _, g in d.lugares do
			local l = Fama.get(g.id)
			if l then
				table.insert(partes, `{g.pos}º em {l.nome}`)
			end
		end
		Audio.play("pa_dono", { volume = 0.9, vary = 0 })
		Fx.banner("PRÊMIO DA SEMANA!", `{table.concat(partes, ", ")}: +{d.fichas} fichas`, C.Egg, 4)
	end)
end

function Ranking.start()
	Net.event("Top").OnClientEvent:Connect(function(mudou, noticia)
		chegou(mudou, noticia)
	end)
	Net.event("Top"):FireServer()
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local id = string.match(prompt.Name, "^Parede_(.+)$")
		if id and not Ui.anyModalOpen() then
			Ranking.open(id)
		end
	end)
end

function Ranking._relogio(f: () -> number)
	relogio = f
end

return Ranking

--!strict
-- O momento em que um Treco nasce.
--   comum repetido   só um bilhetinho no canto, para não tampar o jogo
--   novidade ou raro o bicho aparece com a aura DELE (shared/Auras, pintada quadro a quadro) e cai a certidão de
--                    nascimento, preenchida na hora, com o carimbo da raridade
--   lendário/mítico  a noite cai no quintal (palco pintado, sem transparência), as nuvens se abrem, o
--                    desenho dele é sugado para dentro da silhueta, tudo treme e estoura
-- A cena inteira é uma função do tempo (Cena.draw), então dá para fotografar qualquer instante.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Auras = require(ReplicatedStorage.Shared.Auras)
local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Poderes = require(ReplicatedStorage.Shared.Poderes)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Music = require(script.Parent.Music)

local C = Config.Colors
local Nascimento = {}

local CARIMBO: { [string]: string } = { comum = "COMUM", raro = "RARO", epico = "ÉPICO", lendario = "LENDÁRIO", mitico = "MÍTICO" }
local TEMPO: { [string]: string } = { limpo = "de céu limpo", vento = "no meio da ventania", chuva = "debaixo de chuva", tempestade = "no meio do temporal" }
local RISE = { 6, 9, 9, 24, 30 } -- desenhos dele que sobem (ou são engolidos na carga)
local STAY = { 3, 3.4, 4, 5.4, 6.6 }
local CX, CY = 170, 184 -- meio do bicho, na folha de 620 × 350
local CORPO = 226 -- lado da vitrine do bicho

export type Cena = { draw: (t: number) -> (), burst: number, total: number, root: Frame }

local screen: Ui.Screen

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function outBack(x: number): number
	local u = clamp01(x) - 1
	return 1 + 2.4 * u * u * u + 1.4 * u * u
end

local function moldeOf(id: string): Model?
	local f = ReplicatedStorage:FindFirstChild("Moldes")
	local m = f and f:FindFirstChild(id)
	return if m and m:IsA("Model") then m else nil
end

local function shape(parent: Instance, tex: string, color: Color3, z: number): ImageLabel
	return Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Image = tex, ImageColor3 = color, ImageTransparency = 1, ZIndex = z, Parent = parent })
end
local function put(l: GuiObject, x: number, y: number, w: number, h: number, rot: number?)
	l.Position = UDim2.fromOffset(x, y)
	l.Size = UDim2.fromOffset(w, h)
	l.Rotation = rot or 0
end

------------------------------------------------------------------ certidão
type Paper = { frame: Frame, scale: UIScale, lines: { TextLabel }, stamp: Frame, stampScale: UIScale, extra: Frame?, extraScale: UIScale? }

local function stampOf(parent: Instance, text: string, color: Color3, w: number, x: number, y: number, rot: number): (Frame, UIScale)
	local s: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 38), Rotation = rot, BackgroundTransparency = 1, ZIndex = 14, Parent = parent })
	Ui.corner(s, 5)
	Ui.stroke(s, color, 3, 0.08)
	local inner: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -9, 1, -9), BackgroundTransparency = 1, ZIndex = 14, Parent = s })
	Ui.corner(inner, 3)
	Ui.stroke(inner, color, 1, 0.25)
	local t = Ui.label(s, { Position = UDim2.fromOffset(8, 4), Size = UDim2.new(1, -16, 1, -8), Text = text, Font = Ui.Display, TextSize = 23, TextColor3 = color, TextTransparency = 0.06, ZIndex = 15 })
	Ui.fit(t, 23, 11)
	return s, Ui.scaleOf(s)
end

local function certidao(parent: Instance, id: string, rarity: string, first: boolean, ink: Color3): Paper
	local def = Trecos.get(id) :: Trecos.TrecoDef
	local traje = Poderes.get(id)
	local now = Ceu.now()
	local h = Ceu.hour(now)
	local n = 0
	for i, q in Trecos.List do
		if q.id == id then
			n = i
		end
	end
	local me = Players.LocalPlayer
	local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(268, 246), BackgroundColor3 = Color3.fromRGB(253, 246, 224), BorderSizePixel = 0, ZIndex = 10, Parent = parent })
	Ui.stroke(f, C.Ink, 3)
	Ui.gradient(f, Color3.new(1, 1, 1), Color3.fromRGB(240, 226, 192), 70)
	-- moldura dupla de papel timbrado, na cor do bicho
	for i, inset in { 7, 11 } do
		local b: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -inset * 2, 1, -inset * 2), BackgroundTransparency = 1, ZIndex = 11, Parent = f })
		Ui.stroke(b, ink, if i == 1 then 2 else 1, 0.35)
	end
	local seal = shape(f, Formas.get(if traje then traje.forma else "estrela"), ink, 10)
	put(seal, 134, 132, 150, 150, -12)
	seal.ImageTransparency = 0.9
	Ui.label(f, { Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -32, 0, 12), Text = "CARTÓRIO DO QUINTAL DA DONA CHICA", Font = Ui.BodyBold, TextSize = 10, TextColor3 = C.InkSoft, ZIndex = 12 })
	Ui.label(f, { Position = UDim2.fromOffset(16, 25), Size = UDim2.new(1, -32, 0, 24), Text = "CERTIDÃO DE NASCIMENTO", Font = Ui.Display, TextSize = 21, TextColor3 = C.Ink, ZIndex = 12 })
	local lines: { TextLabel } = {}
	local function field(y: number, tall: number, label: string, value: string, size: number, font: Font)
		Ui.label(f, { Position = UDim2.fromOffset(20, y), Size = UDim2.fromOffset(220, 11), Text = label, Font = Ui.BodyBold, TextSize = 9, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12 })
		local v = Ui.label(f, { Position = UDim2.fromOffset(20, y + 9), Size = UDim2.new(1, -40, 0, tall), Text = value, Font = font, TextSize = size, TextColor3 = C.Ink, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 12 })
		Ui.fit(v, size, 10)
		Ui.new("Frame", { Position = UDim2.fromOffset(20, y + 10 + tall), Size = UDim2.new(1, -40, 0, 1), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.65, BorderSizePixel = 0, ZIndex = 12, Parent = f })
		table.insert(lines, v)
	end
	field(51, 25, "NOME", def.name, 23, Ui.Display)
	field(89, 17, "NASCEU", string.format("às %02d:%02d, %s", math.floor(h) % 24, math.floor((h % 1) * 6) * 10, TEMPO[Ceu.weather(now)] or "de céu limpo"), 15, Ui.Hand)
	field(119, 17, "RESPONSÁVEL", if me then me.DisplayName else "quem chocou", 15, Ui.Hand)
	field(149, 30, if traje and traje.poder then "DOM" else "OBSERVAÇÃO DA PARTEIRA", if traje and traje.poder then traje.poder.text else def.blurb, 14, Ui.Hand)
	Ui.label(f, { Position = UDim2.fromOffset(20, 193), Size = UDim2.fromOffset(110, 11), Text = "RENDE", Font = Ui.BodyBold, TextSize = 9, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12 })
	table.insert(lines, Ui.label(f, { Position = UDim2.fromOffset(20, 206), Size = UDim2.fromOffset(110, 24), Text = `+{Formula.short(def.income)}/s`, Font = Ui.Display, TextSize = 23, TextColor3 = C.GrassDeep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 12 }))
	Ui.label(f, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 86), Size = UDim2.fromOffset(110, 10), Text = string.format("registro nº %03d", n), Font = Ui.Body, TextSize = 9, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 12 })
	local rc = (Config.RarityColor :: any)[rarity] or C.Tomato
	local s, ss = stampOf(f, CARIMBO[rarity] or rarity, Ui.darker(rc, 0.72), 122, 186, 211, -9)
	local p: Paper = { frame = f, scale = Ui.scaleOf(f), lines = lines, stamp = s, stampScale = ss }
	if first then
		local e, es = stampOf(f, "PRIMEIRO DA FAMÍLIA", C.TomatoDeep, 156, 58, 250, -5)
		e.BackgroundColor3 = Color3.fromRGB(255, 236, 200)
		e.BackgroundTransparency = 0
		p.extra, p.extraScale = e, es
	end
	return p
end

------------------------------------------------------------------ a cena
function Nascimento.build(parent: Frame, id: string, rarity: string, first: boolean): Cena?
	local def = Trecos.get(id)
	if not def then
		return nil
	end
	local rank = math.clamp(Config.RarityOrder[rarity] or 1, 1, 5)
	local traje = Poderes.get(id)
	local rc: Color3 = (Config.RarityColor :: any)[rarity] or C.Tomato
	local c1 = if traje then traje.cor else rc
	local c2 = if traje then traje.cor2 else Color3.new(1, 1, 1)
	local tex = Formas.get(if traje then traje.forma else "estrela")
	-- a tinta do papel precisa aparecer no creme: escurece cor clara
	local ink = if Ui.luminance(c1) > 0.55 then Ui.darker(c1, 0.55) else c1
	local burst = if rank >= 4 then 1.25 else 0.1

	local root: Frame = Ui.new("Frame", { Name = "Nascimento", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = parent })
	-- palco (lendário e mítico): céu nas cores do bicho, estrelas, a Lua atrás e o quintal recortado
	local palco: CanvasGroup? = nil
	local stars: { ImageLabel } = {}
	local clouds: { ImageLabel } = {}
	local disco: Frame? = nil
	if rank >= 4 then
		local pg: CanvasGroup = Ui.new("CanvasGroup", { Name = "Palco", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 200, 1, 200), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, GroupTransparency = 1, ZIndex = 1, Parent = root })
		local noite = Color3.fromRGB(14, 12, 34)
		Ui.gradient(pg, noite, c1:Lerp(noite, 0.35), 90)
		for i = 1, 26 do
			local st = shape(pg, Formas.get("brilho"), if i % 3 == 0 then c2 else Color3.fromRGB(255, 244, 214), 1)
			local z = 6 + (i * 7) % 13
			st.Position = UDim2.fromScale((i * 0.618) % 1, 0.1 + ((i * 0.381) % 1) * 0.5)
			st.Size = UDim2.fromOffset(z, z)
			stars[i] = st
		end
		-- disco cheio atrás do bicho, com duas voltas de cor (é a Lua do quintal, no tom dele)
		local d: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, CX - 310, 0.47, 2), Size = UDim2.fromOffset(300, 300), BackgroundColor3 = c1:Lerp(noite, 0.45), BorderSizePixel = 0, ZIndex = 2, Parent = pg })
		Ui.round(d)
		local d2: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.86), BackgroundColor3 = c1:Lerp(noite, 0.2), BorderSizePixel = 0, ZIndex = 2, Parent = d })
		Ui.round(d2)
		disco = d
		for i = 1, 4 do
			clouds[i] = shape(pg, Formas.portal.nuvem, c1:Lerp(noite, if i <= 2 then 0.62 else 0.4), 3)
			clouds[i].ImageTransparency = 0
		end
		local chao: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.5, -152), BackgroundColor3 = Color3.fromRGB(29, 23, 21), BorderSizePixel = 0, ZIndex = 4, Parent = pg })
		local mato = shape(chao, Formas.filme.quintal, Color3.new(1, 1, 1), 4)
		mato.AnchorPoint = Vector2.new(0.5, 1)
		mato.ImageTransparency = 0
		mato.Position = UDim2.new(0.5, 0, 0, 40)
		mato.Size = UDim2.new(1, 0, 0, 420)
		mato.ScaleType = Enum.ScaleType.Stretch
		palco = pg
	end
	local sheet: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.47), Size = UDim2.fromOffset(620, 350), BackgroundTransparency = 1, ZIndex = 2, Parent = root })
	local renda: ImageLabel? = if rank >= 5 then shape(sheet, Auras.RENDA, c1, 2) else nil
	local rise: { ImageLabel } = {}
	for i = 1, RISE[rank] do
		rise[i] = shape(sheet, tex, if i % 3 == 0 then c2 else c1, if i % 4 == 0 then 9 else 4)
	end
	-- a aura pintada: uma folha atrás do corpo e outra na frente
	local folhas: { ImageLabel } = {}
	local def2 = if traje and rank >= 2 then Auras.get(traje.aura) else nil
	if def2 then
		for i, img in { def2.t, def2.f } do
			local l = shape(sheet, img, Color3.new(1, 1, 1), if i == 1 then 5 else 7)
			l.ImageRectSize = Vector2.new(Auras.LADO, Auras.LADO)
			folhas[i] = l
		end
	end
	local molde = moldeOf(id)
	local vp = Ui.viewport(sheet, molde, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(CORPO, CORPO), Position = UDim2.fromOffset(CX, CY), ZIndex = 6 }, true)
	local flash: Frame = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = c1:Lerp(Color3.new(1, 1, 1), 0.7), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 30, Parent = root })
	local paper = certidao(sheet, id, rarity, first, ink)
	local total = burst + STAY[rank]

	local function draw(t: number)
		local b = t - burst
		local out = clamp01((t - (total - 0.35)) / 0.35)
		local live = 1 - out
		local pg = palco
		if pg then
			pg.GroupTransparency = 1 - clamp01(t / 0.3) * live
			for i, st in stars do
				st.ImageTransparency = 0.15 + 0.6 * math.abs(math.sin(t * (1.4 + i % 4 * 0.5) + i))
			end
			-- as nuvens cobrem o céu na carga e se abrem no estouro
			local abre = clamp01((b + 0.1) / 0.6)
			abre = abre * abre * (3 - 2 * abre)
			for i, n in clouds do
				local side = if i % 2 == 0 then 1 else -1
				local w = 520 + i * 40
				n.Size = UDim2.fromOffset(w, w * 0.56)
				n.Position = UDim2.new(0.5, side * (150 + i * 26 + abre * 330) + math.sin(t * 0.6 + i) * 10, 0.5, -150 + i * 52)
			end
			if disco then
				local w = 330 * (0.4 + 0.6 * outBack(b / 0.5))
				disco.Visible = b > 0
				disco.Size = UDim2.fromOffset(w, w)
			end
		end
		local charge = clamp01(t / math.max(0.05, burst))
		local up = outBack(b / 0.4)
		if b < 0 then
			-- carregando: silhueta cresce e treme, o desenho dela é engolido
			local j = charge * charge * 7
			local w = CORPO * (0.45 + 0.45 * charge)
			put(vp, CX + math.sin(t * 71) * j, CY + math.cos(t * 83) * j, w, w, math.sin(t * 60) * charge * 5)
			vp.ImageColor3 = c1:Lerp(Color3.new(0.02, 0.01, 0.05), 0.92)
			vp.ImageTransparency = if rank >= 4 then 0 else 1
			for i, l in rise do
				local u = (t * 1.5 + i * 0.618) % 1
				local a = i * 1.9 + u * 2.6
				local r = (1 - u) ^ 1.4 * 330 + 14
				local s = 18 + 30 * (1 - u)
				put(l, CX + math.cos(a) * r, CY + math.sin(a) * r * 0.8, s, s, math.deg(a))
				l.ImageTransparency = 1 - math.min(1, u * 6) * math.min(1, charge * 3)
			end
		else
			local bob = math.abs(math.sin(b * 2.6)) * 7
			put(vp, CX, CY - bob - (1 - clamp01(b / 0.3)) * -30, CORPO * up, CORPO * up, math.sin(b * 1.7) * 2)
			vp.ImageColor3 = Color3.new(1, 1, 1):Lerp(Color3.new(0.03, 0.02, 0.05), 1 - clamp01((b - 0.08) / 0.22))
			vp.ImageTransparency = out
			for i, l in rise do
				-- desenhos dele que se soltam e sobem pelas beiradas
				local u = (b * (0.34 + (i % 5) * 0.05) + i * 0.618) % 1
				local side = if i % 2 == 0 then 1 else -1
				local wide = 96 + (i % 4) * 17 + rank * 4
				local s = (17 + rank * 2 + (i % 4) * 5) * math.min(1, u * 6, (1 - u) * 6)
				put(l, CX + side * wide + math.sin(b * 3 + i) * 9, CY + 104 - u * (210 + rank * 14), s, s, math.sin(b * 3 + i) * 24)
				l.ImageTransparency = if b < 0.12 then 1 else out
			end
		end
		if def2 then
			local quadro = Auras.quadro(def2, t)
			-- nasce rente ao chão e sobe; lendário e mítico são maiores
			local g = if b < 0 then 0 else outBack((b - 0.05) / 0.45)
			local w = CORPO * (1.36 + rank * 0.045) * g
			for _, l in folhas do
				l.ImageRectOffset = quadro
				put(l, CX, CY + CORPO * 0.5 + 24 - w * 0.5, w, w)
				l.ImageTransparency = if b < 0.05 then 1 else out
			end
		end
		if renda then
			local g = outBack((b - 0.1) / 0.6)
			put(renda, CX, CY + 106, 330 * g, 96 * g)
			renda.ImageColor3 = c1:Lerp(c2, 0.5 + 0.5 * math.sin(t * 2.6))
			renda.ImageTransparency = if b < 0.1 then 1 else out
		end
		flash.BackgroundTransparency = if b < 0 or b > 0.4 then 1 else (if rank >= 4 then 0.05 else 0.75 - rank * 0.05) + b / 0.4
		-- a certidão cai, é preenchida e leva as carimbadas
		local e = outBack((b - 0.35) / 0.4)
		local shown = b > 0.35
		paper.frame.Visible = shown
		if shown then
			paper.frame.Position = UDim2.fromOffset(470 + out * 460, 176 - (1 - e) * 300)
			paper.frame.Rotation = 2.5 + (1 - e) * -14 + math.sin(b * 1.3) * 0.5
			for i, l in paper.lines do
				l.MaxVisibleGraphemes = math.floor(math.max(0, b - 0.7 - (i - 1) * 0.12) * 46)
			end
			local k = clamp01((b - 1.35) / 0.14)
			paper.stamp.Visible = k > 0
			paper.stampScale.Scale = 2.4 - 1.4 * k
			if paper.extra and paper.extraScale then
				local q = clamp01((b - 1.65) / 0.14)
				paper.extra.Visible = q > 0
				paper.extraScale.Scale = 2.4 - 1.4 * q
			end
		end
	end
	draw(0)
	return { draw = draw, burst = burst, total = total, root = root }
end

------------------------------------------------------------------ bilhetinho (comum que a pessoa já tem)
local notes = 0
local function note(id: string, rarity: string)
	local def = Trecos.get(id)
	if not def then
		return
	end
	notes += 1
	local y = 128 + (notes - 1) % 3 * 58
	local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 230, 0, y), Size = UDim2.fromOffset(196, 50), BackgroundColor3 = Color3.fromRGB(253, 246, 224), BorderSizePixel = 0, Rotation = 1.5, ZIndex = 5, Parent = screen.root })
	Ui.stroke(f, C.Ink, 2)
	Ui.new("Frame", { Size = UDim2.new(0, 6, 1, 0), BackgroundColor3 = (Config.RarityColor :: any)[rarity] or C.Cream, BorderSizePixel = 0, ZIndex = 6, Parent = f })
	Ui.viewport(f, moldeOf(id), { Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(9, 2), ZIndex = 7 }, true)
	local a = Ui.label(f, { Position = UDim2.fromOffset(58, 5), Size = UDim2.new(1, -64, 0, 22), Text = def.name, Font = Ui.Display, TextSize = 16, TextColor3 = C.Ink, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
	Ui.fit(a, 16, 10)
	Ui.label(f, { Position = UDim2.fromOffset(58, 26), Size = UDim2.new(1, -64, 0, 17), Text = `nasceu mais um  +{Formula.short(def.income)}/s`, Font = Ui.BodyBold, TextSize = 11, TextColor3 = C.GrassDeep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
	Ui.tween(f, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(1, -14, 0, y) })
	task.delay(2.6, function()
		local tw = Ui.tween(f, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(1, 230, 0, y) })
		tw.Completed:Wait()
		f:Destroy()
		notes -= 1
	end)
end
Nascimento._note = note

------------------------------------------------------------------ fila
type Pedido = { id: string, rarity: string, first: boolean }
local queue: { Pedido } = {}
local busy = false

local function play(p: Pedido)
	local cena = Nascimento.build(screen.root, p.id, p.rarity, p.first)
	if not cena then
		return
	end
	local rank = Config.RarityOrder[p.rarity] or 1
	local t, skip = 0, false
	-- um toque na tela pula para o fim (só depois de dar tempo de ver)
	local tap: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = rank >= 3, ZIndex = 40, Parent = cena.root })
	tap.Activated:Connect(function()
		skip = t > cena.burst + 1.2
	end)
	if rank >= 4 then
		Music.duck(cena.total)
		Audio.play("aura_carrega", { volume = 0.7, vary = 0 })
	end
	local boom, s1, s2 = false, false, false
	while t < cena.total do
		t += math.min(Ui.renderStep():Wait(), 1 / 15)
		if skip then
			skip = false
			t = math.max(t, cena.total - 0.35)
		end
		local b = t - cena.burst
		if b >= 0 and not boom then
			boom = true
			if rank >= 4 then
				Audio.play("aura_estoura", { volume = 0.9, vary = 0 })
				Shake.add(0.5)
			end
		end
		if b >= 1.4 and not s1 then
			s1 = true
			Audio.play("carta", { volume = 0.7, vary = 0 })
		end
		if p.first and b >= 1.72 and not s2 then
			s2 = true
			Audio.play("carta", { volume = 0.8, pitch = 0.8, vary = 0 })
		end
		cena.draw(t)
	end
	cena.root:Destroy()
end

function Nascimento.show(id: string, rarity: string, first: boolean)
	if not first and (Config.RarityOrder[rarity] or 1) <= 1 then
		note(id, rarity)
		return
	end
	table.insert(queue, { id = id, rarity = rarity, first = first })
	if busy then
		return
	end
	busy = true
	while #queue > 0 do
		local p = table.remove(queue, 1) :: Pedido
		local ok, err = pcall(play, p)
		if not ok then
			warn(`[Nascimento] {err}`)
		end
	end
	busy = false
end

function Nascimento.init()
	screen = Ui.screen("Nascimento", 60)
end
function Nascimento.root(): Frame
	return screen.root
end

return Nascimento

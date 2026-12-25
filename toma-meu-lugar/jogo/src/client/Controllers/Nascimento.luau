--!strict
-- O momento em que um Treco nasce. TODO nascimento tem cena inteira, e nenhum toque corta nem adianta.
--   comum, raro, épico   o cenário DELE (shared/Cenarios) chega, o ovo dele apronta do jeito dele (Lib/Parto), racha,
--                        PARA, abre; ele entra e só então cai o documento SÓ DELE (Lib/Documento)
--   lendário e mítico    filme: o ovo se mexe no breu e a luz apaga; três batidas de coração mostram a silhueta cada vez
--                        mais perto (a luz muda de cor e engana), silêncio, estouro, a cena abre do jeito dele
--                        (Lib/Abertura), a câmera recua e vem o documento
-- Quem já tem o bicho vê a mesma cena com menos tempo de leitura. Com fila grande ela aperta mais um pouco.
-- Se a pessoa está carregando um ovo, brigando na bacia ou com uma janela aberta, a cena espera por ela.
-- A cena é uma função do tempo (Cena.draw), então dá para fotografar qualquer instante.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Cenarios = require(ReplicatedStorage.Shared.Cenarios)
local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Poderes = require(ReplicatedStorage.Shared.Poderes)
local Suspenses = require(ReplicatedStorage.Shared.Suspenses)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Abertura = require(script.Parent.Parent.Lib.Abertura)
local Documento = require(script.Parent.Parent.Lib.Documento)
local Palco = require(script.Parent.Parent.Lib.Palco)
local Parto = require(script.Parent.Parent.Lib.Parto)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Vitrine = require(script.Parent.Parent.Lib.Vitrine)
local Audio = require(script.Parent.Audio)
local Music = require(script.Parent.Music)
local State = require(script.Parent.State)

local C = Config.Colors
local Nascimento = {}

local TEMPO: { [string]: string } = { limpo = "de céu limpo", vento = "no meio da ventania", chuva = "debaixo de chuva", tempestade = "no meio do temporal" }
local RISE = { 6, 9, 9, 22, 26 } -- desenhos dele que sobem
-- quanto a cena dura depois do estouro: novidade, repetido, repetido com fila grande
local STAY = { { 6, 6.4, 7.2, 9.6, 10.6 }, { 4.3, 4.6, 5.8, 8.6, 9.8 }, { 3.5, 3.7, 4.9, 8.6, 9.8 } }
local CARTA = { 1.35, 1.5, 1.95, 2.35, 2.35 } -- do estouro até o documento: primeiro se olha para ele
local CORPO = 262 -- lado do bicho
local FOLGAS = { 1.6, 1.6, 1.9, 2.5, 2.8 } -- a vitrine é maior que ele: a aura que transborda precisa de espaço
local ABRE = 1.15 -- quanto leva a abertura da cena dos superiores
local BREU = Color3.fromRGB(9, 7, 16)
local BRANCO = Color3.new(1, 1, 1)

-- batidas do coração no escuro. A luz começa de comum e vai subindo: é ela que conta (e engana) a raridade
type Batida = { t: number, cor: string }
local BATIDAS: { [number]: { Batida } } = {
	[4] = { { t = 0.9, cor = "comum" }, { t = 1.85, cor = "epico" }, { t = 2.8, cor = "lendario" } },
	-- no mítico a terceira diz "lendário" e para. Silêncio. Aí o coração dispara
	[5] = { { t = 0.9, cor = "raro" }, { t = 1.85, cor = "epico" }, { t = 2.8, cor = "lendario" }, { t = 4.05, cor = "mitico" }, { t = 4.36, cor = "mitico" }, { t = 4.6, cor = "mitico" }, { t = 4.78, cor = "mitico" } },
}
local ESTOURO = { 0, 0, 0, 3.75, 5.2 } -- depois que a luz do ovo apaga (superiores)
local ALTO = 172 -- altura do ovo

export type Cena = { draw: (t: number) -> (), burst: number, total: number, root: Frame, carta: number, batidas: { number }, abre: string?, engole: number, sons: { Parto.Som }, real: (b: number) -> number, nome: number }

local tela: Ui.Screen -- a cena, de borda a borda do celular

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end
local function suave(x: number): number
	local u = clamp01(x)
	return u * u * (3 - 2 * u)
end
local function outBack(x: number): number
	local u = clamp01(x) - 1
	return 1 + 2.4 * u * u * u + 1.4 * u * u
end

local function shape(parent: Instance, tex: string, color: Color3, z: number): ImageLabel
	return Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Image = tex, ImageColor3 = color, ImageTransparency = 1, ZIndex = z, Parent = parent })
end
local function put(l: GuiObject, x: number, y: number, w: number, h: number, rot: number?)
	l.Position = UDim2.fromOffset(x, y)
	l.Size = UDim2.fromOffset(w, h)
	l.Rotation = rot or 0
end

------------------------------------------------------------------ a cena
local function quadro(parent: Instance, img: string, z: number): ImageLabel
	return Ui.new("ImageLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, Image = img, ScaleType = Enum.ScaleType.Stretch, ZIndex = z, Parent = parent })
end

function Nascimento.build(parent: Frame, id: string, rarity: string, first: boolean, ovoId: string?, curto: boolean?): Cena?
	local def = Trecos.get(id)
	local cen = Cenarios.get(id)
	if not def or not cen then
		return nil
	end
	local rank = math.clamp(Config.RarityOrder[rarity] or 1, 1, 5)
	local superior = rank >= 4
	local FOLGA = FOLGAS[rank]
	local traje = Poderes.get(id)
	local rc: Color3 = (Config.RarityColor :: any)[rarity] or C.Tomato
	local c1 = if traje then traje.cor else rc
	local c2 = if traje then traje.cor2 else BRANCO
	local tex = Formas.get(if traje then traje.forma else "estrela")
	local plano = Parto.plano(id, rank, curto)
	local PRO = if superior then plano.abre else 0 -- o ovo no breu, antes do filme
	local burst = if superior then ESTOURO[rank] else plano.abre
	local jeitoAbre = if superior then (Suspenses.get(id) or { abre = "mare" }).abre else nil
	local freio = if superior then Abertura.dura(jeitoAbre) / ABRE else 1 -- abertura mais longa: o relógio da cena anda devagar só durante ela
	local extra = ABRE * (freio - 1)
	local HN = if freio > 1 then 1.28 else 1 -- nas longas o nome espera a cena abrir, para não tampar quem está chegando
	local carta = burst + CARTA[rank] + extra
	local total = burst + STAY[if first then 1 elseif curto then 3 else 2][rank] + extra
	local lado = plano.lado
	local batidas = BATIDAS[rank] or {}
	local susp = if superior then Suspenses.get(id) else nil

	local root: Frame = Ui.new("Frame", { Name = "Nascimento", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, Parent = parent })
	-- segura o toque, para a pessoa não sair andando às cegas atrás da cena
	local breu: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 80, 1, 80), BackgroundColor3 = BREU, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1, Parent = root })
	local fundo = quadro(root, cen.fundo, 2)
	local frente = quadro(root, cen.frente, 9)
	if lado > 0 then -- espelhado: ele nasce à direita e o documento cai à esquerda
		for _, l in { fundo, frente } do
			l.ImageRectSize = Vector2.new(-Cenarios.W, Cenarios.H)
			l.ImageRectOffset = Vector2.new(Cenarios.W, 0)
		end
	end
	local halo = shape(root, Formas.get("halo"), rc, 3)
	local mole = shape(root, Formas.get("luzmole"), c1, 3)
	local rise: { ImageLabel } = {}
	for i = 1, RISE[rank] do
		rise[i] = shape(root, tex, if i % 3 == 0 then c2 else c1, if i % 4 == 0 then 8 else 5)
	end
	-- o bicho vivo, com a aura saindo da pele e o véu em volta, dentro da mesma vitrine
	local vivo = Vitrine.nova(root, id, { rank = rank, folga = FOLGA, gira = 0.4, props = { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(CORPO, CORPO), ZIndex = 7 } })
	if not vivo then
		root:Destroy()
		return nil
	end
	local vp = vivo.vp
	local ovo = Parto.ovo(root, ovoId or rarity, rarity, c1, 6)
	-- do meio da vitrine até a sola do pé, em fração do lado dela
	local pe = math.clamp(vivo.altura / 2 / (vivo.dist * math.tan(math.rad(15))) * 0.48 + 0.032 / FOLGA, 0.06, 0.4)

	-- só no filme dos superiores
	local barras: { Frame } = {}
	local fala: TextLabel? = nil
	local nome: TextLabel? = nil
	local faixa: TextLabel? = nil
	local nomeS: UIScale? = nil
	local olhos: { { f: Frame, p: CFrame, w: number, h: number } } = {}
	local abertura: Frame? = nil
	local abre: Abertura.Draw? = nil
	if superior then
		for i = 1, 2 do
			barras[i] = Ui.new("Frame", { AnchorPoint = Vector2.new(0, i - 1), Position = UDim2.fromScale(0, i - 1), Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 24, Parent = root })
		end
		fala = Ui.label(root, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -76), Size = UDim2.new(0.8, 0, 0, 40), Text = "", Font = Ui.BodyBold, TextSize = 25, TextColor3 = Color3.fromRGB(250, 240, 216), ZIndex = 26, Parent = root })
		local nm = Ui.label(root, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -84), Size = UDim2.new(0.86, 0, 0, 78), Text = Ui.upper(def.name), Font = Ui.Display, TextSize = 66, TextColor3 = Color3.fromRGB(255, 246, 222), ZIndex = 27 })
		Ui.fit(nm, 66, 24)
		Ui.new("UIStroke", { Color = BREU, Thickness = 5, LineJoinMode = Enum.LineJoinMode.Round, Parent = nm })
		nome, nomeS = nm, Ui.scaleOf(nm)
		local fx = Ui.label(root, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -32), Size = UDim2.new(0.8, 0, 0, 24), Text = if rank >= 5 then "MÍTICO" else "LENDÁRIO", Font = Ui.BodyBold, TextSize = 19, TextColor3 = rc:Lerp(BRANCO, 0.25), ZIndex = 27 })
		Ui.new("UIStroke", { Color = BREU, Thickness = 3, LineJoinMode = Enum.LineJoinMode.Round, Parent = fx })
		faixa = fx
		local ser = vivo.being
		if ser then
			for _, l in ser.olhos do
				local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = c2:Lerp(BRANCO, 0.35), BorderSizePixel = 0, Visible = false, ZIndex = 8, Parent = root })
				Ui.round(f)
				table.insert(olhos, { f = f, p = l.base, w = l.w, h = l.h })
			end
		end
		abertura, abre = Abertura.nova(root, if susp then susp.abre else "mare", c1, c2, 20)
	end
	local flash: Frame = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = c1:Lerp(BRANCO, 0.7), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 30, Parent = root })
	local folha: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(620, 350), BackgroundTransparency = 1, ZIndex = 12, Parent = root })
	local now = Ceu.now()
	local h = Ceu.hour(now)
	local me = Players.LocalPlayer
	local paper = Documento.novo(folha, id, 350, {
		hora = string.format("às %02d:%02d, %s", math.floor(h) % 24, math.floor((h % 1) * 6) * 10, TEMPO[Ceu.weather(now)] or "de céu limpo"),
		dono = if me then me.DisplayName else "quem chocou",
		renda = `+{Formula.short(def.income)}/s`,
		rarity = rarity,
		first = first,
	}, 10)

	-- enquadramento: a pintura cobre a tela inteira e o bicho pisa no lugar que foi pintado para ele.
	-- z = 1 cena normal; z > 1 a câmera chegou perto e pôs o bicho no meio
	local function camera(z: number, meio: number): (number, number, number, number, number)
		local esc = math.max(0.01, folha.AbsoluteSize.X / 620)
		local W, H = root.AbsoluteSize.X / esc, root.AbsoluteSize.Y / esc
		if W < 100 then
			W, H = 1040, 480
		end
		local px = W / 2 + lado * 160 * (1 - meio)
		local py = H * 0.48 + 98 + 34 * meio
		local E, P = 16, Cenarios.PE
		local esq = if lado > 0 then Cenarios.W - P.X else P.X -- pintura que existe à esquerda do pé
		local function cobre(x: number): number
			return math.max((x + E) / esq, (W - x + E) / (Cenarios.W - esq))
		end
		local k = math.max(cobre(W / 2 + lado * 160), (H * 0.48 + 98 + E) / P.Y, (H * 0.52 - 98 + E) / (Cenarios.H - P.Y))
		k = math.max(k * z, cobre(px), (H - py + E) / (Cenarios.H - P.Y))
		return px, py, k, W, H
	end
	local function encaixa(l: ImageLabel, px: number, py: number, k: number)
		l.Position = UDim2.fromOffset(px - (if lado > 0 then Cenarios.W - Cenarios.PE.X else Cenarios.PE.X) * k, py - Cenarios.PE.Y * k)
		l.Size = UDim2.fromOffset(Cenarios.W * k, Cenarios.H * k)
	end

	-- superiores, antes do filme: o ovo sozinho no breu, com a luz que vaza dele. A luz apaga
	local function prologo(t: number)
		local px, py = camera(1.42, 1)
		local p = plano.pose(t)
		for _, g in { fundo, frente, vp } :: { GuiObject } do
			g.Visible = false
		end
		breu.BackgroundColor3 = BREU
		breu.BackgroundTransparency = 1 - clamp01(t / 0.3)
		flash.BackgroundTransparency = 1
		local vivoK = clamp01((t - 0.15) / 0.5)
		if p.brilho == 0 and plano.jeito ~= "lamparina" then
			p.luz = 0.62 * vivoK
		end
		halo.Visible = false
		mole.Visible = true
		mole.ImageTransparency = 1 - 0.62 * math.max(p.luz, p.brilho * 0.8) * (1 + 0.1 * math.sin(t * 5))
		put(mole, px + p.x * ALTO, py - ALTO * 0.55, 620, 560)
		if ovo then
			ovo.raiz.Visible = true
			ovo.passo(p, -1, px, py, ALTO * 1.12 * (1 + p.zoom))
		end
		for _, l in rise do
			l.ImageTransparency = 1
		end
		for _, f in barras do
			f.Size = UDim2.new(1, 0, 0, 34 * clamp01(t / 0.4))
		end
		for _, g in { fala, nome, faixa, abertura } :: { GuiObject } do
			g.Visible = false
		end
		if paper then
			paper.frame.Visible = false
		end
		if p.sombra > 0 then
			vp.Visible = true
			Vitrine.passo(vivo, t, 0)
			vp.ImageColor3 = Color3.new(0, 0, 0)
			vp.ImageTransparency = 0.3
			local q = ALTO * 0.62 * FOLGA
			put(vp, px + (p.x + p.chuta * 0.05) * ALTO, py - ALTO * 0.52, q, q, p.rot + p.chuta * 12)
		end
	end

	local function draw(quando: number)
		if quando < PRO then
			prologo(quando)
			return
		end
		local t = quando - PRO
		vp.Visible = true
		mole.Visible = false
		local b = t - burst
		if b > 0.15 then
			b = if b < 0.15 + ABRE * freio then 0.15 + (b - 0.15) / freio else b - extra
		end
		local sai = clamp01((t - (total - 0.4)) / 0.4)
		local cai = sai * sai
		local noEscuro = superior and b < 0
		local noOvo = not superior and b < 0
		local pose = if noOvo then plano.pose(t) else nil
		-- a câmera segura de perto e recua quando o documento vem
		local perto = 1 - suave((t - (carta - 0.5)) / 0.7)
		local z = if superior then 0.42 else 0.2 + rank * 0.05 + (if pose then pose.zoom else 0.12 * math.exp(-math.max(0, b) * 3))
		local px, py, k, W, H = camera(1 + z * perto, perto)
		-- tremida do estouro, some em meio segundo
		if b >= 0 and b < 0.7 then
			local a = ({ 4, 5, 8, 15, 15 })[rank] * (1 - b / 0.7) ^ 2
			px += math.sin(t * 97) * a
			py += math.cos(t * 83) * a
		end
		local balanco = math.sin(t * 0.55) * 7
		-- como o cenário chega e vai embora: livro de dobradura, painel que corre no trilho, ou mergulho no escuro
		local f1, f2, zoomIn, some = Vector2.zero, Vector2.zero, 1, 0
		if not superior or cai > 0 then
			local arma = if superior then 1 else outBack(t / 0.42)
			local veio = if superior then 1 else outBack((t - 0.12) / 0.42)
			if plano.palco == "trilho" then
				f1 = Vector2.new(-lado * ((1 - arma) + cai) * (W + 90), 0)
				f2 = Vector2.new(lado * ((1 - veio) + cai * 1.2) * (W + 160), 0)
			elseif plano.palco == "mergulho" then
				local e = if superior then 1 else suave(t / 0.55)
				zoomIn = 1 + 0.55 * (1 - e) + 0.35 * cai
				some = math.max(1 - e, sai)
			else
				f1 = Vector2.new(0, -(1 - arma) * (H + 60) - cai * (H + 80))
				f2 = Vector2.new(0, (1 - veio) * H * 0.8 + cai * H)
			end
		end
		encaixa(fundo, px + balanco + f1.X, py + f1.Y, k * zoomIn)
		encaixa(frente, px - balanco * 1.5 + f2.X, py + f2.Y, k * zoomIn * (1.035 + 0.05 * perto))
		fundo.Visible = not noEscuro
		frente.Visible = not noEscuro
		-- a luz do lugar: baixa enquanto é só ovo, cai na pausa, acende quando abre
		local claro = if pose then pose.luz elseif superior then 1 else 1 - 0.6 * math.exp(-b * 9)
		local tinta = Color3.new(claro, claro, claro * (0.92 + 0.08 * claro) + (1 - claro) * 0.06)
		fundo.ImageColor3, frente.ImageColor3 = tinta, tinta
		fundo.ImageTransparency, frente.ImageTransparency = some, some
		breu.BackgroundTransparency = if superior then (if b < 0 then 0 else 1) else 1 - (if plano.palco == "mergulho" then 1 else 0.72) * clamp01(t / 0.25) * (1 - sai)
		if ovo then
			ovo.raiz.Visible = noOvo or (b >= 0 and b < 1.5)
			if ovo.raiz.Visible then
				ovo.passo(pose or plano.pose(plano.abre), b, px, py, ALTO * (1 + 0.3 * perto) * (1 + (if pose then pose.zoom else 0.1)))
			end
		end

		-- coração
		local pulso, quem = 0, 0
		local cor = rc
		if noEscuro then
			for i, q in batidas do
				if t >= q.t then
					local d = t - q.t
					pulso = math.exp(-d * 5) + 0.7 * (if d > 0.17 then math.exp(-(d - 0.17) * 6) else 0)
					quem = i
					cor = (Config.RarityColor :: any)[q.cor] or rc
				end
			end
		end
		halo.Visible = noEscuro and pulso > 0.01
		if noEscuro then
			local w = (300 + 70 * quem) * (1 + 0.25 * pulso)
			put(halo, px, py - 110, w * 1.5, w * 1.35)
			halo.ImageColor3 = cor
			halo.ImageTransparency = 1 - math.min(1, pulso) * 0.95
		end

		-- o bicho
		local tam: number
		local gx, gy, giro = px, py, 0
		if noEscuro then
			-- cada batida, um passo mais perto
			tam = CORPO * FOLGA * (1.02 + 0.2 * math.min(quem, 3) + 0.05 * math.max(0, quem - 3) + 0.05 * pulso)
			vp.ImageColor3 = Color3.new(0, 0, 0)
			vp.ImageTransparency = 1 - math.min(1, pulso * 1.6)
		elseif pose then -- ainda no ovo: no máximo o vulto dele contra a lâmpada
			local alto = ALTO * (1 + 0.3 * perto) * (1 + pose.zoom)
			tam = alto * 0.62 * FOLGA
			vp.ImageColor3 = Color3.new(0, 0, 0)
			vp.ImageTransparency = 1 - 0.7 * pose.sombra
			gx += (pose.x + pose.chuta * 0.05) * alto
			gy += tam * pe - alto * 0.5
			giro = pose.rot + pose.chuta * 12
		else
			local corpo = CORPO * FOLGA * (1 + 0.34 * perto)
			local ent = if superior then nil else Parto.entrada(plano.entrada, b, lado)
			if ent then
				tam = corpo * ent.s
				gx += ent.x * CORPO
				gy -= ent.y * CORPO
				giro = ent.rot
				vp.ImageTransparency = if b < ent.chega then 1 else some
			else
				tam = corpo * math.max(outBack((b + 0.2) / 0.45), 0)
				vp.ImageTransparency = some
			end
			gy -= math.abs(math.sin(b * 2.6)) * 6
			if plano.palco == "trilho" then
				gx -= lado * cai * W
			elseif plano.palco ~= "mergulho" then
				gy += cai * H
			end
			giro += math.sin(b * 1.7) * 1.6
			vp.ImageColor3 = BRANCO
		end
		put(vp, gx, gy - tam * pe, tam, tam, giro)
		-- a aura: no escuro só ameaça; no estouro transborda, depois assenta no tamanho da raridade
		local forca: number
		if noEscuro then
			forca = if quem >= 3 then 0.35 + 0.25 * pulso else 0
		elseif superior then
			forca = 1 + 0.75 * (1 - suave((b - 0.5) / 1.6))
		else
			local chega = Parto.CHEGA[plano.entrada] or 0
			forca = if b < chega + 0.05 then 0 else outBack((b - chega - 0.05) / 0.7)
		end
		Vitrine.passo(vivo, t, forca)

		-- entre uma batida e outra só se vê os olhos dele
		for i, o in olhos do
			local ser = vivo.being
			local f = o.f
			local lig = if noEscuro and quem >= 2 and pulso < 0.35 then 1 else 0
			f.Visible = lig == 1 and ser ~= nil
			if ser and lig == 1 then
				local cam = vivo.cam.CFrame
				local at = cam:PointToObjectSpace((ser.core.CFrame * o.p).Position)
				local e = tam / 2 / (math.max(0.1, -at.Z) * math.tan(math.rad(15)))
				-- pisca devagar, uma vez, depois encara
				local pisca = math.clamp(math.abs(((t * 0.9) % 1) - 0.5) * 9, 0.08, 1)
				local lk = (cam:VectorToObjectSpace((ser.core.CFrame * o.p).LookVector)).Z
				f.Visible = lk > 0.1
				put(f, gx + at.X * e, gy - tam * pe - at.Y * e, o.w * 1.7 * e, o.h * 1.5 * e * pisca)
			end
		end

		-- quadros de impacto: clarão com ele preto, preto com ele aceso, e a cena abre
		flash.BackgroundTransparency = 1
		if superior then
			if b >= 0 and b < 0.07 then
				breu.BackgroundTransparency, breu.BackgroundColor3 = 0, BRANCO
				fundo.Visible, frente.Visible = false, false
				vp.ImageColor3 = Color3.new(0, 0, 0)
			elseif b >= 0.07 and b < 0.15 then
				breu.BackgroundTransparency, breu.BackgroundColor3 = 0, BREU
				fundo.Visible, frente.Visible = false, false
				vp.ImageColor3 = BRANCO
			else
				breu.BackgroundColor3 = BREU
			end
			local ab, fz = abertura, abre
			if ab and fz then
				local u = (b - 0.15) / ABRE
				ab.Visible = u >= 0 and u < 1
				if ab.Visible then
					fz(u, t)
				end
			end
			local faixaH = 34 * clamp01(t / 0.4) * (1 - suave((t - carta) / 0.4))
			for _, f in barras do
				f.Size = UDim2.new(1, 0, 0, faixaH)
			end
			local fl = fala
			if fl then
				fl.Visible = noEscuro
				if noEscuro and susp then
					local n = if t < 1.5 then 1 elseif t < 2.45 then 2 else 3
					local ini = ({ 0.45, 1.5, 2.45 })[n]
					local txt = susp.frases[n] or ""
					fl.Text = txt
					fl.MaxVisibleGraphemes = math.floor((t - ini) * 46)
					local acaba = if n == 3 then 3.55 else ({ 1.42, 2.37 })[n]
					fl.TextTransparency = clamp01((t - acaba) / 0.1)
					fl.Position = UDim2.new(0.5, math.sin(t * 50) * pulso * 2, 1, -76)
				end
			end
			-- apresentação: o nome entra batendo e sai quando o documento vem
			if nome and nomeS and faixa then
				local e = clamp01((b - HN) / 0.16)
				local vai = clamp01((t - (carta - 0.25)) / 0.25)
				nome.Visible = e > 0 and vai < 1
				nomeS.Scale = (2.1 - 1.1 * e) + (if b > HN + 0.16 then 0.05 * math.exp(-(b - HN - 0.16) * 9) * math.sin((b - HN - 0.16) * 50) else 0)
				nome.Position = UDim2.new(0.5, 0, 1, -84 + vai * vai * 190)
				faixa.Visible = b > HN + 0.28 and vai < 1
				faixa.Position = UDim2.new(0.5, (1 - outBack((b - HN - 0.28) / 0.25)) * 300, 1, -32 + vai * vai * 190)
			end
		elseif b >= 0 and b < 0.3 then
			flash.BackgroundTransparency = 0.72 - rank * 0.05 + b
		end

		-- desenhos dele que se soltam e sobem pelas beiradas
		local viva = 1 + 0.34 * perto
		for i, l in rise do
			local u = (b * (0.34 + (i % 5) * 0.05) + i * 0.618) % 1
			local side = if i % 2 == 0 then 1 else -1
			local wide = (96 + (i % 4) * 17 + rank * 4) * viva
			local s = (17 + rank * 2 + (i % 4) * 5) * math.min(1, u * 6, (1 - u) * 6)
			put(l, px + side * wide + math.sin(b * 3 + i) * 9, py - 4 - u * (220 + rank * 14) * viva, s, s, math.sin(b * 3 + i) * 24)
			l.ImageTransparency = if b < 0.45 then 1 else math.max(clamp01(sai * 3), if rank >= 2 then clamp01((b - 1.6) / 1.2) * 0.85 else 0)
		end
		-- o documento dele cai, é preenchido e leva a carimbada
		if paper then
			local d = t - carta
			paper.frame.Visible = d > 0
			if d > 0 then
				local e = outBack(d / 0.4)
				paper.frame.Position = UDim2.fromOffset(310 - lado * (152 + cai * 620), 172 - (1 - e) * 420)
				paper.frame.Rotation = -lado * (2 - (1 - e) * 14 + cai * 30) + math.sin(b * 1.3) * 0.5
				for i, l in paper.linhas do
					l.MaxVisibleGraphemes = math.floor(math.max(0, d - 0.45 - (i - 1) * 0.2) * 46)
				end
				local q = clamp01((d - 1.0) / 0.14)
				paper.selo.Visible = q > 0
				paper.seloScale.Scale = 2.4 - 1.4 * q
				if paper.extra and paper.extraScale then
					local x = clamp01((d - 1.3) / 0.14)
					paper.extra.Visible = x > 0
					paper.extraScale.Scale = 2.4 - 1.4 * x
				end
			end
		end
	end
	draw(0)
	local quando: { number } = {}
	for i, q in batidas do
		quando[i] = PRO + q.t
	end
	return { draw = draw, burst = PRO + burst, total = PRO + total, root = root, carta = PRO + carta, batidas = quando, sons = plano.sons, abre = if superior then (if susp then susp.abre else "mare") else nil, engole = PRO + burst - 0.5, real = function(b: number): number
		return PRO + burst + (if b <= 0.15 then b elseif b < 0.15 + ABRE then 0.15 + (b - 0.15) * freio else b + extra)
	end, nome = HN + 0.08 }
end

------------------------------------------------------------------ fila
type Pedido = { id: string, rarity: string, first: boolean, ovo: string? }
local queue: { Pedido } = {}
local busy = false

local function play(p: Pedido, curto: boolean)
	local cena = Nascimento.build(tela.root, p.id, p.rarity, p.first, p.ovo, curto)
	if not cena then
		return
	end
	local rank = Config.RarityOrder[p.rarity] or 1
	local superior = rank >= 4
	-- segura todos os toques, de ponta a ponta. De propósito não faz nada: nenhum toque corta a cena
	Ui.new("TextButton", { Name = "SeguraToque", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Active = true, Modal = true, ZIndex = 40, Parent = cena.root })
	-- roteiro de som, em ordem
	local fila: { { t: number, f: () -> () } } = {}
	local function em(quando: number, nome: string, volume: number, tom: number?)
		table.insert(fila, { t = quando, f = function()
			Audio.play(nome, { volume = volume, pitch = tom, vary = 0 })
		end })
	end
	for _, q in cena.sons do
		em(q.t, q.n, q.v, q.p)
	end
	Music.duck(cena.total)
	if superior then
		for i, q in cena.batidas do
			em(q, "sus_batida", math.min(0.95, 0.55 + 0.13 * i), 1 + 0.03 * i)
		end
		em(cena.batidas[2] + 0.42, `v_{p.id}1`, 0.3, 0.8) -- ele, longe, no escuro
		em(cena.engole, "sus_engole", 0.75)
		em(cena.burst, "sus_impacto", 0.95)
		em(cena.burst + 0.02, "ov_abre", 0.6)
		em(cena.burst + 0.15, `ab_{cena.abre}`, 0.8)
		em(cena.real(0.8), `v_{p.id}2`, 0.85)
		em(cena.real(cena.nome), "sus_nome", 0.8)
	else
		em(0.02, "livro_abre", 0.55)
		em(cena.burst + 0.1, "nasce_" .. p.rarity, 0.75)
		em(cena.burst + 0.5, `v_{p.id}2`, 0.7)
	end
	em(cena.carta + 0.02, "vira_papel", 0.6)
	em(cena.carta + 1.08, "carta", 0.7)
	if p.first then
		em(cena.carta + 1.38, "carta", 0.8, 0.8)
	end
	em(cena.total - 0.4, "livro_fecha", 0.6)
	table.sort(fila, function(x: { t: number, f: () -> () }, y: { t: number, f: () -> () }): boolean
		return x.t < y.t
	end)
	local vez, t = 1, 0
	while t < cena.total do
		t += math.min(Ui.renderStep():Wait(), 1 / 15)
		while vez <= #fila and fila[vez].t <= t do
			fila[vez].f()
			vez += 1
		end
		cena.draw(t)
	end
	cena.root:Destroy()
end

-- a cena não pode atropelar quem está no meio de outra coisa: correndo com ovo na mão, na briga da bacia, numa janela
function Nascimento.livre(): boolean
	return State.carrying() == nil and not Ui.anyModalOpen() and not Palco.ocupado() and not State.fighting()
end
function Nascimento.esperando(): number
	return #queue
end

function Nascimento.show(id: string, rarity: string, first: boolean, ovoId: string?)
	table.insert(queue, { id = id, rarity = rarity, first = first, ovo = ovoId })
	if busy then
		return
	end
	busy = true
	while #queue > 0 do
		while not Nascimento.livre() do
			task.wait(0.15)
		end
		local muitos = #queue >= 3
		-- com fila, os mais raros por último: a emoção sobe
		if muitos then
			local ordem: { [Pedido]: number } = {}
			for i, q in queue do
				ordem[q] = (Config.RarityOrder[q.rarity] or 1) * 100 + i
			end
			table.sort(queue, function(a: Pedido, b: Pedido): boolean
				return ordem[a] < ordem[b]
			end)
		end
		local p = table.remove(queue, 1) :: Pedido
		Palco.entra("nascimento", { "Nascimento" })
		local ok, err = pcall(play, p, muitos and not p.first)
		if not ok then
			warn(`[Nascimento] {err}`)
			for _, ch in tela.root:GetChildren() do
				if ch.Name == "Nascimento" then
					ch:Destroy()
				end
			end
		end
		Palco.sai("nascimento")
		task.wait(0.12)
	end
	busy = false
end

function Nascimento.init()
	tela = Ui.screen("Nascimento", 60, true)
end
function Nascimento.root(): Frame
	return tela.root
end

return Nascimento

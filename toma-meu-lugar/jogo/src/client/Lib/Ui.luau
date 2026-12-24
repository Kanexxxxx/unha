--!strict
-- Peças de interface do Soco no Ninho. A cara é de PLACA ESMALTADA de rua brasileira
-- (as placas azuis de nome de rua, as vermelhas de aviso, as brancas de número de casa):
-- chapa de cor chapada, borda de ferro mais escura, um filete fino por dentro, brilho de
-- esmalte em cima e letra condensada alta (Oswald). Nada torto, nada de fita, nada de caderno.
-- Botões são placas que afundam um degrau quando tocadas.
--
-- Medidas em pixels de referência (tela de 480 de altura). Um UIScale na raiz ajusta tudo.
-- Ui.setTestHost monta as telas dentro de uma SurfaceGui (fotos tiradas no servidor).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local Ui = {}

local C = Config.Colors
Ui.Colors = C
local OSWALD = "rbxasset://fonts/families/Oswald.json"
local MONTSERRAT = "rbxasset://fonts/families/Montserrat.json"
Ui.Display = Font.new(OSWALD, Enum.FontWeight.Bold) -- letra de placa: números e títulos
Ui.Comic = Font.new(OSWALD, Enum.FontWeight.Bold) -- palavras de impacto
Ui.Body = Font.new(MONTSERRAT, Enum.FontWeight.SemiBold)
Ui.BodyBold = Font.new(MONTSERRAT, Enum.FontWeight.Bold)
Ui.Hand = Font.new(MONTSERRAT, Enum.FontWeight.Medium) -- recados

Ui.FAST = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Ui.SMOOTH = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Ui.BOUNCY = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Ui.SLOW = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local REFERENCE_HEIGHT = 480
local REFERENCE_WIDTH = 900

local testHost: Instance? = nil
function Ui.setTestHost(host: Instance?)
	testHost = host
end
local function guiParent(): Instance
	local host = testHost
	if host then
		return host
	end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local soundHook: ((name: string) -> ())? = nil
function Ui.setSoundHook(fn: (name: string) -> ())
	soundHook = fn
end
local function sfx(name: string)
	local hook = soundHook
	if hook then
		hook(name)
	end
end
Ui.sfx = sfx

function Ui.new(className: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(className)
	local parent: Instance? = nil
	if props then
		for k, v in props do
			if k == "Parent" then
				parent = v
			elseif k == "Font" and typeof(v) == "Font" then
				(inst :: any).FontFace = v
			else
				(inst :: any)[k] = v
			end
		end
	end
	if children then
		for _, ch in children do
			ch.Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

function Ui.corner(parent: Instance, radius: number?): UICorner
	return Ui.new("UICorner", { CornerRadius = UDim.new(0, radius or 14), Parent = parent })
end

function Ui.round(parent: Instance): UICorner
	return Ui.new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = parent })
end

function Ui.stroke(parent: Instance, color: Color3?, thickness: number?, transparency: number?): UIStroke
	return Ui.new("UIStroke", {
		Color = color or C.Ink,
		Thickness = thickness or 3,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = parent,
	})
end

function Ui.textStroke(parent: Instance, color: Color3?, thickness: number?): UIStroke
	return Ui.new("UIStroke", {
		Color = color or C.Ink,
		-- contorno fino: letra de placa não tem borda de desenho animado
		Thickness = math.min(thickness or 1.5, 1.6),
		Transparency = 0.25,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = parent,
	})
end

function Ui.gradient(parent: Instance, a: Color3, b: Color3, rotation: number?): UIGradient
	return Ui.new("UIGradient", { Color = ColorSequence.new(a, b), Rotation = rotation or 90, Parent = parent })
end

function Ui.padding(parent: Instance, px: number, py: number?): UIPadding
	local y = py or px
	return Ui.new("UIPadding", {
		PaddingLeft = UDim.new(0, px),
		PaddingRight = UDim.new(0, px),
		PaddingTop = UDim.new(0, y),
		PaddingBottom = UDim.new(0, y),
		Parent = parent,
	})
end

function Ui.list(parent: Instance, dir: Enum.FillDirection, gap: number, hAlign: Enum.HorizontalAlignment?, vAlign: Enum.VerticalAlignment?): UIListLayout
	return Ui.new("UIListLayout", {
		FillDirection = dir,
		Padding = UDim.new(0, gap),
		HorizontalAlignment = hAlign or Enum.HorizontalAlignment.Center,
		VerticalAlignment = vAlign or Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent,
	})
end

-- a menor letra do jogo inteiro: numa tela de celular, menos que isto ninguém lê
Ui.LETRA = 12
function Ui.label(parent: Instance, props: { [string]: any }): TextLabel
	local base: { [string]: any } = {
		BackgroundTransparency = 1,
		Font = Ui.Body,
		TextColor3 = C.Ink,
		TextSize = 18,
		Text = "",
		RichText = true,
		Parent = parent,
	}
	for k, v in props do
		base[k] = v
	end
	base.TextSize = math.max(base.TextSize, Ui.LETRA)
	return Ui.new("TextLabel", base)
end

function Ui.fit(label: TextLabel | TextButton, max: number, min: number?): TextLabel | TextButton
	label.TextScaled = true
	label.TextWrapped = true
	local c = label:FindFirstChildOfClass("UITextSizeConstraint") or Ui.new("UITextSizeConstraint", { Parent = label })
	c.MaxTextSize = math.max(Ui.LETRA, math.floor(max))
	c.MinTextSize = math.max(Ui.LETRA - 1, math.floor(min or 0))
	return label
end

function Ui.tween(inst: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local t = TweenService:Create(inst, info, goal)
	t:Play()
	return t
end

function Ui.scaleOf(gui: GuiObject): UIScale
	local s = gui:FindFirstChild("PopScale")
	if s and s:IsA("UIScale") then
		return s
	end
	return Ui.new("UIScale", { Name = "PopScale", Scale = 1, Parent = gui })
end

local popping: { [UIScale]: Tween } = {}
function Ui.pop(gui: GuiObject, amount: number?)
	local s = Ui.scaleOf(gui)
	local running = popping[s]
	if running then
		running:Cancel()
	end
	s.Scale = amount or 1.18
	local t = TweenService:Create(s, Ui.BOUNCY, { Scale = 1 })
	popping[s] = t
	t.Completed:Once(function()
		if popping[s] == t then
			popping[s] = nil
		end
	end)
	t:Play()
end

-- balança de leve (adesivo que treme quando algo acontece)
function Ui.wiggle(gui: GuiObject, degrees: number?)
	local base = gui:GetAttribute("BaseRotation")
	if typeof(base) ~= "number" then
		base = gui.Rotation
		gui:SetAttribute("BaseRotation", base)
	end
	local d = degrees or 6
	task.spawn(function()
		for _, k in { 1, -0.8, 0.5, -0.25, 0 } do
			Ui.tween(gui, TweenInfo.new(0.06, Enum.EasingStyle.Sine), { Rotation = (base :: number) + d * k })
			task.wait(0.06)
		end
	end)
end

function Ui.fmt(n: number): string
	local s = tostring(math.floor(n + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
	if out:sub(1, 1) == "." then
		out = out:sub(2)
	end
	return out
end

-- MAIÚSCULA que entende acento (o upper() do Luau deixa "LENDáRIO")
local ACENTO: { [string]: string } = { ["á"] = "Á", ["à"] = "À", ["â"] = "Â", ["ã"] = "Ã", ["é"] = "É", ["ê"] = "Ê", ["í"] = "Í", ["ó"] = "Ó", ["ô"] = "Ô", ["õ"] = "Õ", ["ú"] = "Ú", ["ü"] = "Ü", ["ç"] = "Ç" }
function Ui.upper(text: string): string
	return (string.gsub(string.upper(text), utf8.charpattern, ACENTO))
end

function Ui.clock(seconds: number): string
	local s = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

------------------------------------------------------------------ telas
export type Screen = { gui: GuiBase2d, root: Frame, scale: () -> number, setEnabled: (on: boolean) -> (), enabled: () -> boolean }

function Ui.screen(name: string, order: number, ignoreInset: boolean?): Screen
	local gui: GuiBase2d
	local setEnabled: (on: boolean) -> ()
	local isEnabled: () -> boolean
	if testHost then
		local f: Frame = Ui.new("Frame", { Name = name, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = order, Parent = guiParent() })
		gui = f
		setEnabled = function(on)
			f.Visible = on
		end
		isEnabled = function()
			return f.Visible
		end
	else
		local sg: ScreenGui = Ui.new("ScreenGui", {
			Name = name,
			ResetOnSpawn = false,
			IgnoreGuiInset = ignoreInset == true,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			DisplayOrder = order,
			ClipToDeviceSafeArea = false,
			ScreenInsets = if ignoreInset then Enum.ScreenInsets.None else Enum.ScreenInsets.CoreUISafeInsets,
			Parent = guiParent(),
		})
		gui = sg
		setEnabled = function(on)
			sg.Enabled = on
		end
		isEnabled = function()
			return sg.Enabled
		end
	end
	local root: Frame = Ui.new("Frame", { Name = "Root", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui })
	local uiScale: UIScale = Ui.new("UIScale", { Parent = root })
	local current = 1
	local function refresh()
		local size = gui.AbsoluteSize
		if size.X <= 0 or size.Y <= 0 then
			return
		end
		current = math.clamp(math.min(size.Y / REFERENCE_HEIGHT, size.X / REFERENCE_WIDTH), 0.5, 1.6)
		uiScale.Scale = current
		root.Size = UDim2.fromScale(1 / current, 1 / current)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)
	refresh()
	return {
		gui = gui,
		root = root,
		scale = function()
			return current
		end,
		setEnabled = setEnabled,
		enabled = isEnabled,
	}
end

------------------------------------------------------------------ adesivo
-- Cartão de papel com contorno e sombra dura deslocada. Retorna o papel (onde vai o conteúdo).
export type StickerOptions = {
	size: UDim2,
	position: UDim2?,
	anchor: Vector2?,
	color: Color3?,
	rotation: number?,
	radius: number?,
	shadow: number?,
	stroke: number?,
	name: string?,
	zindex: number?,
}
local function luminance(c: Color3): number
	return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
end
Ui.luminance = luminance

local function darker(c: Color3, k: number): Color3
	local h, sat, v = c:ToHSV()
	return Color3.fromHSV(h, math.min(1, sat * 1.1), v * k)
end
Ui.darker = darker

-- Filete fino por dentro da chapa (o traço que toda placa esmaltada tem a uns milímetros da borda)
function Ui.filet(plate: GuiObject, inset: number?, color: Color3?, radius: number?)
	local i = inset or 4
	local bg = plate.BackgroundColor3
	local f: Frame = Ui.new("Frame", {
		Name = "Filete",
		Position = UDim2.fromOffset(i, i),
		Size = UDim2.new(1, -2 * i, 1, -2 * i),
		BackgroundTransparency = 1,
		ZIndex = plate.ZIndex,
		Parent = plate,
	})
	Ui.corner(f, math.max(2, (radius or 8) - i + 1))
	local fc = color or (if luminance(bg) > 0.62 then C.SkyDeep else C.Cream)
	Ui.stroke(f, fc, 1.5, if luminance(bg) > 0.62 then 0.35 else 0.2)
	return f
end

-- Chapa esmaltada. Retorna a chapa (onde vai o conteúdo). A inclinação pedida é ignorada:
-- placa é aparafusada reta.
function Ui.sticker(parent: Instance, opt: StickerOptions): Frame
	local z = opt.zindex or 1
	local radius = math.min(opt.radius or 8, 9)
	local holder: Frame = Ui.new("Frame", {
		Name = opt.name or "Placa",
		Size = opt.size,
		Position = opt.position or UDim2.new(),
		AnchorPoint = opt.anchor or Vector2.zero,
		BackgroundTransparency = 1,
		ZIndex = z,
		Parent = parent,
	})
	-- sombra curta e macia: a placa está presa numa parede, não flutuando
	local drop = math.clamp((opt.shadow or 5) * 0.5, 2, 4)
	local shadow: Frame = Ui.new("Frame", {
		Name = "Sombra",
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(0, drop),
		BackgroundColor3 = C.Ink,
		BackgroundTransparency = 0.55,
		ZIndex = z,
		Parent = holder,
	})
	Ui.corner(shadow, radius)
	local color = opt.color or C.Cream
	local paper: Frame = Ui.new("Frame", {
		Name = "Papel",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = color,
		ZIndex = z + 1,
		Parent = holder,
	})
	Ui.corner(paper, radius)
	-- borda de ferro: a mesma cor, bem mais escura
	Ui.stroke(paper, darker(color, if luminance(color) > 0.62 then 0.62 else 0.5), math.min(opt.stroke or 2, 2.2))
	-- brilho do esmalte: um pouco mais claro em cima
	Ui.new("UIGradient", {
		-- o gradiente multiplica a cor da chapa: branco em cima (cor pura), um tom abaixo embaixo
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(226, 226, 226)),
		Rotation = 90,
		Parent = paper,
	})
	local tall = opt.size.Y.Scale > 0 or opt.size.Y.Offset >= 34
	if tall then
		Ui.filet(paper, 4, nil, radius)
	end
	return paper
end

-- Antes: pauta de caderno. Agora a chapa é lisa (a função fica para não quebrar quem chama).
function Ui.notebook(_paper: Frame, _spacing: number?) end

-- Antes: fita adesiva. Placa não leva fita.
function Ui.tape(_paper: Instance, _position: UDim2, _rotation: number, _color: Color3?) end

------------------------------------------------------------------ botão
export type Button = {
	root: Frame,
	face: TextButton,
	label: TextLabel,
	setText: (text: string) -> (),
	setEnabled: (on: boolean) -> (),
	setColor: (color: Color3) -> (),
	enabled: () -> boolean,
}

export type ButtonOptions = {
	text: string,
	color: Color3?,
	textColor: Color3?,
	size: UDim2,
	position: UDim2?,
	anchor: Vector2?,
	textSize: number?,
	font: Font?,
	radius: number?,
	depth: number?,
	layoutOrder: number?,
	rotation: number?,
	onClick: (() -> ())?,
	onDown: (() -> ())?,
	sound: string?,
	zindex: number?,
}

function Ui.button(parent: Instance, opt: ButtonOptions): Button
	local color = opt.color or C.Egg
	local depth = math.min(opt.depth or 5, 5)
	local radius = math.min(opt.radius or 8, if (opt.radius or 0) >= 20 then 999 else 9)
	local z = opt.zindex or 1
	local root: Frame = Ui.new("Frame", {
		Name = "Btn_" .. opt.text:gsub("%W", ""),
		Size = opt.size,
		Position = opt.position or UDim2.new(),
		AnchorPoint = opt.anchor or Vector2.zero,
		Rotation = opt.rotation or 0,
		BackgroundColor3 = darker(color, 0.55),
		LayoutOrder = opt.layoutOrder or 0,
		ZIndex = z,
		Parent = parent,
	})
	Ui.corner(root, radius)
	Ui.stroke(root, darker(color, 0.4), 2)
	local face: TextButton = Ui.new("TextButton", {
		Name = "Face",
		Size = UDim2.new(1, 0, 1, -depth),
		BackgroundColor3 = color,
		AutoButtonColor = false,
		Text = "",
		ZIndex = z + 1,
		Parent = root,
	})
	Ui.corner(face, radius)
	-- esmalte: claro em cima, e o filete por dentro quando o botão é grande o bastante
	Ui.new("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(220, 220, 220)),
		Rotation = 90,
		Parent = face,
	})
	if radius < 20 and (opt.size.Y.Offset >= 40 or opt.size.Y.Scale > 0) then
		Ui.filet(face, 4, nil, radius)
	end
	local label = Ui.label(face, {
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.fromOffset(6, 0),
		Text = opt.text,
		Font = opt.font or Ui.Display,
		TextSize = opt.textSize or 24,
		TextColor3 = opt.textColor or C.White,
		ZIndex = z + 2,
	})
	Ui.fit(label, opt.textSize or 24)
	-- "$ 120" vira a moeda do jogo e o número: cifrão solto parecia dinheiro de verdade
	local moeda: Frame? = nil
	local function escreve(text: string)
		local limpo, n = string.gsub(text, "%$ ", "")
		label.Text = limpo
		if n == 0 then
			if moeda then
				moeda.Visible = false
				label.Position, label.Size = UDim2.fromOffset(6, 0), UDim2.new(1, -12, 1, 0)
			end
			return
		end
		local T = opt.textSize or 24
		local lado = math.clamp(math.floor(T * 1.05), 14, 24)
		local m = moeda or Ui.coin(face, lado, { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = z + 2 })
		moeda = m
		m.Visible = true
		local larg = (utf8.len(limpo) or #limpo) * T * 0.47
		-- encostada no número, em qualquer largura; em botão estreito não sai pela beirada
		local x = -larg / 2 - 3
		if opt.size.X.Scale == 0 then
			x = math.max(x, lado / 2 + 6 - opt.size.X.Offset / 2)
		end
		m.Position = UDim2.new(0.5, x, 0.5, 0)
		label.Position, label.Size = UDim2.fromOffset(lado + 8, 0), UDim2.new(1, -lado - 14, 1, 0)
	end
	escreve(opt.text)
	if luminance(color) > 0.62 then
		label.TextColor3 = opt.textColor or C.Ink
	end

	local isEnabled = true
	local pressed = false
	local function setPressed(on: boolean)
		pressed = on
		Ui.tween(face, Ui.FAST, { Position = UDim2.fromOffset(0, if on then depth - 1 else 0) })
	end
	face.MouseButton1Down:Connect(function()
		if isEnabled then
			setPressed(true)
			local cb = opt.onDown
			if cb then
				cb()
			end
		end
	end)
	face.MouseButton1Up:Connect(function()
		if pressed then
			setPressed(false)
		end
	end)
	face.MouseLeave:Connect(function()
		if pressed then
			setPressed(false)
		end
	end)
	face.Activated:Connect(function()
		if not isEnabled then
			return
		end
		sfx(opt.sound or "clique")
		Ui.pop(root, 1.08)
		local cb = opt.onClick
		if cb then
			cb()
		end
	end)

	local current = color
	return {
		root = root,
		face = face,
		label = label,
		setText = escreve,
		setEnabled = function(on: boolean)
			isEnabled = on
			local c = if on then current else Color3.fromRGB(150, 140, 160)
			face.BackgroundColor3 = c
			root.BackgroundColor3 = darker(c, 0.55)
			label.TextTransparency = if on then 0 else 0.35
		end,
		setColor = function(c: Color3)
			current = c
			if isEnabled then
				face.BackgroundColor3 = c
				root.BackgroundColor3 = darker(c, 0.55)
			end
		end,
		enabled = function()
			return isEnabled
		end,
	}
end

------------------------------------------------------------------ ícones desenhados (sem imagem externa)
-- Moeda: disco dourado com borda e um "$" de bolinha
function Ui.coin(parent: Instance, size: number, props: { [string]: any }?): Frame
	local f: Frame = Ui.new("Frame", { Name = "Moeda", Size = UDim2.fromOffset(size, size), BackgroundColor3 = C.Gold, Parent = parent })
	if props then
		for k, v in props do
			(f :: any)[k] = v
		end
	end
	Ui.round(f)
	Ui.stroke(f, C.Ink, math.max(1, size / 26), 0.35)
	Ui.gradient(f, Color3.fromRGB(255, 240, 160), C.EggDeep, 35)
	local inner: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.62, 0.62), BackgroundTransparency = 1, Parent = f })
	Ui.round(inner)
	Ui.stroke(inner, Color3.fromRGB(255, 250, 220), math.max(1, size / 18), 0.2)
	local t = Ui.label(f, { Size = UDim2.fromScale(1, 1), Text = "$", Font = Ui.Display, TextColor3 = C.EggDeep, ZIndex = f.ZIndex + 1 })
	Ui.fit(t, size * 0.7)
	return f
end

-- Punho: luva redonda vermelha (Força)
function Ui.fist(parent: Instance, size: number, color: Color3?, props: { [string]: any }?): Frame
	local f: Frame = Ui.new("Frame", { Name = "Punho", Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent })
	if props then
		for k, v in props do
			(f :: any)[k] = v
		end
	end
	local col = color or C.Tomato
	local ball: Frame = Ui.new("Frame", { Size = UDim2.fromScale(0.86, 0.72), Position = UDim2.fromScale(0.07, 0.02), BackgroundColor3 = col, ZIndex = f.ZIndex, Parent = f })
	Ui.corner(ball, math.floor(size * 0.3))
	Ui.stroke(ball, C.Ink, math.max(1, size / 26), 0.35)
	local cuff: Frame = Ui.new("Frame", { Size = UDim2.fromScale(0.6, 0.26), Position = UDim2.fromScale(0.2, 0.72), BackgroundColor3 = C.Cream, ZIndex = f.ZIndex, Parent = f })
	Ui.corner(cuff, math.floor(size * 0.08))
	Ui.stroke(cuff, C.Ink, math.max(1, size / 26), 0.35)
	local thumb: Frame = Ui.new("Frame", { Size = UDim2.fromScale(0.3, 0.36), Position = UDim2.fromScale(0.0, 0.3), BackgroundColor3 = darker(col, 0.85), ZIndex = f.ZIndex + 1, Parent = f })
	Ui.round(thumb)
	Ui.stroke(thumb, C.Ink, math.max(1, size / 26), 0.35)
	Ui.new("Frame", { Size = UDim2.fromScale(0.28, 0.12), Position = UDim2.fromScale(0.5, 0.12), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.4, ZIndex = f.ZIndex + 1, Parent = ball })
	return f
end

-- Raio: Pique (tênis)
function Ui.bolt(parent: Instance, size: number, color: Color3?, props: { [string]: any }?): Frame
	local f: Frame = Ui.new("Frame", { Name = "Raio", Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Parent = parent })
	if props then
		for k, v in props do
			(f :: any)[k] = v
		end
	end
	local col = color or C.Sky
	for i, spec in { { 0.52, 0.0, 0.22, 0.6, 18 }, { 0.3, 0.42, 0.22, 0.6, 18 } } do
		local seg: Frame = Ui.new("Frame", {
			Position = UDim2.fromScale(spec[1], spec[2]),
			Size = UDim2.fromScale(spec[3], spec[4]),
			Rotation = spec[5],
			BackgroundColor3 = col,
			ZIndex = f.ZIndex + i,
			Parent = f,
		})
		Ui.corner(seg, 3)
		Ui.stroke(seg, C.Ink, math.max(1, size / 26), 0.35)
	end
	return f
end

-- Ovo pequeno (raridade)
function Ui.egg(parent: Instance, size: number, color: Color3, props: { [string]: any }?): Frame
	local f: Frame = Ui.new("Frame", { Name = "Ovo", Size = UDim2.fromOffset(size * 0.8, size), BackgroundColor3 = color, Parent = parent })
	if props then
		for k, v in props do
			(f :: any)[k] = v
		end
	end
	Ui.corner(f, math.floor(size * 0.42))
	Ui.stroke(f, C.Ink, math.max(1, size / 26), 0.35)
	Ui.new("Frame", { Size = UDim2.fromScale(0.22, 0.18), Position = UDim2.fromScale(0.22, 0.18), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.3, ZIndex = f.ZIndex + 1, Parent = f })
	return f
end

------------------------------------------------------------------ janelas
export type Panel = { frame: Frame, body: Frame, title: TextLabel, close: Button? }

local modalLayer: Frame? = nil
local openModal: Panel? = nil
local modalScrim: Frame? = nil
local modalClosed: { [Frame]: () -> () } = {}

function Ui.setModalLayer(layer: Frame)
	modalLayer = layer
	local scrim = Ui.new("TextButton", {
		Name = "Scrim",
		-- passa das bordas: no iPhone deitado a área segura é menor que a tela
		Size = UDim2.new(1, 600, 1, 600),
		Position = UDim2.fromOffset(-300, -300),
		BackgroundColor3 = C.Ink,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 1,
		Parent = layer,
	})
	modalScrim = scrim
	scrim.Activated:Connect(function()
		Ui.closeModal()
	end)
end

-- Janela sem chapa nenhuma: quem abre pinta o próprio fundo (livro, estante, cenário). Só o X é igual em todas.
function Ui.quadro(nome: string, size: Vector2, fecha: UDim2?, onClose: (() -> ())?): Panel
	local layer = modalLayer
	assert(layer, "camada de janelas não criada")
	local holder: Frame = Ui.new("Frame", { Name = "Quadro_" .. nome, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size.X, size.Y), BackgroundTransparency = 1, Visible = false, ZIndex = 5, Parent = layer })
	local body: Frame = Ui.new("Frame", { Name = "Body", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = holder })
	local title = Ui.label(body, { Name = "Titulo", Size = UDim2.fromOffset(10, 10), Text = nome, Visible = false })
	local close = Ui.button(holder, { text = "X", color = C.Tomato, size = UDim2.fromOffset(46, 48), position = fecha or UDim2.new(1, 14, 0, -14), anchor = Vector2.new(1, 0), textSize = 24, radius = 23, depth = 5, sound = "None", zindex = 60, onClick = function()
		Ui.closeModal()
	end })
	if onClose then
		modalClosed[holder] = onClose
	end
	return { frame = holder, body = body, title = title, close = close }
end

-- Folha de caderno arrancada: papel pautado, etiqueta de título colada torta e fita no canto
function Ui.panel(title: string, size: Vector2, accent: Color3?, onClose: (() -> ())?): Panel
	local layer = modalLayer
	assert(layer, "camada de janelas não criada")
	local color = accent or C.Egg
	local holder: Frame = Ui.new("Frame", {
		Name = "Panel_" .. title:gsub("%W", ""),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.53),
		Size = UDim2.fromOffset(size.X, size.Y),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 5,
		Parent = layer,
	})
	-- chapa branca grande com a placa de título aparafusada em cima (como placa de rua)
	Ui.sticker(holder, { size = UDim2.fromScale(1, 1), color = C.Cream, radius = 9, shadow = 8, zindex = 5 })
	local tag = Ui.sticker(holder, {
		size = UDim2.fromOffset(math.min(size.X - 84, 70 + (utf8.len(title) or #title) * 15), 44),
		position = UDim2.fromOffset(16, -20),
		color = color,
		radius = 7,
		shadow = 4,
		zindex = 8,
	})
	local titleLabel = Ui.label(tag, {
		Size = UDim2.new(1, -28, 1, -6),
		Position = UDim2.fromOffset(14, 3),
		Text = title,
		Font = Ui.Display,
		TextSize = 26,
		TextColor3 = if Ui.luminance(color) > 0.62 then C.Ink else C.Cream,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 10,
	})
	Ui.fit(titleLabel, 26)
	local body: Frame = Ui.new("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 38),
		Size = UDim2.new(1, -40, 1, -52),
		ZIndex = 7,
		Parent = holder,
	})
	local panel: Panel = { frame = holder, body = body, title = titleLabel, close = nil }
	local close = Ui.button(holder, {
		text = "X",
		color = C.Tomato,
		size = UDim2.fromOffset(46, 48),
		position = UDim2.new(1, 12, 0, -18),
		anchor = Vector2.new(1, 0),
		textSize = 24,
		radius = 23,
		depth = 5,
		sound = "None",
		zindex = 12,
		onClick = function()
			Ui.closeModal()
		end,
	})
	panel.close = close
	if onClose then
		modalClosed[holder] = onClose
	end
	return panel
end

-- A janela só aparece quando a pintura dela já chegou: nada de moldura vazia com as peças pingando.
-- Quem já foi visto uma vez abre na hora; na primeira, espera no máximo PRONTA segundos.
Ui.PRONTA = 0.9
local prontas: { [string]: boolean } = {}

-- as pinturas que ainda não vieram, dentro de uma peça de tela
local function faltando(raiz: Instance): { Instance }
	local out: { Instance } = {}
	if testHost then
		return out
	end
	for _, d in raiz:GetDescendants() do
		if d:IsA("ImageLabel") or d:IsA("ImageButton") then
			if d.Image ~= "" and not prontas[d.Image] and not d.IsLoaded then
				table.insert(out, d)
			end
		end
	end
	return out
end

-- espera as pinturas (e os modelos das vitrines) de `raiz`, com limite. Devolve logo se nada falta
function Ui.espera(raiz: Instance, limite: number?, junto: { Instance }?)
	local lista = faltando(raiz)
	for _, i in junto or {} do
		table.insert(lista, i)
	end
	if #lista == 0 or testHost then
		return
	end
	local feito = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(lista)
		end)
		for _, i in lista do
			if i:IsA("ImageLabel") or i:IsA("ImageButton") then
				prontas[i.Image] = true
			end
		end
		feito = true
	end)
	local t0 = os.clock()
	while not feito and os.clock() - t0 < (limite or Ui.PRONTA) do
		task.wait()
	end
end

-- traz pinturas de fundo, sem segurar ninguém (a próxima página, as molduras da estante)
function Ui.adianta(ids: { string })
	if testHost then
		return
	end
	local lista: { string } = {}
	for _, id in ids do
		if id ~= "" and not prontas[id] then
			table.insert(lista, id)
		end
	end
	if #lista == 0 then
		return
	end
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(lista :: any)
		end)
		for _, id in lista do
			prontas[id] = true
		end
	end)
end

-- A janela sobe inteira, sem girar: o Roblox não recorta nada dentro de uma peça girada, e era por isso que
-- cartão e aba escapavam da moldura na abertura e no fechamento.
local ENTRA = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local SAI = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local MEIO, BAIXO = Vector2.new(0.5, 0.5), Vector2.new(0.5, 0.4)
function Ui.openModal(panel: Panel)
	local current = openModal
	if current == panel then
		return
	end
	if current then
		Ui.closeModal(true)
	end
	openModal = panel
	sfx("abre")
	local f = panel.frame
	local s = Ui.scaleOf(f)
	local scrim = modalScrim
	if scrim then
		scrim.Visible = true
		Ui.tween(scrim, Ui.SMOOTH, { BackgroundTransparency = 0.45 })
	end
	local function entra()
		f.Visible = true
		f.Rotation = 0
		s.Scale = 0.86
		f.AnchorPoint = BAIXO
		Ui.tween(s, ENTRA, { Scale = 1 })
		Ui.tween(f, ENTRA, { AnchorPoint = MEIO })
	end
	if testHost then
		entra()
		return
	end
	task.spawn(function()
		task.wait() -- quem abre a janela ainda está pondo as coisas dela
		if openModal == panel then
			Ui.espera(f)
		end
		if openModal == panel then
			entra()
		end
	end)
end

function Ui.closeModal(silent: boolean?)
	local current = openModal
	if not current then
		return
	end
	openModal = nil
	if not silent then
		sfx("fecha")
	end
	local f = current.frame
	local s = Ui.scaleOf(f)
	local t = Ui.tween(s, SAI, { Scale = 0.88 })
	Ui.tween(f, SAI, { AnchorPoint = BAIXO })
	t.Completed:Once(function()
		if openModal ~= current then
			f.Visible = false
			f.AnchorPoint = MEIO
		end
	end)
	local scrim = modalScrim
	if scrim then
		-- o escuro sai devagar: de uma vez, o olho vê o mundo lavado por meio segundo
		local ts = Ui.tween(scrim, TweenInfo.new(0.38, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
		ts.Completed:Once(function()
			if not openModal then
				scrim.Visible = false
			end
		end)
	end
	local cb = modalClosed[f]
	if cb then
		cb()
	end
end

-- Lista que só rola quando tem mais coisa embaixo: quase vazia, o dedo não puxa nada e nada volta
function Ui.rola(l: ScrollingFrame): ScrollingFrame
	l.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	local function ve()
		local sobra = l.AbsoluteCanvasSize.Y - l.AbsoluteWindowSize.Y > 6
		l.ScrollingEnabled = sobra
		if not sobra then
			l.CanvasPosition = Vector2.zero
		end
	end
	-- na dúvida, confere de novo: uma lista cheia travada seria pior que uma vazia que balança
	local marcado = false
	local function logo()
		ve()
		if not marcado then
			marcado = true
			task.delay(0.15, function()
				marcado = false
				ve()
			end)
		end
	end
	for _, prop in { "AbsoluteCanvasSize", "AbsoluteWindowSize", "CanvasSize", "Visible" } do
		l:GetPropertyChangedSignal(prop):Connect(logo)
	end
	l.ChildAdded:Connect(logo)
	l.ChildRemoved:Connect(logo)
	l.InputBegan:Connect(ve)
	ve()
	return l
end

function Ui.isOpen(panel: Panel): boolean
	return openModal == panel
end

function Ui.anyModalOpen(): boolean
	return openModal ~= nil
end

-- Mostra um modelo 3D girando dentro de um quadro (loja, álbum, card de nascimento)
function Ui.viewport(parent: Instance, model: Model?, props: { [string]: any }?, spin: boolean?, folga: number?): ViewportFrame
	local vp: ViewportFrame = Ui.new("ViewportFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		LightColor = Color3.fromRGB(255, 244, 226),
		LightDirection = Vector3.new(-1, -1.4, -0.8),
		Ambient = Color3.fromRGB(170, 160, 180),
		Parent = parent,
	})
	if props then
		for k, v in props do
			(vp :: any)[k] = v
		end
	end
	local cam: Camera = Ui.new("Camera", { FieldOfView = 30, Parent = vp })
	vp.CurrentCamera = cam
	if model then
		local m = model:Clone()
		m.Parent = vp
		local cf, size = m:GetBoundingBox()
		local radius = size.Magnitude / 2
		local dist = radius / math.tan(math.rad(15)) * 1.05 * (folga or 1)
		local center = cf.Position
		local function place(angle: number)
			local dir = Vector3.new(math.sin(angle), 0.32, -math.cos(angle)).Unit
			cam.CFrame = CFrame.lookAt(center + dir * dist, center)
		end
		place(0.35)
		if spin then
			task.spawn(function()
				local a = 0.35
				while vp.Parent do
					a += 0.03
					place(a)
					task.wait(1 / 30)
				end
			end)
		end
	end
	return vp
end

-- Sinal de quadro: RenderStepped no jogo; Heartbeat nos testes de foto (rodam no servidor)
function Ui.renderStep(): RBXScriptSignal
	local RunService = game:GetService("RunService")
	return if RunService:IsClient() then RunService.RenderStepped else RunService.Heartbeat
end

function Ui.serverNow(): number
	return Workspace:GetServerTimeNow()
end

return Ui

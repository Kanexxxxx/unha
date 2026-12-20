--!strict
-- Peças de interface da transmissão: cartões de TV com moldura rosa acesa, botões de auditório
-- (balas de goma com degrau que afundam ao toque), plaquinhas "AO VIVO" e lâmpadas de camarim.
--
-- Desenho em pixels de referência (tela de 480 de altura: no celular deitado o texto fica grande).
-- Um UIScale na raiz ajusta tudo de uma vez; posições usam Scale + AnchorPoint.
-- Ui.setTestHost permite montar as telas dentro de uma SurfaceGui (fotos tiradas no servidor).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local Ui = {}

local C = Config.Colors
Ui.Colors = C
Ui.Display = Enum.Font.FredokaOne -- títulos, números grandes: redonda e gorda, lê de longe
Ui.Body = Enum.Font.GothamBold -- textos de interface (Montserrat no Roblox atual)
Ui.BodyBold = Enum.Font.GothamBlack

-- vocabulário de animação: tudo na interface usa estes quatro ritmos
Ui.FAST = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Ui.SMOOTH = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Ui.BOUNCY = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Ui.SLOW = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local REFERENCE_HEIGHT = 480
local REFERENCE_WIDTH = 900

-- onde as telas nascem: PlayerGui no jogo; uma SurfaceGui nas fotos de teste
local testHost: Instance? = nil
function Ui.setTestHost(host: Instance?)
	testHost = host
end
local function guiParent(): Instance
	local host = testHost
	if host then
		return host
	end
	local lp = Players.LocalPlayer
	return lp:WaitForChild("PlayerGui")
end

-- som de clique/hover: o Audio se registra aqui para não haver dependência circular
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
	local inst = Instance.new(className :: any)
	local parent = nil
	if props then
		for key, value in props do
			if key == "Parent" then
				parent = value
			else
				(inst :: any)[key] = value
			end
		end
	end
	if children then
		for _, child in children do
			child.Parent = inst
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

function Ui.corner(parent: Instance, radius: number?): UICorner
	return Ui.new("UICorner", { CornerRadius = UDim.new(0, radius or 12), Parent = parent })
end

function Ui.round(parent: Instance): UICorner
	return Ui.new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = parent })
end

function Ui.stroke(parent: Instance, color: Color3?, thickness: number?, transparency: number?): UIStroke
	return Ui.new("UIStroke", {
		Color = color or C.Brass,
		Thickness = thickness or 2,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

function Ui.textStroke(parent: Instance, color: Color3?, thickness: number?): UIStroke
	return Ui.new("UIStroke", {
		Color = color or C.Ink,
		Thickness = thickness or 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		LineJoinMode = Enum.LineJoinMode.Round,
		Parent = parent,
	})
end

function Ui.gradient(parent: Instance, a: Color3, b: Color3, rotation: number?): UIGradient
	return Ui.new("UIGradient", {
		Color = ColorSequence.new(a, b),
		Rotation = rotation or 90,
		Parent = parent,
	})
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

function Ui.label(parent: Instance, props: { [string]: any }): TextLabel
	local base: { [string]: any } = {
		BackgroundTransparency = 1,
		Font = Ui.Body,
		TextColor3 = C.Cream,
		TextSize = 18,
		Text = "",
		RichText = true,
		Parent = parent,
	}
	for k, v in props do
		base[k] = v
	end
	return Ui.new("TextLabel", base)
end

-- Faz o texto encolher para caber na caixa, sem passar de `max` (tamanho de projeto).
function Ui.fit(label: TextLabel | TextButton, max: number, min: number?): TextLabel | TextButton
	label.TextScaled = true
	label.TextWrapped = true
	local c = label:FindFirstChildOfClass("UITextSizeConstraint") or Ui.new("UITextSizeConstraint", { Parent = label })
	c.MaxTextSize = math.floor(max)
	c.MinTextSize = math.floor(min or 8)
	return label
end

function Ui.tween(inst: Instance, info: TweenInfo, goal: { [string]: any }): Tween
	local t = TweenService:Create(inst, info, goal)
	t:Play()
	return t
end

-- UIScale próprio de cada elemento, para "pulos" sem mexer no Size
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

function Ui.fmt(n: number): string
	local s = tostring(math.floor(n + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
	if out:sub(1, 1) == "." then
		out = out:sub(2)
	end
	return out
end

function Ui.clock(seconds: number): string
	local s = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

function Ui.lerpColor(a: Color3, b: Color3, t: number): Color3
	return a:Lerp(b, t)
end

-- Tela base: ScreenGui + raiz com UIScale atrelado ao tamanho da janela
export type Screen = { gui: GuiBase2d, root: Frame, scale: () -> number, setEnabled: (on: boolean) -> (), enabled: () -> boolean }

function Ui.screen(name: string, order: number, ignoreInset: boolean?): Screen
	local gui: GuiBase2d
	local setEnabled: (on: boolean) -> ()
	local isEnabled: () -> boolean
	if testHost then
		local f: Frame = Ui.new("Frame", {
			Name = name,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = order,
			Parent = guiParent(),
		})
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
	local root: Frame = Ui.new("Frame", {
		Name = "Root",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	})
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

-- Botão de auditório: bala de goma com degrau escuro embaixo; a face afunda ao toque.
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
	font: Enum.Font?,
	radius: number?,
	depth: number?,
	layoutOrder: number?,
	onClick: (() -> ())?,
	sound: string?,
}

local function darker(c: Color3, k: number): Color3
	local h, s, v = c:ToHSV()
	return Color3.fromHSV(h, math.min(1, s * 1.1), v * k)
end
Ui.darker = darker

function Ui.button(parent: Instance, opt: ButtonOptions): Button
	local color = opt.color or C.HotPink
	local depth = opt.depth or 6
	local radius = opt.radius or 16
	local root: Frame = Ui.new("Frame", {
		Name = "Btn_" .. opt.text:gsub("%W", ""),
		Size = opt.size,
		Position = opt.position or UDim2.new(),
		AnchorPoint = opt.anchor or Vector2.zero,
		BackgroundColor3 = darker(color, 0.5),
		LayoutOrder = opt.layoutOrder or 0,
		Parent = parent,
	})
	Ui.corner(root, radius)
	Ui.stroke(root, C.Night, 3)
	local face: TextButton = Ui.new("TextButton", {
		Name = "Face",
		Size = UDim2.new(1, 0, 1, -depth),
		BackgroundColor3 = color,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	})
	Ui.corner(face, radius)
	Ui.gradient(face, Color3.new(1, 1, 1), Color3.fromRGB(222, 210, 232), 90)
	-- brilho de bala na metade de cima
	local gloss: Frame = Ui.new("Frame", {
		Name = "Gloss",
		Size = UDim2.new(1, -14, 0.36, 0),
		Position = UDim2.new(0, 7, 0, 4),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.72,
		Parent = face,
	})
	Ui.corner(gloss, math.max(4, radius - 6))
	local label = Ui.label(face, {
		Size = UDim2.new(1, -14, 1, 0),
		Position = UDim2.fromOffset(7, 0),
		Text = opt.text,
		Font = opt.font or Ui.Display,
		TextSize = opt.textSize or 24,
		TextColor3 = opt.textColor or C.Cream,
		ZIndex = 2,
	})
	Ui.fit(label, opt.textSize or 24)
	Ui.textStroke(label, C.Night, 2.5)

	local isEnabled = true
	local pressed = false
	local function setPressed(on: boolean)
		pressed = on
		Ui.tween(face, Ui.FAST, { Position = UDim2.fromOffset(0, if on then depth - 1 else 0) })
	end
	face.MouseButton1Down:Connect(function()
		if isEnabled then
			setPressed(true)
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
	face.MouseEnter:Connect(function()
		if isEnabled then
			sfx("Hover")
		end
	end)
	face.Activated:Connect(function()
		if not isEnabled then
			return
		end
		sfx(opt.sound or "Click")
		Ui.pop(root, 1.08)
		local cb = opt.onClick
		if cb then
			cb()
		end
	end)

	local current = color
	local btn: Button = {
		root = root,
		face = face,
		label = label,
		setText = function(text: string)
			label.Text = text
		end,
		setEnabled = function(on: boolean)
			isEnabled = on
			local c = if on then current else Color3.fromRGB(118, 106, 132)
			face.BackgroundColor3 = c
			root.BackgroundColor3 = darker(c, 0.5)
			label.TextTransparency = if on then 0 else 0.3
		end,
		setColor = function(c: Color3)
			current = c
			if isEnabled then
				face.BackgroundColor3 = c
				root.BackgroundColor3 = darker(c, 0.5)
			end
		end,
		enabled = function()
			return isEnabled
		end,
	}
	return btn
end

-- Lâmpadas de camarim em volta de um quadro (bolinhas acesas nas bordas).
-- Retorna as lâmpadas para quem quiser fazê-las piscar em sequência.
function Ui.bulbs(frame: GuiObject, color: Color3?, spacing: number?, size: number?): { Frame }
	local out: { Frame } = {}
	local gap = spacing or 26
	local d = size or 7
	-- medidas em pixels de referência: vale o tamanho fixo do quadro (Offset)
	local w, h = frame.Size.X.Offset, frame.Size.Y.Offset
	if w <= 0 or h <= 0 then
		w, h = frame.AbsoluteSize.X, frame.AbsoluteSize.Y
	end
	local function add(x: number, y: number)
		local b: Frame = Ui.new("Frame", {
			Name = "Bulb",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(x, y),
			Size = UDim2.fromOffset(d, d),
			BackgroundColor3 = color or C.Butter,
			ZIndex = (frame.ZIndex or 1) + 1,
			Parent = frame,
		})
		Ui.round(b)
		Ui.stroke(b, Color3.fromRGB(255, 255, 255), 1.5, 0.35)
		table.insert(out, b)
	end
	local nx = math.max(2, math.floor(w / gap))
	for i = 0, nx do
		local x = 10 + (w - 20) * i / nx
		add(x, 0)
		add(x, h)
	end
	local ny = math.max(1, math.floor(h / gap))
	for i = 1, ny - 1 do
		local y = h * i / ny
		add(0, y)
		add(w, y)
	end
	return out
end

-- Pisca as lâmpadas em corrente (uma sim, uma não), enquanto o quadro existir.
function Ui.chase(bulbs: { Frame }, on: Color3, off: Color3, period: number?)
	task.spawn(function()
		local phase = 0
		while #bulbs > 0 and bulbs[1].Parent do
			phase += 1
			for i, b in bulbs do
				b.BackgroundColor3 = if (i + phase) % 2 == 0 then on else off
			end
			task.wait(period or 0.35)
		end
	end)
end

-- Bolinha vermelha + "AO VIVO" (a gravação nunca para)
function Ui.liveTag(parent: Instance, props: { [string]: any }?): Frame
	local tag: Frame = Ui.new("Frame", {
		Name = "AoVivo",
		Size = UDim2.fromOffset(92, 24),
		BackgroundColor3 = C.Danger,
		Parent = parent,
	})
	if props then
		for k, v in props do
			(tag :: any)[k] = v
		end
	end
	Ui.round(tag)
	Ui.stroke(tag, C.Night, 2.5)
	local dot: Frame = Ui.new("Frame", {
		Name = "Dot",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(9, 9),
		BackgroundColor3 = C.Cream,
		Parent = tag,
	})
	Ui.round(dot)
	Ui.fit(Ui.label(tag, {
		Position = UDim2.fromOffset(21, 3),
		Size = UDim2.new(1, -28, 1, -6),
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Ui.BodyBold,
		TextSize = 13,
		Text = "AO VIVO",
		TextColor3 = C.Cream,
	}), 13)
	task.spawn(function()
		while tag.Parent do
			dot.BackgroundTransparency = if dot.BackgroundTransparency < 0.5 then 0.85 else 0
			task.wait(0.55)
		end
	end)
	return tag
end

-- Cartão de TV: fundo de veludo escuro, moldura rosa acesa e filete creme por dentro
export type Panel = { frame: Frame, body: Frame, title: TextLabel, close: Button? }

function Ui.plaque(parent: Instance, size: UDim2, props: { [string]: any }?): Frame
	local f: Frame = Ui.new("Frame", {
		Size = size,
		BackgroundColor3 = C.Velvet,
		BackgroundTransparency = 0.04,
		Parent = parent,
	})
	if props then
		for k, v in props do
			(f :: any)[k] = v
		end
	end
	Ui.corner(f, 16)
	Ui.stroke(f, C.HotPink, 3)
	Ui.gradient(f, Color3.fromRGB(255, 255, 255), Color3.fromRGB(96, 80, 120), 90)
	local inner: Frame = Ui.new("Frame", {
		Name = "Inner",
		Size = UDim2.new(1, -10, 1, -10),
		Position = UDim2.fromOffset(5, 5),
		BackgroundTransparency = 1,
		ZIndex = 0,
		Parent = f,
	})
	Ui.corner(inner, 12)
	Ui.stroke(inner, C.Cream, 1, 0.8)
	return f
end
Ui.card = Ui.plaque

local modalLayer: Frame? = nil
local openModal: Panel? = nil
local modalScrim: Frame? = nil
local modalClosed: { [Frame]: () -> () } = {}

function Ui.setModalLayer(layer: Frame)
	modalLayer = layer
	local scrim: Frame = Ui.new("TextButton", {
		Name = "Scrim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.Night,
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Visible = false,
		ZIndex = 1,
		Parent = layer,
	})
	modalScrim = scrim
	;(scrim :: any).Activated:Connect(function()
		Ui.closeModal()
	end)
end

-- Janela: cartão de TV com lâmpadas de camarim e uma plaquinha de título torta "colada" no topo
function Ui.panel(title: string, size: Vector2, accent: Color3?, onClose: (() -> ())?): Panel
	local layer = modalLayer
	assert(layer, "camada de janelas não criada")
	local color = accent or C.HotPink
	local frame = Ui.plaque(layer, UDim2.fromOffset(size.X, size.Y), {
		Name = "Panel_" .. title:gsub("%W", ""),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.54),
		Visible = false,
		ZIndex = 5,
	})
	local st = frame:FindFirstChildOfClass("UIStroke")
	if st then
		st.Color = color
	end
	local lamps = Ui.bulbs(frame, C.Butter, 30, 7)
	for _, b in lamps do
		b.ZIndex = 6
	end
	Ui.chase(lamps, C.Butter, Color3.fromRGB(150, 110, 70), 0.45)
	local ribbon: Frame = Ui.new("Frame", {
		Name = "Ribbon",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(22, 2),
		Size = UDim2.fromOffset(math.min(size.X - 110, 40 + #title * 17), 44),
		Rotation = -2.5,
		BackgroundColor3 = color,
		ZIndex = 7,
		Parent = frame,
	})
	Ui.corner(ribbon, 12)
	Ui.stroke(ribbon, C.Night, 3)
	Ui.gradient(ribbon, Color3.new(1, 1, 1), Color3.fromRGB(220, 205, 230), 90)
	local titleLabel = Ui.label(ribbon, {
		Size = UDim2.fromScale(1, 1),
		Text = title,
		Font = Ui.Display,
		TextSize = 28,
		ZIndex = 8,
	})
	Ui.textStroke(titleLabel, C.Night, 3)
	local body: Frame = Ui.new("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 34),
		Size = UDim2.new(1, -40, 1, -50),
		ZIndex = 6,
		Parent = frame,
	})
	local panel: Panel = { frame = frame, body = body, title = titleLabel, close = nil }
	local close = Ui.button(frame, {
		text = "X",
		color = C.Danger,
		size = UDim2.fromOffset(46, 46),
		position = UDim2.new(1, 14, 0, -16),
		anchor = Vector2.new(1, 0),
		textSize = 24,
		radius = 23,
		depth = 5,
		sound = "Close",
		onClick = function()
			Ui.closeModal()
		end,
	})
	close.root.ZIndex = 9
	panel.close = close
	if onClose then
		modalClosed[frame] = onClose
	end
	return panel
end

function Ui.openModal(panel: Panel)
	local current = openModal
	if current == panel then
		return
	end
	if current then
		Ui.closeModal(true)
	end
	openModal = panel
	sfx("Open")
	local f = panel.frame
	f.Visible = true
	local s = Ui.scaleOf(f)
	s.Scale = 0.6
	Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
	f.Position = UDim2.fromScale(0.5, 0.6)
	Ui.tween(f, Ui.SMOOTH, { Position = UDim2.fromScale(0.5, 0.52) })
	local scrim = modalScrim
	if scrim then
		scrim.Visible = true
		Ui.tween(scrim, Ui.SMOOTH, { BackgroundTransparency = 0.45 })
	end
end

function Ui.closeModal(silent: boolean?)
	local current = openModal
	if not current then
		return
	end
	openModal = nil
	if not silent then
		sfx("Close")
	end
	local f = current.frame
	local s = Ui.scaleOf(f)
	local t = Ui.tween(s, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.7 })
	t.Completed:Once(function()
		if openModal ~= current then
			f.Visible = false
		end
	end)
	local scrim = modalScrim
	if scrim and not silent then
		local ts = Ui.tween(scrim, Ui.FAST, { BackgroundTransparency = 1 })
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

function Ui.isOpen(panel: Panel): boolean
	return openModal == panel
end

function Ui.anyModalOpen(): boolean
	return openModal ~= nil
end

-- ícone de Aplauso: ficha dourada com brilho de quatro pontas (sem imagem externa)
function Ui.spark(parent: Instance, size: number, props: { [string]: any }?): Frame
	local holder: Frame = Ui.new("Frame", {
		Name = "Spark",
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	if props then
		for k, v in props do
			(holder :: any)[k] = v
		end
	end
	local coin: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.86, 0.86),
		BackgroundColor3 = C.Gold,
		Parent = holder,
	})
	Ui.round(coin)
	Ui.stroke(coin, C.Night, math.max(1.5, size / 14))
	Ui.gradient(coin, Color3.fromRGB(255, 240, 180), C.AmberDeep, 30)
	local ring: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.7, 0.7),
		BackgroundTransparency = 1,
		Parent = coin,
	})
	Ui.round(ring)
	Ui.stroke(ring, Color3.fromRGB(255, 246, 210), math.max(1, size / 22), 0.2)
	-- brilho de quatro pontas: raios que somem nas pontas, um par grande e um pequeno girado
	for k, rot in { 0, 90, 45, 135 } do
		local long = if k <= 2 then 0.78 else 0.42
		local ray: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.16, long),
			Rotation = rot,
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = coin,
		})
		Ui.round(ray)
		local g = Ui.gradient(ray, Color3.new(1, 1, 1), Color3.new(1, 1, 1), 90)
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 0.9),
		})
	end
	return holder
end

-- cores de uma sequência para mostrar rastros como amostra
function Ui.swatch(parent: Instance, a: Color3, b: Color3, size: UDim2): Frame
	local f: Frame = Ui.new("Frame", {
		Size = size,
		BackgroundColor3 = Color3.new(1, 1, 1),
		ClipsDescendants = true,
		Parent = parent,
	})
	Ui.corner(f, 10)
	Ui.stroke(f, C.Night, 2)
	Ui.gradient(f, a, b, 0)
	return f
end

function Ui.serverNow(): number
	return Workspace:GetServerTimeNow()
end

return Ui

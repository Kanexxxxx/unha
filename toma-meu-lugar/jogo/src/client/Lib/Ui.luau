--!strict
-- Peças de interface do observatório: placas de tinta escura com moldura de latão, botões com "degrau"
-- que afundam ao toque, e uma escala única que acompanha o tamanho da tela (celular primeiro).
--
-- Desenho em pixels de referência (tela de 620 de altura). Um UIScale na raiz ajusta tudo
-- de uma vez; posições usam Scale + AnchorPoint, então nada sai da tela no celular pequeno.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local Ui = {}

local C = Config.Colors
Ui.Colors = C
Ui.Display = Enum.Font.LuckiestGuy -- títulos, números grandes
Ui.Body = Enum.Font.Sarpanch -- textos de interface
Ui.BodyBold = Enum.Font.Sarpanch

-- vocabulário de animação: tudo na interface usa estes quatro ritmos
Ui.FAST = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Ui.SMOOTH = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
Ui.BOUNCY = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
Ui.SLOW = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)

local REFERENCE_HEIGHT = 620
local REFERENCE_WIDTH = 1100

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui") :: PlayerGui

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
export type Screen = { gui: ScreenGui, root: Frame, scale: () -> number }

function Ui.screen(name: string, order: number, ignoreInset: boolean?): Screen
	local gui: ScreenGui = Ui.new("ScreenGui", {
		Name = name,
		ResetOnSpawn = false,
		IgnoreGuiInset = ignoreInset == true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = order,
		ScreenInsets = if ignoreInset then Enum.ScreenInsets.None else Enum.ScreenInsets.CoreUISafeInsets,
		Parent = playerGui,
	})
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
	return { gui = gui, root = root, scale = function()
		return current
	end }
end

-- Botão com degrau: a face afunda 4 px ao toque. Cor escura embaixo dá o volume.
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
	return Color3.fromHSV(h, math.min(1, s * 1.05), v * k)
end
Ui.darker = darker

function Ui.button(parent: Instance, opt: ButtonOptions): Button
	local color = opt.color or C.Amber
	local depth = opt.depth or 5
	local radius = opt.radius or 14
	local root: Frame = Ui.new("Frame", {
		Name = "Btn_" .. opt.text:gsub("%W", ""),
		Size = opt.size,
		Position = opt.position or UDim2.new(),
		AnchorPoint = opt.anchor or Vector2.zero,
		BackgroundColor3 = darker(color, 0.55),
		LayoutOrder = opt.layoutOrder or 0,
		Parent = parent,
	})
	Ui.corner(root, radius)
	Ui.stroke(root, C.Ink, 2.5)
	local face: TextButton = Ui.new("TextButton", {
		Name = "Face",
		Size = UDim2.new(1, 0, 1, -depth),
		BackgroundColor3 = color,
		AutoButtonColor = false,
		Text = "",
		Parent = root,
	})
	Ui.corner(face, radius)
	local shine = Ui.gradient(face, Color3.new(1, 1, 1), Color3.fromRGB(200, 200, 200), 90)
	shine.Transparency = NumberSequence.new(0)
	-- brilho de vidro na metade de cima
	local gloss: Frame = Ui.new("Frame", {
		Name = "Gloss",
		Size = UDim2.new(1, -10, 0.42, 0),
		Position = UDim2.new(0, 5, 0, 3),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.78,
		Parent = face,
	})
	Ui.corner(gloss, radius - 4)
	local label = Ui.label(face, {
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.fromOffset(6, 0),
		Text = opt.text,
		Font = opt.font or Ui.Display,
		TextSize = opt.textSize or 24,
		TextColor3 = opt.textColor or C.Cream,
		TextWrapped = true,
		ZIndex = 2,
	})
	Ui.textStroke(label, darker(color, 0.4), 2)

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
			local c = if on then current else Color3.fromRGB(120, 116, 112)
			face.BackgroundColor3 = c
			root.BackgroundColor3 = darker(c, 0.55)
			label.TextTransparency = if on then 0 else 0.25
		end,
		setColor = function(c: Color3)
			current = c
			if isEnabled then
				face.BackgroundColor3 = c
				root.BackgroundColor3 = darker(c, 0.55)
			end
			local st = label:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = darker(c, 0.4)
			end
		end,
		enabled = function()
			return isEnabled
		end,
	}
	return btn
end

-- Placa: fundo de tinta, moldura de latão dupla, faixa de título que "sai" da borda
export type Panel = { frame: Frame, body: Frame, title: TextLabel, close: Button? }

function Ui.plaque(parent: Instance, size: UDim2, props: { [string]: any }?): Frame
	local f: Frame = Ui.new("Frame", {
		Size = size,
		BackgroundColor3 = C.Ink,
		BackgroundTransparency = 0.08,
		Parent = parent,
	})
	if props then
		for k, v in props do
			(f :: any)[k] = v
		end
	end
	Ui.corner(f, 16)
	Ui.stroke(f, C.Brass, 3)
	Ui.gradient(f, Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 170, 185), 90)
	-- filete interno creme: dá o ar de instrumento antigo
	local inner: Frame = Ui.new("Frame", {
		Name = "Inner",
		Size = UDim2.new(1, -10, 1, -10),
		Position = UDim2.fromOffset(5, 5),
		BackgroundTransparency = 1,
		ZIndex = 0,
		Parent = f,
	})
	Ui.corner(inner, 12)
	Ui.stroke(inner, C.Cream, 1, 0.75)
	return f
end

local modalLayer: Frame? = nil
local openModal: Panel? = nil
local modalScrim: Frame? = nil
local modalClosed: { [Frame]: () -> () } = {}

function Ui.setModalLayer(layer: Frame)
	modalLayer = layer
	local scrim: Frame = Ui.new("TextButton", {
		Name = "Scrim",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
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

function Ui.panel(title: string, size: Vector2, accent: Color3?, onClose: (() -> ())?): Panel
	local layer = modalLayer
	assert(layer, "camada de janelas não criada")
	local color = accent or C.Amber
	local frame = Ui.plaque(layer, UDim2.fromOffset(size.X, size.Y), {
		Name = "Panel_" .. title:gsub("%W", ""),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Visible = false,
		ZIndex = 5,
	})
	local ribbon: Frame = Ui.new("Frame", {
		Name = "Ribbon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(math.min(size.X - 60, 330), 46),
		BackgroundColor3 = color,
		ZIndex = 7,
		Parent = frame,
	})
	Ui.corner(ribbon, 12)
	Ui.stroke(ribbon, C.Ink, 3)
	Ui.gradient(ribbon, Color3.new(1, 1, 1), Color3.fromRGB(210, 200, 190), 90)
	local titleLabel = Ui.label(ribbon, {
		Size = UDim2.fromScale(1, 1),
		Text = title,
		Font = Ui.Display,
		TextSize = 28,
		ZIndex = 8,
	})
	Ui.textStroke(titleLabel, darker(color, 0.35), 2.5)
	local body: Frame = Ui.new("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(18, 34),
		Size = UDim2.new(1, -36, 1, -50),
		ZIndex = 6,
		Parent = frame,
	})
	local panel: Panel = { frame = frame, body = body, title = titleLabel, close = nil }
	local close = Ui.button(frame, {
		text = "X",
		color = C.Danger,
		size = UDim2.fromOffset(44, 46),
		position = UDim2.new(1, 12, 0, -14),
		anchor = Vector2.new(1, 0),
		textSize = 24,
		radius = 12,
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

-- ícone de faísca: losango âmbar com brilho (sem imagem externa)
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
	local gem: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.68, 0.68),
		Rotation = 45,
		BackgroundColor3 = C.Amber,
		Parent = holder,
	})
	Ui.corner(gem, math.max(2, size // 8))
	Ui.stroke(gem, C.Ink, 2)
	Ui.gradient(gem, Color3.fromRGB(255, 236, 170), C.AmberDeep, 0)
	local glint: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.38, 0.38),
		Size = UDim2.fromScale(0.22, 0.22),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.15,
		Parent = gem,
	})
	Ui.round(glint)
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
	Ui.stroke(f, C.Ink, 2)
	Ui.gradient(f, a, b, 0)
	return f
end

function Ui.serverNow(): number
	return Workspace:GetServerTimeNow()
end

return Ui

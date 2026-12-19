--!strict
-- O coração do jogo para quem caiu: você vira Eco, a câmera voa até uma armadilha,
-- quem está na mira ganha contorno vermelho, e o botão ATIVAR derruba. Se a queda for sua,
-- o servidor te devolve à pista no lugar da vítima.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Shake = require(script.Parent.Parent.Lib.Shake)
local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)
local World = require(script.Parent.World)

local C = Ui.Colors

local EcoPanel = {}

local screen: Ui.Screen
local active = false
local index = 1
local localCooldownUntil = 0 -- espera de cada Eco (o servidor confere a mesma regra)
local lastHauntSent = ""
local hauntDirty = false
local hauntAt = 0

-- câmera
local camCurrent: CFrame? = nil
local camTarget: CFrame? = nil
local swayT = 0

-- peças da tela
local card: Frame
local trapName: TextLabel
local trapHint: TextLabel
local aimChip: Frame
local aimText: TextLabel
local dotsRow: Frame
local dots: { Frame } = {}
local fireRoot: Frame
local fireFace: TextButton
local fireLabel: TextLabel
local fireSub: TextLabel
local fireCover: Frame
local fireRing: UIStroke
local header: TextLabel
local nudge: TextLabel

-- mundo
local zonePart: Part? = nil
local zoneBox: SelectionBox? = nil
local highlights: { [Model]: Highlight } = {}
local tint: ColorCorrectionEffect? = nil
local zoneCounts: { [string]: number } = {}

local function current(): World.TrapInfo?
	local list = World.traps()
	if #list == 0 then
		return nil
	end
	index = ((index - 1) % #list) + 1
	return list[index]
end

local function readyAt(info: World.TrapInfo): number
	local r = info.model:GetAttribute("ReadyAt")
	return if typeof(r) == "number" then r else 0
end

-- ===================== tela =====================
local function build()
	screen = Ui.screen("Observatorio_Eco", 6)
	screen.gui.Enabled = false

	header = Ui.label(screen.root, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 140),
		Size = UDim2.fromOffset(520, 28),
		Font = Ui.Body,
		TextSize = 19,
		TextColor3 = C.Eco,
		Text = "Derrube alguém com a armadilha e <b>TOME O LUGAR</b> dele",
	})
	Ui.textStroke(header, C.Ink, 2)

	card = Ui.plaque(screen.root, UDim2.fromOffset(380, 104), {
		Name = "TrapCard",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -14),
	})
	local cardStroke = card:FindFirstChildOfClass("UIStroke")
	if cardStroke then
		cardStroke.Color = C.Eco
	end
	trapName = Ui.label(card, {
		Position = UDim2.fromOffset(16, 8),
		Size = UDim2.new(1, -130, 0, 36),
		Font = Ui.Display,
		TextSize = 32,
		TextColor3 = C.Eco,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "…",
	})
	Ui.textStroke(trapName, C.Ink, 2.5)
	trapHint = Ui.label(card, {
		Position = UDim2.fromOffset(16, 44),
		Size = UDim2.new(1, -32, 0, 36),
		TextSize = 16,
		TextColor3 = C.Cream,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "",
	})
	aimChip = Ui.new("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(108, 28),
		BackgroundColor3 = C.StoneDark,
		Parent = card,
	})
	Ui.round(aimChip)
	Ui.stroke(aimChip, C.Ink, 2)
	aimText = Ui.label(aimChip, {
		Size = UDim2.fromScale(1, 1),
		Font = Ui.Display,
		TextSize = 16,
		Text = "NINGUÉM",
	})
	dotsRow = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.fromOffset(200, 14),
		BackgroundTransparency = 1,
		Parent = card,
	})
	Ui.list(dotsRow, Enum.FillDirection.Horizontal, 8)

	Ui.button(screen.root, {
		text = "◀",
		color = C.TealDeep,
		size = UDim2.fromOffset(66, 74),
		anchor = Vector2.new(1, 1),
		position = UDim2.new(0.5, -200, 1, -28),
		textSize = 30,
		onClick = function()
			EcoPanel.step(-1)
		end,
	})
	Ui.button(screen.root, {
		text = "▶",
		color = C.TealDeep,
		size = UDim2.fromOffset(66, 74),
		anchor = Vector2.new(0, 1),
		position = UDim2.new(0.5, 200, 1, -28),
		textSize = 30,
		onClick = function()
			EcoPanel.step(1)
		end,
	})
	-- seta piscando para onde tem gente quando a armadilha atual está vazia
	nudge = Ui.label(screen.root, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -124),
		Size = UDim2.fromOffset(380, 26),
		Font = Ui.Display,
		TextSize = 20,
		TextColor3 = C.Amber,
		Text = "",
	})
	Ui.textStroke(nudge, C.Ink, 2)

	-- botão redondo de disparo
	fireRoot = Ui.new("Frame", {
		Name = "Fire",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -26, 1, -24),
		Size = UDim2.fromOffset(158, 164),
		BackgroundColor3 = Ui.darker(C.Danger, 0.5),
		Parent = screen.root,
	})
	Ui.round(fireRoot)
	fireRing = Ui.stroke(fireRoot, C.Ink, 4)
	local faceHolder: CanvasGroup = Ui.new("CanvasGroup", {
		Name = "FaceHolder",
		Size = UDim2.new(1, 0, 1, -8),
		BackgroundTransparency = 1,
		Parent = fireRoot,
	})
	Ui.round(faceHolder)
	fireFace = Ui.new("TextButton", {
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.Danger,
		AutoButtonColor = false,
		Text = "",
		Parent = faceHolder,
	})
	Ui.round(fireFace)
	Ui.gradient(fireFace, Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 170, 170), 90)
	local gloss: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.new(0.7, 0, 0.36, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.75,
		Parent = fireFace,
	})
	Ui.round(gloss)
	-- cobertura escura que desce enquanto recarrega
	fireCover = Ui.new("Frame", {
		Name = "Cover",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = C.Ink,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = faceHolder,
	})
	fireLabel = Ui.label(faceHolder, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.46),
		Size = UDim2.fromScale(0.9, 0.3),
		Font = Ui.Display,
		TextSize = 34,
		Text = "ATIVAR",
		ZIndex = 3,
	})
	Ui.textStroke(fireLabel, Ui.darker(C.Danger, 0.35), 3)
	fireSub = Ui.label(faceHolder, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.64),
		Size = UDim2.fromScale(0.8, 0.14),
		Font = Ui.Body,
		TextSize = 15,
		Text = "",
		ZIndex = 3,
	})
	Ui.textStroke(fireSub, C.Ink, 1.5)

	fireFace.Activated:Connect(function()
		EcoPanel.fire()
	end)
	fireFace.MouseButton1Down:Connect(function()
		Ui.tween(faceHolder, Ui.FAST, { Position = UDim2.fromOffset(0, 6) })
	end)
	fireFace.MouseButton1Up:Connect(function()
		Ui.tween(faceHolder, Ui.FAST, { Position = UDim2.fromOffset(0, 0) })
	end)
	fireFace.MouseLeave:Connect(function()
		Ui.tween(faceHolder, Ui.FAST, { Position = UDim2.fromOffset(0, 0) })
	end)
end

local function rebuildDots()
	for _, d in dots do
		d:Destroy()
	end
	dots = {}
	for i, info in World.traps() do
		local d: Frame = Ui.new("Frame", {
			Name = info.id,
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = C.StoneDark,
			LayoutOrder = i,
			Parent = dotsRow,
		})
		Ui.round(d)
		Ui.stroke(d, C.Ink, 1.5)
		dots[i] = d
	end
end

-- ===================== mundo: zona e contornos =====================
local function ensureZone(info: World.TrapInfo)
	local part = zonePart
	if not part then
		local p: Part = Ui.new("Part", {
			Name = "MiraDoEco",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Transparency = 1,
			Parent = Workspace.CurrentCamera,
		})
		local box: SelectionBox = Ui.new("SelectionBox", {
			Adornee = p,
			Color3 = C.Eco,
			SurfaceColor3 = C.Eco,
			LineThickness = 0.18,
			SurfaceTransparency = 0.92,
			Transparency = 0.15,
			Parent = p,
		})
		zonePart = p
		zoneBox = box
		part = p
	end
	if part then
		part.Size = info.size
		part.CFrame = CFrame.new(info.center)
	end
end

local function clearHighlights()
	for body, h in highlights do
		h:Destroy()
		highlights[body] = nil
	end
end

local function updateAim()
	local info = current()
	local inZone: { [Model]: boolean } = {}
	local counts: { [string]: number } = {}
	for _, t in World.traps() do
		counts[t.id] = 0
	end
	for _, body in World.runnerBodies() do
		local root = World.rootOf(body)
		if root then
			for _, t in World.traps() do
				if World.inZone(t, root.Position) then
					counts[t.id] += 1
					if info and t.id == info.id then
						inZone[body] = true
					end
				end
			end
		end
	end
	zoneCounts = counts
	for body in inZone do
		if not highlights[body] then
			highlights[body] = Ui.new("Highlight", {
				Adornee = body,
				FillColor = C.Danger,
				FillTransparency = 0.7,
				OutlineColor = Color3.new(1, 1, 1),
				OutlineTransparency = 0,
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
				Parent = body,
			})
		end
	end
	for body, h in highlights do
		if not inZone[body] then
			h:Destroy()
			highlights[body] = nil
		end
	end

	if not info then
		return
	end
	local n = counts[info.id] or 0
	if n > 0 then
		aimText.Text = if n == 1 then "1 NA MIRA" else `{n} NA MIRA`
		aimChip.BackgroundColor3 = C.Danger
		if zoneBox then
			zoneBox.Color3 = C.Danger
			zoneBox.SurfaceColor3 = C.Danger
		end
	else
		aimText.Text = "NINGUÉM"
		aimChip.BackgroundColor3 = C.StoneDark
		if zoneBox then
			zoneBox.Color3 = C.Eco
			zoneBox.SurfaceColor3 = C.Eco
		end
	end
	for i, t in World.traps() do
		local d = dots[i]
		if d then
			local busy = (counts[t.id] or 0) > 0
			d.BackgroundColor3 = if t.id == info.id then C.Eco elseif busy then C.Danger else C.StoneDark
			d.Size = if t.id == info.id then UDim2.fromOffset(16, 16) else UDim2.fromOffset(12, 12)
		end
	end
	-- se a sua armadilha está vazia, aponte para a mais cheia
	nudge.Text = ""
	if n == 0 then
		local best, bestN = 0, 0
		for i, t in World.traps() do
			local c = counts[t.id] or 0
			if c > bestN then
				best, bestN = i, c
			end
		end
		if best > 0 then
			local list = World.traps()
			local forward = (best - index) % #list
			local back = (index - best) % #list
			local arrow = if forward <= back then "▶" else "◀"
			local label = list[best].name
			nudge.Text = if arrow == "▶" then `{label} tem gente {arrow}` else `{arrow} {label} tem gente`
		end
	end
end

-- ===================== câmera =====================
local function setCameraTarget(info: World.TrapInfo)
	camTarget = CFrame.lookAt(info.camPos, info.camLook)
end

local function cameraStep(dt: number)
	if not active then
		return
	end
	local cam = Workspace.CurrentCamera
	local target = camTarget
	if not cam or not target then
		return
	end
	if cam.CameraType ~= Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	local cur = camCurrent or cam.CFrame
	cur = cur:Lerp(target, 1 - math.exp(-dt * 4.2))
	camCurrent = cur
	swayT += dt
	-- respiração leve: parece um olho flutuando, não uma câmera de segurança
	local sway = CFrame.Angles(math.sin(swayT * 0.7) * 0.012, math.sin(swayT * 0.5) * 0.018, 0)
	cam.CFrame = cur * sway
end

-- ===================== troca de armadilha =====================
local function selectTrap(newIndex: number, silent: boolean?)
	local list = World.traps()
	if #list == 0 then
		return
	end
	index = ((newIndex - 1) % #list) + 1
	local info = list[index]
	trapName.Text = info.name
	trapHint.Text = info.hint
	setCameraTarget(info)
	ensureZone(info)
	Ui.pop(card, 1.06)
	Ui.pop(trapName, 1.15)
	if not silent then
		Audio.play("Open", 0.35, 1.3)
	end
	hauntDirty = true
	updateAim()
end

function EcoPanel.step(delta: number)
	if not active then
		return
	end
	selectTrap(index + delta)
end

function EcoPanel.fire()
	if not active then
		return
	end
	local info = current()
	if not info then
		return
	end
	local serverNow = Workspace:GetServerTimeNow()
	if serverNow < readyAt(info) or os.clock() < localCooldownUntil then
		Audio.play("Click", 0.3, 0.6)
		Ui.pop(fireRoot, 0.92)
		return
	end
	if State.round() ~= "running" then
		Hud.toast("As armadilhas só funcionam durante a corrida.", C.Eco)
		return
	end
	localCooldownUntil = os.clock() + Config.Trap.EcoCooldownSeconds
	Net.event("Activate"):FireServer(info.id)
	Ui.pop(fireRoot, 1.15)
	Shake.add(0.15)
	Audio.play("Click", 0.6, 0.8)
end

local function refreshFire()
	local info = current()
	if not info then
		return
	end
	local serverNow = Workspace:GetServerTimeNow()
	local waitTrap = readyAt(info) - serverNow
	local waitMe = localCooldownUntil - os.clock()
	local wait = math.max(waitTrap, waitMe, 0)
	if State.round() ~= "running" then
		fireLabel.Text = "ESPERE"
		fireSub.Text = "a corrida vai começar"
		fireCover.Size = UDim2.fromScale(1, 1)
		fireRing.Color = C.Ink
		return
	end
	if wait > 0.05 then
		local total = if waitTrap >= waitMe then Config.Trap.CooldownSeconds + Config.Trap.TelegraphSeconds else Config.Trap.EcoCooldownSeconds
		fireCover.Size = UDim2.fromScale(1, math.clamp(wait / total, 0, 1))
		fireLabel.Text = string.format("%.1f", wait)
		fireSub.Text = "recarregando"
		fireRing.Color = C.Ink
	else
		fireCover.Size = UDim2.fromScale(1, 0)
		fireLabel.Text = "ATIVAR"
		local n = zoneCounts[info.id] or 0
		fireSub.Text = if n > 0 then "AGORA!" else "pronta"
		-- anel pulsando quando há alguém na mira
		local pulse = (math.sin(os.clock() * 10) + 1) / 2
		fireRing.Color = if n > 0 then C.Ink:Lerp(C.Cream, pulse) else C.Ink
	end
end

-- ===================== entrar / sair =====================
local function pickBestTrap(): number
	updateAim()
	local best, bestN = 1, -1
	for i, t in World.traps() do
		local n = zoneCounts[t.id] or 0
		if n > bestN then
			best, bestN = i, n
		end
	end
	return best
end

local function bindKeys()
	ContextActionService:BindAction("EcoPrev", function(_, st)
		if st == Enum.UserInputState.Begin then
			EcoPanel.step(-1)
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.Q, Enum.KeyCode.Left, Enum.KeyCode.ButtonL1)
	ContextActionService:BindAction("EcoNext", function(_, st)
		if st == Enum.UserInputState.Begin then
			EcoPanel.step(1)
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.E, Enum.KeyCode.Right, Enum.KeyCode.ButtonR1)
	ContextActionService:BindAction("EcoFire", function(_, st)
		if st == Enum.UserInputState.Begin then
			EcoPanel.fire()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.Space, Enum.KeyCode.F, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonA)
end

local function unbindKeys()
	ContextActionService:UnbindAction("EcoPrev")
	ContextActionService:UnbindAction("EcoNext")
	ContextActionService:UnbindAction("EcoFire")
end

local function enter()
	if active then
		return
	end
	active = true
	screen.gui.Enabled = true
	Hud.setSideVisible(false)
	pcall(function()
		GuiService.TouchControlsEnabled = false
	end)
	rebuildDots()
	local cam = Workspace.CurrentCamera
	camCurrent = if cam then cam.CFrame else nil
	selectTrap(pickBestTrap(), true)
	bindKeys()
	-- visão de fantasma: mundo levemente esverdeado e menos saturado
	local cc = tint
	if not cc then
		cc = Ui.new("ColorCorrectionEffect", { Name = "VisaoDeEco", Parent = Workspace.CurrentCamera })
		tint = cc
	end
	if cc then
		cc.Enabled = true
		cc.TintColor = Color3.new(1, 1, 1)
		cc.Saturation = 0
		TweenService:Create(cc, TweenInfo.new(0.8), {
			TintColor = Color3.fromRGB(205, 255, 248),
			Saturation = -0.25,
			Contrast = 0.08,
		}):Play()
	end
	-- some de leve e volta: transição de "virar Eco"
	Hud.flash(C.Eco, 0.7)
	local s = Ui.scaleOf(card)
	s.Scale = 0.3
	Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
	local fs = Ui.scaleOf(fireRoot)
	fs.Scale = 0
	task.delay(0.15, function()
		Ui.tween(fs, Ui.BOUNCY, { Scale = 1 })
	end)
end

local function leave()
	if not active then
		return
	end
	active = false
	screen.gui.Enabled = false
	Hud.setSideVisible(true)
	pcall(function()
		GuiService.TouchControlsEnabled = true
	end)
	unbindKeys()
	clearHighlights()
	local part = zonePart
	if part then
		part:Destroy()
		zonePart = nil
		zoneBox = nil
	end
	local cc = tint
	if cc then
		local t = TweenService:Create(cc, TweenInfo.new(0.5), { TintColor = Color3.new(1, 1, 1), Saturation = 0, Contrast = 0 })
		t.Completed:Once(function()
			if not active then
				cc.Enabled = false
			end
		end)
		t:Play()
	end
	if lastHauntSent ~= "" then
		lastHauntSent = ""
		Net.event("Haunt"):FireServer("")
	end
	camTarget = nil
	camCurrent = nil
	local cam = Workspace.CurrentCamera
	local _, hum, root = State.character()
	if cam then
		-- câmera atrás do boneco antes de devolver o controle (senão ela herda o olhar de cima da armadilha)
		if root then
			cam.CFrame = CFrame.lookAt(root.Position - root.CFrame.LookVector * 12 + Vector3.yAxis * 5, root.Position)
		end
		cam.CameraType = Enum.CameraType.Custom
		if hum then
			cam.CameraSubject = hum
		end
	end
end

function EcoPanel.isActive(): boolean
	return active
end

function EcoPanel.init()
	build()
	State.RoleChanged:connect(function(role)
		if role == "eco" then
			enter()
		else
			leave()
		end
	end)
	-- personagem novo (respawn) enquanto Eco: a câmera continua nossa
	game:GetService("Players").LocalPlayer.CharacterAdded:Connect(function()
		if active then
			task.wait()
			camCurrent = nil
		end
	end)
end

function EcoPanel.start()
	RunService:BindToRenderStep("EcoCamera", Enum.RenderPriority.Camera.Value + 1, cameraStep)
	if State.role() == "eco" then
		enter()
	end
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		if not active then
			return
		end
		refreshFire()
		acc += dt
		if acc >= 0.1 then
			acc = 0
			updateAim()
		end
		-- avisa o servidor para onde você está olhando (vira o fantasma que todos veem)
		if hauntDirty and os.clock() - hauntAt > 0.3 then
			local info = current()
			if info and info.id ~= lastHauntSent then
				lastHauntSent = info.id
				hauntAt = os.clock()
				Net.event("Haunt"):FireServer(info.id)
			end
			hauntDirty = false
		end
	end)
	-- quando a armadilha dispara, a tela do Eco treme junto
	for _, info in World.traps() do
		info.model:GetAttributeChangedSignal("ReadyAt"):Connect(function()
			local cur = current()
			if active and cur and cur.id == info.id then
				Ui.pop(fireRoot, 1.1)
			end
		end)
	end
end

-- efeito do próprio Eco quando acerta alguém (chamado pelo Fx)
function EcoPanel.onHitInView(pos: Vector3)
	if not active then
		return
	end
	local info = current()
	if info and World.inZone(info, pos) then
		Shake.add(0.35)
		Shake.kick(4)
	end
end

return EcoPanel

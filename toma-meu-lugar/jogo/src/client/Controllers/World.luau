--!strict
-- Peças que giram no estúdio (ventiladores, roleta) e o "fantasma" de cada Eco: uma TVzinha flutuante
-- sobre a armadilha que ele está vigiando (todo corredor vê quem está de olho nele).
-- Também guarda o registro das armadilhas para o painel do Eco e os efeitos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Ui = require(script.Parent.Parent.Lib.Ui)

local C = Config.Colors

local World = {}

export type TrapInfo = {
	id: string,
	model: Model,
	name: string,
	hint: string,
	camPos: Vector3,
	camLook: Vector3,
	center: Vector3,
	size: Vector3,
	order: number,
}

local trapList: { TrapInfo } = {}
local trapById: { [string]: TrapInfo } = {}

type Spinner = { model: Model, base: CFrame, angles: Vector3, speed: Vector3? }
local spinners: { [Model]: Spinner } = {}

local function vec(v: any, fallback: Vector3): Vector3
	return if typeof(v) == "Vector3" then v else fallback
end

local function str(v: any, fallback: string): string
	return if typeof(v) == "string" then v else fallback
end

function World.traps(): { TrapInfo }
	return trapList
end

function World.trap(id: string): TrapInfo?
	return trapById[id]
end

function World.inZone(info: TrapInfo, pos: Vector3): boolean
	local d = pos - info.center
	local h = info.size / 2
	return math.abs(d.X) <= h.X and math.abs(d.Z) <= h.Z and d.Y >= -h.Y - 2 and d.Y <= h.Y + 6
end

-- todos os corpos que estão correndo agora (jogadores e bots), para mira e destaque
function World.runnerBodies(): { Model }
	local list = {}
	local Players = game:GetService("Players")
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("Role") == "runner" and p.Character then
			table.insert(list, p.Character)
		end
	end
	local bots = Workspace:FindFirstChild("Bots")
	if bots then
		for _, m in bots:GetChildren() do
			if m:IsA("Model") and not m:GetAttribute("Finished") then
				table.insert(list, m)
			end
		end
	end
	return list
end

function World.rootOf(body: Model): BasePart?
	local r = body:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end

-- ===================== giros =====================
local function trackSpinner(inst: Instance)
	if not inst:IsA("Model") or spinners[inst] then
		return
	end
	if inst:GetAttribute("Spin") == nil then
		return
	end
	spinners[inst] = { model = inst, base = inst:GetPivot(), angles = Vector3.zero }
	inst.AncestryChanged:Connect(function()
		if not inst:IsDescendantOf(Workspace) then
			spinners[inst] = nil
		end
	end)
end

local function stepSpinners(dt: number)
	for model, s in spinners do
		local spin = model:GetAttribute("Spin")
		if typeof(spin) ~= "Vector3" then
			continue
		end
		-- suaviza mudanças de velocidade (turbina acelerando antes do vento)
		local current = s.speed or spin
		local blended = current:Lerp(spin, math.min(1, dt * 3))
		s.speed = blended
		s.angles += blended * dt
		local a = s.angles
		model:PivotTo(s.base * CFrame.Angles(math.rad(a.X % 360), math.rad(a.Y % 360), math.rad(a.Z % 360)))
	end
end

-- ===================== fantasmas dos Ecos =====================
type Orb = { gui: BillboardGui, orb: Frame, label: TextLabel, glow: Frame }
local orbs: { [string]: Orb } = {}

local function makeOrb(info: TrapInfo): Orb
	local anchor: Part = Ui.new("Part", {
		Name = "Fantasma_" .. info.id,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.one,
		CFrame = CFrame.new(info.center + Vector3.new(0, info.size.Y / 2 + 9, 0)),
		Parent = Workspace.CurrentCamera,
	})
	local gui: BillboardGui = Ui.new("BillboardGui", {
		Size = UDim2.fromOffset(220, 120),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 420,
		Enabled = false,
		Adornee = anchor,
		Parent = anchor,
	})
	local glow: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 34),
		Size = UDim2.fromOffset(64, 64),
		BackgroundColor3 = C.Eco,
		BackgroundTransparency = 0.7,
		Parent = gui,
	})
	Ui.round(glow)
	-- TVzinha de tubo (parente do TELÃO): caixa na cor do Eco, tela escura com dois olhos acesos
	local orb: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.55),
		Size = UDim2.fromOffset(44, 34),
		BackgroundColor3 = C.Eco,
		Parent = glow,
	})
	Ui.corner(orb, 9)
	Ui.stroke(orb, C.Ink, 2.5)
	Ui.gradient(orb, Color3.new(1, 1, 1), Color3.fromRGB(160, 160, 170), 90)
	for i = -1, 1, 2 do
		local ant: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, i * 6, 0, 1),
			Size = UDim2.fromOffset(3, 13),
			Rotation = i * 28,
			BackgroundColor3 = C.Ink,
			Parent = orb,
		})
		Ui.round(ant)
	end
	local tube: Frame = Ui.new("Frame", {
		Position = UDim2.fromOffset(5, 5),
		Size = UDim2.new(1, -10, 1, -10),
		BackgroundColor3 = C.Ink,
		Parent = orb,
	})
	Ui.corner(tube, 6)
	-- dois olhos acesos: ele está olhando para você
	for i = -1, 1, 2 do
		local eye: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, i * 7, 0.5, 0),
			Size = UDim2.fromOffset(7, 10),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Parent = tube,
		})
		Ui.round(eye)
	end
	local label = Ui.label(gui, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 70),
		Size = UDim2.new(1, 0, 0, 40),
		Font = Ui.Display,
		TextSize = 20,
		TextColor3 = C.Eco,
		TextWrapped = true,
		Text = "",
	})
	Ui.textStroke(label, C.Ink, 2)
	-- respiração contínua
	TweenService:Create(glow, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Size = UDim2.fromOffset(80, 80),
		BackgroundTransparency = 0.85,
	}):Play()
	TweenService:Create(gui, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		StudsOffset = Vector3.new(0, 1.5, 0),
	}):Play()
	return { gui = gui, orb = orb, label = label, glow = glow }
end

local function refreshOrb(info: TrapInfo)
	local o = orbs[info.id]
	if not o then
		return
	end
	local names = str(info.model:GetAttribute("Haunt"), "")
	local color = info.model:GetAttribute("HauntColor")
	local c: Color3 = if typeof(color) == "Color3" then color else C.Eco
	local was = o.gui.Enabled
	o.gui.Enabled = names ~= ""
	o.label.Text = names
	o.label.TextColor3 = c
	o.orb.BackgroundColor3 = c
	o.glow.BackgroundColor3 = c
	if names ~= "" and not was then
		Ui.pop(o.glow, 1.6)
	end
end

local function registerTrap(model: Instance)
	if not model:IsA("Model") then
		return
	end
	local id = model:GetAttribute("TrapId")
	if typeof(id) ~= "string" or trapById[id] then
		return
	end
	local info: TrapInfo = {
		id = id,
		model = model,
		name = str(model:GetAttribute("DisplayName"), id),
		hint = str(model:GetAttribute("Hint"), ""),
		camPos = vec(model:GetAttribute("CamPos"), model:GetPivot().Position + Vector3.new(0, 30, -30)),
		camLook = vec(model:GetAttribute("CamLook"), model:GetPivot().Position),
		center = vec(model:GetAttribute("ZoneCenter"), model:GetPivot().Position),
		size = vec(model:GetAttribute("ZoneSize"), Vector3.new(16, 8, 16)),
		order = 0,
	}
	trapById[id] = info
	table.insert(trapList, info)
	-- ordem do percurso: quem vem primeiro na pista aparece primeiro no painel
	table.sort(trapList, function(a: TrapInfo, b: TrapInfo)
		return a.center.Z < b.center.Z
	end)
	for i, t in trapList do
		t.order = i
	end
	orbs[id] = makeOrb(info)
	model:GetAttributeChangedSignal("Haunt"):Connect(function()
		refreshOrb(info)
	end)
	model:GetAttributeChangedSignal("HauntColor"):Connect(function()
		refreshOrb(info)
	end)
	refreshOrb(info)
end

function World.init()
	local course = Workspace:WaitForChild("Course", 30)
	if not course then
		warn("[World] percurso não apareceu")
		return
	end
	for _, d in course:GetDescendants() do
		trackSpinner(d)
	end
	course.DescendantAdded:Connect(function(d)
		task.defer(trackSpinner, d)
	end)
	local traps = course:WaitForChild("Traps", 10)
	if traps then
		for _, m in traps:GetChildren() do
			registerTrap(m)
		end
		traps.ChildAdded:Connect(function(m)
			task.defer(registerTrap, m)
		end)
	end
end

function World.start()
	RunService.RenderStepped:Connect(stepSpinners)
end

return World

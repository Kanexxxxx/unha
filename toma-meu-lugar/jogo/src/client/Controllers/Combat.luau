--!strict
-- Controles do jogador: soco, pegar/soltar e o corpo mole quando leva soco.
--   Celular: botão SOCO e botão PEGAR/ROUBAR/SOLTAR (aparece só quando faz sentido)
--   Computador: clique ou F para socar, E para pegar/soltar
-- O soco mira sozinho em quem estiver mais perto na sua frente (vira o corpo para ele), mas quem
-- decide se acertou é o servidor.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Mira = require(script.Parent.Parent.Lib.Mira)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Animate = require(script.Parent.Animate)
local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)

local P = Config.Punch
local localPlayer = Players.LocalPlayer

local Combat = {}
-- quem liga estes dois é o Controllers/Chefe (ele usa o Fx, que usa este aqui)
Combat.alvosDoChefe = nil :: (() -> { BasePart })?
Combat.tregua = nil :: ((Vector3, Vector3) -> boolean)?
-- e estes dois, o Controllers/Marcos
Combat.alvosDoOsso = nil :: (() -> { BasePart })? -- costelas que tocam
Combat.desvia = nil :: (() -> boolean)? -- subindo no pau de sebo o soco vira puxada
Combat.socou = nil :: ((BasePart) -> ())? -- na gruta o soco acende a parede

local lastPunch = 0
local combo = 0
local lastHit = 0
local ragdollUntil = 0
local petTarget: Model? = nil
local lastPet = 0

------------------------------------------------------------------ mira
local function candidates(soGente: boolean?): { BasePart }
	local out: { BasePart } = if Combat.alvosDoChefe then Combat.alvosDoChefe() else {}
	local _, _, eu = State.character()
	for _, p in Players:GetPlayers() do
		if p ~= localPlayer and p.Character and not (eu and Combat.tregua and Combat.tregua(eu.Position, p.Character:GetPivot().Position)) then
			local r = p.Character:FindFirstChild("HumanoidRootPart")
			if r and r:IsA("BasePart") and not p.Character:GetAttribute("Ragdolled") then
				table.insert(out, r)
			end
		end
	end
	local gambas = Workspace:FindFirstChild("Gambas")
	if gambas then
		for _, g in gambas:GetChildren() do
			local r = g:FindFirstChild("HumanoidRootPart")
			if r and r:IsA("BasePart") then
				table.insert(out, r)
			end
		end
	end
	if Combat.alvosDoOsso then
		for _, o in Combat.alvosDoOsso() do
			table.insert(out, o)
		end
	end
	if soGente then
		return out
	end
	local nest = State.myNest()
	local bag = nest and nest:FindFirstChild("Bag", true)
	if bag and bag:IsA("BasePart") then
		table.insert(out, bag)
	end
	return out
end

local function aimTarget(root: BasePart, soGente: boolean?): BasePart?
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0 then look.Unit else Vector3.new(0, 0, -1)
	local best: BasePart? = nil
	local bestScore = math.huge
	for _, part in candidates(soGente) do
		local d = part.Position - root.Position
		local flat = d * Vector3.new(1, 0, 1)
		-- coisa grande (o chefe, as caixas): conta a partir da beirada, não do meio
		local raio = part:GetAttribute("Raio")
		local r = if typeof(raio) == "number" then raio else 0
		local dist = flat.Magnitude
		if (if r > 0 then dist else d.Magnitude) - r > P.Range then
			continue
		end
		local dot = if dist > 0.1 then look:Dot(flat.Unit) else 1
		if dot < P.ConeDot and dist > P.Range * 0.45 + r then
			continue
		end
		-- prefere quem está na frente, depois quem está perto
		local score = math.max(0, dist - r) * (1.6 - dot)
		if score < bestScore then
			best, bestScore = part, score
		end
	end
	return best
end

------------------------------------------------------------------ soco
function Combat.punch()
	local char, hum, root = State.character()
	if not char or not hum or not root or hum.Health <= 0 then
		return
	end
	if os.clock() < ragdollUntil or char:GetAttribute("Ragdolled") then
		return
	end
	if Combat.desvia and Combat.desvia() then
		return
	end
	if State.carrying() then
		Hud.toast("Mãos ocupadas! Solte para socar.", Config.Colors.Cream)
		return
	end
	local t = os.clock()
	if t - lastPunch < P.Cooldown then
		return
	end
	lastPunch = t
	local target = aimTarget(root)
	if target then
		local flat = (target.Position - root.Position) * Vector3.new(1, 0, 1)
		if flat.Magnitude > 0.1 then
			root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
		end
	end
	local heavy = combo >= 2 and t - lastHit <= P.ComboWindow
	Animate.punch(char, heavy)
	Audio.play(if heavy then "golpeforte" else "golpe", { volume = 0.8, vary = 0.1 })
	Hud.punchFeedback()
	Net.event("Punch"):FireServer(root.CFrame.LookVector)
	if Combat.socou then
		Combat.socou(root)
	end
end

-- O servidor confirmou que um soco meu acertou: conta o combo
function Combat.confirmedHit(cruzado: boolean)
	local t = os.clock()
	if cruzado then
		combo = 0
		Hud.setCombo(3)
		task.delay(0.5, function()
			if combo == 0 then
				Hud.setCombo(0)
			end
		end)
		lastHit = t
		return
	end
	combo = if t - lastHit <= P.ComboWindow then combo + 1 else 1
	lastHit = t
	Hud.setCombo(combo)
end

------------------------------------------------------------------ pegar / soltar
local function pickMode(): string?
	local _, _, root = State.character()
	local itens = State.items()
	if State.carrying() then
		-- mão cheia, sacola com lugar e um ovo solto do lado: ensaca
		local view = State.profile
		local held = localPlayer:GetAttribute("Sacola")
		if root and itens and view and (if typeof(held) == "number" then held else 0) < view.carryMax - 1 then
			for _, m in itens:GetChildren() do
				local core = if m:IsA("Model") then m.PrimaryPart else nil
				if core and m:GetAttribute("State") == "ground" and m:GetAttribute("Kind") == "egg" and (core.Position - root.Position).Magnitude <= Config.Eggs.PickupRange then
					return "sack"
				end
			end
		end
		return "drop"
	end
	if not root or not itens then
		return nil
	end
	local myNest = State.nestIndex()
	local now = Workspace:GetServerTimeNow()
	local best: string? = nil
	local bestD = math.huge
	for _, m in itens:GetChildren() do
		if not m:IsA("Model") then
			continue
		end
		local core = m.PrimaryPart
		if not core then
			continue
		end
		local st = m:GetAttribute("State")
		local d = (core.Position - root.Position).Magnitude
		if st == "ground" and d <= Config.Eggs.PickupRange and d < bestD then
			best, bestD = "pick", d
		elseif st == "slot" and d <= Config.Nest.StealRange and d < bestD then
			local n = m:GetAttribute("Nest")
			if typeof(n) == "number" and n ~= myNest then
				local q = Workspace:FindFirstChild("Quintal")
				local nest = q and q:FindFirstChild("Ninho" .. n)
				local lockedUntil = nest and nest:GetAttribute("LockedUntil")
				if not (typeof(lockedUntil) == "number" and lockedUntil > now) then
					best, bestD = "steal", d
				end
			end
		end
	end
	if not best then
		-- nada para pegar: tem um Treco por perto querendo carinho?
		petTarget = nil
		local pd = 8.5
		for _, m in itens:GetChildren() do
			local core = if m:IsA("Model") then m.PrimaryPart else nil
			if core and m:GetAttribute("Kind") == "treco" and m:GetAttribute("State") == "slot" then
				local d = (core.Position - root.Position).Magnitude
				if d < pd then
					pd = d
					petTarget = m :: Model
				end
			end
		end
		if petTarget then
			return "pet"
		end
	end
	return best
end

function Combat.pet()
	local char, _, root = State.character()
	local m = petTarget
	local core = m and m.PrimaryPart
	if not char or not root or not m or not core or os.clock() - lastPet < 1.3 then
		return
	end
	lastPet = os.clock()
	local flat = (core.Position - root.Position) * Vector3.new(1, 0, 1)
	if flat.Magnitude > 0.1 then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
	end
	Animate.pet(char)
	Net.event("Pet"):FireServer(m)
end

function Combat.action()
	local char = State.character()
	if not char or char:GetAttribute("Ragdolled") then
		return
	end
	local mode = pickMode()
	if mode == "drop" then
		Net.event("Drop"):FireServer()
	elseif mode == "pet" then
		Combat.pet()
	else
		Net.event("Pick"):FireServer()
	end
end

------------------------------------------------------------------ corpo mole
local function onRagdoll(velocity: unknown, duration: unknown)
	if typeof(velocity) ~= "Vector3" or typeof(duration) ~= "number" then
		return
	end
	local char, hum, root = State.character()
	if not char or not hum or not root then
		return
	end
	ragdollUntil = os.clock() + duration
	hum:ChangeState(Enum.HumanoidStateType.Physics)
	-- o tranco: o corpo prende no golpe e só então voa. É o que faz o soco ter peso
	root.AssemblyLinearVelocity = Vector3.zero
	local meu = ragdollUntil
	task.delay(P.Trava, function()
		if ragdollUntil == meu and root.Parent then
			root.AssemblyLinearVelocity = velocity
			root.AssemblyAngularVelocity = Vector3.new(math.random() * 14 - 7, math.random() * 8 - 4, math.random() * 14 - 7)
		end
	end)
	Shake.add(math.clamp(velocity.Magnitude / 160, 0.25, 0.8))
	Shake.kick(8)
	Audio.play("cai", { volume = 0.9, pitch = 0.6, stopAfter = math.min(duration, 1.4) })
	local token = ragdollUntil
	task.delay(duration, function()
		if ragdollUntil ~= token then
			return
		end
		local _, h = State.character()
		if h and h.Health > 0 then
			h:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end)
end

function Combat.isRagdolled(): boolean
	return os.clock() < ragdollUntil
end

function Combat.init()
	Hud.onPunch = Combat.punch
	Hud.onAction = Combat.action
	Net.event("Ragdoll").OnClientEvent:Connect(onRagdoll)
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.F then
			Combat.punch()
		elseif input.KeyCode == Enum.KeyCode.E then
			Combat.action()
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not UserInputService.TouchEnabled then
			Combat.punch()
		elseif input.KeyCode == Enum.KeyCode.ButtonX then
			Combat.punch()
		elseif input.KeyCode == Enum.KeyCode.ButtonY then
			Combat.action()
		end
	end)
	localPlayer.CharacterAdded:Connect(function()
		ragdollUntil = 0
		combo = 0
		Hud.setCombo(0)
	end)
end

-- a marca só aparece quando o soco pega mesmo: mãos livres, de pé e alguém no alcance
local function mira()
	local _, _, root = State.character()
	local livre = root ~= nil and State.carrying() == nil and os.clock() >= ragdollUntil
	Mira.passo(if livre and root then aimTarget(root, true) else nil, os.clock())
end
Combat._mira = aimTarget

function Combat.start()
	RunService.RenderStepped:Connect(mira)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.15 then
			return
		end
		acc = 0
		Hud.setActionMode(pickMode())
		Hud.setPunchEnabled(State.carrying() == nil)
		if combo > 0 and os.clock() - lastHit > P.ComboWindow then
			combo = 0
			Hud.setCombo(0)
		end
	end)
end

return Combat

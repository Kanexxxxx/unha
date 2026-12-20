--!strict
-- Gambás ladrões. Sobem pela borda da ilha com um saco nas costas, vão atrás de ovo (no chão
-- ou num ninho destrancado) e correm de volta para a borda. Se chegarem, pulam com o ovo.
-- Um soco faz o gambá soltar o ovo, voar e fugir de mãos vazias. Nunca levam Treco: só ovo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)
local World = require(script.Parent.World)
local Kit = require(script.Parent.Parent.World.Kit)
local Ragdoll = require(script.Parent.Parent.Lib.Ragdoll)

local T = Config.Thieves
local KP = Kit.P

local EDGE_R = 170
local LIFETIME = 100

type Gamba = {
	model: Model,
	humanoid: Humanoid,
	root: BasePart,
	state: string, -- "seek" | "flee" | "scared" | "gone"
	target: Nests.Item?,
	born: number,
	edge: Vector3,
	stuckAt: Vector3,
	stuckSince: number,
}

local Thieves = {}

local active: { [Model]: Gamba } = {}
local rng = Random.new()

local function nc(props: Kit.Props?): Kit.Props
	local t: Kit.Props = { CanCollide = false, CanQuery = false, CanTouch = false, Massless = true, Anchored = false }
	if props then
		for k, v in props do
			t[k] = v
		end
	end
	return t
end

local function weldTo(part: BasePart, to: BasePart)
	Kit.weld(part, to)
end

-- Corpo de gente (para andar e cair como gente), cabeça e rabo de gambá feitos à mão
local function build(): Model?
	local desc = Instance.new("HumanoidDescription")
	local grey = Color3.fromRGB(150, 146, 160)
	local dark = Color3.fromRGB(70, 64, 80)
	desc.HeadColor = grey
	desc.TorsoColor = Color3.fromRGB(110, 104, 122)
	desc.LeftArmColor = dark
	desc.RightArmColor = dark
	desc.LeftLegColor = dark
	desc.RightLegColor = dark
	desc.HeightScale = 0.85
	desc.WidthScale = 1
	desc.DepthScale = 1
	desc.HeadScale = 1
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		warn("[Gambá] não consegui criar o corpo: " .. tostring(model))
		return nil
	end
	local m = model :: Model
	m.Name = "Gamba"
	m:SetAttribute("Gamba", true)
	local head = m:FindFirstChild("Head") :: BasePart?
	local torso = m:FindFirstChild("UpperTorso") :: BasePart?
	local lower = m:FindFirstChild("LowerTorso") :: BasePart?
	if not head or not torso or not lower then
		m:Destroy()
		return nil
	end
	-- some com o rosto padrão; a cabeça de gambá vem por cima
	head.Transparency = 1
	for _, d in head:GetChildren() do
		if d:IsA("Decal") then
			d:Destroy()
		end
	end
	local hcf = head.CFrame
	local function add(size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?)
		local p = Kit.ellipsoid(m, size, hcf * cf, color, mat or Enum.Material.SmoothPlastic, nc())
		weldTo(p, head)
		return p
	end
	add(Vector3.new(1.9, 1.7, 1.9), CFrame.new(0, 0.1, 0), Color3.fromRGB(236, 232, 240)) -- crânio branco
	-- focinho comprido e fino de gambá (afunila em dois pedaços)
	add(Vector3.new(1.1, 0.85, 1.4), CFrame.new(0, -0.15, -0.9), Color3.fromRGB(240, 236, 244))
	add(Vector3.new(0.6, 0.5, 1.2), CFrame.new(0, -0.25, -1.65) * CFrame.Angles(0.12, 0, 0), Color3.fromRGB(246, 240, 248))
	add(Vector3.new(0.36, 0.3, 0.3), CFrame.new(0, -0.22, -2.25), KP.Pink) -- nariz
	-- máscara de ladrão: mancha escura em volta de cada olho, ligada no meio
	for _, sx in { -1, 1 } do
		add(Vector3.new(0.85, 0.7, 0.3), CFrame.new(sx * 0.42, 0.3, -0.82) * CFrame.Angles(0, sx * -0.25, sx * 0.25), Color3.fromRGB(40, 32, 52))
	end
	add(Vector3.new(0.5, 0.3, 0.25), CFrame.new(0, 0.38, -0.93), Color3.fromRGB(40, 32, 52))
	for _, sx in { -1, 1 } do
		local e = Kit.eye(m, hcf * CFrame.new(sx * 0.42, 0.32, -1.0) * CFrame.Angles(0, sx * -0.25, 0), 0.46, Vector2.new(0, 0.2))
		for _, d in e:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = false
				d.Massless = true
				d.CanCollide = false
				weldTo(d, head)
			end
		end
		-- orelhas redondas pretas com miolo rosa
		add(Vector3.new(0.7, 0.75, 0.25), CFrame.new(sx * 0.75, 0.95, 0.1) * CFrame.Angles(0, 0, sx * -0.3), Color3.fromRGB(40, 32, 52))
		add(Vector3.new(0.4, 0.45, 0.27), CFrame.new(sx * 0.73, 0.93, 0.05) * CFrame.Angles(0, 0, sx * -0.3), KP.Pink)
		-- bigodes
		local wsk = Kit.part(m, Vector3.new(0.9, 0.05, 0.05), hcf * CFrame.new(sx * 0.5, -0.25, -1.85) * CFrame.Angles(0, sx * 0.3, sx * 0.15), Color3.fromRGB(40, 32, 52), Enum.Material.SmoothPlastic, nc())
		weldTo(wsk, head)
	end
	-- rabo pelado rosa (três segmentos que sobem)
	local lcf = lower.CFrame
	local prev = (lcf * CFrame.new(0, -0.2, 0.6)).Position
	for i = 1, 4 do
		local nxt = (lcf * CFrame.new(0, -0.3 + i * 0.45, 0.6 + i * 0.55)).Position
		local seg = Kit.tube(m, prev, nxt, 0.3 - i * 0.04, KP.Pink, Enum.Material.SmoothPlastic, nc())
		weldTo(seg, lower)
		prev = nxt
	end
	-- saco de pano nas costas (para levar o ovo)
	local sack = Kit.ellipsoid(m, Vector3.new(1.8, 2, 1.2), torso.CFrame * CFrame.new(0, 0.1, 0.9), Color3.fromRGB(196, 170, 120), Enum.Material.Fabric, nc())
	weldTo(sack, torso)
	local tie = Kit.ball(m, 0.5, (torso.CFrame * CFrame.new(0, 1.1, 0.9)).Position, KP.Tomato, Enum.Material.Fabric, nc())
	weldTo(tie, torso)

	local hum = m:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.WalkSpeed = T.WalkSpeed
		hum.MaxHealth = 100
		hum.Health = 100
		hum.BreakJointsOnDeath = false
	end
	Ragdoll.prepare(m)
	return m
end

local function edgePoint(angle: number): Vector3
	return Vector3.new(math.cos(angle) * EDGE_R, 0, math.sin(angle) * EDGE_R)
end

local function nearestEdge(pos: Vector3): Vector3
	local flat = Vector3.new(pos.X, 0, pos.Z)
	local dir = if flat.Magnitude > 1 then flat.Unit else Vector3.new(1, 0, 0)
	return dir * (EDGE_R + 8)
end

local function despawn(g: Gamba)
	g.state = "gone"
	active[g.model] = nil
	g.model:Destroy()
end

-- Pula da ilha (com ou sem ovo): um salto para fora e some lá embaixo
local function leapOff(g: Gamba)
	g.state = "gone"
	local hadEgg = Nests.isCarrying(g.model)
	if hadEgg then
		Nests.loseCarried(g.model)
	end
	Net.event("Fx"):FireAllClients("gambaLeap", { at = g.root.Position, egg = hadEgg })
	local out = Vector3.new(g.root.Position.X, 0, g.root.Position.Z).Unit
	g.root.Anchored = true
	local tw = TweenService:Create(g.root, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		CFrame = CFrame.new(g.root.Position + out * 24 + Vector3.new(0, -70, 0)) * CFrame.Angles(math.rad(-90), 0, 0),
	})
	tw:Play()
	task.delay(1.2, function()
		active[g.model] = nil
		g.model:Destroy()
	end)
end

local function spawnOne()
	local m = build()
	if not m then
		return
	end
	local angle = rng:NextNumber(0, math.pi * 2)
	local at = edgePoint(angle)
	local ground = World.groundAt(at) or at
	m:PivotTo(CFrame.lookAt(ground + Vector3.new(0, 3.2, 0), Vector3.new(0, ground.Y + 3.2, 0)))
	m.Parent = World.npcs
	local hum = m:FindFirstChildOfClass("Humanoid") :: Humanoid
	local root = m:FindFirstChild("HumanoidRootPart") :: BasePart
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	local g: Gamba = {
		model = m,
		humanoid = hum,
		root = root,
		state = "seek",
		target = nil,
		born = os.clock(),
		edge = edgePoint(angle) * 1.05,
		stuckAt = root.Position,
		stuckSince = os.clock(),
	}
	active[m] = g
	hum.Died:Connect(function()
		task.delay(2, function()
			if active[m] then
				despawn(g)
			end
		end)
	end)
	Net.event("Fx"):FireAllClients("gambaIn", { at = root.Position })
end

-- O gambá escolhe o ovo mais perto (chão vale mais: menos risco)
local function chooseTarget(g: Gamba): Nests.Item?
	local best: Nests.Item? = nil
	local bestScore = math.huge
	for _, it in Nests.eggTargets() do
		local d = (it.core.Position - g.root.Position).Magnitude
		local score = d + (if it.state == "slot" then 40 else 0)
		if score < bestScore then
			best, bestScore = it, score
		end
	end
	return best
end

-- Caminho com uma parada no portão quando o alvo está dentro de um ninho
local function moveToward(g: Gamba, pos: Vector3)
	local nest = World.nestAt(pos)
	if nest > 0 and World.nestAt(g.root.Position) ~= nest then
		local gate = (World.nests[nest].frame * CFrame.new(0, 0, -25)).Position
		if (Vector3.new(g.root.Position.X, 0, g.root.Position.Z) - Vector3.new(gate.X, 0, gate.Z)).Magnitude > 4 then
			g.humanoid:MoveTo(gate)
			return
		end
	end
	g.humanoid:MoveTo(pos)
end

local function think(g: Gamba)
	if g.state == "gone" or not g.model.Parent then
		return
	end
	if g.model:GetAttribute("Ragdolled") then
		return
	end
	local pos = g.root.Position
	if pos.Y < -40 then
		despawn(g)
		return
	end
	local age = os.clock() - g.born
	if g.state == "seek" then
		if Nests.isCarrying(g.model) then
			g.state = "flee"
			g.humanoid.WalkSpeed = T.FleeSpeed
		elseif age > LIFETIME then
			g.state = "scared"
		else
			local tgt = g.target
			if not tgt or tgt.state == "carried" or tgt.state == "flying" or not tgt.model.Parent then
				tgt = chooseTarget(g)
				g.target = tgt
			end
			if tgt then
				local d = (tgt.core.Position - pos) * Vector3.new(1, 0, 1)
				if d.Magnitude < 4.5 then
					if Nests.npcTake(g.model, tgt) then
						g.state = "flee"
						g.humanoid.WalkSpeed = T.FleeSpeed
						Net.event("Fx"):FireAllClients("gambaGrab", { at = pos, rarity = tgt.rarity })
					else
						g.target = nil
					end
				else
					moveToward(g, tgt.core.Position)
				end
			else
				-- nada para roubar: fareja pelo quintal
				g.humanoid:MoveTo(Vector3.new(rng:NextNumber(-60, 60), 0, rng:NextNumber(-60, 60)))
			end
		end
	end
	if g.state == "flee" or g.state == "scared" then
		local edge = nearestEdge(pos)
		local flat = Vector3.new(pos.X, 0, pos.Z)
		if flat.Magnitude > EDGE_R - 4 then
			leapOff(g)
			return
		end
		-- se está dentro de um ninho, sai pelo portão
		local nest = World.nestAt(pos)
		if nest > 0 then
			g.humanoid:MoveTo((World.nests[nest].frame * CFrame.new(0, 0, -26)).Position)
		else
			g.humanoid:MoveTo(edge)
		end
	end
	-- preso numa cerca? pula e tenta de novo
	if (pos - g.stuckAt).Magnitude > 2 then
		g.stuckAt = pos
		g.stuckSince = os.clock()
	elseif os.clock() - g.stuckSince > 2.5 then
		g.humanoid.Jump = true
		g.stuckSince = os.clock()
		g.target = nil
	end
end

-- Chamado pelo Combate: o gambá apanhou
function Thieves.punched(model: Model, by: Player)
	local g = active[model]
	if not g or g.state == "gone" then
		return
	end
	local first = g.state ~= "scared"
	g.state = "scared"
	g.target = nil
	g.humanoid.WalkSpeed = T.FleeSpeed + 3
	if first then
		Economy.addForce(by, T.ForceReward)
		Economy.addCoins(by, T.CoinReward, "Gambá espantado", g.root.Position)
		PlayerData.bump(by, "gambas")
		Economy.progress(by, "gamba")
	end
end

function Thieves.count(): number
	local n = 0
	for _ in active do
		n += 1
	end
	return n
end

function Thieves.spawnNow()
	spawnOne()
end

function Thieves.start()
	task.spawn(function()
		task.wait(12)
		while true do
			task.wait(rng:NextNumber(T.SpawnEvery[1], T.SpawnEvery[2]))
			if #Players:GetPlayers() > 0 and Thieves.count() < T.MaxActive then
				spawnOne()
			end
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.4)
			for _, g in active do
				local ok, err = pcall(think, g)
				if not ok then
					warn("[Gambá] " .. tostring(err))
					despawn(g)
				end
			end
		end
	end)
end

Thieves._active = active
Thieves._think = think

return Thieves

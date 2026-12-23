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
	local grey = Color3.fromRGB(150, 146, 140)
	local dark = Color3.fromRGB(52, 48, 46) -- gambá tem pata preta
	desc.HeadColor = grey
	desc.TorsoColor = Color3.fromRGB(132, 128, 122)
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
	-- gambá de verdade (o do forro da casa): cara branca-creme, focinho comprido rosado na ponta,
	-- olhinho preto, orelha pelada preta de borda clara, pelo cinza; rabo comprido e pelado
	local face = Color3.fromRGB(232, 226, 212)
	local furDark = Color3.fromRGB(64, 60, 58)
	add(Vector3.new(1.8, 1.6, 1.9), CFrame.new(0, 0.1, 0.05), Color3.fromRGB(176, 172, 166), Enum.Material.Fabric) -- cabeça cinza
	add(Vector3.new(1.5, 1.25, 1.5), CFrame.new(0, -0.05, -0.55), face, Enum.Material.Fabric) -- cara clara
	add(Vector3.new(1.05, 0.8, 1.3), CFrame.new(0, -0.2, -1.2), face, Enum.Material.Fabric)
	add(Vector3.new(0.62, 0.5, 1.1), CFrame.new(0, -0.3, -1.85) * CFrame.Angles(0.1, 0, 0), face:Lerp(Color3.fromRGB(230, 190, 186), 0.35), Enum.Material.Fabric)
	add(Vector3.new(0.34, 0.28, 0.3), CFrame.new(0, -0.3, -2.4), Color3.fromRGB(214, 140, 150)) -- nariz rosa
	-- risca escura no alto da testa
	add(Vector3.new(0.35, 0.25, 1.3), CFrame.new(0, 0.85, -0.3), Color3.fromRGB(110, 104, 100), Enum.Material.Fabric)
	for _, sx in { -1, 1 } do
		-- olho pequeno, preto e brilhante (bicho de verdade)
		add(Vector3.new(0.3, 0.3, 0.22), CFrame.new(sx * 0.4, 0.22, -1.08), Color3.fromRGB(18, 16, 16))
		add(Vector3.new(0.09, 0.09, 0.05), CFrame.new(sx * 0.37, 0.27, -1.19), Color3.fromRGB(250, 250, 250))
		-- anel escuro em volta do olho (fino)
		add(Vector3.new(0.48, 0.42, 0.2), CFrame.new(sx * 0.41, 0.22, -1.02), Color3.fromRGB(90, 84, 80), Enum.Material.Fabric)
		-- orelha pelada: preta com a borda clara
		add(Vector3.new(0.72, 0.8, 0.18), CFrame.new(sx * 0.68, 0.95, 0.15) * CFrame.Angles(0, sx * 0.3, sx * -0.35), Color3.fromRGB(226, 214, 206))
		add(Vector3.new(0.6, 0.68, 0.2), CFrame.new(sx * 0.68, 0.92, 0.13) * CFrame.Angles(0, sx * 0.3, sx * -0.35), Color3.fromRGB(34, 30, 30))
		-- bigodes finos
		for k = 0, 1 do
			local wsk = Kit.part(m, Vector3.new(1, 0.04, 0.04), hcf * CFrame.new(sx * 0.5, -0.28 - k * 0.08, -2) * CFrame.Angles(0, sx * (0.25 + k * 0.15), sx * 0.1), Color3.fromRGB(230, 226, 220), Enum.Material.SmoothPlastic, nc())
			weldTo(wsk, head)
		end
	end
	-- touca de lã vinho com dobra e pompom (é ladrão, mas é friorento)
	add(Vector3.new(1.7, 1.25, 1.7), CFrame.new(0, 0.78, 0.3) * CFrame.Angles(math.rad(-12), 0, 0), Color3.fromRGB(120, 36, 40), Enum.Material.Fabric)
	add(Vector3.new(1.82, 0.42, 1.82), CFrame.new(0, 0.42, 0.24) * CFrame.Angles(math.rad(-12), 0, 0), Color3.fromRGB(96, 28, 32), Enum.Material.Fabric)
	add(Vector3.new(0.5, 0.5, 0.5), CFrame.new(0, 1.45, 0.45), Color3.fromRGB(226, 214, 196), Enum.Material.Fabric)
	-- corpo de bicho: barriga de pelo cinza por cima do tronco quadrado (que some)
	for _, part in { torso, lower } do
		part.Transparency = 1
	end
	local function fur(size: Vector3, base: BasePart, cf: CFrame, color: Color3)
		local p = Kit.ellipsoid(m, size, base.CFrame * cf, color, Enum.Material.Fabric, nc())
		weldTo(p, base)
	end
	fur(Vector3.new(2.3, 2.3, 1.7), torso, CFrame.new(0, -0.15, 0), Color3.fromRGB(140, 136, 130))
	fur(Vector3.new(1.5, 1.6, 0.6), torso, CFrame.new(0, -0.2, -0.62), Color3.fromRGB(214, 206, 192))
	fur(Vector3.new(2.2, 1.6, 1.7), lower, CFrame.new(0, 0, 0.05), Color3.fromRGB(128, 124, 118))
	-- braços e pernas: o boneco quadrado some e cada pedaço ganha forma de bicho (pelo cinza em cima,
	-- pata preta embaixo, mãozinha rosada de dedos compridos, pé de gambá com dedão)
	local greyFur = Color3.fromRGB(136, 132, 126)
	local paw = Color3.fromRGB(46, 42, 40)
	local pinkSkin = Color3.fromRGB(214, 172, 166)
	local function limb(name: string, color: Color3, scale: Vector3): BasePart?
		local part = m:FindFirstChild(name)
		if not part or not part:IsA("BasePart") then
			return nil
		end
		part.Transparency = 1
		local sz = part.Size
		local p = Kit.ellipsoid(m, Vector3.new(sz.X * scale.X, sz.Y * scale.Y, sz.Z * scale.Z), part.CFrame, color, Enum.Material.Fabric, nc())
		weldTo(p, part)
		return part
	end
	for _, side in { "Left", "Right" } do
		limb(side .. "UpperArm", greyFur, Vector3.new(0.8, 1.4, 0.85))
		limb(side .. "LowerArm", paw, Vector3.new(0.62, 1.4, 0.66))
		local hand = m:FindFirstChild(side .. "Hand")
		if hand and hand:IsA("BasePart") then
			hand.Transparency = 1
			local hcf2 = hand.CFrame
			local palm = Kit.ellipsoid(m, Vector3.new(0.5, 0.55, 0.5), hcf2 * CFrame.new(0, 0.05, 0), pinkSkin:Lerp(paw, 0.35), Enum.Material.SmoothPlastic, nc())
			weldTo(palm, hand)
			for k = 0, 3 do
				local f = Kit.ellipsoid(m, Vector3.new(0.12, 0.36, 0.12), hcf2 * CFrame.new(0, -0.3, (k - 1.5) * 0.12) * CFrame.Angles((k - 1.5) * 0.18, 0, 0), pinkSkin, Enum.Material.SmoothPlastic, nc())
				weldTo(f, hand)
			end
		end
		limb(side .. "UpperLeg", greyFur, Vector3.new(0.95, 1.35, 0.95))
		limb(side .. "LowerLeg", paw, Vector3.new(0.7, 1.35, 0.7))
		local foot = m:FindFirstChild(side .. "Foot")
		if foot and foot:IsA("BasePart") then
			foot.Transparency = 1
			local fcf = foot.CFrame
			local sole = Kit.ellipsoid(m, Vector3.new(foot.Size.X * 0.8, foot.Size.Y * 0.9, foot.Size.Z * 1.6), fcf * CFrame.new(0, 0, -foot.Size.Z * 0.25), paw, Enum.Material.Fabric, nc())
			weldTo(sole, foot)
			for k = 0, 3 do
				local toe = Kit.ball(m, 0.22, (fcf * CFrame.new((k - 1.5) * foot.Size.X * 0.2, -foot.Size.Y * 0.2, -foot.Size.Z * 0.95)).Position, pinkSkin, Enum.Material.SmoothPlastic, nc())
				weldTo(toe, foot)
			end
		end
	end
	-- rabo comprido e pelado: escuro na base, rosa-acinzentado na ponta, enrolando
	local lcf = lower.CFrame
	local prev = (lcf * CFrame.new(0, -0.2, 0.6)).Position
	for i = 1, 7 do
		local t = i / 7
		local nxt = (lcf * CFrame.new(math.sin(t * 2.4) * 0.5, -0.4 + t * 0.6 - t * t * 1.1, 0.6 + t * 3)).Position
		local seg = Kit.tube(m, prev, nxt, 0.42 - t * 0.28, furDark:Lerp(Color3.fromRGB(206, 170, 168), math.min(1, t * 1.6)), Enum.Material.SmoothPlastic, nc())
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
	-- pulo por cima do muro e queda lá embaixo
	local start = g.root.Position
	local up = TweenService:Create(g.root, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = CFrame.lookAt(start + out * 12 + Vector3.new(0, 9, 0), start + out * 30 + Vector3.new(0, 9, 0)),
	})
	up:Play()
	task.delay(0.45, function()
		if g.root.Parent then
			TweenService:Create(g.root, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				CFrame = CFrame.new(start + out * 34 + Vector3.new(0, -70, 0)) * CFrame.Angles(math.rad(-90), 0, 0),
			}):Play()
		end
	end)
	task.delay(1.5, function()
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
	local hum = m:FindFirstChildOfClass("Humanoid")
	local root = m:FindFirstChild("HumanoidRootPart")
	if not hum or not root or not root:IsA("BasePart") then
		m:Destroy()
		return
	end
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
				local ok, err = pcall(spawnOne)
				if not ok then
					warn("[Gambás] " .. tostring(err))
				end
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

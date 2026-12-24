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
local TrecoModels = require(script.Parent.Parent.World.TrecoModels)
local Ragdoll = require(script.Parent.Parent.Lib.Ragdoll)

local T = Config.Thieves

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
	desc.HeightScale = 0.8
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
	-- Gambá ladrão no mesmo jeito dos Trecos: cabeção, olho grande brilhante e uma MÁSCARA DE LADRÃO
	-- escura atravessando os olhos (dá para saber de longe que é ele), touca vermelha e saco nas costas.
	local fur = Color3.fromRGB(198, 192, 208)
	local face = Color3.fromRGB(252, 248, 244)
	local plum = Color3.fromRGB(86, 72, 96)
	local pink = Color3.fromRGB(255, 146, 166)
	local ink = Color3.fromRGB(32, 24, 38)
	local white = Color3.fromRGB(255, 255, 255)
	local headMesh, headCf = TrecoModels.meshClone("gamba_head")
	if headMesh and headCf then
		-- cabeça esculpida (malha lisa com a máscara e os olhos pintados)
		headMesh.CFrame = hcf * headCf
		headMesh.Anchored = false
		headMesh.Parent = m
		weldTo(headMesh, head)
	else
		add(Vector3.new(2.9, 2.5, 2.6), CFrame.new(0, 0.45, 0), fur)
		add(Vector3.new(2.3, 1.9, 1.1), CFrame.new(0, 0.2, -0.9), face)
		add(Vector3.new(1.15, 0.85, 1.0), CFrame.new(0, -0.2, -1.4), face)
		add(Vector3.new(0.5, 0.42, 0.4), CFrame.new(0, -0.05, -1.92), pink)
		-- máscara de ladrão
		add(Vector3.new(2.55, 0.8, 0.5), CFrame.new(0, 0.55, -1.25), plum)
		for _, sx in { -1, 1 } do
			local e = CFrame.new(sx * 0.58, 0.55, -1.5) * CFrame.Angles(0, sx * -0.2, 0)
			add(Vector3.new(0.78, 0.92, 0.36), e, ink)
			add(Vector3.new(0.5, 0.3, 0.1), e * CFrame.new(0, -0.24, -0.15), Color3.fromRGB(170, 130, 230))
			add(Vector3.new(0.32, 0.32, 0.1), e * CFrame.new(-0.13, 0.18, -0.17), white)
			add(Vector3.new(0.14, 0.14, 0.08), e * CFrame.new(0.15, -0.18, -0.16), white)
			-- sobrancelha marota (ponta de dentro desce)
			local inner = hcf * e * CFrame.new(-sx * 0.22, 0.42, -0.12)
			local outer = hcf * e * CFrame.new(sx * 0.32, 0.54, -0.12)
			local brow = Kit.tube(m, inner.Position, outer.Position, 0.14, ink, Enum.Material.SmoothPlastic, nc())
			weldTo(brow, head)
			-- bochecha e orelha redonda
			local bl = add(Vector3.new(0.5, 0.28, 0.1), CFrame.new(sx * 0.82, -0.05, -1.32) * CFrame.Angles(0, sx * -0.4, 0), pink)
			bl.Transparency = 0.3
			add(Vector3.new(0.95, 0.95, 0.35), CFrame.new(sx * 1.05, 1.45, 0.15) * CFrame.Angles(0, sx * 0.25, sx * -0.3), plum)
			add(Vector3.new(0.6, 0.6, 0.12), CFrame.new(sx * 1.03, 1.42, -0.03) * CFrame.Angles(0, sx * 0.25, sx * -0.3), pink)
		end
		-- sorrisinho torto
		local s0 = hcf * CFrame.new(-0.2, -0.55, -1.55)
		local s1 = hcf * CFrame.new(0.25, -0.48, -1.5)
		weldTo(Kit.tube(m, s0.Position, s1.Position, 0.1, ink, Enum.Material.SmoothPlastic, nc()), head)
		-- touca vermelha com dobra creme e pompom
		add(Vector3.new(2.5, 1.4, 2.5), CFrame.new(0, 1.55, 0.15) * CFrame.Angles(math.rad(-10), 0, 0), Color3.fromRGB(234, 64, 74))
		add(Vector3.new(2.65, 0.45, 2.65), CFrame.new(0, 1.2, 0.1) * CFrame.Angles(math.rad(-10), 0, 0), Color3.fromRGB(255, 236, 214))
		add(Vector3.new(0.7, 0.7, 0.7), CFrame.new(0, 2.3, 0.3), Color3.fromRGB(255, 236, 214))
	end
	-- corpo: barriga lisa por cima do tronco quadrado (que some)
	for _, part in { torso, lower } do
		part.Transparency = 1
	end
	local function body(size: Vector3, base: BasePart, cf: CFrame, color: Color3)
		local p = Kit.ellipsoid(m, size, base.CFrame * cf, color, Enum.Material.SmoothPlastic, nc())
		weldTo(p, base)
	end
	body(Vector3.new(2.3, 2.2, 1.7), torso, CFrame.new(0, -0.1, 0), fur)
	body(Vector3.new(1.6, 1.6, 0.6), torso, CFrame.new(0, -0.2, -0.62), face)
	body(Vector3.new(2.2, 1.6, 1.7), lower, CFrame.new(0, 0, 0.05), fur)
	-- braço e perna: o boneco quadrado some, entra forma lisa (pelo claro em cima, pata ameixa embaixo)
	local function limb(name: string, color: Color3, scale: Vector3): BasePart?
		local part = m:FindFirstChild(name)
		if not part or not part:IsA("BasePart") then
			return nil
		end
		part.Transparency = 1
		local sz = part.Size
		local p = Kit.ellipsoid(m, Vector3.new(sz.X * scale.X, sz.Y * scale.Y, sz.Z * scale.Z), part.CFrame, color, Enum.Material.SmoothPlastic, nc())
		weldTo(p, part)
		return part
	end
	for _, side in { "Left", "Right" } do
		limb(side .. "UpperArm", fur, Vector3.new(0.85, 1.3, 0.85))
		limb(side .. "LowerArm", plum, Vector3.new(0.75, 1.3, 0.75))
		local hand = m:FindFirstChild(side .. "Hand")
		if hand and hand:IsA("BasePart") then
			hand.Transparency = 1
			local mitt = Kit.ellipsoid(m, Vector3.new(0.75, 0.75, 0.75), hand.CFrame, plum, Enum.Material.SmoothPlastic, nc())
			weldTo(mitt, hand)
		end
		limb(side .. "UpperLeg", fur, Vector3.new(1.0, 1.3, 1.0))
		limb(side .. "LowerLeg", plum, Vector3.new(0.85, 1.3, 0.85))
		local foot = m:FindFirstChild(side .. "Foot")
		if foot and foot:IsA("BasePart") then
			foot.Transparency = 1
			local sole = Kit.ellipsoid(m, Vector3.new(foot.Size.X * 1.0, foot.Size.Y * 1.1, foot.Size.Z * 1.5), foot.CFrame * CFrame.new(0, 0, -foot.Size.Z * 0.2), plum, Enum.Material.SmoothPlastic, nc())
			weldTo(sole, foot)
		end
	end
	-- rabo pelado rosinha, grosso na base e enrolando na ponta
	local lcf = lower.CFrame
	local prev = (lcf * CFrame.new(0, -0.2, 0.6)).Position
	for i = 1, 6 do
		local t = i / 6
		local nxt = (lcf * CFrame.new(math.sin(t * 2.4) * 0.6, -0.3 + t * 1.4, 0.7 + t * 2.2 - t * t * 0.8)).Position
		local seg = Kit.tube(m, prev, nxt, 0.55 - t * 0.3, pink, Enum.Material.SmoothPlastic, nc())
		weldTo(seg, lower)
		weldTo(Kit.ball(m, 0.55 - t * 0.3, nxt, pink, Enum.Material.SmoothPlastic, nc()), lower)
		prev = nxt
	end
	-- saco de pano amarelinho nas costas (para levar o ovo), com remendo
	local sack = Kit.ellipsoid(m, Vector3.new(1.9, 2.1, 1.3), torso.CFrame * CFrame.new(0, 0.1, 0.95), Color3.fromRGB(240, 204, 128), Enum.Material.SmoothPlastic, nc())
	weldTo(sack, torso)
	local tie = Kit.ball(m, 0.55, (torso.CFrame * CFrame.new(0, 1.15, 0.95)).Position, Color3.fromRGB(234, 64, 74), Enum.Material.SmoothPlastic, nc())
	weldTo(tie, torso)
	local patch = Kit.part(m, Vector3.new(0.6, 0.6, 0.08), torso.CFrame * CFrame.new(0.4, -0.2, 1.62) * CFrame.Angles(0, 0, 0.3), Color3.fromRGB(110, 170, 240), Enum.Material.SmoothPlastic, nc())
	weldTo(patch, torso)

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

Thieves._molde = build -- fotos e testes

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

-- pipoca no chão: gambá larga o plano e vem comer
local iscas: { { at: Vector3, ate: number } } = {}
function Thieves.isca(at: Vector3, s: number)
	table.insert(iscas, { at = at, ate = os.clock() + s })
end
local function iscaPerto(pos: Vector3): Vector3?
	local best: Vector3?, bd = nil, 150
	for i = #iscas, 1, -1 do
		if iscas[i].ate < os.clock() then
			table.remove(iscas, i)
		else
			local d = (iscas[i].at - pos).Magnitude
			if d < bd then
				best, bd = iscas[i].at, d
			end
		end
	end
	return best
end
Thieves._iscaPerto = iscaPerto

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
		elseif iscaPerto(pos) then
			local at = iscaPerto(pos) :: Vector3
			g.target = nil
			g.stuckAt, g.stuckSince = pos, os.clock()
			if ((at - pos) * Vector3.new(1, 0, 1)).Magnitude > 3.5 then
				moveToward(g, at)
			end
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


-- foge sem ninguém ter batido (cebola)
function Thieves.assusta(model: Model)
	local g = active[model]
	if g and g.state ~= "gone" then
		Nests.dropCarried(model)
		g.state = "scared"
		g.target = nil
		g.humanoid.WalkSpeed = T.FleeSpeed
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
		local prof = PlayerData.get(by)
		if prof and (prof.stats.gambas or 0) % 4 == 0 then
			Economy.addFicha(by, 1, "4 gambás espantados")
		end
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
	-- um gambá de molde para a historinha de abertura (client/Lib/Historia), que é filmada na tela de cada um
	task.spawn(function()
		local m = build()
		if m then
			m.Name = "MoldeGamba"
			m.Parent = game:GetService("ReplicatedStorage")
		end
	end)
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

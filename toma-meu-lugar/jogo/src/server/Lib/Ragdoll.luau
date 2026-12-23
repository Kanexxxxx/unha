--!strict
-- Corpo mole: troca cada junta por uma junta de bola com limites (BallSocketConstraint). Bonecos
-- novos do Roblox usam AnimationConstraint e já vêm com a junta de bola; os antigos usam Motor6D.
-- O servidor liga/desliga as juntas (vale para todos verem). Para jogadores, o próprio cliente
-- muda o estado do Humanoid e aplica o voo (ele é o dono da física do personagem); para gambás e
-- bots, o servidor faz tudo.

local Ragdoll = {}

type Joint = { motor: Motor6D | AnimationConstraint, socket: BallSocketConstraint }
type Rig = { joints: { Joint }, limbs: { BasePart }, until_: number, token: number }

local rigs: { [Model]: Rig } = {}

-- limites por junta (graus): pescoço curto, ombro solto, joelho e cotovelo médios
local LIMITS: { [string]: { cone: number, twist: number } } = {
	Neck = { cone = 30, twist = 25 },
	Waist = { cone = 25, twist = 20 },
	LeftShoulder = { cone = 95, twist = 60 },
	RightShoulder = { cone = 95, twist = 60 },
	LeftElbow = { cone = 70, twist = 10 },
	RightElbow = { cone = 70, twist = 10 },
	LeftWrist = { cone = 30, twist = 10 },
	RightWrist = { cone = 30, twist = 10 },
	LeftHip = { cone = 60, twist = 25 },
	RightHip = { cone = 60, twist = 25 },
	LeftKnee = { cone = 70, twist = 8 },
	RightKnee = { cone = 70, twist = 8 },
	LeftAnkle = { cone = 25, twist = 8 },
	RightAnkle = { cone = 25, twist = 8 },
}

local function build(character: Model): Rig?
	local existing = rigs[character]
	if existing then
		return existing
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end
	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = false
	local joints: { Joint } = {}
	local limbs: { BasePart } = {}
	for _, d in character:GetDescendants() do
		if d:IsA("AnimationConstraint") and LIMITS[d.Name] and d.Attachment0 and d.Attachment1 then
			local s = character:FindFirstChild(d.Name .. "BallSocket", true)
			if not s or not s:IsA("BallSocketConstraint") then
				local new = Instance.new("BallSocketConstraint")
				new.Name = "Rag_" .. d.Name
				new.Attachment0 = d.Attachment0
				new.Attachment1 = d.Attachment1
				new.Enabled = false
				new.Parent = d.Parent
				s = new
			end
			local sock = s :: BallSocketConstraint
			local lim = LIMITS[d.Name]
			sock.LimitsEnabled = true
			sock.UpperAngle = lim.cone
			sock.TwistLimitsEnabled = true
			sock.TwistLowerAngle = -lim.twist
			sock.TwistUpperAngle = lim.twist
			sock.Restitution = 0
			table.insert(joints, { motor = d, socket = sock })
			local a1 = d.Attachment1
			local p1 = a1 and a1.Parent
			if p1 and p1:IsA("BasePart") and not table.find(limbs, p1) then
				table.insert(limbs, p1)
			end
		elseif d:IsA("Motor6D") and d.Part0 and d.Part1 and d.Name ~= "Root" and d.Name ~= "RootJoint" then
			local a0 = Instance.new("Attachment")
			a0.Name = "RagA0_" .. d.Name
			a0.CFrame = d.C0
			a0.Parent = d.Part0
			local a1 = Instance.new("Attachment")
			a1.Name = "RagA1_" .. d.Name
			a1.CFrame = d.C1
			a1.Parent = d.Part1
			local s = Instance.new("BallSocketConstraint")
			s.Name = "Rag_" .. d.Name
			s.Attachment0 = a0
			s.Attachment1 = a1
			local lim = LIMITS[d.Name] or { cone = 45, twist = 20 }
			s.LimitsEnabled = true
			s.UpperAngle = lim.cone
			s.TwistLimitsEnabled = true
			s.TwistLowerAngle = -lim.twist
			s.TwistUpperAngle = lim.twist
			s.Restitution = 0
			s.Enabled = false
			s.Parent = d.Parent
			table.insert(joints, { motor = d, socket = s })
			local p1 = d.Part1
			if p1 and not table.find(limbs, p1) then
				table.insert(limbs, p1)
			end
		end
	end
	local rig: Rig = { joints = joints, limbs = limbs, until_ = 0, token = 0 }
	rigs[character] = rig
	character.Destroying:Connect(function()
		rigs[character] = nil
	end)
	return rig
end

function Ragdoll.prepare(character: Model)
	build(character)
end

function Ragdoll.isOn(character: Model): boolean
	local rig = rigs[character]
	return rig ~= nil and os.clock() < rig.until_
end

-- Liga o corpo mole por `duration` segundos. `serverOwned`: gambá/bot (o servidor aplica o voo).
function Ragdoll.apply(character: Model, duration: number, velocity: Vector3, serverOwned: boolean, onEnd: (() -> ())?)
	local rig = build(character)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not rig or not humanoid or not root or not root:IsA("BasePart") then
		return
	end
	rig.token += 1
	local token = rig.token
	rig.until_ = os.clock() + duration
	character:SetAttribute("Ragdolled", true)
	for _, j in rig.joints do
		j.motor.Enabled = false
		j.socket.Enabled = true
	end
	for _, limb in rig.limbs do
		limb.CanCollide = true
	end
	if serverOwned then
		humanoid:ChangeState(Enum.HumanoidStateType.Physics)
		root.AssemblyLinearVelocity = velocity
		root.AssemblyAngularVelocity = Vector3.new(math.random() * 10 - 5, math.random() * 6 - 3, math.random() * 10 - 5)
	end
	task.delay(duration, function()
		if rig.token ~= token or not character.Parent then
			return
		end
		Ragdoll.clear(character)
		if serverOwned and humanoid.Health > 0 then
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
		if onEnd then
			onEnd()
		end
	end)
end

function Ragdoll.clear(character: Model)
	local rig = rigs[character]
	if not rig then
		return
	end
	rig.until_ = 0
	for _, j in rig.joints do
		-- a junta de bola do Roblox pode ficar ligada junto com a de animação; a nossa, não
		j.socket.Enabled = j.motor:IsA("AnimationConstraint") and not string.find(j.socket.Name, "^Rag_")
		j.motor.Enabled = true
	end
	for _, limb in rig.limbs do
		if limb.Name ~= "UpperTorso" and limb.Name ~= "LowerTorso" and limb.Name ~= "Torso" then
			limb.CanCollide = false
		end
	end
	character:SetAttribute("Ragdolled", false)
end

return Ragdoll

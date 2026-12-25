--!strict
-- Viagem de luva de mola: a mola encolhe, a luva acerta, e a pessoa voa por cima das nuvens até a
-- outra ilha. O servidor decide quem voa e para onde; aqui o corpo segue a curva (shared/Ilhas).
-- Também anuncia a ilha em que você chegou e muda a luz do lugar.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Continente = require(ReplicatedStorage.Shared.Continente)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Arte = require(ReplicatedStorage.Shared.Arte)
local Net = require(ReplicatedStorage.Shared.Net)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local State = require(script.Parent.State)

local Voo = {}

local WINDUP = 0.24 -- a mola encolhe antes de acertar

type Flight = { from: Vector3, to: Vector3, t0: number, T: number, hit: boolean }
local flight: Flight? = nil

------------------------------------------------------------------ luva
local bases: { [BasePart]: CFrame } = {}
local function padModel(ilha: string, back: boolean): Model?
	local f = Workspace:FindFirstChild("Ilhas")
	local m = f and f:FindFirstChild((if back then "Volta_" else "Ida_") .. ilha)
	return if m and m:IsA("Model") then m else nil
end

-- a luva recua, dispara e volta balançando
function Voo.glove(ilha: string, back: boolean)
	local m = padModel(ilha, back)
	local plate = m and m:FindFirstChild("Alvo")
	if not m or not plate or not plate:IsA("BasePart") then
		return
	end
	local moving: { { p: BasePart, k: number } } = {}
	for _, d in m:GetChildren() do
		if d:IsA("BasePart") and (d.Name == "Luva" or d.Name == "Mola") then
			if not bases[d] then
				bases[d] = d.CFrame
			end
			local k = d:GetAttribute("K")
			table.insert(moving, { p = d, k = if typeof(k) == "number" then (k + 1) / 7 else 1 })
		end
	end
	local dir = (Ilhas.frame(Ilhas.get(ilha) :: Ilhas.Ilha)).LookVector * (if back then 1 else -1)
	local axis = (dir + Vector3.new(0, 0.42, 0)).Unit
	local t0 = os.clock()
	Audio.at("cata_arma", plate.Position, { volume = 1 }, 120)
	local conn: RBXScriptConnection
	conn = RunService.PreRender:Connect(function()
		local t = os.clock() - t0
		local x: number
		if t < WINDUP then
			x = -2 * (t / WINDUP) ^ 0.6
		elseif t < WINDUP + 0.07 then
			x = -2 + 11 * (t - WINDUP) / 0.07
		else
			local u = t - WINDUP - 0.07
			x = 9 * math.exp(-u * 4.5) * math.cos(u * 17)
		end
		if t > 2 then
			x = 0
			conn:Disconnect()
		end
		for _, e in moving do
			e.p.CFrame = bases[e.p] + axis * x * e.k
		end
	end)
	task.delay(WINDUP, function()
		local at = plate.Position + Vector3.new(0, 3, 0)
		Audio.at("cata_solta", at, { volume = 1 }, 240)
		Fx.comic(at + Vector3.new(0, 4, 0), "TÓIIIM!", Color3.fromRGB(250, 200, 50), 1.6, 1.1)
		Fx.puff(at, 14)
	end)
end

------------------------------------------------------------------ voo
local function wind(root: BasePart, seconds: number)
	local att = Instance.new("Attachment")
	att.Parent = root
	local e = Instance.new("ParticleEmitter")
	e.Texture = Arte.ef_l_poeira
	e.FlipbookLayout, e.FlipbookMode = Enum.ParticleFlipbookLayout.Grid2x2, Enum.ParticleFlipbookMode.Loop
	e.FlipbookFramerate, e.FlipbookStartRandom = NumberRange.new(0), true
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-60, 60)
	e.Color = ColorSequence.new(Color3.new(1, 1, 1))
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 3.4) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(0.8, 1.3)
	e.Speed = NumberRange.new(0, 2)
	e.Rate = 34
	e.LightEmission = 0.3
	e.Parent = att
	task.delay(seconds, function()
		e.Enabled = false
		task.wait(1.4)
		att:Destroy()
	end)
end

local function onFly(_ilha: unknown, _back: unknown, from: unknown, to: unknown, T: unknown)
	if typeof(from) ~= "Vector3" or typeof(to) ~= "Vector3" or typeof(T) ~= "number" then
		return
	end
	local char, hum, root = State.character()
	if not char or not hum or not root then
		return
	end
	flight = { from = root.Position, to = to, t0 = os.clock() + WINDUP, T = T, hit = false }
	hum:ChangeState(Enum.HumanoidStateType.Physics)
end

function Voo.flying(): boolean
	return flight ~= nil
end

local function finish(char: Model, hum: Humanoid, root: BasePart, landed: boolean)
	flight = nil
	char:SetAttribute("Voando", nil)
	root.AssemblyAngularVelocity = Vector3.zero
	if landed then
		root.AssemblyLinearVelocity = Vector3.new(0, -50, 0)
		Shake.add(0.3)
		Fx.puff(root.Position - Vector3.new(0, 1.7, 0), 18)
		Audio.play("pouso", { volume = 1, pitch = 0.75 })
	end
	hum:ChangeState(Enum.HumanoidStateType.GettingUp)
end

local function stepFlight()
	local f = flight
	if not f then
		return
	end
	local char, hum, root = State.character()
	if not char or not hum or not root or hum.Health <= 0 then
		flight = nil
		return
	end
	local u = (os.clock() - f.t0) / f.T
	local flat = (f.to - f.from) * Vector3.new(1, 0, 1)
	if u < 0 then
		-- plantado no alvo, de costas para a luva
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = CFrame.lookAt(f.from, f.from + flat)
		return
	end
	if not f.hit then
		f.hit = true
		char:SetAttribute("Voando", true)
		Shake.add(0.7)
		Shake.kick(26)
		Audio.play("voo", { volume = 0.8, pitch = math.clamp(1.1 / f.T, 0.45, 1) })
		wind(root, f.T * 0.8)
	end
	if u >= 1 then
		root.CFrame = CFrame.lookAt(f.to, f.to + flat)
		finish(char, hum, root, true)
		return
	end
	local p = Ilhas.flight(f.from, f.to, u)
	local ahead = Ilhas.flight(f.from, f.to, math.min(1, u + 0.01))
	root.CFrame = CFrame.lookAt(p, p + flat)
	root.AssemblyLinearVelocity = (ahead - p) / (0.01 * f.T)
	root.AssemblyAngularVelocity = Vector3.zero
	Shake.kick(10 * math.sin(math.min(1, u * 1.1) * math.pi))
end

------------------------------------------------------------------ onde estou: nome e luz do lugar
local MOOD: { [string]: { tint: Color3, sat: number, con: number, bri: number } } = {
	quintal = { tint = Color3.new(1, 1, 1), sat = 0, con = 0, bri = 0 },
	feira = { tint = Color3.fromRGB(255, 246, 228), sat = 0.1, con = 0.04, bri = 0.01 },
	igarape = { tint = Color3.fromRGB(222, 255, 236), sat = 0.12, con = 0.05, bri = -0.02 },
	mata = { tint = Color3.fromRGB(214, 244, 214), sat = 0.1, con = 0.08, bri = -0.05 },
	serra = { tint = Color3.fromRGB(232, 228, 255), sat = 0, con = 0.09, bri = 0 },
	milharal = { tint = Color3.fromRGB(255, 240, 206), sat = 0.1, con = 0.05, bri = 0.01 },
	freezer = { tint = Color3.fromRGB(222, 240, 255), sat = -0.04, con = 0.06, bri = 0.02 },
	sertao = { tint = Color3.fromRGB(255, 226, 196), sat = 0.06, con = 0.12, bri = 0 },
	panelao = { tint = Color3.fromRGB(255, 212, 194), sat = 0.14, con = 0.1, bri = -0.03 },
}
local place = "quintal"
Voo.onPlace = nil :: ((string) -> ())?

function Voo.place(): string
	return place
end

function Voo.init()
	Net.event("Fly").OnClientEvent:Connect(onFly)
	Fx.on("fly", function(d)
		if typeof(d.ilha) ~= "string" then
			return
		end
		Voo.glove(d.ilha, d.back == true)
		local me = Players.LocalPlayer
		if d.userId ~= (if me then me.UserId else 0) and typeof(d.userId) == "number" and typeof(d.seconds) == "number" then
			local p = Players:GetPlayerByUserId(d.userId)
			local c = p and p.Character
			if c then
				task.delay(WINDUP, function()
					c:SetAttribute("Voando", true)
					task.wait(d.seconds)
					c:SetAttribute("Voando", nil)
				end)
			end
		end
	end)
end

function Voo.start()
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "LuzDoLugar"
	cc.Parent = Lighting
	RunService.PreSimulation:Connect(stepFlight)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.3 then
			return
		end
		acc = 0
		local _, _, root = State.character()
		if not root or flight then
			return
		end
		local now = Continente.at(root.Position)
		if now == "" or now == place then
			return
		end
		place = now
		local m = MOOD[now] or MOOD.quintal
		TweenService:Create(cc, TweenInfo.new(1.6), { TintColor = m.tint, Saturation = m.sat, Contrast = m.con, Brightness = m.bri }):Play()
		local cb = Voo.onPlace
		if cb then
			cb(now)
		end
	end)
end

return Voo

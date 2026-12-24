--!strict
-- Balanço de pneu. Quem senta manda: o corpo dá impulso no tempo certo, sozinho ou com o direcional,
-- e pular no alto arremessa longe. A corda range nas pontas e o vento assobia quando passa embaixo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animate = require(script.Parent.Animate)
local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)

local Config = require(ReplicatedStorage.Shared.Config)

local Balanco = {}

local TOP = 1.12 -- rad: até onde o impulso leva
local KICK = 1.25 -- quanto o pulo multiplica a velocidade

local function ride(hum: Humanoid, seat: Seat)
	local pivot = seat:GetAttribute("Preso")
	local char = hum.Parent :: Model
	local root = char:FindFirstChild("HumanoidRootPart")
	if typeof(pivot) ~= "Vector3" or not root or not root:IsA("BasePart") then
		return
	end
	Hud.toast("Pule lá no alto para se jogar!", Config.Colors.Turquoise)
	local lastSign, speed = 0, Vector3.zero
	Animate.balanco = true
	Audio.at("senta", pivot, { volume = 0.6 }, 60)
	local conn = RunService.Heartbeat:Connect(function(dt)
		local arm = seat.Position - pivot
		local axis = seat.CFrame.RightVector
		local ang = math.atan2(arm:Dot(seat.CFrame.RightVector:Cross(Vector3.yAxis)), -arm.Y)
		local spin = seat.AssemblyAngularVelocity:Dot(axis)
		speed = seat.AssemblyLinearVelocity
		local push = hum.MoveDirection:Dot(if speed.Magnitude > 0.5 then speed.Unit else Vector3.zero)
		if math.abs(ang) < TOP then
			local dir = if math.abs(spin) < 0.05 then 1 else math.sign(spin)
			seat.AssemblyAngularVelocity += axis * dir * dt * (0.5 + math.max(0, push) * 0.9)
		end
		local sign = math.sign(spin)
		if sign ~= lastSign and math.abs(ang) > 0.35 then
			Audio.at("range", pivot, { volume = 0.35, pitch = 0.9 + math.abs(ang) * 0.25, vary = 0.08 }, 60)
		end
		lastSign = sign
	end)
	while hum.SeatPart == seat and hum.Health > 0 do
		hum:GetPropertyChangedSignal("SeatPart"):Wait()
	end
	conn:Disconnect()
	Animate.balanco = false
	if hum.Health > 0 and root.Parent and speed.Magnitude > 6 then
		task.wait()
		root.AssemblyLinearVelocity = speed * KICK + Vector3.new(0, 26 + speed.Magnitude * 0.5, 0)
		Audio.play("voo", { volume = 0.5 })
	end
end

function Balanco.start()
	local me = Players.LocalPlayer
	local function hook(char: Model)
		local hum = char:WaitForChild("Humanoid", 20)
		if not hum or not hum:IsA("Humanoid") then
			return
		end
		hum.Seated:Connect(function(on, part)
			if on and part and part:IsA("Seat") and part:GetAttribute("Balanco") then
				ride(hum, part)
			end
		end)
	end
	me.CharacterAdded:Connect(hook)
	if me.Character then
		task.spawn(hook, me.Character)
	end
end

return Balanco

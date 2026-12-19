--!strict
-- O que mexe no SEU boneco (ele é simulado no seu celular): o empurrão de uma armadilha
-- e a rajada da turbina. O servidor decide quem foi atingido; aqui só aplicamos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Gust = require(ReplicatedStorage.Shared.Gust)
local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Shake = require(script.Parent.Parent.Lib.Shake)
local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)

local C = Ui.Colors

local Movement = {}

local function onKnockback(velocity: any)
	if typeof(velocity) ~= "Vector3" or velocity.Magnitude > 400 or velocity.Magnitude ~= velocity.Magnitude then
		return
	end
	if State.role() ~= "runner" then
		return
	end
	local _, hum, root = State.character()
	if not hum or not root then
		return
	end
	hum:ChangeState(Enum.HumanoidStateType.FallingDown)
	root.AssemblyLinearVelocity = velocity
	-- um pouco de giro: parece pancada, não teleporte
	root.AssemblyAngularVelocity = Vector3.new(math.random(-6, 6), math.random(-4, 4), math.random(-6, 6))
	Shake.add(0.55)
	Shake.kick(8)
	Hud.flash(C.Danger, 0.6)
	Audio.play("Hit", 0.7, 0.9)
	task.delay(1.1, function()
		if hum.Parent and hum:GetState() == Enum.HumanoidStateType.FallingDown then
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end)
end

-- riscos brancos que atravessam a tela enquanto o vento te pega
local function windStreaks(duration: number, dir: Vector3)
	local overlay = Hud.overlay
	if not overlay then
		return
	end
	local cam = Workspace.CurrentCamera
	-- direção do vento vista pela câmera: da esquerda para a direita ou o contrário
	local side = if cam and cam.CFrame.RightVector:Dot(dir) < 0 then -1 else 1
	local stop = os.clock() + duration
	task.spawn(function()
		while os.clock() < stop do
			local y = math.random(8, 92) / 100
			local line: Frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(if side > 0 then -0.1 else 1.1, y),
				Size = UDim2.fromOffset(math.random(120, 260), 3),
				BackgroundColor3 = C.Cream,
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = overlay.root,
			})
			local g = Ui.gradient(line, C.Cream, C.Cream, 0)
			g.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			})
			local t = Ui.tween(line, TweenInfo.new(0.35, Enum.EasingStyle.Linear), { Position = UDim2.fromScale(if side > 0 then 1.1 else -0.1, y) })
			t.Completed:Once(function()
				line:Destroy()
			end)
			task.wait(0.04)
		end
	end)
end

function Movement.wind(data: any)
	if typeof(data) ~= "table" then
		return
	end
	local dir = data.dir
	local duration = data.duration
	local center = data.center
	local size = data.size
	if typeof(dir) ~= "Vector3" or typeof(duration) ~= "number" or typeof(center) ~= "Vector3" or typeof(size) ~= "Vector3" then
		return
	end
	duration = math.clamp(duration, 0, 4)
	local unit = if dir.Magnitude > 0 then dir.Unit else Vector3.xAxis
	local half = size / 2
	local streaking = false
	local stop = os.clock() + duration
	local pushedRoot: BasePart? = nil
	local conn: RBXScriptConnection
	local function release()
		local r = pushedRoot
		if r then
			Gust.stop(r)
			pushedRoot = nil
		end
	end
	conn = RunService.Heartbeat:Connect(function()
		if os.clock() > stop then
			conn:Disconnect()
			release()
			return
		end
		local _, _, root = State.character()
		if State.role() ~= "runner" or not root then
			release()
			return
		end
		local d = root.Position - center
		if math.abs(d.X) <= half.X and math.abs(d.Z) <= half.Z and d.Y > -half.Y - 2 and d.Y < half.Y + 8 then
			pushedRoot = root
			Gust.push(root, unit, 34)
			if not streaking then
				streaking = true
				windStreaks(math.max(0.3, stop - os.clock()), unit)
				Shake.add(0.2)
			end
		else
			release()
		end
	end)
end

function Movement.init()
	Net.event("Knockback").OnClientEvent:Connect(onKnockback)
end

function Movement.start() end

return Movement

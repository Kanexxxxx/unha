--!strict
-- O que o cliente sabe do jogo, num lugar só. A interface lê daqui e reage aos sinais;
-- nada aqui decide regra: tudo vem do servidor (atributos e o canal Profile).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Net = require(ReplicatedStorage.Shared.Net)
local Signal = require(ReplicatedStorage.Shared.Signal)
local Types = require(ReplicatedStorage.Shared.Types)

type ProfileView = Types.ProfileView

local State = {}

local localPlayer = Players.LocalPlayer

State.profile = nil :: ProfileView?
State.ProfileChanged = Signal.new() -- (new: ProfileView, old: ProfileView?)
State.RoleChanged = Signal.new() -- (role, previous)
State.RoundChanged = Signal.new() -- (state, previous)
State.CountsChanged = Signal.new()

local lastRole = "lobby"
local lastRound = "waiting"

function State.role(): string
	local r = if localPlayer then localPlayer:GetAttribute("Role") else nil
	return if typeof(r) == "string" then r else "lobby"
end

function State.round(): string
	local r = ReplicatedStorage:GetAttribute("RoundState")
	return if typeof(r) == "string" then r else "waiting"
end

function State.timeLeft(): number
	local ends = ReplicatedStorage:GetAttribute("RoundEnds")
	if typeof(ends) ~= "number" or ends <= 0 then
		return 0
	end
	return math.max(0, ends - Workspace:GetServerTimeNow())
end

function State.alive(): number
	local n = ReplicatedStorage:GetAttribute("RunnersAlive")
	return if typeof(n) == "number" then n else 0
end

function State.finishers(): number
	local n = ReplicatedStorage:GetAttribute("Finishers")
	return if typeof(n) == "number" then n else 0
end

function State.character(): (Model?, Humanoid?, BasePart?)
	local char = if localPlayer then localPlayer.Character else nil
	if not char then
		return nil, nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if root and not root:IsA("BasePart") then
		root = nil
	end
	return char, hum, root :: BasePart?
end

function State.init()
	Net.event("Profile").OnClientEvent:Connect(function(view: any)
		if typeof(view) ~= "table" then
			return
		end
		local old = State.profile
		State.profile = view :: ProfileView
		State.ProfileChanged:fire(view, old)
	end)
	localPlayer:GetAttributeChangedSignal("Role"):Connect(function()
		local r = State.role()
		if r ~= lastRole then
			local prev = lastRole
			lastRole = r
			State.RoleChanged:fire(r, prev)
		end
	end)
	ReplicatedStorage:GetAttributeChangedSignal("RoundState"):Connect(function()
		local s = State.round()
		if s ~= lastRound then
			local prev = lastRound
			lastRound = s
			State.RoundChanged:fire(s, prev)
		end
	end)
	ReplicatedStorage:GetAttributeChangedSignal("RunnersAlive"):Connect(function()
		State.CountsChanged:fire()
	end)
	ReplicatedStorage:GetAttributeChangedSignal("Finishers"):Connect(function()
		State.CountsChanged:fire()
	end)
	lastRole = State.role()
	lastRound = State.round()
end

function State.start()
	Net.event("RequestProfile"):FireServer()
end

return State

--!strict
-- O que o cliente sabe do jogo, num lugar só. A interface lê daqui e reage aos sinais.
-- Nada aqui decide regra: tudo vem do servidor (atributos e o canal Profile).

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
State.ProfileChanged = Signal.new() -- (new, old)
State.CarryChanged = Signal.new() -- (kind | nil)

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

function State.carrying(): string?
	if not localPlayer then
		return nil
	end
	local c = localPlayer:GetAttribute("Carrying")
	return if typeof(c) == "string" then c else nil
end

-- segundos de caça que ainda faltam (0 = ninguém está atrás de mim)
function State.cacado(): number
	local char = State.character()
	local ate = if char then char:GetAttribute("Cacado") else nil
	return if typeof(ate) == "number" then math.max(0, ate - Workspace:GetServerTimeNow()) else 0
end
-- o que levo na mão saiu do ninho de outra pessoa?
function State.roubado(): boolean
	local char = State.character()
	return char ~= nil and char:GetAttribute("Roubado") == true
end

-- lutando em cima da bacia agora?
function State.fighting(): boolean
	if ReplicatedStorage:GetAttribute("RingPhase") ~= "fight" then
		return false
	end
	local _, _, root = State.character()
	return root ~= nil and root.Position.Y > 48 and (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(0, 0, -66)).Magnitude < 44
end

function State.nestIndex(): number
	local p = State.profile
	return if p then p.nestIndex else 0
end

-- Model do meu ninho no quintal
function State.myNest(): Model?
	local i = State.nestIndex()
	if i <= 0 then
		return nil
	end
	local q = Workspace:FindFirstChild("Quintal")
	local m = q and q:FindFirstChild("Ninho" .. i)
	return if m and m:IsA("Model") then m else nil
end

function State.nests(): { Model }
	local out: { Model } = {}
	local q = Workspace:FindFirstChild("Quintal")
	if q then
		for _, ch in q:GetChildren() do
			if ch:IsA("Model") and ch:GetAttribute("NestIndex") then
				table.insert(out, ch)
			end
		end
	end
	return out
end

function State.items(): Folder?
	local f = Workspace:FindFirstChild("Itens")
	return if f and f:IsA("Folder") then f else nil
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
	localPlayer:GetAttributeChangedSignal("Carrying"):Connect(function()
		State.CarryChanged:fire(State.carrying())
	end)
end

function State.start()
	Net.event("RequestProfile"):FireServer()
end

return State

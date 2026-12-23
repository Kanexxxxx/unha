--!strict
-- Resgate: ninguém fica preso no céu.
-- 1) O personagem só entra depois que o quintal está montado (CharacterAutoLoads começa desligado).
-- 2) Quem cai da ilha volta para o próprio ninho.
-- 3) Quem ficou sem corpo renasce. Isso é preciso porque o corpo mole usa RequiresNeck = false: se o
--    Roblox apaga o corpo no vazio, o Humanoid pode não "morrer" e o renascimento automático não vem.

local Players = game:GetService("Players")

local Nests = require(script.Parent.Nests)
local Ragdoll = require(script.Parent.Parent.Lib.Ragdoll)
local World = require(script.Parent.World)

local Rescue = {}

local FALL_Y = -40 -- abaixo disto não há onde pisar
local STEP = 0.25
local NO_BODY_SECONDS = 7 -- mais que o renascimento normal do Roblox (5 s)
local PATIO = CFrame.new(0, 5.5, 30)

local noBody: { [Player]: number } = {}
local loading: { [Player]: boolean } = {}

export type Verdict = "ok" | "fell" | "broken"

function Rescue.verdict(char: Model?): Verdict
	if not char or not char.Parent then
		return "broken"
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not hum or hum.Health <= 0 then
		return "broken"
	end
	local p = root.Position
	if p ~= p or p.Magnitude > 5000 then
		return "broken" -- posição inválida: só um corpo novo resolve
	end
	return if p.Y < FALL_Y then "fell" else "ok"
end

function Rescue.bring(char: Model, to: CFrame)
	Ragdoll.clear(char)
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") then
			d.AssemblyLinearVelocity = Vector3.zero
			d.AssemblyAngularVelocity = Vector3.zero
		end
	end
	char:PivotTo(to)
end

local function home(player: Player): CFrame
	local info = World.nests[Nests.nestOf(player)]
	return if info then info.spawn else PATIO
end

local function spawnBody(player: Player)
	if loading[player] then
		return
	end
	loading[player] = true
	noBody[player] = 0
	task.spawn(function()
		local ok, err = pcall(function()
			player:LoadCharacterAsync()
		end)
		loading[player] = nil
		if not ok then
			warn("[Resgate] não consegui recriar o personagem: " .. tostring(err))
		end
	end)
end

function Rescue.init()
	Players.PlayerRemoving:Connect(function(player)
		noBody[player] = nil
		loading[player] = nil
	end)
end

function Rescue.start()
	Players.CharacterAutoLoads = true
	for _, player in Players:GetPlayers() do
		if not player.Character then
			spawnBody(player)
		end
	end
	while true do
		task.wait(STEP)
		for _, player in Players:GetPlayers() do
			local char = player.Character
			local v = Rescue.verdict(char)
			if v == "ok" then
				noBody[player] = 0
			elseif v == "fell" and char then
				Nests.loseCarried(char)
				Rescue.bring(char, home(player))
			else
				local t = (noBody[player] or 0) + STEP
				noBody[player] = t
				if t >= NO_BODY_SECONDS then
					spawnBody(player)
				end
			end
		end
	end
end

return Rescue

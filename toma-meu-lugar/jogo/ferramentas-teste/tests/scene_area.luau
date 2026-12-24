-- monta o mundo todo e exporta uma janela (CX, CZ, HALF, YA, YB trocados por fora)
local SSS = game:GetService("ServerScriptService")
local W = SSS.Server.World
local cx, cz, half = CX, CZ, HALF
local t0 = os.clock()
game:GetService("RunService")
require(game.ReplicatedStorage.Shared.Net).init()
require(SSS.Server.Systems.World).init()
if W:FindFirstChild("Arraial") then
	local g, e = pcall(function()
		local Q = require(SSS.Server.Systems.Quermesse) Q.init()
		local CQ = require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers.Quermesse)
		CQ.setup(workspace.Quermesse) CQ._setWheel(-72)
	end)
	if not g then print("arraial", e) end
end
print("mundo s", os.clock() - t0)
if W:FindFirstChild("Plantio") then print("plantio", #workspace.Plantio:GetDescendants()) end
print("instancias", #workspace:GetDescendants())
local roots = {}
for _, name in { "Ilhas", "Quintal", "Plantio", "Quermesse" } do
	local f = workspace:FindFirstChild(name)
	if f then
		for _, d in f:GetDescendants() do
			if d:IsA("BasePart") and (math.abs(d.Position.X - cx) > half or math.abs(d.Position.Z - cz) > half) then d:Destroy() end
		end
		table.insert(roots, f)
	end
end
local sc = exportScene(roots)
if #roots > 0 and half > 300 then for _, r in roots do for _, d in r:GetDescendants() do if d:IsA("BasePart") and d.Size.Magnitude < 9 then d:Destroy() end end end end
sc = exportScene(roots)
sc.terrain = exportTerrain(half, YA, YB, cx, cz)
sc.frame = cfArr(CFrame.new(cx, 0, cz))
return game:GetService("HttpService"):JSONEncode(sc)

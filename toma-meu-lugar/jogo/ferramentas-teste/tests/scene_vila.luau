-- monta o mundo todo e exporta uma janela (CX, CZ, HALF, YA, YB trocados por fora)
local SSS = game:GetService("ServerScriptService")
local W = SSS.Server.World
local half = HALF local cx, cz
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
local Mo=require(SSS.Server.Systems.Moradores) Mo.init()
local M=require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers.Moradores) M.init()
for _,m in workspace.Moradores:GetChildren() do M.liga(m) end
local base for id,v in M._vivos do M.desenha(v,TT,1/30,nil) if id=="QUEM" then base=v.base end end
cx,cz=base.X,base.Z
print("mundo s", os.clock() - t0)
if W:FindFirstChild("Plantio") then print("plantio", #workspace.Plantio:GetDescendants()) end
print("instancias", #workspace:GetDescendants())
local roots = {}
for _, name in { "Ilhas", "Quintal", "Plantio", "Quermesse", "Moradores", "MoradoresVivos" } do
	local f = workspace:FindFirstChild(name)
	if f then
		for _, d in f:GetDescendants() do
			if d:IsA("BasePart") and (d.Name == "Toque" or math.abs(d.Position.X - cx) > half or math.abs(d.Position.Z - cz) > half) then d:Destroy() end
		end
		table.insert(roots, f)
	end
end
local sc = exportScene(roots)
sc.terrain = exportTerrain(half, base.Y-14, base.Y+16, cx, cz)
sc.frame = cfArr(base)
return game:GetService("HttpService"):JSONEncode(sc)

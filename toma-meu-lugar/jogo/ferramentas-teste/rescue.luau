local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local Players = game:GetService("Players")
local Sys = SSS.Server.Systems
local out = {}
local function L(s) table.insert(out, "RES " .. s) end
L("autoload no arquivo = " .. tostring(Players.CharacterAutoLoads))
require(RS.Shared.Net).init()
for _, name in { "PlayerData", "Economy", "Monetization", "World", "Nests", "Thieves", "Ring", "Records", "Combat", "Body", "Rescue" } do
	local mod = require(Sys[name])
	if mod.init then
		local ok, e = pcall(mod.init)
		if not ok then L("FALHOU " .. name .. " " .. tostring(e)) end
	end
end
local W, R = require(Sys.World), require(Sys.Rescue)
local far = 0
for _, p in workspace:GetDescendants() do
	if p:IsA("BasePart") and p.Name ~= "Terrain" and p.Position.Magnitude > 2000 then far += 1 end
end
L("pecas perdidas = " .. far)
local function body()
	local m = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	require(SSS.Server.Lib.Ragdoll).prepare(m)
	m.Parent = workspace
	return m
end
local a = body()
a:PivotTo(W.nests[1].spawn)
L("no ninho -> " .. R.verdict(a))
a:PivotTo(CFrame.new(300, -90, 0))
L("caindo -> " .. R.verdict(a))
R.bring(a, W.nests[1].spawn)
L("resgatado -> " .. R.verdict(a) .. " em " .. tostring(a:GetPivot().Position))
a.HumanoidRootPart:Destroy()
L("sem corpo -> " .. R.verdict(a) .. " (vida " .. a.Humanoid.Health .. ")")
L("sem personagem -> " .. R.verdict(nil))
L("moldes = " .. #RS.Moldes:GetChildren())
a:Destroy()
local b = body()
b:PivotTo(W.nests[1].spawn)
for _, s in out do print(s) end
local vitrine = Instance.new("Folder")
vitrine.Name = "Vitrine"
vitrine.Parent = workspace
local TM = require(SSS.Server.World.TrecoModels)
for i, id in { "coxinha", "galinha", "capivara", "saci" } do
	local m = TM.build(id)
	local slot = W.nests[1].slots[i]
	m:PivotTo(slot)
	m.Parent = vitrine
end
local sc = exportScene({ workspace.Quintal, vitrine, b })
sc.terrain = exportTerrain(208, -124, 32)
return game:GetService("HttpService"):JSONEncode(sc)

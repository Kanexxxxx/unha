local SSS = game:GetService("ServerScriptService") local RS = game:GetService("ReplicatedStorage")
local TM = require(SSS.Server.World.TrecoModels) TM.loadMeshes()
local L = IDS
TM.publishTemplates({}, L)
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Marca = require(C.Lib.Marca) local Vida = require(C.Controllers.Vida) local Ovos = require(RS.Shared.Ovos)
local root = Instance.new("Folder") root.Name = "Prova" root.Parent = workspace
local g = Instance.new("Part") g.Size = Vector3.new(80, 1, 40) g.Position = Vector3.new(0, -0.5, 0) g.Color = Color3.fromRGB(108, 142, 62) g.Anchored = true g.Parent = root
for i, id in L do
	local m = RS.Moldes["Ovo_" .. id]:Clone() m:PivotTo(CFrame.new((i - 3) * 12, 0, 0)) m.Parent = root
	local rx, rz, h = Vida.medida(m)
	local a = Marca.novo(root, Ovos.get(id).rarity, math.max(rx, rz), h)
	Marca.mover(a, Vector3.new((i - 3) * 12, 0, 0), 25, 0.2)
	print(id, rx, rz, h)
end
local sc = exportScene({ root }) sc.frame = cfArr(CFrame.new(0, 0, 0))
return game:GetService("HttpService"):JSONEncode(sc)

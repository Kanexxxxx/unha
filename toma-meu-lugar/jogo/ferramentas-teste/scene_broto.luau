-- fotografa a aura brotando do corpo: cada linha um bicho, cada coluna um instante
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local TM = require(SSS.Server.World.TrecoModels)
TM.loadMeshes()
local LISTA = { LL }
TM.publishTemplates(LISTA, {})
local Broto = require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Lib.Broto)
local Poderes = require(RS.Shared.Poderes)
local Trecos = require(RS.Shared.Trecos)
local Config = require(RS.Shared.Config)
local root = Instance.new("Folder") root.Name = "Prova" root.Parent = workspace
local n = 0
for r, id in LISTA do
	for c = 1, CC do
		local m = RS.Moldes[id]:Clone()
		m:PivotTo(CFrame.new((c - 1) * 9, 0.1, (r - 1) * 9) * CFrame.Angles(0, YY, 0))
		m.Parent = root
		local po, esc = Broto.doBicho(m, id)
		local def = Trecos.get(id)
		local rank = math.max(3, Config.RarityOrder[def.rarity] or 3)
		local j = Broto.novo(root, Poderes.get(id).aura, rank, po, esc)
		if j then Broto.mover(j, 1.3 + (c - 1) * 0.55, Vector3.zero, 1, 1) n += #j.pecas + #j.soltas + #j.arcos else print("sem aura", id, #po) end
	end
end
print("pecas", n)
local sc = exportScene({ root })
sc.frame = cfArr(CFrame.new(0, 0, 0))
return game:GetService("HttpService"):JSONEncode(sc)

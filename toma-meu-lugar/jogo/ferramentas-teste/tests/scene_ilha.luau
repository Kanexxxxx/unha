-- monta tudo e exporta UMA ilha (ILHA trocado por fora)
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local Ilhas = require(RS.Shared.Ilhas)
local W = SSS.Server.World
local TM = require(W.TrecoModels)
local t0 = os.clock()
TM.loadMeshes()
print("malhas s", os.clock() - t0)
t0 = os.clock()
local A = require(W.Arquipelago)
for i = #Ilhas.List, 1, -1 do if Ilhas.List[i].id ~= "ILHA" then table.remove(Ilhas.List, i) end end
A.build()
print("ilha s", os.clock() - t0)
local info = A.list["ILHA"]
if not info then return "sem ilha" end
local miss = {}
for _, i in Ilhas.List do
	print("pecas", #workspace.Ilhas:GetDescendants(), "cantos de ovo", #info.spots)
	-- ovo em cada canto (desenho do ovo da ilha)
	local n = 0
	for k, s in info.spots do
		local o = require(RS.Shared.Ovos).ofIlha("ILHA")
		local e = o[(k - 1) % #o + 1]
		local m = TM.eggOf(e.id, e.rarity)
		m:PivotTo(CFrame.new(s))
		m.Parent = workspace.Ilhas
	end
	local c = Ilhas.center(i)
	local sc = exportScene({ workspace.Ilhas })
	sc.terrain = exportTerrain(i.radius + 20, i.y - 104, i.y + 52, c.X, c.Z)
	sc.frame = cfArr(Ilhas.frame(i))
	return game:GetService("HttpService"):JSONEncode(sc)
end

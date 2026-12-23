local SSS = game:GetService("ServerScriptService")
local World = SSS.Server.World
local Yard = require(World.Yard)
local Chocadeira = require(World.Chocadeira)
local NestModel = require(World.NestModel)
local t0 = os.clock()
local layout = Yard.build()
local info = Chocadeira.build(layout.root)
local nests = {}
for i, f in layout.nestFrames do
	local n = NestModel.build(layout.root, i, f)
	if i == 1 then n.nameLabel.Text = "Ana_Lua" n.subLabel.Text = "Força 12.4K" end
	table.insert(nests, n)
end
print("build ms", math.floor((os.clock() - t0) * 1000))
local n = 0
for _, d in layout.root:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
print("partes", n)
local sc = exportScene({ layout.root })
sc.terrain = exportTerrain(208, -124, 32)
return game:GetService("HttpService"):JSONEncode(sc)

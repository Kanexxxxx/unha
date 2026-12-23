local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local TM = require(SSS.Server.World.TrecoModels)
local Trecos = require(RS.Shared.Trecos)
local folder = Instance.new("Folder")
folder.Name = "Lineup"
folder.Parent = workspace
local i = 0
for _, t in Trecos.List do
	local m = TM.build(t.id)
	local col = i % 4
	local row = i // 4
	m:PivotTo(CFrame.new(col * 9, 500, row * 9) * CFrame.Angles(0, math.rad(180), 0))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored = true end
	end
	m.Parent = folder
	local cf, size = m:GetBoundingBox()
	print("TRECO", t.id, math.floor(size.X*10)/10, math.floor(size.Y*10)/10, math.floor(size.Z*10)/10, math.floor(cf.Position.Y*10)/10)
	i += 1
end
return game:GetService("HttpService"):JSONEncode(exportScene({ folder }))

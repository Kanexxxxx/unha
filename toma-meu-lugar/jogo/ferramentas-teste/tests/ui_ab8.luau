require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local N = require(C.Controllers.Nascimento) N.init()
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
local ids = { "arraia","boifitas" }
TM.publishTemplates(ids, {})
local Trecos = require(game.ReplicatedStorage.Shared.Trecos)
local out = {}
for _, id in ids do
	local c = N.build(N.root(), id, Trecos.get(id).rarity, true)
	for q = 0, c.burst, 1 / 10 do c.draw(q) end
	for i, u in { 0.12, 0.3, 0.42, 0.55, 0.66, 0.74, 0.82, 0.92, 2.4 } do
		c.draw(c.real(0.15 + u * 1.15)) task.wait(0.08)
		out["ab_" .. id .. i] = guiRoot(sg)
	end
	c.root:Destroy()
end
return game:GetService("HttpService"):JSONEncode(out)

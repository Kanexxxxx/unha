require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local N = require(C.Controllers.Nascimento) N.init()
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
TM.publishTemplates({ "BICHO" }, {})
local R = require(game.ReplicatedStorage.Shared.Trecos).get("BICHO").rarity
local out = {}
local FPS, A, B = 12, INI, FIM
local c = N.build(N.root(), "BICHO", R, true)
for f = 0, B do
	c.draw(f / FPS)
	if f >= A then
		task.wait()
		out[string.format("vd_%03d", f)] = guiRoot(sg)
	end
end
return game:GetService("HttpService"):JSONEncode(out)

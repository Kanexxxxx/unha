require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local N = require(C.Controllers.Nascimento) N.init()
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
TM.publishTemplates({ "coxinha", "galinha", "gatochoque", "saci", "caixadagua", "boitata" }, {})
local out = {}
for i, q in { { "coxinha", "comum", true, 2.6 }, { "galinha", "raro", true, 2.6 }, { "gatochoque", "epico", false, 2.6 }, { "saci", "lendario", true, 0.8 }, { "caixadagua", "lendario", true, 3.6 }, { "boitata", "mitico", true, 3.9 } } do
	local c = N.build(N.root(), q[1], q[2], q[3])
	c.draw(q[4])
	task.wait(0.2)
	out["ns_" .. i] = guiRoot(sg)
	c.root:Destroy()
end
N._note("coxinha", "comum") task.wait(0.8)
out.ns_7 = guiRoot(sg)
return game:GetService("HttpService"):JSONEncode(out)

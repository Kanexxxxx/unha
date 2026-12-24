require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local N = require(C.Controllers.Nascimento) N.init()
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
TM.publishTemplates({ "mapinguari", "coxinha", "gatochoque" }, {})
local out = {}
local function foto(nome, id, r, first, tempos)
	local c = N.build(N.root(), id, r, first)
	local antes = 0
	for i, t in tempos do
		for q = antes, t, 1 / 20 do c.draw(q) end
		antes = t c.draw(t) task.wait(0.1)
		out[nome .. i] = guiRoot(sg)
	end
	c.root:Destroy()
end
foto("fm_", "mapinguari", "mitico", true, { 0.95, 1.5, 2.1, 2.84, 3.4, 4.8, 5.23, 5.3, 5.7, 5.95, 6.6, 9.8 })
foto("fc_", "coxinha", "comum", true, { 0.2, 0.55, 2.8 })
foto("fg_", "gatochoque", "epico", true, { 2.8 })
N._note("gatochoque", "raro") task.wait(0.8)
out.fn_1 = guiRoot(sg)
return game:GetService("HttpService"):JSONEncode(out)

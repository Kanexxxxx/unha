require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local N = require(C.Controllers.Nascimento) N.init()
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
TM.publishTemplates({ "saci", "lua", "boitata", "gatochoque", "mula", "potefeijao" }, {})
local out = {}
local Parto = require(C.Lib.Parto)
local Cfg = require(game.ReplicatedStorage.Shared.Config)
local Trecos = require(game.ReplicatedStorage.Shared.Trecos)
for i, id in { "saci", "lua", "boitata", "gatochoque", "mula", "potefeijao" } do
	local r = Trecos.get(id).rarity
	local n = Cfg.RarityOrder[r]
	local c = N.build(N.root(), id, r, true)
	c.draw(Parto.plano(id, n, false).abre + (({ 0, 0, 0, 3.75, 5.2 })[n]) + 1.5)
	task.wait(0.2)
	print("LOG", id, r)
	out["nv_" .. i] = guiRoot(sg)
	c.root:Destroy()
end
return game:GetService("HttpService"):JSONEncode(out)

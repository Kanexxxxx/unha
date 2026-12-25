local RS = game:GetService("ReplicatedStorage")
local Net = require(RS.Shared.Net)
Net.init()
local Client = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(Client.Lib.Ui)
local out = {}
local function host(name: string): SurfaceGui
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = Vector3.new(16, 8, 1)
	p.Position = Vector3.new(0, 500 + #out * 20, 0)
	p.Parent = workspace
	local sg = Instance.new("SurfaceGui")
	sg.Name = name
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.CanvasSize = Vector2.new(844, 390)
	sg.Parent = p
	return sg
end
local sg = host("hud")
Ui.setTestHost(sg)
local State = require(Client.Controllers.State)
local Hud = require(Client.Controllers.Hud)
local Shop = require(Client.Controllers.Shop)
local Daily = require(Client.Controllers.Daily)
local Fx = require(Client.Controllers.Fx)
local Tutorial = require(Client.Controllers.Tutorial)
Hud.init()
Shop.init()
Daily.init()
Fx.init()
Tutorial.init()
local Mapa = require(Client.Controllers.Mapa)
Mapa.init()
local Ring = require(Client.Controllers.Ring)
Ring.init()
local view = {
	coins = 12840, force = 3412, pique = 860, rebirths = 1, rebirthCost = 15000, mult = 1.5, piqueMult = 1.5, slotCount = 5,
	glove = "panodeprato", shoe = "escola", owned = { la = true, panodeprato = true, dedo = true, escola = true }, album = { coxinha = 3, chinelo = 1, ventilador = 1, saci = 1 },
	missions = {
		{ id = "chocar3", progress = 2, goal = 3, reward = 240, force = 64 },
		{ id = "gamba5", progress = 1, goal = 8, reward = 352, force = 128 },
		{ id = "roubo1", progress = 0, goal = 1, reward = 480, force = 160 },
	},
	stats = {}, dailyStreak = 2, dailyReady = true, dailyNextReward = 80, tutorialDone = false, passes = {}, nestIndex = 3,
}
State.profile = view :: any
State.ProfileChanged:fire(view, nil)
Hud.start()

local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
do local ids, ovos = {}, {} for _, d in require(game.ReplicatedStorage.Shared.Trecos).List do table.insert(ids, d.id) end
for _, o in require(game.ReplicatedStorage.Shared.Ovos).List do table.insert(ovos, o.id) end TM.publishTemplates(ids, ovos) end
local mo = game.ReplicatedStorage.Moldes
mo.Parent = game.ReplicatedStorage


local R = require(Client.Controllers.Renascer) R.init()
local pr = State.profile :: any
pr.coins = 9000000 pr.rebirthCost = 4000000 pr.force = 152340 pr.pique = 16700 pr.fichas = 7 pr.nestLevel = 2 pr.album = { coxinha = 3, chinelo = 1, ventilador = 1, saci = 1 }
_G.pr=pr


local function shot(name) task.wait(0.8) out[name] = guiRoot(sg) end
R.abre() for i=1,120 do R.rodar(1/30,i/30) end R.pose(0.02,-1,0.4) shot("r_pode") R.pose(0.8,-1,0.4) shot("r_racha") Ui.closeModal(true) task.wait(0.3)
pr.coins = 12840 pr.rebirthCost = 30000 pr.rebirths = 0 pr.force = 340 pr.pique = 86 R.abre() for i=1,120 do R.rodar(1/30,i/30) end R.pose(0,-1,1) shot("r_falta") Ui.closeModal(true) task.wait(0.3)
return game:GetService("HttpService"):JSONEncode(out)

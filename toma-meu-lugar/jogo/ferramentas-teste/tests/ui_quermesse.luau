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

local mo = Instance.new("Folder") mo.Name = "Moldes"
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
for _, o in require(game.ReplicatedStorage.Shared.Ovos).List do local e = TM.eggOf(o.id, o.rarity) e.Name = "Ovo_" .. o.id e.Parent = mo end
mo.Parent = game.ReplicatedStorage
local info = require(game.ServerScriptService.Server.World.Arraial).build(workspace)
local Q = require(Client.Controllers.Quermesse) pcall(Q.init) Q.setup(info.model)
local pr = State.profile
if pr then pr.fichas = 7 pr.coins = 12800 pr.album = pr.album or {} pr.album.chinelo = 3 pr.album.panela = 1 pr.album.picole = 1 pr.album.capivara = 1 pr.album.galinha = 2 end
Q.openEggs() task.wait(1) out.q_ovo = guiRoot(sg) Ui.closeModal(true) task.wait(0.3)
Q._setWheel(-108) Q.openWheel() task.wait(0.8) out.q_roda1 = guiRoot(sg)
Q._setWheel(-288 + 9) Q._showPrize(require(game.ReplicatedStorage.Shared.Quermesse).Wheel[9]) task.wait(0.6) out.q_roda2 = guiRoot(sg) Ui.closeModal(true) task.wait(0.3)
Q.openPot("moringa3") task.wait(0.8) out.q_pote = guiRoot(sg)
return game:GetService("HttpService"):JSONEncode(out)

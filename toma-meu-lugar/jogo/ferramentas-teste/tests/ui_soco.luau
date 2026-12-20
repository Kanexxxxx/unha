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
task.wait(0.3)
Hud.setActionMode("steal")
Hud.setCombo(2)
Hud.toast("Ana_Lua está roubando do seu ninho!", Ui.Colors.Tomato)
Hud.toast("Caiu um ovo LENDÁRIO! Corre!", Ui.Colors.Lendario)
task.wait(2.6)
out.s_hud = guiRoot(sg)
Hud.missionDone("Choque 3 ovos", 240, 64)
task.wait(0.6)
out.s_mission = guiRoot(sg)
task.wait(2.5)
Shop.open()
task.wait(0.8)
out.s_shop = guiRoot(sg)
Ui.closeModal(true)
task.wait(0.4)
Hud.menu.daily()
task.wait(0.8)
out.s_daily = guiRoot(sg)
Ui.closeModal(true)
task.wait(0.4)
Hud.menu.rebirth()
task.wait(0.8)
out.s_rebirth = guiRoot(sg)
Ui.closeModal(true)
task.wait(0.4)
Fx.reveal("saci", "lendario", true)
task.wait(1.2)
out.s_reveal = guiRoot(sg)
task.wait(4)
Fx.banner("LADRÃO NO SEU NINHO!", "Corre lá e dá um soco nele!", Ui.Colors.Tomato, 4)
task.wait(0.8)
out.s_banner = guiRoot(sg)
return game:GetService("HttpService"):JSONEncode(out)

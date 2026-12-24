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

local Ficha = require(Client.Controllers.Ficha) Ficha.init()
local nada = { FireServer = function() end } local ev = Net.event; (Net :: any).event = function(n) return if n == "Top" then nada else ev(n) end
local R = require(Client.Controllers.Ranking) R.init()
local Fama = require(RS.Shared.Fama)
local pr = State.profile :: any
local agora = 1782400000 R._relogio(function() return agora end)
pr.paginas = {} pr.album = { coxinha = 6, chinelo = 3, ventilador = 2, saci = 1, tucano = 2 } pr.stats = { intercepts = 4, kings = 2 }
pr.semana = { n = Fama.semana(agora), pontos = { feira = 37 }, velhaN = 0, velha = {} }
local N = { "lua_cheia22", "Bia da Mooca", "ThiagoZerado", "Nina", "o_brabo_do_ovo", "Caju", "MariaClaraDosSantos", "ze", "Pipoca Doce", "Rafa" }
local function lista(n, topo, passo) local o = {} for i = 1, n do o[i] = { u = 900000000000 + (i * 3) % 10, n = N[i], v = math.floor(topo * passo ^ (i - 1)) } end return o end
R._chegou({ mundo = lista(10, 48210, 0.71), brasil = lista(6, 9120, 0.6), feira = lista(2, 121, 0.7), sertao = {} }, nil)
local function shot(name) task.wait(2.2) out[name] = guiRoot(sg) end
R.open("mundo") shot("r_mundo") R.escolhe("feira") shot("r_feira") R.escolhe("sertao") shot("r_vago")
Ui.closeModal(true) task.wait(0.4)
Hud.menu.more() task.wait(0.8) out.r_gaveta = guiRoot(sg)
return game:GetService("HttpService"):JSONEncode(out)

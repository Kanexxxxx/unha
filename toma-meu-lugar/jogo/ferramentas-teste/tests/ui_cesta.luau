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
local Usos = require(Client.Controllers.Usos) Usos.init() local Cesta = require(Client.Controllers.Cesta) Cesta.init()
local pr = State.profile :: any
pr.coins = 30000 pr.fichas = 7 pr.nestLevel = 2 pr.nestCost = 12000 pr.sack = 1 pr.sackCost = 14000 pr.carryMax = 2 pr.bagSize = 40 pr.correio = 3 pr.aura = "" pr.mate = "coxinha" pr.doors = {} pr.islands = {}
pr.owned.ac_palha = true pr.owned.ac_oculos = true pr.owned.au_varal = true
pr.pets = { coxinha = { nome = "Tia Lourdes", acess = "palha", aura = "" } }
pr.bag = { { kind = "egg", id = "comum", left = 20 }, { kind = "egg", id = "comum", left = 12 }, { kind = "treco", id = "chinelo", left = 0 }, { kind = "treco", id = "coxinha", left = 0 }, { kind = "treco", id = "saci", left = 0 }, { kind = "treco", id = "ventilador", left = 0 } }
pr.achados = { banana = 3, manga = 1, garapa = 7, feijao = 2, pinhao = 0, lasca = 1, ipe = 4, ervilha = 1, dente = 0, pimenta = 2, semente = 1, agulha = 1 } pr.cesta = { garapa = 5, caco = 4 }
State.ProfileChanged:fire(pr, nil)
local function shot(name) task.wait(1.1) out[name] = guiRoot(sg) end
Cesta.poe("garapa") Usos.pronto.garapa = os.clock() + 6 Usos.ativo.garapa = { de = os.clock() - 5, ate = os.clock() + 20 } Usos.ativo.ipe = { de = os.clock() - 5, ate = os.clock() + 50 } Usos.ativo.abacaxi = { de = os.clock() - 40, ate = os.clock() + 20 }
Cesta.poe("garapa") shot("c_hud")
Usos.pronto.pimenta = os.clock() + 9
Cesta.open() Cesta.escolhe("semente") shot("c_semente")
Cesta.escolhe("cogumelo") shot("c_sem")
Cesta.open("cesta_dono") shot("c_dono") Cesta.open("cesta_feira") shot("c_feira")
Ui.closeModal(true) task.wait(0.4)
Shop.open() for _, b in sg:GetDescendants() do if b:IsA("TextLabel") and b.Text == "ROBUX" then print(b:GetFullName()) end end
return game:GetService("HttpService"):JSONEncode(out)

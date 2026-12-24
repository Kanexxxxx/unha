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
local Mochila = require(Client.Controllers.Mochila) Mochila.init()
local pr = State.profile :: any
pr.coins = 30000 pr.fichas = 7 pr.nestLevel = 2 pr.nestCost = 12000 pr.sack = 1 pr.sackCost = 14000 pr.carryMax = 2 pr.bagSize = 40 pr.correio = 3 pr.aura = "" pr.mate = "coxinha" pr.doors = {} pr.islands = {}
pr.owned.ac_palha = true pr.owned.ac_oculos = true pr.owned.au_varal = true
pr.pets = { coxinha = { nome = "Tia Lourdes", acess = "palha", aura = "" } }
pr.bag = { { kind = "egg", id = "comum", left = 20 }, { kind = "egg", id = "comum", left = 12 }, { kind = "treco", id = "chinelo", left = 0 }, { kind = "treco", id = "coxinha", left = 0 }, { kind = "treco", id = "saci", left = 0 }, { kind = "treco", id = "ventilador", left = 0 } }
local itens = Instance.new("Folder") itens.Name = "Itens" itens.Parent = workspace
local n = 0
for _, id in { "coxinha", "panela", "gatochoque" } do n += 1 local m = Instance.new("Model") m:SetAttribute("Kind", "treco") m:SetAttribute("Id", id) m:SetAttribute("Nest", 3) m:SetAttribute("Slot", n) m:SetAttribute("State", "slot") m.Parent = itens end
local function shot(name) task.wait(0.8) out[name] = guiRoot(sg) end
shot("n_hud")
Mochila.open() shot("n_mochila") Ui.closeModal(true) task.wait(0.3)
Ficha.open("coxinha") shot("n_ficha") Ui.closeModal(true) task.wait(0.3)
Ficha.open("") shot("n_aura") Ui.closeModal(true) task.wait(0.3)
Shop.open("casa") shot("n_casa") Shop.open("acess") shot("n_acess") Shop.open("aura") shot("n_auras") Shop.open("robux") shot("n_robux") Ui.closeModal(true) task.wait(0.3)
Hud.setPigeon(3) Hud.setActionMode("drop") Fx.banner("INTERCEPTE!", "Ana_Lua achou Ovo de Trovão. Derrube e fique com ele", Color3.fromRGB(255, 186, 30), 5) Hud.toast("Na sacola: 1 de 2")
shot("n_aviso")
local Album = require(Client.Controllers.Album) Album.init()
for i, d in require(game.ReplicatedStorage.Shared.Trecos).List do if i % 3 ~= 0 then pr.album[d.id] = i end end
Album.open() shot("n_album")
local g = sg:FindFirstChildWhichIsA("ScrollingFrame", true) for _, q in sg:GetDescendants() do if q:IsA("ScrollingFrame") and q:FindFirstChild("boiuna") then q.CanvasPosition = Vector2.new(0, 9999) end end
shot("n_album2") Ui.closeModal(true) task.wait(0.3)
Ficha.open("mapinguari") shot("n_ficha2")
return game:GetService("HttpService"):JSONEncode(out)

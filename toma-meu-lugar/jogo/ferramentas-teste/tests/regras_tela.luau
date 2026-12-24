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
-- regras de tela da auditoria: X05 (estante), X06 (moeda), X07 (Robux morto), X13 (janela aberta não protege), X17 (movimento reduzido)
local T, F = 0, 0
local function t(n, ok, x) T += 1 if not ok then F += 1 print("FALHOU", n, x) end end
local Mochila = require(Client.Controllers.Mochila) Mochila.init()
local Shake = require(Client.Lib.Shake)
local Trecos = require(game.ReplicatedStorage.Shared.Trecos)
local Config = require(game.ReplicatedStorage.Shared.Config)
pr.bag = {} for i, d in Trecos.List do if i <= 36 then table.insert(pr.bag, { kind = "treco", id = d.id, left = 0 }) end end
for _, x in { { "comum", 20 }, { "raro", 5 }, { "epico", 70 } } do table.insert(pr.bag, { kind = "egg", id = x[1], left = x[2] }) end
Mochila.open()
for i, m in Mochila._modos do
	local ok, e = pcall(Mochila.modo, i) t("ordem " .. m.id .. " desenha", ok, e)
	local l = Mochila._ordem(pr) t("ninguém some em " .. m.id, #l == #pr.bag, #l)
	local errou = 0
	for k = 2, #l do
		local a, b = l[k - 1], l[k]
		local da, db = Trecos.get(a.id), Trecos.get(b.id)
		local ia, ib = if a.kind == "treco" then da.income else 0, if b.kind == "treco" then db.income else 0
		if m.id == "renda" and ia < ib then errou += 1 end
		if m.id == "ovos" and (a.kind ~= "egg" and b.kind == "egg" or a.kind == "egg" and b.kind == "egg" and a.left > b.left) then errou += 1 end
		if m.id == "raridade" and a.kind == "treco" and b.kind == "treco" and Config.RarityOrder[da.rarity] < Config.RarityOrder[db.rarity] then errou += 1 end
	end
	t("ordem certa " .. m.id, errou == 0, errou)
end
Mochila.modo(1)
t("janela aberta", Ui.anyModalOpen())
Fx.testUserId = 77 Fx._handlers.punch({ at = Vector3.new(0, 50, 0), speed = 40, dir = Vector3.xAxis, victim = 77, userId = 5 })
t("apanhou: janela sai da frente", not Ui.anyModalOpen())
Mochila.open() Fx._handlers.punch({ at = Vector3.new(0, 50, 0), speed = 40, dir = Vector3.xAxis, victim = 78, userId = 5 })
t("soco nos outros não fecha a sua janela", Ui.anyModalOpen()) Ui.closeModal(true) task.wait(0.3)
local function visivel(g) local a = g while a and a ~= sg do if a:IsA("GuiObject") and not a.Visible then return false end a = a.Parent end return true end
local function textos(padrao) local l = {} for _, d in sg:GetDescendants() do if (d:IsA("TextLabel") or d:IsA("TextButton")) and not d:FindFirstAncestor("Moeda") and visivel(d) and string.find(string.upper(d.Text), padrao) then table.insert(l, d.Text) end end return l end
for _, id in { "semente", "cogumelo", "garapa" } do
	Cesta.open() Cesta.escolhe(id) task.wait(0.1)
	t("sem Robux morto em " .. id, #textos("ROBUX") == 0, table.concat(textos("ROBUX"), ","))
	t("diz onde achar " .. id, #textos("BATA") == 1, #textos("BATA"))
end
Cesta._mostraTudo = true Cesta.open() Cesta.escolhe("garapa") t("quando houver produto, a venda aparece", #textos("ROBUX") > 0) Cesta._mostraTudo = false
Ui.closeModal(true) task.wait(0.3)
for _, a in { "glove", "shoe", "acess", "aura", "casa" } do Shop.open(a) task.wait(0.1) t("sem cifrão solto em " .. a, #textos("%$") == 0, table.concat(textos("%$"), ",")) end
local b = Ui.button(sg, { text = "$ 55K", size = UDim2.fromOffset(180, 40) })
t("moeda no botão", b.face:FindFirstChild("Moeda") ~= nil and b.label.Text == "55K", b.label.Text)
b.setText("FALTAM 30") t("moeda some sem preço", not b.face.Moeda.Visible) b.setText("$ 9") t("e volta", b.face.Moeda.Visible)
t("movimento reduzido responde", typeof(Shake.calmo()) == "boolean")
print("TOTAL", T, "falhas", F)

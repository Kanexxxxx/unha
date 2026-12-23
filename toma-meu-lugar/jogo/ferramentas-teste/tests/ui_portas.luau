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

-- portas de mentira nos lugares de verdade, só para o mapa desenhar
local Continente = require(game.ReplicatedStorage.Shared.Continente)
local pl = Instance.new("Folder") pl.Name = "Plantio" pl.Parent = workspace
local function fake(id, x, z)
	local m = Instance.new("Model") m.Name = "Porta_" .. id m:SetAttribute("Regiao", id)
	local p = Instance.new("Part") p.Name = "Vao" p.Anchored = true p.Size = Vector3.new(7.25, 11.5, 0.4) p.Position = Vector3.new(x, 6, z) p.Parent = m m.PrimaryPart = p m.Parent = pl
	return p
end
for i, g in Continente.List do local a = math.rad(22.5 + (i - 1) * 45) fake(g.id, math.cos(a) * 344, math.sin(a) * 344) end
local gapQ = fake("quintal", -30, 67)
local prof = State.profile
if prof then prof.doors = { feira = true, igarape = true, freezer = true } prof.mate = "tucano" end
local Portas = require(Client.Controllers.Portas)
pcall(Portas.init)
Portas.shell(0.55, "freezer")
task.wait(0.5)
out.p_casca1 = guiRoot(sg)
Portas.shell(1, "freezer")
task.wait(0.3)
out.p_casca2 = guiRoot(sg)
Portas.shell(0, "freezer")
Mapa.travel("quintal")
task.wait(0.8)
out.p_mapa = guiRoot(sg)
Ui.closeModal(true)
task.wait(0.3)
-- o ovo estrelado do vão, visto de frente
for i, id in { "quintal", "freezer", "mata" } do
	local box = Instance.new("Frame") box.Name = "Vao" .. i box.Size = UDim2.fromOffset(188, 299) box.Position = UDim2.fromOffset(60 + i * 200, 40) box.BackgroundTransparency = 1 box.ClipsDescendants = true box.ZIndex = 99 box.Parent = sg
	local g, f = Portas._egg(gapQ, Enum.NormalId.Front, ({ Color3.fromRGB(255, 186, 40), Color3.fromRGB(150, 220, 255), Color3.fromRGB(190, 214, 60) })[i])
	Portas._drawEgg(f, i * 2.1, 1.1)
	for _, c in g:GetChildren() do c.Parent = box end
end
task.wait(0.3)
out.p_vao = guiRoot(sg)
return game:GetService("HttpService"):JSONEncode(out)

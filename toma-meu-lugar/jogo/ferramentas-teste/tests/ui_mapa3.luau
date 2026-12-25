local RS = game:GetService("ReplicatedStorage")
local Net = require(RS.Shared.Net)
Net.init()
require(game:GetService("ServerScriptService").Server.Systems.World).init() pcall(function() require(game:GetService("ServerScriptService").Server.Systems.Quermesse).init() require(game:GetService("ServerScriptService").Server.Systems.Moradores).init() require(game:GetService("ServerScriptService").Server.Systems.Passeio).init() end)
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
	stats = {}, dailyStreak = 2, dailyReady = true, dailyNextReward = 80, tutorialDone = false, passes = {}, nestIndex = 3, doors = { feira = true, mata = true, sertao = true }, marcos = { orelhao = 1, osso = 1, sebo = 1, jacare = 1, pinguim = 1 },
}
(view :: any).moradores={chica=2,toninho=1,dirce=0,tiao=3,nevinha=1,caldo=0,severino=4,zefa=1} (view :: any).achados={feijao=9,cebola=9,ipe=9,palito=1,dente=9,manga=1}
State.profile = view :: any
State.ProfileChanged:fire(view, nil)
Hud.start()
workspace:SetAttribute("ArcoA", Vector3.new(320, 10, 300))
workspace:SetAttribute("ArcoB", Vector3.new(-120, 10, 420))
task.wait(0.4)
Mapa._frame(1)
Hud.setActionMode("steal")
Hud.setCombo(2)
Hud.toast("Ana_Lua está roubando do seu ninho!", Ui.Colors.Tomato)
Hud.toast("Caiu um ovo LENDÁRIO! Corre!", Ui.Colors.Lendario)
Mapa.announce("chuva")
Mapa.showPlace("igarape")
task.wait(1)
out.m_hud = guiRoot(sg)
Hud.menu.more()
Hud.missionDone("Choque 3 ovos", 240, 64)
task.wait(0.8)
out.m_gaveta = guiRoot(sg)
Hud.menu.more()
task.wait(3)
local fig=require(RS.Shared.Retratos) Mapa.pessoas=function() return {{id=101,nome="Beto",at=Vector3.new(6,10,40),amigo=true},{id=102,nome="Ana_Lua",at=Vector3.new(14,10,48),amigo=false},{id=103,nome="Juca",at=Vector3.new(700,10,-420),amigo=true}} end
Mapa.open()
task.wait(0.8)
Mapa._frame(1) do local k=0 for _,c in sg:GetDescendants() do if c.Name=='Pessoa' and c.Visible then local im=c:FindFirstChildOfClass('ImageLabel') k+=1 im.Image=require(RS.Shared.Arte).gente_mapa im.ImageRectSize=Vector2.new(256,256) im.ImageRectOffset=Vector2.new((k%4)*256,256) end end end

out.m_mapa = guiRoot(sg)
return game:GetService("HttpService"):JSONEncode(out)

local RS = game:GetService("ReplicatedStorage")
local Net = require(RS.Shared.Net)
Net.init()
require(game:GetService("ServerScriptService").Server.Systems.World).init() pcall(function() require(game:GetService("ServerScriptService").Server.Systems.Quermesse).init() require(game:GetService("ServerScriptService").Server.Systems.Moradores).init() require(game:GetService("ServerScriptService").Server.Systems.Passeio).init() end)
local Client = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(Client.Lib.Ui)
local out = {} local ok,bad=0,0 local function T(n,c,x) if c then ok+=1 else bad+=1 print("FALHOU",n,x) end end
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
Hud.menu.more()
Hud.missionDone("Choque 3 ovos", 240, 64)
task.wait(0.8)
Hud.menu.more()
task.wait(3)
Mapa.open()
task.wait(0.8)
Mapa._frame(1)


local G=require(RS.Shared.Moradores)
local mapa=sg:FindFirstChild("Desenho",true) T("mapa abriu",mapa~=nil)
local caixas={} local n=0
for _,c in mapa:GetChildren() do local g=string.match(c.Name,"^Gente_(.+)") if g or c.Name=="Quermesse" then n+=1
  T(c.Name.." aparece",c.Visible) table.insert(caixas,{c.Name,Vector2.new(c.Position.X.Scale,c.Position.Y.Scale)*376,12}) end
 if string.sub(c.Name,1,6)=="Porta_" then table.insert(caixas,{c.Name,Vector2.new(c.Position.X.Scale,c.Position.Y.Scale)*376,12}) end end
T("doze pessoas e a quermesse",n==13,n)
for i,a in caixas do for j=i+1,#caixas do local b=caixas[j] if not (string.sub(a[1],1,6)=="Porta_" and string.sub(b[1],1,6)=="Porta_") then T(a[1].." em cima de "..b[1],(a[2]-b[2]).Magnitude>=19,(a[2]-b[2]).Magnitude) end end end
for _,d in G.List do local texto,pronto=Mapa.recadoDe(d) T("recado "..d.id,#texto>10 and #texto<110 and not string.find(texto,"nil"),texto) print("RECADO",pronto,texto) end
local f=mapa:FindFirstChild("Gente_chica") local img=f:FindFirstChildOfClass("ImageLabel") T("chica conhecida",img.ImageColor3==Color3.new(1,1,1)) T("genaro sombra",mapa.Gente_genaro:FindFirstChildOfClass("ImageLabel").ImageColor3~=Color3.new(1,1,1))
-- anda no papel junto com o passeio
local m for _,x in workspace.Moradores:GetChildren() do if x:GetAttribute("Morador")=="caldo" then m=x end end
local p0=mapa.Gente_caldo.Position m:SetAttribute("Andar",string.format("0|%.3f|1",workspace:GetServerTimeNow()-300)) Mapa._frame(1) local p1=mapa.Gente_caldo.Position T("anda no mapa",p0~=p1)
print("TOTAL",ok+bad,"falhas",bad)

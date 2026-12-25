-- fotos: tela do jogo com aviso, fala, botão de ação, bilhete e seta, tudo ao mesmo tempo sem encavalar
require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local Cor = require(game.ReplicatedStorage.Shared.Config).Colors
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 369) sg.Parent = workspace
Ui.setTestHost(sg)
local Hud = require(C.Controllers.Hud) Hud.init()
local Mapa = require(C.Controllers.Mapa) pcall(Mapa.init)
local Recados = require(C.Lib.Recados)
local Balao = require(C.Lib.Balao)
local Tut = require(C.Controllers.Tutorial) Tut.init()
local Cham = require(C.Controllers.Chamado) Cham.init()
local Fx = require(C.Controllers.Fx)
local out = {}
local function foto(n) task.wait(0.7) out[n] = guiRoot(sg) end
Hud.setActionMode("drop") Hud.setPigeon(3)
Tut._liga()
Tut.atualiza({ mao = true, ninho = 0, falta = 0, nasceu = false, socou = false }, false)
local p = Instance.new("Part") p.Anchored = true p.Position = Vector3.new(0, 5, 0) p.Parent = workspace
local pr = Instance.new("ProximityPrompt") pr.Name = "Porta" pr.ActionText = "Viajar" pr.ObjectText = "Porta da Dona Chica" pr.Parent = p
Cham.mostra(pr)
Fx.banner("A PORTA ACORDOU!", "Mata do Assobio: agora dá para voltar de qualquer porta (3/9)", Cor.Turquoise, 9)
foto("av1")
for i = 1, 6 do Hud.toast("Pombo-correio é seu!", Cor.Grass) end
Fx.banner("RENASCEU!", "Agora tudo rende ×1.5. Os Trecos continuam no ninho.", Cor.Pink, 9)
task.wait(1.6)
Tut.atualiza({ mao = false, ninho = 1, falta = 74, nasceu = false, socou = false }, false)
pr.ActionText = "CONVERSAR" pr.ObjectText = "Dona Chica" pr.Name = "Morador" Cham.mostra(nil) Cham.mostra(pr)
foto("av2")
Tut.atualiza({ mao = false, ninho = 0, falta = 0, nasceu = false, socou = false }, true)
Cham.mostra(nil)
Balao.fala(p, "Eu tava aqui na feira desde cedo e não vi nenhuma pipoca azul. Se você achar três, eu te dou uma coisa boa. Mas tem que ser azul de verdade!", { nome = "Severino do Caldo", cor = Cor.Tomato, item = "pipoca", conta = "1/3" })
task.wait(0.4) Balao.toca()
foto("av3")
Balao.toca() Balao.toca()
local R = require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Lib.Recados)
for k, x in { {"LADRÃO NO SEU NINHO!","Um gambá está levando seu ovo! Soca ele!",Cor.Tomato}, {"ESCAPOU!","Ninguém te pegou com Ovo de Trovão",Cor.Grass}, {"CHUVA DE OVOS!","Presente de Ana_Lua para o quintal inteiro",Cor.Sky}, {"PÁGINA COMPLETA!","Quintal: 4 fichas e o ninho rende +5% para sempre",Cor.Egg} } do
	repeat task.wait(0.1) until not R._vivo()
	Fx.banner(x[1], x[2], x[3], 3) task.wait(1.2) foto("av"..(k+3))
end
repeat task.wait(0.1) until not R._vivo()
Hud.toast("Faltam 340 moedas.", Cor.Tomato) task.wait(1) foto("av8")
return game:GetService("HttpService"):JSONEncode(out)

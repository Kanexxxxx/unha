-- toca a cena da roleta do lado do cliente, sem tela: abre, pede, gira, revela, guarda, fecha, e os casos de queda
local SSS = game:GetService("ServerScriptService") local RS = game:GetService("ReplicatedStorage")
local Net = require(RS.Shared.Net) Net.init()
for _, n in { "PlayerData", "Economy", "Monetization", "World", "Nests", "Quermesse" } do local m = require(SSS.Server.Systems[n]) if m.init then pcall(m.init) end end
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local sg = Instance.new("ScreenGui") sg.Parent = game:GetService("StarterGui") Ui.setTestHost(sg)
local T, F = 0, 0
local function t(n, ok, x) T += 1 if not ok then F += 1 print("FALHOU", n, x) end end
local cam = Instance.new("Camera") cam.Parent = workspace workspace.CurrentCamera = cam cam.FieldOfView = 70
local R = require(RS.Shared.Quermesse) local W = require(C.Lib.Rodas) local Ro = require(C.Controllers.Roleta) local State = require(C.Controllers.State) local Palco = require(C.Lib.Palco) local Ceu = require(RS.Shared.Ceu)
local Moldes = Instance.new("Folder")
require(SSS.Server.World.TrecoModels).publishTemplates({}, { "comum", "raro", "epico", "lendario" })
Ro._constroi() Ro.monta(workspace:FindFirstChild("Quermesse", true))
local ligado = false Ro._liga = function(on) ligado = on end
local mandou = {} local ev = Net.event Net.event = function() return { FireServer = function(_, ...) table.insert(mandou, { ... }) end } end
State.profile = { rebirths = 0, fichas = 9, gratis = {} }
local function passo(dur) local a = os.clock() local n, err = 0, nil while os.clock() - a < dur do local ok, e = pcall(function() Ro.step(os.clock()) if ligado then Ro._quadro() end end) if not ok then err = e end n += 1 task.wait() end return err end
local s = sg:FindFirstChild("Roleta", true) or sg
local function tem(nome) local x = s:FindFirstChild(nome, true) return x end
local function rot() local out = {} for _, d in s:GetDescendants() do if d:IsA("TextLabel") or d:IsA("TextButton") then table.insert(out, d.Text) end end return table.concat(out, "|") end
Ro.abre("nada") t("roda que não existe não abre", not Ro.aberta())
Ro.abre("tacho") t("abre", Ro.aberta() and Palco.ocupado() and ligado) t("sem erro parada", passo(0.5) == nil, passo(0.1))
Ro.pede() Ro.pede() t("dois toques, um pedido só, de graça", #mandou == 1 and mandou[1][1] == "roda" and mandou[1][2] == "tacho:gratis", #mandou)
Ro.fecha() t("esperando a resposta não fecha", Ro.aberta())
Ro.resposta("roda", { ok = false, why = "teste" }) t("recusa aparece no painel e solta", string.find(rot(), "teste") ~= nil)
State.profile.gratis.tacho = os.time() Ro.pede() t("sem giro de graça pede o pago", #mandou == 2 and mandou[2][2] == "tacho", mandou[2] and mandou[2][2])
Ro.resposta("roda", { ok = true, id = "tacho", slice = 9 }) local e = passo(R.Rodas.tacho.tempo - 1.2) t("gira sem erro", e == nil, e)
t("prêmio feito e ainda não anunciado", workspace:FindFirstChild("PremioDaRoda") ~= nil and not string.find(rot(), "OVO DE CHITA")) t("ponteiro na fatia sorteada", R.sob(R.Rodas.tacho, Ro._mundos.tacho.giro) == 9)
Ro.guarda() t("não dá para guardar antes de ver", workspace:FindFirstChild("PremioDaRoda") ~= nil)
e = passo(0.5) t("luz do dia vai embora no épico", Ceu.cena ~= nil and e == nil, e) passo(1.6)
t("bilhete com o nome", string.find(rot(), "OVO DE CHITA") ~= nil) t("entrega vira texto do bilhete", Ro.resposta("entrega", { kind = "egg", egg = "epico", onde = "mochila" }) == true and string.find(rot(), "está na sua mochila") ~= nil)
Ro.fecha() t("com prêmio na mão o X não fecha", Ro.aberta())
Ro.guarda() t("guardou: some o prêmio e volta a luz", workspace:FindFirstChild("PremioDaRoda") == nil and Ceu.cena == nil) passo(0.3)
Ro.fecha() t("fecha e devolve tudo", not Ro.aberta() and not Palco.ocupado() and not ligado and math.abs(cam.FieldOfView - 70) < 0.1 and cam.CameraType == Enum.CameraType.Custom)
-- Boi trancado, depois aberto, e queda no meio
Ro.abre("boi") Ro.pede() t("Boi trancado não pede", #mandou == 2 and string.find(rot(), "Renasça uma vez") ~= nil) State.profile.rebirths = 1 Ro.pede() t("renasceu: pede de graça", #mandou == 3 and mandou[3][2] == "boi:gratis")
Ro.resposta("roda", { ok = true, id = "boi", slice = 1, gratis = true }) e = passo(2) t("Boi gira sem erro", e == nil, e) Ro.fecha(true) t("morreu no meio: fecha limpo", not Ro.aberta() and not Palco.ocupado() and workspace:FindFirstChild("PremioDaRoda") == nil and Ceu.cena == nil)
t("entrega depois da queda vai para o aviso comum", Ro.resposta("entrega", { kind = "coins", n = 800 }) == false)
Ro.abre("boi") Ro.pede() Ro.fecha(true) Ro.resposta("roda", { ok = true, id = "boi", slice = 8 }) t("resposta atrasada não reabre a tela", not Ro.aberta() and Ro._mundos.boi.gira ~= nil) e = passo(0.6) t("roda de longe gira sozinha", e == nil, e)
Ro.abre("boi") local n0 = #mandou Ro.pede() t("com a roda girando não pede outro", #mandou == n0) Ro.fecha()
for _, x in { {}, { ok = true }, { ok = true, id = "boi", slice = 99 }, { ok = true, id = "x", slice = 1 } } do local ok, er = pcall(Ro.resposta, "roda", x) t("resposta torta não quebra", ok, er) end
Net.event = ev print("TOTAL " .. T .. " falhas " .. F)

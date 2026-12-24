-- a venda e a obra: o que o cliente mostra e pede, e o que o servidor aceita
local SSS = game:GetService("ServerScriptService") local RS = game:GetService("ReplicatedStorage")
local Net = require(RS.Shared.Net) Net.init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local sg = Instance.new("ScreenGui") sg.Parent = game:GetService("StarterGui") Ui.setTestHost(sg)
local T, F = 0, 0
local function t(n, ok, x) T += 1 if not ok then F += 1 print("FALHOU", n, x) end end
local Cat = require(RS.Shared.Catalog) local Enf = require(RS.Shared.Enfeites) local Cfg = require(RS.Shared.Config) local Arte = require(RS.Shared.Arte) :: any
local State = require(C.Controllers.State) local Shop = require(C.Controllers.Shop) local Ficha = require(C.Controllers.Ficha) local Hud = require(C.Controllers.Hud)
Hud.init() Ficha.init() Shop.init()
local mandou = {} local ev = Net.event Net.event = function(n) return { FireServer = function(_, ...) table.insert(mandou, { n, ... }) end } end
local v: any = { coins = 1000, force = 0, pique = 0, rebirths = 0, rebirthCost = 1, mult = 1, piqueMult = 1, slotCount = 4, glove = "la", shoe = "chinelo", owned = { la = true }, album = { coxinha = 1 }, missions = {}, stats = {}, passes = {}, islands = {}, doors = {}, mate = "", fichas = 0, gratis = {}, bag = {}, bagSize = 40, nestLevel = 1, nestCost = 3000, sack = 0, sackCost = 5000, carryMax = 1, pets = { coxinha = { nome = "", acess = "", aura = "" } }, aura = "", correio = 0, moradores = {}, achados = {}, cesta = {}, paginas = {}, nestIndex = 1 }
State.profile = v
local function muda() State.ProfileChanged:fire(v, nil) task.wait() end
local function txt() local o = {} for _, d in sg:GetDescendants() do if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then table.insert(o, d.Text) end end return table.concat(o, "|") end
local function tem(p) return string.find(txt(), p, 1, true) ~= nil end
local function acha(n) return sg:FindFirstChild(n, true) end
local vistos = {}
for _, a in { { "glove", #Cat.Gloves }, { "shoe", #Cat.Shoes }, { "casa", 9 }, { "acess", #Enf.Acessorios - 1 }, { "aura", #Enf.Auras } } do
	Shop.open(a[1]) t("a venda existe", sg:FindFirstChild("Shop", true) ~= nil or acha("Estante") ~= nil) local n = 0
	for _, d in acha("Estante"):GetChildren() do if string.sub(d.Name, 1, 2) == "M_" then n += 1 end end
	t("aba " .. a[1] .. " completa", n == a[2], n .. " de " .. a[2])
end
t("sem ID de Robux, a aba não aparece", not Shop.temRobux() and not acha("Aba_robux").Visible)
Shop.open("robux") t("pedir Robux cai nas luvas", tem("LUVAS") and acha("M_la") ~= nil)
-- luva mais cara do que o bolso
local cara = Cat.Gloves[#Cat.Gloves] Shop.open("glove", cara.id)
t("diz quanto falta, por extenso", tem(`Faltam {Ui.fmt(cara.price - 1000)} moedas.`), txt())
t("compara com a de hoje", tem("(hoje ×"))
v.coins = 2000 muda() t("a conta anda quando a moeda pinga", tem(`Faltam {Ui.fmt(cara.price - 2000)} moedas.`))
v.coins = cara.price muda() t("deu: some o aviso", not tem("Faltam"))
Shop.open("glove", "la") t("a que está na mão não vende", tem("USANDO"))
v.owned.panodeprato = true v.glove = "la" muda() Shop.open("glove", "panodeprato") t("a sua se calça", tem("CALÇAR A LUVA"))
v.owned[cara.id] = true muda() t("carimbo quando a compra chega", acha("Carimbo") ~= nil and tem("É SEU!"))
-- casa
v.coins = 1e6 Shop.open("casa", "ninho2") muda() t("reforma mostra antes e depois", acha("Nicho") ~= nil and tem("+1 vaga  (hoje 4)") and tem("HOJE"))
v.nestCost = 0 v.nestLevel = 7 muda() t("obra pronta: nada para reformar", tem("FEITA") and not tem("DEPOIS")) v.nestCost = 3000 v.nestLevel = 1
v.sackCost = 0 v.sack = 2 v.carryMax = 3 muda() Shop.open("casa", "sacola") t("sacola no máximo", tem("A MAIOR QUE TEM") and tem(Cat.sacola(2).name))
Shop.open("casa", "pombo") for _, n in { 1, 5, 10 } do t("lote " .. n, acha("Lote" .. n) ~= nil) end
for _, a in Enf.Acessorios do if a.feito then continue end Shop.open("acess", a.id) t("frase de " .. a.id, tem(a.line) and not vistos[a.line]) vistos[a.line] = true end
Ui.closeModal(true) Ficha.open("coxinha", "coroa") t("ficha abre provando a coroa", tem("Coroa de tampinha")) Ui.closeModal(true)
Net.event = ev
for n = 1, 7 do t("foto do ninho " .. n, Arte["nf_" .. n] ~= nil) end

------------------------------------------------------------------ a obra
local cam = Instance.new("Camera") cam.Parent = workspace workspace.CurrentCamera = cam cam.FieldOfView = 70 cam.CFrame = CFrame.new(0, 30, 60)
local TM = require(SSS.Server.World.TrecoModels) TM.loadMeshes()
local NM = require(SSS.Server.World.NestModel) local R = require(C.Controllers.Reforma) local Palco = require(C.Lib.Palco) local Ceu = require(RS.Shared.Ceu) R.init()
local info = NM.build(workspace, 1, CFrame.new(40, 0, 20) * CFrame.Angles(0, 0.7, 0))
t("ninho diz onde está o centro", typeof(info.model:GetAttribute("Eixo")) == "CFrame")
for n = 2, 7 do
	NM.level(info, n)
	local antes = {} for _, d in info.model["R" .. n]:GetDescendants() do if d:IsA("BasePart") then antes[d] = { d.CFrame, d.Size, d.Transparency } end end
	local ok = R.comeca(info.model, n, info.frame) t("obra " .. n .. " começa", ok and Palco.ocupado() and cam.CameraType == Enum.CameraType.Scriptable)
	t("uma obra por vez", R.comeca(info.model, n, info.frame) == false)
	local t0, err, noite, placa = os.clock(), nil, false, false
	-- acelera: anda no relógio da cena sem esperar
	for k = 0, 300 do local o, e = pcall(R._passo, t0 + k * 0.04) if not o then err = e break end if Ceu.cena then noite = true end if acha("Tabuleta").Visible then placa = true end if not R.viva() then t("obra " .. n .. " dura pouco", k * 0.04 < 7 and k * 0.04 > 3, k * 0.04) break end end
	t("obra " .. n .. " sem erro", err == nil, err) t("obra " .. n .. " acabou e devolveu tudo", not R.viva() and not Palco.ocupado() and Ceu.cena == nil and math.abs(cam.FieldOfView - 70) < 0.1 and cam.CameraType == Enum.CameraType.Custom) t("obra " .. n .. " mostrou a tabuleta", placa) t("só a junina escurece", noite == (n == 5))
	local torta = 0 for d, a in antes do if (d.CFrame.Position - a[1].Position).Magnitude > 0.01 or (d.Size - a[2]).Magnitude > 0.01 or math.abs(d.Transparency - a[3]) > 0.01 then torta += 1 end end t("obra " .. n .. " deixa tudo no lugar", torta == 0, torta)
end
NM.level(info, 3) t("trocou de dono: desmonta o que passou", info.model:FindFirstChild("R4") == nil and info.model:FindFirstChild("R3") ~= nil and info.model:FindFirstChild("R2") ~= nil)
NM.level(info, 1) t("ninho vazio volta ao começo", info.model:FindFirstChild("R2") == nil)
NM.level(info, 2) R.comeca(info.model, 2, info.frame) R._passo(os.clock() + 1.2) R.acaba() t("morreu no meio: devolve tudo", not R.viva() and not Palco.ocupado())
Palco.entra("outra", {}) t("com outra cena na tela a obra não entra", R.comeca(info.model, 2, info.frame) == false) Palco.sai("outra")

------------------------------------------------------------------ servidor: pombo por lote
local Eco = require(SSS.Server.Systems.Economy) local PD = require(SSS.Server.Systems.PlayerData)
local p: any = { coins = 1e6, rebirths = 0, correio = 0, owned = {}, nestLevel = 1, sack = 0, glove = "la", shoe = "chinelo" }
local g, mc = PD.get, PD.markChanged PD.get = function() return p end PD.markChanged = function() end
local fake: any = { UserId = 77, Name = "Ana_Lua", DisplayName = "Ana_Lua" }
local Util = require(SSS.Server.Lib.Util) local al = Util.allow Util.allow = function() return true end
local fogo = Net.event Net.event = function() return { FireClient = function() end, FireAllClients = function() end } end
local pr = Cfg.Courier.Price
local function compra(id) local c0, n0 = p.coins, p.correio pcall(Eco._buy, fake, "pombo", id) return c0 - p.coins, p.correio - n0 end
for _, x in { { "", 1 }, { "1", 1 }, { "5", 5 }, { "10", 10 } } do local g1, n1 = compra(x[1]) t("pombo lote " .. x[1], n1 == x[2] and g1 == pr * x[2], g1 .. "/" .. n1) p.correio = 0 end
for _, x in { "3", "-5", "1e9", "99999", "5 ", "nan" } do local g1, n1 = compra(x) t("lote inventado " .. x, g1 == 0 and n1 == 0, n1) end
p.correio = Cfg.Courier.Max - 2 local g2, n2 = compra("10") t("não passa do máximo nem cobra", g2 == 0 and n2 == 0, n2)
p.correio = 0 p.coins = pr * 4 local g3, n3 = compra("5") t("sem dinheiro para 5 não leva nenhum", g3 == 0 and n3 == 0)
Net.event = fogo Util.allow = al PD.get, PD.markChanged = g, mc
print("TOTAL " .. T .. " falhas " .. F)

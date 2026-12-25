-- telas: letra que cabe e que dá para ler, janela que abre inteira, etiqueta na frente, barulho que não se amontoa
local RS = game:GetService("ReplicatedStorage") local Net = require(RS.Shared.Net) Net.init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local T, F = 0, 0
local function t(n, ok, x) T += 1 if not ok then F += 1 print("FALHOU", n, x) end end
local K = C.Controllers
local State = require(K.State)
local todos: any = {}
for _, n in { "Hud", "Shop", "Daily", "Fx", "Tutorial", "Mapa", "Ring", "Cards", "Ficha", "Mochila", "Album", "Renascer", "Ranking", "Cesta", "Quermesse" } do
	todos[n] = require(K[n]) local ok, e = pcall(todos[n].init) if not ok then print("init", n, e) end
end
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
local Trecos, Ovos = require(RS.Shared.Trecos), require(RS.Shared.Ovos)
do local a, b = {}, {} for _, d in Trecos.List do table.insert(a, d.id) end for _, o in Ovos.List do table.insert(b, o.id) end TM.publishTemplates(a, b) end
local v: any = { coins = 128400, force = 34120, pique = 8600, rebirths = 2, rebirthCost = 150000, mult = 1.5, piqueMult = 1.5, slotCount = 5, glove = "panodeprato", shoe = "escola", owned = { la = true, panodeprato = true, escola = true, ac_palha = true }, album = {}, missions = { { id = "chocar3", progress = 2, goal = 3, reward = 240, force = 64 }, { id = "gamba5", progress = 1, goal = 8, reward = 352, force = 128 }, { id = "roubo1", progress = 0, goal = 1, reward = 480, force = 160 } }, stats = {}, dailyStreak = 2, dailyReady = true, dailyNextReward = 80, tutorialDone = true, passes = {}, nestIndex = 3, fichas = 7, gratis = {}, nestLevel = 2, nestCost = 12000, sack = 1, sackCost = 14000, carryMax = 2, bagSize = 40, correio = 3, aura = "", mate = "coxinha", doors = {}, islands = {}, paginas = {}, moradores = {}, achados = {}, cesta = {}, pets = { coxinha = { nome = "Tia Lourdes do Bairro", acess = "palha", aura = "" } }, bag = { { kind = "egg", id = "comum", left = 20 }, { kind = "treco", id = "saci", left = 0 } } }
for i, d in Trecos.List do v.album[d.id] = i end
State.profile = v State.ProfileChanged:fire(v, nil) pcall(todos.Hud.start)
-- nenhum efeito usa mais disco liso nem bola lisa de neon; cada momento carimba o seu desenho
local Fx = todos.Fx
local Arte = require(RS.Shared.Arte)
local pasta = workspace:FindFirstChild("Efeitos") or workspace:FindFirstChild("Fx")
local a = Vector3.new(300, 60, 300)
local vistos: { [string]: { [number]: boolean } } = {}
local function marcas(nome: string)
	local n = 0
	vistos[nome] = {}
	for _, d in workspace:GetDescendants() do
		if d:IsA("ImageLabel") and d.Image == Arte.ef_marcas then
			n += 1
			vistos[nome][d.ImageRectOffset.Y / 256 * 4 + d.ImageRectOffset.X / 256] = true
		end
	end
	return n
end
local function lisos()
	local l = {}
	for _, d in workspace:GetDescendants() do
		if d:IsA("Part") and d.Material == Enum.Material.Neon and d.Transparency < 1 and (d.Shape == Enum.PartType.Cylinder and d.Size.X < 0.6 and d.Size.Y > 3 or d.Shape == Enum.PartType.Ball and d.Size.X > 1.1) then table.insert(l, d.Name .. " " .. tostring(d.Size)) end
	end
	return l
end
local base = #lisos()
local function momento(nome: string, f: () -> (), quais: { number })
	for _, d in workspace:GetDescendants() do if d:IsA("ImageLabel") and d.Image == Arte.ef_marcas then d:Destroy() end end
	local ok, e = pcall(f)
	t(nome .. " roda", ok, e)
	task.wait(0.12)
	marcas(nome)
	for _, q in quais do t(nome .. " tem a marca " .. q, vistos[nome][q] == true) end
	t(nome .. " sem disco liso", #lisos() <= base, table.concat(lisos(), ", "))
end
local H = Fx._handlers
workspace.CurrentCamera.CFrame = CFrame.lookAt(a + Vector3.new(0, 10, 20), a) workspace.CurrentCamera.Focus = CFrame.new(a)
momento("poeira", function() Fx.puff(a, 4) end, { 0 })
momento("espirro", function() Fx.splash(a, 1) end, { 1 })
momento("estouro", function() Fx.boom(a, Color3.new(1, 0.5, 0)) end, { 3, 13 })
momento("soco", function() H.punch({ at = a, speed = 40, dir = Vector3.xAxis }) end, { 2 })
local function pancada(n) for _, d in workspace:GetDescendants() do if d:IsA("ImageLabel") and d.Image == Arte.ef_pancada and d.ImageRectOffset == Vector2.new(n % 3 * 340, n // 3 * 340) then return true end end return false end
t("soco leva a pancada da lã", pancada(0))
momento("cruzado", function() H.punch({ at = a, speed = 90, cruzado = true, dir = Vector3.xAxis }) end, { 3 })
t("cruzado leva a pancada cruzada", pancada(6))
momento("soco de trovão", function() H.punch({ at = a, speed = 60, glove = "trovao", dir = Vector3.xAxis }) end, { 10 })
t("trovão leva a nuvem", pancada(5))
momento("lançamento", function() H.launch({ from = a, to = a + Vector3.new(20, 0, 0), t = 1, rarity = "raro", egg = "raro" }) end, { 9, 13 })
momento("queda comum", function() H.land({ at = a, rarity = "comum" }) end, { 0 })
momento("queda lendária", function() H.land({ at = a, rarity = "lendario" }) end, { 0, 10 })
momento("raio", function() H.danger({ at = a, kind = "raio" }) end, { 14 })
momento("sumiu", function() H.poof({ at = a }) end, { 15 })
for ev, q in { noite = 6, luar = 5, chuva = 1, tempestade = 10, arcoiris = 11 } do momento("brota " .. ev, function() H.sprout({ at = a, id = "comum", evento = ev }) end, { q }) end
momento("volta para casa", function() H.returned({ from = a, to = a + Vector3.new(10, 0, 0), rarity = "raro", egg = "raro" }) end, {})
task.wait(1.1) marcas("chegou") t("ovo que voltou senta na palha", vistos.chegou[7] == true)
momento("arco-íris", function() H.arcoiris({ at = a }) end, { 11 })
task.wait(2.2)
t("nada sobra depois", marcas("fim") <= 1, marcas("fim"))
print("TOTAL", T, "falhas", F)

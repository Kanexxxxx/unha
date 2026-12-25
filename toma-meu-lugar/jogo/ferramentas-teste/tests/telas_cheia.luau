-- X17: as mesmas telas com número gigante, nome comprido e celular pequeno (667x375).
-- telas: letra que cabe e que dá para ler, janela que abre inteira, etiqueta na frente, barulho que não se amontoa
local RS = game:GetService("ReplicatedStorage") local Net = require(RS.Shared.Net) Net.init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(667, 375) sg.Parent = p
Ui.setTestHost(sg)
local T, F = 0, 0
local function t(n, ok, x) T += 1 if not ok then F += 1 print("FALHOU", n, x) end end
local K = C.Controllers
local State = require(K.State)
local todos: any = {}
for _, n in { "Hud", "Shop", "Daily", "Fx", "Tutorial", "Mapa", "Ring", "Cards", "Ficha", "Mochila", "Album", "Renascer", "Ranking", "Cesta", "Quermesse", "Luva" } do
	todos[n] = require(K[n]) local ok, e = pcall(todos[n].init) if not ok then print("init", n, e) end
end
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
local Trecos, Ovos = require(RS.Shared.Trecos), require(RS.Shared.Ovos)
do local a, b = {}, {} for _, d in Trecos.List do table.insert(a, d.id) end for _, o in Ovos.List do table.insert(b, o.id) end TM.publishTemplates(a, b) end
local v: any = { coins = 987654321098, force = 8888888888, pique = 7777777777, rebirths = 48, rebirthCost = 888888888888, mult = 1.5, piqueMult = 1.5, slotCount = 5, glove = "panodeprato", shoe = "escola", owned = { la = true, panodeprato = true, escola = true, ac_palha = true }, album = {}, missions = { { id = "chocar3", progress = 288, goal = 300, reward = 98765432, force = 64 }, { id = "gamba5", progress = 1, goal = 8, reward = 352, force = 128 }, { id = "roubo1", progress = 0, goal = 1, reward = 480, force = 160 } }, stats = {}, dailyStreak = 2, dailyReady = true, dailyNextReward = 80, tutorialDone = true, passes = {}, nestIndex = 3, fichas = 8888, gratis = {}, nestLevel = 2, nestCost = 987654321, sack = 1, sackCost = 987654321, carryMax = 2, bagSize = 40, correio = 3, aura = "", mate = "coxinha", doors = {}, islands = {}, paginas = {}, moradores = {}, achados = {}, cesta = {}, pets = { coxinha = { nome = "Comandante Quindão I", acess = "palha", aura = "" } }, bag = { { kind = "egg", id = "comum", left = 20 }, { kind = "treco", id = "saci", left = 0 } } }
for i, d in Trecos.List do v.album[d.id] = i end
State.profile = v State.ProfileChanged:fire(v, nil) pcall(todos.Hud.start)
local function mostra(g) local a = g while a and a ~= sg do if a:IsA("GuiObject") and not a.Visible then return false end a = a.Parent end return true end
local function confere(nome, raiz)
	local n = 0
	for _, d in raiz:GetDescendants() do
		if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and d.Text ~= "" and mostra(d) and d.TextTransparency < 0.9 and d.AbsoluteSize.X > 0 then
			n += 1
			local c = d:FindFirstChildOfClass("UITextSizeConstraint")
			local menor = if d.TextScaled then (if c then c.MinTextSize else 0) else d.TextSize
			t(nome .. ": letra legível", menor >= 11, d.Text .. " " .. menor)
			t(nome .. ": cabe", d.TextFits, `"{d.Text}" em {math.floor(d.AbsoluteSize.X)}x{math.floor(d.AbsoluteSize.Y)} letra {menor}`)
		end
	end
	t(nome .. " tem texto", n > 0)
	-- o céu muda com a hora: prova as frases mais compridas, não só a que calhou de estar na tela
	if nome == "mapa" then
		local viu = 0
		for _, d in raiz:GetDescendants() do
			if d:IsA("TextLabel") and mostra(d) then
				local l = if string.find(d.Text, "Vem aí") then { "Vem aí: céu limpo, 9:59", "Vem aí: ventania, 9:59", "Vem aí: temporal, 9:59" } elseif string.find(d.Text, " · ") and string.find(d.Text, " em %d") or d.Text == "Casamento de viúva!" then { "Céu limpo · noite em 9:59", "Temporal · noite em 9:59", "Casamento de viúva!" } else {}
				if #l > 0 then viu += 1 end
				local antes = d.Text
				for _, x in l do d.Text = x task.wait() t("mapa, pior caso: cabe", d.TextFits, x) end
				d.Text = antes
			end
		end
		t("mapa: achou as duas frases do céu", viu == 2, viu)
	end
end
task.wait(0.3) confere("placar", sg.Hud or sg)
local evt = Net.event Net.event = function() return { FireServer = function() end } end
for _, w in {
	{ "presente de hoje", function() v.dailyReady = true v.dailyNext = 7 v.dailyStreak = 6 todos.Hud.menu.daily() end },
	{ "presente quebrado", function() v.dailyNext = 1 v.dailyStreak = 6 todos.Hud.menu.daily() t("sequencia quebrada volta ao dia 1", todos.Daily.dia(v) == 1) end },
	{ "presente aberto", function() v.dailyReady = false v.dailyStreak = 12 todos.Hud.menu.daily() t("depois do setimo fica no setimo", todos.Daily.dia(v) == 7) end },
	{ "postal igarape", function() todos.Luva.abre("igarape") end }, { "postal freezer", function() todos.Luva.abre("freezer") end },
	{ "postal sertao", function() todos.Luva.abre("sertao") end }, { "postal panelao", function() todos.Luva.abre("panelao") end },
	{ "mapa", function() todos.Mapa.open() end }, { "album", function() todos.Album.open() end }, { "mochila", function() todos.Mochila.open() end },
	{ "ficha", function() todos.Ficha.open("coxinha") end }, { "renascer", function() todos.Renascer.abre() end }, { "loja", function() todos.Shop.open("glove") end },
	{ "loja casa", function() todos.Shop.open("casa", "pombo") end }, { "loja aura", function() todos.Shop.open("aura") end }, { "cesta", function() todos.Cesta.open() end },
	{ "carroca", function() todos.Quermesse.openEggs() end }, { "moringa soneca", function() todos.Quermesse.openPot("moringa1") end }, { "moringa vaidosa", function() todos.Quermesse.openPot("moringa2") end }, { "moringa banguela", function() todos.Quermesse.openPot("moringa3") end },
} do
	Ui.closeModal(true) task.wait(0.25)
	local ok, e = pcall(w[2]) t(w[1] .. " abre", ok, e) task.wait(0.6)
	local aberta
	for _, d in sg:GetDescendants() do if d:IsA("Frame") and (string.sub(d.Name, 1, 7) == "Quadro_" or string.sub(d.Name, 1, 6) == "Panel_") and d.Visible then aberta = d end end
	t(w[1] .. " está na tela", aberta ~= nil)
	if aberta then t(w[1] .. " não gira", aberta.Rotation == 0) t(w[1] .. " assentou no meio", (aberta.AnchorPoint - Vector2.new(0.5, 0.5)).Magnitude < 0.02, aberta.AnchorPoint) confere(w[1], aberta) end
end
do -- chance escrita: nunca "0%", e por cento soma cem
	local Q = require(RS.Shared.Quermesse)
	for _, o in Ovos.List do
		local tot, soma, inteiro = 0, 0, true
		for _, e in o.pool do tot += e.w end
		for _, e in o.pool do
			local c = Q.chance(e.w, tot)
			t("chance de " .. e.id .. " no " .. o.id, c ~= "0%" and (string.find(c, "%%$") ~= nil or string.find(c, "^1 em [%d%.]+$") ~= nil), c)
			if string.find(c, "%%$") then soma += tonumber((string.gsub(string.gsub(c, "%%", ""), ",", "."))) :: number else inteiro = false end
		end
		if inteiro then t("soma de " .. o.id, math.abs(soma - 100) < 0.15, soma) end
	end
end
-- álbum: todo nome fica na frente de toda figurinha
Ui.closeModal(true) task.wait(0.25) todos.Album.open() task.wait(1)
local cola = sg:FindFirstChild("Figurinhas", true) local menorNome, maiorFig = 99, 0
for _, d in cola:GetChildren() do if string.sub(d.Name, 1, 5) == "Nome_" then menorNome = math.min(menorNome, d.ZIndex) else maiorFig = math.max(maiorFig, d.ZIndex) end end
t("etiqueta na frente", menorNome > maiorFig, menorNome .. " " .. maiorFig)
local Pag = require(RS.Shared.Paginas)
for i, pg in Pag.List do todos.Album.abrir(i, false) task.wait(0.7) local n = 0 for _, d in cola:GetChildren() do if string.sub(d.Name, 1, 5) == "Nome_" then n += 1 t("album " .. pg.id .. " nome cabe", d:FindFirstChildOfClass("TextLabel").TextFits, d.Name) end end t("album " .. pg.id .. " completa", n == #pg.bichos, n .. " de " .. #pg.bichos) end
Ui.closeModal(true)
for id, e in require(RS.Shared.Ceu).Eventos do t("dica do céu cabe no mapa: " .. id, (utf8.len(e.dica) or 99) <= 28, e.dica) end
-- lista curta não rola, lista comprida rola
local l = Instance.new("ScrollingFrame") l.Size = UDim2.fromOffset(200, 200) l.CanvasSize = UDim2.new() l.Parent = sg Ui.rola(l) task.wait() t("lista vazia parada", not l.ScrollingEnabled)
l.CanvasSize = UDim2.fromOffset(0, 600) task.wait(0.4) t("lista cheia rola", l.ScrollingEnabled, l.AbsoluteCanvasSize) l:Destroy()
Net.event = evt
print("TOTAL", T, "falhas", F)
return "ok"

-- efeitos.luau: cada acontecimento do jogo, com cada luva, solta o desenho certo, não dá erro e não deixa lixo
local RS = game:GetService("ReplicatedStorage")
require(RS.Shared.Net).init()
local Client = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(Client.Lib.Ui)
local Arte = require(RS.Shared.Arte)
local Catalog = require(RS.Shared.Catalog)
local T, F = 0, 0
local function t(nome, ok, info) T += 1 if not ok then F += 1 print("FALHOU", nome, info) end end
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 700, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local Hud = require(Client.Controllers.Hud)
local Fx = require(Client.Controllers.Fx)
Fx.testUserId = 7
Hud.init() Fx.init()
local pasta = workspace:FindFirstChild("Efeitos")
t("pasta de efeitos", pasta ~= nil)
local function texturas()
	local e, im = {}, {}
	for _, d in pasta:GetDescendants() do
		if d:IsA("ParticleEmitter") then e[d.Texture] = d elseif d:IsA("ImageLabel") and d.Image == Arte.ef_pancada then im[d.ImageRectOffset.X / 340 + d.ImageRectOffset.Y / 340 * 3] = d end
	end
	return e, im
end
local function limpa() pasta:ClearAllChildren() end
local h = Fx.dispara
t("porta de teste", typeof(h) == "function")
local FOLHA = { la = "ef_l_la", panodeprato = "ef_l_pano", remendada = "ef_l_remendo", panela = "ef_l_panela", feira = "ef_l_feira", trovao = "ef_l_trovao" }
local at = Vector3.new(0, 300, 0)
for i, g in Catalog.Gloves do
	limpa()
	local ok, e = pcall(h, "punch", { userId = 99, victim = 0, kind = "player", at = at, speed = 60, power = 1, cruzado = false, glove = g.id })
	t("soco " .. g.id, ok, e)
	local em, im = texturas()
	local folha = em[(Arte :: any)[FOLHA[g.id]]]
	t("lasca de " .. g.id, folha ~= nil)
	if folha then
		t("folha de quatro " .. g.id, folha.FlipbookLayout == Enum.ParticleFlipbookLayout.Grid2x2 and folha.FlipbookStartRandom and folha.FlipbookFramerate.Max == 0)
	end
	t("pancada de " .. g.id, im[i - 1] ~= nil, i - 1)
end
for k, n in { bag = 8, espantalho = 7 } do limpa() pcall(h, "punch", { userId = 99, victim = 0, kind = k, at = at, speed = 40, cruzado = false, glove = "la" }) local _, im = texturas() t("pancada em " .. k, im[n] ~= nil) end
limpa() pcall(h, "punch", { userId = 99, victim = 0, kind = "player", at = at, speed = 90, cruzado = true, glove = "panela" })
do local em, im = texturas() t("cruzado", im[6] ~= nil) t("cruzado ainda solta parafuso", em[Arte.ef_l_panela] ~= nil) end
limpa() pcall(h, "punch", { userId = 99, victim = 0, kind = "player", at = at, speed = 40, cruzado = false, glove = "luva_que_nao_existe" })
do local _, im = texturas() t("luva desconhecida vira lã", im[0] ~= nil) end
-- nascer no ninho dos outros, vender, comprar, ovo que volta, arco-íris
limpa() local ok, e = pcall(h, "hatch", { userId = 99, at = at, rarity = "lendario", id = "coxinha", egg = "quintal" }) t("nascer", ok, e)
do local em = texturas() local f = em[Arte.ef_l_festa] t("festa de bandeirinha", f ~= nil and f.FlipbookLayout == Enum.ParticleFlipbookLayout.Grid4x4 and f.FlipbookFramerate.Max == 0) end
limpa() ok, e = pcall(h, "sell", { at = at }) t("vender", ok, e)
do local em = texturas() local f = em[Arte.ef_moeda] t("moeda gira", f ~= nil and f.FlipbookLayout == Enum.ParticleFlipbookLayout.Grid4x4 and f.FlipbookFramerate.Min >= 10 and f.FlipbookFramerate.Max <= 30) end
limpa() ok, e = pcall(h, "arcoiris", { at = at, userId = 99, coins = 100 }) t("arco-íris", ok, e) task.wait(0.7)
do local em = texturas() t("arco solta moeda", em[Arte.ef_moeda] ~= nil) end
limpa() ok, e = pcall(h, "returned", { from = at, to = at + Vector3.new(20, 0, 0), rarity = "raro", egg = "quintal" }) t("ovo volta", ok, e)
do local em = texturas() local f = em[Arte.ef_l_brilho] t("fio de brilho sorteado", f ~= nil and f.FlipbookLayout == Enum.ParticleFlipbookLayout.Grid2x2, f and f.FlipbookLayout) end
for _, k in { "fumaca", "brilho", "coracao", "raio" } do limpa() Fx.shapes(at, k, Color3.new(1, 1, 1), 3) local em = texturas() local n, layout = 0, nil for _, d in em do n += 1 layout = d.FlipbookLayout end t("forma " .. k, n == 1 and (layout == Enum.ParticleFlipbookLayout.Grid2x2) == (k == "fumaca" or k == "brilho"), layout) end
-- nada fica para trás
limpa() for _ = 1, 12 do pcall(h, "punch", { userId = 99, victim = 0, kind = "player", at = at, speed = 90, cruzado = true, glove = "feira" }) end
t("doze socos juntos cabem", #pasta:GetChildren() < 90, #pasta:GetChildren())
task.wait(3) t("tudo limpo depois", #pasta:GetChildren() == 0, #pasta:GetChildren())
-- ícones pintados
local q = Instance.new("Frame") q.Size = UDim2.fromOffset(200, 200) q.Parent = sg
for _, f in { Ui.coin(q, 26), Ui.fist(q, 24), Ui.bolt(q, 24), Ui.egg(q, 20, Color3.new(1, 0, 1)), Ui.icone(q, "soco", 50), Ui.icone(q, "loja", 28), Ui.icone(q, "album", 28) } do local r = f:FindFirstChild("Rosto") t("icone " .. f.Name, r ~= nil and r.Image ~= "" and math.abs(r.AbsoluteSize.X - r.AbsoluteSize.Y) < 1, r and r.AbsoluteSize) end
print("TOTAL", T, "falhas", F)
return "ok"

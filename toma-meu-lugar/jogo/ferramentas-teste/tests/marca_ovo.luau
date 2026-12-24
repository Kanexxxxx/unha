-- raridade do ovo lida sem texto: cada uma com desenho, tamanho e selo próprios; some de longe, igual para todas
local SSS = game:GetService("ServerScriptService") local RS = game:GetService("ReplicatedStorage")
local Ovos = require(RS.Shared.Ovos) local Config = require(RS.Shared.Config)
local TM = require(SSS.Server.World.TrecoModels) TM.loadMeshes()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Vida = require(C.Controllers.Vida) local Aura = require(C.Controllers.Aura) local Marca = require(C.Lib.Marca)
local T, F = 0, 0
local function t(n, ok, x) T += 1 if not ok then F += 1 print("FALHOU", n, x) end end
Aura.init()
local cam = workspace.CurrentCamera
local ids = {}
for _, o in (Ovos.List or {}) :: any do if not ids[o.rarity] then ids[o.rarity] = o.id end end
local jeito, tam = {}, {}
for r, ordem in Config.RarityOrder do
	t("existe ovo " .. r, ids[r] ~= nil)
	local m = Instance.new("Model")
	local core = Instance.new("Part") core.Name = "Core" core.Size = Vector3.new(2, 3, 2) core.Anchored = true core.CFrame = CFrame.new(ordem * 20, 50, 0) core.Parent = m m.PrimaryPart = core
	m:SetAttribute("Kind", "egg") m:SetAttribute("Id", ids[r]) m:SetAttribute("Rarity", r) m:SetAttribute("State", "ground") m.Parent = workspace
	Vida._watch(m)
	local b = Vida._beings[m]
	t("vivo " .. r, b ~= nil)
	local function em(d, tempo) cam.CFrame = CFrame.lookAt(core.Position + Vector3.new(0, 0, d), core.Position) Vida._step(b, tempo, 1 / 30, nil) return Aura._ovos[m] end
	t("longe não entrega " .. r, em(75, 1) == nil)
	local a = em(35, 2)
	t("perto aparece " .. r, a ~= nil)
	if a then
		local nomes = {} for _, im in a.camadas do table.insert(nomes, im.Name) t("visível " .. r, im.ImageTransparency < 0.3, im.ImageTransparency) end
		local chave = table.concat(nomes, "+")
		t("desenho só dele " .. r, jeito[chave] == nil, chave) jeito[chave] = true
		tam[ordem] = a.tam
		t("selo certo " .. r, a.selo.ImageRectOffset.X == (ordem - 1) * 128 and a.selo.ImageTransparency < 0.1)
		t("selo em cima do ovo " .. r, a.topo.Position.Y > core.Position.Y + 1)
		em(5, 3) t("de cara, o selo sai da frente " .. r, a.selo.ImageTransparency > 0.95)
		em(60, 4) t("na borda já quase sumiu " .. r, a.camadas[1].ImageTransparency > 0.8, a.camadas[1].ImageTransparency)
		em(80, 5) t("afastou, apagou " .. r, Aura._ovos[m] == nil and a.chao.Parent == nil)
		em(20, 6) m:SetAttribute("State", "carried") task.wait() local x = Aura._ovos[m]
		Vida._step(b, 7, 1 / 30, nil) t("na mão não tem desenho no chão " .. r, Aura._ovos[m] == nil or x == nil)
	end
	m:Destroy()
end
for i = 2, 5 do t("mais raro, maior " .. i, (tam[i] or 0) > (tam[i - 1] or 0)) end
print("TOTAL", T, "falhas", F)

-- o chão que se pisa está na altura que o mapa promete? (o Roblox soma meia célula ao que se escreve)
local SSS = game:GetService("ServerScriptService") local RS = game:GetService("ReplicatedStorage")
local Net = require(RS.Shared.Net) Net.init()
require(SSS.Server.Systems.World).init() task.wait(3)
local Cont = require(RS.Shared.Continente) local Ilhas = require(RS.Shared.Ilhas) local Yard = require(SSS.Server.World.Yard) local Plantio = require(SSS.Server.World.Plantio)
local T, F = 0, 0
local function t(n, ok, x) T += 1 if not ok then F += 1 print("FALHOU", n, x) end end
local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = { workspace.Terrain } rp.IgnoreWater = true
local function g(x, z, y) local h = workspace:Raycast(Vector3.new(x, y + 40, z), Vector3.new(0, -120, 0), rp) return h and h.Position.Y end
-- quintal: liso em zero fora da lagoa e dos morrinhos
local ruim, n = 0, 0
for r = 4, 132, 4 do for k = 0, 47 do local a = k / 48 * 6.2832 local x, z = math.cos(a) * r, math.sin(a) * r if Yard.beira(Vector3.new(x, 0, z), Yard.Pond, Yard.PondLado) > 5.2 then n += 1 local y = g(x, z, 0) if not y or math.abs(y) > 0.15 then ruim += 1 end end end end
t("quintal liso em zero", ruim == 0, ruim .. " de " .. n)
-- cada reino: a mediana do desvio perto de zero
for i = 1, 8 do local v = {}
	for r = 260, 760, 25 do for d = -12, 12, 6 do local a = math.rad(22.5 + (i - 1) * 45 + d) local x, z = math.cos(a) * r, math.sin(a) * r local h = Cont.height(x, z) local y = g(x, z, h) if y then table.insert(v, y - h) end end end
	table.sort(v) t("reino " .. i, #v > 40 and math.abs(v[math.ceil(#v / 2)]) < 0.15, v[math.ceil(#v / 2)])
end
-- terreiro das casas: plano debaixo da casa inteira
for _, c in Plantio.casario do local p = c.frame.Position local pior = 0 for k = 0, 11 do for _, r in { 4, 9 } do local a = k / 12 * 6.2832 local y = g(p.X + math.cos(a) * r, p.Z + math.sin(a) * r, p.Y) pior = math.max(pior, y and math.abs(y - p.Y) or 99) end end t("terreiro " .. c.id, pior < 0.9, pior) end
-- nada de fruta nem peça do quintal debaixo da terra
local baixo = 0
for _, d in workspace.Plantio:GetDescendants() do if d:IsA("BasePart") and string.sub(d.Name, 1, 6) == "solta_" then local y = g(d.Position.X, d.Position.Z, d.Position.Y) if y and d.Position.Y < y + 0.5 then baixo += 1 end end end
t("fruta fora da terra", baixo == 0, baixo)
print("TOTAL", T, "falhas", F)
return "ok"

local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local ok, bad = 0, 0
local function t(name, cond, extra)
	if cond then ok += 1 print("PASSOU", name) else bad += 1 print("FALHOU", name, extra) end
end
require(RS.Shared.Net).init()
local Sv = SSS.Server
for _, name in { "PlayerData", "Economy", "Monetization", "World", "Nests", "Viagem", "Thieves", "Ring", "Records", "Combat", "Body", "Eventos" } do
	local mod = require(Sv.Systems[name])
	if mod.init then local g, e = pcall(mod.init) if not g then t("init " .. name, false, e) end end
end
local th = task.spawn(require(Sv.Systems.Eventos).start)
task.wait(0.5)
local Ev = require(Sv.Systems.Eventos)
local Nests = require(Sv.Systems.Nests)
local Ceu = require(RS.Shared.Ceu)
local Ovos = require(RS.Shared.Ovos)
local function wild(): number
	local n = 0
	for _, e in { "noite", "luar", "chuva", "tempestade", "arcoiris" } do n += Nests.wildCount(e) end
	return n
end
for _, e in { "noite", "luar", "chuva", "tempestade", "arcoiris" } do
	local a = wild()
	local r = false
	for _ = 1, 6 do if Ev.sprout(e) then r = true break end end
	t("brota ovo de " .. e, r and wild() >= a + 1, `{a} -> {wild()}`)
end
-- o ovo de evento só pode trazer bicho que existe
for _, id in { "arcoiris" } do
	local o = Ovos.get(id)
	t("ovo " .. id .. " existe", o ~= nil)
end
-- raio, dois dias inteiros de tempestades
local hits, storms = 0, 0
local peak = workspace:GetAttribute("Pico") or Vector3.new(0, 200, 0)
for n = 0, Ceu.strikeIndex(1440) do
	local r = Ceu.strike(n, peak)
	if r then hits += 1 end
end
t("tempestade tem raio", hits > 5, hits)
-- arco-íris: duas pontas em terra firme
Ev.placeBow(1)
local a, b = workspace:GetAttribute("ArcoA"), workspace:GetAttribute("ArcoB")
t("arco-íris tem duas pontas", typeof(a) == "Vector3" and typeof(b) == "Vector3")
if typeof(a) == "Vector3" and typeof(b) == "Vector3" then
	local d = ((a - b) * Vector3.new(1, 0, 1)).Magnitude
	t("pontas a uma corrida de distância", d > 240 and d < 520, d)
	local rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Include rp.FilterDescendantsInstances = { workspace.Terrain }
	for i, p in { a, b } do
		local h = workspace:Raycast(p + Vector3.new(0, 30, 0), Vector3.new(0, -60, 0), rp)
		t("ponta " .. i .. " encosta no chão", h ~= nil and h.Material ~= Enum.Material.Water and math.abs(h.Position.Y - p.Y) < 3, h and (h.Position.Y - p.Y))
	end
end
for k = 0, 40 do local s, e = pcall(Ev._tick, 1000 + k * 37) if not s then t("tick", false, e) break end end
t("40 passos do céu sem erro", bad == 0)
-- cliente: sons e passos
local Cl = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Audio = require(Cl.Controllers.Audio)
Audio.init()
local Fita = require(RS.Shared.Fita)
local Fita2 = require(RS.Shared.Fita2)
for _, n in { "clique", "p_grama", "soco", "nasce_mitico", "v_galinha", "moeda10", "sinos_casamento", "Chuva" } do t("som " .. n, Audio.has(n)) end
local Trecos = require(RS.Shared.Trecos)
local mute = {}
for _, d in (Trecos.List or Trecos.list or {}) do for k = 1, 3 do if not Fita.marks[`v_{d.id}{k}`] and not Fita2.marks[`v_{d.id}{k}`] then table.insert(mute, d.id .. k) end end end
t("todo Treco tem 3 vozes", #mute == 0, table.concat(mute, " "))
local CP = game:GetService("ContentProvider")
local s = Instance.new("Sound") s.SoundId = Fita.id s.Parent = workspace
pcall(function() CP:PreloadAsync({ s }) end)
local w = os.clock() while s.TimeLength == 0 and os.clock() - w < 20 do task.wait(0.2) end
local last = 0 for _, m in Fita.marks do last = math.max(last, m[2]) end
t("fita carrega inteira no Roblox", s.TimeLength >= last - 0.1, `{s.TimeLength} de {last}`)
local Passos = require(Cl.Controllers.Passos)
t("todo chão tem som", (function() for _, c in Passos.CHAO do if not Audio.has(c.som) then return false end end return true end)())
t("grama continua grama", Passos.kind(Enum.Material.Grass, Vector3.zero) == "grama")
local ini, err = pcall(Passos.init) t("passos ligam", ini, err)
print("TOTAL", ok, "falhas", bad)

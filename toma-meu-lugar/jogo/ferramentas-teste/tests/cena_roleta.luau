-- fotografa as rodas: cada pedido é { id da roda, fatia, instante } (instante -1 = painel aberto, sem girar)
local SSS = game:GetService("ServerScriptService") local RS = game:GetService("ReplicatedStorage")
require(RS.Shared.Net).init()
for _, n in { "PlayerData", "Economy", "Monetization", "World", "Nests", "Quermesse" } do local m = require(SSS.Server.Systems[n]) if m.init then local g, e = pcall(m.init) if not g then print("init", n, e) end end end
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 900, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local W = require(C.Lib.Rodas) local Ro = require(C.Controllers.Roleta)
local quer = workspace:FindFirstChild("Quermesse", true)
local out = {}
Ro._constroi() Ro.monta(quer)
for i, q in { TT } do
	local id, slice, t = q[1], q[2], q[3]
	local m = Ro._mundos[id]
	local cam, fov
	if t < 0 then
		Ro._foto(id, nil) W.move(m, nil, 4.6) cam, fov = W.escolhe(0)
	else
		m.gira = { de = 0, ate = W.alvo(m.roda, 0, slice, 0.4), t0 = 0, slice = slice, meu = true }
		W.move(m, t, t) Ro._fazPremio(m, m.roda.fatias[slice].prize) Ro._movePremio(m, t, t)
		Ro._foto(id, if t > W.sai(m.roda) + 1 then m.roda.fatias[slice].prize else nil, true)
		cam, fov = W.camera(m.roda, t, 0)
		m.gira = nil
	end
	local pr = workspace:FindFirstChild("PremioDaRoda")
	local cena = { quer.Roda_tacho, quer.Roda_boi }
	if pr then table.insert(cena, pr) end
	local sc = exportScene(cena)
	out[string.format("%s%d", id, i)] = { parts = sc.parts, lights = sc.lights, boards = sc.boards, surfaces = sc.surfaces, cam = { (m.pe * cam):GetComponents() }, fov = fov, hora = 10, ui = guiRoot(sg) }
	if pr then pr:Destroy() end
end
return game:GetService("HttpService"):JSONEncode(out)

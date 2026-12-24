require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local N = require(C.Controllers.Nascimento) N.init()
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
local Q = {
	{ "coxinha", "comum", "comum", { 1.2, 2.45, 2.62, 2.95, 4.2, 6.5 } },
	{ "vagalume", "raro", "lampiao", { 1.3, 2.0, 2.9, 3.35, 7.0 } },
	{ "maritaca", "raro", "melancia", { 1.05, 1.9, 2.5, 3.3, 7.0 } },
	{ "capivara", "epico", "epico", { 1.6, 4.2, 5.2, 9.5 } },
	{ "boitata", "mitico", "boitata", { 1.6, 2.6 } },
	{ "tatubola", "raro", "raro", { 0.6, 1.4, 3.0 } },
}
local ids, ovos = {}, {}
for _, q in Q do table.insert(ids, q[1]) table.insert(ovos, q[3]) end
TM.publishTemplates(ids, ovos)
local out, k = {}, 0
for _, n in { "casca_topo", "casca_base", "casca_caco", "Ovo_melancia" } do
	local t = game.ReplicatedStorage.Moldes:FindFirstChild(n)
	for _, d in if t then { t, table.unpack(t:GetDescendants()) } else {} do
		print(n, d.ClassName, d.Name, if d:IsA("MeshPart") then d.TextureID .. " | " .. tostring(d.MeshId) else "")
	end
end
for _, q in Q do
	local c = N.build(N.root(), q[1], q[2], true, q[3])
	print(q[1], c.burst, c.carta, c.total, #c.sons)
	for _, t in q[4] do
		c.draw(t)
		task.wait(0.1)
		k += 1
		out[string.format("pt_%02d", k)] = guiRoot(sg)
	end
	c.root:Destroy()
end
return game:GetService("HttpService"):JSONEncode(out)

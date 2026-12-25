require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local N = require(C.Controllers.Nascimento) N.init()
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
local Q = {
	{ "ourico", "comum", "comum", { 7.0 } }, { "siri", "raro", "raro", { 7.4 } }, { "anta", "raro", "marajoara", { 7.4 } }, { "coruja", "raro", "lampiao", { 7.4 } },
	{ "jabuti", "epico", "epico", { 9.4 } }, { "peixeboi", "epico", "poca", { 9.4 } }, { "arraia", "lendario", "luar", { 15.2 } }, { "boifitas", "lendario", "cacto", { 15.2 } },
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
		c.draw(t) task.wait(0.2) c.draw(t + 0.2)
		task.wait(0.1)
		k += 1
		out[string.format("p8_%02d", k)] = guiRoot(sg)
	end
	c.root:Destroy()
end
return game:GetService("HttpService"):JSONEncode(out)

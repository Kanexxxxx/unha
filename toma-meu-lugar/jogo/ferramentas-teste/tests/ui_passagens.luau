require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local T = require(C.Controllers.Transicao) T.init()
local I = require(game.ReplicatedStorage.Shared.Continente)
local out = {}
for _, id in { "quintal", "feira", "mata", "igarape", "serra", "freezer", "panelao", "sertao", "milharal" } do
	local i = I.get(id)
	local n, b = if i then i.name else "QUINTAL DA DONA CHICA", if i then i.blurb else "lar, doce ninho"
	for q, s in { { 0.55, 0.4, false }, { 1, 1.9, false }, { 0.55, 2.4, true } } do
		T.pose(id, n, b, s[1], s[2], s[3])
		task.wait(0.15)
		out["pt_" .. id .. q] = guiRoot(sg)
	end
end
return game:GetService("HttpService"):JSONEncode(out)

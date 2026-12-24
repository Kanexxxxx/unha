require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local F = require(C.Controllers.Filme)
local host = Instance.new("Frame") host.Size = UDim2.fromScale(1, 1) host.BackgroundTransparency = 1 host.Parent = sg
task.wait(0.2)
local fita = F.monta(host)
local out = {}
for i, t in { TT } do
	fita.set(t) task.wait(0.12)
	out[string.format("co_%03d", math.floor(t * 10 + 0.5))] = guiRoot(sg)
end
return game:GetService("HttpService"):JSONEncode(out)

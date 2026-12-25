local RS = game:GetService("ReplicatedStorage")
local Net = require(RS.Shared.Net)
Net.init()
require(game:GetService("ServerScriptService").Server.Systems.World).init()
local Client = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Vitrine = require(Client.Lib.Vitrine)
local out = {}
local p = Instance.new("Part")
p.Anchored = true
p.Size = Vector3.new(16, 8, 1)
p.Position = Vector3.new(0, 500, 0)
p.Parent = workspace
local sg = Instance.new("SurfaceGui")
sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
sg.CanvasSize = Vector2.new(844, 390)
sg.Parent = p
local fundo = Instance.new("Frame")
fundo.Size = UDim2.fromScale(1, 1)
fundo.BackgroundColor3 = Color3.fromRGB(38, 26, 52)
fundo.Parent = sg
for i, id in { "mula", "lua", "saci", "cabriola", "curupira", "gatochoque", "urubu", "boitata" } do
	local f = Instance.new("Frame")
	f.Size = UDim2.fromOffset(205, 190)
	f.Position = UDim2.fromOffset(4 + ((i - 1) % 4) * 210, 3 + ((i - 1) // 4) * 195)
	f.BackgroundTransparency = 1
	f.Parent = fundo
	local j = Vitrine.nova(f, id, { folga = 1.9, props = { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 } })
	if j then
		Vitrine.passo(j, 2.35, 1)
	else
		print("LOG sem", id)
	end
end
task.wait(0.5)
out.vit = guiRoot(sg)
return game:GetService("HttpService"):JSONEncode(out)

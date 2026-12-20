local RS = game:GetService("ReplicatedStorage")
require(RS.Shared.Net).init()
local Client = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(Client.Lib.Ui)
local out = {}
local p = Instance.new("Part"); p.Anchored = true; p.Size = Vector3.new(16, 8, 1); p.Position = Vector3.new(0, 700, 0); p.Parent = workspace
local sg = Instance.new("SurfaceGui"); sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; sg.CanvasSize = Vector2.new(844, 390); sg.Parent = p
Ui.setTestHost(sg)
local Hud = require(Client.Controllers.Hud)
local Fx = require(Client.Controllers.Fx)
Fx.testUserId = 7
Hud.init()
Fx.init()
Fx.start()
local C = Ui.Colors
local words = {
	{ "PÁ!", C.Tomato, 1 }, { "CRUZADO!", C.Gold, 1.35 }, { "PLÉM!", C.Tomato, 1.1 }, { "CABRUM!", C.Sky, 1.1 },
	{ "LENDÁRIO!", C.Lendario, 1.3 }, { "LADRÃO!", C.Tomato, 1.3 }, { "TRANCADO!", C.Turquoise, 1.1 }, { "ROUBOU!", C.Egg, 1.1 },
}
for i, w in words do
	Fx.comic(Vector3.new(i * 30, 300, 0), w[1], w[2], w[3], 3)
end
task.wait(0.45)
local wall: Frame = Instance.new("Frame"); wall.Size = UDim2.fromScale(1, 1); wall.BackgroundColor3 = Color3.fromRGB(126, 200, 96); wall.Parent = sg
local i = 0
for _, g in workspace.Efeitos:GetDescendants() do
	if g:IsA("BillboardGui") then
		i += 1
		local cell = Instance.new("Frame")
		cell.BackgroundTransparency = 1
		local sx, sy = g.Size.X.Scale * 24, g.Size.Y.Scale * 24
		cell.Size = UDim2.fromOffset(sx, sy)
		cell.AnchorPoint = Vector2.new(0.5, 0.5)
		cell.Position = UDim2.fromOffset(110 + ((i - 1) % 4) * 208, 100 + math.floor((i - 1) / 4) * 190)
		cell.Parent = wall
		for _, c in g:GetChildren() do
			c.Parent = cell
		end
	end
end
task.wait(0.1)
out.fx_words = { size = { 844, 390 }, ch = { (function() local r = guiRoot(sg); return r end)() } }
out.fx_words = guiRoot(sg)
wall:Destroy()
Fx._handlers.alarm({ nest = 1, thief = 0, victim = 7 })
task.wait(0.5)
out.fx_alarm = guiRoot(sg)
return game:GetService("HttpService"):JSONEncode(out)

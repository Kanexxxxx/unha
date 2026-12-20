local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local Sys = SSS.Server.Systems
require(RS.Shared.Net).init()
local World = require(Sys.World)
World.init()
local Client = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(Client.Lib.Ui)
local p = Instance.new("Part"); p.Anchored = true; p.Size = Vector3.new(16, 8, 1); p.Position = Vector3.new(0, 900, 0); p.Parent = workspace
local sg = Instance.new("SurfaceGui"); sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; sg.CanvasSize = Vector2.new(844, 390); sg.Parent = p
Ui.setTestHost(sg)
local Hud = require(Client.Controllers.Hud)
Hud.init()
local Fx = require(Client.Controllers.Fx)
Fx.testUserId = 7
Fx.init()
local H = Fx._handlers
-- dois socos lado a lado, um cruzado; um pouso lendário; um ovo chocando; o alarme
H.punch({ userId = 3, kind = "gamba", victim = 0, at = Vector3.new(10, 3, 40), power = 1, speed = 90, cruzado = false, glove = "la", dir = Vector3.new(1, 0, 0) })
H.punch({ userId = 3, kind = "player", victim = 4, at = Vector3.new(-6, 3, 40), power = 2, speed = 170, cruzado = true, glove = "panela", dir = Vector3.new(1, 0, 0) })
H.land({ at = Vector3.new(26, 0, 30), rarity = "lendario" })
H.hatch({ at = Vector3.new(-22, 0, 34), rarity = "epico", id = "tucano", userId = 7, first = true })
local egg = RS.Moldes.Ovo_raro:Clone(); egg:PivotTo(CFrame.new(-36, 0, 38)); egg.Parent = workspace.Efeitos
H.sell({ at = Vector3.new(40, 0, 42), rarity = "raro" })
task.wait(0.3)
-- no servidor billboards em escala não têm tamanho; converte para pixels só para a foto
for _, g in workspace.Efeitos:GetDescendants() do
	if g:IsA("BillboardGui") and g.Size.X.Scale > 0 then
		g.Size = UDim2.fromOffset(g.Size.X.Scale * 24, g.Size.Y.Scale * 24)
	end
end
task.wait(0.05)
return game:GetService("HttpService"):JSONEncode(exportScene({ workspace.Quintal, workspace.Efeitos }))

require(game:GetService("ReplicatedStorage").Shared.Net).init()
require(game.ServerScriptService.Server.Systems.World).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui) local State=require(C.Controllers.State)
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 369) sg.Parent = workspace
Ui.setTestHost(sg)
local Hud=require(C.Controllers.Hud) Hud.init()
local L=require(C.Controllers.Luva) L.init()
local out={}
State.profile={coins=9432,passes={},pets={}} L.abre("igarape") task.wait(1) out.lu1=guiRoot(sg)
State.profile={coins=109448,passes={},pets={}} L.abre("panelao") task.wait(1) out.lu2=guiRoot(sg)
L.abre("freezer") task.wait(1) out.lu3=guiRoot(sg) L.abre("sertao") task.wait(1) out.lu4=guiRoot(sg)
return game:GetService("HttpService"):JSONEncode(out)

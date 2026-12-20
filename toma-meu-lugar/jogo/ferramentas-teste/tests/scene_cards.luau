local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local Sys = SSS.Server.Systems
require(RS.Shared.Net).init()
local World = require(Sys.World)
local Nests = require(Sys.Nests)
World.init()
Nests.init()
local I = Nests._internal
local fake = { UserId = 7, Name = "Ana_Lua", DisplayName = "Ana_Lua" }
I.assign(fake, { nest = {
	["1"] = { kind = "treco", id = "capivara", left = 0 },
	["2"] = { kind = "egg", id = "lendario", left = 40 },
	["3"] = { kind = "treco", id = "saci", left = 0 },
	["4"] = { kind = "egg", id = "raro", left = 2.5 },
	["5"] = { kind = "treco", id = "ventilador", left = 0 },
} })
for _ = 1, 8 do Nests.launchEgg() end
task.wait(3.5)
local info = World.nests[1]
info.piggy:SetAttribute("Stored", 1840)
local Client = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local State = require(Client.Controllers.State)
State.profile = { nestIndex = 1 } :: any
local Cards = require(Client.Controllers.Cards)
Cards.init()
Cards.start()
task.wait(2.5)
print("ninho1", tostring(info.frame.Position), tostring(info.frame.LookVector))
local nearest = nil
for _, m in workspace.Itens:GetChildren() do
	if m:GetAttribute("State") == "ground" then
		nearest = m
		print("ovo chao", m:GetAttribute("Rarity"), tostring(m.PrimaryPart.Position))
	end
end
return game:GetService("HttpService"):JSONEncode(exportScene({ workspace.Quintal, workspace.Itens, workspace.Cartoes }))

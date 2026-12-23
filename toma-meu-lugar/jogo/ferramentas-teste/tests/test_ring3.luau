local RS = game:GetService("ReplicatedStorage")
local Sys = game:GetService("ServerScriptService").Server.Systems
require(RS.Shared.Net).init()
local World = require(Sys.World)
local Nests = require(Sys.Nests)
local Ring = require(Sys.Ring)
World.init()
Nests.init()
Ring.init()
for i = 1, 4 do task.spawn(Ring._addBot, i) end
task.wait(4)
local list = {}
for m, f in Ring._fighters do table.insert(list, f) end
print("BOTS", #list)
local done = false
task.spawn(function() Ring._fightPhase(); done = true end)
task.wait(1)
print("PHASE", RS:GetAttribute("RingPhase"), "COUNT", RS:GetAttribute("RingCount"))
-- o 1 derruba o 2 e o 3; o 4 cai sozinho
list[2].lastHitBy = list[1]; list[2].lastHitAt = os.clock()
list[2].model:PivotTo(CFrame.new(0, 20, 0))
list[3].lastHitBy = list[1]; list[3].lastHitAt = os.clock()
list[3].model:PivotTo(CFrame.new(0, 20, 0))
task.wait(0.6)
print("AFTER2", RS:GetAttribute("RingCount"), "knocks1", list[1].knocks, "out2", list[2].out, "out3", list[3].out)
list[4].model:PivotTo(CFrame.new(0, 20, 0))
local t0 = os.clock()
while not done and os.clock() - t0 < 10 do task.wait(0.3) end
print("DONE", done, "PHASE", RS:GetAttribute("RingPhase"), "left", RS:GetAttribute("RingCount"), "knocks1", list[1].knocks)
task.wait(3)
local n = 0
for _, c in World.npcs:GetChildren() do if c:GetAttribute("Espantalho") then n += 1 end end
print("SCARECROWS LEFT", n)
return "ok"

-- fotografa um ninho em cada reforma (nível 1 a 7), para os quadros de antes e depois da vendinha
local SSS = game:GetService("ServerScriptService") local RS = game:GetService("ReplicatedStorage")
require(RS.Shared.Net).init()
for _, n in { "PlayerData", "Economy", "Monetization", "World", "Nests" } do local m = require(SSS.Server.Systems[n]) if m.init then pcall(m.init) end end
local NM = require(SSS.Server.World.NestModel)
local NIN = 6
local alvo for _, d in workspace:GetDescendants() do if d:IsA("Model") and d.Name == "Ninho" .. NIN then alvo = d end end
local ang = NIN - 1
local f for _, i in (require(SSS.Server.Systems.World) :: any).nests or {} do if i.model == alvo then f = i end end
local info = f or { model = alvo, frame = alvo:GetAttribute("Frame") }
print("achou", alvo ~= nil, f ~= nil)
if not f then for k in require(SSS.Server.Systems.World) do print("campo", k) end end
local out = {}
local fr = info.frame
for n = 1, 7 do
	NM.level(info, n)
	local sc = exportScene({ alvo })
	out[tostring(n)] = { parts = sc.parts, surfaces = sc.surfaces, pos = { (fr * CFrame.new(0, 0, 0)):GetComponents() } }
end
return game:GetService("HttpService"):JSONEncode(out)

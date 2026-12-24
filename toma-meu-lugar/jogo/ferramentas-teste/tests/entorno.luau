-- o que há no anel do passeio (raio 22 a 29,5) de cada ninho, abaixo de 3 studs
local SSS = game:GetService("ServerScriptService") local RS = game:GetService("ReplicatedStorage")
require(RS.Shared.Net).init()
for _, n in { "PlayerData", "Economy", "Monetization", "World", "Nests" } do local m = require(SSS.Server.Systems[n]) if m.init then pcall(m.init) end end
local W = require(SSS.Server.Systems.World) :: any
for i, info in W.nests do
	local f = info.frame :: CFrame
	local vistos = {}
	for _, p in workspace:GetDescendants() do
		if p:IsA("BasePart") and not p:IsA("Terrain") and not p:IsDescendantOf(info.model) and p.Transparency < 0.9 then
			local l = f:PointToObjectSpace(p.Position)
			local r = Vector3.new(l.X, 0, l.Z).Magnitude
			local meio = math.min(p.Size.X, p.Size.Z) / 2
			if r - meio < 29.5 and r > 15 and p.Position.Y - p.Size.Y / 2 < 1.5 and p.Size.X < 60 and p.Size.Y > 0.1 then
				local k = `{p.Name}/{tostring(p:GetAttribute("MeshKey"))}`
				vistos[k] = (vistos[k] or `{math.floor(l.X)},{math.floor(l.Z)}`) .. "+"
			end
		end
	end
	local s = {}
	for k, v in vistos do table.insert(s, k .. "@" .. v) end
	print(i, table.concat(s, "  "))
end

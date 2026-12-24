-- Quão longe se enxerga andando pelas estradas? Raios na altura da câmera, em 24 direções.
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
require(RS.Shared.Net).init()
require(SSS.Server.Systems.World).init()
local Continente = require(RS.Shared.Continente)
local ray = RaycastParams.new()
ray.IgnoreWater = true
local por: { [string]: { number } } = {}
for _, r in { 250, 322, 420, 520, 620, 700, 800 } do
	for i = 1, 40 do
		local a = i / 40 * math.pi * 2
		local x, z = math.cos(a) * r, math.sin(a) * r
		local g = Continente.region(x, z)
		local h = workspace:Raycast(Vector3.new(x, 200, z), Vector3.new(0, -400, 0), (function() local p = RaycastParams.new() p.FilterType = Enum.RaycastFilterType.Include p.FilterDescendantsInstances = { workspace.Terrain } p.IgnoreWater = true return p end)())
		if g and h then
			local o = h.Position + Vector3.new(0, 12, 0)
			local t = por[g.id] or { 0, 0, 0, 0 }
			por[g.id] = t
			for d = 1, 24 do
				local b = d / 24 * math.pi * 2
				local hit = workspace:Raycast(o, Vector3.new(math.cos(b), 0.03, math.sin(b)) * 900, ray)
				local dist = if hit then hit.Distance else 900
				t[1] += 1
				t[2] += math.min(dist, 900)
				t[3] += if dist > 300 then 1 else 0
				t[4] += if dist > 600 then 1 else 0
			end
		end
	end
end
for id, t in por do
	print(string.format("%-9s media %4d  >300: %2d%%  >600: %2d%%", id, t[2] / t[1], t[3] / t[1] * 100, t[4] / t[1] * 100))
end
return "ok"

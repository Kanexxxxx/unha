-- filma os bichos em roda: { {id, x, z, giro, "modo"}, … }  modo: calmo, anda, feliz, dorme, livre
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local TM = require(SSS.Server.World.TrecoModels)
TM.loadMeshes()
local ELENCO = { LL }
local ids = {}
for _, e in ELENCO do table.insert(ids, e[1]) end
TM.publishTemplates(ids, {})
local Vida = require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers.Vida)
local root = Instance.new("Folder") root.Parent = workspace
local bs = {}
for _, e in ELENCO do
	local m = RS.Moldes[e[1]]:Clone()
	m:PivotTo(CFrame.new(e[2], 0.1, e[3]) * CFrame.Angles(0, math.rad(e[4]), 0))
	m.Parent = root
	local b = Vida.vitrine(m, e[1])
	b.walking = e[5] == "anda" b.asleep = e[5] == "dorme"
	table.insert(bs, { b = b, modo = e[5] })
end
local function n3(x) return math.floor(x * 1000 + 0.5) / 1000 end
local ps, quadros, vistos = {}, {}, {}
for q = 0, QQ + 20 do
	local t = 40 + q / FF
	for _, x in bs do
		Vida.posa(x.b, t, 1 / FF, x.modo == "livre" or x.modo == "feliz")
	end
	if q >= 20 then
		local f = {}
		if q == 20 then
			for _, d in root:GetDescendants() do
				if d:IsA("BasePart") and (d:GetAttribute("MeshKey") or d.Name == "Palpebra") then
					table.insert(vistos, d)
					table.insert(ps, { mk = d:GetAttribute("MeshKey") or "", k = d.Color:ToHex(), t = d.Transparency, m = d.Material.Name })
				end
			end
		end
		for _, d in vistos do
			local l = { d.CFrame:GetComponents() }
			table.insert(l, d.Size.X) table.insert(l, d.Size.Y) table.insert(l, d.Size.Z)
			for i, v in l do l[i] = n3(v) end
			if d.Transparency > 0.97 then l = {} end
			table.insert(f, l)
		end
		table.insert(quadros, f)
	end
end
return game:GetService("HttpService"):JSONEncode({ ps = ps, q = quadros })

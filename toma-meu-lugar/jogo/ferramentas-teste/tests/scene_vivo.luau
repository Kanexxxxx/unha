-- fotografa o corpo em pedaços: cada linha um bicho; colunas: calmo, andando, mania, contente, dormindo
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local TM = require(SSS.Server.World.TrecoModels)
TM.loadMeshes()
local LISTA = { LL }
TM.publishTemplates(LISTA, {})
local Vida = require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers.Vida)
local Juntas = require(RS.Shared.Juntas)
local root = Instance.new("Folder") root.Name = "Prova" root.Parent = workspace
for r, id in LISTA do
	local falta = {}
	for _, p in Juntas[id].pecas do
		if not RS.Moldes[id]:FindFirstChild(p.n) then table.insert(falta, p.n) end
	end
	if #falta > 0 then print("FALTA", id, table.concat(falta, ",")) end
	for c = 1, CC do
		local m = RS.Moldes[id]:Clone()
		m:PivotTo(CFrame.new((c - 1) * 18, 0.1, (r - 1) * 18) * CFrame.Angles(0, YY, 0))
		m.Parent = root
		local b = Vida.vitrine(m, id)
		if not b then print("sem vida", id) continue end
		local t0 = 40 + c * 7.3
		local fim = t0 + 1.2 + c * 0.17
		if c == 2 then b.walking = true end
		if c == 5 then b.asleep = true end
		local t = t0
		while t < fim do
			if c == 3 then b.mood = b.style.idle b.moodAt = fim - 0.55 b.nextAt = t + 99 end
			if c == 4 then b.mood = "cheer" b.moodAt = fim - 0.8 b.nextAt = t + 99 end
			Vida.posa(b, t, 1 / 30, c >= 3 and c <= 4)
			t += 1 / 30
		end
	end
end
local sc = exportScene({ root })
sc.frame = cfArr(CFrame.new(0, 0, 0))
return game:GetService("HttpService"):JSONEncode(sc)

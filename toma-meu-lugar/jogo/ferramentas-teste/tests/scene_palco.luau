-- fotografa a aura inteira (cena + palco) com a câmera no lugar certo; cada linha um bicho
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local TM = require(SSS.Server.World.TrecoModels)
TM.loadMeshes()
local LISTA = { LL }
TM.publishTemplates(LISTA, {})
local Lib = game:GetService("StarterPlayer").StarterPlayerScripts.Client.Lib
local Veu = require(Lib.Veu)
local Poderes = require(RS.Shared.Poderes)
local Formas = require(RS.Shared.Formas)
local Juntas = require(RS.Shared.Juntas)
local root = Instance.new("Folder") root.Name = "Prova" root.Parent = workspace
local cam = workspace.CurrentCamera or Instance.new("Camera", workspace)
workspace.CurrentCamera = cam
local vistas = {}
for r, id in LISTA do
	local m = RS.Moldes[id]:Clone()
	local z = Juntas[id].tam
	local meio = Vector3.new(0, z.Y * 0.62, r * 60)
	local dist = math.max(z.Y, z.X * 0.9) * 5.2 * ZOOM
	local a = 0.3
	local olho = meio + Vector3.new(math.sin(a) * dist, dist * 0.24, -math.cos(a) * dist)
	cam.CFrame = CFrame.lookAt(olho, meio)
	m:PivotTo(CFrame.new(0, 0.1, r * 60))
	m.Parent = root
	local chao = Instance.new("Part") chao.Name = "Piso" chao.Anchored = true chao.Size = Vector3.new(400, 0.2, 59) chao.Position = Vector3.new(0, -0.1, r * 60) chao.Color = Color3.fromRGB(106, 138, 62) chao.Material = Enum.Material.Grass chao.Parent = root
	local traje = Poderes.get(id)
	local v = Veu.novo(root, traje.aura, RR, z.X / 2, z.Z / 2, z.Y, traje.cor, Formas.get(traje.forma))
	if v then
		v.aperto = APERTO
		Veu.mover(v, TT + r * 0.61, m:GetPivot(), Vector3.zero, 1, 1)
	end
	table.insert(vistas, { olho.X, olho.Y, olho.Z, meio.X, meio.Y + z.Y * 0.25, meio.Z, 34 })
end
local sc = exportScene({ root })
sc.frame = cfArr(CFrame.new(0, 0, 0))
sc.vistas = vistas
return game:GetService("HttpService"):JSONEncode(sc)

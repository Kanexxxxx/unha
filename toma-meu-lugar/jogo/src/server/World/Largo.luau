--!strict
-- LARGO DA MUDANÇA: terreiro batido atrás dos ninhos com um caminhãozinho enguiçado e caixas por todo lado.
-- De dia é um canto para passear; de noite é onde o Bicho-Papelão se monta (Systems/Chefe).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Papelao = require(ReplicatedStorage.Shared.Papelao)
local Kit = require(script.Parent.Kit)
local Terreno = require(script.Parent.Terreno)
local TrecoModels = require(script.Parent.TrecoModels)

local Largo = {}
Largo.model = (nil :: any) :: Model
Largo.LIVRE = 41 -- raio em que o plantio não põe nada

local V = Vector3.new
local FITA = Color3.fromRGB(226, 194, 124)

local function put(key: string, at: Vector3, yaw: number, k: number, solido: boolean?): MeshPart?
	local mp, cf = TrecoModels.meshClone("ilha_" .. key)
	if not mp or not cf then
		return nil
	end
	mp.Size *= k
	mp.CFrame = CFrame.new(at) * CFrame.Angles(0, yaw, 0) * CFrame.new(cf.Position * k) * cf.Rotation
	mp.Name = key
	mp.CanCollide = solido == true
	mp.Parent = Largo.model
	return mp
end

function Largo.build()
	local c = Papelao.CENTRO
	Terreno.terreiro(c.X, c.Z, c.Y, Papelao.RAIO + 6, 10, Enum.Material.Pavement)
	local m = Instance.new("Model")
	m.Name = "Largo"
	m.Parent = Workspace:FindFirstChild("Ilhas") or Workspace
	Largo.model = m

	-- o caminhão atravessado no fundo, com a traseira aberta virada para a pilha
	local yaw = math.rad(118)
	local base = CFrame.new(c + V(-24, 0, 24)) * CFrame.Angles(0, yaw, 0)
	put("papcaminhao", base.Position, yaw, 5)
	local function bloco(s: Vector3, at: CFrame)
		Kit.part(m, s, base * at, Color3.new(), Enum.Material.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "Bloqueio" })
	end
	bloco(V(10.8, 6.6, 8.6), CFrame.new(0, 4.2, -9.4)) -- capô e cabine
	bloco(V(9.8, 3.4, 5.2), CFrame.new(0, 10, -7.2))
	bloco(V(12.4, 9, 19.6), CFrame.new(0, 5.6, 4.8)) -- carroceria
	bloco(V(10, 2, 15.4), CFrame.new(0.7, 12.4, 3.6) * CFrame.Angles(0.16, 0, 0.05)) -- colchão: dá para subir

	-- o abajur da mudança ainda funciona: acende sozinho quando escurece (Controllers/Chefe) e ilumina a briga
	local abajur = Kit.part(m, V(1, 1, 1), base * CFrame.new(3.1, 13.4, 11.7), Color3.new(), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, Name = "Abajur" })
	local luz = Instance.new("PointLight")
	luz.Color = Color3.fromRGB(255, 206, 120)
	luz.Range = 58
	luz.Brightness = 0
	luz.Parent = abajur

	-- caixas esquecidas em volta: servem de degrau e de esconderijo. Nenhuma fica no meio da briga
	for _, s in {
		{ -33, 6, 2.6, 0.3 }, { -35, 1, 2.1, 1.1 }, { -33.4, 5.2, 1.6, -0.5, 2.7 }, { 33, 9, 2.4, -0.4 }, { 35, 14.4, 2, 0.8 },
		{ 21, 31, 2.8, 0.2 }, { 26.4, 29, 2.1, -0.9 }, { 22.4, 31.4, 1.7, 0.7, 2.9 }, { -9, -36, 2.2, 0.5 }, { 31, -17, 2.3, 1.4 },
	} do
		local k = s[3]
		put("papcaixa", c + V(s[1], 0.52 * k + (s[5] or 0), s[2]), s[4], k, true)
	end
	-- quadrado de fita no chão: até onde vai a briga
	local n = 28
	for i = 1, n do
		local a = (i + 0.5) / n * math.pi * 2
		local p = c + V(math.cos(a), 0, math.sin(a)) * (Papelao.RAIO + 1.5)
		Kit.part(m, V(0.9, 0.08, 3.2), CFrame.new(p + V(0, 0.06, 0)) * CFrame.Angles(0, -a + (i % 3 - 1) * 0.06, 0), FITA, Enum.Material.SmoothPlastic, { CanCollide = false, CastShadow = false, Name = "Fita" })
	end
end

return Largo

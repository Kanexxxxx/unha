-- fotografa a historinha: monta o mundo, o elenco e devolve cada instante pedido (peças da cena, câmera, papéis)
local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
require(RS.Shared.Net).init()
require(SSS.Server.Systems.World).init()
local TM = require(SSS.Server.World.TrecoModels)
if not RS:FindFirstChild("Moldes") then TM.publishTemplates({ "coxinha", "capivara", "orelhao", "tucano", "galinha" }, { "comum", "raro", "epico", "melancia", "lendario" }) end
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 900, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local host = Instance.new("Frame") host.Size = UDim2.fromScale(1, 1) host.BackgroundTransparency = 1 host.Parent = sg
local H = require(C.Lib.Historia)
local Animate = require(C.Controllers.Animate)
local Filme = require(C.Controllers.Filme)
Filme.NINHO = NINHO or Filme.NINHO
local desc = Instance.new("HumanoidDescription")
desc.HeadColor, desc.LeftArmColor, desc.RightArmColor = Color3.fromRGB(150, 96, 62), Color3.fromRGB(150, 96, 62), Color3.fromRGB(150, 96, 62)
desc.TorsoColor, desc.LeftLegColor, desc.RightLegColor = Color3.fromRGB(230, 180, 40), Color3.fromRGB(40, 70, 150), Color3.fromRGB(40, 70, 150)
local corpo = Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
corpo:ScaleTo(3.8 / 5) corpo:PivotTo(CFrame.new(0, 6, 30)) corpo.Parent = workspace
local T = require(SSS.Server.Systems.Thieves)
local gam = T._molde and T._molde() or nil
print("gamba", gam ~= nil)
local fita = H.monta(host, { ninho = Filme.ninho(), corpo = corpo, gamba = gam, volta = function() return CFrame.lookAt(Vector3.new(0, 11, 44), Vector3.new(0, 7, 30)) end })
local pasta = workspace.Historinha
-- sem física aqui: as juntas são resolvidas na mão, da raiz para as pontas
local function junta(m)
	local de = {}
	for _, d in m:GetDescendants() do
		if d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
			table.insert(de, { a = d.Attachment0.Parent, b = d.Attachment1.Parent, f = function() return d.Attachment0.Parent.CFrame * d.Attachment0.CFrame * d.Transform * d.Attachment1.CFrame:Inverse() end })
		elseif d:IsA("Motor6D") and d.Part0 and d.Part1 then
			table.insert(de, { a = d.Part0, b = d.Part1, f = function() return d.Part0.CFrame * d.C0 * d.Transform * d.C1:Inverse() end })
		elseif d:IsA("Weld") and d.Part0 and d.Part1 then
			table.insert(de, { a = d.Part0, b = d.Part1, f = function() return d.Part0.CFrame * d.C0 * d.C1:Inverse() end })
		elseif d:IsA("WeldConstraint") and d.Part0 and d.Part1 then
			local rel = d.Part1.CFrame:ToObjectSpace(d.Part0.CFrame)
			local rel2 = d.Part0.CFrame:ToObjectSpace(d.Part1.CFrame)
			table.insert(de, { a = d.Part1, b = d.Part0, f = function() return d.Part1.CFrame * rel end })
			table.insert(de, { a = d.Part0, b = d.Part1, f = function() return d.Part0.CFrame * rel2 end })
		end
	end
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then d.Anchored = true end end
	return function()
		local feito = { [m.HumanoidRootPart] = true }
		local mudou = true
		while mudou do
			mudou = false
			for _, j in de do
				if feito[j.a] and not feito[j.b] then j.b.CFrame = j.f() feito[j.b] = true mudou = true end
			end
		end
	end
end
local gente = {}
for _, n in { "Ator", "Ladrao" } do
	local m = pasta:FindFirstChild(n)
	if m then table.insert(gente, { m = m, f = junta(m), rig = Animate.track(m) }) end
end
local out = {}
local TEMPOS = { TT }
local t = 0
local prox = 1
local custo, quadros = 0, 0
for _, alvo in TEMPOS do
	while t < alvo do
		t = math.min(alvo, t + 1 / 20)
		local c0 = os.clock()
		fita.set(t)
		custo += os.clock() - c0 quadros += 1
		if t > H.D - 0.5 and t < H.E + 1 then
			for _, g in gente do Animate._step(g.rig, os.clock(), 1 / 20) end
		end
	end
	for _, g in gente do g.f() end
	local cam, fov, hora = fita.set(t)
	local sc = exportScene({ pasta })
	out[string.format("%04d", math.floor(alvo * 100 + 0.5))] = { parts = sc.parts, lights = sc.lights, boards = sc.boards, cam = { cam:GetComponents() }, fov = fov, hora = hora, ui = guiRoot(sg) }
end
print("ms por quadro", custo / quadros * 1000)
local antes = #workspace:GetDescendants()
fita.limpa()
print("sobrou", workspace:FindFirstChild("Historinha") ~= nil, "peças", antes)
local lt = 0
for _, d in workspace.Quintal.Chocadeira:GetDescendants() do if d:IsA("BasePart") and d.LocalTransparencyModifier ~= 0 then lt += 1 end end
print("geladeira ainda escondida", lt)
return game:GetService("HttpService"):JSONEncode(out)

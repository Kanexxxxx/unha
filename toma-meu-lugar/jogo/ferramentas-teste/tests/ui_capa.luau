-- fotos da capa viva em vários instantes e telas
local CapaViva = require(game:GetService("ReplicatedFirst").Primeiro.CapaViva)
local telas = {}
local out = {}
local function host(name: string, w: number, h: number): SurfaceGui
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = Vector3.new(16, 8, 1)
	p.Position = Vector3.new(0, 500 + #telas * 20, 0)
	p.Parent = workspace
	local sg = Instance.new("SurfaceGui")
	sg.Name = name
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.CanvasSize = Vector2.new(w, h)
	sg.Parent = p
	table.insert(telas, sg)
	return sg
end
local function foto(nome, w, h, ate, fase, parado, sai)
	local sg = host(nome, w, h)
	local c = CapaViva.monta(sg, parado)
	task.wait()
	local t = 0
	while t < ate do
		c.passo(t, 1 / 30, if type(fase) == "number" then fase else fase(t))
		t += 1 / 30
	end
	if sai then c.sai(sai) end
end
foto("cp1", 844, 390, 0.35, 1)
foto("cp2", 844, 390, 2.0, 2)
foto("cp3", 844, 390, 3.95, 3)
foto("cp4", 844, 390, 6.3, 5)
foto("cp5", 1024, 768, 2.0, 4)
foto("cp6", 390, 844, 3.0, 3)
foto("cp7", 844, 390, 3.0, 3, true)
foto("cp8", 844, 390, 3.0, 5, false, 0.4)
task.wait(0.3)
for _, sg in telas do out[sg.Name] = guiRoot(sg) end
return game:GetService("HttpService"):JSONEncode(out)

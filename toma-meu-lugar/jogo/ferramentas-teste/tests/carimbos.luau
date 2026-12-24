-- carimbo não cobre o que está escrito: 53 documentos, cada linha contra o carimbo de raridade e o de "primeiro da família"
local RS = game:GetService("ReplicatedStorage") require(RS.Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local Doc, Trecos, Formula = require(C.Lib.Documento), require(RS.Shared.Trecos), require(RS.Shared.Formula)
local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.new(16, 8, 1) p.Position = Vector3.new(0, 500, 0) p.Parent = workspace
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = p
Ui.setTestHost(sg)
local T, F = 0, 0
local function cantos(x: number, y: number, w: number, h: number, r: number)
	local o = {} local a = math.rad(r)
	for _, q in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do local dx, dy = q[1] * w / 2, q[2] * h / 2 table.insert(o, Vector2.new(x + dx * math.cos(a) - dy * math.sin(a), y + dx * math.sin(a) + dy * math.cos(a))) end
	return o
end
local function entra(A, B) -- quanto um retângulo girado entra no outro (menor sobra entre os eixos)
	local menor = math.huge
	for _, P in { A, B } do for i = 1, 2 do
		local e = (P[i + 1] - P[i]).Unit
		local a0, a1, b0, b1 = math.huge, -math.huge, math.huge, -math.huge
		for _, v in A do local d = v:Dot(e) a0, a1 = math.min(a0, d), math.max(a1, d) end
		for _, v in B do local d = v:Dot(e) b0, b1 = math.min(b0, d), math.max(b1, d) end
		menor = math.min(menor, math.min(a1, b1) - math.max(a0, b0))
	end end
	return menor
end
local function qd(g: any) return cantos(g.Position.X.Offset, g.Position.Y.Offset, g.Size.X.Offset, g.Size.Y.Offset, g.Rotation) end
for _, d in Trecos.List do
	if Doc.tem(d.id) then
		local papel = Doc.novo(sg, d.id, 350, { hora = "às 07:20, debaixo de chuva", dono = "Comandante Quindão", renda = `+{Formula.short(d.income)}/s`, rarity = d.rarity, first = true }, 5) :: any
		papel.frame.Rotation = 0 task.wait()
		local s, e = qd(papel.selo), qd(papel.extra)
		for i, nome in { "hora", "dono", "renda" } do
			local l = papel.linhas[i]
			local b = l.TextBounds
			local x0 = l.Position.X.Offset + (if l.TextXAlignment == Enum.TextXAlignment.Left then b.X / 2 elseif l.TextXAlignment == Enum.TextXAlignment.Right then l.Size.X.Offset - b.X / 2 else l.Size.X.Offset / 2)
			local t = cantos(x0, l.Position.Y.Offset + l.Size.Y.Offset / 2, b.X, b.Y * 0.72, l.Rotation)
			for k, c in { raridade = s, primeiro = e } do
				T += 1 local n = entra(t, c)
				if n > 0.5 then F += 1 print("FALHOU", d.id, k, "cobre", nome, math.floor(n * 10) / 10, "px") end
			end
		end
		T += 1 local n = entra(s, e) if n > 6 then F += 1 print("FALHOU", d.id, "carimbo sobre carimbo", math.floor(n * 10) / 10) end
		papel.frame:Destroy()
	end
end
print("TOTAL", T, "falhas", F)

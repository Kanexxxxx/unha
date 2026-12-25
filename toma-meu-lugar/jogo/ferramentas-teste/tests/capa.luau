-- capa viva: nada sai do lugar em tela nenhuma, a barra nunca volta e a saída some com tudo
local CapaViva = require(game:GetService("ReplicatedFirst").Primeiro.CapaViva)
local total, falhas = 0, 0
local function ok(c, n) total += 1 if not c then falhas += 1 print("FALHOU", n) end end
ok(#CapaViva.recados == 5, "um recado por etapa")
ok(#CapaViva.imagens == 5, "cinco imagens")
for _, tela in { { 844, 390 }, { 667, 375 }, { 1024, 768 }, { 1920, 1080 }, { 390, 844 }, { 568, 320 } } do
	for _, calmo in { false, true } do
		local p = Instance.new("Part") p.Anchored = true p.Parent = workspace
		local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(tela[1], tela[2]) sg.Parent = p
		local c = CapaViva.monta(sg, calmo)
		task.wait()
		local n = `{tela[1]}x{tela[2]} {calmo}`
		local cheio = c.raiz.Trilha.Cheio
		local antes, bom, dentro, nan = -1, true, true, true
		for q = 0, 260 do
			local t = q / 30
			c.passo(t, 1 / 30, math.clamp(1 + math.floor(t / 1.5), 1, 5))
			local v = cheio.Size.X.Scale
			if v < antes - 1e-6 or v > 1.0001 then bom = false end
			antes = v
			for _, d in c.raiz:GetChildren() do
				if d:IsA("GuiObject") then
					local x, y, w = d.Position.X.Offset, d.Position.Y.Offset, d.Size.X.Offset
					if x ~= x or y ~= y or w ~= w then nan = false end
				end
			end
			if q > 40 then
				for _, nome in { "Letra1", "Letra2", "Letra3", "Letra4", "NoNinho", "Trilha", "Recado", "Cama" } do
					local d = c.raiz[nome]
					local w, h = d.Size.X.Offset, d.Size.Y.Offset
					local x0 = d.Position.X.Offset - w * d.AnchorPoint.X
					local y0 = d.Position.Y.Offset - h * d.AnchorPoint.Y
					if x0 < -2 or x0 + w > tela[1] + 2 or y0 < -tela[2] * 0.03 or y0 + h > tela[2] + 2 then dentro = false end
				end
			end
		end
		ok(bom, "barra só anda para a frente " .. n)
		ok(antes == 1, "barra chega ao ninho " .. n .. " " .. antes)
		ok(nan, "sem número quebrado " .. n)
		ok(dentro, "letreiro e trilha dentro da tela " .. n)
		ok(c.raiz.Recado.Text == CapaViva.recados[5], "recado final " .. n)
		ok(c.raiz.Recado.TextBounds.X <= c.raiz.Recado.Size.X.Offset + 2, "recado cabe " .. n)
		c.sai(0.5) c.sai(1)
		if calmo then ok(c.raiz.Position.Y.Scale <= -1, "sobe inteira " .. n)
		else
			local sobrou = 0
			for _, d in c.raiz:GetChildren() do if d:IsA("GuiObject") and d.Visible and (d.Name ~= "Luva" or d.ImageTransparency < 1) then sobrou += 1 end end
			ok(sobrou == 0 and c.raiz.BackgroundTransparency == 1, "nada fica na tela " .. n)
		end
		p:Destroy()
	end
end
print("TOTAL " .. total .. " falhas " .. falhas)

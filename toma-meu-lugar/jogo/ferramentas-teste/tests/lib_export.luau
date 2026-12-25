-- Exportador de cena para o fotógrafo local (three.js + canvas). Colado no início dos scripts de teste.
local HttpService = game:GetService("HttpService")
local function rr(n: number): number
	return math.floor(n * 100 + 0.5) / 100
end
local function cfArr(cf: CFrame)
	local x, y, z, a, b, c, d, e, f, g, h, i = cf:GetComponents()
	return { rr(x), rr(y), rr(z), rr(a), rr(b), rr(c), rr(d), rr(e), rr(f), rr(g), rr(h), rr(i) }
end
local function hex(c: Color3): string
	return c:ToHex()
end
local function seq(cs: ColorSequence)
	local out = {}
	for _, k in cs.Keypoints do
		table.insert(out, { rr(k.Time), hex(k.Value) })
	end
	return out
end
local function nseq(ns: NumberSequence)
	local out = {}
	for _, k in ns.Keypoints do
		table.insert(out, { rr(k.Time), rr(k.Value) })
	end
	return out
end

local function scaleUp(g: Instance): number
	local k = 1
	local a: Instance? = g
	while a do
		local us = a:FindFirstChildOfClass("UIScale")
		if us then k *= us.Scale end
		a = a.Parent
	end
	return k
end
local function guiNode(g: Instance, origin: Vector2): any
	if not g:IsA("GuiObject") then
		return nil
	end
	if not g.Visible then
		return nil
	end
	local n: any = {
		k = g.ClassName,
		n = g.Name,
		p = { rr(g.AbsolutePosition.X - origin.X), rr(g.AbsolutePosition.Y - origin.Y) },
		s = { rr(g.AbsoluteSize.X), rr(g.AbsoluteSize.Y) },
		r = rr(g.AbsoluteRotation),
		bg = hex(g.BackgroundColor3),
		bt = rr(g.BackgroundTransparency),
		zi = g.ZIndex,
		lo = g.LayoutOrder,
		clip = g.ClipsDescendants,
	}
	if g:IsA("CanvasGroup") then
		n.gt = rr(g.GroupTransparency)
	end
	local corner = g:FindFirstChildOfClass("UICorner")
	if corner then
		n.cr = { rr(corner.CornerRadius.Scale), rr(corner.CornerRadius.Offset) }
	end
	for _, st in g:GetChildren() do
		if st:IsA("UIStroke") and st.Enabled then
			local entry = { hex(st.Color), rr(st.Thickness), rr(st.Transparency), st.ApplyStrokeMode.Name }
			if st.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual and (g:IsA("TextLabel") or g:IsA("TextButton") or g:IsA("TextBox")) then
				n.ts = entry
			else
				n.st = entry
			end
		end
	end
	local grad = g:FindFirstChildOfClass("UIGradient")
	if grad and grad.Enabled then
		n.gr = { c = seq(grad.Color), t = nseq(grad.Transparency), r = rr(grad.Rotation), o = { rr(grad.Offset.X), rr(grad.Offset.Y) } }
	end
	if g:IsA("TextLabel") or g:IsA("TextButton") or g:IsA("TextBox") then
		local ff = g.FontFace
		n.tx = g.ContentText
		n.ff = ff.Family
		n.fw = ff.Weight.Value
		n.fs = rr(if g.TextScaled then g.TextBounds.Y else g.TextSize * scaleUp(g))
		if g.MaxVisibleGraphemes >= 0 then
			n.tx = string.sub(n.tx, 1, (utf8.offset(n.tx, g.MaxVisibleGraphemes + 1) or #n.tx + 1) - 1)
		end
		n.tc = hex(g.TextColor3)
		n.tt = rr(g.TextTransparency)
		n.xa = g.TextXAlignment.Name
		n.ya = g.TextYAlignment.Name
		n.wr = g.TextWrapped or g.TextScaled
		n.sc = g.TextScaled
		local tsc = g:FindFirstChildOfClass("UITextSizeConstraint")
		if tsc and g.TextScaled then
			local k = 1
			local a: Instance? = g
			while a do
				local us = a:FindFirstChildOfClass("UIScale")
				if us then
					k *= us.Scale
				end
				a = a.Parent
			end
			n.mx = rr(tsc.MaxTextSize * k)
		end
		n.tb = { rr(g.TextBounds.X), rr(g.TextBounds.Y) }
		n.lh = rr(g.LineHeight)
	end
	if g:IsA("ViewportFrame") then
		local m = g:FindFirstChildWhichIsA("Model", true)
		n.vp = m and m.Name
		n.ic = hex(g.ImageColor3)
		n.it = rr(g.ImageTransparency)
		local cam = g.CurrentCamera
		if cam then
			local ps = {}
			for _, d in g:GetDescendants() do
				if d:IsA("BasePart") and d.Transparency < 0.97 and (d:GetAttribute("MeshKey") or d.Name == "Palpebra") then
					table.insert(ps, { mk = d:GetAttribute("MeshKey") or "", c = cfArr(d.CFrame), z = { rr(d.Size.X), rr(d.Size.Y), rr(d.Size.Z) }, k = hex(d.Color), t = rr(d.Transparency), m = d.Material.Name, x = if d:IsA("MeshPart") then string.match(d.TextureID, "%d+") else nil })
				end
			end
			local fx, ordem = {}, 0
			for _, d in g:GetDescendants() do
				local pai = d.Parent
				if d:IsA("Decal") and pai and pai:IsA("BasePart") and string.sub(pai.Name, 1, 6) == "Fulgor" and d.Face == Enum.NormalId.Front and d.Transparency < 0.98 then
					ordem += 1
					local u, v, w = 0, 0, 1
					if d:IsA("Texture") then
						w = pai.Size.X / d.StudsPerTileU
						u, v = d.OffsetStudsU / d.StudsPerTileU, d.OffsetStudsV / d.StudsPerTileV
					end
					table.insert(fx, { im = string.match(d.Texture, "%d+"), c = cfArr(pai.CFrame), z = { rr(pai.Size.X), rr(pai.Size.Y) }, k = { rr(d.Color3.R), rr(d.Color3.G), rr(d.Color3.B) }, t = rr(d.Transparency), o = ordem, uv = { u, v, w } })
				end
			end
			n.v3 = { fx = fx, cam = cfArr(cam.CFrame), fov = cam.FieldOfView, parts = ps }
		end
	end
	if g:IsA("ImageLabel") or g:IsA("ImageButton") then
		n.im = g.Image
		n.ir = { g.ImageRectOffset.X, g.ImageRectOffset.Y, g.ImageRectSize.X, g.ImageRectSize.Y }
		n.ic = hex(g.ImageColor3)
		n.it = rr(g.ImageTransparency)
	end
	local kids = {}
	for _, c in g:GetChildren() do
		local cn = guiNode(c, origin)
		if cn then
			table.insert(kids, cn)
		end
	end
	if #kids > 0 then
		n.ch = kids
	end
	return n
end

local function guiRoot(gui: LayerCollector): any
	local origin = gui.AbsolutePosition
	local kids = {}
	for _, c in gui:GetChildren() do
		local cn = guiNode(c, origin)
		if cn then
			table.insert(kids, cn)
		end
	end
	return { size = { gui.AbsoluteSize.X, gui.AbsoluteSize.Y }, ch = kids }
end

local function exportScene(roots: { Instance }): any
	local parts, lights, surfaces, boards = {}, {}, {}, {}
	local FX = {}
	local seen: { [Instance]: boolean } = {}
	local function visit(inst: Instance)
		if seen[inst] then
			return
		end
		seen[inst] = true
		if inst:IsA("BasePart") then
			local shape = "Block"
			if inst:IsA("Part") then
				shape = inst.Shape.Name
			elseif inst:IsA("WedgePart") then
				shape = "Wedge"
			elseif inst:IsA("CornerWedgePart") then
				shape = "CornerWedge"
			elseif inst:IsA("TrussPart") then
				shape = "Truss"
			else
				shape = inst.ClassName
			end
			local size = inst.Size
			local sm = inst:FindFirstChildOfClass("SpecialMesh")
			if sm and sm.MeshType == Enum.MeshType.Sphere then
				shape = "Ellipsoid"
				size = size * sm.Scale
			end
			local dec = inst.Name == "ChaoPintado" and inst:FindFirstChildOfClass("Decal")
			if dec then
				table.insert(parts, { dc = string.match(dec.Texture, "%d+"), z = { rr(size.X), rr(size.Y), rr(size.Z) }, c = cfArr(inst.CFrame), k = "ffffff", m = "SmoothPlastic", t = 0, rf = 0, n = "ChaoPintado" })
			elseif inst.Transparency < 0.98 then
				table.insert(parts, {
					s = shape,
					z = { rr(size.X), rr(size.Y), rr(size.Z) },
					c = cfArr(inst.CFrame),
					k = hex(inst.Color),
					m = inst.Material.Name,
					t = rr(inst.Transparency),
					rf = rr(inst.Reflectance),
					n = inst.Name,
					mk = inst:GetAttribute("MeshKey"),
				})
			end
		elseif inst:IsA("Light") and inst.Enabled then
			local host = inst.Parent
			local cf = if host and host:IsA("BasePart") then host.CFrame elseif host and host:IsA("Attachment") then host.WorldCFrame else nil
			if cf then
				local l: any = { k = inst.ClassName, c = cfArr(cf), col = hex(inst.Color), b = rr(inst.Brightness), sh = inst.Shadows }
				if inst:IsA("PointLight") then
					l.rg = rr(inst.Range)
				elseif inst:IsA("SpotLight") then
					l.rg = rr(inst.Range)
					l.a = rr(inst.Angle)
					l.f = inst.Face.Name
				elseif inst:IsA("SurfaceLight") then
					l.rg = rr(inst.Range)
					l.a = rr(inst.Angle)
					l.f = inst.Face.Name
				end
				table.insert(lights, l)
			end
		elseif inst:IsA("SurfaceGui") and inst.Parent and inst.Parent.Name == "Fulgor" and inst.Face == Enum.NormalId.Back then
			seen[inst] = true -- o avesso da fita: a frente já é vista dos dois lados na foto
		elseif inst:IsA("SurfaceGui") and inst.Parent and inst.Parent.Name == "Fulgor" then
			local host = inst.Parent :: BasePart
			for _, im in inst:GetChildren() do
				if im:IsA("ImageLabel") and im.ImageTransparency < 0.98 then
					local r = math.rad(im.Rotation) * (if inst.Face == Enum.NormalId.Back then 1 else -1)
					table.insert(FX, { q = 1, im = string.match(im.Image, "%d+"), z = { rr(host.Size.X * im.Size.X.Scale), rr(host.Size.Y * im.Size.Y.Scale) }, c = cfArr(host.CFrame * CFrame.new(0, 0, (if inst.Face == Enum.NormalId.Back then 0.01 else -0.01) * im.ZIndex) * CFrame.Angles(0, 0, r) * (if inst.Face == Enum.NormalId.Back then CFrame.Angles(0, math.pi, 0) else CFrame.identity)), k = hex(im.ImageColor3), t = rr(im.ImageTransparency), b = inst.Brightness, o = im.ZIndex })
				end
			end
		elseif inst:IsA("Beam") and inst.Enabled and inst.Attachment0 and inst.Attachment1 then
			local a, b = inst.Attachment0.WorldPosition, inst.Attachment1.WorldPosition
			table.insert(FX, { bm = 1, a = { rr(a.X), rr(a.Y), rr(a.Z) }, d = { rr(b.X), rr(b.Y), rr(b.Z) }, w = { rr(inst.Width0), rr(inst.Width1) }, cs = seq(inst.Color), ts = nseq(inst.Transparency), b = inst.Brightness, le = inst.LightEmission })
		elseif inst:IsA("ParticleEmitter") and inst.Enabled then
			local host = inst.Parent :: BasePart
			table.insert(FX, { pe = 1, im = string.match(inst.Texture, "%d+"), c = cfArr(host.CFrame), hz = { rr(host.Size.X), rr(host.Size.Y), rr(host.Size.Z) }, rate = inst.Rate, lt = { rr(inst.Lifetime.Min), rr(inst.Lifetime.Max) }, sp = { rr(inst.Speed.Min), rr(inst.Speed.Max) }, sa = inst.SpreadAngle.X, ac = { rr(inst.Acceleration.X), rr(inst.Acceleration.Y), rr(inst.Acceleration.Z) }, dg = rr(inst.Drag), cs = seq(inst.Color), ts = nseq(inst.Transparency), ss = nseq(inst.Size), ro = { inst.Rotation.Min, inst.Rotation.Max }, rs = { inst.RotSpeed.Min, inst.RotSpeed.Max }, le = rr(inst.LightEmission), b = rr(inst.Brightness), fb = if inst.FlipbookLayout == Enum.ParticleFlipbookLayout.Grid4x4 then inst.FlipbookMode.Name else nil, zo = rr(inst.ZOffset) })
		elseif inst:IsA("SurfaceGui") and inst.Enabled then
			local host = inst.Adornee or inst.Parent
			if host and host:IsA("BasePart") then
				table.insert(surfaces, { part = { z = { rr(host.Size.X), rr(host.Size.Y), rr(host.Size.Z) }, c = cfArr(host.CFrame) }, face = inst.Face.Name, ls = inst.LightInfluence, tree = guiRoot(inst) })
			end
		elseif inst:IsA("BillboardGui") and inst.Enabled then
			local host = inst.Adornee or inst.Parent
			local pos = if host and host:IsA("BasePart") then host.Position elseif host and host:IsA("Attachment") then host.WorldPosition else nil
			if pos then
				table.insert(boards, {
					pos = { rr(pos.X), rr(pos.Y), rr(pos.Z) },
					off = { rr(inst.StudsOffset.X + inst.StudsOffsetWorldSpace.X), rr(inst.StudsOffset.Y + inst.StudsOffsetWorldSpace.Y), rr(inst.StudsOffset.Z + inst.StudsOffsetWorldSpace.Z) },
					sz = { rr(inst.Size.X.Scale), rr(inst.Size.X.Offset), rr(inst.Size.Y.Scale), rr(inst.Size.Y.Offset) },
					top = inst.AlwaysOnTop,
					tree = guiRoot(inst),
				})
			end
		end
		for _, c in inst:GetChildren() do
			visit(c)
		end
	end
	for _, r in roots do
		visit(r)
	end
	local L = game:GetService("Lighting")
	local atm = L:FindFirstChildOfClass("Atmosphere")
	return {
		parts = parts,
		lights = lights,
		surfaces = surfaces,
		fx = FX,
		boards = boards,
		lighting = {
			amb = hex(L.Ambient),
			oamb = hex(L.OutdoorAmbient),
			br = L.Brightness,
			clock = L.ClockTime,
			lat = L.GeographicLatitude,
			atm = if atm then { d = atm.Density, c = hex(atm.Color), h = rr(atm.Haze) } else nil,
		},
	}
end

-- Terreno: para cada coluna de 4 studs, altura de cima, de baixo e material do topo
local function exportTerrain(half: number, y0: number, y1: number, cx: number?, cz: number?): any
	local ox, oz = cx or 0, cz or 0
	local T = workspace.Terrain
	local region = Region3.new(Vector3.new(ox - half, y0, oz - half), Vector3.new(ox + half, y1, oz + half)):ExpandToGrid(4)
	local ch = T:ReadVoxelChannels(region, 4, { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" })
	local mats, occ, liq = ch.SolidMaterial, ch.SolidOccupancy, ch.LiquidOccupancy
	local size = region.Size / 4
	size = Vector3.new(math.round(size.X), math.round(size.Y), math.round(size.Z))
	local agua = {}
	local minC = region.CFrame.Position - region.Size / 2
	local top, bot, mt = {}, {}, {}
	local names: { [string]: number } = {}
	local list = {}
	for x = 1, size.X do
		for z = 1, size.Z do
			local t, b, m = nil, nil, 0
			local ag = -999
			for y = size.Y, 1, -1 do
				if liq[x][y][z] > 0.05 then
					ag = rr(minC.Y + (y - 1 + liq[x][y][z]) * 4)
					break
				end
			end
			table.insert(agua, ag)
			for y = size.Y, 1, -1 do
				local mm = mats[x][y][z]
				local o = occ[x][y][z]
				if mm ~= Enum.Material.Air and o > 0.05 then
					local base = minC.Y + (y - 1) * 4
					if not t then
						t = base + o * 4 + 2 -- o Roblox desenha o chão meia célula acima (medido com raio)
						local nm = mm.Name
						if not names[nm] then
							table.insert(list, nm)
							names[nm] = #list
						end
						m = names[nm]
					end
					b = base + (1 - o) * 4
				end
			end
			table.insert(top, if t then rr(t) else 0)
			table.insert(bot, if b then rr(b) else 0)
			table.insert(mt, m)
		end
	end
	local tinta = {}
	for _, n in { "Pavement", "Cobblestone", "Limestone", "LeafyGrass", "Ground", "Mud", "Sand", "Slate", "Rock", "Snow", "Glacier", "Ice", "Basalt", "CrackedLava", "Sandstone", "Salt", "Asphalt", "Grass" } do
		local c = workspace.Terrain:GetMaterialColor((Enum.Material :: any)[n])
		tinta[n] = { rr(c.R * 255), rr(c.G * 255), rr(c.B * 255) }
	end
	-- caverna: manda o miolo também (ocupação e material de cada cubo), porque altura por coluna só sabe fazer morro
	local vox = nil
	if _G.VOXEL then
		local oc, mt3 = table.create(size.X * size.Z), table.create(size.X * size.Z)
		for x = 1, size.X do
			for z = 1, size.Z do
				local a, b = table.create(size.Y), table.create(size.Y)
				for y = 1, size.Y do
					local nm = mats[x][y][z].Name
					local o = if nm == "Air" then 0 else occ[x][y][z]
					if o > 0.02 and not names[nm] then
						table.insert(list, nm)
						names[nm] = #list
					end
					a[y] = string.char(48 + math.round(o * 40))
					b[y] = string.char(48 + (if o > 0.02 then names[nm] else 0))
				end
				table.insert(oc, table.concat(a))
				table.insert(mt3, table.concat(b))
			end
		end
		vox = { y0 = rr(minC.Y), ny = size.Y, occ = oc, mat = mt3 }
	end
	return { vox = vox, agua = agua, tinta = tinta, min = { rr(minC.X), rr(minC.Z) }, nx = size.X, nz = size.Z, cell = 4, top = top, bot = bot, mat = mt, names = list }
end

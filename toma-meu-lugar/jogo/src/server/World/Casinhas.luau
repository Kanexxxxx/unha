--!strict
-- Ergue as casas de shared/Casas: aplaina o chão, cava o porão e monta casca, sala, porão, porta e canastra.
-- A malha não segura ninguém: quem segura são paredes invisíveis medidas na própria escultura
-- (CasasMedidas), por isso dá para encostar no fogão sem atravessar e sem travar no vazio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Casas = require(ReplicatedStorage.Shared.Casas)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Relevo = require(ReplicatedStorage.Shared.Relevo)
local Kit = require(script.Parent.Kit)
local Medidas = require(script.Parent.CasasMedidas)
local TrecoModels = require(script.Parent.TrecoModels)

local M = Enum.Material
local K = Casas.K
local SOIL: { [string]: Enum.Material } = { feira = M.Limestone, igarape = M.Mud, freezer = M.Snow, sertao = M.Sandstone, panelao = M.Basalt }

local STONE: { [string]: { Color3 } } = {
	jaca = { Color3.fromRGB(168, 142, 104), Color3.fromRGB(150, 124, 90) },
	peixe = { Color3.fromRGB(124, 82, 50), Color3.fromRGB(104, 68, 42) },
	iglu = { Color3.fromRGB(196, 222, 240), Color3.fromRGB(216, 236, 248) },
	chapeu = { Color3.fromRGB(186, 112, 66), Color3.fromRGB(164, 94, 54) },
	bule = { Color3.fromRGB(92, 80, 76), Color3.fromRGB(76, 66, 64) },
}

export type House = { id: string, frame: CFrame, model: Model, chest: Vector3, site: { number } }

local Casinhas = {}
Casinhas.list = {} :: { [string]: House }

-- Onde a pessoa vê a casa ao chegar; o iglu fica no meio do lago gelado. Daqui, o ajuste fino procura
-- o ponto mais plano e mais folgado em volta.
local NEAR: { [string]: { number } } = { feira = { -30, -100 }, igarape = { -30, -110 }, freezer = { -4, -16 }, sertao = { -40, -76 }, panelao = { -32, -114 } }

local function site(ilha: Ilhas.Ilha, used: { { number } }): (number, number)
	local best, bx, bz = math.huge, 0, 0
	local id = ilha.id
	local cx: number, cz: number = NEAR[id][1], NEAR[id][2]
	for x = cx - 22, cx + 22, 2 do
		for z = cz - 22, cz + 22, 2 do
			if (math.abs(x) < 26 and z < -40) or x * x + z * z > (ilha.radius - 10) ^ 2 then
				continue -- estrada, ou perto demais da borda
			end
			local near = 0
			for _, u in used do
				near = math.max(near, u[3] + 17 - math.sqrt((x - u[1]) ^ 2 + (z - u[2]) ^ 2))
			end
			local lo: number = math.huge
			local hi: number = -math.huge
			for i = 0, 15 do
				local a = i / 16 * math.pi * 2
				for _, d in { 0, 9, 17, 21 } do
					local y = Relevo.height(id, x + math.cos(a) * d, z + math.sin(a) * d)
					lo = math.min(lo, y)
					hi = math.max(hi, y)
				end
			end
			local score = (hi - lo) * 2 + near * 6 + math.sqrt((x - cx) ^ 2 + (z - cz) ^ 2) * 0.05
			if score < best then
				best, bx, bz = score, x, z
			end
		end
	end
	return bx, bz
end

local function dig(ilha: Ilhas.Ilha, base: CFrame)
	local t = Workspace.Terrain
	local g = base.Position
	local soil = SOIL[ilha.id] or M.Grass
	-- platô firme embaixo e ar limpo em cima
	t:FillCylinder(CFrame.new(g + Vector3.new(0, -12, 0)), 24, 20, soil)
	t:FillCylinder(CFrame.new(g + Vector3.new(0, 15, 0)), 29.6, 20, M.Air)
	-- Porão: cavado cubo por cubo. FillCylinder arredonda e deixa migalha de terra dentro da sala.
	-- Entre cubo cheio e cubo vazio a superfície passa no meio do caminho, daí a folga de meio cubo.
	local lo = ((g - Vector3.new(16, 20, 16)) / 4):Floor() * 4
	local region = Region3.new(lo, lo + Vector3.new(36, 28, 36))
	local mats, occ = t:ReadVoxels(region, 4)
	for i = 1, 9 do
		for j = 1, 7 do
			for k = 1, 9 do
				local d = lo + Vector3.new(i * 4 - 2, j * 4 - 2, k * 4 - 2) - g
				if d.X * d.X + d.Z * d.Z < 12.2 ^ 2 and d.Y > Casas.DEEP * K - 1.5 then
					mats[i][j][k] = M.Air
					occ[i][j][k] = 0
				end
			end
		end
	end
	t:WriteVoxels(region, 4, mats, occ)
end

-- `seen`: raios (passo, chuva, companheiro) enxergam; parede invisível não, senão a chuva pinga no ar
local function solid(m: Instance, size: Vector3, cf: CFrame, mat: Enum.Material?, seen: boolean?): Part
	return Kit.part(m, size, cf, Color3.new(1, 1, 1), mat or M.SmoothPlastic, { Transparency = 1, CastShadow = false, CanQuery = seen == true, Name = "Parede" })
end

-- cerca de paredes seguindo os raios medidos; `skip` é o vão da porta
local function ring(m: Instance, base: CFrame, rs: { number }, y0: number, y1: number, inward: boolean, door: boolean)
	local n = #rs
	for i = 1, n do
		local j = i % n + 1
		-- a porta é o raio 22 (270 graus): os dois pedaços que encostam nele ficam abertos
		if door and (i == 21 or i == 22) then
			continue
		end
		local a, b = (i - 1) / n * math.pi * 2, i / n * math.pi * 2
		local p = Vector3.new(math.cos(a) * rs[i], 0, math.sin(a) * rs[i]) * K
		local q = Vector3.new(math.cos(b) * rs[j], 0, math.sin(b) * rs[j]) * K
		local mid, d = (p + q) / 2, q - p
		if d.Magnitude < 0.05 then
			continue
		end
		local out = Vector3.new(-d.Z, 0, d.X).Unit
		if out:Dot(mid) < 0 then
			out = -out
		end
		local at = mid + out * (if inward then -0.5 else 0.5) + Vector3.new(0, (y0 + y1) / 2, 0)
		solid(m, Vector3.new(1, y1 - y0, d.Magnitude + 0.3), base * CFrame.lookAt(at, at + d))
	end
end

local function mesh(m: Instance, key: string, cf: CFrame, k: number, name: string): MeshPart?
	local mp, c = TrecoModels.meshClone("ilha_" .. key)
	if not mp or not c then
		return nil
	end
	mp.Size *= k
	mp.CFrame = cf * CFrame.new(c.Position * k) * c.Rotation
	mp.CastShadow = name == "Casca"
	mp.Name = name
	mp.Parent = m
	return mp
end

function Casinhas.build(ilha: Ilhas.Ilha, frame: CFrame, used: { { number } }, parent: Instance)
	local def: Casas.Casa? = nil
	for _, c in Casas.List do
		if c.ilha == ilha.id then
			def = c
		end
	end
	if not def then
		return
	end
	local c: Casas.Casa = def
	local x, z = site(ilha, used)
	table.insert(used, { x, z, 21 })
	local far = math.sqrt(x * x + (z + 6) ^ 2)
	table.insert(used, { x - x / far * 26, z - (z + 6) / far * 26, 9 }) -- nada planta na frente da porta
	local at = (frame * CFrame.new(x, Relevo.height(ilha.id, x, z), z)).Position
	-- a frente (-Z) olha para o meio da região
	local heart = (frame * CFrame.new(0, 0, -6)).Position
	local base = CFrame.lookAt(at, Vector3.new(heart.X, at.Y, heart.Z))
	dig(ilha, base)
	base += Vector3.new(0, if c.id == "peixe" then 1.5 else 0.8, 0) -- acima do capim, um degrau só

	local m = Kit.model(parent, "Casa_" .. c.id)
	m:SetAttribute("Casa", c.id)
	m:SetAttribute("Base", base)
	local key = "casa" .. c.id .. "_"
	mesh(m, key .. "fora", base, K, "Casca")
	mesh(m, key .. "dentro", base, K, "Sala")
	mesh(m, key .. "porao", base, K, "Porao")
	local leaf = mesh(m, key .. "porta", base * CFrame.new(0, 0, c.door * K), K, "Porta")
	if leaf then
		leaf:SetAttribute("Dobra", base * CFrame.new(-Casas.DOOR_W * K, 0, c.door * K))
	end

	-- chão da sala em quatro pedaços, em volta do buraco da escada
	local h = Casas.HOLE
	local R = 4.7
	for _, s in { { -R, h.x0, -R, R }, { h.x1, R, -R, R }, { h.x0, h.x1, -R, h.z0 }, { h.x0, h.x1, h.z1, R } } do
		solid(m, Vector3.new((s[2] - s[1]) * K, 1.6, (s[4] - s[3]) * K), base * CFrame.new((s[1] + s[2]) / 2 * K, -0.8, (s[3] + s[4]) / 2 * K), c.floor, true).Name = "Piso"
	end
	solid(m, Vector3.new(Casas.R * 2 * K + 2, 1, Casas.R * 2 * K + 2), base * CFrame.new(0, Casas.DEEP * K - 0.5, 0), c.below, true).Name = "Piso"
	-- escada: uma cunha com a mesma rampa dos degraus (o lado alto da cunha é o +Z dela)
	local drop = -Casas.DEEP * K
	Kit.wedge(m, Vector3.new((h.x1 - h.x0) * K, drop, Casas.RUN * K), base * CFrame.new((h.x0 + h.x1) / 2 * K, -drop / 2, (h.z0 + Casas.RUN / 2) * K) * CFrame.Angles(0, math.pi, 0), Color3.new(1, 1, 1), c.floor, { Transparency = 1, CastShadow = false, Name = "Escada" })
	-- beirada do buraco: o lado do fundo e os lados compridos têm guarda baixa, para ninguém cair de costas
	for _, s in { { h.x0 - 0.04, (h.z0 + h.z1) / 2 + 0.25, 0.1, h.z1 - h.z0 - 0.5 }, { (h.x0 + h.x1) / 2, h.z1 + 0.05, h.x1 - h.x0, 0.1 } } do
		solid(m, Vector3.new(s[3] * K, 3, s[4] * K), base * CFrame.new(s[1] * K, 1.5, s[2] * K))
	end
	local rail = Color3.fromRGB(122, 78, 46)
	local function post(px: number, pz: number): Vector3
		local p = (base * CFrame.new(px * K, 0, pz * K)).Position
		Kit.tube(m, p, p + Vector3.new(0, 2.7, 0), 0.32, rail, M.Wood, { CanCollide = false })
		Kit.ball(m, 0.5, p + Vector3.new(0, 2.85, 0), Color3.fromRGB(242, 180, 44), M.SmoothPlastic, { CanCollide = false })
		return p + Vector3.new(0, 2.4, 0)
	end
	local p1, p2, p3 = post(h.x0 - 0.06, h.z0 + 0.5), post(h.x0 - 0.06, h.z1 + 0.06), post(h.x1 + 0.02, h.z1 + 0.06)
	for _, y in { 0, -1.1 } do
		Kit.tube(m, p1 + Vector3.new(0, y, 0), p2 + Vector3.new(0, y, 0), 0.22, rail, M.Wood, { CanCollide = false })
		Kit.tube(m, p2 + Vector3.new(0, y, 0), p3 + Vector3.new(0, y, 0), 0.22, rail, M.Wood, { CanCollide = false })
	end

	-- alicerce: anel de pedra (estaca, no peixe) que tapa o vão entre a soleira e o terreno
	local base1, base2 = STONE[c.id][1], STONE[c.id][2]
	for i = 1, 30 do
		local turn = CFrame.Angles(0, i / 30 * math.pi * 2, 0)
		Kit.part(m, Vector3.new(3.2, 5.2, 1.4), base * turn * CFrame.new(0, -3.5 - (i % 2) * 0.12, 14.1 + (i % 3) * 0.12), if i % 2 == 0 then base1 else base2, if c.id == "peixe" then M.Wood else M.Brick, { Name = "Alicerce", CanCollide = false })
	end

	local med = Medidas[c.id]
	ring(m, base, med.dentro, 0, c.top * K, false, true)
	ring(m, base, med.fora, -1, 13, true, true)
	-- embaixo, os raios que batem na escada valem a parede: quem segura ali é a própria rampa
	local below = {}
	for i, v in med.porao do
		below[i] = if v < 1.5 then Casas.R else v
	end
	ring(m, base, below, Casas.DEEP * K, Casas.CEIL * K, false, false)
	-- batentes: fecham o vão entre a parede de dentro e a de fora
	for _, s in { -1, 1 } do
		local z0, z1 = c.door - 0.35, -math.min(med.dentro[21], med.dentro[23]) * 0.95
		solid(m, Vector3.new(0.9, 9, math.max(0.6, (z1 - z0) * K)), base * CFrame.new(s * (Casas.DOOR_W * K + 0.5), 4.5, (z0 + z1) / 2 * K))
	end
	solid(m, Vector3.new(c.rx * 1.7 * K, 1, c.rz * 1.7 * K), base * CFrame.new(0, (c.top + 0.35) * K, 0)).Name = "Teto"

	local function light(px: number, py: number, pz: number, color: Color3, range: number, power: number)
		local lamp = Kit.part(m, Vector3.new(0.4, 0.4, 0.4), base * CFrame.new(px * K, py * K, pz * K), color, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false, Name = "Luz" })
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows = color, range, power, false
		l.Parent = lamp
	end
	light(-0.4, math.min(c.top - 1, 3.4), 0, c.light, 26, 1.3)
	light(-0.5, -1.7, 0, c.lightBelow, 20, 1.6)

	-- a canastra do porão
	local chest = base * CFrame.new(Casas.CHEST[1] * K, Casas.DEEP * K, Casas.CHEST[2] * K)
	local box = Kit.model(m, "Canastra")
	mesh(box, "canastra", chest, 1.25, "Fundo")
	local lid = mesh(box, "canastratampa", chest * CFrame.new(0, 1.78, 0), 1.25, "Tampa")
	if lid then
		lid:SetAttribute("Dobra", chest * CFrame.new(0, 1.78, 1.05))
	end
	local hit = solid(box, Vector3.new(3.3, 2.6, 2.2), chest * CFrame.new(0, 1.3, 0))
	hit.Name = "Corpo"
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Casa_bau"
	prompt.ObjectText = c.cellar
	prompt.ActionText = "ABRIR"
	prompt.HoldDuration = 0.35
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom -- quem desenha é o Chamado
	prompt:SetAttribute("Casa", c.id)
	prompt.Parent = hit
	Casinhas.list[c.id] = { id = c.id, frame = base, model = m, chest = chest.Position, site = { x, z } }
end

return Casinhas

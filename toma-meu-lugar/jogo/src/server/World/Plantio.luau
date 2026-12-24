--!strict
-- Veste o continente: mata, roça, pedra, porteira de cada região, ponte, placas e as portas mágicas.
-- Nada nasce em estrada, água, barranco ou dentro do coração das regiões (esses são do Arquipelago).
-- Árvore grande tem só o tronco sólido: a copa não vira parede invisível.
-- Miudeza de chão (flor, folha, pedrinha) é do cliente, em Controllers/Miudezas, só em volta de quem joga.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Gente = require(ReplicatedStorage.Shared.Moradores)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Arquipelago = require(script.Parent.Arquipelago)
local Mexe = require(ReplicatedStorage.Shared.Mexe)
local Casinhas = require(script.Parent.Casinhas)
local Kit = require(script.Parent.Kit)
local Pendura = require(script.Parent.Pendura)
local TrecoModels = require(script.Parent.TrecoModels)

local C = Config.Colors
local M = Enum.Material
local rng = Random.new(4747)

export type Prop = { at: Vector3, r: number, model: BasePart, ready: number, tree: boolean? }
export type Porta = { id: string, frame: CFrame, model: Model }

local Plantio = {}
Plantio.spots = {} :: { [string]: { Vector3 } } -- cantos de ovo espalhados pela região
Plantio.props = {} :: { Prop } -- o que reage a soco
Plantio.portas = {} :: { Porta }
Plantio.peak = Vector3.zero -- topo da Serra: é aqui que o raio gosta de cair
Plantio.scarecrow = nil :: BasePart?

local root: Folder
local folders: { [string]: Model } = {}
local used: { [number]: { { number } } } = {} -- ocupação em quadras de 40 studs

local function key(x: number, z: number): number
	return math.floor(x / 40) * 1000 + math.floor(z / 40)
end
local function busy(x: number, z: number, r: number): boolean
	for dx = -1, 1 do
		for dz = -1, 1 do
			local list = used[key(x + dx * 40, z + dz * 40)]
			if list then
				for _, u in list do
					if (x - u[1]) ^ 2 + (z - u[2]) ^ 2 < (u[3] + r) ^ 2 then
						return true
					end
				end
			end
		end
	end
	return false
end
local function take(x: number, z: number, r: number)
	local k = key(x, z)
	local list = used[k]
	if not list then
		list = {}
		used[k] = list
	end
	table.insert(list, { x, z, r })
end

local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
ray.IgnoreWater = true
local function ground(x: number, z: number): Vector3
	ray.FilterDescendantsInstances = { Workspace.Terrain }
	local h = Continente.height(x, z)
	local hit = Workspace:Raycast(Vector3.new(x, h + 24, z), Vector3.new(0, -60, 0), ray)
	return if hit then hit.Position else Vector3.new(x, h, z)
end
Plantio.ground = ground

local function slope(x: number, z: number, d: number): number
	local h = Continente.height(x, z)
	return math.max(
		math.abs(Continente.height(x + d, z) - h),
		math.abs(Continente.height(x - d, z) - h),
		math.abs(Continente.height(x, z + d) - h),
		math.abs(Continente.height(x, z - d) - h)
	) / d
end

-- dentro do coração de uma região?
local function inHeart(x: number, z: number, pad: number): boolean
	for _, i in Ilhas.List do
		local c = Ilhas.center(i)
		if (x - c.X) ^ 2 + (z - c.Z) ^ 2 < (i.radius + pad) ^ 2 then
			return true
		end
	end
	return false
end

-- chão firme e livre num raio r
local function free(x: number, z: number, r: number, steep: number): boolean
	local d = math.sqrt(x * x + z * z)
	if d < 202 + r or d > Continente.edge(x, z) - 24 - r then
		return false
	end
	if Continente.road(x, z) < 8.5 + r or inHeart(x, z, 4 + r) then
		return false
	end
	local h = Continente.height(x, z)
	if Continente.water(x, z, h) or (z > 100 and Continente.river(x, z) < 17 + r) then
		return false
	end
	return slope(x, z, math.max(2.5, r)) < steep and not busy(x, z, r)
end

export type Item = {
	key: string,
	k: { number }, -- tamanho (de, até)
	w: number, -- peso no sorteio
	r: number, -- espaço que ocupa, por unidade de tamanho
	trunk: { number }?, -- {raio, altura} do tronco sólido, por unidade de tamanho
	soco: boolean?,
	bob: string?,
	soft: boolean?,
	steep: number?,
	sink: number?,
}

local function folder(id: string): Model
	local f = folders[id]
	if not f then
		f = Kit.model(root, id)
		folders[id] = f
	end
	return f
end

-- estas deitam acompanhando a ladeira (senão uma ponta fica no ar)
local LIES: { [string]: boolean } = { troncocogumelo = true, toraoca = true, cercapau = true, carrodeboi = true, fardofeno = true, caixote = true, frutas = true }

-- assenta a peça: mede o chão nos quatro cantos da base. Quem deita gira junto com a ladeira;
-- quem fica em pé afunda até o canto mais baixo encostar.
local function seat(key_: string, x: number, z: number, yaw: number, rx: number, rz: number, tall: number): (Vector3, CFrame)
	local g = ground(x, z)
	local turn = CFrame.Angles(0, yaw, 0)
	local function at(dx: number, dz: number): Vector3
		local o = turn:VectorToWorldSpace(Vector3.new(dx, 0, dz))
		return ground(x + o.X, z + o.Z)
	end
	local a, b, c, d = at(rx, 0), at(-rx, 0), at(0, rz), at(0, -rz)
	if LIES[key_] then
		local right, back = (a - b).Unit, (c - d).Unit
		local up = back:Cross(right)
		if up.Y > 0.6 then
			local mid = (a.Y + b.Y + c.Y + d.Y) / 4
			local y = math.min(g.Y, mid)
			return Vector3.new(x, y, z), CFrame.fromMatrix(Vector3.zero, right, up.Unit, right:Cross(up).Unit)
		end
	end
	local low = math.min(g.Y, a.Y, b.Y, c.Y, d.Y)
	return Vector3.new(x, math.max(low, g.Y - tall * 0.3), z), turn
end

local function place(region: string, it: Item, x: number, z: number, k: number, yaw: number): BasePart?
	local mp, cf = TrecoModels.meshClone("ilha_" .. it.key)
	if not mp or not cf then
		return nil
	end
	mp.Size *= k
	local parent = folder(region)
	local t = it.trunk
	local rx = if t then t[1] * 1.5 * k else mp.Size.X * 0.36
	local rz = if t then t[1] * 1.5 * k else mp.Size.Z * 0.36
	local g, turn = seat(it.key, x, z, yaw, rx, rz, mp.Size.Y)
	local base = CFrame.new(g - Vector3.new(0, (it.sink or 0.12) * k, 0)) * turn
	mp.CFrame = base * CFrame.new(cf.Position * k) * cf.Rotation
	mp.CanCollide = not it.soft and it.trunk == nil
	mp.CanTouch = false
	mp.CastShadow = true
	mp.Name = it.key
	mp.Parent = parent
	if it.trunk then
		local pole = Kit.cyl(parent, it.trunk[2] * k, it.trunk[1] * 2 * k, base * CFrame.new(0, it.trunk[2] * k / 2, 0) * CFrame.Angles(0, 0, math.rad(90)), C.Ink, M.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "Tronco" })
		pole.CanTouch = false
	end
	if it.bob then
		mp:SetAttribute("Bob", it.bob)
	end
	if it.soco then
		mp:SetAttribute("Soco", true)
		table.insert(Plantio.props, { at = g + Vector3.new(0, 3, 0), r = math.max(mp.Size.X, mp.Size.Z) / 2, model = mp, ready = 0 })
	elseif Mexe.Coisas[it.key] then
		-- o que tem comportamento próprio (shared/Mexe)
		table.insert(Plantio.props, { at = g + Vector3.new(0, 3, 0), r = if it.trunk then it.trunk[1] * k else math.max(mp.Size.X, mp.Size.Z) * 0.42, model = mp, ready = 0, tree = it.trunk ~= nil })
	elseif it.trunk then
		-- toda árvore responde ao soco: treme, solta folha e, se tiver, deixa cair fruta
		table.insert(Plantio.props, { at = g + Vector3.new(0, 3, 0), r = it.trunk[1] * k, model = mp, ready = 0, tree = true })
	end
	take(x, z, it.r * k)
	Pendura.dress(it.key, parent, base, k, rng:NextNumber(), ground)
	return mp
end

------------------------------------------------------------------ o que cresce em cada região
local T_MATO: { [string]: { chance: number, items: { Item } } } = {
	feira = {
		chance = 0.32,
		items = {
			{ key = "bananeira", k = { 1.8, 2.7 }, w = 5, r = 1.1, trunk = { 0.5, 4.6 }, bob = "folha" },
			{ key = "mangueira", k = { 2.1, 2.9 }, w = 2, r = 2.4, trunk = { 0.9, 4 }, bob = "copa" },
			{ key = "caixote", k = { 1.3, 1.9 }, w = 2, r = 1.3, soco = true },
			{ key = "sacofeijao", k = { 1.2, 1.8 }, w = 1.5, r = 1.2, soco = true },
			{ key = "frutas", k = { 1.4, 1.9 }, w = 2, r = 1.2, soft = true },
			{ key = "abacaxizao", k = { 0.7, 1.4 }, w = 1.2, r = 1.8, soco = true },
			{ key = "garapa", k = { 1.8, 2 }, w = 0.6, r = 1.6, soco = true },
		},
	},
	mata = {
		chance = 0.86,
		items = {
			{ key = "jatobao", k = { 2.3, 3.4 }, w = 2.4, r = 3.2, trunk = { 1.35, 6 }, sink = 0.2, bob = "copa" },
			{ key = "embauba", k = { 2.4, 3.6 }, w = 3, r = 1.5, trunk = { 0.36, 6 }, bob = "folha" },
			{ key = "samambaiacu", k = { 1.8, 3.1 }, w = 5, r = 1.6, trunk = { 0.42, 2.7 }, bob = "folha" },
			{ key = "bromelia", k = { 1.5, 2.4 }, w = 3, r = 1.2, soft = true, bob = "folha" },
			{ key = "pedracara", k = { 1.5, 2.8 }, w = 1.4, r = 2.1, sink = 0.25 },
			{ key = "troncocogumelo", k = { 1.6, 2.3 }, w = 1.6, r = 1.5 },
			{ key = "heliconia", k = { 1.6, 2.2 }, w = 2, r = 1.2, soft = true, bob = "folha" },
		},
	},
	igarape = {
		chance = 0.42,
		items = {
			{ key = "acaizeiro", k = { 2.1, 3.2 }, w = 5, r = 1.2, trunk = { 0.5, 5 }, bob = "folha" },
			{ key = "samambaiacu", k = { 1.6, 2.4 }, w = 2, r = 1.6, trunk = { 0.42, 2.7 }, bob = "folha" },
			{ key = "heliconia", k = { 1.6, 2.2 }, w = 4, r = 1.2, soft = true, bob = "folha" },
			{ key = "troncocogumelo", k = { 1.6, 2.1 }, w = 1.5, r = 1.5 },
			{ key = "sapo", k = { 1.1, 1.6 }, w = 1.5, r = 1.2, soco = true },
			{ key = "iperoxo", k = { 2.2, 2.9 }, w = 1, r = 2, trunk = { 0.5, 4 }, bob = "copa" },
		},
	},
	serra = {
		chance = 0.4,
		items = {
			{ key = "araucaria", k = { 2.2, 3.6 }, w = 4, r = 1.7, trunk = { 0.5, 6 }, steep = 0.75, sink = 0.3, bob = "copa" },
			{ key = "canelaema", k = { 1.6, 2.6 }, w = 4, r = 1.1, soft = true, bob = "folha", steep = 0.9 },
			{ key = "cristalraio", k = { 1.2, 2.6 }, w = 2, r = 1.7, steep = 0.9, sink = 0.25 },
			{ key = "pedraequilibrio", k = { 1.5, 2.8 }, w = 1.3, r = 1.6, soco = true },
			{ key = "sempreviva", k = { 1.5, 2.2 }, w = 4, r = 0.8, soft = true, bob = "folha", steep = 1 },
			{ key = "ipeamarelo", k = { 2, 2.7 }, w = 1, r = 2, trunk = { 0.5, 4 }, bob = "copa" },
		},
	},
	freezer = {
		chance = 0.34,
		items = {
			{ key = "picolezao", k = { 1.8, 3.2 }, w = 3, r = 1.2, sink = 0.4 },
			{ key = "cristais", k = { 1.4, 2.6 }, w = 4, r = 1.2 },
			{ key = "bonecodeneve", k = { 1.4, 2 }, w = 2, r = 1.3, soco = true },
			{ key = "ervilhas", k = { 1.7, 2.2 }, w = 1.6, r = 1.4, soco = true },
			{ key = "formagelo", k = { 2, 2.6 }, w = 1.4, r = 1.6 },
			{ key = "potao", k = { 2, 3.6 }, w = 0.8, r = 2.4, sink = 0.35 },
			{ key = "cubogelo", k = { 0.8, 1.7 }, w = 3, r = 1.4, soco = true },
		},
	},
	panelao = {
		chance = 0.34,
		items = {
			{ key = "loureiro", k = { 2, 3.2 }, w = 3, r = 1.4, trunk = { 0.4, 3.5 }, bob = "folha" },
			{ key = "alho", k = { 1.4, 2.8 }, w = 2.4, r = 1.3, soco = true },
			{ key = "cebola", k = { 1.6, 2.8 }, w = 2, r = 1.4, soco = true },
			{ key = "feijaozao", k = { 1.4, 2.8 }, w = 2, r = 1.7, soco = true },
			{ key = "pimenta", k = { 1.6, 2.2 }, w = 2.4, r = 1.1, soft = true, bob = "folha" },
			{ key = "colherpau", k = { 2, 2.9 }, w = 1.2, r = 1 },
			{ key = "couve", k = { 1.6, 2.2 }, w = 2.4, r = 1.3, soft = true, bob = "folha" },
			{ key = "fogaozinho", k = { 1.6, 2 }, w = 0.6, r = 1.5 },
		},
	},
	sertao = {
		chance = 0.36,
		items = {
			{ key = "cactao", k = { 1.4, 3 }, w = 5, r = 1, sink = 0.3 },
			{ key = "palma", k = { 1.4, 1.9 }, w = 4, r = 1.1 },
			{ key = "potebarro", k = { 1, 1.8 }, w = 1.6, r = 1.2, soco = true },
			{ key = "cercapau", k = { 1.7, 2 }, w = 1.6, r = 2.4 },
			{ key = "bode", k = { 1.4, 1.7 }, w = 1.4, r = 1.3, soco = true },
			{ key = "boicaveira", k = { 1, 1.8 }, w = 0.6, r = 1.8 },
		},
	},
	milharal = {
		chance = 0.3,
		items = {
			{ key = "abobora", k = { 1.5, 2.4 }, w = 4, r = 1.5, soco = true },
			{ key = "fardofeno", k = { 1.8, 2.3 }, w = 3, r = 1.4, soco = true },
			{ key = "ipeamarelo", k = { 2, 2.8 }, w = 1.6, r = 2, trunk = { 0.5, 4 }, bob = "copa" },
			{ key = "cercapau", k = { 1.7, 2 }, w = 1.4, r = 2.4 },
			{ key = "carrodeboi", k = { 1.8, 2 }, w = 0.5, r = 2.6 },
			{ key = "sacofeijao", k = { 1.2, 1.6 }, w = 1, r = 1.2, soco = true },
		},
	},
}

local function scatter()
	local STEP = 19
	local n = 0
	for x = -1000, 1000, STEP do
		for z = -1000, 1000, STEP do
			local px, pz = x + rng:NextNumber(-7, 7), z + rng:NextNumber(-7, 7)
			local g = Continente.region(px, pz)
			local t = g and T_MATO[g.id]
			if not g or not t then
				continue
			end
			-- mato anda em turma: moita aqui, clareira ali
			local clump = 1 + math.noise(px / 70, pz / 70, 51) * 1.3
			if rng:NextNumber() > t.chance * clump then
				continue
			end
			local total = 0
			for _, it in t.items do
				total += it.w
			end
			local pick = rng:NextNumber() * total
			local it = t.items[1]
			for _, q in t.items do
				pick -= q.w
				if pick <= 0 then
					it = q
					break
				end
			end
			local k = rng:NextNumber(it.k[1], it.k[2])
			if free(px, pz, it.r * k, it.steep or 0.6) then
				place(g.id, it, px, pz, k, rng:NextNumber(0, 6.28))
				n += 1
				if n % 250 == 0 then
					task.wait()
				end
			end
		end
	end
	return n
end

-- roça de milho: fileiras de verdade, com corredores para se esconder e procurar ovo
local function cornfield()
	local it: Item = { key = "milho", k = { 2.3, 2.9 }, w = 1, r = 0.55, soft = true, bob = "folha" }
	local ca, sa = math.cos(math.rad(12)), math.sin(math.rad(12))
	local n = 0
	for a = 200, 980, 8 do
		for b = -760, 200, 11 do
			local x, z = a * ca - b * sa, a * sa + b * ca
			if n >= 420 or math.noise(x / 85, z / 85, 61) < 0.12 then
				continue
			end
			local g = Continente.region(x, z)
			if g and g.id == "milharal" and rng:NextNumber() < 0.9 and free(x, z, 1.4, 0.5) then
				place("milharal", it, x + rng:NextNumber(-0.8, 0.8), z + rng:NextNumber(-0.8, 0.8), rng:NextNumber(2.3, 2.9), rng:NextNumber(0, 6.28))
				n += 1
			end
		end
	end
end

------------------------------------------------------------------ placas e porteiras
local function board(parent: Instance, cf: CFrame, w: number, h: number, color: Color3, text: string, sub: string?): Part
	local b = Kit.part(parent, Vector3.new(w, h, 0.5), cf, color, M.WoodPlanks, { CanCollide = false })
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local sg = Instance.new("SurfaceGui")
		sg.Face = face
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 28
		sg.LightInfluence = 0.6
		sg.MaxDistance = 260
		sg.Parent = b
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(0.92, if sub then 0.58 else 0.84)
		t.Position = UDim2.fromScale(0.04, 0.08)
		t.TextScaled = true
		t.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
		t.TextColor3 = C.Cream
		t.Text = text
		t.Parent = sg
		if sub then
			local s = t:Clone()
			s.Size = UDim2.fromScale(0.9, 0.26)
			s.Position = UDim2.fromScale(0.05, 0.67)
			s.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold)
			s.Text = sub
			s.Parent = sg
		end
	end
	return b
end

local TINT: { [string]: Color3 } = {
	feira = Color3.fromRGB(196, 84, 36),
	mata = Color3.fromRGB(44, 92, 52),
	igarape = Color3.fromRGB(30, 106, 90),
	serra = Color3.fromRGB(84, 72, 120),
	freezer = Color3.fromRGB(46, 118, 166),
	panelao = Color3.fromRGB(150, 40, 30),
	sertao = Color3.fromRGB(150, 62, 32),
	milharal = Color3.fromRGB(150, 106, 24),
}

local function spoke(i: number, r: number, side: number): (number, number)
	local a = math.rad(22.5 + (i - 1) * 45)
	return math.cos(a) * r - math.sin(a) * side, math.sin(a) * r + math.cos(a) * side
end

local function gates()
	for i, g in Continente.List do
		local a = math.rad(22.5 + (i - 1) * 45)
		local x, z = spoke(i, 192, 0)
		local p = ground(x, z)
		local cf = CFrame.lookAt(p, Vector3.new(0, p.Y, 0)) -- frente (-Z) para o quintal
		local f = folder("porteiras")
		local mp, mcf = TrecoModels.meshClone("ilha_porteira")
		local k = 3.3
		if mp and mcf then
			mp.Size *= k
			mp.CFrame = cf * CFrame.new(mcf.Position * k) * mcf.Rotation
			mp.CanCollide = false
			mp.Name = "porteira"
			mp.Parent = f
			for _, sx in { 1, -1 } do
				Kit.cyl(f, 17, 2.4, cf * CFrame.new(sx * 3.05 * k, 8, 0) * CFrame.Angles(0, 0, math.rad(90)), C.Ink, M.SmoothPlastic, { Transparency = 1, CastShadow = false })
				local l = Instance.new("PointLight")
				l.Name = "Lampiao"
				l.Color = Color3.fromRGB(255, 200, 110)
				l.Range = 30
				l.Brightness = 1.6
				local at = Instance.new("Attachment")
				at.WorldPosition = Vector3.zero
				local anchor = Kit.part(f, Vector3.new(0.4, 0.4, 0.4), cf * CFrame.new(sx * 2.4 * k, 3.95 * k, -0.4), C.Egg, M.SmoothPlastic, { Transparency = 1, CanCollide = false })
				at.Parent = anchor
				l.Parent = at
				anchor:SetAttribute("Noite", true) -- o cliente acende quando escurece
			end
		end
		board(f, cf * CFrame.new(0, 3.95 * k, -0.2), 3.6 * k, 4.4, TINT[g.id], g.name, g.blurb)
		take(x, z, 14)
		-- encruzilhada: para onde vai cada lado do anel
		local sx, sz = spoke(i, 308, -15)
		local q = ground(sx, sz)
		local post = CFrame.lookAt(q, Vector3.new(0, q.Y, 0))
		Kit.tube(f, q - Vector3.new(0, 1, 0), q + Vector3.new(0, 11, 0), 0.8, Color3.fromRGB(110, 80, 56), M.Wood)
		local before, after = Continente.List[(i - 2) % 8 + 1], Continente.List[i % 8 + 1]
		-- quem vem do quintal olha para fora: ângulo crescente fica à esquerda dele
		board(f, post * CFrame.new(2.6, 9.6, 0) * CFrame.Angles(0, 0, math.rad(3)), 9, 1.9, TINT[after.id], after.name)
		board(f, post * CFrame.new(-2.6, 7.3, 0) * CFrame.Angles(0, 0, math.rad(-4)), 9, 1.9, TINT[before.id], before.name)
		take(sx, sz, 5)
		local _ = a
	end
end

------------------------------------------------------------------ portas mágicas
local function door(id: string, cf: CFrame)
	local m = Kit.model(root, "Porta_" .. id)
	m:SetAttribute("Regiao", id)
	local k = 2.5
	local mp, mcf = TrecoModels.meshClone("ilha_portal")
	if mp and mcf then
		mp.Size *= k
		mp.CFrame = cf * CFrame.new(mcf.Position * k) * mcf.Rotation
		mp.CanCollide = false
		mp.Name = "Batente"
		mp.Parent = m
	end
	local leaf, lcf = TrecoModels.meshClone("ilha_portafolha")
	if leaf and lcf then
		leaf.Size *= k
		leaf.CFrame = cf * CFrame.new(lcf.Position * k) * lcf.Rotation
		leaf.CanCollide = false
		leaf.Name = "Folha"
		leaf:SetAttribute("Dobradica", Vector3.new(-1.45 * k, 0, 0))
		leaf.Parent = m
	end
	for _, sx in { 1, -1 } do
		Kit.part(m, Vector3.new(1.7, 14, 2), cf * CFrame.new(sx * 1.85 * k, 6.5, 0), C.Ink, M.SmoothPlastic, { Transparency = 1, CastShadow = false })
	end
	-- o vão: quem atravessa viaja
	local gap = Kit.part(m, Vector3.new(2.9 * k, 4.6 * k, 0.4), cf * CFrame.new(0, 2.6 * k, 0), C.Turquoise, M.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, Name = "Vao" })
	m.PrimaryPart = gap
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Porta"
	prompt.ActionText = "Viajar"
	prompt.ObjectText = "Porta da Dona Chica"
	prompt.HoldDuration = 0.25
	prompt.MaxActivationDistance = 13
	prompt.RequiresLineOfSight = false
	prompt.Parent = gap
	table.insert(Plantio.portas, { id = id, frame = cf, model = m })
	take(cf.X, cf.Z, 9)
end

local function doors()
	for i, g in Continente.List do
		local x, z = spoke(i, 344, 21)
		local p = ground(x, z)
		local rx, rz = spoke(i, 344, 0)
		door(g.id, CFrame.lookAt(p - Vector3.new(0, 0.3, 0), Vector3.new(rx, p.Y - 0.3, rz)))
	end
	-- a do quintal fica perto do pátio, entre dois ninhos
	-- (em 157° fica o laguinho: a porta já nasceu afogada uma vez)
	local a = math.rad(102)
	local p = ground(math.cos(a) * 74, math.sin(a) * 74) - Vector3.new(0, 0.3, 0)
	door("quintal", CFrame.lookAt(p, Vector3.new(0, p.Y, 0)))
end

------------------------------------------------------------------ marcos
local function bridge()
	-- onde o anel de fora cruza o rio
	local best, bd = nil :: Vector3?, 99
	for i = 0, 400 do
		local a = math.rad(90 + i * 0.12)
		local r = 700 + 14 * math.sin(4 * a + 0.6) + 8 * math.sin(9 * a)
		local x, z = math.cos(a) * r, math.sin(a) * r
		local d = Continente.river(x, z)
		if d < bd then
			best, bd = Vector3.new(x, 0, z), d
		end
	end
	if not best then
		return
	end
	local mp, cf = TrecoModels.meshClone("ilha_ponte")
	if not mp or not cf then
		return
	end
	local out = best.Unit
	local along = Vector3.new(-out.Z, 0, out.X)
	local L = 27
	local ga, gb = ground(best.X + along.X * L, best.Z + along.Z * L), ground(best.X - along.X * L, best.Z - along.Z * L)
	local mid = (ga + gb) / 2
	local k = 6.4
	local base = CFrame.lookAt(mid, Vector3.new(ga.X, ga.Y, ga.Z)) * CFrame.new(0, 0.1, 0)
	mp.Size *= k
	mp.CFrame = base * CFrame.new(cf.Position * k) * cf.Rotation
	mp.CanCollide = true
	mp.Name = "ponte"
	mp.Parent = folder("igarape")
	-- piso liso por baixo das tábuas: ninguém tropeça em fresta
	local n = 14
	local H = function(t: number): number
		return (1 - t * t) * k
	end
	for i = 0, n - 1 do
		local t0, t1 = -1 + 2 * i / n, -1 + 2 * (i + 1) / n
		local a = Vector3.new(0, H(t0), t0 * 4.4 * k)
		local b = Vector3.new(0, H(t1), t1 * 4.4 * k)
		Kit.part(folder("igarape"), Vector3.new(2.3 * k, 0.5, (b - a).Magnitude + 0.3), base * CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, 0.12, 0), C.Ink, M.Wood, { Transparency = 1, CastShadow = false, Name = "Piso" })
	end
	take(mid.X, mid.Z, 24)
	Plantio.bridge = base
end
Plantio.bridge = CFrame.new()

local function landmarks()
	local solid = function(key_: string, r: number, extra: { [string]: any }?): Item
		local it: any = { key = key_, k = { 1, 1 }, w = 1, r = r }
		for a, b in extra or {} do
			it[a] = b
		end
		return it
	end
	-- topo da Serra: o para-raios mora no ponto mais alto que dá para alcançar
	local top, th = nil :: Vector3?, -1
	for x = -960, -300, 12 do
		for z = 20, 640, 12 do
			local g = Continente.region(x, z)
			local r = math.sqrt(x * x + z * z)
			if g and g.id == "serra" and r > 420 and r < 860 then
				local h = Continente.height(x, z)
				if h > th and slope(x, z, 8) < 0.45 then
					top, th = Vector3.new(x, h, z), h
				end
			end
		end
	end
	if top then
		place("serra", solid("pararraio", 1.6, { sink = 0.05 }), top.X, top.Z, 3.6, 2.4)
		Plantio.peak = ground(top.X, top.Z) + Vector3.new(0, 8.9 * 3.6, 0)
		for i = 0, 6 do
			local a = i / 7 * 6.283
			local x, z = top.X + math.cos(a) * 21, top.Z + math.sin(a) * 21
			if slope(x, z, 4) < 1.1 then
				place("serra", solid("cristalraio", 1.6, { sink = 0.3 }), x, z, rng:NextNumber(1.4, 2.6), a)
			end
		end
	end
	-- Mata: a árvore-mãe no fim da estrada, um tronco oco em cima do caminho e potes de vaga-lume
	local jx, jz = spoke(2, 716, 0)
	place("mata", solid("jatobao", 3.2, { trunk = { 1.35, 6 }, sink = 0.2, bob = "copa" }), jx, jz, 5.4, math.atan2(jx, jz))
	-- a estrada faz curva: procura o ponto dela a 500 do centro
	local bestV, bv = 0, 99
	for v = -16, 16 do
		local x, z = spoke(2, 500, v)
		local d = Continente.road(x, z)
		if d < bv then
			bestV, bv = v, d
		end
	end
	local lx, lz = spoke(2, 500, bestV)
	local ax, az = spoke(2, 520, bestV)
	place("mata", solid("toraoca", 2.6, { sink = 0.16 }), lx, lz, 5, math.atan2(ax - lx, az - lz))
	for u = 360, 680, 40 do
		for _, side in { 13, -13 } do
			local x, z = spoke(2, u, side + bestV * 0.5)
			if Continente.road(x, z) > 7.5 and not busy(x, z, 2) then
				local p = place("mata", solid("potevagalume", 0.8, { soft = true }), x, z, 2.1, rng:NextNumber(0, 6.28))
				if p then
					p:SetAttribute("Noite", true)
				end
				break
			end
		end
	end
	-- Milharal: paiol, cata-vento, carro de boi e ELE
	local function near(i: number, r: number, side: number, rad: number): (number, number)
		for t = 0, 40 do
			local x, z = spoke(i, r + (t % 7) * 6 - 18, side + math.floor(t / 7) * 6 * math.sign(side))
			if free(x, z, rad, 0.35) then
				return x, z
			end
		end
		local x, z = spoke(i, r, side)
		return x, z
	end
	local px, pz = near(8, 470, 40, 11)
	local rx, rz = spoke(8, 470, 0)
	place("milharal", solid("paiol", 2.9, { sink = 0.02 }), px, pz, 4, math.atan2(px - rx, pz - rz))
	local cx, cz = near(8, 520, -34, 8)
	local tower = place("milharal", solid("cataventotorre", 1.6, { sink = 0.05 }), cx, cz, 4.2, 0.6)
	local wheel, wcf = TrecoModels.meshClone("ilha_cataventoroda")
	if tower and wheel and wcf then
		local g = ground(cx, cz)
		wheel.Size *= 4.2
		wheel.CFrame = CFrame.new(g) * CFrame.Angles(0, 0.6, 0) * CFrame.new(0, (8.95 - 0.05) * 4.2, -0.95 * 4.2) * wcf.Rotation
		wheel.CanCollide = false
		wheel.Name = "Helice"
		wheel:SetAttribute("Gira", 1.1)
		wheel.Parent = folder("milharal")
	end
	local bx, bz = near(8, 440, -26, 7)
	place("milharal", solid("carrodeboi", 2.4), bx, bz, 2.3, 1.9)
	local ex, ez = near(8, 600, 34, 6)
	local e = place("milharal", solid("espantalhao", 1.4, { soft = true }), ex, ez, 3, math.atan2(ex, ez))
	Plantio.scarecrow = e
	if e then
		e:SetAttribute("Espantalho", true)
	end
end

------------------------------------------------------------------ cantos de ovo
local function eggSpots()
	for i, g in Continente.List do
		local list: { Vector3 } = {}
		local tries = 0
		while #list < 26 and tries < 900 do
			tries += 1
			local a = math.rad(22.5 + (i - 1) * 45 + rng:NextNumber(-20, 20))
			local r = math.sqrt(rng:NextNumber(230 ^ 2, 880 ^ 2))
			local x, z = math.cos(a) * r, math.sin(a) * r
			local here = Continente.region(x, z)
			if here and here.id == g.id and Continente.road(x, z) > 10 and free(x, z, 2.4, 0.5) then
				table.insert(list, ground(x, z))
				take(x, z, 3)
			end
		end
		Plantio.spots[g.id] = list
	end
end

------------------------------------------------------------------ lugar de quem mora no mapa
-- reservado antes do mato: à vista da estrada, chão firme; quem é do rio fica na beira da água
Plantio.moradores = {} :: { [string]: CFrame }
local function molhado(x: number, z: number): boolean
	return Continente.water(x, z, Continente.height(x, z)) ~= nil
end
local cerca = OverlapParams.new()
cerca.FilterType = Enum.RaycastFilterType.Exclude
-- alguém já plantou ou construiu bem aqui? (as regiões se montam antes)
local function ocupado(x: number, z: number): boolean
	cerca.FilterDescendantsInstances = { Workspace.Terrain }
	return #Workspace:GetPartBoundsInBox(CFrame.new(x, Continente.height(x, z) + 4.5, z), Vector3.new(8, 6, 8), cerca) > 0
end
local function villagers()
	local ordem: { [string]: number } = {}
	for i, g in Continente.List do
		ordem[g.id] = i
	end
	for _, m in Gente.List do
		local i = ordem[m.regiao]
		if not i then
			continue
		end
		local best, bv, olha = nil :: Vector3?, math.huge, nil :: Vector3?
		for dr = -60, if m.agua then 330 else 90, 5 do
			for ang = -21, 21, 1.5 do
				local a = math.rad(22.5 + (i - 1) * 45 + ang * m.lado)
				local r = m.raio + dr
				local x, z = math.cos(a) * r, math.sin(a) * r
				if m.agua then
					-- seco aqui, molhado a uns passos
					local h = Continente.height(x, z)
					if r < 205 or r > 700 or Continente.water(x, z, h) or slope(x, z, 3) > 0.5 or busy(x, z, 6) or Continente.road(x, z) < 11 then
						continue
					end
					for k = 0, 11 do
						local b = k / 12 * 6.283
						local ux, uz = math.cos(b), math.sin(b)
						if molhado(x + ux * 9, z + uz * 9) and molhado(x + ux * 14, z + uz * 14) and not molhado(x + ux * 5, z + uz * 5) then
							local nota = math.abs(dr) + math.abs(ang) * 2 + slope(x, z, 4) * 60
							if nota < bv and not ocupado(x, z) then
								best, bv, olha = Vector3.new(x, h, z), nota, Vector3.new(ux, 0, uz)
							end
						end
					end
				elseif free(x, z, 4.5, 0.3) then
					local via = Continente.road(x, z)
					local nota = math.abs(via - 16) * 3 + math.abs(dr) * 0.5 + math.abs(ang) + slope(x, z, 5) * 80
					if nota < bv and not ocupado(x, z) then
						best, bv, olha = Vector3.new(x, 0, z), nota, nil
					end
				end
			end
		end
		if best then
			local p = ground(best.X, best.Z)
			if not olha then -- de frente para a estrada
				local menor = math.huge
				for k = 0, 23 do
					local b = k / 24 * 6.283
					local via = Continente.road(best.X + math.cos(b) * 12, best.Z + math.sin(b) * 12)
					if via < menor then
						menor, olha = via, Vector3.new(math.cos(b), 0, math.sin(b))
					end
				end
			end
			Plantio.moradores[m.id] = CFrame.lookAt(p, p + (olha or Vector3.new(0, 0, 1)))
			take(p.X, p.Z, 8)
		end
	end
end

function Plantio.build()
	local old = Workspace:FindFirstChild("Plantio")
	if old then
		old:Destroy()
	end
	root = Instance.new("Folder")
	root.Name = "Plantio"
	root.Parent = Workspace
	table.clear(folders)
	table.clear(used)
	table.clear(Plantio.props)
	table.clear(Plantio.portas)
	for _, h in Casinhas.list do -- ninguém planta em cima de casa
		take(h.frame.X, h.frame.Z, 19)
	end
	for _, p in Arquipelago.pads do -- nem em cima do alvo e da luva de mola
		take(p.plate.Position.X, p.plate.Position.Z, 9)
		local caixa = p.model:FindFirstChild("Luva")
		if caixa and caixa:IsA("BasePart") then
			take(caixa.Position.X, caixa.Position.Z, 9)
		end
	end
	for name, step in { gates :: any, doors, bridge, landmarks, villagers } do -- nesta ordem
		local ok, err = pcall(step)
		if not ok then
			warn(`[Plantio] "{name}" falhou: {err}`)
		end
	end
	Workspace:SetAttribute("Pico", Plantio.peak) -- o clima do cliente acerta o raio no mesmo lugar
	eggSpots()
	cornfield()
	task.wait()
	scatter()
end

return Plantio

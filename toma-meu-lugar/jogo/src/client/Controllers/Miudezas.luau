--!strict
-- Miudeza de chão: o que se vê olhando para baixo. Folha seca na mata, feijão derramado no Panelão, vagem congelada
-- no Freezer, coroa-de-frade no Sertão. Existe só em volta de quem joga, então não pesa no celular nem no servidor.
--   sempre no mesmo lugar: a quadra do chão decide a peça, então ir e voltar mostra as mesmas coisas
--   planta deita para o lado quando a pessoa passa e volta balançando
--   coisa leve (folha, papel, pena, palha) pula do chão com o vento da corrida
--   dente-de-leão pisado solta as sementes
-- Na divisa de duas regiões aparecem as coisas das duas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Formas = require(ReplicatedStorage.Shared.Formas)

local Miudezas = {}
Miudezas.LADO = 6.5 -- tamanho da quadra
Miudezas.RAIO = 36
Miudezas.TETO = 90 -- peças ao mesmo tempo, no máximo

type Jeito = "planta" | "leve" | "parada"
type Peca = { k: string, w: number, jeito: Jeito, t0: number, t1: number, so: { [Enum.Material]: boolean }? }
local M = Enum.Material
local function p(k: string, w: number, jeito: Jeito, t0: number, t1: number, so: { Enum.Material }?): Peca
	local s: { [Enum.Material]: boolean }? = nil
	if so then
		local q: { [Enum.Material]: boolean } = {}
		for _, m in so do
			q[m] = true
		end
		s = q
	end
	return { k = "ilha_mi_" .. k, w = w, jeito = jeito, t0 = t0, t1 = t1, so = s }
end
local PEDRA = p("pedrinhas", 1, "parada", 0.35, 0.7)
local LISTA: { [string]: { Peca } } = {
	quintal = { p("trevo", 3, "planta", 0.7, 1), p("dentedeleao", 2.4, "planta", 0.7, 1), p("pena", 1, "leve", 0.5, 0.7), PEDRA },
	feira = { p("cascalaranja", 1.6, "parada", 0.5, 0.75), p("papelpicado", 2, "leve", 0.7, 1), p("couvefolha", 1.4, "parada", 0.6, 0.85), p("pena", 0.8, "leve", 0.5, 0.7), p("trevo", 1, "planta", 0.7, 0.9, { M.Grass, M.LeafyGrass }) },
	mata = { p("folhas", 4, "leve", 0.7, 1.1), p("cogumelos", 1.8, "parada", 0.6, 1.05), p("broto", 2.2, "planta", 0.7, 1.1), PEDRA },
	igarape = { p("caramujo", 2, "parada", 0.45, 0.8, { M.Sand, M.Mud }), p("junco", 3, "planta", 0.8, 1.2), p("broto", 1, "planta", 0.7, 1, { M.Grass, M.LeafyGrass }), PEDRA },
	serra = { p("capimouro", 3, "planta", 0.8, 1.2), p("pedrinhas", 3, "parada", 0.5, 1.1), p("dentedeleao", 0.6, "planta", 0.7, 0.9) },
	freezer = { p("lascas", 2, "parada", 0.6, 1.2), p("ervilha", 1, "parada", 0.55, 0.8) },
	panelao = { p("feijoes", 3, "parada", 0.6, 1), p("louro", 2, "leve", 0.7, 1), p("couvefolha", 0.7, "parada", 0.6, 0.8), PEDRA },
	sertao = { p("capimseco", 3, "planta", 0.8, 1.2), p("gravetos", 2, "parada", 0.7, 1.1), p("coroafrade", 1.4, "parada", 0.6, 1.05), PEDRA },
	milharal = { p("palha", 3, "leve", 0.7, 1.1), p("sabugo", 1.5, "parada", 0.6, 0.85), p("capimseco", 1, "planta", 0.7, 1), p("pena", 0.5, "leve", 0.5, 0.7) },
}
Miudezas.LISTA = LISTA
local PELADO: { [Enum.Material]: boolean } = { [M.Water] = true, [M.CrackedLava] = true, [M.Ice] = true }
local ESTRADA: { [Enum.Material]: boolean } = { [M.Pavement] = true, [M.Cobblestone] = true, [M.Slate] = true }

type Viva = {
	quadra: number, k: string, part: BasePart, jeito: Jeito,
	base: CFrame, -- pé da peça no chão
	fora: CFrame, -- do pé até o centro da malha
	fase: number, nasce: number, tam: Vector3,
	inc: Vector3, vel: Vector3, -- inclinação de quem foi empurrado
	pulo: number, dir: Vector3,
	solta: boolean,
}
local vivas: { [number]: Viva } = {}
Miudezas.vivas = vivas
local conta = 0
local livres: { [string]: { BasePart } } = {}
local pasta: Folder? = nil
local semente: ParticleEmitter? = nil
local sementeAt: Attachment? = nil
local raio = RaycastParams.new()
raio.FilterType = Enum.RaycastFilterType.Exclude

-- número da quadra e sorteio fixo (0..1) para ela
local function numero(ix: number, iz: number): number
	return (ix + 500) * 1000 + (iz + 500)
end
local function sorte(ix: number, iz: number, s: number): number
	local h = bit32.bxor((ix + 500) * 73856093 % 4294967296, (iz + 500) * 19349663 % 4294967296, s * 83492791 % 4294967296)
	h = bit32.bxor(h, bit32.rshift(h, 13)) * 1274126177 % 4294967296
	return bit32.bxor(h, bit32.rshift(h, 16)) % 100000 / 100000
end

local function escolhe(id: string, mat: Enum.Material, u: number): Peca?
	local t = LISTA[id]
	if not t then
		return nil
	end
	local total = 0
	for _, q in t do
		if not q.so or q.so[mat] then
			total += q.w
		end
	end
	local x = u * total
	for _, q in t do
		if not q.so or q.so[mat] then
			x -= q.w
			if x <= 0 then
				return q
			end
		end
	end
	return nil
end

-- o que mora nesta quadra (nil = nada). Separado do desenho para o teste conferir sem jogador.
function Miudezas.mora(ix: number, iz: number, chaoY: number): (Peca?, RaycastResult?)
	local L = Miudezas.LADO
	local x = (ix + 0.12 + 0.76 * sorte(ix, iz, 1)) * L
	local z = (iz + 0.12 + 0.76 * sorte(ix, iz, 2)) * L
	local r = math.sqrt(x * x + z * z)
	if r < 40 or r > 1080 then
		return nil, nil
	end
	local quintal = r < 196
	if quintal then
		-- fora dos ninhos e dos caminhos que levam a eles
		local n = Config.Nest.Count
		local passo = math.pi * 2 / n
		local a = math.atan2(z, x)
		local k = math.round(a / passo) * passo
		local frente, lado = x * math.cos(k) + z * math.sin(k), math.abs(-x * math.sin(k) + z * math.cos(k))
		if lado < 9 or (frente - Config.Nest.Radius) ^ 2 + lado ^ 2 < 33 ^ 2 then
			return nil, nil
		end
	end
	-- mato anda em turma: aqui tem bastante, ali o chão respira
	local cheio = 0.52 + 0.55 * math.noise(x / 26, z / 26, 71)
	if sorte(ix, iz, 3) > cheio then
		return nil, nil
	end
	local hit = Workspace:Raycast(Vector3.new(x, chaoY + 40, z), Vector3.new(0, -110, 0), raio)
	if not hit or hit.Instance ~= Workspace.Terrain or hit.Normal.Y < 0.72 or PELADO[hit.Material] then
		return nil, nil
	end
	if ESTRADA[hit.Material] and hit.Normal.Y > 0.9 then
		return if sorte(ix, iz, 4) < 0.2 then PEDRA else nil, hit
	end
	local id = "quintal"
	if not quintal then
		local g = Continente.region(x, z)
		if not g then
			return nil, nil
		end
		id = g.id
		local i, j, w = Continente.sector(x, z)
		if w > 0.38 and Continente.List[i].id == id and sorte(ix, iz, 5) < (w - 0.38) * 4 then
			id = Continente.List[j].id
		end
	end
	-- neve fora do Freezer e grama dentro dele: vale o que o pé está vendo
	if hit.Material == M.Snow or hit.Material == M.Glacier then
		id = "freezer"
	elseif id == "freezer" then
		id = "serra"
	end
	return escolhe(id, hit.Material, sorte(ix, iz, 6)), hit
end

local function pega(k: string): (BasePart?, CFrame)
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild(k)
	if not src or not src:IsA("BasePart") then
		return nil, CFrame.identity
	end
	local c = src:GetAttribute("Center")
	local fora = src.CFrame.Rotation + (if typeof(c) == "Vector3" then c else Vector3.zero)
	local pilha = livres[k]
	local part: BasePart
	if pilha and #pilha > 0 then
		part = table.remove(pilha) :: BasePart
	else
		part = src:Clone()
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Name = "Miudeza"
	end
	return part, fora
end

local function larga(v: Viva)
	vivas[v.quadra] = nil
	conta -= 1
	v.part.Parent = nil
	livres[v.k] = livres[v.k] or {}
	table.insert(livres[v.k], v.part)
end

local function planta(ix: number, iz: number, chaoY: number, now: number)
	local q, hit = Miudezas.mora(ix, iz, chaoY)
	if not q or not hit then
		return
	end
	local part, fora = pega(q.k)
	if not part then
		return
	end
	local k = q.t0 + (q.t1 - q.t0) * sorte(ix, iz, 7)
	local src = (ReplicatedStorage :: any).Moldes[q.k] :: BasePart
	-- assenta na ladeira: planta fica quase em pé, o resto deita com o chão
	local up = Vector3.yAxis:Lerp(hit.Normal, if q.jeito == "planta" then 0.35 else 0.9).Unit
	local a = sorte(ix, iz, 8) * 6.283
	local frente = Vector3.new(math.cos(a), 0, math.sin(a))
	local direita = frente:Cross(up).Unit
	local base = CFrame.fromMatrix(hit.Position - up * 0.05, direita, up)
	local n = numero(ix, iz)
	vivas[n] = {
		quadra = n, k = q.k, part = part, jeito = q.jeito, base = base,
		fora = fora.Rotation + fora.Position * k,
		fase = a, nasce = now, tam = src.Size * k, inc = Vector3.zero, vel = Vector3.zero, pulo = 0, dir = Vector3.zero, solta = false,
	}
	conta += 1
	part.Size = src.Size * k * 0.05
	part.CFrame = base
	part.Parent = pasta
end

type Quadra = { ix: number, iz: number, d: number }
local fila: { Quadra } = {}
local vistas: { [number]: boolean } = {} -- quadras vazias já olhadas nesta volta
local ultima = Vector3.new(1e6, 0, 1e6)
local function varre(eye: Vector3)
	-- refaz a lista quando a pessoa andou meia quadra
	if ((eye - ultima) * Vector3.new(1, 0, 1)).Magnitude < Miudezas.LADO * 0.5 then
		return
	end
	if (eye - ultima).Magnitude > 60 then
		table.clear(vistas)
	end
	ultima = eye
	local L, R = Miudezas.LADO, Miudezas.RAIO
	for _, v in vivas do
		local d = v.base.Position - eye
		if d.X * d.X + d.Z * d.Z > (R + 8) ^ 2 then
			larga(v)
		end
	end
	table.clear(fila)
	local cx, cz = math.floor(eye.X / L), math.floor(eye.Z / L)
	local n = math.ceil(R / L)
	for dx = -n, n do
		for dz = -n, n do
			local ix, iz = cx + dx, cz + dz
			local px, pz = (ix + 0.5) * L - eye.X, (iz + 0.5) * L - eye.Z
			local d2 = px * px + pz * pz
			local id = numero(ix, iz)
			if d2 < R * R and not vivas[id] and not vistas[id] then
				table.insert(fila, { ix = ix, iz = iz, d = d2 })
			elseif d2 > (R + 14) ^ 2 then
				vistas[id] = nil
			end
		end
	end
	table.sort(fila, function(a: Quadra, b: Quadra): boolean
		return a.d > b.d -- a mais perto fica no fim, que é por onde se tira
	end)
end

local partes: { BasePart } = {}
local quadros: { CFrame } = {}
local antes: Vector3? = nil
function Miudezas._passo(eye: Vector3, pe: Vector3, dt: number, now: number)
	varre(eye)
	for _ = 1, 4 do
		local q = table.remove(fila)
		if not q or conta >= Miudezas.TETO then
			break
		end
		vistas[numero(q.ix, q.iz)] = true
		planta(q.ix, q.iz, eye.Y, now)
	end
	local v0 = if antes then (pe - (antes :: Vector3)) / math.max(dt, 1 / 120) else Vector3.zero
	antes = pe
	local rapido = Vector3.new(v0.X, 0, v0.Z).Magnitude
	if rapido > 90 then
		rapido = 0 -- teletransporte não é corrida
	end
	local vento = 0.03 + 0.09 * Ceu.gust(now)
	table.clear(partes)
	table.clear(quadros)
	for _, v in vivas do
		local idade = now - v.nasce
		local rel = v.base.Position - pe
		local longe = math.sqrt(rel.X * rel.X + rel.Z * rel.Z)
		local perto = longe < 26 and math.abs(rel.Y) < 9
		local mexeu = false
		if idade < 0.45 then
			local s = math.clamp(idade / 0.4, 0.05, 1)
			v.part.Size = v.tam * (1 - (1 - s) ^ 3)
			mexeu = true
		elseif not v.solta then
			v.solta = true
			v.part.Size = v.tam
			mexeu = true
		end
		local cf = v.base
		if v.jeito == "planta" and perto then
			local alvo = Vector3.zero
			if longe < 3.2 and math.abs(rel.Y) < 4 then
				local d = if longe > 0.05 then Vector3.new(rel.X, 0, rel.Z) / longe else Vector3.xAxis
				alvo = d * (1 - longe / 3.2) * 1.25
				if longe < 1.6 and rapido > 6 and v.k == "ilha_mi_dentedeleao" and v.pulo < now then
					v.pulo = now + 9
					local at, e = sementeAt, semente
					if at and e then
						at.WorldPosition = v.base.Position + Vector3.new(0, v.tam.Y, 0)
						e:Emit(9)
					end
				end
			end
			v.vel += ((alvo - v.inc) * 70 - v.vel * 7) * math.min(dt, 0.04)
			v.inc += v.vel * math.min(dt, 0.04)
			local bal = math.sin(now * 1.9 + v.fase) * vento
			local tx, tz = v.inc.X + bal, v.inc.Z + bal * 0.6
			cf = CFrame.new(v.base.Position) * CFrame.Angles(math.clamp(tz, -1.3, 1.3), 0, math.clamp(-tx, -1.3, 1.3)) * v.base.Rotation
			mexeu = true
		elseif v.jeito == "leve" then
			if v.pulo <= 0 and longe < 2.6 and math.abs(rel.Y) < 4 and rapido > 9 then
				v.pulo = 0.01
				local d = if longe > 0.05 then Vector3.new(rel.X, 0, rel.Z) / longe else Vector3.xAxis
				v.dir = (d * 0.7 + v0.Unit * 0.8) * Vector3.new(1, 0, 1)
			end
			if v.pulo > 0 then
				v.pulo += dt / 1.1
				local t = math.min(v.pulo, 1)
				local alto = math.sin(t * math.pi) * (1.5 - 0.5 * t)
				local anda = v.dir * 1.5 * (1 - (1 - t) ^ 2)
				cf = CFrame.new(anda + Vector3.new(0, alto, 0)) * CFrame.new(v.base.Position) * CFrame.Angles(math.sin(t * 9 + v.fase) * (1 - t), t * 2.4, math.cos(t * 7 + v.fase) * (1 - t)) * v.base.Rotation
				if t >= 1 then
					v.base = cf
					v.pulo = 0
				end
				mexeu = true
			end
		end
		if mexeu then
			table.insert(partes, v.part)
			table.insert(quadros, cf * v.fora)
		end
	end
	if #partes > 0 then
		Workspace:BulkMoveTo(partes, quadros, Enum.BulkMoveMode.FireCFrameChanged)
	end
end
function Miudezas.conta(): number
	return conta
end

function Miudezas.init()
	local f = Instance.new("Folder")
	f.Name = "Miudezas"
	f.Parent = Workspace
	pasta = f
	local at = Instance.new("Attachment")
	at.Name = "Sementes"
	at.Parent = Workspace.Terrain
	local e = Instance.new("ParticleEmitter")
	e.Texture = Formas.get("semente")
	e.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
	e.Size = NumberSequence.new(0.34)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.3), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(1.6, 2.8)
	e.Speed = NumberRange.new(1.5, 4)
	e.SpreadAngle = Vector2.new(60, 60)
	e.Acceleration = Vector3.new(1.4, 0.7, 0.4)
	e.Drag = 1.2
	e.RotSpeed = NumberRange.new(-60, 60)
	e.Rotation = NumberRange.new(0, 360)
	e.Enabled = false
	e.Parent = at
	sementeAt, semente = at, e
end

function Miudezas.start()
	local function limpo(char: Model?)
		raio.FilterDescendantsInstances = if char then { char } else {}
	end
	limpo(Players.LocalPlayer.Character)
	Players.LocalPlayer.CharacterAdded:Connect(limpo)
	local acc = 0
	RunService.Heartbeat:Connect(function(dt: number)
		acc += dt
		if acc < 1 / 32 then
			return
		end
		local passo = acc
		acc = 0
		local char = Players.LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root or not root:IsA("BasePart") then
			return
		end
		local pe = root.Position - Vector3.new(0, 1.8, 0)
		Miudezas._passo(root.Position, pe, passo, Ceu.now())
	end)
end

return Miudezas

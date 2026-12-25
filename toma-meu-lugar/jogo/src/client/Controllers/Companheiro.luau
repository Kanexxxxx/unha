--!strict
-- O Treco que anda com você (e o dos outros também). Cada um acompanha do seu jeito:
--   QUEM VOA     dá voltas em volta da pessoa, sobe e desce, e de vez em quando faz uma volta larga
--   QUEM ANDA    vem atrás com o próprio andar, contorna, e quando você para ele passeia por perto
-- Todos: pulam junto quando você pula, somem e reaparecem quando você atravessa uma porta, boiam na
-- água, reagem ao tempo e farejam ovo: se há um por perto, correm na direção dele e chamam.
-- Só desenho: nada daqui decide regra.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Passos = require(script.Parent.Passos)
local Vestir = require(script.Parent.Vestir)
local Vida = require(script.Parent.Vida)

local Companheiro = {}

type Mate = {
	player: Player?,
	id: string,
	being: Vida.Being,
	pos: Vector3,
	vel: Vector3,
	yaw: number,
	air: boolean,
	floor: number,
	floorAt: number,
	water: boolean,
	hop: number, -- velocidade do pulo
	up: number, -- altura do pulo
	wasAir: boolean,
	still: number, -- há quanto tempo a pessoa está parada
	spot: Vector3?, -- para onde passeia
	spotAt: number,
	sniffAt: number,
	egg: Vector3?,
	eggUntil: number,
	side: number,
	turn: number, -- ângulo da volta (quem voa)
	ghost: number, -- 0 = inteiro, 1 = vulto
	raio: number, -- meia largura do bicho
	parede: number, -- até quando anda colado nas costas da pessoa (corredor estreito)
	shown: number,
	pe: Passos.Pe?, -- lama, neve ou água grudada na pata
	pisou: Vector3, -- onde ficou a última pegada
	pata: number, -- qual das duas patas é a próxima
	piso: RaycastResult?,
}

local mates: { [Player]: Mate } = {}
local folder: Folder
local rng = Random.new()
local SIZE = 0.55
-- do centro do corpo até o chão, no tamanho desta pessoa
local function hipOf(p: Player?): number
	local char = p and p.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local r = hum and hum.RootPart
	return if hum and r then hum.HipHeight + r.Size.Y / 2 else 2.2
end
local FAR = 220 -- companheiro de gente mais longe que isto nem existe

-- o tucano no ninho anda aos pulinhos, mas solto no mundo ele voa
local AIR: { [string]: boolean } = { tucano = true }

local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude
ray.IgnoreWater = false
local function refreshRay()
	local out: { Instance } = { folder }
	for _, name in { "Itens", "Auras" } do
		local f = Workspace:FindFirstChild(name)
		if f then
			table.insert(out, f)
		end
	end
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(out, p.Character)
		end
	end
	ray.FilterDescendantsInstances = out
end

local function rootOf(p: Player): BasePart?
	local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end

------------------------------------------------------------------ corpo
function Companheiro.make(id: string, at: Vector3, player: Player?): Mate?
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local t = moldes and moldes:FindFirstChild(id)
	if not t or not t:IsA("Model") then
		return nil
	end
	local m = t:Clone()
	m:ScaleTo(SIZE)
	local core = m.PrimaryPart
	if not core then
		m:Destroy()
		return nil
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
			d.Massless = true
			if d ~= core then
				local w = Instance.new("Weld")
				w.Part0 = core
				w.Part1 = d
				w.C0 = core.CFrame:ToObjectSpace(d.CFrame)
				w.Parent = d
				d.Anchored = false
			end
		end
	end
	core.Anchored = true
	core.CFrame = CFrame.new(at)
	m.Name = "Companheiro_" .. id
	m:SetAttribute("Kind", "treco")
	m:SetAttribute("Id", id)
	m:SetAttribute("State", "mate")
	-- roupa, nome e aura que a pessoa escolheu para ele (o servidor avisa por atributos do jogador)
	if player then
		m:SetAttribute("Rarity", if Trecos.get(id) then (Trecos.get(id) :: any).rarity else "comum")
	end
	m.Parent = folder
	local b = Vida.adopt(m)
	if not b then
		m:Destroy()
		return nil
	end
	local g = b.style.gait
	local air = AIR[id] or g == "fly" or g == "float"
	if air and g ~= "fly" and g ~= "float" then
		local st = table.clone(b.style)
		st.gait = "fly"
		st.height = 0.6
		b.style = st
	end
	local tam = m:GetExtentsSize()
	return {
		player = player, id = id, being = b, pos = at, vel = Vector3.zero, yaw = 0, air = air, floor = at.Y, floorAt = 0, water = false,
		hop = 0, up = 0, wasAir = false, still = 0, spot = nil, spotAt = 0, sniffAt = os.clock() + rng:NextNumber(3, 7), egg = nil, eggUntil = 0,
		side = if rng:NextNumber() < 0.5 then -1 else 1, turn = rng:NextNumber(0, 6.28), ghost = 0, shown = 0, pe = nil, pisou = at, pata = 1, piso = nil, parede = 0, raio = math.clamp(math.max(tam.X, tam.Z) / 2, 0.8, 4),
	}
end

local LOOK: { [string]: string } = { MateNome = "Nome", MateAcess = "Acess", MateAura = "AuraExtra" }
local function mirror(m: Mate, p: Player)
	local model = m.being.model
	for from, to in LOOK do
		local v = p:GetAttribute(from)
		local want = if typeof(v) == "string" and v ~= "" then v else nil
		if model:GetAttribute(to) ~= want then
			model:SetAttribute(to, want)
		end
	end
end

local function vanish(m: Mate, quiet: boolean?)
	if not quiet then
		Fx.puff(m.pos + Vector3.new(0, 1, 0), 8)
	end
	Vida.release(m.being.model)
	m.being.model:Destroy()
end

local function arrive(m: Mate, at: Vector3)
	m.pos = at
	m.vel = Vector3.zero
	m.floor = at.Y
	m.floorAt = 0
	m.spot = nil
	m.egg = nil
	m.being.bornAt = os.clock() -- pula de dentro da fumaça
	Fx.puff(at + Vector3.new(0, 1, 0), 10)
end

------------------------------------------------------------------ farejar ovo
local function nearestEgg(at: Vector3, reach: number): Vector3?
	local itens = Workspace:FindFirstChild("Itens")
	if not itens then
		return nil
	end
	local best: Vector3? = nil
	local bd = reach
	for _, it in itens:GetChildren() do
		local core = if it:IsA("Model") then it.PrimaryPart else nil
		if core and it:GetAttribute("Kind") == "egg" and it:GetAttribute("State") == "ground" then
			local d = (core.Position - at).Magnitude
			if d < bd then
				best, bd = core.Position, d
			end
		end
	end
	return best
end

------------------------------------------------------------------ passo
local GRAV = 90
local land = RaycastParams.new()
land.FilterType = Enum.RaycastFilterType.Include
land.FilterDescendantsInstances = { Workspace.Terrain }
land.IgnoreWater = false
-- chão de verdade: o terreno, ou uma peça baixa onde a pessoa também conseguiria subir. Sem isso o
-- bicho escalava parede, árvore e a Chocadeira só por encostar nelas.
local function floorAt(p: Vector3, feet: number): (number?, boolean, RaycastResult?)
	-- debaixo de teto (gruta, ponte de pedra) procura a partir do teto: de cima ele iria parar no alto da serra
	local teto = Workspace:Raycast(Vector3.new(p.X, feet + 3, p.Z), Vector3.new(0, 19, 0), land)
	local de = if teto then teto.Position.Y - 0.4 else feet + 22
	local g = Workspace:Raycast(Vector3.new(p.X, de, p.Z), Vector3.new(0, feet - 28 - de, 0), land)
	local gy = if g then g.Position.Y else -math.huge
	local hit = Workspace:Raycast(Vector3.new(p.X, feet + 3.2, p.Z), Vector3.new(0, -22, 0), ray)
	if hit and hit.Position.Y > gy + 0.05 then
		return hit.Position.Y, false, hit
	end
	if not g then
		return nil, false, nil
	end
	return gy, g.Material == Enum.Material.Water, g
end

-- `root` = corpo da pessoa. Separado do laço para dar para testar sem gente.
function Companheiro.step(m: Mate, root: CFrame, speed: number, jumping: boolean, t: number, dt: number, hip: number?)
	local b = m.being
	local me = root.Position
	local feet = me - Vector3.new(0, hip or 2.2, 0)
	local away = ((m.pos - me) * Vector3.new(1, 0, 1)).Magnitude
	if away > 70 or math.abs(m.pos.Y - me.Y) > 45 then
		arrive(m, feet + root.RightVector * m.side * 3 + root.LookVector * -2.4)
		return
	end
	m.still = if speed < 2 then m.still + dt else 0

	-- ovo por perto? corre na direção dele, olha para trás e chama
	if t > m.sniffAt then
		m.sniffAt = t + rng:NextNumber(9, 14)
		local e = nearestEgg(me, 80)
		if e and (e - me).Magnitude > 14 then
			m.egg = e
			m.eggUntil = t + 3.4
			Vida.mood(b, "cheer")
			Fx.comic(m.pos + Vector3.new(0, 3.4, 0), "OVO!", Color3.fromRGB(250, 205, 60), 0.7, 1.3)
			Audio.voice(b.id, 2, m.pos, 0.8)
		end
	end
	if m.egg and t > m.eggUntil then
		m.egg = nil
	end

	local goal: Vector3
	local face: Vector3? = nil
	local egg = m.egg
	if egg then
		local d = (egg - me) * Vector3.new(1, 0, 1)
		goal = me + d.Unit * math.min(d.Magnitude, 13)
		face = if t > m.eggUntil - 1.6 then me else egg
	elseif m.air then
		-- volta em torno da pessoa; correndo, a volta estica para trás
		local wide = 4 + math.sin(t * 0.37 + m.turn) * 1.2
		m.turn += dt * (if speed > 6 then 1.1 else 0.85) * m.side
		local trail = root.LookVector * -math.clamp(speed * 0.16, 0, 5)
		goal = me + trail + Vector3.new(math.cos(m.turn) * wide, 0, math.sin(m.turn) * wide)
	else
		local spot = m.spot
		if m.still > 2.2 then
			-- parado: passeia por perto, para, olha
			if not spot or t > m.spotAt then
				local a = rng:NextNumber(0, 6.28)
				local r = rng:NextNumber(2.8, 6.5)
				spot = me + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
				m.spot = spot
				m.spotAt = t + rng:NextNumber(2.6, 6)
				if rng:NextNumber() < 0.6 then
					task.delay(1.4, function()
						if mates[m.player :: any] == m or not m.player then
							Vida.mood(b, Vida.idleOf(b))
						end
					end)
				end
			end
			goal = spot :: Vector3
			face = me
		else
			m.spot = nil
			goal = me + root.RightVector * m.side * 2.9 + root.LookVector * -2.2
		end
	end
	-- corredor de gruta: ao lado da pessoa é rocha. Vem atrás, pelo caminho que ela já abriu
	if t < m.parede and not egg then
		goal = me + root.LookVector * -2.6
		m.spot = nil
	end

	-- anda até lá: acelera, freia ao chegar, corre mais que a pessoa quando ficou para trás
	local d = (goal - m.pos) * Vector3.new(1, 0, 1)
	local dist = d.Magnitude
	local pace = if m.still > 2.2 and not egg and not m.air then math.max(3, b.style.speed * 1.5) else math.max(8, speed * 1.12) + math.max(0, away - 7) * 2.4
	local want = if dist > 0.35 then d.Unit * math.min(pace, dist * 4.5) else Vector3.zero
	m.vel += (want - m.vel) * math.min(1, dt * (if m.air then 5 else 8))
	local flatPos = m.pos + m.vel * dt
	local moving = m.vel.Magnitude > 1.1

	-- chão
	if t > m.floorAt then
		m.floorAt = t + 0.06
		local y, wet, piso = floorAt(flatPos, feet.Y)
		m.piso = piso
		if y and y > feet.Y + 8 then
			-- isso não é chão, é parede: encosta de um lado, segue por trás
			m.parede = t + 1.2
			y = feet.Y
			local volta = (me - m.pos) * Vector3.new(1, 0, 1)
			if volta.Magnitude > 1 then
				m.vel = volta.Unit * math.max(9, speed * 1.2)
				flatPos = m.pos + m.vel * dt
			end
		end
		m.water = wet
		m.floor = y or feet.Y
	end
	local y = m.pos.Y - m.up
	y += (m.floor - y) * math.min(1, dt * 14)
	if m.air then
		local high = math.max(m.floor + 1.8, me.Y + 0.6 + math.sin(t * 0.9 + m.turn) * 1.5)
		y = m.pos.Y + (high - m.pos.Y) * math.min(1, dt * 3.2)
		m.up = 0
	else
		-- pulou? pula junto, um tiquinho depois
		if jumping and not m.wasAir and m.up <= 0.01 then
			m.hop = 26 + rng:NextNumber(0, 6)
			b.sqV += 5
		end
		if m.hop ~= 0 or m.up > 0 then
			m.hop -= GRAV * dt
			m.up += m.hop * dt
			if m.up <= 0 then
				m.up = 0
				m.hop = 0
				b.sqV -= 9
			end
		end
		if m.water then
			y += math.sin(t * 2.4 + m.turn) * 0.02 -- boia
			if moving and rng:NextNumber() < dt * 3 then
				Fx.splash(Vector3.new(flatPos.X, m.floor, flatPos.Z), 0.4)
			end
		end
	end
	m.wasAir = jumping
	m.pos = Vector3.new(flatPos.X, y + m.up, flatPos.Z)
	-- cada passo deixa a marca da pata dele
	local piso = m.piso
	if not m.air and moving and m.up <= 0.01 and piso and ((m.pos - m.pisou) * Vector3.new(1, 0, 1)).Magnitude > m.raio * 0.95 then
		m.pisou = m.pos
		m.pata = -m.pata
		m.pe = Passos.bicho(m.id, piso.Material, piso.Position, piso.Normal, m.vel, m.pata, math.clamp(m.raio * 0.75, 0.6, 2.2), m.pe, ray)
	end

	local look: Vector3? = if moving and not (egg and t > m.eggUntil - 1.6) then m.vel elseif face then (face :: Vector3) - m.pos else me - m.pos
	if look and Vector2.new(look.X, look.Z).Magnitude > 0.2 then
		local wantYaw = math.atan2(-look.X, -look.Z)
		local diff = (wantYaw - m.yaw + math.pi) % (2 * math.pi) - math.pi
		m.yaw += diff * math.min(1, dt * 8)
		-- quem voa deita na curva
		b.lean = if m.air then math.clamp(diff * 26, -28, 28) else 0
	end
	b.walking = moving
	b.core.CFrame = CFrame.new(m.pos) * CFrame.Angles(0, m.yaw, 0)
end

------------------------------------------------------------------ laço
local function sync()
	local cam = Workspace.CurrentCamera
	local eye = if cam then cam.CFrame.Position else Vector3.zero
	for p, m in mates do
		local r = rootOf(p)
		local id = p:GetAttribute("Companheiro")
		if not p.Parent or not r or id ~= m.id or (r.Position - eye).Magnitude > FAR + 30 then
			mates[p] = nil
			vanish(m, not r)
		end
	end
	for _, p in Players:GetPlayers() do
		local id = p:GetAttribute("Companheiro")
		local r = rootOf(p)
		if typeof(id) == "string" and id ~= "" and r and not mates[p] and (r.Position - eye).Magnitude < FAR then
			local at = r.Position - Vector3.new(0, hipOf(p), 0) + r.CFrame.RightVector * 3
			local m = Companheiro.make(id, at, p)
			if m then
				mates[p] = m
				mirror(m, p)
				Vestir.watch(m.being.model)
				arrive(m, at)
			end
		end
	end
	for p, m in mates do
		mirror(m, p)
	end
	refreshRay()
end

-- bicho entre a câmera e a pessoa vira vulto: nunca tampa a tela
local function fade(m: Mate, eye: Vector3, me: Vector3)
	local to = me - eye
	local len = to.Magnitude
	local c = m.pos + Vector3.new(0, 1.3, 0)
	local along = math.clamp((c - eye):Dot(to) / math.max(1, len * len), 0, 1)
	local off = (eye + to * along - c).Magnitude
	-- bicho grande tampa mais: o raio dele entra na conta
	local perto = (c - eye).Magnitude - m.raio
	local want = if perto < 3 then 0.94 elseif along < 0.95 and (off < m.raio + 1 or perto < 5) then 0.78 else 0
	m.ghost += (want - m.ghost) * 0.3
	if m.ghost < 0.01 then
		m.ghost = 0
	end
	local g = math.floor(m.ghost * 20) / 20
	if g ~= m.shown then
		m.shown = g
		for _, d in m.being.model:GetDescendants() do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = g
			end
		end
	end
end

function Companheiro.cheer(userId: number)
	for p, m in mates do
		if p.UserId == userId then
			Vida.mood(m.being, "cheer")
		end
	end
end

function Companheiro.init()
	folder = Instance.new("Folder")
	folder.Name = "Companheiros"
	folder.Parent = Workspace
	refreshRay()
	-- vibra com o que acontece com a pessoa
	for _, kind in { "hatch", "arcoiris", "door" } do
		Fx.also(kind, function(d)
			if typeof(d.userId) == "number" then
				Companheiro.cheer(d.userId)
			end
		end)
	end
end

function Companheiro.start()
	local acc = 0
	Ui.renderStep():Connect(function(dt)
		acc -= dt
		if acc <= 0 then
			acc = 0.4
			sync()
		end
		local t = os.clock()
		for p, m in mates do
			local r = rootOf(p)
			if r then
				local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
				local v = r.AssemblyLinearVelocity
				local jumping = hum ~= nil and hum.FloorMaterial == Enum.Material.Air and v.Y > 4
				Companheiro.step(m, r.CFrame, Vector2.new(v.X, v.Z).Magnitude, jumping, t, math.min(dt, 1 / 15), hipOf(p))
				if p == Players.LocalPlayer and Workspace.CurrentCamera then
					fade(m, Workspace.CurrentCamera.CFrame.Position, r.Position)
				end
			end
		end
	end)
end

return Companheiro

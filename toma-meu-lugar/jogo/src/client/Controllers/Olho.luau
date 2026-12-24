--!strict
-- A câmera e o que fica na frente dela. Nada tampa a pessoa: placa, porta, tronco, telhado, viga do ninho, saco de
-- pancada, bandeirinha ou folha no caminho viram vidro e voltam sozinhos quando saem.
--
-- Por que isto também acaba com o pulo da câmera: a câmera do Roblox só avança para cima da pessoa quando bate numa
-- peça sólida com menos de 25% de transparência. Aqui a peça vira vidro ANTES de a câmera decidir, então ela fica onde
-- estava. O chão e a serra (Terrain) continuam segurando a câmera: ninguém vê o mapa por baixo da terra.
--
-- São dois olhares:
--   sólidos   um cano invisível da pessoa até a câmera, medido na forma de verdade da peça
--   enfeites  folha, copa, pano e madeira que não seguram ninguém não aparecem no cano; ficam numa lista por quadra

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Ui = require(script.Parent.Parent.Lib.Ui)

local Olho = {}

Olho.VIDRO = 0.76 -- quanto some o que está no caminho
Olho.COLADO = 0.93 -- quanto some o que está grudado na lente
Olho.MIN, Olho.MAX = 7, 46 -- até onde a pessoa pode aproximar e afastar
local QUADRA = 40
local GROSSO = 1.1 -- raio do cano
local PERTO = 4.2 -- a menos disso da lente, qualquer coisa atrapalha
local DEMORA = 0.22 -- espera antes de voltar, para não piscar

type Vidro = { agora: number, alvo: number, visto: number, pus: number, letreiros: { SurfaceGui } }
local vidros: { [BasePart]: Vidro } = {}
local quadras: { [string]: { BasePart } } = {}
local gigantes: { BasePart } = {}
local guardado: { [BasePart]: boolean } = {}
local quer = 14
local livreHa = 0

------------------------------------------------------------------ lista de enfeites
local function chave(x: number, z: number): string
	return math.floor(x / QUADRA) .. ":" .. math.floor(z / QUADRA)
end

function Olho.guarda(d: Instance)
	if not d:IsA("BasePart") or guardado[d] or d:IsA("Terrain") then
		return
	end
	local s = d.Size
	local maior = math.max(s.X, s.Y, s.Z)
	if d.CanCollide or not d.Anchored or d.Transparency > 0.6 or maior < 0.8 then
		return
	end
	-- deitado no chão (tapete, pegada, pintura) nunca tampa ninguém
	if s.Y < 0.4 and math.abs(d.CFrame.UpVector.Y) > 0.9 and maior > 2 then
		return
	end
	guardado[d] = true
	if maior > QUADRA * 1.8 then
		table.insert(gigantes, d)
		return
	end
	local k = chave(d.Position.X, d.Position.Z)
	local l = quadras[k]
	if not l then
		l = {}
		quadras[k] = l
	end
	table.insert(l, d)
end

-- o trecho p→q passa por dentro da caixa da peça? Devolve também a que distância a lente está dela
function Olho.cruza(d: BasePart, pessoa: Vector3, lente: Vector3): (boolean, number)
	local cf, s = d.CFrame, d.Size / 2
	local copa = d:GetAttribute("Arvore") == true or d:GetAttribute("Bob") == "copa"
	local a, b = cf:PointToObjectSpace(pessoa), cf:PointToObjectSpace(lente)
	-- a caixa é maior que a folhagem: encolhe. Da árvore só conta a copa (o tronco é do cano)
	local m = if copa then 0.8 else 0.94
	local lo = Vector3.new(-s.X * m, if copa then -s.Y * 0.25 else -s.Y, -s.Z * m)
	local hi = Vector3.new(s.X * m, s.Y * (if copa then 0.9 else 1), s.Z * m)
	local perto = Vector3.new(math.clamp(b.X, lo.X, hi.X), math.clamp(b.Y, lo.Y, hi.Y), math.clamp(b.Z, lo.Z, hi.Z))
	local dist = (b - perto).Magnitude
	-- a pessoa está dentro da caixa (embaixo do arco, no meio do ninho): caixa não diz nada, só a distância vale
	if a.X > lo.X and a.X < hi.X and a.Y > lo.Y and a.Y < hi.Y and a.Z > lo.Z and a.Z < hi.Z then
		return false, if dist < 0.01 then 99 else dist
	end
	local v = b - a
	local t0, t1 = 0, 1
	for _, e in { { a.X, v.X, lo.X, hi.X }, { a.Y, v.Y, lo.Y, hi.Y }, { a.Z, v.Z, lo.Z, hi.Z } } do
		if math.abs(e[2]) < 1e-5 then
			if e[1] < e[3] or e[1] > e[4] then
				return false, dist
			end
		else
			local u, w = (e[3] - e[1]) / e[2], (e[4] - e[1]) / e[2]
			if u > w then
				u, w = w, u
			end
			t0, t1 = math.max(t0, u), math.min(t1, w)
			if t0 > t1 then
				return false, dist
			end
		end
	end
	return true, dist
end

------------------------------------------------------------------ virar vidro
local function marca(d: BasePart, alvo: number, agora: number)
	local v = vidros[d]
	if not v then
		if d.LocalTransparencyModifier > 0.01 then
			return -- outra cena já está cuidando dela (casa aberta, coisa que piscou e sumiu)
		end
		local letreiros: { SurfaceGui } = {}
		for _, g in d:GetChildren() do
			if g:IsA("SurfaceGui") and g.Enabled then
				table.insert(letreiros, g)
			end
		end
		v = { agora = 0, alvo = alvo, visto = agora, pus = 0, letreiros = letreiros }
		vidros[d] = v
	end
	v.alvo = if agora - v.visto < 0.05 then math.max(v.alvo, alvo) else alvo
	v.visto = agora
end

local function pinta(d: BasePart, v: Vidro, dt: number, agora: number): boolean
	if not d.Parent or math.abs(d.LocalTransparencyModifier - v.pus) > 0.02 then
		for _, g in v.letreiros do
			g.Enabled = true
		end
		return false -- sumiu, ou alguém assumiu
	end
	local quero = if agora - v.visto < DEMORA then v.alvo else 0
	if quero > v.agora then
		-- o primeiro passo já passa de 25%: é o que a câmera do Roblox usa para ignorar a peça
		v.agora = math.min(quero, math.max(0.34, v.agora + dt * 5))
	else
		v.agora = math.max(quero, v.agora - dt * 3.2)
	end
	d.LocalTransparencyModifier = v.agora
	v.pus = d.LocalTransparencyModifier
	for _, g in v.letreiros do
		g.Enabled = v.agora < 0.4
	end
	return v.agora > 0 or agora - v.visto < DEMORA
end

local cano = RaycastParams.new()
cano.FilterType = Enum.RaycastFilterType.Exclude
cano.IgnoreWater = true
local chao = RaycastParams.new()
chao.FilterType = Enum.RaycastFilterType.Include
chao.IgnoreWater = true

-- tronco invisível de árvore: quem some é a árvore dele
local dono: { [BasePart]: BasePart } = {}
local function arvoreDe(tronco: BasePart): BasePart?
	local a = dono[tronco]
	if a and a.Parent then
		return a
	end
	local pai = tronco.Parent
	local melhor, perto = nil :: BasePart?, 6
	for dx = -1, 1 do
		for dz = -1, 1 do
			for _, d in quadras[chave(tronco.Position.X + dx * QUADRA, tronco.Position.Z + dz * QUADRA)] or {} do
				if d.Parent == pai and d:GetAttribute("Arvore") then
					local o = d.Position - tronco.Position
					local q = Vector2.new(o.X, o.Z).Magnitude
					if q < perto then
						melhor, perto = d, q
					end
				end
			end
		end
	end
	if melhor then
		dono[tronco] = melhor
	end
	return melhor
end

------------------------------------------------------------------ olhar
-- quem não entra na conta: gente, bichos e ovos (cada um tem o seu jeito de sair da frente)
local fora: { Instance } = {}
local function atualizaFora()
	table.clear(fora)
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(fora, p.Character)
		end
	end
	for _, n in { "Itens", "Gambas", "Companheiros" } do
		local f = Workspace:FindFirstChild(n, true)
		if f then
			table.insert(fora, f)
		end
	end
end

function Olho.olha(pessoa: Vector3, lente: Vector3, agora: number)
	local v = lente - pessoa
	local L = v.Magnitude
	if L < 1.5 then
		return
	end
	local dir = v.Unit
	local lista = table.clone(fora)
	local de = pessoa + dir * 1.4
	-- primeiro um fio fino (pega a peça em que a pessoa está encostada, que o cano já nasce dentro), depois o cano
	local fino = true
	for _ = 1, 12 do
		cano.FilterDescendantsInstances = lista
		local h = if fino then Workspace:Raycast(pessoa, v, cano) else Workspace:Spherecast(de, GROSSO, dir * math.max(0.1, L - 1.4), cano)
		if not h then
			if fino then
				fino = false
				continue
			end
			break
		end
		local d = h.Instance
		if d:IsA("Terrain") then
			if fino then
				fino = false
				continue
			end
			break
		end
		table.insert(lista, d)
		if d.Transparency < 0.95 then
			marca(d, if (h.Position - lente).Magnitude < PERTO then Olho.COLADO else Olho.VIDRO, agora)
		elseif d.Name == "Tronco" then
			local a = arvoreDe(d)
			if a then
				marca(a, Olho.VIDRO, agora)
			end
		end
	end
	local function ve(d: BasePart)
		local corta, dist = Olho.cruza(d, pessoa, lente)
		local maior = math.max(d.Size.X, d.Size.Y, d.Size.Z)
		if dist < math.min(PERTO, 1.6 + maior * 0.5) then
			marca(d, Olho.COLADO, agora)
		elseif corta and maior > 2 then
			marca(d, Olho.VIDRO, agora)
		end
	end
	local meio = (pessoa + lente) / 2
	local visto: { [string]: boolean } = {}
	for dx = -1, 1 do
		for dz = -1, 1 do
			local k = chave(meio.X + dx * QUADRA, meio.Z + dz * QUADRA)
			if not visto[k] then
				visto[k] = true
				for _, d in quadras[k] or {} do
					if d.Parent and (d.Position - meio).Magnitude < L + d.Size.Magnitude then
						ve(d)
					end
				end
			end
		end
	end
	for _, d in gigantes do
		if d.Parent and (d.Position - meio).Magnitude < L + d.Size.Magnitude then
			ve(d)
		end
	end
end

-- bicho, gambá, ovo na mão dos outros e gente: quem encosta na lente vira vidro. Com janela aberta a folga é maior,
-- para ninguém aparecer gigante atrás dela
local JUNTO, JANELA = 3.4, 9
function Olho.vivos(pessoa: Vector3, lente: Vector3, agora: number, eu: Instance?)
	local folga = if Ui.anyModalOpen() then JANELA else JUNTO
	local v = pessoa - lente
	local L2 = math.max(0.01, v:Dot(v))
	local function ve(m: Instance)
		if m == eu or not m:IsA("Model") then
			return
		end
		local em = m:GetPivot().Position
		local u = math.clamp((em - lente):Dot(v) / L2, 0, 0.7)
		if (em - (lente + v * u)).Magnitude > folga then
			return
		end
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 0.9 then
				marca(d, Olho.COLADO, agora)
			end
		end
	end
	for _, f in fora do
		if f:IsA("Folder") then
			for _, m in f:GetChildren() do
				ve(m)
			end
		else
			ve(f)
		end
	end
end

function Olho.passo(dt: number, agora: number)
	for d, v in vidros do
		if not pinta(d, v, dt, agora) then
			vidros[d] = nil
		end
	end
end

-- onde a câmera QUER estar: se o chão a empurrou, continua olhando até a distância que a pessoa escolheu
function Olho.distancia(pessoa: Vector3, lente: Vector3, dt: number): number
	local d = (lente - pessoa).Magnitude
	if d >= quer - 0.4 then
		quer, livreHa = d, 0
		return quer
	end
	chao.FilterDescendantsInstances = { Workspace.Terrain }
	local dir = (lente - pessoa).Unit
	if Workspace:Spherecast(pessoa, 0.6, dir * quer, chao) or next(vidros) ~= nil then
		livreHa = 0
	else
		livreHa += dt
		if livreHa > 0.35 then
			quer = d -- foi a pessoa que aproximou
		end
	end
	return quer
end

function Olho.limpa()
	for d, v in vidros do
		if d.Parent and math.abs(d.LocalTransparencyModifier - v.pus) <= 0.02 then
			d.LocalTransparencyModifier = 0
		end
		for _, g in v.letreiros do
			g.Enabled = true
		end
	end
	table.clear(vidros)
end

function Olho.registra()
	for _, d in Workspace:GetDescendants() do
		Olho.guarda(d)
	end
end

function Olho.start()
	local me = Players.LocalPlayer
	me.CameraMinZoomDistance = Olho.MIN
	me.CameraMaxZoomDistance = Olho.MAX
	Olho.registra()
	Workspace.DescendantAdded:Connect(function(d)
		if d:IsA("BasePart") then
			-- espera a peça ganhar tamanho e lugar
			task.delay(0.5, function()
				if d.Parent then
					Olho.guarda(d)
				end
			end)
		end
	end)
	local volta = 0
	RunService:BindToRenderStep("Olho", Enum.RenderPriority.Camera.Value - 2, function(dt)
		local cam = Workspace.CurrentCamera
		local char = me.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local agora = os.clock()
		if not cam or not root or not root:IsA("BasePart") or cam.CameraType ~= Enum.CameraType.Custom then
			Olho.passo(dt, agora)
			return
		end
		volta += 1
		if volta % 30 == 1 then
			atualizaFora()
		end
		if volta % 2 == 1 then
			local pessoa = root.Position + Vector3.new(0, 1.2, 0)
			local lente = cam.CFrame.Position
			local d = Olho.distancia(pessoa, lente, dt * 2)
			local dir = lente - pessoa
			if dir.Magnitude > 0.5 then
				Olho.olha(pessoa, pessoa + dir.Unit * d, agora)
				Olho.vivos(pessoa, lente, agora, char)
			end
		end
		Olho.passo(dt, agora)
	end)
end

Olho._vidros = vidros
return Olho

--!strict
-- O que se vê e se ouve quando alguém usa um achado da cesta: a casca voa e gruda no chão, o pé de feijão rebenta
-- embaixo dos pés, a agulha sai costurando a terra na direção do ovo. O servidor já decidiu; aqui é só o espetáculo.
-- Um laço só move tudo o que está vivo, e cada coisa se desmancha sozinha quando acaba.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Cfg = require(ReplicatedStorage.Shared.Mexe)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Lista = require(ReplicatedStorage.Shared.Usos)
local Animate = require(script.Parent.Animate)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Mapa = require(script.Parent.Mapa)
local Mexe = require(script.Parent.Mexe)
local State = require(script.Parent.State)

local Usos = {}
Usos.pronto = {} :: { [string]: number } -- quando cada um seu descansa (os.clock)
Usos.ativo = {} :: { [string]: { de: number, ate: number } } -- o que está valendo em você
Usos.mudou = nil :: (() -> ())?

type Vivo = { t0: number, ate: number, f: ((t: number, u: number) -> boolean?)?, fim: (() -> ())? }
type Corpo = { char: Model, root: BasePart, head: BasePart, mao: BasePart, eu: boolean, id: string }
local vivos: { [string]: Vivo } = {}
local pasta: Folder
local serie = 0
local rng = Random.new()
local sin, cos, max, min = math.sin, math.cos, math.max, math.min
local UP = Vector3.yAxis

local function acaba(chave: string)
	local v = vivos[chave]
	if v then
		vivos[chave] = nil
		if v.fim then
			v.fim()
		end
	end
end
-- f recebe (segundos vividos, 0 a 1) e pode devolver true para acabar antes
local function vive(chave: string?, dur: number, f: ((number, number) -> boolean?)?, fim: (() -> ())?): string
	serie += 1
	local k = chave or `s{serie}`
	acaba(k)
	vivos[k] = { t0 = os.clock(), ate = os.clock() + dur, f = f, fim = fim }
	return k
end

local function peca(nome: string, tam: number): BasePart?
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild(nome)
	if not src or not src:IsA("BasePart") then
		return nil
	end
	local p = src:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Size *= tam / max(p.Size.X, p.Size.Y, p.Size.Z)
	p:SetAttribute("Giro", src.CFrame.Rotation)
	p.Parent = pasta
	return p
end
local function daArvore(id: string, tam: number): BasePart?
	return peca(Cfg.Achados[id].molde or ("ach_" .. id), tam)
end
local function poe(p: BasePart, cf: CFrame)
	p.CFrame = cf * (p:GetAttribute("Giro") :: CFrame)
end
local function tamanho(p: BasePart, cheio: Vector3, k: number)
	p.Size = cheio * max(k, 0.02)
end
local function volta(u: number): number -- chega passando um pouquinho e assenta
	u = math.clamp(u, 0, 1) - 1
	return 1 + 2.7 * u * u * u + 1.7 * u * u
end
local terra = RaycastParams.new()
terra.FilterType = Enum.RaycastFilterType.Include
terra.FilterDescendantsInstances = { Workspace.Terrain }
local function chao(p: Vector3): Vector3
	local hit = Workspace:Raycast(p + Vector3.new(0, 14, 0), Vector3.new(0, -60, 0), terra)
	return if hit then hit.Position else p
end
local function emissor(pai: Instance, forma: string, cor: Color3, o: { [string]: any }): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Texture = Formas.get(forma)
	e.Color = ColorSequence.new(cor)
	for k, v in o do
		(e :: any)[k] = v
	end
	e.Parent = pai
	return e
end
local function corpoDe(userId: any): Corpo?
	local pl = if typeof(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
	local char = pl and pl.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	if not pl or not char or not root or not root:IsA("BasePart") or not head or not head:IsA("BasePart") then
		return nil
	end
	local mao = char:FindFirstChild("RightHand")
	return { char = char, root = root, head = head, mao = if mao and mao:IsA("BasePart") then mao else root, eu = pl == Players.LocalPlayer, id = tostring(userId) }
end

------------------------------------------------------------------ o que cada um mostra
type Dados = { [string]: any }
type Efeito = (d: Dados, b: Corpo) -> ()
local EF: { [string]: Efeito } = {}
local GESTO = {
	banana = "atira", manga = "come", abacaxi = "ergue", garapa = "come", feijao = "finca", cogumelo = "finca", acai = "come", pinhao = "atira", lasca = "ergue", sempreviva = "ergue",
	ipe = "ergue", palito = "come", ervilha = "estoura", dente = "ergue", cebola = "estoura", pimenta = "come", figo = "atira", caco = "atira", semente = "finca", pipoca = "atira", agulha = "atira",
} :: { [string]: string }

local function fala(b: Corpo, s: string, cor: Color3, k: number?)
	Fx.comic(b.head.Position + Vector3.new(0, 2.6, 0), s, cor, k or 0.95, 1.2)
end
-- vai de um lugar a outro fazendo arco e girando
local function arremessa(p: BasePart, de: Vector3, ate: () -> Vector3, dur: number, alto: number, chegou: (() -> ())?)
	vive(nil, dur, function(t, u)
		local m = de:Lerp(ate(), u) + Vector3.new(0, 4 * alto * u * (1 - u), 0)
		poe(p, CFrame.new(m) * CFrame.Angles(t * 13, t * 7, 0))
		return nil
	end, function()
		if chegou then
			chegou()
		else
			p:Destroy()
		end
	end)
end

EF.banana = function(d: Dados, b: Corpo)
	local p = peca("uso_casca", 2.7)
	if not p then
		return
	end
	local at: Vector3 = d.at
	local cheio = p.Size
	arremessa(p, b.mao.Position, function()
		return at
	end, 0.42, 3, function()
		Fx.puff(at, 3)
		local g = rng:NextNumber(0, 6)
		vive(`casca{d.casca}`, (d.segundos or 45) + 1, function(t)
			-- assenta espalhando as pontas e, de vez em quando, dá uma tremidinha para quem está esperto ver
			local s = 1 + 0.35 * math.exp(-t * 7) * cos(t * 26)
			local treme = if t % 4 < 0.4 then sin(t * 50) * 0.05 else 0
			p.Size = Vector3.new(cheio.X * s, cheio.Y / max(s, 0.5), cheio.Z * s)
			poe(p, CFrame.new(at + Vector3.new(0, p.Size.Y / 2, 0)) * CFrame.Angles(0, g + treme, 0))
			return nil
		end, function()
			p:Destroy()
		end)
	end)
end
EF.manga = function(d: Dados, b: Corpo)
	Fx.shapes(b.head.Position + b.root.CFrame.LookVector, "gota", Color3.fromRGB(255, 170, 60), 14, Color3.fromRGB(255, 220, 90))
	fala(b, `SLURP! +{Formula.short(d.moedas or 0)}`, Color3.fromRGB(255, 160, 50))
end
EF.abacaxi = function(d: Dados, b: Corpo)
	local p = daArvore("abacaxi", 2.1)
	if not p then
		return
	end
	local cheio = p.Size
	local pl = Players:GetPlayerFromCharacter(b.char)
	fala(b, "COROA DE ESPINHO!", Color3.fromRGB(242, 169, 44))
	vive("abacaxi" .. b.id, d.segundos or 60, function(t)
		tamanho(p, cheio, volta(t / 0.35))
		poe(p, b.head.CFrame * CFrame.new(0, b.head.Size.Y / 2 + p.Size.Y / 2 - 0.18, 0) * CFrame.Angles(sin(t * 3.1) * 0.06, sin(t * 0.8) * 0.3, cos(t * 2.7) * 0.06))
		return not b.head.Parent or (t > 1 and pl ~= nil and pl:GetAttribute("EspinhoN") == 0)
	end, function()
		Fx.shapes(p.Position, "folha", Color3.fromRGB(95, 160, 60), 10)
		p:Destroy()
	end)
end
EF.garapa = function(d: Dados)
	Mexe._efeito({ userId = d.userId, kind = "garapa", segundos = d.segundos })
end
EF.pimenta = function(d: Dados)
	Mexe._efeito({ userId = d.userId, kind = "pimenta", segundos = d.segundos })
end
EF.dente = function(d: Dados, b: Corpo)
	Mexe._efeito({ userId = d.userId, kind = "alho", segundos = d.segundos })
	-- réstia de alho pendurada no pescoço
	local dentes = {}
	for i = 1, 5 do
		local p = daArvore("dente", 0.62)
		if p then
			dentes[i] = p
		end
	end
	fala(b, "GAMBÁ AQUI NÃO!", Color3.fromRGB(250, 240, 214))
	vive("dente" .. b.id, d.segundos or 60, function(t)
		local base = b.head.CFrame * CFrame.new(0, -b.head.Size.Y * 0.62, 0)
		for i, p in dentes do
			local a = (i - 3) * 0.42
			poe(p, base * CFrame.Angles(0, a, 0) * CFrame.new(0, -0.28 + 0.12 * math.abs(i - 3), -b.head.Size.Z * 0.72) * CFrame.Angles(sin(t * 5 + i) * 0.14, 0, sin(t * 4 + i * 2) * 0.12))
		end
		return not b.head.Parent
	end, function()
		for _, p in dentes do
			p:Destroy()
		end
	end)
end
EF.feijao = function(d: Dados, b: Corpo)
	local base = chao(b.root.Position)
	local pe = peca("uso_pe", 8.2)
	if pe then
		local cheio = pe.Size
		vive(nil, 4.2, function(t)
			local k = if t < 3.6 then volta(t / 0.45) * 1.7 else 1.7 * (1 - (t - 3.6) / 0.6)
			tamanho(pe, cheio, k)
			poe(pe, CFrame.new(base + Vector3.new(0, pe.Size.Y / 2 - 0.3, 0)) * CFrame.Angles(sin(t * 6) * 0.05 * math.exp(-t), t * 0.25 + 2.4 * math.exp(-t * 5), 0))
			return nil
		end, function()
			pe:Destroy()
		end)
	end
	Fx.puff(base, 9)
	Fx.shapes(base + UP, "folha", Color3.fromRGB(110, 190, 70), 14, Color3.fromRGB(180, 230, 110))
	-- desce pendurado no feijão, que gira feito catavento
	local hum = b.char:FindFirstChildOfClass("Humanoid")
	local semente = daArvore("feijao", 2)
	local cheio = if semente then semente.Size else UP
	local subiu = false
	vive("feijao" .. b.id, d.segundos or 5, function(t)
		if b.eu and not subiu and t > 0.1 and hum then
			subiu = true
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			local v = b.root.AssemblyLinearVelocity
			b.root.AssemblyLinearVelocity = Vector3.new(v.X, 112, v.Z)
		end
		if b.eu and t > 0.3 then
			local v = b.root.AssemblyLinearVelocity
			if v.Y < -15 then
				b.root.AssemblyLinearVelocity = Vector3.new(v.X, -15, v.Z)
			end
		end
		if semente then
			tamanho(semente, cheio, volta((t - 0.25) / 0.3))
			poe(semente, CFrame.new(b.head.Position + Vector3.new(0, 2.6 + sin(t * 5) * 0.15, 0)) * CFrame.Angles(0, t * 11, 0.12))
		end
		return not b.head.Parent or (t > 0.9 and hum ~= nil and hum.FloorMaterial ~= Enum.Material.Air)
	end, function()
		if semente then
			Fx.shapes(semente.Position, "semente", Color3.fromRGB(150, 60, 44), 8)
			semente:Destroy()
		end
	end)
	task.delay(0.15, function()
		fala(b, "SOBE!", Color3.fromRGB(134, 200, 74), 1.2)
	end)
end
EF.cogumelo = function(d: Dados, b: Corpo)
	Fx.puff(d.at, 6)
	Fx.shapes(d.at + UP, "bolha", Color3.fromRGB(255, 120, 90), 10)
	local m = d.model :: Instance?
	if m and m:IsA("BasePart") then
		local cheio, base = m.Size, m.CFrame
		vive(nil, 0.9, function(t)
			local k = volta(t / 0.3)
			local mola = 1 + 0.22 * math.exp(-t * 5) * cos(t * 30)
			m.Size = Vector3.new(cheio.X * k * mola, max(0.1, cheio.Y * k * (2 - mola)), cheio.Z * k * mola)
			m.CFrame = base + Vector3.new(0, (m.Size.Y - cheio.Y) / 2, 0)
			return not m.Parent
		end, function()
			m.Size, m.CFrame = cheio, base
		end)
	end
	Fx.comic(d.at + Vector3.new(0, 6, 0), if b.eu then "PULA EM CIMA!" else "BOING!", Color3.fromRGB(255, 110, 80), 1, 1.4)
end
EF.acai = function(d: Dados, b: Corpo)
	local roxo, claro = Color3.fromRGB(122, 40, 168), Color3.fromRGB(214, 130, 255)
	local pl = Players:GetPlayerFromCharacter(b.char)
	local ems = {}
	for _, n in { "RightHand", "LeftHand" } do
		local h = b.char:FindFirstChild(n)
		if h then
			local e = emissor(h, "bolha", roxo, { Rate = 16, Speed = NumberRange.new(1, 3), Lifetime = NumberRange.new(0.35, 0.7), SpreadAngle = Vector2.new(180, 180), Acceleration = Vector3.new(0, 7, 0), LightEmission = 0.3, Size = NumberSequence.new(0.75, 0.1), Transparency = NumberSequence.new(0.1, 0.6), LockedToPart = false })
			e.Color = ColorSequence.new(claro, roxo)
			table.insert(ems, e)
		end
	end
	fala(b, "PUNHO ROXO ×3", claro)
	vive("acai" .. b.id, d.segundos or 60, function(t)
		return not b.head.Parent or (t > 1 and pl ~= nil and pl:GetAttribute("SocoRoxoN") == 0)
	end, function()
		for _, e in ems do
			e.Enabled = false
			Debris:AddItem(e, 1)
		end
	end)
end
EF.pinhao = function(d: Dados, b: Corpo)
	local p = daArvore("pinhao", 1.3)
	local alvo = d.alvo :: Instance?
	local r = alvo and alvo:FindFirstChild("HumanoidRootPart")
	if not p then
		return
	elseif not r or not r:IsA("BasePart") then
		p:Destroy()
		return
	end
	local ultimo = r.Position
	arremessa(p, b.mao.Position, function()
		if r.Parent then
			ultimo = r.Position
		end
		return ultimo
	end, d.voo or 0.5, 5, function()
		p:Destroy()
		Fx.shapes(ultimo, "semente", Color3.fromRGB(156, 74, 34), 9)
		Fx.comic(ultimo + Vector3.new(0, 3, 0), "TÓC!", Color3.fromRGB(233, 196, 140), 1.2, 1)
		Audio.at("bate_madeira", ultimo, { volume = 0.9, pitch = 1.4 })
	end)
end
EF.lasca = function(d: Dados, b: Corpo)
	if b.eu then
		Mapa.mostraOvos(d.segundos or 40)
		Hud.toast("Os ovos caídos estão no mapinha.", Color3.fromRGB(127, 227, 255))
	end
	-- três lascas rodam na frente do rosto como lente, cada uma numa altura
	for i = 0, 2 do
		local p = daArvore("lasca", 1)
		if p then
			local cheio = p.Size
			vive(nil, 2.2, function(t, u)
				tamanho(p, cheio, volta(t / 0.3) * (if u > 0.85 then (1 - u) / 0.15 else 1))
				local a = t * (3.4 + i * 0.5) + i * 2.09
				poe(p, CFrame.new(b.head.Position + Vector3.new(cos(a) * 2.2, 0.3 + sin(t * 4 + i) * 0.4, sin(a) * 2.2)) * CFrame.Angles(t * 2, a, 0))
				return not b.head.Parent
			end, function()
				p:Destroy()
			end)
		end
	end
	Fx.shapes(b.head.Position, "estrela", Color3.fromRGB(170, 236, 255), 10, Color3.fromRGB(255, 180, 240))
end
EF.sempreviva = function(d: Dados, b: Corpo)
	local p = daArvore("sempreviva", 1.6)
	if not p then
		return
	end
	local esq = b.char:FindFirstChild("LeftHand")
	local mao = if esq and esq:IsA("BasePart") then esq else b.mao
	fala(b, "AMARRADO NA MÃO", Color3.fromRGB(255, 226, 190), 0.8)
	local cheio = p.Size
	vive("sempreviva" .. b.id, d.segundos or 180, function(t)
		tamanho(p, cheio, volta(t / 0.4) * (1 + 0.07 * sin(t * 2.4)))
		poe(p, mao.CFrame * CFrame.new(-0.35, 0.25, 0) * CFrame.Angles(0, t * 0.6, 0.5))
		return not mao.Parent
	end, function()
		p:Destroy()
	end)
end
EF.ipe = function(d: Dados, b: Corpo)
	local deck = if typeof(d.nest) == "number" then Usos.deck(d.nest) else nil
	local at = deck or b.root.Position
	-- chuva de flor de verdade em cima do ninho: 14 flores que caem rodando e voltam para o alto
	for i = 1, 14 do
		local p = daArvore("ipe", 1.1)
		if p then
			local a, r, fase, vel = rng:NextNumber(0, 6.28), 13 * math.sqrt(rng:NextNumber()), rng:NextNumber(), rng:NextNumber(0.2, 0.32)
			local cheio = p.Size
			vive(nil, d.segundos or 60, function(t, u)
				local q = (t * vel + fase) % 1
				tamanho(p, cheio, min(1, q * 6, (1 - q) * 8) * min(1, t * 2, (1 - u) * 30))
				poe(p, CFrame.new(at + Vector3.new(cos(a) * r + sin(t * 1.7 + i) * 1.4, 19 * (1 - q) + 1, sin(a) * r + cos(t * 1.3 + i) * 1.4)) * CFrame.Angles(sin(t * 2 + i) * 0.8, t * 2.2 + i, cos(t * 2.3 + i) * 0.6))
				return nil
			end, function()
				p:Destroy()
			end)
		end
	end
	Fx.comic(at + Vector3.new(0, 10, 0), "FLORIU! ×2", Color3.fromRGB(255, 207, 38), 1.3, 2)
	if b.eu then
		Hud.toast("Seu ninho floresceu: rende o dobro por 1 minuto.", Color3.fromRGB(255, 207, 38))
	end
end
EF.palito = function(_: Dados, b: Corpo)
	Fx.shapes(b.root.Position - UP, "floco", Color3.fromRGB(255, 160, 205), 12, Color3.new(1, 1, 1))
	fala(b, "+8 DE PIQUE", Color3.fromRGB(255, 111, 168))
end
EF.ervilha = function(_: Dados, b: Corpo)
	local de = b.root.Position
	for i = 1, 11 do
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Ball
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material = Enum.Material.SmoothPlastic
		p.Color = Color3.fromRGB(110 + i * 5, 205, 74)
		p.Size = Vector3.one * (0.9 + 0.35 * (i % 3) / 2)
		p.Parent = pasta
		local a = i / 11 * 6.283 + rng:NextNumber(-0.2, 0.2)
		local alcance = rng:NextNumber(11, 17)
		local piso = chao(de).Y
		vive(nil, 1.5, function(_, u)
			-- três quiques, cada um menor
			local q = (u * 3) % 1
			local n = math.floor(u * 3)
			local y = 4 * q * (1 - q) * (4.4 / (n * 1.6 + 1))
			local r = alcance * (1 - (1 - u) ^ 2)
			p.CFrame = CFrame.new(de.X + cos(a) * r, piso + p.Size.Y / 2 + y, de.Z + sin(a) * r)
			p.Transparency = if u > 0.8 then (u - 0.8) / 0.2 else 0
			return nil
		end, function()
			p:Destroy()
		end)
	end
	Fx.puff(de - UP, 5)
	fala(b, "PÁ-PÁ-PÁ-PÁ!", Color3.fromRGB(134, 216, 74), 1.25)
end
EF.cebola = function(_: Dados, b: Corpo)
	local at = b.root.Position
	for i = 0, 3 do
		task.delay(i * 0.13, function()
			Fx.shapes(at + Vector3.new(0, 0.6 * i, 0), "pena", Color3.fromRGB(196, 96, 160), 9, Color3.fromRGB(255, 226, 246))
		end)
	end
	fala(b, "CHORA, POVO!", Color3.fromRGB(196, 96, 160), 1.15)
end
EF.figo = function(d: Dados, b: Corpo)
	local deck = if typeof(d.nest) == "number" then Usos.deck(d.nest) else nil
	local at = deck or b.root.Position
	for i = 1, 3 do
		local p = daArvore("figo", 1.5)
		if p then
			local alvo = at + Vector3.new(cos(i * 2.1) * 4, 1, sin(i * 2.1) * 4)
			task.delay(i * 0.12, function()
				arremessa(p, at + Vector3.new(cos(i * 2.1) * 9, 16, sin(i * 2.1) * 9), function()
					return alvo
				end, 0.6, 2, function()
					p:Destroy()
					Fx.shapes(alvo, "coracao", Color3.fromRGB(255, 120, 110), 7, Color3.fromRGB(255, 190, 90))
				end)
			end)
		end
	end
	if b.eu then
		Hud.toast(`O calor adiantou {d.n or 1} ovo{if (d.n or 1) > 1 then "s" else ""} em 45 segundos.`, Color3.fromRGB(226, 71, 106))
	end
end
EF.caco = function(d: Dados, b: Corpo)
	local deck = if typeof(d.nest) == "number" then Usos.deck(d.nest) else nil
	local at = deck or b.root.Position
	for i = 1, 8 do
		local p = daArvore("caco", 1.7)
		if p then
			local a = i / 8 * 6.283
			local alvo = at + Vector3.new(cos(a) * 15, 2, sin(a) * 15)
			arremessa(p, at + Vector3.new(cos(a) * 4, 14, sin(a) * 4), function()
				return alvo
			end, 0.35 + i * 0.05, 3, function()
				p:Destroy()
				Fx.shapes(alvo, "fumaca", Color3.fromRGB(214, 140, 96), 4)
			end)
		end
	end
	Fx.comic(at + Vector3.new(0, 9, 0), "EMPERROU!", Color3.fromRGB(201, 105, 60), 1.2, 1.5)
end
EF.semente = function(d: Dados, b: Corpo)
	local p = peca("uso_abobora", 5.2)
	if not p then
		return
	end
	local cheio = p.Size
	local hum = b.char:FindFirstChildOfClass("Humanoid")
	local function some(k: number)
		for _, x in b.char:GetDescendants() do
			if x:IsA("BasePart") then
				x.LocalTransparencyModifier = k
			end
		end
	end
	Fx.puff(b.root.Position - UP * 1.5, 6)
	local chave = "semente" .. b.id
	local ultimo, fase = 0, 0
	vive(chave, d.segundos or 14, function(t)
		local v = b.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
		local anda = math.clamp(v.Magnitude / 14, 0, 1)
		fase += (t - ultimo) * (5 + 8 * anda)
		ultimo = t
		-- anda aos pulinhos, amassando quando encosta; parada, finge que é abóbora (e dá uma espiada)
		local h = math.abs(sin(fase)) * anda
		local am = 1 + 0.12 * (1 - h) * anda + 0.3 * math.exp(-t * 6) * cos(t * 24)
		p.Size = Vector3.new(cheio.X * am, cheio.Y * (2 - am), cheio.Z * am)
		local pe = b.root.Position - Vector3.new(0, b.root.Size.Y / 2 + (if hum then hum.HipHeight else 1), 0)
		local espia = if anda < 0.1 and t % 3.4 < 0.9 then sin(t % 3.4 / 0.9 * 6.283) * 0.4 else 0
		poe(p, CFrame.new(pe + Vector3.new(0, p.Size.Y / 2 - 0.15 + h * 1.3, 0)) * b.root.CFrame.Rotation * CFrame.Angles(0, espia, sin(fase) * 0.09 * anda))
		some(1)
		return not b.root.Parent
	end, function()
		some(0)
		Fx.shapes(p.Position, "semente", Color3.fromRGB(255, 226, 170), 14, Color3.fromRGB(240, 138, 36))
		Fx.comic(p.Position + Vector3.new(0, 3, 0), "RACHOU!", Color3.fromRGB(240, 138, 36), 1, 1)
		Audio.at("us_racha", p.Position, { volume = 0.9, vary = 0.06 })
		p:Destroy()
	end)
end
EF.pipoca = function(d: Dados, b: Corpo)
	local at: Vector3 = d.at
	local dur = d.segundos or 25
	for i = 1, 16 do
		local p = daArvore("pipoca", 0.75 + 0.35 * rng:NextNumber())
		if p then
			local a, r = i * 2.4, 0.5 + 0.62 * math.sqrt(i) * 1.1
			local alvo = chao(at + Vector3.new(cos(a) * r, 0, sin(a) * r)) + Vector3.new(0, p.Size.Y * 0.4, 0)
			local cheio, some, atraso = p.Size, dur * (0.45 + 0.52 * i / 16), i * 0.035
			local de = b.mao.Position
			vive(nil, dur, function(t)
				local u = math.clamp((t - atraso) / 0.5, 0, 1)
				local m = de:Lerp(alvo, u) + Vector3.new(0, 16 * u * (1 - u), 0)
				-- vai sumindo de grão em grão, como quem está sendo comida
				tamanho(p, cheio, if t > some then 1 - (t - some) / 0.25 else 1)
				poe(p, CFrame.new(m) * CFrame.Angles(u * 7 + i, i, 0))
				return t > some + 0.25
			end, function()
				p:Destroy()
			end)
		end
	end
	Fx.comic(at + Vector3.new(0, 4, 0), "VEM, GAMBÁ!", Color3.fromRGB(255, 236, 170), 1, 1.4)
end
EF.agulha = function(d: Dados, b: Corpo)
	if not b.eu or typeof(d.alvo) ~= "Vector3" then
		return
	end
	local p = daArvore("agulha", 2.4)
	if not p then
		return
	end
	local de = b.root.Position
	local reto = (d.alvo - de) * Vector3.new(1, 0, 1)
	local dir = if reto.Magnitude > 1 then reto.Unit else b.root.CFrame.LookVector
	local longe = min(reto.Magnitude, 95)
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = Vector3.new(0, 0.16, 0), Vector3.new(0, -0.16, 0)
	a0.Parent, a1.Parent = p, p
	local linha = Instance.new("Trail")
	linha.Attachment0, linha.Attachment1 = a0, a1
	linha.Color = ColorSequence.new(Color3.fromRGB(226, 38, 60))
	linha.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) })
	linha.Lifetime = 5
	linha.FaceCamera = true
	linha.LightInfluence = 0.4
	linha.Parent = p
	Hud.toast(`{d.ovo or "Ovo"}: siga a linha, {math.floor(reto.Magnitude / 3)} passos.`, Color3.fromRGB(226, 38, 60))
	local piso = chao(de).Y
	vive("agulha" .. b.id, 7, function(t)
		local u = min(1, t / 2.6)
		local pos = de + dir * (3 + longe * u)
		piso += (chao(Vector3.new(pos.X, piso + 4, pos.Z)).Y - piso) * 0.2
		-- costura: mergulha na terra e sai, ponto por ponto
		local ponto = u * longe / 9 * math.pi
		local y = piso + 1.1 + 2 * sin(ponto)
		if u < 1 then
			p.CFrame = CFrame.lookAt(Vector3.new(pos.X, y, pos.Z), Vector3.new(pos.X, y + cos(ponto) * 1.4, pos.Z) + dir * 2) * CFrame.Angles(math.pi / 2, 0, 0)
		else
			p.Transparency = 1
		end
		return nil
	end, function()
		p:Destroy()
	end)
end

------------------------------------------------------------------ onde fica o ninho
function Usos.deck(i: number): Vector3?
	for _, n in State.nests() do
		if n:GetAttribute("NestIndex") == i then
			return n:GetPivot().Position
		end
	end
	return nil
end

------------------------------------------------------------------ avisos do servidor
local function naMao(b: Corpo, id: string)
	local p = daArvore(id, 1.25)
	if p then
		vive(nil, 0.5, function(t, u)
			poe(p, b.mao.CFrame * CFrame.new(0, -0.5, -0.35) * CFrame.Angles(-0.4, 0, 0))
			p.LocalTransparencyModifier = if u > 0.75 then (u - 0.75) * 4 else 0
			return not b.mao.Parent or t > 0.5
		end, function()
			p:Destroy()
		end)
	end
end

local function onUso(d: { [string]: any })
	local id = d.kind
	local u = if typeof(id) == "string" then Lista.get(id) else nil
	if not u then
		return
	end
	local b = corpoDe(d.userId)
	if not b then
		return
	end
	if b.eu then
		local t = os.clock()
		Usos.pronto[u.id] = t + u.espera
		if u.segundos and u.segundos >= 10 then
			Usos.ativo[u.id] = { de = t, ate = t + u.segundos }
		end
		if Usos.mudou then
			Usos.mudou()
		end
	end
	local cam = Workspace.CurrentCamera
	if not b.eu and cam and (cam.CFrame.Position - b.root.Position).Magnitude > 160 then
		return
	end
	Animate.gesto(b.char, GESTO[u.id] or "ergue")
	Audio.at("us_" .. u.id, b.head.Position, { volume = if b.eu then 0.9 else 0.7, vary = 0.04 }, 90)
	naMao(b, u.id)
	EF[u.id](d, b)
end

local function onFim(d: { [string]: any })
	if d.kind == "banana" then
		local chave = `casca{d.casca}`
		if d.escorrega and typeof(d.at) == "Vector3" then
			local p = peca("uso_casca", 2.7)
			local at: Vector3 = d.at
			acaba(chave)
			if p then
				arremessa(p, at, function()
					return at + Vector3.new(5, 0, 3)
				end, 0.8, 8)
			end
			Audio.at("us_escorrega", at, { volume = 1, vary = 0.05 }, 100)
			Fx.comic(at + Vector3.new(0, 5, 0), "ESCORREGOU!", Color3.fromRGB(255, 210, 60), 1.3, 1.3)
		else
			acaba(chave)
		end
	elseif d.kind == "semente" then
		acaba(`semente{d.userId}`)
		if d.userId == (Players.LocalPlayer and Players.LocalPlayer.UserId) then
			Usos.ativo.semente = nil
		end
	elseif d.kind == "sempreviva" then
		local b = corpoDe(d.userId)
		acaba(`sempreviva{d.userId}`)
		if b then
			Fx.shapes(b.root.Position, "pena", Color3.fromRGB(255, 226, 190), 12, Color3.fromRGB(217, 130, 44))
			fala(b, "NÃO SOLTA!", Color3.fromRGB(255, 200, 130), 1.2)
			if b.eu then
				Usos.ativo.sempreviva = nil
			end
		end
	elseif d.kind == "abacaxi" then
		local b = corpoDe(d.userId)
		if b then
			Fx.shapes(b.head.Position + UP, "raio", Color3.fromRGB(255, 220, 90), 12, Color3.fromRGB(110, 190, 70))
			fala(b, "ESPETOU!", Color3.fromRGB(242, 169, 44), 1.35)
			Audio.at("us_espeta", b.head.Position, { volume = 1, vary = 0.05 }, 100)
			if b.eu and d.resta == 0 then
				Usos.ativo.abacaxi = nil
			end
		end
	end
	if Usos.mudou then
		Usos.mudou()
	end
end

local function passo()
	local t = os.clock()
	for k, v in vivos do
		local vivido = t - v.t0
		if t >= v.ate or (v.f and v.f(vivido, min(1, vivido / max(v.ate - v.t0, 0.01)))) then
			if vivos[k] == v then
				acaba(k)
			end
		end
	end
end

function Usos.init()
	pasta = Instance.new("Folder")
	pasta.Name = "Usos"
	pasta.Parent = Workspace
	Fx.on("uso", onUso)
	Fx.on("usoFim", onFim)
	Fx.also("punch", function(d)
		if d.roxo and typeof(d.at) == "Vector3" then
			Fx.shapes(d.at + UP, "bolha", Color3.fromRGB(122, 40, 168), 16, Color3.fromRGB(214, 130, 255))
			Fx.comic(d.at + Vector3.new(0, 5, 0), "ROXO!", Color3.fromRGB(190, 100, 240), 1.2, 1)
			Audio.at("us_acai", d.at, { volume = 0.8, pitch = 1.25 }, 100)
			local eu = Players.LocalPlayer
			if eu and d.userId == eu.UserId and eu:GetAttribute("SocoRoxoN") == 0 then
				Usos.ativo.acai = nil
			end
		end
	end)
end

function Usos.start()
	RunService.PreRender:Connect(passo)
end

Usos._uso = onUso
Usos._fim = onFim
Usos._passo = passo
Usos._vivos = vivos
Usos._EF = EF

return Usos

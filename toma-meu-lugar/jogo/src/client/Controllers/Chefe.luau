--!strict
-- O Bicho-Papelão em cena: monta o corpo de caixas, anda de quina em quina (como quem empurra geladeira), pisa, joga,
-- embaralha as três caixas e desmonta. Tudo sai da mesma conta do servidor (shared/Papelao): aqui só se desenha.
-- Os avisos de golpe são de fita adesiva, colada no chão no tempo exato: fechou a fita, veio a pancada.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Papelao = require(ReplicatedStorage.Shared.Papelao)
local Lib = script.Parent.Parent.Lib
local Balao = require(Lib.Balao)
local Shake = require(Lib.Shake)
local Ui = require(Lib.Ui)
local Audio = require(script.Parent.Audio)
local Combat = require(script.Parent.Combat)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Mapa = require(script.Parent.Mapa)
local State = require(script.Parent.State)

local Chefe = {}

local C = Config.Colors
local V, A, T = Vector3.new, CFrame.Angles, CFrame.new
local sin, cos, pi, abs, min, max, clamp = math.sin, math.cos, math.pi, math.abs, math.min, math.max, math.clamp
local sm = Papelao.sm
local K = Papelao.K
local KC = 6.6 -- tamanho das caixas de se esconder
local KJ = 3 -- tamanho das caixas que ele joga
local FITA = Color3.fromRGB(255, 222, 130)
local FITA_JA = Color3.fromRGB(236, 74, 52)
local PARDO = Color3.fromRGB(201, 152, 92)

type Peca = { p: BasePart, centro: Vector3, rot: CFrame, size: Vector3 }
type Pose = { [string]: CFrame }
type Voa = { p: Peca, de: Vector3, t0: number, id: number, som: boolean }

local PECAS: { [string]: string } = { corpo = "papcorpo", cabeca = "papcabeca", bracoE = "papbracoe", bracoD = "papbracod", pernaE = "papperna", pernaD = "papperna", capa = "papcapa" }
local ORDEM = { "pernaE", "pernaD", "corpo", "bracoE", "bracoD", "cabeca", "capa" }

local pasta: Folder? = nil
local corpo: { [string]: Peca } = {}
local traca: Peca? = nil
local copos: { Peca } = {}
local jogadas: { [number]: { p: Peca, x: number, z: number, cai: number, solta: number, some: number?, bateu: boolean } } = {}
local voltando: { Voa } = {}
local colisor: Part? = nil
local colCopos: { Part } = {}
local estado: Papelao.Estado = { f = "dorme", t0 = 0, t1 = 0, n = -1, a = { Papelao.CASA.X, Papelao.CASA.Z, 0 }, b = { Papelao.CASA.X, Papelao.CASA.Z, 0 } }
local anel: { Part } = {}
local xis: { { a: Part, b: Part } } = {}
local placa: BillboardGui? = nil
local rolo: Frame? = nil
local levou = -9 -- quando levou o último soco (treme)
local marcos: { [string]: boolean } = {}
local abertas: { [number]: number } = {} -- caixa → hora em que abriu
local SOME = T(0, -900, 0)

local function agora(): number
	return Workspace:GetServerTimeNow()
end

------------------------------------------------------------------ peças
local function peca(key: string, k: number): Peca?
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild("ilha_" .. key)
	if not src or not src:IsA("BasePart") then
		return nil
	end
	local p = src:Clone()
	local c = src:GetAttribute("Center")
	p.Name = key
	p.Size = src.Size * k
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.CFrame = SOME
	p.Parent = pasta
	return { p = p, centro = if typeof(c) == "Vector3" then c * k else Vector3.zero, rot = src.CFrame.Rotation, size = p.Size }
end

local function por(q: Peca, cf: CFrame, s: number?)
	local k = s or 1
	q.p.CFrame = cf * CFrame.new(q.centro * k) * q.rot
	local tam = q.size * max(0.02, k)
	if (tam - q.p.Size).Magnitude > 0.01 then
		q.p.Size = tam
	end
end

local function bloco(nome: string, size: Vector3): Part
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = size
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Transparency = 1
	p.CFrame = SOME
	p.Parent = pasta
	return p
end

local function tira(comp: number): Part
	local p = bloco("Fita", V(1, 0.1, comp))
	p.Material = Enum.Material.Neon -- a briga é de noite: o aviso tem que aparecer
	p.Color = FITA
	p.Transparency = 0
	return p
end

------------------------------------------------------------------ poses (medidas do escultor; K aumenta na hora de pôr)
local function t3(x: number, y: number, z: number): CFrame
	return T(x * K, y * K, z * K)
end

type Jeito = { y: number, rx: number, ry: number, rz: number, cx: number, cy: number, cz: number, ex: number, ez: number, dx: number, dz: number, pe: number, pd: number, capa: number }
local function jeito(): Jeito
	return { y = 0, rx = 0, ry = 0, rz = 0, cx = 0, cy = 0, cz = 0, ex = 0, ez = 0.1, dx = 0, dz = 0.1, pe = 0, pd = 0, capa = 0.12 }
end

local function emPe(j: Jeito): Pose
	local c = t3(0, 1 + j.y, 0) * A(j.rx, j.ry, j.rz)
	return {
		corpo = c,
		cabeca = c * t3(0, 2.12, 0) * A(j.cx, j.cy, j.cz),
		bracoE = c * t3(1.5, 1.86, 0) * A(j.ex, 0, j.ez),
		bracoD = c * t3(-1.5, 1.86, 0) * A(j.dx, 0, -j.dz),
		capa = c * t3(0, 2.06, 0.98) * A(-j.capa, 0, 0),
		pernaE = t3(0.62 + j.pe * 0.3, 1.07 + j.pe, -j.pe * 1.5) * A(j.pe * 0.5, j.ry * 0.5, 0),
		pernaD = t3(-0.62 - j.pd * 0.3, 1.07 + j.pd, -j.pd * 1.5) * A(j.pd * 0.5, j.ry * 0.5, 0),
	}
end

-- a pilha de dia: a cabeça de cara para a parede, os braços encostados. Às vezes ela mexe sozinha
local function sono(t: number): Pose
	local m = t % 11
	local mexe = if m < 0.7 then sin(m / 0.7 * pi * 6) * 0.05 * (1 - m / 0.7) else 0
	local resp = 0.012 * sin(t * 1.4)
	return {
		corpo = t3(0, 0.02 + resp, 0) * A(0, 0.25, 0),
		cabeca = t3(0.1, 2.24 + resp * 2, 0.05) * A(0, pi - 0.5 + mexe, mexe),
		bracoE = t3(2.25, 0.47, 1.1) * A(pi / 2, 0.3, 0),
		bracoD = t3(-1.9, 2.0, -0.35) * A(0.12, 0.5, 0.12),
		pernaE = t3(1.95, 1.07, -0.7) * A(0, 0.6, 0),
		pernaD = t3(2.05, 2.24, -0.66) * A(0, -0.4, 0.0),
		capa = t3(0.1, 2.12, 1.02) * A(-0.7, 0.25, 0),
	}
end

local QUANDO: { [string]: { number } } = { pernaE = { 0.1, 0.8 }, pernaD = { 0.35, 1.05 }, corpo = { 0.8, 1.6 }, capa = { 0.85, 1.65 }, bracoE = { 1.7, 2.3 }, bracoD = { 2, 2.6 }, cabeca = { 2.5, 3.2 } }

-- a pose de cada jogada em cada instante. Devolve também o tamanho (encolhe para entrar na caixa)
function Chefe.pose(e: Papelao.Estado, t: number): (Pose, number)
	local s = t - e.t0
	local dur = max(0.01, e.t1 - e.t0)
	local j = jeito()
	local f = e.f
	-- respiração de caixa velha: sobe pouco, a tampa da cabeça atrasa
	j.y = 0.03 * sin(t * 2.6)
	j.cx = 0.05 * sin(t * 2.6 - 0.7)
	j.cz = 0.05 * sin(t * 1.1)
	j.ex, j.dx = 0.1 * sin(t * 2.6 - 0.5), 0.1 * sin(t * 2.6 - 0.9)
	j.capa = 0.12 + 0.05 * sin(t * 1.9)
	if f == "dorme" then
		return sono(t), 1
	elseif f == "monta" then
		local a, b = sono(t), nil :: Pose?
		if s > 3.2 then -- urro: abre os braços e a cabeça treme
			local u = sm((s - 3.2) / 0.25) * (1 - sm((s - 4.1) / 0.3))
			j.ez, j.dz, j.rx, j.cx = 0.1 + 1.5 * u, 0.1 + 1.5 * u, 0.14 * u, 0.35 * u
			j.cz = 0.09 * sin(s * 46) * u
		end
		b = emPe(j)
		local out: Pose = {}
		for nome, q in QUANDO do
			local u = clamp((s - q[1]) / (q[2] - q[1]), 0, 1)
			local w = sm(u)
			local cf = a[nome]:Lerp((b :: Pose)[nome], w)
			local alto = sin(u * pi) * (if nome == "cabeca" then 6 else 3.4)
			-- encaixa com tranco: passa um tico do lugar e volta
			local tranco = if u >= 1 then -0.5 * math.exp(-(s - q[2]) * 9) * cos((s - q[2]) * 26) else 0
			out[nome] = T(0, alto + tranco, 0) * cf * A(0, (1 - w) * 0 + sin(u * pi) * 1.6, 0)
		end
		return out, 1
	elseif f == "anda" then
		-- de quina em quina: gira num canto, tomba, gira no outro
		local passos = 4
		local u = clamp(s / dur, 0, 1) * passos
		local lado = if u % 2 < 1 then 1 else -1
		local v = sin((u % 1) * pi)
		if s < dur then
			j.ry += lado * 0.34 * v
			j.rz = -lado * 0.13 * v
			j.y += 0.12 * v
			j.pe = if lado > 0 then 0.16 * v else 0
			j.pd = if lado < 0 then 0.16 * v else 0
			j.ex, j.dx = -0.5 * lado * v, 0.5 * lado * v
			j.cz = lado * 0.12 * v
			j.capa = 0.2 + 0.12 * v
		end
	elseif f == "pisao" then
		local b = Papelao.PISAO.bate
		if s < b then
			local u = sm(s / (b * 0.62))
			local cai = sm((s - b * 0.86) / (b * 0.14))
			j.pe = 0.62 * u * (1 - cai)
			j.rx = 0.2 * u - 0.34 * cai
			j.rz = -0.12 * u * (1 - cai)
			j.y += 0.16 * u * (1 - cai)
			j.ex, j.dx = 2.5 * u * (1 - cai), 2.5 * u * (1 - cai)
			j.ez, j.dz = 0.1 + 0.4 * u, 0.1 + 0.4 * u
			j.cx = 0.25 * u - 0.5 * cai
		else
			local r = s - b
			local m = math.exp(-r * 5)
			j.y += -0.22 * m * cos(r * 24)
			j.rx = -0.16 * (1 - sm((r - 0.7) / 0.5))
			j.cx = -0.3 * (1 - sm((r - 0.7) / 0.5)) + 0.12 * m * sin(r * 40)
			j.ez, j.dz = 0.1 + 0.6 * m, 0.1 + 0.6 * m
			j.capa = 0.12 + 0.9 * m
		end
	elseif f == "joga" then
		local n = if e.m then #e.m else 1
		local solta = Papelao.JOGA.solta
		if s < solta then
			local u = sm(s / solta)
			j.ex, j.rx, j.ry = -1.1 * u, 0.1 * u, -0.45 * u -- braço para trás, corpo torce
			j.ez = 0.1 + 0.5 * u
			j.cy = 0.4 * u
		else
			local k = (s - solta) / Papelao.JOGA.entre
			local fimJ = solta + n * Papelao.JOGA.entre
			local u = clamp((s - fimJ) / 0.5, 0, 1)
			local g = sin(min(k % 1, 1) * pi)
			if s < fimJ then
				local esq = math.floor(k) % 2 == 0
				local resto = 1 - sm(k * 3) -- o braço que estava atrás vem junto, sem pular
				j.ex = (if esq then 2.7 * g else -0.4 * g) - 1.1 * resto
				j.dx = if esq then -0.4 * g else 2.7 * g
				j.ry = (if esq then 0.35 else -0.35) * g - 0.45 * resto
				j.rx = -0.14 * g
			else
				j.rx = -0.08 * (1 - u)
			end
		end
	elseif f == "esconde" then
		-- agacha, pula e some dentro da caixa que cai por cima
		local u = clamp(s / 0.75, 0, 1)
		j.y = -0.25 * sin(min(1, u * 3) * pi) + 0.9 * max(0, sin((u - 0.33) / 0.67 * pi))
		j.ex, j.dx = 2.9 * u, 2.9 * u
		return emPe(j), clamp(1 - (s - 0.35) / 0.4, 0, 1)
	elseif f == "embaralha" or f == "escolhe" then
		return emPe(j), 0
	elseif f == "tonto" then
		local u = sm(s / 0.35)
		local w = 1 - sm((s - dur + 0.6) / 0.6)
		j.rz = 0.16 * sin(s * 3.1) * w
		j.rx = 0.12 * cos(s * 3.1) * w
		j.cy = s * 5.2 * (if w > 0.99 then 1 else 0) -- a cabeça roda como pião
		j.cz = 0.2 * sin(s * 6) * w
		j.ez, j.dz = 0.1 + 0.9 * w + 0.2 * sin(s * 5), 0.1 + 0.9 * w - 0.2 * sin(s * 5)
		return emPe(j), u
	elseif f == "ri" then
		local g = abs(sin(s * 11))
		j.y += 0.14 * g
		j.cx = 0.35
		j.ez, j.dz = -0.35, -0.35
		j.ex, j.dx = 0.7, 0.7
		return emPe(j), sm(s / 0.3)
	elseif f == "desmonta" then
		-- treme inteiro, trava, e cada peça salta para um lado
		local tr = min(1, s / 1.2)
		j.rz = 0.07 * sin(s * 52) * tr
		j.cy = 0.3 * sin(s * 47) * tr
		local p = emPe(j)
		if s < 1.5 then
			return p, 1
		end
		local r = s - 1.5
		local out: Pose = {}
		for i, nome in ORDEM do
			local a = i * 2.399
			local q = p[nome]
			local alto = q.Position.Y
			local voo = 0.75 + 0.09 * i
			local x = min(1, r / voo)
			local y = alto + 9 * x - (alto + 9 - 1.4 - (i % 3) * 0.5) * x * x
			local quica = if r > voo then 1.1 * abs(sin((r - voo) * 9)) * math.exp(-(r - voo) * 5) else 0
			local d = (5 + (i % 3) * 2.2) * x
			out[nome] = T(q.Position.X + cos(a) * d, y + quica, q.Position.Z + sin(a) * d) * A(x * (2 + i % 2) * pi / 2, x * i, x * pi / 2 * (i % 3)) * q.Rotation
		end
		return out, 1
	elseif f == "foge" then
		-- amanheceu: se dobra em caixa e vai embora aos pulinhos
		local u = clamp(s / dur, 0, 1)
		j.y = 0.7 * abs(sin(s * 6)) - 0.3
		j.pe, j.pd = 0.3, 0.3
		j.ex, j.dx = 2.6, 2.6
		return emPe(j), 1 - sm((u - 0.6) / 0.4)
	elseif f == "espera" then
		-- chama com a mão: "vem, vem"
		j.dx = 1.3 + 0.35 * sin(s * 8)
		j.dz = 0.35
		j.cy = 0.18 * sin(s * 2.2)
	end
	return emPe(j), 1
end

------------------------------------------------------------------ cena
local function uma(nome: string, f: () -> ())
	local k = `{estado.n}_{nome}`
	if not marcos[k] then
		marcos[k] = true
		f()
	end
end

local function escondeFitas()
	for _, p in anel do
		p.CFrame = SOME
	end
	for _, x in xis do
		x.a.CFrame, x.b.CFrame = SOME, SOME
	end
end

-- círculo de fita do pisão: as tiras vão colando uma a uma; quando fecha, bate
local function fitaPisao(pos: Vector3, s: number)
	local n = #anel
	local u = s / Papelao.PISAO.bate
	for i, p in anel do
		if u >= 1.12 or u * 1.08 < (i - 1) / n then
			p.CFrame = SOME
			continue
		end
		local a = i / n * 2 * pi
		local entra = clamp((u * 1.08 - (i - 1) / n) * 14, 0, 1)
		p.Color = if u > 0.86 then FITA_JA else FITA
		p.CFrame = T(pos + V(cos(a), 0, sin(a)) * Papelao.PISAO.raio + V(0, 0.12 + (1 - entra) * 1.6, 0)) * A(0, -a, 0)
	end
end

-- X de fita onde a caixa vai cair
local function fitaX(i: number, q: Papelao.Marca, falta: number)
	local x = xis[i]
	if not x then
		return
	end
	if falta <= -0.05 then
		x.a.CFrame, x.b.CFrame = SOME, SOME
		return
	end
	local at = V(q.x, Papelao.CENTRO.Y + 0.13, q.z)
	local g = if falta < 0.4 then 1 + 0.1 * sin(falta * 60) else 1
	for k, p in { x.a, x.b } do
		p.Size = V(1.3 * g, 0.1, 7.4 * g)
		p.Color = if falta < 0.45 then FITA_JA else FITA
		p.CFrame = T(at + V(0, k * 0.02, 0)) * A(0, pi / 4 * (if k == 1 then 1 else -1) + i * 0.4, 0)
	end
end

local FALAS = {
	perdeu = { "Tá bom, tá bom! Eu devolvo as caixas. Amanhã tem mais mudança.", "Ai! Era só uma brincadeira de papelão…", "Vocês sabem quanto tempo leva pra colar isso tudo de novo?!" },
	foge = { "Amanheceu! Papelão no sereno empena. Fui!" },
}

local function fala(qual: string)
	local tr = traca
	if tr then
		local l = (FALAS :: any)[qual]
		Balao.fala(tr.p, l[estado.n % #l + 1], { nome = "Traça Mudinha", cor = Color3.fromRGB(122, 112, 176), voz = "clique", tom = 1.5, alto = 3.4 })
	end
end

local function sons(e: Papelao.Estado, s: number, pos: Vector3)
	if e.f == "monta" then
		for nome, q in QUANDO do
			if s > q[2] then
				uma(nome, function()
					Audio.at(if nome == "cabeca" then "larga" else "bate_madeira", pos, { volume = 0.9, pitch = 0.8 + 0.1 * #nome / 4 }, 130)
					Fx.puff(pos + V(0, 2, 0), 4)
				end)
			end
		end
		if s > 3.25 then
			uma("urro", function()
				Audio.at("chefe_ruge", pos, { volume = 1 }, 260)
				Fx.comic(pos + V(0, 17, 0), "ENTREGA PRA VOCÊ!", C.Gold, 1.3, 1.6)
				local _, _, eu = State.character()
				if eu and (eu.Position - pos).Magnitude < 60 then
					Shake.add(0.5)
				end
			end)
		end
	elseif e.f == "anda" then
		for i = 1, 4 do
			if s > (e.t1 - e.t0) * i / 4 then
				uma("passo" .. i, function()
					Audio.at("bate_madeira", pos, { volume = 0.7, pitch = 0.62 + 0.06 * (i % 2) }, 110)
					Fx.puff(pos + V(if i % 2 == 0 then 3 else -3, 0.4, 0), 3)
				end)
			end
		end
	elseif e.f == "pisao" and s > Papelao.PISAO.bate then
		uma("pisa", function()
			Audio.at("chefe_pisa", pos, { volume = 1 }, 170)
			Fx.puff(pos + V(0, 0.4, 0), 14)
			Fx.shapes(pos + V(0, 1, 0), "estrela", PARDO, 12, C.Cream)
			local _, _, eu = State.character()
			if eu then
				Shake.add(0.7 * clamp(1 - (eu.Position - pos).Magnitude / 60, 0, 1))
			end
		end)
	elseif e.f == "embaralha" then
		local passo = e.passo or 0.5
		for i = 1, #(e.tr or {}) do
			if s > (i - 1) * passo then
				uma("troca" .. i, function()
					Audio.at("golpe", pos, { volume = 0.8, pitch = 0.75 + 0.05 * i }, 110)
				end)
			end
		end
	elseif e.f == "ri" then
		uma("ri", function()
			Audio.at("gamba_ri", pos, { volume = 1, pitch = 0.6 }, 130)
			Fx.comic(pos + V(0, 15, 0), "ERROU!", C.Tomato, 1.2)
		end)
	elseif e.f == "desmonta" and s > 1.5 then
		uma("cai", function()
			Audio.at("chefe_pisa", pos, { volume = 0.9, pitch = 1.3 }, 170)
			Audio.at("cai", pos, { volume = 1 }, 170)
			Fx.puff(pos + V(0, 4, 0), 20)
			Fx.shapes(pos + V(0, 7, 0), "quadrado", PARDO, 22, C.Cream)
		end)
		if s > 2.8 then
			uma("fala", function()
				fala("perdeu")
			end)
		end
	elseif e.f == "foge" then
		uma("tchau", function()
			Fx.comic(pos + V(0, 15, 0), "MUDEI!", C.Sky, 1.2)
			Audio.at("gamba_ri", pos, { volume = 0.9, pitch = 0.7 }, 130)
		end)
	end
end

local function limpaJogadas()
	for id, q in jogadas do
		q.p.p:Destroy()
		jogadas[id] = nil
	end
end

-- a barra de vida é um rolo de fita: cada soco descola um pedaço
local function montaPlaca(em: BasePart)
	local bb: BillboardGui = Ui.new("BillboardGui", { Name = "FitaDaVida", Adornee = em, Size = UDim2.fromOffset(208, 52), StudsOffsetWorldSpace = V(0, 11.5, 0), LightInfluence = 0, AlwaysOnTop = true, MaxDistance = 95, Enabled = false, Parent = em })
	Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Arte.ch_vida, ImageRectSize = Vector2.new(832, 208), ZIndex = 1, Parent = bb })
	local corta: Frame = Ui.new("Frame", { Position = UDim2.fromScale(0.217, 0.51), Size = UDim2.fromScale(0.745, 0.32), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2, Parent = bb })
	Ui.new("ImageLabel", { Size = UDim2.new(0, 155, 1, 0), BackgroundTransparency = 1, Image = Arte.ch_vida, ImageRectOffset = Vector2.new(180, 212), ImageRectSize = Vector2.new(620, 66), ZIndex = 2, Parent = corta })
	placa, rolo = bb, corta
end

-- olhos e boca acendem quando ele acorda; o abajur do caminhão acende com a noite
local olhos: PointLight? = nil
local abajur: PointLight? = nil
local function luzes(dt: number)
	local o, a = olhos, abajur
	if o then
		o.Brightness += ((if estado.f == "dorme" then 0 else 2.2) - o.Brightness) * min(1, dt * 3)
	end
	if not a or not a.Parent then
		local l = Workspace:FindFirstChild("Ilhas") and (Workspace :: any).Ilhas:FindFirstChild("Largo")
		local p = l and l:FindFirstChild("Abajur")
		abajur = if p then p:FindFirstChildOfClass("PointLight") else nil
	else
		a.Brightness += ((if Ceu.dark(Ceu.now()) > 0.4 then 1.5 else 0) - a.Brightness) * min(1, dt * 2)
	end
end

local vista = 1
local function vidaNaPlaca(dt: number)
	local dados = Workspace:FindFirstChild("Chefe")
	local r, bb = rolo, placa
	if not dados or not r or not bb then
		return
	end
	bb.Enabled = dados:GetAttribute("Lutando") == true and estado.f ~= "embaralha" and estado.f ~= "escolhe" and estado.f ~= "esconde"
	local v, m = dados:GetAttribute("Vida"), dados:GetAttribute("VidaMax")
	if typeof(v) == "number" and typeof(m) == "number" then
		vista += (v / max(1, m) - vista) * min(1, dt * 9)
		r.Size = UDim2.fromScale(0.745 * clamp(vista, 0, 1), 0.32)
	end
end

------------------------------------------------------------------ quadro
function Chefe.desenha(t: number, dt: number)
	local e = estado
	local s = t - e.t0
	local pos, giro = Papelao.onde(e, t)
	local base = T(pos) * A(0, giro, 0)
	local pose, tam = Chefe.pose(e, t)
	local treme = max(0, 1 - (os.clock() - levou) / 0.22)
	if treme > 0 then
		base *= T(sin(os.clock() * 90) * 0.35 * treme, 0, 0) * A(0, 0, sin(os.clock() * 70) * 0.05 * treme)
	end
	for nome, q in corpo do
		local cf = pose[nome]
		if tam < 0.03 or not cf then
			q.p.CFrame = SOME
		else
			por(q, base * (CFrame.new(cf.Position * tam) * cf.Rotation), tam)
			if e.f == "desmonta" or e.f == "monta" or e.f == "dorme" then
				-- peça caída encosta no chão, não entra nele
				local x, m = q.p.CFrame, q.p.Size / 2
				local baixo = x.Y - abs(x.RightVector.Y) * m.X - abs(x.UpVector.Y) * m.Y - abs(x.LookVector.Y) * m.Z
				if baixo < pos.Y then
					q.p.CFrame = x + V(0, pos.Y - baixo, 0)
				end
			end
		end
	end
	-- fitas de aviso
	if e.f == "pisao" then
		fitaPisao(pos, s)
	elseif e.f == "joga" and e.m then
		for i, m in e.m do
			fitaX(i, m, Papelao.queda(e, i) - t)
		end
	end
	-- caixas no ar e no chão
	for id, q in jogadas do
		local chao = V(q.x, Papelao.CENTRO.Y + 0.52 * KJ, q.z)
		if q.some and t > q.some then
			q.p.p:Destroy()
			jogadas[id] = nil
		elseif t < q.solta then
			q.p.p.CFrame = SOME
		elseif t < q.cai then
			local u = (t - q.solta) / (q.cai - q.solta)
			local de = base * V(3, 9, -3)
			por(q.p, T(de:Lerp(chao, u) + V(0, 13 * 4 * u * (1 - u), 0)) * A(u * 9, u * 5, 0))
		else
			if not q.bateu then
				q.bateu = true
				Audio.at("bate_madeira", chao, { volume = 1, pitch = 0.7 }, 120)
				Fx.puff(chao, 7)
			end
			local r = t - q.cai
			local fim = q.cai + Papelao.CAIXA_VIVE - t
			local pisca = if fim < 1.5 then sin(fim * 20) * 0.06 else 0
			por(q.p, T(chao + V(0, 1.2 * abs(sin(r * 9)) * math.exp(-r * 5), 0)) * A(0, id * 1.3, pisca), clamp(fim / 0.3, 0.02, 1))
		end
	end
	for i = #voltando, 1, -1 do
		local w = voltando[i]
		local u = (t - w.t0) / Papelao.CAIXA_VOLTA
		if u >= 1 then
			w.p.p:Destroy()
			table.remove(voltando, i)
			levou = os.clock()
			local at = pos + V(0, 7, 0)
			Audio.at("socoforte", at, { volume = 1, pitch = 0.9 }, 150)
			Fx.comic(at + V(0, 6, 0), "DEVOLVIDO!", C.Turquoise, 1.2)
			Fx.shapes(at, "quadrado", PARDO, 14, FITA)
		else
			por(w.p, T(w.de:Lerp(pos + V(0, 7, 0), u) + V(0, 5 * sin(u * pi), 0)) * A(u * 14, 0, u * 6))
		end
	end
	-- os três copos
	local mostra = e.f == "esconde" or e.f == "embaralha" or e.f == "escolhe"
	for i, q in copos do
		local col = colCopos[i]
		if not mostra then
			q.p.CFrame = SOME
			col.CanCollide = false
			continue
		end
		local at = Papelao.copo(e, i, t)
		local cai = if e.f == "esconde" then clamp((s - 0.3 - 0.12 * abs(i - 2)) / 0.4, 0, 1) else 1
		local ab = abertas[i]
		local rebola = if e.f == "escolhe" and i == 2 and s % 2.6 < 0.4 then 0.05 * sin(s * 50) else 0 -- quem presta atenção vê a certa tremer
		if ab then
			local u = os.clock() - ab
			por(q, T(at + V(0, 0.52 * KC + 14 * u - 16 * u * u, 0)) * A(u * 6, u * 3, 0), clamp(1.2 - u, 0.02, 1))
			col.CanCollide = false
		else
			por(q, T(at + V(0, 0.52 * KC + (1 - cai * cai) * 26, 0)) * A(0, e.b[3], rebola))
			col.CFrame = T(at + V(0, 3.4, 0)) * A(0, e.b[3], 0)
			col.CanCollide = cai >= 1
			if cai >= 1 and e.f == "esconde" then
				uma("copo" .. i, function()
					Audio.at("bate_madeira", at, { volume = 1, pitch = 0.55 }, 130)
					Fx.puff(at, 7)
				end)
			end
		end
	end
	-- corpo sólido, só enquanto está de pé. Se passou por cima de alguém, não prende: espera a pessoa sair
	local c = colisor
	if c then
		local solido = tam > 0.9 and e.f ~= "desmonta" and e.f ~= "monta"
		c.CFrame = if solido then base * T(0, 5, 0) else SOME
		local _, _, eu = State.character()
		local dentro = eu ~= nil and ((eu.Position - pos) * V(1, 0, 1)).Magnitude < 3.6
		c.CanCollide = solido and not dentro
	end
	-- a traça que dirigia tudo
	local tr = traca
	if tr then
		if (e.f == "desmonta" and s > 1.7) or e.f == "foge" and s > 2.6 then
			local r = if e.f == "foge" then s - 2.6 else s - 1.7
			local some = clamp(((e.t1 - e.t0) - s) / 0.7, 0, 1)
			local sobe = 2 + 3 * sm(r / 0.7) + 0.5 * sin(t * 3) + (1 - some) * 9
			local cam = Workspace.CurrentCamera
			local olha = if cam then Papelao.mira(pos, cam.CFrame.Position) else 0
			por(tr, T(pos + V(1.2 * sin(t * 1.7), sobe, 0)) * A(0.1 * sin(t * 3), olha, 0.12 * sin(t * 14)), 1.9 * max(0.02, min(sm(r / 0.4), some)) / 1.9)
		else
			tr.p.CFrame = SOME
		end
	end
	sons(e, s, pos)
end

-- em quem o soco pega: o Combat pergunta aqui antes de virar o corpo
function Chefe.alvos(): { BasePart }
	local out: { BasePart } = {}
	local c = colisor
	if not c or not pasta then
		return out
	end
	local d = Workspace:FindFirstChild("Chefe")
	if not d or d:GetAttribute("Lutando") ~= true then
		return out
	end
	if estado.f == "escolhe" then
		for i, p in colCopos do
			if not abertas[i] then
				table.insert(out, p)
			end
		end
		return out
	end
	local t = agora()
	for _, q in jogadas do
		if t > q.cai and not q.some then
			table.insert(out, q.p.p)
		end
	end
	if estado.f ~= "esconde" and estado.f ~= "embaralha" and estado.f ~= "monta" and estado.f ~= "desmonta" then
		table.insert(out, c)
	end
	return out
end

-- soco em gente descansa enquanto a briga com ele dura (dentro do largo)
function Chefe.tregua(a: Vector3, b: Vector3): boolean
	local d = Workspace:FindFirstChild("Chefe")
	return d ~= nil and d:GetAttribute("Lutando") == true and Papelao.dentro(a) and Papelao.dentro(b)
end

------------------------------------------------------------------ mudanças de estado
local avisado = -1
function Chefe._muda(e: Papelao.Estado)
	local antes = estado
	estado = e
	if e.n == antes.n and e.f == antes.f then
		return
	end
	table.clear(marcos)
	table.clear(abertas)
	escondeFitas()
	if e.f == "joga" and e.m then
		for i, m in e.m do
			local q = peca("papcaixa", KJ)
			if q then
				local cai = Papelao.queda(e, i)
				q.p:SetAttribute("Raio", 1.6)
				jogadas[e.n * 10 + i] = { p = q, x = m.x, z = m.z, cai = cai, solta = cai - Papelao.JOGA.voo, some = nil, bateu = false }
				local id = e.n * 10 + i
				task.delay(cai + Papelao.CAIXA_VIVE - agora(), function()
					local w = jogadas[id]
					if w then
						w.p.p:Destroy()
						jogadas[id] = nil
					end
				end)
			end
		end
	elseif e.f == "esconde" or e.f == "desmonta" or e.f == "foge" then
		limpaJogadas()
	elseif e.f == "monta" and avisado ~= e.n then
		avisado = e.n
		Mapa.avisa("Bicho-Papelão!", "No largo, atrás dos ninhos", "lua", C.Tomato)
	elseif e.f == "escolhe" then
		Hud.toast("Em qual caixa ele está? Soque a certa!", C.Gold)
	end
end

local function le(v: unknown)
	if typeof(v) ~= "string" then
		return
	end
	local ok, e = pcall(HttpService.JSONDecode, HttpService, v)
	if ok and typeof(e) == "table" then
		Chefe._muda(e :: any)
	end
end

function Chefe._evento(d: { [string]: any })
	if d.k == "volta" then
		local q = jogadas[d.id]
		if q then
			jogadas[d.id] = nil
			table.insert(voltando, { p = q.p, de = V(d.x, Papelao.CENTRO.Y + 2, d.z), t0 = agora(), id = d.id, som = false })
		end
	elseif d.k == "abre" then
		abertas[d.i] = os.clock()
		local at = V(d.x, d.y or 4, d.z)
		if d.certa then
			Audio.at("sobe", at, { volume = 1 }, 130)
			Fx.comic(at + V(0, 7, 0), "ACHOU!", C.Grass, 1.35)
			Fx.shapes(at + V(0, 4, 0), "estrela", C.Gold, 22, C.Cream)
		else
			Audio.at("balanca", at, { volume = 1, pitch = 1.3 }, 130)
			Fx.comic(at + V(0, 7, 0), "MOLA!", C.Tomato, 1.2)
			Fx.shapes(at + V(0, 3, 0), "quadrado", FITA, 14, C.Tomato)
		end
	elseif d.k == "pulou" then
		local pl = Players:GetPlayerByUserId(d.userId)
		local r = pl and pl.Character and (pl.Character :: Model):FindFirstChild("HumanoidRootPart")
		if r and r:IsA("BasePart") then
			Fx.comic(r.Position + V(0, 3, 0), "PULOU!", C.Turquoise, 0.9)
		end
	elseif d.k == "premio" then
		Fx.banner("DESMONTOU!", `+{tostring(d.moedas)} moedas  ·  +{tostring(d.fichas)} fichas`, C.Gold, 3.4)
		if d.novo then
			task.delay(3.8, function()
				Hud.toast("Você ganhou a Caixa de Mudança! Vista num bicho pela ficha dele.", C.Gold)
			end)
		end
	end
end

------------------------------------------------------------------ montar
function Chefe._monta()
	local f = Instance.new("Folder")
	f.Name = "ChefeVivo"
	f.Parent = Workspace
	pasta = f
	for nome, key in PECAS do
		local q = peca(key, K)
		if q then
			corpo[nome] = q
		end
	end
	traca = peca("paptraca", 1.9)
	for i = 1, 3 do
		local q = peca("papcaixa", KC)
		if q then
			copos[i] = q
		end
		local c = bloco("Copo", V(8.2, 6.8, 7.4))
		c:SetAttribute("Raio", 4)
		colCopos[i] = c
	end
	local c = bloco("Corpo", V(8.2, 10, 6.6))
	c:SetAttribute("Raio", Papelao.CORPO)
	colisor = c
	for i = 1, 26 do
		anel[i] = tira(2.5)
	end
	for i = 1, 4 do
		xis[i] = { a = tira(7), b = tira(7) }
	end
	if corpo.corpo then
		montaPlaca(corpo.corpo.p)
	end
	if corpo.cabeca then
		olhos = Ui.new("PointLight", { Color = Color3.fromRGB(255, 214, 80), Range = 20, Brightness = 0, Parent = corpo.cabeca.p })
	end
end

function Chefe.init()
	Combat.alvosDoChefe = Chefe.alvos
	Combat.tregua = Chefe.tregua
	Fx.on("chefe", Chefe._evento)
	Fx.also("punch", function(d)
		if d.kind == "chefe" then
			levou = os.clock()
			Audio.at("bate_palha", d.at, { volume = 0.9, pitch = 0.8, vary = 0.1 }, 110)
			Fx.shapes(d.at + V(0, 2, 0), "quadrado", PARDO, 5, C.Cream)
		end
	end)
	Mapa.ponto(C.Tomato, 9, function(): Vector3?
		local d = Workspace:FindFirstChild("Chefe")
		return if d and d:GetAttribute("Lutando") == true then Papelao.CENTRO else nil
	end)
end

function Chefe.start()
	ReplicatedStorage:WaitForChild("Moldes", 60)
	local dados = Workspace:WaitForChild("Chefe", 60)
	if not dados then
		return
	end
	Chefe._monta()
	le(dados:GetAttribute("Estado"))
	dados:GetAttributeChangedSignal("Estado"):Connect(function()
		le(dados:GetAttribute("Estado"))
	end)
	RunService.RenderStepped:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if cam and (cam.CFrame.Position - Papelao.CENTRO).Magnitude < 330 then
			Chefe.desenha(agora(), dt)
			vidaNaPlaca(dt)
			luzes(dt)
		end
	end)
end

return Chefe

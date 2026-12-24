--!strict
-- A aura que faz parte do corpo: peças esculpidas (labareda, cristal, cipó, onda, bolha, partitura…) que nascem
-- na PELE de cada bicho (shared/Poros), crescem, se mexem do jeito delas, se soltam e nascem de novo.
-- Cada tipo de aura tem o próprio movimento; nada aqui é figura em volta. Tudo é função do tempo: dá para
-- fotografar qualquer instante. Serve no mundo, na vitrine do nascimento, na ficha e na pessoa que veste.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Juntas = require(ReplicatedStorage.Shared.Juntas)
local Poros = require(ReplicatedStorage.Shared.Poros)

local Broto = {}
local TAU = math.pi * 2
local sin, cos, abs, floor, max, min = math.sin, math.cos, math.abs, math.floor, math.max, math.min

export type Poro = { part: BasePart, p: Vector3, n: Vector3 }
type Peca = { mp: MeshPart, size: Vector3, center: Vector3, rot: CFrame, poro: number, i: number, f: number, k: number, dentro: boolean }
export type Jogo = { parent: Instance, aura: string, poros: { Poro }, esc: number, pecas: { Peca }, soltas: { Peca }, arcos: { Peca }, quadro: number, tras: number }

-- quantos brotos cada raridade tem, e de que tamanho (1 = comum … 5 = mítico)
local QUANTOS = { 0, 9, 13, 16, 19 } -- o resto do volume é do véu (Lib/Veu)
local TAMANHO = { 0.4, 0.44, 0.56, 0.68, 0.78 }
local AJUSTE: { [string]: number } = { raio = 1.15, ipe = 1.15, gelo = 0.8, sabao = 0.72, agua = 0.9, sombra = 0.9 }

local function hash(n: number): number
	local x = sin(n * 127.1 + 11.7) * 43758.5453
	return x - floor(x)
end
local function suave(x: number): number
	local u = math.clamp(x, 0, 1)
	return u * u * (3 - 2 * u)
end
local function mola(x: number): number -- cresce, passa um pouco e assenta
	local u = math.clamp(x, 0, 1) - 1
	return 1 + 2.7 * u * u * u + 1.7 * u * u
end

------------------------------------------------------------------ jeitos de brotar
-- cada um devolve: largura, altura, inclina x, inclina z, gira, quanto se descola da pele (em alturas)
type Jeito = (t: number, f: number, i: number) -> (number, number, number, number, number, number)
local function chama(t: number, f: number, i: number): (number, number, number, number, number, number)
	local h = 0.82 + 0.24 * sin(t * 6.1 + f * 9) + 0.15 * sin(t * 10.7 + f * 23)
	return 1.08 - h * 0.12 + 0.07 * sin(t * 7.3 + f * 5), h, 0.2 * sin(t * 3.7 + f * 11), 0.24 * sin(t * 4.3 + f * 17), f * TAU + 0.7 * sin(t * 1.9 + f * 7), 0
end
-- nada fica preso na pele: nasce, estica, se solta, sobe e se desfaz; `ritmo` = quantas vezes por segundo
local function solta(ritmo: number, fn: Jeito): Jeito
	return function(t, f, i)
		local u = (t * ritmo + f) % 1
		local g = suave(u / 0.24)
		local d = math.clamp((u - 0.5) / 0.5, 0, 1)
		local sx, sy, tx, tz, ry, sai = fn(t, f, i)
		local resta = (1 - d) ^ 1.15
		return sx * (0.35 + 0.65 * g) * resta, sy * g * (1 + 0.45 * d) * (1 - 0.55 * d * d) * min(1, resta * 6), tx * (1 + d), tz * (1 + d), ry + d * 1.2, sai + d * d * 0.35 + d * 0.75
	end
end
local JEITO: { [string]: Jeito } = {
	fogo = chama,
	-- fogo-fátuo: comprido, lento, quase dançando
	fatuo = function(t, f)
		local h = 1.05 + 0.3 * sin(t * 2.7 + f * 9)
		return 0.82, h, 0.34 * sin(t * 1.7 + f * 11), 0.34 * cos(t * 1.4 + f * 17), f * TAU + t * 0.8, 0
	end,
	-- maldição: puxa para dentro e estica de repente, como quem respira
	maldito = function(t, f)
		local u = (t * 0.55 + f) % 1
		local h = if u < 0.6 then 0.6 + 0.2 * suave(u / 0.6) else 0.8 + 0.75 * sin((u - 0.6) / 0.4 * math.pi)
		return 1.25 - h * 0.28, h, 0.12 * sin(t * 13 + f * 9), 0.3 * sin(t * 2.2 + f * 17), f * TAU + 0.9 * sin(t * 0.9 + f), 0
	end,
	-- peçonha: engrossa embaixo e sobe em golfadas
	peconha = function(t, f)
		local g = sin(t * 3.1 + f * 12)
		return 1 + 0.22 * g, 0.86 - 0.24 * g, 0.16 * sin(t * 2.1 + f * 11), 0.16 * cos(t * 2.4 + f * 17), f * TAU, 0
	end,
	-- sangue de drácula de quermesse: bate no ritmo de um coração
	sangue = function(t, f)
		local u = (t * 1.15) % 1
		local b = math.exp(-((u - 0.12) / 0.06) ^ 2) + 0.7 * math.exp(-((u - 0.34) / 0.07) ^ 2)
		return 0.95 + 0.16 * b, 0.78 + 0.5 * b, 0.14 * sin(t * 2.7 + f * 11), 0.16 * sin(t * 3.3 + f * 17), f * TAU + 0.4 * sin(t + f * 7), 0
	end,
	noite = function(t, f)
		local h = 0.95 + 0.2 * sin(t * 1.9 + f * 9)
		return 0.95, h, 0.26 * sin(t * 1.2 + f * 11), 0.26 * cos(t * 1.05 + f * 17), f * TAU + t * 0.35, 0
	end,
	sombra = function(t, f)
		local u = (t * 0.32 + f) % 1
		local h = suave(u / 0.35) * (1 - 0.85 * suave((u - 0.72) / 0.28))
		return 0.55 + 0.5 * h, 0.15 + 0.95 * h, 0.3 * sin(t * 1.5 + f * 11), 0.3 * sin(t * 1.1 + f * 17), f * TAU + 0.8 * sin(t * 0.7 + f * 7), 0
	end,
	-- água: sobe em onda, quebra para o lado e volta para dentro
	agua = function(t, f)
		local u = (t * 0.62 + f) % 1
		local h = if u < 0.55 then mola(u / 0.55) else 1 - 0.8 * suave((u - 0.55) / 0.45)
		return 0.7 + 0.35 * h, max(0.12, h), 0.1 * sin(t * 4 + f * 9), -0.55 * suave((u - 0.4) / 0.5), f * TAU + u * 1.4, 0
	end,
	vento = function(t, f)
		local u = (t * 0.7 + f) % 1
		local h = suave(u / 0.3) * (1 - suave((u - 0.7) / 0.3))
		return 0.35 + 0.7 * h, 0.1 + h, 0, 0.25, f * TAU + t * 5.2, suave((u - 0.6) / 0.4) * 0.5
	end,
	encanto = function(t, f)
		local u = (t * 0.36 + f) % 1
		local b = (t * 1.25) % 1
		local tum = 1 + 0.2 * math.exp(-((b - 0.1) / 0.07) ^ 2) + 0.13 * math.exp(-((b - 0.32) / 0.08) ^ 2)
		local h = mola(u / 0.25) * (1 - suave((u - 0.85) / 0.15))
		return h * tum, h * (0.9 + 0.1 * tum), 0.16 * sin(t * 1.8 + f * 11), 0.2 * sin(t * 2.2 + f * 17), f * TAU + 0.5 * sin(t * 0.9 + f), 0
	end,
	-- planta: brota aos solavancos, balança no vento e murcha
	mata = function(t, f)
		local u = (t * 0.24 + f) % 1
		local g = suave(u / 0.3)
		local h = (floor(g * 5) + suave((g * 5) % 1 * 1.6)) / 5 * (1 - suave((u - 0.88) / 0.12))
		return min(1, h * 1.15), h, 0.12 * sin(t * 2.6 + f * 11), 0.34 * sin(t * 3.1 + f * 17), f * TAU + (1 - g) * 2.4 + 0.4 * sin(t * 1.7 + f * 5), 0.7 * suave((u - 0.72) / 0.28)
	end,
	ipe = function(t, f)
		local u = (t * 0.21 + f) % 1
		local h = mola(u / 0.22) * (1 - suave((u - 0.9) / 0.1))
		return max(0.05, h), max(0.05, suave(u / 0.16) * (1 - suave((u - 0.9) / 0.1))), 0.22 * sin(t * 2.5 + f * 11), 0.3 * sin(t * 2.9 + f * 17), f * TAU + t * 0.9, 0.8 * suave((u - 0.7) / 0.3)
	end,
	raio = function(t, f, i)
		local k = floor(t * 8 + f * 5)
		local a = hash(k + i * 13)
		local u = (t * 8 + f * 5) % 1
		local h = if a > 0.42 then (0.65 + a * 0.7) * (1 - u * 0.35) else 0
		return h * 0.95, h, (hash(k + i) - 0.5) * 0.9, (hash(k * 2 + i) - 0.5) * 0.9, hash(k * 3 + i) * TAU, 0
	end,
	luz = function(t, f)
		local h = 0.62 + 0.5 * abs(sin(t * 1.5 + f * 9))
		return 0.9, h, 0, 0, f * TAU + t * 1.1, 0
	end,
	-- gelo: cresce estalando em três degraus, treme, solta e sobe rodando
	gelo = function(t, f)
		local u = (t * 0.38 + f) % 1
		local h = if u < 0.12 then 0.4 * suave(u / 0.03) elseif u < 0.24 then 0.4 + 0.33 * suave((u - 0.12) / 0.03) else 0.73 + 0.3 * suave((u - 0.24) / 0.03)
		local voa = suave((u - 0.55) / 0.45)
		local resta = 1 - suave((u - 0.7) / 0.3)
		local treme = if u > 0.45 and u < 0.56 then sin(t * 70) * 0.09 else 0
		return h * resta, h * resta, treme + voa * 0.9, treme * 0.7, f * TAU + voa * 4, voa * 1.1
	end,
	-- sabão: a bolha incha presa na pele, solta, sobe e estoura
	sabao = function(t, f)
		local u = (t * 0.33 + f) % 1
		local g = suave(u / 0.5)
		local wob = 0.07 * sin(t * 9 + f * 9) * (1 - g * 0.5)
		local pop = if u > 0.95 then 1.3 else 1
		local s = if u > 0.985 then 0 else g * 0.62 * pop
		return s * (1 + wob), s * (1 - wob), 0, 0, f * TAU + t * 0.6, suave((u - 0.5) / 0.5) * 1.1
	end,
	-- partitura: desenrola e dança no compasso
	pauta = function(t, f, i)
		local u = (t * 0.3 + f) % 1
		local h = mola(u / 0.25) * (1 - suave((u - 0.86) / 0.14))
		local passo = sin(floor(t * 2 + (i % 2)) * math.pi + suave((t * 2) % 1 * 2) * math.pi)
		return max(0.05, h), max(0.05, h * (0.94 + 0.08 * abs(sin(t * TAU)))), 0, 0.2 * passo, f * TAU + 0.5 * passo, 0
	end,
}
local RITMO: { [string]: number } = { fogo = 1.1, fatuo = 0.55, maldito = 0.8, peconha = 0.7, sangue = 0.85, noite = 0.5, luz = 0.6 }
for nome, ritmo in RITMO do
	JEITO[nome] = solta(ritmo, JEITO[nome])
end
-- o que se solta: tamanho, lado x, sobe (alturas do broto), lado z, giros
type Solto = (t: number, f: number, i: number) -> (number, number, number, number, number, number, number)
local function fagulha(t: number, f: number, _i: number): (number, number, number, number, number, number, number)
	local u = (t * 0.85 + f * 7) % 1
	return min(1, u * 7) * (1 - u) ^ 0.8 * 0.8, 0.3 * sin(u * 7 + f * 20), 2 + u * 3, 0.3 * cos(u * 6 + f * 13), 0.3 * sin(t * 5 + f), f * TAU, 0.3 * sin(t * 6 + f * 3)
end
local function pinga(t: number, f: number, _i: number): (number, number, number, number, number, number, number)
	local u = (t * 0.9 + f * 7) % 1
	return min(1, u * 8) * (1 - suave((u - 0.85) / 0.15)) * 0.6, u * 1.5, 1 + 3.4 * u - 6.5 * u * u, 0.4 * sin(f * 30) * u, 0, f * TAU, -0.5
end
local function voa(t: number, f: number, _i: number): (number, number, number, number, number, number, number)
	local u = (t * 0.4 + f * 7) % 1
	return min(1, u * 5) * (1 - suave((u - 0.8) / 0.2)) * 0.7, 0.5 * sin(t * 1.9 + f * 20), 2 + u * 3.6, 0.5 * cos(t * 1.6 + f * 13), 0, 0.6 * sin(t * 1.3 + f * 9), 0.35 * sin(t * 2.3 + f * 5)
end
local function cai(t: number, f: number, _i: number): (number, number, number, number, number, number, number)
	local u = (t * 0.42 + f * 7) % 1
	return min(1, u * 6) * (1 - suave((u - 0.85) / 0.15)) * 0.62, u * 1.6 + 0.5 * sin(t * 2.6 + f * 20), 2.6 - u * 4, 0.5 * cos(t * 2.1 + f * 13), t * 1.7 + f * 9, t * 1.2, sin(t * 2.4 + f * 3)
end
local SOLTO: { [string]: Solto } = {
	fogo = fagulha, fatuo = voa, maldito = fagulha, peconha = fagulha, sangue = pinga, noite = voa, sombra = voa, agua = pinga,
	vento = function(t, f)
		local u = (t * 0.5 + f * 7) % 1
		local a = u * 9 + f * 20
		return min(1, u * 5, (1 - u) * 5) * 0.75, cos(a) * (1.2 + u), 1 + u * 2.4, sin(a) * (1.2 + u), t * 3, a, t * 2.2 + f * 9
	end,
	encanto = voa, mata = cai, ipe = cai,
	raio = function(t, f, i)
		local k = floor(t * 7 + f * 3)
		return if hash(k + i * 5) > 0.5 then 0.5 + 0.4 * hash(k) else 0, hash(k * 2 + i) * 2 - 1, 1 + hash(k * 3 + i) * 2.2, hash(k * 5 + i) * 2 - 1, 0, hash(k) * TAU, hash(k + 3) * TAU
	end,
	luz = voa, gelo = cai, sabao = voa, pauta = voa,
}
local DEITA: { [string]: number } = { gelo = 1.3, raio = 1.1, luz = 1.6, agua = 0.9, mata = 0.8, ipe = 0.8, sabao = 0.8 } -- quanto segue a pele em vez de subir

------------------------------------------------------------------ montar
local function molde(nome: string): MeshPart?
	local f = ReplicatedStorage:FindFirstChild("Moldes")
	local m = f and f:FindFirstChild("broto_" .. nome)
	return if m and m:IsA("MeshPart") then m else nil
end

function Broto.tem(aura: string): boolean
	return JEITO[aura] ~= nil and molde(aura .. "_1") ~= nil
end

-- pontos da pele de um Treco; cada um mora numa peça (corpo, cabeça, rabo…) e vai com ela
function Broto.doBicho(m: Model, id: string): ({ Poro }, number)
	local lista: { Poro } = {}
	local corpo = m:FindFirstChild("Corpo")
	local nums, ficha = Poros[id], Juntas[id]
	if not corpo or not corpo:IsA("BasePart") or not nums or not ficha then
		return lista, 0
	end
	for i = 1, #nums, 7 do
		local onde: Instance? = if nums[i] > 0 then m:FindFirstChild(ficha.pecas[nums[i]].n) else corpo
		if onde and onde:IsA("BasePart") then
			table.insert(lista, { part = onde, p = Vector3.new(nums[i + 1], nums[i + 2], nums[i + 3]), n = Vector3.new(nums[i + 4], nums[i + 5], nums[i + 6]) })
		end
	end
	return lista, ficha.tam.Magnitude * m:GetScale() / 9
end

local PESSOA: { { any } } = {
	{ { "UpperTorso", "Torso" }, 0, 0.2, 0.5, 0, 0.3, 1 }, { { "Head" }, 0, 0.5, 0.1, 0, 1, 0.2 }, { { "LeftUpperArm", "Left Arm" }, -0.3, 0.5, 0, -0.7, 0.8, 0 },
	{ { "RightUpperArm", "Right Arm" }, 0.3, 0.5, 0, 0.7, 0.8, 0 }, { { "UpperTorso", "Torso" }, -0.3, 0.4, 0.5, -0.4, 0.6, 0.8 }, { { "UpperTorso", "Torso" }, 0.3, 0.4, 0.5, 0.4, 0.6, 0.8 },
	{ { "LeftLowerArm" }, -0.5, 0, 0.2, -1, 0.2, 0.3 }, { { "RightLowerArm" }, 0.5, 0, 0.2, 1, 0.2, 0.3 }, { { "LowerTorso" }, 0, 0, 0.5, 0, 0.2, 1 }, { { "Head" }, 0, 0.1, 0.5, 0, 0.5, 1 },
	{ { "LeftLowerLeg", "Left Leg" }, -0.4, 0.1, 0.3, -0.8, 0.2, 0.6 }, { { "RightLowerLeg", "Right Leg" }, 0.4, 0.1, 0.3, 0.8, 0.2, 0.6 }, { { "Head" }, -0.35, 0.4, 0.1, -0.6, 0.8, 0.1 }, { { "Head" }, 0.35, 0.4, 0.1, 0.6, 0.8, 0.1 },
}
function Broto.daPessoa(char: Model): ({ Poro }, number)
	local lista: { Poro } = {}
	for _, q in PESSOA do
		for _, nome in q[1] :: { string } do
			local p = char:FindFirstChild(nome)
			if p and p:IsA("BasePart") then
				table.insert(lista, { part = p, p = Vector3.new(q[2], q[3], q[4]), n = Vector3.new(q[5], q[6], q[7]).Unit })
				break
			end
		end
	end
	local root = char:FindFirstChild("HumanoidRootPart")
	return lista, if root and root:IsA("BasePart") then root.Size.Y / 2 * 0.62 else 0.5
end

local function nova(nome: string, poro: number, i: number, k: number): Peca?
	local src = molde(nome)
	if not src then
		return nil
	end
	local mp = src:Clone()
	mp.Name = "Broto"
	mp.CastShadow = false
	return { mp = mp, size = src.Size, center = (src:GetAttribute("Center") :: Vector3?) or Vector3.zero, rot = src.CFrame.Rotation, poro = poro, i = i, f = (i * 0.618 + 0.13) % 1, k = k, dentro = false }
end

function Broto.novo(parent: Instance, aura: string, rank: number, poros: { Poro }, esc: number, tras: number?): Jogo?
	if #poros == 0 or rank < 2 or not Broto.tem(aura) then
		return nil
	end
	local j: Jogo = { parent = parent, aura = aura, poros = poros, esc = esc * TAMANHO[rank] * (AJUSTE[aura] or 1), pecas = {}, soltas = {}, arcos = {}, quadro = 0, tras = tras or 1 }
	local n = min(QUANTOS[rank], #poros)
	for i = 1, n do
		-- os do alto das costas são os maiores; o resto varia, nunca iguais
		local p = nova(`{aura}_{if i % 3 == 2 then 2 else 1}`, i, i, (0.5 + 0.75 * max(0, poros[i].p.Y + 0.35)) * (0.8 + 0.45 * hash(i * 3.3)))
		if p then
			table.insert(j.pecas, p)
		end
	end
	for i = 1, math.ceil(n * 0.45) do
		local p = nova(aura .. "_b", (i * 2 - 1) % n + 1, i, 0.4 + 0.22 * hash(i * 7.7))
		if p then
			table.insert(j.soltas, p)
		end
	end
	if aura == "raio" then -- faísca que pula de um ponto do corpo para outro
		for i = 1, rank - 1 do
			local p = nova("raio_1", i, i, 1)
			if p then
				table.insert(j.arcos, p)
			end
		end
	end
	return j
end

local function some(q: Peca)
	if q.dentro then
		q.dentro = false
		q.mp.Parent = nil
	end
end
local function poe(j: Jogo, q: Peca, base: CFrame, sx: number, sy: number, mede: boolean)
	if sx < 0.02 or sy < 0.02 then
		some(q)
		return
	end
	if mede or not q.dentro then
		q.mp.Size = Vector3.new(q.size.X * sx, q.size.Y * sy, q.size.Z * sx)
	end
	q.mp.CFrame = base * CFrame.new(q.center.X * sx, q.center.Y * sy, q.center.Z * sx) * q.rot
	if not q.dentro then
		q.dentro = true
		q.mp.Parent = j.parent
	end
end

-- põe todas as peças no lugar deste instante. `vel` = para onde o dono anda (a aura fica para trás);
-- `forca` 0..1 faz a aura nascer; `nivel` 0..1 = fração das peças (bicho longe usa menos)
function Broto.mover(j: Jogo, t: number, vel: Vector3, forca: number, nivel: number)
	j.quadro += 1
	local jeito, solto = JEITO[j.aura], SOLTO[j.aura]
	local deita = DEITA[j.aura] or 0.55
	local limite = math.ceil(#j.pecas * nivel)
	local arrasto = vel * 0.035
	for n, q in j.pecas do
		if n > limite or forca <= 0 then
			some(q)
			continue
		end
		local po = j.poros[q.poro]
		local cf, size = po.part.CFrame, po.part.Size
		local nw = cf:VectorToWorldSpace(po.n)
		local dir = (nw * deita + Vector3.new(0, 1, 0) + cf.LookVector * (0.38 * j.tras) - arrasto).Unit
		local sx, sy, tx, tz, ry, sai = jeito(t, q.f, q.i)
		local e = j.esc * q.k * forca
		local at = cf:PointToWorldSpace(po.p * size) - nw * (0.16 * e) + dir * (sai * 3 * e)
		local base = CFrame.fromMatrix(at, dir:Cross(cf.LookVector).Unit, dir) * CFrame.Angles(tx, ry, tz)
		poe(j, q, base, sx * e, sy * e, (n + j.quadro) % 2 == 0 or nivel >= 1)
	end
	for n, q in j.soltas do
		if n > math.ceil(#j.soltas * nivel) or forca < 0.6 then
			some(q)
			continue
		end
		local po = j.poros[q.poro]
		local cf = po.part.CFrame
		local nw = cf:VectorToWorldSpace(po.n)
		local s, x, y, z, rx, ry, rz = solto(t, q.f, q.i)
		local e = j.esc
		local lado = Vector3.new(nw.X, 0, nw.Z)
		lado = if lado.Magnitude > 0.1 then lado.Unit else cf.RightVector
		local at = cf:PointToWorldSpace(po.p * po.part.Size) + (lado * (0.5 + x) + lado:Cross(Vector3.yAxis) * z + Vector3.new(0, y, 0)) * e - arrasto * (y * e)
		poe(j, q, CFrame.new(at) * CFrame.Angles(rx, ry, rz), s * q.k * 2 * e, s * q.k * 2 * e, true)
	end
	for n, q in j.arcos do
		local k = floor(t * 9 + n * 0.37)
		local a = j.poros[1 + floor(hash(k + n * 7) * #j.poros)]
		local b = j.poros[1 + floor(hash(k * 3 + n * 11) * #j.poros)]
		if nivel < 1 or forca <= 0 or a == b or hash(k * 5 + n) < 0.3 then
			some(q)
			continue
		end
		local pa = a.part.CFrame:PointToWorldSpace((a.p + a.n * 0.05) * a.part.Size)
		local pb = b.part.CFrame:PointToWorldSpace((b.p + b.n * 0.05) * b.part.Size)
		local d = pb - pa
		if d.Magnitude < 0.3 then
			some(q)
			continue
		end
		local dir = d.Unit
		local lado = dir:Cross(if abs(dir.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis).Unit
		poe(j, q, CFrame.fromMatrix(pa, lado, dir) * CFrame.Angles(0, hash(k + n) * TAU, 0), j.esc * 0.9, d.Magnitude / 3, true)
	end
end

function Broto.fim(j: Jogo)
	for _, l in { j.pecas, j.soltas, j.arcos } do
		for _, q in l do
			q.mp:Destroy()
		end
	end
end

return Broto

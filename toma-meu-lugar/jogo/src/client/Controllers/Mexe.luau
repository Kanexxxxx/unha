--!strict
-- Como cada coisa do mundo reage. O servidor avisa "socaram isto" e aqui a coisa se comporta do jeito dela:
-- a bananeira verga e estala, o cacto encolhe, o bode toma distância, o cristal canta, a pedra resmunga.
-- Também: achados caindo, quicando e voando para a mão; cogumelo que joga para cima; efeitos de pimenta e cebola.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Cfg = require(ReplicatedStorage.Shared.Mexe)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Balao = require(script.Parent.Parent.Lib.Balao)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Mundo = require(script.Parent.Mundo)

local Mexe = {}

-- cada ato devolve: deslocamento no pé, e quanto estica em cada eixo
type Ato = { dur: number, solta: number, f: (u: number, d: Vector3, q: number) -> (CFrame, Vector3) }
type Vivo = {
	part: BasePart, base: CFrame, size: Vector3, foot: CFrame, ato: Ato, nome: string,
	t0: number, dir: Vector3, q: number, -- q = que golpe é este, de 0 a 1
	fica: Vector3, -- tamanho em que descansa entre um golpe e outro
	some: boolean, volta: number, solido: boolean, move: Vector3?, soltou: boolean, aoSoltar: (() -> ())?,
}

local vivos: { [BasePart]: Vivo } = {}
local UM = Vector3.one
local folder: Folder

local function S(r: number, y: number): Vector3
	return Vector3.new(r, y, r)
end
-- inclina o pé na direção `d` (vetor do mundo, deitado)
local function lean(d: Vector3, a: number): CFrame
	local eixo = Vector3.yAxis:Cross(d)
	return if eixo.Magnitude < 0.01 then CFrame.identity else CFrame.fromAxisAngle(eixo.Unit, a)
end
local function out(u: number): number
	return 1 - (1 - u) ^ 3
end
local function mola(u: number, voltas: number): number -- começa em 1, morre balançando
	return math.cos(u * voltas * 6.283) * (1 - u) ^ 2
end
-- a mesma mola, mas saindo do repouso (senão a coisa "pula" no primeiro quadro)
local function bate(u: number, voltas: number): number
	return math.min(1, u * 14) * mola(u, voltas)
end
local function arco(u: number): number
	return 4 * u * (1 - u)
end

local ATOS: { [string]: Ato } = {
	sacode = { dur = 0.75, solta = 0.15, f = function(u, d)
		return lean(d, 0.15 * bate(u, 3.5)), UM
	end },
	treme = { dur = 0.9, solta = 0.55, f = function(u, d)
		local k = math.sin(u * 95) * 0.1 * math.min(1, u * 3) * (1 - u)
		return lean(d, k), S(1 - 0.08 * arco(u), 1 + 0.14 * arco(u))
	end },
	-- pendurado na árvore: o pé da conta é o nó lá em cima. Vai longe, volta, e quem mora nele se segura
	pendulo = { dur = 3.2, solta = 0.22, f = function(u, d)
		local a = 0.95 * math.sin(u * 19) * (1 - u) ^ 1.6
		local k = math.abs(math.cos(u * 19)) * (1 - u) ^ 2
		return lean(d, -a) * CFrame.Angles(0, 0.5 * math.sin(u * 11) * (1 - u), 0), S(1 - 0.05 * k, 1 + 0.07 * k)
	end },
	-- a casa leva um susto: encolhe, estica o pescoço, olha para os lados e senta de novo
	casa = { dur = 1.5, solta = 0.2, f = function(u, d)
		if u < 0.12 then
			local k = out(u / 0.12)
			return lean(d, 0.02 * k), S(1 + 0.05 * k, 1 - 0.09 * k)
		elseif u < 0.55 then
			local v = (u - 0.12) / 0.43
			local k = math.sin(v * math.pi)
			return CFrame.Angles(0, 0.07 * math.sin(v * 9.4) * k, 0), S(1 + 0.05 * (1 - v) ^ 3 - 0.05 * k, 1 - 0.09 * (1 - v) ^ 3 + 0.1 * k)
		end
		local v = (u - 0.55) / 0.45
		return lean(d, 0.012 * bate(v, 3)), S(1 + 0.03 * bate(v, 2), 1 - 0.05 * bate(v, 2))
	end },
	-- verga até quase encostar no chão, segura, e chicoteia de volta
	estilingue = { dur = 1.7, solta = 0.42, f = function(u, d)
		if u < 0.26 then
			return lean(d, 1.05 * out(u / 0.26)), S(1, 1 - 0.1 * u / 0.26)
		elseif u < 0.38 then
			return lean(d, 1.05 + 0.03 * math.sin(u * 160)), S(1, 0.9)
		end
		local v = (u - 0.38) / 0.62
		return lean(d, 1.05 * mola(math.min(1, v + 0.02), 3)), S(1 - 0.12 * mola(v, 4), 1 + 0.12 * mola(v, 4))
	end },
	-- enrola para dentro feito broto e desabrocha
	caracol = { dur = 1.5, solta = 0.55, f = function(u)
		local k = if u < 0.4 then out(u / 0.4) elseif u < 0.55 then 1 else 1 - out((u - 0.55) / 0.45) * (1 + 0.25 * math.sin((u - 0.55) * 14))
		return CFrame.Angles(0, k * 5.2, 0), S(1 - 0.42 * k, 1 - 0.55 * k)
	end },
	piao = { dur = 2.2, solta = 0.6, f = function(u)
		local v = math.sin(u * math.pi)
		return CFrame.new(0, 0.5 * v, 0) * CFrame.Angles(0.16 * v * math.cos(u * 40), u * u * (3 - 2 * u) * 31.4, 0.16 * v * math.sin(u * 40)), S(1 - 0.12 * v, 1 + 0.16 * v)
	end },
	murcha = { dur = 2.3, solta = 0.3, f = function(u, d)
		local k = if u < 0.35 then out(u / 0.35) elseif u < 0.6 then 1 else math.max(0, 1 - out((u - 0.6) / 0.4)) - 0.12 * math.sin((u - 0.6) * 24) * (1 - u) * 2
		return lean(d, 0.3 * k), S(1 + 0.26 * k, 1 - 0.55 * k)
	end },
	moenda = { dur = 1.3, solta = 0.7, f = function(u)
		local k = math.sin(u * math.pi * 6) * (1 - u * 0.6)
		return CFrame.Angles(0, math.sin(u * math.pi * 3) * 0.5 * (1 - u), 0), S(1 - 0.13 * math.abs(k), 1 + 0.16 * k)
	end },
	pulo = { dur = 1.05, solta = 0.3, f = function(u)
		if u < 0.16 then
			local k = u / 0.16
			return CFrame.identity, S(1 + 0.24 * k, 1 - 0.34 * k)
		elseif u < 0.72 then
			local v = (u - 0.16) / 0.56
			return CFrame.new(0, 4.2 * arco(v), 0) * CFrame.Angles(0, v * 6.283, 0), S(1 - 0.12 * arco(v), 1 + 0.2 * arco(v))
		end
		local k = mola((u - 0.72) / 0.28, 1.5)
		return CFrame.identity, S(1 + 0.24 * k, 1 - 0.32 * k)
	end },
	-- incha, treme e estoura
	estoura = { dur = 0.7, solta = 0.98, f = function(u, d, q)
		if q < 1 then
			return lean(d, 0.2 * bate(u, 3)), S(1 + 0.1 * bate(u, 4), 1 - 0.1 * bate(u, 4))
		end
		local k = u * u
		return CFrame.new(math.sin(u * 120) * 0.16 * u, 0, math.cos(u * 105) * 0.16 * u), S(1 + 0.34 * k, 1 + 0.2 * k)
	end },
	derrete = { dur = 0.8, solta = 0.9, f = function(u, d, q)
		return lean(d, 0.12 * bate(u, 3)), S(1 + 0.1 * arco(u), if q < 1 then 1 - 0.1 * arco(u) else 1 - 0.9 * u)
	end },
	descasca = { dur = 0.85, solta = 0.9, f = function(u, _, q)
		return CFrame.Angles(0, out(u) * 6.283, 0) * CFrame.new(0, 1.2 * arco(u), 0), if q < 1 then S(1 + 0.12 * arco(u), 1) else S(1 - u * 0.95, 1 - u * 0.95)
	end },
	desliza = { dur = 1.0, solta = 0.9, f = function(u, d, q)
		if q < 1 then
			return CFrame.Angles(0, out(u) * 2.4, 0), UM
		end
		return CFrame.new(math.sin(u * 110) * 0.14 * u, 0, 0), S(1 + 0.16 * u * u, 1 + 0.16 * u * u)
	end },
	rola = { dur = 1.0, solta = 0.9, f = function(u, d, q)
		if q < 1 then
			return CFrame.new(0, 0.9 * arco(u), 0), S(1 + 0.08 * arco(u), 1)
		end
		return lean(d, 0.3 * bate(u, 3)), S(1 + 0.4 * u * u, 1 - 0.3 * u)
	end },
	-- quase cai… quase… cai, e volta com a maior calma
	equilibra = { dur = 1.9, solta = 0.45, f = function(u, d, q)
		if q < 1 then
			return lean(d, (0.16 + 0.3 * q) * math.sin(u * 11) * (1 - u)), UM
		end
		if u < 0.4 then
			return lean(d, 1.25 * (u / 0.4) ^ 2), UM
		elseif u < 0.55 then
			return lean(d, 1.25 + 0.06 * math.sin(u * 70) * (0.55 - u) * 6), UM
		end
		return lean(d, 1.25 * (1 - out((u - 0.55) / 0.45))), UM
	end },
	nota = { dur = 0.8, solta = 0.3, f = function(u)
		local k = math.sin(u * 75) * (1 - u) ^ 2
		return CFrame.identity, S(1 + 0.05 * k, 1 - 0.07 * k + 0.12 * (1 - u) ^ 3)
	end },
	resmungo = { dur = 2.6, solta = 0.5, f = function(u, d)
		local boca = math.abs(math.sin(u * 26)) * (1 - u * 0.5) * (if u < 0.85 then 1 else 0)
		return lean(d, -0.09 * arco(u)) * CFrame.Angles(0, 0.07 * math.sin(u * 13), 0), S(1 + 0.03 * boca, 1 + 0.09 * boca)
	end },
	cabeca = { dur = 1.2, solta = 0.5, f = function(u, d)
		local giro = if u < 0.45 then out(u / 0.45) * 6.283 else 0
		return lean(d, if u < 0.45 then 0.18 * u / 0.45 else 0.18 - 0.6 * bate((u - 0.45) / 0.55, 1.5) - 0.18 * (u - 0.45) / 0.55) * CFrame.Angles(0, giro, 0), S(1 - 0.08 * arco(u), 1 + 0.12 * arco(u))
	end },
	espinha = { dur = 1.0, solta = 0.4, f = function(u)
		local k = if u < 0.25 then -out(u / 0.25) elseif u < 0.38 then -1 + 2.1 * (u - 0.25) / 0.13 else 1.1 * mola((u - 0.38) / 0.62, 2)
		return CFrame.new(math.sin(u * 130) * 0.07 * (1 - u), 0, 0), S(1 + 0.2 * k, 1 + 0.1 * k)
	end },
	chifra = { dur = 1.25, solta = 0.5, f = function(u, d, q)
		if q < 1 then
			return lean(d, 0.16 * bate(u, 2)) * CFrame.new(0, 0.7 * arco(math.min(1, u * 2)), 0), UM
		end
		-- d aponta da pessoa para ele: recua, abaixa a cabeça e vem
		local x = if u < 0.38 then 2.6 * out(u / 0.38) elseif u < 0.52 then 2.6 - 8.2 * ((u - 0.38) / 0.14) ^ 2 else -5.6 * (1 - out((u - 0.52) / 0.48))
		return CFrame.new(d * x + Vector3.new(0, if u > 0.38 and u < 0.6 then 0.6 else 0, 0)) * lean(d, if u < 0.38 then 0.22 * u / 0.38 else 0.22 - math.min(1, (u - 0.38) / 0.09) * (0.57 - 0.35 * (u - 0.38) / 0.62)), S(1, if u < 0.38 then 0.86 else 1.04)
	end },
	-- acorda num pulo reto, arqueado e tremendo, e escorre de volta para a mesma almofada
	susto = { dur = 1.7, solta = 0.12, f = function(u)
		if u < 0.08 then
			local k = u / 0.08
			return CFrame.identity, S(1 + 0.16 * k, 1 - 0.3 * k)
		elseif u < 0.42 then
			local v = (u - 0.08) / 0.34
			local treme = math.sin(v * 70) * 0.05 * (1 - v)
			local estica = math.sin(v * math.pi)
			return CFrame.new(treme, 3.4 * arco(v), 0) * CFrame.Angles(0, treme, 0), S(1 + 0.16 * (1 - v) ^ 3 - 0.2 * estica, 1 - 0.3 * (1 - v) ^ 6 + 0.42 * estica)
		end
		local v = (u - 0.42) / 0.58
		return CFrame.identity, S(1 + 0.2 * bate(v, 2), 1 - 0.26 * bate(v, 2))
	end },
	-- não sai do toco: abaixa, incha o papo e estica num coaxo de corpo inteiro
	sapo = { dur = 1.5, solta = 0.55, f = function(u, d)
		if u < 0.2 then
			local k = out(u / 0.2)
			return CFrame.identity, S(1 + 0.3 * k, 1 - 0.42 * k)
		elseif u < 0.5 then
			local v = (u - 0.2) / 0.3
			local k = v * v * (3 - 2 * v)
			return CFrame.new(0, 0, 0) * lean(d, 0.12 * k), S(1.3 - 0.42 * k + 0.05 * math.sin(v * 30), 0.58 + 0.86 * k)
		end
		local v = (u - 0.5) / 0.5
		local k = mola(v, 2.5)
		return lean(d, 0.12 * (1 - v) ^ 2), S(1 - 0.12 * k, 1 + 0.44 * k)
	end },
	mexe = { dur = 1.8, solta = 0.6, f = function(u)
		local a, k = u * 18.85, 0.42 * math.sin(u * math.pi)
		return lean(Vector3.new(math.cos(a), 0, math.sin(a)), k), UM
	end },
	tampa = { dur = 1.0, solta = 0.5, f = function(u, _, q)
		local k = math.max(0, math.sin(u * math.pi * 4)) * (1 - u) * (0.5 + 0.5 * q)
		return CFrame.new(0, 1.1 * k, 0) * CFrame.Angles(0.2 * k, 0, 0.14 * math.sin(u * 40) * (1 - u)), S(1 + 0.1 * (0.3 - k), 1 + 0.16 * k)
	end },
	abre = { dur = 1.4, solta = 0.35, f = function(u)
		local k = math.sin(math.min(1, u * 1.6) * math.pi / 2) * (1 - math.max(0, u - 0.6) / 0.4)
		return CFrame.Angles(0, 0.8 * k, 0), S(1 + 0.36 * k, 1 - 0.1 * k)
	end },
}
Mexe._ATOS = ATOS

-- quanto encolhe entre um golpe e outro (picolé mordido, cebola sem casca)
local function descanso(nome: string, golpe: number, total: number): Vector3
	local k = golpe / total
	if nome == "derrete" then
		return S(1, 1 - 0.55 * k)
	elseif nome == "descasca" then
		return S(1 - 0.3 * k, 1 - 0.3 * k)
	end
	return UM
end

local function pose(v: Vivo, cf: CFrame, k: Vector3)
	local rel = v.foot:ToObjectSpace(v.base)
	v.part.Size = v.size * k
	v.part.CFrame = v.foot * cf * CFrame.new(rel.Position * k) * rel.Rotation
end

local function fim(v: Vivo)
	v.part.Size = v.size
	v.part.CFrame = v.base
	v.part.LocalTransparencyModifier = 0
	v.part.CanCollide = v.solido
	vivos[v.part] = nil
	Mundo.presos[v.part] = nil
end

local comeca: (m: BasePart, ato: string, dir: Vector3) -> Vivo
function comeca(m: BasePart, ato: string, dir: Vector3): Vivo
	local ja = vivos[m]
	-- se a planta estava balançando, o lugar dela é o de antes do vento
	local base = Mundo.baseDe(m) or m.CFrame
	local v: Vivo = ja or ({
		part = m, base = base, size = m.Size, foot = CFrame.new(base.X, base.Y - m.Size.Y / 2, base.Z), ato = ATOS.sacode, nome = "sacode",
		t0 = 0, dir = dir, q = 1, fica = UM, some = false, volta = 0, solido = m.CanCollide, move = nil, soltou = false, aoSoltar = nil,
	} :: Vivo)
	vivos[m] = v
	Mundo.presos[m] = true
	local a = ATOS[ato] or ATOS.sacode
	v.ato, v.nome, v.t0, v.dir, v.soltou, v.aoSoltar = a, ato, os.clock(), dir, false, nil
	local preso = m:GetAttribute("Preso")
	if typeof(preso) == "Vector3" then
		v.ato, v.nome, v.foot = ATOS.pendulo, "pendulo", CFrame.new(preso) -- pendurado balança por cima, seja qual for o ato
	end
	-- a parede de trás é outra peça: acompanha a casa, com o pé no mesmo lugar
	local costas = if ato == "casa" and m.Parent and m.Name ~= "Costas" then m.Parent:FindFirstChild("Costas") else nil
	if costas and costas:IsA("BasePart") then
		comeca(costas, ato, dir).foot = v.foot
	end
	return v
end

local function anima(agora: number)
	for _, v in vivos do
		if not v.part.Parent then
			vivos[v.part] = nil
			continue
		end
		if v.volta > 0 then
			-- sumiu: espera a hora e brota de novo, com um estalo
			if agora >= v.volta then
				local u = math.min(1, (agora - v.volta) / 0.9)
				local k = out(u) * (1 + 0.22 * math.sin(u * math.pi * 2) * (1 - u))
				v.part.LocalTransparencyModifier = 0
				pose(v, CFrame.Angles(0, (1 - u) * 2.5, 0), S(math.max(0.02, k), math.max(0.02, k)))
				if u >= 1 then
					fim(v)
				end
			end
			continue
		end
		local u = math.min(1, (agora - v.t0) / v.ato.dur)
		if not v.soltou and u >= v.ato.solta then
			v.soltou = true
			if v.aoSoltar then
				v.aoSoltar()
			end
		end
		if v.move then
			local cf, k = v.ato.f(u, v.dir, v.q)
			local w = out(u)
			local andou = CFrame.new((v.move :: Vector3) * w)
			local rola = if v.nome == "rola" then lean(v.dir, w * 6.283) else CFrame.identity
			local rel = v.foot:ToObjectSpace(v.base)
			v.part.Size = v.size * k
			v.part.CFrame = andou * v.foot * cf * CFrame.new(rel.Position) * rola * rel.Rotation
			if u >= 1 then
				v.base = v.base + (v.move :: Vector3)
				v.foot = v.foot + (v.move :: Vector3)
				v.move = nil
				fim(v)
			end
			continue
		end
		local cf, k = v.ato.f(u, v.dir, v.q)
		pose(v, cf, k * v.fica)
		if u >= 1 then
			if v.some then
				v.part.LocalTransparencyModifier = 1
				v.part.CanCollide = false
			elseif v.fica == UM or agora - v.t0 > 22 then -- desistiram no meio: volta ao tamanho
				fim(v)
			end
		end
	end
end

------------------------------------------------------------------ achados no chão
type Cai = { id: number, part: BasePart, size: Vector3, rel: CFrame, from: Vector3, to: Vector3, t0: number, def: Cfg.Achado, alvo: BasePart?, ta: number, luz: BasePart?, quicou: boolean }
local chao: { [number]: Cai } = {}

local function molde(achado: string, def: Cfg.Achado): BasePart?
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild(def.molde or ("ach_" .. achado))
	return if src and src:IsA("BasePart") then src else nil
end

local function cai(id: number, achado: string, from: Vector3, to: Vector3)
	local def = Cfg.Achados[achado]
	local src = def and molde(achado, def)
	if not src then
		return
	end
	local p = src:Clone()
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	local s = 1.7 / math.max(p.Size.X, p.Size.Y, p.Size.Z)
	p.Size *= s
	p.Parent = folder
	local luz: BasePart? = nil
	if def.ficha or def.moedas >= 20 then
		-- coisa boa tem um facho para achar de longe
		local l = Instance.new("Part")
		l.Shape = Enum.PartType.Cylinder
		l.Anchored, l.CanCollide, l.CanQuery, l.CanTouch, l.CastShadow = true, false, false, false, false
		l.Material = Enum.Material.Neon
		l.Color = def.cor
		l.Transparency = 0.72
		l.Size = Vector3.new(16, 0.5, 0.5)
		l.CFrame = CFrame.new(to + Vector3.new(0, 8, 0)) * CFrame.Angles(0, 0, math.rad(90))
		l.Parent = folder
		luz = l
	end
	chao[id] = { id = id, part = p, size = p.Size, rel = p.CFrame.Rotation, from = from, to = to + Vector3.new(0, 1.15, 0), t0 = os.clock() + math.random() * 0.12, def = def, alvo = nil, ta = 0, luz = luz, quicou = false }
end

local function tira(c: Cai)
	c.part:Destroy()
	if c.luz then
		c.luz:Destroy()
	end
	chao[c.id] = nil
end

local function desenha(agora: number)
	for _, c in chao do
		local t = agora - c.t0
		if c.alvo then
			local u = math.min(1, (agora - c.ta) / 0.32)
			local fim_ = if c.alvo.Parent then c.alvo.Position else c.to
			c.part.CFrame = CFrame.new(c.from:Lerp(fim_, u * u) + Vector3.new(0, 3.4 * arco(u), 0)) * CFrame.Angles(0, u * 9, u * 4) * c.rel
			c.part.Size = c.size * (1 - 0.75 * u * u)
			if u >= 1 then
				Fx.shapes(fim_, "brilho", c.def.cor, 7, Color3.new(1, 1, 1))
				tira(c)
			end
		elseif t < 0 then
			c.part.CFrame = CFrame.new(c.from) * c.rel
		elseif t < 0.7 then
			local u = t / 0.7
			c.part.CFrame = CFrame.new(c.from:Lerp(c.to, u) + Vector3.new(0, 7 * arco(u), 0)) * CFrame.Angles(u * 9, u * 5, 0) * c.rel
		elseif t < 1.15 then
			local u = (t - 0.7) / 0.45
			if not c.quicou then
				c.quicou = true
				Audio.at("bate_fruta", c.to, { volume = 0.3, pitch = 1.5, vary = 0.15 }, 55)
				Fx.shapes(c.to - Vector3.new(0, 1, 0), "fumaca", Color3.fromRGB(230, 214, 184), 4)
			end
			local k = mola(u, 1.5)
			c.part.Size = c.size * S(1 + 0.25 * k, 1 - 0.3 * k)
			c.part.CFrame = CFrame.new(c.to + Vector3.new(0, 1.4 * arco(u), 0)) * CFrame.Angles(0, 5 + u * 2, 0) * c.rel
		elseif t > Cfg.VIDA + 1 then
			tira(c)
		else
			-- respira no chão; no fim da vida pisca para avisar
			c.part.Size = c.size
			local pisca = t > Cfg.VIDA - 4 and math.sin(t * 16) > 0.2
			c.part.LocalTransparencyModifier = if pisca then 0.7 else 0
			c.part.CFrame = CFrame.new(c.to + Vector3.new(0, 0.22 * math.sin(t * 2.6), 0)) * CFrame.Angles(0, 7 + t * 1.3, 0.12 * math.sin(t * 1.9)) * c.rel
		end
	end
end

local colheita, ultimaColheita = 0, 0
local function onCata(d: { [string]: any })
	local c = chao[d.id]
	if not c then
		return
	end
	local pl = Players:GetPlayerByUserId(d.userId)
	local char = pl and pl.Character
	local alvo = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart"))
	c.from = c.part.Position
	c.ta = os.clock()
	c.part.LocalTransparencyModifier = 0
	c.alvo = if alvo and alvo:IsA("BasePart") then alvo else c.part
	if pl == Players.LocalPlayer then
		-- pegar em seguida sobe a escada de notas
		local t = os.clock()
		colheita = if t - ultimaColheita < 2.5 then math.min(10, colheita + 1) else 1
		ultimaColheita = t
		Audio.play(`moeda{colheita}`, { volume = 0.6 })
		local def = Cfg.Achados[d.achado]
		if def then
			Fx.comic(c.part.Position + Vector3.new(0, 1.6, 0), Ui.upper(def.nome) .. "!", def.cor, 0.75, 1)
		end
		if d.festa then
			Fx.banner("CADERNO DE FRUTAS COMPLETO", `Você provou as {#Cfg.Pomar} do mapa: +{Cfg.POMAR_FICHAS} fichas e +{Cfg.POMAR_MOEDAS} moedas`, Color3.fromRGB(120, 176, 60), 5)
		elseif (d.provou or 0) > 0 and def then
			Fx.banner("FRUTA NOVA: " .. Ui.upper(def.nome), `{d.provou} de {#Cfg.Pomar} no caderno de frutas`, def.cor, 3, "fruta")
		end
	end
	-- fruta de comer: mastiga na hora, com farelo voando da boca
	local def = Cfg.Achados[d.achado]
	if def and def.come then
		task.delay(0.36, function()
			local cab = if char then (char :: any):FindFirstChild("Head") :: Instance? else nil
			if not cab or not cab:IsA("BasePart") then
				return
			end
			local a = Instance.new("Attachment")
			a.Position = Vector3.new(0, -0.15, -0.55) * cab.Size
			a.Parent = cab
			local e = Instance.new("ParticleEmitter")
			e.Texture = Formas.get("respingo")
			e.Color = ColorSequence.new(def.cor, def.cor:Lerp(Color3.new(1, 1, 1), 0.4))
			e.Size = NumberSequence.new(0.42, 0)
			e.Speed = NumberRange.new(5, 9)
			e.Acceleration = Vector3.new(0, -30, 0)
			e.Lifetime = NumberRange.new(0.35, 0.6)
			e.SpreadAngle = Vector2.new(38, 38)
			e.EmissionDirection = Enum.NormalId.Front
			e.Enabled = false
			e.Parent = a
			game:GetService("Debris"):AddItem(a, 1.6)
			for i = 0, 2 do
				task.delay(i * 0.17, function()
					if a.Parent then
						e:Emit(7)
						Audio.at("bate_fruta", cab.Position, { volume = 0.45, pitch = 1.7 + i * 0.16, vary = 0.08 }, 60)
					end
				end)
			end
			if pl == Players.LocalPlayer then
				task.delay(0.3, function()
					Fx.comic(cab.Position + Vector3.new(0, 2.6, 0), def.come :: string, def.cor, 0.9, 1.1)
				end)
			end
		end)
	end
end

-- caiu de madura: a árvore dá uma tremidinha e a fruta despenca do galho
local function onMadura(d: { [string]: any })
	local m = d.model :: BasePart?
	if not m then
		return
	end
	local de = Mundo.colhe(m)
	Fx.shapes(de, "folha", Color3.fromRGB(110, 176, 76), 5)
	Audio.at("galho", de, { volume = 0.35, pitch = 1.3, vary = 0.1 }, 60)
	cai(d.id, d.achado, de, d.to)
end

------------------------------------------------------------------ a pancada
local CACO: { [string]: { string } } = {
	-- o que voa quando estoura: desenho e cor
	casachica = { "coracao", "ffd65a" }, lajefesta = { "nota", "ff6fa8" }, barbearia = { "pena", "6a4a6a" }, casamelancia = { "semente", "2a1c20" }, casaarvore = { "folha", "5aa846" }, casabarco = { "gota", "8ad4f4" }, casaqueijo = { "estrela", "ffd65a" },
	casapicole = { "gota", "ff9ac8" }, casacuscuz = { "fumaca", "ffffff" }, casacordel = { "estrela", "e2432f" }, casaespiga = { "semente", "fff3cf" }, casatatu = { "nota", "9ab4f0" }, casamoringa = { "gota", "6ac8f0" }, casalampiao = { "brasa", "ffb040" },
	inqpipa = { "estrela", "2f86d8" }, inqsacola = { "folha", "e8483a" }, inqonca = { "estrela", "f4b03c" }, inqjatai = { "gota", "ffb020" }, inqmartim = { "gota", "6ac8f0" }, inqjabuti = { "folha", "46b06a" }, inqgralha = { "pena", "3f74e8" }, inqmorcego = { "estrela", "a898c8" },
	inqmeia = { "estrela", "ffffff" }, inqsino = { "nota", "8adcf0" }, inqtalher = { "nota", "c8d4e0" }, inqescorredor = { "gota", "ffdc70" }, inqjoao = { "pena", "b86a34" }, inqcalango = { "gota", "9ad84a" }, inqcorvo = { "pena", "3a3a54" }, inqbalao = { "estrela", "ff9a30" },
	caixote = { "folha", "b9834c" }, potebarro = { "semente", "c9693c" }, abobora = { "semente", "f08a24" }, alho = { "pena", "fbf3e4" }, cebola = { "pena", "d58ab4" },
	ervilhas = { "bolha", "86d84a" }, cubogelo = { "floco", "c8f2ff" }, picolezao = { "gota", "ff8fc0" }, fardofeno = { "folha", "f0ca72" }, milho = { "semente", "fff3cf" },
	bananeira = { "folha", "6fb84a" }, embauba = { "folha", "8fc46a" }, acaizeiro = { "gota", "5c2470" }, samambaiacu = { "folha", "4f9a3c" }, araucaria = { "folha", "3f6b3a" },
	iperoxo = { "coracao", "c86ae0" }, ipeamarelo = { "estrela", "ffcf26" }, loureiro = { "folha", "5f8f4a" }, couve = { "folha", "7fcf6a" }, sempreviva = { "estrela", "fff0d0" },
	tomadao = { "raio", "ffe066" }, galinheiro = { "pena", "fff6ea" }, fornobarro = { "brasa", "ff9a30" }, pocosapo = { "bolha", "9adcf0" }, banheiraflor = { "gota", "8ad4f4" }, pneugalinha = { "folha", "6fbf4a" }, rocamelancia = { "semente", "2a1c20" }, campinho = { "estrela", "f4f0e4" }, bolameia = { "estrela", "ffd23a" }, gatomotor = { "pena", "f0963a" }, cactao = { "raio", "e8ffb0" }, palma = { "raio", "e2476a" }, pimenta = { "chama", "ff5a20" }, garapa = { "gota", "c8e05a" }, sacofeijao = { "semente", "7a2f22" },
	jaqueira = { "folha", "3c8f44" }, cajueiro = { "folha", "b2cf58" }, laranjeira = { "folha", "48a23c" }, coqueiro = { "folha", "86bc42" }, cacaueiro = { "folha", "d88a5a" }, jabuticabeira = { "folha", "5aa846" },
	buriti = { "folha", "6cb448" }, pessegueiro = { "coracao", "ff9ec4" }, geladinheira = { "floco", "d8f0fc" }, coxinheira = { "brasa", "ffc060" }, umbuzeiro = { "folha", "a4cc4c" }, abacateiro = { "folha", "5aa846" }, pipoqueira = { "semente", "fff3cf" },
	tapacaixote = { "folha", "c08a4c" }, tapabalaio = { "pena", "e6c07a" }, bambuzal = { "folha", "9ac84c" }, raizama = { "folha", "4a8a38" }, aningal = { "folha", "5ab058" }, canoasempe = { "gota", "6ac0e0" }, pedraria = { "fumaca", "b8a894" }, orgaos = { "nota", "b88ae8" },
	formaspilha = { "floco", "bfeaff" }, potesorvete = { "floco", "ffffff" }, torrepanela = { "estrela", "e8ecf4" }, lenheira = { "folha", "9c6a3e" }, mandacaruzal = { "raio", "e8ffb0" }, lajedo = { "fumaca", "e0a474" }, medapalha = { "folha", "f8dc90" }, tulhamilho = { "semente", "f8cc3a" },
	feijaozao = { "semente", "9a4030" }, potao = { "floco", "ffffff" }, fogaozinho = { "fumaca", "e8e2d8" }, sapo = { "gota", "a8d870" }, bode = { "fumaca", "e0cba0" },
	boicaveira = { "pena", "f0e8d4" }, pedracara = { "fumaca", "a8a49c" }, pedraequilibrio = { "fumaca", "b8a890" }, bonecodeneve = { "floco", "ffffff" }, abacaxizao = { "estrela", "f2a92c" },
	troncocogumelo = { "bolha", "ff7a60" }, colherpau = { "nota", "e8b070" }, formagelo = { "floco", "a8e0ff" }, frutas = { "semente", "ff8a40" }, mangueira = { "folha", "5f9a3c" }, jatobao = { "folha", "3f7a34" },
}

-- quem fala com a própria voz
local VOZ: { [string]: string } = { bode = "v_capivara3", gatomotor = "v_gatochoque1", galinheiro = "v_galinha2", pocosapo = "v_sapo2", casachica = "v_galinha1", casaarvore = "v_sagui1", casabarco = "v_boto1", casamelancia = "v_melancia1", casapicole = "v_picole1", casacuscuz = "v_panela1", casatatu = "v_tatubola1", casamoringa = "v_sapo1", casalampiao = "v_mariposa1", casaespiga = "v_vagalume1", inqpipa = "v_mariposa2", inqsacola = "v_gatochoque1", inqonca = "v_gatochoque2", inqjatai = "v_vagalume2", inqmartim = "v_galotempo1", inqjabuti = "v_tatubola2", inqgralha = "v_galinha2", inqmorcego = "v_mariposa3", inqmeia = "v_picole2", inqsino = "v_vagalume3", inqtalher = "v_panela2", inqescorredor = "v_sagui2", inqjoao = "v_galinha3", inqcalango = "v_sapo3", inqcorvo = "v_galotempo2", inqbalao = "v_melancia2" }

local function bolaDeNeve(de: Vector3, userId: number)
	local pl = Players:GetPlayerByUserId(userId)
	local char = pl and pl.Character
	local cab = char and char:FindFirstChild("Head")
	if not cab or not cab:IsA("BasePart") then
		return
	end
	local b = Instance.new("Part")
	b.Shape = Enum.PartType.Ball
	b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch = true, false, false, false
	b.Size = UM * 1.3
	b.Color = Color3.fromRGB(244, 250, 255)
	b.Material = Enum.Material.SmoothPlastic
	b.Parent = folder
	local t0 = os.clock()
	local con: RBXScriptConnection
	con = RunService.PreRender:Connect(function()
		local u = math.min(1, (os.clock() - t0) / 0.45)
		b.CFrame = CFrame.new(de:Lerp(cab.Position, u) + Vector3.new(0, 3 * arco(u), 0)) * CFrame.Angles(u * 8, 0, 0)
		if u >= 1 or not cab.Parent then
			con:Disconnect()
			b:Destroy()
			Fx.shapes(cab.Position, "floco", Color3.new(1, 1, 1), 16)
			Audio.at("p_neve3", cab.Position, { volume = 1, pitch = 0.8 })
			Fx.comic(cab.Position + Vector3.new(0, 2, 0), "SPLOF!", Color3.fromRGB(150, 214, 255), 0.9, 0.8)
		end
	end)
end

-- pegadinhas acesas no chão, da pedra até o ovo
local function trilha(de: Vector3, ate: Vector3)
	local d = (ate - de) * Vector3.new(1, 0, 1)
	if d.Magnitude < 1 then
		return
	end
	local dir = d.Unit
	local lado = Vector3.new(-dir.Z, 0, dir.X)
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { Workspace.Terrain }
	for i = 1, math.min(12, math.floor(d.Magnitude / 4)) do
		task.delay(0.6 + i * 0.16, function()
			local p = de + dir * (4 + i * 4) + lado * (if i % 2 == 0 then 0.7 else -0.7)
			local hit = Workspace:Raycast(p + Vector3.new(0, 30, 0), Vector3.new(0, -70, 0), ray)
			if not hit then
				return
			end
			local f = Instance.new("Part")
			f.Shape = Enum.PartType.Ball
			f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch, f.CastShadow = true, false, false, false, false
			f.Material = Enum.Material.Neon
			f.Color = Color3.fromRGB(255, 214, 90)
			f.Size = Vector3.new(0.85, 0.12, 1.3)
			f.CFrame = CFrame.lookAt(hit.Position + Vector3.new(0, 0.08, 0), hit.Position + Vector3.new(0, 0.08, 0) + dir)
			f.Parent = folder
			local m = Instance.new("SpecialMesh")
			m.MeshType = Enum.MeshType.Sphere
			m.Parent = f
			Audio.at("moeda2", hit.Position, { volume = 0.18, pitch = 0.8 + i * 0.05 }, 50)
			game:GetService("TweenService"):Create(f, TweenInfo.new(3.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
			game:GetService("Debris"):AddItem(f, 3.3)
		end)
	end
end

local function onProp(d: any)
	local inst = d.model
	if typeof(inst) ~= "Instance" or not (inst :: Instance):IsA("BasePart") then
		return
	end
	local m = inst :: BasePart
	local c = Cfg.Coisas[m.Name]
	local at = if typeof(d.at) == "Vector3" then d.at else m.Position
	local dir = if typeof(d.dir) == "Vector3" and d.dir.Magnitude > 0.1 then d.dir.Unit else Vector3.zAxis
	local cam = Workspace.CurrentCamera
	local longe = cam and (cam.CFrame.Position - at).Magnitude > 240
	if not c then
		Mundo.toque(m, at, d.coins or 0)
		comeca(m, "sacode", dir)
		return
	end
	local alto = at + Vector3.new(0, math.min(5, m.Size.Y * 0.4), 0)
	local v = comeca(m, if d.vazio then "sacode" else c.ato, dir)
	if v.volta > 0 then
		v.volta = 0 -- brotou antes da hora na tela de alguém: o servidor manda
		v.part.LocalTransparencyModifier = 0
		v.part.CanCollide = v.solido
	end
	v.q = if d.golpe and d.total then d.golpe / d.total else 1
	v.move = if typeof(d.move) == "Vector3" then d.move else nil
	v.fica = if d.golpe and not d.fim then descanso(c.ato, d.golpe, d.total) else UM
	v.some = d.fim == true and c.some == true
	if longe then
		v.aoSoltar = nil
	end
	local caco = CACO[m.Name] or { "estrela", "ffd65a" }
	local cor = Color3.fromHex(caco[2])
	if c.ato == "nota" then
		Audio.at("bate_vidro", at, { volume = 0.9, pitch = Cfg.nota(at) }, 120)
		local n = d.nota or 0
		if n > 0 then
			Fx.shapes(alto, "nota", Color3.fromHSV((n * 0.17) % 1, 0.5, 1), 4 + n * 3, Color3.new(1, 1, 1))
			Fx.comic(alto + Vector3.new(0, 2, 0), if d.fim then "MELODIA!" else `{n} de {Cfg.MELODIA}`, Color3.fromHSV((n * 0.17) % 1, 0.55, 1), 0.85, 1)
		elseif n < 0 then
			Fx.comic(alto + Vector3.new(0, 2, 0), "OUTRO CRISTAL!", Color3.fromRGB(200, 220, 255), 0.75, 1)
		end
		local luz = Instance.new("PointLight")
		luz.Color = Color3.fromRGB(150, 230, 255)
		luz.Range, luz.Brightness = 20, 3
		luz.Parent = m
		game:GetService("TweenService"):Create(luz, TweenInfo.new(0.7), { Brightness = 0 }):Play()
		game:GetService("Debris"):AddItem(luz, 0.75)
	else
		Audio.at(c.som, at, { volume = if d.vazio then 0.5 else 0.95, vary = 0.08, pitch = if d.fim then 0.85 else 1 })
		if not d.vazio then
			Fx.shapes(alto, caco[1], cor, 7)
		end
	end
	if m:GetAttribute("Arvore") then
		Mundo.arvore(m, at)
	end
	if d.fala and typeof(d.fala) == "string" then
		Balao.fala(m, d.fala, { voz = VOZ[m.Name] or "bate_pedra", tom = if m.Name == "pedracara" then 0.55 else 0.8 })
	end
	if typeof(d.alvo) == "Vector3" and d.userId == (Players.LocalPlayer and Players.LocalPlayer.UserId) then
		trilha(at - Vector3.new(0, 3, 0), d.alvo)
	end
	if d.gol then
		-- a bola ainda está rolando: o grito sai quando ela chega na rede
		task.delay(0.75, function()
			Fx.comic(alto + dir * 6 + Vector3.new(0, 7, 0), c.grito, Color3.fromRGB(255, 214, 50), 1.9, 1.7)
			for _, h in { "e2432f", "3a8ac8", "ffd23a", "5fbf4a" } do
				Fx.shapes(alto + dir * 6 + Vector3.new(0, 4, 0), "estrela", Color3.fromHex(h), 9, Color3.new(1, 1, 1))
			end
			Audio.at("torcida", at, { volume = 0.8 }, 110)
		end)
	elseif d.fora then
		task.delay(0.8, function()
			Fx.comic(alto + dir * 8 + Vector3.new(0, 3, 0), "FOI PRA VIZINHA!", Color3.fromRGB(200, 210, 225), 0.9, 1.5)
		end)
	end
	if d.vazio or not d.fim then
		if d.golpe and c.golpes > 1 and not d.fala and not c.livre then
			Fx.comic(alto + Vector3.new(0, 2, 0), `{d.golpe} de {c.golpes}`, cor, 0.7, 0.6)
		end
		return
	end
	if c.ato ~= "nota" then
		Fx.comic(alto + Vector3.new(0, 2.4, 0), c.grito, cor, 1, 1)
	end
	local soltar = function()
		if c.some then
			Fx.puff(at - Vector3.new(0, 2, 0), 8)
			Fx.shapes(alto, caco[1], cor, 20, Color3.new(1, 1, 1))
			Audio.at("trinca3", at, { volume = 0.8, pitch = 0.75 })
		end
		if c.ato == "cabeca" then
			bolaDeNeve(alto + Vector3.new(0, 1, 0), d.userId)
		elseif c.ato == "chifra" then
			Audio.at("v_capivara3", at, { volume = 1, pitch = 0.7 })
		elseif c.ato == "susto" then
			Audio.at("v_gatochoque3", at, { volume = 0.9, pitch = 1.15 })
		end
		if typeof(d.caem) == "table" then
			for _, k in d.caem do
				cai(k.id, k.achado, if m:GetAttribute("Arvore") then Mundo.colhe(m) else alto, k.to)
			end
		elseif d.azar then
			Fx.comic(alto + Vector3.new(0, 1, 0), d.azar, Color3.fromRGB(190, 190, 200), 0.8, 1.4)
		end
	end
	if longe then
		soltar()
	else
		v.aoSoltar = soltar
	end
	if v.some then
		v.volta = 0
		local volta = os.clock() + (d.espera or 60) - 1
		-- as que andaram voltam para casa enquanto estão sumidas
		task.delay(v.ato.dur + 0.05, function()
			if vivos[m] == v and v.some then
				if typeof(d.casa) == "CFrame" then
					v.base = d.casa
					v.foot = CFrame.new(d.casa.X, d.casa.Y - v.size.Y / 2, d.casa.Z)
				end
				v.part.LocalTransparencyModifier = 1
				v.part.CanCollide = false
				v.volta = volta
			end
		end)
	end
end

------------------------------------------------------------------ o que o achado faz com a pessoa
local efeitos: { [string]: { solta: () -> (), ate: number } } = {}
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
local function onEfeito(d: { [string]: any })
	local pl = Players:GetPlayerByUserId(d.userId)
	local char = pl and pl.Character
	local cab = char and char:FindFirstChild("Head")
	if not cab or not cab:IsA("BasePart") then
		return
	end
	local segs = d.segundos or 8
	local chave = `{d.userId}{d.kind}`
	if efeitos[chave] then
		efeitos[chave].solta()
	end
	local pecas: { Instance } = {}
	local function ponto(p: Vector3): Attachment
		local a = Instance.new("Attachment")
		a.Position = p * cab.Size
		a.Parent = cab
		table.insert(pecas, a)
		return a
	end
	if d.kind == "pimenta" then
		-- fogo pela boca, para a frente, em golfadas; fumaça pelas orelhas
		local b = ponto(Vector3.new(0, -0.15, -0.55))
		emissor(b, "chama", Color3.fromRGB(255, 120, 30), { Rate = 34, Speed = NumberRange.new(13, 19), Lifetime = NumberRange.new(0.3, 0.5), EmissionDirection = Enum.NormalId.Front, SpreadAngle = Vector2.new(9, 9), LightEmission = 0.7, Size = NumberSequence.new(0.5, 2.1), Transparency = NumberSequence.new(0.05, 1), LockedToPart = false })
		for _, x in { -0.55, 0.55 } do
			emissor(ponto(Vector3.new(x, 0.1, 0)), "fumaca", Color3.new(1, 1, 1), { Rate = 9, Speed = NumberRange.new(5, 7), Lifetime = NumberRange.new(0.5, 0.8), EmissionDirection = if x < 0 then Enum.NormalId.Left else Enum.NormalId.Right, Size = NumberSequence.new(0.3, 1.3), Transparency = NumberSequence.new(0.2, 1) })
		end
		Audio.at("aura_estoura", cab.Position, { volume = 0.8, pitch = 1.2 })
		Fx.comic(cab.Position + Vector3.new(0, 2.4, 0), "ARDEEEU!", Color3.fromRGB(255, 80, 30), 1.1, 1.2)
	elseif d.kind == "cebola" then
		-- dois chafarizes de lágrima que caem de verdade
		for _, x in { -0.2, 0.2 } do
			emissor(ponto(Vector3.new(x, 0.08, -0.52)), "gota", Color3.fromRGB(140, 214, 255), { Rate = 16, Speed = NumberRange.new(5, 8), Lifetime = NumberRange.new(0.7, 1), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(24, 24), Acceleration = Vector3.new(0, -34, 0), Size = NumberSequence.new(0.42, 0.3), Transparency = NumberSequence.new(0) })
		end
		Fx.comic(cab.Position + Vector3.new(0, 2.4, 0), "BUÁÁÁ!", Color3.fromRGB(120, 200, 255), 1, 1.2)
	elseif d.kind == "garapa" then
		emissor(ponto(Vector3.new(0, -1.6, 0.5)), "gota", Color3.fromRGB(200, 226, 90), { Rate = 12, Speed = NumberRange.new(2, 4), Lifetime = NumberRange.new(0.5, 0.8), EmissionDirection = Enum.NormalId.Back, SpreadAngle = Vector2.new(30, 30), Size = NumberSequence.new(0.7, 0), Transparency = NumberSequence.new(0.1, 1) })
		Audio.at("p_agua2", cab.Position, { volume = 0.8, pitch = 1.3 })
		Fx.comic(cab.Position + Vector3.new(0, 2.4, 0), "GLUB! QUE CALDO!", Color3.fromRGB(180, 210, 70), 0.9, 1.2)
	elseif d.kind == "alho" then
		emissor(ponto(Vector3.new(0, 0.2, 0)), "fumaca", Color3.fromRGB(206, 226, 150), { Rate = 5, Speed = NumberRange.new(1, 2), Lifetime = NumberRange.new(1.2, 2), SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(0.5, 1.8), Transparency = NumberSequence.new(0.45, 1) })
	end
	local e = { ate = os.clock() + segs, solta = function() end }
	e.solta = function()
		efeitos[chave] = nil
		for _, p in pecas do
			local em = p:FindFirstChildOfClass("ParticleEmitter")
			if em then
				em.Enabled = false
			end
			game:GetService("Debris"):AddItem(p, 2)
		end
	end
	efeitos[chave] = e
	task.delay(segs, function()
		if efeitos[chave] == e then
			e.solta()
		end
	end)
end

------------------------------------------------------------------ cair em cima: cogumelo e feijão pulador
local function ligaPulo(char: Model)
	local hum = char:WaitForChild("Humanoid", 10)
	local root = char:WaitForChild("HumanoidRootPart", 10)
	if not hum or not hum:IsA("Humanoid") or not root or not root:IsA("BasePart") then
		return
	end
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Exclude
	ray.FilterDescendantsInstances = { char }
	hum.StateChanged:Connect(function(_, novo)
		if novo ~= Enum.HumanoidStateType.Landed then
			return
		end
		local hit = Workspace:Raycast(root.Position, Vector3.new(0, -7, 0), ray)
		local forca = hit and Cfg.Pula[hit.Instance.Name]
		if not hit or not forca or char:GetAttribute("Ragdolled") then
			return
		end
		local m = hit.Instance :: BasePart
		if m.Name ~= "cogumelo_plantado" then -- esse é de passagem: some sozinho, não pode entrar na lista das plantas
			local v = comeca(m, "tampa", Vector3.xAxis)
			v.q = 1
		end
		task.defer(function()
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			local vel = root.AssemblyLinearVelocity
			root.AssemblyLinearVelocity = Vector3.new(vel.X * 1.15, forca, vel.Z * 1.15)
		end)
		Audio.at("bate_borracha", hit.Position, { volume = 0.9, pitch = 1.25, vary = 0.1 })
		Fx.shapes(hit.Position, "bolha", Color3.fromRGB(255, 150, 120), 8)
		Fx.comic(hit.Position + Vector3.new(0, 3, 0), "BOING!", Color3.fromRGB(255, 120, 90), 0.9, 0.7)
	end)
end

-- o gato do motor: o corpo sobe e desce devagar e de tempo em tempo escapa um "z". Só para quem está perto
local gato: BasePart? = nil
local gatoSize, gatoCF = UM, CFrame.identity
local gatoZ, gatoPasso = 0, 0
local function dorme(agora: number)
	if agora < gatoPasso then
		return
	end
	gatoPasso = agora + 0.05
	local g = gato
	if not g or not g.Parent then
		gatoPasso = agora + 2
		local q = Workspace:FindFirstChild("Quintal")
		local achou = q and q:FindFirstChild("gatomotor")
		if achou and achou:IsA("BasePart") then
			gato, gatoSize, gatoCF = achou, achou.Size, achou.CFrame
		end
		return
	end
	if vivos[g] then
		gatoZ = agora + 5 -- acabou de acordar: demora a roncar de novo
		return
	end
	local cam = Workspace.CurrentCamera
	if not cam or (cam.CFrame.Position - gatoCF.Position).Magnitude > 90 then
		return
	end
	local r = 0.035 * math.sin(agora * 1.9)
	g.Size = gatoSize * Vector3.new(1 + r * 0.4, 1 + r, 1 + r * 0.6)
	g.CFrame = gatoCF + Vector3.new(0, gatoSize.Y * r * 0.5, 0)
	if agora > gatoZ then
		gatoZ = agora + 2.6
		Fx.zzz(gatoCF.Position + gatoCF.RightVector * -2 + Vector3.new(0, 2.4, 0))
	end
end

function Mexe.init()
	folder = Instance.new("Folder")
	folder.Name = "Achados"
	folder.Parent = Workspace
	Fx.on("prop", onProp)
	Fx.on("cata", onCata)
	Fx.on("madura", onMadura)
	Fx.on("efeito", onEfeito)
end

function Mexe.start()
	local eu = Players.LocalPlayer
	if eu then
		eu.CharacterAdded:Connect(ligaPulo)
		if eu.Character then
			task.spawn(ligaPulo, eu.Character)
		end
	end
	RunService.PreRender:Connect(function()
		local t = os.clock()
		anima(t)
		desenha(t)
		dorme(t)
	end)
end

Mexe._prop = onProp
Mexe._efeito = onEfeito
Mexe._anima = anima
Mexe._dorme = dorme
Mexe._desenha = desenha
Mexe._cai = cai
Mexe.trilha = trilha
Mexe._chao = chao
Mexe._vivos = vivos

return Mexe

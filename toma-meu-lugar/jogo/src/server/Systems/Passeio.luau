--!strict
-- Faz os moradores saírem de casa. Procura um caminho livre para cada um na hora em que o mundo fica pronto e depois
-- só decide: sai, para (alguém chegou perto ou puxou conversa), segue, volta. Ninguém atravessa parede nem prende gente.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Rotina = require(ReplicatedStorage.Shared.Rotina)
local Plantio = require(script.Parent.Parent.World.Plantio)
local Moradores = require(script.Parent.Moradores)

local Passeio = {}

type Quem = {
	id: string, jeito: Rotina.Jeito, model: Model, caixa: BasePart, meio: CFrame, casa: CFrame,
	pontos: { Vector3 }, total: number, fim: CFrame, andar: Rotina.Andar, proxima: number, indo: boolean,
}
local gente: { [string]: Quem } = {}
Passeio.gente = gente
local rng = Random.new()

------------------------------------------------------------------ caminho
local o = OverlapParams.new()
o.FilterType = Enum.RaycastFilterType.Exclude
local function livre(p: Vector3, corpo: Vector3): boolean
	for _, q in Workspace:GetPartBoundsInBox(CFrame.new(p + Vector3.new(0, corpo.Y / 2 + 0.9, 0)), Vector3.new(corpo.X + 1.4, corpo.Y - 0.6, corpo.Z + 1.4), o) do
		if q.CanCollide then
			return false
		end
	end
	return true
end
local function seco(x: number, z: number): boolean
	return Continente.water(x, z, Continente.height(x, z)) == nil
end

-- pontos do chão de A até B, ou nada se algo estiver no caminho
local function reta(a: Vector3, b: Vector3, corpo: Vector3, desdeStuds: number): { Vector3 }?
	local passos = math.max(1, math.ceil((Vector3.new(b.X - a.X, 0, b.Z - a.Z)).Magnitude / 2))
	local l = { a }
	for i = 1, passos do
		local q = a:Lerp(b, i / passos)
		local g = Plantio.ground(q.X, q.Z)
		if math.abs(g.Y - l[#l].Y) > 1.3 or not seco(g.X, g.Z) then
			return nil
		end
		if i * 2 >= desdeStuds and not livre(g, corpo) then
			return nil
		end
		table.insert(l, g)
	end
	return l
end

function Passeio.caminho(casa: CFrame, j: Rotina.Jeito, corpo: Vector3, ignora: { Instance }): { Vector3 }?
	o.FilterDescendantsInstances = ignora
	local a = casa.Position
	if j.agua then
		-- direto para a frente, onde o rio está
		local l = { a }
		for i = 1, math.ceil(j.longe) do
			local q = casa * Vector3.new(0, 0, -i)
			local h = Continente.height(q.X, q.Z)
			local n = Continente.water(q.X, q.Z, h)
			local y = if n then math.min(l[#l].Y, math.max(h - 3.2, n - 3.9)) else h -- só o chapéu e os olhos ficam de fora
			table.insert(l, Vector3.new(q.X, if n then math.max(y, l[#l].Y - 0.75) else y, q.Z))
			if i > 4 and not livre(Vector3.new(q.X, math.max(h, n or h), q.Z), corpo) then
				return nil
			end
		end
		return l
	end
	local best: { Vector3 }?, nota = nil, math.huge
	for _, k in { 1, 0.8, 0.6, 0.45 } do
		for i = 0, 23 do
			local ang = i / 24 * 6.283
			local alvo = a + Vector3.new(math.cos(ang), 0, math.sin(ang)) * j.longe * k
			local via = Continente.road(alvo.X, alvo.Z)
			if via < 7 then
				continue -- não para no meio da estrada
			end
			local valor = (1 - k) * 60 + (if j.estrada then math.abs(via - 11) * 1.5 else 0) + rng:NextNumber() * 6
			if valor < nota then
				local l = reta(a, Plantio.ground(alvo.X, alvo.Z), corpo, math.max(corpo.X, corpo.Z) * 0.5 + 1)
				if l then
					best, nota = l, valor
				end
			end
		end
	end
	return best
end

------------------------------------------------------------------ onde está agora
local function agora(): number
	return Workspace:GetServerTimeNow()
end
function Passeio.onde(id: string): Vector3?
	local g = gente[id]
	if not g then
		return nil
	end
	return (Rotina.ponto(g.pontos, Rotina.quanto(g.andar, g.jeito.vel, g.total, agora())))
end

local function muda(g: Quem, s: number, dir: number)
	g.andar = { s = s, t = agora(), dir = dir }
	g.model:SetAttribute("Andar", Rotina.andarTexto(g.andar))
end

-- quem está mais perto do morador (no chão)
local function maisPerto(p: Vector3): number
	local d = math.huge
	for _, pl in Players:GetPlayers() do
		local r = pl.Character and (pl.Character :: Model):FindFirstChild("HumanoidRootPart")
		if r and r:IsA("BasePart") then
			d = math.min(d, ((r.Position - p) * Vector3.new(1, 0, 1)).Magnitude + math.max(0, math.abs(r.Position.Y - p.Y) - 8))
		end
	end
	return d
end
Passeio._maisPerto = maisPerto

-- conversou: fica onde está mais um tempo
function Passeio.segura(id: string, segundos: number)
	local g = gente[id]
	if g then
		if g.andar.dir ~= 0 then
			muda(g, Rotina.quanto(g.andar, g.jeito.vel, g.total, agora()), 0)
		end
		g.proxima = math.max(g.proxima, agora() + segundos)
	end
end

-- um passo da decisão. `perto` entra de fora para o teste poder fingir gente
function Passeio.decide(g: Quem, t: number, perto: number, noite: boolean)
	local s = Rotina.quanto(g.andar, g.jeito.vel, g.total, t)
	local dir = g.andar.dir
	local numaPonta = s <= 0.01 or s >= g.total - 0.01
	if dir ~= 0 then
		if numaPonta then
			-- chegou: só fica sólido se não tiver ninguém em cima
			muda(g, if s < 1 then 0 else g.total, 0)
			g.proxima = t + (if s < 1 then g.jeito.casa else g.jeito.la) * rng:NextNumber(0.8, 1.3)
			g.indo = false
		elseif perto < 6.5 then
			muda(g, s, 0) -- dá passagem
			g.proxima = t + 2.5
			g.indo = dir > 0
		end
	elseif t >= g.proxima then
		if not numaPonta then
			if perto > 8 then
				muda(g, s, if g.indo and not (noite and g.jeito.dorme) then 1 else -1)
			end
		elseif s > 1 then
			if perto > 9 then
				g.indo = false
				muda(g, s, -1)
			end
		elseif perto > 13 and not (noite and g.jeito.dorme) then
			g.indo = true
			muda(g, s, 1)
		end
	end
	-- a caixa invisível (conversa e batida) acompanha; andando, não empurra ninguém
	local parado = g.andar.dir == 0
	local em = Rotina.quanto(g.andar, g.jeito.vel, g.total, t)
	if not parado or (g.caixa:GetAttribute("Em") :: any) ~= em then
		local p, d = Rotina.ponto(g.pontos, em)
		local cf = if em <= 0.01 then g.casa elseif em >= g.total - 0.01 then g.fim else CFrame.lookAt(p, p + Vector3.new(d.X, 0, d.Z) * (if g.indo then 1 else -1))
		g.caixa.CFrame = cf * g.meio
		g.caixa:SetAttribute("Em", em)
	end
	local solido = parado and (g.caixa.CanCollide or perto > math.max(g.caixa.Size.X, g.caixa.Size.Z) / 2 + 2.5)
	if g.caixa.CanCollide ~= solido then
		g.caixa.CanCollide = solido
	end
end

function Passeio.init()
	local pasta = Workspace:FindFirstChild("Moradores")
	local ignora: { Instance } = { Workspace.Terrain }
	for id, posto in Moradores.postos do
		local j = Rotina.JEITO[id]
		local caixa = posto.model.PrimaryPart
		if not j or not caixa then
			continue
		end
		-- a própria caixa não conta como parede; a dos vizinhos conta
		local corpo = posto.def.corpo * posto.def.tam
		local pontos = Passeio.caminho(posto.frame, j, if id == "zefa" or id == "caldo" then Vector3.new(3, corpo.Y, 3) else corpo, { ignora[1], posto.model })
		if not pontos then
			continue -- mora apertado: fica em casa
		end
		local ultimo, antes = pontos[#pontos], pontos[#pontos - 1]
		local dir = (ultimo - antes) * Vector3.new(1, 0, 1)
		if j.olha == "centro" then
			dir = ultimo * Vector3.new(-1, 0, -1)
		elseif j.estrada then
			local menor = math.huge
			for k = 0, 23 do
				local b = Vector3.new(math.cos(k / 24 * 6.283), 0, math.sin(k / 24 * 6.283))
				local via = Continente.road(ultimo.X + b.X * 9, ultimo.Z + b.Z * 9)
				if via < menor then
					menor, dir = via, b
				end
			end
		end
		local g: Quem = {
			id = id, jeito = j, model = posto.model, caixa = caixa, casa = posto.frame, meio = posto.frame:ToObjectSpace(caixa.CFrame),
			pontos = pontos, total = Rotina.comprimento(pontos), fim = CFrame.lookAt(ultimo, ultimo + dir), andar = { s = 0, t = 0, dir = 0 },
			proxima = agora() + j.casa * rng:NextNumber(0.3, 1.2), indo = false,
		}
		gente[id] = g
		posto.model:SetAttribute("Rota", Rotina.escreve(pontos))
		posto.model:SetAttribute("Fim", g.fim)
		posto.model:SetAttribute("Andar", Rotina.andarTexto(g.andar))
	end
	if not pasta then
		warn("[Passeio] moradores ainda não estão no mundo")
	end
	Moradores.onde = Passeio.onde
	Moradores.conversou = function(id: string)
		Passeio.segura(id, 14)
	end
end

function Passeio.start()
	while true do
		task.wait(0.2)
		local t = agora()
		local noite = Ceu.isNight(Ceu.now())
		for _, g in gente do
			local p = Rotina.ponto(g.pontos, Rotina.quanto(g.andar, g.jeito.vel, g.total, t))
			Passeio.decide(g, t, maisPerto(p), noite)
		end
	end
end

return Passeio

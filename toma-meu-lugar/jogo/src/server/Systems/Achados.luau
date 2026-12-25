--!strict
-- Soco no cenário e o que ele solta. O cliente só diz "soquei"; aqui se decide qual coisa estava na frente,
-- se já encheu de novo, o que cai e quem pegou. Pegar é passar por cima: o servidor mede a distância.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Mexe = require(ReplicatedStorage.Shared.Mexe)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Arquipelago = require(script.Parent.Parent.World.Arquipelago)
local Plantio = require(script.Parent.Parent.World.Plantio)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)
local Viagem = require(script.Parent.Viagem)

local Achados = {}
local rng = Random.new()

type Alvo = { at: Vector3, r: number, model: BasePart, ready: number, tree: boolean?, gol: CFrame? }
type Estado = { golpes: number, ultimo: number, casa: CFrame?, chao: Vector3?, final: CFrame?, pago: number? }
type Caido = { id: number, achado: string, at: Vector3, dono: Player, nasceu: number }

local estados: { [BasePart]: Estado } = {}
local caidos: { [number]: Caido } = {}
local quantos: { [Player]: number } = {}
local cantigas: { [Player]: { ate: number, tocados: { BasePart } } } = {}
local boost: { [Player]: { ate: number, k: number } } = {}
local lerdo: { [Player]: { ate: number, k: number } } = {}
local serie = 0
local MAX_NO_CHAO = 14 -- por pessoa

local function fx(kind: string, d: { [string]: any })
	Net.event("Fx"):FireAllClients(kind, d)
end

-- quanto a pessoa está mais rápida agora (pimenta, garapa) ou mais lenta (cebola)
function Achados.pressa(player: Player): number
	local b = boost[player]
	local l = lerdo[player]
	local t = os.clock()
	return (if b and b.ate > t then b.k else 1) * (if l and l.ate > t then l.k else 1)
end

-- cebola: chorando ninguém corre
function Achados.trava(player: Player, s: number, k: number)
	lerdo[player] = { ate = os.clock() + s, k = k }
end

-- quem mora no mapa também empresta perna (vento do Toninho, garapa da Dirce)
function Achados.acelera(player: Player, s: number, k: number)
	local b = boost[player]
	if b and b.ate > os.clock() and b.k > k then
		k = b.k
	end
	boost[player] = { ate = os.clock() + s, k = k }
end

------------------------------------------------------------------ cair no chão
function Achados.solta(player: Player, achado: string, from: Vector3, longe: number?): { [string]: any }?
	if not Mexe.Achados[achado] or (quantos[player] or 0) >= MAX_NO_CHAO then
		return nil
	end
	local a = rng:NextNumber(0, 6.283)
	local d = (longe or 0) + rng:NextNumber(4, 6.5)
	local to = Plantio.ground(from.X + math.cos(a) * d, from.Z + math.sin(a) * d)
	if math.abs(to.Y - from.Y) > 12 then
		to = Vector3.new(to.X, from.Y - 2.5, to.Z) -- beirada de barranco: não some lá embaixo
	end
	serie += 1
	caidos[serie] = { id = serie, achado = achado, at = to, dono = player, nasceu = os.clock() }
	quantos[player] = (quantos[player] or 0) + 1
	return { id = serie, achado = achado, to = to }
end

local function some(c: Caido)
	caidos[c.id] = nil
	quantos[c.dono] = math.max(0, (quantos[c.dono] or 1) - 1)
end

local function pega(player: Player, c: Caido)
	local def = Mexe.Achados[c.achado]
	local p = PlayerData.get(player)
	if not def or not p then
		return
	end
	some(c)
	local novo = p.achados[c.achado] == nil
	p.achados[c.achado] = math.min(999, (p.achados[c.achado] or 0) + 1)
	Economy.addCoins(player, def.moedas, def.nome, c.at)
	if def.forca then
		Economy.addForce(player, def.forca)
	end
	if def.ficha then
		Economy.addFicha(player, 1, def.nome)
	elseif novo then
		Economy.addFicha(player, 1, `Achado novo: {def.nome}`)
	end
	if def.corre then
		if def.corre[2] < 1 then
			Achados.trava(player, def.corre[1], def.corre[2])
		else
			Achados.acelera(player, def.corre[1], def.corre[2])
		end
	end
	-- caderno de frutas: conta quantas árvores a pessoa já provou; a última paga a festa, uma vez só
	local provou, festa = 0, false
	if table.find(Mexe.Pomar, c.achado) then
		for _, id in Mexe.Pomar do
			provou += if p.achados[id] ~= nil then 1 else 0
		end
		if provou >= #Mexe.Pomar and p.achados._pomar == nil then
			p.achados._pomar = 1
			festa = true
			Economy.addFicha(player, Mexe.POMAR_FICHAS, "Provou todas as frutas!")
			Economy.addCoins(player, Mexe.POMAR_MOEDAS, "Caderno de frutas completo", c.at)
		end
	end
	PlayerData.markChanged(player)
	fx("cata", { id = c.id, userId = player.UserId, achado = c.achado, novo = novo, provou = if novo then provou else 0, festa = festa })
end

-- fruta madura cai sozinha: de tempos em tempos, numa árvore perto de cada pessoa
local proxima: { [Player]: number } = {}
local function madura(player: Player, t: number): number?
	local r = player.Character and (player.Character :: Model):FindFirstChild("HumanoidRootPart")
	if not r or not r:IsA("BasePart") then
		return nil
	end
	local perto: { Alvo } = {}
	for _, props in { Arquipelago.props :: { Alvo }, Plantio.props :: { Alvo } } do
		for _, pr in props do
			local dx, dz = pr.at.X - r.Position.X, pr.at.Z - r.Position.Z
			if pr.tree and math.abs(dx) < 70 and math.abs(dz) < 70 and t >= pr.ready then
				local c = Mexe.Coisas[pr.model.Name]
				if c and c.solta then
					table.insert(perto, pr)
				end
			end
		end
	end
	if #perto == 0 then
		return nil
	end
	local pr = perto[rng:NextInteger(1, #perto)]
	local achado = Mexe.Coisas[pr.model.Name].solta :: string
	local k = Achados.solta(player, achado, pr.at, pr.r + 1)
	if k then
		fx("madura", { model = pr.model, at = pr.at, id = k.id, achado = achado, to = k.to })
		return k.id
	end
	return nil
end
local function pomar()
	local t = os.clock()
	for _, pl in Players:GetPlayers() do
		local q = proxima[pl]
		if not q then
			proxima[pl] = t + rng:NextNumber(5, 12)
		elseif t > q then
			proxima[pl] = t + rng:NextNumber(Mexe.MADURA[1], Mexe.MADURA[2])
			madura(pl, t)
		end
	end
end

local function passo()
	local t = os.clock()
	for _, c in caidos do
		local idade = t - c.nasceu
		if idade > Mexe.VIDA or not c.dono.Parent then
			some(c)
			continue
		end
		if idade < 0.8 then
			continue
		end
		local melhor: Player? = nil
		local perto = 5.5
		for _, pl in if idade < Mexe.DONO then { c.dono } else Players:GetPlayers() do
			local r = pl.Character and (pl.Character :: Model):FindFirstChild("HumanoidRootPart")
			if r and r:IsA("BasePart") then
				local d = r.Position - c.at
				local h = Vector3.new(d.X, 0, d.Z).Magnitude
				if h < perto and math.abs(d.Y) < 9 then
					melhor, perto = pl, h
				end
			end
		end
		if melhor then
			pega(melhor, c)
		end
	end
end

------------------------------------------------------------------ a pedra que sabe das coisas
local LADOS = { "pro lado do sol nascente", "pro sul", "pro lado do sol se pôr", "pro norte" }
local function dica(from: Vector3, falas: { string }): (string, Vector3?)
	local best, bd = nil :: Nests.Item?, math.huge
	for _, it in Nests.eggTargets() do
		if it.state == "ground" then
			local d = (it.model:GetPivot().Position - from).Magnitude
			if d < bd and d > 12 then
				best, bd = it, d
			end
		end
	end
	if not best then
		return "Hoje não vi ovo nenhum. Volta mais tarde.", nil
	end
	local at = best.model:GetPivot().Position
	local d = at - from
	local lado = if math.abs(d.X) > math.abs(d.Z) then (if d.X > 0 then LADOS[1] else LADOS[3]) else (if d.Z > 0 then LADOS[2] else LADOS[4])
	local ovo = Ovos.get(best.id)
	local s = falas[rng:NextInteger(1, #falas)]
	s = string.gsub(s, "{lado}", lado)
	s = string.gsub(s, "{n}", tostring(math.max(1, math.floor(bd / 3 + 0.5))))
	s = string.gsub(s, "{ovo}", if ovo then ovo.name else "ovo")
	return s, at
end

------------------------------------------------------------------ o soco
local function mira(from: Vector3, look: Vector3, t: number): Alvo?
	local best: Alvo? = nil
	local bd = math.huge
	for _, props in { Arquipelago.props :: { Alvo }, Plantio.props :: { Alvo } } do
		for _, pr in props do
			local dx, dz = pr.at.X - from.X, pr.at.Z - from.Z
			if math.abs(dx) > 40 or math.abs(dz) > 40 then
				continue
			end
			local c = Mexe.Coisas[pr.model.Name]
			if c and c.some and t < pr.ready then
				continue -- estourou e ainda não brotou de novo
			end
			local d = Vector3.new(dx, 0, dz)
			local gap = d.Magnitude - pr.r
			if gap < 6 and gap < bd and math.abs(pr.at.Y - from.Y) < 14 and (d.Magnitude < 1 or d.Unit:Dot(look) > 0.2) then
				best, bd = pr, gap
			end
		end
	end
	return best
end

local function melodia(player: Player, m: BasePart, t: number): number
	local q = cantigas[player]
	if not q or t > q.ate then
		q = { ate = 0, tocados = {} }
		cantigas[player] = q
	end
	if table.find(q.tocados, m) then
		return -#q.tocados -- mesma nota: não conta
	end
	table.insert(q.tocados, m)
	q.ate = t + Mexe.TEMPO_MELODIA
	return #q.tocados
end

local function empurra(alvo: Alvo, e: Estado, dir: Vector3, passos: number): Vector3?
	local to = alvo.at + dir * passos
	local g = Plantio.ground(to.X, to.Z)
	local base = Plantio.ground(alvo.at.X, alvo.at.Z)
	if math.abs(g.Y - base.Y) > 3.5 then
		return nil
	end
	local move = Vector3.new(to.X - alvo.at.X, g.Y - base.Y, to.Z - alvo.at.Z)
	e.casa = e.casa or alvo.model.CFrame
	e.chao = e.chao or alvo.at
	alvo.at += move
	-- dois socos seguidos: o segundo parte de onde o primeiro ainda vai parar
	local final = (e.final or alvo.model.CFrame) + move
	e.final = final
	-- o cliente desenha o caminho; o servidor confirma onde parou
	task.delay(0.95, function()
		if e.final ~= final then
			return
		end
		e.final = nil
		if alvo.model.Parent and e.casa then
			alvo.model.CFrame = final
		end
	end)
	return move
end

-- Futebol de meia: passou da linha entre as traves é gol; longe demais, a bola volta para a marca do pênalti.
local TRAVE, FUNDO, LONGE = 7.6, 5, 34
local function jogada(player: Player, alvo: Alvo, e: Estado, d: { [string]: any }, t: number)
	local gol, casa, chao = alvo.gol, e.casa, e.chao
	if not gol or not casa or not chao then
		return
	end
	local p = gol:PointToObjectSpace(alvo.at)
	d.gol = math.abs(p.X) < TRAVE and p.Z > -1.5 and p.Z < FUNDO
	d.fora = not d.gol and (alvo.at - chao).Magnitude > LONGE
	if not d.gol and not d.fora then
		return
	end
	if d.gol and t > (e.pago or 0) then
		e.pago = t + 45 -- gol vale sempre; moeda, uma vez a cada 45 s
		d.coins = Economy.addCoins(player, 8 + Economy.feito(player, "soco"), "Gol", alvo.at)
	end
	alvo.ready = t + 3
	task.delay(2.4, function()
		e.casa, e.chao, e.final = nil, nil, nil
		if alvo.model.Parent then
			alvo.model.CFrame = casa
			alvo.at = chao
		end
	end)
end

function Achados.soco(player: Player, from: Vector3, look: Vector3): boolean
	local t = os.clock()
	local alvo = mira(from, look, t)
	if not alvo then
		return false
	end
	local m = alvo.model
	local c = Mexe.Coisas[m.Name]
	local flat = (alvo.at - from) * Vector3.new(1, 0, 1)
	local dir = if flat.Magnitude > 0.1 then flat.Unit else look
	local d: { [string]: any } = { model = m, at = alvo.at, userId = player.UserId, dir = dir, coins = 0 }
	Economy.addForce(player, 1)
	Economy.progress(player, "hit") -- caixa, cacto, bode, árvore: soco que acerta é soco que conta
	if not c then
		if t > alvo.ready then
			alvo.ready = t + (if alvo.tree then 40 else 20)
			d.coins = Economy.addCoins(player, (if alvo.tree then rng:NextInteger(1, 3) else rng:NextInteger(3, 9)) + Economy.feito(player, "soco"), "Soco", alvo.at)
		end
		fx("prop", d)
		return true
	end
	if t < alvo.ready then
		d.vazio = true -- só treme: ainda está enchendo
		fx("prop", d)
		return true
	end
	local e: Estado = estados[m] or { golpes = 0, ultimo = 0, casa = nil, chao = nil }
	estados[m] = e
	if t - e.ultimo > 20 then
		e.golpes = 0
	end
	e.ultimo = t
	e.golpes += 1
	d.golpe, d.total = e.golpes, c.golpes
	if c.ato == "nota" then
		local n = melodia(player, m, t)
		d.nota = n
		if n < Mexe.MELODIA then
			fx("prop", d)
			return true
		end
		cantigas[player] = nil
	elseif e.golpes < c.golpes then
		if c.anda then
			d.move = empurra(alvo, e, dir, c.anda)
			if c.livre then
				e.golpes = 1
				jogada(player, alvo, e, d, t)
			end
		end
		if c.falas and c.ato ~= "resmungo" then
			d.fala = c.falas[(e.golpes - 1) % #c.falas + 1]
		end
		fx("prop", d)
		return true
	end
	-- completou
	e.golpes = 0
	alvo.ready = t + c.espera
	d.fim, d.espera = true, c.espera
	if c.moedas then
		d.coins = Economy.addCoins(player, c.moedas + rng:NextInteger(0, math.ceil(c.moedas * 0.4)) + Economy.feito(player, "soco"), "Achou", alvo.at)
	end
	if c.solta then
		if not c.chance or rng:NextNumber() < c.chance then
			local lista = {}
			for _ = 1, c.n or 1 do
				table.insert(lista, Achados.solta(player, c.solta, alvo.at, alvo.r * 0.6))
			end
			d.caem = lista
		else
			d.azar = c.azar
		end
	end
	if c.ato == "resmungo" and c.falas then
		d.fala, d.alvo = dica(alvo.at, c.falas)
	elseif c.falas then
		d.fala = c.falas[rng:NextInteger(1, #c.falas)]
	end
	if c.ato == "chifra" then
		-- três socos e ele devolve
		local char = player.Character
		task.delay(0.62, function()
			if char and char.Parent and player.Character == char and not char:GetAttribute("Ragdolled") then
				local r = char:FindFirstChild("HumanoidRootPart")
				if r and r:IsA("BasePart") and (r.Position - alvo.at).Magnitude < alvo.r + 12 then
					Viagem.knock(player, char, -dir * 46 + Vector3.new(0, 40, 0))
				end
			end
		end)
	end
	local casa, chao = e.casa, e.chao
	if casa and chao then
		-- volta para o lugar de origem enquanto está sumido
		e.casa, e.chao, e.final = nil, nil, nil
		d.casa = casa
		task.delay(c.espera * 0.6, function()
			if m.Parent then
				m.CFrame = casa
				alvo.at = chao
			end
		end)
	end
	Economy.progress(player, "mexe")
	fx("prop", d)
	return true
end

function Achados.init()
	Players.PlayerRemoving:Connect(function(player)
		cantigas[player] = nil
		boost[player] = nil
		lerdo[player] = nil
		proxima[player] = nil
		for _, c in caidos do
			if c.dono == player then
				caidos[c.id] = nil
			end
		end
		quantos[player] = nil
	end)
end

function Achados.start()
	while true do
		task.wait(0.15)
		passo()
		pomar()
	end
end

Achados._passo = passo
Achados._madura = madura
Achados._pega = pega
Achados._caidos = caidos
Achados._mira = mira
Achados._dica = dica

return Achados

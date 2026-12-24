--!strict
-- Os marcos do mapa valendo: descobrir cada um, a brincadeira de cada um e o pagamento.
-- O celular só pede; quem confere distância, tempo e resultado é aqui. Moedas voltam a cair a cada DESCANSO segundos
-- por marco, e a ficha é uma por dia em cada um (sair e entrar de novo não zera nada: fica no progresso).

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Gruta = require(ReplicatedStorage.Shared.Gruta)
local Marcos = require(ReplicatedStorage.Shared.Marcos)
local Net = require(ReplicatedStorage.Shared.Net)
local Obra = require(script.Parent.Parent.World.Marcos)
local Util = require(script.Parent.Parent.Lib.Util)
local Economy = require(script.Parent.Economy)
local Moradores = require(script.Parent.Moradores)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)
local Viagem = require(script.Parent.Viagem)
local World = require(script.Parent.World)

local M = {}

local C = Config.Colors
local FLAT = Vector3.new(1, 0, 1)
local PAGA = 90 -- moedas de base; o resto acompanha o ninho (Config.Feitos.marco)

-- relógios trocáveis nos testes
M._agora = function(): number
	return Workspace:GetServerTimeNow()
end
M._data = function(): number
	return os.time()
end
M._rel = function(): number
	return os.clock()
end
M._gente = function(): { Player }
	return Players:GetPlayers()
end

local frames: { [string]: CFrame } = {}
for _, m in Marcos.List do
	frames[m.id] = Marcos.frame(m)
end

type Corpo = { player: Player, model: Model, root: BasePart }
local function corpo(player: Player): Corpo?
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if char and root and root:IsA("BasePart") and hum and hum.Health > 0 then
		return { player = player, model = char, root = root }
	end
	return nil
end
local function livre(b: Corpo): boolean
	return not b.model:GetAttribute("Ragdolled") and not Nests.isCarrying(b.model)
end
local function aqui(b: Corpo, id: string): Vector3
	return (frames[id]:PointToObjectSpace(b.root.Position))
end
local function fx(d: { [string]: any })
	Net.event("Fx"):FireAllClients("marco", d)
end
local function so(player: Player, d: { [string]: any })
	Net.event("Fx"):FireClient(player, "marco", d)
end

------------------------------------------------------------------ pagamento
-- devolve moedas e fichas; zero e zero se ainda está descansando
function M.paga(player: Player, id: string, motivo: string): (number, number)
	local p = PlayerData.get(player)
	if not p or not Marcos.get(id) then
		return 0, 0
	end
	local t = M._data()
	local antes = p.marcos[id] or 0
	if t - antes < Marcos.DESCANSO and antes > 1 then
		return 0, 0
	end
	local b = corpo(player)
	local ficha = if math.floor(antes / 86400) ~= math.floor(t / 86400) then 1 else 0
	p.marcos[id] = t
	local moedas = Economy.addCoins(player, PAGA + Economy.feito(player, "marco"), motivo, b and b.root.Position)
	if ficha > 0 then
		Economy.addFicha(player, ficha, motivo)
	end
	PlayerData.markChanged(player)
	return moedas, ficha
end

-- chegou perto pela primeira vez: o lugar entra no mapa
function M._descobre()
	for _, player in M._gente() do
		local b, p = corpo(player), PlayerData.get(player)
		if b and p then
			for _, m in Marcos.List do
				if not p.marcos[m.id] then
					local d = b.root.Position - frames[m.id].Position
					if (d * FLAT).Magnitude < m.raio + Marcos.ACHOU and math.abs(d.Y) < 60 then
						p.marcos[m.id] = 1
						PlayerData.markChanged(player)
						Economy.addCoins(player, PAGA, m.nome, b.root.Position)
						so(player, { m = m.id, k = "achou" })
					end
				end
			end
		end
	end
end

------------------------------------------------------------------ orelhão
local ligou: { [Player]: number } = {}
local vez = 0
local ONDE: { [string]: string } = { quintal = "no Quintal", feira = "na Feira", mata = "na Mata", igarape = "no Igarapé", serra = "na Serra", freezer = "no Freezer", panelao = "no Panelão", sertao = "no Sertão", milharal = "no Milharal" }
function M.atende(b: Corpo)
	local t = M._rel()
	vez += 1
	if t < (ligou[b.player] or 0) then
		so(b.player, { m = "orelhao", k = "ocupado", i = vez % #Marcos.OCUPADO + 1, userId = b.player.UserId })
		return
	end
	local alvo, ovo = Moradores.melhorOvo(b.root.Position)
	if not alvo then
		so(b.player, { m = "orelhao", k = "ocupado", i = 1, userId = b.player.UserId })
		return
	end
	ligou[b.player] = t + 180
	so(b.player, { m = "orelhao", k = "alo", i = vez % #Marcos.LIGACOES + 1, alvo = alvo, ovo = ovo, onde = ONDE[Continente.at(alvo)] or "por aí" })
	M.paga(b.player, "orelhao", "Orelhão Choco")
end

------------------------------------------------------------------ pinguim
-- olhares: quantas viradas a pessoa aguentou parada. Tênis veloz não pula a brincadeira: são pelo menos duas
type Corrida = { olhares: number, volta: number, segura: boolean }
local pista: { [Player]: Corrida } = {}
local antesP: { [Player]: Vector3 } = {}
function M._pinguim()
	local Q = Marcos.PINGUIM
	local fase, u, _, volta = Marcos.pinguim(M._agora())
	for _, player in M._gente() do
		local b = corpo(player)
		local p = b and aqui(b, "pinguim")
		local onde = p and Marcos.naPista(p)
		if not b or not p or not onde or not livre(b) then
			pista[player] = nil
			antesP[player] = nil
			continue
		end
		if onde == "partida" and not pista[player] then
			pista[player] = { olhares = 0, volta = volta, segura = false }
			so(player, { m = "pinguim", k = "vai" })
		end
		local r = pista[player]
		local antes = antesP[player]
		antesP[player] = p
		if not r then
			continue -- entrou pelo lado: não vale
		end
		if fase == "desvira" and r.volta ~= volta then
			r.volta = volta
			r.olhares += 1
		end
		if onde == "chegada" and r.olhares < 2 and not r.segura then
			r.segura = true
			so(player, { m = "pinguim", k = "segura" })
		end
		if onde == "chegada" and r.olhares >= 2 then
			pista[player] = nil
			local moedas = M.paga(player, "pinguim", "Pinguim da Batatinha")
			fx({ m = "pinguim", k = "ganhou", userId = player.UserId, moedas = moedas })
		elseif onde ~= "partida" and fase == "olha" and u > Q.FOLGA and antes and ((p - antes) * FLAT).Magnitude > Q.PASSO then
			pista[player] = nil
			antesP[player] = nil
			local f = frames.pinguim
			fx({ m = "pinguim", k = "viu", userId = player.UserId })
			Viagem.knock(player, b.model, f:VectorToWorldSpace(Vector3.new(0, 34, -46 - math.max(0, p.Z + 12) * 0.9)))
		end
	end
end

------------------------------------------------------------------ galinhossauro
type Musica = { player: Player, seq: { number }, i: number, abre: number, fim: number }
local musica: Musica? = nil
local rng = Random.new()
local function mostra(m: Musica)
	local t = M._agora()
	m.i = 1
	m.abre = t + Marcos.mostra(#m.seq)
	m.fim = m.abre + Marcos.OSSO.PRAZO
	fx({ m = "osso", k = "mostra", seq = table.clone(m.seq), t0 = t, userId = m.player.UserId })
end
local function nota(seq: { number }): number -- nunca a mesma nota três vezes seguidas
	local n = rng:NextInteger(1, #Marcos.COSTELAS)
	if #seq >= 2 and seq[#seq] == n and seq[#seq - 1] == n then
		n = n % #Marcos.COSTELAS + 1
	end
	return n
end
function M.rege(b: Corpo)
	if musica then
		if musica.player ~= b.player then
			Economy.notify(b.player, `Espere: é a vez de {musica.player.DisplayName}.`, C.Cream)
		end
		return
	end
	local seq = {}
	for _ = 1, Marcos.OSSO.COMECO do
		table.insert(seq, nota(seq))
	end
	local m: Musica = { player = b.player, seq = seq, i = 1, abre = 0, fim = 0 }
	musica = m
	mostra(m)
end
local function acaba(k: string)
	local m = musica
	musica = nil
	if m then
		fx({ m = "osso", k = k, userId = m.player.UserId, n = #m.seq })
	end
end
function M._osso()
	local m = musica
	if not m then
		return
	end
	local b = corpo(m.player)
	if not b or not m.player.Parent or (aqui(b, "osso") * FLAT).Magnitude > Marcos.OSSO.LONGE then
		acaba("saiu")
	elseif M._agora() > m.fim then
		acaba("errou")
	end
end
-- chamado pelo Combat: devolve o ponto do osso socado, ou nil
function M.soco(player: Player, root: BasePart): Vector3?
	if M.eco(player, root) then
		return nil
	end
	local f = frames.osso
	local p = f:PointToObjectSpace(root.Position)
	if math.abs(p.X) > 20 or math.abs(p.Z) > 32 or math.abs(p.Y) > 14 then
		return nil
	end
	local olha = f:VectorToObjectSpace(root.CFrame.LookVector) * FLAT
	olha = if olha.Magnitude > 0.01 then olha.Unit else Vector3.zAxis
	local k = Marcos.K.osso
	local qual, em, menor = nil :: number?, Vector3.zero, math.huge
	for i, c in Marcos.COSTELAS do
		for _, s in { -1, 1 } do
			local at = Vector3.new(s * 1.36 * k * c[3], 3.2, c[2] * k)
			local d = (at - p) * FLAT
			local dist = d.Magnitude
			if dist - 1.2 < Config.Punch.Range and (dist < 1.2 or olha:Dot(d.Unit) >= Config.Punch.ConeDot) and dist < menor then
				qual, em, menor = i, at, dist
			end
		end
	end
	if not qual then
		return nil
	end
	fx({ m = "osso", k = "toca", n = qual, userId = player.UserId })
	local m = musica
	if m and m.player == player and M._agora() >= m.abre then
		if m.seq[m.i] ~= qual then
			acaba("errou")
		elseif m.i < #m.seq then
			m.i += 1
			m.fim = M._agora() + Marcos.OSSO.PRAZO
		elseif #m.seq >= Marcos.OSSO.FIM then
			acaba("ganhou")
			M.paga(player, "osso", "Galinhossauro")
		else
			table.insert(m.seq, nota(m.seq))
			mostra(m)
		end
	end
	local mundo: Vector3 = f * em
	return mundo
end
function M._musica(): Musica?
	return musica
end

------------------------------------------------------------------ gruta do eco
-- tunel: o que está respondendo para esta pessoa; certos: quantos já acertou; barulho: o que os morcegos ouviram dela
type Explora = { tunel: number, repete: number, certos: number, barulho: number, t: number, foge: number }
local explora: { [Player]: Explora } = {}
local function outroTunel(e: Explora)
	local n = rng:NextInteger(1, #Gruta.NICHOS)
	if n == e.tunel then
		e.repete += 1
		if e.repete >= 2 then -- nunca o mesmo três vezes
			n = n % #Gruta.NICHOS + 1
		end
	end
	if n ~= e.tunel then
		e.repete = 0
	end
	e.tunel = n
end
local function revoada(player: Player, e: Explora, motivo: string)
	e.certos, e.barulho, e.foge = 0, 0, M._rel() + 6
	outroTunel(e)
	local b = corpo(player)
	if b then
		b.model:SetAttribute("GraceUntil", M._rel() + 7)
	end
	fx({ m = "gruta", k = "leva", userId = player.UserId, motivo = motivo })
end
-- soco dado dentro da gruta: acende, faz barulho e, no lugar certo, resolve. Devolve se foi mesmo lá dentro
function M.eco(player: Player, root: BasePart): boolean
	local p = frames.gruta:PointToObjectSpace(root.Position)
	local onde = Gruta.lugar(p)
	if not onde then
		return false
	end
	local t = M._rel()
	local e = explora[player]
	if not e then
		e = { tunel = rng:NextInteger(1, #Gruta.NICHOS), repete = 0, certos = 0, barulho = 0, t = t, foge = 0 }
		explora[player] = e
	end
	if t < e.foge then
		return true
	end
	e.barulho = Gruta.acalma(e.barulho, t - e.t) + 1
	e.t = t
	fx({ m = "gruta", k = "luz", userId = player.UserId, at = root.Position })
	local n = tonumber(string.match(onde, "nicho(%d)"))
	if n and ((p - Gruta.NICHOS[n]) * FLAT).Magnitude < Gruta.PEGA then
		if e.certos >= Gruta.ACERTOS then
			so(player, { m = "gruta", k = "volta" })
		elseif n == e.tunel then
			e.certos += 1
			e.barulho = 0 -- a nota do cristal acalma todo mundo
			outroTunel(e)
			fx({ m = "gruta", k = "certo", userId = player.UserId, n = n, certos = e.certos })
		else
			revoada(player, e, "errado")
		end
		return true
	end
	if e.barulho >= Gruta.ACORDA then
		revoada(player, e, "barulho")
		return true
	end
	if onde == "salao" then
		if e.certos >= Gruta.ACERTOS then
			if ((p - Gruta.OVO) * FLAT).Magnitude < Gruta.PEGA then
				e.certos = 0
				e.barulho = 0
				fx({ m = "gruta", k = "abre", userId = player.UserId })
				M.paga(player, "gruta", "Gruta do Eco")
			end
			return true
		end
		so(player, { m = "gruta", k = "responde", n = e.tunel, barulho = e.barulho })
	else
		so(player, { m = "gruta", k = "barulho", barulho = e.barulho })
	end
	return true
end
function M._gruta()
	for player in explora do
		local b = corpo(player)
		local e = explora[player]
		-- saiu andando: da próxima vez começa de novo
		if not b or not player.Parent or (M._rel() > e.foge and not Gruta.lugar(aqui(b, "gruta")) and aqui(b, "gruta").Magnitude > 40) then
			explora[player] = nil
			if player.Parent then
				so(player, { m = "gruta", k = "zera" })
			end
		end
	end
end
function M._explora(player: Player): Explora?
	return explora[player]
end

------------------------------------------------------------------ chaleira: quem estava na tampa na hora ganha
local soltou = -1
function M._chaleira()
	local fase, _, n = Marcos.chaleira(M._agora())
	if fase ~= "solta" or soltou == n then
		return
	end
	soltou = n
	for _, player in M._gente() do
		local b = corpo(player)
		if b and livre(b) then
			local p = aqui(b, "chaleira")
			-- o celular da pessoa já pode ter subido um tanto quando o aviso chega aqui
			if p.X * p.X + p.Z * p.Z < (Marcos.CHALEIRA.RAIO + 1.5) ^ 2 and p.Y > Marcos.CHALEIRA.TOPO - 1.5 and p.Y < Marcos.CHALEIRA.TOPO + 45 then
				M.paga(player, "chaleira", "Chaleira Nervosa")
			end
		end
	end
end

------------------------------------------------------------------ disco
type Luz = { desde: number, indo: boolean }
local naLuz: { [Player]: Luz } = {}
local prontoDisco: { [Player]: number } = {}
-- um chão firme perto do ovo, nunca em cima dele nem dentro d'água
function M._pouso(alvo: Vector3): Vector3?
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		local g = World.groundAt(alvo + Vector3.new(math.cos(a) * 9, 0, math.sin(a) * 9))
		if g and math.abs(g.Y - alvo.Y) < 6 and not Continente.water(g.X, g.Z, g.Y) then
			return g
		end
	end
	local g = World.groundAt(alvo)
	return g
end
local function abduz(b: Corpo, alvo: Vector3, ovo: string?)
	local pouso = M._pouso(alvo)
	if not pouso then
		naLuz[b.player] = nil
		return
	end
	prontoDisco[b.player] = M._rel() + Marcos.DISCO.DESCANSO
	fx({ m = "disco", k = "sobe", userId = b.player.UserId })
	task.wait(Marcos.DISCO.SOBE)
	naLuz[b.player] = nil
	local c = corpo(b.player)
	if not c or not livre(c) or (aqui(c, "disco") * FLAT).Magnitude > Marcos.DISCO.RAIO * 2.5 then
		fx({ m = "disco", k = "desistiu", userId = b.player.UserId })
		return
	end
	c.root.AssemblyLinearVelocity = Vector3.zero
	c.model:SetAttribute("GraceUntil", M._rel() + 4)
	c.model:PivotTo(CFrame.lookAt(pouso + Vector3.new(0, 22, 0), Vector3.new(alvo.X, pouso.Y + 22, alvo.Z)))
	fx({ m = "disco", k = "desce", userId = b.player.UserId, at = pouso, ovo = ovo })
	M.paga(b.player, "disco", "Tampa Voadora")
end
function M._disco()
	local t = M._rel()
	for _, player in M._gente() do
		local b = corpo(player)
		local p = b and aqui(b, "disco")
		local dentro = b and p and (p * FLAT).Magnitude < Marcos.DISCO.RAIO and p.Y > -3 and p.Y < 14
		local l = naLuz[player]
		if not b or not dentro then
			if l and not l.indo then
				naLuz[player] = nil
			end
			continue
		end
		if l then
			if not l.indo and t - l.desde >= Marcos.DISCO.ESPERA and livre(b) then
				local alvo, ovo = Moradores.melhorOvo(b.root.Position)
				if alvo then
					l.indo = true
					task.spawn(abduz, b, alvo, ovo)
				end
			end
		elseif t >= (prontoDisco[player] or 0) and livre(b) then
			naLuz[player] = { desde = t, indo = false }
			so(player, { m = "disco", k = "luz" })
		end
	end
end

------------------------------------------------------------------ jacaré
local prontoJacare: { [Player]: number } = {}
function M.engole(b: Corpo)
	local t = M._rel()
	if t < (prontoJacare[b.player] or 0) then
		return
	end
	prontoJacare[b.player] = t + Marcos.JACARE.TEMPO + Marcos.JACARE.DESCANSO
	b.model:SetAttribute("GraceUntil", t + Marcos.JACARE.TEMPO + 1)
	fx({ m = "jacare", k = "engole", userId = b.player.UserId, t0 = M._agora() })
	M.paga(b.player, "jacare", "Jacaré Escorregador")
end

------------------------------------------------------------------ pau de sebo
type Sobe = { h: number, t: number, ang: number }
local subindo: { [Player]: Sobe } = {}
function M.agarra(b: Corpo)
	if subindo[b.player] then
		return
	end
	local p = aqui(b, "sebo")
	local s = { h = 0, t = M._rel(), ang = math.atan2(p.X, p.Z) }
	subindo[b.player] = s
	fx({ m = "sebo", k = "agarra", userId = b.player.UserId, ang = s.ang })
end
local function solta(player: Player, k: string)
	if subindo[player] then
		subindo[player] = nil
		fx({ m = "sebo", k = k, userId = player.UserId })
	end
end
function M.puxa(player: Player)
	local s = subindo[player]
	local b = corpo(player)
	if not s then
		return
	end
	if not b or not livre(b) or (aqui(b, "sebo") * FLAT).Magnitude > 9 then
		solta(player, "solta")
		return
	end
	local t = M._rel()
	s.h = Marcos.desliza(s.h, t - s.t) + Marcos.SEBO.PUXA
	s.t = t
	if s.h >= Marcos.SEBO.TOPO then
		b.model:SetAttribute("GraceUntil", t + 6)
		solta(player, "sino")
		M.paga(player, "sebo", "Sino do Pau de Sebo")
	end
end
function M._sebo()
	local t = M._rel()
	for player, s in subindo do
		local b = corpo(player)
		-- parou de puxar e escorregou até a palha, caiu ou foi embora: acabou
		if not b or not player.Parent or not livre(b) or (Marcos.desliza(s.h, t - s.t) <= 0 and t - s.t > 2.5) then
			solta(player, "solta")
		end
	end
end
function M._altura(player: Player): number?
	local s = subindo[player]
	return if s then s.h else nil
end

------------------------------------------------------------------ ligar
local BOTAO: { [string]: (Corpo) -> () } = { orelhao = M.atende, osso = M.rege, jacare = M.engole, sebo = M.agarra }
function M.botao(player: Player, id: unknown)
	if typeof(id) ~= "string" or not BOTAO[id] or not Util.allow(player, "MarcoBotao", 2, 3) then
		return
	end
	local b = corpo(player)
	local def = Marcos.get(id)
	if not b or not def then
		return
	end
	if (aqui(b, id) * FLAT).Magnitude > def.raio + 8 then
		return
	end
	if not livre(b) then
		if Nests.isCarrying(b.model) then
			Economy.notify(player, "Com ovo na mão não dá. Guarde primeiro.", C.Cream)
		end
		return
	end
	BOTAO[id](b)
end

function M.init()
	ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
		if prompt.Name == "Marco" and prompt:IsDescendantOf(Obra.model) then
			M.botao(player, prompt:GetAttribute("Marco"))
		end
	end)
	Net.event("Marco").OnServerEvent:Connect(function(player: Player, que: unknown)
		if que == "puxa" then
			if Util.allow(player, "MarcoPuxa", 9, 9) then
				M.puxa(player)
			end
		elseif que == "solta" then
			if Util.allow(player, "MarcoSolta", 3, 3) then
				solta(player, "solta")
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		ligou[player], pista[player], antesP[player] = nil, nil, nil
		naLuz[player], prontoDisco[player], prontoJacare[player] = nil, nil, nil
		subindo[player], explora[player] = nil, nil
		if musica and musica.player == player then
			acaba("saiu")
		end
	end)
end

function M._zera(player: Player) -- testes
	ligou[player], pista[player], antesP[player], naLuz[player], prontoDisco[player], prontoJacare[player], subindo[player], explora[player] = nil, nil, nil, nil, nil, nil, nil, nil
	musica = nil
	soltou = -1
end

function M.start()
	task.spawn(function()
		local n = 0
		while true do
			task.wait(0.1)
			n += 1
			M._pinguim()
			if n % 2 == 0 then
				M._chaleira()
				M._disco()
				M._osso()
				M._sebo()
			end
			if n % 10 == 0 then
				M._descobre()
				M._gruta()
			end
		end
	end)
end

return M

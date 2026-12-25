--!strict
-- Rankings: o mundo, o Brasil e quem manda em cada lugar do mapa nesta semana.
--   * cada servidor grava a fama de quem está nele (só quando muda) e lê os quadros em rodízio;
--   * os quadros vão prontos para os clientes (parede de retratos) e para os estandartes plantados no mundo;
--   * na virada da semana, os três primeiros de cada lugar ganham fichas, uma vez só.
-- Do país só se usa "é do Brasil?", e só para saber em qual quadro a pessoa entra.

local DataStoreService = game:GetService("DataStoreService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserService = game:GetService("UserService")

local Continente = require(ReplicatedStorage.Shared.Continente)
local Fama = require(ReplicatedStorage.Shared.Fama)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Types = require(ReplicatedStorage.Shared.Types)
local Util = require(script.Parent.Parent.Lib.Util)
local Estandartes = require(script.Parent.Parent.World.Estandartes)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)

local Ranking = {}

local PREFIXO = "SocoNoNinho_Fama_v1_"
local GRAVA = 75 -- segundos entre gravações de cada pessoa
local LE = 24 -- segundos entre leituras (um quadro por vez)
local ESPERA_VIRADA = 420 -- os outros servidores ainda estão gravando a semana que acabou

export type Linha = { u: number, n: string, v: number }
-- o que guarda os placares (trocado por um de mentira nos testes)
export type Guarda = { poe: (quadro: string, userId: number, v: number) -> (), le: (quadro: string, n: number) -> { { u: number, v: number } } }

local reais: { [string]: OrderedDataStore } = {}
local function abre(quadro: string): OrderedDataStore
	local s = reais[quadro]
	if not s then
		s = DataStoreService:GetOrderedDataStore(PREFIXO .. quadro)
		reais[quadro] = s
	end
	return s
end
local guarda: Guarda = {
	poe = function(quadro: string, userId: number, v: number)
		abre(quadro):SetAsync(tostring(userId), v)
	end,
	le = function(quadro: string, n: number): { { u: number, v: number } }
		local out: { { u: number, v: number } } = {}
		for _, e in abre(quadro):GetSortedAsync(false, n):GetCurrentPage() :: any do
			table.insert(out, { u = tonumber(e.key) or 0, v = tonumber(e.value) or 0 })
		end
		return out
	end,
}

local relogio = function(): number
	return os.time()
end
local quadros: { [string]: { Linha } } = {}
local daSemana = 0
local nomes: { [number]: string } = {}
local doBrasil: { [Player]: boolean } = {}
local gravado: { [Player]: { [string]: number } } = {}
local ultimo: { [Player]: { [string]: number } } = {} -- a última conta feita: serve para gravar quem já saiu

local function chave(id: string, semana: number): string
	return if Fama.semanal(id) then `{id}_{semana}` else id
end

------------------------------------------------------------------ a semana de cada pessoa
local function semanaDe(p: Types.Profile): Types.Semana
	local agora = Fama.semana(relogio())
	local s = p.semana
	if s.n ~= agora then
		-- guarda o que foi feito na semana passada para conferir o prêmio com calma
		if next(s.pontos) ~= nil then
			s.velhaN = s.n
			s.velha = s.pontos
		end
		s.n = agora
		s.pontos = {}
	end
	return s
end

local function ponto(player: Player, lugar: string, quanto: number)
	local p = PlayerData.get(player)
	if not p or not Fama.semanal(lugar) or quanto <= 0 then
		return
	end
	local s = semanaDe(p)
	s.pontos[lugar] = (s.pontos[lugar] or 0) + quanto
	PlayerData.markChanged(player)
end
Ranking.ponto = ponto

-- de onde veio o ovo; ovo de evento não tem lugar fixo: vale para onde a pessoa está
local function lugarDo(player: Player, eggId: string): string
	local o = Ovos.get(eggId)
	if o and o.ilha ~= "" then
		return o.ilha
	end
	local root = player.Character and (player.Character :: Model):FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then Continente.at(root.Position) else "quintal"
end

------------------------------------------------------------------ gravar
local function conta(player: Player): { [string]: number }?
	local p = PlayerData.get(player)
	if not p then
		return ultimo[player]
	end
	local s = semanaDe(p)
	local out: { [string]: number } = {}
	local total = Fama.total(p.album, p.paginas, p.stats)
	if total > 0 then
		out.mundo = total
		if doBrasil[player] then
			out.brasil = total
		end
	end
	for lugar, v in s.pontos do
		out[chave(lugar, s.n)] = math.floor(v)
	end
	for lugar, v in s.velha do -- o finzinho da semana que virou no meio do jogo
		out[chave(lugar, s.velhaN)] = math.floor(v)
	end
	ultimo[player] = out
	return out
end

local function grava(player: Player)
	local tudo = conta(player)
	if not tudo then
		return
	end
	local ja = gravado[player]
	if not ja then
		ja = {}
		gravado[player] = ja
	end
	for quadro, v in tudo do
		if ja[quadro] ~= v then
			local ok, err = pcall(guarda.poe, quadro, player.UserId, v)
			if ok then
				ja[quadro] = v
			else
				warn("[Ranking] não gravou", quadro, err)
			end
		end
	end
end
Ranking._grava = grava

------------------------------------------------------------------ ler
local function batiza(lista: { { u: number, v: number } }): { Linha }
	local falta: { number } = {}
	for _, e in lista do
		local aqui = Players:GetPlayerByUserId(e.u)
		if aqui then
			nomes[e.u] = aqui.DisplayName
		elseif not nomes[e.u] and e.u > 0 then
			table.insert(falta, e.u)
		end
	end
	if #falta > 0 then
		local ok, infos = pcall(function()
			return UserService:GetUserInfosByUserIdsAsync(falta)
		end)
		if ok then
			for _, i in infos :: any do
				nomes[i.Id] = i.DisplayName
			end
		end
	end
	local out: { Linha } = {}
	for _, e in lista do
		if e.v > 0 then
			table.insert(out, { u = e.u, n = nomes[e.u] or "alguém", v = e.v })
		end
	end
	return out
end

local function le(id: string)
	local semana = Fama.semana(relogio())
	if semana ~= daSemana then -- virou: os lugares ficam vagos de novo
		daSemana = semana
		for k in quadros do
			if Fama.semanal(k) then
				quadros[k] = {}
				Estandartes.poe(k, nil)
			end
		end
		Net.event("Top"):FireAllClients(quadros, nil)
	end
	local ok, lista = pcall(guarda.le, chave(id, semana), Fama.LINHAS)
	if not ok then
		warn("[Ranking] não leu", id, lista)
		return
	end
	local antes = quadros[id]
	local novo = batiza(lista)
	quadros[id] = novo
	local dono = novo[1]
	Estandartes.poe(id, dono)
	-- troca de dono com a pessoa aqui dentro vira notícia (na primeira leitura não: ninguém tomou nada)
	local tomou: Linha? = if antes and dono and (antes[1] == nil or antes[1].u ~= dono.u) and Players:GetPlayerByUserId(dono.u) ~= nil then dono else nil
	Net.event("Top"):FireAllClients({ [id] = novo }, if tomou then { id = id, u = tomou.u, n = tomou.n } else nil)
end
Ranking._le = le

------------------------------------------------------------------ prêmio da semana
local function premia(player: Player)
	local p = PlayerData.get(player)
	if not p then
		return
	end
	local s = semanaDe(p)
	if next(s.velha) == nil or (s.velhaN == s.n - 1 and 604800 - Fama.falta(relogio()) < ESPERA_VIRADA) then
		return
	end
	local ganhou: { { id: string, pos: number, fichas: number } } = {}
	local faltam = false
	for lugar, v in table.clone(s.velha) do
		local quadro = chave(lugar, s.velhaN)
		if (gravado[player] or {})[quadro] ~= math.floor(v) then
			faltam = true -- a última conta ainda não chegou ao placar
			continue
		end
		local ok, lista = pcall(guarda.le, quadro, #Fama.PREMIO)
		if PlayerData.get(player) ~= p then
			return -- saiu no meio: confere na volta
		end
		if not ok then
			faltam = true
			continue
		end
		s.velha[lugar] = nil -- conferido: nunca paga duas vezes
		for pos, e in lista do
			if e.u == player.UserId and Fama.PREMIO[pos] then
				table.insert(ganhou, { id = lugar, pos = pos, fichas = Fama.PREMIO[pos] })
			end
		end
	end
	if #ganhou > 0 then
		local soma = 0
		for _, g in ganhou do
			soma += g.fichas
		end
		Economy.addFicha(player, soma, "Semana da Dona Chica")
		Net.event("Fx"):FireClient(player, "semana", { lugares = ganhou, fichas = soma })
	elseif not faltam then
		PlayerData.markChanged(player)
	end
end
Ranking._premia = premia

------------------------------------------------------------------ ligar
function Ranking.init()
	Nests.Hatched:Connect(function(player: Player, trecoId: string, rarity: string, eggId: string?)
		ponto(player, lugarDo(player, eggId or "comum"), Fama.PONTOS[rarity] or 1)
	end)
	Nests.Intercepted:Connect(function(player: Player, _de: Player, eggId: string?)
		ponto(player, lugarDo(player, eggId or "comum"), Fama.INTERCEPTA)
	end)
	Net.event("Top").OnServerEvent:Connect(function(player)
		if Util.allow(player, "Top", 0.5, 3) then
			Net.event("Top"):FireClient(player, quadros, nil)
		end
	end)
	PlayerData.Leaving:Connect(grava)
	Players.PlayerRemoving:Connect(function(player)
		doBrasil[player] = nil
		gravado[player] = nil
		ultimo[player] = nil
	end)
end

local function acompanha(player: Player)
	local ok, pais = pcall(function()
		return LocalizationService:GetCountryRegionForPlayerAsync(player)
	end)
	doBrasil[player] = ok and pais == "BR"
	task.wait(12 + player.UserId % 13)
	while player.Parent do
		grava(player)
		premia(player)
		task.wait(GRAVA)
	end
	doBrasil[player] = nil
	gravado[player] = nil
	ultimo[player] = nil
end

function Ranking.start()
	daSemana = Fama.semana(relogio())
	Estandartes.build()
	Players.PlayerAdded:Connect(acompanha)
	for _, pl in Players:GetPlayers() do
		task.spawn(acompanha, pl)
	end
	-- na chegada lê tudo de uma vez, devagarinho; depois um quadro por vez
	for _, l in Fama.Lugares do
		le(l.id)
		task.wait(1.5)
	end
	local i = 0
	while true do
		task.wait(LE)
		i = i % #Fama.Lugares + 1
		le(Fama.Lugares[i].id)
	end
end

-- só para teste: troca o armazém e o relógio
function Ranking._teste(g: Guarda?, r: (() -> number)?, brasil: { [Player]: boolean }?)
	guarda = g or guarda
	relogio = r or relogio
	doBrasil = brasil or doBrasil
	daSemana = Fama.semana(relogio())
end
function Ranking._quadros(): { [string]: { Linha } }
	return quadros
end

return Ranking

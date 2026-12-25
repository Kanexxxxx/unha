--!strict
-- Progresso salvo. Um servidor por vez é dono do perfil (trava de sessão), salva a cada minuto,
-- ao sair e ao desligar. Se a leitura falhar, o jogador é desconectado em vez de jogar com
-- um perfil vazio por cima do verdadeiro.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Levels = require(ReplicatedStorage.Shared.Levels)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Util = require(script.Parent.Parent.Lib.Util)

type Profile = Types.Profile

local STORE_NAME = "SocoNoNinho_Perfis_v1"
local VERSION = 1
local AUTOSAVE = 60
local LOCK_STALE = AUTOSAVE * 2 -- o salvamento automático renova a trava; servidor que caiu libera sozinho

local DEFAULT: Profile = {
	version = VERSION,
	coins = 0,
	force = 1,
	pique = 0,
	rebirths = 0,
	nest = {},
	glove = Catalog.DefaultGlove,
	shoe = Catalog.DefaultShoe,
	owned = { [Catalog.DefaultGlove] = true, [Catalog.DefaultShoe] = true },
	album = {},
	paginas = {},
	missions = {},
	stats = {},
	dailyStreak = 0,
	dailyLastDay = 0,
	tutorialDone = false,
	receipts = {},
	islands = {},
	doors = {},
	mate = "",
	porao = { dia = 0, abertas = {}, ovo = false },
	fichas = 3, -- as primeiras são da casa
	bag = {},
	depois = {},
	nestLevel = 1,
	sack = 0,
	pets = {},
	aura = "",
	pendente = {},
	gratis = {},
	correio = Config.Courier.Start,
	seen = 0,
	achados = {},
	cesta = {},
	escolha = "",
	moradores = {},
	marcos = {}, -- [marco] = quando pagou pela última vez (os.time)
	semana = { n = 0, pontos = {}, velhaN = 0, velha = {} },
}

local PlayerData = {}

PlayerData.Loaded = Util.signal() :: Util.Signal<Player, Profile>
-- última chance de devolver ao perfil o que está na mão ou na sacola: dispara logo antes da gravação final
PlayerData.Leaving = Util.signal() :: Util.Signal<Player, Profile>
PlayerData.Changed = Util.signal() :: Util.Signal<Player, Profile>

local profiles: { [Player]: Profile } = {}
export type Session = { passes: { [string]: boolean }, nestIndex: number }
local session: { [Player]: Session } = {}
local dirtyPush: { [Player]: boolean } = {}
local heldUntil: { [Player]: number } = {}
local store: DataStore? = nil
local storeOk = false

local function deepCopy<T>(t: T): T
	if typeof(t) ~= "table" then
		return (t :: any) :: T
	end
	local out = {}
	for k, v in t :: any do
		out[k] = deepCopy(v)
	end
	return (out :: any) :: T
end

local function quebrado(v: any): boolean
	return typeof(v) == "number" and (v ~= v or v == math.huge or v == -math.huge)
end

-- Uma conta que deu "infinito" ou "não é número" faria o Roblox recusar a gravação inteira, e a pessoa perderia tudo
-- desde a última vez. Aqui só o número quebrado volta para o que estava gravado antes; o resto vai normal.
local function saneia(novo: any, antes: any): number
	local n = 0
	for k, v in novo do
		local era = if typeof(antes) == "table" then antes[k] else nil
		if quebrado(v) then
			novo[k] = if typeof(era) == "number" and not quebrado(era) then era else 0
			n += 1
		elseif typeof(v) == "table" then
			n += saneia(v, era)
		end
	end
	return n
end
PlayerData._saneia = saneia

-- Preenche campos que não existiam em versões antigas do perfil, e troca pelo padrão o que veio com tipo errado.
local function reconcile(data: any): Profile
	for k, v in DEFAULT :: any do
		if typeof(data[k]) ~= typeof(v) or quebrado(data[k]) then
			data[k] = deepCopy(v)
		end
	end
	data.version = VERSION
	return data :: Profile
end

PlayerData._reconcile = reconcile

local function today(): number
	return os.time() // 86400
end

function PlayerData.get(player: Player): Profile?
	return profiles[player]
end

function PlayerData.passes(player: Player): { [string]: boolean }
	local s = session[player]
	return if s then s.passes else {}
end

function PlayerData.hasPass(player: Player, key: string): boolean
	local s = session[player]
	return s ~= nil and s.passes[key] == true
end

function PlayerData.setPass(player: Player, key: string, on: boolean)
	local s = session[player]
	if s then
		s.passes[key] = on
		PlayerData.markChanged(player)
	end
end

function PlayerData.setNestIndex(player: Player, index: number)
	local s = session[player]
	if s then
		s.nestIndex = index
		PlayerData.markChanged(player)
	end
end

function PlayerData.nestIndex(player: Player): number
	local s = session[player]
	return if s then s.nestIndex else 0
end

function PlayerData.slotCount(player: Player): number
	local p = profiles[player]
	return Formula.slotCount(if p then p.rebirths else 0, PlayerData.passes(player), if p then p.nestLevel else 1)
end

function PlayerData.bump(player: Player, stat: string, amount: number?)
	local p = profiles[player]
	if p then
		p.stats[stat] = (p.stats[stat] or 0) + (amount or 1)
	end
end

function PlayerData.view(player: Player): Types.ProfileView?
	local p = profiles[player]
	if not p then
		return nil
	end
	local d = today()
	local ready = p.dailyLastDay ~= d
	local nextStreak = if p.dailyLastDay == d - 1 then p.dailyStreak + 1 elseif ready then 1 else p.dailyStreak
	local passes = PlayerData.passes(player)
	local shoe = Catalog.shoe(p.shoe)
	return {
		coins = p.coins,
		force = p.force,
		pique = p.pique,
		rebirths = p.rebirths,
		rebirthCost = Formula.rebirthCost(p.rebirths),
		mult = Formula.forceMult(p.rebirths, passes),
		piqueMult = Formula.piqueMult(p.rebirths, passes, if shoe then shoe.pique else 1),
		slotCount = Formula.slotCount(p.rebirths, passes, p.nestLevel),
		bag = p.bag,
		bagSize = Formula.bagSize(passes),
		nestLevel = p.nestLevel,
		nestCost = Formula.nestCost(p.nestLevel),
		sack = p.sack,
		sackCost = Formula.sackCost(p.sack),
		carryMax = Formula.carryMax(p.sack, passes),
		pets = p.pets,
		aura = p.aura,
		correio = p.correio,
		glove = p.glove,
		shoe = p.shoe,
		owned = p.owned,
		album = p.album,
		paginas = p.paginas,
		semana = p.semana,
		missions = p.missions,
		stats = p.stats,
		dailyStreak = p.dailyStreak,
		dailyReady = ready,
		dailyNext = nextStreak,
		dailyNextReward = Levels.dailyReward(nextStreak),
		tutorialDone = p.tutorialDone,
		passes = passes,
		islands = p.islands,
		doors = p.doors,
		mate = p.mate,
		fichas = p.fichas,
		gratis = p.gratis,
		achados = p.achados,
		cesta = p.cesta,
		moradores = p.moradores,
		marcos = p.marcos,
		nestIndex = PlayerData.nestIndex(player),
	}
end

function PlayerData.hold(player: Player, seconds: number)
	heldUntil[player] = os.clock() + seconds
end

-- Gameplay altera o perfil em memória e chama isto: o cliente recebe o retrato atualizado.
function PlayerData.markChanged(player: Player)
	local p = profiles[player]
	if not p then
		return
	end
	PlayerData.Changed:Fire(player, p)
	if dirtyPush[player] then
		return
	end
	dirtyPush[player] = true
	task.delay(0.15, function()
		-- segura o retrato enquanto a roleta gira, para a tela não contar o prêmio antes
		while (heldUntil[player] or 0) > os.clock() and player.Parent do
			task.wait(0.1)
		end
		heldUntil[player] = nil
		dirtyPush[player] = nil
		if player.Parent and profiles[player] then
			Net.event("Profile"):FireClient(player, PlayerData.view(player))
		end
	end)
end

local function lockFresh(lock: any): boolean
	return typeof(lock) == "table" and typeof(lock.at) == "number" and os.time() - lock.at < LOCK_STALE
end

local function load(player: Player): (boolean, Profile?)
	if not store then
		return true, deepCopy(DEFAULT) -- sem DataStore (ex.: Studio sem acesso): joga sem salvar
	end
	local key = `u_{player.UserId}`
	local jobId = game.JobId
	-- espera até a trava de outro servidor vencer (ele pode ter caído sem liberar)
	local deadline = os.clock() + LOCK_STALE + 15
	local attempt = 0
	while true do
		attempt += 1
		local blocked = false
		local ok, result = Util.withRetry(3, "PlayerData.load", function()
			return (store :: DataStore):UpdateAsync(key, function(old: any)
				blocked = false -- o Roblox pode rodar esta função mais de uma vez
				local data = if typeof(old) == "table" then old else deepCopy(DEFAULT)
				if lockFresh(data.lock) and data.lock.job ~= jobId then
					blocked = true
					return nil -- outro servidor ainda é dono: não mexe
				end
				data.lock = { job = jobId, at = os.time() }
				return data
			end)
		end)
		if not ok then
			return false, nil
		end
		if not blocked and typeof(result) == "table" then
			local data = result :: any
			data.lock = nil
			return true, reconcile(data)
		end
		if os.clock() > deadline or not player.Parent then
			return false, nil
		end
		task.wait(math.min(2 * attempt, 8)) -- o outro servidor pode estar terminando de salvar
	end
end

-- solta a trava sem gravar progresso (quem saiu antes de terminar de carregar)
local function releaseLock(player: Player)
	if not store then
		return
	end
	local jobId = game.JobId
	Util.withRetry(3, "PlayerData.release", function()
		return (store :: DataStore):UpdateAsync(`u_{player.UserId}`, function(old: any)
			if typeof(old) ~= "table" or typeof(old.lock) ~= "table" or old.lock.job ~= jobId then
				return nil
			end
			old.lock = nil
			return old
		end)
	end)
end

local function save(player: Player, release: boolean): boolean
	local p = profiles[player]
	if not p or not store then
		return true
	end
	local key = `u_{player.UserId}`
	local jobId = game.JobId
	p.seen = os.time()
	local snapshot = deepCopy(p)
	local lost = false
	local ok = Util.withRetry(3, "PlayerData.save", function()
		return (store :: DataStore):UpdateAsync(key, function(old: any)
			lost = false
			if typeof(old) == "table" and lockFresh(old.lock) and old.lock.job ~= jobId then
				lost = true
				return nil -- perdemos a trava para outro servidor: não sobrescreve
			end
			local data = deepCopy(snapshot) :: any
			local consertos = saneia(data, old)
			if consertos > 0 then
				warn("[PlayerData] número quebrado trocado pelo anterior:", consertos)
			end
			data.lock = if release then nil else { job = jobId, at = os.time() }
			return data
		end)
	end)
	if ok and lost then
		-- outro servidor é dono deste perfil agora: este servidor não pode continuar dando progresso
		warn("[PlayerData] trava perdida para", player.UserId)
		profiles[player] = nil
		if player.Parent then
			player:Kick("Seu progresso foi aberto em outro servidor. Entre de novo.")
		end
		return false
	end
	return ok
end
PlayerData.save = save

-- saída, de um jeito só: primeiro os outros sistemas devolvem o que é da pessoa, depois grava e solta a trava
local function despede(player: Player)
	local p = profiles[player]
	if p then
		PlayerData.Leaving:Fire(player, p)
		save(player, true)
	end
end

local function onPlayerAdded(player: Player)
	session[player] = { passes = {}, nestIndex = 0 }
	local ok, profile = load(player)
	if not player.Parent then
		if ok and profile then
			releaseLock(player)
		end
		return
	end
	if not ok or not profile then
		player:Kick("Seu progresso não carregou agora. Entre de novo em alguns segundos.")
		return
	end
	profiles[player] = profile

	-- placar padrão do Roblox (lista de jogadores)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local force = Instance.new("StringValue")
	force.Name = "Força"
	force.Value = Formula.short(profile.force)
	force.Parent = stats
	local reb = Instance.new("IntValue")
	reb.Name = "Renasc."
	reb.Value = profile.rebirths
	reb.Parent = stats
	stats.Parent = player

	PlayerData.Loaded:Fire(player, profile)
	PlayerData.markChanged(player)

	-- salvamento automático escalonado: nem todo mundo salva no mesmo segundo
	task.spawn(function()
		task.wait(player.UserId % AUTOSAVE)
		while player.Parent and profiles[player] == profile do
			save(player, false)
			task.wait(AUTOSAVE)
		end
	end)
end

function PlayerData.init()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
		storeOk = true
	else
		warn("[PlayerData] DataStore indisponível; progresso não será salvo nesta sessão:", result)
	end

	PlayerData.Changed:Connect(function(player, profile)
		local stats = player:FindFirstChild("leaderstats")
		if stats then
			local force = stats:FindFirstChild("Força")
			if force and force:IsA("StringValue") then
				force.Value = Formula.short(profile.force)
			end
			local reb = stats:FindFirstChild("Renasc.")
			if reb and reb:IsA("IntValue") then
				reb.Value = profile.rebirths
			end
		end
		-- a Força também fica no personagem, para os outros verem no card flutuante
		player:SetAttribute("Force", profile.force)
		player:SetAttribute("Rebirths", profile.rebirths)
	end)

	Net.event("RequestProfile").OnServerEvent:Connect(function(player)
		if not Util.allow(player, "RequestProfile", 1, 3) then
			return
		end
		local view = PlayerData.view(player)
		if view then
			Net.event("Profile"):FireClient(player, view)
		end
	end)
end

function PlayerData.start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		despede(player)
		profiles[player] = nil
		session[player] = nil
		dirtyPush[player] = nil
		heldUntil[player] = nil
	end)
	game:BindToClose(function()
		if RunService:IsStudio() or not storeOk then
			return
		end
		local pending = 0
		for player in profiles do
			pending += 1
			task.spawn(function()
				despede(player)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 25
		while pending > 0 and os.clock() < deadline do
			task.wait(0.2)
		end
	end)
end

-- só para teste: troca o cofre do Roblox por um de mentira
PlayerData._teste = {
	cofre = function(c: any)
		store = c
	end,
	perfis = profiles,
	carrega = load,
	despede = despede,
}

-- Ajuda para o teste automático: confirma que o salvamento existe sem expor dados.
function PlayerData.diagnostics(): { [string]: any }
	local count = 0
	for _ in profiles do
		count += 1
	end
	return { storeOk = storeOk, loaded = count, sample = HttpService:JSONEncode(DEFAULT) ~= "" }
end

return PlayerData

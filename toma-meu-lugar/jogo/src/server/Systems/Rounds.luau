--!strict
-- O coração do jogo: rodadas, corredores, Ecos e a troca "toma meu lugar".
--
-- Ciclo: espera → intervalo → contagem → corrida → resultado → (repete)
-- Quem cai vira Eco e controla as armadilhas. Se um Eco derruba alguém, ele volta a correr
-- exatamente do ponto da vítima, e a vítima vira Eco.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Bots = require(script.Parent.Bots)
local Cosmetics = require(script.Parent.Cosmetics)
local Economy = require(script.Parent.Economy)
local Course = require(script.Parent.Parent.World.Course)
local PlayerData = require(script.Parent.PlayerData)
local RunnerTypes = require(script.Parent.Parent.Lib.Runner)
local Traps = require(script.Parent.Parent.Lib.Traps)
local Util = require(script.Parent.Parent.Lib.Util)

type Runner = RunnerTypes.Runner
type Role = Types.Role
type RoundState = Types.RoundState

local R = Config.Round
local Y = Config.Course.BaseY

local Rounds = {}

local course: Course.Course
local traps: { Traps.Trap } = {}
local trapById: { [string]: Traps.Trap } = {}

local state: RoundState = "waiting"
local runners: { [string]: Runner } = {}
local botHandles: { [string]: Bots.BotHandle } = {}
local finishers: { Types.ResultEntry } = {}
local roundStart = 0
local roundTakes: { [Player]: number } = {}
local ecoLastUse: { [Player]: number } = {}
local hauntBy: { [Player]: string } = {}
local botSeq = 0

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function bump(stat: string)
	Workspace:SetAttribute(stat, ((Workspace:GetAttribute(stat) :: number?) or 0) + 1)
end

local function fxAll(kind: string, data: { [string]: any })
	Net.event("Fx"):FireAllClients(kind, data)
end

local function setState(s: RoundState, duration: number?)
	state = s
	ReplicatedStorage:SetAttribute("RoundState", s)
	ReplicatedStorage:SetAttribute("RoundEnds", if duration then now() + duration else 0)
end

local function aliveCount(): number
	local n = 0
	for _, r in runners do
		if r.alive then
			n += 1
		end
	end
	return n
end

local function publishCounts()
	ReplicatedStorage:SetAttribute("RunnersAlive", aliveCount())
	ReplicatedStorage:SetAttribute("Finishers", #finishers)
end

local function roleOf(player: Player): Role
	return (player:GetAttribute("Role") or "lobby") :: Role
end

local function rootOf(player: Player): (BasePart?, Humanoid?)
	local character = player.Character
	if not character then
		return nil, nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if root and root:IsA("BasePart") and humanoid then
		return root, humanoid
	end
	return nil, nil
end

local function clearHaunt(player: Player)
	local trapId = hauntBy[player]
	hauntBy[player] = nil
	if not trapId then
		return
	end
	local names = {}
	for p, id in hauntBy do
		if id == trapId then
			table.insert(names, p.DisplayName)
		end
	end
	local trap = trapById[trapId]
	if trap then
		trap.model:SetAttribute("Haunt", table.concat(names, ", "))
	end
end

-- Coloca o corpo do jogador onde o papel dele pede.
local function placeForRole(player: Player)
	local root = rootOf(player)
	if not root then
		return
	end
	local role = roleOf(player)
	if role == "eco" then
		root.Anchored = true
		root.CFrame = course.ecoPark * CFrame.new((player.UserId % 7) * 3 - 9, 0, 0)
	else
		root.Anchored = false
		if role == "lobby" then
			root.CFrame = course.lobbySpawn * CFrame.new((math.random() - 0.5) * 16, 0, (math.random() - 0.5) * 8)
		end
	end
end

local function setRole(player: Player, role: Role)
	player:SetAttribute("Role", role)
	if role ~= "eco" then
		clearHaunt(player)
	end
end

------------------------------------------------------------------------------------------
-- Corredores
------------------------------------------------------------------------------------------

local function makePlayerRunner(player: Player, at: CFrame): Runner?
	local root, humanoid = rootOf(player)
	if not root or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	setRole(player, "runner")
	root.Anchored = false
	local character = player.Character :: Model
	character:PivotTo(at)
	root.AssemblyLinearVelocity = Vector3.zero
	local cp = 1
	for i, z in course.checkpointZ do
		if at.Position.Z >= z - 1 then
			cp = i
		end
	end
	local runner: Runner = {
		id = "p" .. player.UserId,
		kind = "player",
		player = player,
		name = player.DisplayName,
		model = character,
		humanoid = humanoid,
		root = root,
		checkpoint = cp,
		lastHitBy = nil,
		lastHitAt = 0,
		cpAt = os.clock(),
		startedAt = now(),
		alive = true,
	}
	runners[runner.id] = runner
	return runner
end

local function makeBotRunner(at: CFrame): Runner?
	local handle = Bots.spawn(course, at)
	if not handle then
		return nil
	end
	botSeq += 1
	local id = "b" .. botSeq
	botHandles[id] = handle
	local cp = 1
	for i, z in course.checkpointZ do
		if at.Position.Z >= z - 1 then
			cp = i
		end
	end
	local runner: Runner = {
		id = id,
		kind = "bot",
		player = nil,
		name = handle.name,
		model = handle.model,
		humanoid = handle.humanoid,
		root = handle.root,
		checkpoint = cp,
		lastHitBy = nil,
		lastHitAt = 0,
		cpAt = os.clock(),
		startedAt = now(),
		alive = true,
	}
	runners[id] = runner
	return runner
end

local function removeRunner(runner: Runner)
	runner.alive = false
	runners[runner.id] = nil
	if runner.kind == "bot" then
		local h = botHandles[runner.id]
		botHandles[runner.id] = nil
		if h then
			h.stop()
			h.model:Destroy()
		end
	end
	publishCounts()
end

local function becomeEco(player: Player, reason: string)
	setRole(player, "eco")
	placeForRole(player)
	Net.event("Fx"):FireClient(player, "becameEco", { reason = reason })
end

-- Eco derrubou `victim`: o Eco volta a correr de onde a vítima estava.
local function takePlace(eco: Player, victim: Runner)
	local cpIndex = victim.checkpoint
	local victimName = victim.name
	local victimPlayer = victim.player
	removeRunner(victim)
	if victimPlayer then
		becomeEco(victimPlayer, `{eco.DisplayName} tomou seu lugar!`)
	end
	local at = course.checkpoints[cpIndex] * CFrame.new((math.random() - 0.5) * 6, 0, 0)
	local runner = makePlayerRunner(eco, at)
	if not runner then
		return
	end
	roundTakes[eco] = (roundTakes[eco] or 0) + 1
	local p = PlayerData.get(eco)
	if p then
		p.takes += 1
		p.knocks += 1
	end
	bump("Stat_Swaps")
	fxAll("swap", {
		eco = eco.DisplayName,
		victim = victimName,
		pos = at.Position,
		ecoUserId = eco.UserId,
		victimUserId = if victimPlayer then victimPlayer.UserId else 0,
	})
	Economy.reward(eco, 12, 18, `Tomou o lugar de {victimName}`)
	publishCounts()
end

local function eliminate(runner: Runner, cause: string)
	if not runner.alive then
		return
	end
	bump("Stat_Eliminations")
	local credit = runner.lastHitBy
	local fresh = credit ~= nil and now() - runner.lastHitAt <= Config.Trap.CreditWindowSeconds
	if credit and fresh and credit.Parent and roleOf(credit) == "eco" and state == "running" then
		takePlace(credit, runner)
		return
	end
	if credit and fresh and credit.Parent then
		-- quem acertou já voltou a correr: ganha pela queda, sem troca
		local p = PlayerData.get(credit)
		if p then
			p.knocks += 1
		end
		Economy.reward(credit, 5, 6, `Derrubou {runner.name}`)
	end
	local victimPlayer = runner.player
	removeRunner(runner)
	fxAll("fell", { name = runner.name, cause = cause, userId = if victimPlayer then victimPlayer.UserId else 0 })
	if victimPlayer and victimPlayer.Parent then
		becomeEco(victimPlayer, "Você caiu. Agora é um Eco: derrube alguém e tome o lugar dele.")
	end
end

local function finish(runner: Runner)
	if not runner.alive then
		return
	end
	local place = #finishers + 1
	local time = now() - roundStart
	table.insert(finishers, {
		name = runner.name,
		place = place,
		bot = runner.kind == "bot",
		userId = if runner.player then runner.player.UserId else 0,
		takes = if runner.player then roundTakes[runner.player] or 0 else 0,
		time = time,
	})
	bump("Stat_Finishes")
	local player = runner.player
	if runner.kind == "bot" then
		-- o bot fica parado comemorando na chegada; some quando a rodada é limpa
		runner.alive = false
		runners[runner.id] = nil
		runner.model:SetAttribute("Finished", true) -- Ecos não miram em quem já chegou
		local h = botHandles[runner.id]
		if h then
			h.stop()
			runner.humanoid:MoveTo(Vector3.new((place - 2) * 5, Y, 412))
			task.delay(1.2, function()
				if runner.humanoid.Parent then
					runner.humanoid.Jump = true
				end
			end)
		end
		publishCounts()
	else
		removeRunner(runner)
	end
	fxAll("finished", { name = runner.name, place = place, time = time, userId = if player then player.UserId else 0 })
	if player then
		setRole(player, "finished")
		local p = PlayerData.get(player)
		if p then
			if place == 1 then
				p.wins += 1
			end
			if p.bestTime == 0 or time < p.bestTime then
				p.bestTime = math.floor(time * 10) / 10
			end
		end
		local prize = ({ 60, 40, 25 })[place] or 15
		Economy.reward(player, prize, 40 - place * 5, `Chegou em {place}º`)
	end
end

------------------------------------------------------------------------------------------
-- Contexto das armadilhas
------------------------------------------------------------------------------------------

local ctx: Traps.Context = {
	runners = function()
		local list = {}
		for _, r in runners do
			table.insert(list, r)
		end
		return list
	end,
	hit = function(runner, activator, velocity)
		if not runner.alive then
			return
		end
		bump("Stat_Hits")
		if activator then
			runner.lastHitBy = activator
			runner.lastHitAt = now()
		end
		if velocity then
			if runner.kind == "player" and runner.player then
				Net.event("Knockback"):FireClient(runner.player, velocity)
			else
				runner.humanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
				runner.root.AssemblyLinearVelocity = velocity
			end
			fxAll("hit", { pos = runner.root.Position, name = runner.name })
		end
	end,
	fx = fxAll,
}

------------------------------------------------------------------------------------------
-- Pedidos dos Ecos
------------------------------------------------------------------------------------------

local function onActivate(player: Player, trapId: unknown)
	if not Util.allow(player, "Activate", 4, 6) then
		return
	end
	if typeof(trapId) ~= "string" then
		return
	end
	local trap = trapById[trapId]
	if not trap then
		return
	end
	if state ~= "running" or roleOf(player) ~= "eco" then
		return
	end
	local last = ecoLastUse[player] or 0
	if now() - last < Config.Trap.EcoCooldownSeconds then
		return
	end
	if trap.activate(player) then
		ecoLastUse[player] = now()
		bump("Stat_TrapFires")
	end
end

local function onHaunt(player: Player, trapId: unknown)
	if not Util.allow(player, "Haunt", 6, 8) then
		return
	end
	if typeof(trapId) ~= "string" then
		return
	end
	clearHaunt(player)
	if trapId == "" or roleOf(player) ~= "eco" then
		return
	end
	local trap = trapById[trapId]
	if not trap then
		return
	end
	hauntBy[player] = trapId
	local names = {}
	for p, id in hauntBy do
		if id == trapId then
			table.insert(names, p.DisplayName)
		end
	end
	trap.model:SetAttribute("Haunt", table.concat(names, ", "))
	trap.model:SetAttribute("HauntColor", Cosmetics.auraColor(player))
end

------------------------------------------------------------------------------------------
-- Ciclo da rodada
------------------------------------------------------------------------------------------

local function humanCount(): number
	local n = 0
	for _, player in Players:GetPlayers() do
		if PlayerData.get(player) then
			n += 1
		end
	end
	return n
end

local function botOnlyTest(): boolean
	return Workspace:GetAttribute("BotOnlyTest") == true
end

local function enoughPlayers(): boolean
	return humanCount() >= R.MinPlayers or botOnlyTest()
end

local function waitPhase(seconds: number, stillOk: () -> boolean): boolean
	local deadline = os.clock() + seconds
	while os.clock() < deadline do
		if not stillOk() then
			return false
		end
		task.wait(0.25)
	end
	return true
end

-- velocidade máxima plausível pela pista (andar + empurrões), em studs por segundo
local MAX_FORWARD_SPEED = 38

local function tickRunners()
	for _, r in runners do
		if not r.alive then
			continue
		end
		local root = r.root
		if not root.Parent or r.humanoid.Health <= 0 then
			eliminate(r, "sumiu")
			continue
		end
		local pos = root.Position
		if pos.Y < Config.Course.KillY then
			eliminate(r, "caiu")
			continue
		end
		-- fora da área do programa (arquibancada, cenário, atrás da largada ou depois do palco): está fora
		if math.abs(pos.X) > Config.Course.OutX or pos.Z < Config.Course.OutZ0 or pos.Z > Config.Course.OutZ1 then
			eliminate(r, "plateia")
			continue
		end
		-- avança o ponto de retorno um trecho por vez (pular trechos não conta)
		local nextIndex = r.checkpoint + 1
		local nextZ = course.checkpointZ[nextIndex]
		if nextZ and pos.Z >= nextZ and pos.Y > Y - 4 then
			local afterZ = course.checkpointZ[nextIndex + 1]
			-- trecho rápido demais é teleporte ou atalho: só conta quando o tempo mínimo passar
			local prevZ = course.checkpointZ[r.checkpoint] or nextZ
			local minSeconds = math.max(0, (nextZ - prevZ) / MAX_FORWARD_SPEED)
			if (not afterZ or pos.Z < afterZ) and os.clock() - r.cpAt >= minSeconds then
				r.checkpoint = nextIndex
				r.cpAt = os.clock()
			end
		end
		if r.checkpoint >= #course.checkpointZ and pos.Z >= course.finishZ and pos.Y > Y - 3 then
			finish(r)
		end
	end
end

-- Sem Eco cuidando, o programa age sozinho, sem ritmo fixo: cada armadilha sorteia quando
-- tenta de novo, quanto tempo avisa, quanto descansa e se vai mesmo ou só ameaça.
-- Assim não dá para decorar "dispara, espera, passa".
local autoRng = Random.new()
local nextAutoAt: { [string]: number } = {}

local function rollNextAuto(trap: Traps.Trap)
	local A = Config.Trap
	-- às vezes repete logo em seguida (rajada), às vezes descansa mais
	local gap = if autoRng:NextNumber() < A.AutoBurstChance
		then autoRng:NextNumber(0.2, 0.9)
		else autoRng:NextNumber(A.AutoGapMin, A.AutoGapMax)
	nextAutoAt[trap.id] = now() + gap
end

local function someoneNear(trap: Traps.Trap): boolean
	for _, r in runners do
		if r.alive and r.root.Parent then
			local p = r.root.Position
			-- quem está dentro ou chegando (alguns passos antes do trecho) conta
			if trap.inZone(p) or trap.inZone(p + Vector3.new(0, 0, 10)) then
				return true
			end
		end
	end
	return false
end

local function autoFire()
	local A = Config.Trap
	for _, trap in traps do
		local at = nextAutoAt[trap.id]
		if not at then
			nextAutoAt[trap.id] = now() + autoRng:NextNumber(0, 2.5)
			continue
		end
		if trap.busy or now() < trap.readyAt or now() < at or now() - trap.lastEcoUse <= A.AutoFireIdleSeconds then
			continue
		end
		if not someoneNear(trap) then
			nextAutoAt[trap.id] = now() + 0.25
			continue
		end
		local opts: Traps.ActOpts = {
			telegraph = autoRng:NextNumber(A.AutoTelegraphMin, A.AutoTelegraphMax),
			cooldown = autoRng:NextNumber(A.AutoCooldownMin, A.AutoCooldownMax),
			feint = autoRng:NextNumber() < A.AutoFeintChance,
		}
		if trap.activate(nil, opts) then
			bump(if opts.feint then "Stat_AutoFeints" else "Stat_AutoFires")
		end
		rollNextAuto(trap)
	end
end

local function resetRound()
	table.clear(nextAutoAt)
	for _, r in runners do
		removeRunner(r)
	end
	runners = {}
	for id, h in botHandles do
		h.stop()
		h.model:Destroy()
		botHandles[id] = nil
	end
	Bots.clear()
	finishers = {}
	roundTakes = {}
	publishCounts()
end

local function runOnce()
	-- espera
	setState("waiting")
	while not enoughPlayers() do
		task.wait(1)
	end

	-- intervalo no lobby
	setState("intermission", R.IntermissionSeconds)
	if not waitPhase(R.IntermissionSeconds, enoughPlayers) then
		return
	end

	-- contagem: todo mundo na largada, barreira fechada
	resetRound()
	course.startBarrier.CanCollide = true
	course.startBarrier.Transparency = 1 -- a cortina (cliente) é o que se vê
	setState("countdown", R.CountdownSeconds)
	local spawnIndex = 0
	local players = Players:GetPlayers()
	for _, player in players do
		if PlayerData.get(player) then
			spawnIndex += 1
			local at = course.startSpawns[(spawnIndex - 1) % #course.startSpawns + 1]
			if not makePlayerRunner(player, at) then
				becomeEco(player, "Você entra como Eco nesta rodada.")
			end
		end
	end
	local botsNeeded = math.max(0, R.TargetRunners - spawnIndex)
	for i = 1, botsNeeded do
		spawnIndex += 1
		local at = course.startSpawns[(spawnIndex - 1) % #course.startSpawns + 1]
		makeBotRunner(at * CFrame.new(0, 0, if spawnIndex > #course.startSpawns then -6 else 0))
		local _ = i
	end
	publishCounts()
	for s = R.CountdownSeconds, 1, -1 do
		fxAll("countdown", { n = s })
		task.wait(1)
	end

	-- corrida
	course.startBarrier.CanCollide = false
	course.startBarrier.Transparency = 1
	roundStart = now()
	for _, r in runners do
		r.startedAt = roundStart
	end
	setState("running", R.RunSeconds)
	fxAll("go", {})
	local deadline = os.clock() + R.RunSeconds
	local lastAuto = 0
	while os.clock() < deadline do
		tickRunners()
		if os.clock() - lastAuto > 0.5 then
			lastAuto = os.clock()
			autoFire()
		end
		if #finishers >= R.MaxWinners or aliveCount() == 0 then
			break
		end
		task.wait(0.05)
	end

	-- resultado
	setState("results", R.ResultsSeconds)
	local entries: { Types.ResultEntry } = table.clone(finishers)
	for player, takes in roundTakes do
		local already = false
		for _, e in entries do
			if e.userId == player.UserId then
				already = true
			end
		end
		if not already and player.Parent then
			table.insert(entries, { name = player.DisplayName, place = 0, bot = false, userId = player.UserId, takes = takes, time = 0 })
		end
	end
	fxAll("results", { entries = entries })
	for _, player in Players:GetPlayers() do
		local p = PlayerData.get(player)
		if p and roleOf(player) ~= "lobby" then
			p.rounds += 1
			Economy.reward(player, 5, 12, "Rodada jogada")
		end
	end
	bump("RoundsCompleted")
	task.wait(R.ResultsSeconds)

	-- volta todo mundo ao lobby
	resetRound()
	for _, player in Players:GetPlayers() do
		setRole(player, "lobby")
		placeForRole(player)
	end
	ecoLastUse = {}
end

function Rounds.init()
	course = Course.build()
	traps = Traps.build(course.root:FindFirstChild("Traps") :: Folder, ctx)
	for _, trap in traps do
		trapById[trap.id] = trap
	end
	Workspace:SetAttribute("TrapCount", #traps)
	Net.event("Activate").OnServerEvent:Connect(onActivate)
	Net.event("Haunt").OnServerEvent:Connect(onHaunt)
	-- quem termina de carregar com a rodada em andamento entra direto como Eco
	PlayerData.Loaded:Connect(function(player)
		if (state == "running" or state == "countdown") and roleOf(player) == "lobby" then
			becomeEco(player, "A rodada já começou: entre como Eco e tome um lugar!")
		end
	end)
	setState("waiting")
	publishCounts()
end

-- Só para testes automáticos no servidor (módulo do servidor: o cliente não alcança)
function Rounds.debugTraps(): { Traps.Trap }
	return traps
end

function Rounds.start()
	local function hook(player: Player)
		player:SetAttribute("Role", if state == "running" then "eco" else "lobby")
		player.CharacterAdded:Connect(function(character)
			character:WaitForChild("HumanoidRootPart", 5)
			task.wait() -- deixa o Roblox terminar de posicionar o spawn
			local role = roleOf(player)
			if role == "runner" then
				-- renasceu no meio da corrida: conta como queda
				local r = runners["p" .. player.UserId]
				if r then
					eliminate(r, "renasceu")
				else
					becomeEco(player, "Você renasceu como Eco.")
				end
			elseif role == "finished" then
				setRole(player, "lobby")
				placeForRole(player)
			else
				placeForRole(player)
			end
		end)
		if player.Character then
			placeForRole(player)
		end
		if state == "running" then
			Net.event("Fx"):FireClient(player, "becameEco", { reason = "A rodada já começou: entre como Eco e tome um lugar!" })
		end
	end
	Players.PlayerAdded:Connect(hook)
	for _, player in Players:GetPlayers() do
		hook(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		clearHaunt(player)
		local r = runners["p" .. player.UserId]
		if r then
			removeRunner(r)
		end
		roundTakes[player] = nil
		ecoLastUse[player] = nil
	end)

	while true do
		local ok, err = pcall(runOnce)
		if not ok then
			warn("[Rounds] rodada interrompida:", err)
			pcall(resetRound)
			task.wait(2)
		end
	end
end

return Rounds

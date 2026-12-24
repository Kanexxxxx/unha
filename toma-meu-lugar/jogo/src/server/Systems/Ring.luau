--!strict
-- Rei da Bacia. De tempos em tempos abre a chamada: quem pula na cama elástica do pátio (ou aperta
-- ENTRAR) vai parar dentro da bacia de alumínio lá em cima. Na luta, o fundo é liso de sabão e quem cai
-- está fora. Ganha o último de pé; se o tempo acabar, quem derrubou mais (empate: mais Força).
-- Faltando gente, entram espantalhos vivos. O vencedor ganha moedas, Força e a coroa de tampinhas.
--
-- Estado para o cliente, em atributos de ReplicatedStorage:
--   RingPhase  "idle" | "call" | "fight"     RingUntil  hora do servidor em que a fase acaba
--   RingCount  quantos ainda estão na bacia     RingKing   nome do rei atual ("" se ninguém)
--   RingPad    onde fica a cama elástica (Vector3)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)
local World = require(script.Parent.World)
local Kit = require(script.Parent.Parent.World.Kit)
local Ragdoll = require(script.Parent.Parent.Lib.Ragdoll)
local Util = require(script.Parent.Parent.Lib.Util)

local R = Config.Ring

local Ring = {}

type Bot = { hum: Humanoid, nextPunch: number, nextThink: number }
type Fighter = {
	model: Model,
	root: BasePart,
	player: Player?,
	name: string,
	knocks: number,
	lastHitBy: Fighter?,
	lastHitAt: number,
	out: boolean,
	bot: Bot?,
}

local phase = "idle"
local fighters: { [Model]: Fighter } = {}
local rng = Random.new()
local currentKing: Player? = nil
local roundId = 0

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function setPhase(name: string, seconds: number)
	phase = name
	ReplicatedStorage:SetAttribute("RingPhase", name)
	ReplicatedStorage:SetAttribute("RingUntil", now() + seconds)
end

local function aliveCount(): number
	local n = 0
	for _, f in fighters do
		if not f.out then
			n += 1
		end
	end
	return n
end

local function publishCount()
	ReplicatedStorage:SetAttribute("RingCount", aliveCount())
end

local function fx(kind: string, data: { [string]: any })
	Net.event("Fx"):FireAllClients(kind, data)
end

local function spawnPoint(): CFrame
	local b = World.bacia
	local a = rng:NextNumber(0, math.pi * 2)
	local r = rng:NextNumber(0.15, 0.6) * b.radius
	local p = b.center + Vector3.new(math.cos(a) * r, 3.5, math.sin(a) * r)
	return CFrame.lookAt(p, Vector3.new(b.center.X, p.Y, b.center.Z))
end

local function rootOf(m: Model): BasePart?
	local r = m:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end

------------------------------------------------------------------ entrar
local function join(player: Player): boolean
	if phase ~= "call" then
		return false
	end
	local char = player.Character
	local root = char and rootOf(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not root or not hum or hum.Health <= 0 or fighters[char] then
		return false
	end
	if char:GetAttribute("Ragdolled") then
		return false
	end
	-- renasceu na chamada: o corpo velho sai da lista (um jogador, uma vaga)
	for m, f in fighters do
		if f.player == player then
			fighters[m] = nil
		end
	end
	Nests.dropCarried(char)
	local from = root.Position
	local to = spawnPoint()
	char:PivotTo(to)
	fighters[char] = {
		model = char,
		root = root,
		player = player,
		name = player.DisplayName,
		knocks = 0,
		lastHitBy = nil,
		lastHitAt = 0,
		out = false,
		bot = nil,
	}
	publishCount()
	fx("ringJump", { userId = player.UserId, from = from, to = to.Position })
	return true
end

local function onJoinRemote(player: Player)
	if not Util.allow(player, "JoinRing", 1, 2) then
		return
	end
	-- o botão é atalho para quem está no pátio, não teleporte do mapa todo
	local char = player.Character
	local root = char and rootOf(char)
	if not root or (root.Position - World.bacia.pad).Magnitude > R.JoinReach then
		return
	end
	join(player)
end

------------------------------------------------------------------ espantalhos
local STRAW = Color3.fromRGB(222, 186, 104)
local BURLAP = Color3.fromRGB(196, 168, 120)
local SHIRTS = { Color3.fromRGB(176, 52, 44), Color3.fromRGB(52, 96, 150), Color3.fromRGB(70, 120, 70), Color3.fromRGB(196, 140, 40) }

local function nc(): Kit.Props
	return { CanCollide = false, CanQuery = false, CanTouch = false, Massless = true, Anchored = false }
end

local function buildScarecrow(index: number): Model?
	local desc = Instance.new("HumanoidDescription")
	local shirt = SHIRTS[(index - 1) % #SHIRTS + 1]
	local denim = Color3.fromRGB(70, 88, 120)
	desc.HeadColor = BURLAP
	desc.TorsoColor = shirt
	desc.LeftArmColor = shirt
	desc.RightArmColor = shirt
	desc.LeftLegColor = denim
	desc.RightLegColor = denim
	desc.HeightScale = 1
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		warn("[Ringue] espantalho não montou: " .. tostring(model))
		return nil
	end
	local m = model :: Model
	m.Name = "Espantalho"
	m:SetAttribute("Espantalho", true)
	local head = m:FindFirstChild("Head") :: BasePart?
	local torso = m:FindFirstChild("UpperTorso") :: BasePart?
	if not head or not torso then
		m:Destroy()
		return nil
	end
	head.Transparency = 1
	for _, d in head:GetChildren() do
		if d:IsA("Decal") then
			d:Destroy()
		end
	end
	local function at(part: BasePart, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material, round: boolean)
		local p = if round then Kit.ellipsoid(m, size, part.CFrame * cf, color, mat, nc()) else Kit.part(m, size, part.CFrame * cf, color, mat, nc())
		Kit.weld(p, part)
	end
	-- cabeça de saco de estopa amarrada no pescoço, olhos de X costurados e boca em zigue-zague
	at(head, Vector3.new(1.9, 2.0, 1.8), CFrame.new(0, 0.15, 0), BURLAP, Enum.Material.Fabric, true)
	at(head, Vector3.new(1.3, 0.35, 1.3), CFrame.new(0, -0.8, 0), BURLAP:Lerp(Color3.new(0, 0, 0), 0.15), Enum.Material.Fabric, true)
	local thread = Color3.fromRGB(40, 30, 26)
	for _, sx in { -1, 1 } do
		for _, r in { 0.75, -0.75 } do
			at(head, Vector3.new(0.5, 0.09, 0.06), CFrame.new(sx * 0.42, 0.35, -0.9) * CFrame.Angles(0, 0, r), thread, Enum.Material.Fabric, false)
		end
	end
	for k = -2, 2 do
		at(head, Vector3.new(0.24, 0.07, 0.06), CFrame.new(k * 0.18, -0.25 + (k % 2) * 0.08, -0.9) * CFrame.Angles(0, 0, if k % 2 == 0 then 0.5 else -0.5), thread, Enum.Material.Fabric, false)
	end
	-- chapéu de palha com fita
	at(head, Vector3.new(0.2, 3.0, 3.0), CFrame.new(0, 0.95, 0) * CFrame.Angles(0, 0, math.rad(90)), STRAW, Enum.Material.Fabric, true)
	at(head, Vector3.new(1.6, 0.9, 1.6), CFrame.new(0, 1.3, 0), STRAW, Enum.Material.Fabric, true)
	at(head, Vector3.new(1.65, 0.22, 1.65), CFrame.new(0, 1.08, 0), Color3.fromRGB(150, 40, 36), Enum.Material.Fabric, true)
	-- palha saindo da gola, das mangas e da barra da calça
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2
		at(torso, Vector3.new(0.12, 0.6, 0.12), CFrame.new(math.cos(a) * 0.5, 1.05, math.sin(a) * 0.4) * CFrame.Angles(math.sin(a) * 0.6, 0, math.cos(a) * 0.6), STRAW, Enum.Material.Fabric, false)
	end
	for _, name in { "LeftHand", "RightHand", "LeftFoot", "RightFoot" } do
		local part = m:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			part.Transparency = if name:find("Hand") then 1 else 0
			for k = 0, 3 do
				at(part, Vector3.new(0.1, 0.7, 0.1), CFrame.new((k - 1.5) * 0.14, if name:find("Hand") then -0.1 else 0.5, 0) * CFrame.Angles(0, 0, (k - 1.5) * 0.25), STRAW, Enum.Material.Fabric, false)
			end
		end
	end
	-- corpo de pano: as peças quadradas somem e no lugar entra roupa estufada de palha
	local BOOT = Color3.fromRGB(70, 46, 32)
	local function stuff(name: string, scale: Vector3, offset: CFrame, color: Color3, mat: Enum.Material)
		local part = m:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			part.Transparency = 1
			at(part, part.Size * scale, offset, color, mat, true)
		end
	end
	stuff("UpperTorso", Vector3.new(1.05, 1.15, 1.25), CFrame.new(0, 0, 0), shirt, Enum.Material.Fabric)
	stuff("LowerTorso", Vector3.new(1.0, 1.6, 1.25), CFrame.new(0, 0.05, 0), denim, Enum.Material.Fabric)
	for _, side in { "Left", "Right" } do
		stuff(side .. "UpperArm", Vector3.new(0.82, 1.2, 0.82), CFrame.new(), shirt, Enum.Material.Fabric)
		stuff(side .. "LowerArm", Vector3.new(0.74, 1.25, 0.74), CFrame.new(), shirt:Lerp(Color3.new(0, 0, 0), 0.08), Enum.Material.Fabric)
		stuff(side .. "UpperLeg", Vector3.new(1.05, 1.2, 1.05), CFrame.new(), denim, Enum.Material.Fabric)
		stuff(side .. "LowerLeg", Vector3.new(1.0, 1.25, 1.0), CFrame.new(), denim:Lerp(Color3.new(0, 0, 0), 0.08), Enum.Material.Fabric)
		stuff(side .. "Foot", Vector3.new(1.15, 1.5, 1.35), CFrame.new(0, 0.05, -0.12), BOOT, Enum.Material.Leather)
	end
	-- costura grossa no meio da camisa e botões
	at(torso, Vector3.new(0.06, 1.2, 0.06), CFrame.new(0, 0, -torso.Size.Z * 0.62), thread, Enum.Material.Fabric, false)
	for k = 0, 2 do
		at(torso, Vector3.new(0.18, 0.18, 0.08), CFrame.new(0.12, 0.35 - k * 0.38, -torso.Size.Z * 0.62), Color3.fromRGB(236, 226, 200), Enum.Material.SmoothPlastic, true)
	end
	-- remendo xadrez na camisa
	at(torso, Vector3.new(0.6, 0.6, 0.06), CFrame.new(-0.42, -0.1, -torso.Size.Z * 0.6) * CFrame.Angles(0, 0, 0.2), Color3.fromRGB(236, 206, 120), Enum.Material.Fabric, false)
	local hum = m:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.WalkSpeed = 15
		hum.BreakJointsOnDeath = false
	end
	Ragdoll.prepare(m)
	return m
end

local function addBot(index: number, forRound: number?)
	local m = buildScarecrow(index)
	if not m then
		return
	end
	-- o espantalho demorou e a rodada já acabou (ou é outra): não entra
	if forRound and (forRound ~= roundId or (phase ~= "call" and phase ~= "fight")) then
		m:Destroy()
		return
	end
	local hum = m:FindFirstChildOfClass("Humanoid")
	local root = rootOf(m)
	if not hum or not root then
		m:Destroy()
		return
	end
	m:PivotTo(spawnPoint())
	m.Parent = World.npcs
	pcall(function()
		root:SetNetworkOwner(nil)
	end)
	fighters[m] = {
		model = m,
		root = root,
		player = nil,
		name = "Espantalho",
		knocks = 0,
		lastHitBy = nil,
		lastHitAt = 0,
		out = false,
		bot = { hum = hum, nextPunch = os.clock() + rng:NextNumber(1.5, 3), nextThink = 0 },
	}
	fx("ringJump", { userId = 0, from = World.bacia.pad, to = root.Position })
end

-- Soco do espantalho: menos forte que o de gente, mas com o fundo de sabão já basta
local function botPunch(f: Fighter, target: Fighter)
	local dir = (target.root.Position - f.root.Position) * Vector3.new(1, 0, 1)
	dir = if dir.Magnitude > 0.05 then dir.Unit else f.root.CFrame.LookVector
	local speed = rng:NextNumber(38, 52)
	local velocity = dir * speed + Vector3.new(0, 26, 0)
	local duration = 1.1
	target.lastHitBy = f
	target.lastHitAt = os.clock()
	local tp = target.player
	if tp then
		Ragdoll.apply(target.model, duration, velocity, false)
		target.model:SetAttribute("GraceUntil", os.clock() + duration + 0.6)
		Net.event("Ragdoll"):FireClient(tp, velocity, duration)
	else
		Ragdoll.apply(target.model, duration, velocity, true)
	end
	fx("ringBotPunch", { at = target.root.Position, dir = dir })
end

local function thinkBot(f: Fighter, t: number)
	local bot = f.bot :: Bot
	if f.model:GetAttribute("Ragdolled") or t < bot.nextThink then
		return
	end
	bot.nextThink = t + 0.25
	local best: Fighter? = nil
	local bestD = math.huge
	for _, o in fighters do
		if o ~= f and not o.out and not o.model:GetAttribute("Ragdolled") then
			local d = (o.root.Position - f.root.Position).Magnitude - (if o.player then 6 else 0)
			if d < bestD then
				best, bestD = o, d
			end
		end
	end
	if not best then
		return
	end
	local target = best :: Fighter
	local real = (target.root.Position - f.root.Position).Magnitude
	bot.hum:MoveTo(target.root.Position)
	if real < 5.5 and t >= bot.nextPunch then
		bot.nextPunch = t + rng:NextNumber(1.4, 2.4)
		local grace = target.model:GetAttribute("GraceUntil")
		if not (typeof(grace) == "number" and os.clock() < grace) then
			botPunch(f, target)
		end
	end
end

------------------------------------------------------------------ chamado pelo Combate
function Ring.isFighter(model: Model): boolean
	local f = fighters[model]
	return f ~= nil and not f.out
end

-- alguém (jogador) socou um lutador da bacia: guarda quem foi, para contar o derrubado
function Ring.noteHit(attacker: Model, victim: Model)
	local f = fighters[victim]
	local a = fighters[attacker]
	if f and a and not f.out then
		f.lastHitBy = a
		f.lastHitAt = os.clock()
	end
end

-- espantalho apanhou de jogador (o voo já foi aplicado pelo Combate)
function Ring.punched(model: Model, by: Player)
	local char = by.Character
	if char then
		Ring.noteHit(char, model)
	end
end

------------------------------------------------------------------ a rodada
local function knockOut(f: Fighter, fell: boolean)
	if f.out then
		return
	end
	f.out = true
	local by = f.lastHitBy
	-- só conta derrubada de quem caiu de verdade (resetar ou sair não dá ponto para ninguém)
	if fell and by and os.clock() - f.lastHitAt < 8 and not by.out then
		by.knocks += 1
		local bp = by.player
		if bp then
			Economy.addCoins(bp, 60, "ring", by.root.Position)
		end
	end
	fx("ringOut", { at = f.root.Position, userId = if f.player then f.player.UserId else 0, name = f.name })
	publishCount()
	if f.bot then
		local m = f.model
		task.delay(2.5, function()
			if m.Parent then
				m:Destroy()
			end
		end)
	end
end

local function checkFalls()
	local center = World.bacia.center
	local floorY = center.Y
	local rimR = World.bacia.radius + 4
	for m, f in fighters do
		if f.out then
			continue
		end
		local hum = m:FindFirstChildOfClass("Humanoid")
		local gone = not m.Parent or not f.root.Parent or not hum or hum.Health <= 0
		if f.player and (f.player.Parent ~= Players or f.player.Character ~= m) then
			gone = true
		end
		if gone then
			knockOut(f, false)
			continue
		end
		-- fora da bacia: caiu, passou da borda ou está pairando alto demais (corpo travado não fica de pé)
		local p = f.root.Position
		local flat = Vector3.new(p.X - center.X, 0, p.Z - center.Z).Magnitude
		if p.Y < floorY - 8 or flat > rimR or p.Y > floorY + 40 then
			knockOut(f, true)
		end
	end
end

local function crown(player: Player?)
	if currentKing and currentKing ~= player and currentKing.Parent == Players then
		currentKing:SetAttribute("RingKing", false)
	end
	currentKing = player
	if player then
		player:SetAttribute("RingKing", true)
		ReplicatedStorage:SetAttribute("RingKing", player.DisplayName)
	end
end

-- fim (ou rodada cancelada): espantalhos somem, quem ainda está na bacia volta para o pátio
local function returnAll()
	for m, f in fighters do
		if f.bot then
			if m.Parent then
				fx("poof", { at = f.root.Position })
				m:Destroy()
			end
		elseif not f.out and m.Parent then
			local a = rng:NextNumber(0, math.pi * 2)
			m:PivotTo(World.ringPad * CFrame.new(math.cos(a) * 8, 4, math.sin(a) * 8))
			fx("ringJump", { userId = if f.player then f.player.UserId else 0, from = f.root.Position, to = World.bacia.pad, back = true })
		end
	end
	table.clear(fighters)
	publishCount()
end

local function finish()
	-- quem venceu
	local alive: { Fighter } = {}
	for _, f in fighters do
		if not f.out then
			table.insert(alive, f)
		end
	end
	local function forceOf(f: Fighter): number
		local pl = f.player
		local p = if pl then PlayerData.get(pl) else nil
		return if p then p.force else 0
	end
	table.sort(alive, function(a: Fighter, b: Fighter)
		if a.knocks ~= b.knocks then
			return a.knocks > b.knocks
		end
		return forceOf(a) > forceOf(b)
	end)
	local winner = alive[1]
	if winner then
		local wp = winner.player
		if wp then
			local coins = Economy.addCoins(wp, 400 + winner.knocks * 150 + Economy.feito(wp, "ringue"), "ring", winner.root.Position)
			Economy.addForce(wp, 120 + winner.knocks * 40)
			Economy.progress(wp, "king")
			PlayerData.bump(wp, "kings")
			Economy.addFicha(wp, 3, "Rei da Bacia")
			crown(wp)
			fx("ringWin", { userId = wp.UserId, name = wp.DisplayName, knocks = winner.knocks, coins = coins, at = winner.root.Position })
		else
			fx("ringWin", { userId = 0, name = "Espantalho", knocks = winner.knocks, coins = 0, at = winner.root.Position })
		end
	end
	-- quem ficou de pé conta para a missão e volta para o pátio
	for _, f in alive do
		local pl = f.player
		if pl then
			Economy.progress(pl, "ring")
		end
	end
	task.wait(3)
	returnAll()
end

local fightPhase: () -> ()

local function runRound()
	roundId += 1
	setPhase("call", R.JoinSeconds)
	fx("ringCall", { seconds = R.JoinSeconds })
	local padFlat = Vector3.new(World.bacia.pad.X, 0, World.bacia.pad.Z)
	local callEnd = os.clock() + R.JoinSeconds
	while os.clock() < callEnd do
		for _, pl in Players:GetPlayers() do
			local c = pl.Character
			local root = c and rootOf(c)
			if c and root and not fighters[c] then
				local flat = Vector3.new(root.Position.X, 0, root.Position.Z)
				if (flat - padFlat).Magnitude < 5.5 and root.Position.Y < World.bacia.pad.Y + 7 then
					join(pl)
				end
			end
		end
		task.wait(0.2)
	end
	local humans = aliveCount()
	if humans == 0 then
		setPhase("idle", R.Every)
		return
	end
	-- completa com espantalhos (espera eles chegarem, com limite de tempo)
	local need = math.max(R.MinFighters, R.Fill) - humans
	local myRound = roundId
	local done = 0
	for i = 1, need do
		task.spawn(function()
			pcall(addBot, i, myRound)
			done += 1
		end)
	end
	local waitUntil = os.clock() + 8
	while done < need and os.clock() < waitUntil do
		task.wait(0.2)
	end
	if aliveCount() < 2 then
		-- sem adversário não tem luta (nem prêmio): todo mundo volta para o pátio
		fx("ringCancel", {})
		returnAll()
		setPhase("idle", R.Every)
		return
	end
	fightPhase()
end

fightPhase = function()
	setPhase("fight", R.FightSeconds)
	fx("ringFight", { count = aliveCount() })
	publishCount()
	local fightEnd = os.clock() + R.FightSeconds
	while os.clock() < fightEnd do
		checkFalls()
		local t = os.clock()
		for _, f in fighters do
			if f.bot and not f.out then
				local ok, err = pcall(thinkBot, f, t)
				if not ok then
					warn("[Ringue] espantalho: " .. tostring(err))
					knockOut(f, false)
				end
			end
		end
		if aliveCount() <= 1 then
			break
		end
		task.wait(0.15)
	end
	checkFalls()
	finish()
	setPhase("idle", R.Every)
end

function Ring.init()
	ReplicatedStorage:SetAttribute("RingPad", World.bacia.pad)
	ReplicatedStorage:SetAttribute("RingKing", "")
	ReplicatedStorage:SetAttribute("RingCount", 0)
	Net.event("JoinRing").OnServerEvent:Connect(onJoinRemote)
	Players.PlayerRemoving:Connect(function(player)
		if currentKing == player then
			currentKing = nil
			ReplicatedStorage:SetAttribute("RingKing", "")
		end
	end)
end

function Ring.start()
	-- a primeira rodada vem logo (quem acabou de entrar já vê como é); depois, a cada R.Every
	setPhase("idle", R.FirstAfter)
	task.wait(R.FirstAfter)
	while true do
		local ok, err = pcall(runRound)
		if not ok then
			warn("[Ringue] rodada falhou: " .. tostring(err))
			pcall(returnAll)
			setPhase("idle", R.Every)
		end
		local left = (ReplicatedStorage:GetAttribute("RingUntil") :: number? or now()) - now()
		task.wait(math.max(5, left))
	end
end

-- para os testes no servidor
Ring._runRound = runRound
Ring._fighters = fighters
Ring._join = join
Ring._addBot = addBot
Ring._fightPhase = function()
	fightPhase()
end

return Ring

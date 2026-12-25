--!strict
-- Ninhos, ovos e Trecos. Este sistema é dono de tudo que dá para pegar:
--   * a Chocadeira atira ovos no quintal;
--   * quem pega leva acima da cabeça (mais devagar) e, ao entrar no próprio ninho, o ovo vai
--     para uma vaga livre e começa a chocar;
--   * ovo chocado vira um Treco, que rende moedas por segundo no cofrinho;
--   * dá para roubar das vagas dos outros (se o ninho não estiver trancado);
--   * levou um soco carregando? Cai no chão. Coisa roubada que fica no chão volta para casa.
-- Quem carrega pode ser um jogador ou um gambá (qualquer Model com HumanoidRootPart).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Paginas = require(ReplicatedStorage.Shared.Paginas)
local Poderes = require(ReplicatedStorage.Shared.Poderes)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Types = require(ReplicatedStorage.Shared.Types)
local Chocadeira = require(script.Parent.Parent.World.Chocadeira)
local NestModel = require(script.Parent.Parent.World.NestModel)
local Kit = require(script.Parent.Parent.World.Kit)
local Economy = require(script.Parent.Economy)
local Monetization = require(script.Parent.Monetization)
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Parent.Lib.Util)
local World = require(script.Parent.World)

local C = Config.Colors
local N = Config.Nest
local E = Config.Eggs

local RETURN_HOME = 40 -- segundos no chão até coisa roubada voltar para casa
local CARRY_UP = 3.4 -- altura do que se carrega, para um corpo de tamanho normal

export type Item = {
	model: Model,
	core: BasePart,
	kind: string, -- "egg" | "treco"
	id: string, -- id do ovo (shared/Ovos) ou id do Treco
	rarity: string,
	left: number, -- ovo: segundos para chocar
	state: string, -- "flying" | "ground" | "carried" | "slot"
	nest: number, -- vaga: em qual ninho
	slot: number,
	home: Player?, -- de quem é (para voltar para casa); nil = ovo novo da Chocadeira
	carrier: Model?,
	weld: Weld?,
	wild: string?, -- brotou em qual ilha (nil = Chocadeira)
	petAt: number,
	since: number, -- quando entrou no estado atual (os.clock)
	hot: number, -- disputa: até quando este ovo raro está "quente" (os.clock)
	first: Player?, -- quem achou primeiro
	tomaram: { [Player]: boolean }?, -- quem já interceptou este ovo (dois amigos não ficam passando ele de mão em mão)
	nasceu: number?, -- até quando o recém-nascido não pode ser levado
	chased: boolean, -- alguém chegou perto enquanto estava quente
}

type NestState = {
	owner: Player?,
	slots: { [number]: Item },
	espera: { [number]: Types.SlotSave }, -- quem mora em vaga que hoje está fechada
	stored: number, -- moedas brutas no cofrinho (o multiplicador entra ao coletar)
	lockedUntil: number,
	lockReadyAt: number,
	prompt: ProximityPrompt?,
}

local Nests = {}

Nests.Intercepted = Util.signal() :: Util.Signal<Player, Player, string> -- quem tomou, de quem, id do ovo
Nests.Hatched = Util.signal() :: Util.Signal<Player, string, string, string> -- dono, id do Treco, raridade, id do ovo

local items: { [Model]: Item } = {}
local carrying: { [Model]: Item } = {} -- quem carrega → o que carrega
local nests: { NestState } = {}
local nestOf: { [Player]: number } = {}
local sacks: { [Player]: { Types.SlotSave } } = {} -- ovos na sacola das costas (fora das mãos)
local holding: Folder -- ovos em voo ficam aqui até pousar (o cliente desenha o voo)
local rng = Random.new()

local function now(): number
	return os.clock()
end

local function fxAll(kind: string, data: { [string]: any })
	Net.event("Fx"):FireAllClients(kind, data)
end

local function rootOf(m: Model): BasePart?
	local r = m:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end

local stand: { [Model]: Player } = {} -- só os testes usam: corpo de mentira -> pessoa
local function playerOf(m: Model?): Player?
	return if m then (stand[m] or Players:GetPlayerFromCharacter(m)) else nil
end

local function rarityOfTreco(id: string): string
	local def = Trecos.get(id)
	return if def then def.rarity else "comum"
end

------------------------------------------------------------------ modelos
local function templateFor(kind: string, id: string): Model?
	local folder = ReplicatedStorage:FindFirstChild("Moldes")
	if not folder then
		return nil
	end
	local t = folder:FindFirstChild(if kind == "egg" then "Ovo_" .. id else id)
	return if t and t:IsA("Model") then t else nil
end

local function makeModel(kind: string, id: string): (Model, BasePart)
	local t = templateFor(kind, id)
	local m: Model
	if t then
		m = t:Clone()
	else
		m = Instance.new("Model")
		local p = Instance.new("Part")
		p.Size = Vector3.new(2.6, 3.2, 2.6)
		p.Parent = m
		m.PrimaryPart = p
	end
	local core = m.PrimaryPart :: BasePart
	-- tudo soldado no núcleo: ancorar/soltar o núcleo move o conjunto
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
			d.Massless = true
			d.Anchored = false
			if d ~= core then
				Kit.weld(d, core)
			end
		end
	end
	core.Anchored = true
	m:SetAttribute("Kind", kind)
	m:SetAttribute("Id", id)
	return m, core
end

local function setState(item: Item, state: string)
	item.state = state
	item.since = now()
	item.model:SetAttribute("State", state)
	item.model:SetAttribute("Nest", item.nest)
	item.model:SetAttribute("Slot", item.slot)
	item.model:SetAttribute("Home", if item.home then item.home.UserId else 0)
	if item.kind == "egg" and state == "slot" then
		item.model:SetAttribute("HatchAt", Workspace:GetServerTimeNow() + item.left)
		item.model:SetAttribute("HatchTotal", Nests.hatchSeconds(item.id))
	else
		item.model:SetAttribute("HatchAt", nil)
	end
end

function Nests.hatchSeconds(id: string): number
	local o = Ovos.get(id)
	return if o then o.hatch else 15
end

local function newItem(kind: string, id: string): Item
	local m, core = makeModel(kind, id)
	local egg = if kind == "egg" then Ovos.get(id) else nil
	local rarity = if kind == "egg" then (if egg then egg.rarity else "comum") else rarityOfTreco(id)
	m.Name = if kind == "egg" then "Ovo" else id
	m:SetAttribute("Rarity", rarity)
	local item: Item = {
		model = m,
		core = core,
		kind = kind,
		id = id,
		rarity = rarity,
		left = if kind == "egg" then Nests.hatchSeconds(id) else 0,
		state = "ground",
		nest = 0,
		slot = 0,
		home = nil,
		carrier = nil,
		weld = nil,
		wild = nil,
		petAt = -999,
		since = now(),
		hot = 0,
		first = nil,
		chased = false,
	}
	items[m] = item
	m.Destroying:Connect(function()
		items[m] = nil
	end)
	return item
end

local function destroyItem(item: Item)
	local carrier = item.carrier
	if carrier then
		carrying[carrier] = nil
		carrier:SetAttribute("Carrying", nil)
		local pl = Players:GetPlayerFromCharacter(carrier)
		if pl then
			pl:SetAttribute("Carrying", nil)
		end
	end
	items[item.model] = nil
	item.model:Destroy()
end

------------------------------------------------------------------ salvar o ninho no perfil
-- a vaga abriu (passe confirmado, ninho reformado): quem estava guardado volta para ela
local acorda: (i: number) -> ()
local function syncProfile(player: Player)
	local p = PlayerData.get(player)
	local i = nestOf[player]
	if not p or not i then
		return
	end
	local st = nests[i]
	acorda(i)
	local out: { [string]: Types.SlotSave } = {}
	-- vagas além das abertas hoje (ex.: perdeu o VIP) continuam guardadas
	for n, s in st.espera do
		out[tostring(n)] = s
	end
	for slot, item in st.slots do
		out[tostring(slot)] = { kind = item.kind, id = item.id, left = math.ceil(item.left) }
	end
	p.nest = out
	PlayerData.markChanged(player)
end

------------------------------------------------------------------ colocar e tirar das vagas
local function freeSlot(i: number): number?
	local st = nests[i]
	local owner = st.owner
	if not owner then
		return nil
	end
	acorda(i)
	local open = PlayerData.slotCount(owner)
	for s = 1, open do
		if not st.slots[s] then
			return s
		end
	end
	return nil
end

-- nome, acessório e aura que o dono deu para a espécie: vão como atributos, o cliente desenha
function Nests.dress(item: Item)
	local p = if item.home then PlayerData.get(item.home) else nil
	local pet = if p and item.kind == "treco" then p.pets[item.id] else nil
	item.model:SetAttribute("Nome", if pet and pet.nome ~= "" then pet.nome else nil)
	item.model:SetAttribute("Acess", if pet and pet.acess ~= "" then pet.acess else nil)
	item.model:SetAttribute("AuraExtra", if pet and pet.aura ~= "" then pet.aura else nil)
end

local function putInSlot(item: Item, i: number, slot: number)
	local st = nests[i]
	local info = World.nests[i]
	item.nest = i
	item.slot = slot
	item.home = st.owner
	st.slots[slot] = item
	item.hot = 0
	Nests.dress(item)
	item.core.Anchored = true
	item.model:PivotTo(info.slots[slot])
	item.model.Parent = World.items
	setState(item, "slot")
end

local function releaseCarry(item: Item)
	local carrier = item.carrier
	if item.weld then
		item.weld:Destroy()
		item.weld = nil
	end
	if carrier then
		carrying[carrier] = nil
		carrier:SetAttribute("Carrying", nil)
		-- soltou, perdeu ou entregou: acabou a caça e acabou o roubo (senão o aviso ficava na tela)
		carrier:SetAttribute("Cacado", nil)
		carrier:SetAttribute("Roubado", nil)
		local pl = playerOf(carrier)
		if pl then
			pl:SetAttribute("Carrying", nil)
		end
	end
	item.carrier = nil
end

local function attach(item: Item, carrier: Model)
	local root = rootOf(carrier)
	if not root then
		return
	end
	if item.state == "slot" then
		local st = nests[item.nest]
		if st and st.slots[item.slot] == item then
			st.slots[item.slot] = nil
		end
	end
	item.carrier = carrier
	carrying[carrier] = item
	item.core.Anchored = false
	item.model:PivotTo(root.CFrame * CFrame.new(0, CARRY_UP * carrier:GetScale(), 0))
	local weld = Kit.weld(item.core, root)
	weld.Name = "Carga" -- o cliente leva o ovo até as mãos por esta solda
	item.weld = weld
	carrier:SetAttribute("Carrying", item.kind)
	local pl = playerOf(carrier)
	if pl then
		pl:SetAttribute("Carrying", item.kind)
		carrier:SetAttribute("Roubado", if item.home and item.home ~= pl then true else nil)
		-- quem carrega é dono da física do que carrega (sem tranco)
		pcall(function()
			item.core:SetNetworkOwner(pl)
		end)
	end
	setState(item, "carried")
end

local function dropToGround(item: Item, at: Vector3)
	releaseCarry(item)
	local ground = World.groundAt(at)
	if not ground or ground.Y < -20 then
		-- caiu da ilha: volta para casa ou some
		if item.home and nestOf[item.home] then
			local i = nestOf[item.home]
			local s = freeSlot(i)
			if s then
				putInSlot(item, i, s)
				syncProfile(item.home)
				return
			end
		end
		destroyItem(item)
		return
	end
	item.core.Anchored = true
	local yaw = rng:NextNumber(0, math.pi * 2)
	item.model:PivotTo(CFrame.new(ground) * CFrame.Angles(0, yaw, 0))
	item.model.Parent = World.items
	item.nest = 0
	item.slot = 0
	setState(item, "ground")
	fxAll("drop", { at = ground, rarity = item.rarity, kind = item.kind })
end

local function showSack(player: Player)
	local list = sacks[player]
	player:SetAttribute("Sacola", if list then #list else 0)
	local ids: { string } = {}
	for _, s in list or {} do
		table.insert(ids, s.id)
	end
	player:SetAttribute("SacolaOvos", table.concat(ids, ","))
end

-- levou soco: tudo que estava na sacola rola pelo chão, em roda
function Nests.spillSack(carrier: Model)
	local player = playerOf(carrier)
	local list = if player then sacks[player] else nil
	local root = rootOf(carrier)
	if not player or not list or #list == 0 or not root then
		return
	end
	sacks[player] = {}
	showSack(player)
	for n, s in list do
		local a = n / #list * math.pi * 2 + 0.7
		local item = newItem("egg", s.id)
		item.left = s.left
		dropToGround(item, root.Position + Vector3.new(math.cos(a) * 5, 0, math.sin(a) * 5))
	end
	fxAll("sackSpill", { at = root.Position, n = #list, userId = player.UserId })
end

-- Soco ou queda: quem carregava solta (chamado pelo Combate e pelos gambás)
function Nests.dropCarried(carrier: Model)
	local item = carrying[carrier]
	if not item then
		return
	end
	local root = rootOf(carrier)
	local at = if root then root.Position + root.CFrame.LookVector * 2 else item.core.Position
	dropToGround(item, at)
end

function Nests.isCarrying(carrier: Model): boolean
	return carrying[carrier] ~= nil
end

function Nests.carriedBy(carrier: Model): Item?
	return carrying[carrier]
end

-- Some com o que o carregador leva (gambá pulou da ilha com o ovo)
function Nests.loseCarried(carrier: Model)
	local item = carrying[carrier]
	if item then
		destroyItem(item)
	end
end

------------------------------------------------------------------ chocar
local function hatch(item: Item)
	local owner = item.home
	local i, slot = item.nest, item.slot
	local egg = Ovos.get(item.id)
	if not egg or not owner then
		return
	end
	local def = Trecos.get(Ovos.pickFrom(egg.pool, rng:NextNumber()))
	if not def then
		return
	end
	local pos = item.core.Position
	destroyItem(item)
	nests[i].slots[slot] = nil
	local t = newItem("treco", def.id)
	t.model:SetAttribute("Born", Workspace:GetServerTimeNow()) -- o cliente faz o Treco pular da casca
	putInSlot(t, i, slot)
	local p = PlayerData.get(owner)
	if p then
		local first = (p.album[def.id] or 0) == 0
		p.album[def.id] = (p.album[def.id] or 0) + 1
		PlayerData.bump(owner, "hatched")
		Economy.progress(owner, "hatch")
		if Config.RarityOrder[def.rarity] >= Config.RarityOrder["epico"] then
			Economy.progress(owner, "rare")
		end
		-- enquanto assiste ao nascimento ninguém bate no dono, e o recém-nascido não pode ser levado
		local cena = now() + Config.Nascer.Cena[Config.RarityOrder[def.rarity] or 1]
		t.nasceu = cena
		if owner.Character and not carrying[owner.Character] then
			owner:SetAttribute("CenaAte", cena)
		end
		fxAll("hatch", { egg = egg.id, at = pos, nest = i, slot = slot, id = def.id, rarity = def.rarity, userId = owner.UserId, first = first })
	end
	syncProfile(owner)
	Nests.Hatched:Fire(owner, def.id, def.rarity, egg.id)
end

------------------------------------------------------------------ Chocadeira
local function rollRarity(boost: number?): string
	local total = 0
	for _, r in E.Rarities do
		total += r.weight * (if (boost or 0) > 0 and r.id ~= "comum" then (boost :: number) else 1)
	end
	local x = rng:NextNumber(0, total)
	for _, r in E.Rarities do
		x -= r.weight * (if (boost or 0) > 0 and r.id ~= "comum" then (boost :: number) else 1)
		if x <= 0 then
			return r.id
		end
	end
	return "comum"
end

local function groundEggCount(): number
	local n = 0
	for _, it in items do
		if it.kind == "egg" and (it.state == "ground" or it.state == "flying") and not it.home and not it.wild then
			n += 1
		end
	end
	return n
end

local function landingSpot(): Vector3?
	for _ = 1, 8 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(34, 88)
		local p = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
		if World.nestAt(p) == 0 then
			local g = World.groundAt(p)
			if g and g.Y > -3 and g.Y < 6 then
				return g
			end
		end
	end
	return nil
end

-- Atira um ovo: a lata gira, o cliente desenha o arco, o ovo de verdade aparece ao pousar
function Nests.launchEgg(rarity: string?, target: Vector3?): boolean
	local to = target or landingSpot()
	if not to then
		return false
	end
	local r = rarity or rollRarity()
	local choc = World.choc
	local yaw = Chocadeira.yawTo(to)
	choc.turret:PivotTo(choc.turretPivot * CFrame.Angles(0, yaw, 0))
	local from = choc.muzzle.Position
	local dist = (Vector3.new(to.X, 0, to.Z) - Vector3.new(from.X, 0, from.Z)).Magnitude
	local flight = 1.1 + dist / 90
	local item = newItem("egg", r)
	setState(item, "flying")
	item.model.Parent = holding
	fxAll("launch", { egg = r, from = from, to = to, t = flight, rarity = r, yaw = yaw })
	task.delay(flight, function()
		if items[item.model] ~= item or item.state ~= "flying" then
			return
		end
		item.core.Anchored = true
		item.model:PivotTo(CFrame.new(to) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0))
		item.model.Parent = World.items
		setState(item, "ground")
		fxAll("land", { at = to, rarity = r })
	end)
	return true
end

------------------------------------------------------------------ pegar
local function canTakeFrom(player: Player, item: Item): (boolean, string?)
	if item.state == "ground" then
		return true, nil
	end
	if item.state == "slot" then
		local st = nests[item.nest]
		if not st or st.owner == player then
			return false, nil
		end
		if st.lockedUntil > now() then
			return false, "Ninho trancado! Espere o cadeado abrir."
		end
		if item.nasceu and item.nasceu > now() then
			return false, "Acabou de nascer. Espere ele abrir os olhos."
		end
		return true, nil
	end
	return false, nil
end

-- Ovo Épico ou melhor achado no chão fica "quente": todo mundo por perto vê, e tomar dele paga bem.
local D = Config.Dispute
local function contest(player: Player, char: Model, item: Item)
	if item.kind ~= "egg" or item.home or Config.RarityOrder[item.rarity] < 3 then
		return
	end
	local order = Config.RarityOrder[item.rarity] - 2
	local first = item.first
	if first and first ~= player and item.hot > now() then
		-- interceptou: a caça recomeça na mão de outra pessoa. Cada ovo paga uma vez só para cada um
		local tomaram = item.tomaram or {}
		item.tomaram = tomaram
		if not tomaram[player] then
			tomaram[player] = true
			Economy.addCoins(player, D.Steal * order + Economy.feito(player, "disputa"), "Interceptou!", item.core.Position)
			Economy.addForce(player, 15 * order)
			PlayerData.bump(player, "intercepts")
			Nests.Intercepted:Fire(player, first, item.id)
		end
		fxAll("intercept", { userId = player.UserId, name = player.DisplayName, from = first.UserId, fromName = first.DisplayName, rarity = item.rarity, id = item.id, at = item.core.Position })
	else
		fxAll("hunt", { userId = player.UserId, name = player.DisplayName, rarity = item.rarity, id = item.id, seconds = D.Seconds, at = item.core.Position })
	end
	item.first = player
	item.hot = now() + D.Seconds
	item.chased = false
	char:SetAttribute("Cacado", Workspace:GetServerTimeNow() + D.Seconds)
	-- um respiro para sair correndo antes do primeiro soco
	local grace = char:GetAttribute("GraceUntil")
	char:SetAttribute("GraceUntil", math.max(if typeof(grace) == "number" then grace else 0, now() + D.Shield))
end

local function pick(player: Player)
	if not Util.allow(player, "Pick", 4, 6) then
		return
	end
	local char = player.Character
	local root = char and rootOf(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not root or not hum or hum.Health <= 0 then
		return
	end
	if char:GetAttribute("Ragdolled") then
		return
	end
	player:SetAttribute("CenaAte", nil) -- está jogando: acabou a proteção de quem assiste
	local p = PlayerData.get(player)
	local full = carrying[char] ~= nil
	local sack = sacks[player] or {}
	local fits = if p then Formula.carryMax(p.sack, PlayerData.passes(player)) - 1 - #sack else 0
	if full and fits <= 0 then
		return
	end
	local best: Item? = nil
	local bestD = math.huge
	local why: string? = nil
	for _, it in items do
		local range = if it.state == "slot" then N.StealRange else E.PickupRange
		local d = (it.core.Position - root.Position).Magnitude
		-- com a mão cheia só cabe ovo do chão, e só o que não é de ninguém
		if full and (it.kind ~= "egg" or it.state ~= "ground" or it.home) then
			continue
		end
		if d <= range and d < bestD then
			local ok, reason = canTakeFrom(player, it)
			if ok then
				best, bestD = it, d
			elseif reason then
				why = reason
			end
		end
	end
	if not best then
		if why then
			Economy.notify(player, why, C.Tomato)
		end
		return
	end
	local fromNest = if best.state == "slot" then best.nest else 0
	local victim = if fromNest > 0 then nests[fromNest].owner else nil
	contest(player, char, best)
	if full then
		table.insert(sack, { kind = "egg", id = best.id, left = math.ceil(best.left) })
		sacks[player] = sack
		showSack(player)
		fxAll("sack", { userId = player.UserId, at = best.core.Position, id = best.id, rarity = best.rarity, n = #sack })
		destroyItem(best)
		return
	end
	attach(best, char)
	if victim then
		syncProfile(victim)
		Economy.notify(victim, `{player.DisplayName} está roubando do seu ninho!`, C.Tomato)
		fxAll("alarm", { nest = fromNest, thief = player.UserId, victim = victim.UserId })
	end
	best.wild = nil
	fxAll("pick", { userId = player.UserId, kind = best.kind, rarity = best.rarity, id = best.id, stolen = victim ~= nil })
end

local function drop(player: Player)
	if not Util.allow(player, "Drop", 3, 5) then
		return
	end
	local char = player.Character
	if char then
		Nests.dropCarried(char)
	end
end

-- Para os gambás: pegar um ovo (do chão ou de um ninho destrancado)
function Nests.npcTake(npc: Model, item: Item): boolean
	if carrying[npc] or items[item.model] ~= item or item.kind ~= "egg" then
		return false
	end
	if item.state == "slot" then
		local st = nests[item.nest]
		if not st or st.lockedUntil > now() then
			return false
		end
		local victim = st.owner
		local from = item.nest
		attach(item, npc)
		if victim then
			syncProfile(victim)
			Economy.notify(victim, "Um gambá está levando um ovo do seu ninho!", C.Tomato)
			fxAll("alarm", { nest = from, thief = 0, victim = victim.UserId })
		end
		return true
	elseif item.state == "ground" then
		attach(item, npc)
		return true
	end
	return false
end

-- Ovos que um gambá pode querer: chão e ninhos destrancados
function Nests.eggTargets(): { Item }
	local out: { Item } = {}
	for _, it in items do
		if it.kind == "egg" and not carrying[it.model] then
			if it.state == "ground" then
				table.insert(out, it)
			elseif it.state == "slot" then
				local st = nests[it.nest]
				local dono = Nests.ownerOf(it.nest)
				local alho = dono and dono:GetAttribute("Alho")
				if st and st.lockedUntil <= now() and not (typeof(alho) == "number" and alho > os.clock()) then
					table.insert(out, it)
				end
			end
		end
	end
	return out
end

-- adianta o choco de todos os ovos do ninho da pessoa; devolve em quantos mexeu
function Nests.adianta(player: Player, s: number): number
	local st = nests[nestOf[player] or 0]
	local n = 0
	if st then
		for _, it in st.slots do
			if it.kind == "egg" and it.left > 3 then
				it.left = math.max(3, it.left - s)
				it.model:SetAttribute("HatchAt", Workspace:GetServerTimeNow() + it.left)
				n += 1
			end
		end
	end
	return n
end

-- sempre-viva: no próximo tombo a pessoa não solta nada (vale uma vez)
function Nests.firme(carrier: Model): boolean
	local player = playerOf(carrier)
	local ate = player and player:GetAttribute("Firme")
	if not player or typeof(ate) ~= "number" or ate < os.clock() or not (carrying[carrier] or #(sacks[player] or {}) > 0) then
		return false
	end
	player:SetAttribute("Firme", 0)
	fxAll("usoFim", { kind = "sempreviva", userId = player.UserId, segurou = true })
	return true
end

function Nests.isLocked(i: number): boolean
	local st = nests[i]
	return st ~= nil and st.lockedUntil > now()
end

------------------------------------------------------------------ cofrinho, cadeado, vender
-- ninho sem dono: cada placa é um recado de alguém que já passou por ali
local VAGO = { "ALUGA-SE", "Volto já", "Em reforma", "Passo o ponto", "Fui à feira", "Cuidado: galo bravo", "Só de aluguel", "Mudei de galho" }
local function refreshSign(i: number)
	local st = nests[i]
	local info = World.nests[i]
	local owner = st.owner
	if owner then
		local p = PlayerData.get(owner)
		info.nameLabel.Text = owner.DisplayName
		info.subLabel.Text = if p then `{Config.NestNames[p.nestLevel] or ""}  ·  Força {Formula.short(p.force)}` else ""
	else
		info.nameLabel.Text = VAGO[(i - 1) % #VAGO + 1]
		info.subLabel.Text = "vago"
	end
	info.model:SetAttribute("Owner", if owner then owner.UserId else 0)
end

local function refreshSlots(i: number)
	acorda(i)
	local st = nests[i]
	local info = World.nests[i]
	local open = if st.owner then PlayerData.slotCount(st.owner) else 0
	for s, part in info.slotParts do
		part:SetAttribute("Open", s <= open)
		-- vaga que ainda não abriu nem aparece: o ninho cresce de verdade quando sobe de nível
		local cup = info.cups[s]
		if cup then
			cup.Parent = if s <= open then info.model else holding
		end
	end
	local p = if st.owner then PlayerData.get(st.owner) else nil
	NestModel.level(info, if p then p.nestLevel else 0)
end

local function collect(player: Player): number
	local i = nestOf[player]
	if not i then
		return 0
	end
	local st = nests[i]
	local amount = math.floor(st.stored)
	if amount <= 0 then
		return 0
	end
	st.stored -= amount
	local info = World.nests[i]
	info.piggy:SetAttribute("Stored", 0)
	local got = Economy.addCoins(player, amount, "Cofrinho", info.piggy.Position)
	PlayerData.bump(player, "collected", got)
	Economy.progress(player, "collect", got)
	fxAll("collect", { nest = i, amount = got, userId = player.UserId })
	return got
end
Nests.recolhe = collect

local function lockNest(player: Player, free: boolean?): boolean
	local i = nestOf[player]
	if not i then
		return false
	end
	local st = nests[i]
	local t = now()
	if st.lockedUntil > t then
		return false
	end
	if not free and st.lockReadyAt > t then
		Economy.notify(player, `Cadeado recarregando: {math.ceil(st.lockReadyAt - t)}s`, C.Cream)
		return false
	end
	local dur = if PlayerData.hasPass(player, "cadeado") then N.VipLockSeconds else N.LockSeconds
	dur += Nests.powers(i).cadeado
	st.lockedUntil = t + dur
	st.lockReadyAt = t + N.LockCooldown
	local info = World.nests[i]
	info.model:SetAttribute("LockedUntil", Workspace:GetServerTimeNow() + dur)
	info.model:SetAttribute("LockReadyAt", Workspace:GetServerTimeNow() + N.LockCooldown)
	for _, bar in info.barrier do
		if bar.Name == "Barrier" then
			bar.Transparency = 0.05
		end
	end
	fxAll("lock", { nest = i, seconds = dur })
	task.delay(dur, function()
		if st.lockedUntil <= now() + 0.05 then
			for _, bar in info.barrier do
				if bar.Name == "Barrier" then
					bar.Transparency = 1
				end
			end
			fxAll("unlock", { nest = i })
		end
	end)
	return true
end
function Nests.tranca(player: Player): boolean
	return lockNest(player, true)
end

local function sell(player: Player, slot: unknown)
	if not Util.allow(player, "Sell", 3, 5) then
		return
	end
	if typeof(slot) ~= "number" or slot ~= slot or slot ~= math.floor(slot) or slot < 1 or slot > N.MaxSlots then
		return
	end
	local i = nestOf[player]
	if not i then
		return
	end
	local st = nests[i]
	local item = st.slots[slot]
	if not item or item.kind ~= "treco" then
		return
	end
	local def = Trecos.get(item.id)
	if not def then
		return
	end
	local pos = item.core.Position
	st.slots[slot] = nil
	destroyItem(item)
	syncProfile(player)
	Economy.addCoins(player, Trecos.sellPrice(def), `Vendeu {def.name}`, pos)
	fxAll("sell", { at = pos, rarity = def.rarity })
end

------------------------------------------------------------------ dono entra e sai
local function conhece(s: Types.SlotSave): boolean
	return if s.kind == "egg" then Ovos.get(s.id) ~= nil else Trecos.get(s.id) ~= nil
end

-- Bicho que esta versão do jogo ainda não conhece (a pessoa jogou numa mais nova) e ovo que não coube na mochila ficam
-- em `depois`: nada é jogado fora. Quando der, voltam sozinhos para a mochila.
local function separa(p: Types.Profile)
	for key, s in table.clone(p.nest) do
		if not conhece(s) then
			table.insert(p.depois, s)
			p.nest[key] = nil
		end
	end
	for k = #p.bag, 1, -1 do
		if not conhece(p.bag[k]) then
			table.insert(p.depois, table.remove(p.bag, k) :: Types.SlotSave)
		end
	end
end

local function devolve(player: Player, p: Types.Profile)
	local cabe = Formula.bagSize(PlayerData.passes(player))
	for k = #p.depois, 1, -1 do
		if #p.bag >= cabe then
			break
		end
		if conhece(p.depois[k]) then
			table.insert(p.bag, table.remove(p.depois, k) :: Types.SlotSave)
		end
	end
end

local function assign(player: Player, p: Types.Profile)
	separa(p)
	devolve(player, p)
	local chosen = 0
	for i, st in nests do
		if not st.owner then
			chosen = i
			break
		end
	end
	if chosen == 0 then
		Economy.notify(player, "Todos os ninhos estão ocupados. Pegue ovos e espere vagar um!", C.Cream)
		return
	end
	local st = nests[chosen]
	st.owner = player
	st.stored = 0
	st.lockedUntil = 0
	st.lockReadyAt = 0
	nestOf[player] = chosen
	PlayerData.setNestIndex(player, chosen)
	World.nests[chosen].model:SetAttribute("LockedUntil", 0)
	-- devolve o que estava salvo; enquanto a pessoa dormia os ovos continuaram chocando
	local open = PlayerData.slotCount(player)
	local away = if p.seen > 0 then math.max(0, os.time() - p.seen) else 0
	local income = 0
	for key, s in p.nest do
		local n = tonumber(key)
		if n and n > open and (if s.kind == "egg" then Ovos.get(s.id) ~= nil else Trecos.get(s.id) ~= nil) then
			st.espera[n] = s -- vaga que hoje não está aberta (passe vencido ou ainda não confirmado): guardado até ela abrir
		elseif n and n >= 1 and n <= open then
			local valid = if s.kind == "egg" then Ovos.get(s.id) ~= nil else Trecos.get(s.id) ~= nil
			if valid then
				local it = newItem(s.kind, s.id)
				if s.kind == "egg" then
					it.left = math.max(1, s.left - away)
				else
					local def = Trecos.get(s.id)
					income += if def then def.income else 0
				end
				putInSlot(it, chosen, n)
			end
		end
	end
	local O = Config.Offline
	local slept = math.min(away, O.MaxHours * 3600)
	if slept > 120 and income > 0 then
		st.stored = income * (1 + Paginas.bonus(p.paginas)) * slept * O.CoinShare
		task.delay(6, function()
			if player.Parent then
				Economy.notify(player, "Enquanto você dormia o cofrinho juntou moeda. Passe lá!", C.Egg)
			end
		end)
	end
	sacks[player] = {}
	showSack(player)
	refreshSign(chosen)
	refreshSlots(chosen)
	-- o personagem nasce no ninho
	local char = player.Character
	if char then
		task.defer(function()
			char:PivotTo(World.nests[chosen].spawn)
		end)
	end
end

local function unassign(player: Player)
	local i = nestOf[player]
	if not i then
		return
	end
	syncProfile(player)
	local st = nests[i]
	for _, it in st.slots do
		destroyItem(it)
	end
	st.slots = {}
	st.espera = {}
	st.owner = nil
	st.stored = 0
	nestOf[player] = nil
	World.nests[i].piggy:SetAttribute("Stored", 0)
	refreshSign(i)
	refreshSlots(i)
	-- coisas deste jogador soltas por aí perdem o caminho de casa
	for _, it in items do
		if it.home == player and it.state ~= "slot" then
			it.home = nil
		end
	end
end

local function chamaProximo(saiu: Player, gente: { Player })
	for _, outro in gente do
		local dele = if outro ~= saiu and not nestOf[outro] then PlayerData.get(outro) else nil
		if dele then
			assign(outro, dele)
			syncProfile(outro)
			Economy.notify(outro, "Vagou um ninho e ele é seu. Pode trazer ovo!", C.Egg)
			break
		end
	end
end

function Nests.nestOf(player: Player): number
	return nestOf[player] or 0
end

function Nests.ownerOf(i: number): Player?
	local st = nests[i]
	return if st then st.owner else nil
end

------------------------------------------------------------------ mochila
local function bagRoom(player: Player): boolean
	local p = PlayerData.get(player)
	return p ~= nil and #p.bag < Formula.bagSize(PlayerData.passes(player))
end

-- guarda um ovo ou Treco: primeiro numa vaga do ninho, senão na mochila. Devolve onde ficou.
acorda = function(i: number)
	local st = nests[i]
	local owner = st.owner
	local p = owner and PlayerData.get(owner)
	if not owner or not p or next(st.espera) == nil then
		return
	end
	local open = PlayerData.slotCount(owner)
	for n, s in table.clone(st.espera) do
		if n <= open and st.espera[n] == s then
			st.espera[n] = nil
			if st.slots[n] then
				table.insert(p.bag, { kind = s.kind, id = s.id, left = s.left })
			else
				local it = newItem(s.kind, s.id)
				if s.kind == "egg" then
					it.left = math.max(1, s.left)
				end
				putInSlot(it, i, n)
			end
		end
	end
end

function Nests.stow(player: Player, s: Types.SlotSave, quiet: boolean?): string?
	local p = PlayerData.get(player)
	if not p then
		return nil
	end
	local i = nestOf[player]
	local slot = i and freeSlot(i)
	if i and slot then
		local it = newItem(s.kind, s.id)
		if s.kind == "egg" then
			it.left = math.max(1, s.left)
		end
		putInSlot(it, i, slot)
		syncProfile(player)
		if not quiet then
			fxAll("place", { at = it.core.Position, rarity = it.rarity, userId = player.UserId, kind = s.kind })
		end
		return "ninho"
	end
	if not bagRoom(player) then
		return nil
	end
	table.insert(p.bag, { kind = s.kind, id = s.id, left = s.left })
	PlayerData.markChanged(player)
	if not quiet then
		fxAll("bagged", { userId = player.UserId, kind = s.kind, id = s.id })
	end
	return "mochila"
end

-- vaga do ninho → mochila
function Nests.takeSlot(player: Player, slot: number): Types.SlotSave?
	local i = nestOf[player]
	if i then
		acorda(i)
	end
	local it = i and nests[i].slots[slot]
	if not i or not it then
		return nil
	end
	local s = { kind = it.kind, id = it.id, left = math.ceil(it.left) }
	nests[i].slots[slot] = nil
	destroyItem(it)
	return s
end

function Nests.putSlot(player: Player, slot: number, s: Types.SlotSave): boolean
	local i = nestOf[player]
	if i then
		acorda(i)
	end
	if not i or nests[i].slots[slot] or slot < 1 or slot > PlayerData.slotCount(player) then
		return false
	end
	local it = newItem(s.kind, s.id)
	if s.kind == "egg" then
		it.left = math.max(1, s.left)
	end
	putInSlot(it, i, slot)
	return true
end

function Nests.firstFree(player: Player): number?
	local i = nestOf[player]
	return if i then freeSlot(i) else nil
end

Nests.sync = syncProfile

-- o dono mudou nome, acessório ou aura: atualiza quem está no ninho
function Nests.redress(player: Player)
	local i = nestOf[player]
	if i then
		for _, it in nests[i].slots do
			Nests.dress(it)
		end
	end
end

-- o ninho subiu de nível (ou o passe abriu vagas)
function Nests.reopen(player: Player)
	local i = nestOf[player]
	if i then
		refreshSlots(i)
	end
end

-- pombo-correio: tira das mãos e manda para casa
function Nests.mailCarried(player: Player): (Types.SlotSave?, string?)
	local char = player.Character
	local item = if char then carrying[char] else nil
	if not char or not item then
		return nil, "Você não está carregando nada."
	end
	if item.home and item.home ~= player then
		return nil, "O pombo não leva coisa roubada. Corra!"
	end
	if not Nests.hasRoom(player) then
		return nil, "Ninho e mochila cheios."
	end
	local s = { kind = item.kind, id = item.id, left = math.ceil(item.left) }
	destroyItem(item)
	return s, nil
end

-- ovo comprado ou ganho na quermesse
function Nests.hasRoom(player: Player): boolean
	local i = nestOf[player]
	return i ~= nil and (freeSlot(i) ~= nil or bagRoom(player))
end

-- devolve onde o ovo ficou ("ninho" ou "mochila"). `quieto`: quem chamou é que conta para a pessoa
function Nests.give(player: Player, eggId: string, quieto: boolean?): string?
	if not nestOf[player] or not Ovos.get(eggId) then
		return nil
	end
	return Nests.stow(player, { kind = "egg", id = eggId, left = Nests.hatchSeconds(eggId) }, quieto)
end

local function egRain(player: Player): boolean
	fxAll("rain", { userId = player.UserId, name = player.DisplayName })
	task.spawn(function()
		for _ = 1, 12 do
			Nests.launchEgg(rollRarity(3))
			task.wait(0.35)
		end
	end)
	return true
end

------------------------------------------------------------------ poderes, carinho e ovos das ilhas
function Nests.powers(i: number): { [string]: number }
	local ids: { string } = {}
	for _, it in nests[i].slots do
		if it.kind == "treco" then
			table.insert(ids, it.id)
		end
	end
	return Poderes.sum(ids)
end

local PET_RANGE = 11
local PET_EVERY = 40 -- segundos até o mesmo Treco dar moeda de novo
local function pet(player: Player, model: unknown)
	if not Util.allow(player, "Pet", 2, 3) then
		return
	end
	if typeof(model) ~= "Instance" or not model:IsA("Model") then
		return
	end
	local it = items[model]
	local char = player.Character
	local root = char and rootOf(char)
	if not it or it.kind ~= "treco" or it.state ~= "slot" or not char or not root then
		return
	end
	if carrying[char] or char:GetAttribute("Ragdolled") or (it.core.Position - root.Position).Magnitude > PET_RANGE then
		return
	end
	local coins = 0
	local def = Trecos.get(it.id)
	if def and it.home == player and now() - it.petAt > PET_EVERY then
		it.petAt = now()
		coins = Economy.addCoins(player, math.max(5, def.income * 6), "Carinho", it.core.Position)
	end
	fxAll("pet", { model = it.model, userId = player.UserId, id = it.id, coins = coins })
end

Nests.groundEggCount = groundEggCount
function Nests.wildCount(ilha: string): number
	local n = 0
	for _, it in items do
		if it.wild == ilha then
			n += 1
		end
	end
	return n
end

function Nests.wildNear(at: Vector3, r: number): boolean
	for _, it in items do
		if it.wild and (it.core.Position - at).Magnitude < r then
			return true
		end
	end
	return false
end

-- um ovo brota do chão numa ilha
function Nests.spawnWild(ilha: string, eggId: string, at: Vector3): Item
	local item = newItem("egg", eggId)
	item.wild = ilha
	item.core.Anchored = true
	item.model:PivotTo(CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0))
	item.model:SetAttribute("Wild", ilha)
	setState(item, "ground")
	item.model.Parent = World.items
	return item
end

------------------------------------------------------------------ ciclo
local function tick(dt: number)
	-- chocar e render
	for i, st in nests do
		local owner = st.owner
		if owner then
			local p = PlayerData.get(owner)
			local income = 0
			local ready: { Item } = {}
			local buff = Nests.powers(i)
			for _, it in st.slots do
				if it.kind == "egg" then
					it.left -= dt * (1 + buff.choca)
					if buff.choca > 0 then -- o relógio que o cliente mostra acompanha o poder
						it.model:SetAttribute("HatchAt", Workspace:GetServerTimeNow() + it.left / (1 + buff.choca))
					end
					if it.left <= 0 then
						table.insert(ready, it)
					end
				else
					local def = Trecos.get(it.id)
					if def then
						income += def.income
					end
				end
			end
			for _, it in ready do
				hatch(it)
			end
			local ipe = owner:GetAttribute("Ipe") -- ninho florido rende o dobro
			income *= (1 + buff.renda) * (1 + (if p then Paginas.bonus(p.paginas) else 0)) * (if typeof(ipe) == "number" and ipe > os.clock() then 2 else 1)
			if buff.forca > 0 then
				Economy.addForce(owner, buff.forca * dt)
			end
			Economy.setRenda(owner, income)
			if income > 0 and p then
				st.stored += income * dt
				local shown = st.stored * Formula.coinMult(p.rebirths, PlayerData.passes(owner))
				World.nests[i].piggy:SetAttribute("Stored", math.floor(shown))
				World.nests[i].piggy:SetAttribute("Income", income * Formula.coinMult(p.rebirths, PlayerData.passes(owner)))
			end
		end
	end
	-- coisas no chão: ovo novo some, coisa roubada volta
	local t = now()
	for _, it in items do
		if it.state == "ground" then
			local age = t - it.since
			if it.home then
				if age > RETURN_HOME then
					local i = nestOf[it.home]
					local s = i and freeSlot(i)
					if i and s then
						local from = it.core.Position
						putInSlot(it, i, s)
						syncProfile(it.home)
						fxAll("returned", { from = from, to = it.core.Position, rarity = it.rarity, egg = if it.kind == "egg" then it.id else nil })
					else
						destroyItem(it)
					end
				end
			elseif age > (if it.wild then E.WildLifetime else E.Lifetime) then
				fxAll("poof", { at = it.core.Position })
				destroyItem(it)
			end
		end
	end
end

-- 4x por segundo: entrou no próprio ninho carregando? Guarda. Perto do cofrinho? Coleta.
local function fastTick()
	for player, i in nestOf do
		local char = player.Character
		local root = char and rootOf(char)
		if char and root then
			local inNest = World.nestAt(root.Position)
			local item = carrying[char]
			if item and inNest ~= i and item.hot > now() and not item.chased then
				for _, other in Players:GetPlayers() do
					local r = if other ~= player and other.Character then rootOf(other.Character) else nil
					if r and (r.Position - root.Position).Magnitude < D.Near then
						item.chased = true
					end
				end
			end
			local sack = sacks[player]
			if sack and #sack > 0 and inNest == i then
				-- esvazia a sacola um por vez, para dar gosto de ver
				if Nests.stow(player, sack[#sack]) then
					table.remove(sack)
					showSack(player)
				end
			end
			if item and inNest == i then
				local s = freeSlot(i)
				if s or bagRoom(player) then
					local wasStolen = item.home ~= nil and item.home ~= player
					if item.chased and item.hot > now() and item.first == player then
						fxAll("escaped", { userId = player.UserId, rarity = item.rarity, id = item.id })
						Economy.addCoins(player, D.Escape * (Config.RarityOrder[item.rarity] - 2) + Economy.feito(player, "disputa") // 2, "Escapou!", item.core.Position)
					end
					char:SetAttribute("Cacado", nil)
					if s then
						releaseCarry(item)
						putInSlot(item, i, s)
						syncProfile(player)
						fxAll("place", { at = item.core.Position, rarity = item.rarity, userId = player.UserId, kind = item.kind })
					else
						local save = { kind = item.kind, id = item.id, left = math.ceil(item.left) }
						destroyItem(item)
						Nests.stow(player, save)
					end
					if wasStolen then
						PlayerData.bump(player, "stolen")
						Economy.progress(player, "steal")
						Economy.addForce(player, 10)
					end
				elseif not char:GetAttribute("FullWarned") then
					char:SetAttribute("FullWarned", true)
					Economy.notify(player, "Ninho e mochila cheios! Venda alguém na mochila.", C.Tomato)
					task.delay(6, function()
						char:SetAttribute("FullWarned", nil)
					end)
				end
			end
			local piggy = World.nests[i].piggy
			if (piggy.Position - root.Position).Magnitude < N.CollectRange + 3 and nests[i].stored >= 1 then
				collect(player)
			end
		end
	end
	-- carregador morreu ou caiu da ilha
	for carrier, item in carrying do
		local root = rootOf(carrier)
		if not carrier.Parent or not root then
			dropToGround(item, item.core.Position)
		elseif root.Position.Y < -40 then
			Nests.loseCarried(carrier)
		end
	end
end

function Nests.init()
	holding = Instance.new("Folder")
	holding.Name = "OvosEmVoo"
	holding.Parent = ServerStorage
	for i, info in World.nests do
		nests[i] = { owner = nil, slots = {}, espera = {}, stored = 0, lockedUntil = 0, lockReadyAt = 0, prompt = nil }
		refreshSign(i)
		refreshSlots(i)
		-- cadeado: botão vermelho com toque/tecla
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Trancar"
		prompt.ObjectText = "Cadeado"
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 9
		prompt.RequiresLineOfSight = false
		prompt.Style = Enum.ProximityPromptStyle.Custom
		prompt.Parent = info.lockButton
		prompt.Triggered:Connect(function(player)
			if nests[i].owner ~= player then
				Economy.notify(player, "Esse cadeado não é seu.", C.Cream)
				return
			end
			lockNest(player)
		end)
		nests[i].prompt = prompt
	end

	Net.event("Pick").OnServerEvent:Connect(pick)
	Net.event("Drop").OnServerEvent:Connect(drop)
	Net.event("Pet").OnServerEvent:Connect(pet)
	Net.event("Sell").OnServerEvent:Connect(sell)
	Net.event("Collect").OnServerEvent:Connect(function(player)
		if Util.allow(player, "Collect", 2, 3) then
			collect(player)
		end
	end)
	Net.event("Lock").OnServerEvent:Connect(function(player)
		if Util.allow(player, "Lock", 1, 2) then
			lockNest(player)
		end
	end)

	PlayerData.Loaded:Connect(assign)
	PlayerData.Changed:Connect(function(player)
		local i = nestOf[player]
		if i then
			refreshSign(i)
		end
	end)
	Economy.Rebirthed:Connect(function(player)
		local i = nestOf[player]
		if i then
			refreshSlots(i)
		end
	end)
	PlayerData.Leaving:Connect(function(player, p)
		local char = player.Character
		if char then
			Nests.dropCarried(char)
		end
		local left = sacks[player]
		if left then -- saiu com ovo na sacola: não perde
			for _, s in left do
				table.insert(if #p.bag < Formula.bagSize(PlayerData.passes(player)) then p.bag else p.depois, s)
			end
		end
		sacks[player] = nil
		unassign(player)
		-- vagou um ninho: quem estava esperando entra nele
		chamaProximo(player, Players:GetPlayers())
	end)
	local function hookSpawn(player: Player)
		player.CharacterAdded:Connect(function(char)
			local i = nestOf[player]
			if i then
				task.defer(function()
					if char.Parent then
						char:PivotTo(World.nests[i].spawn)
					end
				end)
			end
		end)
	end
	Players.PlayerAdded:Connect(hookSpawn)
	for _, player in Players:GetPlayers() do
		hookSpawn(player) -- quem entrou enquanto o quintal era montado
	end

	Monetization.onProduct("chuva", egRain)
	Monetization.onProduct("cadeadoja", function(player)
		return lockNest(player, true)
	end)
	local _ = Catalog
end

function Nests.start()
	-- Chocadeira: um tiro a cada Config.Eggs.LaunchEvery, se não tiver ovo demais no chão
	task.spawn(function()
		task.wait(2)
		while true do
			if groundEggCount() < E.MaxOnGround then
				Nests.launchEgg()
			end
			task.wait(rng:NextNumber(E.LaunchEvery[1], E.LaunchEvery[2]))
		end
	end)
	task.spawn(function()
		while true do
			local dt = task.wait(1)
			tick(dt)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			fastTick()
		end
	end)
end

-- Para testes: estado resumido
function Nests.debug(): { [string]: any }
	local count: { [string]: number } = { ground = 0, flying = 0, carried = 0, slot = 0 }
	for _, it in items do
		count[it.state] = (count[it.state] or 0) + 1
	end
	local owners = {}
	for i, st in nests do
		owners[i] = if st.owner then st.owner.Name else "-"
	end
	return { items = count, owners = owners }
end

-- Para testes: põe um item direto numa vaga
function Nests.debugPlace(player: Player, kind: string, id: string, left: number?): Item?
	local i = nestOf[player]
	local s = i and freeSlot(i)
	if not i or not s then
		return nil
	end
	local it = newItem(kind, id)
	if left then
		it.left = left
	end
	putInSlot(it, i, s)
	syncProfile(player)
	return it
end

Nests._internal = { sacks = sacks, chama = chamaProximo, stand = stand, hatch = hatch, attach = attach, items = items, nests = nests, assign = assign, unassign = unassign, pick = pick, tick = tick, fastTick = fastTick, lockNest = lockNest, sell = sell }

return Nests

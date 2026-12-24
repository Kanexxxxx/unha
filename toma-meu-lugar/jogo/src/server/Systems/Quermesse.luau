--!strict
-- Quermesse: carroça do ovo (moeda), tacho da sorte e moringas (ficha ganha jogando).
-- O celular só pede. Distância, preço, vaga no ninho e sorteio são decididos aqui. O prêmio sorteado fica anotado no
-- perfil (`pendente`) e só é entregue quando a roda para: nada na tela conta o final antes, e quem sair no meio do
-- giro recebe quando voltar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Regra = require(ReplicatedStorage.Shared.Quermesse)
local Types = require(ReplicatedStorage.Shared.Types)
local Arraial = require(script.Parent.Parent.World.Arraial)
local TrecoModels = require(script.Parent.Parent.World.TrecoModels)
local Util = require(script.Parent.Parent.Lib.Util)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)
local World = require(script.Parent.World)

local REACH = 24

local Quermesse = {}
local rng = Random.new()
local busy: { [Player]: number } = {}
local info: Arraial.Info? = nil
local shown = -1

function Quermesse.info(): Arraial.Info?
	return info
end

local function answer(player: Player, kind: string, data: { [string]: any })
	Net.event("FairBack"):FireClient(player, kind, data)
end

local function refuse(player: Player, kind: string, why: string)
	answer(player, kind, { ok = false, why = why })
end

local function close(player: Player, at: Vector3): boolean
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return root ~= nil and root:IsA("BasePart") and (root.Position - at).Magnitude <= REACH
end

local FULL = "Ninho cheio! Venda um Treco e volte: o ovo precisa de vaga."

-- Tudo ou nada, sem pausa no meio: confere, cobra e entrega na mesma tacada.
function Quermesse.give(player: Player, prize: Types.PremioSave): string?
	if prize.kind == "coins" then
		Economy.addCoins(player, prize.n)
	elseif prize.kind == "force" then
		Economy.addForce(player, prize.n, true)
	elseif prize.kind == "ficha" then
		Economy.addFicha(player, prize.n)
	elseif prize.kind == "egg" and prize.egg then
		return Nests.give(player, prize.egg, true)
	end
	return "ja"
end

-- a roda parou (ou a pessoa voltou): entrega o que está anotado. Sem vaga para um ovo, ele continua anotado
function Quermesse.entrega(player: Player)
	local p = PlayerData.get(player)
	if not p or #p.pendente == 0 or (busy[player] or 0) > os.clock() then
		return
	end
	local ficou: { Types.PremioSave } = {}
	local lista = p.pendente
	p.pendente = {}
	for _, prize in lista do
		local onde = Quermesse.give(player, prize)
		if onde then
			answer(player, "entrega", { ok = true, kind = prize.kind, n = prize.n, egg = prize.egg, onde = onde })
		else
			table.insert(ficou, prize)
		end
	end
	for _, prize in ficou do
		table.insert(p.pendente, prize)
	end
	PlayerData.markChanged(player)
end

local function anota(player: Player, prize: Regra.Prize, segundos: number)
	local p = PlayerData.get(player)
	if not p then
		return
	end
	busy[player] = os.clock() + segundos
	table.insert(p.pendente, { kind = prize.kind, n = prize.n, egg = prize.egg })
	PlayerData.markChanged(player)
	task.delay(segundos + 0.05, function()
		if player.Parent then
			Quermesse.entrega(player)
		end
	end)
end

local function buyEgg(player: Player, slot: unknown, i: Arraial.Info)
	if typeof(slot) ~= "number" or slot ~= math.floor(slot) or slot < 1 or slot > 3 then
		return
	end
	local p = PlayerData.get(player)
	if not p then
		return
	end
	if not close(player, i.stall) then
		return refuse(player, "ovo", "Chegue mais perto da carroça.")
	end
	local id = Regra.stock(Regra.epoch(workspace:GetServerTimeNow()))[slot]
	local price = Regra.price(id, Formula.coinMult(p.rebirths, PlayerData.passes(player)))
	if p.coins < price then
		return refuse(player, "ovo", `Faltam {Formula.short(price - p.coins)} moedas.`)
	end
	if not Nests.hasRoom(player) then
		return refuse(player, "ovo", FULL)
	end
	local onde = Nests.give(player, id, true)
	if not onde then
		return
	end
	p.coins -= price
	PlayerData.bump(player, "ovosComprados")
	PlayerData.markChanged(player)
	answer(player, "ovo", { ok = true, slot = slot, egg = id, onde = onde })
end

-- Cobra a ficha. Devolve falso (e explica) se algo impedir. Tudo sem pausa no meio: dois toques não viram dois giros.
local function play(player: Player, kind: string, cost: number, at: Vector3): boolean
	local p = PlayerData.get(player)
	if not p then
		return false
	end
	if not close(player, at) then
		refuse(player, kind, "Chegue mais perto.")
		return false
	end
	if (busy[player] or 0) > os.clock() then
		return false
	end
	if p.fichas < cost then
		local n = cost - p.fichas
		refuse(player, kind, if n == 1 then "Falta 1 ficha. Missão cumprida dá ficha!" else `Faltam {n} fichas. Missão cumprida dá ficha!`)
		return false
	end
	-- a vaga é conferida antes de cobrar, porque o prêmio pode ser um ovo
	if #p.pendente >= 5 or not Nests.hasRoom(player) then
		refuse(player, kind, FULL)
		return false
	end
	p.fichas -= cost
	return true
end

-- pedido: "tacho" ou "boi"; com ":gratis" no fim é o giro da casa. Se a hora ainda não chegou, recusa: nunca troca
-- sozinho um giro de graça por um pago
local function spin(player: Player, pedido: string, i: Arraial.Info)
	local id, sufixo = string.match(pedido, "^(%a+)(.*)$")
	local roda = if id then Regra.Rodas[id] else nil
	local at = if id then i.wheels[id] else nil
	local p = PlayerData.get(player)
	if not roda or not at or not p or (sufixo ~= "" and sufixo ~= ":gratis") then
		return
	end
	if p.rebirths < roda.renasc then
		return refuse(player, "roda", "O Boi Estrela só gira para quem já renasceu uma vez.")
	end
	local gratis = sufixo == ":gratis"
	local agora = os.time()
	if gratis and Regra.falta(roda, p.gratis[roda.id], agora) > 0 then
		return refuse(player, "roda", "O giro de graça ainda não voltou.")
	end
	if not play(player, "roda", if gratis then 0 else roda.cost, at) then
		return
	end
	if gratis then
		p.gratis[roda.id] = agora
	end
	local slice = Regra.sorteia(roda.fatias, rng:NextNumber())
	PlayerData.bump(player, "giros")
	anota(player, roda.fatias[slice].prize, roda.tempo)
	answer(player, "roda", { ok = true, id = roda.id, slice = slice, gratis = gratis })
	Net.event("Fx"):FireAllClients("roda", { id = roda.id, slice = slice, userId = player.UserId })
end

local function smash(player: Player, id: string, i: Arraial.Info)
	local pot = Regra.pot(id)
	local at = i.pots[id]
	if not pot or not at or not play(player, "moringa", pot.cost, at) then
		return
	end
	local prize = Regra.draw(pot.odds, rng:NextNumber())
	PlayerData.bump(player, "moringas")
	anota(player, prize, Regra.SMASH_TIME)
	answer(player, "moringa", { ok = true, id = id, kind = prize.kind, n = prize.n, egg = prize.egg })
	Net.event("Fx"):FireAllClients("moringa", { id = id, userId = player.UserId })
end

function Quermesse.request(player: Player, kind: unknown, arg: unknown)
	if not Util.allow(player, "Fair", 2, 4) then
		return
	end
	local i = info
	if not i or typeof(kind) ~= "string" then
		return
	end
	if kind == "ovo" then
		buyEgg(player, arg, i)
	elseif kind == "roda" and typeof(arg) == "string" and #arg < 16 then
		spin(player, arg, i)
	elseif kind == "moringa" and typeof(arg) == "string" and #arg < 16 then
		smash(player, arg, i)
	end
end

-- troca os ovos expostos nos ninhos da carroça
function Quermesse.refresh(epoch: number)
	local i = info
	if not i or shown == epoch then
		return
	end
	shown = epoch
	local old = i.model:FindFirstChild("Vitrine")
	if old then
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "Vitrine"
	for n, id in Regra.stock(epoch) do
		local o = Ovos.get(id)
		local m = TrecoModels.eggOf(id, if o then o.rarity else "comum")
		m:ScaleTo(0.62)
		m.Name = "Ovo" .. n
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanTouch = false
				d.CanQuery = false
			end
		end
		local cf, size = m:GetBoundingBox()
		local spot = i.nests[n] * CFrame.new(0, size.Y / 2, 0) * CFrame.Angles(0, math.rad(20), math.rad((n - 2) * 7))
		m:PivotTo(spot * cf:ToObjectSpace(m:GetPivot()))
		m.Parent = f
	end
	f.Parent = i.model
end

function Quermesse.init()
	local yard = World.items.Parent
	info = Arraial.build(yard or workspace)
	Net.event("Fair").OnServerEvent:Connect(Quermesse.request)
	Players.PlayerRemoving:Connect(function(player)
		busy[player] = nil
	end)
	Quermesse.refresh(Regra.epoch(workspace:GetServerTimeNow()))
end

function Quermesse.start()
	while true do
		task.wait(2)
		Quermesse.refresh(Regra.epoch(workspace:GetServerTimeNow()))
		for _, player in Players:GetPlayers() do -- quem saiu no meio de um giro e voltou, ou estava sem vaga
			Quermesse.entrega(player)
		end
	end
end

Quermesse._busy = busy
return Quermesse

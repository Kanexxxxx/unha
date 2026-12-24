--!strict
-- Mochila: tudo que é seu e não está numa vaga do ninho. Também cuida de nome, acessório e aura de
-- cada bicho, do pombo-correio e das compras que mexem no ninho.
-- O cliente manda a posição E o id: se a lista mudou no caminho, o pedido cai fora.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Config = require(ReplicatedStorage.Shared.Config)
local Enfeites = require(ReplicatedStorage.Shared.Enfeites)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Types = require(ReplicatedStorage.Shared.Types)
local Util = require(script.Parent.Parent.Lib.Util)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)

local C = Config.Colors
type Save = Types.SlotSave

local Mochila = {}

local mailAt: { [Player]: number } = {}

local function whole(n: unknown, lo: number, hi: number): number?
	return if typeof(n) == "number" and n == math.floor(n) and n >= lo and n <= hi then n else nil
end

-- quanto vale ter isto numa vaga: Treco pela renda; ovo pela raridade (um lendário chocando vale mais
-- que quase todo mundo, um caipira só entra se sobrar lugar)
local EGG_WORTH: { [string]: number } = { comum = 3, raro = 22, epico = 160, lendario = 2500, mitico = 20000 }
function Mochila.worth(s: Save): number
	if s.kind == "egg" then
		local o = Ovos.get(s.id)
		return if o then EGG_WORTH[o.rarity] or 0 else 0
	end
	local def = Trecos.get(s.id)
	return if def then def.income else 0
end

-- põe nas vagas o melhor de tudo que você tem
function Mochila.tidy(player: Player): boolean
	local p = PlayerData.get(player)
	local open = PlayerData.slotCount(player)
	if not p or Nests.nestOf(player) == 0 then
		return false
	end
	type Row = { s: Save, slot: number }
	local all: { Row } = {}
	for slot = 1, open do
		local key = p.nest[tostring(slot)]
		if key then
			table.insert(all, { s = key, slot = slot })
		end
	end
	for _, s in p.bag do
		table.insert(all, { s = s, slot = 0 })
	end
	table.sort(all, function(a: Row, b: Row)
		local wa, wb = Mochila.worth(a.s), Mochila.worth(b.s)
		if wa ~= wb then
			return wa > wb
		end
		return a.slot > b.slot -- empate: quem já está no ninho fica
	end)
	local moved = false
	local coming: { Save } = {}
	local staying: { [number]: boolean } = {}
	local bag: { Save } = {}
	for n, r in all do
		if n <= open then
			if r.slot > 0 then
				staying[r.slot] = true
			else
				table.insert(coming, r.s)
				moved = true
			end
		elseif r.slot == 0 then
			table.insert(bag, r.s)
		end
	end
	for slot = 1, open do
		if not staying[slot] then
			local out = Nests.takeSlot(player, slot)
			if out then
				table.insert(bag, out)
			end
			local s = table.remove(coming, 1)
			if s then
				Nests.putSlot(player, slot, s)
			end
		end
	end
	p.bag = bag
	Nests.sync(player)
	return moved
end

function Mochila.op(player: Player, op: unknown, pos: unknown, id: unknown, slot: unknown): boolean
	local p = PlayerData.get(player)
	if not p or typeof(op) ~= "string" then
		return false
	end
	if op == "arrumar" then
		return Mochila.tidy(player)
	end
	if op == "guardar" then
		local s = whole(pos, 1, Config.Nest.MaxSlots)
		if not s or #p.bag >= Formula.bagSize(PlayerData.passes(player)) then
			return false
		end
		local out = Nests.takeSlot(player, s)
		if not out then
			return false
		end
		table.insert(p.bag, out)
		Nests.sync(player)
		return true
	end
	local at = whole(pos, 1, 400)
	local entry = if at then p.bag[at] else nil
	if not at or not entry or entry.id ~= id then
		return false
	end
	if op == "por" then
		local free = Nests.firstFree(player)
		if not free then
			return false
		end
		if Nests.putSlot(player, free, entry) then
			table.remove(p.bag, at)
			Nests.sync(player)
			return true
		end
	elseif op == "trocar" then
		local s = whole(slot, 1, Config.Nest.MaxSlots)
		if not s or s > PlayerData.slotCount(player) then
			return false -- vaga que não existe: recusa antes de mexer em qualquer coisa
		end
		local out = Nests.takeSlot(player, s)
		if Nests.putSlot(player, s, entry) then
			if out then
				p.bag[at] = out
			else
				table.remove(p.bag, at)
			end
			Nests.sync(player)
			return true
		elseif out then
			Nests.putSlot(player, s, out) -- não deu: quem estava lá volta para o lugar
		end
	elseif op == "vender" and entry.kind == "treco" then
		local def = Trecos.get(entry.id)
		if def then
			table.remove(p.bag, at)
			Economy.addCoins(player, Trecos.sellPrice(def), `Vendeu {def.name}`)
			return true
		end
	end
	return false
end

------------------------------------------------------------------ nome, acessório e aura
local function petOf(p: Types.Profile, id: string): Types.PetSave
	local pet = p.pets[id]
	if not pet then
		pet = { nome = "", acess = "", aura = "" }
		p.pets[id] = pet
	end
	return pet
end

-- o companheiro e a aura de cada um viajam como atributos do jogador
function Mochila.show(player: Player)
	local p = PlayerData.get(player)
	if not p then
		return
	end
	local pet = p.pets[p.mate]
	player:SetAttribute("MateNome", if pet then pet.nome else "")
	player:SetAttribute("MateAcess", if pet then pet.acess else "")
	player:SetAttribute("MateAura", if pet then pet.aura else "")
	player:SetAttribute("Aura", p.aura)
end

-- o nome passa pelo filtro do Roblox antes de qualquer um ver
local function clean(player: Player, text: string): string?
	local trimmed = string.gsub(string.gsub(text, "%c", ""), "^%s*(.-)%s*$", "%1")
	local n = utf8.len(trimmed)
	if not n or n > Enfeites.NOME_MAX then
		return nil
	end
	if n == 0 then
		return ""
	end
	local ok, out = pcall(function()
		return TextService:FilterStringAsync(trimmed, player.UserId):GetNonChatStringForBroadcastAsync()
	end)
	if not ok or string.find(out, "#", 1, true) then
		return nil
	end
	return out
end

function Mochila.adorn(player: Player, id: unknown, field: unknown, value: unknown): boolean
	local p = PlayerData.get(player)
	if not p or typeof(id) ~= "string" or typeof(field) ~= "string" or typeof(value) ~= "string" or #value > 80 or #id > 32 then
		return false
	end
	if id == "" then
		if field ~= "aura" or (value ~= "" and not p.owned["au_" .. value]) then
			return false
		end
		p.aura = value
	else
		if not Trecos.get(id) or (p.album[id] or 0) < 1 then
			return false
		end
		if field == "nome" then
			local name = clean(player, value)
			if not name then
				Economy.notify(player, "Esse nome não passou. Tente outro.", C.Tomato)
				return false
			end
			petOf(p, id).nome = name
		elseif field == "acess" and (value == "" or (Enfeites.acessorio(value) ~= nil and p.owned["ac_" .. value])) then
			petOf(p, id).acess = value
		elseif field == "aura" and (value == "" or (Enfeites.aura(value) ~= nil and p.owned["au_" .. value])) then
			petOf(p, id).aura = value
		else
			return false
		end
	end
	Nests.redress(player)
	Mochila.show(player)
	PlayerData.markChanged(player)
	return true
end

------------------------------------------------------------------ pombo-correio
function Mochila.mail(player: Player): boolean
	local p = PlayerData.get(player)
	if not p then
		return false
	end
	local free = PlayerData.hasPass(player, "pombal")
	if p.correio < 1 and not free then
		Economy.notify(player, "Acabaram os pombos. A Dona Chica vende na Vendinha.", C.Cream)
		return false
	end
	local t = os.clock()
	local wait_ = (mailAt[player] or 0) - t
	if wait_ > 0 then
		Economy.notify(player, `O pombo está descansando: {math.ceil(wait_)}s`, C.Cream)
		return false
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local at = if root and root:IsA("BasePart") then root.Position else Vector3.zero
	local s, why = Nests.mailCarried(player)
	if not s then
		if why then
			Economy.notify(player, why, C.Tomato)
		end
		return false
	end
	mailAt[player] = t + Config.Courier.Cooldown
	if not free then
		p.correio -= 1
	end
	if char then
		char:SetAttribute("Cacado", nil)
	end
	local where = Nests.stow(player, s, true)
	Net.event("Fx"):FireAllClients("pombo", { userId = player.UserId, at = at, kind = s.kind, id = s.id, where = where })
	PlayerData.markChanged(player)
	return true
end

function Mochila.init()
	Net.event("Mochila").OnServerEvent:Connect(function(player, op, pos, id, slot)
		if Util.allow(player, "Mochila", 5, 8) then
			Mochila.op(player, op, pos, id, slot)
		end
	end)
	Net.event("Bicho").OnServerEvent:Connect(function(player, id, field, value)
		if Util.allow(player, "Bicho", 2, 5) then
			Mochila.adorn(player, id, field, value)
		end
	end)
	Net.event("Pombo").OnServerEvent:Connect(function(player)
		if Util.allow(player, "Pombo", 1, 2) then
			Mochila.mail(player)
		end
	end)
	PlayerData.Loaded:Connect(Mochila.show)
	PlayerData.Changed:Connect(function(player, p)
		if player:GetAttribute("_mate") ~= p.mate then -- trocou de companheiro: leva nome e enfeite junto
			player:SetAttribute("_mate", p.mate)
			Mochila.show(player)
		end
	end)
	Economy.NestUp:Connect(function(player, level)
		Nests.reopen(player)
		Net.event("Fx"):FireAllClients("nestUp", { userId = player.UserId, nest = Nests.nestOf(player), level = level })
	end)
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		mailAt[player] = nil
	end)
end

return Mochila

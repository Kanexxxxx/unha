--!strict
-- A canastra do porão: uma por casa, uma vez por dia para cada pessoa. Quem abre as cinco no mesmo dia
-- ganha um ovo épico. Distância, dia e prêmio são conferidos aqui.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Casas = require(ReplicatedStorage.Shared.Casas)
local Net = require(ReplicatedStorage.Shared.Net)
local Casinhas = require(script.Parent.Parent.World.Casinhas)
local Util = require(script.Parent.Parent.Lib.Util)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)

local Porao = {}
Porao.EGG = "epico" -- Ovo de Chita

function Porao.today(): number
	return math.floor(os.time() / 86400)
end

local function tell(player: Player, data: { [string]: any })
	Net.event("Bau"):FireClient(player, data)
end

function Porao.open(player: Player, id: unknown)
	local c = if typeof(id) == "string" then Casas.get(id) else nil
	local h = if c then Casinhas.list[c.id] else nil
	local p = PlayerData.get(player)
	if not c or not h or not p then
		return
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") or (root.Position - h.chest).Magnitude > 16 then
		return
	end
	local day = Porao.today()
	if p.porao.dia ~= day then
		p.porao = { dia = day, abertas = {}, ovo = false }
	end
	local list = p.porao.abertas
	if table.find(list, c.id) and not (#list == #Casas.List and not p.porao.ovo) then
		return tell(player, { ok = false, id = c.id, why = "Já abriu esta hoje. Amanhã ela enche de novo." })
	end
	local coins = 0
	if not table.find(list, c.id) then
		table.insert(list, c.id)
		coins = Economy.addCoins(player, c.coins, "bau")
		Economy.addFicha(player, Casas.FICHA)
	end
	-- as cinco: o ovo só conta como entregue se couber no ninho; senão, volte com vaga
	local egg = false
	if #list == #Casas.List and not p.porao.ovo and Nests.hasRoom(player) and Nests.give(player, Porao.EGG) then
		p.porao.ovo = true
		egg = true
	end
	PlayerData.markChanged(player)
	tell(player, { ok = true, id = c.id, coins = coins, ficha = if coins > 0 then Casas.FICHA else 0, n = #list, total = #Casas.List, egg = egg, full = #list == #Casas.List and not p.porao.ovo })
end

function Porao.start()
	ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
		if prompt.Name == "Casa_bau" and Util.allow(player, "Bau", 2, 3) then
			Porao.open(player, prompt:GetAttribute("Casa"))
		end
	end)
end

return Porao

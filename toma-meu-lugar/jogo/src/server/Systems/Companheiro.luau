--!strict
-- Quem anda com você. Qualquer Treco que já nasceu no seu ninho pode sair para passear.
-- O servidor guarda a escolha e avisa todo mundo por um atributo do jogador ("Companheiro");
-- o corpo dele é desenhado no aparelho de cada um (client/Controllers/Companheiro).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Util = require(script.Parent.Parent.Lib.Util)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)

local Companheiro = {}

-- "" = ninguém. Só vale quem já nasceu no ninho da pessoa.
function Companheiro.set(player: Player, id: unknown): boolean
	local p = PlayerData.get(player)
	if not p or typeof(id) ~= "string" then
		return false
	end
	if id ~= "" and (not Trecos.get(id) or (p.album[id] or 0) < 1) then
		return false
	end
	p.mate = id
	player:SetAttribute("Companheiro", id)
	PlayerData.markChanged(player)
	return true
end

function Companheiro.init()
	PlayerData.Loaded:Connect(function(player, profile)
		player:SetAttribute("Companheiro", profile.mate)
	end)
	-- o primeiro que nasce já sai andando atrás
	Nests.Hatched:Connect(function(player, id)
		local p = PlayerData.get(player)
		if p and p.mate == "" and not p.stats.mateChosen then
			Companheiro.set(player, id)
		end
	end)
	Net.event("Mate").OnServerEvent:Connect(function(player, id)
		if Util.allow(player, "Mate", 2, 4) and Companheiro.set(player, id) then
			PlayerData.bump(player, "mateChosen") -- escolheu: não mexo mais sozinho
		end
	end)
end

return Companheiro

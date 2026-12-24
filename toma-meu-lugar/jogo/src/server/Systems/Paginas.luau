--!strict
-- Página do álbum completa: paga as fichas uma vez só e liga o bônus de renda do ninho (Nests lê p.paginas).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Lista = require(ReplicatedStorage.Shared.Paginas)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)

local Paginas = {}

-- confere tudo de novo; devolve quantas páginas fecharam agora
function Paginas.conferir(player: Player): number
	local p = PlayerData.get(player)
	if not p then
		return 0
	end
	local novas = 0
	for _, pg in Lista.List do
		if not p.paginas[pg.id] and Lista.tem(pg, p.album) == #pg.bichos then
			p.paginas[pg.id] = true
			novas += 1
			Economy.addFicha(player, Lista.fichas(pg))
			Net.event("Fx"):FireClient(player, "pagina", { id = pg.id })
		end
	end
	if novas > 0 then
		PlayerData.markChanged(player)
	end
	return novas
end

function Paginas.init()
	Nests.Hatched:Connect(function(player)
		-- espera a cena do nascimento sair da tela; quem fechar o jogo antes recebe na volta
		task.delay(10, function()
			if player.Parent then
				Paginas.conferir(player)
			end
		end)
	end)
	PlayerData.Loaded:Connect(function(player)
		task.delay(12, function()
			if player.Parent then
				Paginas.conferir(player)
			end
		end)
	end)
end

return Paginas

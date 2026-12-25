--!strict
-- Ponto de entrada do celular/computador de cada jogador. Liga os controladores em duas fases
-- (init de todos, depois start de todos), na mesma ordem sempre.

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Controllers = script:WaitForChild("Controllers")
local Shake = require(script:WaitForChild("Lib"):WaitForChild("Shake"))

-- espera o mundo chegar e o servidor terminar de montar tudo (canais, quintal, moldes)
if not game:IsLoaded() then
	game.Loaded:Wait()
end
-- a capa de entrada (ReplicatedFirst) acompanha por aqui
ReplicatedFirst:SetAttribute("Fase", 2)
local t0 = os.clock()
while not ReplicatedStorage:GetAttribute("ServerReady") and os.clock() - t0 < 70 do
	task.wait(0.2)
end

ReplicatedFirst:SetAttribute("Fase", 3)

-- a lista de jogadores padrão cobre o placar no celular; a mochila não é usada
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local ORDER = {
	"State",
	"Audio",
	"Music",
	"Hud",
	"Chamado",
	"Animate",
	"Vida",
	"Aura",
	"Combat",
	"Cards",
	"Vestir",
	"Ficha",
	"Shop",
	"Mochila",
	"Album",
	"Daily",
	"Renascer",
	"Filme",
	"Tutorial",
	"Nascimento",
	"Fx",
	"Ring",
	"Voo",
	"Luva",
	"Mundo",
	"Reforma",
	"Mexe",
	"Usos",
	"Cesta",
	"Ranking",
	"Moradores",
	"Balanco",
	"Mapa",
	"Transicao",
	"Portas",
	"Companheiro",
	"Roleta",
	"Quermesse",
	"Casas",
	"Clima",
	"Passos",
	"Miudezas",
	"Lagoa",
	"Chefe",
	"Marcos",
	"Gruta",
	"Sentir",
	"Olho",
	"Horizonte", -- por último: só recolhe o que sobrou parado no mapa
}

local loaded: { { name: string, mod: any } } = {}
for _, name in ORDER do
	local ok, mod = pcall(require, Controllers:WaitForChild(name) :: ModuleScript)
	if ok then
		table.insert(loaded, { name = name, mod = mod })
	else
		warn(`[Cliente] falhou ao carregar {name}: {mod}`)
	end
end

ReplicatedFirst:SetAttribute("Fase", 4)
Shake.init()
for _, entry in loaded do
	if typeof(entry.mod.init) == "function" then
		local ok, err = pcall(entry.mod.init)
		if not ok then
			warn(`[Cliente] init de {entry.name} falhou: {err}`)
		end
	end
end
for _, entry in loaded do
	if typeof(entry.mod.start) == "function" then
		task.spawn(function()
			local ok, err = pcall(entry.mod.start)
			if not ok then
				warn(`[Cliente] start de {entry.name} falhou: {err}`)
			end
		end)
	end
end

-- a capa só abre com o corpo no chão e os dados na mão; se o filminho vai passar, espera ele estar montado
task.spawn(function()
	local State = require(Controllers:WaitForChild("State")) :: any
	local Filme = require(Controllers:WaitForChild("Filme")) :: any
	local me = game:GetService("Players").LocalPlayer
	local pediu = os.clock()
	while os.clock() - pediu < 20 and not (State.profile ~= nil and me.Character ~= nil and me.Character:FindFirstChild("HumanoidRootPart") ~= nil) do
		task.wait(0.1)
	end
	task.wait(0.8) -- o tutorial chama o filminho meio segundo depois dos dados
	pediu = os.clock()
	while Filme.montando and os.clock() - pediu < 20 do
		task.wait(0.05)
	end
	ReplicatedFirst:SetAttribute("Fase", 5)
end)

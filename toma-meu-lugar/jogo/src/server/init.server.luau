--!strict
-- Único Script do servidor. Liga os sistemas em duas fases: primeiro todos preparam (init),
-- depois todos começam (start). Ordem fixa, para não depender da ordem das pastas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
Net.init()

local Systems = script.Systems
local ORDER = { "PlayerData", "Economy", "Monetization", "World", "Nests", "Mochila", "Paginas", "Viagem", "Achados", "Moradores", "Portas", "Companheiro", "Quermesse", "Porao", "Eventos", "Thieves", "Ring", "Usos", "Records", "Ranking", "Chefe", "Marcos", "Combat", "Body", "Rescue", "Passeio" }

type System = { init: (() -> ())?, start: (() -> ())? }

local loaded: { { name: string, mod: System } } = {}
for _, name in ORDER do
	local moduleScript = Systems:FindFirstChild(name)
	assert(moduleScript and moduleScript:IsA("ModuleScript"), `Sistema ausente: {name}`)
	table.insert(loaded, { name = name, mod = require(moduleScript) :: any })
end

for _, entry in loaded do
	local init = entry.mod.init
	if init then
		local ok, err = pcall(init)
		if not ok then
			warn(`[Boot] {entry.name}.init falhou: {err}`)
		end
	end
end

for _, entry in loaded do
	local start = entry.mod.start
	if start then
		task.spawn(function()
			local ok, err = pcall(start)
			if not ok then
				warn(`[Boot] {entry.name}.start falhou: {err}`)
			end
		end)
	end
end

ReplicatedStorage:SetAttribute("ServerReady", true)
print("[Boot] Soco no Ninho pronto")

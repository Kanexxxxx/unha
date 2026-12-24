--!strict
-- Quando uma cena toma a tela (nascimento, historinha, roleta), o resto sai de cena: placar, botões, dicas, recados,
-- alavanca de andar e pedidos de ação. Quando ela acaba, tudo volta como estava. Quem quer falar enquanto isso espera:
-- `Palco.ocupado()` diz se há cena e `Palco.Mudou` avisa quando começa e quando termina.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Signal = require(ReplicatedStorage.Shared.Signal)

local Palco = {}
Palco.Mudou = Signal.new()

local donos: { [string]: { string } } = {}
local n = 0
local escondidos: { [ScreenGui]: boolean } = {}
local conn: RBXScriptConnection? = nil
local promptsAntes = true

local function controles(on: boolean)
	local me = Players.LocalPlayer
	local ps = me and me:FindFirstChildOfClass("PlayerScripts")
	local pm = ps and ps:FindFirstChild("PlayerModule")
	if not pm or not pm:IsA("ModuleScript") then
		return
	end
	pcall(function()
		local c = (require(pm) :: any):GetControls()
		if on then
			c:Enable()
		else
			c:Disable()
		end
	end)
end

local function fica(nome: string): boolean
	for _, lista in donos do
		if table.find(lista, nome) then
			return true
		end
	end
	return false
end

local function arruma()
	local me = Players.LocalPlayer
	local gui = me and me:FindFirstChildOfClass("PlayerGui")
	if not gui then
		return
	end
	for _, g in gui:GetChildren() do
		if g:IsA("ScreenGui") then
			if n > 0 and g.Enabled and not fica(g.Name) then
				escondidos[g] = true
				g.Enabled = false
			elseif escondidos[g] and (n == 0 or fica(g.Name)) then
				escondidos[g] = nil
				g.Enabled = true
			end
		end
	end
end

function Palco.ocupado(): boolean
	return n > 0
end

-- `ficam`: nomes das telas que continuam aparecendo
function Palco.entra(dono: string, ficam: { string })
	if donos[dono] then
		return
	end
	donos[dono] = ficam
	n += 1
	if n == 1 and RunService:IsClient() then
		promptsAntes = ProximityPromptService.Enabled
		ProximityPromptService.Enabled = false
		controles(false)
		local gui = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if gui then
			conn = gui.ChildAdded:Connect(function()
				task.defer(arruma)
			end)
		end
	end
	arruma()
	Palco.Mudou:fire(true)
end

function Palco.sai(dono: string)
	if not donos[dono] then
		return
	end
	donos[dono] = nil
	n -= 1
	if n == 0 and RunService:IsClient() then
		ProximityPromptService.Enabled = promptsAntes
		controles(true)
		if conn then
			conn:Disconnect()
			conn = nil
		end
	end
	arruma()
	Palco.Mudou:fire(n > 0)
end

return Palco

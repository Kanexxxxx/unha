--!strict
-- Primeira coisa que roda no aparelho: troca a tela de carregar do Roblox pela capa viva
-- e só sai quando existe jogo atrás dela. A etapa chega pelo atributo "Fase" (init.client).

local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")

local CapaViva = require(script.Parent:WaitForChild("CapaViva") :: ModuleScript) :: any

local me = Players.LocalPlayer
local pg = me:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "CapaViva"
gui.DisplayOrder = 500
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ScreenInsets = Enum.ScreenInsets.None
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.Enabled = false
gui.Parent = pg

local quieto = false
pcall(function()
	quieto = GuiService.ReducedMotionEnabled
end)
local capa = CapaViva.monta(gui, quieto)

-- a tela do Roblox fica até as figuras chegarem; internet ruim não espera mais que isto
local chegou = false
task.spawn(function()
	pcall(function()
		ContentProvider:PreloadAsync(CapaViva.imagens)
	end)
	chegou = true
end)
local pediu = os.clock()
while not chegou and os.clock() - pediu < 6 do
	task.wait()
end
ReplicatedFirst:RemoveDefaultLoadingScreen()
gui.Enabled = true

local LIMITE = 100 -- nunca prende ninguém para sempre
local MINIMO = 2.4 -- dá tempo de ler o nome do jogo
local t0 = os.clock()
local cheia: number? = nil
local con: RBXScriptConnection
con = RunService.RenderStepped:Connect(function(dt)
	local t = os.clock() - t0
	local fase = ReplicatedFirst:GetAttribute("Fase")
	local n = if typeof(fase) == "number" then fase elseif game:IsLoaded() then 2 else 1
	if t > LIMITE then
		n = 5
	end
	if cheia == nil then
		capa.passo(t, math.min(dt, 0.1), n)
		if n >= 5 and t > MINIMO then
			cheia = os.clock()
			ReplicatedFirst:SetAttribute("Abriu", true)
		end
	else
		-- um instante para o ovo cair no ninho, e a luva abre o jogo
		local k = os.clock() - (cheia :: number)
		if k < 0.45 then
			capa.passo(t, math.min(dt * 4, 0.3), 5)
		elseif k < 1.25 then
			capa.sai((k - 0.45) / 0.8)
		else
			con:Disconnect()
			gui:Destroy()
		end
	end
end)

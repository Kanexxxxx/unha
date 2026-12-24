--!strict
-- A luva de mola fechada: chegou perto, o botão CONHECER abre este cartaz, que diz sem rodeio o que a compra faz
-- (a pé a região já é livre; o que se compra é o arremesso, para sempre), quanto custa, quanto você tem e quanto falta.

local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Ilhas = require(ReplicatedStorage.Shared.Ilhas)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)

local C = Config.Colors

local Luva = {}

local painel: Ui.Panel
local corpo: Frame
local aberta: Ilhas.Ilha? = nil

-- a luva de verdade, sem a placa, dentro do cartaz
local function mostruario(parent: Instance, id: string)
	local ilhas = Workspace:FindFirstChild("Ilhas")
	local pad = ilhas and ilhas:FindFirstChild("Ida_" .. id)
	if not pad then
		return
	end
	local m = Instance.new("Model")
	for _, d in pad:GetChildren() do
		if d:IsA("BasePart") and (d.Name == "Luva" or d.Name == "Mola") then
			d:Clone().Parent = m
		end
	end
	Ui.viewport(parent, m, { ZIndex = 8, Size = UDim2.new(1, 0, 1, -34) }, false)
	m:Destroy()
end

local function linha(y: number, titulo: string, valor: string, cor: Color3)
	Ui.label(corpo, { Position = UDim2.fromOffset(206, y), Size = UDim2.fromOffset(120, 24), Text = titulo, Font = Ui.BodyBold, TextSize = 15, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 })
	local v = Ui.label(corpo, { Position = UDim2.fromOffset(326, y - 2), Size = UDim2.new(1, -330, 0, 27), Text = valor, Font = Ui.Display, TextSize = 21, TextColor3 = cor, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8 })
	Ui.fit(v, 21, 13)
end

local function desenha()
	local i = aberta
	local v = State.profile
	if not i or not v then
		return
	end
	painel.title.Text = i.name
	corpo:ClearAllChildren()
	local tela: Frame = Ui.new("Frame", { Size = UDim2.new(0, 190, 1, 0), BackgroundColor3 = i.color:Lerp(C.White, 0.55), ZIndex = 7, Parent = corpo })
	Ui.corner(tela, 10)
	mostruario(tela, i.id)
	Ui.label(tela, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -6), Size = UDim2.new(1, -12, 0, 30), Text = i.blurb, Font = Ui.BodyBold, TextSize = 14, TextWrapped = true, TextColor3 = C.Ink, ZIndex = 9 })
	Ui.label(corpo, { Position = UDim2.fromOffset(206, 0), Size = UDim2.new(1, -210, 0, 60), Text = "A pé o caminho é livre. Com a luva paga uma vez, ela te arremessa até lá em segundos, sempre que quiser.", Font = Ui.BodyBold, TextSize = 15, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.Ink, ZIndex = 8 })
	local nomes = {}
	for _, o in Ovos.List do
		if o.ilha == i.id and #nomes < 2 then
			table.insert(nomes, o.name)
		end
	end
	Ui.label(corpo, { Position = UDim2.fromOffset(206, 64), Size = UDim2.new(1, -210, 0, 38), Text = `Só brota lá: {table.concat(nomes, " e ")}. Cuidado: {i.danger}.`, Font = Ui.BodyBold, TextSize = 14, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.InkSoft, ZIndex = 8 })
	local falta = i.price - math.floor(v.coins)
	linha(118, "Preço", `{Formula.pontos(i.price)} moedas`, C.Ink)
	linha(146, "Você tem", `{Formula.pontos(v.coins)} moedas`, if falta > 0 then C.TomatoDeep else C.Ink)
	local pode = falta <= 0
	Ui.button(corpo, {
		text = if pode then "PAGAR E VOAR" else `Faltam {Formula.pontos(falta)} moedas`,
		color = if pode then C.Grass else C.InkSoft,
		size = UDim2.new(1, -210, 0, 52),
		position = UDim2.new(0, 206, 1, -56),
		textSize = if pode then 24 else 20,
		zindex = 9,
		onClick = function()
			if pode then
				Net.event("Luva"):FireServer(i.id)
				Ui.closeModal(true)
			else
				Ui.sfx("nao")
				Ui.wiggle(painel.frame, 4)
			end
		end,
	})
end

function Luva.abre(id: string)
	local i = Ilhas.get(id)
	if i then
		aberta = i
		desenha()
		Ui.openModal(painel)
	end
end

function Luva.init()
	painel = Ui.panel("LUVA", Vector2.new(560, 300), C.Turquoise)
	corpo = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 7, Parent = painel.body })
	State.ProfileChanged:connect(function()
		if aberta and Ui.isOpen(painel) then
			desenha()
		end
	end)
	if RunService:IsClient() then
		ProximityPromptService.PromptTriggered:Connect(function(p: ProximityPrompt)
			local id = p:GetAttribute("Ilha")
			if p.Name == "Liberar" and typeof(id) == "string" then
				Luva.abre(id)
			end
		end)
	end
end

return Luva

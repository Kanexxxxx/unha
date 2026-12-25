--!strict
-- A luva de mola fechada: chegou perto, o botão CONHECER abre um cartão-postal do lugar, que diz sem rodeio o que a compra faz
-- (a pé a região já é livre; o que se compra é o arremesso, para sempre), quanto custa, quanto você tem e quanto falta.

local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Arte = require(ReplicatedStorage.Shared.Arte)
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

-- recado de quem mora lá, escrito no verso do cartão-postal
local RECADO: { [string]: { texto: string, quem: string } } = {
	igarape = { texto = "Venha logo! O rio subiu e levou meu varal. Pise só na vitória-régia, que o resto molha.", quem = "Zefa Lavadeira" },
	freezer = { texto = "Aqui tá um calor... mentira! Traga cobertor e uma colher: a parede é de lamber.", quem = "Nevinha" },
	sertao = { texto = "O boi engoliu a lua de novo. Se ouvir mugido brilhante, corra que dá verso.", quem = "Severino Goiva" },
	panelao = { texto = "Falta só o louro! Cuidado com a cabeça, que chove feijão quente.", quem = "Mestre Caldo" },
}
local CORTE = 338 -- onde a pintura acaba e o verso começa (cartão de 656 x 338)

local function texto(props: { [string]: any }): TextLabel
	props.ZIndex = 8
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return Ui.label(corpo, props)
end

local function linha(y: number, titulo: string, valor: string, cor: Color3)
	texto({ Position = UDim2.fromOffset(CORTE + 14, y), Size = UDim2.fromOffset(90, 24), Text = titulo, Font = Ui.BodyBold, TextSize = 14, TextColor3 = C.InkSoft })
	local v = texto({ Position = UDim2.fromOffset(CORTE + 100, y - 2), Size = UDim2.fromOffset(196, 27), Text = valor, Font = Ui.Display, TextSize = 21, TextColor3 = cor, TextXAlignment = Enum.TextXAlignment.Right })
	Ui.fit(v, 21, 13)
end

local function desenha()
	local i = aberta
	local v = State.profile
	if not i or not v then
		return
	end
	corpo:ClearAllChildren()
	Ui.new("ImageLabel", { Name = "Postal", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = (Arte :: any)["cp_" .. i.id] or "", ZIndex = 7, Parent = corpo })
	local r = RECADO[i.id]
	if r then
		texto({ Position = UDim2.fromOffset(CORTE + 14, 18), Size = UDim2.fromOffset(180, 82), Text = r.texto, Font = Ui.Hand, TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.Ink })
		texto({ Position = UDim2.fromOffset(CORTE + 14, 102), Size = UDim2.fromOffset(170, 20), Text = r.quem, Font = Ui.Display, TextSize = 15, TextColor3 = C.TomatoDeep })
	end
	Ui.new("Frame", { Position = UDim2.fromOffset(CORTE + 14, 132), Size = UDim2.fromOffset(282, 2), BackgroundColor3 = C.InkSoft, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 8, Parent = corpo })
	local nomes = {}
	for _, o in Ovos.List do
		if o.ilha == i.id and #nomes < 2 then
			table.insert(nomes, o.name)
		end
	end
	texto({ Position = UDim2.fromOffset(CORTE + 14, 140), Size = UDim2.fromOffset(282, 58), Text = `Só brota lá: {table.concat(nomes, " e ")}. A pé é de graça; pagou a luva uma vez, ela te arremessa sempre.`, Font = Ui.BodyBold, TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.Ink })
	local falta = i.price - math.floor(v.coins)
	linha(204, "Passagem", `{Formula.pontos(i.price)} moedas`, C.Ink)
	linha(230, "Você tem", `{Formula.pontos(v.coins)} moedas`, if falta > 0 then C.TomatoDeep else C.Ink)
	local pode = falta <= 0
	Ui.button(corpo, {
		text = if pode then "PAGAR E VOAR" else `Faltam {Formula.pontos(falta)} moedas`,
		color = if pode then C.Grass else C.Nao,
		size = UDim2.fromOffset(282, 50),
		position = UDim2.fromOffset(CORTE + 14, 266),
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
	painel = Ui.quadro("Luva", Vector2.new(656, 338))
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

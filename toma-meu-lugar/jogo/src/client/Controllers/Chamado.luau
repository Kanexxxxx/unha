--!strict
-- O que dá para fazer com a coisa que está perto (conversar, viajar, balançar, abrir…) vira UM botão pequeno ao lado do
-- SOCO. Nada mais aparece em cima do personagem nem do objeto. No objeto fica só um pontinho aceso.
-- Se há várias coisas perto vale a mais próxima. Com conversa aberta ou cena na tela, o botão some.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Balao = require(script.Parent.Parent.Lib.Balao)
local Palco = require(script.Parent.Parent.Lib.Palco)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)

local C = Config.Colors

local Chamado = {}
Chamado.W, Chamado.H = 132, 46

local holder: Frame
local botao: Ui.Button
local acao: TextLabel
local coisa: TextLabel
local barra: Frame
local perto: { ProximityPrompt } = {}
local atual: ProximityPrompt? = nil
local segurando: ProximityPrompt? = nil
local ponto: BillboardGui? = nil

local COR: { [string]: Color3 } = { Morador = C.Pink, Porta = C.Turquoise, Casa_bau = C.Gold, Liberar = C.Egg, Marco = C.Tomato }

-- cadeado e placa do ninho dos outros não são da sua conta
function Chamado.vale(p: ProximityPrompt): boolean
	if not p.Enabled or not p.Parent then
		return false
	end
	local n: Instance? = p.Parent
	while n do
		local i = n:GetAttribute("NestIndex")
		if i then
			return i == State.nestIndex()
		end
		n = n.Parent
	end
	return true
end

local function lugar(p: ProximityPrompt): Vector3?
	local a = p.Parent
	if a and a:IsA("BasePart") then
		return a.Position
	elseif a and a:IsA("Attachment") then
		return a.WorldPosition
	end
	return nil
end

local function escolhe(): ProximityPrompt?
	local _, _, root = State.character()
	local melhor: ProximityPrompt? = nil
	local dist = math.huge
	for i = #perto, 1, -1 do
		local p = perto[i]
		if not p.Parent then
			table.remove(perto, i)
			continue
		end
		local at = lugar(p)
		if at and Chamado.vale(p) then
			local d = if root then (at - root.Position).Magnitude else 0
			if p == atual then
				d -= 1.5 -- não fica trocando entre duas coisas quase à mesma distância
			end
			if d < dist then
				melhor, dist = p, d
			end
		end
	end
	return melhor
end

local function solta()
	local p = segurando
	segurando = nil
	if p then
		p:InputHoldEnd()
	end
	barra.Size = UDim2.new(0, 0, 0, 4)
end

function Chamado.mostra(p: ProximityPrompt?)
	if p == atual then
		if p then
			acao.Text = p.ActionText
			coisa.Text = p.ObjectText
		end
		return
	end
	solta()
	atual = p
	if ponto then
		ponto:Destroy()
		ponto = nil
	end
	if not p then
		holder.Visible = false
		return
	end
	acao.Text = p.ActionText
	coisa.Text = p.ObjectText
	local cor = COR[p.Name] or C.Turquoise
	botao.setColor(cor)
	holder.Visible = true
	local s = Ui.scaleOf(holder)
	s.Scale = 0.6
	Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
	local alvo = p.Parent
	local gui = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if alvo and gui then
		local bb: BillboardGui = Ui.new("BillboardGui", { Name = "Ponto", Adornee = alvo, Size = UDim2.fromOffset(14, 14), LightInfluence = 0, MaxDistance = 40, Parent = gui })
		local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(9, 9), BackgroundColor3 = cor, Parent = bb })
		Ui.round(f)
		Ui.stroke(f, Color3.new(1, 1, 1), 2)
		ponto = bb
	end
end

function Chamado.init()
	local root = Hud.acoes :: Frame
	holder = Ui.new("Frame", { Name = "Chamado", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -114, 1, -86), Size = UDim2.fromOffset(Chamado.W, Chamado.H), BackgroundTransparency = 1, Visible = false, Parent = root })
	botao = Ui.button(holder, { text = "", color = C.Turquoise, size = UDim2.fromScale(1, 1), radius = 9, depth = 4, sound = "None" })
	acao = Ui.label(botao.face, { Position = UDim2.fromOffset(8, 2), Size = UDim2.new(1, -16, 0, 22), Text = "", Font = Ui.Display, TextSize = 17, TextColor3 = Color3.new(1, 1, 1), ZIndex = 5 })
	Ui.fit(acao, 17, 12)
	Ui.textStroke(acao, C.Ink, 2)
	coisa = Ui.label(botao.face, { Position = UDim2.fromOffset(8, 23), Size = UDim2.new(1, -16, 0, 16), Text = "", Font = Ui.Display, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), ZIndex = 5 })
	Ui.fit(coisa, 13, 10)
	Ui.textStroke(coisa, C.Ink, 1.6)
	barra = Ui.new("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(0, 0, 0, 4), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 6, Parent = botao.face })
	botao.face.InputBegan:Connect(function(i: InputObject)
		local p = atual
		if p and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
			segurando = p
			p:InputHoldBegin()
			if p.HoldDuration > 0 then
				Ui.tween(barra, TweenInfo.new(p.HoldDuration, Enum.EasingStyle.Linear), { Size = UDim2.new(1, 0, 0, 4) })
			end
		end
	end)
	botao.face.InputEnded:Connect(function(i: InputObject)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			solta()
		end
	end)
	if not game:GetService("RunService"):IsClient() then
		return
	end
	ProximityPromptService.PromptShown:Connect(function(p: ProximityPrompt)
		if not table.find(perto, p) then
			table.insert(perto, p)
		end
	end)
	ProximityPromptService.PromptHidden:Connect(function(p: ProximityPrompt)
		local i = table.find(perto, p)
		if i then
			table.remove(perto, i)
		end
		if atual == p then
			Chamado.mostra(escolhe())
		end
	end)
end

function Chamado.start()
	ProximityPromptService.MaxPromptsVisible = 4
	local acc = 0
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		acc += dt
		if acc < 0.1 then
			return
		end
		acc = 0
		local nao = Balao.aberto() or Palco.ocupado() or Ui.anyModalOpen()
		Chamado.mostra(if nao then nil else escolhe())
	end)
end

return Chamado

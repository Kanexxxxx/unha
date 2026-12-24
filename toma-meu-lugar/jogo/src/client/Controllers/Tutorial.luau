--!strict
-- Primeiros passos, num bilhetinho da Dona Chica preso embaixo da tela (sem janela que trava o jogo).
-- O bilhete não conta cliques: ele OLHA para o jogo. Tem ovo na mão? Tem ovo no seu ninho? Já nasceu alguém?
-- Assim o passo anda venha o ovo a pé, de pombo, da roleta ou da Carroça, e nunca manda levar um ovo que não existe.
--   1. pegar um ovo  2. levar ao ninho  3. ver chocar  4. socar o saco de pancada
-- No fim, avisa o servidor (que dá 100 moedas de boas-vindas).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Balao = require(script.Parent.Parent.Lib.Balao)
local Palco = require(script.Parent.Parent.Lib.Palco)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Filme = require(script.Parent.Filme)
local State = require(script.Parent.State)

local C = Config.Colors
local localPlayer = Players.LocalPlayer

local Tutorial = {}

export type Situacao = {
	mao: boolean, -- ovo na mão ou na sacola
	ninho: number, -- ovos chocando no meu ninho
	falta: number, -- segundos para o próximo nascer
	nasceu: boolean, -- já nasceu alguém comigo
	socou: boolean, -- já socou o saco
}

local STEPS = {
	{ key = "pick", text = "Corra até um ovo e aperte PEGAR", small = "A geladeira no meio atira ovos sem parar" },
	{ key = "place", text = "Leve o ovo para o SEU ninho", small = "Siga a seta amarela" },
	{ key = "hatch", text = "Seu ovo está chocando", small = "" },
	{ key = "hit", text = "Soque o saco de pancada do seu ninho", small = "Mais Força, mais longe voa quem você socar" },
}
Tutorial.STEPS = STEPS

-- em que passo a pessoa está DE VERDADE. 5 = acabou
function Tutorial.passo(s: Situacao): number
	if s.nasceu then
		return if s.socou then 5 else 4
	elseif s.ninho > 0 then
		return 3
	elseif s.mao then
		return 2
	end
	return 1
end

local screen: Ui.Screen
local holder: Frame
local numero: TextLabel
local title: TextLabel
local small: TextLabel
local step = 0
local active = false
local pronto = false -- o filminho já acabou
local nasceu, socou = false, false

local function show(novo: number, s: Situacao)
	local p = STEPS[novo]
	if not p then
		return
	end
	if novo == 3 then
		small.Text = if s.falta > 0 then `Nasce em {Ui.clock(math.ceil(s.falta))}. Enquanto isso, ache outro` else "Está rachando…"
	else
		small.Text = p.small
	end
	if novo == step and holder.Visible then
		return
	end
	if step > 0 and novo > step then
		Ui.sfx("sobe")
	end
	step = novo
	title.Text = p.text
	numero.Text = tostring(novo)
	holder.Visible = true
	local sc = Ui.scaleOf(holder)
	sc.Scale = 0.7
	Ui.tween(sc, Ui.BOUNCY, { Scale = 1 })
end

local function finish()
	active = false
	Net.event("TutorialDone"):FireServer()
	numero.Text = "★"
	title.Text = "O quintal é seu!"
	small.Text = "+100 moedas de boas-vindas. Cuidado com os gambás"
	holder.Visible = true
	Ui.pop(holder, 1.15)
	task.delay(4, function()
		local t = Ui.tween(Ui.scaleOf(holder), TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 })
		t.Completed:Wait()
		holder.Visible = false
	end)
end

function Tutorial.olha(): Situacao
	local n, falta = 0, math.huge
	local meu = State.nestIndex()
	local itens = State.items()
	if itens and meu > 0 then
		for _, m in itens:GetChildren() do
			if m:GetAttribute("Kind") == "egg" and m:GetAttribute("State") == "slot" and m:GetAttribute("Nest") == meu then
				n += 1
				local at = m:GetAttribute("HatchAt")
				if typeof(at) == "number" then
					falta = math.min(falta, at - Ui.serverNow())
				end
			end
		end
	end
	local sacola = if localPlayer then localPlayer:GetAttribute("Sacola") else nil
	return { mao = State.carrying() == "egg" or (typeof(sacola) == "number" and sacola > 0), ninho = n, falta = if falta < math.huge then falta else 0, nasceu = nasceu, socou = socou }
end

function Tutorial.atualiza(s: Situacao, escondido: boolean)
	if not active or not pronto then
		return
	end
	if escondido then
		holder.Visible = false
		return
	end
	local novo = Tutorial.passo(s)
	if novo > #STEPS then
		finish()
	else
		show(novo, s)
	end
end

function Tutorial.init()
	screen = Ui.screen("Bilhete", 12)
	holder = Ui.new("Frame", { Name = "Bilhete", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, -40, 1, -8), Size = UDim2.fromOffset(350, 54), BackgroundTransparency = 1, Visible = false, Parent = screen.root })
	local note = Ui.sticker(holder, { size = UDim2.fromScale(1, 1), color = C.Paper, radius = 9, shadow = 3 })
	-- o número do passo num carimbo redondo, separado do texto
	local selo: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 9, 0.5, 0), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = C.TomatoDeep, ZIndex = 4, Parent = note })
	Ui.round(selo)
	numero = Ui.label(selo, { Size = UDim2.fromScale(1, 1), Text = "1", Font = Ui.Display, TextSize = 23, TextColor3 = Color3.new(1, 1, 1), ZIndex = 5 })
	title = Ui.label(note, { Position = UDim2.fromOffset(54, 5), Size = UDim2.new(1, -64, 0, 24), Text = "", Font = Ui.Display, TextSize = 19, TextColor3 = C.Ink, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	Ui.fit(title, 19, 14)
	small = Ui.label(note, { Position = UDim2.fromOffset(54, 29), Size = UDim2.new(1, -64, 0, 19), Text = "", Font = Ui.BodyBold, TextSize = 14, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	Ui.fit(small, 14, 11)

	if not RunService:IsClient() then
		return
	end
	Net.event("Fx").OnClientEvent:Connect(function(kind: unknown, data: unknown)
		if typeof(data) ~= "table" or not localPlayer then
			return
		end
		local d = data :: { [string]: any }
		if d.userId ~= localPlayer.UserId then
			return
		end
		if kind == "hatch" then
			nasceu = true
		elseif kind == "punch" and d.kind == "bag" then
			socou = true
		end
	end)
	State.ProfileChanged:connect(function(view: Types.ProfileView, old: Types.ProfileView?)
		if next(view.album) ~= nil then
			nasceu = true
		end
		if old == nil and not view.tutorialDone and not active then
			active = true
			-- primeiro o filminho; o bilhete só aparece quando o mundo aparece
			task.delay(0.5, function()
				local ok = pcall(Filme.toca, function()
					task.delay(0.6, function()
						pronto = true
					end)
				end)
				if not ok then
					pronto = true
				end
			end)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			if active and pronto then
				Tutorial.atualiza(Tutorial.olha(), Balao.aberto() or Palco.ocupado())
			end
		end
	end)
end

-- fotos e testes
function Tutorial._liga()
	active, pronto, step = true, true, 0
end
function Tutorial._bilhete(): (Frame, string, string)
	return holder, title.Text, small.Text
end

return Tutorial

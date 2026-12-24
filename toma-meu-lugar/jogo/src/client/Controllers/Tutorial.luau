--!strict
-- Primeiros passos, escritos num bilhetinho da Dona Chica preso na tela (sem janela que trava o jogo).
-- Cada passo some sozinho quando a pessoa faz a coisa:
--   1. pegar um ovo  2. levar ao ninho  3. ver chocar  4. socar o saco de pancada
-- No fim, avisa o servidor (que dá 100 moedas de boas-vindas).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Filme = require(script.Parent.Filme)
local State = require(script.Parent.State)

local C = Config.Colors
local localPlayer = Players.LocalPlayer

local Tutorial = {}

local STEPS = {
	{ key = "pick", text = "Ovo voando! Corra até onde ele cair e aperte PEGAR.", small = "A Chocadeira (a geladeira no meio) atira ovos sem parar." },
	{ key = "place", text = "Agora leve o ovo para o SEU ninho. Siga a seta amarela!", small = "Carregando, você fica mais lento. Cuidado com soco." },
	{ key = "hatch", text = "Espere o ovo chocar…", small = "Cada Treco que nasce rende moedas no cofrinho." },
	{ key = "hit", text = "Soque o saco de pancada vermelho do seu ninho!", small = "A Força cresce sozinha. Quanto mais forte, mais longe voa quem você socar." },
}

local screen: Ui.Screen
local holder: Frame
local note: Frame
local title: TextLabel
local small: TextLabel
local dots: { Frame } = {}
local step = 0
local active = false

local function show()
	local s = STEPS[step]
	if not s then
		return
	end
	title.Text = s.text
	small.Text = s.small
	for i, d in dots do
		d.BackgroundColor3 = if i < step then C.Grass elseif i == step then C.Egg else C.Cream
	end
	holder.Visible = true
	local sc = Ui.scaleOf(holder)
	sc.Scale = 0.5
	Ui.tween(sc, Ui.BOUNCY, { Scale = 1 })
end

local function finish()
	active = false
	Net.event("TutorialDone"):FireServer()
	title.Text = "Pronto! O quintal é seu. Cuidado com os gambás…"
	small.Text = "+100 moedas de boas-vindas"
	for _, d in dots do
		d.BackgroundColor3 = C.Grass
	end
	Ui.pop(holder, 1.15)
	task.delay(4, function()
		local t = Ui.tween(Ui.scaleOf(holder), TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 })
		t.Completed:Wait()
		holder.Visible = false
	end)
end

local function advance(key: string)
	if not active then
		return
	end
	local s = STEPS[step]
	if not s or s.key ~= key then
		return
	end
	Ui.sfx("sobe")
	step += 1
	if step > #STEPS then
		finish()
	else
		show()
	end
end

function Tutorial.init()
	screen = Ui.screen("Bilhete", 12)
	holder = Ui.new("Frame", { Name = "Bilhete", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, -30, 1, -8), Size = UDim2.fromOffset(300, 46), BackgroundTransparency = 1, Visible = false, Parent = screen.root })
	note = Ui.sticker(holder, { size = UDim2.fromScale(1, 1), color = C.Paper, radius = 8, shadow = 3 })
	Ui.notebook(note, 20)
	local from = Ui.label(note, { Position = UDim2.fromOffset(12, 2), Size = UDim2.new(1, -90, 0, 12), Text = "bilhete da Dona Chica", Font = Ui.Hand, TextSize = 10, TextColor3 = C.TomatoDeep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	from.TextTransparency = 0.2
	title = Ui.label(note, { Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 0, 18), Text = "", Font = Ui.BodyBold, TextSize = 15, TextColor3 = C.Ink, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	Ui.fit(title, 15, 9)
	small = Ui.label(note, { Position = UDim2.fromOffset(12, 29), Size = UDim2.new(1, -24, 0, 14), Text = "", Font = Ui.Body, TextSize = 11, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	Ui.fit(small, 11, 8)
	local dotRow: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 4), Size = UDim2.fromOffset(70, 12), BackgroundTransparency = 1, ZIndex = 4, Parent = note })
	Ui.list(dotRow, Enum.FillDirection.Horizontal, 4, Enum.HorizontalAlignment.Right)
	for i = 1, #STEPS do
		local d: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(8, 8), BackgroundColor3 = C.Cream, LayoutOrder = i, ZIndex = 5, Parent = dotRow })
		Ui.round(d)
		Ui.stroke(d, C.Ink, 1.5)
		dots[i] = d
	end

	State.CarryChanged:connect(function(kind)
		if kind then
			advance("pick")
		end
	end)
	local fxEvent = if game:GetService("RunService"):IsClient() then Net.event("Fx").OnClientEvent else nil
	if fxEvent then fxEvent:Connect(function(kind: unknown, data: unknown)
		if typeof(data) ~= "table" then
			return
		end
		local d = data :: { [string]: any }
		if (kind == "place" or kind == "bagged") and localPlayer ~= nil and d.userId == localPlayer.UserId then
			advance("place")
		elseif kind == "hatch" and localPlayer ~= nil and d.userId == localPlayer.UserId then
			advance("hatch")
		elseif kind == "punch" and localPlayer ~= nil and d.userId == localPlayer.UserId and d.kind == "bag" then
			advance("hit")
		end
	end) end
	State.ProfileChanged:connect(function(view: Types.ProfileView, old: Types.ProfileView?)
		if old == nil and not view.tutorialDone and not active then
			active = true
			step = 1
			-- primeiro o filminho; o bilhete só aparece quando o mundo aparece
			task.delay(0.5, function()
				local ok = pcall(Filme.toca, function()
					task.delay(0.6, show)
				end)
				if not ok then
					show()
				end
			end)
		end
	end)
end

return Tutorial

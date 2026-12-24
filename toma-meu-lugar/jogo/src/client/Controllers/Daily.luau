--!strict
-- Duas janelas pequenas do menu (o Renascer mora em Renascer.luau):
--   PRESENTE  caixa do dia com a sequência de 7 dias (volte amanhã e o presente cresce)
--   SOM       liga/desliga a música

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Levels = require(ReplicatedStorage.Shared.Levels)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Hud = require(script.Parent.Hud)
local Music = require(script.Parent.Music)
local State = require(script.Parent.State)

local C = Config.Colors

local Daily = {}

------------------------------------------------------------------ presente do dia
local dailyPanel: Ui.Panel
local dayBoxes: { { paper: Frame, label: TextLabel, amount: TextLabel, check: TextLabel } } = {}
local openButton: Ui.Button
local dailyHint: TextLabel

local function renderDaily(view: Types.ProfileView)
	-- dia que será aberto agora (se pronto) ou o próximo
	local nextDay = if view.dailyReady then (view.dailyStreak % 7) + 1 else view.dailyStreak
	if view.dailyReady and view.dailyStreak >= 7 then
		nextDay = 7
	end
	for i, b in dayBoxes do
		local done = i < nextDay or (not view.dailyReady and i <= nextDay)
		local today = i == nextDay and view.dailyReady
		b.paper.BackgroundColor3 = if today then C.Egg elseif done then C.Grass:Lerp(C.Cream, 0.5) else C.Cream
		b.check.Visible = done and not today
		b.amount.Text = "+" .. Formula.short(Levels.dailyReward(i) * (1 + view.rebirths))
		local holder = b.paper.Parent :: Frame
		holder.Rotation = if today then -4 else (i % 2) * 2 - 1
	end
	openButton.setEnabled(view.dailyReady)
	openButton.setText(if view.dailyReady then "ABRIR!" else "VOLTE AMANHÃ")
	dailyHint.Text = if view.dailyReady
		then "Abra todo dia: a sequência faz o presente crescer."
		else `Sequência atual: {view.dailyStreak} dia(s). Não quebre!`
end

local function buildDaily()
	dailyPanel = Ui.panel("PRESENTE DO DIA", Vector2.new(560, 270), C.Grass)
	local body = dailyPanel.body
	local row: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(0, 10), Size = UDim2.new(1, 0, 0, 110), BackgroundTransparency = 1, ZIndex = 7, Parent = body })
	Ui.list(row, Enum.FillDirection.Horizontal, 6)
	for i = 1, 7 do
		local cell: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(68, 100), BackgroundTransparency = 1, LayoutOrder = i, ZIndex = 7, Parent = row })
		local paper = Ui.sticker(cell, { size = UDim2.fromScale(1, 1), color = C.Cream, radius = 10, shadow = 3, stroke = 2.5, zindex = 7 })
		local label = Ui.label(paper, { Position = UDim2.fromOffset(0, 4), Size = UDim2.new(1, 0, 0, 18), Text = `DIA {i}`, Font = Ui.Display, TextSize = 14, ZIndex = 9 })
		local gift: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(if i == 7 then 40 else 30, if i == 7 then 32 else 24), BackgroundColor3 = if i == 7 then C.Lilac else C.Tomato, ZIndex = 9, Parent = paper })
		Ui.corner(gift, 4)
		Ui.stroke(gift, C.Ink, 1.5, 0.3)
		Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.2, 0, 1, 0), BackgroundColor3 = C.Egg, BorderSizePixel = 0, ZIndex = 10, Parent = gift })
		local amount = Ui.label(paper, { Position = UDim2.new(0, 0, 1, -24), Size = UDim2.new(1, 0, 0, 20), Text = "", Font = Ui.Display, TextSize = 14, TextColor3 = C.GrassDeep, ZIndex = 9 })
		local check = Ui.label(paper, { Size = UDim2.fromScale(1, 1), Text = "V", Font = Ui.Hand, TextSize = 56, TextColor3 = C.GrassDeep, ZIndex = 11, Rotation = -12, Visible = false })
		dayBoxes[i] = { paper = paper, label = label, amount = amount, check = check }
	end
	dailyHint = Ui.label(body, { Position = UDim2.fromOffset(0, 124), Size = UDim2.new(1, 0, 0, 22), Text = "", Font = Ui.Hand, TextSize = 16, TextColor3 = C.InkSoft, ZIndex = 7 })
	openButton = Ui.button(body, {
		text = "ABRIR!",
		color = C.Grass,
		size = UDim2.fromOffset(220, 54),
		position = UDim2.new(0.5, 0, 1, -8),
		anchor = Vector2.new(0.5, 1),
		textSize = 26,
		depth = 6,
		zindex = 8,
		sound = "bau",
		onClick = function()
			Net.event("ClaimDaily"):FireServer()
			for _, b in dayBoxes do
				Ui.wiggle(b.paper.Parent :: Frame, 8)
			end
			task.delay(0.6, function()
				Ui.closeModal()
			end)
		end,
	})
end

------------------------------------------------------------------ som
local function toggleSound()
	local on = Music.toggle()
	Hud.toast(if on then "Música ligada." else "Música desligada.", if on then C.Turquoise else C.Cream)
end

function Daily.init()
	buildDaily()
	Hud.menu.daily = function()
		local view = State.profile
		if view then
			renderDaily(view)
		end
		Ui.openModal(dailyPanel)
	end
	Hud.menu.sound = toggleSound
	State.ProfileChanged:connect(function(view: Types.ProfileView)
		if Ui.isOpen(dailyPanel) then
			renderDaily(view)
		end
	end)
end

return Daily

--!strict
-- Prêmio diário: sete medalhões, um por dia seguido. O sétimo é o maior e se repete
-- enquanto a sequência durar. Abre sozinho quando há prêmio esperando.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Levels = require(ReplicatedStorage.Shared.Levels)
local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)
local Hud = require(script.Parent.Hud)

local C = Ui.Colors

local Daily = {}

local panel: Ui.Panel
local medals: { { frame: Frame, check: TextLabel, glow: Frame } } = {}
local claimBtn: Ui.Button
local info: TextLabel
local sideButton: Hud.SideButton
local autoOpened = false

local function nextDay(): (number, boolean)
	local p = State.profile
	if not p then
		return 1, false
	end
	if p.dailyReady then
		local continuing = p.dailyNextReward == Levels.dailyReward(p.dailyStreak + 1) and p.dailyStreak > 0
		return if continuing then math.min(p.dailyStreak + 1, 7) else 1, true
	end
	return math.clamp(p.dailyStreak, 1, 7), false
end

local function untilMidnight(): string
	local secs = 86400 - (os.time() % 86400)
	return string.format("%dh%02d", secs // 3600, (secs % 3600) // 60)
end

local function refresh()
	local day, ready = nextDay()
	for i, m in medals do
		local done = if ready then i < day else i <= day
		local isNext = ready and i == day
		m.check.Visible = done
		m.frame.BackgroundColor3 = if isNext then C.Amber elseif done then C.TealDeep else Color3.fromRGB(38, 48, 62)
		m.glow.Visible = isNext
	end
	if ready then
		claimBtn.setText("COLETAR")
		claimBtn.setEnabled(true)
		info.Text = "Volte todo dia: a sequência aumenta o prêmio."
	else
		claimBtn.setText("VOLTE EM " .. untilMidnight())
		claimBtn.setEnabled(false)
		info.Text = "Prêmio de hoje coletado. Não quebre a sequência amanhã!"
	end
	sideButton.setBadge(ready)
end

function Daily.open()
	refresh()
	Ui.openModal(panel)
end

function Daily.init()
	panel = Ui.panel("DIÁRIO", Vector2.new(620, 300), C.Teal)
	local row: Frame = Ui.new("Frame", {
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, 120),
		BackgroundTransparency = 1,
		Parent = panel.body,
	})
	Ui.list(row, Enum.FillDirection.Horizontal, 8)
	for i, amount in Levels.DailyRewards do
		local big = i == #Levels.DailyRewards
		local f: Frame = Ui.new("Frame", {
			Size = UDim2.fromOffset(if big then 92 else 70, if big then 116 else 104),
			BackgroundColor3 = Color3.fromRGB(38, 48, 62),
			LayoutOrder = i,
			Parent = row,
		})
		Ui.corner(f, 12)
		Ui.stroke(f, if big then Color3.fromRGB(255, 205, 80) else C.Brass, if big then 3 else 2)
		local glow: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 14, 1, 14),
			BackgroundColor3 = C.Amber,
			BackgroundTransparency = 0.6,
			ZIndex = 0,
			Visible = false,
			Parent = f,
		})
		Ui.corner(glow, 16)
		TweenService:Create(glow, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.9 }):Play()
		local dayLabel = Ui.label(f, {
			Position = UDim2.fromOffset(0, 4),
			Size = UDim2.new(1, 0, 0, 20),
			Font = Ui.Display,
			TextSize = 15,
			Text = "DIA " .. i,
		})
		Ui.textStroke(dayLabel, C.Ink, 1.5)
		Ui.spark(f, if big then 44 else 34, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48) })
		local amountLabel = Ui.label(f, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -4),
			Size = UDim2.new(1, 0, 0, 22),
			Font = Ui.Display,
			TextSize = if big then 22 else 18,
			TextColor3 = Color3.fromRGB(255, 226, 160),
			Text = tostring(amount),
		})
		Ui.textStroke(amountLabel, C.Ink, 1.5)
		local check = Ui.label(f, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.48),
			Size = UDim2.fromOffset(50, 50),
			Font = Ui.Display,
			TextSize = 44,
			TextColor3 = C.Eco,
			Text = "✓",
			Visible = false,
			ZIndex = 3,
		})
		Ui.textStroke(check, C.Ink, 3)
		medals[i] = { frame = f, check = check, glow = glow }
	end
	info = Ui.label(panel.body, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 150),
		Size = UDim2.new(1, 0, 0, 24),
		TextSize = 17,
		Text = "",
	})
	claimBtn = Ui.button(panel.body, {
		text = "COLETAR",
		color = C.Amber,
		size = UDim2.fromOffset(240, 58),
		anchor = Vector2.new(0.5, 1),
		position = UDim2.new(0.5, 0, 1, -2),
		textSize = 26,
		sound = "Reward",
		onClick = function()
			Net.event("ClaimDaily"):FireServer()
			claimBtn.setEnabled(false)
			task.delay(1.2, function()
				if Ui.isOpen(panel) then
					Ui.closeModal()
				end
			end)
		end,
	})
	sideButton = Hud.addSideButton("DIÁRIO", C.Teal, 2, function()
		Daily.open()
	end)
	State.ProfileChanged:connect(function(view)
		refresh()
		-- abre sozinho uma vez, se houver prêmio e o tutorial já tiver passado
		if not autoOpened and view.dailyReady and view.tutorialDone and not Ui.anyModalOpen() then
			autoOpened = true
			task.delay(1.5, function()
				if not Ui.anyModalOpen() and State.role() ~= "eco" then
					Daily.open()
				end
			end)
		end
	end)
end

function Daily.start() end

return Daily

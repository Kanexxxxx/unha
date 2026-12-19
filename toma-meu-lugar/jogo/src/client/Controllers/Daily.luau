--!strict
-- Carta do dia: sete envelopes do programa, um por dia seguido. O sétimo é o maior e se repete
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
local medals: { { frame: Frame, check: Frame, glow: Frame } } = {}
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
		m.frame.BackgroundColor3 = if isNext then C.Butter elseif done then C.Lilac else C.Cream
		m.glow.Visible = isNext
	end
	if ready then
		claimBtn.setText("ABRIR A CARTA")
		claimBtn.setEnabled(true)
		info.Text = "Tem carta para você! Volte todo dia: a sequência aumenta o prêmio."
	else
		claimBtn.setText("VOLTE EM " .. untilMidnight())
		claimBtn.setEnabled(false)
		info.Text = "Carta de hoje aberta. Amanhã chega outra; não quebre a sequência!"
	end
	sideButton.setBadge(ready)
end

function Daily.open()
	refresh()
	Ui.openModal(panel)
end

-- Monta a janela (sem ligar sinais). Usado pelo init e pelas fotos.
function Daily.mount()
	panel = Ui.panel("CARTA DO DIA", Vector2.new(640, 310), C.Mint)
	local row: Frame = Ui.new("Frame", {
		Position = UDim2.fromOffset(0, 26),
		Size = UDim2.new(1, 0, 0, 128),
		BackgroundTransparency = 1,
		Parent = panel.body,
	})
	Ui.list(row, Enum.FillDirection.Horizontal, 10)
	for i, amount in Levels.DailyRewards do
		local big = i == #Levels.DailyRewards
		local cell: Frame = Ui.new("Frame", {
			Size = UDim2.fromOffset(if big then 92 else 70, 120),
			BackgroundTransparency = 1,
			LayoutOrder = i,
			Parent = row,
		})
		-- envelope: creme, aba em V, selo de cera rosa com o número do dia
		local f: Frame = Ui.new("Frame", {
			Name = "Envelope",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 0, if big then 96 else 74),
			Rotation = if i % 2 == 0 then 3 else -3,
			BackgroundColor3 = C.Cream,
			Parent = cell,
		})
		Ui.corner(f, 8)
		Ui.stroke(f, if big then C.Gold else C.Night, if big then 3.5 else 2.5)
		local glow: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 16, 1, 16),
			BackgroundColor3 = C.Butter,
			BackgroundTransparency = 0.5,
			ZIndex = 0,
			Visible = false,
			Parent = f,
		})
		Ui.corner(glow, 14)
		TweenService:Create(glow, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = 0.9 }):Play()
		local w = if big then 92 else 70
		local flapH = if big then 30 else 24
		local len = math.sqrt((w / 2) ^ 2 + flapH ^ 2)
		local ang = math.deg(math.atan2(flapH, w / 2))
		for _, side in { -1, 1 } do
			Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, side * w / 4, 0, flapH / 2 + 2),
				Size = UDim2.fromOffset(len, 3),
				Rotation = side * ang,
				BackgroundColor3 = C.Night,
				BorderSizePixel = 0,
				Parent = f,
			})
		end
		local seal: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, flapH + 3),
			Size = UDim2.fromOffset(if big then 30 else 24, if big then 30 else 24),
			BackgroundColor3 = if big then C.Gold else C.HotPink,
			ZIndex = 3,
			Parent = f,
		})
		Ui.round(seal)
		Ui.stroke(seal, C.Night, 2)
		Ui.label(seal, {
			Size = UDim2.fromScale(1, 1),
			Font = Ui.Display,
			TextSize = if big then 16 else 13,
			TextColor3 = C.Cream,
			Text = tostring(i),
			ZIndex = 4,
		})
		local amountRow: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -5),
			Size = UDim2.new(1, -10, 0, 20),
			BackgroundColor3 = C.Night,
			ZIndex = 3,
			Parent = f,
		})
		Ui.round(amountRow)
		Ui.spark(amountRow, 18, { Position = UDim2.fromOffset(1, 1), ZIndex = 4 })
		Ui.label(amountRow, {
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -20, 1, 0),
			Font = Ui.Display,
			TextSize = if big then 16 else 13,
			TextColor3 = C.Butter,
			Text = tostring(amount),
			ZIndex = 4,
		})
		Ui.label(cell, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, -2),
			Size = UDim2.new(1, 0, 0, 14),
			Font = Ui.BodyBold,
			TextSize = 11,
			TextColor3 = if big then C.Gold else C.Pink,
			Text = if big then "DIA 7+" else "DIA " .. i,
		})
		-- carimbo de "ABERTA" por cima dos dias já coletados
		local stamp: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 4, 0, 24),
			Rotation = -16,
			BackgroundTransparency = 1,
			Visible = false,
			ZIndex = 6,
			Parent = f,
		})
		Ui.corner(stamp, 6)
		Ui.stroke(stamp, C.Danger, 3)
		Ui.label(stamp, {
			Size = UDim2.fromScale(1, 1),
			Font = Ui.Display,
			TextSize = 14,
			TextColor3 = C.Danger,
			Text = "ABERTA",
			ZIndex = 7,
		})
		medals[i] = { frame = f, check = stamp, glow = glow }
	end
	info = Ui.label(panel.body, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 148),
		Size = UDim2.new(1, -24, 0, 34),
		Font = Ui.BodyBold,
		TextSize = 15,
		Text = "",
	})
	Ui.fit(info, 15, 9)
	claimBtn = Ui.button(panel.body, {
		text = "ABRIR",
		color = C.HotPink,
		size = UDim2.fromOffset(280, 58),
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
end

-- Para as fotos: mostra a janela com um perfil inventado.
function Daily.preview()
	sideButton = { button = (nil :: any), setBadge = function(_: boolean) end }
	refresh()
	Ui.openModal(panel)
end

function Daily.init()
	Daily.mount()
	sideButton = Hud.addSideButton("CARTA", C.Mint, 2, function()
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

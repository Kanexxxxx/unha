--!strict
-- Pódio do fim da rodada: três pedestais que sobem um de cada vez (3º, 2º, 1º),
-- e embaixo quem mais tomou lugares. Fecha sozinho antes da próxima rodada.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)

type ResultEntry = Types.ResultEntry

local C = Ui.Colors

local Results = {}

local panel: Ui.Panel
local podium: Frame
local footer: TextLabel
local seq = 0

local MEDAL = {
	[1] = { color = C.Gold, height = 140, label = "1" },
	[2] = { color = C.Sky, height = 104, label = "2" },
	[3] = { color = C.Pink, height = 78, label = "3" },
}
local SLOT_X = { [1] = 0.5, [2] = 0.2, [3] = 0.8 }

local function clear()
	for _, child in podium:GetChildren() do
		child:Destroy()
	end
end

local function column(place: number, entry: ResultEntry?)
	local m = MEDAL[place]
	local holder: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(SLOT_X[place], 1),
		Size = UDim2.fromOffset(150, 220),
		BackgroundTransparency = 1,
		Parent = podium,
	})
	local block: Frame = Ui.new("Frame", {
		Name = "Block",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromOffset(130, 0),
		BackgroundColor3 = m.color,
		ClipsDescendants = true,
		Parent = holder,
	})
	Ui.corner(block, 12)
	Ui.stroke(block, C.Night, 3)
	Ui.gradient(block, Color3.new(1, 1, 1), Color3.fromRGB(170, 150, 180), 90)
	-- fita de luz no topo do pódio e lâmpadas na frente
	local led: Frame = Ui.new("Frame", {
		Position = UDim2.fromOffset(8, 6),
		Size = UDim2.new(1, -16, 0, 6),
		BackgroundColor3 = C.Cream,
		Parent = block,
	})
	Ui.round(led)
	for k = 0, 3 do
		local bulb: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.2 + k * 0.2, 0, 1, -8),
			Size = UDim2.fromOffset(9, 9),
			BackgroundColor3 = C.Butter,
			Parent = block,
		})
		Ui.round(bulb)
		Ui.stroke(bulb, C.Night, 1.5)
	end
	local disc: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 18),
		Size = UDim2.fromOffset(52, 52),
		BackgroundColor3 = C.Night,
		Parent = block,
	})
	Ui.round(disc)
	Ui.stroke(disc, C.Cream, 3)
	local num = Ui.label(disc, {
		Size = UDim2.fromScale(1, 1),
		Font = Ui.Display,
		TextSize = 34,
		TextColor3 = m.color,
		Text = m.label,
	})
	Ui.textStroke(num, C.Night, 2)
	-- plaquinha de nome, como as de bancada de programa
	local plate: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -m.height - 24),
		Size = UDim2.new(1, -4, 0, 30),
		BackgroundColor3 = if entry then C.Cream else C.StoneDark,
		Rotation = if place == 2 then -2 elseif place == 3 then 2 else 0,
		BackgroundTransparency = 1,
		Parent = holder,
	})
	Ui.round(plate)
	local plateStroke = Ui.stroke(plate, C.Night, 2.5, 1)
	local nameLabel = Ui.label(plate, {
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.fromOffset(6, 0),
		Font = Ui.Display,
		TextSize = 18,
		TextColor3 = C.Night,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = if entry then entry.name else "vago",
		TextTransparency = 1,
	})
	Ui.textStroke(nameLabel, C.Cream, 0)
	local timeLabel = Ui.label(holder, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -m.height - 4),
		Size = UDim2.new(1, 0, 0, 18),
		Font = Ui.BodyBold,
		TextSize = 13,
		TextColor3 = C.Lilac,
		Text = if entry and entry.time > 0 then string.format("%.1f s", entry.time) else "",
		TextTransparency = 1,
	})
	local lp = Players.LocalPlayer
	local myId = if lp then lp.UserId else -1
	if entry and (entry.userId == myId or (myId == -1 and place == 2)) then
		plate.BackgroundColor3 = C.HotPink
		nameLabel.TextColor3 = C.Cream
		local you: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -m.height - 58),
			Size = UDim2.fromOffset(70, 22),
			BackgroundColor3 = C.Eco,
			Parent = holder,
		})
		Ui.round(you)
		Ui.stroke(you, C.Night, 2)
		Ui.label(you, { Size = UDim2.fromScale(1, 1), Font = Ui.Display, TextSize = 15, TextColor3 = C.Night, Text = "VOCÊ!" })
	end
	-- pedestal sobe; o nome aparece quando ele chega
	local delayBy = (3 - place) * 0.45 + 0.2
	task.delay(delayBy, function()
		local t = Ui.tween(block, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(130, m.height) })
		Audio.play(if place == 1 then "Victory" else "Reward", if place == 1 then 0.55 else 0.45, 1 + (3 - place) * 0.08)
		t.Completed:Wait()
		Ui.tween(nameLabel, Ui.SMOOTH, { TextTransparency = 0 })
		Ui.tween(plate, Ui.SMOOTH, { BackgroundTransparency = 0 })
		Ui.tween(plateStroke, Ui.SMOOTH, { Transparency = 0 })
		Ui.tween(timeLabel, Ui.SMOOTH, { TextTransparency = 0 })
		Ui.pop(plate, 1.3)
	end)
end

function Results.show(entries: { ResultEntry })
	seq += 1
	local mySeq = seq
	clear()
	local byPlace: { [number]: ResultEntry } = {}
	local bestTaker: ResultEntry? = nil
	for _, e in entries do
		if typeof(e) == "table" and typeof(e.place) == "number" and typeof(e.name) == "string" then
			if e.place >= 1 and e.place <= 3 then
				byPlace[e.place] = e
			end
			if typeof(e.takes) == "number" and e.takes > 0 and (not bestTaker or e.takes > bestTaker.takes) then
				bestTaker = e
			end
		end
	end
	for place = 3, 1, -1 do
		column(place, byPlace[place])
	end
	if bestTaker then
		footer.Text = `Quem mais tomou lugares: <font color="#74E4FF"><b>{bestTaker.name}</b></font> ({bestTaker.takes})`
	elseif not byPlace[1] then
		footer.Text = "Ninguém chegou. O programa venceu esta."
	else
		footer.Text = "Na próxima, caia de propósito e tome o lugar de alguém."
	end
	Ui.openModal(panel)
	task.delay(7.2, function()
		if seq == mySeq and Ui.isOpen(panel) then
			Ui.closeModal()
		end
	end)
end

function Results.init()
	panel = Ui.panel("PÓDIO", Vector2.new(560, 360), C.Gold)
	podium = Ui.new("Frame", {
		Name = "Podium",
		Size = UDim2.new(1, 0, 1, -44),
		BackgroundTransparency = 1,
		Parent = panel.body,
	})
	-- chão do pódio
	local floor: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, -44),
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = C.HotPink,
		BorderSizePixel = 0,
		Parent = panel.body,
	})
	Ui.round(floor)
	footer = Ui.label(panel.body, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(1, 0, 0, 34),
		Font = Ui.BodyBold,
		TextSize = 15,
		TextWrapped = true,
		Text = "",
	})
end

function Results.start() end

return Results

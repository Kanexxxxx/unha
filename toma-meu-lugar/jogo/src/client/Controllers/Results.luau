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
local localPlayer = Players.LocalPlayer

local Results = {}

local panel: Ui.Panel
local podium: Frame
local footer: TextLabel
local seq = 0

local MEDAL = {
	[1] = { color = Color3.fromRGB(255, 205, 80), height = 150, label = "1º" },
	[2] = { color = Color3.fromRGB(214, 222, 232), height = 112, label = "2º" },
	[3] = { color = Color3.fromRGB(214, 140, 88), height = 84, label = "3º" },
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
	Ui.corner(block, 10)
	Ui.stroke(block, C.Ink, 3)
	Ui.gradient(block, Color3.new(1, 1, 1), Color3.fromRGB(150, 140, 130), 90)
	local num = Ui.label(block, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.new(1, 0, 0, 44),
		Font = Ui.Display,
		TextSize = 42,
		TextColor3 = C.Cream,
		Text = m.label,
	})
	Ui.textStroke(num, C.Ink, 3)
	local nameLabel = Ui.label(holder, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -m.height - 26),
		Size = UDim2.new(1, 10, 0, 26),
		Font = Ui.Display,
		TextSize = 20,
		TextColor3 = if entry then C.Cream else C.StoneDark,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = if entry then entry.name else "vago",
		TextTransparency = 1,
	})
	Ui.textStroke(nameLabel, C.Ink, 2)
	local timeLabel = Ui.label(holder, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -m.height - 6),
		Size = UDim2.new(1, 0, 0, 20),
		TextSize = 15,
		TextColor3 = C.Stone,
		Text = if entry and entry.time > 0 then string.format("%.1f s", entry.time) else "",
		TextTransparency = 1,
	})
	if entry and entry.userId == localPlayer.UserId then
		nameLabel.TextColor3 = C.Amber
		local you = Ui.label(holder, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -m.height - 52),
			Size = UDim2.new(1, 0, 0, 22),
			Font = Ui.Display,
			TextSize = 18,
			TextColor3 = C.Eco,
			Text = "VOCÊ!",
		})
		Ui.textStroke(you, C.Ink, 2)
	end
	-- pedestal sobe; o nome aparece quando ele chega
	local delayBy = (3 - place) * 0.45 + 0.2
	task.delay(delayBy, function()
		local t = Ui.tween(block, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(130, m.height) })
		Audio.play(if place == 1 then "Victory" else "Reward", if place == 1 then 0.55 else 0.45, 1 + (3 - place) * 0.08)
		t.Completed:Wait()
		Ui.tween(nameLabel, Ui.SMOOTH, { TextTransparency = 0 })
		Ui.tween(timeLabel, Ui.SMOOTH, { TextTransparency = 0 })
		Ui.pop(nameLabel, 1.4)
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
		footer.Text = `Quem mais tomou lugares: <font color="#78FFEC"><b>{bestTaker.name}</b></font> ({bestTaker.takes})`
	elseif not byPlace[1] then
		footer.Text = "Ninguém chegou. O observatório venceu esta."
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
	panel = Ui.panel("PÓDIO", Vector2.new(560, 360), Color3.fromRGB(255, 205, 80))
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
		Size = UDim2.new(1, 0, 0, 4),
		BackgroundColor3 = C.Brass,
		BorderSizePixel = 0,
		Parent = panel.body,
	})
	Ui.round(floor)
	footer = Ui.label(panel.body, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.new(1, 0, 0, 34),
		TextSize = 17,
		TextWrapped = true,
		Text = "",
	})
end

function Results.start() end

return Results

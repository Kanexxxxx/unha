--!strict
-- Três cartões na primeira visita. Curtos de propósito: a regra que faz o jogo diferente
-- (cair não tira você do jogo) precisa estar clara antes da primeira queda.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)

local C = Ui.Colors

local Tutorial = {}

local SLIDES = {
	{
		title = "CORRA",
		text = "Atravesse o observatório até a <b>esfera dourada</b>. Os três primeiros levam mais Faíscas.",
		color = C.Amber,
		glyph = "1º",
	},
	{
		title = "CAIU? VIRE ECO",
		text = "Quem cai não sai do jogo: vira um <b>Eco</b>, um fantasma que controla as armadilhas.",
		color = C.Eco,
		glyph = "ECO",
	},
	{
		title = "TOME O LUGAR",
		text = "Derrube alguém com uma armadilha e você <b>volta para a pista</b> exatamente onde ele estava.",
		color = C.Danger,
		glyph = "⇄",
	},
}

local panel: Ui.Panel
local glyph: TextLabel
local glyphBg: Frame
local title: TextLabel
local body: TextLabel
local nextBtn: Ui.Button
local dots: { Frame } = {}
local step = 1
local shown = false

local function render()
	local s = SLIDES[step]
	glyph.Text = s.glyph
	glyphBg.BackgroundColor3 = s.color
	title.Text = s.title
	title.TextColor3 = s.color
	body.Text = s.text
	nextBtn.setText(if step < #SLIDES then "PRÓXIMO" else "BORA!")
	nextBtn.setColor(s.color)
	for i, d in dots do
		d.BackgroundColor3 = if i == step then s.color else C.StoneDark
	end
	Ui.pop(glyphBg, 1.3)
	Ui.pop(title, 1.15)
end

function Tutorial.show()
	step = 1
	render()
	Ui.openModal(panel)
end

function Tutorial.init()
	panel = Ui.panel("COMO SE JOGA", Vector2.new(520, 330), C.Teal)
	glyphBg = Ui.new("Frame", {
		Position = UDim2.fromOffset(6, 26),
		Size = UDim2.fromOffset(130, 130),
		BackgroundColor3 = C.Amber,
		Parent = panel.body,
	})
	Ui.round(glyphBg)
	Ui.stroke(glyphBg, C.Cream, 4)
	Ui.gradient(glyphBg, Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 150), 90)
	TweenService:Create(glyphBg, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Rotation = 6 }):Play()
	glyph = Ui.label(glyphBg, {
		Size = UDim2.fromScale(1, 1),
		Font = Ui.Display,
		TextSize = 46,
		Text = "",
	})
	Ui.textStroke(glyph, C.Ink, 3)
	title = Ui.label(panel.body, {
		Position = UDim2.fromOffset(156, 30),
		Size = UDim2.new(1, -160, 0, 40),
		Font = Ui.Display,
		TextSize = 34,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	})
	Ui.textStroke(title, C.Ink, 2.5)
	body = Ui.label(panel.body, {
		Position = UDim2.fromOffset(156, 76),
		Size = UDim2.new(1, -160, 0, 100),
		TextSize = 19,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Text = "",
	})
	local dotRow: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 6, 1, -16),
		Size = UDim2.fromOffset(100, 16),
		BackgroundTransparency = 1,
		Parent = panel.body,
	})
	Ui.list(dotRow, Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Left)
	for i = 1, #SLIDES do
		local d: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(14, 14), BackgroundColor3 = C.StoneDark, LayoutOrder = i, Parent = dotRow })
		Ui.round(d)
		dots[i] = d
	end
	nextBtn = Ui.button(panel.body, {
		text = "PRÓXIMO",
		color = C.Amber,
		size = UDim2.fromOffset(200, 56),
		anchor = Vector2.new(1, 1),
		position = UDim2.new(1, 0, 1, -2),
		textSize = 24,
		onClick = function()
			if step < #SLIDES then
				step += 1
				render()
			else
				Net.event("TutorialDone"):FireServer()
				Ui.closeModal()
			end
		end,
	})
	State.ProfileChanged:connect(function(view)
		if not shown and view.tutorialDone == false then
			shown = true
			task.delay(1, function()
				if State.role() ~= "eco" then
					Tutorial.show()
				end
			end)
		end
	end)
end

function Tutorial.start() end

return Tutorial

--!strict
-- Três cartões na primeira visita. Curtos de propósito: a regra que faz o jogo diferente
-- (cair não tira você do jogo) precisa estar clara antes da primeira queda.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)
local Hud = require(script.Parent.Hud)

local C = Ui.Colors

local Tutorial = {}

local SLIDES = {
	{
		title = "CORRA",
		text = "Atravesse o estúdio até o <b>troféu</b>. Os três primeiros levam mais Aplausos.",
		color = C.HotPink,
		glyph = "1º",
	},
	{
		title = "CAIU? VIRE ECO",
		text = "Quem cai não sai do jogo: vai para a <b>Cabine dos Ecos</b> e passa a controlar as armadilhas.",
		color = C.Eco,
		glyph = "ECO",
	},
	{
		title = "TOME O LUGAR",
		text = "Derrube alguém com uma armadilha e você <b>volta para a pista</b> exatamente onde ele estava.",
		color = C.Danger,
		glyph = "TROCA",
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
	Ui.pop(glyphBg.Parent :: GuiObject, 1.15)
	Ui.pop(title, 1.15)
end

function Tutorial.show()
	step = 1
	render()
	Ui.openModal(panel)
end

-- Monta a janela (sem ligar sinais). Usado pelo init e pelas fotos.
function Tutorial.mount()
	panel = Ui.panel("COMO SE JOGA", Vector2.new(540, 330), C.Lilac)
	-- uma TVzinha (parente do TELÃO) com o símbolo de cada passo na tela
	local tv: Frame = Ui.new("Frame", {
		Name = "TV",
		Position = UDim2.fromOffset(4, 40),
		Size = UDim2.fromOffset(140, 112),
		BackgroundColor3 = C.Mint,
		Parent = panel.body,
	})
	Ui.corner(tv, 22)
	Ui.stroke(tv, C.Night, 3)
	Ui.gradient(tv, Color3.new(1, 1, 1), Color3.fromRGB(170, 190, 185), 90)
	for _, side in { -1, 1 } do
		local ant: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, side * 14, 0, 4),
			Size = UDim2.fromOffset(4, 30),
			Rotation = side * 28,
			BackgroundColor3 = C.Night,
			Parent = tv,
		})
		Ui.round(ant)
		local tip: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.fromOffset(10, 10),
			BackgroundColor3 = C.HotPink,
			Parent = ant,
		})
		Ui.round(tip)
	end
	glyphBg = Ui.new("Frame", {
		Name = "Tela",
		Position = UDim2.fromOffset(12, 12),
		Size = UDim2.new(1, -40, 1, -24),
		BackgroundColor3 = C.HotPink,
		Parent = tv,
	})
	Ui.corner(glyphBg, 14)
	Ui.stroke(glyphBg, C.Night, 3)
	for k = 0, 1 do
		local knob: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -14, 0, 30 + k * 26),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = C.Night,
			Parent = tv,
		})
		Ui.round(knob)
	end
	TweenService:Create(tv, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Rotation = 4 }):Play()
	glyph = Ui.label(glyphBg, {
		Size = UDim2.fromScale(1, 1),
		Font = Ui.Display,
		TextSize = 34,
		TextScaled = true,
		TextWrapped = true,
		Text = "",
	})
	Ui.new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), Parent = glyph })
	Ui.textStroke(glyph, C.Night, 3)
	title = Ui.label(panel.body, {
		Position = UDim2.fromOffset(160, 32),
		Size = UDim2.new(1, -164, 0, 40),
		Font = Ui.Display,
		TextSize = 32,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	})
	Ui.textStroke(title, C.Night, 2.5)
	body = Ui.label(panel.body, {
		Position = UDim2.fromOffset(160, 78),
		Size = UDim2.new(1, -164, 0, 100),
		Font = Ui.Body,
		TextSize = 17,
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
		color = C.HotPink,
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
end

-- Para as fotos: mostra um passo.
function Tutorial.preview(n: number)
	step = n
	render()
	Ui.openModal(panel)
end

function Tutorial.init()
	Tutorial.mount()
	Hud.addSideButton("COMO JOGA", C.Lilac, 3, function()
		Tutorial.show()
	end)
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

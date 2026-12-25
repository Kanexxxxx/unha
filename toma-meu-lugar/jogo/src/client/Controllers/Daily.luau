--!strict
-- Duas janelas pequenas do menu (o Renascer mora em Renascer.luau):
--   PRESENTE  bandeja de ovos com a sequência de 7 dias (volte amanhã e o presente cresce)
--   SOM       liga/desliga a música

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Arte = require(ReplicatedStorage.Shared.Arte)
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
-- a bandeja de ovos da Dona Chica: um ovo pintado por dia. O de hoje treme, o aberto mostra quem morava dentro, o sétimo é o graúdo
local OVO_W, OVO_H = 144, 170 -- célula da folha dz_ovos: em cima fechados, embaixo abertos
local POCO = { 65, 139, 213, 287, 361, 435, 522 }
type Cova = { holder: Frame, ovo: ImageButton, valor: TextLabel, luz: ImageLabel }
local dailyPanel: Ui.Panel
local covas: { Cova } = {}
local openButton: Ui.Button
local dailyHint: TextLabel
local hoje = 0 -- cova que treme; 0 = nenhuma
local espera = 0 -- acabou de quebrar: até o servidor responder, o ovo fica aberto na tela

function Daily.dia(view: Types.ProfileView): number
	-- dia que será aberto agora (se pronto) ou o último aberto
	local n = if view.dailyReady then (view.dailyNext or view.dailyStreak + 1) else view.dailyStreak
	return math.clamp(n, 0, 7)
end

local function folha(i: number, aberto: boolean): Vector2
	return Vector2.new((i - 1) * OVO_W, if aberto then OVO_H else 0)
end

local function renderDaily(view: Types.ProfileView)
	if view.dailyReady and os.clock() < espera then
		return
	end
	local dia = Daily.dia(view)
	hoje = if view.dailyReady then dia else 0
	for i, c in covas do
		local aberto = i < dia or (not view.dailyReady and i <= dia)
		c.ovo.ImageRectOffset = folha(i, aberto)
		c.luz.Visible = i == hoje
		c.holder.Rotation = 0
		c.valor.Text = if aberto then "ABERTO" else "+" .. Formula.short(Levels.dailyReward(i) * (1 + view.rebirths))
		c.valor.TextColor3 = if aberto then C.InkSoft elseif i == hoje then C.TomatoDeep else C.Ink
	end
	openButton.setEnabled(view.dailyReady)
	openButton.setText(if view.dailyReady then "QUEBRAR O OVO!" else "AMANHÃ TEM OUTRO")
	local n = math.max(1, if view.dailyReady then (view.dailyNext or dia) else view.dailyStreak)
	dailyHint.Text = if view.dailyReady
		then `Hoje: {Formula.short(Levels.dailyReward(n) * (1 + view.rebirths))} moedas, {20 * n} de Força e 2 fichas`
		else `{n} {if n == 1 then "dia" else "dias"} seguidos. Pulou um, recomeça!`
end

-- a casca parte: clarão, cacos para os lados e quem morava ali pula para fora
local function quebra()
	local c = covas[hoje]
	if not c then
		return
	end
	local i = hoje
	hoje = 0
	espera = os.clock() + 3
	Net.event("ClaimDaily"):FireServer()
	Ui.sfx("trinca3")
	c.holder.Rotation = 0
	c.ovo.ImageRectOffset = folha(i, true)
	c.luz.Visible = false
	Ui.pop(c.ovo, 1.35)
	for n = 1, 9 do
		local a = math.rad(200 + n * 16)
		local caco: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromOffset(6 + n % 3 * 3, 5 + n % 2 * 4), Rotation = n * 40, BackgroundColor3 = if n % 2 == 0 then C.Cream else C.Egg, ZIndex = 20, Parent = c.holder })
		Ui.stroke(caco, C.Ink, 1.5, 0.1)
		Ui.tween(caco, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, math.cos(a) * (40 + n * 5), 0.5, math.sin(a) * (44 + n % 4 * 12)), Rotation = n * 40 + 260, BackgroundTransparency = 1 })
		task.delay(0.6, function()
			caco:Destroy()
		end)
	end
	task.delay(1.1, function() -- dá tempo de ver quem nasceu
		if Ui.isOpen(dailyPanel) then
			Ui.closeModal()
		end
	end)
end

local function buildDaily()
	dailyPanel = Ui.quadro("Daily", Vector2.new(600, 386), UDim2.new(1, 6, 0, -14))
	local body = dailyPanel.body
	Ui.new("ImageLabel", { Name = "Tampa", Size = UDim2.fromOffset(600, 330), BackgroundTransparency = 1, Image = Arte.dz_fundo, ZIndex = 6, Parent = body })
	dailyHint = Ui.label(body, { Position = UDim2.fromOffset(178, 62), Size = UDim2.fromOffset(300, 22), Rotation = -1, Text = "", Font = Ui.BodyBold, TextSize = 14, TextColor3 = C.InkSoft, ZIndex = 8 })
	Ui.fit(dailyHint, 14, 10)
	for i, x in POCO do
		local w = if i < 7 then 66 else 92
		local h = w * OVO_H / OVO_W
		local holder: Frame = Ui.new("Frame", { Name = "Cova" .. i, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromOffset(x, 220), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, ZIndex = 8, Parent = body })
		local luz: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromScale(2, 1.7), BackgroundTransparency = 1, Image = Arte.dz_raios, Visible = false, ZIndex = 7, Parent = holder })
		local ovo: ImageButton = Ui.new("ImageButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false, Image = Arte.dz_ovos, ImageRectOffset = folha(i, false), ImageRectSize = Vector2.new(OVO_W, OVO_H), ZIndex = 9, Parent = holder })
		ovo.Activated:Connect(function()
			if i == hoje then
				quebra()
			else
				Ui.sfx("clique")
				Ui.wiggle(holder, 8)
			end
		end)
		local valor = Ui.label(body, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(x, 262), Size = UDim2.fromOffset(if i < 7 then 58 else 84, 34), Text = "", Font = Ui.Display, TextSize = if i < 7 then 17 else 22, ZIndex = 14 })
		Ui.fit(valor, if i < 7 then 17 else 22, 11)
		table.insert(covas, { holder = holder, ovo = ovo, valor = valor, luz = luz })
	end
	Ui.new("ImageLabel", { Name = "Beirada", Position = UDim2.fromOffset(0, 182), Size = UDim2.fromOffset(600, 141), BackgroundTransparency = 1, Image = Arte.dz_frente, ZIndex = 12, Parent = body })
	openButton = Ui.button(body, {
		text = "QUEBRAR O OVO!",
		color = C.Grass,
		size = UDim2.fromOffset(250, 52),
		position = UDim2.new(0.5, 0, 1, 0),
		anchor = Vector2.new(0.5, 1),
		textSize = 24,
		depth = 5,
		zindex = 15,
		sound = "bau",
		onClick = quebra,
	})
end

-- o ovo de hoje se mexe: treme, para, treme de novo, como quem bate por dentro
function Daily.passo(t: number)
	local c = covas[hoje]
	if c then
		local u = t % 1.5
		c.holder.Rotation = if u < 0.55 then math.sin(u * 46) * 7 * (1 - u / 0.55) else 0
		c.luz.Rotation = t * 24
	end
end

------------------------------------------------------------------ som
local function toggleSound()
	local on = Music.toggle()
	Hud.setMusica(on)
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
	RunService.Heartbeat:Connect(function()
		if hoje > 0 and Ui.isOpen(dailyPanel) then
			Daily.passo(os.clock())
		end
	end)
	State.ProfileChanged:connect(function(view: Types.ProfileView)
		if Ui.isOpen(dailyPanel) then
			renderDaily(view)
		end
	end)
end

return Daily

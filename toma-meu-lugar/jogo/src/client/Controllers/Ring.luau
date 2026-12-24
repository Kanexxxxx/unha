--!strict
-- Rei da Bacia no celular: a placa do cronômetro no topo, o botão ENTRAR na hora da chamada, a placa
-- "PULE AQUI" balançando em cima da cama elástica e os efeitos (BOING, FORA!, faixa do rei).
-- Lê o estado dos atributos que o servidor põe em ReplicatedStorage (ver server/Systems/Ring).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Music = require(script.Parent.Music)

local C = Config.Colors

local Ring = {}

local plateHolder: Frame
local plate: Frame
local title: TextLabel
local sub: TextLabel
local joinButton: Ui.Button
local padSign: BillboardGui? = nil
local padAnchor: Part? = nil
local plateScale: UIScale

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

local function myId(): number
	local p = Players.LocalPlayer
	return if p then p.UserId else 0
end

local function attr(name: string): any
	return ReplicatedStorage:GetAttribute(name)
end

------------------------------------------------------------------ placa do topo
local function buildPlate(root: Frame)
	plateHolder = Ui.new("Frame", {
		Name = "ReiDaBacia",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.fromOffset(212, 42),
		BackgroundTransparency = 1,
		Visible = false, -- só depois que o servidor disser a hora da rodada
		Parent = root,
	})
	plate = Ui.sticker(plateHolder, { size = UDim2.new(1, 0, 1, 0), color = C.SkyDeep, radius = 8, shadow = 3 })
	title = Ui.label(plate, {
		Position = UDim2.fromOffset(12, 3),
		Size = UDim2.new(1, -24, 0, 21),
		Text = "REI DA BACIA",
		Font = Ui.Display,
		TextSize = 20,
		TextColor3 = C.Cream,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	})
	sub = Ui.label(plate, {
		Position = UDim2.fromOffset(12, 23),
		Size = UDim2.new(1, -24, 0, 15),
		Text = "",
		Font = Ui.Body,
		TextSize = 12,
		TextColor3 = C.Cream,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	})
	plateScale = Ui.scaleOf(plateHolder)
	Ui.fit(title, 18, 11)
	Ui.fit(sub, 12, 9)
	joinButton = Ui.button(plateHolder, {
		text = "ENTRAR",
		color = C.Egg,
		size = UDim2.fromOffset(88, 44),
		anchor = Vector2.new(0, 0.5),
		position = UDim2.new(1, 8, 0.5, 0),
		textSize = 22,
		onClick = function()
			Net.event("JoinRing"):FireServer()
		end,
	})
	joinButton.root.Visible = false
end

local function setLook(color: Color3, light: boolean)
	plate.BackgroundColor3 = color
	local txt = if light then C.Cream else C.Ink
	title.TextColor3 = txt
	sub.TextColor3 = txt
end

------------------------------------------------------------------ placa em cima da cama elástica
local function buildPadSign()
	local pad = attr("RingPad")
	if typeof(pad) ~= "Vector3" then
		return
	end
	local a = Instance.new("Part")
	a.Name = "PuleAqui"
	a.Anchored = true
	a.CanCollide = false
	a.CanQuery = false
	a.CanTouch = false
	a.Transparency = 1
	a.Size = Vector3.new(0.2, 0.2, 0.2)
	a.Position = pad + Vector3.new(0, 8, 0)
	a.Parent = Workspace
	padAnchor = a
	local bb = Instance.new("BillboardGui")
	bb.Name = "PuleAqui"
	bb.Size = UDim2.fromOffset(104, 50)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 160
	bb.Adornee = a
	bb.Enabled = false
	bb.Parent = a
	local p = Ui.sticker(bb, { size = UDim2.new(1, 0, 0, 28), color = C.Tomato, radius = 7, shadow = 3 })
	Ui.label(p, { Size = UDim2.fromScale(1, 1), Text = "PULE AQUI", Font = Ui.Display, TextSize = 17, TextColor3 = C.Cream, ZIndex = 4 })
	local arrow = Ui.label(bb, { Position = UDim2.fromOffset(0, 28), Size = UDim2.new(1, 0, 0, 20), Text = "▼", Font = Ui.Display, TextSize = 19, TextColor3 = C.Tomato })
	Ui.textStroke(arrow, C.Ink, 1.5)
	padSign = bb
end

------------------------------------------------------------------ faixa do rei
local function kingBanner(name: string, knocks: number, coins: number, mine: boolean)
	local layer = Hud.layer()
	local holder: Frame = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0, 84),
		Size = UDim2.fromOffset(300, 74),
		BackgroundTransparency = 1,
		ZIndex = 60,
		Parent = layer,
	})
	local p = Ui.sticker(holder, { size = UDim2.fromScale(1, 1), color = C.Gold, radius = 9, shadow = 6, zindex = 60 })
	Ui.label(p, { Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 0, 15), Text = "REI DA BACIA", Font = Ui.Display, TextSize = 14, TextColor3 = C.Ink, ZIndex = 62 })
	local n = Ui.label(p, { Position = UDim2.fromOffset(12, 20), Size = UDim2.new(1, -24, 0, 30), Text = Ui.upper(name), Font = Ui.Display, TextSize = 28, TextColor3 = C.Ink, ZIndex = 62 })
	Ui.fit(n, 28, 14)
	local line = if knocks > 0 then `{knocks} derrubado(s)` else "ficou de pé até o fim"
	if mine and coins > 0 then
		line ..= ` · +{coins} moedas`
	end
	Ui.label(p, { Position = UDim2.fromOffset(0, 51), Size = UDim2.new(1, 0, 0, 17), Text = line, Font = Ui.Body, TextSize = 13, TextColor3 = C.Ink, ZIndex = 62 })
	local s = Ui.scaleOf(holder)
	s.Scale = 0.2
	Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
	task.delay(4, function()
		if holder.Parent then
			Ui.tween(s, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0 }).Completed:Wait()
			holder:Destroy()
		end
	end)
end

------------------------------------------------------------------ efeitos que vêm do servidor
local function registerFx()
	local h = Fx._handlers :: { [string]: (d: { [string]: any }) -> () }
	h.ringCall = function(_d)
		Audio.play("gongo", { volume = 0.9, vary = 0 })
		Hud.toast("REI DA BACIA! Pule na cama elástica do pátio", C.Tomato)
	end
	h.ringJump = function(d)
		local to = d.to
		if typeof(to) == "Vector3" then
			Audio.at("bate_borracha", to, { volume = 1, pitch = 1.2 })
			if d.back ~= true then
				Fx.comic(to + Vector3.new(0, 4, 0), "BOING!", C.Sky, 1.0, 0.9)
			end
		end
		local from = d.from
		if typeof(from) == "Vector3" and d.back ~= true then
			Audio.at("pulo", from, { volume = 1, pitch = 0.7 })
		end
		if d.userId == myId() then
			Shake.add(0.25)
		end
	end
	h.ringCancel = function(_d)
		Hud.toast("Ninguém pra brigar desta vez. Daqui a pouco tem outra!", C.Cream)
	end
	h.ringFight = function(_d)
		Audio.play("ja", { volume = 1, vary = 0 })
		Music.scene("ringue", 75)
	end
	h.ringOut = function(d)
		local at = d.at
		if typeof(at) == "Vector3" then
			Fx.comic(at + Vector3.new(0, 3, 0), "FORA!", C.Tomato, 1.2, 1.1)
			Audio.at("cai", at, { volume = 1 })
		end
		if d.userId == myId() then
			Hud.toast("Caiu da bacia! Na próxima tem mais.", C.Cream)
		end
	end
	h.ringBotPunch = function(d)
		local at = d.at
		if typeof(at) == "Vector3" then
			Fx.comic(at + Vector3.new(0, 3, 0), "PLAFT!", C.Egg, 0.9, 0.7)
			Audio.at("soco", at, { volume = 1, vary = 0.09 })
		end
	end
	h.ringWin = function(d)
		local mine = d.userId == myId()
		Audio.play("torcida", { volume = if mine then 1 else 0.6 })
		Music.scene("", 0)
		kingBanner(tostring(d.name or "?"), tonumber(d.knocks) or 0, tonumber(d.coins) or 0, mine)
		if mine then
			Shake.add(0.4)
		end
	end
end

------------------------------------------------------------------ a cada quadro
local function update()
	local phase = attr("RingPhase")
	local untilT = attr("RingUntil")
	if typeof(phase) ~= "string" or typeof(untilT) ~= "number" then
		plateHolder.Visible = false
		return
	end
	plateHolder.Visible = true
	local left = untilT - serverNow()
	local count = attr("RingCount")
	local king = attr("RingKing")
	if phase == "call" then
		setLook(C.Tomato, true)
		title.Text = `ENTRE NA BACIA! {math.max(0, math.ceil(left))}s`
		local pad = attr("RingPad")
		local near = false
		local char = Players.LocalPlayer and Players.LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if typeof(pad) == "Vector3" and hrp and hrp:IsA("BasePart") then
			near = (hrp.Position - pad).Magnitude <= Config.Ring.JoinReach - 4
		end
		sub.Text = if near then "Pule na cama elástica ou aperte ENTRAR" else "Corra até a cama elástica do pátio"
		joinButton.root.Visible = near
		local pulse = 1 + math.abs(math.sin(os.clock() * 6)) * 0.06
		plateScale.Scale = pulse
	elseif phase == "fight" then
		setLook(C.Egg, false)
		title.Text = `NA BACIA: {if typeof(count) == "number" then count else 0} · {Ui.clock(left)}`
		sub.Text = "Derrube todo mundo: o fundo é sabão!"
		joinButton.root.Visible = false
		plateScale.Scale = 1
	else
		-- fora da hora, a placa só aparece no último minuto: o resto do tempo a tela é do jogo
		plateHolder.Visible = left < 60
		setLook(C.SkyDeep, true)
		title.Text = `REI DA BACIA em {Ui.clock(left)}`
		sub.Text = if typeof(king) == "string" and king ~= "" then `Rei atual: {king}` else "Pule na cama elástica quando tocar o gongo"
		joinButton.root.Visible = false
		plateScale.Scale = 1
	end
	local sign = padSign
	local anchor = padAnchor
	if sign and anchor then
		sign.Enabled = phase == "call"
		if sign.Enabled then
			local pad = attr("RingPad")
			if typeof(pad) == "Vector3" then
				anchor.Position = pad + Vector3.new(0, 8 + math.sin(os.clock() * 5) * 0.6, 0)
			end
		end
	end
end

function Ring.init()
	buildPlate(Hud.layer())
	registerFx()
end

function Ring.start()
	buildPadSign()
	Ui.renderStep():Connect(update)
end

return Ring

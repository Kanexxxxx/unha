--!strict
-- Rei da Bacia no celular: a placa do cronômetro no topo, o botão ENTRAR na hora da chamada, a placa
-- "PULE AQUI" balançando em cima da cama elástica e os efeitos (BOING, FORA!, faixa do rei).
-- Lê o estado dos atributos que o servidor põe em ReplicatedStorage (ver server/Systems/Ring).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Recados = require(script.Parent.Parent.Lib.Recados)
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
local pano: { ImageLabel } = {}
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
		Size = UDim2.fromOffset(312, 60),
		BackgroundTransparency = 1,
		Visible = false, -- só depois que o servidor disser a hora da rodada
		Parent = root,
	})
	plate = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = plateHolder })
	pano = Recados.tira(plate, Arte.av_pano, 640, 116, 100, 60, Recados.fundo(C.SkyDeep), 2)
	Recados.figura(plate, Recados.FIG.rei, 78, UDim2.new(0, 44, 0.5, -1), 5).Rotation = -4
	title = Ui.label(plate, {
		Position = UDim2.fromOffset(86, 9),
		Size = UDim2.new(1, -110, 0, 24),
		Text = "REI DA BACIA",
		Font = Ui.Display,
		TextSize = 20,
		TextColor3 = C.Cream,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	})
	sub = Ui.label(plate, {
		Position = UDim2.fromOffset(86, 33),
		Size = UDim2.new(1, -110, 0, 18),
		Text = "",
		Font = Ui.Body,
		TextSize = 12,
		TextColor3 = C.Cream,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
	})
	plateScale = Ui.scaleOf(plateHolder)
	Ui.fit(title, 20, 13)
	Ui.fit(sub, 15, 12)
	Ui.textStroke(title, C.Ink, 2)
	Ui.textStroke(sub, C.Ink, 1.6)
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

local function setLook(color: Color3)
	for _, p in pano do
		p.ImageColor3 = Recados.fundo(color)
	end
	title.TextColor3 = Color3.new(1, 1, 1)
	sub.TextColor3 = Color3.new(1, 1, 1)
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
	local line = if knocks == 1 then "derrubou 1" elseif knocks > 1 then `derrubou {knocks}` else "ficou de pé até o fim"
	if mine and coins > 0 then
		line ..= `: +{coins} moedas`
	end
	Fx.banner(`{Ui.upper(name)} É O REI!`, `Rei da Bacia, {line}`, C.Gold, 4, "rei")
end

------------------------------------------------------------------ efeitos que vêm do servidor
local function registerFx()
	local h = Fx._handlers :: { [string]: (d: { [string]: any }) -> () }
	h.ringCall = function(_d)
		Audio.play("gongo", { volume = 0.9, vary = 0 })
		-- quem conta a notícia é a placa do alto, com o botão ENTRAR: um aviso só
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
	local left = untilT - serverNow()
	-- zerou: a placa sai e quem conta o resultado é a faixa. Dois avisos juntos e "0s" parado confundiam
	if left <= 0 then
		plateHolder.Visible = false
		joinButton.root.Visible = false
		Recados.reserva("bacia", nil)
		if padSign then
			padSign.Enabled = false
		end
		return
	end
	plateHolder.Visible = true
	local count = attr("RingCount")
	local king = attr("RingKing")
	if phase == "call" then
		setLook(C.Tomato)
		title.Text = `ENTRE NA BACIA! {math.max(0, math.ceil(left))}s`
		local pad = attr("RingPad")
		local near = false
		local char = Players.LocalPlayer and Players.LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if typeof(pad) == "Vector3" and hrp and hrp:IsA("BasePart") then
			near = (hrp.Position - pad).Magnitude <= Config.Ring.JoinReach - 4
		end
		sub.Text = if near then "Pule na cama ou aperte ENTRAR" else "Corra até a cama elástica"
		joinButton.root.Visible = near
		local pulse = 1 + math.abs(math.sin(os.clock() * 6)) * 0.06
		plateScale.Scale = pulse
	elseif phase == "fight" then
		setLook(C.Egg)
		title.Text = `NA BACIA: {if typeof(count) == "number" then count else 0} · {Ui.clock(left)}`
		sub.Text = "Derrube todo mundo: o fundo é sabão!"
		joinButton.root.Visible = false
		plateScale.Scale = 1
	else
		-- fora da hora, a placa só aparece no último minuto: o resto do tempo a tela é do jogo
		plateHolder.Visible = left < 60
		setLook(C.SkyDeep)
		title.Text = `REI DA BACIA em {Ui.clock(left)}`
		sub.Text = if typeof(king) == "string" and king ~= "" then `Rei atual: {king}` else "Cama elástica do pátio, no gongo"
		joinButton.root.Visible = false
		plateScale.Scale = 1
	end
	Recados.reserva("bacia", if plateHolder.Visible then 70 else nil)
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

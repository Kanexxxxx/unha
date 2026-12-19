--!strict
-- Tradutor dos acontecimentos do servidor em espetáculo: luz, som, partícula, faixa, mural.
-- Cada tipo tem uma assinatura própria para que a pessoa reconheça o que aconteceu sem ler.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Net = require(ReplicatedStorage.Shared.Net)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Shake = require(script.Parent.Parent.Lib.Shake)
local State = require(script.Parent.State)
local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)
local World = require(script.Parent.World)
local Movement = require(script.Parent.Movement)
local EcoPanel = require(script.Parent.EcoPanel)
local Results = require(script.Parent.Results)

local C = Ui.Colors
local localPlayer = Players.LocalPlayer

local Fx = {}

local function isMe(userId: any): boolean
	return typeof(userId) == "number" and userId ~= 0 and userId == localPlayer.UserId
end

local function v3(x: any): Vector3?
	return if typeof(x) == "Vector3" then x else nil
end

local function tempPart(cf: CFrame, size: Vector3, props: { [string]: any }?): Part
	local base: { [string]: any } = {
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Size = size,
		CFrame = cf,
		Material = Enum.Material.Neon,
		Parent = Workspace.CurrentCamera,
	}
	if props then
		for k, v in props do
			base[k] = v
		end
	end
	return Ui.new("Part", base)
end

-- explosão de partículas num ponto (sem deixar emissores ligados)
local function burst(pos: Vector3, color: Color3, count: number, speed: number?, size: number?)
	local p = tempPart(CFrame.new(pos), Vector3.one, { Transparency = 1 })
	local e: ParticleEmitter = Ui.new("ParticleEmitter", {
		Enabled = false,
		Color = ColorSequence.new(color, Color3.new(1, 1, 1)),
		LightEmission = 0.8,
		LightInfluence = 0,
		Lifetime = NumberRange.new(0.4, 0.9),
		Speed = NumberRange.new((speed or 30) * 0.5, speed or 30),
		SpreadAngle = Vector2.new(180, 180),
		Drag = 4,
		Acceleration = Vector3.new(0, -30, 0),
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, size or 0.7),
			NumberSequenceKeypoint.new(1, 0),
		}),
		Transparency = NumberSequence.new(0, 0.4),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-200, 200),
		Parent = p,
	})
	e:Emit(count)
	task.delay(1.5, function()
		p:Destroy()
	end)
end

-- anel que se expande no chão
local function shockwave(pos: Vector3, color: Color3, radius: number)
	local ring = tempPart(CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(0.3, 2, 2), {
		Shape = Enum.PartType.Cylinder,
		Color = color,
		Transparency = 0.2,
	})
	local t = TweenService:Create(ring, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.3, radius * 2, radius * 2),
		Transparency = 1,
	})
	t.Completed:Once(function()
		ring:Destroy()
	end)
	t:Play()
end

-- confete de papel caindo pela tela inteira
local CONFETTI = { C.Amber, C.Eco, C.Danger, C.Cream, Color3.fromRGB(255, 205, 80), C.Teal }
local function confetti(amount: number)
	local overlay = Hud.overlay
	if not overlay then
		return
	end
	for i = 1, amount do
		task.delay(i * 0.012, function()
			local x = math.random()
			local piece: Frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(x, -0.05),
				Size = UDim2.fromOffset(math.random(8, 14), math.random(14, 22)),
				BackgroundColor3 = CONFETTI[math.random(1, #CONFETTI)],
				BorderSizePixel = 0,
				Rotation = math.random(0, 360),
				ZIndex = 40,
				Parent = overlay.root,
			})
			local dur = 1.6 + math.random() * 1.2
			local t = Ui.tween(piece, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromScale(x + (math.random() - 0.5) * 0.3, 1.08),
				Rotation = piece.Rotation + math.random(-540, 540),
			})
			t.Completed:Once(function()
				piece:Destroy()
			end)
		end)
	end
end

local function nearMe(pos: Vector3, radius: number): boolean
	local _, _, root = State.character()
	return root ~= nil and (root.Position - pos).Magnitude <= radius
end

-- ===================== armadilhas =====================
local function onTelegraph(data: any)
	local info = World.trap(tostring(data.trap))
	if not info then
		return
	end
	Audio.playAt("Telegraph", info.center, 0.7)
	-- caixa vermelha piscando sobre a zona: aviso justo para quem corre
	local zone = tempPart(CFrame.new(info.center), info.size, { Transparency = 1 })
	local box: SelectionBox = Ui.new("SelectionBox", {
		Adornee = zone,
		Color3 = C.Danger,
		SurfaceColor3 = C.Danger,
		SurfaceTransparency = 0.8,
		LineThickness = 0.25,
		Parent = zone,
	})
	local light: PointLight = Ui.new("PointLight", {
		Color = C.Danger,
		Brightness = 6,
		Range = 40,
		Parent = zone,
	})
	TweenService:Create(box, TweenInfo.new(0.12, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 4, true), { SurfaceTransparency = 0.55 }):Play()
	TweenService:Create(light, TweenInfo.new(0.55), { Brightness = 0 }):Play()
	task.delay(0.65, function()
		zone:Destroy()
	end)
	if State.role() == "runner" and nearMe(info.center, math.max(info.size.X, info.size.Z) * 0.5 + 14) then
		Hud.flash(C.Danger, 0.3)
		Audio.play("Indicator", 0.4, 1.4)
	end
	local by = data.by
	if typeof(by) == "string" and by ~= "" and by ~= localPlayer.DisplayName and State.role() == "runner" then
		if nearMe(info.center, 60) then
			Hud.toast(`<font color="#78FFEC">{by}</font> acionou {info.name}!`, C.Eco)
		end
	end
end

local function onTrapAct(data: any)
	local info = World.trap(tostring(data.trap))
	if not info then
		return
	end
	if nearMe(info.center, 50) then
		Shake.add(0.18)
	end
end

local function onSound(data: any)
	local pos = v3(data.pos)
	if pos and typeof(data.id) == "string" then
		Audio.playAt(data.id, pos)
	end
end

local function onWind(data: any)
	Movement.wind(data)
	local center = v3(data.center)
	if center then
		Audio.playAt("Wind", center, 0.9)
	end
end

local function onHit(data: any)
	local pos = v3(data.pos)
	if not pos then
		return
	end
	burst(pos, C.Amber, 26, 40, 0.9)
	burst(pos, C.Cream, 10, 18, 1.4)
	Audio.playAt("Hit", pos, 0.9)
	EcoPanel.onHitInView(pos)
end

-- ===================== troca de lugar (o momento do jogo) =====================
-- a plateia de manequins ri de quem cai (mas não a cada queda: vira barulho)
local lastLaugh = 0
local function crowdLaugh(volume: number)
	local t = os.clock()
	if t - lastLaugh > 5 then
		lastLaugh = t
		Audio.play("Laugh", volume, 0.92 + math.random() * 0.12)
	end
end

local function onSwap(data: any)
	local pos = v3(data.pos)
	local eco = tostring(data.eco or "?")
	local victim = tostring(data.victim or "?")
	if pos then
		-- coluna de luz do céu até o ponto, anel no chão, faíscas
		local column = tempPart(CFrame.new(pos + Vector3.new(0, 60, 0)) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(120, 1, 1), {
			Shape = Enum.PartType.Cylinder,
			Color = C.Eco,
			Transparency = 0.1,
		})
		Ui.new("PointLight", { Color = C.Eco, Brightness = 8, Range = 50, Parent = column })
		TweenService:Create(column, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(120, 9, 9) }):Play()
		task.delay(0.25, function()
			local t = TweenService:Create(column, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = Vector3.new(120, 0.2, 0.2),
				Transparency = 1,
			})
			t.Completed:Once(function()
				column:Destroy()
			end)
			t:Play()
		end)
		shockwave(pos - Vector3.new(0, 2.5, 0), C.Eco, 16)
		burst(pos, C.Eco, 40, 46, 1)
		Audio.playAt("Swap", pos, 0.9)
		Audio.playAt("Spring", pos, 0.6, 1.2)
	end
	local ecoIsMe = typeof(data.ecoUserId) == "number" and data.ecoUserId == localPlayer.UserId
	Hud.feed(`<font color="#1C8070"><b>{eco}</b></font> tomou o lugar de <b>{victim}</b>`, C.Eco)
	if ecoIsMe then
		Hud.banner("LUGAR TOMADO!", { sub = `Você saiu do lugar de {victim}. CORRE!`, color = C.Eco, rays = true, duration = 2.2 })
		Shake.add(0.5)
		Shake.kick(12)
		Hud.flash(C.Eco, 0.6)
		Audio.play("Stinger", 0.7, 1.1)
	elseif isMe(data.victimUserId) then
		Hud.banner("TOMARAM SEU LUGAR", { sub = `{eco} te derrubou. Vire o jogo como Eco!`, color = C.Danger, duration = 2.2 })
		Hud.flash(C.Danger, 0.6)
		Shake.add(0.4)
	end
	crowdLaugh(0.4)
end

local CAUSE: { [string]: string } = {
	caiu = "caiu no fosso do estúdio",
	plateia = "voou para a plateia",
	sumiu = "saiu do ar",
	renasceu = "voltou para a largada",
}

local function onFell(data: any)
	local name = tostring(data.name or "?")
	local cause = CAUSE[tostring(data.cause)] or "caiu"
	Hud.feed(`<b>{name}</b> {cause}`, C.StoneDark)
	if isMe(data.userId) then
		Hud.flash(C.Eco, 0.5)
		Audio.play("Wrong", 0.7)
		crowdLaugh(0.55)
	else
		crowdLaugh(0.3)
	end
end

local PLACE_COLOR = { Color3.fromRGB(255, 205, 80), Color3.fromRGB(214, 222, 232), Color3.fromRGB(214, 140, 88) }

local function onFinished(data: any)
	local name = tostring(data.name or "?")
	local place = if typeof(data.place) == "number" then data.place else 0
	local time = if typeof(data.time) == "number" then data.time else 0
	local color = PLACE_COLOR[place] or C.Teal
	Hud.feed(`<b>{name}</b> chegou em {place}º · {string.format("%.1f", time)} s`, color)
	if isMe(data.userId) then
		Hud.banner(if place <= 3 then `{place}º LUGAR!` else "CHEGOU!", {
			sub = string.format("%.1f segundos", time),
			color = color,
			rays = place <= 3,
			duration = 2.6,
			size = 86,
		})
		confetti(if place == 1 then 90 else 55)
		Audio.play("Correct", 0.75)
		Audio.play("Applause", 0.6)
		Shake.kick(10)
	elseif place == 1 then
		Audio.play("Applause", 0.3)
	end
end

-- ===================== ritmo da rodada =====================
local function onCountdown(data: any)
	local n = if typeof(data.n) == "number" then data.n else 0
	Hud.banner(tostring(n), { color = if n <= 1 then C.Danger else C.Cream, size = 140, duration = 0.8 })
	Audio.play("Tick", 0.6, 1 + (4 - n) * 0.12)
end

local function onGo()
	local role = State.role()
	if role == "runner" then
		Hud.banner("CORRE!", { color = C.Amber, size = 120, duration = 1.1 })
		Shake.kick(14)
	elseif role == "eco" then
		Hud.banner("ARMADILHAS LIGADAS", { color = C.Eco, size = 64, duration = 1.3 })
	else
		Hud.banner("COMEÇOU!", { color = C.Amber, size = 90, duration = 1.1 })
	end
	Audio.play("Fanfare", 0.7)
end

local function onResults(data: any)
	local entries = if typeof(data.entries) == "table" then data.entries else {}
	Audio.play("Reveal", 0.7)
	Results.show(entries)
	task.delay(2.4, function()
		Audio.play("ShowEnd", 0.6)
		Audio.play("Applause", 0.45)
	end)
end

local function onBecameEco(data: any)
	local reason = if typeof(data.reason) == "string" then data.reason else "Derrube alguém e tome o lugar dele."
	Hud.banner("VOCÊ VIROU ECO", { sub = reason, color = C.Eco, size = 76, duration = 2.6 })
	Audio.play("Swap", 0.6, 0.7)
end

-- ===================== progresso =====================
local function onReward(data: any)
	local amount = if typeof(data.amount) == "number" then data.amount else 0
	local reason = if typeof(data.reason) == "string" then data.reason else ""
	if amount > 0 then
		Hud.flyReward(amount)
		Audio.play("Reward", 0.55)
		if reason ~= "" then
			Hud.feed(`<font color="#C47A00"><b>+{Ui.fmt(amount)}</b></font> {reason}`, C.Amber)
		end
	end
end

local function onLevelUp(data: any)
	local level = if typeof(data.level) == "number" then data.level else 0
	local bonus = if typeof(data.bonus) == "number" then data.bonus else 0
	task.delay(0.6, function()
		Hud.banner(`NÍVEL {level}!`, { sub = `+{bonus} Aplausos de presente`, color = C.Eco, rays = true, duration = 2.4, size = 96 })
		confetti(40)
		Audio.play("Stinger", 0.7, 1.2)
		Audio.play("Reward", 0.6, 0.9)
	end)
end

local function onPurchased(data: any)
	Audio.play("Purchase", 0.8)
	local _, item = Catalog.getItem(tostring(data.item))
	if item then
		Hud.toast(`<b>{item.name}</b> é seu e já está em uso!`, C.Teal)
	end
	confetti(30)
end

local HANDLERS: { [string]: (any) -> () } = {
	telegraph = onTelegraph,
	feint = function(_data: any)
		-- o programa só ameaçou: risadinha baixa da plateia
		crowdLaugh(0.22)
	end,
	trapAct = onTrapAct,
	sound = onSound,
	wind = onWind,
	hit = onHit,
	swap = onSwap,
	fell = onFell,
	finished = onFinished,
	countdown = onCountdown,
	go = onGo,
	results = onResults,
	becameEco = onBecameEco,
	reward = onReward,
	levelUp = onLevelUp,
	purchased = onPurchased,
}

function Fx.init()
	Net.event("Fx").OnClientEvent:Connect(function(kind: any, data: any)
		if typeof(kind) ~= "string" then
			return
		end
		local handler = HANDLERS[kind]
		if handler then
			local ok, err = pcall(handler, if typeof(data) == "table" then data else {})
			if not ok then
				warn("[Fx]", kind, err)
			end
		end
	end)
end

function Fx.start() end

return Fx

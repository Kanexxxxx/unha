--!strict
-- Quermesse no celular: as moringas de barro vivas (uma ronca, uma se balança, uma pula) que viram caco, a fogueira, a
-- carroça do ovo e as telas delas. As duas rodas da sorte moram em Controllers/Roleta.
-- Sorteio, preço e prêmio vêm do servidor; aqui só se mostra. As chances na tela saem da mesma
-- tabela que o servidor usa (shared/Quermesse).

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Regra = require(ReplicatedStorage.Shared.Quermesse)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Animate = require(script.Parent.Animate)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Roleta = require(script.Parent.Roleta)
local State = require(script.Parent.State)

local C = Config.Colors
local ICON: { [string]: string } = { coins = "moedas", force = "luva", ficha = "ficha" }

local Quermesse = {}
local rng = Random.new()

------------------------------------------------------------------ moringas
type Pot = { id: string, model: Model, clay: BasePart, foot: CFrame, rel: CFrame, size: Vector3, mood: string, t0: number, phase: number, snore: number }
local pots: { [string]: Pot } = {}
local SHAKE, GONE = 0.85, 3.2

local function shards(p: Pot)
	local pot = Regra.pot(p.id)
	local color = if pot then pot.color else C.Tile
	local at = p.foot.Position + Vector3.new(0, p.size.Y * 0.45, 0)
	for i = 1, 16 do
		local a = i / 16 * math.pi * 2
		local s = rng:NextNumber(0.5, 1.15)
		local piece = Instance.new("Part")
		piece.Size = Vector3.new(s, s * rng:NextNumber(0.6, 1), 0.2)
		piece.Color = if i % 4 == 0 then C.Paper else color:Lerp(C.Ink, rng:NextNumber(0, 0.25))
		piece.Material = Enum.Material.SmoothPlastic
		piece.CanTouch = false
		piece.CanQuery = false
		piece.CFrame = CFrame.new(at + Vector3.new(math.cos(a) * p.size.X * 0.35, rng:NextNumber(-1.2, 1.4), math.sin(a) * p.size.Z * 0.35)) * CFrame.Angles(rng:NextNumber(0, 6), a, 0)
		piece.Parent = Workspace
		piece.AssemblyLinearVelocity = Vector3.new(math.cos(a) * rng:NextNumber(8, 17), rng:NextNumber(12, 26), math.sin(a) * rng:NextNumber(8, 17))
		piece.AssemblyAngularVelocity = Vector3.new(rng:NextNumber(-14, 14), rng:NextNumber(-14, 14), rng:NextNumber(-14, 14))
		task.delay(1.7, function()
			Ui.tween(piece, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = Vector3.new(0.05, 0.05, 0.05) })
			task.wait(0.36)
			piece:Destroy()
		end)
	end
	Fx.puff(p.foot.Position, 10)
	Fx.shapes(at, "brilho", C.Egg, 14, C.Cream)
end

-- jeito de cada uma: devolve deslocamento e achatamento (1 = normal)
function Quermesse.potPose(id: string, t: number): (CFrame, number)
	if id == "moringa1" then -- ronca: enche devagar, solta de uma vez
		local x = (t / 3.4) % 1
		local breath = if x < 0.7 then math.sin(x / 0.7 * math.pi / 2) else math.cos((x - 0.7) / 0.3 * math.pi / 2)
		return CFrame.Angles(0, 0, math.rad(5 + breath * 2)), 1 + breath * 0.06
	elseif id == "moringa2" then -- vaidosa: rebola e de vez em quando dá uma voltinha para se mostrar
		local x = (t / 7) % 1
		local turn = if x > 0.8 then (1 - math.cos((x - 0.8) / 0.2 * math.pi)) * math.pi else 0
		return CFrame.Angles(0, math.sin(t * 1.3) * 0.35 + turn, math.sin(t * 2.6) * 0.07), 1 + math.sin(t * 5.2) * 0.015
	end
	-- banguela: três pulinhos e para, encarando
	local x = (t / 4.2) % 1
	if x < 0.45 then
		local h = math.abs(math.sin(x / 0.45 * math.pi * 3))
		return CFrame.new(0, h * 0.9, 0) * CFrame.Angles(0, 0, math.sin(x / 0.45 * math.pi * 3) * 0.12), 0.93 + h * 0.12
	end
	return CFrame.Angles(math.rad(-6) * math.sin((x - 0.45) / 0.55 * math.pi), 0, 0), 1
end

local function placePot(p: Pot, off: CFrame, squash: number, k: number)
	local wide = 1 + (1 - squash) * 0.6
	p.clay.Size = Vector3.new(p.size.X * wide, p.size.Y * squash, p.size.Z * wide) * k
	local c = p.rel.Position
	local base: CFrame = p.foot * off
	local turn: CFrame = p.rel.Rotation
	local here: CFrame = base * CFrame.new(c.X * k, c.Y * squash * k, c.Z * k)
	p.clay.CFrame = here * turn
end

local function stepPot(p: Pot, now: number)
	local t = now - p.t0
	if p.mood == "treme" then
		local q = math.min(1, t / SHAKE)
		placePot(p, CFrame.Angles(math.sin(t * 61) * 0.16 * q, 0, math.sin(t * 47) * 0.2 * q) * CFrame.new(0, math.abs(math.sin(t * 30)) * 0.3 * q, 0), 1 - q * 0.1, 1 + q * 0.08)
		if t >= SHAKE then
			p.mood, p.t0 = "caco", now
			p.clay.Transparency = 1
			Audio.at("bate_vidro", p.foot.Position, { volume = 1 }, 110)
			Audio.at("bau", p.foot.Position, { volume = 0.8 }, 90)
			shards(p)
		end
	elseif p.mood == "caco" then
		if t >= GONE then
			p.mood, p.t0 = "volta", now
			p.clay.Transparency = 0
			Audio.at("larga", p.foot.Position, { volume = 0.6 }, 60)
			Fx.puff(p.foot.Position, 6)
		end
	elseif p.mood == "volta" then
		-- outra igual brota da esteira, com quique
		local x = math.min(1, t / 0.55)
		local k = 1 + 2.7 * (x - 1) ^ 3 + 1.7 * (x - 1) ^ 2
		placePot(p, CFrame.identity, 1, math.max(0.02, k))
		if x >= 1 then
			p.mood, p.t0 = "viva", now
		end
	else
		local off, squash = Quermesse.potPose(p.id, now + p.phase)
		placePot(p, off, squash, 1)
		if p.id == "moringa1" then
			local n = math.floor((now + p.phase) / 3.4)
			if n ~= p.snore then
				p.snore = n
				Fx.comic(p.foot.Position + Vector3.new(0.8, p.size.Y + 1, 0), if n % 2 == 0 then "Zzz" else "Rrrronc", C.Sky, 0.42, 1.6)
			end
		end
	end
end
Quermesse._pots = pots
Quermesse._stepPot = stepPot

function Quermesse.breakPot(id: string)
	local p = pots[id]
	if p and p.mood == "viva" then
		p.mood, p.t0 = "treme", os.clock()
		Audio.at("trinca1", p.foot.Position, { volume = 0.8 }, 80)
		task.delay(0.4, function()
			Audio.at("trinca3", p.foot.Position, { volume = 0.9 }, 80)
		end)
	end
end

------------------------------------------------------------------ montar o que veio do servidor
local function relOf(part: BasePart, to: CFrame): CFrame
	return to:Inverse() * part.CFrame
end

function Quermesse.setup(root: Instance)
	for i, def in Regra.Pots do
		local m = root:WaitForChild("Moringa_" .. def.id, 10)
		local clay = m and m:FindFirstChild("Barro")
		local foot = m and m:GetAttribute("Pe")
		if m and m:IsA("Model") and clay and clay:IsA("BasePart") and typeof(foot) == "CFrame" then
			pots[def.id] = { id = def.id, model = m, clay = clay, foot = foot, rel = relOf(clay, foot), size = clay.Size, mood = "viva", t0 = 0, phase = i * 1.7, snore = -1 }
		end
	end
	local fire = root:FindFirstChild("Fogo")
	if fire and fire:IsA("BasePart") then
		local function emit(tex: string, a: Color3, b: Color3, rate: number, size: number, life: number, up: number, glow: number)
			Ui.new("ParticleEmitter", {
				Texture = Formas.get(tex), Color = ColorSequence.new(a, b), Rate = rate, Lifetime = NumberRange.new(life * 0.7, life), Speed = NumberRange.new(up * 0.7, up),
				Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, size), NumberSequenceKeypoint.new(1, size * 0.15) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.35), NumberSequenceKeypoint.new(1, 1) }),
				SpreadAngle = Vector2.new(12, 12), Rotation = NumberRange.new(-20, 20), RotSpeed = NumberRange.new(-40, 40), LightEmission = glow, LightInfluence = 0, EmissionDirection = Enum.NormalId.Top, Parent = fire,
			})
		end
		emit("chama", Color3.fromRGB(255, 196, 70), Color3.fromRGB(226, 70, 30), 14, 2.6, 0.9, 5, 0.7)
		emit("brasa", Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 90, 30), 5, 0.35, 2.4, 7, 1)
	end
end

------------------------------------------------------------------ pedaços de tela
local function fichaPill(parent: Instance, props: { [string]: any }): TextLabel
	local pill: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(92, 34), BackgroundColor3 = C.Ink, ZIndex = 9, Parent = parent })
	for k, v in props do
		(pill :: any)[k] = v
	end
	Ui.corner(pill, 8)
	Ui.new("ImageLabel", { Position = UDim2.fromOffset(4, 3), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Image = Formas.icon("ficha"), ZIndex = 10, Parent = pill })
	return Ui.label(pill, { Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -44, 1, 0), Text = "0", Font = Ui.Display, TextSize = 22, TextColor3 = C.Egg, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })
end

local function eggView(parent: Instance, id: string, z: number)
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local m = moldes and moldes:FindFirstChild("Ovo_" .. id)
	Ui.viewport(parent, if m and m:IsA("Model") then m else nil, { ZIndex = z }, false)
end

local function prizeIcon(parent: Instance, prize: Regra.Prize, z: number)
	if prize.kind == "egg" and prize.egg then
		eggView(parent, prize.egg, z)
	else
		Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Formas.icon(ICON[prize.kind] or "ficha"), ScaleType = Enum.ScaleType.Fit, ZIndex = z, Parent = parent })
	end
end

local function celebrate(prize: Regra.Prize)
	local o = if prize.egg then Ovos.get(prize.egg) else nil
	if o then
		Audio.play(if o.rarity == "comum" or o.rarity == "raro" then "sobe" else "bau", { volume = 1 })
	elseif prize.kind == "coins" then
		for i = 1, 6 do
			task.delay(i * 0.07, function()
				Audio.play("moeda" .. i, { volume = 0.7 })
			end)
		end
	else
		Audio.play(if prize.kind == "force" then "forca" else "ficha", { volume = 1 })
	end
end

-- o servidor diz onde o ovo ficou de verdade
local ONDE: { [string]: string } = { ninho = "Está chocando no seu ninho.", mochila = "Ninho cheio: está na sua mochila." }
local ondeFicou = ""
local function where(prize: Regra.Prize): string
	if prize.kind ~= "egg" then
		return "Já é seu."
	end
	return ONDE[ondeFicou] or "Procurando um lugar no ninho…"
end

------------------------------------------------------------------ tela 1: carroça
local eggPanel: Ui.Panel
local cards: Frame
local clockText: TextLabel
local cardsKey = ""

local function myMult(): number
	local v = State.profile
	return if v then Formula.coinMult(v.rebirths, v.passes) else 1
end

local function renderEggs()
	local v = State.profile
	if not v or not cards then
		return
	end
	local now = Workspace:GetServerTimeNow()
	local epoch = Regra.epoch(now)
	clockText.Text = `Outros ovos em {Ui.clock(Regra.left(now))}`
	local mult = myMult()
	local stock = Regra.stock(epoch)
	local key = `{epoch}|{mult}`
	for i, id in stock do
		key ..= if v.coins >= Regra.price(id, mult) then "s" else "n"
	end
	if key == cardsKey then
		return
	end
	cardsKey = key
	for _, ch in cards:GetChildren() do
		if ch:IsA("Frame") then
			ch:Destroy()
		end
	end
	for i, id in stock do
		local o = Ovos.get(id)
		if not o then
			continue
		end
		local color = (Config.RarityColor :: { [string]: Color3 })[o.rarity] or C.Comum
		local paper = Ui.sticker(cards, { size = UDim2.new(1 / 3, -10, 1, -4), position = UDim2.new((i - 1) / 3, 5, 0, 0), color = C.Paper, radius = 10, shadow = 4, zindex = 7 })
		local show: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 96), BackgroundColor3 = color:Lerp(C.White, 0.55), ZIndex = 8, Parent = paper })
		Ui.corner(show, 8)
		eggView(show, id, 9)
		local tag: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(74, 20), BackgroundColor3 = color, ZIndex = 10, Parent = show })
		Ui.corner(tag, 5)
		local rar = o.rarity
		for _, r in Config.Eggs.Rarities do
			if r.id == o.rarity then
				rar = r.name
			end
		end
		Ui.label(tag, { Size = UDim2.fromScale(1, 1), Text = Ui.upper(rar), Font = Ui.Display, TextSize = 13, TextColor3 = if Ui.luminance(color) > 0.55 then C.Ink else C.Cream, ZIndex = 11 })
		local name = Ui.label(paper, { Position = UDim2.fromOffset(8, 106), Size = UDim2.new(1, -16, 0, 24), Text = o.name, Font = Ui.Display, TextSize = 18, ZIndex = 8 })
		Ui.fit(name, 18, 12)
		-- chance de cada bicho; quem ainda não chocou aparece como "???"
		local total = 0
		for _, e in o.pool do
			total += e.w
		end
		for n, e in o.pool do
			local def = Trecos.get(e.id)
			local known = (v.album[e.id] or 0) > 0
			local y = 131 + (n - 1) * 17
			Ui.label(paper, { Position = UDim2.fromOffset(8, y), Size = UDim2.fromOffset(36, 17), Text = `{math.floor(e.w / total * 100 + 0.5)}%`, Font = Ui.Display, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8 })
			local who = Ui.label(paper, { Position = UDim2.fromOffset(50, y), Size = UDim2.new(1, -58, 0, 17), Text = if known and def then def.name else "???", Font = Ui.BodyBold, TextSize = 13, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 })
			Ui.fit(who, 13, 8)
		end
		local price = Regra.price(id, mult)
		local can = v.coins >= price
		Ui.button(paper, { text = `$ {Formula.short(price)}`, color = if can then C.Grass else C.InkSoft, size = UDim2.new(1, -16, 0, 40), position = UDim2.new(0, 8, 1, -50), textSize = 20, zindex = 9, sound = "None", onClick = function()
			if can then
				Net.event("Fair"):FireServer("ovo", i)
			else
				Audio.play("nao", { volume = 0.7 })
				Hud.toast(`Faltam {Formula.short(price - (if State.profile then State.profile.coins else 0))} moedas.`, C.Tomato)
			end
		end })
	end
end

function Quermesse.openEggs()
	cardsKey = ""
	renderEggs()
	Ui.openModal(eggPanel)
end

local porContar: Regra.Prize? = nil -- prêmio já mostrado, esperando o servidor dizer onde o ovo ficou
local moringaDeve = false -- a moringa já contou o prêmio; a entrega que vem é dela

------------------------------------------------------------------ tela 2: moringa
local potPanel: Ui.Panel
local potBody: Frame

function Quermesse.openPot(id: string)
	local def = Regra.pot(id)
	local v = State.profile
	if not def or not v then
		return
	end
	potPanel.title.Text = "MORINGA " .. def.name
	potBody:ClearAllChildren()
	local show: Frame = Ui.new("Frame", { Size = UDim2.new(0, 170, 1, 0), BackgroundColor3 = def.color:Lerp(C.White, 0.62), ZIndex = 7, Parent = potBody })
	Ui.corner(show, 10)
	local p = pots[id]
	if p then
		local m = Instance.new("Model")
		local clay = p.clay:Clone()
		clay.Size = p.size
		clay.Transparency = 0
		clay.CFrame = p.rel
		clay.Parent = m
		Ui.viewport(show, m, { ZIndex = 8, Size = UDim2.new(1, 0, 1, -40) }, false)
		m:Destroy()
	end
	Ui.label(show, { Position = UDim2.new(0, 8, 1, -44), Size = UDim2.new(1, -16, 0, 38), Text = def.line, Font = Ui.BodyBold, TextSize = 13, TextWrapped = true, ZIndex = 9 })
	local total = 0
	for _, o in def.odds do
		total += o.w
	end
	for i, o in def.odds do
		local row: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(184, (i - 1) * 54), Size = UDim2.new(1, -184, 0, 48), BackgroundColor3 = C.Paper, ZIndex = 7, Parent = potBody })
		Ui.corner(row, 8)
		local part = o.w / total
		local bar: Frame = Ui.new("Frame", { Size = UDim2.new(part, 0, 1, 0), BackgroundColor3 = def.color:Lerp(C.White, 0.5), ZIndex = 7, Parent = row })
		Ui.corner(bar, 8)
		local ic: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(6, 4), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, ZIndex = 8, Parent = row })
		prizeIcon(ic, o.prize, 9)
		local t = Ui.label(row, { Position = UDim2.fromOffset(54, 0), Size = UDim2.new(1, -120, 1, 0), Text = o.prize.text, Font = Ui.BodyBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
		Ui.fit(t, 16, 11)
		Ui.label(row, { Position = UDim2.new(1, -64, 0, 0), Size = UDim2.new(0, 56, 1, 0), Text = `{math.floor(part * 100 + 0.5)}%`, Font = Ui.Display, TextSize = 22, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 9 })
	end
	local n = fichaPill(potBody, { Position = UDim2.new(0, 184, 1, -42) })
	n.Text = tostring(v.fichas)
	local can = v.fichas >= def.cost
	Ui.button(potBody, { text = `QUEBRAR: {def.cost} fichas`, color = if can then C.Tomato else C.InkSoft, size = UDim2.new(1, -290, 0, 44), position = UDim2.new(0, 288, 1, -48), textSize = 20, zindex = 9, sound = "None", onClick = function()
		if can then
			ondeFicou = ""
			porContar = nil
			Net.event("Fair"):FireServer("moringa", id)
			Ui.closeModal(true)
		else
			Audio.play("nao", { volume = 0.7 })
			Hud.toast(`Faltam {def.cost - v.fichas} fichas. Missão cumprida dá ficha!`, C.Tomato)
		end
	end })
	Ui.openModal(potPanel)
end

------------------------------------------------------------------ ligar
local function buildPanels()
	eggPanel = Ui.panel("CARROÇA DO OVO", Vector2.new(620, 356), C.Tomato)
	clockText = Ui.label(eggPanel.body, { Position = UDim2.new(1, -250, 0, -32), Size = UDim2.fromOffset(210, 26), Text = "", Font = Ui.BodyBold, TextSize = 14, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8 })
	cards = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 7, Parent = eggPanel.body })

	potPanel = Ui.panel("MORINGA BANGUELA", Vector2.new(600, 290), Color3.fromRGB(158, 74, 46))
	potBody = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 7, Parent = potPanel.body })
end

-- um aviso só, e só quando já se sabe o lugar certo
local function conta(prize: Regra.Prize)
	if prize.kind == "egg" and ondeFicou == "" then
		porContar = prize
		return
	end
	Fx.banner(Ui.upper(prize.text), where(prize), C.Egg, 2.8)
end

function Quermesse.init()
	buildPanels()
	State.ProfileChanged:connect(function()
		if Ui.isOpen(eggPanel) then
			renderEggs()
		end
	end)
	Net.event("FairBack").OnClientEvent:Connect(function(kind, d)
		if typeof(d) ~= "table" then
			return
		end
		if (kind == "roda" or kind == "entrega") and Roleta.resposta(kind, d) then
			return
		end
		if d.ok ~= true then
			Audio.play("nao", { volume = 0.7 })
			Hud.toast(tostring(d.why or "Agora não dá."), C.Tomato)
		elseif kind == "ovo" then
			local o = Ovos.get(tostring(d.egg))
			Audio.play("gasta", { volume = 0.9 })
			Audio.play("ninho", { volume = 0.7 })
			Fx.banner(`{Ui.upper(if o then o.name else "Ovo")} É SEU!`, ONDE[tostring(d.onde)], C.Grass, 2.8)
			if d.onde == "mochila" then
				Hud.badge("bag", true)
			end
		elseif kind == "entrega" then
			ondeFicou = tostring(d.onde)
			if ondeFicou == "mochila" then
				Hud.badge("bag", true)
			end
			local pc = porContar
			if pc and pc.kind == "egg" then
				porContar = nil
				conta(pc)
			elseif not moringaDeve then
				-- giro que terminou com a pessoa fora (caiu a internet, saiu, ninho cheio): o prêmio guardado chegou agora
				local o = Ovos.get(tostring(d.egg))
				local nome = if o then o.name elseif d.kind == "coins" then `{Formula.short(tonumber(d.n) or 0)} moedas` elseif d.kind == "force" then `+{tostring(d.n)} de Força` else `{tostring(d.n)} ficha(s)`
				Fx.banner(Ui.upper(nome), if o then ONDE[ondeFicou] else "Prêmio da roda que estava guardado.", C.Egg, 2.8)
			end
			moringaDeve = false
		elseif kind == "moringa" then
			local def = Regra.pot(tostring(d.id))
			local prize: Regra.Prize? = nil
			if def then
				for _, x in def.odds do
					if x.prize.kind == d.kind and x.prize.n == d.n and x.prize.egg == d.egg then
						prize = x.prize
					end
				end
			end
			if prize then
				local got = prize
				moringaDeve = true
				task.delay(SHAKE + 0.45, function()
					celebrate(got)
					conta(got)
				end)
			end
		end
	end)
	Fx.on("ficha", function(d)
		Audio.play("ficha", { volume = 0.8 })
		Hud.toast(`+{tostring(d.amount)} ficha{if d.amount == 1 then "" else "s"} da quermesse: {tostring(d.why)}`, C.Turquoise)
	end)
	Fx.on("moringa", function(d)
		-- quem pagou quebra no soco
		local who = if typeof(d.userId) == "number" then Players:GetPlayerByUserId((d.userId :: any) :: number) else nil
		local char = who and who.Character
		if char then
			task.delay(SHAKE - 0.2, Animate.punch, char, true)
		end
		Quermesse.breakPot(tostring(d.id))
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local what = string.match(prompt.Name, "^Quermesse_(.+)$")
		if not what or Ui.anyModalOpen() then
			return
		end
		if what == "ovo" then
			Quermesse.openEggs()
		elseif string.sub(what, 1, 5) == "roda_" then
			Roleta.abre(string.sub(what, 6))
		else
			Quermesse.openPot(what)
		end
	end)
end

function Quermesse.step(now: number)
	for _, p in pots do
		stepPot(p, now)
	end
end

function Quermesse.start()
	local root = Workspace:WaitForChild("Quermesse", 90)
	if not root or not root:IsA("Model") then
		return
	end
	Quermesse.setup(root)
	local center = root:GetPivot().Position
	local tick_ = 0
	RunService.PreRender:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if cam and (cam.CFrame.Position - center).Magnitude < 170 then -- de longe ninguém vê
			Quermesse.step(os.clock())
		end
		tick_ += dt
		if tick_ > 1 then
			tick_ = 0
			if Ui.isOpen(eggPanel) then
				renderEggs()
			end
		end
	end)
end

return Quermesse

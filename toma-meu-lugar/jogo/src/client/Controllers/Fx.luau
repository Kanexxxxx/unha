--!strict
-- Todos os efeitos visuais e sonoros do quintal. O servidor só avisa "aconteceu X em tal lugar";
-- aqui vira espetáculo:
--   OVO VOANDO   a lata da Chocadeira dá coice e solta fumaça; o ovo gira num arco com rastro
--                da cor da raridade; no chão, um alvo encolhe mostrando onde vai cair
--   POUSO        poeira em anel, quique; ovo lendário/mítico acende um facho de luz no céu
--   SOCO         palavra de gibi (PÁ! TUM! CABRUM!) com estrela de impacto, onda de choque no chão,
--                estrelinhas, tremor de câmera em quem soca e em quem apanha, assobio de quem voa
--   CHOCAR       o ovo racha, cascas voam, confete, e para o dono: o cartão "NASCEU!" com o Treco
--   ROUBO        alarme no ninho; para a vítima, borda vermelha pulsando e faixa "LADRÃO!"
--   MOEDAS       moedinhas pulam do cofrinho e voam até o placar

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Poderes = require(ReplicatedStorage.Shared.Poderes)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Animate = require(script.Parent.Animate)
local Audio = require(script.Parent.Audio)
local Combat = require(script.Parent.Combat)
local Vida = require(script.Parent.Vida)
local Hud = require(script.Parent.Hud)
local Music = require(script.Parent.Music)
local State = require(script.Parent.State)

local C = Config.Colors
local localPlayer = Players.LocalPlayer

local Fx = {}
-- In server-side tests there is no LocalPlayer; tests may set this id instead.
Fx.testUserId = 0

local function myId(): number
	return if localPlayer then localPlayer.UserId else Fx.testUserId
end

local folder: Folder
local overlay: Ui.Screen
local rng = Random.new()

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"

local function rarityColor(r: unknown): Color3
	local c = if typeof(r) == "string" then (Config.RarityColor :: any)[r] else nil
	return if typeof(c) == "Color3" then c else C.Cream
end

local function rarityRank(r: unknown): number
	return if typeof(r) == "string" then (Config.RarityOrder[r] or 1) else 1
end

local function charOf(userId: unknown): Model?
	if typeof(userId) ~= "number" then
		return nil
	end
	local p = Players:GetPlayerByUserId(userId)
	return if p then p.Character else nil
end

local function rootOf(model: Model?): BasePart?
	local r = model and model:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end

local function near(pos: Vector3, radius: number): number
	local cam = Workspace.CurrentCamera
	if not cam then
		return 0
	end
	local d = (cam.Focus.Position - pos).Magnitude
	return math.clamp(1 - d / radius, 0, 1)
end

------------------------------------------------------------------ peças de efeito
local function fxPart(size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.Neon
	if shape then
		p.Shape = shape
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = folder
	return p
end

local function tween(inst: Instance, t: number, goal: { [string]: any }, style: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local tw = TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	tw:Play()
	return tw
end

-- Anel achatado que cresce no chão (onda de choque, poeira, pouso)
local function ring(at: Vector3, color: Color3, from: number, to: number, life: number, thickness: number?, material: Enum.Material?)
	local p = fxPart(Vector3.new(thickness or 0.25, from, from), CFrame.new(at) * CFrame.Angles(0, 0, math.rad(90)), color, material, Enum.PartType.Cylinder)
	p.Transparency = 0.15
	tween(p, life, { Size = Vector3.new(thickness or 0.25, to, to), Transparency = 1 })
	Debris:AddItem(p, life + 0.05)
end

-- Bola que incha e some (clarão)
local function flash(at: Vector3, color: Color3, from: number, to: number, life: number)
	local p = fxPart(Vector3.one * from, CFrame.new(at), color, Enum.Material.Neon, Enum.PartType.Ball)
	p.Transparency = 0.1
	tween(p, life, { Size = Vector3.one * to, Transparency = 1 })
	Debris:AddItem(p, life + 0.05)
end

-- Emissor de partículas descartável
local function burst(at: Vector3, opts: {
	texture: string?,
	color: Color3?,
	color2: Color3?,
	count: number,
	speed: NumberRange,
	size: NumberSequence,
	life: NumberRange,
	spread: number?,
	accel: Vector3?,
	drag: number?,
	light: number?,
	rot: NumberRange?,
	dir: Enum.NormalId?,
	transparency: NumberSequence?,
})
	local holder = fxPart(Vector3.one * 0.2, CFrame.new(at), C.White)
	holder.Transparency = 1
	local att = Instance.new("Attachment")
	att.Parent = holder
	local e = Instance.new("ParticleEmitter")
	e.Texture = opts.texture or SPARK
	e.Color = ColorSequence.new(opts.color or C.White, opts.color2 or opts.color or C.White)
	e.Size = opts.size
	e.Speed = opts.speed
	e.Lifetime = opts.life
	e.SpreadAngle = Vector2.new(opts.spread or 180, opts.spread or 180)
	e.Acceleration = opts.accel or Vector3.zero
	e.Drag = opts.drag or 0
	e.LightEmission = opts.light or 0.4
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = opts.rot or NumberRange.new(-90, 90)
	e.EmissionDirection = opts.dir or Enum.NormalId.Top
	e.Transparency = opts.transparency or NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.2), NumberSequenceKeypoint.new(1, 1) })
	e.Enabled = false
	e.Parent = att
	e:Emit(opts.count)
	Debris:AddItem(holder, opts.life.Max + 0.2)
end

local function dust(at: Vector3, count: number, color: Color3?)
	burst(at, {
		texture = SMOKE,
		color = color or Color3.fromRGB(240, 226, 196),
		count = count,
		speed = NumberRange.new(6, 14),
		size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 4) }),
		life = NumberRange.new(0.5, 0.9),
		spread = 80,
		accel = Vector3.new(0, 4, 0),
		drag = 4,
		light = 0,
		dir = Enum.NormalId.Top,
		transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) }),
	})
end

local function sparkles(at: Vector3, color: Color3, count: number)
	burst(at, {
		color = color,
		color2 = C.White,
		count = count,
		speed = NumberRange.new(10, 26),
		size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2), NumberSequenceKeypoint.new(1, 0) }),
		life = NumberRange.new(0.4, 0.8),
		accel = Vector3.new(0, -30, 0),
		drag = 2,
		light = 0.8,
	})
end

-- Pedacinhos de verdade que pulam e quicam (confete, casca, moeda)
local function chunks(at: Vector3, count: number, colors: { Color3 }, size: Vector3, speed: number, life: number, shape: Enum.PartType?)
	for _ = 1, count do
		local p = Instance.new("Part")
		p.Size = size * rng:NextNumber(0.7, 1.3)
		p.Shape = shape or Enum.PartType.Block
		p.Color = colors[rng:NextInteger(1, #colors)]
		p.Material = Enum.Material.SmoothPlastic
		p.CanCollide = true
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Massless = true
		p.CFrame = CFrame.new(at) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), rng:NextNumber(0, 6))
		p.CollisionGroup = "Default"
		p.Parent = folder
		local dir = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(0.9, 1.8), rng:NextNumber(-1, 1)).Unit
		p.AssemblyLinearVelocity = dir * speed * rng:NextNumber(0.6, 1.1)
		p.AssemblyAngularVelocity = Vector3.new(rng:NextNumber(-20, 20), rng:NextNumber(-20, 20), rng:NextNumber(-20, 20))
		task.delay(life * 0.75, function()
			if p.Parent then
				tween(p, life * 0.25, { Size = Vector3.zero })
			end
		end)
		Debris:AddItem(p, life)
	end
end

local CONFETTI = { C.Tomato, C.Egg, C.Turquoise, C.Sky, C.Pink, C.Grass, C.Lilac }

------------------------------------------------------------------ palavra de gibi
-- Tamanho em pixels, nunca em studs: de perto a placa antiga virava um outdoor na frente do boneco.
-- No máximo três ao mesmo tempo, e a mesma palavra não se repete em cima da outra.
local COMIC_MAX = 3
local comics: { Instance } = {}
local comicAt: { [string]: number } = {}
function Fx.comic(at: Vector3, word: string, color: Color3, scale: number?, life: number?)
	local s = math.clamp(scale or 1, 0.7, 1.35)
	local now = os.clock()
	if near(at, 85) <= 0 or now - (comicAt[word] or -9) < 0.35 then
		return
	end
	comicAt[word] = now
	for i = #comics, 1, -1 do
		if not comics[i].Parent then
			table.remove(comics, i)
		end
	end
	if #comics >= COMIC_MAX then
		(table.remove(comics, 1) :: Instance):Destroy()
	end
	local holder = fxPart(Vector3.one * 0.1, CFrame.new(at), C.White)
	holder.Transparency = 1
	table.insert(comics, holder)
	local high = 30 * s
	local wide = math.clamp(22 + (utf8.len(word) or #word) * 12.5, 48, 128) * s
	local bb: BillboardGui = Ui.new("BillboardGui", {
		Size = UDim2.fromOffset(wide + 14, high + 14),
		StudsOffsetWorldSpace = Vector3.new(0, 0.8, 0),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 90,
		Adornee = holder,
		Parent = holder,
	})
	-- uma plaquinha de esmalte que "bate" no ar: chapa da cor do golpe, letra condensada creme
	local box: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(wide, high), BackgroundTransparency = 1, Rotation = rng:NextNumber(-7, 7), Parent = bb })
	local plate = Ui.sticker(box, { size = UDim2.fromScale(1, 1), color = color, radius = 7, shadow = 3, zindex = 2 })
	Ui.label(plate, {
		Size = UDim2.new(1, -12, 0.8, 0),
		Position = UDim2.new(0, 6, 0.1, 0),
		Text = word,
		Font = Ui.Comic,
		TextScaled = true,
		TextColor3 = if Ui.luminance(color) > 0.62 then C.Ink else C.Cream,
		ZIndex = 5,
	})
	-- entra grande e torto, assenta, sobe e some
	local sc: UIScale = Ui.new("UIScale", { Scale = 0.2, Parent = box })
	Ui.tween(sc, TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.12 })
	task.delay(0.16, function()
		Ui.tween(sc, TweenInfo.new(0.12), { Scale = 1 })
	end)
	local l = life or 0.8
	task.delay(l * 0.6, function()
		tween(bb, l * 0.4, { StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0) })
		Ui.tween(sc, TweenInfo.new(l * 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0 })
	end)
	Debris:AddItem(holder, l + 0.1)
end

-- Número que pula de um ponto do mundo e sobe (moedas, Força)
local function floatNumber(at: Vector3, text: string, color: Color3, size: number?, rise: number?)
	local holder = fxPart(Vector3.one * 0.1, CFrame.new(at + Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1))), C.White)
	holder.Transparency = 1
	local s = size or 1
	local bb: BillboardGui = Ui.new("BillboardGui", {
		Size = UDim2.fromOffset(92 * s, 30 * s),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 90,
		Adornee = holder,
		Parent = holder,
	})
	local l = Ui.label(bb, { Size = UDim2.fromScale(1, 1), Text = text, Font = Ui.Display, TextScaled = true, TextColor3 = color, Rotation = rng:NextNumber(-8, 8) })
	Ui.textStroke(l, C.Ink, 3)
	local sc: UIScale = Ui.new("UIScale", { Scale = 0.3, Parent = l })
	Ui.tween(sc, Ui.BOUNCY, { Scale = 1 })
	tween(bb, 1.1, { StudsOffsetWorldSpace = Vector3.new(0, rise or 4, 0) }, Enum.EasingStyle.Quart)
	task.delay(0.7, function()
		Ui.tween(l, TweenInfo.new(0.35), { TextTransparency = 1 })
		local st = l:FindFirstChildOfClass("UIStroke")
		if st then
			Ui.tween(st, TweenInfo.new(0.35), { Transparency = 1 })
		end
	end)
	Debris:AddItem(holder, 1.15)
end

------------------------------------------------------------------ moedas voando até o placar
local function screenPoint(at: Vector3): Vector2?
	local cam = Workspace.CurrentCamera
	if not cam then
		return nil
	end
	local p, on = cam:WorldToViewportPoint(at)
	if not on then
		return nil
	end
	return Vector2.new(p.X, p.Y)
end

local coinStep = 0
local function coinsToCounter(fromScreen: Vector2, count: number)
	local layer = overlay.root
	local target = Hud.counterCenter("coins")
	if not target then
		return
	end
	local s = overlay.scale()
	local origin = overlay.gui.AbsolutePosition
	local from = (fromScreen - origin) / s
	local to = (target - origin) / s
	for i = 1, count do
		task.delay(i * 0.045, function()
			local c = Ui.coin(layer, 22, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(from.X, from.Y), ZIndex = 60 })
			local mid = from:Lerp(to, 0.45) + Vector2.new(rng:NextNumber(-90, 90), rng:NextNumber(-140, -40))
			local t0 = os.clock()
			local dur = 0.55 + rng:NextNumber(0, 0.2)
			local conn: RBXScriptConnection
			conn = Ui.renderStep():Connect(function()
				local u = math.min(1, (os.clock() - t0) / dur)
				local e = u * u * (3 - 2 * u)
				local a = from:Lerp(mid, e)
				local b = mid:Lerp(to, e)
				local p = a:Lerp(b, e)
				c.Position = UDim2.fromOffset(p.X, p.Y)
				c.Rotation = u * 360
				if u >= 1 then
					conn:Disconnect()
					c:Destroy()
					if i % 2 == 1 then -- cada moeda sobe um degrau da escala
						coinStep = coinStep % 10 + 1
						Audio.play(`moeda{coinStep}`, { volume = 0.6, vary = 0 })
					end
				end
			end)
		end)
	end
end

------------------------------------------------------------------ peças que outros controladores usam
-- as formas próprias (coração, nota, folha…) saltando de um ponto
function Fx.shapes(at: Vector3, forma: string, color: Color3, count: number, color2: Color3?)
	burst(at, {
		texture = Formas.get(forma),
		color = color,
		color2 = color2 or color,
		count = count,
		speed = NumberRange.new(5, 11),
		size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(0.25, 1.2), NumberSequenceKeypoint.new(1, 0.5) }),
		life = NumberRange.new(0.8, 1.5),
		spread = 60,
		drag = 2,
		accel = Vector3.new(0, 4, 0),
		light = 0.3,
		rot = NumberRange.new(-70, 70),
	})
end
function Fx.puff(at: Vector3, count: number)
	dust(at, count)
	ring(at + Vector3.new(0, 0.2, 0), Color3.fromRGB(240, 226, 196), 2, 14, 0.45, 0.3, Enum.Material.SmoothPlastic)
end
function Fx.splash(at: Vector3, k: number)
	if near(at, 110) <= 0 then
		return
	end
	Fx.shapes(at, "gota", Color3.fromRGB(150, 220, 255), math.floor(10 * k), Color3.new(1, 1, 1))
	ring(at + Vector3.new(0, 0.1, 0), Color3.fromRGB(210, 240, 255), 1, 9, 0.5, 0.15)
end
function Fx.boom(at: Vector3, color: Color3)
	local k = near(at, 90)
	flash(at, color, 2, 8, 0.2)
	ring(at - Vector3.new(0, 1.4, 0), color, 2, 16, 0.4, 0.3)
	dust(at, 8)
	Fx.shapes(at, "chama", color, 6, Color3.fromRGB(255, 220, 110))
	Audio.at("bate_borracha", at, { volume = 0.9 }, 130)
	if k > 0 then
		Shake.add(0.16 * k)
	end
end

------------------------------------------------------------------ cartão "NASCEU!"
local revealBusy = false
local revealQueue: { { id: string, rarity: string, first: boolean } } = {}

local RARITY_NAME: { [string]: string } = { comum = "COMUM", raro = "RARO", epico = "ÉPICO", lendario = "LENDÁRIO", mitico = "MÍTICO" }

local function powerText(id: string): string?
	local t = Poderes.get(id)
	return if t and t.poder then t.poder.text else nil
end

local function showReveal(id: string, rarity: string, first: boolean)
	local def = Trecos.get(id)
	if not def then
		return
	end
	revealBusy = true
	local root = overlay.root
	local color = rarityColor(rarity)
	local holder: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromOffset(300, 330), BackgroundTransparency = 1, ZIndex = 70, Parent = root })
	-- raios girando atrás do cartão
	local rays: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(520, 520), BackgroundTransparency = 1, ZIndex = 70, Parent = holder })
	for i = 0, 11 do
		local ray: Frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 0, 0, 34),
			Rotation = i * 15,
			BackgroundColor3 = color,
			BackgroundTransparency = if i % 2 == 0 then 0.2 else 0.5,
			BorderSizePixel = 0,
			ZIndex = 70,
			Parent = rays,
		})
		Ui.gradient(ray, Color3.new(1, 1, 1), Color3.new(1, 1, 1), 0).Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.1, 0.15),
			NumberSequenceKeypoint.new(0.3, 0.5),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(0.7, 0.5),
			NumberSequenceKeypoint.new(0.9, 0.15),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
	local spin = Ui.renderStep():Connect(function(dt)
		rays.Rotation += dt * 25
	end)
	local card = Ui.sticker(holder, { size = UDim2.fromOffset(260, 300), position = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5), rotation = -3, color = C.Paper, radius = 18, shadow = 8, zindex = 72 })
	Ui.notebook(card, 24)
	Ui.tape(card, UDim2.new(0.5, 0, 0, -4), 3, color)
	local title = Ui.label(card, { Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 44), Text = "NASCEU!", Font = Ui.Comic, TextSize = 46, TextColor3 = color, ZIndex = 76 })
	Ui.textStroke(title, C.Ink, 3.5)
	local frame: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(30, 54), Size = UDim2.new(1, -60, 0, 150), BackgroundColor3 = C.Cream, ZIndex = 74, Parent = card })
	Ui.corner(frame, 14)
	Ui.stroke(frame, C.Ink, 1.5, 0.3)
	Ui.gradient(frame, Color3.new(1, 1, 1), color:Lerp(C.Cream, 0.4), 90)
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local molde = moldes and moldes:FindFirstChild(id)
	local vp = Ui.viewport(frame, if molde and molde:IsA("Model") then molde else nil, { ZIndex = 75 }, true)
	vp.ZIndex = 75
	local name = Ui.label(card, { Position = UDim2.fromOffset(12, 208), Size = UDim2.new(1, -24, 0, 30), Text = def.name, Font = Ui.Display, TextSize = 24, ZIndex = 76 })
	Ui.fit(name, 24, 14)
	local tag = Ui.sticker(card, { size = UDim2.fromOffset(110, 28), position = UDim2.new(0, 20, 0, 242), color = color, radius = 14, shadow = 3, stroke = 2, rotation = -4, zindex = 76 })
	local tagText = Ui.label(tag, { Size = UDim2.fromScale(1, 1), Text = RARITY_NAME[rarity] or rarity, Font = Ui.Display, TextSize = 16, TextColor3 = C.White, ZIndex = 78 })
	Ui.textStroke(tagText, C.Ink, 2)
	local inc = Ui.label(card, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 242), Size = UDim2.fromOffset(110, 28), Text = `+{Formula.short(def.income)}/s`, Font = Ui.Display, TextSize = 22, TextColor3 = C.GrassDeep, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 76 })
	Ui.textStroke(inc, C.Cream, 1.5)
	local blurb = Ui.label(card, { Position = UDim2.fromOffset(16, 272), Size = UDim2.new(1, -32, 0, 20), Text = powerText(id) or def.blurb, Font = Ui.Hand, TextSize = 14, TextColor3 = C.InkSoft, ZIndex = 76 })
	Ui.fit(blurb, 14, 9)
	if first then
		local stamp = Ui.sticker(card, { size = UDim2.fromOffset(120, 40), position = UDim2.new(1, -14, 0, 196), anchor = Vector2.new(0.5, 0.5), color = C.Tomato, rotation = 14, radius = 8, shadow = 4, zindex = 80 })
		local st = Ui.label(stamp, { Size = UDim2.fromScale(1, 1), Text = "NOVO NO ÁLBUM!", Font = Ui.Display, TextSize = 14, TextColor3 = C.White, ZIndex = 82 })
		Ui.fit(st, 14, 9)
		Ui.textStroke(st, C.Ink, 2)
		local ss = Ui.scaleOf(stamp.Parent :: Frame)
		ss.Scale = 3
		task.delay(0.5, function()
			Ui.tween(ss, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
			Audio.play("carta", { volume = 0.8 })
		end)
	end
	-- entrada: vem de baixo girando
	local sc = Ui.scaleOf(holder)
	sc.Scale = 0.2
	holder.Rotation = 25
	holder.Position = UDim2.fromScale(0.5, 0.9)
	Ui.tween(sc, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	Ui.tween(holder, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = 0, Position = UDim2.fromScale(0.5, 0.48) })
	local stay = 2.6 + rarityRank(rarity) * 0.35
	task.delay(stay, function()
		local t = Ui.tween(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0 })
		Ui.tween(holder, TweenInfo.new(0.25), { Rotation = -20 })
		t.Completed:Wait()
		spin:Disconnect()
		holder:Destroy()
		revealBusy = false
		local nextOne = table.remove(revealQueue, 1)
		if nextOne then
			showReveal(nextOne.id, nextOne.rarity, nextOne.first)
		end
	end)
end

local function reveal(id: string, rarity: string, first: boolean)
	if revealBusy then
		table.insert(revealQueue, { id = id, rarity = rarity, first = first })
		return
	end
	showReveal(id, rarity, first)
end

Fx.reveal = reveal

------------------------------------------------------------------ faixa do alto
-- Uma tira fina presa no alto da tela, uma de cada vez: quem chega depois espera a vez.
type Faixa = { text: string, sub: string?, color: Color3, secs: number }
local faixas: { Faixa } = {}
local faixaOn: string? = nil
local function nextBanner()
	local f = table.remove(faixas, 1)
	if not f then
		faixaOn = nil
		Hud.bannerRoom(false)
		return
	end
	Hud.bannerRoom(true)
	faixaOn = f.text
	local up = UDim2.new(0.5, 0, 0, -70)
	local down = UDim2.new(0.5, 0, 0, 54)
	local holder: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = up, Size = UDim2.fromOffset(300, if f.sub then 46 else 32), BackgroundTransparency = 1, ZIndex = 65, Parent = overlay.root })
	local paper = Ui.sticker(holder, { size = UDim2.fromScale(1, 1), color = f.color, rotation = -1, radius = 9, shadow = 4, zindex = 65 })
	local t = Ui.label(paper, { Position = UDim2.fromOffset(10, 2), Size = UDim2.new(1, -20, 0, 26), Text = f.text, Font = Ui.Comic, TextSize = 23, TextColor3 = C.White, ZIndex = 68 })
	Ui.fit(t, 23, 13)
	Ui.textStroke(t, C.Ink, 2)
	if f.sub then
		local s = Ui.label(paper, { Position = UDim2.fromOffset(10, 27), Size = UDim2.new(1, -20, 0, 15), Text = f.sub, Font = Ui.Display, TextSize = 13, TextColor3 = if Ui.luminance(f.color) > 0.5 then C.Ink else C.Cream, ZIndex = 68 })
		Ui.fit(s, 13, 9)
	end
	Ui.tween(holder, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = down })
	task.delay(if #faixas > 0 then math.min(f.secs, 1.6) else f.secs, function()
		local tw = Ui.tween(holder, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = up })
		tw.Completed:Wait()
		holder:Destroy()
		nextBanner()
	end)
end
function Fx.banner(text: string, sub: string?, color: Color3, seconds: number?)
	if faixaOn == text then
		return
	end
	for _, f in faixas do
		if f.text == text then
			return
		end
	end
	table.insert(faixas, { text = text, sub = sub, color = color, secs = seconds or 2.2 })
	if #faixas > 3 then
		table.remove(faixas, 1)
	end
	if not faixaOn then
		nextBanner()
	end
end

------------------------------------------------------------------ borda vermelha (alarme)
local vignette: Frame
local alarmUntil = 0

local function buildVignette()
	vignette = Ui.new("Frame", { Name = "Alarme", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 1, Parent = overlay.root })
	type Edge = { pos: UDim2, size: UDim2, rot: number }
	local edges: { Edge } = {
		{ pos = UDim2.fromScale(0, 0), size = UDim2.new(1, 0, 0, 70), rot = 90 },
		{ pos = UDim2.new(0, 0, 1, -70), size = UDim2.new(1, 0, 0, 70), rot = -90 },
		{ pos = UDim2.fromScale(0, 0), size = UDim2.new(0, 90, 1, 0), rot = 0 },
		{ pos = UDim2.new(1, -90, 0, 0), size = UDim2.new(0, 90, 1, 0), rot = 180 },
	}
	for _, spec in edges do
		local f: Frame = Ui.new("Frame", { Position = spec.pos, Size = spec.size, BackgroundColor3 = C.Tomato, BorderSizePixel = 0, ZIndex = 1, Parent = vignette })
		local g = Ui.gradient(f, C.Tomato, C.Tomato, spec.rot)
		g.Transparency = NumberSequence.new(0.1, 1)
	end
end

------------------------------------------------------------------ ovo voando
local function eggModel(id: string): Model?
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local m = moldes and moldes:FindFirstChild("Ovo_" .. id)
	if not m or not m:IsA("Model") then
		return nil
	end
	local c = m:Clone()
	for _, d in c:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
	c.Parent = folder
	return c
end

local function recoil()
	local q = Workspace:FindFirstChild("Quintal")
	local choc = q and q:FindFirstChild("Chocadeira")
	local turret = choc and choc:FindFirstChild("Turret", true)
	if not turret or not turret:IsA("Model") then
		return
	end
	local base = turret:GetPivot()
	local t0 = os.clock()
	local conn: RBXScriptConnection
	conn = Ui.renderStep():Connect(function()
		local u = (os.clock() - t0) / 0.35
		if u >= 1 then
			conn:Disconnect()
			turret:PivotTo(base)
			return
		end
		local k = if u < 0.15 then u / 0.15 else 1 - (u - 0.15) / 0.85
		turret:PivotTo(base * CFrame.new(0, -0.3 * k, 1.6 * k) * CFrame.Angles(math.rad(-6) * k, 0, 0))
	end)
end

local function onLaunch(d: { [string]: any })
	if typeof(d.from) ~= "Vector3" or typeof(d.to) ~= "Vector3" or typeof(d.t) ~= "number" or typeof(d.rarity) ~= "string" then
		return
	end
	local from: Vector3, to: Vector3, t: number, rarity: string = d.from, d.to, d.t, d.rarity
	local color = rarityColor(rarity)
	recoil()
	flash(from, C.Egg, 2, 7, 0.25)
	burst(from, {
		texture = SMOKE,
		color = Color3.fromRGB(255, 250, 240),
		count = 14,
		speed = NumberRange.new(4, 12),
		size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2), NumberSequenceKeypoint.new(1, 5) }),
		life = NumberRange.new(0.6, 1.1),
		spread = 50,
		drag = 3,
		accel = Vector3.new(0, 5, 0),
		light = 0,
		transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }),
	})
	Audio.at("canhao", from, { volume = 1 }, 260)
	-- alvo no chão encolhendo até o pouso
	local target = fxPart(Vector3.new(0.12, 12, 12), CFrame.new(to + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90)), color, Enum.Material.Neon, Enum.PartType.Cylinder)
	target.Transparency = 0.55
	local inner = fxPart(Vector3.new(0.13, 3, 3), target.CFrame, C.White, Enum.Material.Neon, Enum.PartType.Cylinder)
	inner.Transparency = 0.3
	tween(target, t, { Size = Vector3.new(0.12, 3.2, 3.2), Transparency = 0.2 }, Enum.EasingStyle.Linear)
	Debris:AddItem(target, t + 0.05)
	Debris:AddItem(inner, t + 0.05)

	local egg = eggModel(if typeof(d.egg) == "string" then d.egg else rarity)
	if not egg then
		return
	end
	-- rastro
	local trailHost = fxPart(Vector3.one * 0.2, CFrame.new(from), color)
	trailHost.Transparency = 1
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0.9, 0)
	a0.Parent = trailHost
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -0.9, 0)
	a1.Parent = trailHost
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(color, C.White)
	trail.Transparency = NumberSequence.new(0.1, 1)
	trail.Lifetime = 0.35
	trail.LightEmission = 0.7
	trail.FaceCamera = true
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Parent = trailHost
	local whistle = Audio.on("cai", trailHost, { volume = 0.5, pitch = math.clamp(0.55 / t, 0.4, 1.2), stopAfter = t })
	local apex = math.max(from.Y, to.Y) + 18 + (to - from).Magnitude * 0.18
	local t0 = os.clock()
	local spinAxis = Vector3.new(rng:NextNumber(-1, 1), 0.3, rng:NextNumber(-1, 1)).Unit
	local conn: RBXScriptConnection
	conn = Ui.renderStep():Connect(function()
		local u = math.min(1, (os.clock() - t0) / t)
		local flat = from:Lerp(to, u)
		-- parábola que passa por from (u=0), apex (u≈0.5) e to (u=1)
		local y = (1 - u) * (1 - u) * from.Y + 2 * (1 - u) * u * (2 * apex - (from.Y + to.Y) / 2) + u * u * to.Y
		local pos = Vector3.new(flat.X, y, flat.Z)
		egg:PivotTo(CFrame.new(pos) * CFrame.fromAxisAngle(spinAxis, u * 14))
		trailHost.CFrame = CFrame.new(pos)
		if u >= 1 then
			conn:Disconnect()
			egg:Destroy()
			task.delay(0.3, function()
				trailHost:Destroy()
			end)
			if whistle then
				whistle:Stop()
			end
		end
	end)
end

local function onLand(d: { [string]: any })
	local at, rarity = d.at, d.rarity
	if typeof(at) ~= "Vector3" then
		return
	end
	local color = rarityColor(rarity)
	ring(at + Vector3.new(0, 0.2, 0), Color3.fromRGB(240, 226, 196), 2, 13, 0.45, 0.3, Enum.Material.SmoothPlastic)
	dust(at, 10)
	Audio.at("larga", at, { volume = 1, pitch = 0.75 })
	local k = near(at, 60)
	if k > 0 then
		Shake.add(0.12 * k)
	end
	local rank = rarityRank(rarity)
	if rank >= 3 then
		-- fio de luz até o céu, fino: mostra onde caiu sem tomar a tela. Quem está longe vê no mapinha
		local w = if rank >= 4 then 0.9 else 0.5
		local beam = fxPart(Vector3.new(160, w, w), CFrame.new(at + Vector3.new(0, 80, 0)) * CFrame.Angles(0, 0, math.rad(90)), color, Enum.Material.Neon, Enum.PartType.Cylinder)
		beam.Transparency = 0.5
		local life = if rank >= 4 then 6 else 3.5
		task.delay(life - 1, function()
			if beam.Parent then
				tween(beam, 1, { Transparency = 1, Size = Vector3.new(160, 0.05, 0.05) })
			end
		end)
		Debris:AddItem(beam, life)
		sparkles(at + Vector3.new(0, 1.4, 0), color, 14)
		Audio.at("estrela", at, { volume = 0.8 }, 220)
	end
end

------------------------------------------------------------------ soco
local WORDS = { "PÁ!", "TUM!", "POF!", "PLAU!", "BUF!", "TÓIM!" }
local GLOVE_WORD: { [string]: string } = { panela = "PLÉM!", trovao = "CABRUM!", feira = "BLING!" }

local function trailOn(model: Model, color: Color3, seconds: number)
	local root = rootOf(model)
	if not root then
		return
	end
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 1.4, 0)
	a0.Parent = root
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -1.4, 0)
	a1.Parent = root
	local trail = Instance.new("Trail")
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(C.White, color)
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.Lifetime = 0.4
	trail.LightEmission = 0.5
	trail.FaceCamera = true
	trail.Parent = root
	Debris:AddItem(a0, seconds)
	Debris:AddItem(a1, seconds)
	Debris:AddItem(trail, seconds)
end

local function onPunch(d: { [string]: any })
	local at = d.at
	if typeof(at) ~= "Vector3" then
		return
	end
	local mine = d.userId == myId()
	local attacker = charOf(d.userId)
	if attacker and not mine then
		Animate.punch(attacker, d.cruzado == true)
	end
	local cruzado = d.cruzado == true
	local glove = if typeof(d.glove) == "string" then d.glove else ""
	local word = GLOVE_WORD[glove] or WORDS[rng:NextInteger(1, #WORDS)]
	if cruzado then
		word = "CRUZADO!"
	end
	local speed = if typeof(d.speed) == "number" then d.speed else 40
	local strength = math.clamp(speed / Config.Punch.MaxLaunch, 0.2, 1.2)
	local hitPos = at + Vector3.new(0, 1, 0)
	local color = if cruzado then C.Gold elseif glove == "trovao" then C.Sky else C.Tomato
	Fx.comic(hitPos + Vector3.new(0, 1.5, 0), word, color, if cruzado then 1.35 else 0.9 + strength * 0.4)
	flash(hitPos, C.White, 0.7, 3 + strength * 3, 0.14)
	ring(Vector3.new(at.X, at.Y - 1.8, at.Z), C.Cream, 1.4, 7 + strength * 10, 0.4, 0.2)
	sparkles(hitPos, if cruzado then C.Gold else C.Egg, if cruzado then 26 else 12)
	Audio.at(if cruzado or strength > 0.6 then "socoforte" else "soco", at, { volume = 1, pitch = 1.12 - strength * 0.2, vary = 0.07 })
	if d.kind == "bag" then
		Audio.at("bate_borracha", at, { volume = 0.8, vary = 0.08 })
		Audio.at("forca", at, { volume = 0.6 })
		floatNumber(at + Vector3.new(0, 2, 0), if cruzado then "+2 Força" else "+1 Força", C.Tomato, 0.8)
	end
	if mine then
		Combat.confirmedHit(cruzado)
		Shake.add(if cruzado then 0.45 else 0.18 + strength * 0.15)
		Shake.kick(if cruzado then 7 else 3)
	end
	-- quem voa: rastro e assobio
	local victimModel: Model? = nil
	if typeof(d.victim) == "number" and d.victim ~= 0 then
		victimModel = charOf(d.victim)
	end
	if victimModel then
		trailOn(victimModel, color, 1.6)
		if d.victim ~= myId() then
			local vr = rootOf(victimModel)
			if vr then
				Audio.on("cai", vr, { volume = 0.8, pitch = 0.6 })
			end
		end
	elseif d.kind == "gamba" then
		Audio.at("gamba_ai", at, { volume = 1 })
	elseif d.kind == "espantalho" then
		Audio.at("bate_palha", at, { volume = 1 })
	end
	if cruzado then
		Music.excite(10)
	end
end

------------------------------------------------------------------ chocar
-- a casca abre ao meio: a tampa voa girando, a metade de baixo tomba, os cacos espalham
local function shellBurst(at: Vector3, color: Color3)
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	if not moldes then
		return
	end
	local function piece(key: string, vel: Vector3, life: number, jitter: number)
		local src = moldes:FindFirstChild(key)
		if not src or not src:IsA("BasePart") then
			return
		end
		local p = src:Clone()
		local c = src:GetAttribute("Center")
		p.Anchored = false
		p.CanCollide = true
		p.CanQuery = false
		p.CanTouch = false
		p.CollisionGroup = "Default"
		p.Color = color:Lerp(C.Cream, 0.45)
		if p:IsA("MeshPart") then
			p.TextureID = ""
		end
		p.Material = Enum.Material.SmoothPlastic
		p.CFrame = CFrame.new(at + (if typeof(c) == "Vector3" then c else Vector3.new(0, 1.6, 0)) + Vector3.new(rng:NextNumber(-jitter, jitter), rng:NextNumber(0, jitter), rng:NextNumber(-jitter, jitter))) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
		p.Parent = folder
		p.AssemblyLinearVelocity = vel
		p.AssemblyAngularVelocity = Vector3.new(rng:NextNumber(-12, 12), rng:NextNumber(-6, 6), rng:NextNumber(-12, 12))
		task.delay(life - 0.35, function()
			if p.Parent then
				tween(p, 0.35, { Size = p.Size * 0.05, Transparency = 0.6 })
			end
		end)
		Debris:AddItem(p, life)
	end
	piece("casca_topo", Vector3.new(rng:NextNumber(-9, 9), 46, rng:NextNumber(-9, 9)), 2.2, 0)
	piece("casca_base", Vector3.new(rng:NextNumber(-3, 3), 7, rng:NextNumber(-3, 3)), 2.4, 0)
	for _ = 1, 7 do
		piece("casca_caco", Vector3.new(rng:NextNumber(-20, 20), rng:NextNumber(18, 36), rng:NextNumber(-20, 20)), 1.7, 0.8)
	end
end

local function onHatch(d: { [string]: any })
	local at = d.at
	if typeof(at) ~= "Vector3" then
		return
	end
	local rarity = if typeof(d.rarity) == "string" then d.rarity else "comum"
	local color = rarityColor(rarity)
	local rank = rarityRank(rarity)
	Audio.at("trinca3", at, { volume = 1, pitch = 0.85 })
	task.delay(0.08, function()
		-- cada raridade nasce com a sua música; quanto mais rara, mais longe se ouve
		Audio.at(if Audio.has("nasce_" .. rarity) then "nasce_" .. rarity else "nasce_comum", at, { volume = 0.9, vary = 0 }, 90 + rank * 50)
	end)
	if typeof(d.id) == "string" then
		local id = d.id
		task.delay(0.55, function()
			Audio.voice(id, 2, at, 0.9) -- a primeira coisa que ele faz na vida é dar a voz
		end)
	end
	flash(at + Vector3.new(0, 2, 0), color, 2, 9, 0.35)
	ring(at + Vector3.new(0, 0.3, 0), color, 2, 12, 0.5, 0.3)
	shellBurst(at, color)
	for i = 1, rank do -- cada raridade acima solta mais uma onda
		task.delay(i * 0.09, ring, at + Vector3.new(0, 0.3 + i * 0.5, 0), color, 2 + i, 12 + i * 5, 0.5, 0.25)
	end
	local traje = if typeof(d.id) == "string" then Poderes.get(d.id) else nil
	if traje then
		task.delay(0.45, Fx.shapes, at + Vector3.new(0, 3, 0), traje.forma, traje.cor, 8 + rank * 3, traje.cor2)
	end
	chunks(at + Vector3.new(0, 3, 0), 10 + rank * 6, CONFETTI, Vector3.new(0.35, 0.05, 0.25), 26, 2.2)
	sparkles(at + Vector3.new(0, 2.5, 0), color, 10 + rank * 6)
	if d.userId == myId() then
		local id = if typeof(d.id) == "string" then d.id else ""
		-- primeiro a pessoa vê o Treco pular da casca; o cartão vem depois
		task.delay(1.05, reveal, id, rarity, d.first == true)
		if rank >= 3 then
			Music.excite(10)
		end
		if rank >= 4 then
			Music.duck(2.5)
		end
	end
end

------------------------------------------------------------------ alarme / cadeado
local function nestModel(i: unknown): Model?
	if typeof(i) ~= "number" then
		return nil
	end
	local q = Workspace:FindFirstChild("Quintal")
	local m = q and q:FindFirstChild("Ninho" .. i)
	return if m and m:IsA("Model") then m else nil
end

local function nestPos(i: unknown): Vector3?
	local m = nestModel(i)
	local deck = m and m:FindFirstChild("Deck")
	return if deck and deck:IsA("BasePart") then deck.Position else nil
end

local function onAlarm(d: { [string]: any })
	local pos = nestPos(d.nest)
	if pos then
		for i = 0, 1 do
			task.delay(i * 0.95, function()
				Audio.at("sirene", pos + Vector3.new(0, 4, 0), { volume = 0.9, vary = 0 }, 220)
			end)
		end
		Fx.comic(pos + Vector3.new(0, 5, 0), "LADRÃO!", C.Tomato, 1.2, 1.6)
	end
	if d.victim == myId() then
		alarmUntil = os.clock() + 3.5
		Music.excite(15)
		Shake.add(0.2)
		Fx.banner("LADRÃO NO SEU NINHO!", if d.thief == 0 then "Um gambá está levando seu ovo! Soca ele!" else "Corre lá e dá um soco nele!", C.Tomato, 2.4)
	end
end

local function onLock(d: { [string]: any })
	local pos = nestPos(d.nest)
	if pos then
		Audio.at("tranca", pos, { volume = 1 })
		Fx.comic(pos + Vector3.new(0, 8, 0), "TRANCADO!", C.Turquoise, 1.1, 1.2)
		ring(pos + Vector3.new(0, 1, 0), C.Turquoise, 6, 46, 0.6, 0.4)
	end
end

------------------------------------------------------------------ moedas e números
local function onCollect(d: { [string]: any })
	local m = nestModel(d.nest)
	local piggy = m and m:FindFirstChild("PiggyBody", true)
	if not piggy or not piggy:IsA("BasePart") then
		return
	end
	local at = piggy.Position + Vector3.new(0, 3, 0)
	Audio.at("saco", at, { volume = 1 })
	chunks(at, math.clamp(math.floor((d.amount or 0) / 40), 4, 18), { C.Gold, C.Egg }, Vector3.new(0.9, 0.9, 0.2), 20, 1.4, Enum.PartType.Cylinder)
	sparkles(at, C.Gold, 10)
	if typeof(d.nest) == "number" then
		Vida.cheerNest(d.nest)
	end
end

local function onCoins(d: { [string]: any })
	local amount = if typeof(d.amount) == "number" then d.amount else 0
	if amount <= 0 then
		return
	end
	local at = d.at
	local _, _, root = State.character()
	local world = if typeof(at) == "Vector3" then at elseif root then root.Position + Vector3.new(0, 3, 0) else nil
	if world then
		floatNumber(world + Vector3.new(0, 2, 0), "+" .. Formula.short(amount), C.Gold, 1.2, 5)
		local sp = screenPoint(world)
		if sp then
			coinsToCounter(sp, math.clamp(math.floor(math.log10(amount + 1) * 4), 3, 14))
		end
	end
end

local lastForcePop = 0
local function onForce(d: { [string]: any })
	local amount = if typeof(d.amount) == "number" then d.amount else 0
	local _, _, root = State.character()
	if not root or amount <= 0 then
		return
	end
	-- "+1" que pula do corpo a cada segundo: pequeno, para não poluir
	local t = os.clock()
	if t - lastForcePop < 0.5 then
		return
	end
	lastForcePop = t
	floatNumber(root.Position + Vector3.new(rng:NextNumber(-1.5, 1.5), 2.5, rng:NextNumber(-1.5, 1.5)), "+" .. Formula.short(amount), C.Tomato, 0.55, 3)
end

------------------------------------------------------------------ gambá, venda, volta, chuva, renascer
local function onGamba(kind: string, d: { [string]: any })
	local at = d.at
	if typeof(at) ~= "Vector3" then
		return
	end
	if kind == "gambaIn" then
		dust(at, 12, Color3.fromRGB(150, 150, 160))
		Audio.at("gamba", at, { volume = 0.9 })
		Fx.comic(at + Vector3.new(0, 4, 0), "GAMBÁ!", C.Lilac, 0.9, 1)
	elseif kind == "gambaGrab" then
		Audio.at("gamba_ri", at, { volume = 1 })
		Fx.comic(at + Vector3.new(0, 4, 0), "PEGUEI!", C.Lilac, 0.8, 0.9)
	elseif kind == "gambaLeap" then
		Audio.at("pulo2", at, { volume = 0.8 })
		Fx.comic(at + Vector3.new(0, 4, 0), if d.egg then "TCHAU, OVO!" else "FUI!", C.Lilac, 0.9, 1.1)
	end
end

local function onSell(d: { [string]: any })
	local at = d.at
	if typeof(at) ~= "Vector3" then
		return
	end
	Audio.at("vende", at, { volume = 1 })
	dust(at, 14, C.Cream)
	chunks(at + Vector3.new(0, 1, 0), 10, { C.Gold, C.Egg }, Vector3.new(0.8, 0.8, 0.2), 18, 1.3, Enum.PartType.Cylinder)
	Fx.comic(at + Vector3.new(0, 4, 0), "VENDIDO!", C.GrassDeep, 1, 1)
end

local function onReturned(d: { [string]: any })
	local from, to = d.from, d.to
	if typeof(from) ~= "Vector3" or typeof(to) ~= "Vector3" then
		return
	end
	dust(from, 8)
	local color = rarityColor(d.rarity)
	local orb = fxPart(Vector3.one * 1.2, CFrame.new(from + Vector3.new(0, 2, 0)), color, Enum.Material.Neon, Enum.PartType.Ball)
	tween(orb, 0.9, { CFrame = CFrame.new(to + Vector3.new(0, 2, 0)) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	task.delay(0.9, function()
		sparkles(to + Vector3.new(0, 1.5, 0), color, 12)
		Audio.at("ninho", to, { volume = 0.8 })
		orb:Destroy()
	end)
end

local function onRain(d: { [string]: any })
	local name = if typeof(d.name) == "string" then d.name else "alguém"
	Fx.banner("CHUVA DE OVOS!", `Presente de {name} para o quintal inteiro`, C.Sky, 3)
	Music.excite(30)
	Audio.play("torcida", { volume = 0.9 })
end

local function onRebirth(d: { [string]: any })
	local char = charOf(d.userId)
	local root = rootOf(char)
	if root then
		local at = root.Position
		local beam = fxPart(Vector3.new(160, 6, 6), CFrame.new(at + Vector3.new(0, 80, 0)) * CFrame.Angles(0, 0, math.rad(90)), C.Pink, Enum.Material.Neon, Enum.PartType.Cylinder)
		beam.Transparency = 0.3
		tween(beam, 2.5, { Transparency = 1, Size = Vector3.new(160, 0.5, 0.5) })
		Debris:AddItem(beam, 2.6)
		chunks(at + Vector3.new(0, 3, 0), 30, CONFETTI, Vector3.new(0.35, 0.05, 0.25), 30, 2.5)
		if char then
			Animate.cheer(char)
		end
	end
	if d.userId == myId() then
		local n = if typeof(d.n) == "number" then d.n else 1
		Fx.banner("RENASCEU!", `Agora tudo rende ×{1 + n * Config.Rebirth.MultPerRebirth}. Os Trecos continuam no ninho.`, C.Pink, 3.2)
		Audio.play("renasce", { volume = 1, vary = 0 })
		Music.duck(2.5)
		Music.excite(12)
		Shake.add(0.3)
	end
end

------------------------------------------------------------------ carinho, perigos, pouso do ovo
local PET_WORD: { [string]: string } = {
	chinelo = "FLAP FLAP!", coxinha = "HMPF… MAIS UM.", paodequeijo = "ESTIIICA", brigadeiro = "DERRETI", ventilador = "VRRRUM",
	panela = "PSSSS!", orelhao = "ALÔ? É AMOR?", galinha = "CÓ-CÓ ♥", picole = "PINGA…", melancia = "HAHAHA!", calhambeque = "BI-BI!",
	capivara = "…", tucano = "TÁC TÁC!", pastel = "AI, QUE VENTO", piranha = "NHAC! (BRINCOU)", mandacaru = "SEM ESPINHO!",
	saci = "HIHIHI!", boto = "CHUÁ!", caixadagua = "GLUB", potefeijao = "SOU SORVETE!", sanfona = "FÓM-FÓOOM", feijoada = "BLUP. OBRIGADO.",
	mula = "RIIINCH!", curupira = "PÉ PRA TRÁS!", boitata = "TÁ QUENTINHO",
}
local DANGER_WORD: { [string]: string } = {
	melancia = "PLOFT!", piranha = "NHAC!", gelo = "ESCORREGOU!", redemoinho = "VUUUSH!", feijao = "QUENTE!", caldo = "TÁ FERVENDO!", raio = "CABRUUUM!",
}
local myPlace = { at = Vector3.zero, t = -10 }

Vida.onLand = function(b, pos)
	local color = rarityColor(b.model:GetAttribute("Rarity"))
	Audio.at(if b.state == "slot" then "ninho" else "larga", pos, { volume = 0.9 })
	ring(pos + Vector3.new(0, 0.2, 0), color, 1, 8, 0.4, 0.2)
	dust(pos, 5)
	if b.state == "slot" then
		sparkles(pos + Vector3.new(0, 1, 0), color, 8)
		if os.clock() - myPlace.t < 1.5 and (pos - myPlace.at).Magnitude < 8 then
			myPlace.t = -10
			Fx.comic(pos + Vector3.new(0, 5, 0), "GUARDADO!", C.GrassDeep, 0.8, 0.9)
			Shake.add(0.06)
		end
	end
end
Vida.onCrack = function(b, stage)
	local pos = b.core.Position
	if stage > 0 and near(pos, 70) > 0 then
		Audio.at(`trinca{math.clamp(stage, 1, 3)}`, pos, { volume = 0.7 }, 80)
		Audio.at("balanca", pos, { volume = 0.4 }, 60)
		chunks(pos + Vector3.new(0, 2.4, 0), 1 + stage, { C.Cream }, Vector3.new(0.3, 0.1, 0.25), 10, 0.8)
	end
end
Vida.onStep = function(b, pos)
	-- pegada: só de quem pisa pesado, e só de perto
	if (b.style.gait == "stomp" or b.style.gait == "gallop") and near(pos, 45) > 0 then
		burst(pos + Vector3.new(0, 0.2, 0), {
			texture = SMOKE,
			color = Color3.fromRGB(226, 206, 170),
			count = 2,
			speed = NumberRange.new(1, 3),
			size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 1.3) }),
			life = NumberRange.new(0.3, 0.5),
			spread = 70,
			light = 0,
			transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }),
		})
	end
end

-- cada mania solta o que é dela: {desenho, cor, quantas, altura}
local MANIA: { [string]: { [string]: { f: string, c: Color3, n: number, y: number, c2: Color3?, som: string?, tom: number? } } } = {
	coxinha = { tantrum = { f = "fumaca", c = Color3.fromRGB(255, 120, 90), n = 7, y = 4.4 } },
	galinha = { peck = { f = "semente", c = Color3.fromRGB(240, 200, 90), n = 6, y = 0.6 } },
	orelhao = { gossip = { f = "nota", c = Color3.fromRGB(255, 150, 60), n = 4, y = 4.6 } },
	picole = { shiver = { f = "floco", c = Color3.fromRGB(190, 235, 255), n = 6, y = 4 }, melt = { f = "gota", c = Color3.fromRGB(255, 190, 90), n = 7, y = 1.6 } },
	melancia = { laugh = { f = "semente", c = Color3.fromRGB(50, 40, 40), n = 8, y = 2.4 } },
	panela = { boil = { f = "fumaca", c = Color3.new(1, 1, 1), n = 8, y = 4.2 } },
	calhambeque = { boil = { f = "fumaca", c = Color3.fromRGB(180, 180, 186), n = 7, y = 1.4 } },
	feijoada = { boil = { f = "fumaca", c = Color3.fromRGB(255, 236, 220), n = 9, y = 4.6 } },
	capivara = { zen = { f = "bolha", c = Color3.fromRGB(190, 230, 255), n = 5, y = 4.2 } },
	tucano = { dance = { f = "pena", c = Color3.fromRGB(90, 190, 255), n = 5, y = 3 } },
	pastel = { sigh = { f = "vento", c = Color3.fromRGB(255, 246, 220), n = 4, y = 3 } },
	piranha = { tantrum = { f = "gota", c = Color3.fromRGB(110, 190, 255), n = 8, y = 2.4 } },
	mandacaru = { hug = { f = "coracao", c = Color3.fromRGB(255, 110, 150), n = 4, y = 4.4 } },
	saci = { spin = { f = "vento", c = Color3.fromRGB(230, 210, 180), n = 9, y = 1.2 } },
	boto = { dance = { f = "coracao", c = Color3.fromRGB(255, 130, 170), n = 5, y = 4 } },
	caixadagua = { slosh = { f = "gota", c = Color3.fromRGB(90, 180, 255), n = 9, y = 4.4 } },
	sanfona = { yawn = { f = "nota", c = Color3.fromRGB(255, 90, 80), n = 6, y = 3.6 } },
	mula = { rear = { f = "chama", c = Color3.fromRGB(255, 150, 50), n = 9, y = 5.4 } },
	curupira = { spin = { f = "folha", c = Color3.fromRGB(110, 200, 80), n = 9, y = 1.6 } },
	boitata = { sway = { f = "chama", c = Color3.fromRGB(255, 190, 60), n = 6, y = 4.6 } },
	chinelo = { loop = { f = "vento", c = Color3.new(1, 1, 1), n = 4, y = 3 } },
	ventilador = { dizzy = { f = "vento", c = Color3.fromRGB(210, 236, 255), n = 8, y = 3.4 } },
	brigadeiro = { stretch = { f = "semente", c = Color3.fromRGB(120, 70, 44), n = 6, y = 2.8 } },
	paodequeijo = { stretch = { f = "fumaca", c = Color3.fromRGB(255, 240, 200), n = 4, y = 3 } },
	potefeijao = { peek = { f = "estrela", c = Color3.fromRGB(255, 220, 120), n = 3, y = 4.4 } },
	vagalume = { shy = { f = "brilho", c = Color3.fromRGB(220, 255, 110), n = 12, y = 2.6 } },
	galocha = { puddle = { f = "gota", c = Color3.fromRGB(110, 190, 255), n = 12, y = 0.5 } },
	morcego = { hang = { f = "gota", c = Color3.fromRGB(150, 170, 230), n = 6, y = 4.6 } },
	frevo = { frevo = { f = "estrela", c = Color3.fromRGB(255, 210, 50), n = 8, y = 3, c2 = Color3.fromRGB(230, 50, 60) } },
	gatochoque = {
		zap = { f = "raio", c = Color3.fromRGB(255, 226, 60), n = 12, y = 3, c2 = Color3.fromRGB(110, 220, 255), som = "Zap" },
		pounce = { f = "fumaca", c = Color3.fromRGB(226, 206, 170), n = 5, y = 0.3 },
		purr = { f = "coracao", c = Color3.fromRGB(255, 226, 60), n = 5, y = 4.6 },
	},
	lua = { phase = { f = "estrela", c = Color3.fromRGB(255, 240, 190), n = 9, y = 3.4 } },
	nuvem = { cry = { f = "gota", c = Color3.fromRGB(110, 190, 255), n = 12, y = 2 }, cheer = { f = "coracao", c = Color3.fromRGB(150, 210, 255), n = 6, y = 4 } },
	galotempo = { crow = { f = "raio", c = Color3.fromRGB(255, 220, 60), n = 10, y = 5, c2 = Color3.fromRGB(255, 120, 190), som = "Galo" } },
}
local nextVoice = 0
Vida.onMood = function(b: Vida.Being, mood: string)
	local at = b.core.Position + Vida.offsetOf(b.model)
	if near(at, 60) <= 0 then
		return
	end
	-- a voz combina com o humor; soltos no quintal falam só de vez em quando, para não virar feira
	if mood ~= "sleep" and mood ~= "shake" and (os.clock() > nextVoice or b.petBy) and (mood == "scared" or mood == "cry" or rng:NextNumber() < 0.4) then
		nextVoice = os.clock() + rng:NextNumber(0.7, 2.2)
		local sad = mood == "scared" or mood == "cry" or mood == "tantrum" or mood == "sigh"
		Audio.voice(b.id, if sad then 3 elseif mood == "cheer" or mood == "dance" or mood == "laugh" then 2 else 1, at, 0.45)
	end
	if mood == "shake" then
		Fx.shapes(at + Vector3.new(0, 2.6, 0), "gota", Color3.fromRGB(150, 205, 255), 14)
		return
	end
	local mine = MANIA[b.id]
	local m = mine and mine[mood]
	if m then
		task.delay(0.35, Fx.shapes, at + Vector3.new(0, m.y, 0), m.f, m.c, m.n, m.c2)
		if m.som then
			local som = m.som
			task.delay(0.4, function()
				Audio.at(som, at, { volume = 0.5 }, 70)
			end)
		end
	end
end

-- o "z" sobe balançando e some
Vida.onDoze = function(_b: Vida.Being, pos: Vector3)
	if near(pos, 50) <= 0 then
		return
	end
	local holder = fxPart(Vector3.one * 0.1, CFrame.new(pos + Vector3.new(0.9, 3.6, 0)), C.White)
	holder.Transparency = 1
	local bb: BillboardGui = Ui.new("BillboardGui", { Size = UDim2.fromScale(0.7, 0.9), LightInfluence = 0, Parent = holder })
	local l = Ui.label(bb, { Size = UDim2.fromScale(1, 1), Text = "Z", Font = Ui.Comic, TextScaled = true, TextColor3 = Color3.fromRGB(214, 226, 255), Rotation = -14 })
	Ui.tween(bb, TweenInfo.new(2.2, Enum.EasingStyle.Sine), { StudsOffset = Vector3.new(1.1, 2.6, 0), Size = UDim2.fromScale(1.5, 1.9) })
	Ui.tween(l, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 1, true), { Rotation = 16 })
	Ui.tween(l, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.4), { TextTransparency = 1 })
	Debris:AddItem(holder, 2.4)
end

------------------------------------------------------------------ o que o céu manda
local ARCO = {
	Color3.fromRGB(236, 72, 72), Color3.fromRGB(248, 146, 56), Color3.fromRGB(252, 214, 74), Color3.fromRGB(104, 200, 96),
	Color3.fromRGB(74, 170, 240), Color3.fromRGB(90, 104, 220), Color3.fromRGB(176, 98, 214),
}
local BROTA: { [string]: { f: string, c: Color3, c2: Color3, som: string, splash: boolean? } } = {
	noite = { f = "brilho", c = Color3.fromRGB(214, 255, 110), c2 = Color3.fromRGB(120, 220, 120), som = "brota_luz" },
	luar = { f = "estrela", c = Color3.fromRGB(255, 240, 186), c2 = Color3.fromRGB(196, 206, 255), som = "brota_luar" },
	chuva = { f = "gota", c = Color3.fromRGB(110, 190, 255), c2 = Color3.fromRGB(230, 246, 255), som = "brota_poca", splash = true },
	tempestade = { f = "raio", c = Color3.fromRGB(255, 226, 70), c2 = Color3.fromRGB(120, 220, 255), som = "brota_raio" },
	arcoiris = { f = "coracao", c = Color3.fromRGB(255, 120, 170), c2 = Color3.fromRGB(110, 200, 255), som = "brota_arco" },
}

------------------------------------------------------------------ roteador
local handlers: { [string]: (d: { [string]: any }) -> () } = {
	launch = onLaunch,
	land = onLand,
	punch = onPunch,
	hatch = onHatch,
	alarm = onAlarm,
	lock = onLock,
	collect = onCollect,
	coins = onCoins,
	force = onForce,
	sell = onSell,
	returned = onReturned,
	rain = onRain,
	rebirth = onRebirth,
	swing = function(d)
		if d.userId ~= myId() then
			local c = charOf(d.userId)
			if c then
				Animate.punch(c, false)
				local r = rootOf(c)
				if r then
					Audio.at("golpe", r.Position, { volume = 0.7, vary = 0.1 }, 80)
				end
			end
		end
	end,
	drop = function(d)
		if typeof(d.at) == "Vector3" then
			dust(d.at, 6)
			Audio.at("larga", d.at, { volume = 0.9 })
		end
	end,
	pick = function(d)
		local c = charOf(d.userId)
		local r = rootOf(c)
		if r then
			-- o som é do instante em que as mãos encostam, não do botão
			task.delay(Animate.PICK_CONTACT, function()
				Audio.at("pega", r.Position, { volume = 0.9 }, 90)
				dust(r.Position + r.CFrame.LookVector * 1.1 - Vector3.new(0, 1.8, 0), 4)
			end)
			if d.stolen then
				Fx.comic(r.Position + Vector3.new(0, 3.6, 0), "ROUBOU!", C.Lilac, 1.1, 1.2)
				if d.userId == myId() then
					Music.excite(12)
					Hud.toast("Roubou! Agora leva pro SEU ninho antes que te soquem!", C.Lilac)
				end
			end
		end
	end,
	place = function(d)
		if typeof(d.at) ~= "Vector3" then
			return
		end
		local c = charOf(d.userId)
		if c then
			Animate.toss(c)
		end
		if d.userId == myId() then
			myPlace = { at = d.at, t = os.clock() }
		end
	end,
	pet = function(d)
		local m = d.model
		if typeof(m) ~= "Instance" or not (m :: any):IsA("Model") or not (m :: any).PrimaryPart then
			return
		end
		local c = charOf(d.userId)
		local r = rootOf(c)
		if c and d.userId ~= myId() then
			Animate.pet(c)
		end
		Vida.pet(m, if r then r.Position else nil)
		local at = m.PrimaryPart.Position + Vida.offsetOf(m)
		for i = 0, 2 do
			task.delay(0.25 + i * 0.4, Fx.shapes, at + Vector3.new(0, 3.4, 0), "coracao", Color3.fromRGB(255, 90, 130), 3, Color3.fromRGB(255, 170, 190))
		end
		Audio.at("carinho", at, { volume = 0.6 }, 70)
		task.delay(0.35, function()
			Audio.voice(tostring(d.id), 2, at, 0.9)
		end)
		local word = PET_WORD[tostring(d.id)] or "♥"
		task.delay(0.3, Fx.comic, at + Vector3.new(0, 4.4, 0), word, C.Pink, 0.75, 1.2)
	end,
	danger = function(d)
		if typeof(d.at) ~= "Vector3" then
			return
		end
		local word = DANGER_WORD[tostring(d.kind)] or "OPA!"
		Fx.comic(d.at + Vector3.new(0, 4, 0), word, C.Tomato, 1.3, 1.1)
		flash(d.at, C.White, 2, 7, 0.16)
		if d.kind == "raio" then
			Fx.shapes(d.at + Vector3.new(0, 2, 0), "raio", Color3.fromRGB(255, 230, 90), 14, Color3.fromRGB(130, 220, 255))
			Audio.at("bate_metal", d.at, { volume = 0.8, pitch = 0.8 })
		else
			local hitSound: { [string]: string } = { melancia = "bate_fruta", piranha = "brota_poca", gelo = "bate_vidro", redemoinho = "voo", feijao = "bate_pedra", caldo = "brota_poca" }
			Audio.at(hitSound[tostring(d.kind)] or "socoforte", d.at, { volume = 0.9 })
		end
		if d.kind == "piranha" or d.kind == "caldo" then
			Fx.splash(d.at, 1.4)
		end
	end,
	sprout = function(d)
		if typeof(d.at) == "Vector3" and near(d.at, 150) > 0 then
			local o = Ovos.get(tostring(d.id))
			local ev = BROTA[tostring(d.evento)]
			if ev then
				-- cada ovo de evento chega do seu jeito: o da chuva espirra, o da lua desce em estrelas…
				Fx.shapes(d.at + Vector3.new(0, 1.5, 0), ev.f, ev.c, 14, ev.c2)
				ring(d.at + Vector3.new(0, 0.2, 0), ev.c, 1, 12, 0.7, 0.2)
				if ev.splash then
					Fx.splash(d.at, 1.1)
				end
				Audio.at(ev.som, d.at, { volume = 0.9, vary = 0 }, 150)
			else
				dust(d.at, 8)
				sparkles(d.at + Vector3.new(0, 1.5, 0), rarityColor(if o then o.rarity else "comum"), 10)
				Audio.at("brota", d.at, { volume = 0.7 }, 110)
			end
		end
	end,
	island = function(d)
		if d.userId == myId() then
			Fx.banner("CAMINHO ABERTO!", `{tostring(d.name)} agora é sua para sempre`, C.Turquoise, 2.6)
			Audio.play("portal_abre", { volume = 1 })
		end
	end,
	unlock = function(d)
		local pos = nestPos(d.nest)
		if pos then
			Audio.at("destranca", pos, { volume = 0.9 })
		end
	end,
	poof = function(d)
		if typeof(d.at) == "Vector3" then
			dust(d.at, 12, C.Cream)
			flash(d.at + Vector3.new(0, 1, 0), C.White, 1, 4, 0.2)
		end
	end,
	mission = function(d)
		Hud.missionDone(tostring(d.text or ""), tonumber(d.coins) or 0, tonumber(d.force) or 0)
	end,
	bought = function(d)
		Audio.play("gasta", { volume = 1 })
		local _, _, root = State.character()
		if root then
			chunks(root.Position + Vector3.new(0, 4, 0), 24, CONFETTI, Vector3.new(0.35, 0.05, 0.25), 26, 2)
			local char = State.character()
			if char then
				Animate.cheer(char)
			end
		end
		Hud.toast(`{tostring(d.name or "Item")} é seu!`, C.Grass)
	end,
}
------------------------------------------------------------------ sacola, mochila, caça ao ovo, ninho novo
local function nameOf(id: unknown): string
	local o = Ovos.get(tostring(id))
	local t = Trecos.get(tostring(id))
	return if o then o.name elseif t then t.name else "ovo"
end
local PAPELAO = Color3.fromRGB(214, 172, 116)
handlers.sack = function(d)
	local r = rootOf(charOf(d.userId))
	if r then
		Audio.at("saco", r.Position, { volume = 0.7, pitch = 1.25 }, 60)
		Fx.shapes(r.Position + Vector3.new(0, 0.6, 0), "folha", PAPELAO, 5)
	end
	if d.userId == myId() then
		local view = State.profile
		Hud.toast(`{nameOf(d.id)} na sacola ({tostring(d.n)} de {if view then math.max(1, view.carryMax - 1) else tostring(d.n)})`, C.Egg)
	end
end
handlers.sackSpill = function(d)
	if typeof(d.at) ~= "Vector3" then
		return
	end
	-- o fundo da sacola rasga: papel voa e os ovos rolam
	Audio.at("saco", d.at, { volume = 1, pitch = 0.75 }, 110)
	chunks(d.at + Vector3.new(0, 1, 0), 9, { PAPELAO, PAPELAO:Lerp(C.White, 0.3) }, Vector3.new(0.5, 0.05, 0.4), 18, 1.6)
	Fx.comic(d.at + Vector3.new(0, 2.4, 0), "RASGOU!", C.Tomato, 0.9, 1)
	if d.userId == myId() then
		Hud.toast("A sacola rasgou! Cata os ovos antes que alguém pegue.", C.Tomato)
	end
end
handlers.bagged = function(d)
	if d.userId ~= myId() then
		return
	end
	local _, _, root = State.character()
	if root then
		Audio.play("ninho", { volume = 0.7, pitch = 1.15 })
		Fx.shapes(root.Position + Vector3.new(0, 1, 0), "estrela", C.Egg, 6)
	end
	Hud.toast(`Ninho cheio: {nameOf(d.id)} foi para a mochila.`, C.Egg)
	Hud.badge("bag", true)
end
-- alguém achou um ovo dos bons antes de você: a caça começa e todo mundo por perto pode interceptar
handlers.hunt = function(d)
	local r = rootOf(charOf(d.userId))
	local color = rarityColor(d.rarity)
	if r then
		Audio.at("gongo", r.Position, { volume = 0.8, vary = 0 }, 160)
		for i = 0, 2 do
			task.delay(i * 0.12, function()
				ring(r.Position - Vector3.new(0, 1.8, 0), color, 2, 14 + i * 6, 0.5, 0.2)
			end)
		end
	end
	if d.userId == myId() then
		Fx.banner("VOCÊ É A CAÇA!", `{nameOf(d.id)}: segure {tostring(d.seconds or 30)} s ou leve ao ninho`, color, 2.6)
	elseif r and near(r.Position, 170) > 0 then
		Fx.banner("INTERCEPTE!", `{tostring(d.name or "Alguém")} achou {nameOf(d.id)}. Derrube e fique com ele`, color, 2.6)
	end
end
handlers.intercept = function(d)
	local r = rootOf(charOf(d.userId))
	if r then
		Audio.at("socoforte", r.Position, { volume = 0.9, pitch = 1.1 }, 120)
		Fx.shapes(r.Position + Vector3.new(0, 1, 0), "raio", C.Egg, 12, C.Tomato)
		Fx.comic(r.Position + Vector3.new(0, 3, 0), "INTERCEPTOU!", C.Lilac, 1.05, 1.3)
	end
	if d.userId == myId() then
		Fx.banner("INTERCEPTADO!", `{nameOf(d.id)} é seu. Agora a caça é você`, C.Lilac, 2.4)
		Music.excite(12)
	elseif d.from == myId() then
		Fx.banner("TOMARAM SEU OVO!", "Vai atrás: ainda dá para derrubar", C.Tomato, 2.2)
	end
end
handlers.escaped = function(d)
	if d.userId == myId() then
		Fx.banner("ESCAPOU!", `Ninguém te pegou com {nameOf(d.id)}`, C.Grass, 2.2)
		Audio.play("torcida", { volume = 0.6 })
	end
end
handlers.nestUp = function(d)
	local pos = nestPos(d.nest)
	if pos then
		Audio.at("renasce", pos, { volume = 0.8, vary = 0 }, 160)
		for i = 1, 5 do
			task.delay(i * 0.1, function()
				ring(pos + Vector3.new(0, i * 1.1, 0), CONFETTI[i], 6, 34 - i * 3, 0.6, 0.3)
			end)
		end
		chunks(pos + Vector3.new(0, 6, 0), 26, CONFETTI, Vector3.new(0.35, 0.05, 0.25), 26, 2.4)
	end
	if d.userId == myId() then
		Fx.banner("NINHO REFORMADO!", `{Config.NestNames[tonumber(d.level) or 1] or "Ninho maior"}: mais um lugar para chocar`, C.Turquoise, 2.8)
	end
end
-- pombo-correio: sobe com o ovo no bico, faz a volta e vai embora para o ninho
handlers.pombo = function(d)
	local origin = d.at
	local home: Vector3? = nil
	local owner = if typeof(d.userId) == "number" then Players:GetPlayerByUserId(d.userId) else nil
	for _, n in State.nests() do
		if owner and n:GetAttribute("Owner") == owner.UserId then
			home = nestPos(n:GetAttribute("NestIndex"))
		end
	end
	if typeof(origin) ~= "Vector3" then
		return
	end
	local from: Vector3 = origin
	local to: Vector3 = (home or from + Vector3.new(90, 0, 0)) + Vector3.new(0, 5, 0)
	-- longe demais para ver chegar: some no céu, na direção certa
	if (to - from).Magnitude > 130 then
		to = from + (to - from).Unit * 130 + Vector3.new(0, 34, 0)
	end
	local secs = Config.Courier.Flight
	local bird = fxPart(Vector3.new(0.7, 0.6, 1.2), CFrame.new(from), Color3.fromRGB(196, 202, 214), Enum.Material.SmoothPlastic)
	bird.Transparency = 1
	local parts: { { p: BasePart, off: CFrame, wing: number } } = {}
	local function add(size: Vector3, off: CFrame, c: Color3, wing: number?)
		local p = fxPart(size, bird.CFrame * off, c, Enum.Material.SmoothPlastic)
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
		table.insert(parts, { p = p, off = off, wing = wing or 0 })
	end
	local cinza, claro = Color3.fromRGB(150, 160, 178), Color3.fromRGB(214, 220, 230)
	add(Vector3.new(0.8, 0.7, 1.3), CFrame.new(), claro)
	add(Vector3.new(0.52, 0.52, 0.52), CFrame.new(0, 0.36, -0.62), Color3.fromRGB(96, 130, 120))
	add(Vector3.new(0.14, 0.14, 0.32), CFrame.new(0, 0.32, -0.94), Color3.fromRGB(240, 170, 60))
	add(Vector3.new(0.6, 0.1, 0.7), CFrame.new(0, 0.05, 0.85), cinza)
	add(Vector3.new(1.5, 0.1, 0.7), CFrame.new(0.8, 0.12, 0), cinza, 1)
	add(Vector3.new(1.5, 0.1, 0.7), CFrame.new(-0.8, 0.12, 0), cinza, -1)
	local egg = eggModel(tostring(d.id))
	if egg then
		egg:ScaleTo(egg:GetScale() * 0.6)
	end
	Audio.at("voo", from, { volume = 0.9, pitch = 1.2 }, 90)
	Fx.shapes(from, "pena", claro, 7, cinza)
	local t0 = os.clock()
	local flat: Vector3 = to - from
	local side: Vector3 = Vector3.new(-flat.Z, 0, flat.X)
	side = if side.Magnitude > 0.1 then side.Unit else Vector3.xAxis
	local high = math.max(from.Y, to.Y) + 22
	local last = from
	local conn: RBXScriptConnection
	conn = Ui.renderStep():Connect(function()
		local u = math.min(1, (os.clock() - t0) / secs)
		local e = u * u * (3 - 2 * u)
		local a, b2 = from:Lerp(Vector3.new(from.X, high, from.Z) + side * 14, e), (Vector3.new(from.X, high, from.Z) + side * 14):Lerp(to, e)
		local pos = a:Lerp(b2, e)
		local dir = pos - last
		local cf = if dir.Magnitude > 0.01 then CFrame.lookAlong(pos, dir.Unit) else CFrame.new(pos)
		last = pos
		local flap = math.sin(os.clock() * 26) * 0.8
		for _, q in parts do
			q.p.CFrame = if q.wing ~= 0 then cf * CFrame.Angles(0, 0, flap * q.wing) * q.off else cf * q.off
		end
		if egg then
			egg:PivotTo(CFrame.new(pos - Vector3.new(0, 1.7, 0)) * CFrame.Angles(math.sin(os.clock() * 6) * 0.2, 0, 0))
		end
		if u >= 1 then
			conn:Disconnect()
			for _, q in parts do
				q.p:Destroy()
			end
			bird:Destroy()
			if egg then
				egg:Destroy()
			end
			Fx.shapes(to, "pena", claro, 6, cinza)
			dust(to, 5)
		end
	end)
	if d.userId == myId() then
		Hud.toast(if d.where == "mochila" then "O pombo leva! Ninho cheio: vai para a mochila." else "O pombo-correio leva para o seu ninho!", C.Sky)
	end
end

handlers.arcoiris = function(d)
	if typeof(d.at) ~= "Vector3" then
		return
	end
	-- moedas saltam em sete cores, uma faixa do arco de cada vez
	for i, c in ARCO do
		task.delay(i * 0.07, function()
			ring(d.at + Vector3.new(0, 0.3 + i * 0.7, 0), c, 2, 18 - i, 0.6, 0.35)
			chunks(d.at + Vector3.new(0, 2, 0), 3, { c, C.Gold }, Vector3.new(0.8, 0.8, 0.2), 24, 1.6, Enum.PartType.Cylinder)
		end)
	end
	local mine = d.userId == myId()
	Audio.at(if d.both then "travessia" else "ponta_arco", d.at, { volume = 1, vary = 0 }, 200)
	if mine then
		if d.both then
			Fx.banner("ATRAVESSOU O ARCO-ÍRIS!", `De uma ponta à outra: +{tostring(d.coins)} moedas`, C.Pink, 3)
			Music.excite(10)
		else
			Hud.toast(`Ponta do arco-íris! +{tostring(d.coins)}. Corre até a outra antes que ele suma!`, C.Gold)
		end
	end
end

-- outros controladores (Voo, Mundo) registram o que é deles
function Fx.on(kind: string, f: (d: { [string]: any }) -> ())
	handlers[kind] = f
end
-- soma uma reação sem tirar a que já existe
function Fx.also(kind: string, f: (d: { [string]: any }) -> ())
	local before = handlers[kind]
	handlers[kind] = function(d)
		if before then
			before(d)
		end
		f(d)
	end
end
Fx._handlers = handlers -- usado pelos testes de foto

for _, k in { "gambaIn", "gambaGrab", "gambaLeap" } do
	handlers[k] = function(d)
		onGamba(k, d)
	end
end

function Fx.init()
	folder = Instance.new("Folder")
	folder.Name = "Efeitos"
	folder.Parent = Workspace
	overlay = Ui.screen("Efeitos", 15)
	buildVignette()
	if not RunService:IsClient() then
		return
	end
	Net.event("Fx").OnClientEvent:Connect(function(kind: unknown, data: unknown)
		if typeof(kind) ~= "string" or typeof(data) ~= "table" then
			return
		end
		local h = handlers[kind]
		if h then
			local ok, err = pcall(h, data :: any)
			if not ok then
				warn("[Fx]", kind, err)
			end
		end
	end)
end

function Fx.start()
	Ui.renderStep():Connect(function()
		local on = os.clock() < alarmUntil
		vignette.Visible = on
		if on then
			local pulse = 0.5 + 0.5 * math.sin(os.clock() * 10)
			for _, f in vignette:GetChildren() do
				if f:IsA("Frame") then
					f.BackgroundTransparency = 0.3 + pulse * 0.4
				end
			end
		end
	end)
end

return Fx

--!strict
-- As cinco armadilhas do programa. Cada uma: monta as peças com cara de cenário de TV,
-- avisa (luz vermelha + som) e só então age. Quem decide quem foi atingido é sempre o servidor.
-- As posições vêm de Course.Layout: mexer no percurso move as armadilhas junto.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Gust = require(ReplicatedStorage.Shared.Gust)
local Course = require(script.Parent.Parent.World.Course)
local Kit = require(script.Parent.Parent.World.Kit)
local RunnerTypes = require(script.Parent.Runner)
local Util = require(script.Parent.Util)

type Runner = RunnerTypes.Runner

local P = Kit.P
local L = Course.Layout
local Y = Config.Course.BaseY
local FLOOR_Y = 46

export type Context = {
	runners: () -> { Runner },
	hit: (runner: Runner, activator: Player?, velocity: Vector3?) -> (),
	fx: (kind: string, data: { [string]: any }) -> (),
}

-- Como a armadilha dispara. Sem opções: o padrão do Eco (aviso fixo, recarga normal).
-- O programa (sem Eco) sorteia o aviso, a recarga e às vezes só finge ("feint").
export type ActOpts = { telegraph: number?, cooldown: number?, feint: boolean? }

export type Trap = {
	id: string,
	name: string,
	hint: string,
	model: Model,
	zoneCF: CFrame,
	zoneSize: Vector3,
	readyAt: number,
	lastEcoUse: number,
	busy: boolean,
	lamp: BasePart,
	activate: (activator: Player?, opts: ActOpts?) -> boolean,
	inZone: (pos: Vector3) -> boolean,
}

local Traps = {}

-- cores de estado da luz "NO AR" de cada armadilha
local READY = P.Mint
local ARMED = P.Danger
local COOLING = P.Butter

local function now(): number
	return Workspace:GetServerTimeNow()
end

-- Luz de estado: poste fino com uma luz de estúdio em cima (verde pronta, vermelha armando, amarela recarregando)
local function lampAt(parent: Instance, pos: Vector3): BasePart
	Kit.column(parent, 7, 0.5, pos - Vector3.new(0, 7, 0), P.Graphite, Enum.Material.Metal, { CanCollide = false })
	Kit.cyl(parent, 0.8, 2.6, CFrame.new(pos + Vector3.new(0, -0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Graphite, Enum.Material.Metal, { CanCollide = false })
	local lamp = Kit.ball(parent, 2.2, pos + Vector3.new(0, 0.9, 0), READY, Enum.Material.Neon, { Name = "Lamp", CanCollide = false, CastShadow = false })
	Kit.light(lamp, "PointLight", { Name = "Glow", Color = READY, Range = 14, Brightness = 2, Shadows = false })
	return lamp
end

local function setLamp(lamp: BasePart, color: Color3)
	lamp.Color = color
	local glow = lamp:FindFirstChild("Glow")
	if glow and glow:IsA("PointLight") then
		glow.Color = color
	end
end

type Plan = { [string]: any }

type Spec = {
	id: string,
	name: string,
	hint: string,
	zoneCF: CFrame,
	zoneSize: Vector3,
	camPos: Vector3,
	camLook: Vector3,
	lampPos: Vector3,
	duration: number, -- quanto tempo a ação dura (para o tempo de recarga)
	build: (model: Model) -> (),
	plan: (ctx: Context) -> Plan,
	telegraph: (plan: Plan, on: boolean) -> (),
	act: (ctx: Context, plan: Plan, activator: Player?) -> (),
}

local function makeTrap(parent: Instance, ctx: Context, spec: Spec): Trap
	local model = Instance.new("Model")
	model.Name = spec.id
	model:SetAttribute("TrapId", spec.id)
	model:SetAttribute("DisplayName", spec.name)
	model:SetAttribute("Hint", spec.hint)
	model:SetAttribute("CamPos", spec.camPos)
	model:SetAttribute("CamLook", spec.camLook)
	model:SetAttribute("ZoneCenter", spec.zoneCF.Position)
	model:SetAttribute("ZoneSize", spec.zoneSize)
	model:SetAttribute("ReadyAt", 0)
	model:SetAttribute("Haunt", "")
	spec.build(model)
	local lamp = lampAt(model, spec.lampPos)
	model.Parent = parent

	local trap: Trap
	local function inZone(pos: Vector3): boolean
		local rel = spec.zoneCF:PointToObjectSpace(pos)
		local half = spec.zoneSize / 2
		return math.abs(rel.X) <= half.X and math.abs(rel.Y) <= half.Y and math.abs(rel.Z) <= half.Z
	end

	local function activate(activator: Player?, opts: ActOpts?): boolean
		if trap.busy or now() < trap.readyAt then
			return false
		end
		trap.busy = true
		if activator then
			trap.lastEcoUse = now()
		end
		local warnFor = math.clamp(opts and opts.telegraph or Config.Trap.TelegraphSeconds, 0.25, 1.5)
		local cooldown = math.clamp(opts and opts.cooldown or Config.Trap.CooldownSeconds, 0.5, 8)
		local feint = opts ~= nil and opts.feint == true
		local plan = spec.plan(ctx)
		if feint then
			-- finta: acende, ameaça e desiste. Quem parou para esperar perdeu tempo; quem correu, passou.
			trap.readyAt = now() + warnFor + 0.6
			model:SetAttribute("ReadyAt", trap.readyAt)
			task.spawn(function()
				setLamp(lamp, ARMED)
				ctx.fx("telegraph", { trap = spec.id, by = "" })
				pcall(spec.telegraph, plan, true)
				task.wait(warnFor)
				pcall(spec.telegraph, plan, false)
				ctx.fx("feint", { trap = spec.id })
				setLamp(lamp, READY)
				trap.busy = false
			end)
			return true
		end
		trap.readyAt = now() + warnFor + spec.duration + cooldown
		model:SetAttribute("ReadyAt", trap.readyAt)
		task.spawn(function()
			setLamp(lamp, ARMED)
			ctx.fx("telegraph", { trap = spec.id, by = if activator then activator.DisplayName else "" })
			spec.telegraph(plan, true)
			task.wait(warnFor)
			spec.telegraph(plan, false)
			ctx.fx("trapAct", { trap = spec.id })
			local ok, err = pcall(spec.act, ctx, plan, activator)
			if not ok then
				warn(`[Traps] {spec.id} falhou: {err}`)
			end
			setLamp(lamp, COOLING)
			trap.busy = false
			task.delay(math.max(0, trap.readyAt - now()), function()
				if not trap.busy and now() >= trap.readyAt then
					setLamp(lamp, READY)
				end
			end)
		end)
		return true
	end

	trap = {
		id = spec.id,
		name = spec.name,
		hint = spec.hint,
		model = model,
		zoneCF = spec.zoneCF,
		zoneSize = spec.zoneSize,
		readyAt = 0,
		lastEcoUse = 0,
		busy = false,
		lamp = lamp,
		activate = activate,
		inZone = inZone,
	}
	return trap
end

local function runnersIn(ctx: Context, inZone: (Vector3) -> boolean): { Runner }
	local list = {}
	for _, r in ctx.runners() do
		if r.alive and r.root.Parent and inZone(r.root.Position) then
			table.insert(list, r)
		end
	end
	return list
end

local function noCollide(model: Instance)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
end

local function trail(head: BasePart, half: number, c0: Color3, c1: Color3)
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, half, 0)
	a0.Parent = head
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -half, 0)
	a1.Parent = head
	local t = Instance.new("Trail")
	t.Attachment0 = a0
	t.Attachment1 = a1
	t.Lifetime = 0.22
	t.Color = ColorSequence.new(c0, c1)
	t.Transparency = NumberSequence.new(0.25, 1)
	t.LightEmission = 0.7
	t.Parent = head
end

------------------------------------------------------------------------------------------
-- 1. Microfones: microfones gigantes pendurados em pórticos atravessam a passarela
------------------------------------------------------------------------------------------
local function microphones(parent: Instance, ctx: Context): Trap
	local z0 = L.MicsZ0
	local zs = { z0 + 14, z0 + 32, z0 + 50, z0 + 68 }
	local pivotY = Y + 26
	local arm = 21
	local rest = math.rad(72)
	local ringColors = { P.HotPink, P.Mint, P.Butter, P.Sky }
	type Entry = { model: Model, pivot: CFrame, angle: number, ring: BasePart, color: Color3 }
	local heads: { Entry } = {}

	local zc = (L.MicsZ0 + L.MicsZ1) / 2
	local zoneCF = CFrame.new(0, Y + 6, zc)
	local zoneSize = Vector3.new(28, 16, L.MicsZ1 - L.MicsZ0)

	local function poseAt(entry: Entry, angle: number)
		entry.angle = angle
		entry.model:PivotTo(entry.pivot * CFrame.Angles(0, 0, angle))
	end
	local function headPos(entry: Entry): Vector3
		return (entry.pivot * CFrame.Angles(0, 0, entry.angle) * CFrame.new(0, -arm, 0)).Position
	end

	local trapRef: Trap
	trapRef = makeTrap(parent, ctx, {
		id = "pendulos",
		name = "Microfones",
		hint = "os microfones atravessam a passarela",
		zoneCF = zoneCF,
		zoneSize = zoneSize,
		camPos = Vector3.new(30, Y + 22, z0 - 6),
		camLook = Vector3.new(0, Y + 4, zc),
		lampPos = Vector3.new(12, Y + 3, z0 + 2),
		duration = 2.1,
		build = function(model)
			for i, z in zs do
				-- pórtico: duas torres de treliça + viga de cima
				for _, x in { -15, 15 } do
					Kit.column(model, pivotY + 3 - FLOOR_Y, 2, Vector3.new(x, FLOOR_Y, z), P.Graphite, Enum.Material.Metal, { CanCollide = false })
					Kit.cyl(model, 0.5, 2.3, CFrame.new(x, Y + 0.6, z) * CFrame.Angles(0, 0, math.rad(90)), ringColors[i], Enum.Material.Neon, { CanCollide = false, CastShadow = false })
				end
				Kit.part(model, Vector3.new(32, 2, 2), CFrame.new(0, pivotY + 2, z), P.Graphite, Enum.Material.Metal, { CanCollide = false })
				Kit.deco(model, Vector3.new(30, 0.3, 0.3), CFrame.new(0, pivotY + 0.9, z - 1.05), ringColors[i], Enum.Material.Neon)
				Kit.cyl(model, 3, 2.4, CFrame.new(0, pivotY, z) * CFrame.Angles(0, math.rad(90), 0), P.Gold, Enum.Material.Metal, { CanCollide = false })

				local pend = Instance.new("Model")
				pend.Name = "Pendulum"
				local pivotCF = CFrame.new(0, pivotY, z)
				local pivotPart = Kit.part(pend, Vector3.new(1, 1, 1), pivotCF, P.White, nil, { Name = "Pivot", Transparency = 1 })
				-- haste preta e o microfone: cabo, grade redonda, anel colorido
				Kit.part(pend, Vector3.new(0.8, arm - 6, 0.8), pivotCF * CFrame.new(0, -(arm - 6) / 2, 0), P.Deep, Enum.Material.Metal, { Name = "Arm" })
				local handle = Kit.cyl(pend, 6, 2.4, pivotCF * CFrame.new(0, -arm + 6.2, 0) * CFrame.Angles(0, 0, math.rad(90)), P.Graphite, Enum.Material.Metal, { Name = "Handle" })
				local _ = handle
				local ring = Kit.cyl(pend, 1, 3.4, pivotCF * CFrame.new(0, -arm + 3.6, 0) * CFrame.Angles(0, 0, math.rad(90)), ringColors[i], Enum.Material.Neon, { Name = "Ring", CastShadow = false })
				local head = Kit.ball(pend, 7, (pivotCF * CFrame.new(0, -arm, 0)).Position, P.Steel, Enum.Material.DiamondPlate, { Name = "Head" })
				-- costura da grade (faixa metálica)
				Kit.cyl(pend, 0.5, 7.2, pivotCF * CFrame.new(0, -arm, 0) * CFrame.Angles(0, math.rad(90), 0), P.Graphite, Enum.Material.Metal, { Name = "Seam" })
				trail(head, 2.5, ringColors[i], P.White)
				pend.PrimaryPart = pivotPart
				noCollide(pend)
				pend.Parent = model
				local entry: Entry = { model = pend, pivot = pivotCF, angle = 0, ring = ring, color = ringColors[i] }
				table.insert(heads, entry)
				poseAt(entry, if i % 2 == 0 then -rest else rest)
			end
		end,
		plan = function()
			-- cada microfone entra ou não; a ordem e o ritmo mudam a cada vez
			local rng = Random.new()
			local use: { [number]: boolean } = {}
			local any = false
			for i in heads do
				if rng:NextNumber() < 0.68 then
					use[i] = true
					any = true
				end
			end
			if not any then
				use[rng:NextInteger(1, #heads)] = true
			end
			local order = rng:NextInteger(1, 3) -- 1 frente, 2 de trás, 3 todos juntos
			return { use = use, order = order, speed = rng:NextNumber(0.62, 1.0), gap = rng:NextNumber(0.1, 0.45) }
		end,
		telegraph = function(plan, on)
			for i, entry in heads do
				if not plan.use[i] then
					continue
				end
				entry.ring.Color = if on then ARMED else entry.color
				-- recua um pouco antes do golpe: antecipação que dá para ver
				local side = if entry.angle >= 0 then 1 else -1
				poseAt(entry, side * (rest + (if on then math.rad(8) else 0)))
			end
		end,
		act = function(innerCtx, plan, activator)
			local hitOnce: { [string]: boolean } = {}
			local function sweep(entry: Entry, from: number, to: number, duration: number)
				local dir = if to < from then -1 else 1
				Util.animate(duration, function(alpha)
					poseAt(entry, from + (to - from) * Util.easeInOut(alpha))
					local hp = headPos(entry)
					for _, r in runnersIn(innerCtx, trapRef.inZone) do
						if not hitOnce[r.id] and (r.root.Position - hp).Magnitude < 5.8 then
							hitOnce[r.id] = true
							innerCtx.hit(r, activator, Vector3.new(dir * 80, 44, 0))
						end
					end
				end)
			end
			local done = 0
			local total = 0
			for i, entry in heads do
				if not plan.use[i] then
					continue
				end
				total += 1
				local slot = if plan.order == 1 then i - 1 elseif plan.order == 2 then #heads - i else 0
				task.spawn(function()
					task.wait(slot * plan.gap)
					local ok, err = pcall(function()
						innerCtx.fx("sound", { id = "Swing", pos = headPos(entry) })
						local start = entry.angle
						sweep(entry, start, -start, plan.speed)
					end)
					if not ok then
						warn("[Traps] pêndulo:", err)
					end
					done += 1
				end)
			end
			local t0 = os.clock()
			while done < total and os.clock() - t0 < 6 do
				task.wait()
			end
		end,
	})
	return trapRef
end

------------------------------------------------------------------------------------------
-- 2. Piso do quiz: ladrilhos A, B e C; a resposta "errada" acende vermelho e despenca
------------------------------------------------------------------------------------------
local function quizFloor(parent: Instance, ctx: Context): Trap
	local cols = { { x = 6.6, letter = "A", color = P.HotPink }, { x = 0, letter = "B", color = P.Sky }, { x = -6.6, letter = "C", color = P.Butter } }
	local rows = 8
	local z0 = L.QuizZ0
	local rowD = (L.QuizZ1 - L.QuizZ0) / rows
	type Tile = { part: BasePart, home: CFrame, color: Color3 }
	local tileList: { Tile } = {}
	local zc = (L.QuizZ0 + L.QuizZ1) / 2
	local zoneCF = CFrame.new(0, Y + 6, zc)
	local zoneSize = Vector3.new(22, 16, L.QuizZ1 - L.QuizZ0 + 2)

	return makeTrap(parent, ctx, {
		id = "ladrilhos",
		name = "Piso do Quiz",
		hint = "a resposta errada some debaixo dos pés",
		zoneCF = zoneCF,
		zoneSize = zoneSize,
		camPos = Vector3.new(26, Y + 26, z0 - 10),
		camLook = Vector3.new(0, Y, zc + 4),
		lampPos = Vector3.new(-13, Y + 3, z0 + 1),
		duration = 2.8,
		build = function(model)
			for r = 0, rows - 1 do
				for ci, col in cols do
					local z = z0 + rowD * (r + 0.5)
					-- tom alternado por fileira: dá para contar as fileiras correndo
					local color = if r % 2 == 0 then col.color else col.color:Lerp(P.White, 0.45)
					local home = CFrame.new(col.x, Y - 0.6, z)
					local tile = Kit.part(model, Vector3.new(6.3, 1.2, rowD - 0.3), home, color, Enum.Material.SmoothPlastic, { Name = "Tile" })
					-- letra pintada no ladrilho
					local sg = Instance.new("SurfaceGui")
					sg.Face = Enum.NormalId.Top
					sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
					sg.PixelsPerStud = 14
					sg.LightInfluence = 0.4
					sg.Parent = tile
					local t = Instance.new("TextLabel")
					t.BackgroundTransparency = 1
					t.AnchorPoint = Vector2.new(0.5, 0.5)
					t.Position = UDim2.fromScale(0.5, 0.5)
					t.Size = UDim2.fromScale(0.6, 0.5)
					t.Text = col.letter
					t.TextScaled = true
					t.TextWrapped = true
					t.TextTransparency = 0.35
					t.TextColor3 = P.Night
					t.Font = Enum.Font.FredokaOne
					t.Rotation = 180
					t.Parent = sg
					local _ = ci
					local entry: Tile = { part = tile, home = home, color = color }
					table.insert(tileList, entry)
				end
			end
		end,
		plan = function(innerCtx)
			-- prioridade: ladrilhos debaixo de quem está no trecho; o resto, uma coluna sorteada por fileira
			local chosen: { [number]: boolean } = {}
			local count = 0
			for _, r in innerCtx.runners() do
				if r.alive and r.root.Parent then
					local p = r.root.Position
					for i, t in tileList do
						local hp = t.home.Position
						if math.abs(p.X - hp.X) <= 3.4 and math.abs(p.Z - hp.Z) <= rowD / 2 + 0.2 and math.abs(p.Y - Y) < 8 then
							if not chosen[i] then
								chosen[i] = true
								count += 1
							end
						end
					end
				end
			end
			-- uma "resposta errada" por fileira: sempre sobra caminho certo
			local rng = Random.new()
			for r = 0, rows - 1 do
				local safe = rng:NextInteger(1, #cols)
				local wrong = if rng:NextNumber() < 0.35 then 2 else 1
				local picked = 0
				for k = 1, #cols do
					local c = (safe + k - 1) % #cols + 1
					if c ~= safe and picked < wrong then
						picked += 1
						local i = r * #cols + c
						if not chosen[i] then
							chosen[i] = true
							count += 1
						end
					end
				end
			end
			local _ = count
			return { chosen = chosen }
		end,
		telegraph = function(plan, on)
			for i in plan.chosen do
				local t = tileList[i]
				t.part.Color = if on then ARMED else t.color
				t.part.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			end
		end,
		act = function(innerCtx, plan, activator)
			innerCtx.fx("sound", { id = "Crumble", pos = zoneCF.Position })
			for i in plan.chosen do
				local t = tileList[i]
				local debris = t.part:Clone()
				debris.Anchored = false
				debris.CanCollide = false
				debris.Parent = Workspace
				debris.AssemblyAngularVelocity = Vector3.new(math.random() * 6 - 3, 0, math.random() * 6 - 3)
				task.delay(3, function()
					debris:Destroy()
				end)
				t.part.Transparency = 1
				t.part.CanCollide = false
				local sg = t.part:FindFirstChildOfClass("SurfaceGui")
				if sg then
					sg.Enabled = false
				end
			end
			for _, r in innerCtx.runners() do
				if r.alive and r.root.Parent then
					local p = r.root.Position
					for i in plan.chosen do
						local hp = tileList[i].home.Position
						if math.abs(p.X - hp.X) <= 3.5 and math.abs(p.Z - hp.Z) <= rowD / 2 + 0.3 and math.abs(p.Y - Y) < 8 then
							innerCtx.hit(r, activator, nil)
							break
						end
					end
				end
			end
			task.wait(2.6)
			for i in plan.chosen do
				local t = tileList[i]
				t.part.CFrame = t.home * CFrame.new(0, -3, 0)
				t.part.Transparency = 0
			end
			Util.animate(0.25, function(alpha)
				for i in plan.chosen do
					local t = tileList[i]
					t.part.CFrame = t.home * CFrame.new(0, -3 * (1 - Util.easeOutBack(alpha)), 0)
				end
			end)
			for i in plan.chosen do
				local t = tileList[i]
				t.part.CFrame = t.home
				t.part.CanCollide = true
				local sg = t.part:FindFirstChildOfClass("SurfaceGui")
				if sg then
					sg.Enabled = true
				end
			end
		end,
	})
end

------------------------------------------------------------------------------------------
-- 3. Ventiladores: três ventiladores de palco gigantes sopram quem está na passarela
------------------------------------------------------------------------------------------
local function fans(parent: Instance, ctx: Context): Trap
	local zc = (L.FansZ0 + L.FansZ1) / 2
	local zoneCF = CFrame.new(0, Y + 6, zc + 1)
	local zoneSize = Vector3.new(16, 16, L.FansZ1 - L.FansZ0 - 2)
	local zs = { L.FansZ0 + 16, L.FansZ0 + 36, L.FansZ0 + 56 }
	local frameColors = { P.Lilac, P.Pink, P.Sky }
	local turbines: { Model } = {}
	local cages: { { part: BasePart, color: Color3 } } = {}
	local trapRef: Trap

	trapRef = makeTrap(parent, ctx, {
		id = "vento",
		name = "Ventiladores",
		hint = "a ventania joga quem está na passarela para fora",
		zoneCF = zoneCF,
		zoneSize = zoneSize,
		camPos = Vector3.new(26, Y + 14, L.FansZ0 - 4),
		camLook = Vector3.new(-4, Y + 2, zc + 4),
		lampPos = Vector3.new(7.5, Y + 3, L.FansZ0 + 3),
		duration = 3.0,
		build = function(model)
			for i, z in zs do
				local cx = -17
				local cy = Y + 5
				local axis = CFrame.new(cx, cy, z) * CFrame.Angles(0, 0, 0) -- eixo X: o vento sai para +X
				-- pé: coluna até o fosso e garfo
				Kit.column(model, cy - 7 - FLOOR_Y, 2.4, Vector3.new(cx - 1, FLOOR_Y, z), P.Graphite, Enum.Material.Metal)
				for _, dz in { -7.6, 7.6 } do
					Kit.part(model, Vector3.new(1.2, 8, 1.2), CFrame.new(cx - 1, cy - 3.5, z + dz), P.Graphite, Enum.Material.Metal)
				end
				Kit.part(model, Vector3.new(1.2, 1.2, 16.4), CFrame.new(cx - 1, cy - 7, z), P.Graphite, Enum.Material.Metal)
				-- aro da gaiola (cilindro fino e largo) e motor atrás
				Kit.ring(model, axis, 7.4, 1.3, frameColors[i], Enum.Material.SmoothPlastic, 18)
				for _, seg in Kit.ring(model, axis * CFrame.new(0.8, 0, 0), 7.4, 0.45, frameColors[i], Enum.Material.Neon, 18) do
					seg.CastShadow = false
					table.insert(cages, { part = seg, color = frameColors[i] })
				end
				-- grade de trás e anel do motor
				Kit.ring(model, axis * CFrame.new(-1.2, 0, 0), 6.6, 0.3, P.White, Enum.Material.Metal, 14)
				Kit.cyl(model, 3.4, 5, axis * CFrame.new(-2.2, 0, 0), P.Graphite, Enum.Material.Metal, { CanCollide = false })
				-- grade da frente: raios finos
				for k = 0, 5 do
					local a = k * math.pi / 6
					local d = Vector3.new(0, math.cos(a), math.sin(a)) * 7.2
					Kit.tube(model, Vector3.new(cx + 0.7, cy, z) - d, Vector3.new(cx + 0.7, cy, z) + d, 0.14, P.White, Enum.Material.Metal, { CanCollide = false, CastShadow = false })
				end
				-- hélice: o cliente gira (atributo Spin); acelera durante a rajada
				local fan = Instance.new("Model")
				fan.Name = "Fan"
				local hub = Kit.ball(fan, 2.4, Vector3.new(cx + 0.2, cy, z), P.Butter, Enum.Material.SmoothPlastic, { Name = "Hub" })
				for b = 0, 2 do
					Kit.part(fan, Vector3.new(0.4, 5.6, 2.6), CFrame.new(cx + 0.1, cy, z) * CFrame.Angles(b * math.pi * 2 / 3, 0, 0) * CFrame.new(0, 3.4, 0) * CFrame.Angles(0, math.rad(22), 0), P.White, Enum.Material.SmoothPlastic, { Name = "Blade" })
				end
				fan.PrimaryPart = hub
				fan:SetAttribute("Spin", Vector3.new(90, 0, 0))
				noCollide(fan)
				fan.Parent = model
				table.insert(turbines, fan)

				local emitter = Instance.new("ParticleEmitter")
				emitter.Name = "Gust"
				emitter.Enabled = false
				emitter.Rate = 60
				emitter.Lifetime = NumberRange.new(0.6, 1)
				emitter.Speed = NumberRange.new(40, 55)
				emitter.SpreadAngle = Vector2.new(14, 18)
				emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 2.2) })
				emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
				emitter.Color = ColorSequence.new(P.White, frameColors[i])
				emitter.LightEmission = 0.4
				emitter.EmissionDirection = Enum.NormalId.Right
				emitter.Parent = hub
			end
		end,
		plan = function()
			-- três jeitos de soprar: uma rajada longa, duas médias ou três trancos curtos
			local rng = Random.new()
			local kind = rng:NextInteger(1, 3)
			local gusts: { number } = if kind == 1
				then { rng:NextNumber(1.5, 2.3) }
				elseif kind == 2 then { rng:NextNumber(0.8, 1.1), rng:NextNumber(0.8, 1.1) }
				else { 0.45, 0.45, 0.55 }
			return { gusts = gusts, pause = rng:NextNumber(0.35, 0.7) }
		end,
		telegraph = function(_, on)
			for _, fan in turbines do
				fan:SetAttribute("Spin", Vector3.new(if on then 360 else 90, 0, 0))
			end
			for _, c in cages do
				c.part.Color = if on then ARMED else c.color
			end
		end,
		act = function(innerCtx, plan, activator)
			local dir = Vector3.new(1, 0, 0)
			local credited: { [string]: boolean } = {}
			local pushed: { [BasePart]: boolean } = {}
			local function setBlowing(on: boolean)
				for _, fan in turbines do
					fan:SetAttribute("Spin", Vector3.new(if on then 900 else 200, 0, 0))
					local hub = fan.PrimaryPart
					local e = hub and hub:FindFirstChild("Gust")
					if e and e:IsA("ParticleEmitter") then
						e.Enabled = on
					end
				end
			end
			for gi, duration in plan.gusts :: { number } do
			if gi > 1 then
				setBlowing(false)
				for root in pushed do
					Gust.stop(root)
					pushed[root] = nil
				end
				task.wait(plan.pause)
			end
			setBlowing(true)
			innerCtx.fx("wind", { trap = "vento", dir = dir, duration = duration, center = zoneCF.Position, size = zoneSize })
			Util.animate(duration, function()
				local inside: { [BasePart]: boolean } = {}
				for _, r in runnersIn(innerCtx, trapRef.inZone) do
					if not credited[r.id] then
						credited[r.id] = true
						innerCtx.hit(r, activator, nil) -- só crédito; o empurrão do jogador é feito no cliente dele
					end
					if r.kind == "bot" and r.root.Parent then
						inside[r.root] = true
						pushed[r.root] = true
						Gust.push(r.root, dir, 34)
					end
				end
				for root in pushed do
					if not inside[root] then
						Gust.stop(root)
						pushed[root] = nil
					end
				end
			end)
			end
			for root in pushed do
				Gust.stop(root)
			end
			for _, fan in turbines do
				fan:SetAttribute("Spin", Vector3.new(90, 0, 0))
				local hub = fan.PrimaryPart
				local e = hub and hub:FindFirstChild("Gust")
				if e and e:IsA("ParticleEmitter") then
					e.Enabled = false
				end
			end
		end,
	})
	return trapRef
end

------------------------------------------------------------------------------------------
-- 4. Claquetes: claquetes gigantes saem das laterais e batem — "corta!"
------------------------------------------------------------------------------------------
local function clappers(parent: Instance, ctx: Context): Trap
	local z0 = L.ClapZ0
	local list = {
		{ z = z0 + 12, side = 1 },
		{ z = z0 + 28, side = -1 },
		{ z = z0 + 44, side = 1 },
		{ z = z0 + 60, side = -1 },
	}
	type Clap = { model: Model, stick: Model, side: number, z: number, stripe: BasePart }
	local claps: { Clap } = {}
	local zc = (L.ClapZ0 + L.ClapZ1) / 2
	local zoneCF = CFrame.new(0, Y + 6, zc)
	local zoneSize = Vector3.new(26, 16, L.ClapZ1 - L.ClapZ0)
	local RETRACT = 16.5
	local EXTEND = 2
	local BX, BY, BZ = 10, 6.4, 1.6 -- a claquete é uma placa em pé, de frente para a pista
	local OPEN = math.rad(26) -- batedor aberto (pronto para "bater")
	local SLATE = Color3.fromRGB(38, 34, 46)
	local HEAVY = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
	local CHALK = Font.new("rbxasset://fonts/families/PermanentMarker.json")

	local function bodyAt(c: Clap, x: number): CFrame
		return CFrame.new(x, Y + BY / 2 + 0.6, c.z) * CFrame.Angles(0, math.rad(90), 0)
	end
	-- o batedor gira na dobradiça (ponta da placa); `a` = abertura em radianos
	local function stickAt(c: Clap, body: CFrame, a: number): CFrame
		local hingeX = c.side * BX / 2
		return body * CFrame.new(hingeX, BY / 2 + 1.1, 0) * CFrame.Angles(0, 0, c.side * -a) * CFrame.new(-hingeX, 0, 0)
	end
	local function place(c: Clap, x: number, a: number)
		local b = bodyAt(c, x)
		c.model:PivotTo(b)
		c.stick:PivotTo(stickAt(c, b, a))
	end

	local function chalkText(parent: Instance, text: string, pos: UDim2, size: UDim2, font: Font, align: Enum.TextXAlignment?)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = pos
		t.Size = size
		t.Text = text
		t.TextScaled = true
		t.TextWrapped = true
		t.TextXAlignment = align or Enum.TextXAlignment.Center
		t.TextColor3 = P.Cream
		t.FontFace = font
		t.Parent = parent
		return t
	end
	local function chalkLine(parent: Instance, pos: UDim2, size: UDim2)
		local line = Instance.new("Frame")
		line.BackgroundColor3 = P.Cream
		line.BorderSizePixel = 0
		line.Position = pos
		line.Size = size
		line.Parent = parent
	end

	local trapRef: Trap
	trapRef = makeTrap(parent, ctx, {
		id = "pistoes",
		name = "Claquetes",
		hint = "claquetes gigantes saem das laterais e empurram",
		zoneCF = zoneCF,
		zoneSize = zoneSize,
		camPos = Vector3.new(30, Y + 24, z0 - 6),
		camLook = Vector3.new(0, Y, zc + 4),
		lampPos = Vector3.new(-13, Y + 3, z0 + 1),
		duration = 2.2,
		build = function(model)
			for idx, p in list do
				-- trilho de onde a claquete desliza: dois tubos de aço sobre o vão, coluna e fita acesa
				local railY = Y - 0.2
				for _, dz in { -2.2, 2.2 } do
					Kit.tube(model, Vector3.new(p.side * 10.8, railY, p.z + dz), Vector3.new(p.side * 24, railY, p.z + dz), 0.7, P.Steel, Enum.Material.Metal, { CanCollide = false })
				end
				Kit.deco(model, Vector3.new(13, 0.25, 0.5), CFrame.new(p.side * 17.4, railY + 0.4, p.z), P.HotPink, Enum.Material.Neon)
				Kit.column(model, railY - 0.4 - FLOOR_Y, 2.2, Vector3.new(p.side * 22, FLOOR_Y, p.z), P.Graphite, Enum.Material.Metal, { CanCollide = false })
				-- batente no fim do trilho, com lâmpadas
				Kit.part(model, Vector3.new(1.4, 3, 6.4), CFrame.new(p.side * 24.4, Y + 1.3, p.z), P.Graphite, Enum.Material.Metal, { CanCollide = false })
				Kit.bulbs(model, Vector3.new(p.side * 24.4, Y + 3, p.z - 2.6), Vector3.new(p.side * 24.4, Y + 3, p.z + 2.6), 1.3, P.Butter, 0.6)

				local m = Instance.new("Model")
				m.Name = "Claquete"
				local stick = Instance.new("Model")
				stick.Name = "Batedor"
				local c: Clap = { model = m, stick = stick, side = p.side, z = p.z, stripe = nil :: any }
				local cf = bodyAt(c, p.side * RETRACT)
				-- corpo: lousa grafite com moldura e campos escritos a giz
				local body = Kit.part(m, Vector3.new(BX, BY, BZ), cf, SLATE, Enum.Material.SmoothPlastic, { Name = "Body" })
				local sg = Instance.new("SurfaceGui")
				sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				sg.PixelsPerStud = 30
				sg.LightInfluence = 0.2
				sg.Face = if p.side > 0 then Enum.NormalId.Front else Enum.NormalId.Back
				sg.Parent = body
				local frame = Instance.new("Frame")
				frame.BackgroundTransparency = 1
				frame.Position = UDim2.fromScale(0.04, 0.06)
				frame.Size = UDim2.fromScale(0.92, 0.88)
				frame.Parent = sg
				local stroke = Instance.new("UIStroke")
				stroke.Color = P.Cream
				stroke.Thickness = 4
				stroke.Parent = frame
				chalkText(frame, "TOMA MEU LUGAR", UDim2.fromScale(0.04, 0.03), UDim2.fromScale(0.92, 0.2), HEAVY)
				chalkLine(frame, UDim2.fromScale(0, 0.25), UDim2.new(1, 0, 0, 3))
				local fields = {
					{ "CENA", tostring(idx) },
					{ "TAKE", tostring(math.random(2, 13)) },
					{ "ROLO", "0" .. tostring(idx + 3) },
				}
				for k, fld in fields do
					local x0 = (k - 1) / 3
					chalkText(frame, fld[1], UDim2.fromScale(x0 + 0.02, 0.28), UDim2.fromScale(0.3, 0.12), HEAVY)
					chalkText(frame, fld[2], UDim2.fromScale(x0 + 0.02, 0.4), UDim2.fromScale(0.3, 0.3), CHALK)
					if k > 1 then
						chalkLine(frame, UDim2.fromScale(x0, 0.25), UDim2.new(0, 3, 0.48, 0))
					end
				end
				chalkLine(frame, UDim2.fromScale(0, 0.73), UDim2.new(1, 0, 0, 3))
				chalkText(frame, "DIREÇÃO: TELÃO      CÂM. " .. tostring(idx), UDim2.fromScale(0.05, 0.77), UDim2.fromScale(0.9, 0.18), HEAVY, Enum.TextXAlignment.Left)
				-- barra fixa listrada (logo acima da lousa) e batedor listrado articulado
				local function stripes(into: Instance, base: CFrame, shift: number)
					local n = 6
					for k = 0, n - 1 do
						local col = if (k + shift) % 2 == 0 then P.White else P.HotPink
						Kit.part(into, Vector3.new(BX / n, 1.1, BZ + 0.05), base * CFrame.new(-BX / 2 + BX / (2 * n) + k * BX / n, 0, 0), col, Enum.Material.SmoothPlastic, { Name = "Stripe", CanCollide = false })
					end
				end
				stripes(m, cf * CFrame.new(0, BY / 2 + 0.55, 0), 0)
				stripes(stick, cf * CFrame.new(0, BY / 2 + 1.65, 0), 1)
				Kit.cyl(stick, BZ + 0.4, 1.1, cf * CFrame.new(p.side * BX / 2, BY / 2 + 1.1, 0) * CFrame.Angles(0, math.rad(90), 0), P.Steel, Enum.Material.Metal, { Name = "Hinge", CanCollide = false })
				-- contorno aceso atrás da placa (fica vermelho antes de agir)
				local stripe = Kit.part(m, Vector3.new(BX + 0.8, BY + 0.8, 0.5), cf * CFrame.new(0, 0, p.side * 0.65), P.HotPink, Enum.Material.Neon, { Name = "Edge", CastShadow = false })
				c.stripe = stripe
				-- carrinho que corre no trilho
				Kit.part(m, Vector3.new(6, 0.8, 2.4), cf * CFrame.new(0, -BY / 2 - 0.4, 0), P.Graphite, Enum.Material.Metal, { Name = "Cart" })
				m.PrimaryPart = body
				for _, d in m:GetDescendants() do
					if d:IsA("BasePart") and d ~= body then
						d.CanCollide = false
					end
				end
				m.Parent = model
				-- o batedor é irmão do corpo (não filho): assim o PivotTo do corpo não arrasta as peças dele
				-- e o pivô do batedor nunca fica velho. Ele é posicionado sempre de forma absoluta.
				for _, d in stick:GetDescendants() do
					if d:IsA("BasePart") then
						d.CanCollide = false
						d.CanQuery = false
						d.CanTouch = false
					end
				end
				stick.Parent = model
				stick.WorldPivot = cf * CFrame.new(0, BY / 2 + 1.1, 0)
				c.stick:PivotTo(stickAt(c, cf, OPEN))
				table.insert(claps, c)
			end
		end,
		plan = function()
			-- algumas claquetes batem, outras não; a ordem e o intervalo entre elas mudam
			local rng = Random.new()
			local use: { [number]: boolean } = {}
			local any = false
			for i in claps do
				if rng:NextNumber() < 0.62 then
					use[i] = true
					any = true
				end
			end
			if not any then
				use[rng:NextInteger(1, #claps)] = true
			end
			local delays: { [number]: number } = {}
			local mode = rng:NextInteger(1, 3) -- 1 em onda, 2 todas juntas, 3 fora de ordem
			for i in claps do
				delays[i] = if mode == 1 then (i - 1) * 0.22 elseif mode == 2 then 0 else rng:NextNumber(0, 0.9)
			end
			return { use = use, delays = delays }
		end,
		telegraph = function(plan, on)
			for i, c in claps do
				if not plan.use[i] then
					continue
				end
				c.stripe.Color = if on then ARMED else P.HotPink
				place(c, c.side * (if on then RETRACT + 1.4 else RETRACT), if on then OPEN * 1.6 else OPEN)
			end
		end,
		act = function(innerCtx, plan, activator)
			local hitOnce: { [string]: boolean } = {}
			local done = 0
			local total = 0
			for i, c in claps do
				if not plan.use[i] then
					continue
				end
				total += 1
				task.spawn(function()
					task.wait(plan.delays[i])
					local ok, err = pcall(function()
						innerCtx.fx("sound", { id = "Piston", pos = Vector3.new(c.side * 10, Y + 3, c.z) })
						local lastX = c.side * RETRACT
						Util.animate(0.16, function(alpha)
							local x = c.side * (RETRACT + (EXTEND - RETRACT) * alpha)
							place(c, x, OPEN * 1.6 * (1 - alpha))
							-- varredura: pega quem ficou entre a posição anterior e a atual da placa
							local lo = math.min(lastX, x) - 2
							local hi = math.max(lastX, x) + 2
							lastX = x
							for _, r in runnersIn(innerCtx, trapRef.inZone) do
								local rp = r.root.Position
								local rel = rp - Vector3.new(x, Y + 3, c.z)
								if not hitOnce[r.id] and rp.X >= lo and rp.X <= hi and math.abs(rel.Z) < BX / 2 + 1 and rel.Y > -5 and rel.Y < 6 then
									hitOnce[r.id] = true
									innerCtx.hit(r, activator, Vector3.new(-c.side * 88, 34, 0))
								end
							end
						end)
						task.wait(0.35)
						Util.animate(0.7, function(alpha)
							place(c, c.side * (EXTEND + (RETRACT - EXTEND) * Util.easeInOut(alpha)), OPEN * alpha)
						end)
					end)
					if not ok then
						warn("[Traps] claquete:", err)
						place(c, c.side * RETRACT, OPEN)
					end
					done += 1
				end)
			end
			local t0 = os.clock()
			while done < total and os.clock() - t0 < 6 do
				task.wait()
			end
		end,
	})
	return trapRef
end

------------------------------------------------------------------------------------------
-- 5. A Roleta: o chão é uma roleta de programa de auditório; o ponteiro gira baixo e rápido
------------------------------------------------------------------------------------------
local function wheel(parent: Instance, ctx: Context): Trap
	local center = Vector3.new(0, Y, L.WheelZ)
	local R = L.WheelR
	local barModel: Model
	local stripe: BasePart
	local angle = 0
	local zoneCF = CFrame.new(center + Vector3.new(0, 6, 0))
	local zoneSize = Vector3.new(2 * R + 6, 16, 2 * R + 6)

	local function setAngle(a: number)
		angle = a
		barModel:PivotTo(CFrame.new(center + Vector3.new(0, 1.6, 0)) * CFrame.Angles(0, a, 0))
	end

	local trapRef: Trap
	trapRef = makeTrap(parent, ctx, {
		id = "varredor",
		name = "A Roleta",
		hint = "o ponteiro gira baixo: quem não pular, voa",
		zoneCF = zoneCF,
		zoneSize = zoneSize,
		camPos = Vector3.new(40, Y + 30, L.WheelZ - 34),
		camLook = Vector3.new(0, Y, L.WheelZ),
		lampPos = Vector3.new(-10, Y + 3, L.WheelZ - R - 4),
		duration = 3.8,
		build = function(model)
			-- disco (colisão) com borda dourada
			Kit.cyl(model, 3, 2 * R, CFrame.new(center + Vector3.new(0, -1.5, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Cream, Enum.Material.SmoothPlastic, { Name = "WheelDisc" })
			Kit.cyl(model, 2.4, 2 * R + 1.4, CFrame.new(center + Vector3.new(0, -1.9, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Gold, Enum.Material.Metal, { Name = "WheelRim", CanCollide = false })
			-- fatias coloridas (cosméticas, por cima do disco)
			local colors = { P.HotPink, P.Butter, P.Mint, P.Sky, P.Lilac, P.Pink }
			local n = 18
			for i = 0, n - 1 do
				local a0 = i / n * math.pi * 2
				local a1 = (i + 1) / n * math.pi * 2
				local rr = R - 0.6
				local p0 = center + Vector3.new(0, 0.05, 0)
				local p1 = p0 + Vector3.new(math.cos(a0) * rr, 0, math.sin(a0) * rr)
				local p2 = p0 + Vector3.new(math.cos(a1) * rr, 0, math.sin(a1) * rr)
				for _, w in Kit.triangle(model, p0, p1, p2, 0.1, colors[i % #colors + 1], Enum.Material.SmoothPlastic) do
					w.CanCollide = false
					w.CanQuery = false
					w.CanTouch = false
					w.CastShadow = false
				end
				-- pino dourado na borda de cada fatia
				Kit.ball(model, 0.9, p1 + Vector3.new(0, 0.4, 0), P.Gold, Enum.Material.Metal, { CanCollide = false })
			end
			-- miolo: cilindro com estrela
			Kit.cyl(model, 3.4, 8, CFrame.new(center + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Night, Enum.Material.SmoothPlastic, { Name = "Hub" })
			Kit.cyl(model, 0.4, 8.4, CFrame.new(center + Vector3.new(0, 2.9, 0)) * CFrame.Angles(0, 0, math.rad(90)), P.Butter, Enum.Material.Neon, { CanCollide = false, CastShadow = false })
			-- ponteiro: viga listrada com seta na ponta
			barModel = Instance.new("Model")
			barModel.Name = "Bar"
			local pivot = Kit.part(barModel, Vector3.new(1, 1, 1), CFrame.new(center + Vector3.new(0, 1.6, 0)), P.White, nil, { Name = "Pivot", Transparency = 1 })
			local beamLen = 2 * R - 2
			for k = 0, 11 do
				local x = -beamLen / 2 + beamLen / 24 + k * beamLen / 12
				Kit.part(barModel, Vector3.new(beamLen / 12, 1.5, 1.5), pivot.CFrame * CFrame.new(x, 0, 0), if k % 2 == 0 then P.HotPink else P.White, Enum.Material.SmoothPlastic, { Name = "Beam" })
			end
			stripe = Kit.part(barModel, Vector3.new(beamLen, 0.4, 1.6), pivot.CFrame * CFrame.new(0, 0.85, 0), P.Butter, Enum.Material.Neon, { Name = "Stripe", CastShadow = false })
			for _, sx in { -1, 1 } do
				local tip = pivot.CFrame * CFrame.new(sx * (beamLen / 2 + 0.6), 0, 0)
				Kit.wedge(barModel, Vector3.new(1.5, 1.5, 2.4), tip * CFrame.Angles(0, sx * math.rad(-90), 0) * CFrame.Angles(math.rad(90), 0, 0), P.Butter, Enum.Material.SmoothPlastic, { Name = "Arrow" })
			end
			barModel.PrimaryPart = pivot
			noCollide(barModel)
			barModel.Parent = model
			setAngle(math.rad(90)) -- em repouso, o ponteiro fica ao longo do caminho (não bloqueia)
		end,
		plan = function()
			-- sentido, número de meias-voltas e velocidade sorteados; às vezes para no meio e volta
			local rng = Random.new()
			local halves = rng:NextInteger(2, 4)
			return {
				dir = if rng:NextNumber() < 0.5 then -1 else 1,
				halves = halves,
				time = halves * rng:NextNumber(0.62, 0.95),
				reverse = rng:NextNumber() < 0.3,
			}
		end,
		telegraph = function(_, on)
			stripe.Color = if on then ARMED else P.Butter
		end,
		act = function(innerCtx, plan, activator)
			local hitOnce: { [string]: boolean } = {}
			local from = angle
			-- sempre um número inteiro de meias-voltas: termina de novo ao longo do caminho
			local to = angle + plan.dir * plan.halves * math.pi
			innerCtx.fx("sound", { id = "Sweep", pos = center })
			Util.animate(plan.time, function(alpha)
				local a = Util.easeInOut(alpha)
				if plan.reverse then
					-- vai até a metade, hesita e volta pelo mesmo caminho (pega quem pulou cedo demais)
					a = if alpha < 0.5 then Util.easeInOut(alpha * 2) * 0.5 else 0.5 - Util.easeInOut((alpha - 0.5) * 2) * 0.5
				end
				setAngle(from + (to - from) * a)
				local dir = barModel:GetPivot().XVector
				for _, r in runnersIn(innerCtx, trapRef.inZone) do
					local p = r.root.Position
					local rel = Vector3.new(p.X - center.X, 0, p.Z - center.Z)
					if rel.Magnitude < R and not hitOnce[r.id] then
						local along = rel:Dot(dir)
						local perp = (rel - dir * along).Magnitude
						local footY = p.Y - 3
						if perp < 1.9 and footY < Y + 2.3 then
							hitOnce[r.id] = true
							local tangent = Vector3.new(rel.Z, 0, -rel.X)
							if tangent.Magnitude < 0.01 then
								tangent = Vector3.new(1, 0, 0)
							end
							innerCtx.hit(r, activator, tangent.Unit * 76 + Vector3.new(0, 40, 0))
						end
					end
				end
			end)
			setAngle(math.rad(90) + math.floor((angle - math.rad(90)) / math.pi + 0.5) * math.pi)
		end,
	})
	return trapRef
end

function Traps.build(parent: Instance, ctx: Context): { Trap }
	return {
		microphones(parent, ctx),
		quizFloor(parent, ctx),
		fans(parent, ctx),
		clappers(parent, ctx),
		wheel(parent, ctx),
	}
end

return Traps

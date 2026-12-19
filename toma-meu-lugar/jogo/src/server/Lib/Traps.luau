--!strict
-- As cinco armadilhas do observatório. Cada uma: monta as peças, avisa (brilho vermelho + som)
-- e só então age. Quem decide quem foi atingido é sempre o servidor.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Gust = require(ReplicatedStorage.Shared.Gust)
local MapBuilder = require(script.Parent.MapBuilder)
local RunnerTypes = require(script.Parent.Runner)
local Util = require(script.Parent.Util)

type Runner = RunnerTypes.Runner

local C = Config.Colors
local Y = Config.Course.BaseY
local part = MapBuilder.part

export type Context = {
	runners: () -> { Runner },
	hit: (runner: Runner, activator: Player?, velocity: Vector3?) -> (),
	fx: (kind: string, data: { [string]: any }) -> (),
}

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
	activate: (activator: Player?) -> boolean,
	inZone: (pos: Vector3) -> boolean,
}

local Traps = {}

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function lampAt(parent: Instance, pos: Vector3): BasePart
	local post = part(parent, {
		Name = "LampPost",
		Size = Vector3.new(0.8, 6, 0.8),
		CFrame = CFrame.new(pos - Vector3.new(0, 3, 0)),
		Color = C.Brass,
		Material = Enum.Material.Metal,
		CanCollide = false,
	})
	local lamp = part(parent, {
		Name = "Lamp",
		Size = Vector3.new(2.2, 2.2, 2.2),
		CFrame = CFrame.new(pos + Vector3.new(0, 0.6, 0)),
		Color = C.Teal,
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Ball,
		CanCollide = false,
		CastShadow = false,
	})
	local light = Instance.new("PointLight")
	light.Name = "Glow"
	light.Color = C.Teal
	light.Range = 14
	light.Brightness = 2
	light.Shadows = false
	light.Parent = lamp
	local _ = post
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

	local function activate(activator: Player?): boolean
		if trap.busy or now() < trap.readyAt then
			return false
		end
		trap.busy = true
		if activator then
			trap.lastEcoUse = now()
		end
		local plan = spec.plan(ctx)
		trap.readyAt = now() + Config.Trap.TelegraphSeconds + spec.duration + Config.Trap.CooldownSeconds
		model:SetAttribute("ReadyAt", trap.readyAt)
		task.spawn(function()
			setLamp(lamp, C.Danger)
			ctx.fx("telegraph", { trap = spec.id, by = if activator then activator.DisplayName else "" })
			spec.telegraph(plan, true)
			task.wait(Config.Trap.TelegraphSeconds)
			spec.telegraph(plan, false)
			ctx.fx("trapAct", { trap = spec.id })
			local ok, err = pcall(spec.act, ctx, plan, activator)
			if not ok then
				warn(`[Traps] {spec.id} falhou: {err}`)
			end
			setLamp(lamp, C.Amber)
			trap.busy = false
			task.delay(math.max(0, trap.readyAt - now()), function()
				if not trap.busy and now() >= trap.readyAt then
					setLamp(lamp, C.Teal)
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

------------------------------------------------------------------------------------------
-- 1. Pêndulos do relógio: três martelos de bronze que atravessam a passarela
------------------------------------------------------------------------------------------
local function pendulums(parent: Instance, ctx: Context): Trap
	local zs = { 38, 60, 82 }
	local pivotY = Y + 24
	local arm = 20
	local rest = math.rad(75)
	local heads: { { model: Model, pivot: CFrame, angle: number } } = {}

	local zoneCF = CFrame.new(0, Y + 6, 60)
	local zoneSize = Vector3.new(26, 16, 84)

	local function poseAt(entry: { model: Model, pivot: CFrame, angle: number }, angle: number)
		entry.angle = angle
		entry.model:PivotTo(entry.pivot * CFrame.Angles(0, 0, angle))
	end

	local function headPos(entry: { model: Model, pivot: CFrame, angle: number }): Vector3
		return (entry.pivot * CFrame.Angles(0, 0, entry.angle) * CFrame.new(0, -arm, 0)).Position
	end

	local trapRef: Trap
	trapRef = makeTrap(parent, ctx, {
		id = "pendulos",
		name = "Pêndulos",
		hint = "três martelos atravessam a passarela",
		zoneCF = zoneCF,
		zoneSize = zoneSize,
		camPos = Vector3.new(30, Y + 20, 34),
		camLook = Vector3.new(0, Y + 4, 62),
		lampPos = Vector3.new(11, Y + 2, 24),
		duration = 2.1,
		build = function(model)
			for _, z in zs do
				-- pórtico de pedra
				for _, dz in { -4.6, 4.6 } do
					for _, x in { -14, 14 } do
						part(model, {
							Name = "Pillar",
							Size = Vector3.new(2.4, 27, 2.4),
							CFrame = CFrame.new(x, Y + 13.5, z + dz),
							Color = C.Stone,
							Material = Enum.Material.Limestone,
						})
					end
					part(model, {
						Name = "Beam",
						Size = Vector3.new(30, 2, 2.4),
						CFrame = CFrame.new(0, Y + 26, z + dz),
						Color = C.Brass,
						Material = Enum.Material.Metal,
					})
				end
				part(model, {
					Name = "Axle",
					Size = Vector3.new(1.4, 1.4, 10),
					CFrame = CFrame.new(0, pivotY, z),
					Color = C.Ink,
					Material = Enum.Material.Metal,
				})

				local pend = Instance.new("Model")
				pend.Name = "Pendulum"
				local pivotCF = CFrame.new(0, pivotY, z)
				local pivotPart = part(pend, {
					Name = "Pivot",
					Size = Vector3.new(1, 1, 1),
					CFrame = pivotCF,
					Transparency = 1,
					CanCollide = false,
				})
				part(pend, {
					Name = "Arm",
					Size = Vector3.new(0.9, arm, 0.9),
					CFrame = pivotCF * CFrame.new(0, -arm / 2, 0),
					Color = C.Brass,
					Material = Enum.Material.Metal,
					CanCollide = false,
				})
				local head = part(pend, {
					Name = "Head",
					Size = Vector3.new(7, 7, 7),
					CFrame = pivotCF * CFrame.new(0, -arm, 0),
					Color = C.Brass,
					Material = Enum.Material.Metal,
					Shape = Enum.PartType.Ball,
					CanCollide = false,
				})
				local band = part(pend, {
					Name = "Band",
					Size = Vector3.new(1, 7.4, 7.4),
					CFrame = pivotCF * CFrame.new(0, -arm, 0) * CFrame.Angles(0, math.rad(90), 0),
					Color = C.Teal,
					Material = Enum.Material.Neon,
					Shape = Enum.PartType.Cylinder,
					CanCollide = false,
					CastShadow = false,
				})
				band.Name = "Band"
				-- rastro no martelo: o movimento fica legível mesmo de longe
				local a0 = Instance.new("Attachment")
				a0.Position = Vector3.new(0, 2.5, 0)
				a0.Parent = head
				local a1 = Instance.new("Attachment")
				a1.Position = Vector3.new(0, -2.5, 0)
				a1.Parent = head
				local trail = Instance.new("Trail")
				trail.Attachment0 = a0
				trail.Attachment1 = a1
				trail.Lifetime = 0.25
				trail.Color = ColorSequence.new(C.Amber, C.Danger)
				trail.Transparency = NumberSequence.new(0.2, 1)
				trail.LightEmission = 0.8
				trail.Parent = head
				pend.PrimaryPart = pivotPart
				pend.Parent = model
				local entry = { model = pend, pivot = pivotCF, angle = 0 }
				table.insert(heads, entry)
				poseAt(entry, rest)
			end
		end,
		plan = function()
			return {}
		end,
		telegraph = function(_, on)
			for _, entry in heads do
				local band = entry.model:FindFirstChild("Band")
				if band and band:IsA("BasePart") then
					band.Color = if on then C.Danger else C.Teal
				end
				-- recua um pouco antes do golpe: antecipação que dá para ver
				poseAt(entry, if on then rest + math.rad(8) else rest)
			end
		end,
		act = function(innerCtx, _, activator)
			local hitOnce: { [string]: boolean } = {}
			local function sweep(entry: { model: Model, pivot: CFrame, angle: number }, from: number, to: number, duration: number)
				local dir = if to < from then -1 else 1
				Util.animate(duration, function(alpha)
					local t = Util.easeInOut(alpha)
					poseAt(entry, from + (to - from) * t)
					local hp = headPos(entry)
					for _, r in runnersIn(innerCtx, trapRef.inZone) do
						if not hitOnce[r.id] and (r.root.Position - hp).Magnitude < 5.6 then
							hitOnce[r.id] = true
							innerCtx.hit(r, activator, Vector3.new(dir * 80, 44, 0))
						end
					end
				end)
			end
			local done = 0
			for i, entry in heads do
				task.spawn(function()
					task.wait((i - 1) * 0.16)
					innerCtx.fx("sound", { id = "Swing", pos = entry.pivot.Position - Vector3.new(0, arm, 0) })
					sweep(entry, rest + math.rad(8), -rest, 0.8)
					task.wait(0.12)
					sweep(entry, -rest, rest, 0.95)
					done += 1
				end)
			end
			while done < #heads do
				task.wait()
			end
		end,
	})
	return trapRef
end

------------------------------------------------------------------------------------------
-- 2. Ladrilhos traiçoeiros: parte do piso some debaixo de quem está em cima
------------------------------------------------------------------------------------------
local function tiles(parent: Instance, ctx: Context): Trap
	local cols = { -6, -2, 2, 6 }
	local rows = 8
	local z0 = 106
	local tileList: { { part: BasePart, home: CFrame, color: Color3, material: Enum.Material } } = {}
	local zoneCF = CFrame.new(0, Y + 6, 138)
	local zoneSize = Vector3.new(20, 16, 66)

	return makeTrap(parent, ctx, {
		id = "ladrilhos",
		name = "Ladrilhos",
		hint = "o chão some debaixo de quem está em cima",
		zoneCF = zoneCF,
		zoneSize = zoneSize,
		camPos = Vector3.new(24, Y + 26, 116),
		camLook = Vector3.new(0, Y, 140),
		lampPos = Vector3.new(11, Y + 2, 108),
		duration = 2.8,
		build = function(model)
			for r = 0, rows - 1 do
				for ci, x in cols do
					local z = z0 + 4 + r * 8
					local checker = (r + ci) % 2 == 0
					local color = if checker then C.Cream else C.TealDeep
					local material = if checker then Enum.Material.Marble else Enum.Material.Slate
					local home = CFrame.new(x, Y - 0.6, z)
					local tile = part(model, {
						Name = "Tile",
						Size = Vector3.new(3.85, 1.2, 7.85),
						CFrame = home,
						Color = color,
						Material = material,
					})
					table.insert(tileList, { part = tile, home = home, color = color, material = material })
				end
			end
		end,
		plan = function(innerCtx)
			-- prioridade: ladrilhos debaixo de quem está no trecho; o resto, sorteado
			local chosen: { [number]: boolean } = {}
			local count = 0
			for _, r in innerCtx.runners() do
				if r.alive and r.root.Parent then
					local p = r.root.Position
					for i, t in tileList do
						local hp = t.home.Position
						if math.abs(p.X - hp.X) <= 2.2 and math.abs(p.Z - hp.Z) <= 4.2 and math.abs(p.Y - Y) < 8 then
							if not chosen[i] then
								chosen[i] = true
								count += 1
							end
						end
					end
				end
			end
			local rng = Random.new()
			local target = math.max(count, 9)
			local guard = 0
			while count < target and guard < 100 do
				guard += 1
				local i = rng:NextInteger(1, #tileList)
				if not chosen[i] then
					chosen[i] = true
					count += 1
				end
			end
			return { chosen = chosen }
		end,
		telegraph = function(plan, on)
			for i in plan.chosen do
				local t = tileList[i]
				t.part.Color = if on then C.Danger else t.color
				t.part.Material = if on then Enum.Material.Neon else t.material
			end
		end,
		act = function(innerCtx, plan, activator)
			innerCtx.fx("sound", { id = "Crumble", pos = zoneCF.Position })
			for i in plan.chosen do
				local t = tileList[i]
				-- pedaço caindo de verdade (visual), enquanto o ladrilho some
				local debris = t.part:Clone()
				debris.Anchored = false
				debris.CanCollide = false
				debris.Color = t.color:Lerp(C.Ink, 0.3)
				debris.Material = t.material
				debris.Parent = Workspace
				debris.AssemblyAngularVelocity = Vector3.new(math.random() * 6 - 3, 0, math.random() * 6 - 3)
				task.delay(3, function()
					debris:Destroy()
				end)
				t.part.Transparency = 1
				t.part.CanCollide = false
			end
			for _, r in innerCtx.runners() do
				if r.alive and r.root.Parent then
					local p = r.root.Position
					for i in plan.chosen do
						local hp = tileList[i].home.Position
						if math.abs(p.X - hp.X) <= 2.4 and math.abs(p.Z - hp.Z) <= 4.4 and math.abs(p.Y - Y) < 8 then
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
			end
		end,
	})
end

------------------------------------------------------------------------------------------
-- 3. Ponte do vento: turbinas sopram quem está na ponte de vidro
------------------------------------------------------------------------------------------
local function wind(parent: Instance, ctx: Context): Trap
	local zoneCF = CFrame.new(0, Y + 6, 211)
	local zoneSize = Vector3.new(26, 16, 72)
	local turbines: { Model } = {}
	local trapRef: Trap

	trapRef = makeTrap(parent, ctx, {
		id = "vento",
		name = "Ponte do Vento",
		hint = "rajada joga quem está na ponte para o lado",
		zoneCF = zoneCF,
		zoneSize = zoneSize,
		camPos = Vector3.new(28, Y + 14, 192),
		camLook = Vector3.new(-4, Y + 2, 214),
		lampPos = Vector3.new(6, Y + 2, 178),
		duration = 2.0,
		build = function(model)
			for _, z in { 194, 228 } do
				local base = CFrame.new(-20, Y + 4, z) * CFrame.Angles(0, math.rad(90), 0)
				part(model, {
					Name = "TurbineHousing",
					Size = Vector3.new(14, 14, 4),
					CFrame = base,
					Color = C.StoneDark,
					Material = Enum.Material.Slate,
				})
				part(model, {
					Name = "TurbineRim",
					Size = Vector3.new(4.6, 13, 13),
					CFrame = base * CFrame.Angles(0, math.rad(90), 0),
					Color = C.Brass,
					Material = Enum.Material.Metal,
					Shape = Enum.PartType.Cylinder,
				})
				part(model, {
					Name = "TurbinePylon",
					Size = Vector3.new(4, 24, 4),
					CFrame = CFrame.new(-20, Y - 10, z),
					Color = C.StoneDark,
					Material = Enum.Material.Basalt,
				})
				-- hélice: o cliente gira (atributo Spin); acelera durante a rajada
				local fan = Instance.new("Model")
				fan.Name = "Fan"
				local hub = part(fan, {
					Name = "Hub",
					Size = Vector3.new(2.4, 2.4, 2.4),
					CFrame = CFrame.new(-17.4, Y + 4, z),
					Color = C.Amber,
					Material = Enum.Material.Neon,
					Shape = Enum.PartType.Ball,
					CanCollide = false,
				})
				for b = 0, 3 do
					part(fan, {
						Name = "Blade",
						Size = Vector3.new(0.4, 11, 2),
						CFrame = CFrame.new(-17.2, Y + 4, z) * CFrame.Angles(b * math.pi / 2, 0, 0) * CFrame.new(0, 3, 0) * CFrame.Angles(0, math.rad(20), 0),
						Color = C.Cream,
						Material = Enum.Material.Metal,
						CanCollide = false,
					})
				end
				fan.PrimaryPart = hub
				fan:SetAttribute("Spin", Vector3.new(90, 0, 0))
				fan.Parent = model
				table.insert(turbines, fan)

				local emitter = Instance.new("ParticleEmitter")
				emitter.Name = "Gust"
				emitter.Enabled = false
				emitter.Rate = 60
				emitter.Lifetime = NumberRange.new(0.8, 1.3)
				emitter.Speed = NumberRange.new(40, 55)
				emitter.SpreadAngle = Vector2.new(12, 18)
				emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 2.4) })
				emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 1) })
				emitter.Color = ColorSequence.new(C.Cream)
				emitter.LightEmission = 0.3
				emitter.EmissionDirection = Enum.NormalId.Right
				emitter.Parent = hub
			end
		end,
		plan = function()
			return {}
		end,
		telegraph = function(_, on)
			for _, fan in turbines do
				fan:SetAttribute("Spin", Vector3.new(if on then 360 else 90, 0, 0))
			end
		end,
		act = function(innerCtx, _, activator)
			local duration = 1.9
			local dir = Vector3.new(1, 0, 0)
			for _, fan in turbines do
				fan:SetAttribute("Spin", Vector3.new(900, 0, 0))
				local hub = fan.PrimaryPart
				local e = hub and hub:FindFirstChild("Gust")
				if e and e:IsA("ParticleEmitter") then
					e.Enabled = true
				end
			end
			innerCtx.fx("wind", {
				trap = "vento",
				dir = dir,
				duration = duration,
				center = zoneCF.Position,
				size = zoneSize,
			})
			local credited: { [string]: boolean } = {}
			local pushed: { [BasePart]: boolean } = {}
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
-- 4. Pistões: blocos saem das paredes e empurram para fora da plataforma
------------------------------------------------------------------------------------------
local function pistons(parent: Instance, ctx: Context): Trap
	local list = {
		{ z = 266, side = 1 },
		{ z = 282, side = -1 },
		{ z = 298, side = 1 },
		{ z = 314, side = -1 },
	}
	local blocks: { { part: BasePart, face: BasePart, side: number, z: number } } = {}
	local zoneCF = CFrame.new(0, Y + 6, 287)
	local zoneSize = Vector3.new(26, 16, 72)
	local RETRACT = 15.5
	local EXTEND = 1

	local trapRef: Trap
	trapRef = makeTrap(parent, ctx, {
		id = "pistoes",
		name = "Pistões",
		hint = "blocos saem da parede e empurram para fora",
		zoneCF = zoneCF,
		zoneSize = zoneSize,
		camPos = Vector3.new(32, Y + 24, 268),
		camLook = Vector3.new(0, Y, 292),
		lampPos = Vector3.new(-12, Y + 2, 254),
		duration = 1.6,
		build = function(model)
			for _, p in list do
				part(model, {
					Name = "Housing",
					Size = Vector3.new(8, 10, 11),
					CFrame = CFrame.new(p.side * 17, Y + 5, p.z),
					Color = C.StoneDark,
					Material = Enum.Material.Slate,
				})
				local block: BasePart = part(model, {
					Name = "PistonBlock",
					Size = Vector3.new(10, 6, 8),
					CFrame = CFrame.new(p.side * RETRACT, Y + 3, p.z),
					Color = C.Brass,
					Material = Enum.Material.Metal,
				})
				local face: BasePart = part(model, {
					Name = "PistonFace",
					Size = Vector3.new(0.4, 5, 7),
					CFrame = block.CFrame * CFrame.new(-p.side * 5.1, 0, 0),
					Color = C.Teal,
					Material = Enum.Material.Neon,
					CanCollide = false,
					CastShadow = false,
				})
				table.insert(blocks, { part = block, face = face, side = p.side, z = p.z })
			end
		end,
		plan = function()
			return {}
		end,
		telegraph = function(_, on)
			for _, b in blocks do
				b.face.Color = if on then C.Danger else C.Teal
				local x = b.side * (if on then RETRACT + 1.2 else RETRACT)
				b.part.CFrame = CFrame.new(x, Y + 3, b.z)
				b.face.CFrame = b.part.CFrame * CFrame.new(-b.side * 5.1, 0, 0)
			end
		end,
		act = function(innerCtx, _, activator)
			local hitOnce: { [string]: boolean } = {}
			local done = 0
			for i, b in blocks do
				task.spawn(function()
					task.wait((i - 1) * 0.12)
					innerCtx.fx("sound", { id = "Piston", pos = b.part.Position })
					local function setX(x: number)
						b.part.CFrame = CFrame.new(x, Y + 3, b.z)
						b.face.CFrame = b.part.CFrame * CFrame.new(-b.side * 5.1, 0, 0)
					end
					Util.animate(0.16, function(alpha)
						local x = b.side * (RETRACT + (EXTEND - RETRACT) * alpha)
						setX(x)
						for _, r in runnersIn(innerCtx, trapRef.inZone) do
							local rel = r.root.Position - b.part.Position
							if not hitOnce[r.id] and math.abs(rel.X) < 6.6 and math.abs(rel.Z) < 5 and rel.Y > -5 and rel.Y < 6 then
								hitOnce[r.id] = true
								innerCtx.hit(r, activator, Vector3.new(-b.side * 88, 34, 0))
							end
						end
					end)
					task.wait(0.35)
					Util.animate(0.7, function(alpha)
						setX(b.side * (EXTEND + (RETRACT - EXTEND) * Util.easeInOut(alpha)))
					end)
					done += 1
				end)
			end
			while done < #blocks do
				task.wait()
			end
		end,
	})
	return trapRef
end

------------------------------------------------------------------------------------------
-- 5. Varredor: barra baixa gira rápido sobre o disco; pular na hora certa salva
------------------------------------------------------------------------------------------
local function sweeper(parent: Instance, ctx: Context): Trap
	local center = Vector3.new(0, Y, 355)
	local barModel: Model
	local stripe: BasePart
	local angle = 0
	local zoneCF = CFrame.new(0, Y + 6, 355)
	local zoneSize = Vector3.new(58, 16, 58)

	local function setAngle(a: number)
		angle = a
		barModel:PivotTo(CFrame.new(center + Vector3.new(0, 1.6, 0)) * CFrame.Angles(0, a, 0))
	end

	local trapRef: Trap
	trapRef = makeTrap(parent, ctx, {
		id = "varredor",
		name = "Varredor",
		hint = "barra baixa gira: quem não pular, voa",
		zoneCF = zoneCF,
		zoneSize = zoneSize,
		camPos = Vector3.new(38, Y + 30, 330),
		camLook = Vector3.new(0, Y, 356),
		lampPos = Vector3.new(-22, Y + 2, 336),
		duration = 2.7,
		build = function(model)
			part(model, {
				Name = "Hub",
				Size = Vector3.new(7, 6, 7),
				CFrame = CFrame.new(center + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.rad(90)),
				Color = C.Brass,
				Material = Enum.Material.Metal,
				Shape = Enum.PartType.Cylinder,
			})
			barModel = Instance.new("Model")
			barModel.Name = "Bar"
			local pivot = part(barModel, {
				Name = "Pivot",
				Size = Vector3.new(1, 1, 1),
				CFrame = CFrame.new(center + Vector3.new(0, 1.6, 0)),
				Transparency = 1,
				CanCollide = false,
			})
			part(barModel, {
				Name = "Beam",
				Size = Vector3.new(50, 1.6, 1.6),
				CFrame = pivot.CFrame,
				Color = C.Ink,
				Material = Enum.Material.Metal,
				CanCollide = false,
			})
			stripe = part(barModel, {
				Name = "Stripe",
				Size = Vector3.new(50.2, 0.5, 1.7),
				CFrame = pivot.CFrame * CFrame.new(0, 0.6, 0),
				Color = C.Teal,
				Material = Enum.Material.Neon,
				CanCollide = false,
				CastShadow = false,
			})
			barModel.PrimaryPart = pivot
			barModel.Parent = model
			setAngle(math.rad(90)) -- em repouso, a barra fica ao longo do caminho (não bloqueia)
		end,
		plan = function()
			return {}
		end,
		telegraph = function(_, on)
			stripe.Color = if on then C.Danger else C.Teal
		end,
		act = function(innerCtx, _, activator)
			local hitOnce: { [string]: boolean } = {}
			local from = angle
			local to = angle + math.rad(540) -- meia volta extra: termina de novo ao longo do caminho
			innerCtx.fx("sound", { id = "Sweep", pos = center })
			Util.animate(2.6, function(alpha)
				setAngle(from + (to - from) * Util.easeInOut(alpha))
				local dir = barModel:GetPivot().XVector
				for _, r in runnersIn(innerCtx, trapRef.inZone) do
					local p = r.root.Position
					local rel = Vector3.new(p.X - center.X, 0, p.Z - center.Z)
					if rel.Magnitude < 26 and not hitOnce[r.id] then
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
			-- termina de novo ao longo do caminho
			setAngle(math.rad(90) + math.floor((angle - math.rad(90)) / math.pi + 0.5) * math.pi)
		end,
	})
	return trapRef
end

function Traps.build(parent: Instance, ctx: Context): { Trap }
	return {
		pendulums(parent, ctx),
		tiles(parent, ctx),
		wind(parent, ctx),
		pistons(parent, ctx),
		sweeper(parent, ctx),
	}
end

return Traps

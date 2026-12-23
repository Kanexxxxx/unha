--!strict
-- Cartõezinhos flutuando no quintal (adesivos de papel presos no ar):
--   ovo no chão      etiqueta da raridade (lendário e mítico dá para ver de longe)
--   ovo no ninho     raridade + barra "chocando" + segundos que faltam
--   Treco no ninho   nome + quanto rende; o dono, de perto, vê o botão VENDER
--   cofrinho         quantas moedas estão guardadas e quanto entra por segundo
--   cadeado          tempo trancado / recarga (no seu ninho) ou "TRANCADO" (nos outros)
-- De tempos em tempos, cada Treco do seu ninho solta um "+N" dourado.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)

local C = Config.Colors
local localPlayer = Players.LocalPlayer

local Cards = {}

local folder: Folder

local RARITY_NAME: { [string]: string } = { comum = "Comum", raro = "Raro", epico = "Épico", lendario = "Lendário", mitico = "Mítico" }

local function rarityColor(r: unknown): Color3
	local c = if typeof(r) == "string" then (Config.RarityColor :: any)[r] else nil
	return if typeof(c) == "Color3" then c else C.Cream
end

local function lightOn(color: Color3): boolean
	local _, _, v = color:ToHSV()
	return v < 0.75 or color == rarityColor("raro") or color == rarityColor("epico") or color == rarityColor("mitico")
end

type Card = {
	bb: BillboardGui,
	kind: string,
	update: (now: number) -> (),
	destroy: () -> (),
}

local itemCards: { [Model]: Card } = {}
local fixedCards: { Card } = {}

local function billboard(adornee: BasePart, size: Vector2, offset: Vector3, maxDistance: number, interactive: boolean?): BillboardGui
	local bb: BillboardGui = Ui.new("BillboardGui", {
		Adornee = adornee,
		Size = UDim2.fromOffset(size.X, size.Y),
		StudsOffsetWorldSpace = offset,
		AlwaysOnTop = false,
		LightInfluence = 0,
		MaxDistance = maxDistance,
		ResetOnSpawn = false,
		Active = interactive == true,
		ClipsDescendants = false,
		Parent = folder,
	})
	return bb
end

------------------------------------------------------------------ ovo no chão
local function eggName(model: Model, rarity: string): string
	local o = Ovos.get(tostring(model:GetAttribute("Id") or ""))
	return if o then o.name else (RARITY_NAME[rarity] or rarity)
end

local function groundEggCard(model: Model, core: BasePart): Card
	local rarity = tostring(model:GetAttribute("Rarity") or "comum")
	local color = rarityColor(rarity)
	local rank = Config.RarityOrder[rarity] or 1
	local bb = billboard(core, Vector2.new(120, 40), Vector3.new(0, 4.2, 0), if rank >= 4 then 260 elseif rank >= 3 then 140 else 70)
	local paper = Ui.sticker(bb, { size = UDim2.fromOffset(110, 32), position = UDim2.fromOffset(5, 2), color = color, rotation = (math.random() - 0.5) * 8, radius = 16, shadow = 3, stroke = 2.5 })
	Ui.egg(paper, 22, C.Cream, { Position = UDim2.fromOffset(6, 4), ZIndex = 4 })
	local t = Ui.label(paper, { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -32, 1, 0), Text = eggName(model, rarity), Font = Ui.Display, TextSize = 15, TextColor3 = if lightOn(color) then C.White else C.Ink, ZIndex = 4 })
	if lightOn(color) then
		Ui.textStroke(t, C.Ink, 2)
	end
	local holder = paper.Parent :: Frame
	local phase = math.random() * 6
	return {
		bb = bb,
		kind = "groundEgg",
		update = function(now)
			-- flutua de leve, chamando atenção
			bb.StudsOffsetWorldSpace = Vector3.new(0, 4.2 + math.sin(now * 3 + phase) * 0.25, 0)
			if rank >= 4 then
				holder.Rotation = math.sin(now * 5 + phase) * 6
			end
		end,
		destroy = function()
			bb:Destroy()
		end,
	}
end

------------------------------------------------------------------ ovo chocando no ninho
local function slotEggCard(model: Model, core: BasePart): Card
	local rarity = tostring(model:GetAttribute("Rarity") or "comum")
	local color = rarityColor(rarity)
	local bb = billboard(core, Vector2.new(124, 54), Vector3.new(0, 4.6, 0), 80)
	local paper = Ui.sticker(bb, { size = UDim2.fromOffset(116, 46), position = UDim2.fromOffset(4, 2), color = C.Cream, rotation = -2, radius = 10, shadow = 3, stroke = 2.5 })
	local tag: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0, 16), BackgroundColor3 = color, ZIndex = 4, Parent = paper })
	Ui.corner(tag, 8)
	Ui.stroke(tag, C.Ink, 1.5)
	local tt = Ui.label(tag, { Size = UDim2.fromScale(1, 1), Text = Ui.upper(eggName(model, rarity)), Font = Ui.Display, TextSize = 11, TextColor3 = if lightOn(color) then C.White else C.Ink, ZIndex = 5 })
	if lightOn(color) then
		Ui.textStroke(tt, C.Ink, 1.2)
	end
	local track: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(6, 24), Size = UDim2.new(1, -54, 0, 14), BackgroundColor3 = C.Paper, ZIndex = 4, Parent = paper })
	Ui.corner(track, 7)
	Ui.stroke(track, C.Ink, 1.5)
	local fill: Frame = Ui.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.Grass, ZIndex = 5, Parent = track })
	Ui.corner(fill, 7)
	local secs = Ui.label(paper, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 21), Size = UDim2.fromOffset(44, 20), Text = "", Font = Ui.Display, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 4 })
	local holder = paper.Parent :: Frame
	return {
		bb = bb,
		kind = "slotEgg",
		update = function(now)
			local at = model:GetAttribute("HatchAt")
			local total = model:GetAttribute("HatchTotal")
			if typeof(at) ~= "number" or typeof(total) ~= "number" then
				return
			end
			local left = math.max(0, at - Workspace:GetServerTimeNow())
			local k = 1 - left / math.max(1, total)
			fill.Size = UDim2.fromScale(math.clamp(k, 0.04, 1), 1)
			fill.BackgroundColor3 = if left < 4 then C.Egg else C.Grass
			secs.Text = if left < 0.5 then "JÁ!" else Ui.clock(math.ceil(left))
			holder.Rotation = if left < 4 then math.sin(now * 30) * 4 else -2
		end,
		destroy = function()
			bb:Destroy()
		end,
	}
end

------------------------------------------------------------------ Treco no ninho
local popQueue: { { card: Frame, text: string } } = {}

local function trecoCard(model: Model, core: BasePart): Card
	local id = tostring(model:GetAttribute("Id") or "")
	local def = Trecos.get(id)
	local rarity = tostring(model:GetAttribute("Rarity") or "comum")
	local color = rarityColor(rarity)
	local bb = billboard(core, Vector2.new(150, 92), Vector3.new(0, 8, 0), 60, true)
	local paper = Ui.sticker(bb, { size = UDim2.fromOffset(140, 44), position = UDim2.fromOffset(5, 4), color = C.Cream, rotation = (math.random() - 0.5) * 5, radius = 10, shadow = 3, stroke = 2.5 })
	local stripe: Frame = Ui.new("Frame", { Size = UDim2.new(0, 8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundColor3 = color, ZIndex = 4, Parent = paper })
	Ui.corner(stripe, 4)
	local nameL = Ui.label(paper, { Position = UDim2.fromOffset(16, 2), Size = UDim2.new(1, -20, 0, 20), Text = if def then def.name else id, Font = Ui.Display, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	Ui.fit(nameL, 14, 9)
	local inc = Ui.label(paper, { Position = UDim2.fromOffset(16, 21), Size = UDim2.new(1, -20, 0, 18), Text = `+{Formula.short(if def then def.income else 0)}/s`, Font = Ui.Display, TextSize = 15, TextColor3 = C.GrassDeep, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	Ui.fit(inc, 15, 10)
	local sell = Ui.button(bb, {
		text = `VENDER ${Formula.short(if def then Trecos.sellPrice(def) else 0)}`,
		color = C.Grass,
		size = UDim2.fromOffset(120, 34),
		position = UDim2.fromOffset(15, 54),
		textSize = 15,
		radius = 12,
		depth = 4,
		sound = "vira_mapa",
		onClick = function()
			local slot = model:GetAttribute("Slot")
			if typeof(slot) == "number" then
				Net.event("Sell"):FireServer(slot)
			end
		end,
	})
	sell.root.Visible = false
	return {
		bb = bb,
		kind = "treco",
		update = function(_now)
			local mine = model:GetAttribute("Nest") == State.nestIndex() and State.nestIndex() > 0
			local _, _, root = State.character()
			local close = mine and root ~= nil and (root.Position - core.Position).Magnitude < 9
			sell.root.Visible = close
			if mine then
				table.insert(popQueue, { card = paper, text = `+{Formula.short(if def then def.income else 0)}` })
			end
		end,
		destroy = function()
			bb:Destroy()
		end,
	}
end

local function itemCard(model: Model): Card?
	local core = model.PrimaryPart
	if not core then
		return nil
	end
	local kind = model:GetAttribute("Kind")
	local st = model:GetAttribute("State")
	if st == "carried" or st == "flying" then
		return nil
	end
	if kind == "egg" then
		return if st == "slot" then slotEggCard(model, core) else groundEggCard(model, core)
	elseif kind == "treco" and st == "slot" then
		return trecoCard(model, core)
	elseif kind == "treco" then
		-- Treco caído no chão (roubo interrompido): etiqueta simples
		local c = groundEggCard(model, core)
		c.kind = "groundTreco"
		return c
	end
	return nil
end

local function refreshItem(model: Model)
	local old = itemCards[model]
	if old then
		old.destroy()
		itemCards[model] = nil
	end
	if model.Parent then
		local c = itemCard(model)
		if c then
			itemCards[model] = c
		end
	end
end

local function watchItem(inst: Instance)
	if not inst:IsA("Model") then
		return
	end
	local model = inst
	task.defer(refreshItem, model)
	model:GetAttributeChangedSignal("State"):Connect(function()
		refreshItem(model)
	end)
	model.AncestryChanged:Connect(function(_, parent)
		if not parent then
			local c = itemCards[model]
			if c then
				c.destroy()
				itemCards[model] = nil
			end
		end
	end)
end

------------------------------------------------------------------ cofrinho e cadeado
local function piggyCard(nest: Model): Card?
	local piggy = nest:FindFirstChild("PiggyBody", true)
	if not piggy or not piggy:IsA("BasePart") then
		return nil
	end
	local bb = billboard(piggy, Vector2.new(150, 64), Vector3.new(0, 5.6, 0), 90)
	local paper = Ui.sticker(bb, { size = UDim2.fromOffset(140, 54), position = UDim2.fromOffset(5, 4), color = C.Pink, rotation = 2, radius = 14, shadow = 4, stroke = 3 })
	Ui.coin(paper, 32, { Position = UDim2.fromOffset(-10, -8), ZIndex = 5 })
	local amount = Ui.label(paper, { Position = UDim2.fromOffset(26, 2), Size = UDim2.new(1, -32, 0, 30), Text = "0", Font = Ui.Display, TextSize = 26, TextColor3 = C.White, ZIndex = 4 })
	Ui.textStroke(amount, C.Ink, 2.5)
	local rate = Ui.label(paper, { Position = UDim2.fromOffset(8, 31), Size = UDim2.new(1, -16, 0, 18), Text = "+0/s", Font = Ui.Display, TextSize = 14, TextColor3 = C.Ink, ZIndex = 4 })
	local holder = paper.Parent :: Frame
	local shown = 0
	return {
		bb = bb,
		kind = "piggy",
		update = function(now)
			local stored = piggy:GetAttribute("Stored")
			local income = piggy:GetAttribute("Income")
			local s = if typeof(stored) == "number" then stored else 0
			local i = if typeof(income) == "number" then income else 0
			if math.abs(s - shown) >= 1 then
				shown = s
				amount.Text = Formula.short(s)
			end
			local mine = nest:GetAttribute("NestIndex") == State.nestIndex()
			rate.Text = if mine and s >= 1 then "chegue perto p/ pegar" else `+{Formula.short(i)}/s`
			holder.Rotation = 0 + (if mine and s >= 1 then math.sin(now * 6) * 4 else 0)
			bb.Enabled = s >= 1 or i > 0
		end,
		destroy = function()
			bb:Destroy()
		end,
	}
end

local function lockCard(nest: Model): Card?
	local button = nest:FindFirstChild("LockButton", true)
	if not button or not button:IsA("BasePart") then
		return nil
	end
	local bb = billboard(button, Vector2.new(140, 40), Vector3.new(0, 3.2, 0), 70)
	local paper = Ui.sticker(bb, { size = UDim2.fromOffset(130, 32), position = UDim2.fromOffset(5, 2), color = C.Turquoise, rotation = -3, radius = 10, shadow = 3, stroke = 2.5 })
	local t = Ui.label(paper, { Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(4, 0), Text = "", Font = Ui.Display, TextSize = 15, TextColor3 = C.White, ZIndex = 4 })
	Ui.textStroke(t, C.Ink, 2)
	return {
		bb = bb,
		kind = "lock",
		update = function(_now)
			local now = Workspace:GetServerTimeNow()
			local mine = nest:GetAttribute("NestIndex") == State.nestIndex()
			local lockedUntil = nest:GetAttribute("LockedUntil")
			local readyAt = nest:GetAttribute("LockReadyAt")
			local lu = if typeof(lockedUntil) == "number" then lockedUntil else 0
			local ra = if typeof(readyAt) == "number" then readyAt else 0
			if lu > now then
				bb.Enabled = true
				paper.BackgroundColor3 = C.Turquoise
				t.Text = `TRANCADO {math.ceil(lu - now)}s`
			elseif mine then
				bb.Enabled = true
				if ra > now then
					paper.BackgroundColor3 = C.InkSoft
					t.Text = `recarga {math.ceil(ra - now)}s`
				else
					paper.BackgroundColor3 = C.Tomato
					t.Text = "TRANCAR!"
				end
			else
				bb.Enabled = false
			end
		end,
		destroy = function()
			bb:Destroy()
		end,
	}
end

------------------------------------------------------------------ "+N" subindo dos Trecos
local function popIncome(card: Frame, text: string)
	local l = Ui.label(card, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, math.random(-20, 20), 0, 0),
		Size = UDim2.fromOffset(80, 22),
		Text = text,
		Font = Ui.Display,
		TextSize = 20,
		TextColor3 = C.Gold,
		ZIndex = 8,
	})
	Ui.textStroke(l, C.Ink, 2)
	Ui.tween(l, TweenInfo.new(1.1, Enum.EasingStyle.Quart), { Position = l.Position - UDim2.fromOffset(0, 34) })
	task.delay(0.6, function()
		Ui.tween(l, TweenInfo.new(0.45), { TextTransparency = 1 })
		local s = l:FindFirstChildOfClass("UIStroke")
		if s then
			Ui.tween(s, TweenInfo.new(0.45), { Transparency = 1 })
		end
	end)
	task.delay(1.15, function()
		l:Destroy()
	end)
end

function Cards.init()
	local f = Instance.new("Folder")
	f.Name = "Cartoes"
	-- nos testes de foto (servidor) não existe PlayerGui: os cartões ficam no mundo
	f.Parent = if localPlayer then localPlayer:WaitForChild("PlayerGui") else Workspace
	folder = f
end

function Cards.start()
	task.spawn(function()
		local itens = Workspace:WaitForChild("Itens", 60)
		if itens then
			for _, it in itens:GetChildren() do
				watchItem(it)
			end
			itens.ChildAdded:Connect(watchItem)
		end
		local q = Workspace:WaitForChild("Quintal", 60)
		if q then
			task.wait(1)
			for _, nest in State.nests() do
				local p = piggyCard(nest)
				if p then
					table.insert(fixedCards, p)
				end
				local l = lockCard(nest)
				if l then
					table.insert(fixedCards, l)
				end
			end
		end
	end)
	local acc = 0
	local popAcc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		popAcc += dt
		local now = os.clock()
		-- flutuação a 30 Hz, textos a 5 Hz
		if acc < 0.2 then
			for _, c in itemCards do
				if c.kind == "groundEgg" then
					c.update(now)
				end
			end
			return
		end
		acc = 0
		table.clear(popQueue)
		for _, c in itemCards do
			c.update(now)
		end
		for _, c in fixedCards do
			c.update(now)
		end
		-- a cada 3 s, os Trecos do seu ninho soltam "+N" (um de cada vez, em cascata)
		if popAcc >= 3 then
			popAcc = 0
			for i, p in popQueue do
				task.delay(i * 0.12, popIncome, p.card, p.text)
			end
		end
	end)
end

return Cards

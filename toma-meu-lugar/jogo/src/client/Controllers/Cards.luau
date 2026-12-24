--!strict
-- Cartõezinhos flutuando no quintal (adesivos de papel presos no ar):
--   ovo no chão      losango da raridade; o nome só abre de perto (longe, quem avisa é o mapinha)
--   ovo no ninho     barra da cor da raridade com o tempo que falta
--   Treco no ninho   nome + quanto rende; o dono, de perto, vê o botão VENDER
--   cofrinho         quantas moedas estão guardadas e quanto entra por segundo
--   cadeado          tempo trancado / recarga (no seu ninho) ou "TRANCADO" (nos outros)
-- De tempos em tempos, cada Treco do seu ninho solta um "+N" dourado.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Cabecas = require(ReplicatedStorage.Shared.Cabecas)
local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Hud = require(script.Parent.Hud)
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

-- De longe só o símbolo da raridade; o nome abre quando você chega perto. Comum nem símbolo tem.
local function groundEggCard(model: Model, core: BasePart): Card
	local rarity = tostring(model:GetAttribute("Rarity") or "comum")
	local color = rarityColor(rarity)
	local rank = Config.RarityOrder[rarity] or 1
	local bb = billboard(core, Vector2.new(156, 46), Vector3.new(0, 3.1, 0), if rank >= 4 then 110 elseif rank >= 3 then 70 elseif rank == 2 then 40 else 20)
	-- losango da raridade: uma ponta para cada degrau acima de raro
	local gem: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(13, 13), Rotation = 45, BackgroundColor3 = color, Visible = rank >= 2, ZIndex = 4, Parent = bb })
	Ui.corner(gem, 3)
	Ui.stroke(gem, C.Ink, 1.5)
	if rank >= 4 then
		Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(12, 12), Rotation = -45, BackgroundTransparency = 1, Image = Formas.get("estrela"), ImageColor3 = C.White, ZIndex = 5, Parent = gem })
	end
	-- o nome tem chão próprio, escuro, e de perto passa na frente do capim e do próprio ovo
	local nome = eggName(model, rarity)
	local name: Frame = Ui.new("Frame", { Name = "Nome", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 22), Size = UDim2.fromOffset(math.clamp((utf8.len(nome) or #nome) * 8 + 22, 60, 150), 22), BackgroundColor3 = C.Ink, BackgroundTransparency = 0.12, BorderSizePixel = 0, Visible = false, ZIndex = 4, Parent = bb })
	Ui.corner(name, 6)
	Ui.new("Frame", { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(0, 4, 1, -8), BackgroundColor3 = color, BorderSizePixel = 0, ZIndex = 5, Parent = name })
	Ui.fit(Ui.label(name, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -18, 1, 0), Text = nome, Font = Ui.Display, TextSize = 15, TextColor3 = C.White, ZIndex = 5 }), 15, 12)
	local phase = math.random() * 6
	return {
		bb = bb,
		kind = "groundEgg",
		update = function(now)
			local _, _, root = State.character()
			local perto = root ~= nil and (root.Position - core.Position).Magnitude < 20 and not Hud.tapado(core.Position + Vector3.new(0, 3.1, 0))
			name.Visible = perto
			bb.AlwaysOnTop = perto
			if rank >= 2 then
				local k = 13 + math.sin(now * 4 + phase) * (if rank >= 4 then 2.4 else 1)
				gem.Size = UDim2.fromOffset(k, k)
			end
		end,
		destroy = function()
			bb:Destroy()
		end,
	}
end

------------------------------------------------------------------ ovo chocando no ninho
-- Uma barrinha: a cor é a raridade, e ela enche até nascer.
local function slotEggCard(model: Model, core: BasePart): Card
	local rarity = tostring(model:GetAttribute("Rarity") or "comum")
	local color = rarityColor(rarity)
	local bb = billboard(core, Vector2.new(84, 24), Vector3.new(0, 3, 0), 38)
	local track: Frame = Ui.new("Frame", { Name = "Barra", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(1, -8, 0, 17), BackgroundColor3 = C.Ink, ZIndex = 4, Parent = bb })
	Ui.corner(track, 8)
	Ui.stroke(track, C.Ink, 2)
	local fill: Frame = Ui.new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = color, ZIndex = 5, Parent = track })
	Ui.corner(fill, 8)
	local secs = Ui.label(track, { Size = UDim2.fromScale(1, 1), Text = "", Font = Ui.Display, TextSize = 13, TextColor3 = C.White, ZIndex = 6 })
	Ui.textStroke(secs, C.Ink, 1.6)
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
			fill.Size = UDim2.fromScale(math.clamp(1 - left / math.max(1, total), 0.06, 1), 1)
			secs.Text = if left < 0.5 then "JÁ!" else Ui.clock(math.ceil(left))
			track.Rotation = if left < 4 then math.sin(now * 30) * 5 else 0
		end,
		destroy = function()
			bb:Destroy()
		end,
	}
end

------------------------------------------------------------------ Treco no ninho
-- no ninho cheio, nome e botão são só do bicho mais perto; dos outros sobe apenas o que rendem
local maisPerto: BasePart? = nil
local popQueue: { { card: Frame, text: string } } = {}

local function trecoCard(model: Model, core: BasePart): Card
	local id = tostring(model:GetAttribute("Id") or "")
	local def = Trecos.get(id)
	local rarity = tostring(model:GetAttribute("Rarity") or "comum")
	local color = rarityColor(rarity)
	local cab = Cabecas[id]
	local high = (if cab then cab.top.Y else 4.6) * model:GetScale() + 1.5
	local bb = billboard(core, Vector2.new(136, 66), Vector3.new(0, high, 0), 26, true)
	local paper: Frame = Ui.new("Frame", { Name = "Nome", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(132, 34), BackgroundTransparency = 1, ZIndex = 4, Parent = bb })
	local nameL = Ui.label(paper, { Size = UDim2.new(1, 0, 0, 18), Text = "", Font = Ui.Display, TextSize = 15, TextColor3 = color:Lerp(C.White, 0.5), ZIndex = 4 })
	Ui.fit(nameL, 15, 12)
	Ui.textStroke(nameL, C.Ink, 2)
	local inc = Ui.label(paper, { Position = UDim2.fromOffset(0, 17), Size = UDim2.new(1, 0, 0, 15), Text = `+{Formula.short(if def then def.income else 0)}/s`, Font = Ui.Display, TextSize = 13, TextColor3 = C.Egg, ZIndex = 4 })
	Ui.textStroke(inc, C.Ink, 1.8)
	local sell = Ui.button(bb, {
		text = `VENDER $ {Formula.short(if def then Trecos.sellPrice(def) else 0)}`,
		color = C.Grass,
		size = UDim2.fromOffset(96, 26),
		position = UDim2.fromOffset(20, 36),
		textSize = 13,
		radius = 9,
		depth = 3,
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
			local own = tostring(model:GetAttribute("Nome") or "")
			nameL.Text = if own ~= "" then own elseif def then def.name else id
			local mine = model:GetAttribute("Nest") == State.nestIndex() and State.nestIndex() > 0
			local _, _, root = State.character()
			nameL.Visible = maisPerto == core
			inc.Visible = maisPerto == core
			sell.root.Visible = mine and maisPerto == core and root ~= nil and (root.Position - core.Position).Magnitude < 7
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
	local bb = billboard(piggy, Vector2.new(128, 44), Vector3.new(0, 4, 0), 42)
	local paper = Ui.sticker(bb, { size = UDim2.fromOffset(116, 35), position = UDim2.fromOffset(6, 3), color = C.Pink, rotation = 2, radius = 12, shadow = 3, stroke = 2 })
	Ui.coin(paper, 22, { Position = UDim2.fromOffset(-7, -5), ZIndex = 5 })
	local amount = Ui.label(paper, { Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -20, 0, 19), Text = "0", Font = Ui.Display, TextSize = 17, TextColor3 = C.White, ZIndex = 4 })
	Ui.textStroke(amount, C.Ink, 2)
	local rate = Ui.label(paper, { Position = UDim2.fromOffset(4, 18), Size = UDim2.new(1, -8, 0, 15), Text = "+0/s", Font = Ui.Display, TextSize = 13, TextColor3 = C.Ink, ZIndex = 4 })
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
			rate.Text = if mine and s >= 1 then "encoste para pegar" else `+{Formula.short(i)}/s`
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
	local bb = billboard(button, Vector2.new(124, 32), Vector3.new(0, 2.6, 0), 30)
	local paper = Ui.sticker(bb, { size = UDim2.fromOffset(116, 26), position = UDim2.fromOffset(4, 2), color = C.Turquoise, rotation = -3, radius = 8, shadow = 2, stroke = 1.5 })
	local t = Ui.label(paper, { Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(4, 0), Text = "", Font = Ui.Display, TextSize = 14, TextColor3 = C.White, ZIndex = 4 })
	Ui.textStroke(t, C.Ink, 1.6)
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
					t.Text = "PISE AQUI: TRANCA"
				end
			else
				bb.Enabled = false
			end
			-- atrás dos botões ninguém lê; e de perto quem fala é o botão TRANCAR
			if bb.Enabled and Hud.tapado(button.Position + Vector3.new(0, 2.6, 0)) then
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
		TextSize = 15,
		TextColor3 = C.Gold,
		ZIndex = 8,
	})
	Ui.textStroke(l, C.Ink, 2)
	Ui.tween(l, TweenInfo.new(1.1, Enum.EasingStyle.Quart), { Position = l.Position - UDim2.fromOffset(0, 24) })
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
		maisPerto = nil
		local _, _, root = State.character()
		local menor = 14
		for m, c in itemCards do
			local core = m.PrimaryPart
			if c.kind == "treco" and root and core then
				local d = (root.Position - core.Position).Magnitude
				if d < menor then
					menor, maisPerto = d, core
				end
			end
		end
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

--!strict
-- Álbum de figurinhas dos Trecos: cada um que você já chocou aparece colorido, girando, com
-- quantas vezes nasceu. Os que faltam aparecem como sombra com "?" (dá vontade de completar).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)

local C = Config.Colors

local Album = {}

local panel: Ui.Panel
local grid: ScrollingFrame
local counter: TextLabel
local built: { [string]: { vp: ViewportFrame, name: TextLabel, count: TextLabel, paper: Frame, known: boolean, with: Frame } } = {}

local RARITY_NAME: { [string]: string } = { comum = "Comum", raro = "Raro", epico = "Épico", lendario = "Lendário", mitico = "Mítico" }

local function build()
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	for i, def in Trecos.List do
		local color = (Config.RarityColor :: any)[def.rarity] :: Color3
		local holder: Frame = Ui.new("Frame", { Name = def.id, BackgroundTransparency = 1, LayoutOrder = i, Parent = grid })
		local paper = Ui.sticker(holder, { size = UDim2.new(1, -8, 1, -8), position = UDim2.fromOffset(4, 4), color = C.Cream, rotation = ((i % 4) - 1.5) * 1.6, radius = 10, shadow = 3, stroke = 2.5, zindex = 6 })
		local band: Frame = Ui.new("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundColor3 = color, ZIndex = 7, Parent = paper })
		Ui.corner(band, 8)
		local rl = Ui.label(band, { Size = UDim2.fromScale(1, 1), Text = RARITY_NAME[def.rarity] or def.rarity, Font = Ui.Display, TextSize = 11, TextColor3 = C.Ink, ZIndex = 8 })
		Ui.fit(rl, 11, 8)
		local box: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(6, 20), Size = UDim2.new(1, -12, 1, -58), BackgroundColor3 = color:Lerp(C.White, 0.75), ZIndex = 7, Parent = paper })
		Ui.corner(box, 8)
		local molde = moldes and moldes:FindFirstChild(def.id)
		local vp = Ui.viewport(box, if molde and molde:IsA("Model") then molde else nil, { ZIndex = 8 }, false)
		local name = Ui.label(paper, { Position = UDim2.new(0, 4, 1, -36), Size = UDim2.new(1, -8, 0, 18), Text = def.name, Font = Ui.Display, TextSize = 12, ZIndex = 7 })
		Ui.fit(name, 12, 7)
		local count = Ui.label(paper, { Position = UDim2.new(0, 4, 1, -19), Size = UDim2.new(1, -8, 0, 15), Text = "", Font = Ui.Display, TextSize = 12, TextColor3 = C.GrassDeep, ZIndex = 7 })
		-- faixa de quem está andando com você
		local with: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -40), Size = UDim2.new(1, -20, 0, 18), BackgroundColor3 = C.Tomato, BorderSizePixel = 0, Visible = false, ZIndex = 10, Parent = paper })
		Ui.corner(with, 5)
		Ui.label(with, { Size = UDim2.fromScale(1, 1), Text = "COM VOCÊ", Font = Ui.Display, TextSize = 12, TextColor3 = C.White, ZIndex = 11 })
		local press: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 12, Parent = paper })
		press.Activated:Connect(function()
			local view = State.profile
			local mine = built[def.id]
			if not view or not mine then
				return
			end
			if not mine.known then
				Ui.wiggle(paper, 3)
				Ui.sfx("nao")
				return
			end
			-- tocar de novo em quem já está com você manda ele de volta para o ninho
			local id = if view.mate == def.id then "" else def.id
			Ui.pop(paper, 1.08)
			Ui.sfx("clique")
			Net.event("Mate"):FireServer(id)
			Hud.toast(if id == "" then `{def.name} voltou para casa.` else `{def.name} vai andar com você!`, color)
		end)
		built[def.id] = { vp = vp, name = name, count = count, paper = paper, known = false, with = with }
	end
end

local function render()
	local view = State.profile
	if not view then
		return
	end
	local known = 0
	for _, def in Trecos.List do
		local b = built[def.id]
		if not b then
			continue
		end
		local n = view.album[def.id] or 0
		local isKnown = n > 0
		if isKnown then
			known += 1
		end
		b.known = isKnown
		b.with.Visible = view.mate == def.id
		-- silhueta: o quadro 3D pintado de tinta escura
		b.vp.ImageColor3 = if isKnown then Color3.new(1, 1, 1) else C.Ink
		b.vp.ImageTransparency = if isKnown then 0 else 0.2
		b.name.Text = if isKnown then def.name else "???"
		b.count.Text = if isKnown then `×{n}  ·  +{Formula.short(def.income)}/s` else "ainda não chocou"
		b.count.TextColor3 = if isKnown then C.GrassDeep else C.InkSoft
	end
	counter.Text = `Toque em um para ele andar com você  ·  {known}/{#Trecos.List}`
end

function Album.open()
	render()
	Ui.openModal(panel)
end

function Album.init()
	panel = Ui.panel("ÁLBUM DE TRECOS", Vector2.new(640, 370), C.Lilac)
	counter = Ui.label(panel.body, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, -2), Size = UDim2.new(1, -20, 0, 26), Text = "", Font = Ui.BodyBold, TextSize = 14, TextColor3 = C.TomatoDeep, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 8 })
	grid = Ui.new("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, 0, 1, -28),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = C.Ink,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 7,
		Parent = panel.body,
	})
	Ui.new("UIGridLayout", { CellSize = UDim2.new(0.25, -2, 0, 150), CellPadding = UDim2.fromOffset(2, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	Ui.padding(grid, 2, 4)
	task.spawn(function()
		ReplicatedStorage:WaitForChild("Moldes", 60)
		build()
		render()
	end)
	Hud.menu.album = Album.open
	State.ProfileChanged:connect(function()
		if Ui.isOpen(panel) then
			render()
		end
	end)
end

return Album

--!strict
-- Quadro de recordes do pátio: escrito "a giz" na lousa, com os mais fortes do servidor e quem mais
-- venceu o Rei da Bacia. O servidor reescreve a lousa a cada poucos segundos (todo mundo vê a mesma).

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Formula = require(game:GetService("ReplicatedStorage").Shared.Formula)
local PlayerData = require(script.Parent.PlayerData)

local Records = {}

local CHALK = Color3.fromRGB(240, 238, 228)
local CHALK_YELLOW = Color3.fromRGB(246, 222, 130)
local CHALK_PINK = Color3.fromRGB(240, 176, 180)
local HAND = Font.new("rbxasset://fonts/families/PermanentMarker.json", Enum.FontWeight.Regular)
local ROWS = 5

type Column = { rows: { TextLabel }, empty: string }
local columns: { Column } = {}

local function label(parent: Instance, text: string, pos: UDim2, size: UDim2, color: Color3, align: Enum.TextXAlignment?, rot: number?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = pos
	l.Size = size
	l.Text = text
	l.TextScaled = true
	l.TextColor3 = color
	l.TextTransparency = 0.08
	l.FontFace = HAND
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.Rotation = rot or 0
	l.Parent = parent
	return l
end

local function build(board: BasePart)
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Giz"
	sg.Face = Enum.NormalId.Front
	sg.CanvasSize = Vector2.new(750, 425)
	sg.LightInfluence = 0.4
	sg.MaxDistance = 220
	sg.Parent = board
	label(sg, "RECORDES DO QUINTAL", UDim2.fromOffset(20, 10), UDim2.new(1, -40, 0, 58), CHALK, Enum.TextXAlignment.Center, -1)
	-- risco de giz embaixo do título e no meio
	local line = Instance.new("Frame")
	line.BackgroundColor3 = CHALK
	line.BackgroundTransparency = 0.3
	line.BorderSizePixel = 0
	line.Position = UDim2.fromOffset(120, 72)
	line.Size = UDim2.fromOffset(510, 3)
	line.Rotation = -0.6
	line.Parent = sg
	local mid = line:Clone()
	mid.Position = UDim2.fromOffset(374, 92)
	mid.Size = UDim2.fromOffset(3, 310)
	mid.Rotation = 1
	mid.Parent = sg
	type Head = { title: string, color: Color3, empty: string }
	local heads: { Head } = {
		{ title = "MAIS FORTES", color = CHALK_YELLOW, empty = "ninguém ainda" },
		{ title = "REIS DA BACIA", color = CHALK_PINK, empty = "ninguém venceu ainda" },
	}
	for c, h in heads do
		local x = if c == 1 then 24 else 394
		label(sg, h.title, UDim2.fromOffset(x, 86), UDim2.fromOffset(330, 40), h.color, Enum.TextXAlignment.Left, if c == 1 then -1.5 else 1)
		local rows: { TextLabel } = {}
		for r = 1, ROWS do
			local row = label(sg, "", UDim2.fromOffset(x + 4, 132 + (r - 1) * 56), UDim2.fromOffset(330, 44), CHALK, Enum.TextXAlignment.Left, ((r % 3) - 1) * 0.7)
			row.TextScaled = false
			row.TextSize = 30
			row.TextTruncate = Enum.TextTruncate.AtEnd
			table.insert(rows, row)
		end
		table.insert(columns, { rows = rows, empty = h.empty })
	end
end

type Entry = { name: string, value: number }

local function fill(col: Column, list: { Entry }, fmt: (n: number) -> string)
	table.sort(list, function(a: Entry, b: Entry)
		return a.value > b.value
	end)
	for r, l in col.rows do
		local e = list[r]
		if e then
			l.Text = `{r}. {e.name}  {fmt(e.value)}`
		elseif r == 1 then
			l.Text = col.empty
		else
			l.Text = ""
		end
	end
end

local function refresh()
	if #columns < 2 then
		return
	end
	local strong: { Entry } = {}
	local kings: { Entry } = {}
	for _, pl in Players:GetPlayers() do
		local p = PlayerData.get(pl)
		if p then
			table.insert(strong, { name = pl.DisplayName, value = p.force })
			local k = p.stats.kings or 0
			if k > 0 then
				table.insert(kings, { name = pl.DisplayName, value = k })
			end
		end
	end
	fill(columns[1], strong, function(n)
		return Formula.short(n)
	end)
	fill(columns[2], kings, function(n)
		return `{n}x`
	end)
end

function Records.init() end

function Records.start()
	local quintal = Workspace:WaitForChild("Quintal", 30)
	local board = quintal and quintal:FindFirstChild("Lousa", true)
	if not board or not board:IsA("BasePart") then
		warn("[Recordes] lousa não encontrada")
		return
	end
	build(board)
	while true do
		local ok, err = pcall(refresh)
		if not ok then
			warn("[Recordes] " .. tostring(err))
		end
		task.wait(8)
	end
end

Records._refresh = refresh

return Records

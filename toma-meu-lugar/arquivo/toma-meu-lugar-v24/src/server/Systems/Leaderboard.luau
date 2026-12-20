--!strict
-- Dois painéis no lobby: quem mais venceu e quem mais tomou lugares, entre todos os servidores.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Parent.World.Kit)
local PlayerData = require(script.Parent.PlayerData)
local Util = require(script.Parent.Parent.Lib.Util)

local Y = Config.Course.BaseY
local REFRESH = 120
local TOP = 8

type Board = { store: OrderedDataStore?, field: "wins" | "takes", rows: { TextLabel } }

local Leaderboard = {}

local boards: { Board } = {}
local lastWritten: { [string]: { [number]: number } } = { wins = {}, takes = {} }
local nameCache: { [number]: string } = {}

local function nameOf(userId: number): string
	local cached = nameCache[userId]
	if cached then
		return cached
	end
	local ok, name = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	local result = if ok and typeof(name) == "string" then name else "???"
	nameCache[userId] = result
	return result
end

local function buildBoard(cf: CFrame, title: string, field: "wins" | "takes", storeName: string)
	-- pasta própria: o mapa (Course) é refeito por Rounds e não pode levar os painéis junto
	local parent: Instance? = Workspace:FindFirstChild("LobbyBoards")
	if not parent then
		local f = Instance.new("Folder")
		f.Name = "LobbyBoards"
		f.Parent = Workspace
		parent = f
	end
	local host = parent :: Instance
	local board = Kit.part(host, Vector3.new(14, 17, 0.8), cf, Kit.P.Night, Enum.Material.SmoothPlastic, { Name = "Board_" .. field })
	Kit.part(host, Vector3.new(15, 18, 0.6), cf * CFrame.new(0, 0, -0.3), Kit.P.Graphite, Enum.Material.Metal, { Name = "BoardFrame" })
	Kit.marquee(host, cf * CFrame.new(0, 0, 0.45), 14.6, 17.6, 1.5, if field == "wins" then Kit.P.Butter else Kit.P.Mint)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0.15
	gui.Parent = board
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0.012, 0)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Parent = gui
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.03, 0)
	pad.Parent = gui
	local head = Instance.new("TextLabel")
	head.BackgroundTransparency = 1
	head.Size = UDim2.fromScale(0.92, 0.13)
	head.Text = title
	head.TextScaled = true
	head.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
	head.TextWrapped = true
	head.TextColor3 = if field == "wins" then Kit.P.Butter else Kit.P.Mint
	head.LayoutOrder = 0
	head.Parent = gui
	local rows = {}
	for i = 1, TOP do
		local row = Instance.new("TextLabel")
		row.BackgroundColor3 = if i % 2 == 0 then Kit.P.Velvet else Kit.P.Deep
		row.BackgroundTransparency = 0.35
		row.Size = UDim2.fromScale(0.9, 0.088)
		row.Text = "…"
		row.TextScaled = true
		row.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)
		row.TextWrapped = true
		row.TextColor3 = if i == 1 then Kit.P.Butter else Kit.P.Cream
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.LayoutOrder = i
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.25, 0)
		corner.Parent = row
		local rp = Instance.new("UIPadding")
		rp.PaddingLeft = UDim.new(0.05, 0)
		rp.Parent = row
		row.Parent = gui
		table.insert(rows, row)
	end
	local ok, store = pcall(function()
		return DataStoreService:GetOrderedDataStore(storeName)
	end)
	table.insert(boards, { store = if ok then store else nil, field = field, rows = rows })
end

local function writeScores()
	for _, player in Players:GetPlayers() do
		local p = PlayerData.get(player)
		if p then
			for _, b in boards do
				local value = if b.field == "wins" then p.wins else p.takes
				if b.store and value > 0 and lastWritten[b.field][player.UserId] ~= value then
					local ok = Util.withRetry(2, "Leaderboard.write", function()
						return (b.store :: OrderedDataStore):SetAsync(`u_{player.UserId}`, value)
					end)
					if ok then
						lastWritten[b.field][player.UserId] = value
					end
				end
			end
		end
	end
end

local function refresh()
	for _, b in boards do
		if b.store then
			local ok, pages = Util.withRetry(2, "Leaderboard.read", function()
				return (b.store :: OrderedDataStore):GetSortedAsync(false, TOP)
			end)
			if ok and pages then
				local entries = (pages :: DataStorePages):GetCurrentPage()
				for i = 1, TOP do
					local e = entries[i]
					if e then
						local userId = tonumber(string.sub(e.key, 3)) or 0
						b.rows[i].Text = `{i}. {nameOf(userId)}  ·  {e.value}`
					else
						b.rows[i].Text = if i == 1 then "seja o primeiro" else ""
					end
				end
			end
		end
	end
end

function Leaderboard.init()
	-- painéis nas laterais do lobby, virados para o centro
	buildBoard(CFrame.new(-16, Y + 10.5, -100.8), "MAIS VITÓRIAS", "wins", "Ranking_Vitorias_v1")
	buildBoard(CFrame.new(16, Y + 10.5, -100.8), "LUGARES TOMADOS", "takes", "Ranking_Tomadas_v1")
end

function Leaderboard.start()
	task.wait(5)
	while true do
		writeScores()
		refresh()
		task.wait(REFRESH)
	end
end

return Leaderboard

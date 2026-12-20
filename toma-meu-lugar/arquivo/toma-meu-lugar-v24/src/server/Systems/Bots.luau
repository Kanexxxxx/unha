--!strict
-- Corredores controlados pelo servidor. Servem para que ninguém jogue sozinho num servidor vazio
-- e para que um Eco sempre tenha alguém para derrubar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local CourseMod = require(script.Parent.Parent.World.Course)
local Bib = require(script.Parent.Parent.Lib.Bib)

type Course = CourseMod.Course

local Bots = {}

local NAMES = {
	"Lumi", "Taro", "Bia_Vento", "Nino", "Cacau", "Pipo", "Juno", "Mabi",
	"Zeca", "Tuca", "Iara", "Dudu", "Kiko", "Nanda", "Rafa", "Lia",
}

local SKIN = {
	Color3.fromRGB(255, 220, 180), Color3.fromRGB(230, 180, 140), Color3.fromRGB(180, 120, 80),
	Color3.fromRGB(120, 80, 50), Color3.fromRGB(90, 60, 40),
}
-- figurino de concorrente de programa: blusa em tom pastel, calça escura de palco
local SHIRT = {
	Config.Colors.Pink, Config.Colors.Mint, Config.Colors.Lilac, Config.Colors.Butter, Config.Colors.Sky,
	Config.Colors.HotPink, Config.Colors.Cream,
}
local PANTS = {
	Config.Colors.Velvet, Config.Colors.Night, Config.Colors.StoneDark, Config.Colors.TealDeep,
}

export type BotHandle = { model: Model, humanoid: Humanoid, root: BasePart, name: string, stop: () -> () }

local folder: Folder? = nil
local rng = Random.new()
local nameIndex = 0

local function botFolder(): Folder
	if folder and folder.Parent then
		return folder
	end
	local f = Instance.new("Folder")
	f.Name = "Bots"
	f.Parent = Workspace
	folder = f
	return f
end

local function pick<T>(list: { T }): T
	return list[rng:NextInteger(1, #list)]
end

function Bots.spawn(course: Course, at: CFrame): BotHandle?
	nameIndex = nameIndex % #NAMES + 1
	local name = NAMES[nameIndex]
	local desc = Instance.new("HumanoidDescription")
	local skin = pick(SKIN)
	desc.HeadColor = skin
	desc.LeftArmColor = skin
	desc.RightArmColor = skin
	local shirt = pick(SHIRT)
	desc.LeftLegColor = pick(PANTS)
	desc.RightLegColor = desc.LeftLegColor
	desc.TorsoColor = shirt
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		warn("[Bots] não consegui criar bot:", model)
		return nil
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or not root:IsA("BasePart") then
		model:Destroy()
		return nil
	end
	model.Name = name
	humanoid.DisplayName = name
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
	humanoid.NameDisplayDistance = 60
	humanoid.WalkSpeed = rng:NextNumber(13.2, 15.4)
	humanoid.BreakJointsOnDeath = false
	model:SetAttribute("Bot", true)
	Bib.attach(model, (nameIndex * 13) % 97 + 1, if shirt == Config.Colors.HotPink then Config.Colors.Mint else Config.Colors.HotPink)
	model:PivotTo(at)
	model.Parent = botFolder()
	root:SetNetworkOwner(nil) -- o servidor simula o bot (empurrões aplicados aqui valem)

	local running = true
	local wpIndex = 1
	-- começa no ponto do caminho mais próximo à frente
	local startZ = at.Position.Z
	for i, wp in course.waypoints do
		if wp.pos.Z > startZ + 1 then
			wpIndex = i
			break
		end
	end

	task.spawn(function()
		task.wait(rng:NextNumber(0.1, 0.6))
		while running and model.Parent and humanoid.Health > 0 do
			local wp = course.waypoints[wpIndex]
			if not wp then
				-- chegou ao fim: anda um pouco pela chegada e para
				humanoid:MoveTo(Vector3.new(rng:NextNumber(-6, 6), Config.Course.BaseY, course.finishZ + 10))
				task.wait(1)
				continue
			end
			local target = wp.pos + Vector3.new(rng:NextNumber(-1.2, 1.2), 0, 0)
			humanoid:MoveTo(target)
			local t0 = os.clock()
			local lastPos = root.Position
			local stuckSince = os.clock()
			while running and model.Parent do
				local flat = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
				if flat.Magnitude < 2.5 then
					break
				end
				if (root.Position - lastPos).Magnitude > 0.8 then
					lastPos = root.Position
					stuckSince = os.clock()
				elseif os.clock() - stuckSince > 1.2 then
					humanoid.Jump = true -- empacou: tenta pular
					stuckSince = os.clock()
				end
				if os.clock() - t0 > 7 then
					break
				end
				humanoid:MoveTo(target) -- MoveTo expira sozinho em 8 s; renova
				task.wait(0.15)
			end
			if wp.jump then
				humanoid.Jump = true
			end
			wpIndex += 1
			-- às vezes hesita antes de um trecho perigoso (dá tempo ao Eco)
			if rng:NextNumber() < 0.25 then
				task.wait(rng:NextNumber(0.3, 1.1))
			end
		end
	end)

	return {
		model = model,
		humanoid = humanoid,
		root = root,
		name = name,
		stop = function()
			running = false
		end,
	}
end

function Bots.clear()
	local f = folder
	if f then
		f:ClearAllChildren()
	end
end

function Bots.init() end
function Bots.start() end

return Bots

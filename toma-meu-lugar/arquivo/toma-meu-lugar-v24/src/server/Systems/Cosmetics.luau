--!strict
-- Rastro equipado em quem corre. Aparece no lobby também: é a vitrine da coleção.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Bib = require(script.Parent.Parent.Lib.Bib)
local Economy = require(script.Parent.Economy)
local PlayerData = require(script.Parent.PlayerData)

local Cosmetics = {}

local function trailFor(player: Player): Catalog.Trail
	local p = PlayerData.get(player)
	local id = if p then p.equippedTrail else Catalog.DefaultTrail
	local trail = Catalog.Trails[id]
	if not trail or (trail.vipOnly and not PlayerData.isVip(player)) then
		return Catalog.Trails[Catalog.DefaultTrail]
	end
	return trail
end

function Cosmetics.auraColor(player: Player): Color3
	local p = PlayerData.get(player)
	local aura = p and Catalog.Auras[p.equippedAura]
	return if aura then aura.color else Catalog.Auras[Catalog.DefaultAura].color
end

function Cosmetics.apply(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local old = root:FindFirstChild("CosmeticTrail")
	if old then
		old:Destroy()
	end
	for _, name in { "TrailA0", "TrailA1" } do
		local a = root:FindFirstChild(name)
		if a then
			a:Destroy()
		end
	end
	local spec = trailFor(player)
	local a0 = Instance.new("Attachment")
	a0.Name = "TrailA0"
	a0.Position = Vector3.new(0, spec.width / 2, 0.4)
	a0.Parent = root
	local a1 = Instance.new("Attachment")
	a1.Name = "TrailA1"
	a1.Position = Vector3.new(0, -spec.width / 2, 0.4)
	a1.Parent = root
	local trail = Instance.new("Trail")
	trail.Name = "CosmeticTrail"
	trail.Attachment0 = a0
	trail.Attachment1 = a1
	trail.Color = ColorSequence.new(spec.color0, spec.color1)
	trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1) })
	trail.Lifetime = 0.55
	trail.LightEmission = spec.light
	trail.FaceCamera = true
	trail.WidthScale = NumberSequence.new(1, 0.2)
	trail.Parent = root
end

function Cosmetics.init()
	Economy.ItemEquipped:Connect(Cosmetics.apply)
	PlayerData.Loaded:Connect(Cosmetics.apply)
end

function Cosmetics.start()
	local function hook(player: Player)
		player.CharacterAdded:Connect(function(character)
			character:WaitForChild("HumanoidRootPart", 5)
			local hum = character:WaitForChild("Humanoid", 5)
			local r15 = hum and hum:IsA("Humanoid") and hum.RigType == Enum.HumanoidRigType.R15
			character:WaitForChild(if r15 then "UpperTorso" else "Torso", 5)
			Cosmetics.apply(player)
			Bib.attach(character, Bib.numberFor(player.UserId))
		end)
	end
	Players.PlayerAdded:Connect(hook)
	for _, player in Players:GetPlayers() do
		hook(player)
	end
end

return Cosmetics

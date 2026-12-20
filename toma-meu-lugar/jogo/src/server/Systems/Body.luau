--!strict
-- O corpo de cada jogador: luvas nas mãos, tênis nos pés, velocidade pelo Pique, corpo mole pronto.
-- O Pique é medido aqui (distância andada a cada meio segundo, com teto contra trapaça).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.Catalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)
local Kit = require(script.Parent.Parent.World.Kit)
local Ragdoll = require(script.Parent.Parent.Lib.Ragdoll)

local G = Config.Growth
local SAMPLE = 0.5

local Body = {}

type Track = { last: Vector3?, carry: number }
local onCharacterRef: (Player, Model) -> ()
local tracks: { [Player]: Track } = {}
local hooked: { [Player]: boolean } = {}

local function hook(player: Player)
	if hooked[player] then
		return
	end
	hooked[player] = true
	player.CharacterAdded:Connect(function(char)
		onCharacterRef(player, char)
	end)
	if player.Character then
		task.spawn(onCharacterRef, player, player.Character)
	end
end

local function nc(): Kit.Props
	return { CanCollide = false, CanQuery = false, CanTouch = false, Massless = true, Anchored = false, CastShadow = false }
end

local function weld(part: BasePart, to: BasePart)
	Kit.weld(part, to)
end

local function limb(char: Model, names: { string }): BasePart?
	for _, n in names do
		local p = char:FindFirstChild(n)
		if p and p:IsA("BasePart") then
			return p
		end
	end
	return nil
end

-- Luva: bola acolchoada + punho de outra cor + costura
local function glove(folder: Instance, hand: BasePart, g: Catalog.Glove, side: number)
	local cf = hand.CFrame * CFrame.new(0, -0.15, 0)
	local fist = Kit.ellipsoid(folder, Vector3.new(1.25, 1.35, 1.35), cf, g.color, Enum.Material.SmoothPlastic, nc())
	weld(fist, hand)
	local cuff = Kit.cyl(folder, 0.5, 1.15, cf * CFrame.new(0, 0.62, 0) * CFrame.Angles(0, 0, math.rad(90)), g.trim, Enum.Material.Fabric, nc())
	weld(cuff, hand)
	local thumb = Kit.ellipsoid(folder, Vector3.new(0.45, 0.7, 0.45), cf * CFrame.new(side * -0.55, 0.1, -0.3) * CFrame.Angles(0, 0, side * 0.4), g.color, Enum.Material.SmoothPlastic, nc())
	weld(thumb, hand)
	if g.id == "trovao" or g.id == "feira" then
		local glow = Kit.ellipsoid(folder, Vector3.new(1.45, 1.55, 1.55), cf, g.trim, Enum.Material.ForceField, nc())
		weld(glow, hand)
	end
	if g.id == "panodeprato" then
		-- xadrez: duas faixas brancas
		for _, y in { -0.25, 0.2 } do
			local band = Kit.cyl(folder, 0.12, 1.3, cf * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90)), g.trim, Enum.Material.Fabric, nc())
			weld(band, hand)
		end
	end
end

-- Tênis: caixa arredondada por cima do pé + sola
local function shoe(folder: Instance, foot: BasePart, s: Catalog.Shoe)
	local cf = foot.CFrame * CFrame.new(0, -0.05, -0.15)
	for _, p in Kit.pillBox(folder, Vector3.new(1.05, 0.6, 1.5), cf, 0.25, s.color, Enum.Material.SmoothPlastic, nc()) do
		weld(p, foot)
	end
	local sole = Kit.part(folder, Vector3.new(1.1, 0.18, 1.6), cf * CFrame.new(0, -0.32, 0), s.trim, Enum.Material.Rubber, nc())
	weld(sole, foot)
	if s.id == "mola" then
		local spring = Kit.cyl(folder, 0.5, 0.5, cf * CFrame.new(0, -0.6, 0.3) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(190, 190, 205), Enum.Material.DiamondPlate, nc())
		weld(spring, foot)
	elseif s.id == "foguete" then
		local nozzle = Kit.cyl(folder, 0.5, 0.45, cf * CFrame.new(0, 0, 0.9) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(80, 80, 96), Enum.Material.Metal, nc())
		nozzle.Name = "Nozzle"
		weld(nozzle, foot)
	elseif s.id == "nuvem" then
		for i = -1, 1 do
			local puff = Kit.ball(folder, 0.7, (cf * CFrame.new(i * 0.35, -0.4, i * 0.4)).Position, Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, nc())
			weld(puff, foot)
		end
	end
end

local function dress(player: Player)
	local char = player.Character
	local p = PlayerData.get(player)
	if not char or not p then
		return
	end
	local old = char:FindFirstChild("Equipamento")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "Equipamento"
	local g = Catalog.glove(p.glove)
	local s = Catalog.shoe(p.shoe)
	local rh = limb(char, { "RightHand", "Right Arm" })
	local lh = limb(char, { "LeftHand", "Left Arm" })
	local rf = limb(char, { "RightFoot", "Right Leg" })
	local lf = limb(char, { "LeftFoot", "Left Leg" })
	if g then
		if rh then
			glove(folder, rh, g, 1)
		end
		if lh then
			glove(folder, lh, g, -1)
		end
	end
	if s then
		if rf then
			shoe(folder, rf, s)
		end
		if lf then
			shoe(folder, lf, s)
		end
	end
	folder.Parent = char
	char:SetAttribute("Glove", p.glove)
	char:SetAttribute("Shoe", p.shoe)
end

onCharacterRef = function(player: Player, char: Model)
	tracks[player] = { last = nil, carry = 0 }
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum or not hum:IsA("Humanoid") then
		return
	end
	Ragdoll.prepare(char)
	-- espera o corpo montar (mãos e pés)
	char:WaitForChild("RightHand", 5)
	dress(player)
end

local function sample()
	for player, tr in tracks do
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local p = PlayerData.get(player)
		if char and root and root:IsA("BasePart") and hum and p then
			local pos = root.Position * Vector3.new(1, 0, 1)
			local last = tr.last
			tr.last = pos
			if last and not char:GetAttribute("Ragdolled") then
				local d = (pos - last).Magnitude
				-- teto: no máximo a velocidade atual com folga (teleporte/trapaça não conta)
				local cap = (G.BaseWalkSpeed + G.MaxExtraSpeed) * SAMPLE * 1.25
				if d > 0.4 and d <= cap then
					tr.carry += d
					local whole = math.floor(tr.carry / G.PiquePerStuds)
					if whole >= 1 then
						tr.carry -= whole * G.PiquePerStuds
						Economy.addPique(player, whole)
					end
				end
			end
			local carrying = Nests.isCarrying(char)
			local speed = Formula.walkSpeed(p.pique, carrying)
			if math.abs(hum.WalkSpeed - speed) > 0.05 then
				hum.WalkSpeed = speed
			end
			player:SetAttribute("Speed", speed)
		end
	end
end

function Body.init()
	Players.PlayerAdded:Connect(hook)
	Players.PlayerRemoving:Connect(function(player)
		tracks[player] = nil
		hooked[player] = nil
	end)
	PlayerData.Loaded:Connect(function(player)
		dress(player)
	end)
	Economy.Equipped:Connect(dress)
end

function Body.start()
	-- quem entrou antes do sistema ligar
	for _, player in Players:GetPlayers() do
		hook(player)
	end
	while true do
		task.wait(SAMPLE)
		sample()
	end
end

Body._dress = dress

return Body

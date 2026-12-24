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
local Achados = require(script.Parent.Achados)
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

-- Luva: bola acolchoada + punho de outra cor + costura. `k` acompanha o tamanho da mão da pessoa
local function glove(folder: Instance, hand: BasePart, g: Catalog.Glove, side: number)
	local k = math.clamp(hand.Size.X / 0.98, 0.42, 1.1)
	local cf = hand.CFrame * CFrame.new(0, -0.12 * k, 0)
	local fist = Kit.ellipsoid(folder, Vector3.new(1.14, 1.22, 1.24) * k, cf, g.color, Enum.Material.SmoothPlastic, nc())
	weld(fist, hand)
	-- punho: um rolinho macio, sem quina
	local cuff = Kit.ellipsoid(folder, Vector3.new(1.12, 0.56, 1.12) * k, cf * CFrame.new(0, 0.52 * k, 0), g.trim, Enum.Material.Fabric, nc())
	weld(cuff, hand)
	local thumb = Kit.ellipsoid(folder, Vector3.new(0.42, 0.66, 0.42) * k, cf * CFrame.new(side * -0.5 * k, 0.1 * k, -0.28 * k) * CFrame.Angles(0, 0, side * 0.4), g.color, Enum.Material.SmoothPlastic, nc())
	weld(thumb, hand)
	if g.id == "trovao" or g.id == "feira" then
		local glow = Kit.ellipsoid(folder, Vector3.new(1.32, 1.4, 1.42) * k, cf, g.trim, Enum.Material.ForceField, nc())
		weld(glow, hand)
	end
	if g.id == "panodeprato" then
		-- xadrez: duas faixas brancas
		for _, y in { -0.25, 0.2 } do
			local band = Kit.cyl(folder, 0.1 * k, 1.19 * k, cf * CFrame.new(0, y * k, 0) * CFrame.Angles(0, 0, math.rad(90)), g.trim, Enum.Material.Fabric, nc())
			weld(band, hand)
		end
	end
end

-- Tênis: cano e bico arredondados, com sola de ponta redonda (dois discos e um miolo)
local UP = CFrame.Angles(0, 0, math.rad(90))
local function shoe(folder: Instance, foot: BasePart, s: Catalog.Shoe)
	local k = math.clamp(foot.Size.X / 1, 0.42, 1.1)
	-- a sola encosta no chão: a base do pé é a referência, não o centro
	local cf = foot.CFrame * CFrame.new(0, -foot.Size.Y / 2, -0.12 * k)
	local function put(x: BasePart)
		weld(x, foot)
	end
	put(Kit.ellipsoid(folder, Vector3.new(1.02, 0.98, 1.06) * k, cf * CFrame.new(0, 0.3 * k, 0.22 * k), s.color, Enum.Material.Fabric, nc()))
	put(Kit.ellipsoid(folder, Vector3.new(1.06, 0.66, 1.1) * k, cf * CFrame.new(0, 0.24 * k, -0.36 * k), s.color, Enum.Material.SmoothPlastic, nc()))
	put(Kit.ellipsoid(folder, Vector3.new(0.34, 0.2, 0.62) * k, cf * CFrame.new(0, 0.56 * k, -0.2 * k) * CFrame.Angles(math.rad(-24), 0, 0), s.trim, Enum.Material.Fabric, nc()))
	for _, z in { -0.36, 0.26 } do
		put(Kit.cyl(folder, 0.17 * k, 1.12 * k, cf * CFrame.new(0, 0.07 * k, z * k) * UP, s.trim, Enum.Material.Rubber, nc()))
	end
	put(Kit.part(folder, Vector3.new(1.12, 0.17, 0.62) * k, cf * CFrame.new(0, 0.07 * k, -0.05 * k), s.trim, Enum.Material.Rubber, nc()))
	if s.id == "mola" then
		put(Kit.cyl(folder, 0.3 * k, 0.5 * k, cf * CFrame.new(0, -0.14 * k, 0.24 * k) * UP, Color3.fromRGB(190, 190, 205), Enum.Material.DiamondPlate, nc()))
	elseif s.id == "foguete" then
		local nozzle = Kit.cyl(folder, 0.5 * k, 0.42 * k, cf * CFrame.new(0, 0.3 * k, 0.84 * k) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(80, 80, 96), Enum.Material.Metal, nc())
		nozzle.Name = "Nozzle"
		put(nozzle)
	elseif s.id == "nuvem" then
		for i = -1, 1 do
			put(Kit.ball(folder, 0.62 * k, (cf * CFrame.new(i * 0.34 * k, 0.02 * k, i * 0.4 * k)).Position, Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, nc()))
		end
	end
end

-- Coroa do Rei da Bacia: tampinhas de garrafa amassadas presas num arame em volta da cabeça
local CAPS = { Color3.fromRGB(196, 44, 40), Color3.fromRGB(226, 170, 40), Color3.fromRGB(40, 110, 70), Color3.fromRGB(230, 230, 226), Color3.fromRGB(40, 80, 150) }
local function crown(folder: Instance, head: BasePart)
	local top = head.CFrame * CFrame.new(0, head.Size.Y * 0.5 + 0.05, 0)
	local r = math.max(head.Size.X, head.Size.Z) * 0.42
	local wire = Kit.ring(folder, top * CFrame.Angles(0, 0, math.rad(90)), r, 0.08, Color3.fromRGB(200, 170, 90), Enum.Material.Metal, 20)
	for _, w in wire do
		w.CanCollide = false
		w.CanQuery = false
		w.CanTouch = false
		w.Massless = true
		w.CastShadow = false
		weld(w, head)
	end
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		local cf = top * CFrame.Angles(0, -a, 0) * CFrame.new(0, 0.28 + (i % 2) * 0.12, -r) * CFrame.Angles(math.rad(-15), 0, 0)
		local cap = Kit.cyl(folder, 0.16, 0.58, cf * CFrame.Angles(0, math.rad(90), 0), CAPS[i % #CAPS + 1], Enum.Material.Metal, nc())
		weld(cap, head)
		local inner = Kit.cyl(folder, 0.17, 0.4, cf * CFrame.Angles(0, math.rad(90), 0), CAPS[(i + 2) % #CAPS + 1], Enum.Material.SmoothPlastic, nc())
		weld(inner, head)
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
	local head = limb(char, { "Head" })
	if head and player:GetAttribute("RingKing") == true then
		crown(folder, head)
	end
	folder.Parent = char
	char:SetAttribute("Glove", p.glove)
	char:SetAttribute("Shoe", p.shoe)
end

-- Todo mundo do mesmo tamanho no quintal, seja o boneco padrão, um gigante ou um miudinho: assim as
-- casas e as árvores ficam grandes para qualquer um, e ninguém leva vantagem no soco.
local function heightOf(char: Model, hum: Humanoid): number?
	local root = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	if not root or not root:IsA("BasePart") or not head or not head:IsA("BasePart") then
		return nil
	end
	local s = char:GetScale()
	if hum.RigType == Enum.HumanoidRigType.R6 then
		return 5 * s
	end
	local up = root.CFrame:PointToObjectSpace(head.Position).Y
	-- corpo ainda desmontado: usa a medida do boneco padrão
	if up < 0.4 * s or up > 6 * s then
		up = 1.73 * s
	end
	return hum.HipHeight + root.Size.Y / 2 + up + math.min(head.Size.Y, 2 * s) / 2
end

function Body.fit(char: Model): number
	local hum = char:FindFirstChildOfClass("Humanoid")
	local h = hum and heightOf(char, hum)
	if not hum or not h or h < 0.5 then
		return 1
	end
	local k = math.clamp(Config.Avatar.Height / h, 0.25, 1.6)
	if math.abs(k - 1) > 0.02 then
		char:ScaleTo(char:GetScale() * k)
	end
	-- o pulo e o passo não encolhem junto
	hum.UseJumpPower = false
	hum.JumpHeight = Config.Avatar.JumpHeight
	char:SetAttribute("Escala", char:GetScale())
	return char:GetScale()
end

onCharacterRef = function(player: Player, char: Model)
	tracks[player] = { last = nil, carry = 0 }
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum or not hum:IsA("Humanoid") then
		return
	end
	-- espera o corpo montar (mãos, pés, cabelo e roupa) antes de medir
	char:WaitForChild("RightHand", 5)
	local t0 = os.clock()
	while not player:HasAppearanceLoaded() and os.clock() - t0 < 6 and char.Parent do
		task.wait(0.1)
	end
	if not char.Parent then
		return
	end
	Body.fit(char)
	Ragdoll.prepare(char)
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
				local cap = (G.BaseWalkSpeed + G.MaxExtraSpeed) * SAMPLE * 1.25 * G.SkateFactor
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
			local speed = Formula.walkSpeed(p.pique, carrying, PlayerData.passes(player)) * Achados.pressa(player)
			if math.abs(hum.WalkSpeed - speed) > 0.05 then
				hum.WalkSpeed = speed
			end
			player:SetAttribute("Speed", speed)
		end
	end
end

function Body.init()
	Players.PlayerAdded:Connect(function(player)
		player:GetAttributeChangedSignal("RingKing"):Connect(function()
			dress(player)
		end)
	end)
	for _, player in Players:GetPlayers() do
		player:GetAttributeChangedSignal("RingKing"):Connect(function()
			dress(player)
		end)
	end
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

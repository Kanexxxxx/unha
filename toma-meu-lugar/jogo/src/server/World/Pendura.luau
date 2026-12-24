--!strict
-- O que pende das árvores: manga, cipó e o balanço de pneu. Cada um é uma peça solta, presa por cima.
-- Manga e cipó só têm desenho e balançam no aparelho de cada pessoa (client/Mundo). O balanço de pneu é
-- física de verdade: dobradiça no galho e um assento. Quem senta comanda (client/Balanco).

local Workspace = game:GetService("Workspace")

local Kit = require(script.Parent.Kit)
local TrecoModels = require(script.Parent.TrecoModels)

local Pendura = {}

-- onde cada coisa prende na copa (medido na malha da árvore, tamanho 1)
local MANGA: { Vector3 } = {
	Vector3.new(2.42, 4.87, 0.43), Vector3.new(1.36, 4.54, 1.45), Vector3.new(0.62, 4.55, 2.23),
	Vector3.new(-0.88, 4.78, 1.9), Vector3.new(-2.22, 4.59, 1.15), Vector3.new(-2.39, 4.34, -0.39),
	Vector3.new(-2.28, 4.45, -1.56), Vector3.new(-0.28, 4.88, -2.29), Vector3.new(1.4, 4.96, -2.56),
}
local CIPO: { Vector3 } = {
	Vector3.new(2.25, 7.1, 0.82), Vector3.new(-0.82, 7.9, 2.25), Vector3.new(-2.18, 8.5, 1.01), Vector3.new(-2.82, 7.6, -1.03),
	Vector3.new(-1.27, 7.3, -2.72), Vector3.new(0.82, 7.4, -2.25), Vector3.new(2.72, 7.6, -1.27),
}
local GALHO = Vector3.new(2.6, 3.74, -1.38) -- ponta do galho, onde a corda dá o nó
local PNEU = 0.88
local CENTRO = 2.95 -- da dobradiça ao meio do pneu

local swings: { { hub: BasePart, seat: Seat } } = {}
Pendura.swings = swings

local function hang(parent: Instance, key: string, at: CFrame, k: number, kind: string)
	local mp, cf = TrecoModels.meshClone("ilha_" .. key)
	if not mp or not cf then
		return
	end
	mp.Size *= k
	mp.CFrame = at * CFrame.new(cf.Position * k) * cf.Rotation
	mp.CanCollide = false
	mp.CanTouch = false
	mp.CanQuery = false
	mp.Name = key
	mp:SetAttribute("Pende", kind)
	mp:SetAttribute("Preso", at.Position)
	mp.Parent = parent
end

local function swing(parent: Instance, base: CFrame, k: number)
	local mesh, cf = TrecoModels.meshClone("ilha_pneu")
	if not mesh or not cf then
		return
	end
	local s = PNEU * k
	local pivot = base * CFrame.new(GALHO * k)
	local m = Kit.model(parent, "BalancoDePneu")
	local hub = Kit.part(m, Vector3.one * 0.4, pivot, Color3.new(), nil, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false, Name = "Galho" })
	local seat = Instance.new("Seat")
	seat.Name = "Assento"
	seat.Size = Vector3.new(1.6, 0.3, 1.2)
	seat.Transparency = 1
	seat.CanCollide = false
	seat.CanTouch = false -- só senta quem pede: passar encostando não prende ninguém
	seat.CFrame = pivot * CFrame.new(0, -(CENTRO + 0.42) * s, 0)
	seat.CustomPhysicalProperties = PhysicalProperties.new(4, 0.3, 0)
	seat.Parent = m
	mesh.Size *= s
	mesh.CFrame = pivot * CFrame.new(cf.Position * s) * cf.Rotation
	mesh.CanCollide = false
	mesh.CanTouch = false
	mesh.Massless = true
	mesh.Anchored = false
	mesh.Name = "Pneu"
	mesh.Parent = m
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = seat, mesh
	w.Parent = seat
	local a0 = Instance.new("Attachment")
	a0.Parent = hub
	local a1 = Instance.new("Attachment")
	a1.CFrame = seat.CFrame:ToObjectSpace(pivot)
	a1.Parent = seat
	local h = Instance.new("HingeConstraint")
	h.Attachment0, h.Attachment1 = a0, a1
	h.LimitsEnabled = true
	h.LowerAngle, h.UpperAngle = -80, 80
	h.Restitution = 0.1
	h.Parent = hub
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = "Balançar"
	pr.ObjectText = "Pneu"
	pr.HoldDuration = 0
	pr.MaxActivationDistance = 8
	pr.RequiresLineOfSight = false
	pr.Parent = seat
	pr.Triggered:Connect(function(player)
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 and not seat.Occupant and not (char :: Model):GetAttribute("Ragdolled") then
			seat:Sit(hum)
		end
	end)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local free = seat.Occupant == nil
		pr.Enabled = free
		-- com gente, quem senta manda na física; vazio, volta para o servidor (que faz o vento)
		if free then
			seat:SetNetworkOwner(nil)
		else
			seat:SetNetworkOwnershipAuto()
		end
	end)
	seat:SetAttribute("Balanco", true)
	seat:SetAttribute("Preso", pivot.Position)
	seat.Anchored = false
	table.insert(swings, { hub = hub :: BasePart, seat = seat })
end

-- veste uma árvore recém-plantada; base = pé da árvore, k = tamanho dela
function Pendura.dress(key: string, parent: Instance, base: CFrame, k: number, luck: number, ground: (number, number) -> Vector3)
	if key == "mangueira" then
		for i, p in MANGA do
			hang(parent, "manga", base * CFrame.new(p * k) * CFrame.Angles(0, i * 2.4, 0), k * (0.62 + (i % 3) * 0.07), "fruta")
		end
		-- balanço só onde o pneu passa livre: mede o chão embaixo e nas duas pontas do vaivém
		local clear = luck < 0.8
		for _, z in { 0, -1.7, 1.7 } do
			local p = (base * CFrame.new(GALHO * k + Vector3.new(0, 0, z * k))).Position
			local room = p.Y - ground(p.X, p.Z).Y - (CENTRO + 0.85) * PNEU * k * (if z == 0 then 1 else 0.86)
			clear = clear and room > 0.15 and room < 2.6
		end
		if clear then
			swing(parent, base, k)
		end
	elseif key == "jatobao" then
		for i, p in CIPO do
			if (luck * 97 + i * 3) % 5 < 3.4 then
				hang(parent, "cipo", base * CFrame.new(p * k) * CFrame.Angles(0, i * 1.9, 0), k * (0.7 + (i % 3) * 0.17), "cipo")
			end
		end
	end
end

function Pendura.start()
	-- vazio, o vento dá um empurrãozinho de vez em quando
	task.spawn(function()
		local rng = Random.new()
		for _, s in swings do
			if s.seat:CanSetNetworkOwnership() then
				s.seat:SetNetworkOwner(nil)
			end
		end
		while task.wait(3.2) do
			for _, s in swings do
				if not s.seat.Occupant and s.seat:IsDescendantOf(Workspace) then
					s.seat:ApplyImpulse(s.hub.CFrame.LookVector * s.seat.AssemblyMass * rng:NextNumber(0.6, 2.2))
				end
			end
		end
	end)
end

return Pendura

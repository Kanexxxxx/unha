--!strict
-- O que pende das árvores: manga, cipó e o balanço de pneu. Cada um é uma peça solta, presa por cima.
-- Manga e cipó só têm desenho e balançam no aparelho de cada pessoa (client/Mundo). O balanço de pneu é
-- física de verdade: dobradiça no galho e um assento. Quem senta comanda (client/Balanco).

local Workspace = game:GetService("Workspace")

local Kit = require(script.Parent.Kit)
local Pontos = require(script.Parent.PomarPontos)
local TrecoModels = require(script.Parent.TrecoModels)

local Pendura = {}

-- onde cada coisa prende na copa (medido na malha da árvore, tamanho 1)
local CIPO: { Vector3 } = {
	Vector3.new(2.25, 7.1, 0.82), Vector3.new(-0.82, 7.9, 2.25), Vector3.new(-2.18, 8.5, 1.01), Vector3.new(-2.82, 7.6, -1.03),
	Vector3.new(-1.27, 7.3, -2.72), Vector3.new(0.82, 7.4, -2.25), Vector3.new(2.72, 7.6, -1.27),
}
local GALHO = Vector3.new(2.6, 3.74, -1.38) -- ponta do galho, onde a corda dá o nó
local PNEU = 1.65 -- o pneu é do tamanho da pessoa, seja qual for a mangueira; quem cresce com a árvore é a corda
local CENTRO = 2.95 -- da laçada ao meio do pneu
local BEIRA = 0.85 -- do meio do pneu até a borda de baixo
local FOLGA = 1.1 -- do chão até o pneu parado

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

local function swing(parent: Instance, base: CFrame, k: number, corda: number)
	local mesh, cf = TrecoModels.meshClone("ilha_pneu")
	if not mesh or not cf then
		return
	end
	local s = PNEU
	local pivot = base * CFrame.new(GALHO * k)
	local m = Kit.model(parent, "BalancoDePneu")
	local hub = Kit.part(m, Vector3.one * 0.4, pivot, Color3.new(), nil, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false, Name = "Galho" })
	local seat = Instance.new("Seat")
	seat.Name = "Assento"
	seat.Size = Vector3.new(1.6, 0.3, 1.2)
	seat.Transparency = 1
	seat.CanCollide = false
	seat.CanTouch = false -- só senta quem pede: passar encostando não prende ninguém
	seat.CFrame = pivot * CFrame.new(0, -corda - (CENTRO + 0.42) * s, 0)
	seat.CustomPhysicalProperties = PhysicalProperties.new(4, 0.3, 0)
	seat.Parent = m
	mesh.Size *= s
	mesh.CFrame = pivot * CFrame.new(0, -corda, 0) * CFrame.new(cf.Position * s) * cf.Rotation
	mesh.CanCollide = false
	mesh.CanTouch = false
	mesh.Massless = true
	mesh.Anchored = false
	mesh.Name = "Pneu"
	mesh.Parent = m
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = seat, mesh
	w.Parent = seat
	-- a corda: duas pernas torcidas e um nó a cada braça
	local cor = Color3.fromRGB(214, 190, 142)
	for _, x in { -0.11, 0.11 } do
		local p = Kit.tube(m, (pivot * CFrame.new(x, 0.1, 0)).Position, (pivot * CFrame.new(-x, -corda - 0.2, 0)).Position, 0.15, cor, Enum.Material.Fabric, { CanCollide = false, CanQuery = false, CanTouch = false, Name = "Corda" })
		p.Massless = true
		p.Anchored = false
		local wc = Instance.new("WeldConstraint")
		wc.Part0, wc.Part1 = seat, p
		wc.Parent = seat
	end
	for y = 0, corda, 2.6 do
		local n = Kit.ball(m, 0.46, (pivot * CFrame.new(0, -y, 0)).Position, cor:Lerp(Color3.new(), 0.12), Enum.Material.Fabric, { CanCollide = false, CanQuery = false, CanTouch = false, Name = "No" })
		n.Massless = true
		n.Anchored = false
		local wc = Instance.new("WeldConstraint")
		wc.Part0, wc.Part1 = seat, n
		wc.Parent = seat
	end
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
	pr.Style = Enum.ProximityPromptStyle.Custom -- quem desenha é o Chamado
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

-- Quem mora pendurado: dois inquilinos por região, um nome de cada vez para vizinho não repetir.
-- O ponto é a barriga da copa, medida na malha da árvore (tamanho 1), do lado de fora do tronco.
local INQUILINOS: { [string]: { string } } = {
	feira = { "inqpipa", "inqsacola" }, mata = { "inqonca", "inqjatai" }, igarape = { "inqmartim", "inqjabuti" }, serra = { "inqgralha", "inqmorcego" },
	freezer = { "inqmeia", "inqsino" }, panelao = { "inqtalher", "inqescorredor" }, sertao = { "inqjoao", "inqcalango" }, milharal = { "inqcorvo", "inqbalao" },
}
local BARRIGA: { [string]: Vector3 } = {
	mangueira = Vector3.new(-2.17, 5.2, -1.26), cajueiro = Vector3.new(2.57, 4.3, -1.48), jaqueira = Vector3.new(1.88, 6.2, -1.08), cacaueiro = Vector3.new(0, 4.5, 2.28),
	iperoxo = Vector3.new(1.14, 6, -1.97), pessegueiro = Vector3.new(0, 4.8, 2.34), ipeamarelo = Vector3.new(0, 6.1, -2.28), geladinheira = Vector3.new(0, 6.2, 2.62),
	coxinheira = Vector3.new(0, 5.1, 2.11), umbuzeiro = Vector3.new(3.01, 3.9, -1.74), abacateiro = Vector3.new(-2.15, 5.9, -1.24), pipoqueira = Vector3.new(2.13, 4.7, 0),
}
local FIO = 5 -- do nó lá em cima até o pé da peça, na medida da escultura
local vez: { [string]: number } = {}

local function inquilino(region: string, key: string, parent: Instance, base: CFrame, k: number, luck: number, ground: (number, number) -> Vector3): (BasePart?, number)
	local lista, p = INQUILINOS[region], BARRIGA[key]
	if not lista or not p or luck < 0.45 then -- abaixo disso a mangueira já ganhou o pneu
		return nil, 0
	end
	local topo = (base * CFrame.new(p * k)).Position
	local alto = topo.Y - ground(topo.X, topo.Z).Y
	local s = math.clamp((alto - 5) / FIO, 1.25, 2.8)
	if alto - FIO * s < 4.4 or alto - FIO * s > 10 then
		return nil, 0 -- baixo demais bate na cabeça, alto demais ninguém vê
	end
	local nome = lista[(vez[region] or 0) % #lista + 1]
	local mp, cf = TrecoModels.meshClone("ilha_" .. nome)
	if not mp or not cf then
		return nil, 0
	end
	vez[region] = (vez[region] or 0) + 1
	local fora = base:VectorToWorldSpace(Vector3.new(p.X, 0, p.Z)).Unit
	mp.Size *= s
	mp.CFrame = CFrame.lookAt(topo, topo + fora) * CFrame.new(0, -FIO * s, 0) * CFrame.new(cf.Position * s) * cf.Rotation
	mp.CanCollide = false
	mp.CanTouch = false
	mp.CanQuery = false
	mp.Name = nome
	mp:SetAttribute("Pende", "inquilino")
	mp:SetAttribute("Preso", topo)
	mp:SetAttribute("Soco", true)
	mp.Parent = parent
	return mp, s
end

-- veste uma árvore recém-plantada; base = pé da árvore, k = tamanho dela
function Pendura.dress(region: string, key: string, parent: Instance, base: CFrame, k: number, luck: number, ground: (number, number) -> Vector3): (BasePart?, number)
	local mora, s = inquilino(region, key, parent, base, k, luck, ground)
	local pomar = Pontos[key]
	if pomar then
		for i, p in pomar.pontos do
			local at = (base * CFrame.new(p * k)).Position
			if at.Y < ground(at.X, at.Z).Y + 3.6 then
				continue -- na ladeira, o galho baixo do lado de cima já encostou no barranco
			end
			local preso = mora and mora:GetAttribute("Preso")
			if typeof(preso) == "Vector3" and ((at - preso) * Vector3.new(1, 0, 1)).Magnitude < 1.7 * s then
				continue -- a fruta nasceria dentro do inquilino
			end
			hang(parent, "solta_" .. pomar.fruta, base * CFrame.new(p * k) * CFrame.Angles(0, i * 2.4, 0), k * (0.92 + (i % 3) * 0.12), "fruta")
		end
	end
	if key == "mangueira" then
		-- balanço só onde o pneu passa livre: mede o chão embaixo e nas duas pontas do vaivém
		local topo = (base * CFrame.new(GALHO * k)).Position
		local corda = topo.Y - ground(topo.X, topo.Z).Y - FOLGA - (CENTRO + BEIRA) * PNEU
		local L = corda + (CENTRO + BEIRA) * PNEU
		local clear = luck < 0.4 and corda > 1
		for _, a in { -1, -0.7, -0.35, 0.35, 0.7, 1 } do
			local p = (base * CFrame.new(GALHO * k + Vector3.new(0, 0, math.sin(a) * L))).Position
			clear = clear and topo.Y - math.cos(a) * L - ground(p.X, p.Z).Y > 0.4
		end
		if clear then
			swing(parent, base, k, corda)
		end
	elseif key == "jatobao" then
		for i, p in CIPO do
			local at = (base * CFrame.new(p * k)).Position
			if (luck * 97 + i * 3) % 5 < 3.4 and at.Y > ground(at.X, at.Z).Y + 9 * k * 0.3 then
				hang(parent, "cipo", base * CFrame.new(p * k) * CFrame.Angles(0, i * 1.9, 0), k * (0.7 + (i % 3) * 0.17), "cipo")
			end
		end
	end
	return mora, s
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

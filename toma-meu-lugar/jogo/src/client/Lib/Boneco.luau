--!strict
-- A pessoa viva dentro de uma vitrine. Numa janelinha não há física nem animação do Roblox, então o esqueleto é
-- movido aqui, junta por junta: ela respira, troca o peso de perna, olha em volta e, quando `mostra` é chamado,
-- ergue as luvas e dá um pulinho. Chapéu, luva e calçado seguem o membro em que estão presos.

local Boneco = {}

type Junta = { parte: BasePart, pai: BasePart, c0: CFrame, c1: CFrame }
type Preso = { parte: BasePart, pai: BasePart, desvio: CFrame }
export type Jogo = { raiz: BasePart, onde: CFrame, juntas: { Junta }, presos: { Preso }, r15: boolean, k: number, mostrou: number }

function Boneco.novo(m: Model): Jogo?
	local raiz = m:FindFirstChild("HumanoidRootPart")
	if not raiz or not raiz:IsA("BasePart") then
		return nil
	end
	local de: { [BasePart]: Junta } = {}
	for _, d in m:GetDescendants() do
		if d:IsA("Motor6D") and d.Part0 and d.Part1 then
			local p1 = d.Part1 :: BasePart
			de[p1] = { parte = p1, pai = d.Part0 :: BasePart, c0 = d.C0, c1 = d.C1:Inverse() }
		elseif d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
			local a0, a1 = d.Attachment0 :: Attachment, d.Attachment1 :: Attachment
			if a0.Parent and a0.Parent:IsA("BasePart") and a1.Parent and a1.Parent:IsA("BasePart") then
				de[a1.Parent] = { parte = a1.Parent, pai = a0.Parent, c0 = a0.CFrame, c1 = a1.CFrame:Inverse() }
			end
		end
	end
	-- do tronco para as pontas: quem é filho só anda depois do pai
	local juntas: { Junta } = {}
	local posto: { [BasePart]: boolean } = { [raiz] = true }
	local mudou = true
	while mudou do
		mudou = false
		for parte, j in de do
			if not posto[parte] and posto[j.pai] then
				posto[parte] = true
				table.insert(juntas, j)
				mudou = true
			end
		end
	end
	if #juntas == 0 then
		return nil
	end
	local presos: { Preso } = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and not posto[d] then
			local pai: BasePart? = nil
			for _, s in d:GetChildren() do
				if (s:IsA("Weld") or s:IsA("WeldConstraint") or s:IsA("ManualWeld")) and s.Part0 and s.Part1 then
					local outro = if s.Part0 == d then s.Part1 else s.Part0
					if outro and posto[outro] then
						pai = outro
					end
				end
			end
			if not pai then
				local perto = math.huge
				for p in posto do
					local l = (p.Position - d.Position).Magnitude
					if l < perto then
						pai, perto = p, l
					end
				end
			end
			if pai then
				table.insert(presos, { parte = d, pai = pai, desvio = pai.CFrame:ToObjectSpace(d.CFrame) })
			end
		end
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	local altura = m:GetExtentsSize().Y
	return { raiz = raiz, onde = raiz.CFrame, juntas = juntas, presos = presos, r15 = m:FindFirstChild("UpperTorso") ~= nil, k = altura / 5, mostrou = -9 }
end

function Boneco.mostra(b: Jogo, t: number)
	b.mostrou = t
end

local A = CFrame.Angles
local function suave(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

function Boneco.posa(b: Jogo, t: number)
	local sopro = math.sin(t * 1.9)
	local peso = math.sin(t * 0.55)
	-- olha para um lado, espera, olha para o outro
	local olha = math.clamp(math.sin(t * 0.8) * 2.2, -1, 1) * 0.42
	local d = t - b.mostrou
	local g = if d >= 0 and d < 1.7 then suave(d / 0.22) * (1 - suave((d - 1.25) / 0.45)) else 0
	local pulo = if d >= 0 and d < 0.5 then math.sin(d / 0.5 * math.pi) * 0.55 * b.k else 0
	local soca = g * math.sin(math.max(0, d) * 16) * 0.16
	local giro: { [string]: CFrame } = if b.r15
		then {
			LowerTorso = A(0, peso * 0.07, peso * 0.035) + Vector3.new(peso * 0.05, sopro * 0.02 - 0.02, 0) * b.k,
			UpperTorso = A(sopro * 0.025 - g * 0.08, -peso * 0.05, -peso * 0.05),
			Head = A(-sopro * 0.02 + g * 0.1, olha * (1 - g), 0),
			RightUpperArm = A(0.1 + sopro * 0.03 + g * 1.1 + soca, 0, 0.16 + g * 0.5),
			LeftUpperArm = A(0.1 - sopro * 0.03 + g * 1.1 - soca, 0, -0.16 - g * 0.5),
			RightLowerArm = A(0.38 + sopro * 0.04 + g * 1.5, 0, 0),
			LeftLowerArm = A(0.38 - sopro * 0.04 + g * 1.5, 0, 0),
			RightHand = A(0.1, 0, 0),
			LeftHand = A(0.1, 0, 0),
			RightUpperLeg = A(0.02 - peso * 0.03, 0, 0.06 - peso * 0.035),
			LeftUpperLeg = A(0.02 + peso * 0.03, 0, -0.06 - peso * 0.035),
			RightLowerLeg = A(-0.04 - math.max(0, peso) * 0.05, 0, 0),
			LeftLowerLeg = A(-0.04 - math.max(0, -peso) * 0.05, 0, 0),
		}
		else {}
	b.raiz.CFrame = b.onde + Vector3.new(0, pulo + (if b.r15 then 0 else sopro * 0.03 * b.k), 0)
	for _, j in b.juntas do
		local f = giro[j.parte.Name]
		j.parte.CFrame = j.pai.CFrame * j.c0 * (f or CFrame.identity) * j.c1
	end
	for _, p in b.presos do
		p.parte.CFrame = p.pai.CFrame * p.desvio
	end
end

return Boneco

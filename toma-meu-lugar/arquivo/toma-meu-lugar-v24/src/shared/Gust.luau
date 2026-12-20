--!strict
-- Empurrão contínuo de vento. Somar velocidade direto no boneco quase não funciona no chão
-- (o Humanoid "corrige" a cada quadro), então usamos uma força temporária na raiz.
-- Serve para o jogador (no celular dele) e para os bots (no servidor).

local Gust = {}

local ACCEL = 150 -- studs/s² na direção do vento

local function force(root: BasePart): VectorForce
	local existing = root:FindFirstChild("Rajada")
	if existing and existing:IsA("VectorForce") then
		return existing
	end
	local att = root:FindFirstChild("RajadaAnexo")
	if not att then
		local a = Instance.new("Attachment")
		a.Name = "RajadaAnexo"
		a.Parent = root
		att = a
	end
	local vf = Instance.new("VectorForce")
	vf.Name = "Rajada"
	vf.RelativeTo = Enum.ActuatorRelativeTo.World
	vf.ApplyAtCenterOfMass = true
	vf.Attachment0 = att :: Attachment
	vf.Force = Vector3.zero
	vf.Parent = root
	return vf
end

-- chame a cada quadro enquanto o corpo estiver na zona do vento
function Gust.push(root: BasePart, dir: Vector3, maxSpeed: number)
	local unit = if dir.Magnitude > 0 then dir.Unit else Vector3.xAxis
	local vf = force(root)
	local along = root.AssemblyLinearVelocity:Dot(unit)
	vf.Force = if along < maxSpeed then unit * root.AssemblyMass * ACCEL else Vector3.zero
end

function Gust.stop(root: BasePart)
	local vf = root:FindFirstChild("Rajada")
	if vf then
		vf:Destroy()
	end
	local att = root:FindFirstChild("RajadaAnexo")
	if att then
		att:Destroy()
	end
end

return Gust

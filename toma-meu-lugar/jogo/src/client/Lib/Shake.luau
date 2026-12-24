--!strict
-- Tremor de câmera e "soco" de campo de visão. Aplicado depois da câmera do Roblox,
-- então funciona tanto com a câmera normal quanto com a câmera fixa do Eco.
-- Pequeno e raro: só em golpe, troca de lugar e vitória.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GuiService = game:GetService("GuiService")

local Shake = {}

-- quem ligou "reduzir movimento" no aparelho recebe só um sopro do tremor e nenhum puxão de lente
function Shake.calmo(): boolean
	local ok, v = pcall(function()
		return GuiService.ReducedMotionEnabled
	end)
	return ok and v == true
end

local trauma = 0
local fovKick = 0
local baseFov = 70
local seed = math.random() * 1000
local applied = CFrame.identity -- o que o tremor somou no quadro anterior

function Shake.add(amount: number)
	trauma = math.min(if Shake.calmo() then 0.25 else 1, trauma + amount * (if Shake.calmo() then 0.3 else 1))
end

function Shake.kick(degrees: number)
	if not Shake.calmo() then
		fovKick = math.max(fovKick, degrees)
	end
end

function Shake.init()
	-- desfaz o tremor antes da câmera do Roblox ler a posição, senão a mira "escorrega"
	RunService:BindToRenderStep("ObsShakeUndo", Enum.RenderPriority.Camera.Value - 1, function()
		local cam = Workspace.CurrentCamera
		if cam and applied ~= CFrame.identity then
			cam.CFrame = cam.CFrame * applied:Inverse()
			applied = CFrame.identity
		end
	end)
	RunService:BindToRenderStep("ObsShake", Enum.RenderPriority.Camera.Value + 2, function(dt)
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		if trauma > 0 then
			local t = os.clock() * 28
			local k = trauma * trauma
			local rx = (math.noise(seed, t) * 2) * k * 1.6
			local ry = (math.noise(seed + 10, t) * 2) * k * 1.6
			local rz = (math.noise(seed + 20, t) * 2) * k * 2.2
			applied = CFrame.Angles(math.rad(rx), math.rad(ry), math.rad(rz))
			cam.CFrame = cam.CFrame * applied
			trauma = math.max(0, trauma - dt * 1.8)
		end
		if fovKick > 0.01 then
			-- numa cena com câmera própria quem manda na lente é a cena
			if cam.CameraType == Enum.CameraType.Scriptable then
				fovKick = 0
				return
			end
			cam.FieldOfView = baseFov + fovKick
			fovKick = fovKick * math.exp(-dt * 6)
		elseif cam.FieldOfView ~= baseFov and fovKick > 0 then
			fovKick = 0
			cam.FieldOfView = baseFov
		end
	end)
end

return Shake

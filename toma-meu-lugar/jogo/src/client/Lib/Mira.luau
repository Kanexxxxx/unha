--!strict
-- O alvo no chão embaixo de quem o seu soco pega AGORA. Se a marca está lá, o soco acerta; se não está, falta chegar.
-- (Antes o corpo virava para gente que o braço ainda não alcançava, e o soco parecia falhar sem motivo.)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Config = require(ReplicatedStorage.Shared.Config)
local Ui = require(script.Parent.Ui)

local Mira = {}

local ALVO = 9 -- casa do alvo na folha de marcas
local chao: Part? = nil
local folha: ImageLabel? = nil
local atual: BasePart? = nil
local desde = 0

local function monta(): (Part, ImageLabel)
	local c, f = chao, folha
	if c and f and c.Parent then
		return c, f
	end
	local novo: Part = Ui.new("Part", { Name = "MiraDoSoco", Size = Vector3.new(5, 0.05, 5), Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Parent = Workspace })
	local sg: SurfaceGui = Ui.new("SurfaceGui", { Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(256, 256), LightInfluence = 0.2, Parent = novo })
	local im: ImageLabel = Ui.new("ImageLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Arte.ef_marcas, ImageColor3 = Config.Colors.Tomato,
		ImageRectOffset = Vector2.new(ALVO % 4 * 256, ALVO // 4 * 256), ImageRectSize = Vector2.new(256, 256), Parent = sg,
	})
	chao, folha = novo, im
	return novo, im
end

-- `alvo` = quem o soco pega agora (nil = ninguém). Chamar a cada quadro.
function Mira.passo(alvo: BasePart?, t: number)
	if alvo ~= atual then
		atual = alvo
		desde = t
	end
	if not alvo then
		local c = chao
		if c then
			c.Position = Vector3.new(0, -500, 0)
		end
		return
	end
	local c, im = monta()
	local entra = math.clamp((t - desde) / 0.14, 0, 1)
	local lado = 5 + (1 - entra) * 4 -- fecha em cima da pessoa, como quem ajusta a pontaria
	c.Size = Vector3.new(lado, 0.05, lado)
	c.Position = alvo.Position - Vector3.new(0, alvo.Size.Y * 0.5 + 1.15, 0)
	im.Rotation = t * 40 % 360
	im.ImageTransparency = 0.75 - 0.6 * entra
end

function Mira._parte(): Part?
	return chao
end

return Mira

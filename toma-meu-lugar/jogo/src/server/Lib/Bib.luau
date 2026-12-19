--!strict
-- Crachá de participante preso no peito de quem corre (gente e bot): cartão creme com faixa colorida
-- em cima e o número grande, o mesmo "Nº" que aparece no crachá da tela de cada jogador.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local C = Config.Colors

local Bib = {}

-- Mesmo cálculo do HUD (Hud.luau): o número do jogador não muda entre partidas.
function Bib.numberFor(userId: number): number
	return userId % 97 + 1
end

function Bib.attach(character: Model, number: number, color: Color3?)
	local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not torso or not torso:IsA("BasePart") then
		return
	end
	local old = character:FindFirstChild("Cracha")
	if old then
		old:Destroy()
	end
	local stripe = color or C.HotPink
	local card = Instance.new("Part")
	card.Name = "Cracha"
	card.Size = Vector3.new(0.95, 0.72, 0.06)
	card.Color = C.Cream
	card.Material = Enum.Material.SmoothPlastic
	card.CanCollide = false
	card.CanQuery = false
	card.CanTouch = false
	card.Massless = true
	card.CastShadow = false
	card.CFrame = torso.CFrame * CFrame.new(0.32, 0.12, -torso.Size.Z / 2 - 0.04) * CFrame.Angles(0, 0, math.rad(-6))
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = torso
	weld.Part1 = card
	weld.Parent = card

	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 120
	sg.LightInfluence = 0.4
	sg.Parent = card
	local band = Instance.new("Frame")
	band.BorderSizePixel = 0
	band.BackgroundColor3 = stripe
	band.Size = UDim2.fromScale(1, 0.26)
	band.Parent = sg
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(0.06, 0.28)
	label.Size = UDim2.fromScale(0.88, 0.7)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextColor3 = C.Night
	label.Text = string.format("Nº %02d", number)
	label.Parent = sg
	card.Parent = character
end

return Bib

--!strict
-- Um estandarte bordado ao lado de cada porta, num mastro de bambu com catavento de galo.
-- Mostra a cara de quem manda naquele lugar nesta semana; vago, mostra o emblema do lugar.
-- (o pano balança no cliente: atributo "Estandarte" com a meia altura)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Fama = require(ReplicatedStorage.Shared.Fama)
local Kit = require(script.Parent.Kit)
local Plantio = require(script.Parent.Plantio)
local TrecoModels = require(script.Parent.TrecoModels)

local Estandartes = {}

local K = 1.15 -- escala do mastro
local LARGO, ALTO = 6, 7.5

type Pano = { fotos: { ImageLabel }, nomes: { TextLabel }, titulos: { TextLabel } }
local panos: { [string]: Pano } = {}

local function lado(part: BasePart, face: Enum.NormalId, id: string, pano: Pano)
	local lugar = Fama.get(id)
	if not lugar then
		return
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Pano"
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 256 / LARGO
	gui.LightInfluence = 1
	gui.MaxDistance = 220
	gui.Parent = part
	local de, tam = Fama.recorte(id)
	local tela = Instance.new("ImageLabel")
	tela.Name = "Tela"
	tela.BackgroundTransparency = 1
	tela.Size = UDim2.fromScale(1, 1)
	tela.Image = (Arte :: any).rk_panos
	tela.ImageRectOffset = de
	tela.ImageRectSize = tam
	tela.Parent = gui
	local foto = Instance.new("ImageLabel")
	foto.Name = "Foto"
	foto.AnchorPoint = Vector2.new(0.5, 0.5)
	foto.Position = UDim2.fromOffset(128, 121)
	foto.Size = UDim2.fromOffset(134, 134)
	foto.BackgroundColor3 = Color3.fromRGB(250, 236, 206)
	foto.Visible = false
	foto.ZIndex = 2
	foto.Parent = tela
	local redondo = Instance.new("UICorner")
	redondo.CornerRadius = UDim.new(0.5, 0)
	redondo.Parent = foto
	local escura = id == "sertao" or id == "milharal" -- nesses dois a faixa é escura
	local tinta = if escura then Color3.fromRGB(255, 232, 178) else Color3.fromRGB(70, 28, 12)
	local function linha(y: number, h: number, fonte: Enum.Font): TextLabel
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromOffset(34, y)
		t.Size = UDim2.fromOffset(188, h)
		t.Font = fonte
		t.TextScaled = true
		t.TextColor3 = tinta
		t.ZIndex = 3
		t.Parent = tela
		return t
	end
	table.insert(pano.fotos, foto)
	table.insert(pano.titulos, linha(210, 13, Enum.Font.Oswald))
	table.insert(pano.nomes, linha(222, 25, Enum.Font.Oswald))
end

local function planta(id: string, cf: CFrame, parent: Instance)
	local m = Kit.model(parent, "Estandarte_" .. id)
	local mastro, mcf = TrecoModels.meshClone("ilha_mastro")
	if mastro and mcf then
		mastro.Size *= K
		mastro.CFrame = cf * CFrame.new(mcf.Position * K) * mcf.Rotation
		mastro.CanCollide = false
		mastro.Name = "Mastro"
		mastro.Parent = m
	end
	-- só a lata e o bambu seguram a pessoa; as fitas não
	Kit.part(m, Vector3.new(1.9, 3, 1.9), cf * CFrame.new(0, 1.5, 0), Color3.new(), Enum.Material.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "Bloqueio" })
	local tecido = Kit.part(m, Vector3.new(LARGO, ALTO, 0.06), cf * CFrame.new(0, 9 * K + 0.24 - ALTO / 2, -0.62), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, Name = "Tecido" })
	tecido:SetAttribute("Estandarte", ALTO / 2)
	local pano: Pano = { fotos = {}, nomes = {}, titulos = {} }
	lado(tecido, Enum.NormalId.Front, id, pano)
	lado(tecido, Enum.NormalId.Back, id, pano)
	panos[id] = pano
	local alvo = Kit.part(m, Vector3.new(1, 1, 1), cf * CFrame.new(0, 4, -0.6), Color3.new(), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, Name = "Alvo" })
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Parede_" .. id
	prompt.ActionText = "Ver quem manda"
	prompt.ObjectText = "Estandarte"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom -- quem desenha é o Chamado
	prompt.Parent = alvo
	Estandartes.poe(id, nil)
end

-- dono do lugar (nil = vago)
function Estandartes.poe(id: string, dono: { u: number, n: string, v: number }?)
	local pano = panos[id]
	local lugar = Fama.get(id)
	if not pano or not lugar then
		return
	end
	for i, foto in pano.fotos do
		foto.Visible = dono ~= nil
		foto.Image = if dono then `rbxthumb://type=AvatarHeadShot&id={dono.u}&w=150&h=150` else ""
		pano.titulos[i].Text = lugar.manda
		pano.nomes[i].Text = if dono then dono.n else "NINGUÉM AINDA"
	end
end

function Estandartes.build()
	local velho = Workspace:FindFirstChild("Estandartes")
	if velho then
		velho:Destroy()
	end
	table.clear(panos)
	local root = Instance.new("Folder")
	root.Name = "Estandartes"
	for _, p in Plantio.portas do
		if Fama.semanal(p.id) then
			local cf = p.frame * CFrame.new(Plantio.AO_LADO)
			local y = if p.id == "quintal" then p.frame.Y else Continente.height(cf.X, cf.Z) - 0.3
			planta(p.id, CFrame.new(cf.X, y, cf.Z) * p.frame.Rotation, root)
		end
	end
	root.Parent = Workspace
end

return Estandartes

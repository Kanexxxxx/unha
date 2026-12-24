--!strict
-- A assinatura do ovo no chão. Dá para saber a raridade sem ler nada: pelo DESENHO em volta, pelo RITMO dele e pelo
-- selo que boia em cima (cada um tem forma própria, então serve também para quem não distingue as cores).
--   comum     caminha de palha, parada
--   raro      roda de estrelas que respira devagar
--   épico     renda de crochê que gira
--   lendário  sol talhado que bate como coração
--   mítico    pétalas numa direção e faíscas na outra
-- Some a uma distância igual para todas: ajuda a escolher entre os ovos à vista, não entrega onde está o lendário.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Config = require(ReplicatedStorage.Shared.Config)
local Ui = require(script.Parent.Ui)

local Marca = {}

Marca.LONGE = 62 -- studs; daqui para lá não aparece nada
local CHEIO = 42 -- daqui para cá aparece inteira

export type Assinatura = { rank: number, tam: number, alto: number, chao: Part, camadas: { ImageLabel }, topo: Part, selo: ImageLabel, luz: PointLight?, visto: number }

type Desenho = { quais: { number }, tam: number, giro: { number } }
-- número = casa na folha de marcas (ferramentas-teste/album/marcas.js)
local DESENHO: { Desenho } = {
	{ quais = { 7 }, tam = 4.6, giro = { 0 } },
	{ quais = { 11 }, tam = 6, giro = { 6 } },
	{ quais = { 5 }, tam = 7.4, giro = { 16 } },
	{ quais = { 14 }, tam = 9, giro = { 10 } },
	{ quais = { 6, 10 }, tam = 10.5, giro = { 26, -18 } },
}

local function invisivel(nome: string, size: Vector3, parent: Instance): Part
	return Ui.new("Part", { Name = nome, Size = size, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Parent = parent })
end

function Marca.novo(parent: Instance, rarity: string, largo: number, alto: number): Assinatura
	local rank = Config.RarityOrder[rarity] or 1
	local cor: Color3 = (Config.RarityColor :: any)[rarity] or Color3.new(1, 1, 1)
	local d = DESENHO[rank]
	local tam = d.tam * math.clamp(largo / 1.1, 0.8, 1.6)
	local chao = invisivel("MarcaOvo", Vector3.new(tam, 0.05, tam), parent)
	local sg: SurfaceGui = Ui.new("SurfaceGui", { Face = Enum.NormalId.Top, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(256, 256), LightInfluence = if rank == 1 then 1 else 0.25, Parent = chao })
	local camadas: { ImageLabel } = {}
	for i, n in d.quais do
		local k = if i == 1 then 1 else 0.58
		table.insert(camadas, Ui.new("ImageLabel", {
			Name = "M" .. n, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(k, k), BackgroundTransparency = 1,
			Image = Arte.ef_marcas, ImageRectOffset = Vector2.new(n % 4 * 256, n // 4 * 256), ImageRectSize = Vector2.new(256, 256),
			ImageColor3 = if rank == 1 then Color3.fromRGB(226, 190, 112) elseif i == 2 then Color3.fromRGB(255, 226, 120) else cor, ZIndex = i, Parent = sg,
		}))
	end
	local topo = invisivel("SeloOvo", Vector3.one * 0.1, parent)
	local lado = 1 + rank * 0.12
	local bb: BillboardGui = Ui.new("BillboardGui", { Size = UDim2.fromScale(lado, lado), LightInfluence = 0, MaxDistance = Marca.LONGE, Parent = topo })
	local selo: ImageLabel = Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Arte.ca_selo, ImageRectOffset = Vector2.new((rank - 1) * 128, 0), ImageRectSize = Vector2.new(128, 128), Parent = bb })
	local luz: PointLight? = nil
	if rank >= 4 then
		luz = Ui.new("PointLight", { Color = cor, Range = 9, Brightness = 0.7, Shadows = false, Parent = topo })
	end
	return { rank = rank, tam = tam, alto = alto, chao = chao, camadas = camadas, topo = topo, selo = selo, luz = luz, visto = 0 }
end

-- batida dupla do coração, de 0 a 1
local function pulso(t: number): number
	local u = t % 1.3
	return math.exp(-((u - 0.12) / 0.07) ^ 2) + 0.6 * math.exp(-((u - 0.38) / 0.09) ^ 2)
end

function Marca.mover(a: Assinatura, pe: Vector3, longe: number, t: number)
	a.visto = t
	local forca = math.clamp((Marca.LONGE - longe) / (Marca.LONGE - CHEIO), 0, 1)
	local respira = if a.rank == 2 then 1 + 0.05 * math.sin(t * 1.6) elseif a.rank == 4 then 1 + 0.12 * pulso(t) else 1
	a.chao.Size = Vector3.new(a.tam * respira, 0.05, a.tam * respira)
	a.chao.CFrame = CFrame.new(pe + Vector3.new(0, 0.12, 0))
	local d = DESENHO[a.rank]
	for i, im in a.camadas do
		im.Rotation = (t * d.giro[i]) % 360
		im.ImageTransparency = 1 - forca * (if a.rank == 1 then 0.8 else 0.9)
	end
	a.topo.CFrame = CFrame.new(pe + Vector3.new(0, a.alto + 1.1 + 0.16 * math.sin(t * 2.1), 0))
	-- de perto a plaquinha do nome já traz o selo: o de cima sai para não repetir nem tampar o ovo
	a.selo.ImageTransparency = 1 - forca * math.clamp((longe - 23) / 6, 0, 1)
	if a.luz then
		a.luz.Brightness = 0.7 * forca * (if a.rank == 4 then 0.7 + 0.5 * pulso(t) else 1)
	end
end

function Marca.apaga(a: Assinatura)
	a.chao:Destroy()
	a.topo:Destroy()
end

return Marca

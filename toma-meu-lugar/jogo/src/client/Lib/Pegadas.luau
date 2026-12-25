--!strict
-- Pegadas no chão. Cada calçado tem a sua sola, cada família de bicho o seu rastro, e o Curupira anda ao contrário.
-- Uma folha só (Arte.pg_rastro, 5x4) e 44 plaquinhas que se revezam: a mais velha dá lugar à mais nova, nada é criado
-- durante o jogo e o rastro nunca se acumula.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Arte = require(ReplicatedStorage.Shared.Arte)

local Pegadas = {}

Pegadas.SOLA = { dedo = 0, escola = 1, mola = 2, foguete = 3, nuvem = 4 } :: { [string]: number }

-- d = desenho na folha; meio = um carimbo só, no centro (pneu, cobra), em vez de pé direito e esquerdo; tras = pisa ao contrário
export type Pe = { d: number, meio: boolean?, tras: boolean?, k: number? }
local AVE: Pe = { d = 5 }
local PATA: Pe = { d = 6 }
local CASCO: Pe = { d = 7, k = 0.85 }
local LAGARTO: Pe = { d = 9, meio = true }
local INSETO: Pe = { d = 12, meio = true }
local COMIDA: Pe = { d = 13, meio = true, k = 0.8 }
local AGUA: Pe = { d = 14, meio = true, k = 0.8 }
local MONSTRO: Pe = { d = 15, k = 1.25 }
local BOTA: Pe = { d = 16 }
local COBRA: Pe = { d = 17, meio = true, k = 1.3 }
local FUNDO: Pe = { d = 19, meio = true }
Pegadas.BICHO = {
	chinelo = { d = 0 }, coxinha = COMIDA, paodequeijo = COMIDA, brigadeiro = COMIDA, pastel = COMIDA, melancia = AGUA, picole = AGUA, nuvem = AGUA,
	piranha = AGUA, boto = AGUA, panela = FUNDO, orelhao = FUNDO, caixadagua = FUNDO, potefeijao = FUNDO, feijoada = FUNDO, sanfona = FUNDO,
	ventilador = FUNDO, mandacaru = FUNDO, lua = COMIDA, galinha = BOTA, galocha = BOTA, calhambeque = { d = 11, meio = true, k = 1.3 },
	capivara = PATA, gatochoque = PATA, caramelo = PATA, tamandua = PATA, loboguara = PATA, preguica = PATA, quati = PATA, tatubola = PATA,
	oncapreta = PATA, ursoisopor = MONSTRO, mapinguari = MONSTRO, lobisomem = MONSTRO, tucano = AVE, galotempo = AVE, pintolixo = AVE, queroquero = AVE, maritaca = AVE,
	urubu = AVE, arara = AVE, rasgamortalha = AVE, mula = CASCO, jegue = CASCO, porcoespiga = CASCO, cabriola = CASCO,
	saci = { d = 8, meio = true, k = 0.7 }, curupira = { d = 8, tras = true }, sagui = { d = 8 }, frevo = { d = 1 }, calango = LAGARTO, teju = MONSTRO,
	jacare = LAGARTO, tartaruga = { d = 10 }, sapo = { d = 10 }, joaninha = INSETO, barata = INSETO, tanajura = INSETO, vagalume = INSETO, mariposa = INSETO,
	morcego = PATA, polvo = { d = 18, meio = true }, morsa = { d = 10 }, boitata = COBRA, boiuna = COBRA,
	ourico = { d = 6, k = 0.7 }, siri = INSETO, anta = { d = 6, k = 1.2 }, coruja = AVE, jabuti = { d = 10 }, peixeboi = AGUA, arraia = { d = 18, meio = true, k = 1.1 }, boifitas = CASCO,
} :: { [string]: Pe }

type Placa = { p: Part, gui: SurfaceGui, img: ImageLabel, gone: number, stay: number, alfa: number }
local placas: { Placa } = {}
Pegadas._placas = placas
local vez = 0
local LADO = 200

function Pegadas.init()
	if #placas > 0 then
		return
	end
	for i = 1, 44 do
		local p = Instance.new("Part")
		p.Name = "Pegada"
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Transparency = 1
		p.Size = Vector3.new(1, 1, 0.05)
		local g = Instance.new("SurfaceGui")
		g.Face = Enum.NormalId.Front
		g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		g.CanvasSize = Vector2.new(LADO, LADO)
		g.LightInfluence = 1
		g.MaxDistance = 90
		g.Enabled = false
		g.Parent = p
		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.Size = UDim2.fromScale(1, 1)
		img.Image = Arte.pg_rastro
		img.ImageRectSize = Vector2.new(LADO, LADO)
		img.Parent = g
		p.Parent = Workspace.Terrain
		placas[i] = { p = p, gui = g, img = img, gone = 0, stay = 1, alfa = 1 }
	end
end

-- `rumo` = para onde anda; `lado` = -1 esquerdo, 1 direito, 0 no centro; `forca` 0..1 = quanto marca
function Pegadas.deixa(desenho: number, cor: Color3, forca: number, at: Vector3, normal: Vector3, rumo: Vector3, lado: number, tam: number, dura: number, chao: RaycastParams?)
	local reto = rumo - normal * rumo:Dot(normal)
	if reto.Magnitude < 0.1 or #placas == 0 then
		return
	end
	reto = reto.Unit
	at += reto:Cross(normal) * lado
	-- o pé pode cair fora da beira de um tronco ou de uma pedra: a marca só fica onde há chão embaixo dela
	if chao then
		local h = Workspace:Raycast(at + normal * 0.5, normal * -0.8, chao)
		if not h or h.Normal:Dot(normal) < 0.85 then
			return
		end
		at = h.Position
	end
	vez = vez % #placas + 1
	local q = placas[vez]
	-- a placa deita com a frente para o céu; o topo dela aponta para onde a pessoa vai
	local cf = CFrame.lookAlong(at + normal * (0.045 + 0.0006 * vez), normal, reto)
	q.p.Size = Vector3.new(tam, tam, 0.05)
	q.p.CFrame = cf
	q.img.ImageRectOffset = Vector2.new((desenho % 5) * LADO, (desenho // 5) * LADO)
	-- pé esquerdo é o direito espelhado
	if lado < 0 then
		q.img.ImageRectOffset += Vector2.new(LADO, 0)
		q.img.ImageRectSize = Vector2.new(-LADO, LADO)
	else
		q.img.ImageRectSize = Vector2.new(LADO, LADO)
	end
	q.img.ImageColor3 = cor
	q.alfa = 1 - 0.62 * math.clamp(forca, 0, 1)
	q.img.ImageTransparency = q.alfa
	q.gui.Enabled = true
	q.stay = dura
	q.gone = os.clock() + dura
end

-- chamado poucas vezes por segundo: some devagar no fim
function Pegadas.passa(now: number)
	for _, q in placas do
		if q.gone > 0 then
			local resta = (q.gone - now) / q.stay
			if resta <= 0 then
				q.gone = 0
				q.gui.Enabled = false
			else
				q.img.ImageTransparency = 1 - (1 - q.alfa) * math.min(1, resta * 2.2)
			end
		end
	end
end

return Pegadas

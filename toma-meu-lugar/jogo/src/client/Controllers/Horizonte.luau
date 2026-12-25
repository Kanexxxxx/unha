--!strict
-- O que está longe demais para o olho notar não precisa ser desenhado. Cada enfeite some só quando, daquela distância,
-- ficaria menor que um risquinho na tela: por isso ninguém vê a troca, e o celular esquenta menos.
-- `alcance` = quantas vezes o próprio tamanho a peça aguenta de distância. Ele se ajusta à folga do aparelho:
-- quadros caindo, encolhe; sobrando, estica. Nada de regra do jogo passa por aqui: colisão, toque e posição ficam iguais.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Mundo = require(script.Parent.Mundo)

local Horizonte = {}

local PERTO = 150 -- daqui para dentro nada some, por menor que seja
local MAIOR = 30 -- peça maior que isto marca a paisagem: fica sempre
local MIN, MAX = 26, 110
local LOTE = 900 -- peças olhadas por quadro

local CENARIO = { "Ilhas", "Plantio", "Quintal", "Estandartes" } -- só cenário parado; ovo, gente, bicho e chefe ficam de fora

type Item = { part: BasePart, at: Vector3, tam: number, fora: boolean }
local lista: { Item } = {}
local alcance = 55
local cursor = 1
local media = 1 / 60
local desde = 0

Horizonte._lista = lista

local function serve(p: BasePart): boolean
	if p:IsA("Terrain") or not p.Anchored or p.Transparency >= 1 or p.LocalTransparencyModifier > 0 then
		return false
	end
	local s = p.Size
	if math.max(s.X, s.Y, s.Z) > MAIOR then
		return false
	end
	-- figura colada e tela presa continuam aparecendo sem a peça: essas ficam
	return p:FindFirstChildWhichIsA("Decal") == nil and p:FindFirstChildWhichIsA("SurfaceGui") == nil
end

function Horizonte.junta(raiz: Instance)
	for _, d in raiz:GetDescendants() do
		if d:IsA("BasePart") and serve(d) then
			local s = d.Size
			local tam = math.max(s.X, s.Y, s.Z)
			table.insert(lista, { part = d, at = d.Position, tam = tam, fora = false })
			if tam < 2 then
				d.CastShadow = false -- sombra de pedrinha custa igual à de casa e ninguém vê
			end
		end
	end
end

local function troca(i: Item, fora: boolean)
	i.fora = fora
	if fora then
		if i.part.LocalTransparencyModifier == 0 then
			i.part.LocalTransparencyModifier = 1
		else
			i.fora = false -- outra animação está cuidando dela: não mexe
		end
	elseif not Mundo.presos[i.part] then
		i.part.LocalTransparencyModifier = 0
	end
end

-- olha um lote por quadro, com folga de 8% entre sumir e voltar para nada piscar na beirada
function Horizonte.passa(olho: Vector3, quantas: number)
	local n = #lista
	for _ = 1, math.min(quantas, n) do
		if cursor > n then
			cursor = 1
		end
		local i = lista[cursor]
		cursor += 1
		local lim = math.max(PERTO, i.tam * alcance)
		local d = (i.at - olho).Magnitude
		if i.fora then
			if d < lim then
				troca(i, false)
			end
		elseif d > lim * 1.08 then
			troca(i, true)
		end
	end
end

-- folga do aparelho: só muda depois de alguns segundos seguidos, para não ficar indo e voltando
function Horizonte.mede(dt: number, agora: number)
	media += (math.min(dt, 0.2) - media) * 0.04
	local passou = agora - desde
	if media > 1 / 38 and passou > 4 then
		alcance = math.max(MIN, alcance * 0.82)
		desde = agora
	elseif media < 1 / 55 and passou > 14 then
		alcance = math.min(MAX, alcance * 1.1)
		desde = agora
	end
end

function Horizonte.alcance(): number
	return alcance
end
function Horizonte._poe(a: number)
	alcance = a
end

function Horizonte.start()
	alcance = if UserInputService.TouchEnabled then 50 else 85
	for _, nome in CENARIO do
		local c = Workspace:FindFirstChild(nome)
		if c then
			Horizonte.junta(c)
		end
	end
	desde = os.clock()
	RunService.Heartbeat:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if cam then
			Horizonte.mede(dt, os.clock())
			Horizonte.passa(cam.CFrame.Position, LOTE)
		end
	end)
end

return Horizonte

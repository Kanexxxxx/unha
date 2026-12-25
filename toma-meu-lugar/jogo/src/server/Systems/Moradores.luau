--!strict
-- Moradores do mapa. O servidor põe cada um no lugar, ouve o "conversar", confere e recolhe o pedido e dá o agrado.
-- As falas e a animação são do cliente; daqui sai só o que aconteceu.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Gente = require(ReplicatedStorage.Shared.Moradores)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Plantio = require(script.Parent.Parent.World.Plantio)
local TrecoModels = require(script.Parent.Parent.World.TrecoModels)
local Achados = require(script.Parent.Achados)
local Economy = require(script.Parent.Economy)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)

local Moradores = {}
local rng = Random.new()

type Posto = { def: Gente.Morador, frame: CFrame, model: Model }
local postos: { [string]: Posto } = {}
local descanso: { [Player]: { [string]: number } } = {}
local ultima: { [Player]: number } = {}
local PECAS = { "Head", "ArmL", "ArmR", "Extra", "Pet" }
Moradores.postos = postos
-- quem passeia não está sempre em casa: o Passeio preenche os dois
Moradores.onde = nil :: ((id: string) -> Vector3?)?
Moradores.conversou = nil :: ((id: string) -> ())?
local function lugar(posto: Posto): Vector3
	local f = Moradores.onde
	return if f then f(posto.def.id) or posto.frame.Position else posto.frame.Position
end

------------------------------------------------------------------ colocar no mundo
local function solido(m: Model, nome: string, size: Vector3, cf: CFrame): Part
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Transparency = 1
	p.CastShadow = false
	p.CanTouch = false
	p.Parent = m
	return p
end

function Moradores.monta(def: Gente.Morador, frame: CFrame, parent: Instance): Model
	local m = Instance.new("Model")
	m.Name = "Morador_" .. def.id
	m:SetAttribute("Morador", def.id)
	m:SetAttribute("Base", frame)
	local k = def.tam
	local function peca(key: string, nome: string)
		local mp, cf = TrecoModels.meshClone(key)
		if not mp or not cf then
			return
		end
		mp.Size *= k
		mp.CFrame = frame * CFrame.new(cf.Position * k) * cf.Rotation
		mp.Name = nome
		mp:SetAttribute("Solto", CFrame.new(cf.Position * k) * cf.Rotation) -- lugar de repouso, relativo à base
		mp.Parent = m
	end
	peca("npc_" .. def.id, "Corpo")
	for _, nome in PECAS do
		peca("npc_" .. def.id .. "__" .. nome, nome)
	end
	local c = def.corpo * k
	local frente = if c.Z > 3 then -(c.Z / 2 - 1.1) else 0 -- quem tem carrinho, tina ou tacho é mais comprido para a frente
	local caixa = solido(m, "Toque", c, frame * CFrame.new(0, c.Y / 2, frente))
	m.PrimaryPart = caixa
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Morador"
	prompt.ObjectText = def.nome
	prompt.ActionText = "CONVERSAR"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 11
	prompt.RequiresLineOfSight = false
	prompt.Style = Enum.ProximityPromptStyle.Custom -- quem desenha é o Chamado
	prompt:SetAttribute("Morador", def.id)
	prompt.Parent = caixa
	m.Parent = parent
	return m
end

-- um canto livre do quintal: nada sólido em volta e virado para o meio
local function cantoDoQuintal(raio: number, lado: number): CFrame
	local o = OverlapParams.new()
	o.FilterType = Enum.RaycastFilterType.Exclude
	o.FilterDescendantsInstances = { Workspace.Terrain }
	for tenta = 0, 60 do
		local a = math.rad(90 + lado * (22 + tenta * 5)) -- começa perto de quem nasce (ângulo 90 = +Z)
		local r = raio + (tenta % 4) * 4
		local g = Plantio.ground(math.cos(a) * r, math.sin(a) * r)
		local livre = true
		for _, p in Workspace:GetPartBoundsInBox(CFrame.new(g + Vector3.new(0, 4.2, 0)), Vector3.new(8, 6, 8), o) do
			if p.CanCollide or p.Transparency < 1 then
				livre = false
				break
			end
		end
		if livre then
			return CFrame.lookAt(g, Vector3.new(0, g.Y, 26))
		end
	end
	local g = Plantio.ground(lado * raio, 30)
	return CFrame.lookAt(g, Vector3.new(0, g.Y, 30))
end

------------------------------------------------------------------ agrados
local PEIXARIA = { "caco", "acai", "lasca", "cogumelo", "palito", "manga", "figo" }
local function pontoDo(player: Player): Vector3?
	local r = player.Character and (player.Character :: Model):FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r.Position else nil
end

local function segundos(player: Player, attr: string, s: number)
	local antes = player:GetAttribute(attr)
	player:SetAttribute(attr, math.max(if typeof(antes) == "number" then antes else 0, os.clock() + s))
end

-- o melhor ovo caído no mapa (raridade primeiro, depois o mais perto)
local function melhorOvo(from: Vector3): (Vector3?, string?)
	local best: Vector3?, nome: string?, nota = nil, nil, -math.huge
	for _, it in Nests.eggTargets() do
		if it.state == "ground" then
			local at = it.model:GetPivot().Position
			local o = Ovos.get(it.id)
			local valor = (if o then Config.RarityOrder[o.rarity] or 0 else 0) * 10000 - (at - from).Magnitude
			if valor > nota then
				best, nome, nota = at, if o then o.name else "ovo", valor
			end
		end
	end
	return best, nome
end

Moradores.melhorOvo = melhorOvo

local function agrada(player: Player, posto: Posto, favores: number): { [string]: any }
	local def = posto.def
	local at = lugar(posto)
	local d: { [string]: any } = {}
	local a = def.agrado
	if a == "choca" then
		d.ovos = Nests.adianta(player, 60)
	elseif a == "vento" then
		Achados.acelera(player, 45, 1.32)
	elseif a == "garapa" then
		Achados.acelera(player, 25, 1.25)
		Economy.addCoins(player, 90, "Dirce", at)
	elseif a == "rastro" then
		local alvo, nome = melhorOvo(at)
		if alvo then
			d.alvo, d.ovo = alvo, nome
		else
			Economy.addFicha(player, 1, "Seu Assobio: hoje não caiu ovo")
		end
	elseif a == "luz" then
		Economy.addFicha(player, if Ceu.isNight(Ceu.now()) then 2 else 1, "Lume")
	elseif a == "banho" then
		segundos(player, "Banho", 60)
	elseif a == "pesca" then
		d.peixes = {}
		for _ = 1, 3 do
			local x = Achados.solta(player, PEIXARIA[rng:NextInteger(1, #PEIXARIA)], pontoDo(player) or at)
			if x then
				table.insert(d.peixes, x)
			end
		end
	elseif a == "choque" then
		Economy.addForce(player, 45)
	elseif a == "picole" then
		Economy.addPique(player, 30)
	elseif a == "caldo" then
		Economy.addForce(player, 60)
	elseif a == "verso" then
		Economy.addFicha(player, 1, "Verso do Severino")
	elseif a == "guarda" then
		segundos(player, "Alho", 120)
	end
	if Gente.amizade(favores) > Gente.amizade(favores - 1) then
		Economy.addFicha(player, 3, `Amizade com {def.nome}`)
		d.amigo = Gente.amizade(favores)
	end
	return d
end

------------------------------------------------------------------ conversar
function Moradores.conversa(player: Player, id: string): string?
	local posto = postos[id]
	local p = PlayerData.get(player)
	local at = pontoDo(player)
	if not posto or not p or not at or (at - lugar(posto)).Magnitude > 22 then
		return nil
	end
	local t = os.clock()
	if t - (ultima[player] or 0) < 0.6 then
		return nil
	end
	ultima[player] = t
	if Moradores.conversou then
		Moradores.conversou(id) -- ninguém vai embora no meio da conversa
	end
	local def = posto.def
	local favores = p.moradores[id] or 0
	local achado, n = Gente.pedido(def, favores)
	local tem = p.achados[achado] or 0
	local espera = (descanso[player] and descanso[player][id] or 0) - t
	local d: { [string]: any } = { id = id, achado = achado, n = n, tem = tem, favores = favores, amizade = Gente.amizade(favores) }
	if p.moradores[id] == nil then
		p.moradores[id] = 0 -- já se apresentou
		d.estado = "oi"
		PlayerData.markChanged(player)
	elseif espera > 0 then
		d.estado = "descansa"
		d.espera = math.ceil(espera)
	elseif tem >= n then
		p.achados[achado] = tem - n -- a chave fica: continua contando como já descoberto
		p.moradores[id] = favores + 1
		local dele = descanso[player] or {}
		descanso[player] = dele
		dele[id] = t + Gente.DESCANSO
		d.estado = "entrega"
		for k, v in agrada(player, posto, favores + 1) do
			d[k] = v
		end
		d.favores = favores + 1
		Economy.progress(player, "favor")
		PlayerData.markChanged(player)
	else
		d.estado = if tem > 0 then "falta" else "pede"
	end
	Net.event("Fx"):FireClient(player, "morador", d)
	return d.estado
end

function Moradores.init()
	local pasta = Instance.new("Folder")
	pasta.Name = "Moradores"
	for _, def in Gente.List do
		local frame: CFrame? = if def.regiao == "quintal" then cantoDoQuintal(def.raio, def.lado) else Plantio.moradores[def.id]
		if frame then
			postos[def.id] = { def = def, frame = frame, model = Moradores.monta(def, frame, pasta) }
		else
			warn(`[Moradores] sem lugar para {def.nome}`)
		end
	end
	pasta.Parent = Workspace
	ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
		local id = prompt:GetAttribute("Morador")
		if prompt.Name == "Morador" and typeof(id) == "string" then
			Moradores.conversa(player, id)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		descanso[player] = nil
		ultima[player] = nil
	end)
end

function Moradores._zera(player: Player) -- testes
	descanso[player] = nil
	ultima[player] = nil
end

return Moradores

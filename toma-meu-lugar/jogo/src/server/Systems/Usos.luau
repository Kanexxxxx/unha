--!strict
-- Usar o que está na cesta. O cliente só diz "quero usar X"; aqui se confere se tem, se já descansou, se vai servir
-- para alguma coisa (não gasta à toa) e então acontece. Também entrega as cestas compradas.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Mexe = require(ReplicatedStorage.Shared.Mexe)
local Net = require(ReplicatedStorage.Shared.Net)
local Lista = require(ReplicatedStorage.Shared.Usos)
local Achados = require(script.Parent.Achados)
local Economy = require(script.Parent.Economy)
local Monetization = require(script.Parent.Monetization)
local Moradores = require(script.Parent.Moradores)
local Nests = require(script.Parent.Nests)
local PlayerData = require(script.Parent.PlayerData)
local Ring = require(script.Parent.Ring)
local Thieves = require(script.Parent.Thieves)
local Viagem = require(script.Parent.Viagem)
local World = require(script.Parent.World)
local Plantio = require(script.Parent.Parent.World.Plantio)
local TrecoModels = require(script.Parent.Parent.World.TrecoModels)
local Ragdoll = require(script.Parent.Parent.Lib.Ragdoll)
local Util = require(script.Parent.Parent.Lib.Util)

local Usos = {}

type Casca = { id: number, at: Vector3, dono: Player, ate: number }
local cascas: { Casca } = {}
local prontos: { [Player]: { [string]: number } } = {}
local serie = 0
local MAX_CASCAS = 3 -- por pessoa
local pasta: Folder

local function fx(kind: string, d: { [string]: any })
	Net.event("Fx"):FireAllClients(kind, d)
end
local function raiz(m: Model?): BasePart?
	local r = m and m:FindFirstChild("HumanoidRootPart")
	return if r and r:IsA("BasePart") then r else nil
end
local function marca(player: Player, attr: string, s: number)
	player:SetAttribute(attr, os.clock() + s)
end
local function mole(char: Model): boolean
	local g = char:GetAttribute("GraceUntil")
	return char:GetAttribute("Ragdolled") ~= nil and char:GetAttribute("Ragdolled") ~= false or (typeof(g) == "number" and os.clock() < g)
end

-- derruba gambá como se tivesse levado um soco de quem usou
local function tombaGamba(m: Model, dono: Player, vel: Vector3)
	Nests.dropCarried(m)
	Ragdoll.apply(m, 1.6, vel, true)
	Thieves.punched(m, dono)
end
local function gambas(): { Model }
	local out = {}
	for _, m in World.npcs:GetChildren() do
		if m:IsA("Model") and not m:GetAttribute("Espantalho") and not m:GetAttribute("Ragdolled") and raiz(m) then
			table.insert(out, m)
		end
	end
	return out
end

-- gente e gambá num raio (menos quem usou); quem está na bacia fica fora da brincadeira
local function emVolta(player: Player, at: Vector3, raio: number): { { model: Model, player: Player?, root: BasePart } }
	local out = {}
	for _, pl in Players:GetPlayers() do
		local c = pl.Character
		local r = raiz(c)
		if pl ~= player and c and r and (r.Position - at).Magnitude < raio and not mole(c) and not Ring.isFighter(c) then
			table.insert(out, { model = c, player = pl, root = r })
		end
	end
	for _, m in gambas() do
		local r = raiz(m) :: BasePart
		if (r.Position - at).Magnitude < raio then
			table.insert(out, { model = m, player = nil, root = r })
		end
	end
	return out
end

------------------------------------------------------------------ o que cada um faz
-- devolve os dados do efeito, ou o motivo (texto) quando não adiantaria nada: aí não gasta
type Efeito = { [string]: any }
type Acao = (player: Player, char: Model, root: BasePart, segundos: number) -> Efeito | string
local ACOES: { [string]: Acao } = {}

ACOES.banana = function(player: Player, _: Model, root: BasePart, s: number): Efeito | string
	local minhas = 0
	for i = #cascas, 1, -1 do
		if cascas[i].dono == player then
			minhas += 1
			if minhas >= MAX_CASCAS then
				fx("usoFim", { kind = "banana", casca = cascas[i].id })
				table.remove(cascas, i)
			end
		end
	end
	local p = root.Position - root.CFrame.LookVector * 3.4
	serie += 1
	local at = Plantio.ground(p.X, p.Z)
	if math.abs(at.Y - root.Position.Y) > 9 then
		at = Vector3.new(p.X, root.Position.Y - 1.8, p.Z) -- em cima de casa ou ponte
	end
	table.insert(cascas, { id = serie, at = at, dono = player, ate = os.clock() + s })
	return { casca = serie, at = at }
end
ACOES.manga = function(player: Player): Efeito | string
	local got = Nests.recolhe(player)
	if got <= 0 then
		return "Seu cofrinho está vazio agora."
	end
	return { moedas = got }
end
ACOES.abacaxi = function(player: Player, _: Model, _: BasePart, s: number): Efeito | string
	marca(player, "Espinho", s)
	player:SetAttribute("EspinhoN", 2)
	return {}
end
ACOES.garapa = function(player: Player, _: Model, _: BasePart, s: number): Efeito | string
	Achados.acelera(player, s, 1.25)
	return {}
end
ACOES.feijao = function(_: Player, char: Model): Efeito | string
	if Nests.isCarrying(char) then
		return "Com ovo na mão o pé de feijão não aguenta."
	end
	return {}
end
ACOES.cogumelo = function(_: Player, _: Model, root: BasePart, s: number): Efeito | string
	local p = root.Position + root.CFrame.LookVector * 6
	local at = Plantio.ground(p.X, p.Z)
	if math.abs(at.Y - root.Position.Y) > 8 then
		return "Aqui não tem terra para fincar."
	end
	local mp, cf = TrecoModels.meshClone("ach_cogumelo")
	if not mp or not cf then
		return "O cogumelo murchou. Tenta de novo."
	end
	local k = 6.5 / math.max(mp.Size.X, 0.1)
	mp.Size *= k
	mp.Name = "cogumelo_plantado"
	mp.CanCollide, mp.CanQuery = true, true
	mp.CFrame = CFrame.new(at + Vector3.new(0, mp.Size.Y / 2 - 0.4, 0)) * cf.Rotation
	mp.Parent = pasta
	game:GetService("Debris"):AddItem(mp, s)
	return { at = at, model = mp }
end
ACOES.acai = function(player: Player, _: Model, _: BasePart, s: number): Efeito | string
	marca(player, "SocoRoxo", s)
	player:SetAttribute("SocoRoxoN", 3)
	return {}
end
ACOES.pinhao = function(player: Player, _: Model, root: BasePart): Efeito | string
	local alvo: Model? = nil
	local perto = 90
	for _, m in gambas() do
		local d = ((raiz(m) :: BasePart).Position - root.Position).Magnitude
		if d < perto then
			alvo, perto = m, d
		end
	end
	local a = alvo
	if not a then
		return "Não tem gambá por perto para acertar."
	end
	local voo = math.clamp(perto / 110, 0.12, 0.9)
	task.delay(voo, function()
		local r = raiz(a)
		if a.Parent and r and not a:GetAttribute("Ragdolled") then
			local dir = (r.Position - root.Position) * Vector3.new(1, 0, 1)
			tombaGamba(a, player, (if dir.Magnitude > 0.1 then dir.Unit else Vector3.zAxis) * 42 + Vector3.new(0, 38, 0))
		end
	end)
	return { alvo = a, voo = voo }
end
ACOES.lasca = function(): Efeito | string
	return {}
end
ACOES.sempreviva = function(player: Player, _: Model, _: BasePart, s: number): Efeito | string
	marca(player, "Firme", s)
	return {}
end
ACOES.ipe = function(player: Player, _: Model, _: BasePart, s: number): Efeito | string
	local i = Nests.nestOf(player)
	if i <= 0 then
		return "Você ainda não tem ninho."
	end
	marca(player, "Ipe", s)
	return { nest = i }
end
ACOES.palito = function(player: Player): Efeito | string
	Economy.addPique(player, 8)
	return {}
end
ACOES.ervilha = function(player: Player, _: Model, root: BasePart): Efeito | string
	local lista = emVolta(player, root.Position, 17)
	if #lista == 0 then
		return "Não tem ninguém colado em você."
	end
	for _, a in lista do
		local dir = (a.root.Position - root.Position) * Vector3.new(1, 0, 1)
		local vel = (if dir.Magnitude > 0.1 then dir.Unit else root.CFrame.LookVector) * 56 + Vector3.new(0, 34, 0)
		if a.player then
			Viagem.knock(a.player, a.model, vel)
		else
			tombaGamba(a.model, player, vel)
		end
	end
	return { n = #lista }
end
ACOES.dente = function(player: Player, _: Model, _: BasePart, s: number): Efeito | string
	marca(player, "Alho", s)
	return {}
end
ACOES.cebola = function(player: Player, _: Model, root: BasePart, s: number): Efeito | string
	local n = 0
	for _, a in emVolta(player, root.Position, 30) do
		n += 1
		if a.player then
			Achados.trava(a.player, s, 0.6)
			fx("efeito", { userId = a.player.UserId, kind = "cebola", segundos = s })
		else
			Thieves.assusta(a.model)
		end
	end
	if n == 0 then
		return "Não tem ninguém por perto para chorar."
	end
	return { n = n }
end
ACOES.pimenta = function(player: Player, _: Model, _: BasePart, s: number): Efeito | string
	Achados.acelera(player, s, 1.55)
	return {}
end
ACOES.figo = function(player: Player): Efeito | string
	local n = Nests.adianta(player, 45)
	if n == 0 then
		return "Não tem ovo chocando no seu ninho."
	end
	return { n = n, nest = Nests.nestOf(player) }
end
ACOES.caco = function(player: Player): Efeito | string
	if not Nests.tranca(player) then
		return "Seu ninho já está fechado."
	end
	return { nest = Nests.nestOf(player) }
end
ACOES.semente = function(player: Player, _: Model, _: BasePart, s: number): Efeito | string
	marca(player, "Abobora", s)
	return {}
end
ACOES.pipoca = function(_: Player, _: Model, root: BasePart, s: number): Efeito | string
	local at = Plantio.ground(root.Position.X, root.Position.Z)
	Thieves.isca(at, s)
	return { at = at }
end
ACOES.agulha = function(_: Player, _: Model, root: BasePart): Efeito | string
	local at, nome = Moradores.melhorOvo(root.Position)
	if not at then
		return "Não tem ovo caído no mundo agora."
	end
	return { alvo = at, ovo = nome }
end

------------------------------------------------------------------ gastar
function Usos.tem(p: any, id: string): number
	return (p.achados[id] or 0) + (p.cesta[id] or 0)
end

function Usos.usa(player: Player, id: unknown): boolean
	if typeof(id) ~= "string" or not Util.allow(player, "Usar", 3, 4) then
		return false
	end
	local u = Lista.get(id)
	local acao = ACOES[id]
	local p = PlayerData.get(player)
	local char = player.Character
	local root = raiz(char)
	if not u or not acao or not p or not char or not root or char:GetAttribute("Ragdolled") then
		return false
	end
	local nome = (Mexe.Achados[id] :: any).nome
	local cor = Mexe.Achados[id].cor
	if Usos.tem(p, id) < 1 then
		Economy.notify(player, `Você não tem {string.lower(nome)}.`, cor)
		return false
	end
	if Ring.isFighter(char) then
		Economy.notify(player, "Na bacia é só no soco!", cor)
		return false
	end
	local meus = prontos[player] or {}
	prontos[player] = meus
	local falta = (meus[id] or 0) - os.clock()
	if falta > 0 then
		Economy.notify(player, `{nome}: espera mais {math.ceil(falta)} s.`, cor)
		return false
	end
	local d = acao(player, char, root, u.segundos or 0)
	if typeof(d) == "string" then
		Economy.notify(player, d, cor)
		return false
	end
	-- comprado sai primeiro: o achado de verdade fica para trocar com os moradores
	if (p.cesta[id] or 0) > 0 then
		p.cesta[id] -= 1
	else
		p.achados[id] -= 1 -- a chave fica: continua contando como já descoberto
	end
	meus[id] = os.clock() + u.espera
	d.userId = player.UserId
	d.kind = id
	d.segundos = u.segundos
	d.at = d.at or root.Position
	PlayerData.bump(player, "usos")
	PlayerData.markChanged(player)
	fx("uso", d)
	return true
end

------------------------------------------------------------------ cascas no chão
local function passo()
	local t = os.clock()
	for i = #cascas, 1, -1 do
		local c = cascas[i]
		if t > c.ate or not c.dono.Parent then
			table.remove(cascas, i)
			fx("usoFim", { kind = "banana", casca = c.id })
			continue
		end
		local alvo = emVolta(c.dono, c.at + Vector3.new(0, 2, 0), 4.2)[1]
		if alvo then
			table.remove(cascas, i)
			local v = alvo.root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
			local vel = (if v.Magnitude > 2 then v.Unit else alvo.root.CFrame.LookVector) * 30 + Vector3.new(0, 30, 0)
			if alvo.player then
				Viagem.knock(alvo.player, alvo.model, vel)
			else
				tombaGamba(alvo.model, c.dono, vel)
			end
			fx("usoFim", { kind = "banana", casca = c.id, escorrega = true, at = c.at })
		end
	end
end

------------------------------------------------------------------ vender
local function entrega(player: Player, leva: { [string]: number }): boolean
	local p = PlayerData.get(player)
	if not p then
		return false
	end
	for id, n in leva do
		p.cesta[id] = math.min(9999, (p.cesta[id] or 0) + n)
	end
	PlayerData.markChanged(player)
	Net.event("Fx"):FireClient(player, "cestaChegou", { leva = leva })
	return true
end

-- quem abre a tela de compra é o servidor, porque ele precisa guardar antes qual achado a pessoa escolheu
local function compra(player: Player, key: unknown, id: unknown)
	local p = PlayerData.get(player)
	if not p or typeof(key) ~= "string" or not Util.allow(player, "Comprar", 1, 2) then
		return
	end
	local produto = 0
	if key == Lista.Punhado.key then
		if typeof(id) ~= "string" or not Lista.get(id) then
			return
		end
		p.escolha = id
		produto = Lista.Punhado.productId
	else
		for _, c in Lista.Cestas do
			if c.key == key then
				produto = c.productId
			end
		end
	end
	if produto == 0 then
		Economy.notify(player, "A venda por Robux ainda não abriu. Por enquanto, é só achando pelo mundo!", Config.Colors.Egg)
		return
	end
	MarketplaceService:PromptProductPurchase(player, produto)
end

function Usos.init()
	pasta = Instance.new("Folder")
	pasta.Name = "Plantados"
	pasta.Parent = Workspace
	Net.event("Usar").OnServerEvent:Connect(function(player, oque, a, b)
		if oque == "compra" then
			compra(player, a, b)
		else
			Usos.usa(player, oque)
		end
	end)
	Monetization.onProduct(Lista.Punhado.key, function(player)
		local p = PlayerData.get(player)
		local id = if p and Lista.get(p.escolha) then p.escolha else "garapa"
		return entrega(player, { [id] = Lista.PUNHADO })
	end)
	for _, c in Lista.Cestas do
		Monetization.onProduct(c.key, function(player)
			return entrega(player, c.leva)
		end)
	end
	Players.PlayerRemoving:Connect(function(player)
		prontos[player] = nil
	end)
end

function Usos.start()
	while true do
		task.wait(0.12)
		passo()
	end
end

Usos._passo = passo
Usos._cascas = cascas
Usos._prontos = prontos
Usos._entrega = entrega
Usos._compra = compra
Usos._acoes = ACOES

return Usos

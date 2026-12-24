--!strict
-- O Bicho-Papelão: chefe da noite, para a turma toda bater junto. Este arquivo decide as jogadas, confere quem foi
-- pego e quem acertou, e paga no fim. A conta de onde ele está mora em shared/Papelao; o desenho, no celular.
--   anda → pisa (pule!) ou joga caixas (soque a caixa de volta) → aos 2/3 e a 1/3 da vida se esconde nas três caixas

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Papelao = require(ReplicatedStorage.Shared.Papelao)
local Economy = require(script.Parent.Economy)
local PlayerData = require(script.Parent.PlayerData)
local Viagem = require(script.Parent.Viagem)

local Chefe = {}

export type Pessoa = { player: Player, model: Model, root: BasePart }
type Caixa = { id: number, x: number, z: number, nasce: number, ate: number }

local ALCANCE = Config.Punch.Range + Config.Punch.Folga
local MIN_DANO = 5 -- quem só assistiu não leva prêmio

local pasta: Folder
local estado: Papelao.Estado
local vida, vidaMax, piso = 0, 1, 0
local lutando = false
local jogada = 0
local caixas: { [number]: Caixa } = {}
local bateu: { [Player]: number } = {}
local rng = Random.new()

-- relógio trocável: o teste roda uma briga inteira em um segundo
function Chefe._hora(): number
	return Workspace:GetServerTimeNow()
end
Chefe._pausa = task.wait :: (number) -> any
Chefe._depois = task.delay :: (number, () -> ()) -> any
local function agora(): number
	return Chefe._hora()
end

local function emCasa(): Papelao.Estado
	local c = Papelao.CASA
	return { f = "dorme", t0 = 0, t1 = 0, n = jogada, a = { c.X, c.Z, 0 }, b = { c.X, c.Z, 0 } }
end

-- quem está de pé no largo (os testes trocam esta função)
function Chefe._gente(): { Pessoa }
	local out: { Pessoa } = {}
	for _, pl in Players:GetPlayers() do
		local c = pl.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if c and r and r:IsA("BasePart") and h and h.Health > 0 and Papelao.dentro(r.Position, 6) then
			table.insert(out, { player = pl, model = c, root = r })
		end
	end
	return out
end

-- a briga está valendo? (soco entre pessoas descansa enquanto isso, dentro do largo)
function Chefe.lutando(): boolean
	return lutando
end
function Chefe.tregua(a: Vector3, b: Vector3): boolean
	return lutando and Papelao.dentro(a) and Papelao.dentro(b)
end

local function fx(k: string, d: { [string]: any })
	d.k = k
	Net.event("Fx"):FireAllClients("chefe", d)
end

local function poe(f: string, dur: number, extra: { [string]: any }?): Papelao.Estado
	local t = agora()
	local pos, giro = Papelao.onde(estado, t)
	jogada += 1
	local e: any = { f = f, t0 = t, t1 = t + dur, n = jogada, a = { pos.X, pos.Z, giro }, b = { pos.X, pos.Z, giro } }
	for k, v in extra or {} do
		e[k] = v
	end
	estado = e
	pasta:SetAttribute("Estado", HttpService:JSONEncode(e))
	return e
end

local function mostraVida()
	pasta:SetAttribute("Vida", math.max(0, vida))
	pasta:SetAttribute("VidaMax", vidaMax)
end

-- espera até a hora marcada; volta falso se ele caiu no meio
local function ate(t: number): boolean
	while agora() < t do
		if lutando and vida <= 0 then
			return false
		end
		Chefe._pausa(0.05)
	end
	return not lutando or vida > 0
end

local function solido(p: Pessoa): boolean
	local g = p.model:GetAttribute("GraceUntil")
	return not p.model:GetAttribute("Ragdolled") and not (typeof(g) == "number" and os.clock() < g)
end

-- altura dos pés acima do terreiro
function Chefe._pes(p: Pessoa): number
	local h = p.model:FindFirstChildOfClass("Humanoid")
	return p.root.Position.Y - p.root.Size.Y / 2 - (if h then h.HipHeight else 2) - Papelao.CENTRO.Y
end

local function derruba(p: Pessoa, de: Vector3, k: number)
	local d = (p.root.Position - de) * Vector3.new(1, 0, 1)
	d = if d.Magnitude > 0.1 then d.Unit else Vector3.new(0, 0, 1)
	Viagem.knock(p.player, p.model, d * 44 * k + Vector3.new(0, 38 * k, 0))
end

------------------------------------------------------------------ dano
local function tira(player: Player, n: number)
	if not lutando or vida <= 0 then
		return
	end
	vida = math.max(piso, vida - n)
	bateu[player] = (bateu[player] or 0) + n
	mostraVida()
end

local function naFrente(root: BasePart, at: Vector3, raio: number): boolean
	local d = (at - root.Position) * Vector3.new(1, 0, 1)
	if d.Magnitude - raio > ALCANCE or math.abs(at.Y - root.Position.Y) > 12 then
		return false
	end
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	return d.Magnitude < raio or look.Magnitude < 0.01 or look.Unit:Dot(d.Unit) >= Config.Punch.ConeDot
end

-- Soco de alguém. Volta onde pegou (nil = não pegou em nada do chefe). `forca` e `forte` vêm do Combat.
function Chefe.soco(player: Player, root: BasePart, forca: number, forte: boolean): Vector3?
	if not lutando then
		return nil
	end
	local t = agora()
	-- caixa no chão: devolve ao remetente
	for id, c in caixas do
		if t > c.nasce and t < c.ate then
			local at = Vector3.new(c.x, root.Position.Y, c.z)
			if naFrente(root, at, 1.6) then
				caixas[id] = nil
				fx("volta", { id = id, userId = player.UserId, x = c.x, z = c.z })
				Chefe._depois(Papelao.CAIXA_VOLTA, function()
					if estado.f ~= "escolhe" and estado.f ~= "embaralha" and estado.f ~= "esconde" then
						tira(player, Papelao.CAIXA_DANO)
					end
				end)
				return at
			end
		end
	end
	local e = estado
	if e.f == "escolhe" then
		for i = 1, 3 do
			local at = Papelao.copo(e, i, t) + Vector3.new(0, 2, 0)
			if not table.find(e.abertas or {}, i) and naFrente(root, at, 4) then
				if i == 2 then -- ele sempre entra na do meio; quem embaralha é que confunde
					e.t1 = t -- acaba a escolha
					;(e :: any).achou = i
					tira(player, Papelao.CERTA_DANO)
				else
					local ab = e.abertas or {}
					table.insert(ab, i)
					e.abertas = ab
					local char = player.Character
					local p = if char then { player = player, model = char, root = root } else nil
					if p then
						derruba(p, at, 0.8)
					end
				end
				fx("abre", { i = i, certa = i == 2, userId = player.UserId, x = at.X, z = at.Z })
				return at
			end
		end
		return nil
	end
	if e.f == "esconde" or e.f == "embaralha" or e.f == "monta" then
		return nil
	end
	local pos = Papelao.onde(e, t)
	local at = pos + Vector3.new(0, 3, 0)
	if not naFrente(root, at, Papelao.CORPO) then
		return nil
	end
	tira(player, Papelao.dano(forca, forte) * (if e.f == "tonto" then 2 else 1))
	return root.Position + ((at - root.Position) * Vector3.new(1, 0, 1)).Unit * 3
end

------------------------------------------------------------------ jogadas
local function perto(): Pessoa?
	local pos = Papelao.onde(estado, agora())
	local best, bd = nil :: Pessoa?, math.huge
	for _, p in Chefe._gente() do
		local d = (p.root.Position - pos).Magnitude
		if d < bd then
			best, bd = p, d
		end
	end
	return best
end

local function anda(para: Vector3, max: number, dur: number)
	local pos = Papelao.onde(estado, agora())
	local c = Papelao.CENTRO
	local d = (para - pos) * Vector3.new(1, 0, 1)
	local alvo = pos + (if d.Magnitude > 0.1 then d.Unit * math.min(max, d.Magnitude) else Vector3.zero)
	local fora = (alvo - c) * Vector3.new(1, 0, 1)
	if fora.Magnitude > Papelao.RAIO - 9 then
		alvo = c + fora.Unit * (Papelao.RAIO - 9)
	end
	local g = Papelao.mira(pos, para)
	local e = poe("anda", dur, { b = { alvo.X, alvo.Z, g } })
	ate(e.t1)
end

local function pisao()
	local alvo = perto()
	local pos, giro = Papelao.onde(estado, agora())
	local e = poe("pisao", Papelao.PISAO.fim, { b = { pos.X, pos.Z, if alvo then Papelao.mira(pos, alvo.root.Position) else giro } })
	if not ate(e.t0 + Papelao.PISAO.bate + 0.08) then
		return
	end
	for _, p in Chefe._gente() do
		local d = ((p.root.Position - pos) * Vector3.new(1, 0, 1)).Magnitude
		if d < Papelao.PISAO.raio and solido(p) then
			if Chefe._pes(p) > Papelao.PISAO.pulo * 0.55 then
				fx("pulou", { userId = p.player.UserId })
			else
				derruba(p, pos, 1)
			end
		end
	end
	ate(e.t1)
end

local function joga(quantas: number)
	local gente = Chefe._gente()
	local pos, giro = Papelao.onde(estado, agora())
	local m: { Papelao.Marca } = {}
	for i = 1, quantas do
		local p = gente[(i - 1) % math.max(1, #gente) + 1]
		local at = if p then p.root.Position else pos + Vector3.new(rng:NextNumber(-14, 14), 0, rng:NextNumber(-14, 14))
		at += Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)) * (if i > #gente then 8 else 1.5)
		local d = (at - Papelao.CENTRO) * Vector3.new(1, 0, 1)
		if d.Magnitude > Papelao.RAIO - 2 then
			at = Papelao.CENTRO + d.Unit * (Papelao.RAIO - 2)
		end
		table.insert(m, { x = math.round(at.X * 10) / 10, z = math.round(at.Z * 10) / 10 })
	end
	local e = poe("joga", Papelao.JOGA.fim + (quantas - 1) * Papelao.JOGA.entre, {
		m = m, b = { pos.X, pos.Z, if gente[1] then Papelao.mira(pos, gente[1].root.Position) else giro },
	})
	for i, q in m do
		if not ate(Papelao.queda(e, i) + 0.05) then
			return
		end
		local at = Vector3.new(q.x, Papelao.CENTRO.Y, q.z)
		for _, p in Chefe._gente() do
			local d = (p.root.Position - at) * Vector3.new(1, 0, 1)
			if d.Magnitude < Papelao.JOGA.raio and p.root.Position.Y - at.Y < 9 and solido(p) then
				derruba(p, at, 0.75)
			end
		end
		local id = e.n * 10 + i
		caixas[id] = { id = id, x = q.x, z = q.z, nasce = agora(), ate = agora() + Papelao.CAIXA_VIVE }
	end
	ate(e.t1)
end

function Chefe._trocas(n: number): { { number } }
	local out: { { number } } = {}
	local antes = 0
	for i = 1, n do
		-- 1: troca 1 e 2 · 2: troca 2 e 3 · 3: troca as pontas. Nunca a mesma duas vezes seguidas
		local k = rng:NextInteger(1, 3)
		if k == antes then
			k = k % 3 + 1
		end
		antes = k
		out[i] = if k == 1 then { 1, 2 } elseif k == 2 then { 2, 3 } else { 1, 3 }
	end
	return out
end

local function copos(trocas: number, passo: number)
	anda(Papelao.CENTRO, 40, 1.8)
	if vida <= 0 then
		return
	end
	table.clear(caixas)
	local alvo = perto()
	local pos, giro = Papelao.onde(estado, agora())
	local g = if alvo then Papelao.mira(pos, alvo.root.Position) else giro
	local fixo = { a = { pos.X, pos.Z, g }, b = { pos.X, pos.Z, g }, tr = Chefe._trocas(trocas), passo = passo }
	ate(poe("esconde", Papelao.COPOS.some, fixo).t1 + 0.35)
	ate(poe("embaralha", trocas * passo, fixo).t1 + 0.1)
	local e = poe("escolhe", 9, fixo)
	while agora() < e.t1 do -- acertar encurta o t1
		Chefe._pausa(0.05)
	end
	local fim = Papelao.copo(e, 2, agora())
	local d = { a = { fim.X, fim.Z, g }, b = { fim.X, fim.Z, g } }
	if (e :: any).achou then
		ate(poe("tonto", 5.5, d).t1)
	else
		ate(poe("ri", 1.6, d).t1) -- ninguém achou: ele sai rindo
	end
end

------------------------------------------------------------------ prêmio
local function premia()
	for pl, n in bateu do
		local p = PlayerData.get(pl)
		if pl.Parent and p and n >= MIN_DANO then
			local moedas = Economy.addCoins(pl, 300 + Economy.feito(pl, "chefe"), "chefe")
			Economy.addFicha(pl, 3, "chefe")
			PlayerData.bump(pl, "chefes")
			local novo = not p.owned.ac_caixa
			p.owned.ac_caixa = true
			PlayerData.markChanged(pl)
			Net.event("Fx"):FireClient(pl, "chefe", { k = "premio", moedas = moedas, fichas = 3, novo = novo })
		end
	end
end
Chefe._premia = premia

-- a briga inteira. `limite` = segundos que ela pode durar
function Chefe._briga(limite: number): boolean
	local gente = Chefe._gente()
	vidaMax = Papelao.vida(#gente)
	vida, piso = vidaMax, vidaMax * 0.66
	table.clear(bateu)
	table.clear(caixas)
	mostraVida()
	estado = emCasa()
	ate(poe("monta", 4.4).t1)
	lutando = true
	pasta:SetAttribute("Lutando", true)
	local fim = agora() + limite
	local etapa, vez = 0, 0
	local maior = #gente
	while vida > 0 and agora() < fim do
		-- chegou mais gente: a vida cresce junto, sem devolver o que já foi tirado
		local agoraTem = #Chefe._gente()
		if agoraTem > maior then
			local mais = Papelao.vida(agoraTem) - Papelao.vida(maior)
			maior = agoraTem
			vidaMax += mais
			vida += mais * (vida / math.max(1, vidaMax - mais))
			piso = if etapa == 0 then vidaMax * 0.66 elseif etapa == 1 then vidaMax * 0.33 else 0
			mostraVida()
		end
		if etapa < 2 and vida <= piso + 0.01 then
			etapa += 1
			piso = if etapa == 1 then vidaMax * 0.33 else 0
			copos(if etapa == 1 then 5 else 8, if etapa == 1 then 0.62 else 0.44)
			continue
		end
		local alvo = perto()
		if not alvo then
			ate(poe("espera", 2).t1)
			continue
		end
		vez += 1
		local pos = Papelao.onde(estado, agora())
		local d = ((alvo.root.Position - pos) * Vector3.new(1, 0, 1)).Magnitude
		if vez % 3 == 0 or d > 24 then
			joga(if etapa == 0 then 2 elseif etapa == 1 then 3 else 4)
		else
			if d > 7 then
				anda(alvo.root.Position, 15, 1.7)
			end
			if vida > 0 then
				pisao()
			end
		end
		if vida > 0 then
			ate(poe("espera", if etapa == 2 then 0.8 else 1.3).t1) -- fôlego: hora de bater
		end
	end
	local venceu = vida <= 0
	lutando = false
	pasta:SetAttribute("Lutando", false)
	if venceu then
		local e = poe("desmonta", 7)
		ate(e.t0 + 3)
		premia()
		ate(e.t1)
	else
		ate(poe("foge", 3.5).t1)
	end
	estado = emCasa()
	poe("dorme", 1)
	return venceu
end

function Chefe._estado(): (Papelao.Estado, number, number, { [number]: Caixa })
	return estado, vida, vidaMax, caixas
end

function Chefe.init()
	pasta = Instance.new("Folder")
	pasta.Name = "Chefe"
	pasta.Parent = Workspace
	estado = emCasa()
	poe("dorme", 1)
	mostraVida()
	Players.PlayerRemoving:Connect(function(pl)
		bateu[pl] = nil
	end)
end

function Chefe.start()
	local feita = false
	while true do
		task.wait(1)
		local t = agora()
		if not Ceu.eventsNow(t).noite then
			feita = false
		elseif not feita and #Players:GetPlayers() > 0 then
			local resta = Ceu.untilTurn(t)
			if resta > 90 and not Ceu.eventsNow(t - Papelao.ESPERA).noite then
				continue -- a noite acabou de cair
			end
			feita = true
			if resta > 90 then
				local ok, err = pcall(Chefe._briga, math.min(Papelao.LUTA, resta - 25))
				if not ok then
					warn("[Chefe]", err)
					lutando = false
					pasta:SetAttribute("Lutando", false)
					poe("dorme", 1)
				end
			end
		end
	end
end

return Chefe

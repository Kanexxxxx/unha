--!strict
-- Os marcos em cena (ver shared/Marcos): telefone que toca sozinho, pinguim que canta e vira, costelas que tocam nota,
-- chaleira que apita e atira, tampa voadora, jacaré que engole e cospe, pau de sebo. O servidor já decidiu quem ganhou;
-- aqui se mexe a peça, se ouve o som e, quando é com você, se mexe o seu corpo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Marcos = require(ReplicatedStorage.Shared.Marcos)
local Net = require(ReplicatedStorage.Shared.Net)
local Lib = script.Parent.Parent.Lib
local Balao = require(Lib.Balao)
local Shake = require(Lib.Shake)
local Ui = require(Lib.Ui)
local Animate = require(script.Parent.Animate)
local Audio = require(script.Parent.Audio)
local Combat = require(script.Parent.Combat)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Mapa = require(script.Parent.Mapa)
local State = require(script.Parent.State)
local Usos = require(script.Parent.Usos)

local M = {}

local C = Config.Colors
local V, A, T = Vector3.new, CFrame.Angles, CFrame.new
local sin, cos, pi, max, min, clamp = math.sin, math.cos, math.pi, math.max, math.min, math.clamp
local VERDE, AMARELO, VERMELHO = Color3.fromRGB(92, 196, 98), Color3.fromRGB(250, 190, 48), Color3.fromRGB(236, 66, 54)
local LONGE = 330 -- além disso ninguém vê a peça se mexer

type Peca = { p: BasePart, cf: CFrame, size: Vector3 }
local eu = Players.LocalPlayer
local pasta: Instance? = nil
local pecas: { [string]: { [string]: Peca } } = {}
local frames: { [string]: CFrame } = {}
for _, m in Marcos.List do
	frames[m.id] = Marcos.frame(m)
end

local function sm(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end
local function peca(id: string, nome: string): Peca?
	local d = pecas[id]
	if not d then
		d = {}
		pecas[id] = d
	end
	local x = d[nome]
	if x and x.p.Parent then
		return x
	end
	local m = pasta and pasta:FindFirstChild(id)
	local p = m and m:FindFirstChild(nome)
	if p and p:IsA("BasePart") then
		local n = { p = p, cf = p.CFrame, size = p.Size }
		d[nome] = n
		return n
	end
	return nil
end
-- mexe a peça em torno de um ponto do marco (a malha tem o centro dela em outro lugar)
local function gira(x: Peca, eixo: CFrame, mov: CFrame)
	x.p.CFrame = eixo * mov * eixo:ToObjectSpace(x.cf)
end
local function perto(id: string, d: number): boolean
	local cam = Workspace.CurrentCamera
	return cam ~= nil and (cam.CFrame.Position - frames[id].Position).Magnitude < d
end
type Corpo = { char: Model, root: BasePart, head: BasePart, hum: Humanoid, eu: boolean, id: string }
-- trocáveis nos testes, onde não existe jogador de verdade
M._eu = if eu then eu.UserId else 0
M._char = function(userId: number): Model?
	local pl = Players:GetPlayerByUserId(userId)
	return pl and pl.Character
end
local function corpoDe(userId: any): Corpo?
	local char = if typeof(userId) == "number" then M._char(userId) else nil
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hum or not root or not root:IsA("BasePart") or not head or not head:IsA("BasePart") then
		return nil
	end
	return { char = char, root = root, head = head, hum = hum, eu = userId == M._eu, id = tostring(userId) }
end

------------------------------------------------------------------ o seu corpo, quando o marco é que manda
type Leva = { b: Corpo, t0: number, f: (t: number, b: Corpo) -> CFrame?, fim: ((Corpo) -> ())? }
local leva: Leva? = nil
local function larga(quieto: boolean?)
	local l = leva
	leva = nil
	if l and l.b.hum.Parent then
		l.b.hum.PlatformStand = false
		if l.b.hum.Health > 0 and not l.b.char:GetAttribute("Ragdolled") then
			l.b.hum:ChangeState(Enum.HumanoidStateType.Freefall)
		end
		if l.fim and not quieto then
			l.fim(l.b)
		end
	end
end
local function carrega(b: Corpo, f: (t: number, b: Corpo) -> CFrame?, fim: ((Corpo) -> ())?)
	larga(true)
	b.hum.PlatformStand = true
	leva = { b = b, t0 = os.clock(), f = f, fim = fim }
end
-- cair de mansinho até tocar o chão
local planaAte = 0
local function plana(b: Corpo, segundos: number, desce: number)
	planaAte = os.clock() + segundos
	local meu = planaAte
	local t0 = os.clock()
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function()
		local t = os.clock()
		if planaAte ~= meu or t > meu or not b.root.Parent or (t - t0 > 0.7 and b.hum.FloorMaterial ~= Enum.Material.Air) or b.char:GetAttribute("Ragdolled") then
			conn:Disconnect()
			return
		end
		local v = b.root.AssemblyLinearVelocity
		if v.Y < desce then
			b.root.AssemblyLinearVelocity = V(v.X, desce, v.Z)
		end
	end)
end

------------------------------------------------------------------ orelhão
local TOCA, TOCANDO = 15, 2.4
local ligacao = -99 -- quando a pessoa atendeu
local tocou = -1
local function orelhao(st: number, now: number)
	local fone = peca("orelhao", "Fone")
	if not fone then
		return
	end
	local n = math.floor(st / TOCA)
	local x = st - n * TOCA
	local emUso = now - ligacao < 7
	if x < TOCANDO and not emUso then
		if tocou ~= n then
			tocou = n
			Audio.at("mc_trim", fone.cf.Position, { volume = 0.75, vary = 0 }, 130)
		end
		local pula = math.abs(sin(x * 34)) * 0.16
		gira(fone, fone.cf, T(0, pula, 0) * A(0, 0, sin(x * 47) * 0.16))
		return
	end
	local b = if emUso then corpoDe(M._eu) else nil
	if b then
		-- o fone vai para a orelha de quem atendeu e volta sozinho para o gancho
		local u = now - ligacao
		local k = sm(u / 0.35) * (1 - sm((u - 6.4) / 0.6))
		local orelha = b.head.CFrame * T(b.head.Size.X * 0.62, -0.1, 0) * A(0, pi / 2, 0.2)
		fone.p.CFrame = fone.cf:Lerp(orelha, k)
		fone.p.Size = fone.size * (1 - 0.62 * k)
	else
		fone.p.Size = fone.size
		gira(fone, fone.cf, A(0.03 * sin(now * 1.3), 0, 0.02 * sin(now * 0.9)))
	end
end

------------------------------------------------------------------ pinguim
local placa: BillboardGui? = nil
local placaTxt: TextLabel? = nil
local cantou = ""
local viuEm = -99
local linhas: { BasePart }? = nil
local function pinguim(st: number, now: number)
	local x = peca("pinguim", "Pinguim")
	if not x then
		return
	end
	local fase, u, dur, n = Marcos.pinguim(st)
	local base = frames.pinguim * T(0, 0, Marcos.PINGUIM.CHEGADA + 11)
	local cara = Marcos.cara(st)
	-- cantando balança no compasso; olhando fica duro feito geladeira; quando pega alguém, treme de rir
	local danca = if fase == "canta" then min(1, u * 3) * min(1, (dur - u) * 4) else 0
	local ri = clamp(1 - (now - viuEm) / 1.4, 0, 1)
	local f = u * pi * 2 / max(0.8, dur / math.max(2, math.round(dur / 0.9)))
	gira(x, base, A(0, pi * cara, 0) * T(0, 0.5 * danca * math.abs(sin(f / 2)), 0) * A(0, 0, 0.055 * danca * sin(f) + 0.04 * ri * sin(now * 40)))
	if not perto("pinguim", 150) then
		if placa then
			placa.Enabled = false
		end
		return
	end
	local chave = fase .. n
	if chave ~= cantou then
		cantou = chave
		if fase == "canta" then
			-- a cantiga cabe certinha no tempo que ele fica de costas: quem escuta sabe quando vem a virada
			Audio.at("mc_batata", base.Position + V(0, 20, 0), { volume = 0.8, pitch = clamp(2.76 / dur, 0.7, 1.7), stopAfter = dur, vary = 0 }, 150)
		elseif fase == "vira" then
			Audio.at("mc_vira", base.Position + V(0, 16, 0), { volume = 0.9, vary = 0 }, 150)
		end
	end
	if not placa then
		local g: BillboardGui = Ui.new("BillboardGui", { Name = "Semaforo", Size = UDim2.fromScale(15, 5), StudsOffsetWorldSpace = V(0, Marcos.K.pinguim * 4.3, 0), LightInfluence = 0, MaxDistance = 150, Adornee = x.p, Parent = if eu then eu:WaitForChild("PlayerGui") else nil })
		placa = g
		placaTxt = Ui.label(g, { Size = UDim2.fromScale(1, 1), Text = "", Font = Ui.Display, TextScaled = true, TextColor3 = C.White })
		Ui.stroke(placaTxt :: TextLabel, C.Ink, 3)
	end
	local g, txt = placa :: BillboardGui, placaTxt :: TextLabel
	g.Enabled = true
	local cor = if fase == "canta" then VERDE elseif fase == "olha" then VERMELHO else AMARELO
	txt.Text = if fase == "canta" or fase == "desvira" then "ANDA!" elseif fase == "vira" then "PARA…" else "ESTÁTUA!"
	txt.TextColor3 = cor
	if not linhas then
		local l = {}
		local m = pasta and pasta:FindFirstChild("pinguim")
		if m then
			for _, p in m:GetChildren() do
				if p.Name == "Linha" and p:IsA("BasePart") and p.Size.X > 10 then
					table.insert(l, p)
				end
			end
		end
		linhas = l
	end
	for _, l in linhas :: { BasePart } do
		l.Color = cor
	end
end

------------------------------------------------------------------ galinhossauro
local bateu: { [number]: number } = {}
local acesa: { [number]: number } = {}
local danca = -99
local luzes: { [number]: { BasePart } } = {}
local function toca(n: any, k: number)
	local x = peca("osso", "Costela" .. n)
	bateu[n] = os.clock()
	if x then
		Audio.at("mc_osso" .. n, x.cf.Position, { volume = k, vary = 0 }, 130)
	end
end
local function osso(_st: number, now: number)
	for i, c in Marcos.COSTELAS do
		local x = peca("osso", "Costela" .. i)
		if not x then
			return
		end
		local t = now - (bateu[i] or -99)
		local treme = if t < 1.1 then math.exp(-t * 4.5) * sin(t * 42) * 0.12 else 0
		local d = now - danca
		local onda = if d < 3.4 then sin(d * 9 - i * 0.9) * min(1, d * 4) * min(1, 3.4 - d) else 0
		local eixo = frames.osso * T(0, c[1] * Marcos.K.osso, c[2] * Marcos.K.osso)
		gira(x, eixo, T(0, max(0, onda) * 1.2, 0) * A(treme, 0, onda * 0.14))
		local luz = luzes[i]
		if not luz then
			luz = {}
			local m = x.p.Parent
			for _, p in if m then m:GetChildren() else {} do
				if p.Name == "Cor" .. i and p:IsA("BasePart") then
					table.insert(luz, p)
				end
			end
			luzes[i] = luz
		end
		local aceso = now < (acesa[i] or 0) or t < 0.3
		x.p.Color = if aceso then Marcos.CORES[i] else Color3.new(1, 1, 1)
		for _, p in luz do
			p.Material = if aceso then Enum.Material.Neon else Enum.Material.SmoothPlastic
			p.Size = V(1.5, if aceso then 1.6 else 0.5, 1.5)
		end
	end
end
local mostrando = 0
local function mostra(seq: { any }, minha: boolean)
	mostrando += 1
	local vez = mostrando
	if minha then
		Hud.toast(`Olhe e escute: {#seq} notas.`, C.Turquoise)
	end
	task.delay(Marcos.OSSO.ANTES, function()
		for _, n in seq do
			if vez ~= mostrando then
				return
			end
			acesa[n] = os.clock() + Marcos.OSSO.ENTRE * 0.6
			toca(n, 0.9)
			task.wait(Marcos.OSSO.ENTRE)
		end
		if minha and vez == mostrando then
			Hud.toast("Sua vez! Soque as costelas na mesma ordem.", C.Egg)
		end
	end)
end

------------------------------------------------------------------ chaleira
local apitou, soltou = -1, -1
local fumaca = 0
local function sobeNaTampa(b: Corpo)
	b.hum:ChangeState(Enum.HumanoidStateType.Jumping)
	local v = b.root.AssemblyLinearVelocity
	b.root.AssemblyLinearVelocity = V(v.X, Marcos.CHALEIRA.FORCA, v.Z)
	Shake.add(0.35)
	Audio.play("voo", { volume = 0.7 })
	plana(b, 14, Marcos.CHALEIRA.DESCE)
	Fx.comic(b.root.Position + V(0, 4, 0), "FERVEU!", Color3.fromRGB(120, 200, 255), 1.1, 1.2)
end
local function chaleira(st: number, now: number)
	local x = peca("chaleira", "Tampa")
	if not x then
		return
	end
	local fase, falta, n = Marcos.chaleira(st)
	local f = frames.chaleira
	local k = Marcos.K.chaleira
	local topo = f * T(0, 2.5 * k, 0)
	local bico = f * V(0, 2.75 * k, -2.85 * k)
	if fase == "solta" then
		local t = -falta
		local alto = if t < 0.9 then 13 * (t / 0.9) * (2 - t / 0.9) else max(0, 13 * (1 - ((t - 0.9) / 0.8) ^ 2))
		gira(x, topo, T(0, alto, 0) * A(0.25 * sin(t * 13) * min(1, alto), t * 5 * min(1, alto), 0.2 * cos(t * 11) * min(1, alto)))
		if soltou ~= n then
			soltou = n
			if t < 0.6 then
				if perto("chaleira", 220) then
					Audio.at("mc_tampa", topo.Position, { volume = 1, vary = 0.04 }, 200)
					Fx.shapes(topo.Position + V(0, 2, 0), "fumaca", Color3.new(1, 1, 1), 16)
					Fx.puff(topo.Position, 8)
				end
				local b = corpoDe(M._eu)
				if b and not leva and not b.char:GetAttribute("Ragdolled") and Marcos.naTampa(f:PointToObjectSpace(b.root.Position)) then
					if State.carrying() then
						Hud.toast("A chaleira não atira quem está de mãos cheias.", C.Cream)
					else
						sobeNaTampa(b)
					end
				end
			end
		end
	else
		local q = if fase == "apita" then 1 - falta / (Marcos.CHALEIRA.SOLTA - Marcos.CHALEIRA.APITA) else 0
		gira(x, topo, T(0, 0.12 * q * math.abs(sin(now * 31)), 0) * A(0.05 * q * sin(now * 37), 0, 0.05 * q * cos(now * 43)))
		if fase == "apita" and apitou ~= n then
			apitou = n
			Audio.at("mc_apito", bico, { volume = 0.8, vary = 0 }, 170)
			local b = corpoDe(M._eu)
			if b and (f:PointToObjectSpace(b.root.Position) * V(1, 0, 1)).Magnitude < 24 then
				Hud.toast("Vai soltar! Suba na tampa.", C.Tomato)
			end
		end
		if now > fumaca and perto("chaleira", 170) then
			fumaca = now + (if fase == "apita" then 0.16 else 1.1)
			Fx.shapes(bico, "fumaca", Color3.fromRGB(240, 248, 255), if fase == "apita" then 3 else 1)
		end
	end
end

------------------------------------------------------------------ disco
type Feixe = { a: Part, b: Part, beam: Beam }
local feixes: { [string]: Feixe } = {}
local function feixe(nome: string): Feixe
	local x = feixes[nome]
	if x then
		return x
	end
	local function ponta(): Part
		return Ui.new("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V(1, 1, 1), Name = "Luz", Parent = Workspace.Terrain })
	end
	local a, b = ponta(), ponta()
	local beam: Beam = Ui.new("Beam", {
		Attachment0 = Ui.new("Attachment", { Parent = a }),
		Attachment1 = Ui.new("Attachment", { Parent = b }),
		Width0 = 5,
		Width1 = 12,
		FaceCamera = true,
		LightEmission = 0.7,
		LightInfluence = 0,
		Segments = 1,
		Color = ColorSequence.new(Color3.fromRGB(255, 240, 150), Color3.fromRGB(190, 255, 210)),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.7, 0.66), NumberSequenceKeypoint.new(1, 0.95) }),
		Parent = a,
	})
	x = { a = a, b = b, beam = beam }
	feixes[nome] = x
	return x
end
local puxando = -99
local faisca = 0
local function disco(_st: number, now: number)
	local x = peca("disco", "Disco")
	if not x then
		return
	end
	local f = frames.disco
	local eixo = f * T(0, Marcos.DISCO.ALTO, 0)
	local forte = clamp(1 - (now - puxando - 1.4) / 0.5, 0, 1)
	local bo = T(0.9 * sin(now * 0.7), 0.8 * sin(now * 1.1), 0.9 * cos(now * 0.6))
	gira(x, eixo, bo * A(0.07 * sin(now * 0.9), now * (0.5 + 5 * forte), 0.07 * cos(now * 0.8)))
	local l = feixe("disco")
	l.a.Position = (eixo * bo).Position - V(0, 1.6, 0)
	l.b.Position = f.Position + V(0, 0.2, 0)
	l.beam.Width0, l.beam.Width1 = 5 + 2 * forte, 12.5 + sin(now * 2) * 0.5
	if now > faisca and perto("disco", 150) then
		faisca = now + (if forte > 0 then 0.12 else 0.8)
		local a = math.random() * pi * 2
		Fx.shapes(f.Position + V(cos(a) * 4, 1, sin(a) * 4), "pipoca", Color3.fromRGB(255, 244, 200), 1, Color3.fromRGB(250, 214, 96))
	end
end
local function raioNaChegada(at: Vector3)
	local l = feixe("chega")
	l.a.Position, l.b.Position = at + V(0, 46, 0), at
	l.beam.Enabled = true
	task.delay(3, function()
		l.beam.Enabled = false
	end)
end

------------------------------------------------------------------ jacaré
local engoliu = -99
local function jacare(_st: number, now: number)
	local m = pasta and pasta:FindFirstChild("jacare")
	local x = m and peca("jacare", "mcjacare")
	if not x then
		return
	end
	local t = now - engoliu
	local f = frames.jacare
	-- respira; com gente dentro a barriga incha e depois ele se estica todo para cuspir
	local r = 0.012 * sin(now * 1.6)
	if t < Marcos.JACARE.TEMPO then
		local dentro = sm((t - 0.5) / 0.4) * (1 - sm((t - 1.7) / 0.25))
		local cospe = math.exp(-((t - Marcos.JACARE.CUSPE) / 0.16) ^ 2)
		r += 0.09 * dentro + 0.03 * dentro * sin(t * 26) - 0.05 * cospe
		x.p.Size = x.size * V(1 + r, 1 + r * 0.7, 1 + 0.06 * cospe)
	else
		x.p.Size = x.size * V(1 + r, 1 + r, 1)
	end
	gira(x, f, T(0, x.size.Y * r * 0.4, 0))
end

------------------------------------------------------------------ pau de sebo
local alt: number? = nil -- a sua altura, pela mesma conta do servidor
local angulo = 0
local bateuSino = -99
local puxou = 0
local function sebo(_st: number, now: number)
	local x = peca("sebo", "Sino")
	if not x then
		return
	end
	local t = now - bateuSino
	local bal = if t < 5 then math.exp(-t * 0.8) * sin(t * 7) * 0.85 else 0.03 * sin(now * 1.2)
	gira(x, frames.sebo * T(0, 11.6 * Marcos.K.sebo, 0), A(bal, 0, 0))
end
local function noPau(b: Corpo): CFrame
	local h = (alt or 0)
	local Q = Marcos.SEBO
	local k = math.exp(-(os.clock() - puxou) * 9) -- o corpo estica na puxada e assenta
	local at = frames.sebo * V(sin(angulo) * Q.RAIO, 2.6 + h + 0.35 * k, cos(angulo) * Q.RAIO)
	local meio = frames.sebo * V(0, 2.6 + h + 0.35 * k, 0)
	b.char:SetAttribute("Sobe", h)
	return CFrame.lookAt(at, meio) * A(0.12 * k, 0, 0.1 * sin(h * 3.7))
end
-- soco com as duas mãos no pau: puxa
local function desvia(): boolean
	if alt == nil then
		return false
	end
	alt = (alt :: number) + Marcos.SEBO.PUXA
	puxou = os.clock()
	Net.event("Marco"):FireServer("puxa")
	Audio.play("p_madeira", { volume = 0.5, pitch = 0.8 + (alt :: number) * 0.03, vary = 0.08 })
	Hud.punchFeedback()
	return true
end

------------------------------------------------------------------ o que o servidor contou
local EV: { [string]: (d: { [string]: any }) -> () } = {}
EV.achou = function(d)
	local m = Marcos.get(d.m)
	if m then
		Mapa.avisa(m.nome, m.frase, "mc_" .. m.id, C.Egg)
		Mapa.marcos()
	end
end
function M._recado(i: number, ovo: any, onde: any): string
	local s = Marcos.LIGACOES[i] or Marcos.LIGACOES[1]
	s = string.gsub(s, "{ovo}", `um {tostring(ovo or "Ovo")}`)
	s = string.gsub(s, "{onde}", tostring(onde or "por aí"))
	return s
end
EV.alo = function(d)
	local x = peca("orelhao", "Gancho")
	local b = corpoDe(M._eu)
	if not x or not b then
		return
	end
	ligacao = os.clock()
	Audio.at("mc_gancho", x.cf.Position, { volume = 0.9, vary = 0.04 }, 60)
	local texto = M._recado(tonumber(d.i) or 1, d.ovo, d.onde)
	Balao.fala(x.p, texto, { nome = "Orelhão Choco", cor = Color3.fromRGB(240, 130, 44), voz = "fala_zefa*", tom = 1.5, segundos = 7 })
	task.delay(2.2, function()
		local c = corpoDe(M._eu)
		if c and typeof(d.alvo) == "Vector3" then
			Usos._EF.agulha({ alvo = d.alvo, ovo = d.ovo } :: any, { char = c.char, root = c.root, head = c.head, mao = c.root, eu = true, id = c.id } :: any)
		end
	end)
end
EV.ocupado = function(d)
	local x = peca("orelhao", "Gancho")
	if x then
		ligacao = os.clock()
		Audio.at("mc_gancho", x.cf.Position, { volume = 0.8, vary = 0.04 }, 60)
		Balao.fala(x.p, Marcos.OCUPADO[tonumber(d.i) or 1] or Marcos.OCUPADO[1], { nome = "Orelhão Choco", cor = Color3.fromRGB(240, 130, 44), voz = "fala_zefa*", tom = 1.5, segundos = 5 })
	end
end
EV.vai = function()
	Hud.toast("Chegue ao pé dele. Quando ele olhar, nem respire.", C.Turquoise)
end
EV.segura = function()
	Hud.toast("Quase! Fique aí, parado, até ele olhar de novo.", C.Egg)
end
EV.viu = function(d)
	local b = corpoDe(d.userId)
	viuEm = os.clock()
	if b then
		Fx.comic(b.head.Position + V(0, 3, 0), if b.eu then "TE VI!" else "VI VOCÊ!", VERMELHO, 1.2, 1.3)
		Audio.at("mc_errou", b.root.Position, { volume = 0.8 }, 90)
	end
end
EV.ganhou = function(d)
	local b = corpoDe(d.userId)
	local at = if d.m == "osso" then frames.osso.Position + V(0, 12, 0) elseif b then b.head.Position + V(0, 2, 0) else frames[d.m].Position
	if d.m == "osso" then
		danca = os.clock()
		for i = 1, #Marcos.COSTELAS do
			task.delay(i * 0.09, toca, i, 0.6)
		end
	end
	if b then
		Animate.cheer(b.char)
	end
	Audio.at("rd_premio", at, { volume = 0.8, vary = 0 }, 130)
	for i = 1, 3 do
		Fx.shapes(at, "nota", Marcos.CORES[i], 8, Marcos.CORES[i + 2])
	end
	if b and b.eu then
		Fx.banner(if d.m == "osso" then "O GALINHOSSAURO DANÇOU!" else "NEM PISCOU!", if d.m == "osso" then "Sequência inteira, sem errar uma costela" else "Você chegou ao pé do pinguim", C.Egg)
	end
end
EV.mostra = function(d)
	if typeof(d.seq) == "table" then
		mostra(d.seq, d.userId == M._eu)
	end
end
EV.toca = function(d)
	if typeof(d.n) == "number" then
		toca(d.n, 1)
		local x = peca("osso", "Costela" .. d.n)
		if x then
			Fx.shapes(x.cf.Position, "nota", Marcos.CORES[d.n], 4, C.White)
		end
	end
end
EV.errou = function(d)
	mostrando += 1
	Audio.at("mc_errou", frames.osso.Position + V(0, 6, 0), { volume = 1, vary = 0 }, 130)
	for i = 1, #Marcos.COSTELAS do
		bateu[i] = os.clock()
	end
	if d.userId == M._eu then
		Hud.toast(`Desafinou! Você chegou a {d.n} notas de {Marcos.OSSO.FIM}.`, C.Cream)
	end
end
EV.saiu = function()
	mostrando += 1
end
EV.luz = function()
	Hud.toast("Fique na luz…", C.Egg)
end
EV.sobe = function(d)
	puxando = os.clock()
	Audio.at("mc_disco", frames.disco.Position + V(0, 12, 0), { volume = 0.9, vary = 0 }, 150)
	local b = corpoDe(d.userId)
	if b and b.eu then
		local de = b.root.CFrame
		carrega(b, function(t)
			local k = min(1, t / Marcos.DISCO.SOBE)
			if t > Marcos.DISCO.SOBE + 2 then
				return nil -- o servidor não respondeu: devolve o corpo
			end
			local alvo = frames.disco.Position + V(0, 3 + (Marcos.DISCO.ALTO - 7) * k * k, 0)
			return CFrame.new(de.Position:Lerp(alvo, sm(k * 1.6)).X, max(de.Position.Y, alvo.Y), de.Position:Lerp(alvo, sm(k * 1.6)).Z) * de.Rotation * A(0.3 * sin(t * 6), t * 5, 0)
		end)
	end
end
EV.desistiu = function(d)
	if d.userId == M._eu then
		larga()
	end
end
EV.desce = function(d)
	if typeof(d.at) ~= "Vector3" then
		return
	end
	raioNaChegada(d.at)
	Audio.at("mc_disco", d.at + V(0, 12, 0), { volume = 0.7, pitch = 0.8, vary = 0 }, 130)
	local b = corpoDe(d.userId)
	if b and b.eu then
		larga()
		plana(b, 6, -15)
		Hud.toast(`{d.ovo or "Ovo"}: está bem aí na frente.`, C.Egg)
	end
end
EV.engole = function(d)
	engoliu = os.clock()
	Audio.at("mc_lingua", frames.jacare.Position + V(0, 6, 0), { volume = 0.9, vary = 0.03 }, 120)
	task.delay(Marcos.JACARE.CUSPE, function()
		Audio.at("us_garapa", frames.jacare.Position, { volume = 0.9, pitch = 0.6 }, 120)
		Fx.splash(frames.jacare * Marcos.JACARE.BOCA, 2)
	end)
	local b = corpoDe(d.userId)
	if not b or not b.eu then
		return
	end
	local f = frames.jacare
	local de = f:PointToObjectSpace(b.root.Position)
	carrega(b, function(t)
		if t >= Marcos.JACARE.CUSPE then
			return nil
		end
		return f * T(Marcos.engolido(de, t)) * A(-t * 6, 0, 0)
	end, function(c)
		c.root.CFrame = f * T(Marcos.JACARE.BOCA + V(0, 1.5, -4))
		c.root.AssemblyLinearVelocity = f:VectorToWorldSpace(V(0, 46, -74))
		c.root.AssemblyAngularVelocity = Vector3.zero
		Shake.add(0.3)
		Fx.comic(c.head.Position + V(0, 3, 0), "PTU!", Color3.fromRGB(150, 226, 120), 1.2, 1.1)
		plana(c, 5, -34)
	end)
end
EV.agarra = function(d)
	local b = corpoDe(d.userId)
	if not b then
		return
	end
	b.char:SetAttribute("Sobe", 0)
	Audio.at("senta", b.root.Position, { volume = 0.7 }, 70)
	if b.eu then
		alt, angulo = 0, if typeof(d.ang) == "number" then d.ang else 0
		Hud.toast("Bata no SOCO sem parar! Pular solta.", C.Egg)
		local antes = os.clock()
		carrega(b, function(_, c)
			local t = os.clock()
			local h = Marcos.desliza(alt or 0, t - antes)
			antes = t
			alt = min(h, Marcos.SEBO.TOPO)
			return noPau(c)
		end)
	end
end
local function soltaDoPau(d: { [string]: any }): Corpo?
	local b = corpoDe(d.userId)
	if b then
		b.char:SetAttribute("Sobe", nil)
		if b.eu then
			alt = nil
			larga()
		end
	end
	return b
end
EV.solta = function(d)
	soltaDoPau(d)
end
EV.sino = function(d)
	local b = soltaDoPau(d)
	bateuSino = os.clock()
	local at = frames.sebo * V(0, 11 * Marcos.K.sebo, 0)
	for i = 0, 2 do
		task.delay(i * 0.85, function()
			Audio.at("mc_sino", at, { volume = 1 - i * 0.2, vary = 0 }, 420)
		end)
	end
	for i, cor in Marcos.CORES do
		Fx.shapes(at, if i % 2 == 0 then "estrela" else "nota", cor, 9, C.White)
	end
	if b then
		Animate.cheer(b.char)
		if b.eu then
			local fora = frames.sebo:VectorToWorldSpace(V(sin(angulo), 0, cos(angulo)))
			b.root.AssemblyLinearVelocity = fora * 30 + V(0, 62, 0)
			plana(b, 8, -18)
			Fx.banner("TOCOU O SINO!", "Subiu o pau de sebo até a ponta", C.Egg)
		else
			local pl = Players:GetPlayerByUserId(d.userId)
			if pl and perto("sebo", 420) then
				Hud.toast(`{pl.DisplayName} tocou o sino da Feira!`, C.Egg)
			end
		end
	end
end
M.outros = {} :: { [string]: (d: { [string]: any }) -> () } -- marco com arquivo próprio (a gruta)
function M._evento(d: { [string]: any })
	local proprio = M.outros[d.m]
	if proprio and d.k ~= "achou" then
		proprio(d)
		return
	end
	local f = EV[d.k]
	if f and Marcos.get(d.m) then
		f(d)
	end
end

------------------------------------------------------------------ ligar
local PASSO: { [string]: (number, number) -> () } = { orelhao = orelhao, pinguim = pinguim, osso = osso, chaleira = chaleira, disco = disco, jacare = jacare, sebo = sebo }
function M._passo(st: number, now: number)
	for id, f in PASSO do
		if perto(id, LONGE) then
			f(st, now)
		end
	end
end
local function meuCorpo()
	local l = leva
	if not l then
		return
	end
	if not l.b.root.Parent or l.b.hum.Health <= 0 or l.b.char:GetAttribute("Ragdolled") then
		if alt then
			alt = nil
			l.b.char:SetAttribute("Sobe", nil)
			Net.event("Marco"):FireServer("solta")
		end
		larga(true)
		return
	end
	local cf = l.f(os.clock() - l.t0, l.b)
	if cf then
		l.b.root.CFrame = cf
		l.b.root.AssemblyLinearVelocity = Vector3.zero
		l.b.root.AssemblyAngularVelocity = Vector3.zero
	else
		larga()
	end
end
M._corpo = meuCorpo
M._corpoDe = corpoDe
M._carrega = carrega
M._plana = plana
M._puxa = desvia
M._leva = function(): boolean
	return leva ~= nil
end

local ossos: { BasePart } = {}
local function alvos(): { BasePart }
	if #ossos == 0 and pasta then
		local m = pasta:FindFirstChild("osso")
		for _, p in if m then m:GetChildren() else {} do
			if p.Name == "Osso" and p:IsA("BasePart") then
				table.insert(ossos, p)
			end
		end
	end
	return if perto("osso", 70) then ossos else {}
end

M._alvos = alvos

function M._acha()
	local i = Workspace:WaitForChild("Ilhas", 60)
	pasta = i and i:WaitForChild("Marcos", 60)
	Mapa.marcos()
end

function M.start()
	task.spawn(M._acha)
	Fx.on("marco", M._evento)
	Combat.desvia = desvia
	Combat.alvosDoOsso = alvos
	UserInputService.JumpRequest:Connect(function()
		if alt then
			alt = nil
			Net.event("Marco"):FireServer("solta")
			larga()
		end
	end)
	RunService.Heartbeat:Connect(meuCorpo)
	RunService.RenderStepped:Connect(function()
		M._passo(Workspace:GetServerTimeNow(), os.clock())
	end)
end

return M

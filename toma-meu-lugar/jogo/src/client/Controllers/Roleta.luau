--!strict
-- Rodar a sorte: a câmera vai até a roda do mundo, o painel mostra o que sai e com que chance, a roda gira de verdade e o
-- prêmio salta dela para a frente da pessoa. Sorteio, hora do giro de graça, cobrança e entrega são do servidor; aqui só se
-- mostra. As chances da tela saem da mesma tabela que ele usa (shared/Quermesse).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Net = require(ReplicatedStorage.Shared.Net)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Regra = require(ReplicatedStorage.Shared.Quermesse)
local Palco = require(script.Parent.Parent.Lib.Palco)
local Rodas = require(script.Parent.Parent.Lib.Rodas)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)

local C = Config.Colors
local CREME = Color3.fromRGB(255, 244, 218)
local OURO = Color3.fromRGB(242, 180, 44)
local TINTA = Color3.fromRGB(62, 28, 14)
local ICON: { [string]: string } = { coins = "moedas", force = "luva", ficha = "ficha" }
local MOLDE: { [string]: string } = { coins = "ilha_presaco", force = "ilha_preluva", ficha = "ilha_preficha" }
local FITAS = { Color3.fromRGB(226, 56, 122), Color3.fromRGB(242, 193, 46), Color3.fromRGB(47, 143, 134), Color3.fromRGB(216, 52, 46), Color3.fromRGB(58, 98, 184), Color3.fromRGB(242, 122, 36) }

local Roleta = {}
local rng = Random.new()
local mundos: { [string]: Rodas.Mundo } = {}
Roleta._mundos = mundos

type Visual = { fundo: ImageLabel, botao: Ui.Button, conta: TextLabel, cor: Color3, x: number, tem: { [number]: Frame } }
local screen: Ui.Screen
local visuais: { [string]: Visual } = {}
local pilula: Frame
local fichasText: TextLabel
local sair: Ui.Button
local bilhete: ImageLabel
local bilheteIcone: Frame
local bilheteNome: TextLabel
local bilheteOnde: TextLabel
local levar: Ui.Button

local aberta: Rodas.Mundo? = nil
local esperando = false -- pediu ao servidor e ainda não girou
local girando = false -- do giro até a pessoa guardar o prêmio
local mostrou = false
local onde = ""
local avisoAte = 0
local premio: { peca: PVInstance, tam: number, base: CFrame }? = nil
local lente = 70
local vigia: { RBXScriptConnection } = {}
local ONDE: { [string]: string } = { ninho = "Já está chocando no seu ninho.", mochila = "Ninho cheio: está na sua mochila." }

------------------------------------------------------------------ textos
function Roleta.hora(s: number): string
	s = math.ceil(s)
	local h, m = math.floor(s / 3600), math.floor(s / 60) % 60
	if h > 0 then
		return string.format("%d h %02d min", h, m)
	end
	return string.format("%d:%02d", m, s % 60)
end
local function rank(p: Regra.Prize): number
	if p.kind == "egg" then
		local o = Ovos.get(p.egg or "")
		return if not o then 1 else ({ comum = 1, raro = 2, epico = 3, lendario = 4 } :: { [string]: number })[o.rarity] or 4
	end
	return if p.kind == "coins" and p.n >= 5000 then 2 else 1
end

local function modo(m: Rodas.Mundo): (string, number, boolean) -- texto do botão, quanto falta para o de graça, se dá
	local v = State.profile
	if not v then
		return "…", 0, false
	end
	if v.rebirths < m.roda.renasc then
		return "PARA QUEM RENASCEU", 0, false
	end
	local falta = Regra.falta(m.roda, v.gratis[m.id], math.floor(Workspace:GetServerTimeNow()) - 1)
	if falta <= 0 then
		return "GIRAR DE GRAÇA", 0, true
	end
	return `GIRAR POR {m.roda.cost} FICHAS`, falta, v.fichas >= m.roda.cost
end

local function atualiza()
	local m, v = aberta, State.profile
	if not m or not v or girando or esperando then
		return
	end
	local vis = visuais[m.id]
	local texto, falta, pode = modo(m)
	fichasText.Text = tostring(v.fichas)
	vis.botao.setText(texto)
	vis.botao.setColor(if pode then (if falta <= 0 then C.Grass else C.Tomato) else C.InkSoft)
	if os.clock() > avisoAte then
		vis.conta.TextColor3 = vis.cor
		vis.conta.Text = if v.rebirths < m.roda.renasc then "O Boi só gira para quem já renasceu." elseif falta > 0 then `De graça outra vez em {Roleta.hora(falta)}` else "Este é por conta da casa."
	end
end

local function avisa(texto: string)
	local m = aberta
	if not m then
		return
	end
	local vis = visuais[m.id]
	avisoAte = os.clock() + 3
	vis.conta.Text = texto
	vis.conta.TextColor3 = if m.id == "boi" then Color3.fromRGB(255, 150, 140) else C.Tomato
	Ui.wiggle(vis.conta, 3)
	Audio.play("nao", { volume = 0.7 })
end

------------------------------------------------------------------ painéis
local function icone(parent: Instance, p: Regra.Prize, z: number)
	if p.kind == "egg" and p.egg then
		local moldes = ReplicatedStorage:FindFirstChild("Moldes")
		local ovo = moldes and moldes:FindFirstChild("Ovo_" .. p.egg)
		Ui.viewport(parent, if ovo and ovo:IsA("Model") then ovo else nil, { ZIndex = z }, false)
	else
		Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Formas.icon(ICON[p.kind] or "ficha"), ScaleType = Enum.ScaleType.Fit, ZIndex = z, Parent = parent })
	end
end

-- na lista o desenho já diz que é ovo: o nome curto deixa a letra maior
local function curto(p: Regra.Prize): string
	local s = string.gsub(string.gsub(p.text, "^Ovo de ", ""), "^Ovo ", "")
	return (string.gsub(s, " de Força", " Força"))
end

local function pinta(id: string, w: number, esq: number, topo: number, alto: number, larg: number, contaY: number, botaoY: number, cor: Color3)
	local r = Regra.Rodas[id]
	local h = w * 860 / 640
	local f: ImageLabel = Ui.new("ImageLabel", { Name = "Painel_" .. id, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 380, 0.5, 0), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Image = (Arte :: any)["rl_" .. id], Visible = false, ZIndex = 5, Parent = screen.root })
	local col = larg / 2
	for i, o in r.fatias do
		local x, y = (i - 1) % 2, math.floor((i - 1) / 2)
		local linha: Frame = Ui.new("Frame", { Name = "Premio" .. i, Position = UDim2.fromOffset(esq + x * col, topo + y * alto), Size = UDim2.fromOffset(col - 4, alto - 3), BackgroundTransparency = 1, ZIndex = 6, Parent = f })
		local ic: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(0, 1), Size = UDim2.fromOffset(alto - 6, alto - 6), BackgroundTransparency = 1, ZIndex = 7, Parent = linha })
		icone(ic, o.prize, 8)
		local nome = Ui.label(linha, { Position = UDim2.fromOffset(alto - 1, 0), Size = UDim2.new(1, -alto + 1, 0.46, 0), Text = curto(o.prize), Font = Ui.BodyBold, TextSize = 14, TextColor3 = cor, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
		Ui.fit(nome, 14, 11)
		Ui.label(linha, { Position = UDim2.new(0, alto - 1, 0.44, 0), Size = UDim2.new(1, -alto + 1, 0.56, 0), Text = `{o.w}%`, Font = Ui.Display, TextSize = 20, TextColor3 = if id == "boi" then OURO else C.Tomato, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7 })
	end
	local conta = Ui.label(f, { Position = UDim2.fromOffset(esq - 6, contaY), Size = UDim2.fromOffset(larg + 12, 22), Text = "", Font = Ui.BodyBold, TextSize = 14, TextColor3 = cor, ZIndex = 7 })
	Ui.fit(conta, 14, 9)
	local botao = Ui.button(f, { text = "GIRAR", color = C.Tomato, size = UDim2.fromOffset(larg - 8, 54), position = UDim2.fromOffset(esq + 4, botaoY), textSize = 23, zindex = 9, sound = "None", onClick = function()
		Roleta.pede()
	end })
	visuais[id] = { fundo = f, botao = botao, conta = conta, cor = cor, x = -14, tem = {} }
end

local function constroi()
	screen = Ui.screen("Roleta", 58, true)
	screen.setEnabled(false)
	-- engole o toque: ninguém anda nem soca atrás da cena
	Ui.new("TextButton", { Name = "Tampa", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Modal = true, ZIndex = 1, Parent = screen.root })
	pinta("tacho", 340, 34, 134, 42, 276, 346, 374, TINTA)
	pinta("boi", 340, 62, 136, 42, 222, 308, 332, CREME)
	pilula = Ui.new("Frame", { Name = "Fichas", Position = UDim2.fromOffset(56, 22), Size = UDim2.fromOffset(104, 40), BackgroundColor3 = C.Ink, ZIndex = 9, Parent = screen.root })
	Ui.corner(pilula, 9)
	Ui.new("ImageLabel", { Position = UDim2.fromOffset(5, 4), Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, Image = Formas.icon("ficha"), ZIndex = 10, Parent = pilula })
	fichasText = Ui.label(pilula, { Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -52, 1, 0), Text = "0", Font = Ui.Display, TextSize = 25, TextColor3 = C.Egg, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })
	sair = Ui.button(screen.root, { text = "SAIR", color = C.Ink, textColor = C.Cream, size = UDim2.fromOffset(104, 48), position = UDim2.new(0, 56, 1, -70), textSize = 20, zindex = 20, onClick = function()
		Roleta.fecha()
	end })
	-- o bilhete premiado
	bilhete = Ui.new("ImageLabel", { Name = "Bilhete", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 220), Size = UDim2.fromOffset(520, 156), BackgroundTransparency = 1, Image = Arte.rl_bilhete, ZIndex = 12, Parent = screen.root })
	bilheteIcone = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.175, 0.49), Size = UDim2.fromOffset(96, 96), BackgroundTransparency = 1, ZIndex = 13, Parent = bilhete })
	bilheteNome = Ui.label(bilhete, { Position = UDim2.fromScale(0.33, 0.17), Size = UDim2.fromScale(0.56, 0.32), Text = "", Font = Ui.Display, TextSize = 36, TextColor3 = TINTA, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 })
	Ui.fit(bilheteNome, 36, 18)
	bilheteOnde = Ui.label(bilhete, { Position = UDim2.fromScale(0.33, 0.47), Size = UDim2.fromScale(0.56, 0.2), Text = "", Font = Ui.BodyBold, TextSize = 16, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13 })
	Ui.fit(bilheteOnde, 16, 10)
	levar = Ui.button(screen.root, { text = "GUARDAR", color = C.Grass, size = UDim2.fromOffset(150, 58), position = UDim2.new(1, -206, 1, -96), textSize = 24, zindex = 20, sound = "None", onClick = function()
		Roleta.guarda()
	end })
	levar.root.Visible = false
end

Roleta._constroi = constroi

local ENTRA = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local SAI = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local function painel(on: boolean)
	local m = aberta
	for id, vis in visuais do
		if m and id == m.id then
			vis.fundo.Visible = true
			Ui.tween(vis.fundo, if on then ENTRA else SAI, { Position = UDim2.new(1, if on then vis.x - 40 else 380, 0.5, 0), Rotation = if on then (if id == "boi" then 0 else 1.2) else 9 })
		else
			vis.fundo.Visible = false
		end
	end
	pilula.Visible = on
	sair.root.Visible = on
end

------------------------------------------------------------------ prêmio de verdade, no mundo
local function tiraPremio()
	Ceu.cena = nil
	local p = premio
	premio = nil
	if p then
		p.peca:Destroy()
	end
end

local function fazPremio(m: Rodas.Mundo, prize: Regra.Prize)
	tiraPremio()
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local molde = moldes and moldes:FindFirstChild(if prize.kind == "egg" then "Ovo_" .. (prize.egg or "") else MOLDE[prize.kind] or "")
	if not molde or not molde:IsA("PVInstance") then
		return
	end
	local modelo: Model
	if molde:IsA("Model") then
		modelo = molde:Clone()
	else
		modelo = Instance.new("Model")
		local x = molde:Clone() :: BasePart
		x.Parent = modelo
	end
	for _, d in modelo:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
		elseif d:IsA("BillboardGui") then
			d:Destroy()
		end
	end
	local _, size = modelo:GetBoundingBox()
	local escala = 4 / math.max(size.X, size.Y, size.Z)
	local cf = modelo:GetBoundingBox()
	modelo.PrimaryPart = nil
	modelo.WorldPivot = CFrame.new(cf.Position)
	modelo.Name = "PremioDaRoda"
	if rank(prize) >= 3 then
		local brilho: BasePart? = modelo:FindFirstChildWhichIsA("BasePart", true)
		Ui.new("PointLight", { Color = Color3.fromRGB(255, 214, 140), Range = 18, Brightness = 2.2, Shadows = false, Parent = brilho })
	end
	modelo:ScaleTo(0.02)
	modelo:PivotTo(m.eixo)
	modelo.Parent = Workspace
	premio = { peca = modelo, tam = escala, base = CFrame.identity }
end
Roleta._fazPremio = fazPremio

-- põe o prêmio no instante t do giro; depois de chegar ele fica rodando devagar na frente da câmera
function Roleta._movePremio(m: Rodas.Mundo, t: number, agora: number)
	local p = premio
	if not p then
		return
	end
	local cf, k = Rodas.premioEm(m.roda, t, Rodas.pescocoLocal(m, t, agora))
	if not cf then
		return
	end
	local u = math.max(0, t - Rodas.sai(m.roda) - 0.7)
	local pousa = math.min(1, u * 2)
	local peca = p.peca :: Model
	peca:ScaleTo(math.max(0.02, p.tam * k))
	peca:PivotTo(m.pe * cf * CFrame.new(0, 0.22 * math.sin(u * 2.4) * pousa, 0) * CFrame.Angles(0, u * 0.9, math.rad(5) * math.sin(u * 1.7) * pousa))
end

-- cada roda comemora do seu jeito: pena e palha na Galinha, fita de cetim subindo em volta no Boi
local function festa(m: Rodas.Mundo, prize: Regra.Prize)
	local n = rank(prize)
	local em = (m.pe * CFrame.new(0, 6.3, -9.6)).Position
	if m.id == "boi" then
		for i = 1, 3 + n do
			local fita = Instance.new("Part")
			fita.Size = Vector3.new(0.1, 0.1, 0.1)
			fita.Transparency = 1
			fita.Anchored = true
			fita.CanCollide, fita.CanQuery, fita.CanTouch = false, false, false
			local a0: Attachment = Ui.new("Attachment", { Position = Vector3.new(0, 0.26, 0), Parent = fita })
			local a1: Attachment = Ui.new("Attachment", { Position = Vector3.new(0, -0.26, 0), Parent = fita })
			local cor = FITAS[(i - 1) % #FITAS + 1]
			Ui.new("Trail", { Attachment0 = a0, Attachment1 = a1, Color = ColorSequence.new(cor, cor:Lerp(CREME, 0.3)), Lifetime = 0.7, MinLength = 0.05, LightInfluence = 0.5, FaceCamera = false, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) }), WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.25) }), Parent = fita })
			local fase = i * math.pi * 2 / (3 + n)
			local t0 = os.clock()
			fita.CFrame = CFrame.new(em)
			fita.Parent = Workspace
			task.spawn(function()
				while os.clock() - t0 < 2.1 do
					local u = (os.clock() - t0) / 2.1
					local a = fase + u * 9
					local raio = 1.2 + 2.6 * math.sin(math.min(1, u * 1.4) * math.pi * 0.5)
					fita.CFrame = m.pe * CFrame.new(math.cos(a) * raio, 1.6 + u * 10.5, -9.6 + math.sin(a) * raio) * CFrame.Angles(math.sin(a * 2) * 0.8, 0, 0.5)
					RunService.Heartbeat:Wait()
				end
				task.wait(0.8)
				fita:Destroy()
			end)
		end
	else
		Fx.shapes(em, "pena", Color3.fromRGB(247, 241, 228), 9 + n * 5, Color3.fromRGB(58, 54, 64))
		Fx.shapes(em, "semente", Color3.fromRGB(240, 202, 114), 8 + n * 4, Color3.fromRGB(216, 169, 76))
	end
	if prize.kind == "coins" then
		for i = 1, 6 do
			task.delay(i * 0.07, function()
				Audio.play("moeda" .. i, { volume = 0.6 })
			end)
		end
	end
	Audio.play(if n == 1 and prize.kind ~= "coins" and m.id == "tacho" and prize.kind == "ficha" and prize.n == 1 then "rd_poxa" else "rd_premio", { volume = 0.9, pitch = 0.94 + n * 0.05 })
	if n >= 3 then
		Audio.play("torcida", { volume = 0.8 })
		Shake.add(0.35)
	end
end

local function textoOnde(prize: Regra.Prize): string
	if prize.kind ~= "egg" then
		return "Já é seu."
	end
	return ONDE[onde] or "Procurando um lugar no ninho…"
end

local function abreBilhete(prize: Regra.Prize)
	bilheteIcone:ClearAllChildren()
	icone(bilheteIcone, prize, 14)
	bilheteNome.Text = Ui.upper(prize.text)
	bilheteOnde.Text = textoOnde(prize)
	bilhete.Rotation = -7
	Ui.tween(bilhete, ENTRA, { Position = UDim2.new(0.5, -60, 1, -26), Rotation = -1.5 })
	levar.root.Visible = true
	Ui.pop(levar.root, 1.15)
end
Roleta._abreBilhete = abreBilhete

------------------------------------------------------------------ abrir, girar, guardar, fechar
local escondidos: { Instance } = {}
local procura = 0
-- quem está parado na frente da roda (a própria pessoa, quase sempre) some só na tela de quem assiste
local function limpaVista(m: Rodas.Mundo?)
	for _, d in escondidos do
		(d :: any).LocalTransparencyModifier = 0
	end
	table.clear(escondidos)
	if not m then
		return
	end
	local gente: { Instance } = {}
	for _, pl in Players:GetPlayers() do
		if pl.Character then
			table.insert(gente, pl.Character)
		end
	end
	local bichos = Workspace:FindFirstChild("Companheiros")
	for _, b in if bichos then bichos:GetChildren() else {} do
		table.insert(gente, b)
	end
	for _, char in gente do
		if char:IsA("Model") then
			local p = m.pe:PointToObjectSpace(char:GetPivot().Position)
			if math.abs(p.X) < 13 and p.Z > -26 and p.Z < 3 then
				for _, d in char:GetDescendants() do
					if d:IsA("BasePart") or d:IsA("Decal") then
						table.insert(escondidos, d)
					end
				end
			end
		end
	end
end

function Roleta._noite(w: number)
	Ceu.cena = nil
	if w <= 0 then
		return
	end
	local t = Ceu.now()
	local real, mix = Ceu.hour(t), Ceu.mix(t)
	Ceu.cena = { hora = (real + ((21 - real + 12) % 24 - 12) * w) % 24, mix = mix }
end

local function quadro()
	local m = aberta
	local cam = Workspace.CurrentCamera
	if not m or not cam then
		return
	end
	local agora = os.clock()
	if agora > procura then
		procura = agora + 0.5
		limpaVista(m)
	end
	for _, d in escondidos do
		(d :: any).LocalTransparencyModifier = 1
	end
	local g = m.gira
	local cf: CFrame, fov: number
	if girando and g and g.meu then
		local t = agora - g.t0
		cf, fov = Rodas.camera(m.roda, t, agora)
		-- épico e lendário: assim que a roda para, a luz do dia vai embora e só o prêmio fica aceso
		if rank(m.roda.fatias[g.slice].prize) >= 3 then
			Roleta._noite(math.clamp((t - Rodas.para(m.roda) - 0.1) / 0.5, 0, 1))
		end
		Roleta._movePremio(m, t, agora)
	else
		cf, fov = Rodas.escolhe(agora)
	end
	-- na chegada (e na volta do prêmio) a câmera viaja em vez de pular
	local quer = m.pe * cf
	local dif = (cam.CFrame.Position - quer.Position).Magnitude
	if (girando and mostrou) or not girando then
		local k = if dif > 60 then 1 else 0.16
		cam.CFrame = cam.CFrame:Lerp(quer, k)
		cam.FieldOfView += (fov - cam.FieldOfView) * k
	else
		cam.CFrame = quer
		cam.FieldOfView = fov
	end
	cam.Focus = cam.CFrame * CFrame.new(0, 0, -20)
end

-- liga e desliga o quadro da cena (separado para o teste poder tocar a cena sem tela)
function Roleta._liga(on: boolean)
	if on then
		RunService:BindToRenderStep("Roleta", Enum.RenderPriority.Camera.Value, quadro)
	else
		RunService:UnbindFromRenderStep("Roleta")
	end
end
Roleta._quadro = quadro

function Roleta.aberta(): boolean
	return aberta ~= nil
end

function Roleta.abre(id: string)
	local m = mundos[id]
	local cam = Workspace.CurrentCamera
	if not m or aberta or Palco.ocupado() or not cam then
		return
	end
	aberta = m
	girando, esperando, mostrou = false, false, false
	avisoAte = 0
	Palco.entra("roleta", { "Roleta" })
	screen.setEnabled(true)
	lente = cam.FieldOfView
	cam.CameraType = Enum.CameraType.Scriptable
	table.insert(vigia, cam:GetPropertyChangedSignal("CameraType"):Connect(function()
		if aberta and cam.CameraType ~= Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Scriptable
		end
	end))
	local me = Players.LocalPlayer
	if me then
		table.insert(vigia, me.CharacterRemoving:Connect(function()
			Roleta.fecha(true)
		end))
	end
	Roleta._liga(true)
	atualiza()
	painel(true)
	Audio.play("rd_solta", { volume = 0.5 })
end

function Roleta.pede()
	local m, v = aberta, State.profile
	if not m or not v or girando or esperando or m.gira then
		return
	end
	local _, falta, pode = modo(m)
	if v.rebirths < m.roda.renasc then
		return avisa("Renasça uma vez e o Boi te atende.")
	elseif not pode then
		local n = m.roda.cost - v.fichas
		return avisa(if n == 1 then "Falta 1 ficha. Missão cumprida dá ficha!" else `Faltam {n} fichas. Missão cumprida dá ficha!`)
	end
	esperando = true
	onde = ""
	visuais[m.id].botao.setEnabled(false)
	local pago = falta > 0
	Net.event("Fair"):FireServer("roda", if pago then m.id else m.id .. ":gratis")
	task.delay(5, function() -- a internet caiu no meio: solta o botão
		if esperando then
			esperando = false
			visuais[m.id].botao.setEnabled(true)
			atualiza()
		end
	end)
end

local function gira(m: Rodas.Mundo, slice: number, meu: boolean)
	m.gira = { de = m.giro % 360, ate = Rodas.alvo(m.roda, m.giro % 360, slice, rng:NextNumber(-1, 1)), t0 = os.clock(), slice = slice, meu = meu }
end

local function revela(m: Rodas.Mundo, prize: Regra.Prize)
	mostrou = true
	festa(m, prize)
	local dono = m.gira
	task.delay(0.75, function()
		if aberta == m and girando and m.gira == dono then
			abreBilhete(prize)
		end
	end)
end

function Roleta.guarda()
	if not girando or not mostrou then
		return
	end
	Audio.play("larga", { volume = 0.7 })
	levar.root.Visible = false
	Ui.tween(bilhete, SAI, { Position = UDim2.new(0.5, -60, 1, 220), Rotation = 8 })
	tiraPremio()
	local m = aberta
	if m then
		m.gira = nil
		visuais[m.id].botao.setEnabled(true)
	end
	girando, mostrou = false, false
	atualiza()
	painel(true)
end

function Roleta.fecha(aForca: boolean?)
	local m = aberta
	if not m or ((girando or esperando) and not aForca) then
		return
	end
	aberta = nil
	Roleta._liga(false)
	for _, c in vigia do
		c:Disconnect()
	end
	table.clear(vigia)
	limpaVista(nil)
	tiraPremio()
	if m.gira and m.gira.meu then
		m.gira = nil
	end
	girando, esperando, mostrou = false, false, false
	visuais[m.id].botao.setEnabled(true)
	levar.root.Visible = false
	bilhete.Position = UDim2.new(0.5, -60, 1, 220)
	screen.setEnabled(false)
	for _, vis in visuais do
		vis.fundo.Position = UDim2.new(1, 380, 0.5, 0)
	end
	local cam = Workspace.CurrentCamera
	if cam then
		cam.FieldOfView = lente
		cam.CameraType = Enum.CameraType.Custom
	end
	Palco.sai("roleta")
end

-- só para foto: a tela parada, aberta ou com o bilhete, sem animação
function Roleta._foto(id: string, prize: Regra.Prize?, girou: boolean?)
	screen.setEnabled(true)
	for k, vis in visuais do
		vis.fundo.Visible = k == id and not girou
		vis.fundo.Position = UDim2.new(1, vis.x - 40, 0.5, 0)
		vis.conta.Text = "De graça outra vez em 3 h 41 min"
		vis.botao.setText(`GIRAR POR {Regra.Rodas[k].cost} FICHAS`)
	end
	pilula.Visible, sair.root.Visible = not girou, not girou
	bilhete.Visible, levar.root.Visible = prize ~= nil, prize ~= nil
	if prize then
		onde = "ninho"
		abreBilhete(prize)
		bilhete.Position, bilhete.Rotation = UDim2.new(0.5, -60, 1, -26), -1.5
	end
end

------------------------------------------------------------------ respostas do servidor
function Roleta.resposta(kind: string, d: { [string]: any }): boolean
	if kind == "roda" then
		local m = aberta
		if d.ok ~= true then
			esperando = false
			if m then
				visuais[m.id].botao.setEnabled(true)
				avisa(tostring(d.why or "Agora não dá."))
			else
				Hud.toast(tostring(d.why or "Agora não dá."), C.Tomato)
			end
			return true
		end
		local alvo = mundos[tostring(d.id)]
		if not alvo or typeof(d.slice) ~= "number" or not alvo.roda.fatias[d.slice] then
			return true
		end
		esperando = false
		if m ~= alvo then
			-- fechou antes de a resposta chegar: a roda gira do mesmo jeito e o prêmio chega sozinho
			gira(alvo, d.slice, false)
			return true
		end
		girando, mostrou = true, false
		gira(alvo, d.slice, true)
		fazPremio(alvo, alvo.roda.fatias[d.slice].prize)
		painel(false)
		Audio.play(if d.gratis then "rd_treme" else "ficha", { volume = 0.9 })
		if not d.gratis then
			Audio.play("rd_treme", { volume = 0.8 })
		end
		return true
	elseif kind == "entrega" and girando then
		onde = tostring(d.onde)
		if onde == "mochila" then
			Hud.badge("bag", true)
		end
		if d.kind == "egg" then
			bilheteOnde.Text = ONDE[onde] or bilheteOnde.Text
		end
		return true
	end
	return false
end

------------------------------------------------------------------ a cada quadro
local soltou: { [string]: boolean } = {}
function Roleta.step(agora: number)
	for id, m in mundos do
		local g = m.gira
		local t = if g then agora - g.t0 else nil
		local passou = Rodas.move(m, t, agora)
		if g and t then
			if t >= Rodas.PUXA and not soltou[id] then
				soltou[id] = true
				if g.meu then
					Audio.play("rd_solta", { volume = 0.9 })
				else
					Audio.at("rd_solta", m.face.Position, { volume = 0.7 }, 80)
				end
			end
			if passou and t > Rodas.PUXA then
				-- o estalo engrossa conforme a roda perde força
				local x = math.clamp((t - Rodas.PUXA) / (Rodas.para(m.roda) - Rodas.PUXA), 0, 1)
				local opt: Audio.PlayOptions = { volume = 0.45 + 0.45 * x, pitch = 1.25 - 0.45 * x }
				if g.meu then
					Audio.play("rd_dente", opt)
				else
					Audio.at("rd_dente", m.face.Position, opt, 60)
				end
			end
			if g.meu and girando and not mostrou and t >= Rodas.sai(m.roda) + 0.35 then
				revela(m, m.roda.fatias[g.slice].prize)
			end
			if not g.meu and t > m.roda.tempo + 1.5 then
				m.gira = nil
				soltou[id] = nil
			end
		else
			soltou[id] = nil
		end
	end
end

function Roleta.init()
	constroi()
	State.ProfileChanged:connect(atualiza)
	Fx.on("roda", function(d)
		local me = Players.LocalPlayer
		local m = mundos[tostring(d.id)]
		if m and typeof(d.slice) == "number" and m.roda.fatias[d.slice] and (not me or d.userId ~= me.UserId) and not (m.gira and m.gira.meu) then
			gira(m, d.slice, false)
		end
	end)
end

function Roleta.monta(root: Instance)
	for id in Regra.Rodas do
		local m = Rodas.monta(root, id)
		if m then
			mundos[id] = m
		end
	end
end

function Roleta.start()
	local root = Workspace:WaitForChild("Quermesse", 90)
	if not root or not root:IsA("Model") then
		return
	end
	Roleta.monta(root)
	local centro = root:GetPivot().Position
	local cada = 0
	RunService.PreRender:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if aberta or (cam and (cam.CFrame.Position - centro).Magnitude < 170) then
			Roleta.step(os.clock())
		end
		cada += dt
		if cada > 0.5 then
			cada = 0
			atualiza()
		end
	end)
end

return Roleta

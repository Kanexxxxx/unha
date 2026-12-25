--!strict
-- A cena da obra. Você pagou a reforma: a venda fecha, a câmera vai até o seu ninho e as peças novas chegam,
-- cada uma do seu jeito (mastro crava, passeio sobe do chão, luz acende de noite, balão enche, ovo de ouro
-- desce girando). No fim, a tabuleta com o nome da obra e a vaga que você ganhou. Uns cinco segundos.
-- Quem não é dono só vê o ninho mudar. Se algo já estiver acontecendo na tela, a cena não entra: o ninho muda e pronto.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Arte = require(ReplicatedStorage.Shared.Arte)
local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Palco = require(script.Parent.Parent.Lib.Palco)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Fx = require(script.Parent.Fx)
local Shake = require(script.Parent.Parent.Lib.Shake)
local State = require(script.Parent.State)

local C = Config.Colors

local Reforma = {}

-- jeito de chegar: de onde vem, quanto tempo leva, o som da batida e a poeira
type Jeito = { modo: "crava" | "sobe" | "enche" | "desce" | "acende", tempo: number, som: string, tom: number, po: number }
local JEITO: { [string]: Jeito } = {
	Mastro = { modo = "crava", tempo = 0.42, som = "bate_madeira", tom = 0.8, po = 7 },
	Banco = { modo = "crava", tempo = 0.5, som = "bate_pedra", tom = 0.9, po = 9 },
	Vaso = { modo = "crava", tempo = 0.46, som = "bate_vidro", tom = 0.7, po = 8 },
	Coluna = { modo = "sobe", tempo = 1.3, som = "bate_pedra", tom = 0.6, po = 14 },
	Passeio = { modo = "sobe", tempo = 1.2, som = "bate_pedra", tom = 0.75, po = 0 },
	Balao = { modo = "enche", tempo = 0.9, som = "pipavento", tom = 1, po = 0 },
	Coroa = { modo = "desce", tempo = 2.3, som = "sinos_casamento", tom = 1, po = 0 },
}
local MIUDO: Jeito = { modo = "acende", tempo = 0.24, som = "", tom = 1, po = 0 }

type Peca = { p: BasePart, alvo: CFrame, transp: number, tam: Vector3, em: number, j: Jeito, chegou: boolean, solta: boolean }
type Cena = {
	t0: number, dur: number, pecas: { Peca }, frame: CFrame, nivel: number, lente: number, de: CFrame, corta: boolean,
	placa: boolean, ultimoTic: number, decalques: { [Decal]: number }, luzes: { [Light]: number },
}
local cena: Cena? = nil
local vigia: { RBXScriptConnection } = {}
local screen: Ui.Screen
local placa: ImageLabel
local titulo: TextLabel
local linha: TextLabel
local cortina: Frame

local OLHO, MIRA = Vector3.new(-19, 21, -47), Vector3.new(0, 6.5, -2)
local VOA = 0.9 -- a câmera chega e só então a obra começa

local function suave(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function monta(pasta: Instance, frame: CFrame): ({ Peca }, number)
	local pecas: { Peca } = {}
	local grandes, miudas = 0, 0
	for _, d in pasta:GetDescendants() do
		if d:IsA("BasePart") then
			if JEITO[d.Name] then
				grandes += 1
			elseif d.Transparency < 1 then
				miudas += 1
			end
		end
	end
	local passo = if grandes > 1 then math.min(0.3, 1.9 / (grandes - 1)) else 0
	local fim = 0
	local k = 0
	for _, d in pasta:GetDescendants() do
		if d:IsA("BasePart") then
			local j = JEITO[d.Name]
			local em
			if j then
				em = VOA + k * passo
				k += 1
			elseif d.Transparency >= 1 then
				continue -- parede invisível: não entra na cena
			else
				-- bandeirinha e luz correm em volta do ninho, na ordem do varal
				local l = frame:PointToObjectSpace(d.Position)
				local volta = (math.atan2(l.X, -l.Z) / (2 * math.pi)) % 1
				em = VOA + (if grandes > 0 then grandes * passo * 0.55 + 0.35 else 0) + volta * 1.7
			end
			local jj = j or MIUDO
			fim = math.max(fim, em + jj.tempo)
			table.insert(pecas, { p = d, alvo = d.CFrame, transp = d.Transparency, tam = d.Size, em = em, j = jj, chegou = false, solta = d:GetAttribute("Bob") ~= nil })
		end
	end
	return pecas, fim
end

local function esconde(c: Cena, pasta: Instance)
	for _, q in c.pecas do
		q.p.Transparency = 1
	end
	for _, d in pasta:GetDescendants() do
		if d:IsA("Decal") then -- pintura do chão e textura
			c.decalques[d] = d.Transparency
			d.Transparency = 1
		elseif d:IsA("Light") then
			c.luzes[d] = d.Brightness
			d.Brightness = 0
		end
	end
end

local function noLugar(q: Peca)
	if q.p.Parent then
		if not q.solta then
			q.p.CFrame = q.alvo
		end
		q.p.Size = q.tam
		q.p.Transparency = q.transp
	end
end

local function acaba()
	local c = cena
	if not c then
		return
	end
	cena = nil
	for _, v in vigia do
		v:Disconnect()
	end
	table.clear(vigia)
	for _, q in c.pecas do
		noLugar(q)
	end
	for d, t in c.decalques do
		d.Transparency = t
	end
	for l, b in c.luzes do
		l.Brightness = b
	end
	Ceu.cena = nil
	screen.setEnabled(false)
	local cam = Workspace.CurrentCamera
	if cam then
		cam.FieldOfView = c.lente
		cam.CameraType = Enum.CameraType.Custom
	end
	Palco.sai("reforma")
end
Reforma.acaba = acaba

local function mostraPlaca(c: Cena)
	c.placa = true
	titulo.Text = Ui.upper(Config.NestNames[c.nivel] or "NINHO NOVO")
	local v = State.profile
	linha.Text = if v then `+1 vaga: agora cabem {v.slotCount} no ninho` else "+1 vaga"
	placa.Visible = true
	placa.Rotation = -9
	placa.Position = UDim2.new(0.5, 0, 0, -120)
	Ui.tween(placa, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0, 82), Rotation = -1.5 })
	Audio.play(if c.nivel >= 6 then "reforma_fim" else "topo", { volume = 0.9 })
	Shake.add(0.12)
end

local function passo(agora: number)
	local c = cena
	if not c then
		return
	end
	local t = agora - c.t0
	local cam = Workspace.CurrentCamera
	if cam then
		-- chega, dá uma volta lenta e no fim se aproxima da novidade
		local g = suave(t / VOA)
		local gira = math.rad(-8 + 16 * math.clamp((t - VOA * 0.5) / (c.dur - VOA * 0.5), 0, 1))
		local perto = 1 - 0.1 * suave((t - c.dur + 2.2) / 2.2)
		local alvo = c.frame:PointToWorldSpace(MIRA)
		local de = c.frame * (MIRA + CFrame.Angles(0, gira, 0):VectorToWorldSpace((OLHO - MIRA) * perto))
		local cf = CFrame.lookAt(de, alvo)
		if c.corta then
			cam.CFrame = if t < 0.25 then c.de else cf
			cortina.BackgroundTransparency = if t < 0.25 then 1 - t / 0.25 else math.min(1, (t - 0.25) / 0.45)
		else
			cam.CFrame = c.de:Lerp(cf, g)
		end
		cam.FieldOfView = c.lente + (50 - c.lente) * g
	end
	if c.nivel == 5 then
		-- luz de festa se vê de noite: escurece, acende, e o dia volta
		local w = suave((t - 0.2) / 0.9) * (1 - suave((t - c.dur + 0.8) / 0.8))
		Ceu.cena = nil
		if w > 0.01 then
			local s = Ceu.now()
			local real, mix = Ceu.hour(s), Ceu.mix(s)
			Ceu.cena = { hora = (real + ((20 - real + 12) % 24 - 12) * w) % 24, mix = mix }
		end
	end
	for _, q in c.pecas do
		if q.chegou or t < q.em then
			continue
		end
		local a = math.clamp((t - q.em) / q.j.tempo, 0, 1)
		local m = q.j.modo
		q.p.Transparency = q.transp
		if a >= 1 then
			q.chegou = true
			noLugar(q)
			if q.j.po > 0 then
				Fx.puff(q.alvo.Position - Vector3.new(0, q.tam.Y / 2, 0), q.j.po)
			end
			if m == "crava" then
				Audio.at(q.j.som, q.alvo.Position, { volume = 0.9, pitch = q.j.tom, vary = 0.1 }, 220)
				Shake.add(0.1)
			end
		elseif q.solta then
			q.p.Size = q.tam * (0.1 + 0.9 * suave(a)) -- balão enche no lugar
		elseif m == "crava" then
			-- cai pesado, e na batida passa um tiquinho do chão
			q.p.CFrame = q.alvo * CFrame.Angles(0, (1 - a) * 1.4, 0) + Vector3.new(0, 24 * (1 - a * a), 0)
		elseif m == "sobe" then
			local e = 1 - (1 - a) ^ 3
			local treme = (1 - a) * 0.05
			q.p.CFrame = (q.alvo + Vector3.new(0, -(q.tam.Magnitude * 0.5) * (1 - e) * (if q.p.Name == "Passeio" then 0.04 else 1), 0)) * CFrame.new(math.sin(t * 47) * treme, 0, math.cos(t * 41) * treme)
		elseif m == "desce" then
			local e = suave(a)
			q.p.CFrame = q.alvo * CFrame.Angles(0, (1 - e) * 9, 0) + Vector3.new(0, 16 * (1 - e), 0)
		elseif m == "acende" then
			q.p.Size = q.tam * (0.25 + 0.75 * a)
		end
		if m == "acende" and agora - c.ultimoTic > 0.13 then
			c.ultimoTic = agora
			Audio.play(if c.nivel == 5 then "ov_lampada" else "vira_papel", { volume = 0.32, pitch = 0.95 + 0.3 * math.clamp((t - VOA) / 2, 0, 1), vary = 0.05 })
		end
	end
	-- pintura e luz entram com a peça maior
	local w = suave((t - VOA - 0.35) / 1.1)
	for d, tr in c.decalques do
		d.Transparency = 1 - (1 - tr) * w
	end
	for l, b in c.luzes do
		l.Brightness = b * w
	end
	if not c.placa and t > c.dur - 2.1 then
		mostraPlaca(c)
	end
	if t >= c.dur then
		acaba()
	end
end
Reforma._passo = passo

function Reforma.viva(): boolean
	return cena ~= nil
end

function Reforma.comeca(ninho: Model, nivel: number, frame: CFrame): boolean
	local pasta = ninho:FindFirstChild("R" .. nivel)
	local cam = Workspace.CurrentCamera
	if cena or not pasta or not cam or Palco.ocupado() then
		return false
	end
	local pecas, fim = monta(pasta, frame)
	if #pecas == 0 then
		return false
	end
	local c: Cena = {
		t0 = os.clock(), dur = fim + 2.4, pecas = pecas, frame = frame, nivel = nivel, lente = cam.FieldOfView, de = cam.CFrame,
		corta = (cam.CFrame.Position - frame.Position).Magnitude > 160, -- longe demais para voar: corta
		placa = false, ultimoTic = 0, decalques = {}, luzes = {},
	}
	cena = c
	esconde(c, pasta)
	Palco.entra("reforma", { "Reforma", "Efeitos" })
	placa.Visible = false
	cortina.BackgroundTransparency = 1
	screen.setEnabled(true)
	cam.CameraType = Enum.CameraType.Scriptable
	table.insert(vigia, cam:GetPropertyChangedSignal("CameraType"):Connect(function()
		if cena and cam.CameraType ~= Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Scriptable
		end
	end))
	local me = Players.LocalPlayer
	if me then
		table.insert(vigia, me.CharacterRemoving:Connect(acaba))
	end
	Audio.play("fi_corre", { volume = 0.35 })
	if RunService:IsClient() then
		table.insert(vigia, RunService.RenderStepped:Connect(function()
			local ok, err = pcall(passo, os.clock())
			if not ok then
				warn("[Reforma]", err)
				acaba()
			end
		end))
	end
	return true
end

function Reforma.init()
	screen = Ui.screen("Reforma", 57, true)
	cortina = Ui.new("Frame", { Name = "Cortina", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(24, 14, 10), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1, Parent = screen.root })
	placa = Ui.new("ImageLabel", { Name = "Tabuleta", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 82), Size = UDim2.fromOffset(500, 116), BackgroundTransparency = 1, Image = (Arte :: any).vd_obra, Visible = false, ZIndex = 5, Parent = screen.root })
	titulo = Ui.label(placa, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.16), Size = UDim2.fromScale(0.62, 0.42), Text = "", Font = Ui.Display, TextSize = 36, TextColor3 = C.White, ZIndex = 6 })
	Ui.fit(titulo, 36, 16)
	linha = Ui.label(placa, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.57), Size = UDim2.fromScale(0.62, 0.24), Text = "", Font = Ui.BodyBold, TextSize = 18, TextColor3 = Color3.fromRGB(255, 219, 110), ZIndex = 6 })
	Ui.fit(linha, 18, 11)
	screen.setEnabled(false)
	Fx.also("bought", function(d)
		if d.kind ~= "ninho" then
			return
		end
		task.spawn(function()
			local ninho = State.myNest()
			local nivel = tonumber(d.nivel) or 0
			if not ninho or nivel < 2 then
				return
			end
			local pasta = ninho:WaitForChild("R" .. nivel, 3)
			local eixo = ninho:GetAttribute("Eixo")
			if pasta and typeof(eixo) == "CFrame" then
				Ui.closeModal(true)
				Reforma.comeca(ninho, nivel, eixo)
			end
		end)
	end)
end

return Reforma

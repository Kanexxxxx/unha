--!strict
-- Fala de quem mora no mundo (moradores, a pedra, o bode). A frase sai sempre no MESMO lugar: uma faixa de papel de
-- cordel embaixo da tela, longe de botão, mapa e aviso. Em cima de quem fala fica só um baloninho de reticências,
-- para saber de quem é a voz.
--   1º toque  completa a frase        2º toque  passa adiante (ou fecha)
-- Texto comprido vira páginas. Se a pessoa se afasta, a conversa acaba sozinha.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Audio = require(script.Parent.Parent.Controllers.Audio)
local Cfg = require(ReplicatedStorage.Shared.Mexe)
local Palco = require(script.Parent.Palco)
local Signal = require(ReplicatedStorage.Shared.Signal)
local Ui = require(script.Parent.Ui)
local C = Ui.Colors

local Balao = {}
Balao.Mudou = Signal.new() -- (falando: boolean)

local PAPEL = Color3.fromRGB(253, 246, 226)
Balao.LARG, Balao.ALT = 430, 78
local LONGE = 26

export type Opcoes = { nome: string?, cor: Color3?, voz: string?, tom: number?, segundos: number?, alto: number?, item: string?, conta: string? }
type Conversa = { dono: BasePart, paginas: { string }, i: number, txt: TextLabel, mais: GuiObject, holder: Frame, sinal: BillboardGui?, fim: number, letras: number, op: Opcoes }

local tela: Ui.Screen? = nil
local agora: Conversa? = nil
local espera: { dono: BasePart, texto: string, op: Opcoes }? = nil

function Balao.falando(dono: Instance): boolean
	return agora ~= nil and agora.dono == dono
end
function Balao.aberto(): boolean
	return agora ~= nil
end

-- quebra em páginas de até duas ou três linhas, sempre no fim de uma frase ou de uma palavra
function Balao.paginas(texto: string, cabe: number): { string }
	local out: { string } = {}
	local atual = ""
	for pedaco in string.gmatch(texto, "%S+") do
		local junto = if atual == "" then pedaco else atual .. " " .. pedaco
		if (utf8.len(junto) or #junto) > cabe then
			table.insert(out, atual)
			atual = pedaco
		else
			atual = junto
			local n = utf8.len(atual) or #atual
			if n > cabe * 0.62 and string.find(pedaco, "[%.!%?…]$") then
				table.insert(out, atual)
				atual = ""
			end
		end
	end
	if atual ~= "" then
		table.insert(out, atual)
	end
	return out
end

local function fecha()
	local c = agora
	if not c then
		return
	end
	agora = nil
	c.holder:Destroy()
	if c.sinal then
		c.sinal:Destroy()
	end
	Balao.Mudou:fire(false)
	local e = espera
	espera = nil
	if e then
		task.defer(Balao.fala, e.dono, e.texto, e.op)
	end
end
function Balao.cala(dono: Instance)
	if agora and agora.dono == dono then
		espera = nil
		fecha()
	end
end

local function vira(c: Conversa)
	c.txt.Text = c.paginas[c.i]
	c.letras = utf8.len(c.paginas[c.i]) or #c.paginas[c.i]
	c.txt.MaxVisibleGraphemes = 0
	c.mais.Visible = false
	c.fim = math.huge
end

-- true = a frase já estava inteira e a conversa andou
function Balao.toca(): boolean
	local c = agora
	if not c then
		return false
	end
	if c.txt.MaxVisibleGraphemes >= 0 and c.txt.MaxVisibleGraphemes < c.letras then
		c.txt.MaxVisibleGraphemes = c.letras
		return false
	end
	Ui.sfx("sobe")
	if c.i < #c.paginas then
		c.i += 1
		vira(c)
	else
		fecha()
	end
	return true
end

-- o pedido em pé num retalho de chita, girando, com a contagem embaixo
local function amostra(corpo: Frame, achado: string, conta: string)
	local def = Cfg.Achados[achado]
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = def and moldes and moldes:FindFirstChild(def.molde or ("ach_" .. achado))
	if not def or not src or not src:IsA("BasePart") then
		return
	end
	local pano: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(56, 60), Rotation = 3, BackgroundColor3 = def.cor:Lerp(Color3.new(1, 1, 1), 0.62), ZIndex = 5, Parent = corpo })
	Ui.corner(pano, 7)
	Ui.stroke(pano, C.Ink, 2, 0)
	local m = Instance.new("Model")
	local p = src:Clone()
	p.Anchored = true
	p.Parent = m
	m.PrimaryPart = p
	Ui.viewport(pano, m, { Size = UDim2.new(1, 0, 1, -10), ZIndex = 6 }, true, 0.8)
	m:Destroy()
	local n = Ui.label(pano, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 3), Size = UDim2.fromOffset(50, 18), Text = conta, Font = Ui.Display, TextSize = 16, TextColor3 = Color3.new(1, 1, 1), ZIndex = 8 })
	Ui.textStroke(n, C.Ink, 2)
end

local function reticencias(dono: BasePart, alto: number): BillboardGui
	local gui = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local bb: BillboardGui = Ui.new("BillboardGui", { Name = "Balao", Adornee = dono, Size = UDim2.fromOffset(40, 30), StudsOffsetWorldSpace = Vector3.new(0, alto, 0), SizeOffset = Vector2.new(0, 0.5), LightInfluence = 0, MaxDistance = 60, Parent = gui or dono })
	local f: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(36, 20), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = PAPEL, ZIndex = 3, Parent = bb })
	Ui.corner(f, 10)
	Ui.stroke(f, C.Ink, 2, 0)
	for i = 1, 3 do
		local p: Frame = Ui.new("Frame", { Name = "P" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, (i - 2) * 9, 0.5, 0), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = C.Ink, ZIndex = 4, Parent = f })
		Ui.round(p)
	end
	return bb
end

local function longe(dono: BasePart): boolean
	local me = Players.LocalPlayer
	local char = me and me.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end
	return (root.Position - dono.Position).Magnitude > LONGE + dono.Size.Magnitude / 2
end

function Balao.fala(dono: BasePart, texto: string, o: Opcoes?)
	local op: Opcoes = o or {}
	if not tela then
		tela = Ui.screen("Fala", 14)
	end
	if longe(dono) then
		return
	end
	local c0 = agora
	if c0 then
		if c0.dono == dono then
			-- tocou em conversar de novo no meio da fala: não recomeça, espera a vez
			if c0.paginas[1] ~= texto then
				espera = { dono = dono, texto = texto, op = op }
			end
			return
		end
		espera = nil
		fecha()
	end
	texto = string.gsub(texto, " / ", "\n") -- verso de cordel quebra onde o poeta mandou
	local verso = string.find(texto, "\n") ~= nil
	local sobra = if op.item then 66 else 0
	local paginas = if verso then { texto } else Balao.paginas(texto, if op.item then 74 else 92)
	local linhas = select(2, string.gsub(texto, "\n", "")) + 1
	local alt = if verso then math.max(Balao.ALT, 30 + linhas * 18) else Balao.ALT
	local t = tela :: Ui.Screen
	local holder: Frame = Ui.new("Frame", { Name = "Conversa", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, -40, 1, -10), Size = UDim2.fromOffset(Balao.LARG, alt), BackgroundTransparency = 1, Parent = t.root })
	local corpo: Frame = Ui.new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = PAPEL, ZIndex = 3, Parent = holder })
	Ui.corner(corpo, 9)
	Ui.stroke(corpo, C.Ink, 2.5, 0)
	if op.nome then -- o nome numa etiqueta de feira presa na beirada
		local cor = op.cor or C.Tomato
		local et: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(14, -13), Size = UDim2.fromOffset(math.clamp((utf8.len(op.nome) or 8) * 9 + 24, 80, 220), 25), Rotation = -1.5, BackgroundColor3 = if Ui.luminance(cor) > 0.35 then Ui.darker(cor, 0.4) else cor, ZIndex = 6, Parent = holder })
		Ui.corner(et, 6)
		Ui.stroke(et, C.Ink, 2, 0)
		local nl = Ui.label(et, { Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(6, 0), Text = op.nome, Font = Ui.Display, TextSize = 17, TextColor3 = Color3.new(1, 1, 1), ZIndex = 7 })
		Ui.fit(nl, 17, 12)
	end
	local txt = Ui.label(corpo, { Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -40 - sobra, 1, -20), Text = "", Font = Ui.Body, TextSize = if verso then 16 else 18, TextColor3 = C.Ink, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 5 })
	local mais = Ui.label(corpo, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8 - sobra, 1, -5), Size = UDim2.fromOffset(18, 16), Text = "▼", Font = Ui.Display, TextSize = 14, TextColor3 = C.Tomato, ZIndex = 6, Visible = false })
	if op.item then
		amostra(corpo, op.item, op.conta or "")
	end
	local toque: TextButton = Ui.new("TextButton", { Name = "Toque", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 9, Parent = holder })
	toque.Activated:Connect(function()
		Balao.toca()
	end)
	local c: Conversa = { dono = dono, paginas = paginas, i = 1, txt = txt, mais = mais, holder = holder, sinal = reticencias(dono, op.alto or (dono.Size.Y / 2 + 1.6)), fim = math.huge, letras = 0, op = op }
	agora = c
	vira(c)
	Ui.pop(corpo, 0.9)
	Balao.Mudou:fire(true)
	task.spawn(function()
		local passo = 0
		while agora == c and holder.Parent do
			passo += 1
			if c.txt.MaxVisibleGraphemes < c.letras then
				c.txt.MaxVisibleGraphemes += 2
				local voz = op.voz
				if passo % 3 == 1 and voz then
					if string.sub(voz, -1) == "*" then -- garganta com várias sílabas
						voz = string.sub(voz, 1, -2) .. math.random(1, 4)
					end
					Audio.at(voz, dono.Position, { volume = 0.35, pitch = (op.tom or 1) * (0.92 + math.random() * 0.2) }, 50)
				end
			elseif c.fim == math.huge then -- acabou de completar: tempo de ler, depois anda sozinho
				c.fim = os.clock() + (op.segundos or math.clamp(1.6 + c.letras * 0.06, 2.4, 7))
				c.mais.Visible = true
			elseif os.clock() >= c.fim then
				if c.i < #c.paginas then
					c.i += 1
					vira(c)
				else
					break
				end
			end
			c.mais.Position = UDim2.new(1, -8 - sobra, 1, -5 + math.sin(os.clock() * 6) * 2)
			local s = c.sinal
			local bal = s and s:FindFirstChildOfClass("Frame")
			for i = 1, 3 do
				local p = bal and bal:FindFirstChild("P" .. i)
				if p and p:IsA("GuiObject") then
					p.Position = UDim2.new(0.5, (i - 2) * 9, 0.5, math.sin(os.clock() * 9 - i) * 3)
				end
			end
			if passo % 5 == 0 and (not dono:IsDescendantOf(Workspace) or longe(dono) or Palco.ocupado()) then
				espera = nil
				break
			end
			task.wait(0.045)
		end
		if agora == c then
			fecha()
		end
	end)
end

return Balao

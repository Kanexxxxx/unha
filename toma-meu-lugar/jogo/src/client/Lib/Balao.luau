--!strict
-- Balão de fala de quem mora no mundo (pedra, bode, moradores). Papel rasgado de cordel com rabicho,
-- letra que vai aparecendo e boca que "bate" junto. Um balão por dono; no máximo três na tela.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Ui = require(script.Parent.Ui)
local Audio = require(script.Parent.Parent.Controllers.Audio)
local C = Ui.Colors

local Balao = {}

local PAPEL = Color3.fromRGB(253, 246, 226)
local abertos: { [Instance]: { host: Instance, fim: number } } = {}

export type Opcoes = { nome: string?, cor: Color3?, voz: string?, tom: number?, segundos: number?, alto: number? }

function Balao.falando(dono: Instance): boolean
	local b = abertos[dono]
	return b ~= nil and b.fim > os.clock()
end

function Balao.cala(dono: Instance)
	local b = abertos[dono]
	if b then
		b.host:Destroy()
		abertos[dono] = nil
	end
end

function Balao.fala(dono: BasePart, texto: string, o: Opcoes?)
	local op: Opcoes = o or {}
	local cam = Workspace.CurrentCamera
	if cam and (cam.CFrame.Position - dono.Position).Magnitude > 70 then
		return
	end
	Balao.cala(dono)
	local n = 0
	for k, b in abertos do
		if b.fim < os.clock() or not k.Parent then
			b.host:Destroy()
			abertos[k] = nil
		else
			n += 1
		end
	end
	if n >= 3 then
		return
	end
	local letras = utf8.len(texto) or #texto
	local linhas = math.clamp(math.ceil(letras / 27), 1, 4)
	local larg = if linhas == 1 then math.clamp(letras * 7.4 + 24, 70, 210) else 210
	local alt = linhas * 17 + 14 + (if op.nome then 15 else 0)
	local segs = op.segundos or math.clamp(1.8 + letras * 0.055, 2.4, 6.5)
	local gui = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local bb: BillboardGui = Ui.new("BillboardGui", {
		Name = "Balao",
		Adornee = dono,
		Size = UDim2.fromOffset(larg + 12, alt + 18),
		StudsOffsetWorldSpace = Vector3.new(0, op.alto or (dono.Size.Y / 2 + 1.6), 0),
		SizeOffset = Vector2.new(0, 0.5), -- o rabicho aponta para quem fala
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 75,
		Parent = gui or dono,
	})
	local corpo: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(larg, alt), BackgroundColor3 = PAPEL, ZIndex = 3, Parent = bb })
	Ui.corner(corpo, 9)
	Ui.stroke(corpo, C.Ink, 2, 0)
	local rabo: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -13), Size = UDim2.fromOffset(13, 13), Rotation = 45, BackgroundColor3 = PAPEL, ZIndex = 2, Parent = bb })
	Ui.stroke(rabo, C.Ink, 2, 0)
	Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromOffset(15, 4), BackgroundColor3 = PAPEL, BorderSizePixel = 0, ZIndex = 4, Parent = corpo })
	local topo = 6
	if op.nome then
		local t = Ui.label(corpo, { Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 0, 15), Text = op.nome, Font = Ui.Display, TextSize = 14, TextColor3 = op.cor or C.Tomato, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 })
		Ui.fit(t, 14, 10)
		topo = 19
	end
	local txt = Ui.label(corpo, { Position = UDim2.fromOffset(10, topo), Size = UDim2.new(1, -20, 1, -topo - 6), Text = texto, Font = Ui.Body, TextSize = 14, TextColor3 = C.Ink, TextWrapped = true, TextXAlignment = if linhas == 1 and not op.nome then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 5 })
	txt.MaxVisibleGraphemes = 0
	abertos[dono] = { host = bb, fim = os.clock() + segs }
	Ui.pop(corpo)
	task.spawn(function()
		local passo = 0
		while bb.Parent and txt.MaxVisibleGraphemes < letras do
			txt.MaxVisibleGraphemes += 2
			passo += 1
			local voz = op.voz
			if passo % 3 == 1 and voz then
				Audio.at(voz, dono.Position, { volume = 0.35, pitch = (op.tom or 1) * (0.92 + math.random() * 0.2) }, 50)
			end
			task.wait(0.045)
		end
		task.wait(math.max(0.8, segs - letras * 0.023))
		local b = abertos[dono]
		if b and b.host == bb then
			abertos[dono] = nil
		end
		bb:Destroy()
	end)
end

return Balao

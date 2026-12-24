--!strict
-- O documento que cai quando um Treco nasce. Cada um tem o PRÓPRIO papel (shared/Documentos): a comanda engordurada
-- da Coxinha, a sola do Chinelo, a garrafa da Boiúna. O papel é pintado; hora, dono e renda são escritos na hora.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Documentos = require(ReplicatedStorage.Shared.Documentos)
local Ui = require(script.Parent.Ui)

local Documento = {}
export type Dados = { hora: string, dono: string, renda: string, rarity: string, first: boolean }
export type Papel = { frame: Frame, scale: UIScale, linhas: { TextLabel }, selo: Frame, seloScale: UIScale, extra: Frame?, extraScale: UIScale? }

local CARIMBO: { [string]: string } = { comum = "COMUM", raro = "RARO", epico = "ÉPICO", lendario = "LENDÁRIO", mitico = "MÍTICO" }
local ALINHA = { l = Enum.TextXAlignment.Left, c = Enum.TextXAlignment.Center, r = Enum.TextXAlignment.Right }
local fontes: { [string]: Font } = {}
local function fonte(nome: string): Font
	local f = fontes[nome]
	if not f then
		f = Font.new(`rbxasset://fonts/families/{nome}.json`, if nome == "Oswald" or nome == "Kalam" or nome == "Merriweather" or nome == "Inconsolata" then Enum.FontWeight.Bold else Enum.FontWeight.Regular)
		fontes[nome] = f
	end
	return f
end

function Documento.tem(id: string): boolean
	return Documentos[id] ~= nil
end

local function carimbo(parent: Instance, text: string, cor: Color3, w: number, h: number, x: number, y: number, rot: number, z: number): (Frame, UIScale)
	local s: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Rotation = rot, BackgroundTransparency = 1, ZIndex = z, Parent = parent })
	Ui.corner(s, 5)
	Ui.stroke(s, cor, 2.5, 0.08)
	local dentro: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1, ZIndex = z, Parent = s })
	Ui.corner(dentro, 3)
	Ui.stroke(dentro, cor, 1, 0.25)
	local t = Ui.label(s, { Position = UDim2.fromOffset(7, 3), Size = UDim2.new(1, -14, 1, -6), Text = text, Font = Ui.Display, TextSize = 22, TextColor3 = cor, TextTransparency = 0.05, ZIndex = z + 1 })
	Ui.fit(t, 24, 10)
	return s, Ui.scaleOf(s)
end

-- `lado` = largura da folha na tela (a altura acompanha 640 x 600)
function Documento.novo(parent: Instance, id: string, lado: number, d: Dados, z: number): Papel?
	local q = Documentos[id]
	if not q then
		return nil
	end
	local k = lado / 640
	local f: Frame = Ui.new("Frame", { Name = "Documento", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(lado, 600 * k), BackgroundTransparency = 1, ZIndex = z, Parent = parent })
	-- sombra: a mesma folha, preta, um pouco deslocada (acompanha qualquer recorte)
	Ui.new("ImageLabel", { Position = UDim2.fromOffset(5, 7), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = q.img, ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 0.62, ZIndex = z, Parent = f })
	Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = q.img, ZIndex = z + 1, Parent = f })
	local linhas: { TextLabel } = {}
	for _, par in { { q.hora, d.hora }, { q.dono, d.dono }, { q.renda, d.renda } } :: { { any } } do
		local v = par[1] :: Documentos.Vao
		local l = Ui.label(f, {
			Position = UDim2.fromOffset(v.x * k, v.y * k), Size = UDim2.fromOffset(v.w * k, v.h * k), Rotation = v.r,
			Text = par[2], RichText = false, FontFace = fonte(v.f), TextSize = v.t * k, TextColor3 = Color3.fromHex(v.c),
			TextXAlignment = (ALINHA :: any)[v.a], ZIndex = z + 2,
		})
		Ui.fit(l, math.max(9, v.t * k * 1.06), 8)
		table.insert(linhas, l)
	end
	local cor = Color3.fromHex(q.selo.c)
	local s, ss = carimbo(f, CARIMBO[d.rarity] or d.rarity, cor, 104, 34, q.selo.x * k, q.selo.y * k, q.selo.r, z + 3)
	local p: Papel = { frame = f, scale = Ui.scaleOf(f), linhas = linhas, selo = s, seloScale = ss }
	if d.first then
		local tinta = Config.Colors.TomatoDeep
		local e, es = carimbo(f, "PRIMEIRO DA FAMÍLIA", tinta, 128, 28, q.selo.x * k - 14, math.min((q.selo.y + 57) * k + 4, 612 * k), q.selo.r + 3, z + 5)
		e.BackgroundColor3 = Color3.fromRGB(255, 236, 200)
		e.BackgroundTransparency = 0
		p.extra, p.extraScale = e, es
	end
	return p
end

return Documento

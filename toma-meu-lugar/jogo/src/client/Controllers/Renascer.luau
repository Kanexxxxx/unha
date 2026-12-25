--!strict
-- RENASCER: a pessoa volta para dentro do ovo. O cartão mostra, com os números dela, o que vai embora, o que fica e o que
-- passa a render mais. Não existe toque sem querer: é preciso SEGURAR o ovo até a casca abrir. Soltou antes, a casca fecha.
-- A festa no mundo (o ovo gigante em volta da pessoa) mora em Fx.onRebirth, porque todo mundo em volta vê.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Arte = require(ReplicatedStorage.Shared.Arte)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Formula = require(ReplicatedStorage.Shared.Formula)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Parto = require(script.Parent.Parent.Lib.Parto)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)

local C = Config.Colors
local NOITE = Color3.fromRGB(44, 34, 74)
local PAPEL = Color3.fromRGB(38, 61, 120)

local Renascer = {}
Renascer.SEGURA = 1.9 -- segundos segurando até a casca abrir
Renascer.OVO = "luar"

type Linha = { valor: TextLabel, depois: TextLabel }
local panel: Ui.Panel
local palco: Frame
local ovo: Parto.Ovo? = nil
local dica: TextLabel
local aviso: TextLabel
local estrada: Frame
local onibus: ImageLabel
local viagem = 0 -- onde o ônibus está na estrada, 0 a 1
local destino = 0
local barraTexto: TextLabel
local perde: { [string]: Linha } = {}
local ganha: { [string]: Linha } = {}
local fica: TextLabel
local segurando = false
local pode = false
local k = 0 -- quanto da casca já cedeu, 0 a 1
local aberto = -1 -- segundos depois de abrir; -1 fechado
local racha = 0
local pulo = 0

-- "×1,5": vírgula, como se escreve aqui
function Renascer.vezes(n: number): string
	local s = string.format("%.2f", n):gsub("0+$", ""):gsub("%.$", "")
	return "×" .. (s:gsub("%.", ","))
end

-- o que muda, em texto, a partir do que o servidor mandou. Função pura: o teste confere com as fórmulas do servidor
function Renascer.conta(v: Types.ProfileView): { [string]: string }
	local r = v.rebirths
	local vagas = Formula.slotCount(r + 1, v.passes, v.nestLevel)
	local bichos = 0
	for _ in v.album do
		bichos += 1
	end
	local falta = v.rebirthCost - v.coins
	return {
		forca = Ui.fmt(math.floor(v.force)), pique = Ui.fmt(math.floor(v.pique)), moedas = Ui.fmt(math.floor(v.coins)),
		mforca = Renascer.vezes(Formula.forceMult(r, v.passes)), mforca2 = Renascer.vezes(Formula.forceMult(r + 1, v.passes)),
		mpique = Renascer.vezes(Formula.piqueMult(r, v.passes, 1)), mpique2 = Renascer.vezes(Formula.piqueMult(r + 1, v.passes, 1)),
		mmoedas = Renascer.vezes(Formula.coinMult(r, v.passes)), mmoedas2 = Renascer.vezes(Formula.coinMult(r + 1, v.passes)),
		vagas = tostring(v.slotCount), vagas2 = tostring(vagas),
		aviso = if r >= Config.Rebirth.MaxRebirths then "Você já renasceu tudo o que dava."
			elseif falta > 0 then `Faltam {Formula.short(falta)} moedas para o ovo aceitar você.`
			elseif falta < 0 then `O ovo custa {Formula.short(v.rebirthCost)}. As {Formula.short(-falta)} que sobram também vão embora: gaste antes!`
			else "Bem na conta!",
		fica = `FICA TUDO: os bichos do ninho, as {bichos} páginas do álbum, luvas, tênis, reformas, fichas e achados.`,
	}
end

local function render(v: Types.ProfileView)
	local t = Renascer.conta(v)
	for _, id in { "forca", "pique", "moedas" } do
		perde[id].valor.Text = t[id]
		perde[id].depois.Text = if id == "forca" then "1" else "0"
		ganha[id].valor.Text = t["m" .. id]
		ganha[id].depois.Text = t["m" .. id .. "2"]
	end
	ganha.vagas.valor.Text = t.vagas
	ganha.vagas.depois.Text = t.vagas2
	aviso.Text = t.aviso
	fica.Text = t.fica
	pode = v.coins >= v.rebirthCost and v.rebirths < Config.Rebirth.MaxRebirths
	aviso.TextColor3 = if pode then C.TomatoDeep else C.InkSoft
	local x = math.clamp(v.coins / math.max(1, v.rebirthCost), 0, 1)
	destino = x
	barraTexto.Text = `{Formula.short(math.min(v.coins, v.rebirthCost))} / {Formula.short(v.rebirthCost)}`
	dica.Text = if pode then "SEGURE O OVO" else "AINDA NÃO"
end

local function larga()
	segurando = false
end

local function aperta()
	if aberto >= 0 then
		return
	end
	if not pode then
		pulo = 1
		Audio.play("nao", { volume = 0.7 })
		return
	end
	segurando = true
end

-- os moldes chegam do servidor depois que a tela já existe: o ovo só é montado quando alguém abre o cartão
local function temOvo()
	if not ovo then
		ovo = Parto.ovo(palco, Renascer.OVO, "epico", Color3.fromRGB(255, 214, 120), 9)
	end
end

-- desenha o ovo no instante: `u` = quanto cedeu, `b` = segundos depois de abrir
function Renascer.pose(u: number, b: number, t: number)
	local o = ovo
	if not o then
		return
	end
	local treme = u * u
	local pula = math.max(0, math.sin(t * 2.1)) ^ 6 * (1 - u) * 0.05 + pulo * math.abs(math.sin(t * 22)) * 0.06
	o.passo({
		x = math.sin(t * 47) * 0.03 * treme, y = pula, rot = math.sin(t * 2.1) * 3 * (1 - u) + math.sin(t * 39) * 9 * treme, giro = 0,
		s = 1 + math.sin(t * 3) * 0.012 + u * 0.05, racha = if u > 0.72 then 3 elseif u > 0.4 then 2 elseif u > 0.12 then 1 else 0,
		luz = 0.62, brilho = u * 0.9, sombra = 1, chuta = 0, olho = if u > 0.45 and u < 0.7 then 1 else 0, olhoX = math.sin(t * 9),
	} :: any, b, 105, 236, 150)
end

-- o ônibus sai do ninho quando a tela abre e para onde as moedas alcançam; se o ovo abre, ele chega na lua e some
function Renascer.rodar(dt: number, t: number)
	viagem += (destino - viagem) * math.min(1, dt * 2.2)
	local anda = math.abs(destino - viagem) > 0.01 or k > 0
	local passa = if aberto >= 0 then aberto * 0.5 else 0
	onibus.Position = UDim2.new(0.085 + viagem * 0.83 + passa, 0, 0.9, -math.abs(math.sin(t * (if anda then 16 else 5))) * (if anda then 2.5 else 0.8))
	onibus.Rotation = math.sin(t * 13) * (if anda then 2.5 else 0.6) - passa * 30
	onibus.ImageTransparency = math.clamp(passa * 4 - 0.6, 0, 1)
end

local function passo(dt: number)
	if not Ui.isOpen(panel) then
		if k > 0 or aberto >= 0 then
			k, aberto, racha, segurando = 0, -1, 0, false
		end
		return
	end
	local t = os.clock()
	pulo = math.max(0, pulo - dt * 2.5)
	Renascer.rodar(dt, t)
	if aberto >= 0 then
		aberto += dt
	else
		k = math.clamp(k + (if segurando then dt / Renascer.SEGURA else -dt * 1.6), 0, 1)
		local r = if k > 0.72 then 3 elseif k > 0.4 then 2 elseif k > 0.12 then 1 else 0
		if r > racha then
			Audio.play("trinca" .. r, { volume = 0.9 })
		end
		racha = r
		dica.Text = if not pode then "AINDA NÃO" elseif k > 0.72 then "TÁ ABRINDO!" elseif k > 0.12 then "NÃO SOLTA…" else "SEGURE O OVO"
		if k >= 1 then
			aberto = 0
			segurando = false
			dica.Text = "CREC!"
			Audio.play("trinca3", { volume = 1, pitch = 0.8 })
			Audio.play("nasce_raro", { volume = 0.8, vary = 0 })
			task.delay(0.7, function()
				Net.event("Rebirth"):FireServer()
				Ui.closeModal(true)
			end)
		end
	end
	Renascer.pose(k, aberto, t)
end

local NOME: { [string]: string } = { forca = "Força", pique = "Pique", moedas = "Moedas", vagas = "Vagas" }
local ICONE: { [string]: string } = { forca = "luva", moedas = "moedas" }
local function icone(parent: Instance, id: string, y: number)
	if id == "pique" then
		Ui.bolt(parent, 22, { Position = UDim2.fromOffset(10, y + 2), ZIndex = 9 })
	elseif id == "vagas" then
		Ui.egg(parent, 20, C.Lilac, { Position = UDim2.fromOffset(12, y), ZIndex = 9 })
	else
		Ui.new("ImageLabel", { Position = UDim2.fromOffset(8, y), Size = UDim2.fromOffset(25, 25), BackgroundTransparency = 1, Image = Formas.icon(ICONE[id]), ScaleType = Enum.ScaleType.Fit, ZIndex = 9, Parent = parent })
	end
end

function Renascer.monta()
	panel = Ui.quadro("Renascer", Vector2.new(700, 336))
	local body = panel.body
	-- metade de noite, com a lua cheia atrás do ovo e o ninho de palha
	local fundo = Ui.sticker(body, { size = UDim2.fromScale(1, 1), color = PAPEL, radius = 14, shadow = 8, zindex = 5 })
	palco = Ui.new("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.new(0, 210, 1, -16), BackgroundColor3 = NOITE, ClipsDescendants = true, ZIndex = 6, Parent = fundo })
	Ui.corner(palco, 10)
	Ui.gradient(palco, Color3.fromRGB(86, 62, 134), NOITE, 90)
	Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(105, 128), Size = UDim2.fromOffset(212, 212), BackgroundTransparency = 1, Image = Formas.icon("lua_0"), ImageColor3 = Color3.fromRGB(140, 142, 214), ZIndex = 7, Parent = palco })
	for i = 1, 11 do
		local x, y, s = (i * 73) % 200, (i * 47) % 190, 5 + i % 3 * 4
		Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + 6, y + 12), Size = UDim2.fromOffset(s, s), BackgroundTransparency = 1, Image = Formas.get("brilho"), ImageColor3 = Color3.fromRGB(255, 240, 190), ZIndex = 7, Parent = palco })
	end
	for i = 0, 15 do -- palha do ninho, na frente do pé do ovo
		local a = -34 + i * 4.6
		local pa: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(38 + i * 9, 240 + (i * 5) % 9), Size = UDim2.fromOffset(58, 6), Rotation = a, BackgroundColor3 = if i % 3 == 0 then Color3.fromRGB(240, 200, 96) elseif i % 3 == 1 then Color3.fromRGB(214, 164, 62) else Color3.fromRGB(176, 124, 44), ZIndex = 13, Parent = palco })
		Ui.corner(pa, 3)
	end
	local faixa: Frame = Ui.new("Frame", { Position = UDim2.new(0, 0, 1, -58), Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = C.Tomato, BorderSizePixel = 0, ZIndex = 14, Parent = palco })
	dica = Ui.label(faixa, { Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(6, 0), Text = "SEGURE O OVO", Font = Ui.Display, TextSize = 28, TextColor3 = C.Cream, ZIndex = 15 })
	Ui.fit(dica, 28, 18)
	local toque: TextButton = Ui.new("TextButton", { Name = "Segura", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 20, Parent = palco })
	toque.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			aperta()
		end
	end)
	toque.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			larga()
		end
	end)
	toque.MouseLeave:Connect(larga)

	-- a passagem da Viação Lua de Queijo: um canhoto do que fica para trás, um do que se traz na volta
	Ui.new("ImageLabel", { Name = "Bilhete", Position = UDim2.fromOffset(224, 8), Size = UDim2.fromOffset(468, 320), BackgroundTransparency = 1, Image = Arte.rn_bilhete, ZIndex = 7, Parent = body })
	Ui.label(body, { Position = UDim2.fromOffset(238, 9), Size = UDim2.fromOffset(182, 34), Text = "VOLTAR PRO OVO", Font = Ui.Display, TextSize = 25, TextColor3 = C.Cream, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 })
	local function coluna(x: number, w: number, titulo: string, ids: { string }, onde: { [string]: Linha }, risca: boolean, corte: number)
		local h = 32 + #ids * 29
		local f: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(x, 54), Size = UDim2.fromOffset(w, 150), BackgroundTransparency = 1, ZIndex = 7, Parent = body })
		Ui.label(f, { Position = UDim2.fromOffset(18, 3), Size = UDim2.new(1, -30, 0, 26), Text = titulo, Font = Ui.Display, TextSize = 17, TextColor3 = C.Cream, ZIndex = 9 })
		local pula = (150 - h) / (#ids + 1)
		for i, id in ids do
			local y = 32 + pula * i + (i - 1) * 29
			icone(f, id, y)
			local meio = math.floor(w * corte)
			Ui.label(f, { Position = UDim2.fromOffset(37, y), Size = UDim2.fromOffset(52, 25), Text = NOME[id], Font = Ui.BodyBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 9 })
			local a = Ui.label(f, { Position = UDim2.fromOffset(93, y), Size = UDim2.fromOffset(meio - 93 - 12, 25), Text = "", Font = Ui.Display, TextSize = 19, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.InkSoft, ZIndex = 9 })
			Ui.fit(a, 19, 11)
			Ui.label(f, { Position = UDim2.fromOffset(meio - 12, y), Size = UDim2.fromOffset(24, 25), Text = "→", Font = Ui.BodyBold, TextSize = 18, ZIndex = 9 })
			local b = Ui.label(f, { Position = UDim2.fromOffset(meio + 13, y), Size = UDim2.fromOffset(w - meio - 17, 25), Text = "", Font = Ui.Display, TextSize = 23, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = if risca then C.TomatoDeep else C.GrassDeep, ZIndex = 9 })
			Ui.fit(b, 23, 12)
			onde[id] = { valor = a, depois = b }
		end
	end
	coluna(230, 230, "FICA PARA TRÁS", { "forca", "pique", "moedas" }, perde, true, 0.8)
	coluna(470, 214, "RENDE MAIS, PRA SEMPRE", { "forca", "pique", "moedas", "vagas" }, ganha, false, 0.67)
	fica = Ui.label(body, { Position = UDim2.fromOffset(236, 206), Size = UDim2.new(1, -252, 0, 34), Text = "", Font = Ui.BodyBold, TextSize = 14, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.GrassDeep, ZIndex = 8 })
	-- a estrada até a lua: o que já juntou é o quanto o ônibus-ovo andou
	estrada = Ui.new("Frame", { Name = "Estrada", Position = UDim2.fromOffset(328, 255), Size = UDim2.fromOffset(330, 22), BackgroundTransparency = 1, ZIndex = 8, Parent = body })
	onibus = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.085, 0.9), Size = UDim2.fromOffset(56, 41), BackgroundTransparency = 1, Image = Arte.rn_onibus, ZIndex = 10, Parent = estrada })
	barraTexto = Ui.label(body, { Position = UDim2.fromOffset(233, 253), Size = UDim2.fromOffset(82, 21), Text = "", Font = Ui.Display, TextSize = 16, TextColor3 = C.White, ZIndex = 9 })
	Ui.fit(barraTexto, 16, 10)
	aviso = Ui.label(body, { Position = UDim2.fromOffset(236, 286), Size = UDim2.new(1, -252, 0, 38), Text = "", Font = Ui.BodyBold, TextSize = 14, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 8 })
end

function Renascer.abre()
	local v = State.profile
	if v then
		render(v)
	end
	k, aberto, racha, segurando, viagem = 0, -1, 0, false, 0
	temOvo()
	Renascer.pose(0, -1, os.clock())
	Ui.openModal(panel)
end

function Renascer.init()
	Renascer.monta()
	Hud.menu.rebirth = Renascer.abre
	State.ProfileChanged:connect(function(v: Types.ProfileView)
		if Ui.isOpen(panel) and aberto < 0 then
			render(v)
		end
	end)
end

function Renascer.start()
	Ui.renderStep():Connect(passo)
end

return Renascer

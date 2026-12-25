--!strict
-- Onde estou, que horas são e o que o céu está aprontando. Tudo num cantinho só:
--   MAPINHA   redondo, em cima à direita. Você é a seta; pontinhos mostram ninho, gente, bacia e arco-íris
--   RELÓGIO   a plaquinha presa embaixo dele: hora do mundo e desenho do tempo
--   AVISO     quando começa um evento do céu, uma etiqueta desliza, conta o que aparece e se recolhe
--   LUGAR     ao entrar numa região, o nome passa embaixo do relógio e some
-- Tocar no mapinha abre o mapa grande com a hora, a previsão e a lista de eventos.
-- O mapa é um desenho só (Formas "mapa"); aqui a gente apenas move a janela por cima dele.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Marcos = require(ReplicatedStorage.Shared.Marcos)
local Gente = require(ReplicatedStorage.Shared.Moradores)
local Rotina = require(ReplicatedStorage.Shared.Rotina)
local Mexe = require(ReplicatedStorage.Shared.Mexe)
local Arte = require(ReplicatedStorage.Shared.Arte)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Recados = require(script.Parent.Parent.Lib.Recados)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Hud = require(script.Parent.Hud)
local State = require(script.Parent.State)
local Voo = require(script.Parent.Voo)

local C = Config.Colors

local Mapa = {}

local IMAGE = 1024 -- pixels do desenho
local WORLD = 2240 -- studs que ele cobre, com o centro do quintal no meio
local SIZE = 104
local VIEW = 560 -- studs que cabem no mapinha

-- mundo → 0..1 no desenho (x para a direita, z para baixo)
local function norm(p: Vector3): Vector2
	return Vector2.new(p.X / WORLD + 0.5, p.Z / WORLD + 0.5)
end
Mapa.norm = norm

local WEATHER: { [string]: string } = { limpo = "Céu limpo", vento = "Ventania", chuva = "Chuva", tempestade = "Temporal" }
local function skyIcon(t: number): string
	local w = Ceu.weather(t)
	if w ~= "limpo" then
		return Formas.icon(w)
	end
	return if Ceu.isNight(t) then Formas.icon(`lua_{Ceu.moon(t)}`) else Formas.icon("sol")
end
local function hourText(t: number): string
	local h = Ceu.hour(t)
	-- de 10 em 10 minutos: número que pula toda hora distrai
	return string.format("%02d:%02d", math.floor(h) % 24, math.floor((h % 1) * 6) * 10)
end
function Mapa.placeName(id: string): string
	local r = Continente.get(id)
	return if r then r.name else "QUINTAL DA DONA CHICA"
end

------------------------------------------------------------------ peças
local disc: ImageLabel
local arrow: Frame
local clockText: TextLabel
local clockIcon: ImageLabel
local tag: Frame -- etiqueta do evento
local tagTitle: TextLabel
local tagHint: TextLabel
local tagIcon: ImageLabel
local placeText: TextLabel
type Dot = { f: Frame, at: () -> Vector3?, edge: boolean }
local dots: { Dot } = {}

local function dot(parent: Instance, color: Color3, size: number): Frame
	local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundColor3 = color, Visible = false, ZIndex = 6, Parent = parent })
	Ui.round(f)
	Ui.stroke(f, C.Ink, 1.5)
	return f
end

-- a seta: duas hastes em V. Aponta para onde o corpo olha
local function buildArrow(parent: Instance, k: number): Frame
	local a: Frame = Ui.new("Frame", { Name = "Voce", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(18 * k, 18 * k), BackgroundTransparency = 1, ZIndex = 9, Parent = parent })
	for pass, c in { C.Ink, C.White } do
		for _, r in { 32, -32 } do
			local w: Frame = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, (if r > 0 then -3.4 else 3.4) * k, 0.5, 0),
				Size = UDim2.fromOffset((if pass == 1 then 8 else 4.6) * k, (if pass == 1 then 17 else 13.5) * k),
				Rotation = r,
				BackgroundColor3 = c,
				ZIndex = 8 + pass,
				Parent = a,
			})
			Ui.corner(w, 2)
		end
	end
	return a
end

local function deckOf(): Vector3?
	local nest = State.myNest()
	local deck = nest and nest:FindFirstChild("Deck")
	return if deck and deck:IsA("BasePart") then deck.Position else nil
end
local function spot(name: string): () -> Vector3?
	return function()
		local v = Workspace:GetAttribute(name)
		return if typeof(v) == "Vector3" then v else nil
	end
end
local function ringSpot(): Vector3?
	local pad = ReplicatedStorage:GetAttribute("RingPad")
	return if ReplicatedStorage:GetAttribute("RingPhase") == "call" and typeof(pad) == "Vector3" then pad else nil
end
local PINS: { { at: () -> Vector3?, color: Color3, size: number, name: string } } = {
	{ at = deckOf, color = C.Egg, size = 11, name = "Seu ninho" },
	{ at = ringSpot, color = C.Tomato, size = 11, name = "Rei da Bacia" },
	{ at = spot("ArcoA"), color = Color3.fromRGB(255, 120, 190), size = 11, name = "Ponta do arco-íris" },
	{ at = spot("ArcoB"), color = Color3.fromRGB(90, 200, 255), size = 11, name = "Outra ponta" },
}

-- outras pessoas na sala: a carinha do avatar de cada uma com o nome. Amigo tem aro dourado e também aparece no
-- mapinha; longe, encosta no aro e aponta para que lado ele está
type Pessoa = { id: number, nome: string, at: Vector3, amigo: boolean }
type Cara = { f: Frame, img: ImageLabel, nome: TextLabel?, aro: UIStroke, id: number }
local LUGARES = 7 -- a sala tem 8
local caras: { Cara } = {}
local carasPeq: { Cara } = {}
local amizade: { [number]: boolean } = {}
local function ehAmigo(id: number): boolean
	local v = amizade[id]
	if v == nil then
		amizade[id] = false
		v = false
		task.spawn(function()
			local ok, sim = pcall(function()
				return (Players.LocalPlayer :: Player):IsFriendsWithAsync(id)
			end)
			if ok then
				amizade[id] = sim == true
			else
				amizade[id] = nil -- a rede falhou: pergunta de novo depois
			end
		end)
	end
	return v == true
end
function Mapa.pessoas(): { Pessoa }
	local out: { Pessoa } = {}
	for _, p in Players:GetPlayers() do
		local r = p ~= Players.LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if r and r:IsA("BasePart") then
			table.insert(out, { id = p.UserId, nome = p.DisplayName, at = r.Position, amigo = ehAmigo(p.UserId) })
		end
	end
	table.sort(out, function(a: Pessoa, b: Pessoa)
		return a.id < b.id -- sempre a mesma ordem: ninguém troca de carinha
	end)
	return out
end
local vistas: { Pessoa } = {}
local function cara(parent: Instance, tam: number, z: number, comNome: boolean): Cara
	local f = Ui.new("Frame", { Name = "Pessoa", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(tam, tam), BackgroundColor3 = C.Cream, Visible = false, ZIndex = z, Parent = parent }) :: Frame
	Ui.round(f)
	local aro = Ui.stroke(f, C.Ink, 2)
	local img = Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z + 1, Parent = f }) :: ImageLabel
	Ui.round(img)
	local nome: TextLabel? = nil
	if comNome then
		local n = Ui.label(f, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromOffset(74, 14), Text = "", Font = Ui.BodyBold, TextSize = 12, TextColor3 = C.White, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = z + 1 })
		Ui.textStroke(n, C.Ink, 2)
		nome = n
	end
	return { f = f, img = img, nome = nome, aro = aro, id = 0 }
end
local function veste(c: Cara, p: Pessoa)
	if c.id ~= p.id then
		c.id = p.id
		c.img.Image = `rbxthumb://type=AvatarHeadShot&id={p.id}&w=48&h=48`
		if c.nome then
			c.nome.Text = p.nome
		end
	end
	c.aro.Color = if p.amigo then C.Egg else C.Ink
end
-- no papel duas pessoas juntas viram uma mancha só: empurra uma para o lado até as duas carinhas aparecerem
function Mapa._separa(pts: { Vector2 }, dist: number): { Vector2 }
	local out = table.clone(pts)
	for _ = 1, 12 do
		for i = 1, #out do
			for j = i + 1, #out do
				local v = out[j] - out[i]
				local d = v.Magnitude
				if d < dist then
					local dir = if d > 0.01 then v / d else Vector2.new(math.cos(j * 2.4), math.sin(j * 2.4))
					out[i] -= dir * (dist - d) / 2
					out[j] += dir * (dist - d) / 2
				end
			end
		end
	end
	return out
end

-- ovo lendário ou mítico no chão: um losango da cor da raridade nos dois mapas. É só isso, sem aviso gigante
local GEMS = 14
type Prize = { at: Vector3, rank: number, model: Model }
local prizes: { Prize } = {}
local gemsSmall: { Frame } = {}
local gemsBig: { Frame } = {}
local seen: { [Model]: boolean } = {}

local function gem(parent: Instance, size: number, z: number): Frame
	local f: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(size, size), Rotation = 45, BackgroundColor3 = C.Egg, Visible = false, ZIndex = z, Parent = parent })
	Ui.corner(f, 3)
	Ui.stroke(f, C.Ink, 1.5)
	Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.9, 0.9), Rotation = -45, BackgroundTransparency = 1, Image = Formas.get("estrela"), ImageColor3 = C.White, ZIndex = z + 1, Parent = f })
	return f
end

-- lasca de cristal: por um tempo, todo ovo caído aparece (os comuns também)
local vendoTudo = 0
function Mapa.mostraOvos(segundos: number)
	vendoTudo = os.clock() + segundos
end

local function findPrizes()
	table.clear(prizes)
	local itens = State.items()
	if not itens then
		return
	end
	local fresh = false
	for _, m in itens:GetChildren() do
		local rank = Config.RarityOrder[tostring(m:GetAttribute("Rarity"))] or 0
		local core = if m:IsA("Model") then m.PrimaryPart else nil
		if core and (rank >= 4 or os.clock() < vendoTudo) and m:GetAttribute("Kind") == "egg" and m:GetAttribute("State") == "ground" then
			table.insert(prizes, { at = core.Position, rank = rank, model = m :: Model })
			if not seen[m :: Model] then
				seen[m :: Model] = true
				fresh = true
			end
		end
	end
	table.sort(prizes, function(a: Prize, b: Prize): boolean
		return a.rank > b.rank
	end)
	for m in seen do
		if not m.Parent then
			seen[m] = nil
		end
	end
	if fresh and os.clock() >= vendoTudo then -- um toque só: o mapinha dá um pulo e tilinta
		Ui.pop(disc.Parent :: Frame, 1.1)
		Ui.sfx("estrela")
	end
end

local function placeGem(f: Frame, i: number, u: number, v: number, base: number, t: number)
	local pz = prizes[i]
	f.Position = UDim2.fromScale(u, v)
	f.BackgroundColor3 = (Config.RarityColor :: any)[if pz.rank >= 5 then "mitico" elseif pz.rank == 4 then "lendario" elseif pz.rank == 3 then "epico" elseif pz.rank == 2 then "raro" else "comum"]
	local k = base * (1 + 0.16 * math.sin(t * 5 + i))
	f.Size = UDim2.fromOffset(k, k)
	f.Visible = true
end

local function build(root: Frame)
	local holder: Frame = Ui.new("Frame", { Name = "Mapinha", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6), Size = UDim2.fromOffset(SIZE, SIZE + 22), BackgroundTransparency = 1, Parent = root })
	-- aro: tampa de panela esmaltada
	local rim: Frame = Ui.new("Frame", { Size = UDim2.fromOffset(SIZE, SIZE), BackgroundColor3 = C.Cream, ZIndex = 2, Parent = holder })
	Ui.round(rim)
	Ui.stroke(rim, C.Ink, 2)
	disc = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -9, 1, -9), BackgroundColor3 = Color3.fromRGB(150, 206, 232), Image = Formas.icon("mapa"), ZIndex = 3, Parent = rim })
	Ui.round(disc)
	Ui.stroke(disc, C.Ink, 1.5)
	for _, p in PINS do
		table.insert(dots, { f = dot(disc, p.color, p.size), at = p.at, edge = true })
	end
	for i = 1, GEMS do
		gemsSmall[i] = gem(disc, 12, 7)
	end
	for i = 1, LUGARES do
		carasPeq[i] = cara(disc, 18, 9, false)
	end
	arrow = buildArrow(disc, 0.9)
	local press: TextButton = Ui.new("TextButton", { Name = "AbrirMapa", Size = UDim2.fromOffset(SIZE, SIZE + 22), BackgroundTransparency = 1, Text = "", ZIndex = 12, Parent = holder })
	press.Activated:Connect(function()
		Mapa.open()
	end)
	-- relógio
	local plate = Ui.sticker(holder, { size = UDim2.fromOffset(84, 26), position = UDim2.new(0.5, 0, 0, SIZE - 12), anchor = Vector2.new(0.5, 0), color = C.Ink, radius = 8, shadow = 0, zindex = 8 })
	clockIcon = Ui.new("ImageLabel", { Position = UDim2.fromOffset(4, 1), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1, Image = Formas.icon("sol"), ZIndex = 10, Parent = plate })
	clockText = Ui.label(plate, { Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -36, 1, 0), Text = "08:00", Font = Ui.Display, TextSize = 18, TextColor3 = C.Cream, ZIndex = 10 })
	-- nome do lugar
	placeText = Ui.label(root, { Name = "Lugar", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, SIZE + 26), Size = UDim2.fromOffset(230, 22), Text = "", Font = Ui.Display, TextSize = 18, TextColor3 = C.White, TextXAlignment = Enum.TextXAlignment.Right, TextTransparency = 1, ZIndex = 4 })
	Ui.textStroke(placeText, C.Ink, 2)
	-- etiqueta do evento, escondida atrás do mapinha
	local th: Frame = Ui.new("Frame", { Name = "Evento", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -SIZE - 18, 0, 58), Size = UDim2.fromOffset(212, 42), BackgroundTransparency = 1, Visible = false, Parent = root })
	tag = th
	th:GetPropertyChangedSignal("Visible"):Connect(function()
		Recados.reserva("evento", if th.Visible then 108 else nil)
	end)
	local tp = Ui.sticker(th, { size = UDim2.fromScale(1, 1), color = C.Ink, radius = 9, shadow = 0, zindex = 1 })
	tagIcon = Ui.new("ImageLabel", { Position = UDim2.fromOffset(5, 4), Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1, ZIndex = 4, Parent = tp })
	tagTitle = Ui.label(tp, { Position = UDim2.fromOffset(44, 3), Size = UDim2.new(1, -52, 0, 20), Text = "", Font = Ui.Display, TextSize = 17, TextColor3 = C.Egg, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	Ui.fit(tagTitle, 17, 11)
	tagHint = Ui.label(tp, { Position = UDim2.fromOffset(44, 21), Size = UDim2.new(1, -52, 0, 17), Text = "", Font = Ui.Body, TextSize = 12, TextColor3 = C.Cream, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
	Ui.fit(tagHint, 12, 9)
end

-- a gaveta do menu abre em cima deles: saem da frente
function Mapa.hush(on: boolean)
	placeText.Visible = not on
	if on then
		tag.Visible = false
	end
end

------------------------------------------------------------------ avisos
local EVENT_ICON: { [string]: string } = { noite = "lua", luar = "lua_0", chuva = "chuva", tempestade = "tempestade", arcoiris = "sol_noiva" }
local tagTurn = 0
function Mapa.announce(id: string, antes: boolean?)
	local e = Ceu.Eventos[id]
	if not e then
		return
	end
	Mapa.avisa(e.name, if antes then e.antes else e.dica, EVENT_ICON[id] or "sol", if antes then C.Cream else C.Egg)
end

-- etiqueta que entra pela direita, embaixo do mapinha, e sai sozinha
function Mapa.avisa(nome: string, dica: string, icone: string, cor: Color3)
	tagTurn += 1
	local mine = tagTurn
	tagTitle.Text = nome
	tagHint.Text = dica
	tagTitle.TextColor3 = cor
	tagIcon.Image = Formas.icon(icone)
	tag.Visible = true
	tag.Position = UDim2.new(1, 40, 0, 58)
	Ui.tween(tag, Ui.BOUNCY, { Position = UDim2.new(1, -SIZE - 18, 0, 58) })
	Ui.sfx("aviso")
	task.delay(6, function()
		if tagTurn == mine then
			Ui.tween(tag, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Position = UDim2.new(1, 240, 0, 58) })
			task.wait(0.32)
			if tagTurn == mine then
				tag.Visible = false
			end
		end
	end)
end

-- mais um pontinho no mapa pequeno (`at` devolve nil quando não é para aparecer)
function Mapa.ponto(cor: Color3, tam: number, at: () -> Vector3?)
	table.insert(dots, { f = dot(disc, cor, tam), at = at, edge = true })
end

local placeTurn = 0
function Mapa.showPlace(id: string)
	placeTurn += 1
	local mine = placeTurn
	placeText.Text = Mapa.placeName(id)
	Ui.tween(placeText, Ui.SMOOTH, { TextTransparency = 0 })
	local st = placeText:FindFirstChildOfClass("UIStroke")
	if st then
		Ui.tween(st, Ui.SMOOTH, { Transparency = 0 })
	end
	task.delay(4, function()
		if placeTurn == mine then
			Ui.tween(placeText, Ui.SLOW, { TextTransparency = 1 })
			if st then
				Ui.tween(st, Ui.SLOW, { Transparency = 1 })
			end
		end
	end)
end

------------------------------------------------------------------ mapa grande
-- portas no mapa: acesas são as que a pessoa já acordou. Mapa.travel abre no modo "escolha a porta"
Mapa.onDoor = nil :: ((string) -> ())?
type DoorPin = { id: string, holder: Frame, leaf: Frame, mark: TextLabel }
local doorPins: { DoorPin } = {}
local doorHint: TextLabel
local travelFrom: string? = nil

local function doorSpots(): { { id: string, at: Vector3 } }
	local out = {}
	local c = Workspace:FindFirstChild("Plantio")
	if c then
		for _, d in c:GetDescendants() do
			local id = d:GetAttribute("Regiao")
			if d:IsA("Model") and typeof(id) == "string" and string.sub(d.Name, 1, 6) == "Porta_" then
				table.insert(out, { id = id, at = d:GetPivot().Position })
			end
		end
	end
	return out
end

local function doorOn(id: string): boolean
	local p = State.profile
	return id == "quintal" or (p ~= nil and p.doors[id] == true)
end

local function buildDoors(map: ImageLabel)
	for _, s in doorSpots() do
		local n = norm(s.at)
		-- as portas de saída ficam todas em volta do quintal: no desenho, abrem a roda para o dedo acertar uma só
		local v = Vector2.new(n.X - 0.5, n.Y - 0.5)
		if s.id ~= "quintal" and v.Magnitude < 0.17 and v.Magnitude > 0.01 then
			v = v.Unit * 0.17
			n = Vector2.new(0.5 + v.X, 0.5 + v.Y) :: any
		end
		local h: Frame = Ui.new("Frame", { Name = "Porta_" .. s.id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(n.X, n.Y), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, ZIndex = 16, Parent = map })
		-- portinha de arco com maçaneta, igual à do mundo
		local frame: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(20, 26), BackgroundColor3 = C.White, BorderSizePixel = 0, ZIndex = 16, Parent = h })
		Ui.corner(frame, 9)
		Ui.stroke(frame, C.Ink, 2)
		local leaf: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.fromOffset(14, 21), BackgroundColor3 = C.Turquoise, BorderSizePixel = 0, ZIndex = 17, Parent = frame })
		Ui.corner(leaf, 6)
		local mark = Ui.label(leaf, { Size = UDim2.fromScale(1, 1), Text = "?", Font = Ui.Display, TextSize = 14, TextColor3 = C.White, ZIndex = 18 })
		local press: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 19, Parent = h })
		local id = s.id
		press.Activated:Connect(function()
			if not travelFrom then
				Hud.toast("Para viajar, vá até uma porta colorida e toque em VIAJAR.", C.Cream)
			elseif id == travelFrom then
				Hud.toast("Você está nesta porta.", C.Cream)
			elseif not doorOn(id) then
				Ui.sfx("nao")
				Hud.toast(`Vá a pé até {Mapa.placeName(id)} uma vez: a porta acorda e fica sua.`, C.Cream)
			elseif Mapa.onDoor then
				Mapa.onDoor(id)
			end
		end)
		table.insert(doorPins, { id = id, holder = h, leaf = leaf, mark = mark })
	end
	local pill = Ui.sticker(map, { size = UDim2.fromOffset(300, 24), position = UDim2.new(0.5, -150, 1, -18), color = C.Ink, radius = 8, shadow = 0, zindex = 20 })
	doorHint = Ui.label(pill, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Text = "", Font = Ui.BodyBold, TextSize = 13, TextColor3 = C.Egg, ZIndex = 22 })
	Ui.fit(doorHint, 13, 9)
end

local function marcosVistos(): number
	local p = State.profile
	local n = 0
	for _, m in Marcos.List do
		if p and p.marcos and p.marcos[m.id] then
			n += 1
		end
	end
	return n
end

local function refreshDoors(t: number)
	local n = 0
	for _, d in doorPins do
		local on = doorOn(d.id)
		if on and d.id ~= "quintal" then
			n += 1
		end
		local here = d.id == travelFrom
		d.leaf.BackgroundColor3 = if here then C.Tomato elseif on then C.Turquoise else Color3.fromRGB(120, 116, 128)
		d.mark.Text = if on then "" else "?"
		-- no modo viagem, as acesas pulam uma de cada vez: é nelas que se toca
		local k = if travelFrom and on and not here then 1.12 + 0.14 * math.max(0, math.sin(t * 5 + d.holder.Position.X.Scale * 9)) else 1
		Ui.scaleOf(d.holder).Scale = k
	end
	doorHint.Text = if travelFrom then "Para onde? Toque numa porta acesa" else `Portas {n}/{math.max(0, #doorPins - 1)}  ·  Lugares estranhos {marcosVistos()}/{#Marcos.List}`
end

-- os marcos no mapa: descoberto vira selo; por descobrir é um selo em branco, para dar vontade de ir ver
local selos: { [string]: { holder: Frame, img: ImageLabel, vago: Frame } } = {}
local function buildMarcos(map: ImageLabel)
	for _, m in Marcos.List do
		local n = norm(Vector3.new(m.x, 0, m.z))
		local h: Frame = Ui.new("Frame", { Name = "Marco_" .. m.id, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(n.X, n.Y), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, ZIndex = 13, Parent = map })
		local img: ImageLabel = Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Formas.icon("mc_" .. m.id), Visible = false, ZIndex = 13, Parent = h })
		local vago: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = C.Cream, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 13, Parent = h })
		Ui.corner(vago, 4)
		Ui.stroke(vago, C.Ink, 1.5)
		Ui.label(vago, { Size = UDim2.fromScale(1, 1), Text = "?", Font = Ui.Display, TextSize = 17, TextColor3 = C.Ink, ZIndex = 14 })
		local toque: TextButton = Ui.new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 15, Parent = h })
		toque.Activated:Connect(function()
			local p = State.profile
			if p and p.marcos and p.marcos[m.id] then
				Hud.toast(`{m.nome}: {m.frase}`, C.Egg)
			else
				Hud.toast(`Tem alguma coisa estranha por aqui, em {Mapa.placeName(m.regiao)}. Vá ver de perto.`, C.Cream)
			end
		end)
		selos[m.id] = { holder = h, img = img, vago = vago }
	end
end
function Mapa.marcos()
	local p = State.profile
	for id, s in selos do
		local on = p ~= nil and p.marcos ~= nil and p.marcos[id] ~= nil
		s.img.Visible = on
		s.vago.Visible = not on
	end
end

-- gente e quermesse no mapa grande. Quem a pessoa ainda não conheceu aparece só como sombra; quem já conhece anda
-- no papel junto com o passeio de verdade, e pula com um "!" quando a mochila já tem o que ele pediu
type Rosto = { def: Gente.Morador, holder: Frame, img: ImageLabel, aviso: Frame, modelo: Model?, rota: { Vector3 }?, total: number, folga: Vector2? }
local rostos: { Rosto } = {}
local barraca: Frame? = nil
local ORDEM_ROSTO: { [string]: number } = { chica = 0, toninho = 1, dirce = 2, assobio = 3, lume = 4, zefa = 5, tiao = 6, astro = 7, nevinha = 8, caldo = 9, severino = 10, genaro = 11 }

-- O mapa é pequeno e as portas moram perto das pessoas: cada carinha vai para o vão livre mais perto do lugar
-- verdadeiro e guarda essa folga, então continua andando junto com o passeio. `cheio` = o que já ocupa o papel
local LADO_MAPA = 376
local cheio: { { p: Vector2, r: number, w: number? } } = {}
local function ocupa(n: Vector2, r: number, w: number?)
	table.insert(cheio, { p = n * LADO_MAPA, r = r, w = w })
end
local function vao(n: Vector2, r: number): Vector2
	local aqui = n * LADO_MAPA
	for d = 0, 96, 3 do
		local voltas = if d == 0 then 1 else 24
		for i = 1, voltas do
			local a = i / voltas * math.pi * 2
			local p = aqui + Vector2.new(math.cos(a), math.sin(a)) * d
			local livre = (p - Vector2.one * LADO_MAPA / 2).Magnitude < LADO_MAPA / 2 - 32
			for _, c in cheio do
				local v = p - c.p
				if c.w then -- letreiro: retângulo
					livre = livre and not (math.abs(v.X) < c.w + r and math.abs(v.Y) < c.r + r)
				else
					livre = livre and v.Magnitude >= c.r + r
				end
				if not livre then
					break
				end
			end
			if livre then
				ocupa(p / LADO_MAPA, r)
				return (p - aqui) / LADO_MAPA
			end
		end
	end
	return Vector2.zero
end
Mapa._vao = vao
Mapa._cheio = cheio

-- onde a pessoa está agora: em casa ou no ponto do passeio
function Mapa.ondeAnda(m: Model, rota: { Vector3 }?, total: number, id: string): Vector3?
	local jeito = Rotina.JEITO[id]
	local a = m:GetAttribute("Andar")
	local andar = if typeof(a) == "string" then Rotina.leAndar(a) else nil
	if rota and #rota > 1 and jeito and andar then
		return (Rotina.ponto(rota, Rotina.quanto(andar, jeito.vel, total, Workspace:GetServerTimeNow())))
	end
	local base = m:GetAttribute("Base")
	return if typeof(base) == "CFrame" then base.Position else nil
end

-- o recado do toque: quem é, o que quer e quanto falta
function Mapa.recadoDe(def: Gente.Morador): (string, boolean)
	local p = State.profile
	local favores = p and p.moradores and p.moradores[def.id]
	if not p or not favores then
		return `Tem alguém que você não conhece por aqui, {if def.regiao == "quintal" then "pertinho da geladeira" else "em " .. Mapa.placeName(def.regiao)}. Vai lá dar oi!`, false
	end
	local achado, n = Gente.pedido(def, favores)
	local tem = p.achados and p.achados[achado] or 0
	local a = Mexe.Achados[achado]
	local nome = if n > 1 then Gente.PLURAL[achado] or a.nome else a.nome
	if tem >= n then
		return `{def.nome}: "Você já tem {n} {string.lower(nome)}! Traz pra cá!"`, true
	end
	return `{def.nome} quer {n} {string.lower(nome)}. Você tem {tem}.`, false
end

local function buildGente(map: ImageLabel)
	for _, def in Gente.List do
		local k = ORDEM_ROSTO[def.id] or 0
		local h: Frame = Ui.new("Frame", { Name = "Gente_" .. def.id, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, Visible = false, ZIndex = 12, Parent = map })
		local img: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Arte.gente_mapa, ImageRectOffset = Vector2.new(k % 4 * 256, math.floor(k / 4) * 256), ImageRectSize = Vector2.new(256, 256), ZIndex = 12, Parent = h })
		local aviso: Frame = Ui.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.86, 0.14), Size = UDim2.fromOffset(15, 15), BackgroundColor3 = C.Egg, BorderSizePixel = 0, Visible = false, ZIndex = 13, Parent = h })
		Ui.corner(aviso, 8)
		Ui.stroke(aviso, C.Ink, 1.5)
		Ui.label(aviso, { Size = UDim2.fromScale(1, 1), Text = "!", Font = Ui.Display, TextSize = 13, TextColor3 = C.Ink, ZIndex = 14 })
		local toque: TextButton = Ui.new("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, Text = "", ZIndex = 15, Parent = h })
		toque.Activated:Connect(function()
			local texto, pronto = Mapa.recadoDe(def)
			Hud.toast(texto, if pronto then C.Egg else C.Cream)
		end)
		table.insert(rostos, { def = def, holder = h, img = img, aviso = aviso, modelo = nil, rota = nil, total = 0, folga = nil })
	end
	local q = Workspace:FindFirstChild("Quermesse", true)
	if q and q:IsA("Model") then
		local n = norm(q:GetPivot().Position)
		n += vao(n, 12)
		local h: Frame = Ui.new("Frame", { Name = "Quermesse", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(n.X, n.Y), Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, ZIndex = 13, Parent = map })
		Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Arte.ui_rodaboi, ZIndex = 13, Parent = h })
		local toque: TextButton = Ui.new("TextButton", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(36, 36), BackgroundTransparency = 1, Text = "", ZIndex = 15, Parent = h })
		toque.Activated:Connect(function()
			Hud.toast("Quermesse: Carroça do Ovo, as duas roletas e as moringas que dão prêmio.", C.Egg)
		end)
		barraca = h
	end
end

local function refreshGente(t: number)
	local pasta = Workspace:FindFirstChild("Moradores")
	local p = State.profile
	for _, r in rostos do
		if not r.modelo and pasta then
			for _, m in pasta:GetChildren() do
				if m:IsA("Model") and m:GetAttribute("Morador") == r.def.id then
					r.modelo = m
				end
			end
		end
		local m = r.modelo
		if m and not r.rota then
			local texto = m:GetAttribute("Rota")
			if typeof(texto) == "string" then
				local l = Rotina.le(texto)
				r.rota = l
				r.total = Rotina.comprimento(l)
			end
		end
		local at = if m then Mapa.ondeAnda(m, r.rota, r.total, r.def.id) else nil
		r.holder.Visible = at ~= nil and travelFrom == nil -- viajando, o dedo só procura porta
		if at then
			local n = norm(at)
			local folga = r.folga
			if not folga and m then
				local base = m:GetAttribute("Base")
				folga = vao(if typeof(base) == "CFrame" then norm(base.Position) else n, 12)
				r.folga = folga
			end
			local f = folga or Vector2.zero
			r.holder.Position = UDim2.fromScale(n.X + f.X, n.Y + f.Y)
		end
		local conhece = p ~= nil and p.moradores ~= nil and p.moradores[r.def.id] ~= nil
		r.img.ImageColor3 = if conhece then Color3.new(1, 1, 1) else Color3.fromRGB(58, 50, 72)
		local _, pronto = Mapa.recadoDe(r.def)
		r.aviso.Visible = pronto
		Ui.scaleOf(r.aviso).Scale = if pronto then 1 + 0.18 * math.abs(math.sin(t * 4)) else 1
	end
	if barraca then
		barraca.Visible = travelFrom == nil
	end
end

local panel: Ui.Panel?
local bigMap: ImageLabel
local bigArrow: Frame
local bigDots: { Frame } = {}
local bigHour: TextLabel
local bigSky: TextLabel
local bigNext: TextLabel
local bigIcon: ImageLabel
type EventRow = { id: string, plate: Frame, state: TextLabel }
local rows: { EventRow } = {}
local EVENT_ORDER = { "noite", "luar", "chuva", "tempestade", "arcoiris" }

-- onde escrever o nome sem ficar embaixo de porta nem de marco (0..1 do desenho)
local NOME_EM: { [string]: Vector2 } = {
	feira = Vector2.new(0.805, 0.557),
	mata = Vector2.new(0.626, 0.778),
	igarape = Vector2.new(0.374, 0.778),
	panelao = Vector2.new(0.374, 0.216),
	sertao = Vector2.new(0.626, 0.243),
	milharal = Vector2.new(0.805, 0.427),
}
local function buildPanel()
	local p = Ui.panel("MAPA DO QUINTAL", Vector2.new(690, 420), C.Turquoise)
	panel = p
	local b = p.body
	bigMap = Ui.new("ImageLabel", { Name = "Desenho", Position = UDim2.fromOffset(-6, -8), Size = UDim2.fromOffset(376, 376), BackgroundTransparency = 1, Image = Formas.icon("mapa"), ZIndex = 8, Parent = b })
	-- nome de cada região no lugar dela
	for i, r in Continente.List do
		local a = math.rad((i - 1) * 45 + 22.5)
		local onde = NOME_EM[r.id] or Vector2.new(0.5 + math.cos(a) * 0.33, 0.5 + math.sin(a) * 0.33)
		local l = Ui.label(bigMap, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(onde.X, onde.Y), Size = UDim2.fromOffset(92, 32), Text = r.name, TextWrapped = true, Font = Ui.Display, TextSize = 14, TextColor3 = C.White, ZIndex = 10 })
		Ui.textStroke(l, C.Ink, 2)
	end
	for i, pin in PINS do
		bigDots[i] = dot(bigMap, pin.color, 13)
		bigDots[i].ZIndex = 12
	end
	for i = 1, LUGARES do
		caras[i] = cara(bigMap, 24, 40, true)
	end
	for i = 1, GEMS do
		gemsBig[i] = gem(bigMap, 15, 13)
	end
	buildMarcos(bigMap)
	buildDoors(bigMap)
	table.clear(cheio)
	for _, d in doorPins do
		local n = d.holder.Position
		ocupa(Vector2.new(n.X.Scale, n.Y.Scale), 12)
	end
	for _, m in Marcos.List do
		ocupa(norm(Vector3.new(m.x, 0, m.z)), 14)
	end
	for i, r in Continente.List do
		local a = math.rad((i - 1) * 45 + 22.5)
		ocupa(NOME_EM[r.id] or Vector2.new(0.5 + math.cos(a) * 0.33, 0.5 + math.sin(a) * 0.33), if #r.name > 10 then 14 else 8, 32)
	end
	buildGente(bigMap)
	bigArrow = buildArrow(bigMap, 1.2)
	bigArrow.ZIndex = 14
	-- coluna da direita: agora, depois e o que o céu traz
	local x = 384
	local now = Ui.sticker(b, { size = UDim2.new(1, -x, 0, 82), position = UDim2.fromOffset(x, -4), color = C.Ink, radius = 9, shadow = 0, zindex = 8 })
	bigIcon = Ui.new("ImageLabel", { Position = UDim2.fromOffset(8, 9), Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1, ZIndex = 10, Parent = now })
	bigHour = Ui.label(now, { Position = UDim2.fromOffset(82, 6), Size = UDim2.new(1, -90, 0, 36), Text = "", Font = Ui.Display, TextSize = 34, TextColor3 = C.Egg, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })
	bigSky = Ui.label(now, { Position = UDim2.fromOffset(82, 41), Size = UDim2.new(1, -90, 0, 17), Text = "", Font = Ui.BodyBold, TextSize = 14, TextColor3 = C.Cream, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })
	bigNext = Ui.label(now, { Position = UDim2.fromOffset(82, 58), Size = UDim2.new(1, -90, 0, 17), Text = "", Font = Ui.Body, TextSize = 13, TextColor3 = C.Paper, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })
	Ui.fit(bigSky, 14, 10)
	Ui.fit(bigNext, 13, 9)
	for i, id in EVENT_ORDER do
		local e = Ceu.Eventos[id]
		local row = Ui.sticker(b, { size = UDim2.new(1, -x, 0, 46), position = UDim2.fromOffset(x, 34 + i * 52), color = C.Paper, radius = 8, shadow = 0, zindex = 8 })
		Ui.new("ImageLabel", { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1, Image = Formas.icon(EVENT_ICON[id]), ZIndex = 10, Parent = row })
		local n = Ui.label(row, { Position = UDim2.fromOffset(46, 4), Size = UDim2.new(1, -116, 0, 20), Text = e.name, Font = Ui.Display, TextSize = 16, TextColor3 = C.Ink, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })
		Ui.fit(n, 16, 10)
		local d = Ui.label(row, { Position = UDim2.fromOffset(46, 23), Size = UDim2.new(1, -54, 0, 18), Text = e.dica, Font = Ui.Body, TextSize = 12, TextColor3 = C.InkSoft, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 })
		Ui.fit(d, 12, 9)
		local st = Ui.label(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 4), Size = UDim2.fromOffset(64, 20), Text = "", Font = Ui.Display, TextSize = 15, TextColor3 = C.GrassDeep, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 10 })
		rows[i] = { id = id, plate = row, state = st }
	end
end

-- segundos até o evento, ou nil quando ele depende de sorte
local function waitFor(id: string, t: number): number?
	if id == "chuva" then
		return math.min(Ceu.untilWeather(t, "chuva"), Ceu.untilWeather(t, "tempestade"))
	elseif id == "tempestade" then
		return Ceu.untilWeather(t, "tempestade")
	elseif id == "noite" or id == "luar" then
		local s = 0
		while s < Ceu.DAY do
			if Ceu.eventsNow(t + s)[id] then
				return s
			end
			s += 6
		end
	elseif id == "arcoiris" then
		local s = 0
		while s < Ceu.SLOT * 6 do
			if Ceu.eventsNow(t + s).arcoiris then
				return s
			end
			s += 10
		end
	end
	return nil
end

local slowRows = 0
local function refreshBig(t: number, dt: number)
	refreshDoors(t)
	refreshGente(t)
	local _, _, root = State.character()
	if root then
		local n = norm(root.Position)
		bigArrow.Position = UDim2.fromScale(n.X, n.Y)
		local look = root.CFrame.LookVector
		bigArrow.Rotation = math.deg(math.atan2(look.X, -look.Z))
	end
	for i, pin in PINS do
		local at = pin.at()
		bigDots[i].Visible = at ~= nil
		if at then
			local n = norm(at)
			bigDots[i].Position = UDim2.fromScale(n.X, n.Y)
		end
	end
	local pts: { Vector2 } = {}
	for i = 1, math.min(#vistas, LUGARES) do
		pts[i] = norm(vistas[i].at) * LADO_MAPA
	end
	pts = Mapa._separa(pts, 27)
	for i, c in caras do
		local p = vistas[i]
		c.f.Visible = p ~= nil and travelFrom == nil
		if p then
			veste(c, p)
			c.f.Position = UDim2.fromScale(pts[i].X / LADO_MAPA, pts[i].Y / LADO_MAPA)
			-- alguém logo embaixo taparia o nome: aí ele vai em cima da cabeça
			local embaixo = false
			for j, o in pts do
				local v = o - pts[i]
				embaixo = embaixo or (j ~= i and v.Y > 0 and v.Y < 32 and math.abs(v.X) < 46)
			end
			if c.nome then
				c.nome.AnchorPoint = Vector2.new(0.5, if embaixo then 1 else 0)
				c.nome.Position = UDim2.new(0.5, 0, if embaixo then 0 else 1, 0)
			end
		end
	end
	for i, f in gemsBig do
		local pz = prizes[i]
		if pz then
			local n = norm(pz.at)
			placeGem(f, i, n.X, n.Y, 15, os.clock())
		else
			f.Visible = false
		end
	end
	slowRows -= dt
	if slowRows > 0 then
		return
	end
	slowRows = 0.5
	local w, left, nxt = Ceu.weather(t)
	bigIcon.Image = skyIcon(t)
	bigHour.Text = hourText(t)
	bigSky.Text = if Ceu.wedding(t) then "Casamento de viúva!" else `{WEATHER[w]} · {if Ceu.isNight(t) then "sol" else "noite"} em {Ui.clock(Ceu.untilTurn(t))}`
	bigNext.Text = `Vem aí: {string.lower(WEATHER[nxt])}, {Ui.clock(left)}`
	local on = Ceu.eventsNow(t)
	for _, r in rows do
		local active = on[r.id] == true
		r.plate.BackgroundColor3 = if active then C.Egg else C.Paper
		local s = if active then 0 else waitFor(r.id, t)
		r.state.Text = if active then "AGORA!" elseif s then Ui.clock(s) else "…"
		r.state.TextColor3 = if active then C.TomatoDeep else C.InkSoft
	end
end

-- a pessoa abriu a porta `from`: escolhe para onde vai
function Mapa.travel(from: string)
	Mapa.open()
	travelFrom = from
	refreshDoors(Ceu.now())
end

function Mapa.open()
	travelFrom = nil
	if not panel then
		buildPanel()
	end
	if panel then
		slowRows = 0
		Mapa.marcos()
		refreshBig(Ceu.now(), 1)
		Ui.openModal(panel)
		Ui.sfx("vira_mapa")
	end
end

------------------------------------------------------------------ a cada quadro
local slow = 0
local was: { [string]: boolean }? = nil
local avisado: { [string]: boolean } = {}
local function frame(dt: number)
	local _, _, root = State.character()
	local cam = Workspace.CurrentCamera
	local me = if root then root.Position elseif cam then cam.Focus.Position else Vector3.zero
	-- a janela do mapinha para na beirada do desenho; aí quem anda é a seta
	local half = VIEW / WORLD / 2
	local n = norm(me)
	local cx, cy = math.clamp(n.X, half, 1 - half), math.clamp(n.Y, half, 1 - half)
	disc.ImageRectOffset = Vector2.new((cx - half) * IMAGE, (cy - half) * IMAGE)
	disc.ImageRectSize = Vector2.one * (half * 2 * IMAGE)
	arrow.Position = UDim2.fromScale(0.5 + (n.X - cx) / half / 2, 0.5 + (n.Y - cy) / half / 2)
	if root then
		local look = root.CFrame.LookVector
		arrow.Rotation = math.deg(math.atan2(look.X, -look.Z))
	end
	for _, d in dots do
		local at = d.at()
		d.f.Visible = at ~= nil
		if at then
			local q = norm(at)
			local v = Vector2.new(q.X - cx, q.Y - cy) / half / 2
			if v.Magnitude > 0.46 then
				v = v.Unit * 0.46 -- longe: encosta no aro e vira bússola
			end
			d.f.Position = UDim2.fromScale(0.5 + v.X, 0.5 + v.Y)
		end
	end
	vistas = Mapa.pessoas()
	for i, c in carasPeq do
		local p = vistas[i]
		c.f.Visible = p ~= nil and p.amigo
		if p and p.amigo then
			veste(c, p)
			local q = norm(p.at)
			local v = Vector2.new(q.X - cx, q.Y - cy) / half / 2
			if v.Magnitude > 0.43 then
				v = v.Unit * 0.43
			end
			c.f.Position = UDim2.fromScale(0.5 + v.X, 0.5 + v.Y)
		end
	end
	for i, f in gemsSmall do
		local pz = prizes[i]
		if pz then
			local q = norm(pz.at)
			local v = Vector2.new(q.X - cx, q.Y - cy) / half / 2
			if v.Magnitude > 0.45 then
				v = v.Unit * 0.45
			end
			placeGem(f, i, 0.5 + v.X, 0.5 + v.Y, 12, os.clock())
		else
			f.Visible = false
		end
	end
	local t = Ceu.now()
	if panel and Ui.isOpen(panel) then
		refreshBig(t, dt)
	end
	slow -= dt
	if slow > 0 then
		return
	end
	slow = 0.5
	findPrizes()
	clockText.Text = hourText(t)
	clockIcon.Image = skyIcon(t)
	local on = Ceu.eventsNow(t)
	local before = was
	if before then
		for _, id in EVENT_ORDER do
			if on[id] and not before[id] then
				Mapa.announce(id)
			end
		end
	end
	was = on
	-- 40 s antes: dá tempo de guardar o ovo e ir para o lugar certo. Temporal já traz chuva: um aviso só
	local vem = Ceu.vem(t)
	for id in avisado do
		if not table.find(vem, id) then
			avisado[id] = nil
		end
	end
	for _, id in EVENT_ORDER do
		if table.find(vem, id) and not avisado[id] then
			avisado[id] = true
			if not (id == "chuva" and table.find(vem, "tempestade")) then
				Mapa.announce(id, true)
			end
		end
	end
end
Mapa._frame = frame

function Mapa.init()
	build(Hud.screen().root)
	Hud.onDrawer = Mapa.hush
end

function Mapa.start()
	Voo.onPlace = Mapa.showPlace
	Ui.renderStep():Connect(frame)
end

return Mapa

--!strict
-- A capa que se mexe: aparece enquanto o mundo carrega, no lugar da tela cinza do Roblox.
-- Vive em ReplicatedFirst, então não pode depender de nada que ainda está chegando.

local CapaViva = {}

local SOL = "rbxassetid://110804843762209"
local CHAO = "rbxassetid://128645290010691"
local PASSO = { "rbxassetid://116329314817059", "rbxassetid://103978584541832" }
local PECAS = "rbxassetid://87533285701215"
CapaViva.imagens = { SOL, CHAO, PASSO[1], PASSO[2], PECAS }

local TINTA = Color3.fromRGB(35, 20, 28)
local PAPEL = Color3.fromRGB(255, 243, 214)

-- um recado por etapa de verdade do carregamento (nada de porcentagem inventada)
CapaViva.recados = {
	"Passando um café pra turma…",
	"Dona Chica está varrendo o quintal…",
	"Escondendo os ovos pelo mapa…",
	"Acordando os bichos…",
	"Pronto. Corre!",
}
local ALVO = { 0.12, 0.38, 0.68, 0.9, 1 }

-- casa na folha 3x3, x do pé, altura do pé, tamanho, camada, compasso, jeito
type Corredor = { casa: number, x: number, y: number, s: number, z: number, f: number, voa: boolean? }
local TURMA: { Corredor } = {
	{ casa = 9, x = -0.74, y = 0.47, s = 0.34, z = 11, f = 0.2, voa = true },
	{ casa = 2, x = 0.45, y = 0.71, s = 0.53, z = 12, f = 0.55 },
	{ casa = 3, x = -0.4, y = 0.71, s = 0.49, z = 12, f = 0.1 },
	{ casa = 4, x = -0.15, y = 0.73, s = 0.42, z = 13, f = 0.7 },
	{ casa = 6, x = 0.22, y = 0.75, s = 0.42, z = 13, f = 0.35 },
	{ casa = 5, x = 0.71, y = 0.81, s = 0.45, z = 14, f = 0.9 },
	{ casa = 1, x = 0.04, y = 0.845, s = 0.48, z = 15, f = 0 },
	{ casa = 7, x = -0.58, y = 0.865, s = 0.49, z = 16, f = 0.45 },
	{ casa = 8, x = 0.43, y = 0.875, s = 0.41, z = 16, f = 0.75 },
}

local CICLO = 2.8 -- de quanto em quanto tempo a luva acerta o letreiro
local BATE = 0.42 -- em que ponto do ciclo ela encosta

local function volta(u: number): number -- entra com uma passadinha do ponto e assenta
	local c = 1.9
	u = math.clamp(u, 0, 1) - 1
	return 1 + (c + 1) * u * u * u + c * u * u
end
local function macio(u: number): number
	u = math.clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

export type Capa = { raiz: Frame, passo: (t: number, dt: number, fase: number) -> (), sai: (u: number) -> () }

function CapaViva.monta(pai: Instance, parado: boolean?): Capa
	local function nova(classe: string, p: { [string]: any }): any
		local i = Instance.new(classe) :: any
		for k, v in p do
			if k ~= "Parent" then
				i[k] = v
			end
		end
		i.Parent = p.Parent
		return i
	end
	local raiz: Frame = nova("Frame", { Name = "Capa", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(239, 90, 36), BorderSizePixel = 0, ClipsDescendants = true, Active = true, Parent = pai })
	nova("TextButton", { Name = "Tampa", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Modal = true, ZIndex = 1, Parent = raiz })
	local function img(nome: string, id: string, z: number, off: Vector2?, tam: Vector2?): ImageLabel
		return nova("ImageLabel", { Name = nome, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Image = id, ZIndex = z, ImageRectOffset = off or Vector2.zero, ImageRectSize = tam or Vector2.zero, Parent = raiz })
	end
	local sol = img("Sol", SOL, 2)
	local chao = img("Chao", CHAO, 3)
	local poeira: { ImageLabel } = {}
	for i = 1, 10 do
		local p = img("Poeira" .. i, "rbxassetid://102702396064280", 10)
		p.ImageColor3 = Color3.fromRGB(236, 200, 150)
		poeira[i] = p
	end
	local bichos: { { d: Corredor, a: ImageLabel, sombra: Frame } } = {}
	for _, d in TURMA do
		local off = Vector2.new(((d.casa - 1) % 3) * 341, math.floor((d.casa - 1) / 3) * 341)
		local sombra: Frame = nova("Frame", { Name = "Sombra", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = TINTA, BorderSizePixel = 0, ZIndex = 9, Visible = d.voa ~= true, Parent = raiz })
		nova("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = sombra })
		local a = img("Bicho" .. d.casa, PASSO[1], d.z, off, Vector2.new(341, 341))
		a.AnchorPoint = Vector2.new(0.5, 1)
		table.insert(bichos, { d = d, a = a, sombra = sombra })
	end
	local ovo = img("Ovo", PECAS, 18, Vector2.new(768, 0), Vector2.new(256, 250))
	local letras: { ImageLabel } = {}
	for i, col in { 0, 1, 2, 1 } do
		letras[i] = img("Letra" .. i, PECAS, 21 + i, Vector2.new(col * 256, 0), Vector2.new(256, 232))
	end
	local ninho = img("NoNinho", PECAS, 20, Vector2.new(8, 262), Vector2.new(1000, 220))
	local estrela = img("Estrela", PECAS, 26, Vector2.new(686, 480), Vector2.new(322, 322))
	local luva = img("Luva", PECAS, 28, Vector2.new(224, 618), Vector2.new(426, 300))

	-- a trilha: o ovo rola até o ninho conforme as etapas ficam prontas
	local trilha: Frame = nova("Frame", { Name = "Trilha", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = TINTA, BorderSizePixel = 0, ZIndex = 30, Parent = raiz })
	nova("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = trilha })
	local cheio: Frame = nova("Frame", { Name = "Cheio", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = Color3.fromRGB(255, 200, 61), BorderSizePixel = 0, ZIndex = 31, Parent = trilha })
	nova("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = cheio })
	local cama = img("Cama", PECAS, 33, Vector2.new(664, 816), Vector2.new(360, 200))
	local rola = img("Rola", PECAS, 32, Vector2.new(768, 0), Vector2.new(256, 250))
	local recado: TextLabel = nova("TextLabel", {
		Name = "Recado",
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold),
		Text = CapaViva.recados[1],
		TextColor3 = PAPEL,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 34,
		Parent = raiz,
	})
	nova("UIStroke", { Color = TINTA, Thickness = 3, LineJoinMode = Enum.LineJoinMode.Round, Parent = recado })

	local u, cx, cy, abre = 390, 422, 195, 1
	local function mede()
		local s = raiz.AbsoluteSize
		if s.X > 0 and s.Y > 0 then
			u = math.min(s.Y, s.X / 1.62)
			cx, cy = s.X / 2, s.Y / 2
			abre = math.clamp(s.X / u / 1.78, 0.9, 1.2)
		end
		return s
	end
	-- y de 0 a 1 conta dentro do quadro central; telas em pé ganham céu em cima e chão embaixo
	local function poe(i: GuiObject, x: number, y: number, w: number, h: number)
		i.Position = UDim2.fromOffset(cx + x * u, cy + (y - 0.5) * u)
		i.Size = UDim2.fromOffset(w * u, h * u)
	end

	local anda = 0
	local ultima = 0
	local capa: any = { raiz = raiz }
	function capa.passo(t: number, dt: number, fase: number)
		local s = mede()
		local calmo = parado == true
		local corre = if calmo then 0 else 1
		fase = math.clamp(fase, 1, #ALVO)
		-- a barra persegue a etapa: nunca volta, nunca chega antes da hora
		anda += (ALVO[fase] - anda) * (1 - math.exp(-dt * 2.6))
		if fase == #ALVO and anda > 0.985 then
			anda = 1
		end
		if fase ~= ultima then
			ultima = fase
			recado.Text = CapaViva.recados[fase]
		end

		-- soco no letreiro
		local desde = t - 0.7
		local c = if desde > 0 then desde % CICLO else -1
		local impacto = if c >= BATE then math.exp(-(c - BATE) * 5) else 0
		if calmo then
			c, impacto = -1, 0
		end
		local treme = impacto * 0.012 * math.sin(c * 70)

		local solT = math.max(s.X, s.Y) * 1.5
		sol.Size = UDim2.fromOffset(solT, solT)
		sol.Position = UDim2.fromOffset(cx, cy - 0.1 * u)
		sol.Rotation = t * 5 * (if calmo then 0.3 else 1)
		local cw = math.max(s.X, s.Y * 16 / 9) * 1.05
		chao.Size = UDim2.fromOffset(cw, cw * 9 / 16)
		-- em tela larga o chão desce um pouco, para o horizonte não sumir
		local desce = math.clamp((cw * 9 / 16 - s.Y) * 0.55, 0, 0.16 * u)
		chao.Position = UDim2.fromOffset(cx + treme * u, s.Y + desce - cw * 9 / 32 + (0.012 + 0.006 * corre * math.sin(t * 11)) * u)

		for n, b in bichos do
			local d = b.d
			local chega = volta((t - 0.05 * n) / 0.65)
			local k = t * 3.4 + d.f
			local fr = k % 1
			local pulo = math.abs(math.sin(fr * math.pi)) * corre
			local esmaga = 1 - 0.09 * math.max(0, 1 - pulo * 4) * corre
			local x = d.x * abre
			local y = d.y + (1 - chega) * -0.12
			local tam = d.s * (0.35 + 0.65 * chega)
			if d.voa then
				x += 0.035 * math.sin(t * 1.3) * corre
				y += 0.03 * math.sin(t * 2.2 + 1) * corre
				b.a.Rotation = 7 * math.sin(t * 1.3 + 1) * corre
				b.a.Image = PASSO[if t * 2.6 % 1 < 0.5 then 1 else 2]
				poe(b.a, x, y, tam, tam)
			else
				b.a.Rotation = 5 * math.sin(k * math.pi) * corre
				b.a.Image = PASSO[if math.floor(k) % 2 == 0 then 1 else 2]
				poe(b.a, x + treme, y - 0.045 * pulo - 0.02 * impacto, tam * (2 - esmaga), tam * esmaga)
				poe(b.sombra, x, y - 0.012, tam * (0.56 - 0.16 * pulo), tam * 0.07)
				b.sombra.BackgroundTransparency = 0.5 + 0.18 * pulo
			end
			b.a.ImageTransparency = 1 - math.clamp((t - 0.05 * n) / 0.15, 0, 1)
			b.sombra.Visible = d.voa ~= true and t > 0.05 * n + 0.1
		end
		-- a poeira fica para trás: nasce no pé e some na direção do horizonte
		for i, p in poeira do
			local k = (t * 1.5 + i * 0.37) % 1
			local d = TURMA[2 + (i * 3) % 8] or TURMA[2]
			poe(p, d.x * abre + ((i * 7) % 5 - 2) * 0.02, d.y - 0.02 - 0.12 * k, 0.05 + 0.13 * k, 0.05 + 0.13 * k)
			p.ImageTransparency = if calmo or t < 0.7 then 1 else 0.25 + 0.75 * k
			p.Rotation = i * 40 + k * 60
		end
		-- o ovo vai de mão em mão: siri joga, capivara devolve
		do
			local k = t * 0.85
			local ida = k % 1
			local x = if math.floor(k) % 2 == 0 then -0.36 + 0.5 * ida else 0.14 - 0.5 * ida
			local alto = 4 * ida * (1 - ida)
			local tam = 0.17 * volta((t - 0.4) / 0.4)
			poe(ovo, if calmo then -0.26 else x * abre, if calmo then 0.79 else 0.8 - 0.25 * alto, tam, tam)
			ovo.Rotation = if calmo then -12 else k * 360 * (if math.floor(k) % 2 == 0 then 1 else -1)
		end

		local LX = { -0.292, -0.097, 0.092, 0.287 }
		for i, l in letras do
			local e = volta((t - 0.06 * i) / 0.45)
			local cai = (1 - e) * -0.5
			local onda = if c >= BATE then impacto * math.sin((c - BATE) * 16 - (4 - i) * 0.9) else 0
			local esp = impacto * (if i == 4 then 0.24 else 0.05)
			poe(l, LX[i] - 0.06 - impacto * (if i == 4 then 0.05 else 0.02 * i / 4), 0.155 + cai + 0.006 * math.sin(t * 2.4 + i) * corre - 0.03 * onda, 0.32 * (1 - esp), 0.29 * (1 + esp * 0.7))
			l.Rotation = (if i % 2 == 0 then 2 else -2) + 9 * onda - (if i == 4 then 16 * impacto else 0)
		end
		local en = volta((t - 0.3) / 0.45)
		poe(ninho, -0.06 + treme * 1.5, 0.35 + 0.01 * impacto, 0.84 * en, 0.185 * en)
		ninho.Rotation = 1.2 * math.sin(t * 1.7) * corre
		-- a luva recua, dispara, encosta e volta na mola
		local lx = 1.25
		if c >= 0 then
			if c < 0.3 then
				lx = 0.98 + 0.06 * macio(c / 0.3)
			elseif c < BATE then
				lx = 1.04 - 0.4 * ((c - 0.3) / (BATE - 0.3)) ^ 2
			else
				local r = math.clamp((c - BATE) / 0.75, 0, 1)
				lx = 0.64 + 0.34 * macio(r) + 0.02 * math.sin((c - BATE) * 18) * (1 - r)
			end
		elseif calmo then
			lx = 0.78
		end
		poe(luva, lx, 0.17, 0.66, 0.465)
		luva.Rotation = 5 + 2 * math.sin(t * 5) * corre
		local bri = if c >= BATE - 0.02 then math.clamp(1 - (c - BATE) / 0.4, 0, 1) else 0
		poe(estrela, 0.335, 0.15, 0.62 * (1.15 - 0.35 * bri), 0.62 * (1.15 - 0.35 * bri))
		estrela.ImageTransparency = if bri > 0 then 1 - math.min(1, bri * 2.4) else 1
		estrela.Rotation = math.floor(math.max(desde, 0) / CICLO) * 47

		-- trilha embaixo, longe da borda arredondada do celular
		local larg = 0.92
		poe(trilha, 0, 0.945, larg, 0.022)
		cheio.Size = UDim2.new(math.max(anda, 0.02), -6, 1, -6)
		poe(cama, larg / 2 + 0.01, 0.945, 0.15, 0.083)
		poe(rola, -larg / 2 + larg * anda, 0.918 - 0.008 * math.abs(math.sin(t * 9)) * corre, 0.092, 0.09)
		rola.Rotation = anda * larg / (math.pi * 0.07) * 360 % 360
		recado.TextSize = math.floor(0.047 * u + 0.5)
		poe(recado, -larg / 2, 0.892, 0.6, 0.052)
	end
	-- despedida: a luva vem na câmera e, atrás dela, já está o jogo
	function capa.sai(k: number)
		mede()
		if parado then
			raiz.Position = UDim2.fromScale(0, -macio(k))
			return
		end
		local a = math.clamp(k / 0.45, 0, 1)
		local g = 0.7 + 5.4 * a * a * a
		luva.ZIndex = 60
		luva.Rotation = 5 - 20 * a
		-- quem cobre a tela é o couro vermelho, que mora no lado esquerdo da figura
		poe(luva, 0.64 * (1 - a) + 0.82 * a * a, 0.17 + 0.33 * a, 0.66 * g, 0.465 * g)
		if k > 0.45 then
			local b = macio((k - 0.45) / 0.55)
			for _, d in raiz:GetChildren() do
				if d:IsA("GuiObject") and d ~= luva then
					d.Visible = false
				end
			end
			raiz.BackgroundTransparency = 1
			luva.ImageTransparency = b
		end
	end
	mede()
	return capa
end

return CapaViva

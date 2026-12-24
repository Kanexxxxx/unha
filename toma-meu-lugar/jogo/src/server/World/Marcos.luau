--!strict
-- Monta os sete marcos (ver shared/Marcos): aplaina o terreno, põe as peças esculpidas e o corpo invisível delas.
-- As peças que se mexem (fone, tampa, pinguim, disco, sino) têm nome fixo: quem anima é o celular (Controllers/Marcos).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Marcos = require(ReplicatedStorage.Shared.Marcos)
local Gruta = require(script.Parent.Gruta)
local Kit = require(script.Parent.Kit)
local Peca = require(script.Parent.Peca)
local Terreno = require(script.Parent.Terreno)

local Obra = {}
Obra.model = (nil :: any) :: Folder

local V, A, T, rad = Vector3.new, CFrame.Angles, CFrame.new, math.rad
local LISO = Enum.Material.SmoothPlastic

-- botão de perto: quem desenha é o Chamado
local function chama(pai: BasePart, id: string, acao: string, coisa: string, longe: number)
	local p = Instance.new("ProximityPrompt")
	p.Name = "Marco"
	p.ActionText = acao
	p.ObjectText = coisa
	p.HoldDuration = 0
	p.MaxActivationDistance = longe
	p.RequiresLineOfSight = false
	p.Style = Enum.ProximityPromptStyle.Custom
	p:SetAttribute("Marco", id)
	p.Parent = pai
end
local function ponto(m: Model, cf: CFrame, nome: string): Part
	return Kit.part(m, V(1, 1, 1), cf, Color3.new(), LISO, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false, Name = nome })
end

type Monta = (m: Model, f: CFrame, k: number) -> ()
local MONTA: { [string]: Monta } = {}

MONTA.orelhao = function(m: Model, f: CFrame, k: number)
	Peca.poe(m, "mcorelhao", f, k).CanCollide = false
	Peca.poe(m, "mcfone", f * T(0.3 * k, 2.7 * k, -0.1 * k), k, "Fone").CanCollide = false
	Peca.poste(m, f, 0.42 * k, 2.4 * k)
	Peca.corpo(m, V(2.1 * k, 2.2 * k, 1.5 * k), f * T(0, 3.7 * k, 0.5 * k))
	chama(ponto(m, f * T(0, 4.5, -2.4), "Gancho"), "orelhao", "ATENDER", "Orelhão Choco", 11)
	-- ovos de cimento em volta, que servem de banco para quem espera a ligação
	for i = 1, 5 do
		local a = rad(i * 38 + 66)
		Peca.poe(m, "muroovo", f * T(math.sin(a) * 9, -0.1, -math.cos(a) * 9) * A(0, math.pi - a, 0), 0.9)
	end
end

MONTA.pinguim = function(m: Model, f: CFrame, k: number)
	local Q = Marcos.PINGUIM
	local base = f * T(0, 0, Q.CHEGADA + 11)
	Peca.poe(m, "mctoalha", base * T(0, 0.05, 0), 4.2).CanCollide = false
	Peca.poe(m, "mcpinguim", base * T(0, 0.3, 0) * A(0, math.pi, 0), k, "Pinguim").CanCollide = false
	Peca.poste(m, base, 1.75 * k, 6.6 * k)
	-- a pista: cubos de gelo dos dois lados, e as duas linhas
	for i = 0, 6 do
		local z = Q.PARTIDA + i * (Q.CHEGADA - Q.PARTIDA) / 6
		for _, s in { -1, 1 } do
			local t = 0.62 + ((i * 7 + s * 3) % 5) * 0.09
			Peca.poe(m, "cubogelo", f * T(s * (Q.LARG + 2), -0.2, z) * A(0, i * 1.3 + s, 0), t)
		end
	end
	Kit.part(m, V(Q.LARG * 2, 0.12, 1.1), f * T(0, 0.06, Q.PARTIDA), Color3.fromRGB(236, 74, 62), LISO, { CanCollide = false, CastShadow = false, Name = "Linha" })
	for i = 0, 12 do -- chegada quadriculada
		for j = 0, 1 do
			local cor = if (i + j) % 2 == 0 then Color3.fromRGB(34, 40, 62) else Color3.fromRGB(250, 250, 250)
			Kit.part(m, V(2, 0.12, 1), f * T(-Q.LARG + 1 + i * 2, 0.06, Q.CHEGADA + j), cor, LISO, { CanCollide = false, CastShadow = false, Name = "Linha" })
		end
	end
end

MONTA.osso = function(m: Model, f: CFrame, k: number)
	Peca.poe(m, "mccranio", f * T(0, 0.45 * k, -7.5 * k), k * 1.3).CanCollide = false
	Peca.corpo(m, V(2.1 * k, 3.4 * k, 3 * k), f * T(0, 1.9 * k, -7.2 * k))
	Peca.poe(m, "mccauda", f * T(0, 0, 4.6 * k), k).CanCollide = false
	for i, c in Marcos.COSTELAS do
		local at = f * T(0, c[1] * k, c[2] * k)
		local p = Peca.poe(m, "mccostela", at, k * c[3], "Costela" .. i)
		p.CanCollide = false
		p:SetAttribute("Nota", i)
		for _, s in { -1, 1 } do
			-- a ponta de baixo é o que se soca: uma de cada lado
			local alvo = ponto(m, f * T(s * 1.36 * k * c[3], 3.2, c[2] * k), "Osso")
			alvo:SetAttribute("Nota", i)
			alvo:SetAttribute("Raio", 1.2)
			Peca.poste(m, f * T(s * 1.36 * k * c[3], 0, c[2] * k), 0.6, 2 * k)
			-- pedrinha pintada com a cor da nota
			Kit.part(m, V(1.5, 0.5, 1.5), f * T(s * (1.36 * k * c[3] + 2.1), 0.12, c[2] * k) * A(0, i * 0.7, 0), Marcos.CORES[i], LISO, { CastShadow = false, CanCollide = false, Name = "Cor" .. i })
		end
	end
	chama(ponto(m, f * T(0, 3.2, -11.2 * k), "Regente"), "osso", "TOCAR", "Galinhossauro", 13)
end

MONTA.chaleira = function(m: Model, f: CFrame, k: number)
	Peca.poe(m, "mcchaleira", f, k).CanCollide = false
	Peca.poe(m, "mctampa", f * T(0, 2.4 * k, 0), k, "Tampa").CanCollide = false
	Kit.cyl(m, 2.42 * k, 3.1 * k, f * T(0, 1.21 * k, 0) * A(0, 0, rad(90)), Color3.new(), LISO, { Transparency = 1, CastShadow = false, Name = "Corpo" })
	Kit.cyl(m, 0.4 * k, 1.9 * k, f * T(0, 2.62 * k, 0) * A(0, 0, rad(90)), Color3.new(), LISO, { Transparency = 1, CastShadow = false, Name = "Corpo" })
	-- escada de panela: uma sozinha, duas empilhadas, e a tampa
	for _, e in { { 116, 10.2, 1 }, { 62, 8.6, 2 } } do
		local a = rad(e[1])
		for n = 0, e[3] - 1 do
			local at = f * T(math.sin(a) * e[2], n * 3.1 - 0.15, math.cos(a) * e[2]) * A(0, a + n * 0.8, 0)
			Peca.poe(m, "panelona", at, 0.4).CanCollide = false
			Kit.cyl(m, 3.25, 4.4, at * T(0, 1.62, 0) * A(0, 0, rad(90)), Color3.new(), LISO, { Transparency = 1, CastShadow = false, Name = "Corpo" })
		end
	end
	-- a boca do fogão embaixo dela
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		local fogo = Kit.part(m, V(1.1, 2.3 + (i % 3) * 0.4, 0.9), f * T(math.sin(a) * 6, 0.7, math.cos(a) * 6) * A(0, a, 0) * A(0.32, 0, 0), Color3.fromRGB(58, 128, 232), Enum.Material.Neon, { CanCollide = false, CastShadow = false, Transparency = 0.15, Name = "Chama" })
		local gota = Instance.new("SpecialMesh") -- chama em forma de gota, não de tijolo
		gota.MeshType = Enum.MeshType.Sphere
		gota.Parent = fogo
	end
end

MONTA.disco = function(m: Model, f: CFrame, k: number)
	Peca.poe(m, "mcdisco", f * T(0, Marcos.DISCO.ALTO, 0), k, "Disco").CanCollide = false
	-- o milho deitado em roda: um desenho que só se entende do alto
	for i = 0, 39 do
		local a = i / 40 * math.pi * 2
		for _, r in { 8.4, 15.2 } do
			Kit.part(m, V(0.9, 0.12, 2.4), f * T(math.sin(a) * r, 0.05, math.cos(a) * r) * A(0, a + rad(72), 0), if i % 3 == 0 then Color3.fromRGB(226, 190, 92) else Color3.fromRGB(206, 168, 74), Enum.Material.Fabric, { CanCollide = false, CastShadow = false, Name = "Palha" })
		end
	end
	for i = 0, 2 do
		local a = i / 3 * math.pi * 2 + 0.5
		Kit.cyl(m, 0.12, 5, f * T(math.sin(a) * 11.8, 0.05, math.cos(a) * 11.8) * A(0, 0, rad(90)), Color3.fromRGB(214, 178, 82), Enum.Material.Fabric, { CanCollide = false, CastShadow = false, Name = "Palha" })
	end
end

MONTA.jacare = function(m: Model, f: CFrame, k: number)
	Peca.poe(m, "mcjacare", f, k).CanCollide = false
	-- barriga, cabeça e a mandíbula de baixo seguram; a boca fica aberta para entrar
	Peca.corpo(m, V(2.4 * k, 2 * k, 3.4 * k), f * T(0, 1.75 * k, 0.6 * k))
	Peca.corpo(m, V(1.5 * k, 0.4 * k, 3.3 * k), f * T(0, 0.62 * k, -2.7 * k) * A(rad(-20), 0, 0))
	Peca.corpo(m, V(1.6 * k, 0.8 * k, 3.6 * k), f * T(0, 1.3 * k, 3.5 * k) * A(rad(36), 0, 0)) -- o rabo é a rampa
	for _, s in { -1, 1 } do
		Peca.poste(m, f * T(s * 1.25 * k, 0, -0.9 * k), 0.35 * k, 1.2 * k)
		Peca.poste(m, f * T(s * 1.25 * k, 0, 1.2 * k), 0.35 * k, 1.2 * k)
	end
	chama(ponto(m, f * T(0, 3.4 * k, -0.2 * k), "Cabeca"), "jacare", "ESCORREGAR", "Jacaré", 9)
	chama(ponto(m, f * T(0, 1.2 * k, -4.4 * k), "Boca"), "jacare", "ENTRAR", "Jacaré", 10)
end

MONTA.sebo = function(m: Model, f: CFrame, k: number)
	Peca.poe(m, "mcpau", f, k).CanCollide = false
	Peca.poste(m, f, 0.3 * k, 9.6 * k)
	Peca.poe(m, "mcsino", f * T(0, 11.6 * k, 0), k, "Sino").CanCollide = false
	chama(ponto(m, f * T(0, 3.4, 0), "Pe"), "sebo", "SUBIR", "Pau de Sebo", Marcos.SEBO.PEGA)
	-- palha embaixo para quem escorrega, e quatro caixotes de plateia
	Kit.cyl(m, 0.5, 11, f * T(0, 0.1, 0) * A(0, 0, rad(90)), Color3.fromRGB(222, 186, 96), Enum.Material.Fabric, { CanCollide = false, CastShadow = false, Name = "Palha" })
	for i = 0, 3 do
		local a = rad(45 + i * 90)
		Peca.poe(m, "caixote", f * T(math.sin(a) * 11.5, 0, math.cos(a) * 11.5) * A(0, a, 0), 0.85)
	end
end

MONTA.gruta = function(m: Model, f: CFrame, k: number)
	Gruta.cava(f)
	Gruta.monta(m, f, k)
end

-- ninguém planta em cima
function Obra.ocupa(x: number, z: number, r: number): boolean
	for _, m in Marcos.List do
		if (x - m.x) ^ 2 + (z - m.z) ^ 2 < (m.raio + 3 + r) ^ 2 then
			return true
		end
	end
	return false
end

function Obra.build()
	local pasta = Instance.new("Folder")
	pasta.Name = "Marcos"
	for _, def in Marcos.List do
		Terreno.terreiro(def.x, def.z, def.y, def.raio, def.faixa)
		local m = Instance.new("Model")
		m.Name = def.id
		MONTA[def.id](m, Marcos.frame(def), Marcos.K[def.id])
		m.Parent = pasta
	end
	pasta.Parent = Workspace:FindFirstChild("Ilhas") or Workspace
	Obra.model = pasta
end

return Obra

--!strict
-- Cava a Gruta do Eco dentro da serra e põe as peças (forma e regra em shared/Gruta).
-- A montanha é uma casca: em volta do vão a rocha é enchida, senão a parede daria para o vazio de dentro.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Forma = require(ReplicatedStorage.Shared.Gruta)
local Kit = require(script.Parent.Kit)
local Peca = require(script.Parent.Peca)

local Obra = {}

local V, A, T, rad = Vector3.new, CFrame.Angles, CFrame.new, math.rad
local M = Enum.Material
local CELL = 4
local PAREDE = 9 -- rocha garantida em volta do vão

function Obra.cava(f: CFrame)
	local terrain = Workspace.Terrain
	-- caixa do mundo que cobre a gruta inteira
	local lo, hi = V(math.huge, 0, math.huge), V(-math.huge, 0, -math.huge)
	for _, t in Forma.TRECHOS do
		for _, p in { t.a, t.b } do
			local w = f * V(p[1], 0, p[2])
			local r = p[4] + PAREDE + CELL
			lo = V(math.min(lo.X, w.X - r), 0, math.min(lo.Z, w.Z - r))
			hi = V(math.max(hi.X, w.X + r), 0, math.max(hi.Z, w.Z + r))
		end
	end
	local function baixo(v: number): number
		return math.floor(v / CELL) * CELL
	end
	local x0, z0 = baixo(lo.X), baixo(lo.Z)
	local nx, nz = math.ceil((hi.X - x0) / CELL), math.ceil((hi.Z - z0) / CELL)
	local y0 = baixo(f.Position.Y - 24)
	local ny = 15
	local reg = Region3.new(V(x0, y0, z0), V(x0 + nx * CELL, y0 + ny * CELL, z0 + nz * CELL))
	local lido = terrain:ReadVoxelChannels(reg, CELL, { "SolidMaterial", "SolidOccupancy", "LiquidOccupancy" })
	local mats, occ, liq = lido.SolidMaterial, lido.SolidOccupancy, lido.LiquidOccupancy
	for i = 1, nx do
		for k = 1, nz do
			local w = V(x0 + (i - 0.5) * CELL, 0, z0 + (k - 0.5) * CELL)
			local p = f:PointToObjectSpace(w)
			local s, chao, teto, onde = Forma.ar(p.X, p.Z)
			s += (math.noise(w.X / 9, w.Z / 9, 5.3) :: number) * 1.6
			-- o átrio: tira a encosta da frente da cara do gigante, senão só a sobrancelha aparece
			if p.Z < 16 then
				local fora = math.min(15.5 - math.abs(p.X), p.Z + 9)
				if fora > -CELL then
					for j = 1, ny do
						local y = y0 + (j - 0.5) * CELL - f.Position.Y
						if y > 0 then
							local cheio = math.clamp(0.5 - math.min(fora, 27 - y) / CELL, 0, 1)
							occ[i][j][k] = math.min(occ[i][j][k], cheio)
							if occ[i][j][k] < 0.02 then
								mats[i][j][k], occ[i][j][k] = M.Air, 0
							end
						end
					end
				end
				if p.Z < 13 then
					continue
				end
			end
			if s < -PAREDE - 2 then
				continue
			end
			for j = 1, ny do
				local y = y0 + (j - 0.5) * CELL - f.Position.Y
				-- ar da gruta: dentro da parede, acima do chão e abaixo do teto
				local vao = math.min(s + 1.4, teto + 2 - y) -- idem: a rocha desenhada avança para dentro do vão
				local ar = math.clamp(vao / CELL + 0.5, 0, 1)
				local piso = math.clamp((chao - 2 - (y - CELL / 2)) / CELL, 0, 1) -- o Roblox desenha meia célula acima
				local perto = (p.Z > 16 or math.abs(p.X) < 9 or y < 0) and vao > -PAREDE and y > chao - 10
				local antes = occ[i][j][k]
				local novo = antes
				if perto then
					novo = math.max(1 - ar, piso)
				end
				if perto and novo > 0.02 then
					if mats[i][j][k] == M.Air or vao > -6 then
						local pisa = y < chao + 1 and s > -1
						mats[i][j][k] = if pisa then (if string.sub(onde, 1, 5) == "nicho" then M.Pavement else M.Mud) elseif p.Z < 44 and (math.noise(w.X / 13, y / 7, w.Z / 13) :: number) > 0.12 then M.Rock else M.Slate
					end
				elseif perto then
					mats[i][j][k] = M.Air
					novo = 0
				end
				occ[i][j][k] = novo
			end
		end
	end
	terrain:WriteVoxelChannels(reg, CELL, { SolidMaterial = mats, SolidOccupancy = occ, LiquidOccupancy = liq })
end

local ROXO, AZUL = Color3.fromRGB(150, 110, 255), Color3.fromRGB(90, 200, 255)
Obra.TINTA = { Color3.fromRGB(255, 120, 150), Color3.fromRGB(110, 230, 170), Color3.fromRGB(120, 180, 255) } -- a cor de cada túnel

local function pelicula(m: Model, cf: CFrame, k: number, nome: string, cor: Color3): BasePart
	local p = Peca.poe(m, "gtcristal", cf, k * 1.02, nome)
	if p:IsA("MeshPart") then
		p.TextureID = ""
	end
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	p.Material = M.Neon
	p.Color = cor
	p.Transparency = 0.6
	return p
end

-- cristal da parede: nome "Acende" para o celular achar; o atributo Tunel diz a quem ele responde
local function cristal(m: Model, cf: CFrame, k: number, cor: Color3, tunel: number)
	-- duas camadas: a pedra facetada e, por fora, uma película acesa. A película sozinha não teria quina nenhuma
	local pedra = Peca.poe(m, "gtcristal", cf, k, "Cristal")
	pedra.CanCollide, pedra.CastShadow = false, false
	local p = pelicula(m, cf, k, "Acende", cor)
	p:SetAttribute("Tunel", tunel)
end

function Obra.monta(m: Model, f: CFrame, k: number)
	-- a boca: o gigante que ficou preso no bocejo
	Peca.poe(m, "gtboca", f * T(0, -0.5, 16), k, "Boca").CanCollide = false
	for _, s in { -1, 1 } do
		Peca.corpo(m, V(1.15 * k, 3 * k, 2 * k), f * T(s * 2.12 * k, 1.4 * k, 17))
		Peca.poste(m, f * T(s * 1.31 * k, -0.4, 12.6), 0.7, 0.5 * k)
	end
	Peca.corpo(m, V(3.4 * k, 1.5 * k, 2 * k), f * T(0, 3.35 * k, 17.4))
	-- dois cristais de fora: quem passa longe à noite vê a boca acesa
	cristal(m, f * T(-12, -0.4, 7) * A(0, 0.6, 0.1), 1.5, ROXO, 0)
	cristal(m, f * T(12.5, -0.4, 8) * A(0, 2, -0.1), 1.15, AZUL, 0)

	local rng = Random.new(77)
	-- o vão em cada ponto, já em y do marco
	local raio = RaycastParams.new()
	raio.FilterType = Enum.RaycastFilterType.Include
	raio.FilterDescendantsInstances = { Workspace.Terrain }
	-- o teto de verdade, medido na rocha escavada: ninguém dorme pendurado no ar
	local function teto(x: number, z: number): number
		local _, c, t = Forma.ar(x, z)
		local hit = Workspace:Raycast(f * V(x, c + 3, z), V(0, 40, 0), raio)
		return if hit then f:PointToObjectSpace(hit.Position).Y else t
	end
	local function chao(x: number, z: number): number
		local _, c = Forma.ar(x, z)
		return c
	end
	-- puxa a peça para dentro do vão até sair da parede
	local function solta(x: number, z: number): (number, number)
		for _ = 1, 30 do
			if Forma.ar(x, z) >= 1.9 then
				break
			end
			local gx = Forma.ar(x + 0.3, z) - Forma.ar(x - 0.3, z)
			local gz = Forma.ar(x, z + 0.3) - Forma.ar(x, z - 0.3)
			local g = math.max(0.01, math.sqrt(gx * gx + gz * gz))
			x, z = x + gx / g * 0.35, z + gz / g * 0.35
		end
		return x, z
	end
	-- dentes de pedra: em cima no miolo do salão, embaixo só encostados na parede
	for i = 1, 11 do
		local a = i / 11 * math.pi * 2 + 0.3
		local r = if i % 2 == 0 then 6 else 11.5
		local x, z = math.sin(a) * r, 67.5 + math.cos(a) * r
		Peca.poe(m, "gtdente", f * T(x, teto(x, z) + 1.2, z) * A(0, a * 3, 0), rng:NextNumber(1, 1.7), "Dente").CanCollide = false
	end
	for _, q in { { -14.5, 60, 1.5 }, { 14.5, 61, 1.2 }, { -9, 81.5, 1.1 }, { 9.5, 81, 1.4 }, { -9.5, 32, 0.9 }, { 10, 45, 1 } } do
		local x, z = q[1], q[2]
		local at = f * T(x, chao(x, z) - 0.4, z)
		Peca.poe(m, "gtdente", at * A(math.pi, x, 0), q[3], "Dente").CanCollide = false
		Peca.poste(m, at, 0.75 * q[3], 2 * q[3])
	end
	for _, q in { { -3, 24 }, { 1, 39 }, { 4, 53 }, { -20, 79 }, { -33, 88 }, { -2, 91 }, { 0, 106 }, { 21, 80 }, { 31, 92 } } do
		Peca.poe(m, "gtdente", f * T(q[1], teto(q[1], q[2]) + 1, q[2]) * A(0, q[1], 0), rng:NextNumber(0.55, 0.85), "Dente").CanCollide = false
	end

	-- cristais do corredor (roxo e azul) e dos túneis (cada um da sua cor), alternando os lados
	for i, q in { { -11, 26, 1 }, { 2.5, 34, -1 }, { -2.5, 43, 1 }, { 11.5, 50, -1 }, { -16, 70, 1 }, { 16, 66, -1 } } do
		local x, z = solta(q[1], q[2])
		cristal(m, f * T(x, chao(x, z) - 0.2, z) * A(0, i * 1.7, -q[3] * 0.25), 0.8 + (i % 3) * 0.25, if i % 2 == 0 then AZUL else ROXO, 0)
	end
	for n, l in { { { -20, 84 }, { -31, 78.5 }, { -31, 95 } }, { { 5, 88 }, { -9.5, 98 }, { 6, 105 } }, { { 20, 85 }, { 33, 85 }, { 24.5, 94 } } } do
		for i, q in l do
			local x, z = solta(q[1], q[2])
			cristal(m, f * T(x, chao(x, z) - 0.2, z) * A(0, i * 2.3, 0.15), 0.75 + i * 0.12, Obra.TINTA[n], n)
		end
	end
	-- o ninho de cristal no fundo de cada túnel
	for n, at in Forma.NICHOS do
		local base = f * T(at)
		for i = 0, 6 do
			local a = i / 7 * math.pi * 2
			cristal(m, base * T(math.sin(a) * 2.1, -0.3, math.cos(a) * 2.1) * A(0, a, 0) * A(0.42, 0, 0), 1 + (i % 3) * 0.2, Obra.TINTA[n], n)
		end
		Peca.poe(m, "gtcristal", base * T(0, 0.2, 0), 2.1, "Cristal").CanCollide = false
		local nucleo = pelicula(m, base * T(0, 0.2, 0), 2.1, "Nucleo" .. n, Color3.fromRGB(255, 244, 214))
		nucleo:SetAttribute("Raio", 2.4)
		Peca.poste(m, base, 2.3, 3.4)
	end
	-- o ovo de pedra no meio do salão
	local ovo = Peca.poe(m, "gtovo", f * T(Forma.OVO) * T(0, -0.3, 0), 3, "Ovo")
	ovo.CanCollide = false
	ovo:SetAttribute("Raio", 3.8)
	Peca.poste(m, f * T(Forma.OVO), 3.7, 10)
	for i = 1, Forma.ACERTOS do -- crescem no celular de quem acertou
		local a = (i - 2) * 1.05 + math.pi
		local p = pelicula(m, f * T(Forma.OVO) * T(math.sin(a) * 4.7, -0.2, math.cos(a) * 4.7) * A(0, a, 0), 1.7, "Cresce" .. i, Color3.fromRGB(255, 214, 96))
		p.Transparency = 1
	end
	-- lajes pintadas: a do meio ensina a brincadeira sem palavra nenhuma
	for i, q in { { -7.6, 36.5, 62 }, { 12.3, 57.5, 128 }, { -15.2, 61.5, 52 } } do
		local x, z = q[1], q[2]
		local c = f * T(x, chao(x, z) + 0.5, z) * A(0, rad(q[3] + 180 * (if x > 0 then 0 else 1)), 0)
		-- de frente para o meio do corredor
		local meio = f * V(if i == 1 then -2 elseif i == 2 then 3 else 0, 0, if i == 1 then 38 elseif i == 2 then 62 else 67)
		c = CFrame.lookAt(c.Position, V(meio.X, c.Position.Y, meio.Z))
		Peca.poe(m, "gtlaje", c, 2.2, "Laje").CanCollide = false
		local tela = Kit.part(m, V(6.6, 5.1, 0.05), c * T(0, 2.5, -0.16), Color3.new(), M.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false, Name = "Pintura" .. i })
		tela:SetAttribute("Laje", true)
	end
	-- moldes de voo, enterrados bem fundo: o celular copia quando a colônia acorda
	for _, q in { { "Voa", "gtvoa" }, { "AsaE", "gtasae" }, { "AsaD", "gtasad" } } do
		local nome = q[1]
		local p = Peca.poe(m, q[2], f * T(0, -300, 60), 1.15, nome)
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	end
	-- a colônia dormindo no teto do salão
	for i = 1, 9 do
		local a = i / 9 * math.pi * 2
		local r = 3.2 + (i % 3) * 2.3
		local x, z = math.sin(a) * r, 67.5 + math.cos(a) * r
		Peca.poe(m, "gtmorcego", f * T(x, teto(x, z) + 0.2, z) * A(0, a * 2.3, 0), 0.95 + (i % 3) * 0.16, "Morcego" .. i).CanCollide = false
	end
end

return Obra

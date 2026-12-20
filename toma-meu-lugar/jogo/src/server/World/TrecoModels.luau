--!strict
-- Desenho de cada Treco e de cada ovo. Tudo montado em volta da origem, com a base em y = 0 e
-- a cara olhando para -Z. O servidor guarda um molde de cada um em ReplicatedStorage.Moldes
-- (o cliente usa os moldes nos cards e no álbum).
-- Regra: cada Treco tem silhueta própria, olhos grandes e um detalhe engraçado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)

local P = Kit.P
local SP = Enum.Material.SmoothPlastic

local TrecoModels = {}

local function nc(props: Kit.Props?): Kit.Props
	local t: Kit.Props = { CanCollide = false, CanQuery = false, CanTouch = false, Massless = true }
	if props then
		for k, v in props do
			t[k] = v
		end
	end
	return t
end

local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end

local function ball(m: Model, d: number, x: number, y: number, z: number, c: Color3, mat: Enum.Material?): Part
	return Kit.ball(m, d, Vector3.new(x, y, z), c, mat or SP, nc())
end

local function ell(m: Model, size: Vector3, cf: CFrame, c: Color3, mat: Enum.Material?): Part
	return Kit.ellipsoid(m, size, cf, c, mat or SP, nc())
end

local function box(m: Model, size: Vector3, cf: CFrame, c: Color3, mat: Enum.Material?): Part
	return Kit.part(m, size, cf, c, mat or SP, nc())
end

local function cylY(m: Model, h: number, d: number, cf: CFrame, c: Color3, mat: Enum.Material?): Part
	return Kit.cyl(m, h, d, cf * CFrame.Angles(0, 0, math.rad(90)), c, mat or SP, nc())
end

local function tube(m: Model, a: Vector3, b: Vector3, d: number, c: Color3, mat: Enum.Material?): Part
	return Kit.tube(m, a, b, d, c, mat or SP, nc())
end

local function eyes(m: Model, y: number, z: number, spread: number, d: number, tilt: number?, look: Vector2?)
	for _, sx in { -1, 1 } do
		local e = Kit.eye(m, at(sx * spread, y, z) * CFrame.Angles(math.rad(tilt or 0), sx * -0.18, 0), d, look)
		for _, p in e:GetDescendants() do
			if p:IsA("BasePart") then
				p.Massless = true
			end
		end
	end
end

-- sobrancelha brava (barra inclinada)
local function brows(m: Model, y: number, z: number, spread: number, angry: boolean, c: Color3?)
	for _, sx in { -1, 1 } do
		box(m, Vector3.new(spread * 0.9, 0.18, 0.2), at(sx * spread, y, z) * CFrame.Angles(0, 0, sx * (if angry then -0.45 else 0.25)), c or P.Ink)
	end
end

local function mouth(m: Model, y: number, z: number, w: number, open: boolean?)
	if open then
		ell(m, Vector3.new(w, w * 0.6, 0.3), at(0, y, z), P.Ink)
		ell(m, Vector3.new(w * 0.6, w * 0.25, 0.32), at(0, y - w * 0.12, z - 0.02), P.Tomato)
	else
		-- sorriso: três segmentos
		for i = -1, 1 do
			box(m, Vector3.new(w * 0.36, 0.14, 0.12), at(i * w * 0.3, y + math.abs(i) * 0.1, z) * CFrame.Angles(0, 0, i * 0.35), P.Ink)
		end
	end
end

local function cheeks(m: Model, y: number, z: number, spread: number)
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.6, 0.35, 0.12), at(sx * spread, y, z), P.Pink:Lerp(P.Tomato, 0.2))
	end
end

------------------------------------------------------------------------------------------
local B: { [string]: (m: Model) -> () } = {}

B.chinelo = function(m)
	-- sola azul com borda branca, tira em Y, asinhas
	Kit.pillBox(m, Vector3.new(2.4, 0.5, 4.8), at(0, 0.9, 0) * CFrame.Angles(math.rad(-12), 0, 0), 0.24, P.SkyDeep, SP, nc())
	Kit.pillBox(m, Vector3.new(2.5, 0.22, 4.9), at(0, 0.62, 0.05) * CFrame.Angles(math.rad(-12), 0, 0), 0.1, P.White, SP, nc())
	tube(m, Vector3.new(0, 1.2, -1.6), Vector3.new(-1.05, 1.3, 0.6), 0.32, P.White)
	tube(m, Vector3.new(0, 1.2, -1.6), Vector3.new(1.05, 1.3, 0.6), 0.32, P.White)
	ball(m, 0.5, 0, 1.25, -1.6, P.White)
	for _, sx in { -1, 1 } do
		local w = at(sx * 1.6, 1.5, 0.4) * CFrame.Angles(0, 0, sx * 0.5)
		ell(m, Vector3.new(1.8, 0.3, 1.2), w, P.White)
		ell(m, Vector3.new(1.4, 0.28, 0.9), w * CFrame.new(sx * 0.5, 0.25, 0.2) * CFrame.Angles(0, 0, sx * 0.3), P.White)
	end
	eyes(m, 1.7, -0.9, 0.5, 0.7, -60)
	mouth(m, 1.3, -1.95, 0.6)
end

B.coxinha = function(m)
	-- gota: barriga redonda que afina até a pontinha torta (sem empilhar bolas)
	local dough = Color3.fromRGB(236, 160, 70)
	local crust = Color3.fromRGB(204, 120, 44)
	ell(m, Vector3.new(3.6, 3.2, 3.6), at(0, 1.6, 0), dough, Enum.Material.Sand)
	-- o cone: discos finos de largura caindo suave (lê como uma gota lisa)
	for k = 0, 9 do
		local t = k / 9
		local d = 3.3 * (1 - t) ^ 1.25 + 0.25
		cylY(m, 0.36, d, at(t * 0.25, 2.5 + t * 2.1, 0), dough, Enum.Material.Sand)
	end
	ell(m, Vector3.new(0.45, 0.8, 0.45), at(0.35, 4.75, 0) * CFrame.Angles(0, 0, -0.5), crust, Enum.Material.Sand)
	-- farelinhos de empanado espalhados
	local r = Random.new(5)
	for _ = 1, 16 do
		local a = r:NextNumber(0, math.pi * 2)
		local y = r:NextNumber(0.5, 2.6)
		local rad = 1.75 * math.sqrt(math.max(0.1, 1 - ((y - 1.6) / 1.6) ^ 2))
		box(m, Vector3.new(0.22, 0.16, 0.2), at(math.cos(a) * rad, y, math.sin(a) * rad) * CFrame.Angles(a, a * 2, 0), crust)
	end
	eyes(m, 2.2, -1.62, 0.6, 0.8)
	brows(m, 2.8, -1.68, 0.6, true)
	mouth(m, 1.35, -1.72, 0.85, true)
	-- bracinhos cruzados de bravo
	tube(m, Vector3.new(-1.6, 1.4, -0.7), Vector3.new(0.6, 1.0, -1.75), 0.38, dough)
	tube(m, Vector3.new(1.6, 1.4, -0.7), Vector3.new(-0.6, 1.1, -1.85), 0.38, dough)
end

B.paodequeijo = function(m)
	local c = Color3.fromRGB(246, 206, 110)
	ell(m, Vector3.new(3.8, 2.8, 3.6), at(0, 1.4, 0), c, Enum.Material.Sand)
	-- casquinha mais escura em cima
	ell(m, Vector3.new(3, 0.6, 2.8), at(0, 2.6, 0.1), Color3.fromRGB(226, 166, 70), Enum.Material.Sand)
	eyes(m, 1.7, -1.6, 0.7, 0.85)
	cheeks(m, 1.15, -1.72, 1.25)
	mouth(m, 0.95, -1.75, 0.9, true)
	-- fio de queijo esticado saindo da boca
	tube(m, Vector3.new(0.3, 0.9, -1.8), Vector3.new(1.6, 0.4, -2.6), 0.14, P.Paper)
	ball(m, 0.4, 1.6, 0.4, -2.6, P.Paper)
end

B.brigadeiro = function(m)
	local choc = Color3.fromRGB(92, 52, 34)
	-- forminha de papel pregueada
	for i = 0, 15 do
		local a = i / 16 * math.pi * 2
		box(m, Vector3.new(0.75, 1.2, 0.1), at(math.cos(a) * 1.55, 0.6, math.sin(a) * 1.55) * CFrame.Angles(0, -a + math.pi / 2, 0.15 * (if i % 2 == 0 then 1 else -1)), if i % 2 == 0 then P.Pink else P.White)
	end
	cylY(m, 0.3, 3, at(0, 0.15, 0), P.White)
	ball(m, 3.2, 0, 2, 0, choc)
	-- granulado colorido
	local cols = { P.Egg, P.Pink, P.Sky, P.White, P.Turquoise, P.Tomato }
	for i = 1, 30 do
		local a = i * 2.39996
		local yy = 1 - (i / 30) * 1.6
		local r = math.sqrt(1 - yy * yy) * 1.62
		box(m, Vector3.new(0.12, 0.12, 0.38), at(math.cos(a) * r, 2 + yy * 1.62, math.sin(a) * r) * CFrame.Angles(a, a * 0.7, 0), cols[i % #cols + 1])
	end
	eyes(m, 2.3, -1.38, 0.55, 0.7)
	mouth(m, 1.5, -1.5, 0.7)
end

B.ventilador = function(m)
	-- haste e motor de ventilador de teto (o cliente gira as pás: modelo "Blades")
	tube(m, Vector3.new(0, 3.2, 0), Vector3.new(0, 5.2, 0), 0.3, P.Chrome, Enum.Material.Metal)
	cylY(m, 0.4, 1.2, at(0, 5.2, 0), P.Chrome, Enum.Material.Metal)
	ell(m, Vector3.new(2.4, 1.7, 2.4), at(0, 2.6, 0), P.Paper)
	cylY(m, 0.4, 2.5, at(0, 2.2, 0), P.WoodDark, Enum.Material.Wood)
	local blades = Kit.model(m, "Blades")
	local hub = cylY(blades, 0.3, 1, at(0, 2.05, 0), P.Chrome, Enum.Material.Metal)
	for i = 0, 3 do
		local a = i * math.pi / 2
		box(blades, Vector3.new(0.12, 0.08, 3.6), at(0, 2.0, 0) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -2.4) * CFrame.Angles(0, 0, 0.18), P.WoodLight, Enum.Material.Wood).Size = Vector3.new(1.1, 0.1, 3.4)
	end
	blades.PrimaryPart = hub
	-- lustre embaixo (cúpula) com cara
	ell(m, Vector3.new(1.6, 1.1, 1.6), at(0, 1.2, 0), P.Egg, Enum.Material.Glass)
	eyes(m, 2.7, -1.05, 0.48, 0.62, 0, Vector2.new(0.6, 0.4))
	mouth(m, 2.15, -1.12, 0.5, true)
	-- tontura: estrelinhas
	for i = 0, 2 do
		local a = i * 2.1
		ball(m, 0.35, math.cos(a) * 1.4, 4.2, math.sin(a) * 1.4, P.Egg, Enum.Material.Neon)
	end
	box(m, Vector3.new(0.1, 0.1, 0.1), at(0, 0, 0), P.White).Transparency = 1
end

B.panela = function(m)
	cylY(m, 2.2, 3.4, at(0, 1.2, 0), P.Chrome, Enum.Material.Metal)
	cylY(m, 0.3, 3.6, at(0, 2.4, 0), P.Steel, Enum.Material.Metal)
	ell(m, Vector3.new(3.2, 0.8, 3.2), at(0, 2.6, 0), P.Chrome, Enum.Material.Metal)
	-- cabos pretos
	box(m, Vector3.new(2.6, 0.5, 0.7), at(2.4, 2.4, 0), P.Ink, Enum.Material.Plastic)
	box(m, Vector3.new(1.2, 0.5, 0.7), at(-2, 1.8, 0), P.Ink, Enum.Material.Plastic)
	-- pino da válvula que gira (o cliente gira o modelo "Valve")
	local valve = Kit.model(m, "Valve")
	local v = cylY(valve, 0.6, 0.7, at(0, 3.25, 0), P.Ink, Enum.Material.Metal)
	box(valve, Vector3.new(0.9, 0.18, 0.18), at(0, 3.5, 0), P.Ink, Enum.Material.Metal)
	valve.PrimaryPart = v
	eyes(m, 1.6, -1.75, 0.6, 0.8)
	brows(m, 2.15, -1.78, 0.6, true)
	mouth(m, 0.75, -1.72, 0.9, true)
	-- vapor (o cliente solta fumaça daqui)
	local steam = box(m, Vector3.new(0.2, 0.2, 0.2), at(0, 3.8, 0), P.White)
	steam.Name = "Steam"
	steam.Transparency = 1
end

B.orelhao = function(m)
	-- poste, aparelho e a concha laranja de orelhão
	cylY(m, 2.4, 0.4, at(0, 1.2, 0.8), P.Graphite, Enum.Material.Metal)
	cylY(m, 0.3, 1.6, at(0, 0.15, 0.8), P.Graphite, Enum.Material.Metal)
	local shell = Color3.fromRGB(255, 150, 40)
	ell(m, Vector3.new(3.4, 4, 3), at(0, 3.6, 0.6), shell)
	ell(m, Vector3.new(2.2, 2.4, 1.2), at(0, 3.1, -0.55), Color3.fromRGB(255, 196, 120)) -- interior claro (abertura para a frente)
	Kit.pillBox(m, Vector3.new(1.1, 1.6, 0.5), at(0, 3.0, -1.05), 0.15, P.Steel, Enum.Material.Metal, nc())
	-- teclado
	for ix = -1, 1 do
		for iy = 0, 2 do
			box(m, Vector3.new(0.22, 0.18, 0.1), at(ix * 0.3, 2.65 + iy * 0.28, -1.32), P.White)
		end
	end
	-- fone fora do gancho, pendurado no fio enrolado
	Kit.pillBox(m, Vector3.new(0.4, 1.4, 0.4), at(0.95, 2.6, -1.4) * CFrame.Angles(0, 0, 0.5), 0.15, P.Ink, SP, nc())
	for k = 0, 5 do
		ball(m, 0.18, 0.4 + k * 0.08, 2.9 - k * 0.18, -1.32, P.Ink)
	end
	-- olhos na concha, olhando de lado (fofoca)
	for _, sx in { -1, 1 } do
		local e = Kit.eye(m, at(sx * 0.7, 5.2, -0.65) * CFrame.Angles(math.rad(-25), sx * -0.2, 0), 0.75, Vector2.new(0.8, 0))
		for _, p in e:GetDescendants() do
			if p:IsA("BasePart") then
				p.Massless = true
			end
		end
	end
	-- "trim trim": dois risquinhos
	for _, sx in { -1, 1 } do
		box(m, Vector3.new(0.12, 0.6, 0.12), at(sx * 2.1, 5.2, 0) * CFrame.Angles(0, 0, sx * -0.5), P.Ink)
	end
end

B.galinha = function(m)
	ell(m, Vector3.new(2.8, 2.6, 3.4), at(0, 2.3, 0.2), P.White)
	ball(m, 1.9, 0, 3.8, -1, P.White)
	-- crista e barbela
	for i = -1, 1 do
		ball(m, 0.6, 0, 4.85 + (1 - math.abs(i)) * 0.15, -1 + i * 0.35, P.Tomato)
	end
	ell(m, Vector3.new(0.4, 0.7, 0.3), at(0, 3.1, -1.85), P.Tomato)
	-- bico
	Kit.wedge(m, Vector3.new(0.5, 0.35, 0.7), at(0, 3.6, -2.1), P.Egg, SP, nc())
	-- rabo
	for i = -1, 1 do
		ell(m, Vector3.new(0.4, 1.4, 0.8), at(i * 0.3, 3.2, 2) * CFrame.Angles(-0.4, 0, i * 0.3), P.White)
	end
	-- asas
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.4, 1.4, 2), at(sx * 1.45, 2.4, 0.3) * CFrame.Angles(0, 0, sx * -0.2), P.Paper)
	end
	-- pernas e botinas marrons
	local boot = Color3.fromRGB(120, 72, 40)
	for _, sx in { -0.6, 0.6 } do
		tube(m, Vector3.new(sx, 1.3, 0.2), Vector3.new(sx, 0.7, 0.1), 0.25, P.Egg)
		Kit.pillBox(m, Vector3.new(0.8, 0.7, 1.3), at(sx, 0.35, -0.1), 0.25, boot, Enum.Material.Leather, nc())
		box(m, Vector3.new(0.85, 0.15, 1.35), at(sx, 0.08, -0.1), P.Ink, Enum.Material.Rubber)
	end
	eyes(m, 4, -1.7, 0.42, 0.55, 0, Vector2.new(0, 0.3))
end

B.calhambeque = function(m)
	local c = Color3.fromRGB(110, 200, 120)
	-- carroceria redonda + capô e teto
	ell(m, Vector3.new(3.2, 1.9, 5.2), at(0, 1.55, 0), c)
	ell(m, Vector3.new(2.7, 1.8, 2.8), at(0, 2.5, 0.5), c)
	-- vidros com olhos (o para-brisa é a cara)
	ell(m, Vector3.new(2.2, 1.1, 0.2), at(0, 2.75, -0.85) * CFrame.Angles(-0.5, 0, 0), P.Sky, Enum.Material.Glass)
	eyes(m, 2.8, -1.0, 0.55, 0.7, -30)
	-- faróis redondos e para-choque cromado
	for _, sx in { -1, 1 } do
		cylY(m, 0.2, 0.8, at(sx * 0.95, 1.6, -2.55) * CFrame.Angles(math.rad(90), 0, 0), P.Egg, Enum.Material.Neon)
		cylY(m, 0.5, 1, at(sx * 0.95, 1.6, -2.4) * CFrame.Angles(math.rad(90), 0, 0), P.Chrome, Enum.Material.Metal)
	end
	box(m, Vector3.new(3, 0.3, 0.3), at(0, 0.95, -2.6), P.Chrome, Enum.Material.Metal)
	mouth(m, 1.3, -2.62, 0.9)
	-- rodas
	for _, sx in { -1.45, 1.45 } do
		for _, sz in { -1.6, 1.6 } do
			Kit.cyl(m, 0.6, 1.3, at(sx, 0.65, sz), P.Ink, Enum.Material.Rubber, nc())
			Kit.cyl(m, 0.62, 0.6, at(sx, 0.65, sz), P.Chrome, Enum.Material.Metal, nc())
		end
	end
	-- fumacinha do escapamento
	ball(m, 0.6, 0.8, 0.9, 2.8, P.Paper)
	ball(m, 0.45, 1.1, 1.3, 3.2, P.Paper)
end

B.capivara = function(m)
	local fur = Color3.fromRGB(150, 98, 62)
	local furDark = Color3.fromRGB(118, 74, 46)
	ell(m, Vector3.new(3.2, 2.6, 4.6), at(0, 1.8, 0.3), fur)
	-- cabeça quadradona
	Kit.pillBox(m, Vector3.new(2.2, 2, 2.6), at(0, 2.8, -1.8), 0.7, fur, SP, nc())
	ell(m, Vector3.new(1.9, 1.3, 1.2), at(0, 2.4, -2.9), furDark)
	for _, sx in { -0.35, 0.35 } do
		ball(m, 0.25, sx, 2.6, -3.5, P.Ink)
	end
	-- orelhinhas
	for _, sx in { -0.8, 0.8 } do
		ball(m, 0.5, sx, 3.85, -1.3, furDark)
	end
	-- óculos escuros redondos
	for _, sx in { -1, 1 } do
		cylY(m, 0.15, 0.85, at(sx * 0.55, 3.25, -3.12) * CFrame.Angles(math.rad(90), 0, 0), P.Ink)
	end
	box(m, Vector3.new(0.5, 0.1, 0.1), at(0, 3.3, -3.15), P.Gold, Enum.Material.Metal)
	-- laranja na cabeça (a capivara mais calma do mundo)
	ball(m, 1, 0, 4.2, -1.9, P.Mango)
	ell(m, Vector3.new(0.4, 0.15, 0.25), at(0.1, 4.75, -1.9), P.Leaf)
	-- patinhas
	for _, sx in { -1, 1 } do
		for _, sz in { -0.9, 1.5 } do
			cylY(m, 0.9, 0.7, at(sx, 0.45, sz), furDark)
		end
	end
end

B.tucano = function(m)
	ell(m, Vector3.new(2.4, 3.2, 2.4), at(0, 2, 0.2), P.Ink)
	ell(m, Vector3.new(1.6, 1.8, 0.6), at(0, 2.3, -0.9), P.White)
	ball(m, 1.9, 0, 3.9, -0.1, P.Ink)
	-- bicão laranja degradê (três partes)
	ell(m, Vector3.new(1, 1.1, 2.4), at(0, 3.7, -1.9) * CFrame.Angles(0.15, 0, 0), P.Mango)
	ell(m, Vector3.new(0.7, 0.8, 1.2), at(0, 3.6, -3) * CFrame.Angles(0.3, 0, 0), P.Tomato)
	ell(m, Vector3.new(0.9, 0.4, 1.6), at(0, 3.25, -1.9), P.Egg)
	-- olho com aro azul
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(0.2, 0.9, 0.9), at(sx * 0.9, 4.1, -0.4), P.Sky)
		ball(m, 0.4, sx * 0.98, 4.1, -0.45, P.Ink)
	end
	-- fone de ouvido (DJ)
	tube(m, Vector3.new(-1, 4.1, 0.1), Vector3.new(0, 5, 0.1), 0.25, P.Tomato)
	tube(m, Vector3.new(1, 4.1, 0.1), Vector3.new(0, 5, 0.1), 0.25, P.Tomato)
	for _, sx in { -1, 1 } do
		cylY(m, 0.5, 1, at(sx * 1.05, 4, 0.1) * CFrame.Angles(0, 0, math.rad(90)), P.Graphite)
	end
	-- pés e caixinha de som
	for _, sx in { -0.5, 0.5 } do
		ell(m, Vector3.new(0.5, 0.3, 0.9), at(sx, 0.4, -0.2), P.Sky)
	end
	Kit.pillBox(m, Vector3.new(1.4, 1, 1), at(1.8, 0.5, -0.6), 0.2, P.Graphite, SP, nc())
	cylY(m, 0.1, 0.7, at(1.8, 0.5, -1.12) * CFrame.Angles(math.rad(90), 0, 0), P.Tomato, Enum.Material.Neon)
end

B.saci = function(m)
	local skin = Color3.fromRGB(120, 72, 44)
	local pj = P.Sky
	-- uma perna só, de pantufa
	tube(m, Vector3.new(0, 0.7, 0), Vector3.new(0, 2.1, 0), 0.8, pj)
	ell(m, Vector3.new(1, 0.7, 1.6), at(0, 0.35, -0.2), P.Pink)
	ball(m, 0.4, 0, 0.75, -0.95, P.White)
	-- corpo de pijama listrado
	cylY(m, 2.2, 2, at(0, 3.1, 0), pj)
	for i = 0, 3 do
		cylY(m, 0.18, 2.05, at(0, 2.2 + i * 0.55, 0), P.White)
	end
	-- bracinhos pulando
	tube(m, Vector3.new(-1, 3.8, 0), Vector3.new(-1.9, 4.8, -0.3), 0.45, pj)
	tube(m, Vector3.new(1, 3.8, 0), Vector3.new(1.9, 4.8, -0.3), 0.45, pj)
	ball(m, 0.55, -1.95, 4.9, -0.3, skin)
	ball(m, 0.55, 1.95, 4.9, -0.3, skin)
	-- cabeça e gorro vermelho caído
	ball(m, 2, 0, 5, 0, skin)
	ell(m, Vector3.new(2, 1, 2), at(0, 5.9, 0.1), P.Tomato)
	tube(m, Vector3.new(0, 6.2, 0.1), Vector3.new(0.6, 7, 0.9), 0.7, P.Tomato)
	ball(m, 0.5, 0.7, 7, 1.05, P.White)
	eyes(m, 5.15, -0.82, 0.38, 0.55)
	mouth(m, 4.55, -0.92, 0.6)
	-- redemoinho em volta (o cliente gira)
	local swirl = Kit.model(m, "Swirl")
	local core = ball(swirl, 0.1, 0, 1.2, 0, P.White)
	core.Transparency = 1
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		ell(swirl, Vector3.new(0.9, 0.12, 0.3), at(math.cos(a) * 1.6, 0.6 + i * 0.25, math.sin(a) * 1.6) * CFrame.Angles(0, -a, 0.3), P.White, Enum.Material.Neon).Transparency = 0.4
	end
	swirl.PrimaryPart = core
end

B.boto = function(m)
	local pink = Color3.fromRGB(255, 160, 190)
	ell(m, Vector3.new(2.6, 2.4, 4.6), at(0, 1.8, 0.4) * CFrame.Angles(-0.3, 0, 0), pink)
	ell(m, Vector3.new(1.9, 1.9, 2), at(0, 3, -1.2), pink)
	-- focinho comprido
	ell(m, Vector3.new(0.7, 0.6, 2), at(0, 2.7, -2.7) * CFrame.Angles(0.2, 0, 0), pink:Lerp(P.Tomato, 0.15))
	-- nadadeiras
	for _, sx in { -1, 1 } do
		ell(m, Vector3.new(1.6, 0.3, 0.9), at(sx * 1.4, 1.6, -0.4) * CFrame.Angles(0, sx * 0.4, sx * -0.6), pink)
	end
	-- rabo em pé
	ell(m, Vector3.new(0.5, 1.4, 0.9), at(0, 1.4, 2.6) * CFrame.Angles(0.6, 0, 0), pink)
	ell(m, Vector3.new(2, 0.3, 0.8), at(0, 0.8, 3.1), pink)
	-- boné virado para trás
	ell(m, Vector3.new(2, 0.9, 2), at(0, 3.85, -1.1), P.Tomato)
	box(m, Vector3.new(1.4, 0.15, 1.2), at(0, 3.6, -0.1) * CFrame.Angles(-0.25, 0, 0), P.Tomato)
	ball(m, 0.3, 0, 4.3, -1.1, P.White)
	eyes(m, 3.2, -2.05, 0.55, 0.6)
	-- colar de conchinhas
	for i = 0, 6 do
		local a = math.rad(-60 + i * 20)
		ball(m, 0.25, math.sin(a) * 1.05, 2.25, -1.1 - math.cos(a) * 0.6, P.Paper)
	end
end

B.caixadagua = function(m)
	cylY(m, 3, 3.8, at(0, 2.3, 0), P.SkyDeep)
	cylY(m, 0.3, 4.1, at(0, 3.9, 0), P.Sky)
	cylY(m, 0.6, 1.8, at(0, 4.3, 0), P.Sky)
	for _, y in { 1.4, 3 } do
		cylY(m, 0.15, 3.9, at(0, y, 0), P.Sky)
	end
	-- perninhas de tijolo
	for _, sx in { -1, 1 } do
		box(m, Vector3.new(0.6, 0.8, 0.6), at(sx * 1.2, 0.4, 0), P.Tile, Enum.Material.Brick)
	end
	eyes(m, 2.7, -1.85, 0.7, 0.9)
	brows(m, 3.4, -1.88, 0.65, false)
	mouth(m, 1.75, -1.9, 1)
	-- gota d'água na cabeça e respingos
	ell(m, Vector3.new(0.5, 0.75, 0.5), at(0.9, 4.9, 0), P.Water, Enum.Material.Glass)
	ball(m, 0.3, -1.4, 4.5, 0.4, P.Water, Enum.Material.Glass)
end

B.mula = function(m)
	local coat = Color3.fromRGB(70, 50, 44)
	ell(m, Vector3.new(2.4, 2.4, 4.2), at(0, 2.8, 0.2), coat)
	-- pescoço sem cabeça... com fogo no lugar
	tube(m, Vector3.new(0, 3.4, -1.3), Vector3.new(0, 4.6, -2.1), 1.2, coat)
	local fire = ell(m, Vector3.new(1.3, 1.5, 1.3), at(0, 4.95, -2.3), P.Tomato, Enum.Material.Neon)
	fire.Name = "Fire"
	fire.Transparency = 0.15
	ell(m, Vector3.new(0.8, 1.5, 0.8), at(0, 5.5, -2.3), P.Mango, Enum.Material.Neon).Transparency = 0.2
	ell(m, Vector3.new(0.4, 0.9, 0.4), at(0, 5.95, -2.3), P.Egg, Enum.Material.Neon).Transparency = 0.25
	ell(m, Vector3.new(0.45, 1, 0.45), at(0.45, 5.35, -2.1) * CFrame.Angles(0, 0, -0.4), P.Mango, Enum.Material.Neon).Transparency = 0.25
	-- crina de fogo
	for i = 0, 3 do
		ell(m, Vector3.new(0.3, 0.9, 0.5), at(0, 4.1 - i * 0.2, -1 + i * 0.5) * CFrame.Angles(-0.4, 0, 0), P.Mango, Enum.Material.Neon)
	end
	-- pernas com ferradura dourada
	for _, sx in { -0.75, 0.75 } do
		for _, sz in { -1.2, 1.4 } do
			tube(m, Vector3.new(sx, 2, sz), Vector3.new(sx, 0.4, sz), 0.6, coat)
			cylY(m, 0.25, 0.75, at(sx, 0.15, sz), P.Gold, Enum.Material.Metal)
		end
	end
	-- rabo de fogo
	tube(m, Vector3.new(0, 3.2, 2.2), Vector3.new(0, 2.2, 3.1), 0.4, P.Mango, Enum.Material.Neon)
	-- não tem olhos (não tem cabeça!), mas tem uma gravatinha borboleta
	ell(m, Vector3.new(0.6, 0.4, 0.2), at(-0.3, 3.7, -1.9), P.Lilac)
	ell(m, Vector3.new(0.6, 0.4, 0.2), at(0.3, 3.7, -1.9), P.Lilac)
	ball(m, 0.25, 0, 3.7, -1.95, P.Pink)
end

B.curupira = function(m)
	local skin = Color3.fromRGB(196, 132, 92)
	local leaf = P.Leaf
	-- pés virados para trás (dedões apontam para +Z)
	for _, sx in { -0.45, 0.45 } do
		tube(m, Vector3.new(sx, 0.4, 0), Vector3.new(sx, 1.7, 0), 0.55, skin)
		ell(m, Vector3.new(0.7, 0.45, 1.3), at(sx, 0.25, 0.45), skin)
	end
	-- roupa de folhas
	cylY(m, 1.8, 1.9, at(0, 2.6, 0), leaf)
	for i = 0, 9 do
		local a = i / 10 * math.pi * 2
		ell(m, Vector3.new(0.6, 1, 0.2), at(math.cos(a) * 0.95, 1.7, math.sin(a) * 0.95) * CFrame.Angles(0, -a + math.pi / 2, 0.2), if i % 2 == 0 then leaf else P.LeafDeep)
	end
	tube(m, Vector3.new(-0.9, 3.2, 0), Vector3.new(-1.6, 2.3, -0.4), 0.4, skin)
	tube(m, Vector3.new(0.9, 3.2, 0), Vector3.new(1.7, 3.9, -0.3), 0.4, skin)
	ball(m, 2.2, 0, 4.4, 0, skin)
	-- cabelo de fogo
	local hair = Kit.model(m, "Hair")
	local h0 = ball(hair, 1.8, 0, 5.4, 0.3, P.Mango, Enum.Material.Neon)
	for i = 0, 6 do
		local a = i / 7 * math.pi * 2
		ell(hair, Vector3.new(0.5, 1.4, 0.5), at(math.cos(a) * 0.7, 5.9, math.sin(a) * 0.7 + 0.3) * CFrame.Angles(math.sin(a) * 0.4, 0, -math.cos(a) * 0.4), if i % 2 == 0 then P.Tomato else P.Egg, Enum.Material.Neon)
	end
	hair.PrimaryPart = h0
	eyes(m, 4.55, -0.95, 0.42, 0.62)
	mouth(m, 3.9, -1.05, 0.6)
	cheeks(m, 4.05, -0.95, 0.75)
end

------------------------------------------------------------------------------------------
-- Ovo: casca com pintinhas, faixa da raridade, rachaduras (o cliente mostra conforme choca)
------------------------------------------------------------------------------------------
local EGG_STYLE: { [string]: { shell: Color3, spots: Color3, mat: Enum.Material } } = {
	comum = { shell = P.Paper, spots = Color3.fromRGB(214, 190, 150), mat = SP },
	raro = { shell = Color3.fromRGB(150, 210, 255), spots = Color3.fromRGB(64, 150, 255), mat = SP },
	epico = { shell = Color3.fromRGB(196, 150, 255), spots = Color3.fromRGB(130, 60, 230), mat = SP },
	lendario = { shell = Color3.fromRGB(255, 214, 90), spots = Color3.fromRGB(255, 150, 30), mat = Enum.Material.Foil },
	mitico = { shell = Color3.fromRGB(255, 120, 170), spots = Color3.fromRGB(120, 230, 255), mat = Enum.Material.Glass },
}

function TrecoModels.egg(rarity: string): Model
	local m = Instance.new("Model")
	m.Name = "Ovo"
	local st = EGG_STYLE[rarity] or EGG_STYLE.comum
	local shell = Kit.ellipsoid(m, Vector3.new(2.6, 3.3, 2.6), at(0, 1.65, 0), st.shell, st.mat, nc({ Name = "Shell" }))
	if rarity == "mitico" then
		shell.Transparency = 0.15
		shell.Reflectance = 0.2
	end
	local rng = Random.new(#rarity * 97)
	for i = 1, 9 do
		local a = rng:NextNumber(0, math.pi * 2)
		local yy = rng:NextNumber(-0.6, 0.7)
		local r = math.sqrt(1 - yy * yy)
		local p = Vector3.new(math.cos(a) * 1.28 * r, 1.65 + yy * 1.62, math.sin(a) * 1.28 * r)
		local s = rng:NextNumber(0.3, 0.55)
		Kit.ellipsoid(m, Vector3.new(s, s, 0.12), CFrame.lookAt(p, Vector3.new(0, p.Y, 0)), st.spots, SP, nc())
	end
	-- faixa em ziguezague no meio
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		local p = Vector3.new(math.cos(a) * 1.3, 1.6 + (if i % 2 == 0 then 0.18 else -0.18), math.sin(a) * 1.3)
		Kit.part(m, Vector3.new(0.75, 0.22, 0.1), CFrame.lookAt(p, Vector3.new(0, p.Y, 0)) * CFrame.Angles(0, 0, if i % 2 == 0 then 0.45 else -0.45), st.spots, SP, nc())
	end
	-- base invisível no chão (o ovo fica em pé, não enterrado)
	local core = Kit.part(m, Vector3.new(1, 0.2, 1), at(0, 0.1, 0), P.White, SP, nc({ Name = "Core", Transparency = 1 }))
	m.PrimaryPart = core
	m:SetAttribute("Rarity", rarity)
	return m
end

function TrecoModels.build(id: string): Model
	local m = Instance.new("Model")
	m.Name = id
	local builder = B[id]
	if builder then
		builder(m)
	else
		ball(m, 3, 0, 1.5, 0, P.Pink)
	end
	-- base invisível (âncora) no chão, centro do Treco
	local core = Kit.part(m, Vector3.new(1, 0.2, 1), at(0, 0.1, 0), P.White, SP, nc({ Name = "Core", Transparency = 1 }))
	m.PrimaryPart = core
	m:SetAttribute("TrecoId", id)
	return m
end

-- Moldes para o cliente (cards, álbum): um de cada Treco e um ovo de cada raridade
function TrecoModels.publishTemplates(ids: { string })
	local old = ReplicatedStorage:FindFirstChild("Moldes")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "Moldes"
	for _, id in ids do
		local t = TrecoModels.build(id)
		t.Parent = folder
	end
	for _, r in Config.Eggs.Rarities do
		local e = TrecoModels.egg(r.id)
		e.Name = "Ovo_" .. r.id
		e.Parent = folder
	end
	folder.Parent = ReplicatedStorage
end

return TrecoModels

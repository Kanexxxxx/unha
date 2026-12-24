--!strict
-- O arraial da quermesse, num canto livre do quintal: carroça do ovo, tacho da sorte com a galinha
-- que bica os pinos, roda de carro de boi com o Boi Estrela que lambe, três moringas de barro com cara, fogueira e bandeirinha. Só monta; quem manda é
-- Systems/Quermesse.

local Kit = require(script.Parent.Kit)
local TrecoModels = require(script.Parent.TrecoModels)

local M = Enum.Material

export type Info = {
	model: Model,
	center: CFrame,
	stall: Vector3,
	nests: { CFrame }, -- onde pousa cada ovo à venda
	wheels: { [string]: Vector3 },
	pots: { [string]: Vector3 },
}

local Arraial = {}

local ANGLE = math.rad(292.5)
local RADIUS = 78
local FLOOR = 2 -- o gramado do quintal

local BAND = { Color3.fromRGB(214, 62, 50), Color3.fromRGB(244, 190, 40), Color3.fromRGB(47, 105, 178), Color3.fromRGB(70, 152, 78), Color3.fromRGB(226, 104, 150) }

local function put(parent: Instance, key: string, base: CFrame, k: number, name: string): MeshPart?
	local mp, cf = TrecoModels.meshClone("ilha_" .. key)
	if not mp or not cf then
		return nil
	end
	mp.Size *= k
	mp.CFrame = base * CFrame.new(cf.Position * k) * cf.Rotation
	mp.Name = name
	mp.CastShadow = true
	mp.Parent = parent
	return mp
end

local function wall(parent: Instance, size: Vector3, cf: CFrame)
	Kit.part(parent, size, cf, Color3.new(), M.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "Bloqueio" })
end

local function prompt(parent: Instance, name: string, action: string, object: string, reach: number)
	local p = Instance.new("ProximityPrompt")
	p.Name = name
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = 0
	p.MaxActivationDistance = reach
	p.RequiresLineOfSight = false
	p.Style = Enum.ProximityPromptStyle.Custom -- quem desenha é o Chamado
	p.Parent = parent
end

-- fio com barriga e bandeirinha de recorte: retângulo de papel com o bico cortado embaixo
local function string_(parent: Instance, a: Vector3, b: Vector3, sag: number, shift: number)
	local n = math.max(6, math.floor((b - a).Magnitude / 2.4))
	local prev = a
	for i = 1, n do
		local t = i / n
		local p = a:Lerp(b, t) - Vector3.new(0, sag * 4 * t * (1 - t), 0)
		Kit.tube(parent, prev, p, 0.08, Color3.fromRGB(236, 230, 212), M.SmoothPlastic, { CanCollide = false, CastShadow = false })
		local mid = (prev + p) / 2
		local dir = (p - prev) * Vector3.new(1, 0, 1)
		if dir.Magnitude > 0.1 then
			local cf = CFrame.lookAt(mid, mid + dir)
			local color = BAND[(i + shift) % #BAND + 1]
			local flag = Kit.part(parent, Vector3.new(0.05, 1.05, 1.5), cf * CFrame.new(0, -0.55, 0), color, M.SmoothPlastic, { CanCollide = false, CastShadow = false })
			flag:SetAttribute("Bandeira", true)
			for _, s in { 1, -1 } do
				local tip = Kit.wedge(parent, Vector3.new(0.05, 0.7, 0.75), cf * CFrame.new(0, -1.42, s * 0.375) * CFrame.Angles(0, if s > 0 then 0 else math.pi, math.pi), color, M.SmoothPlastic, { CanCollide = false, CastShadow = false })
				tip.CanTouch = false
			end
		end
		prev = p
	end
end

function Arraial.build(root: Instance): Info
	local m = Kit.model(root, "Quermesse")
	local at = Vector3.new(math.cos(ANGLE) * RADIUS, FLOOR, math.sin(ANGLE) * RADIUS)
	local base = CFrame.lookAt(at, Vector3.new(0, FLOOR, 0)) -- frente (-Z) para o meio do quintal
	local info: Info = { model = m, center = base, stall = Vector3.zero, nests = {}, wheels = {}, pots = {} }

	-- carroça do ovo, à esquerda de quem chega
	local k = 1.75
	local cart = base * CFrame.new(12.5, -0.1, 0.5) * CFrame.Angles(0, math.rad(24), 0)
	put(m, "carroca", cart, k, "Carroca")
	wall(m, Vector3.new(6.2 * k, 2.1 * k, 2.8 * k), cart * CFrame.new(0, 1.05 * k, 0))
	for i, x in { 1.95, 0, -1.95 } do
		info.nests[i] = cart * CFrame.new(x * k, 2.1 * k, -0.25 * k)
	end
	local counter = Kit.part(m, Vector3.new(5 * k, 2, 0.4), cart * CFrame.new(0, 2 * k, -1.5 * k), Color3.new(), M.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, Name = "Balcao" })
	prompt(counter, "Quermesse_ovo", "Ver os ovos", "Carroça do Ovo", 12)
	info.stall = counter.Position

	-- as duas rodas: pé, disco que gira no eixo e cabeça que mexe no pescoço (quem anima é o cliente)
	local function roda(id: string, stand: CFrame, pe: string, disco: string, cabeca: string, z: number, pescoco: Vector3, meia: number, nome: string)
		local k = 1.5
		put(m, pe, stand, k, "Cavalete_" .. id)
		local hub = stand * CFrame.new(0, 5 * k, z * k)
		local w = Instance.new("Model")
		w.Name = "Roda_" .. id
		local q = k * 1.1
		local disc = put(w, disco, hub * CFrame.new(0, -4 * q, 0), q, "Disco")
		local head = put(w, cabeca, stand, k, "Cabeca")
		local face = Kit.part(w, Vector3.new(6 * q, 6 * q, 0.05), hub * CFrame.new(0, 0, -0.27 * q), Color3.new(1, 1, 1), M.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, Name = "Face" })
		w:SetAttribute("Eixo", hub)
		w:SetAttribute("Pescoco", stand * CFrame.new(pescoco * k))
		w:SetAttribute("Pe", stand)
		w.Parent = m
		for _, d in { disc, head } do
			if d then
				d.CanCollide = false
			end
		end
		for _, sx in { 1, -1 } do
			wall(m, Vector3.new(1.4, 9, 5), stand * CFrame.new(sx * meia * k, 4.5, 0))
		end
		wall(m, Vector3.new((meia * 2 + 1.3) * k, 11, 1), stand * CFrame.new(0, 6, 0))
		prompt(face, "Quermesse_roda_" .. id, "Girar", nome, 15)
		info.wheels[id] = face.Position
	end
	roda("tacho", base * CFrame.new(0, 0, 4), "tachope", "tacho", "tachobico", -0.35, Vector3.new(0, 10.05, 0), 2.6, "Tacho da Sorte")
	local ali = (base * CFrame.new(-17, 0, -28)).Position
	local olha = (base * CFrame.new(4, 0, -46)).Position
	roda("boi", CFrame.lookAt(ali, olha), "boipe", "boidisco", "boicabeca", -0.1, Vector3.new(0, 10.9, -0.3), 4.1, "Roda do Boi Estrela")

	-- moringas em cima da esteira de palha, à direita
	local mat = base * CFrame.new(-12.6, 0.12, 0.8) * CFrame.Angles(0, math.rad(-22), 0)
	Kit.roundSlab(m, mat, 14, 5.4, 0.22, 0.6, Color3.fromRGB(214, 176, 104), M.Fabric)
	for i = -6, 6 do
		Kit.part(m, Vector3.new(0.16, 0.05, 5.2), mat * CFrame.new(i * 1.02, 0.14, 0), if i % 3 == 0 then Color3.fromRGB(178, 58, 44) else Color3.fromRGB(190, 148, 78), M.Fabric, { CanCollide = false, CastShadow = false })
	end
	for i, id in { "moringa1", "moringa2", "moringa3" } do
		local kk = ({ 1.15, 1.25, 1.4 })[i]
		local spot = mat * CFrame.new((2 - i) * 4.5, 0.08, 0) * CFrame.Angles(0, math.rad((2 - i) * -8), 0)
		local pot = Instance.new("Model")
		pot.Name = "Moringa_" .. id
		pot:SetAttribute("Pe", spot)
		put(pot, id, spot, kk, "Barro")
		local box = Kit.part(pot, Vector3.new(2.5 * kk, 3 * kk, 2.4 * kk), spot * CFrame.new(0, 1.5 * kk, 0), Color3.new(), M.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "Bojo" })
		prompt(box, "Quermesse_" .. id, "Quebrar", ({ "Moringa Soneca", "Moringa Vaidosa", "Moringa Banguela" })[i], 9)
		pot.Parent = m
		info.pots[id] = box.Position
	end

	-- fogueira na frente, fora do caminho
	local fire = base * CFrame.new(-4.6, -0.05, -6.4)
	put(m, "fogueira", fire, 1.35, "Fogueira")
	wall(m, Vector3.new(4.2, 2.6, 4.2), fire * CFrame.new(0, 1.3, 0))
	local heart = Kit.part(m, Vector3.new(1.6, 0.4, 1.6), fire * CFrame.new(0, 1.2, 0), Color3.new(), M.SmoothPlastic, { Transparency = 1, CanCollide = false, CastShadow = false, Name = "Fogo" })
	Kit.light(heart, "PointLight", { Color = Color3.fromRGB(255, 150, 60), Range = 26, Brightness = 1.6, Shadows = false })

	-- quatro mastros com fita e as bandeirinhas
	local tops: { Vector3 } = {}
	for i, c in { { 21, -7 }, { 19, 9.5 }, { -19, 9.5 }, { -21, -7 } } do
		local foot = base * Vector3.new(c[1], -0.4, c[2])
		Kit.tube(m, foot, foot + Vector3.new(0, 24.4, 0), 0.5, Color3.fromRGB(236, 226, 204), M.SmoothPlastic, { CastShadow = true })
		for j = 0, 11 do
			Kit.cyl(m, 0.7, 0.56, CFrame.new(foot + Vector3.new(0, 1.6 + j * 2, 0)) * CFrame.Angles(0, 0, math.rad(90)), BAND[(i + j) % #BAND + 1], M.SmoothPlastic, { CanCollide = false, CastShadow = false })
		end
		Kit.ball(m, 0.95, foot + Vector3.new(0, 24.7, 0), Color3.fromRGB(242, 183, 5), M.SmoothPlastic, { CanCollide = false })
		tops[i] = foot + Vector3.new(0, 24.1, 0)
	end
	string_(m, tops[1], tops[2], 1, 0)
	string_(m, tops[2], tops[3], 1.6, 2)
	string_(m, tops[3], tops[4], 1, 4)
	string_(m, tops[1], tops[3], 2.2, 1)
	string_(m, tops[2], tops[4], 2.2, 3)
	return info
end

return Arraial

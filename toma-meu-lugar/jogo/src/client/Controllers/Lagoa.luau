--!strict
-- A lagoa do quintal tem vida própria:
--   lambaris nadam em cardume embaixo d'água, desviam das pedras e somem para o fundo quando alguém entra;
--   de vez em quando um pula, faz arco no ar e cai abrindo roda na água;
--   quem anda na parte rasa deixa rodas no caminho.
-- Só funciona com a pessoa por perto; longe dali não custa nada.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Fx = require(script.Parent.Fx)

local Lagoa = {}
Lagoa.pasta = nil :: any
Lagoa.AGUA = -1 -- altura da superfície
local PEIXES = 7

type Peixe = { part: BasePart, fora: CFrame, a: number, raio: number, vel: number, fundo: number, fase: number, susto: number, pulo: number, de: Vector3, para: Vector3, pos: Vector3, olha: Vector3 }
Lagoa.peixes = {} :: { Peixe }

local n = Config.Nest.Count
local ang = 3.5 * math.pi * 2 / n -- o mesmo canto que o servidor cava (server/World/Yard)
local centro = Vector3.new(math.cos(ang), 0, math.sin(ang)) * 62
local ladoU = Vector3.new(-math.sin(ang), 0, math.cos(ang)) -- comprido da lagoa, para o lado da prainha
local ladoV = Vector3.new(math.cos(ang), 0, math.sin(ang))
Lagoa.centro = centro
local rng = Random.new()

-- caminho do cardume: um oito achatado que cabe na parte funda
function Lagoa.trilho(a: number, raio: number): Vector3
	return centro + ladoU * (math.cos(a) * raio * 1.1 - 0.6) + ladoV * (math.sin(a) * raio * 0.8 + math.sin(a * 2) * 0.7)
end

-- a pessoa está dentro d'água? (as duas bacias que o servidor enche)
function Lagoa.molhado(p: Vector3): boolean
	if p.Y > Lagoa.AGUA + 0.9 or p.Y < Lagoa.AGUA - 9 then
		return false
	end
	local plano = Vector3.new(p.X, 0, p.Z)
	return (plano - centro).Magnitude < 12.6 or (plano - centro - ladoU * 12.5).Magnitude < 8.6
end

local rodas: { ParticleEmitter } = {}
local rodaN = 0
local function roda(at: Vector3, tam: number)
	if #rodas == 0 then
		return
	end
	rodaN = rodaN % #rodas + 1
	local e = rodas[rodaN]
	local a = e.Parent :: Attachment
	a.WorldPosition = Vector3.new(at.X, Lagoa.AGUA + 0.07, at.Z)
	e.Size = NumberSequence.new(tam * 0.2, tam)
	e:Emit(1)
end

local function cria(folder: Instance)
	for i = 1, 8 do
		local a = Instance.new("Attachment")
		a.Name = "RodaLagoa" .. i
		a.Parent = Workspace.Terrain
		local e = Instance.new("ParticleEmitter")
		e.Texture = Formas.get("anel")
		e.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
		e.Color = ColorSequence.new(Color3.fromRGB(226, 246, 244))
		e.Transparency = NumberSequence.new(0.35, 1)
		e.Lifetime = NumberRange.new(1.1, 1.6)
		e.Speed = NumberRange.new(0.02, 0.02)
		e.SpreadAngle = Vector2.zero
		e.Enabled = false
		e.Parent = a
		table.insert(rodas, e)
	end
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild("ilha_mi_lambari")
	if not src or not src:IsA("BasePart") then
		return
	end
	local c = src:GetAttribute("Center")
	for i = 1, PEIXES do
		local p = src:Clone()
		local k = 0.75 + 0.5 * (i % 3) / 2
		p.Size = src.Size * k
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Name = "Lambari"
		p.Parent = folder
		table.insert(Lagoa.peixes, {
			part = p, fora = src.CFrame.Rotation + (if typeof(c) == "Vector3" then c * k else Vector3.zero),
			a = i * 0.32, raio = 4.6 + (i * 1.7) % 2.6, vel = 0.34 + 0.05 * (i % 4), fundo = 1.4 + (i * 0.53) % 1.5,
			fase = i * 1.3, susto = 0, pulo = 0, de = Vector3.zero, para = Vector3.zero, pos = Lagoa.trilho(i * 0.32, 5), olha = ladoU,
		})
	end
end

local proximoPulo = 6
local passo = 0
function Lagoa._quadro(dt: number, now: number, gente: { Vector3 })
	proximoPulo -= dt
	passo -= dt
	local dentro: Vector3? = nil
	for _, g in gente do
		if Lagoa.molhado(g) then
			dentro = g
		end
	end
	if dentro and passo <= 0 then
		passo = 0.42
		roda(dentro, 4.2)
	end
	for _, f in Lagoa.peixes do
		if f.pulo > 0 then
			-- salto: arco no ar, nariz na direção do voo
			f.pulo += dt / 0.85
			local t = math.min(1, f.pulo)
			local p = f.de:Lerp(f.para, t) + Vector3.new(0, math.sin(t * math.pi) * 3.6, 0)
			local sobe = math.cos(t * math.pi) * 3.6 * math.pi
			local v = (f.para - f.de) + Vector3.new(0, sobe, 0)
			f.pos = p
			f.part.CFrame = CFrame.lookAlong(p, v.Unit) * CFrame.Angles(0, 0, math.sin(t * 20) * 0.35) * f.fora
			if t >= 1 then
				f.pulo = 0
				Fx.splash(Vector3.new(p.X, Lagoa.AGUA, p.Z), 0.5)
				roda(p, 5)
				f.a = math.atan2((p - centro):Dot(ladoV) / 0.8, (p - centro):Dot(ladoU) / 1.1)
			end
			continue
		end
		-- susto: gente na água manda o cardume para o fundo, do lado oposto
		local perto = false
		if dentro then
			perto = (Vector3.new(f.pos.X, 0, f.pos.Z) - Vector3.new(dentro.X, 0, dentro.Z)).Magnitude < 6.5
		end
		f.susto = if perto then 1 else math.max(0, f.susto - dt / 2.5)
		f.a += f.vel * (1 + 3.2 * f.susto) * dt
		local alvo = Lagoa.trilho(f.a, f.raio) + Vector3.new(0, Lagoa.AGUA - f.fundo - 1.5 * f.susto + 0.18 * math.sin(now * 0.9 + f.fase), 0)
		local antes = f.pos
		f.pos = f.pos:Lerp(alvo, 1 - math.exp(-4 * dt))
		local anda = f.pos - antes
		if anda.Magnitude > 1e-3 then
			f.olha = f.olha:Lerp(anda.Unit, 1 - math.exp(-7 * dt))
		end
		local rabo = math.sin(now * (7 + 9 * f.susto) + f.fase) * (0.16 + 0.12 * f.susto)
		local olha = if f.olha.Magnitude > 0.05 then f.olha else ladoU
		f.part.CFrame = CFrame.lookAlong(f.pos, olha) * CFrame.Angles(0, rabo, 0) * f.fora
		if proximoPulo <= 0 and not dentro and f.susto <= 0 then
			proximoPulo = rng:NextNumber(9, 20)
			f.pulo = 0.001
			f.de = Vector3.new(f.pos.X, Lagoa.AGUA - 0.4, f.pos.Z)
			local g = Lagoa.trilho(f.a + 1.1, f.raio * 0.8)
			f.para = Vector3.new(g.X, Lagoa.AGUA - 0.4, g.Z)
			Fx.splash(f.de, 0.4)
			roda(f.de, 3.6)
		end
	end
end

function Lagoa.init()
	local f = Instance.new("Folder")
	f.Name = "Lagoa"
	f.Parent = Workspace
	Lagoa.pasta = f
end

function Lagoa.start()
	ReplicatedStorage:WaitForChild("Moldes", 60)
	cria(Lagoa.pasta)
	local gente: { Vector3 } = {}
	RunService.Heartbeat:Connect(function(dt: number)
		local cam = Workspace.CurrentCamera
		if not cam or (cam.CFrame.Position - centro).Magnitude > 85 then
			return
		end
		table.clear(gente)
		for _, pl in Players:GetPlayers() do
			local r = pl.Character and (pl.Character :: Model):FindFirstChild("HumanoidRootPart")
			if r and r:IsA("BasePart") and (r.Position - centro).Magnitude < 30 then
				table.insert(gente, r.Position - Vector3.new(0, 1.8, 0))
			end
		end
		Lagoa._quadro(math.min(dt, 0.1), os.clock(), gente)
	end)
end
Lagoa._cria = cria

return Lagoa

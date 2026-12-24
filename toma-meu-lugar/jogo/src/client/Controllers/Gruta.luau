--!strict
-- A Gruta do Eco em cena (forma em shared/Gruta, regra em Systems/Marcos): escuridão, o soco que vira lanterna, o eco que
-- responde de um túnel, as pinturas que só aparecem na onda de luz, os morcegos que acordam e levam embora.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Forma = require(ReplicatedStorage.Shared.Gruta)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Marcos = require(ReplicatedStorage.Shared.Marcos)
local Lib = script.Parent.Parent.Lib
local Shake = require(Lib.Shake)
local Ui = require(Lib.Ui)
local Animate = require(script.Parent.Animate)
local Audio = require(script.Parent.Audio)
local Clima = require(script.Parent.Clima)
local Combat = require(script.Parent.Combat)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local MarcosC = require(script.Parent.Marcos)

local G = {}

local C = Config.Colors
local V, A, T = Vector3.new, CFrame.Angles, CFrame.new
local sin, cos, pi, max, min, clamp = math.sin, math.cos, math.pi, math.max, math.min, math.clamp
local OURO = Color3.fromRGB(255, 208, 92)
local LUAR = Color3.fromRGB(176, 170, 255)

local f0 = Marcos.frame(Marcos.get("gruta") :: Marcos.Marco)

local function sm(u: number): number
	u = clamp(u, 0, 1)
	return u * u * (3 - 2 * u)
end

------------------------------------------------------------------ as peças que o servidor pôs
type Acende = { p: BasePart, cor: Color3, luz: PointLight?, tunel: number, at: Vector3, z: number }
type Pinta = { img: ImageLabel, at: Vector3 }
type Bicho = { p: BasePart, cf: CFrame, olhos: { BasePart }, i: number }
type Voador = { corpo: BasePart, e: BasePart, d: BasePart }
local acendem: { Acende } = {}
local pintas: { Pinta } = {}
local bichos: { Bicho } = {}
local cresce: { { p: BasePart, cf: CFrame, size: Vector3 } } = {}
local ovo: { p: BasePart, cf: CFrame, luz: PointLight }? = nil
local casa: Instance? = nil

local function luzEm(p: Instance, cor: Color3, alcance: number): PointLight
	return Ui.new("PointLight", { Color = cor, Range = alcance, Brightness = 0, Shadows = false, Parent = p })
end
function G._acha(m: Instance)
	casa = m
	for _, p in m:GetChildren() do
		if not p:IsA("BasePart") then
			continue
		end
		if p.Name == "Acende" or string.sub(p.Name, 1, 6) == "Nucleo" then
			local nucleo = p.Name ~= "Acende"
			local tunel = if nucleo then tonumber(string.sub(p.Name, 7)) or 0 else p:GetAttribute("Tunel") :: number
			table.insert(acendem, { p = p, cor = p.Color, luz = if nucleo or #acendem % 3 == 0 then luzEm(p, p.Color, if nucleo then 24 else 16) else nil, tunel = tunel, at = p.Position, z = f0:PointToObjectSpace(p.Position).Z })
		elseif p:GetAttribute("Laje") then
			local sg = Ui.new("SurfaceGui", { Face = Enum.NormalId.Front, LightInfluence = 0, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(512, 400), Parent = p })
			local n = tonumber(string.sub(p.Name, 8)) or 1
			local img: ImageLabel = Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Formas.get("rupestre" .. n), ImageTransparency = 0.86, Parent = sg })
			table.insert(pintas, { img = img, at = p.Position })
		elseif string.sub(p.Name, 1, 7) == "Morcego" then
			local olhos: { BasePart } = {}
			for _, s in { -1, 1 } do
				local o: Part = Ui.new("Part", { Name = "Olho", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Shape = Enum.PartType.Ball, Size = V(0.2, 0.2, 0.2) * p.Size.Y / 2.4, Color = OURO, Material = Enum.Material.Neon, Transparency = 1, Parent = m })
				o:SetAttribute("Lado", s)
				table.insert(olhos, o)
			end
			table.insert(bichos, { p = p, cf = p.CFrame, olhos = olhos, i = tonumber(string.sub(p.Name, 8)) or 1 })
		elseif string.sub(p.Name, 1, 6) == "Cresce" then
			cresce[tonumber(string.sub(p.Name, 7)) or 1] = { p = p, cf = p.CFrame, size = p.Size }
		elseif p.Name == "Ovo" then
			ovo = { p = p, cf = p.CFrame, luz = luzEm(p, OURO, 34) }
		end
	end
end

------------------------------------------------------------------ a onda de luz
type Onda = { at: Vector3, t0: number, luz: PointLight, pe: BasePart, anel: ImageLabel, gui: BillboardGui }
local ondas: { Onda } = {}
local vez = 0
local function novaOnda(at: Vector3, now: number)
	vez = vez % 4 + 1
	local o = ondas[vez]
	if not o then
		local pe: Part = Ui.new("Part", { Name = "Onda", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V(1, 1, 1), Parent = Workspace.Terrain })
		local gui: BillboardGui = Ui.new("BillboardGui", { Size = UDim2.fromScale(1, 1), LightInfluence = 0, AlwaysOnTop = false, MaxDistance = 90, Parent = pe })
		local anel: ImageLabel = Ui.new("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Formas.get("anel"), ImageColor3 = LUAR, ImageTransparency = 1, Parent = gui })
		local novo: Onda = { at = at, t0 = now, luz = luzEm(pe, LUAR, 10), pe = pe, gui = gui, anel = anel }
		ondas[vez], o = novo, novo
	end
	o.at, o.t0 = at, now
	o.pe.Position = at + V(0, 1.5, 0)
end
-- quanto a luz de todas as ondas acende um ponto agora
local function aceso(at: Vector3, now: number): number
	local k = 0
	for _, o in ondas do
		local t = now - o.t0 - (at - o.at).Magnitude / Forma.ONDA
		if t > 0 and t < 3.2 then
			k = max(k, min(1, t / 0.12) * (1 - sm(t / 3.2)))
		end
	end
	return k
end

------------------------------------------------------------------ resposta do túnel, barulho e progresso
local resposta = { n = 0, t0 = -99 }
local barulho, ouviu = 0, 0
local certos = 0
local nasceu: { number } = { -99, -99, -99 }
local abriu = -99
local function doTunel(a: Acende, now: number): number
	-- três pulsos dourados que vêm do fundo para o salão
	if a.tunel ~= resposta.n or resposta.n == 0 then
		return 0
	end
	local t = now - resposta.t0
	if t < 0 or t > 3 then
		return 0
	end
	local fundo = clamp((a.z - 78) / 40, 0, 1)
	local k = 0
	for i = 0, 2 do
		local d = (t - i * 0.42 - (1 - fundo) * 0.5) / 0.3
		k = max(k, math.exp(-d * d) * (1 - i * 0.2))
	end
	return k
end

------------------------------------------------------------------ morcegos
local bando: { Voador } = {}
type Fuga = { pts: { Vector3 }, t0: number, id: number, b: any, chegou: number? }
local fuga: Fuga? = nil
local function faz(nome: string, i: number): BasePart?
	-- as peças de voo são cópias das que o servidor deixou guardadas longe da vista
	local mod = casa and casa:FindFirstChild(nome)
	if not mod or not mod:IsA("BasePart") then
		return nil
	end
	local c = mod:Clone()
	c.Name = nome .. "_" .. i
	c.Parent = Workspace.Terrain
	return c
end
local function solta()
	for i = 1, 9 do
		if not bando[i] then
			local a, b, c = faz("Voa", i), faz("AsaE", i), faz("AsaD", i)
			if a and b and c then
				bando[i] = { corpo = a, e = b, d = c }
			end
		end
	end
end
local FORA = CFrame.new(0, -400, 0)
local function guarda()
	for _, x in bando do
		x.corpo.CFrame, x.e.CFrame, x.d.CFrame = FORA, FORA, FORA
	end
end
local function voa(now: number)
	local g = fuga
	if not g then
		return
	end
	local t = now - g.t0
	local at, fim = Forma.voa(g.pts, t)
	if fim and not g.chegou then
		g.chegou = now
	end
	local solto = if g.chegou then now - g.chegou else 0
	if solto > 2.4 then
		fuga = nil
		guarda()
		return
	end
	local frente = select(1, Forma.voa(g.pts, t + 0.2)) - at
	local dir = if frente.Magnitude > 0.05 then frente.Unit else V(0, 0, -1)
	for i, x in bando do
		local a = i / 9 * pi * 2 + now * (2.2 + (i % 3) * 0.5)
		local r = 2.3 + (i % 3) * 0.9 + solto * 9
		local p = at + V(cos(a) * r, 1.4 + sin(a * 1.3 + i) * 1.6 + solto * 11, sin(a) * r)
		-- quem acabou de acordar sai do teto e vem buscar
		local b = bichos[i]
		if b and t < 0.5 then
			p = f0:PointToObjectSpace(b.cf.Position):Lerp(p, sm(t / 0.5))
		end
		local cf = f0 * CFrame.lookAt(p, p + dir + V(cos(a + 1.6) * 0.4, 0, sin(a + 1.6) * 0.4)) * A(0, 0, sin(a) * 0.4)
		local bate = sin(now * 24 + i * 1.7) * 0.95
		x.corpo.CFrame = cf
		x.e.CFrame = cf * T(0.26, 0.14, -0.05) * A(0, 0, bate) * T(x.e.Size.X * 0.47, 0, 0.15)
		x.d.CFrame = cf * T(-0.26, 0.14, -0.05) * A(0, 0, -bate) * T(-x.d.Size.X * 0.47, 0, 0.15)
	end
end

------------------------------------------------------------------ o que o servidor contou
local EV: { [string]: (d: { [string]: any }) -> () } = {}
local ultimaLuz = -99
EV.luz = function(d)
	-- a sua já acendeu na hora do soco
	if d.userId ~= MarcosC._eu and typeof(d.at) == "Vector3" then
		novaOnda(d.at, os.clock())
		Audio.at("gt_soco", d.at, { volume = 0.7, vary = 0.06 }, 110)
	end
end
local function ouve(x: any)
	if typeof(x) == "number" then
		local antes = Forma.acalma(barulho, os.clock() - ouviu)
		barulho, ouviu = x, os.clock()
		if x >= Forma.ESPIA and antes < Forma.ESPIA then
			Audio.at("gt_guincho", f0 * (Forma.OVO + V(0, 14, 0)), { volume = 0.75 }, 90)
			Hud.toast("Shhh… eles abriram os olhos.", OURO)
		end
	end
end
EV.barulho = function(d)
	ouve(d.barulho)
end
EV.responde = function(d)
	ouve(d.barulho)
	local boca = Forma.BOCAS[d.n]
	if boca then
		resposta.n, resposta.t0 = d.n, os.clock() + Forma.RESPONDE
		task.delay(Forma.RESPONDE, function()
			if resposta.n == d.n then
				Audio.at("gt_eco", f0 * boca, { volume = 1, vary = 0 }, 120)
			end
		end)
	end
end
EV.certo = function(d)
	local at = f0 * ((Forma.NICHOS[d.n] or Forma.OVO) + V(0, 3, 0))
	Audio.at("gt_certo" .. clamp(d.certos, 1, 3), at, { volume = 1, vary = 0 }, 130)
	Fx.shapes(at, "estrela", OURO, 16, C.White)
	novaOnda(at, os.clock())
	if d.userId == MarcosC._eu then
		certos = d.certos
		barulho, resposta.n = 0, 0
		nasceu[certos] = os.clock() + 0.4
		Hud.toast(if certos >= Forma.ACERTOS then "Os três! Volte ao salão e soque o ovo de pedra." else `Era esse! {certos} de {Forma.ACERTOS}. Volte ao salão e pergunte de novo.`, C.Egg)
	end
end
EV.volta = function()
	Hud.toast("O ovo de pedra está esperando no salão.", C.Egg)
end
EV.zera = function()
	certos, barulho, resposta.n = 0, 0, 0
end
EV.leva = function(d)
	local b = MarcosC._corpoDe(d.userId)
	local at = if b then b.root.Position else f0 * Forma.OVO
	Audio.at("gt_guincho", at, { volume = 0.9 }, 120)
	Audio.at("gt_revoada", at, { volume = 1, vary = 0.04 }, 130)
	if not b then
		return
	end
	solta()
	local pts = Forma.fuga(f0:PointToObjectSpace(b.root.Position))
	fuga = { pts = pts, t0 = os.clock(), id = d.userId, b = b, chegou = nil }
	if not b.eu then
		return
	end
	certos, barulho, resposta.n = 0, 0, 0
	Shake.add(0.3)
	Hud.toast(if d.motivo == "errado" then "Túnel errado: era a cama deles!" else "Barulho demais! Acordaram todos.", C.Tomato)
	MarcosC._carrega(b, function(t: number)
		local p, fim = Forma.voa(pts, t)
		if fim then
			return nil
		end
		local q = Forma.voa(pts, t + 0.15)
		local dir = q - p
		local cf = if dir.Magnitude > 0.05 then CFrame.lookAt(p, p + dir) else CFrame.new(p)
		-- pendurado pelos ombros, balançando as pernas
		return f0 * cf * A(0.5 + 0.2 * sin(t * 9), 0, 0.25 * sin(t * 6)) * T(0, 0.3 * sin(t * 11), 0)
	end, function(c: any)
		c.root.CFrame = f0 * T(Forma.SAIDA[#Forma.SAIDA])
		c.root.AssemblyLinearVelocity = f0:VectorToWorldSpace(V(0, 26, -34))
		c.root.AssemblyAngularVelocity = Vector3.zero
		Fx.comic(c.head.Position + V(0, 3, 0), "XÔ!", Color3.fromRGB(180, 150, 255), 1.1, 1.1)
		MarcosC._plana(c, 3, -26)
	end)
end
EV.abre = function(d)
	abriu = os.clock()
	local at = f0 * (Forma.OVO + V(0, 7, 0))
	Audio.at("gt_abre", at, { volume = 1, vary = 0 }, 160)
	for i = 0, 3 do
		task.delay(i * 0.22, function()
			novaOnda(at, os.clock())
			Fx.shapes(at, if i % 2 == 0 then "estrela" else "brilho", OURO, 18, C.White)
		end)
	end
	local b = MarcosC._corpoDe(d.userId)
	if b then
		Animate.cheer(b.char)
		if b.eu then
			certos = 0
			Shake.add(0.4)
			Fx.banner("O OVO DE PEDRA CANTOU!", "Você ouviu os três ecos da gruta", C.Egg)
		end
	end
end
function G._evento(d: { [string]: any })
	local f = EV[d.k]
	if f then
		f(d)
	end
end

------------------------------------------------------------------ quadro a quadro
local breu = 0
local pinga = 0
local dentro = false
G._ligado = function(): boolean
	return dentro
end
function G._passo(now: number, dt: number)
	local cam = Workspace.CurrentCamera
	if not cam or not casa then
		return
	end
	local c = f0:PointToObjectSpace(cam.CFrame.Position)
	local s, _, teto = Forma.ar(c.X, c.Z)
	local la = c.Z > 12 and c.Z < 135 and s > -4 and c.Y < teto + 6 and c.Y > -14
	-- a luz vai embora aos poucos, no corredor
	local quer = if la then sm((c.Z - 13) / 20) else 0
	breu += clamp(quer - breu, -dt * 1.6, dt * 1.2)
	Clima.breu = breu
	if la ~= dentro then
		dentro = la
		SoundService.AmbientReverb = if la then Enum.ReverbType.Cave else Enum.ReverbType.NoReverb
		Ui.tween(Audio.musicGroup(), TweenInfo.new(1.6), { Volume = if la then 0.22 else 0.8 })
	end
	if (cam.CFrame.Position - f0.Position).Magnitude > 260 then
		return
	end
	for _, o in ondas do
		local t = now - o.t0
		local k = if t < 3 then min(1, t / 0.08) * (1 - sm(t / 3)) else 0
		o.luz.Brightness = 3.4 * k
		o.luz.Range = min(60, 14 + t * Forma.ONDA)
		local u = clamp(t / 0.55, 0, 1)
		local lado = 2 + 26 * u
		o.gui.Size = UDim2.fromScale(lado, lado)
		o.anel.ImageTransparency = if u < 1 then 0.25 + 0.75 * u else 1
	end
	for i, a in acendem do
		local k = aceso(a.at, now)
		local r = doTunel(a, now)
		local brilho = clamp(0.3 + 0.08 * sin(now * 1.4 + i * 2.1) + 0.7 * max(k, r), 0, 1)
		a.p.Transparency = 0.82 - 0.62 * brilho
		a.p.Color = a.cor:Lerp(OURO, r)
		if a.luz then
			a.luz.Brightness = 0.35 + 1.5 * k + 3 * r
			a.luz.Color = a.cor:Lerp(OURO, r)
		end
	end
	for _, p in pintas do
		p.img.ImageTransparency = 0.86 * (1 - aceso(p.at, now))
	end
	-- os que dormem respiram; com barulho, abrem o olho e tremem
	local agora = Forma.acalma(barulho, now - ouviu)
	local voando = fuga ~= nil and now - (fuga :: Fuga).t0 < 8
	for _, b in bichos do
		local acordado = clamp((agora - Forma.ESPIA + 0.8) / 0.8, 0, 1)
		local x = if voando then 1 else 0
		b.p.Transparency = x
		local gira = b.cf * T(0, b.p.Size.Y / 2, 0) * A(0.05 * sin(now * 0.8 + b.i), 0, 0.05 * sin(now * 1.1 + b.i * 2) + acordado * 0.05 * sin(now * 31 + b.i)) * T(0, -b.p.Size.Y / 2, 0)
		b.p.CFrame = gira
		for _, o in b.olhos do
			local lado = o:GetAttribute("Lado") :: number
			o.Transparency = if voando then 1 else 1 - acordado
			o.CFrame = gira * T(lado * b.p.Size.X * 0.16, -b.p.Size.Y * 0.21, -b.p.Size.Z * 0.42)
		end
	end
	voa(now)
	for i, x in cresce do
		local on = i <= certos
		local u = if on then clamp((now - nasceu[i]) / 0.7, 0, 1) else 0
		-- brota passando um pouco do tamanho e assentando
		local k = if u <= 0 then 0 else 1 + 2.2 * (u - 1) ^ 3 + 1.2 * (u - 1) ^ 2
		x.p.Transparency = if k > 0.02 then 0.15 else 1
		x.p.Size = x.size * max(0.05, k)
		x.p.CFrame = x.cf * T(0, -x.size.Y * 0.5 * (1 - k), 0)
	end
	local e = ovo
	if e then
		local t = now - abriu
		local canta = if t < 3 then math.exp(-t * 1.1) else 0
		local pronto = if certos >= Forma.ACERTOS then 0.5 + 0.5 * sin(now * 5) else 0
		e.luz.Brightness = 0.25 + certos * 0.3 + pronto * 1.6 + canta * 5
		e.p.CFrame = e.cf * T(0, -e.p.Size.Y / 2, 0) * A(0.05 * pronto * sin(now * 17) + 0.1 * canta * sin(t * 26), 0, 0.1 * canta * cos(t * 23)) * T(0, e.p.Size.Y / 2, 0)
	end
	if dentro and now > pinga then
		pinga = now + 1.6 + math.random() * 3.4
		local a = math.random() * pi * 2
		local r = 4 + math.random() * 10
		local x, z = sin(a) * r, 67 + cos(a) * r
		local _, chao = Forma.ar(x, z)
		Audio.at("gt_pingo", f0 * V(x, chao, z), { volume = 0.45, vary = 0.16 }, 60)
	end
end

function G._socou(root: BasePart)
	if Forma.lugar(f0:PointToObjectSpace(root.Position)) then
		ultimaLuz = os.clock()
		novaOnda(root.Position, ultimaLuz)
		Audio.play("gt_soco", { volume = 0.8, vary = 0.05 })
	end
end
function G._estado(): { [string]: any }
	return { certos = certos, breu = breu, fuga = fuga ~= nil, resposta = resposta.n, acendem = #acendem, pintas = #pintas, bichos = #bichos, bando = #bando }
end

function G.start()
	MarcosC.outros.gruta = G._evento
	Combat.socou = G._socou
	task.spawn(function()
		local i = Workspace:WaitForChild("Ilhas", 60)
		local m = i and i:WaitForChild("Marcos", 60)
		local g = m and m:WaitForChild("gruta", 60)
		if g then
			G._acha(g)
		end
	end)
	RunService.RenderStepped:Connect(function(dt)
		G._passo(os.clock(), dt)
	end)
end

return G

--!strict
-- Toca os efeitos sonoros.
--   Audio.play("clique")                 no ouvido (interface, o que acontece com você)
--   Audio.at("soco", posição)            no mundo, com distância (o soco do vizinho soa longe)
--   Audio.on("voo", peça)                preso a algo que se mexe
--   Audio.voice("galinha", 1, posição)   a voz do Treco: 1 chama, 2 alegre, 3 assustado
-- Dois tipos de som, o mesmo jeito de chamar:
--   * os NOSSOS (shared/Fita): um áudio só, cortado em trechos. Carrega uma vez e nada sai mudo;
--   * os de céu e bicho de verdade (shared/Sounds): chuva, trovão, coruja…
-- Nome com variações (p_grama1..4) pode ser chamado sem o número: sorteia sem repetir a última.
-- As vozes são um conjunto fixo: quando acabam, a mais antiga cede o lugar. Nada é criado em jogo.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Fita = require(ReplicatedStorage.Shared.Fita)
local Fita2 = require(ReplicatedStorage.Shared.Fita2) -- vozes da leva nova
local Fita3 = require(ReplicatedStorage.Shared.Fita3) -- moradores e os bichinhos deles
local Fita4 = require(ReplicatedStorage.Shared.Fita4) -- o filme de nascimento
local Fita5 = require(ReplicatedStorage.Shared.Fita5) -- usar os achados
local Fita6 = require(ReplicatedStorage.Shared.Fita6) -- o filminho de abertura
local Fita7 = require(ReplicatedStorage.Shared.Fita7) -- a parede de retratos
local Fita8 = require(ReplicatedStorage.Shared.Fita8) -- o ovo antes de abrir e a roda da sorte
local Fita9 = require(ReplicatedStorage.Shared.Fita9) -- os marcos do mapa
local Fita10 = require(ReplicatedStorage.Shared.Fita10) -- a Gruta do Eco
local Fita11 = require(ReplicatedStorage.Shared.Fita11) -- a voz dos doze novos
local Fita12 = require(ReplicatedStorage.Shared.Fita12) -- a voz de cada luva, a catapulta, o papelão do chefe
local Fita13 = require(ReplicatedStorage.Shared.Fita13) -- a voz da leva 7
local Fita14 = require(ReplicatedStorage.Shared.Fita14) -- o som de quatro aberturas de nascimento
local FITAS = { Fita, Fita2, Fita3, Fita4, Fita5, Fita6, Fita7, Fita8, Fita9, Fita10, Fita11, Fita12, Fita13, Fita14 }
local Sounds = require(ReplicatedStorage.Shared.Sounds)
local Ui = require(script.Parent.Parent.Lib.Ui)

local Audio = {}

export type PlayOptions = {
	volume: number?,
	pitch: number?, -- multiplica a afinação
	vary: number?, -- variação aleatória (0.06 = ±6%)
	start: number?, -- começa em X segundos (só sons de Sounds)
	stopAfter: number?, -- corta depois de X segundos
}

local EARS, WORLD = 10, 18
local RANGE = 180

type Voice = { s: Sound, at: Attachment?, free: number, turn: number, follow: BasePart? }
local ears: { Voice } = {}
local world: { Voice } = {}
local turn = 0

local sfxGroup: SoundGroup
local musicGroup: SoundGroup
local rng = Random.new()

-- "p_grama" → { "p_grama1", … }
local variants: { [string]: { string } } = {}
local lastPick: { [string]: number } = {}
local dono: { [string]: { id: string, marks: { [string]: { number } } } } = {} -- em que fita mora cada versão
for i, f in FITAS do
	for name in f.marks do
		local base = string.match(name, "^(.-)%d+$")
		if base and base ~= "" and not (dono[name] and i > 1) then
			variants[base] = variants[base] or {}
			table.insert(variants[base], name)
			dono[name] = f
		end
	end
end
for _, list in variants do
	table.sort(list)
end

local function group(name: string, volume: number): SoundGroup
	local g = SoundService:FindFirstChild(name)
	if g and g:IsA("SoundGroup") then
		return g
	end
	local ng = Instance.new("SoundGroup")
	ng.Name = name
	ng.Volume = volume
	ng.Parent = SoundService
	return ng
end

-- devolve o áudio e, se for da nossa fita, o trecho
local function find(name: string): (string?, { number }?)
	for _, f in FITAS do
		local m = f.marks[name]
		if m then
			return f.id, m
		end
	end
	local list = variants[name]
	if list then
		local k = rng:NextInteger(1, #list)
		if k == lastPick[name] then
			k = k % #list + 1
		end
		lastPick[name] = k
		local f = dono[list[k]]
		return f.id, f.marks[list[k]]
	end
	local id = (Sounds :: any)[name]
	return if typeof(id) == "string" then id else nil, nil
end
function Audio.has(name: string): boolean
	for _, f in FITAS do
		if f.marks[name] then
			return true
		end
	end
	return variants[name] ~= nil or typeof((Sounds :: any)[name]) == "string"
end

local function makeSound(parent: Instance): Sound
	local s = Instance.new("Sound")
	s.SoundId = Fita.id
	s.SoundGroup = sfxGroup
	s.PlaybackRegionsEnabled = true
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 14
	s.RollOffMaxDistance = RANGE
	s.Parent = parent
	return s
end

local function take(pool: { Voice }): Voice?
	local now = os.clock()
	local best: Voice? = nil
	for _, v in pool do
		if v.free <= now then
			best = v
			break
		end
		if not best or v.turn < best.turn then
			best = v
		end
	end
	if best then
		turn += 1
		best.turn = turn
		best.follow = nil
	end
	return best
end

local function fire(v: Voice, name: string, opt: PlayOptions?): Sound?
	local id, mark = find(name)
	if not id then
		return nil
	end
	local s = v.s
	s:Stop()
	if s.SoundId ~= id then
		s.SoundId = id
	end
	local vary = (opt and opt.vary) or (if mark then 0.03 else 0.05)
	local speed = ((opt and opt.pitch) or 1) * (1 + (rng:NextNumber() * 2 - 1) * vary)
	s.Volume = (opt and opt.volume) or 1
	s.PlaybackSpeed = speed
	local length: number
	if mark then
		s.PlaybackRegionsEnabled = true
		s.PlaybackRegion = NumberRange.new(mark[1], mark[2])
		s.TimePosition = mark[1]
		length = (mark[2] - mark[1]) / speed
	else
		s.PlaybackRegionsEnabled = false
		s.TimePosition = (opt and opt.start) or 0
		length = 6
	end
	s:Play()
	local stopAfter = opt and opt.stopAfter
	if stopAfter and stopAfter < length then
		length = stopAfter
		local mine = v.turn
		task.delay(stopAfter, function()
			if v.turn == mine then
				Ui.tween(s, TweenInfo.new(0.08), { Volume = 0 })
				task.delay(0.09, function()
					if v.turn == mine then
						s:Stop()
					end
				end)
			end
		end)
	end
	v.free = os.clock() + length + 0.1
	return s
end

function Audio.play(name: string, opt: PlayOptions?): Sound?
	local v = take(ears)
	return if v then fire(v, name, opt) else nil
end

-- Som que sai de um ponto do quintal. Longe demais para ouvir = nem gasta uma voz.
function Audio.at(name: string, position: Vector3, opt: PlayOptions?, rolloff: number?): Sound?
	local far = rolloff or RANGE
	local cam = Workspace.CurrentCamera
	if cam and (cam.CFrame.Position - position).Magnitude > far + 10 then
		return nil
	end
	local v = take(world)
	if not v or not v.at then
		return nil
	end
	v.at.WorldPosition = position
	v.s.RollOffMaxDistance = far
	return fire(v, name, opt)
end

-- Mesma coisa, mas acompanhando uma peça que se mexe (ovo voando, gambá correndo)
function Audio.on(name: string, part: BasePart, opt: PlayOptions?): Sound?
	local s = Audio.at(name, part.Position, opt)
	if s then
		for _, v in world do
			if v.s == s then
				v.follow = part
			end
		end
	end
	return s
end

-- A voz de cada Treco. 1 = chama, 2 = alegre, 3 = assustado
function Audio.voice(id: string, kind: number, position: Vector3, volume: number?): Sound?
	local name = `v_{id}{kind}`
	return if Fita.marks[name] or Fita2.marks[name] then Audio.at(name, position, { volume = volume or 0.7, vary = 0.05 }, 90) else nil
end

function Audio.musicGroup(): SoundGroup
	return musicGroup
end

function Audio.sfxGroup(): SoundGroup
	return sfxGroup
end

function Audio.init()
	sfxGroup = group("Efeitos", 0.9)
	musicGroup = group("Musica", 0.8)
	for i = 1, EARS do
		local s = makeSound(sfxGroup)
		s.Name = `ouvido{i}`
		ears[i] = { s = s, free = 0, turn = 0 }
	end
	for i = 1, WORLD do
		local at = Instance.new("Attachment")
		at.Name = `Som{i}`
		at.Parent = Workspace.Terrain
		world[i] = { s = makeSound(at), at = at, free = 0, turn = 0 }
	end
	Ui.setSoundHook(function(name: string)
		Audio.play(name)
	end)
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ ears[1].s } :: { Instance })
			local rolos: { Instance } = {}
			for i = 2, #FITAS do
				local r = Instance.new("Sound")
				r.SoundId = FITAS[i].id
				table.insert(rolos, r)
			end
			ContentProvider:PreloadAsync(rolos)
		end)
	end)
	RunService.Heartbeat:Connect(function()
		for _, v in world do
			local p = v.follow
			if p and v.at then
				if p.Parent and v.free > os.clock() then
					v.at.WorldPosition = p.Position
				else
					v.follow = nil
				end
			end
		end
	end)
end

return Audio

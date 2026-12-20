--!strict
-- Toca os efeitos sonoros. Dois jeitos:
--   Audio.play("Click")              no ouvido (interface, o que acontece com você)
--   Audio.at("Punch", posição)       no mundo, com distância (o soco do vizinho soa longe)
-- Cada som varia um pouco a afinação para não cansar o ouvido quando repete muito.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Sounds = require(ReplicatedStorage.Shared.Sounds)
local Ui = require(script.Parent.Parent.Lib.Ui)

local Audio = {}

export type PlayOptions = {
	volume: number?,
	pitch: number?, -- multiplica a afinação
	vary: number?, -- variação aleatória (0.06 = ±6%)
	start: number?, -- começa em X segundos da amostra
	stopAfter: number?, -- corta depois de X segundos
}

local VOLUMES: { [string]: number } = {
	Click = 0.45,
	Hover = 0.18,
	Open = 0.35,
	Close = 0.3,
	Purchase = 0.6,
	Reward = 0.55,
	Coin = 0.5,
	Stinger = 0.55,
	Indicator = 0.4,
	Punch = 0.8,
	PunchHeavy = 0.9,
	Swing = 0.5,
	Whoosh = 0.45,
	Fly = 0.45,
	FlyUp = 0.45,
	Bag = 0.6,
	Launch = 0.7,
	Cannon = 0.45,
	Land = 0.5,
	Crack = 0.7,
	Hatch = 0.6,
	HatchBig = 0.6,
	Pick = 0.6,
	Place = 0.6,
	Cash = 0.55,
	Coins = 0.45,
	Alarm = 0.35,
	Lock = 0.6,
	Unlock = 0.55,
	Sparkle = 0.5,
	Squeak = 0.6,
	Toy = 0.55,
}

local sfxGroup: SoundGroup
local musicGroup: SoundGroup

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

local function idOf(name: string): string?
	local id = (Sounds :: any)[name]
	return if typeof(id) == "string" then id else nil
end

-- Uma "piscina" de Sounds por nome para não criar instância nova a cada clique
local pools: { [string]: { Sound } } = {}
local cursor: { [string]: number } = {}
local POOL_SIZE = 4

local function voice(name: string): Sound?
	local id = idOf(name)
	if not id then
		return nil
	end
	local pool = pools[name]
	if not pool then
		pool = {}
		for i = 1, POOL_SIZE do
			local s = Instance.new("Sound")
			s.Name = name .. i
			s.SoundId = id
			s.SoundGroup = sfxGroup
			s.Parent = sfxGroup
			pool[i] = s
		end
		pools[name] = pool
		cursor[name] = 0
	end
	local c = (cursor[name] % POOL_SIZE) + 1
	cursor[name] = c
	return pool[c]
end

local function configure(s: Sound, name: string, opt: PlayOptions?)
	local o: PlayOptions = opt or {}
	local vary = o.vary or 0.05
	s.Volume = (o.volume or 1) * (VOLUMES[name] or 0.5)
	s.PlaybackSpeed = (o.pitch or 1) * (1 + (math.random() * 2 - 1) * vary)
	s.TimePosition = o.start or 0
end

function Audio.play(name: string, opt: PlayOptions?): Sound?
	local s = voice(name)
	if not s then
		return nil
	end
	s:Stop()
	configure(s, name, opt)
	s:Play()
	local stopAfter = opt and opt.stopAfter
	if stopAfter then
		local snd = s
		task.delay(stopAfter, function()
			if snd.IsPlaying then
				local fade = Ui.tween(snd, TweenInfo.new(0.08), { Volume = 0 })
				fade.Completed:Wait()
				snd:Stop()
			end
		end)
	end
	return s
end

-- Som que sai de um ponto do quintal
function Audio.at(name: string, position: Vector3, opt: PlayOptions?, rolloff: number?): Sound?
	local id = idOf(name)
	if not id then
		return nil
	end
	local att = Instance.new("Attachment")
	att.WorldPosition = position
	att.Parent = Workspace.Terrain
	local s = Instance.new("Sound")
	s.SoundId = id
	s.SoundGroup = sfxGroup
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 14
	s.RollOffMaxDistance = rolloff or 180
	configure(s, name, opt)
	s.Parent = att
	s:Play()
	local life = opt and opt.stopAfter or 4
	Debris:AddItem(att, life + 0.2)
	return s
end

-- Mesma coisa, mas preso a uma peça que se mexe (ovo voando, gambá correndo)
function Audio.on(name: string, part: BasePart, opt: PlayOptions?): Sound?
	local id = idOf(name)
	if not id then
		return nil
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.SoundGroup = sfxGroup
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 14
	s.RollOffMaxDistance = 180
	configure(s, name, opt)
	s.Parent = part
	s:Play()
	Debris:AddItem(s, (opt and opt.stopAfter) or 4)
	return s
end

function Audio.musicGroup(): SoundGroup
	return musicGroup
end

function Audio.sfxGroup(): SoundGroup
	return sfxGroup
end

function Audio.init()
	sfxGroup = group("Efeitos", 0.9)
	musicGroup = group("Musica", 0.5)
	Ui.setSoundHook(function(name: string)
		Audio.play(name)
	end)
	-- pré-carrega os mais usados para o primeiro soco não sair mudo
	task.spawn(function()
		local ContentProvider = game:GetService("ContentProvider")
		local list: { Instance } = {}
		for _, n in { "Click", "Punch", "PunchHeavy", "Swing", "Pick", "Place", "Crack", "Hatch", "Coin" } do
			local s = voice(n)
			if s then
				table.insert(list, s)
			end
		end
		pcall(function()
			ContentProvider:PreloadAsync(list)
		end)
	end)
end

return Audio

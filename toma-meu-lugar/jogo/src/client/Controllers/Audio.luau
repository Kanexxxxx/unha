--!strict
-- Sons de interface (2D), sons no mundo (3D, saem do ponto da armadilha) e duas músicas
-- que se cruzam suavemente: calma no saguão, acelerada na corrida.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Sounds = require(ReplicatedStorage.Shared.Sounds)
local Ui = require(script.Parent.Parent.Lib.Ui)
local State = require(script.Parent.State)

local Audio = {}

local VOLUMES: { [string]: number } = {
	Click = 0.5,
	Hover = 0.18,
	Open = 0.45,
	Close = 0.4,
	Purchase = 0.7,
	Reward = 0.6,
	Coin = 0.55,
	Stinger = 0.8,
	Tick = 0.5,
	Victory = 0.8,
	Telegraph = 0.75,
	Swing = 0.9,
	Hit = 0.9,
	Boom = 0.7,
	Crumble = 0.8,
	Wind = 0.8,
	Piston = 0.9,
	Sweep = 0.9,
	Swap = 0.85,
	Spring = 0.7,
	Indicator = 0.5,
	Correct = 0.7,
	Wrong = 0.65,
	Reveal = 0.7,
	Fanfare = 0.7,
	Buzzer = 0.5,
	ShowEnd = 0.6,
	Hurry = 0.6,
	Applause = 0.5,
	Laugh = 0.4,
}

local uiGroup: SoundGroup = Ui.new("SoundGroup", { Name = "Interface", Volume = 1, Parent = SoundService })
local worldGroup: SoundGroup = Ui.new("SoundGroup", { Name = "Mundo", Volume = 1, Parent = SoundService })
local musicGroup: SoundGroup = Ui.new("SoundGroup", { Name = "Musica", Volume = 1, Parent = SoundService })

local musicOn = true
local tracks: { [string]: Sound } = {}
local currentTrack: string? = nil

local function idOf(name: string): string?
	local id = (Sounds :: any)[name]
	return if typeof(id) == "string" then id else nil
end

local lastPlayed: { [string]: number } = {}

function Audio.play(name: string, volume: number?, pitch: number?)
	local id = idOf(name)
	if not id then
		return
	end
	-- o mesmo som em menos de 40 ms vira ruído: ignora
	local t = os.clock()
	if lastPlayed[name] and t - lastPlayed[name] < 0.04 then
		return
	end
	lastPlayed[name] = t
	local s: Sound = Ui.new("Sound", {
		SoundId = id,
		Volume = volume or VOLUMES[name] or 0.6,
		PlaybackSpeed = (pitch or 1) * (1 + (math.random() - 0.5) * 0.08),
		SoundGroup = uiGroup,
		Parent = uiGroup,
	})
	s.Ended:Once(function()
		s:Destroy()
	end)
	s:Play()
	task.delay(8, function()
		if s.Parent then
			s:Destroy()
		end
	end)
end

function Audio.playAt(name: string, position: Vector3, volume: number?, pitch: number?)
	local id = idOf(name)
	if not id then
		return
	end
	local anchor: Part = Ui.new("Part", {
		Name = "SomNoMundo",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
		Size = Vector3.one,
		CFrame = CFrame.new(position),
		Parent = Workspace.CurrentCamera,
	})
	local s: Sound = Ui.new("Sound", {
		SoundId = id,
		Volume = volume or VOLUMES[name] or 0.7,
		PlaybackSpeed = (pitch or 1) * (1 + (math.random() - 0.5) * 0.1),
		RollOffMode = Enum.RollOffMode.InverseTapered,
		RollOffMinDistance = 18,
		RollOffMaxDistance = 260,
		SoundGroup = worldGroup,
		Parent = anchor,
	})
	s:Play()
	task.delay(6, function()
		anchor:Destroy()
	end)
end

local function makeTrack(name: string, volume: number): Sound
	local s: Sound = Ui.new("Sound", {
		Name = name,
		SoundId = idOf(name) or "",
		Looped = true,
		Volume = 0,
		SoundGroup = musicGroup,
		Parent = musicGroup,
	})
	s:SetAttribute("Target", volume)
	tracks[name] = s
	return s
end

function Audio.music(name: string?)
	if currentTrack == name then
		return
	end
	currentTrack = name
	for trackName, s in tracks do
		local target = (s:GetAttribute("Target") :: number?) or 0.3
		if trackName == name and musicOn then
			if not s.IsPlaying then
				s.TimePosition = 0
				s:Play()
			end
			TweenService:Create(s, TweenInfo.new(1.6), { Volume = target }):Play()
		else
			local t = TweenService:Create(s, TweenInfo.new(1.2), { Volume = 0 })
			t.Completed:Once(function()
				if currentTrack ~= trackName or not musicOn then
					s:Pause()
				end
			end)
			t:Play()
		end
	end
end

function Audio.setMusic(on: boolean)
	musicOn = on
	local name = currentTrack
	-- força o laço de Audio.music a rodar (com a mesma faixa ele sairia na hora):
	-- ligado, a faixa volta; desligado, todas abaixam
	currentTrack = "__trocando__"
	Audio.music(name)
end

function Audio.musicOn(): boolean
	return musicOn
end

-- saguão: tema do programa; corrida: relógio acelerado; na Cabine dos Ecos: zumbido de suspense
local function trackForState(s: string): string
	if s == "running" and State.role() == "eco" then
		return "MusicEco"
	end
	return if s == "countdown" or s == "running" then "MusicRound" else "MusicLobby"
end

function Audio.init()
	Ui.setSoundHook(function(name)
		Audio.play(name)
	end)
	makeTrack("MusicLobby", 0.32)
	makeTrack("MusicRound", 0.26)
	makeTrack("MusicEco", 0.34)
	State.RoundChanged:connect(function(s)
		Audio.music(trackForState(s))
	end)
	State.RoleChanged:connect(function()
		Audio.music(trackForState(State.round()))
	end)
end

function Audio.start()
	Audio.music(trackForState(State.round()))
end

return Audio

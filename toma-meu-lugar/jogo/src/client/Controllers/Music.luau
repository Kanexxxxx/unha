--!strict
-- A trilha do jogo. Cada região tem as suas músicas (shared/Musicas), todas calmas e baixinhas.
--   * mudou de região: a música de antes some e a nova entra, sem corte;
--   * à noite e na chuva, a próxima faixa sai da lista da noite ou da chuva;
--   * entre uma faixa e outra há um silêncio, e aí se ouve o lugar: grilo, rio, vento;
--   * nunca repete a última faixa. Som importante abaixa a música por um instante (Music.duck).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Continente = require(ReplicatedStorage.Shared.Continente)
local Musicas = require(ReplicatedStorage.Shared.Musicas)
local Audio = require(script.Parent.Audio)
local Ui = require(script.Parent.Parent.Lib.Ui)

local Music = {}

local FADE_IN, FADE_OUT = 4, 2.5
local SETTLE = 3.5 -- só troca depois de ficar este tempo na região: passar pela divisa não conta
local REST = { 9, 20 } -- silêncio entre faixas

type Deck = { sound: Sound, level: number, target: number, peak: number }
local decks: { Deck } = {}
local live = 1
local enabled = true
local started = false
local duckUntil = 0
local master = 1

local place = "" -- região que está tocando
local candidate, since = "", 0
local restUntil = 0
local lastId = 0
local turn = 0
local scene, sceneUntil = "", 0
local rng = Random.new()

local function region(): string
	local cam = Workspace.CurrentCamera
	local me = Players.LocalPlayer
	local char = if me then me.Character else nil
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local at = if root and root:IsA("BasePart") then root.Position elseif cam then cam.CFrame.Position else Vector3.zero
	local id = Continente.at(at)
	return if Musicas[id] then id else "quintal"
end

-- de que lista sai a próxima faixa
function Music.listFor(id: string, t: number, k: number): string
	local wet = Ceu.mix(t).chuva
	if wet > 0.35 and k % 2 == 1 then
		return "chuva"
	end
	if Ceu.isNight(t) and k % 2 == 0 then
		return "noite"
	end
	return id
end

local function choose(list: { Musicas.Faixa }): Musicas.Faixa
	local k = rng:NextInteger(1, #list)
	if list[k].id == lastId and #list > 1 then
		k = k % #list + 1
	end
	lastId = list[k].id
	return list[k]
end

local function hush()
	for _, d in decks do
		d.target = 0
	end
end

local function play(listId: string)
	hush()
	live = live % #decks + 1
	local d = decks[live]
	local f = choose(Musicas[listId])
	d.sound:Stop()
	d.sound.SoundId = `rbxassetid://{f.id}`
	d.sound.TimePosition = 0
	d.sound.Volume = 0
	d.level = 0
	d.target = 1
	d.peak = f.volume
	d.sound:Play()
	turn += 1
end

-- cena especial (o ringue): toma o lugar da região por alguns segundos; "" encerra
function Music.scene(id: string, seconds: number)
	if id == "" then
		if scene ~= "" then
			scene = ""
			hush()
			restUntil = os.clock() + 6
		end
	elseif Musicas[id] then
		scene = id
		sceneUntil = os.clock() + seconds
		if enabled and started then
			play(id)
		end
	end
end

-- Abaixa a música por um instante (para um som importante aparecer)
function Music.duck(seconds: number?)
	duckUntil = math.max(duckUntil, os.clock() + (seconds or 1.5))
end

function Music.isEnabled(): boolean
	return enabled
end

-- botão MÚSICA
function Music.toggle(): boolean
	enabled = not enabled
	Ui.sfx("clique")
	if enabled then
		restUntil = 0
	else
		hush()
	end
	return enabled
end

function Music.init()
	for i = 1, 2 do
		local s = Instance.new("Sound")
		s.Name = `Faixa{i}`
		s.SoundGroup = Audio.musicGroup()
		s.Parent = Audio.musicGroup()
		table.insert(decks, { sound = s, level = 0, target = 0, peak = 0.3 })
	end
end

local function think()
	local now = os.clock()
	if not enabled then
		return
	end
	if scene ~= "" then
		if now > sceneUntil then
			Music.scene("", 0)
		end
		return
	end
	local here = region()
	if here ~= candidate then
		candidate = here
		since = now
	end
	local d = decks[live]
	if here ~= place and now - since > SETTLE then
		place = here
		restUntil = 0
		turn = 1 -- chegou num lugar novo: a primeira é sempre a dele
		play(here)
		return
	end
	local over = d.target == 0 or not d.sound.IsPlaying
	if over and d.level <= 0.01 or d.sound.TimeLength > 0 and not d.sound.IsPlaying then
		if restUntil == 0 then
			restUntil = now + rng:NextNumber(REST[1], REST[2])
		elseif now > restUntil and place ~= "" then
			restUntil = 0
			play(Music.listFor(place, Ceu.now(), turn))
		end
	end
end

function Music.start()
	if started then
		return
	end
	started = true
	local acc = 1
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc > 0.5 then
			acc = 0
			think()
		end
		local want = if os.clock() < duckUntil then 0.35 else 1
		master += (want - master) * math.min(1, dt * 5)
		for _, d in decks do
			if d.level == 0 and d.target == 0 then
				continue
			end
			if d.level < d.target then
				d.level = math.min(d.target, d.level + dt / FADE_IN)
			elseif d.level > d.target then
				d.level = math.max(d.target, d.level - dt / FADE_OUT)
			end
			d.sound.Volume = d.peak * d.level * d.level * master
			if d.level == 0 then
				d.sound:Stop()
			end
		end
	end)
end

return Music

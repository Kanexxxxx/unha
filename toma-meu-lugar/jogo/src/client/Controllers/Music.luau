--!strict
-- "Forró do Quintal": a música do jogo, composta aqui, nota por nota.
-- Não existe arquivo de música: um sequenciador toca amostras curtas (zabumba, palma, triângulo,
-- ganzá, blocos de madeira e um pizzicato de violino) no ritmo de baião, a 112 batidas por minuto.
--
-- Como funciona
--   - O compasso tem 16 passos (semicolcheias). A cada passo, cada instrumento olha a sua partitura.
--   - A altura das notas vem da velocidade de reprodução: subir 12 semitons = tocar 2x mais rápido.
--     A melodia está em Sol mixolídio (o "sétimo grau abaixado" que dá cara de sertão).
--   - Progressão: I | I | IV | I | V | IV | I | V  (Sol, Dó, Ré).
--   - Duas camadas: CALMA (zabumba, ganzá, baixo, melodia) e AGITO (+ triângulo, palmas, blocos).
--     O resto do jogo chama Music.excite() quando acontece algo (alarme, ovo raro, briga) e a
--     camada de agito entra por alguns segundos.
--   - Forma: A (melodia inteira, 8 compassos) → B (melodia só nos tempos fortes, mais respiro) → A…
--   - Um leve "balanço" atrasa as semicolcheias pares, como um zabumbeiro de verdade.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sounds = require(ReplicatedStorage.Shared.Sounds)
local Audio = require(script.Parent.Audio)
local Ui = require(script.Parent.Parent.Lib.Ui)

local Music = {}

local BPM = 112
local STEP = 60 / BPM / 4 -- duração de uma semicolcheia
local SWING = 0.14 -- fração do passo que as semicolcheias "fracas" atrasam
local MELODY_SHIFT = -5 -- transpõe tudo para o pizzicato não ficar fino demais
local BASS_SHIFT = -17

-- Partitura da melodia: por compasso, "passo:semitom" (0 = Sol)
local MELODY_TEXT = {
	"0:7 3:4 6:7 8:12 11:10 14:7",
	"0:9 2:7 4:4 6:2 8:0 12:4 14:7",
	"0:9 3:12 6:9 8:5 10:9 12:12 14:14",
	"0:12 2:10 4:7 6:4 8:7",
	"0:14 3:11 6:14 8:7 11:11 14:14",
	"0:12 3:9 6:5 8:9 10:12 12:9 14:5",
	"0:7 2:12 4:16 6:14 8:12 10:10 12:7 14:4",
	"0:2 2:4 4:5 6:7 8:11 10:14 12:7",
}
-- Raiz do acorde de cada compasso (semitons a partir de Sol)
local CHORD_ROOT = { 0, 0, 5, 0, 7, 5, 0, 7 }

type Note = { step: number, semi: number }
local melody: { { Note } } = {}
for bar, line in MELODY_TEXT do
	local notes: { Note } = {}
	for stepText, semiText in string.gmatch(line, "(%d+):(%-?%d+)") do
		table.insert(notes, { step = tonumber(stepText) :: number, semi = tonumber(semiText) :: number })
	end
	melody[bar] = notes
end

-- Ritmo de cada instrumento: passos em que toca e o volume de cada um
local KICK: { [number]: number } = { [0] = 1, [3] = 0.7, [8] = 0.95, [11] = 0.65 }
local CLAP: { [number]: number } = { [4] = 0.9, [12] = 1 }
local BLOCK_HI: { [number]: number } = { [2] = 0.8, [10] = 0.8, [15] = 0.45 }
local BLOCK_LO: { [number]: number } = { [6] = 0.8, [7] = 0.5, [14] = 0.8 }
-- baixo: passo -> intervalo sobre a raiz
local BASS: { [number]: number } = { [0] = 0, [3] = 0, [8] = 7, [11] = 0 }

type Instrument = {
	name: string,
	voices: { Sound },
	cursor: number,
	gain: number,
	layer: "calm" | "action",
}

local instruments: { [string]: Instrument } = {}
local enabled = true
local playing = false
local stepIndex = 0 -- 0..15
local bar = 1 -- 1..8
local section = "A"
local nextTime = 0
local actionLevel = 0 -- 0..1, sobe com excite() e desce sozinho
local actionUntil = 0
local master = 1
local duckUntil = 0

local function makeInstrument(name: string, sampleKey: string, count: number, gain: number, layer: "calm" | "action"): Instrument
	local id = (Sounds :: any)[sampleKey]
	local voices: { Sound } = {}
	for i = 1, count do
		local s = Instance.new("Sound")
		s.Name = name .. i
		s.SoundId = if typeof(id) == "string" then id else ""
		s.SoundGroup = Audio.musicGroup()
		s.Volume = 0
		s.Parent = Audio.musicGroup()
		voices[i] = s
	end
	local inst: Instrument = { name = name, voices = voices, cursor = 0, gain = gain, layer = layer }
	instruments[name] = inst
	return inst
end

local token: { [Sound]: number } = {}

local function hit(inst: Instrument, velocity: number, semitones: number?, cutAfter: number?)
	local layerGain = if inst.layer == "action" then actionLevel else 1
	if layerGain <= 0.02 then
		return
	end
	inst.cursor = (inst.cursor % #inst.voices) + 1
	local s = inst.voices[inst.cursor]
	s:Stop()
	local myToken = (token[s] or 0) + 1
	token[s] = myToken
	s.TimePosition = 0
	s.PlaybackSpeed = 2 ^ ((semitones or 0) / 12)
	s.Volume = inst.gain * velocity * layerGain * master
	s:Play()
	if cutAfter then
		local snd = s
		task.delay(cutAfter, function()
			-- só corta se a mesma voz não foi reaproveitada para outra nota
			if token[snd] == myToken and snd.IsPlaying then
				snd.Volume *= 0.25
				task.delay(0.03, function()
					snd:Stop()
				end)
			end
		end)
	end
end

local function humanize(v: number): number
	return v * (0.9 + math.random() * 0.15)
end

local function playStep(step: number)
	local calmOnly = actionLevel < 0.02
	local root = CHORD_ROOT[bar]

	-- zabumba
	local k = KICK[step]
	if k then
		hit(instruments.Kick, humanize(k))
	end
	-- ganzá: toda semicolcheia, mais forte no tempo
	local shakerVel = if step % 4 == 0 then 0.9 elseif step % 2 == 0 then 0.55 else 0.35
	hit(instruments.Shaker, humanize(shakerVel), (math.random() - 0.5) * 0.6, 0.11)
	-- baixo
	local b = BASS[step]
	if b then
		hit(instruments.Bass, humanize(if step == 0 then 1 else 0.75), BASS_SHIFT + root + b, STEP * 2.6)
	end
	-- camada de agito
	if not calmOnly then
		-- triângulo: aberto nos contratempos, abafado no resto
		local open = step % 4 == 2
		hit(instruments.Triangle, humanize(if open then 0.9 else 0.4), 0, if open then nil else 0.07)
		local c = CLAP[step]
		if c then
			hit(instruments.Clap, humanize(c), (math.random() - 0.5) * 0.8)
		end
		local hi = BLOCK_HI[step]
		if hi then
			hit(instruments.BlockHi, humanize(hi))
		end
		local lo = BLOCK_LO[step]
		if lo then
			hit(instruments.BlockLo, humanize(lo))
		end
	end
	-- melodia
	for _, n in melody[bar] do
		if n.step == step then
			local strong = step % 8 == 0
			if section == "A" or strong then
				local vel = if strong then 1 else 0.8
				hit(instruments.Melody, humanize(vel), MELODY_SHIFT + n.semi)
				-- na parte B, uma oitava abaixo responde à nota (pergunta e resposta)
				if section == "B" then
					local semi = n.semi
					task.delay(STEP * 3, function()
						hit(instruments.Melody, humanize(0.55), MELODY_SHIFT + semi - 12)
					end)
				end
			end
		end
	end
end

local function advance()
	stepIndex += 1
	if stepIndex >= 16 then
		stepIndex = 0
		bar += 1
		if bar > 8 then
			bar = 1
			section = if section == "A" then "B" else "A"
		end
	end
end

local function stepDuration(step: number): number
	-- semicolcheias fracas (ímpares) atrasam; a seguinte compensa
	if step % 2 == 0 then
		return STEP * (1 + SWING)
	end
	return STEP * (1 - SWING)
end

-- Agito: alguma coisa aconteceu (ovo raro, alarme, briga). A percussão entra por `seconds`.
function Music.excite(seconds: number?)
	actionUntil = math.max(actionUntil, os.clock() + (seconds or 12))
end

-- Abaixa a música por um instante (para um som importante aparecer)
function Music.duck(seconds: number?)
	duckUntil = math.max(duckUntil, os.clock() + (seconds or 1.5))
end

function Music.setEnabled(on: boolean)
	enabled = on
end

function Music.isEnabled(): boolean
	return enabled
end

function Music.position(): (number, number, string)
	return bar, stepIndex, section
end

function Music.init()
	makeInstrument("Kick", "MKick", 3, 0.75, "calm")
	makeInstrument("Shaker", "MShaker", 3, 0.16, "calm")
	makeInstrument("Bass", "MPluck", 3, 0.7, "calm")
	makeInstrument("Melody", "MPluck", 6, 0.5, "calm")
	makeInstrument("Triangle", "MTriangle", 4, 0.16, "action")
	makeInstrument("Clap", "MClap", 2, 0.45, "action")
	makeInstrument("BlockHi", "MBlockHi", 2, 0.35, "action")
	makeInstrument("BlockLo", "MBlockLo", 2, 0.35, "action")
end

function Music.start()
	if playing then
		return
	end
	playing = true
	-- espera as amostras carregarem para a primeira volta não sair desencontrada
	local list: { Instance } = {}
	for _, inst in instruments do
		table.insert(list, inst.voices[1])
	end
	pcall(function()
		game:GetService("ContentProvider"):PreloadAsync(list)
	end)
	nextTime = os.clock() + 0.3
	RunService.Heartbeat:Connect(function(dt)
		local now = os.clock()
		-- a camada de agito entra e sai devagar (2 s para subir, 4 s para descer)
		local target = if now < actionUntil then 1 else 0
		if actionLevel < target then
			actionLevel = math.min(target, actionLevel + dt / 2)
		elseif actionLevel > target then
			actionLevel = math.max(target, actionLevel - dt / 4)
		end
		local targetMaster = if not enabled then 0 elseif now < duckUntil then 0.35 else 1
		master += (targetMaster - master) * math.min(1, dt * 6)
		if master < 0.01 and not enabled then
			nextTime = now + STEP
			return
		end
		-- se o jogo travou (troca de aba), não despeja uma rajada de notas atrasadas
		if now - nextTime > 0.25 then
			nextTime = now
		end
		while now >= nextTime do
			playStep(stepIndex)
			nextTime += stepDuration(stepIndex)
			advance()
		end
	end)
end

-- usado pela interface (botão de som)
Music.toggle = function(): boolean
	enabled = not enabled
	Ui.sfx("clique")
	return enabled
end

return Music

--!strict
-- Toca a historinha de abertura (a cena em si está em Lib/Historia): prepara a tela, segura a câmera, dispara os sons
-- na hora certa, deixa pular e devolve o jogo com a câmera já atrás da pessoa.

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Ceu = require(ReplicatedStorage.Shared.Ceu)
local Config = require(ReplicatedStorage.Shared.Config)
local Formas = require(ReplicatedStorage.Shared.Formas)
local Historia = require(script.Parent.Parent.Lib.Historia)
local Palco = require(script.Parent.Parent.Lib.Palco)
local Shake = require(script.Parent.Parent.Lib.Shake)
local Ui = require(script.Parent.Parent.Lib.Ui)
local Audio = require(script.Parent.Audio)
local Hud = require(script.Parent.Hud)
local Music = require(script.Parent.Music)

local C = Config.Colors
local TINTA = Color3.fromHex("1d1713")
local Filme = {}

local screen: Ui.Screen
local tocando = false
Filme.montando = false -- verdade enquanto a cena ainda não pode aparecer (a capa de entrada espera por isto)

function Filme.tocando(): boolean
	return tocando
end

-- o ninho da cena é sempre o mesmo (o caminho dele foi conferido em foto: nada tampa a câmera)
Filme.NINHO = 4
function Filme.ninho(): CFrame
	local a = Filme.NINHO * math.pi * 2 / Config.Nest.Count
	local em = Vector3.new(math.cos(a), 0, math.sin(a)) * Config.Nest.Radius
	local q = Workspace:FindFirstChild("Quintal")
	local m = q and q:FindFirstChild(`Ninho{Filme.NINHO + 1}`)
	local deck = m and m:FindFirstChild("Deck")
	local y = if deck and deck:IsA("BasePart") then deck.Position.Y + deck.Size.X / 2 else 1.2 -- o piso é um cilindro deitado
	em = Vector3.new(em.X, y, em.Z)
	return CFrame.lookAt(em, Vector3.new(0, y, 0))
end

-- de onde a câmera do jogo olha para quem está parado
local function atras(): CFrame
	local me = Players.LocalPlayer
	local char = me and me.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return CFrame.lookAt(Vector3.new(0, 11, 44), Vector3.new(0, 7, 30))
	end
	local l = root.CFrame.LookVector
	local olha = Vector3.new(l.X, -0.26, l.Z).Unit
	local foco = root.Position + Vector3.new(0, 1.5, 0)
	return CFrame.lookAt(foco - olha * 12.5, foco)
end

function Filme.toca(depois: (() -> ())?)
	if tocando then
		return
	end
	tocando = true
	Filme.montando = true
	screen.setEnabled(true)
	Palco.entra("filme", { "Filme" })
	local host: Frame = Ui.new("Frame", { Name = "Filme", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = true, Parent = screen.gui })
	-- engole o toque: ninguém anda nem soca atrás do filme
	Ui.new("TextButton", { Name = "Tampa", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Modal = true, ZIndex = 1, Parent = host })
	local palco: Frame = Ui.new("Frame", { Name = "Palco", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2, Parent = host })
	-- enquanto o mundo chega, só a noite e a gravura da geladeira respirando
	local espera: Frame = Ui.new("Frame", { Name = "Espera", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(12, 10, 20), BorderSizePixel = 0, ZIndex = 50, Parent = host })
	local selo: ImageLabel = Ui.new("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.3, 0.42), BackgroundTransparency = 1, Image = (Formas.filme :: any).titulo, ScaleType = Enum.ScaleType.Fit, ZIndex = 51, Parent = espera })

	local cam = Workspace.CurrentCamera :: Camera
	local lente = cam.FieldOfView
	local fita: Historia.Fita? = nil
	local acabou = false
	local vigia: RBXScriptConnection? = nil
	local function fim()
		if acabou then
			return
		end
		acabou = true
		RunService:UnbindFromRenderStep("Historinha")
		if vigia then
			vigia:Disconnect()
		end
		Ceu.cena = nil
		if fita then
			pcall(fita.limpa)
		end
		cam.CFrame = atras()
		cam.FieldOfView = lente
		cam.CameraType = Enum.CameraType.Custom
		Music.scene("", 0)
		host:Destroy()
		screen.setEnabled(false)
		tocando = false
		Filme.montando = false
		Palco.sai("filme")
		if depois then
			depois()
		end
	end

	-- espera o que a cena usa; internet ruim não segura ninguém por muito tempo
	local me = Players.LocalPlayer
	local pediu = os.clock()
	local function chegou(): boolean
		local moldes = ReplicatedStorage:FindFirstChild("Moldes")
		local q = Workspace:FindFirstChild("Quintal")
		local char = me and me.Character
		return moldes ~= nil and moldes:FindFirstChild("Ovo_lendario") ~= nil and q ~= nil and q:FindFirstChild("Chocadeira") ~= nil and char ~= nil and char:FindFirstChild("HumanoidRootPart") ~= nil and char:FindFirstChild("RightHand") ~= nil
	end
	while os.clock() - pediu < 12 and not (chegou() and (ReplicatedStorage:FindFirstChild("MoldeGamba") or os.clock() - pediu > 6)) do
		selo.Size = UDim2.fromScale(0.3, 0.42 + 0.02 * math.sin((os.clock() - pediu) * 3))
		task.wait()
	end
	local molde = ReplicatedStorage:FindFirstChild("MoldeGamba")
	local ok, erro = pcall(function()
		fita = Historia.monta(palco, {
			ninho = Filme.ninho(),
			corpo = if me then me.Character else nil,
			gamba = if molde and molde:IsA("Model") then molde else nil,
			volta = atras,
		})
	end)
	if not ok or not fita then
		warn("[Historinha] " .. tostring(erro))
		local resto = Workspace:FindFirstChild("Historinha")
		if resto then
			resto:Destroy()
		end
		fim()
		return
	end
	local f: Historia.Fita = fita
	local imgs: { Instance } = {}
	for _, d in palco:GetDescendants() do
		if d:IsA("ImageLabel") then
			table.insert(imgs, d)
		end
	end
	local cenario = Workspace:FindFirstChild("Historinha")
	for _, d in if cenario then cenario:GetDescendants() else {} do
		if d:IsA("MeshPart") then
			table.insert(imgs, d)
		end
	end
	local pronto = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(imgs)
		end)
		pronto = true
	end)
	pediu = os.clock()
	while not pronto and os.clock() - pediu < 5 do
		task.wait()
	end
	-- na entrada, a capa viva ainda cobre a tela: o filminho só começa a contar quando ela abre
	Filme.montando = false
	local pg = if me then me:FindFirstChild("PlayerGui") else nil
	if pg and pg:FindFirstChild("CapaViva") then
		pediu = os.clock()
		while not ReplicatedFirst:GetAttribute("Abriu") and os.clock() - pediu < 4 do
			task.wait()
		end
		task.wait(0.7)
	end
	espera:Destroy()

	local pular: TextButton = Ui.new("TextButton", { Name = "Pular", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -46, 0, 30), Size = UDim2.fromOffset(104, 46), BackgroundColor3 = TINTA, AutoButtonColor = true, Text = "PULAR", TextColor3 = C.Paper, FontFace = Ui.Display, TextSize = 20, ZIndex = 80, Parent = host })
	Ui.corner(pular, 6)
	Ui.stroke(pular, C.Paper, 2)
	Music.scene("sertao", f.dura)

	local t0 = os.clock()
	local prox = 1
	pular.Activated:Connect(function()
		-- pular não corta seco: a câmera já voa para trás da pessoa
		local agora = os.clock() - t0
		if agora < Historia.VOLTA then
			t0 -= Historia.VOLTA - agora
			prox = #f.deixas + 1
			pular.Visible = false
		end
	end)
	-- renasceu ou perdeu o corpo no meio: o jogo tenta pegar a câmera de volta
	vigia = cam:GetPropertyChangedSignal("CameraType"):Connect(function()
		if not acabou and cam.CameraType ~= Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Scriptable
		end
	end)
	cam.CameraType = Enum.CameraType.Scriptable
	-- antes do tremor (Shake soma o dele logo depois)
	RunService:BindToRenderStep("Historinha", Enum.RenderPriority.Camera.Value, function()
		local t = os.clock() - t0
		if t >= f.dura then
			fim()
			return
		end
		local bom, cf, fov, hora, w = pcall(f.set, t)
		if not bom then
			warn("[Historinha] " .. tostring(cf))
			fim()
			return
		end
		cam.CFrame = cf
		cam.FieldOfView = fov
		cam.Focus = cf * CFrame.new(0, 0, -20)
		-- a hora e o tempo de verdade voltam aos poucos, enquanto a câmera desce
		Ceu.cena = nil
		local agora = Ceu.now()
		local real, mix = Ceu.hour(agora), Ceu.mix(agora)
		local dif = (real - hora + 12) % 24 - 12
		Ceu.cena = {
			hora = (hora + dif * w) % 24,
			mix = { chuva = mix.chuva * w, vento = 0.3 + (mix.vento - 0.3) * w, nuvem = 0.3 + (mix.nuvem - 0.3) * w, raio = mix.raio * w },
		}
		while prox <= #f.deixas and f.deixas[prox].t <= t do
			local s = f.deixas[prox]
			if s.n then
				Audio.play(s.n, { volume = s.v })
				if s.n == "fi_pof" or s.n == "fi_carimbo" or s.n == "fi_soluco" then
					Shake.add(if s.n == "fi_soluco" then 0.22 else 0.4)
				end
			end
			if s.f then
				task.spawn(s.f)
			end
			prox += 1
		end
	end)
	-- o jogo pode chamar isto de um pcall: só devolve quando a cena termina
	while not acabou do
		task.wait()
	end
end

function Filme.init()
	screen = Ui.screen("Filme", 90, true)
	screen.setEnabled(false)
	Hud.menu.film = function()
		if Hud.closeDrawer then
			Hud.closeDrawer()
		end
		task.spawn(function()
			Filme.toca()
		end)
	end
end

return Filme

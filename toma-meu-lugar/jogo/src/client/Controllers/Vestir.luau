--!strict
-- Veste os bichos: acessório na cabeça (ou nos olhos) e o nome que a pessoa deu.
-- Lê os atributos do modelo ("Acess", "Nome"); as medidas de cada cabeça estão em shared/Cabecas.
-- A peça entra como mais um pedaço do corpo, então amassa, pula e balança junto com ele (Vida).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Cabecas = require(ReplicatedStorage.Shared.Cabecas)
local Config = require(ReplicatedStorage.Shared.Config)
local Ui = require(script.Parent.Parent.Lib.Ui)

local Vestir = {}

-- quanto a peça afunda na cabeça e que fração da largura dela ocupa
local AJUSTE: { [string]: { fundo: number, largo: number } } = {
	palha = { fundo = 0.30, largo = 1 },
	coroa = { fundo = 0.42, largo = 0.95 },
	bone = { fundo = 0.42, largo = 1 },
	cangaceiro = { fundo = 0.36, largo = 1 },
	panela = { fundo = 0.40, largo = 0.98 },
	caixa = { fundo = -0.33, largo = 0.92 },
	laco = { fundo = 0.1, largo = 0.62 },
	flor = { fundo = 0.12, largo = 0.72 },
	antena = { fundo = 0.12, largo = 0.8 },
}

function Vestir.put(model: Model, id: string)
	local old = model:FindFirstChild("Acessorio")
	if old then
		if old:GetAttribute("De") == id then
			return
		end
		old:Destroy()
	end
	local core = model.PrimaryPart
	local cab = Cabecas[tostring(model:GetAttribute("Id") or model.Name)]
	local moldes = ReplicatedStorage:FindFirstChild("Moldes")
	local src = moldes and moldes:FindFirstChild("ac_" .. id)
	if id == "" or not core or not cab or not src or not src:IsA("MeshPart") then
		return
	end
	local s = model:GetScale()
	local aj = AJUSTE[id]
	local at: Vector3
	local k: number
	if aj then
		k = cab.r * aj.largo
		at = cab.top - Vector3.new(0, aj.fundo * cab.r, 0)
	else -- óculos: no meio dos olhos
		k = cab.gap / 0.56
		at = cab.eye - Vector3.new(0, 0, 0.2)
	end
	local c = src:Clone()
	c.Name = "Acessorio"
	c:SetAttribute("De", id)
	c.Size = src.Size * k * s
	c.Anchored = false
	c.CanCollide = false
	c.CanQuery = false
	c.CanTouch = false
	c.Massless = true
	local center = src:GetAttribute("Center")
	local mid = if typeof(center) == "Vector3" then center else Vector3.zero
	local offset = CFrame.new((at + mid * k) * s) * src.CFrame.Rotation
	c.CFrame = core.CFrame * offset
	local w = Instance.new("Weld")
	w.Name = "Enfeite"
	w.Part0 = core
	w.Part1 = c
	w.C0 = offset
	w.Parent = c
	c.Parent = model
	if not model:IsDescendantOf(Workspace) then
		c.Anchored = true -- retrato na tela: nada se mexe
	end
end

local function tag(model: Model, nome: string)
	local old = model:FindFirstChild("PlacaNome")
	if old then
		old:Destroy()
	end
	local core = model.PrimaryPart
	local cab = Cabecas[tostring(model:GetAttribute("Id") or "")]
	if nome == "" or not core or model:GetAttribute("Kind") ~= nil then -- no ninho, o cartão já diz o nome
		return
	end
	local h = (if cab then cab.top.Y else 4.6) * model:GetScale() + 0.9
	local bb: BillboardGui = Ui.new("BillboardGui", { Name = "PlacaNome", Adornee = core, Size = UDim2.fromOffset(110, 18), StudsOffsetWorldSpace = Vector3.new(0, h, 0), LightInfluence = 0, MaxDistance = 42, Parent = model })
	local l = Ui.label(bb, { Size = UDim2.fromScale(1, 1), Text = nome, Font = Ui.Hand, TextSize = 15, TextColor3 = Config.Colors.Cream })
	Ui.textStroke(l, Config.Colors.Ink, 1.6)
end

-- fica de olho nos atributos e troca na hora
function Vestir.watch(model: Model)
	local function acess()
		Vestir.put(model, tostring(model:GetAttribute("Acess") or ""))
	end
	local function nome()
		tag(model, tostring(model:GetAttribute("Nome") or ""))
	end
	model:GetAttributeChangedSignal("Acess"):Connect(acess)
	model:GetAttributeChangedSignal("Nome"):Connect(nome)
	acess()
	nome()
end

function Vestir.start()
	local itens = Workspace:WaitForChild("Itens", 60)
	if not itens then
		return
	end
	local function add(m: Instance)
		if m:IsA("Model") and m:GetAttribute("Kind") == "treco" then
			-- o corpo chega primeiro; a roupa entra um instante depois
			task.delay(0.1, function()
				if m.Parent then
					Vestir.watch(m)
				end
			end)
		end
	end
	for _, m in itens:GetChildren() do
		add(m)
	end
	itens.ChildAdded:Connect(add)
end

return Vestir

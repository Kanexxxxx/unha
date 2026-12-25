--!strict
-- Monta o quintal uma vez, no início: ilha, Chocadeira, os 8 ninhos e os moldes dos Trecos.
-- Os outros sistemas leem daqui onde as coisas ficam.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Ovos = require(ReplicatedStorage.Shared.Ovos)
local Arquipelago = require(script.Parent.Parent.World.Arquipelago)
local Bacia = require(script.Parent.Parent.World.Bacia)
local Chocadeira = require(script.Parent.Parent.World.Chocadeira)
local Largo = require(script.Parent.Parent.World.Largo)
local Marcos = require(script.Parent.Parent.World.Marcos)
local NestModel = require(script.Parent.Parent.World.NestModel)
local TrecoModels = require(script.Parent.Parent.World.TrecoModels)
local Pendura = require(script.Parent.Parent.World.Pendura)
local Plantio = require(script.Parent.Parent.World.Plantio)
local Terreno = require(script.Parent.Parent.World.Terreno)
local Yard = require(script.Parent.Parent.World.Yard)

local World = {}

World.nests = {} :: { NestModel.Info }
World.choc = (nil :: any) :: Chocadeira.Info
World.items = (nil :: any) :: Folder -- ovos e Trecos soltos ou nos ninhos
World.npcs = (nil :: any) :: Folder
World.ringPad = CFrame.new()
World.bacia = (nil :: any) :: Bacia.Info

function World.init()
	TrecoModels.loadMeshes() -- primeiro: as ilhas usam as mesmas malhas
	Terreno.build() -- antes do quintal, que escava e planta por cima
	local layout = Yard.build()
	Arquipelago.build()
	Largo.build() -- antes do plantio, que respeita o terreiro
	Marcos.build() -- idem: um marco em cada canto vazio do mundo
	Plantio.build()
	Pendura.start()
	World.choc = Chocadeira.build(layout.root)
	local tomada = Chocadeira.tomada(layout.root)
	tomada.CanCollide, tomada.CanQuery = true, true
	tomada:SetAttribute("Soco", true)
	table.insert(Arquipelago.props, { at = tomada.Position, r = 2.4, model = tomada, ready = 0 })
	local gato = Chocadeira.gato(layout.root)
	gato.CanQuery = true
	gato:SetAttribute("Soco", true)
	table.insert(Arquipelago.props, { at = gato.Position, r = 3.2, model = gato, ready = 0 })
	for _, c in layout.coisas do
		local bola = c.Name == "bolameia"
		table.insert(Arquipelago.props, {
			at = Vector3.new(c.Position.X, 3, c.Position.Z), r = if bola then 1.4 else math.min(c.Size.X, c.Size.Z) / 2,
			model = c, ready = 0, gol = if bola then layout.gol else nil,
		})
	end
	for i, frame in layout.nestFrames do
		World.nests[i] = NestModel.build(layout.root, i, frame)
	end
	World.ringPad = layout.ringPad
	World.bacia = Bacia.build(layout.root, layout.ringPad)

	-- um lugar seguro para nascer antes de ganhar um ninho (o pátio)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Patio"
	spawn.Anchored = true
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.CFrame = CFrame.new(0, 2.6, 30)
	spawn.Parent = layout.root

	local items = Instance.new("Folder")
	items.Name = "Itens"
	items.Parent = Workspace
	World.items = items
	local npcs = Instance.new("Folder")
	npcs.Name = "Gambas"
	npcs.Parent = Workspace
	World.npcs = npcs

	local ids: { string } = {}
	for _, def in Trecos.List do
		table.insert(ids, def.id)
	end
	local eggs: { string } = {}
	for _, o in Ovos.List do
		table.insert(eggs, o.id)
	end
	TrecoModels.publishTemplates(ids, eggs)
end

-- Altura do chão num ponto (raio para baixo contra o quintal)
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
function World.groundAt(pos: Vector3): Vector3?
	local q = Workspace:FindFirstChild("Quintal")
	if not q then
		return nil
	end
	rayParams.FilterDescendantsInstances = { q, Workspace:FindFirstChild("Ilhas") or q, Workspace:FindFirstChild("Plantio") or q, Workspace.Terrain }
	local hit = Workspace:Raycast(Vector3.new(pos.X, pos.Y + (if pos.Magnitude > 200 then 6 else 40), pos.Z), Vector3.new(0, -260, 0), rayParams)
	return if hit then hit.Position else nil
end

-- Em qual ninho está este ponto (0 = nenhum)
function World.nestAt(pos: Vector3): number
	for i, n in World.nests do
		local local_ = n.frame:PointToObjectSpace(pos)
		if Vector2.new(local_.X, local_.Z).Magnitude < 21 and local_.Y > -2 and local_.Y < 14 then
			return i
		end
	end
	return 0
end

return World

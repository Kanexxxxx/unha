--!strict
-- Põe uma aura pintada (shared/Auras) dentro da interface e a mantém andando, quadro a quadro.
-- Um laço só cuida de todas; quem some da tela sai da lista sozinho.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Auras = require(ReplicatedStorage.Shared.Auras)
local Ui = require(script.Parent.Ui)

local Pintura = {}
type Quadro = { img: ImageLabel, def: Auras.Folhas, phase: number }
local vivos: { Quadro } = {}
local rodando = false

local function rodar()
	rodando = true
	task.spawn(function()
		while #vivos > 0 do
			local t = os.clock()
			for i = #vivos, 1, -1 do
				local q = vivos[i]
				if not q.img:IsDescendantOf(game) then
					table.remove(vivos, i)
				else
					q.img.ImageRectOffset = Auras.quadro(q.def, t + q.phase)
				end
			end
			task.wait(1 / 16)
		end
		rodando = false
	end)
end

-- `frente` escolhe a folha que passa na frente do corpo
function Pintura.nova(parent: Instance, aura: string, frente: boolean, props: { [string]: any }): ImageLabel?
	local def = Auras.get(aura)
	if not def then
		return nil
	end
	local img: ImageLabel = Ui.new("ImageLabel", { BackgroundTransparency = 1, Image = if frente then def.f else def.t, ImageRectSize = Vector2.new(Auras.LADO, Auras.LADO) })
	for k, v in props do
		(img :: any)[k] = v
	end
	img.Parent = parent
	return img
end

function Pintura.animar(img: ImageLabel, aura: string, phase: number?)
	local def = Auras.get(aura)
	if def then
		table.insert(vivos, { img = img, def = def, phase = phase or 0 })
		if not rodando then
			rodar()
		end
	end
end

-- atalho para vitrines: as duas folhas em volta do que estiver entre os dois ZIndex
function Pintura.vestir(parent: Instance, aura: string, pos: UDim2, size: UDim2, zAtras: number, zFrente: number): { ImageLabel }
	local out: { ImageLabel } = {}
	for i, z in { zAtras, zFrente } do
		local img = Pintura.nova(parent, aura, i == 2, { AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = size, ZIndex = z, SizeConstraint = Enum.SizeConstraint.RelativeYY })
		if img then
			Pintura.animar(img, aura)
			table.insert(out, img)
		end
	end
	return out
end

return Pintura

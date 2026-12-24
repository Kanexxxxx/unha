--!strict
-- Peças esculpidas (malhas) apoiadas pela base, e o corpo invisível que faz ninguém atravessar.

local Kit = require(script.Parent.Kit)
local TrecoModels = require(script.Parent.TrecoModels)

local Peca = {}

function Peca.tem(key: string): boolean
	local mp = TrecoModels.meshClone("ilha_" .. key)
	if mp then
		mp:Destroy()
	end
	return mp ~= nil
end

-- Peça com a base em `cf`, `k` vezes o tamanho esculpido. Se a malha não carregou, uma peça invisível
-- segura o lugar (o jogo continua funcionando, só sem o enfeite).
function Peca.poe(parent: Instance, key: string, cf: CFrame, k: number, name: string?): BasePart
	local mp, at = TrecoModels.meshClone("ilha_" .. key)
	if not mp or not at then
		return Kit.part(parent, Vector3.new(2, 2, 2), cf * CFrame.new(0, 1, 0), Kit.P.White, Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Name = name or key })
	end
	mp.Size *= k
	mp.CFrame = cf * CFrame.new(at.Position * k) * at.Rotation
	mp.Name = name or key
	mp.Parent = parent
	return mp
end

-- caixa invisível que segura quem encosta
function Peca.corpo(parent: Instance, size: Vector3, cf: CFrame): BasePart
	return Kit.part(parent, size, cf, Kit.P.White, Enum.Material.SmoothPlastic, { Transparency = 1, CanQuery = false, CanTouch = false, CastShadow = false, Name = "Corpo" })
end

-- poste invisível no meio de uma peça alta e fina que não segura ninguém (lampião, espantalho)
function Peca.poste(parent: Instance, base: CFrame, raio: number, alto: number)
	local p = Kit.cyl(parent, alto, raio * 2, base * CFrame.new(0, alto / 2, 0) * CFrame.Angles(0, 0, math.rad(90)), Kit.P.White, Enum.Material.SmoothPlastic, { Transparency = 1, CastShadow = false, Name = "Poste" })
	p.CanTouch = false
end

-- folha pintada deitada no chão
function Peca.chao(parent: Instance, textura: string, cf: CFrame, lado: number): BasePart
	local folha = Kit.part(parent, Vector3.new(lado, 0.05, lado), cf, Kit.P.White, Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Name = "ChaoPintado" })
	local d = Instance.new("Decal")
	d.Face = Enum.NormalId.Top
	d.Texture = textura
	d.Parent = folha
	return folha
end

return Peca

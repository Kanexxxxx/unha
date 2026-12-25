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

-- o que fica no chão atrás de cada casa e segura quem encosta: { meia largura, altura, meia fundura, x, z } na medida da escultura
local FUNDOS: { [string]: { { number } } } = {
	casachica = { { 1, 2.3, 0.35, 3, 3.15 }, { 0.65, 1.8, 0.45, -3.55, 3.15 } },
	barbearia = { { 1.3, 3, 0.4, 1.85, 3.1 } },
	casamelancia = { { 1.6, 1.1, 0.5, 0, 2.75 }, { 0.3, 0.7, 0.3, -0.7, 3.9 }, { 0.3, 0.7, 0.3, 0.7, 3.9 }, { 0.5, 1.4, 0.4, -2.7, 3.2 }, { 0.5, 1.8, 0.1, 2.75, 3.15 } },
	casabarco = { { 0.7, 3, 0.3, -3.45, 2.9 } },
	casaqueijo = { { 1.3, 0.95, 0.4, -0.2, 3.85 }, { 0.5, 0.5, 0.55, -0.2, 4.6 }, { 1.1, 0.7, 0.6, -2.35, 4.5 } },
	casapicole = { { 0.85, 1.1, 0.5, -1.9, 2.85 }, { 0.42, 1.4, 0.4, 2, 2.65 } },
	casacordel = { { 0.85, 1.7, 0.5, 2.4, 3.2 } },
	casaespiga = { { 0.8, 1.3, 0.8, 0, 4.86 }, { 0.36, 1.2, 0.36, 1.28, 5.62 }, { 0.4, 2.2, 0.5, 0.05, 3.7 } },
}

-- uma casa inteira: a frente e as costas (peça "<casa>d"), no mesmo lugar e do mesmo tamanho.
-- A peça da casa leva o nome dela, que é por onde o soco descobre quem mora ali (shared/Mexe).
function Peca.casa(parent: Instance, key: string, cf: CFrame, k: number): BasePart
	local casa = Peca.poe(parent, key, cf, k)
	casa.CanQuery = true
	if Peca.tem(key .. "d") then
		Peca.poe(parent, key .. "d", cf, k, "Costas").CanQuery = true
		for _, b in FUNDOS[key] or {} do
			Peca.corpo(parent, Vector3.new(b[1] * 2, b[2], b[3] * 2) * k, cf * CFrame.new(b[4] * k, b[2] * k / 2, b[5] * k))
		end
	end
	return casa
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

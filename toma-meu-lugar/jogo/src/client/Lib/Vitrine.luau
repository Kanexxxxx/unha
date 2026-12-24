--!strict
-- O bicho VIVO dentro da tela: respira, pisca, balança rabo e asa, tem as manias dele, e a aura (broto na pele + véu
-- em volta do corpo) sobe junto. É o mesmo corpo que anda no mapa (Controllers/Vida), só que sem sair do lugar.
-- Um laço só cuida de todas: as que aparecem na tela se revezam, para o celular não desenhar seis de uma vez.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.Config)
local Poderes = require(ReplicatedStorage.Shared.Poderes)
local Trecos = require(ReplicatedStorage.Shared.Trecos)
local Vida = require(script.Parent.Parent.Controllers.Vida)
local Broto = require(script.Parent.Broto)
local Ui = require(script.Parent.Ui)
local Veu = require(script.Parent.Veu)

local Vitrine = {}

export type Opcoes = {
	props: { [string]: any }?,
	folga: number?, -- 1 = enquadra o corpo justo; a aura pede mais
	aura: string?, -- outra aura no lugar da de nascença ("" = nenhuma)
	cor: Color3?,
	rank: number?, -- força da aura; sem isso vale a raridade
	gira: number?, -- quanto a câmera passeia para os lados (radianos)
	preparo: ((Model) -> ())?, -- põe acessório antes de medir
	pessoa: Model?, -- em vez de bicho, uma pessoa (a aura que o jogador veste)
}
export type Jogo = {
	vp: ViewportFrame,
	cam: Camera,
	being: Vida.Being?,
	broto: Broto.Jogo?,
	veu: Veu.Jogo?,
	chao: CFrame,
	centro: Vector3,
	dist: number,
	gira: number,
	altura: number,
	manias: boolean,
	antes: number,
}

local function vestir(j: Jogo, id: string, m: Model, aura: string, rank: number, cor: Color3?)
	if j.broto then
		Broto.fim(j.broto)
		j.broto = nil
	end
	if j.veu then
		Veu.fim(j.veu)
		j.veu = nil
	end
	if aura == "" or rank < 2 then
		return
	end
	if id == "" then
		local poros, esc = Broto.daPessoa(m)
		j.broto = Broto.novo(j.vp, aura, math.min(rank, 4), poros, esc, -1)
		j.veu = Veu.novo(j.vp, aura, math.min(rank, 4), 1.15 * esc / 0.62, 0.95 * esc / 0.62, j.altura, cor)
	else
		local poros, esc = Broto.doBicho(m, id)
		j.broto = Broto.novo(j.vp, aura, rank, poros, esc)
		local rx, rz, h = Vida.medida(m)
		j.veu = Veu.novo(j.vp, aura, rank, rx, rz, h, cor)
	end
end
Vitrine.vestir = vestir

function Vitrine.nova(parent: Instance, id: string, op: Opcoes?): Jogo?
	local o: Opcoes = op or {}
	local src: Model? = o.pessoa
	if not src then
		local f = ReplicatedStorage:FindFirstChild("Moldes")
		local achado = f and f:FindFirstChild(id)
		src = if achado and achado:IsA("Model") then achado else nil
	end
	if not src then
		return nil
	end
	local vp = Ui.viewport(parent, nil, o.props)
	local m = src:Clone()
	m:SetAttribute("Id", id)
	m:PivotTo(CFrame.new(0, 0, 0) * (if id == "" then CFrame.identity else CFrame.identity))
	if o.preparo then
		o.preparo(m)
	end
	m.Parent = vp
	local caixa, tam = m:GetBoundingBox()
	local pe = caixa.Position - Vector3.new(0, tam.Y / 2, 0)
	local j: Jogo = {
		vp = vp, cam = vp.CurrentCamera :: Camera, being = nil, broto = nil, veu = nil,
		chao = CFrame.new(pe), centro = caixa.Position, dist = tam.Magnitude / 2 / math.tan(math.rad(15)) * 1.05 * (o.folga or 1.3),
		gira = o.gira or 0.55, altura = tam.Y, manias = true, antes = 0,
	}
	local def = Trecos.get(id)
	local traje = Poderes.get(id)
	if id ~= "" then
		j.being = Vida.vitrine(m, id)
	end
	local rank = o.rank or (if def then Config.RarityOrder[def.rarity] or 1 else 4)
	vestir(j, id, m, o.aura or (if traje then traje.aura else ""), rank, o.cor or (if traje then traje.cor else nil))
	Vitrine.passo(j, 0.7, 1)
	return j
end

-- desenha o instante `t`. `forca` 0 = sem aura; 1 = normal; mais que 1 = transbordando
function Vitrine.passo(j: Jogo, t: number, forca: number)
	local dt = math.clamp(t - j.antes, 0, 0.1)
	j.antes = t
	if j.being then
		Vida.posa(j.being, t, dt, j.manias)
	end
	if j.broto then
		Broto.mover(j.broto, t, Vector3.zero, math.min(forca, 1.25), 1)
	end
	if j.veu then
		Veu.mover(j.veu, t, j.chao, Vector3.zero, forca, 1)
	end
	local a = 0.32 + math.sin(t * 0.55) * j.gira
	local dir = Vector3.new(math.sin(a), 0.3 + 0.05 * math.sin(t * 0.8), -math.cos(a)).Unit
	j.cam.CFrame = CFrame.lookAt(j.centro + dir * j.dist, j.centro)
end

function Vitrine.fim(j: Jogo)
	if j.broto then
		Broto.fim(j.broto)
	end
	if j.veu then
		Veu.fim(j.veu)
	end
	if j.being then
		Vida.solta(j.being)
	end
	j.vp:Destroy()
end

------------------------------------------------------------------ as que andam sozinhas
local vivas: { Jogo } = {}
local rodando = false
local POR_QUADRO = 2 -- quantas vitrines se mexem em cada quadro

local function naTela(g: GuiObject): boolean
	local at: Instance? = g
	while at and at:IsA("GuiObject") do
		if not at.Visible then
			return false
		end
		if at:IsA("ScrollingFrame") then
			local y, h = g.AbsolutePosition.Y, g.AbsoluteSize.Y
			if y + h < at.AbsolutePosition.Y or y > at.AbsolutePosition.Y + at.AbsoluteSize.Y then
				return false
			end
		end
		at = at.Parent
	end
	return not (at and at:IsA("ScreenGui") and not at.Enabled)
end
Vitrine._naTela = naTela

local function rodar()
	rodando = true
	task.spawn(function()
		local vez = 0
		while #vivas > 0 do
			Ui.renderStep():Wait()
			for i = #vivas, 1, -1 do
				if not vivas[i].vp:IsDescendantOf(game) then
					local j = table.remove(vivas, i) :: Jogo
					Vitrine.fim(j)
				end
			end
			local t, feitas, olhadas = os.clock(), 0, 0
			while feitas < POR_QUADRO and olhadas < #vivas do
				vez = vez % #vivas + 1
				olhadas += 1
				local j = vivas[vez]
				if naTela(j.vp) then
					Vitrine.passo(j, t, 1)
					feitas += 1
				end
			end
		end
		rodando = false
	end)
end

-- igual a `nova`, mas se mexe sozinha até a vitrine sair da tela
function Vitrine.viva(parent: Instance, id: string, op: Opcoes?): Jogo?
	local j = Vitrine.nova(parent, id, op)
	if j then
		table.insert(vivas, j)
		if not rodando then
			rodar()
		end
	end
	return j
end

return Vitrine

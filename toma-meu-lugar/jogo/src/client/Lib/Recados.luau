--!strict
-- Todo aviso do jogo passa por aqui, um de cada vez, no mesmo lugar do alto da tela.
--   faixa   notícia grande (título + uma linha). Tem prioridade: renascimento > perigo > prêmio > resto
--   recado  uma frase curta ("Faltam 30 moedas."). Espera a faixa sair
-- Avisos iguais viram um só, com a conta (×3). Enquanto há cena na tela (Palco) todo mundo espera, e o que
-- envelheceu na fila é jogado fora: ninguém precisa saber de um perigo que já passou.
-- A letra é sempre branca com contorno, em no máximo duas linhas; a cor do assunto fica na placa.

local Config = require(game:GetService("ReplicatedStorage").Shared.Config)
local Palco = require(script.Parent.Palco)
local Ui = require(script.Parent.Ui)

local C = Config.Colors
local BRANCO = Color3.new(1, 1, 1)

local Recados = {}

type Aviso = { tipo: string, texto: string, sub: string?, cor: Color3, segs: number, peso: number, vale: number, nasceu: number, n: number }
type Vivo = { a: Aviso, holder: Frame, titulo: TextLabel, fim: number }

Recados.VALE = { faixa = 14, recado = 9 } -- segundos que um aviso aguenta na fila

local host: Frame? = nil
local fila: { Aviso } = {}
local vivo: Vivo? = nil
local rodando = false
local reservas: { [string]: number } = {}

-- quem ocupa o alto da tela avisa até onde vai; os recados começam logo abaixo
local function topo(): number
	local y = 50
	for _, v in reservas do
		y = math.max(y, v)
	end
	return y
end
function Recados.reserva(dono: string, ate: number?)
	if reservas[dono] == ate then
		return
	end
	reservas[dono] = ate :: any
	if vivo then
		Ui.tween(vivo.holder, Ui.SMOOTH, { Position = UDim2.new(0.5, 0, 0, topo()) })
	end
end

function Recados.monta(root: Frame)
	host = root
end

-- placa escura do bastante para a letra branca: a cor do assunto continua sendo a cor do assunto
function Recados.fundo(c: Color3): Color3
	local k = 0
	local out = c
	while Ui.luminance(out) > 0.2 and k < 30 do
		out = out:Lerp(Color3.fromRGB(30, 18, 34), 0.12)
		k += 1
	end
	return out
end

local function texto(a: Aviso): string
	return if a.n > 1 then `{a.texto} ×{a.n}` else a.texto
end

local function desenha(a: Aviso): Vivo
	local grande = a.tipo == "faixa"
	local letras = utf8.len(texto(a)) or #a.texto
	local sub = if a.sub then utf8.len(a.sub) or #a.sub else 0
	-- a placa cresce com o que está escrito: título e linha de baixo nunca disputam o mesmo espaço
	local larg = if grande then math.clamp(44 + math.max(letras * 13.5, sub * 8), 210, 400) else math.clamp(40 + letras * 7.6, 130, 340)
	local duas = not grande and letras > 40
	local alt = if grande then (if a.sub then 52 else 36) elseif duas then 44 else 28
	local holder: Frame = Ui.new("Frame", { Name = "Aviso", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, topo()), Size = UDim2.fromOffset(larg, alt), BackgroundTransparency = 1, ZIndex = 40, Parent = host })
	local placa = Ui.sticker(holder, { size = UDim2.fromScale(1, 1), color = Recados.fundo(a.cor), radius = 9, shadow = 4, zindex = 40 })
	-- a ponta colorida de um retalho, para reconhecer o assunto de longe
	local ponta: Frame = Ui.new("Frame", { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(0, 5, 1, -12), BackgroundColor3 = a.cor, BorderSizePixel = 0, ZIndex = 43, Parent = placa })
	Ui.corner(ponta, 3)
	local titulo = Ui.label(placa, {
		Position = UDim2.fromOffset(18, if grande then 4 else 2),
		Size = UDim2.new(1, -30, 0, if grande then 27 else alt - 4),
		Text = texto(a),
		Font = if grande then Ui.Comic else Ui.Display,
		TextSize = if grande then 23 else 16,
		TextColor3 = BRANCO,
		ZIndex = 44,
	})
	Ui.fit(titulo, if grande then 23 else 16, 13)
	Ui.textStroke(titulo, C.Ink, 2)
	if grande and a.sub then
		local s = Ui.label(placa, { Position = UDim2.fromOffset(18, 30), Size = UDim2.new(1, -30, 0, 18), Text = a.sub, Font = Ui.Display, TextSize = 14, TextColor3 = BRANCO, ZIndex = 44 })
		Ui.fit(s, 14, 11)
		Ui.textStroke(s, C.Ink, 1.6)
	end
	return { a = a, holder = holder, titulo = titulo, fim = os.clock() + a.segs }
end

local function proximo(): Aviso?
	local agora = os.clock()
	for i = #fila, 1, -1 do
		if agora - fila[i].nasceu > fila[i].vale then
			table.remove(fila, i)
		end
	end
	local melhor = 0
	for i, a in fila do
		if melhor == 0 or a.peso > fila[melhor].peso then
			melhor = i
		end
	end
	return if melhor > 0 then table.remove(fila, melhor) else nil
end

local function roda()
	if rodando then
		return
	end
	rodando = true
	task.spawn(function()
		while true do
			while Palco.ocupado() do
				local espera = #fila
				task.wait(0.1)
				-- a cena não come o tempo de espera de ninguém importante
				if espera > 0 then
					for _, a in fila do
						if a.tipo == "faixa" then
							a.nasceu += 0.1
						end
					end
				end
			end
			local a = proximo()
			if not a or not host then
				break
			end
			local v = desenha(a)
			vivo = v
			local s = Ui.scaleOf(v.holder)
			s.Scale = 0.5
			Ui.tween(s, Ui.BOUNCY, { Scale = 1 })
			while os.clock() < v.fim and v.holder.Parent do
				if Palco.ocupado() then
					break
				end
				-- alguém mais urgente chegou: este já foi lido o mínimo, dá a vez
				local lido = os.clock() - (v.fim - a.segs)
				if lido > 1.2 then
					local urgente = false
					for _, f in fila do
						if f.peso > a.peso then
							urgente = true
						end
					end
					if urgente or (#fila >= 3 and lido > 1.8) then
						break
					end
				end
				task.wait(0.05)
			end
			vivo = nil
			local t = Ui.tween(s, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0 })
			t.Completed:Wait()
			v.holder:Destroy()
		end
		rodando = false
	end)
end

local function entra(a: Aviso)
	-- igual ao que está na tela: soma ali mesmo e segura mais um pouco
	local v = vivo
	if v and v.a.texto == a.texto and v.a.tipo == a.tipo then
		v.a.n += 1
		v.titulo.Text = texto(v.a)
		v.fim = math.max(v.fim, os.clock() + 1.4)
		Ui.pop(v.holder, 1.08)
		return
	end
	for _, f in fila do
		if f.texto == a.texto and f.tipo == a.tipo then
			f.n += 1
			f.nasceu = os.clock()
			return
		end
	end
	table.insert(fila, a)
	if #fila > 5 then -- cai o menos importante, e entre iguais o mais velho
		local pior = 1
		for i, f in fila do
			if f.peso < fila[pior].peso then
				pior = i
			end
		end
		table.remove(fila, pior)
	end
	roda()
end

-- peso: 1 comum · 2 prêmio ou aviso do jogo · 3 perigo · 5 renascimento
function Recados.faixa(titulo: string, sub: string?, cor: Color3, segs: number?, peso: number?)
	entra({ tipo = "faixa", texto = titulo, sub = sub, cor = cor, segs = segs or 2.4, peso = peso or 2, vale = Recados.VALE.faixa, nasceu = os.clock(), n = 1 })
end
function Recados.recado(frase: string, cor: Color3?)
	entra({ tipo = "recado", texto = frase, cor = cor or C.Egg, segs = math.clamp(1.4 + #frase * 0.035, 2, 4), peso = 1, vale = Recados.VALE.recado, nasceu = os.clock(), n = 1 })
end

-- testes
function Recados._fila(): { Aviso }
	return fila
end
function Recados._vivo(): Aviso?
	return if vivo then vivo.a else nil
end

return Recados

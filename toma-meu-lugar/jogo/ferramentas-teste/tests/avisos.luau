-- C07 C08 C10 C14 C21 C22 C47: regras da dica, da seta, da fila de avisos e da fala
require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local Cor = require(game.ReplicatedStorage.Shared.Config).Colors
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 369) sg.Parent = workspace
Ui.setTestHost(sg)
local Hud = require(C.Controllers.Hud) Hud.init()
local Recados, Balao, Palco = require(C.Lib.Recados), require(C.Lib.Balao), require(C.Lib.Palco)
local Tut = require(C.Controllers.Tutorial)
local Fx = require(C.Controllers.Fx)
local ok, ruim = 0, 0
local function ve(c, m) if c then ok += 1 else ruim += 1 print("FALHOU " .. m) end end
-- dica
local function s(mao, ninho, nasceu, socou) return { mao = mao, ninho = ninho, falta = 9, nasceu = nasceu, socou = socou } end
ve(Tut.passo(s(false, 0, false, false)) == 1, "sem nada = pegar")
ve(Tut.passo(s(true, 0, false, false)) == 2, "ovo na mao = levar")
ve(Tut.passo(s(false, 0, false, false)) == 1, "soltou o ovo = volta a pegar, nao manda levar")
ve(Tut.passo(s(false, 1, false, false)) == 3, "ovo no ninho (pe, pombo, roleta, carroca) = chocando")
ve(Tut.passo(s(true, 1, false, false)) == 3, "ja tem ovo no ninho e outro na mao")
ve(Tut.passo(s(false, 0, true, false)) == 4, "nasceu = socar")
ve(Tut.passo(s(true, 0, true, true)) == 5, "socou = acabou")
-- seta: volta completa, inteira na tela, longe dos botoes e do lado certo
for _, tela in { { 844, 369 }, { 667, 354 }, { 932, 409 }, { 1024, 748 } } do
	local w, h = tela[1], tela[2]
	local ocup = { { 0, 0, 340, 84 }, { w - 330, 0, 330, 58 }, { w - 122, 0, 122, 158 }, { w - 208, h - 206, 208, 206 }, { w / 2 - 220, h - 66, 390, 66 } }
	for g = 0, 355, 5 do
		local d = Vector2.new(math.cos(math.rad(g)), math.sin(math.rad(g)))
		local p = Hud.setaNaBorda(w, h, d, ocup)
		local mx, my = Hud.SETA.X / 2, Hud.SETA.Y / 2
		ve(p.X >= mx and p.Y >= my and p.X <= w - mx and p.Y <= h - my, `seta cortada {w}x{h} {g}`)
		local r = p - Vector2.new(w / 2, h / 2)
		ve(r.Magnitude < 1 or r.Unit:Dot(d) > 0.99, `seta fora da direcao {w} {g}`)
		for _, o in ocup do
			ve(not (p.X + mx > o[1] and p.X - mx < o[1] + o[3] and p.Y + my > o[2] and p.Y - my < o[2] + o[4]), `seta em cima de botao {w}x{h} {g}`)
		end
	end
end
-- avisos: um por vez, renascimento primeiro, iguais somados
local function vivos() local n = 0 for _, d in sg:GetDescendants() do if d.Name == "Aviso" then n += 1 end end return n end
Fx.banner("ENTRE NA BACIA!", "x", Cor.Tomato, 3)
Fx.banner("NINHO REFORMADO!", "x", Cor.Turquoise, 3)
Fx.banner("RENASCEU!", "x", Cor.Pink, 3)
for _ = 1, 10 do Hud.toast("Pombo-correio é seu!", Cor.Grass) end
local maior, ordem = 0, {}
local soma = 0
local t0 = os.clock()
while os.clock() - t0 < 14 do
	maior = math.max(maior, vivos())
	local v = Recados._vivo()
	if v and ordem[#ordem] ~= v.texto then table.insert(ordem, v.texto) print("t", math.floor((os.clock()-t0)*100)/100, v.texto, #Recados._fila()) end
	if v and v.texto == "Pombo-correio é seu!" then soma = v.n end
	task.wait(0.05)
	if not Recados._vivo() and #Recados._fila() == 0 and os.clock() - t0 > 2 then break end
end
print("ordem", table.concat(ordem, " > "), "pombos", soma)
ve(soma == 10, "dez compras iguais deviam virar uma so com x10: " .. soma)
ve(maior == 1, "mais de um aviso ao mesmo tempo: " .. maior)
ve(ordem[2] == "RENASCEU!", "renascimento nao passou na frente")
-- cena na tela: ninguem fala; depois fala
Palco.entra("t", {})
Fx.banner("CAMINHO ABERTO!", "x", Cor.Turquoise, 1)
task.wait(0.8)
ve(vivos() == 0, "aviso apareceu no meio da cena")
Palco.sai("t")
task.wait(0.4)
ve(vivos() == 1, "aviso sumiu depois da cena")
for c, v in Cor do if typeof(v) == "Color3" then ve(Recados.contraste(Recados.fundo(v)) >= 4.5, "fundo claro demais: " .. c) end end
-- conversa: 1o toque completa, 2o anda; tocar em conversar de novo nao recomeca
local p = Instance.new("Part") p.Anchored = true p.Parent = workspace
Balao.fala(p, "Primeira frase bem comprida para dar tempo de tocar no meio dela. Segunda parte que tem que vir em outra pagina, sem perder nada do que foi dito aqui.", { nome = "Teste" })
local txt
for _, d in sg:GetDescendants() do if d.Name == "Conversa" then for _, l in d:GetDescendants() do if l:IsA("TextLabel") and #l.Text > 25 then txt = l end end end end
local pag1 = txt.Text
task.wait(0.3)
ve(txt.MaxVisibleGraphemes < utf8.len(txt.Text), "ja estava completa")
Balao.fala(p, "outra frase", { nome = "Teste" })
ve(txt.Parent ~= nil and txt.Text == pag1, "conversar de novo recomecou a fala")
ve(Balao.toca() == false and txt.MaxVisibleGraphemes >= utf8.len(txt.Text), "1o toque completa")
ve(Balao.toca() == true and txt.Text ~= pag1, "2o toque passa adiante")
Balao.toca() Balao.toca()
task.wait(0.3)
ve(Balao.aberto(), "a frase que esperava a vez nao veio")
Balao.cala(p)
ve(not Balao.aberto(), "nao fechou")
local junto = table.concat(Balao.paginas("um dois tres quatro cinco seis sete oito nove dez", 14), " ")
ve(junto == "um dois tres quatro cinco seis sete oito nove dez", "pagina perdeu palavra")
print("PASSOU " .. ok .. " FALHOU " .. ruim)
return ""

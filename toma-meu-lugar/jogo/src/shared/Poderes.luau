--!strict
-- O que cada raridade ganha, para a classificação valer alguma coisa:
--   comum     andar e mania próprios
--   raro      + rastro ao andar
--   épico     + rastro e aura
--   lendário  + aura forte e um poder que ajuda o ninho
--   mítico    + desenho aceso no chão e um poder raro
-- `forma` é o desenho da partícula (client/Controllers/Aura).

export type Poder = { kind: string, value: number, text: string } -- choca | renda | cadeado | forca
export type Traje = { forma: string, cor: Color3, cor2: Color3, poder: Poder? }

local rgb = Color3.fromRGB

local T: { [string]: Traje } = {
	-- raros
	ventilador = { forma = "vento", cor = rgb(190, 230, 240), cor2 = rgb(255, 255, 255) },
	panela = { forma = "bolha", cor = rgb(255, 255, 255), cor2 = rgb(255, 170, 120) },
	orelhao = { forma = "nota", cor = rgb(255, 150, 60), cor2 = rgb(60, 130, 220) },
	galinha = { forma = "pena", cor = rgb(255, 255, 255), cor2 = rgb(230, 70, 60) },
	picole = { forma = "floco", cor = rgb(190, 235, 255), cor2 = rgb(255, 255, 255) },
	melancia = { forma = "semente", cor = rgb(40, 26, 22), cor2 = rgb(255, 90, 100) },
	-- épicos
	calhambeque = { forma = "fumaca", cor = rgb(160, 160, 170), cor2 = rgb(255, 210, 90) },
	capivara = { forma = "folha", cor = rgb(110, 190, 90), cor2 = rgb(255, 160, 50) },
	tucano = { forma = "pena", cor = rgb(255, 150, 30), cor2 = rgb(40, 40, 60) },
	pastel = { forma = "vento", cor = rgb(255, 220, 140), cor2 = rgb(255, 255, 255) },
	piranha = { forma = "gota", cor = rgb(90, 180, 255), cor2 = rgb(255, 80, 60) },
	mandacaru = { forma = "coracao", cor = rgb(255, 110, 170), cor2 = rgb(110, 210, 110) },
	vagalume = { forma = "estrela", cor = rgb(255, 226, 110), cor2 = rgb(190, 255, 120) },
	galocha = { forma = "gota", cor = rgb(120, 200, 255), cor2 = rgb(255, 220, 60) },
	morcego = { forma = "coracao", cor = rgb(214, 51, 63), cor2 = rgb(120, 80, 140) },
	frevo = { forma = "estrela", cor = rgb(255, 210, 50), cor2 = rgb(40, 130, 220) },
	gatochoque = { forma = "raio", cor = rgb(255, 232, 90), cor2 = rgb(90, 200, 255) },
	-- lendários
	lua = { forma = "estrela", cor = rgb(255, 244, 200), cor2 = rgb(170, 190, 255), poder = { kind = "choca", value = 0.25, text = "Luz da lua: ovos chocam 25% mais rápido" } },
	nuvem = { forma = "gota", cor = rgb(120, 190, 255), cor2 = rgb(235, 245, 255), poder = { kind = "renda", value = 0.15, text = "Chove na horta: o ninho rende 15% a mais" } },
	saci = { forma = "vento", cor = rgb(255, 255, 255), cor2 = rgb(236, 56, 56), poder = { kind = "choca", value = 0.2, text = "O redemoinho aquece: ovos chocam 20% mais rápido" } },
	boto = { forma = "bolha", cor = rgb(250, 150, 190), cor2 = rgb(120, 220, 255), poder = { kind = "renda", value = 0.1, text = "Charme: o ninho rende 10% a mais" } },
	caixadagua = { forma = "gota", cor = rgb(80, 160, 255), cor2 = rgb(180, 230, 255), poder = { kind = "cadeado", value = 15, text = "Vigia lá de cima: cadeado dura +15 s" } },
	potefeijao = { forma = "semente", cor = rgb(90, 36, 22), cor2 = rgb(232, 54, 74), poder = { kind = "cadeado", value = 15, text = "Engana ladrão: cadeado dura +15 s" } },
	sanfona = { forma = "nota", cor = rgb(255, 210, 80), cor2 = rgb(216, 38, 60), poder = { kind = "renda", value = 0.12, text = "Forró no ninho: rende 12% a mais" } },
	feijoada = { forma = "chama", cor = rgb(255, 130, 40), cor2 = rgb(255, 220, 110), poder = { kind = "choca", value = 0.3, text = "Fogo baixo: ovos chocam 30% mais rápido" } },
	-- míticos
	galotempo = { forma = "raio", cor = rgb(255, 226, 70), cor2 = rgb(130, 215, 255), poder = { kind = "forca", value = 9, text = "Canto elétrico: +9 de Força por segundo" } },
	curupira = { forma = "folha", cor = rgb(80, 220, 110), cor2 = rgb(255, 110, 40), poder = { kind = "cadeado", value = 40, text = "Pegada ao contrário: cadeado dura +40 s" } },
	mula = { forma = "chama", cor = rgb(255, 120, 40), cor2 = rgb(255, 230, 120), poder = { kind = "forca", value = 6, text = "Coice: +6 de Força por segundo" } },
	boitata = { forma = "brasa", cor = rgb(255, 160, 40), cor2 = rgb(60, 200, 255), poder = { kind = "renda", value = 0.3, text = "Ilumina o ninho: rende 30% a mais" } },
}

local Poderes = {}
Poderes.list = T
function Poderes.get(id: string): Traje?
	return T[id]
end
-- soma dos poderes de um conjunto de Trecos
function Poderes.sum(ids: { string }): { [string]: number }
	local out = { choca = 0, renda = 0, cadeado = 0, forca = 0 }
	for _, id in ids do
		local t = T[id]
		if t and t.poder then
			out[t.poder.kind] = (out[t.poder.kind] or 0) + t.poder.value
		end
	end
	out.choca = math.min(out.choca, 0.6) -- teto: chocar na hora tiraria a graça
	out.renda = math.min(out.renda, 1.5)
	out.cadeado = math.min(out.cadeado, 90)
	return out
end
return Poderes

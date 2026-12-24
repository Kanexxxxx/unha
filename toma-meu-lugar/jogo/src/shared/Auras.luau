--!strict
-- Auras pintadas quadro a quadro (ferramentas-teste/esculpir/aura.py). Cada tipo tem duas folhas de 16 quadros
-- em laço: `t` fica atrás de quem veste e `f` passa na frente, então a aura abraça o corpo de verdade.

export type Folhas = { t: string, f: string, fps: number }
local T: { [string]: Folhas } = {
	agua = { t = "rbxassetid://78672046139745", f = "rbxassetid://133535899487794", fps = 14 },
	encanto = { t = "rbxassetid://106214695678283", f = "rbxassetid://109458459380724", fps = 12 },
	fatuo = { t = "rbxassetid://73783955018628", f = "rbxassetid://83130956097142", fps = 14 },
	fogo = { t = "rbxassetid://106947897162809", f = "rbxassetid://108016150452512", fps = 14 },
	gelo = { t = "rbxassetid://88979806732594", f = "rbxassetid://87380241628890", fps = 10 },
	ipe = { t = "rbxassetid://100416234264773", f = "rbxassetid://84174373748115", fps = 10 },
	luz = { t = "rbxassetid://83809185055585", f = "rbxassetid://114617381900401", fps = 12 },
	maldito = { t = "rbxassetid://122089097096329", f = "rbxassetid://137524345532527", fps = 14 },
	mata = { t = "rbxassetid://73341784796625", f = "rbxassetid://90583851936393", fps = 11 },
	noite = { t = "rbxassetid://137463512562120", f = "rbxassetid://112859509585245", fps = 12 },
	pauta = { t = "rbxassetid://126389662567480", f = "rbxassetid://74053405452561", fps = 11 },
	peconha = { t = "rbxassetid://104234291629604", f = "rbxassetid://126483414075403", fps = 14 },
	raio = { t = "rbxassetid://110243987385336", f = "rbxassetid://71949690129658", fps = 15 },
	sabao = { t = "rbxassetid://125272230940158", f = "rbxassetid://113988402661567", fps = 11 },
	sangue = { t = "rbxassetid://94579251217391", f = "rbxassetid://81832472249796", fps = 14 },
	sombra = { t = "rbxassetid://130629974178969", f = "rbxassetid://122903174682346", fps = 10 },
	vento = { t = "rbxassetid://105912106232616", f = "rbxassetid://75390754834679", fps = 14 },
}
local Auras = {}
Auras.list = T
Auras.RENDA = "rbxassetid://89823490067006" -- toalhinha de crochê acesa no chão dos míticos
Auras.LADO = 256 -- lado de cada quadro na folha
function Auras.get(id: string?): Folhas?
	return if id then T[id] else nil
end
-- que pedaço da folha mostrar no instante t
function Auras.quadro(a: Folhas, t: number): Vector2
	local i = math.floor(t * a.fps) % 16
	return Vector2.new(i % 4 * 256, i // 4 * 256)
end
return Auras

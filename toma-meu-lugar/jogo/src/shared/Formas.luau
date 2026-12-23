--!strict
-- Desenhos próprios usados nas auras, rastros e efeitos (feitos por ferramentas-teste/esculpir/formas.py).

local T: { [string]: string } = {
	bolha = "rbxassetid://81129176253337",
	brasa = "rbxassetid://92014552362530",
	chama = "rbxassetid://76461455637278",
	coracao = "rbxassetid://108697535030746",
	estrela = "rbxassetid://121568222985257",
	floco = "rbxassetid://137752915359764",
	folha = "rbxassetid://131608012850257",
	fumaca = "rbxassetid://78800228878251",
	gota = "rbxassetid://122272561257864",
	nota = "rbxassetid://116762779882466",
	pena = "rbxassetid://124740055739980",
	semente = "rbxassetid://73997798047070",
	vento = "rbxassetid://122138351262911",
}
local Formas = {}
Formas.list = T
function Formas.get(id: string): string
	return T[id] or T.brasa
end
return Formas

--!strict
-- GERADO por ferramentas-teste/esculpir/gen_juntas.py. Os pedaços que mexem em cada bicho (tamanho 1, cara para -Z).
-- hub = onde dobra; j = o jeito (client/Lib/Jeitos); pai = número da peça que o carrega (0 = corpo).
-- olho = em que peça está cada olho; cab = peça onde vai o chapéu; tam = tamanho do bicho inteiro.
export type Peca = { n: string, j: string, pai: number, hub: Vector3, lado: number, a: number?, b: number?, d: number? }
export type Bicho = { tam: Vector3, olho: { number }, cab: number, pecas: { Peca } }
local J: { [string]: Bicho } = {}
for _, folha in { require(script.Parent.Juntas1), require(script.Parent.Juntas2), require(script.Parent.Juntas3) } do
	for id, b in folha do
		J[id] = b
	end
end
return J

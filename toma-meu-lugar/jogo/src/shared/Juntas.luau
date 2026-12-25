--!strict
-- GERADO por ferramentas-teste/esculpir/gen_juntas.py. Os pedaços que mexem em cada bicho (tamanho 1, cara para -Z).
-- hub = onde dobra; j = o jeito (client/Lib/Jeitos); pai = número da peça que o carrega (0 = corpo).
-- olho = em que peça está cada olho; cab = peça onde vai o chapéu; tam = tamanho do bicho inteiro.
export type Peca = { n: string, j: string, pai: number, hub: Vector3, lado: number, a: number?, b: number?, d: number? }
export type Bicho = { tam: Vector3, olho: { number }, cab: number, pecas: { Peca } }
local J: { [string]: Bicho } = {}
J.arara = { tam = Vector3.new(6.65, 6.92, 5.04), olho = { 3, 3 }, cab = 3, pecas = {
	{ n = "WingL", j = "wingL", pai = 0, hub = Vector3.new(0.78, 2.85, 0.10), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 0, hub = Vector3.new(-0.74, 2.84, 0.14), lado = -1 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.40, -0.10), lado = 0, a = 0.9 },
	{ n = "Cocar", j = "crista", pai = 3, hub = Vector3.new(0.00, 5.00, -0.20), lado = 0, a = 5 },
	{ n = "Leque", j = "leque", pai = 0, hub = Vector3.new(0.00, 3.10, 0.80), lado = 0, a = 7 },
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 0.84, 1.05), lado = 0, a = 0.6 },
	{ n = "Saia", j = "saia", pai = 0, hub = Vector3.new(0.00, 1.50, 0.00), lado = 0, a = 9 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.47, 1.04, -0.09), lado = 1, a = 0.8 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.47, 1.04, -0.09), lado = -1, a = 0.8 },
} }
J.barata = { tam = Vector3.new(3.89, 6.12, 3.39), olho = { 3, 3 }, cab = 3, pecas = {
	{ n = "WingL", j = "wingL", pai = 0, hub = Vector3.new(0.30, 2.90, 0.85), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 0, hub = Vector3.new(-0.30, 2.90, 0.85), lado = -1 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.85, -0.10), lado = 0 },
	{ n = "AntenaL", j = "antena", pai = 3, hub = Vector3.new(0.44, 4.94, -0.50), lado = 1 },
	{ n = "AntenaR", j = "antena", pai = 3, hub = Vector3.new(-0.44, 4.94, -0.51), lado = -1 },
	{ n = "BracoCL", j = "braco", pai = 0, hub = Vector3.new(0.85, 2.75, -0.10), lado = 1 },
	{ n = "BracoCR", j = "braco", pai = 0, hub = Vector3.new(-0.85, 2.75, -0.10), lado = -1 },
	{ n = "BracoBL", j = "braco", pai = 0, hub = Vector3.new(0.90, 1.95, -0.10), lado = 1, a = 0.6 },
	{ n = "BracoBR", j = "braco", pai = 0, hub = Vector3.new(-0.90, 1.95, -0.10), lado = -1, a = 0.6 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.47, 0.77, 0.05), lado = 1, a = 0.8 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.48, 0.76, 0.05), lado = -1, a = 0.8 },
} }
J.boitata = { tam = Vector3.new(4.16, 5.05, 5.53), olho = { 3, 3 }, cab = 3, pecas = {
	{ n = "Pescoco1", j = "cobra", pai = 0, hub = Vector3.new(1.23, 2.28, 0.32), lado = 0, a = 5 },
	{ n = "Pescoco2", j = "cobra", pai = 1, hub = Vector3.new(0.58, 3.57, 0.48), lado = 0, a = 6, d = 0.8 },
	{ n = "Head", j = "cabeca", pai = 2, hub = Vector3.new(0.05, 4.15, -0.46), lado = 0 },
	{ n = "Hair", j = "chama", pai = 3, hub = Vector3.new(0.00, 4.90, 0.00), lado = 0 },
	{ n = "Cauda", j = "cobra", pai = 0, hub = Vector3.new(-0.45, 0.92, -1.29), lado = 0, a = 5, d = 2 },
} }
J.boiuna = { tam = Vector3.new(6.32, 7.22, 6.56), olho = { 3, 3 }, cab = 3, pecas = {
	{ n = "Pescoco1", j = "cobra", pai = 0, hub = Vector3.new(1.22, 2.70, -0.33), lado = 0, a = 4 },
	{ n = "Pescoco2", j = "cobra", pai = 1, hub = Vector3.new(0.46, 3.77, 0.78), lado = 0, a = 5, d = 0.8 },
	{ n = "Head", j = "cabeca", pai = 2, hub = Vector3.new(0.00, 5.40, -0.10), lado = 0, a = 0.8 },
	{ n = "Queixo", j = "mandibula", pai = 3, hub = Vector3.new(0.00, 5.20, -0.80), lado = 0, a = 9 },
} }
J.boto = { tam = Vector3.new(3.94, 4.49, 4.73), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "NadadeiraL", j = "asinha", pai = 0, hub = Vector3.new(1.30, 1.81, -0.18), lado = 1, a = 1.2 },
	{ n = "NadadeiraR", j = "asinha", pai = 0, hub = Vector3.new(-1.30, 1.81, -0.18), lado = -1, a = 1.2 },
	{ n = "Cauda", j = "bate", pai = 0, hub = Vector3.new(0.11, 0.33, -0.63), lado = 0, a = 16 },
	{ n = "Boina", j = "chapeu", pai = 0, hub = Vector3.new(0.00, 3.65, 0.03), lado = 0, a = 9 },
} }
J.brigadeiro = { tam = Vector3.new(3.75, 5.51, 3.68), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Chapeu", j = "antena", pai = 0, hub = Vector3.new(0.10, 3.45, 0.10), lado = 0, a = 10 },
	{ n = "Saia", j = "saia", pai = 0, hub = Vector3.new(0.00, 1.20, 0.00), lado = 0, a = 7 },
} }
J.cabriola = { tam = Vector3.new(4.59, 7.44, 4.36), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabinho", pai = 0, hub = Vector3.new(0.00, 2.10, 1.45), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.40, -0.10), lado = 0, a = 0.9 },
	{ n = "OrelhaL", j = "orelha", pai = 2, hub = Vector3.new(1.08, 4.45, -0.24), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 2, hub = Vector3.new(-1.08, 4.45, -0.24), lado = -1 },
	{ n = "Queixo", j = "mandibula", pai = 2, hub = Vector3.new(0.00, 3.60, -1.00), lado = 0, a = 7 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(0.90, 3.00, -0.10), lado = 1, a = 0.8 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-0.90, 3.00, -0.10), lado = -1, a = 0.8 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.76, 1.00, 0.45), lado = 1, a = 0.5 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.76, 1.01, 0.47), lado = -1, a = 0.5 },
} }
J.caixadagua = { tam = Vector3.new(4.69, 4.37, 4.00), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Pinga1", j = "pinga", pai = 0, hub = Vector3.new(2.50, 2.25, -0.50), lado = 0, a = 1.7 },
	{ n = "Pinga2", j = "pinga", pai = 0, hub = Vector3.new(2.50, 2.25, -0.50), lado = 0, a = 1.7, d = 0.5 },
	{ n = "Tampa", j = "tampa", pai = 0, hub = Vector3.new(0.00, 3.00, 1.70), lado = 0, a = 7 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.95, 0.64, -0.41), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.95, 0.64, -0.41), lado = -1 },
} }
J.calango = { tam = Vector3.new(3.37, 4.60, 3.25), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 0.95, 0.90), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.60, 0.00), lado = 0 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(0.75, 2.10, 0.00), lado = 1 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-0.75, 2.10, 0.00), lado = -1 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.64, 0.99, 0.29), lado = 1, a = 0.7 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.63, 0.98, 0.30), lado = -1, a = 0.7 },
} }
J.calhambeque = { tam = Vector3.new(4.65, 3.95, 5.45), olho = { 5, 5 }, cab = 5, pecas = {
	{ n = "RodaFL", j = "roda", pai = 0, hub = Vector3.new(1.86, 0.75, -1.55), lado = 1 },
	{ n = "RodaFR", j = "roda", pai = 0, hub = Vector3.new(-1.86, 0.75, -1.55), lado = -1 },
	{ n = "RodaTL", j = "roda", pai = 0, hub = Vector3.new(1.86, 0.75, 1.55), lado = 1 },
	{ n = "RodaTR", j = "roda", pai = 0, hub = Vector3.new(-1.86, 0.75, 1.55), lado = -1 },
	{ n = "Cabine", j = "mola", pai = 0, hub = Vector3.new(0.00, 2.20, 0.60), lado = 0, a = 2.2 },
	{ n = "Sirene", j = "antena", pai = 0, hub = Vector3.new(1.73, 2.17, -1.41), lado = 0, a = 16 },
} }
J.capivara = { tam = Vector3.new(3.70, 5.10, 5.34), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.40, -0.34), lado = 0, a = 0.7 },
	{ n = "Laranja", j = "equilibra", pai = 1, hub = Vector3.new(0.00, 4.15, -0.62), lado = 0, a = 9 },
	{ n = "OrelhaL", j = "orelha", pai = 1, hub = Vector3.new(0.93, 3.92, -0.51), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 1, hub = Vector3.new(-0.93, 3.92, -0.51), lado = -1 },
	{ n = "Palha", j = "mastiga", pai = 1, hub = Vector3.new(0.22, 2.21, -2.45), lado = 0, a = 10 },
	{ n = "PataFL", j = "pe", pai = 0, hub = Vector3.new(0.71, 0.46, -0.55), lado = 1 },
	{ n = "PataFR", j = "pe", pai = 0, hub = Vector3.new(-0.71, 0.46, -0.55), lado = -1 },
	{ n = "PataTL", j = "pe", pai = 0, hub = Vector3.new(0.96, 0.47, 1.33), lado = 1, d = 1 },
	{ n = "PataTR", j = "pe", pai = 0, hub = Vector3.new(-0.96, 0.47, 1.33), lado = -1, d = 1 },
} }
J.caramelo = { tam = Vector3.new(3.68, 5.10, 3.89), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 1.90, 1.70), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.40, 0.05), lado = 0, a = 1.2 },
	{ n = "OrelhaL", j = "orelha", pai = 2, hub = Vector3.new(0.85, 3.73, -0.19), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 2, hub = Vector3.new(-0.95, 3.95, -0.20), lado = -1, a = 1.3 },
	{ n = "Lingua", j = "lingua", pai = 2, hub = Vector3.new(0.05, 2.40, -1.65), lado = 0, a = 16 },
	{ n = "Lenco", j = "pendulo", pai = 0, hub = Vector3.new(0.00, 2.24, -0.87), lado = 0, a = 11 },
	{ n = "PataFL", j = "pata", pai = 0, hub = Vector3.new(0.54, 1.25, -0.19), lado = 1 },
	{ n = "PataFR", j = "pata", pai = 0, hub = Vector3.new(-0.54, 1.25, -0.18), lado = -1 },
} }
J.chinelo = { tam = Vector3.new(3.48, 5.05, 1.56), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Hair", j = "asona", pai = 0, hub = Vector3.new(0.00, 3.52, 0.58), lado = 0 },
	{ n = "Sola", j = "sola", pai = 0, hub = Vector3.new(0.00, 1.75, -0.10), lado = 0, a = 20 },
} }
J.coxinha = { tam = Vector3.new(3.70, 5.29, 3.60), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Ponta", j = "antena", pai = 0, hub = Vector3.new(0.00, 4.50, 0.05), lado = 0, a = 22 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.68, 0.43, -0.30), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.68, 0.43, -0.30), lado = -1 },
} }
J.curupira = { tam = Vector3.new(3.31, 4.85, 2.50), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.45, 0.00), lado = 0 },
	{ n = "Hair", j = "chama", pai = 1, hub = Vector3.new(0.00, 4.60, 0.00), lado = 0 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(0.70, 2.35, 0.00), lado = 1 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-0.75, 2.35, 0.00), lado = -1 },
	{ n = "Saia", j = "saia", pai = 0, hub = Vector3.new(0.00, 1.80, 0.00), lado = 0, a = 9 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.37, 1.32, 0.00), lado = 1 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.35, 1.32, 0.00), lado = -1 },
} }
J.feijoada = { tam = Vector3.new(5.39, 5.51, 4.10), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Colher", j = "colher", pai = 0, hub = Vector3.new(-0.80, 3.20, 0.50), lado = 0, a = 13 },
	{ n = "Feijao", j = "boia", pai = 0, hub = Vector3.new(0.03, 2.82, -0.01), lado = 0, a = 0.1 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.99, 0.81, 0.62), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.98, 0.81, 0.62), lado = -1 },
} }
J.frevo = { tam = Vector3.new(4.22, 4.66, 2.20), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 1.75, 0.00), lado = 0, a = 0.6 },
	{ n = "Blades", j = "parasol", pai = 1, hub = Vector3.new(0.00, 5.30, 0.00), lado = 0 },
	{ n = "BracoL", j = "braco", pai = 1, hub = Vector3.new(1.01, 2.03, -0.01), lado = 1, a = 1.6 },
	{ n = "BracoR", j = "braco", pai = 1, hub = Vector3.new(-0.99, 1.95, 0.00), lado = -1, a = 1.6 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.44, 1.14, -0.01), lado = 1, a = 1.3 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.42, 1.14, 0.01), lado = -1, a = 1.3 },
	{ n = "Saia", j = "saia", pai = 0, hub = Vector3.new(0.00, 1.30, 0.00), lado = 0, a = 16 },
} }
J.galinha = { tam = Vector3.new(4.04, 4.43, 4.25), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "AsaL", j = "asinha", pai = 0, hub = Vector3.new(1.59, 2.24, 0.13), lado = 1 },
	{ n = "AsaR", j = "asinha", pai = 0, hub = Vector3.new(-1.59, 2.24, 0.13), lado = -1 },
	{ n = "Cauda", j = "rabinho", pai = 0, hub = Vector3.new(0.02, 3.17, 1.28), lado = 0, a = 16 },
	{ n = "Crista", j = "crista", pai = 0, hub = Vector3.new(0.02, 3.65, -0.06), lado = 0, a = 12 },
	{ n = "Barbela", j = "pendulo", pai = 0, hub = Vector3.new(-0.03, 1.72, -1.61), lado = 0, a = 22 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.59, 0.72, -0.07), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.59, 0.72, -0.07), lado = -1 },
} }
J.galocha = { tam = Vector3.new(3.28, 4.89, 4.12), olho = { 0, 0, 1, 1 }, cab = 0, pecas = {
	{ n = "Sapo", j = "espia", pai = 0, hub = Vector3.new(0.00, 3.50, 0.40), lado = 0, a = 0.42, b = 10 },
	{ n = "AlcaL", j = "orelha", pai = 0, hub = Vector3.new(1.08, 2.68, 0.51), lado = 1 },
	{ n = "AlcaR", j = "orelha", pai = 0, hub = Vector3.new(-1.07, 2.69, 0.50), lado = -1 },
} }
J.galotempo = { tam = Vector3.new(3.13, 5.96, 4.09), olho = { 4, 4 }, cab = 4, pecas = {
	{ n = "Hair", j = "rabinho", pai = 0, hub = Vector3.new(0.00, 2.40, 1.45), lado = 0 },
	{ n = "WingL", j = "wingL", pai = 0, hub = Vector3.new(1.30, 2.40, 0.10), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 0, hub = Vector3.new(-1.30, 2.40, 0.10), lado = -1 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.50, -0.40), lado = 0, a = 1.3 },
	{ n = "Crista", j = "crista", pai = 4, hub = Vector3.new(0.00, 4.71, -0.53), lado = 0 },
	{ n = "Barbela", j = "pendulo", pai = 4, hub = Vector3.new(0.00, 3.68, -1.36), lado = 0, a = 22 },
	{ n = "Gola", j = "saia", pai = 0, hub = Vector3.new(0.00, 3.40, -0.35), lado = 0, a = 6 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.60, 0.89, 0.10), lado = 1 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.59, 0.89, 0.10), lado = -1 },
} }
J.gatochoque = { tam = Vector3.new(3.99, 5.16, 2.86), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 1.12, 0.85), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.30, 0.10), lado = 0 },
	{ n = "OrelhaL", j = "orelha", pai = 2, hub = Vector3.new(0.79, 3.84, -0.06), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 2, hub = Vector3.new(-0.80, 3.88, -0.07), lado = -1 },
	{ n = "BigodeL", j = "bigode", pai = 2, hub = Vector3.new(0.83, 2.83, -0.99), lado = 1 },
	{ n = "BigodeR", j = "bigode", pai = 2, hub = Vector3.new(-0.85, 2.81, -0.99), lado = -1 },
	{ n = "Guizo", j = "pendulo", pai = 0, hub = Vector3.new(0.00, 1.95, -0.86), lado = 0, a = 16 },
	{ n = "PataL", j = "pata", pai = 0, hub = Vector3.new(0.47, 1.05, -0.42), lado = 1 },
	{ n = "PataR", j = "pata", pai = 0, hub = Vector3.new(-0.48, 1.05, -0.42), lado = -1 },
} }
J.jacare = { tam = Vector3.new(5.26, 3.92, 7.14), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 1.50, 2.50), lado = 0 },
	{ n = "Head", j = "cabecao", pai = 0, hub = Vector3.new(0.00, 1.90, -0.60), lado = 0, a = 9 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(1.24, 1.44, -0.26), lado = 1, a = 0.7 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-1.24, 1.45, -0.25), lado = -1, a = 0.7 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(1.20, 1.39, 1.97), lado = 1, a = 0.7, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-1.20, 1.39, 1.97), lado = -1, a = 0.7, d = 1 },
} }
J.jegue = { tam = Vector3.new(4.59, 7.17, 5.67), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 2.90, 2.60), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 4.20, -1.00), lado = 0 },
	{ n = "OrelhaL", j = "orelha", pai = 2, hub = Vector3.new(0.55, 5.25, -0.95), lado = 1, a = 1.2 },
	{ n = "OrelhaR", j = "orelha", pai = 2, hub = Vector3.new(-0.55, 5.25, -0.95), lado = -1, a = 1.2 },
	{ n = "CaixaL", j = "pulsa", pai = 0, hub = Vector3.new(1.30, 3.13, 1.04), lado = 1, a = 0.035 },
	{ n = "CaixaR", j = "pulsa", pai = 0, hub = Vector3.new(-1.30, 3.13, 1.04), lado = -1, a = 0.035 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(0.56, 1.92, -0.10), lado = 1, a = 0.8 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-0.57, 1.93, -0.10), lado = -1, a = 0.8 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(0.58, 1.92, 2.03), lado = 1, a = 0.8, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-0.58, 1.91, 2.03), lado = -1, a = 0.8, d = 1 },
} }
J.joaninha = { tam = Vector3.new(4.16, 3.94, 4.35), olho = { 3, 3 }, cab = 3, pecas = {
	{ n = "ElitroL", j = "elitro", pai = 0, hub = Vector3.new(0.12, 3.00, -0.75), lado = 1, a = 26 },
	{ n = "ElitroR", j = "elitro", pai = 0, hub = Vector3.new(-0.12, 3.00, -0.75), lado = -1, a = 26 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.10, -0.90), lado = 0, a = 0.7 },
	{ n = "AntenaL", j = "antena", pai = 3, hub = Vector3.new(0.46, 3.06, -1.56), lado = 1 },
	{ n = "AntenaR", j = "antena", pai = 3, hub = Vector3.new(-0.46, 3.07, -1.53), lado = -1 },
	{ n = "PataFL", j = "patinha", pai = 0, hub = Vector3.new(1.28, 0.75, -0.41), lado = 1, d = 0 },
	{ n = "PataFR", j = "patinha", pai = 0, hub = Vector3.new(-1.26, 0.75, -0.46), lado = -1, d = 0 },
	{ n = "PataML", j = "patinha", pai = 0, hub = Vector3.new(1.39, 0.75, 0.44), lado = 1, d = 1 },
	{ n = "PataMR", j = "patinha", pai = 0, hub = Vector3.new(-1.38, 0.75, 0.44), lado = -1, d = 1 },
	{ n = "PataTL", j = "patinha", pai = 0, hub = Vector3.new(1.24, 0.76, 1.27), lado = 1, d = 0 },
	{ n = "PataTR", j = "patinha", pai = 0, hub = Vector3.new(-1.26, 0.76, 1.24), lado = -1, d = 0 },
} }
J.lobisomem = { tam = Vector3.new(5.32, 6.25, 5.22), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 1.70, 1.30), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.80, -0.30), lado = 0 },
	{ n = "OrelhaL", j = "orelha", pai = 2, hub = Vector3.new(0.67, 4.82, -0.59), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 2, hub = Vector3.new(-0.67, 4.81, -0.59), lado = -1 },
	{ n = "Queixo", j = "mandibula", pai = 2, hub = Vector3.new(0.00, 3.60, -1.30), lado = 0, a = 10 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.60, 1.46, 0.53), lado = 1, a = 0.7 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.60, 1.46, 0.53), lado = -1, a = 0.7 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.25, 3.20, 0.20), lado = 1, a = 0.8 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.25, 3.20, 0.20), lado = -1, a = 0.8 },
} }
J.loboguara = { tam = Vector3.new(2.91, 7.31, 5.21), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 3.50, 2.10), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 4.50, -0.55), lado = 0 },
	{ n = "OrelhaL", j = "orelha", pai = 2, hub = Vector3.new(0.64, 5.66, -0.71), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 2, hub = Vector3.new(-0.63, 5.65, -0.70), lado = -1 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(0.39, 3.03, -0.28), lado = 1 },
	{ n = "CanelaFL", j = "canela", pai = 5, hub = Vector3.new(0.54, 1.44, -0.23), lado = 1 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-0.39, 3.03, -0.28), lado = -1 },
	{ n = "CanelaFR", j = "canela", pai = 7, hub = Vector3.new(-0.54, 1.44, -0.24), lado = -1 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(0.45, 3.04, 1.69), lado = 1, d = 1 },
	{ n = "CanelaTL", j = "canela", pai = 9, hub = Vector3.new(0.62, 1.44, 2.03), lado = 1, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-0.45, 3.04, 1.69), lado = -1, d = 1 },
	{ n = "CanelaTR", j = "canela", pai = 11, hub = Vector3.new(-0.62, 1.44, 2.03), lado = -1, d = 1 },
} }
J.lua = { tam = Vector3.new(3.82, 5.93, 1.90), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Rato", j = "espia", pai = 0, hub = Vector3.new(-0.67, 4.95, 0.00), lado = 0, a = 0, b = 8 },
	{ n = "Palito", j = "balanga", pai = 0, hub = Vector3.new(0.03, 1.31, 0.00), lado = 0, a = 7 },
} }
J.mandacaru = { tam = Vector3.new(5.58, 5.77, 2.54), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.00, 2.10, 0.00), lado = 1, a = 0.8 },
	{ n = "Broto", j = "flor", pai = 1, hub = Vector3.new(2.32, 4.73, -0.34), lado = 0 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.00, 2.80, 0.00), lado = -1, a = 0.8 },
	{ n = "Flor", j = "flor", pai = 0, hub = Vector3.new(0.00, 5.35, 0.00), lado = 0 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.46, 0.40, -0.36), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.46, 0.41, -0.38), lado = -1 },
} }
J.mapinguari = { tam = Vector3.new(7.84, 7.92, 4.78), olho = { 2 }, cab = 2, pecas = {
	{ n = "Lingua", j = "lingua", pai = 0, hub = Vector3.new(0.00, 1.90, -0.50), lado = 0, a = 9 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 4.90, -0.20), lado = 0, a = 0.8 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.70, 4.30, 0.10), lado = 1, a = 0.7 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.70, 4.30, 0.10), lado = -1, a = 0.7 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.88, 0.97, 0.25), lado = 1, a = 0.5 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.87, 1.01, 0.24), lado = -1, a = 0.5 },
} }
J.mariposa = { tam = Vector3.new(4.27, 5.74, 2.57), olho = { 3, 3 }, cab = 3, pecas = {
	{ n = "WingL", j = "wingL", pai = 0, hub = Vector3.new(0.56, 2.95, 0.52), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 0, hub = Vector3.new(-0.54, 2.96, 0.51), lado = -1 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.50, -0.05), lado = 0 },
	{ n = "AntenaL", j = "antena", pai = 3, hub = Vector3.new(0.50, 5.04, -0.45), lado = 1, a = 11 },
	{ n = "AntenaR", j = "antena", pai = 3, hub = Vector3.new(-0.53, 5.05, -0.46), lado = -1, a = 11 },
} }
J.maritaca = { tam = Vector3.new(2.64, 5.27, 4.44), olho = { 3, 3 }, cab = 3, pecas = {
	{ n = "WingL", j = "wingL", pai = 0, hub = Vector3.new(0.78, 2.63, 0.10), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 0, hub = Vector3.new(-0.76, 2.64, 0.10), lado = -1 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.80, -0.10), lado = 0, a = 1.2 },
	{ n = "Bobes", j = "antena", pai = 3, hub = Vector3.new(0.00, 4.50, 0.00), lado = 0, a = 5 },
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 0.96, 0.97), lado = 0, a = 0.6 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.42, 0.78, -0.08), lado = 1, a = 0.7 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.42, 0.78, -0.08), lado = -1, a = 0.7 },
} }
J.melancia = { tam = Vector3.new(6.20, 3.69, 1.70), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(2.08, 2.10, -0.01), lado = 1 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-2.08, 2.10, -0.01), lado = -1 },
	{ n = "PernaL", j = "pe", pai = 0, hub = Vector3.new(0.60, 1.08, 0.00), lado = 1 },
	{ n = "PernaR", j = "pe", pai = 0, hub = Vector3.new(-0.60, 1.08, 0.00), lado = -1 },
} }
J.morcego = { tam = Vector3.new(2.90, 5.17, 4.00), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "WingL", j = "wingL", pai = 0, hub = Vector3.new(1.15, 3.00, 0.30), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 0, hub = Vector3.new(-1.15, 3.00, 0.30), lado = -1 },
	{ n = "OrelhaL", j = "orelha", pai = 0, hub = Vector3.new(0.67, 3.28, 0.04), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 0, hub = Vector3.new(-0.67, 3.28, 0.04), lado = -1 },
	{ n = "PeL", j = "balanga", pai = 0, hub = Vector3.new(0.40, 1.17, -0.14), lado = 1, a = 18 },
	{ n = "PeR", j = "balanga", pai = 0, hub = Vector3.new(-0.40, 1.17, -0.15), lado = -1, a = 18 },
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(-0.01, 1.53, 0.86), lado = 0, a = 1.2 },
} }
J.morsa = { tam = Vector3.new(5.41, 6.00, 6.77), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.70, -0.20), lado = 0, a = 0.8 },
	{ n = "Pompom", j = "antena", pai = 1, hub = Vector3.new(0.00, 5.30, -0.45), lado = 0, a = 12 },
	{ n = "Presas", j = "pendulo", pai = 1, hub = Vector3.new(0.00, 2.60, -2.00), lado = 0, a = 3 },
	{ n = "BracoL", j = "perna", pai = 0, hub = Vector3.new(1.23, 1.85, -0.13), lado = 1, a = 0.6 },
	{ n = "BracoR", j = "perna", pai = 0, hub = Vector3.new(-1.23, 1.84, -0.13), lado = -1, a = 0.6 },
	{ n = "Cauda", j = "bate", pai = 0, hub = Vector3.new(0.00, 0.90, 3.20), lado = 0, a = 12 },
} }
J.mula = { tam = Vector3.new(2.70, 6.86, 5.82), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.80, -1.00), lado = 0, a = 0.8 },
	{ n = "ChamaL", j = "chama", pai = 1, hub = Vector3.new(0.49, 5.65, -1.71), lado = 1 },
	{ n = "ChamaR", j = "chama", pai = 1, hub = Vector3.new(-0.41, 5.67, -1.80), lado = -1 },
	{ n = "ChamaC", j = "chama", pai = 1, hub = Vector3.new(0.08, 5.91, -1.89), lado = 0, d = 0.3 },
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 2.56, 2.10), lado = 0 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(0.64, 1.59, -0.80), lado = 1 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-0.64, 1.59, -0.80), lado = -1 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(0.66, 1.58, 1.52), lado = 1, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-0.66, 1.58, 1.52), lado = -1, d = 1 },
} }
J.nuvem = { tam = Vector3.new(5.55, 5.23, 6.30), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Gota1", j = "pinga", pai = 0, hub = Vector3.new(-1.49, 1.91, 0.11), lado = 0, a = 0.9, d = 0 },
	{ n = "Gota2", j = "pinga", pai = 0, hub = Vector3.new(-0.78, 1.94, 0.51), lado = 0, a = 0.9, d = 0.37 },
	{ n = "Gota3", j = "pinga", pai = 0, hub = Vector3.new(-0.10, 1.87, -0.21), lado = 0, a = 0.9, d = 0.74 },
	{ n = "Gota4", j = "pinga", pai = 0, hub = Vector3.new(0.61, 1.86, 0.51), lado = 0, a = 0.9, d = 0.18 },
	{ n = "Gota5", j = "pinga", pai = 0, hub = Vector3.new(1.29, 1.91, 0.01), lado = 0, a = 0.9, d = 0.55 },
	{ n = "Gota6", j = "pinga", pai = 0, hub = Vector3.new(1.90, 2.17, 0.40), lado = 0, a = 0.9, d = 0.9 },
	{ n = "Lenco", j = "braco", pai = 0, hub = Vector3.new(1.40, 2.30, -0.70), lado = 0, a = 1.4 },
	{ n = "Arco", j = "rabo", pai = 0, hub = Vector3.new(0.00, 3.20, 1.51), lado = 0, a = 0.35 },
	{ n = "FofoL", j = "pulsa", pai = 0, hub = Vector3.new(2.00, 2.47, 0.18), lado = 1, a = 0.09 },
	{ n = "FofoR", j = "pulsa", pai = 0, hub = Vector3.new(-1.99, 2.49, 0.18), lado = -1, a = 0.09 },
} }
J.oncapreta = { tam = Vector3.new(3.10, 4.95, 5.76), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 2.10, 2.70), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.90, -0.70), lado = 0 },
	{ n = "OrelhaL", j = "orelha", pai = 2, hub = Vector3.new(0.88, 4.13, -0.96), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 2, hub = Vector3.new(-0.88, 4.13, -0.96), lado = -1 },
	{ n = "Queixo", j = "mandibula", pai = 2, hub = Vector3.new(0.00, 2.75, -1.60), lado = 0, a = 7 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(0.94, 1.68, -0.02), lado = 1, a = 0.8 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-0.94, 1.68, -0.02), lado = -1, a = 0.8 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(1.03, 1.23, 2.24), lado = 1, a = 0.8, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-1.03, 1.23, 2.24), lado = -1, a = 0.8, d = 1 },
} }
J.orelhao = { tam = Vector3.new(4.18, 4.55, 3.46), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Fone", j = "toca", pai = 0, hub = Vector3.new(1.70, 1.90, -0.40), lado = 0, a = 16 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.57, 0.52, -0.18), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.57, 0.52, -0.18), lado = -1 },
} }
J.panela = { tam = Vector3.new(5.90, 3.15, 3.69), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Tampa", j = "tampa", pai = 0, hub = Vector3.new(0.00, 2.50, 1.50), lado = 0, a = 9 },
	{ n = "Valve", j = "valve", pai = 1, hub = Vector3.new(0.00, 3.55, 0.00), lado = 0 },
} }
J.paodequeijo = { tam = Vector3.new(4.20, 3.66, 3.89), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Fio", j = "pendulo", pai = 0, hub = Vector3.new(0.90, 2.76, -0.66), lado = 0, a = 9 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.83, 0.38, -0.43), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.83, 0.38, -0.43), lado = -1 },
} }
J.pastel = { tam = Vector3.new(4.70, 4.83, 2.64), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Garfo", j = "antena", pai = 0, hub = Vector3.new(-0.89, 3.77, -0.01), lado = 0, a = 13 },
	{ n = "Borda", j = "saia", pai = 0, hub = Vector3.new(0.00, 1.20, 0.10), lado = 0, a = 0, b = 3 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.56, 0.51, -0.15), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.56, 0.51, -0.15), lado = -1 },
} }
J.picole = { tam = Vector3.new(3.00, 5.15, 2.88), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "BracoL", j = "abraca", pai = 0, hub = Vector3.new(1.16, 2.66, -0.30), lado = 1 },
	{ n = "BracoR", j = "abraca", pai = 0, hub = Vector3.new(-1.15, 2.66, -0.31), lado = -1 },
	{ n = "Ponta", j = "pendulo", pai = 0, hub = Vector3.new(0.73, 1.95, -0.93), lado = 0, a = 20 },
} }
J.pintolixo = { tam = Vector3.new(3.86, 4.90, 3.23), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.05, 0.00), lado = 0, a = 1.1 },
	{ n = "Tampa", j = "chapeu", pai = 1, hub = Vector3.new(0.12, 4.70, 0.05), lado = 0, a = 8 },
	{ n = "AsaL", j = "asinha", pai = 0, hub = Vector3.new(1.09, 2.94, -0.29), lado = 1, a = 1.3 },
	{ n = "AsaR", j = "asinha", pai = 0, hub = Vector3.new(-1.08, 2.94, -0.29), lado = -1, a = 1.3 },
	{ n = "Casca", j = "pendulo", pai = 0, hub = Vector3.new(-0.92, 2.85, -0.98), lado = 0, a = 5 },
	{ n = "Espinha", j = "antena", pai = 0, hub = Vector3.new(1.10, 2.50, 0.35), lado = 0, a = 6 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.55, 0.47, -0.10), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.55, 0.46, -0.10), lado = -1 },
} }
J.piranha = { tam = Vector3.new(4.24, 4.84, 5.22), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Crista", j = "crista", pai = 0, hub = Vector3.new(0.00, 3.85, 0.19), lado = 0, a = 9 },
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.01, 2.36, 1.80), lado = 0, a = 1.5 },
	{ n = "NadadeiraL", j = "asinha", pai = 0, hub = Vector3.new(1.30, 2.30, 0.30), lado = 1 },
	{ n = "NadadeiraR", j = "asinha", pai = 0, hub = Vector3.new(-1.29, 2.30, 0.32), lado = -1 },
	{ n = "PernaL", j = "pe", pai = 0, hub = Vector3.new(0.55, 0.92, -0.01), lado = 1 },
	{ n = "PernaR", j = "pe", pai = 0, hub = Vector3.new(-0.54, 0.92, 0.00), lado = -1 },
	{ n = "Queixo", j = "mandibula", pai = 0, hub = Vector3.new(0.00, 1.75, -0.20), lado = 0, a = 11 },
} }
J.polvo = { tam = Vector3.new(6.29, 6.75, 4.58), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.00, 2.70, -0.10), lado = 1, a = 0.6 },
	{ n = "Blades", j = "spin", pai = 1, hub = Vector3.new(2.60, 5.60, -1.05), lado = 0 },
	{ n = "Tabuleiro", j = "pendulo", pai = 0, hub = Vector3.new(0.75, 2.30, -0.80), lado = 0, a = 4 },
	{ n = "BracoE", j = "braco", pai = 0, hub = Vector3.new(-0.95, 2.60, 0.50), lado = 0, a = 0.6 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.00, 2.70, -0.10), lado = -1, a = 0.6 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(0.91, 1.58, -0.64), lado = 1, a = 0.45 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-0.91, 1.58, -0.64), lado = -1, a = 0.45 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(1.10, 1.58, 0.69), lado = 1, a = 0.45, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-1.11, 1.58, 0.69), lado = -1, a = 0.45, d = 1 },
} }
J.porcoespiga = { tam = Vector3.new(5.66, 4.13, 6.76), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Tail", j = "rabinho", pai = 0, hub = Vector3.new(0.00, 1.70, 2.40), lado = 0 },
	{ n = "OrelhaL", j = "orelha", pai = 0, hub = Vector3.new(0.71, 2.55, -1.07), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 0, hub = Vector3.new(-0.71, 2.55, -1.07), lado = -1 },
	{ n = "Focinho", j = "mastiga", pai = 0, hub = Vector3.new(0.00, 1.65, -1.90), lado = 0, a = 4 },
	{ n = "Cabelo", j = "crista", pai = 0, hub = Vector3.new(0.00, 3.10, -1.20), lado = 0, a = 6 },
	{ n = "PalhaL", j = "asinha", pai = 0, hub = Vector3.new(0.95, 0.90, 0.50), lado = 1, a = 0.4 },
	{ n = "PalhaR", j = "asinha", pai = 0, hub = Vector3.new(-0.95, 0.90, 0.50), lado = -1, a = 0.4 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.75, 0.96, 0.43), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.75, 0.96, 0.42), lado = -1 },
} }
J.potefeijao = { tam = Vector3.new(4.42, 5.54, 3.77), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Tampa", j = "tampa", pai = 0, hub = Vector3.new(0.00, 3.20, 1.45), lado = 0, a = 16 },
	{ n = "Feijoes", j = "boia", pai = 0, hub = Vector3.new(0.32, 3.24, -0.83), lado = 0, a = 0.09 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.95, 0.39, -0.50), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.95, 0.39, -0.50), lado = -1 },
} }
J.preguica = { tam = Vector3.new(4.18, 5.55, 4.00), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.70, 0.00), lado = 0, a = 0.8 },
	{ n = "Abraco", j = "abraca", pai = 0, hub = Vector3.new(0.00, 2.20, -0.10), lado = 0, a = 1 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.71, 0.64, -0.01), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.74, 0.63, 0.01), lado = -1 },
} }
J.quati = { tam = Vector3.new(3.70, 4.97, 4.79), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 1.00, 1.00), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.70, -0.10), lado = 0 },
	{ n = "OrelhaL", j = "orelha", pai = 2, hub = Vector3.new(0.91, 4.22, 0.02), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 2, hub = Vector3.new(-0.90, 4.22, 0.02), lado = -1 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(0.85, 2.25, -0.10), lado = 1, a = 0.9 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-0.85, 2.25, -0.10), lado = -1, a = 0.9 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.44, 0.83, 0.10), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.44, 0.83, 0.10), lado = -1 },
} }
J.queroquero = { tam = Vector3.new(3.04, 5.95, 4.00), olho = { 3, 3 }, cab = 3, pecas = {
	{ n = "WingL", j = "wingL", pai = 0, hub = Vector3.new(0.82, 2.77, 0.16), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 0, hub = Vector3.new(-0.82, 2.79, 0.15), lado = -1 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.10, -0.30), lado = 0, a = 1.2 },
	{ n = "Topete", j = "antena", pai = 3, hub = Vector3.new(0.00, 4.76, 0.72), lado = 0, a = 14 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.45, 1.29, 0.31), lado = 1 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.45, 1.29, 0.31), lado = -1 },
} }
J.rasgamortalha = { tam = Vector3.new(4.64, 6.74, 3.89), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "coruja", pai = 0, hub = Vector3.new(0.00, 4.20, -0.05), lado = 0 },
	{ n = "OrelhaL", j = "orelha", pai = 1, hub = Vector3.new(0.81, 5.63, -0.10), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 1, hub = Vector3.new(-0.80, 5.63, -0.10), lado = -1 },
	{ n = "Tesoura", j = "pendulo", pai = 0, hub = Vector3.new(0.00, 3.30, -1.45), lado = 0, a = 13 },
	{ n = "Capa", j = "capa", pai = 0, hub = Vector3.new(0.00, 3.70, 0.40), lado = 0, a = 3 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.58, 0.96, -0.15), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.59, 0.97, -0.15), lado = -1 },
} }
J.saci = { tam = Vector3.new(3.67, 5.99, 2.72), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Swirl", j = "swirl", pai = 0, hub = Vector3.new(0.00, 1.20, 0.00), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.50, 0.00), lado = 0 },
	{ n = "Gorro", j = "antena", pai = 2, hub = Vector3.new(0.27, 4.86, 0.32), lado = 0, a = 16 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-0.80, 2.35, 0.00), lado = -1 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(0.70, 2.10, 0.00), lado = 1 },
	{ n = "Perna", j = "pula", pai = 0, hub = Vector3.new(0.00, 1.21, 0.01), lado = 0 },
} }
J.sagui = { tam = Vector3.new(4.89, 4.66, 2.71), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 0.90, 0.85), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.20, 0.00), lado = 0, a = 1.4 },
	{ n = "TufoL", j = "orelha", pai = 2, hub = Vector3.new(1.13, 3.34, -0.06), lado = 1, a = 0.8 },
	{ n = "TufoR", j = "orelha", pai = 2, hub = Vector3.new(-1.12, 3.35, -0.05), lado = -1, a = 0.8 },
	{ n = "Banana", j = "mastiga", pai = 0, hub = Vector3.new(-0.80, 1.30, -0.60), lado = 0, a = 7 },
	{ n = "PernaL", j = "pe", pai = 0, hub = Vector3.new(0.51, 0.81, 0.12), lado = 1 },
	{ n = "PernaR", j = "pe", pai = 0, hub = Vector3.new(-0.51, 0.80, 0.12), lado = -1 },
} }
J.sanfona = { tam = Vector3.new(6.85, 5.10, 2.75), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "FoleR", j = "fole", pai = 0, hub = Vector3.new(-0.15, 2.40, 0.00), lado = -1, a = 8 },
	{ n = "Head", j = "cabeca", pai = 1, hub = Vector3.new(-1.59, 2.84, -0.17), lado = 0 },
	{ n = "FoleL", j = "fole", pai = 0, hub = Vector3.new(0.15, 2.40, 0.00), lado = 1, a = 8 },
	{ n = "PeL", j = "pe", pai = 3, hub = Vector3.new(1.96, 1.16, 0.02), lado = 1 },
	{ n = "PeR", j = "pe", pai = 1, hub = Vector3.new(-1.96, 1.16, 0.02), lado = -1 },
} }
J.sapo = { tam = Vector3.new(4.14, 4.68, 3.89), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Papo", j = "papo", pai = 0, hub = Vector3.new(0.00, 1.55, -0.74), lado = 0, a = 0.12 },
	{ n = "BracoL", j = "patinha", pai = 0, hub = Vector3.new(1.18, 1.71, -0.73), lado = 1 },
	{ n = "BracoR", j = "patinha", pai = 0, hub = Vector3.new(-1.26, 1.16, -1.06), lado = -1 },
	{ n = "Violao", j = "antena", pai = 0, hub = Vector3.new(0.28, 2.29, 1.57), lado = 0, a = 4 },
} }
J.tamandua = { tam = Vector3.new(3.00, 3.90, 6.46), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 2.00, 2.00), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.70, -0.60), lado = 0, a = 0.8 },
	{ n = "Focinho", j = "cobra", pai = 2, hub = Vector3.new(0.00, 2.75, -2.50), lado = 0, a = 5 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(0.87, 1.41, -0.36), lado = 1, a = 0.8 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-0.87, 1.41, -0.36), lado = -1, a = 0.8 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(0.74, 1.31, 1.16), lado = 1, a = 0.7, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-0.74, 1.31, 1.17), lado = -1, a = 0.7, d = 1 },
} }
J.tanajura = { tam = Vector3.new(5.28, 4.89, 7.06), olho = { 3, 3 }, cab = 3, pecas = {
	{ n = "WingL", j = "wingL", pai = 0, hub = Vector3.new(0.35, 2.75, 0.30), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 0, hub = Vector3.new(-0.35, 2.75, 0.30), lado = -1 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.20, -0.30), lado = 0 },
	{ n = "AntenaL", j = "antena", pai = 3, hub = Vector3.new(0.44, 3.77, -1.51), lado = 1 },
	{ n = "AntenaR", j = "antena", pai = 3, hub = Vector3.new(-0.44, 3.78, -1.51), lado = -1 },
	{ n = "Queixo", j = "mastiga", pai = 3, hub = Vector3.new(0.00, 2.10, -2.00), lado = 0, a = 6 },
	{ n = "Tail", j = "rabinho", pai = 0, hub = Vector3.new(0.00, 2.10, 1.20), lado = 0, a = 6 },
	{ n = "PataFL", j = "patinha", pai = 0, hub = Vector3.new(0.57, 1.87, -0.42), lado = 1 },
	{ n = "PataFR", j = "patinha", pai = 0, hub = Vector3.new(-0.57, 1.88, -0.42), lado = -1 },
	{ n = "PataML", j = "patinha", pai = 0, hub = Vector3.new(0.65, 1.90, 0.15), lado = 1, d = 1 },
	{ n = "PataMR", j = "patinha", pai = 0, hub = Vector3.new(-0.65, 1.90, 0.15), lado = -1, d = 1 },
	{ n = "PataTL", j = "patinha", pai = 0, hub = Vector3.new(0.55, 1.88, 0.67), lado = 1 },
	{ n = "PataTR", j = "patinha", pai = 0, hub = Vector3.new(-0.55, 1.88, 0.66), lado = -1 },
} }
J.tartaruga = { tam = Vector3.new(5.05, 5.38, 6.17), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabinho", pai = 0, hub = Vector3.new(0.00, 1.00, 2.40), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 1.60, -1.20), lado = 0, a = 0.8 },
	{ n = "Casa", j = "mola", pai = 0, hub = Vector3.new(0.00, 1.90, 0.60), lado = 0, a = 2.2 },
	{ n = "Varal", j = "pendulo", pai = 3, hub = Vector3.new(0.00, 3.60, -0.75), lado = 0, a = 12 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(1.27, 1.11, -0.64), lado = 1, a = 0.6 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-1.27, 1.11, -0.64), lado = -1, a = 0.6 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(1.26, 1.11, 1.67), lado = 1, a = 0.6, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-1.26, 1.11, 1.68), lado = -1, a = 0.6, d = 1 },
} }
J.tatubola = { tam = Vector3.new(3.30, 3.95, 5.30), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 1.10, 2.00), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.20, -0.90), lado = 0, a = 0.9 },
	{ n = "OrelhaL", j = "orelha", pai = 2, hub = Vector3.new(0.47, 2.89, -0.97), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 2, hub = Vector3.new(-0.47, 2.89, -0.97), lado = -1 },
	{ n = "PataFL", j = "pe", pai = 0, hub = Vector3.new(0.68, 0.89, -0.71), lado = 1 },
	{ n = "PataFR", j = "pe", pai = 0, hub = Vector3.new(-0.68, 0.89, -0.71), lado = -1 },
	{ n = "PataTL", j = "pe", pai = 0, hub = Vector3.new(0.76, 0.54, 0.62), lado = 1, d = 1 },
	{ n = "PataTR", j = "pe", pai = 0, hub = Vector3.new(-0.75, 0.54, 0.66), lado = -1, d = 1 },
} }
J.teju = { tam = Vector3.new(5.38, 6.29, 6.44), olho = { 8, 8 }, cab = 8, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 1.90, 2.80), lado = 0, a = 0.8 },
	{ n = "Cab1", j = "cabeca", pai = 0, hub = Vector3.new(0.46, 3.00, 0.15), lado = 0, a = 0.7, d = 0 },
	{ n = "Cab2", j = "cabeca", pai = 0, hub = Vector3.new(-0.46, 3.00, 0.15), lado = 0, a = 0.7, d = 0.9 },
	{ n = "Cab3", j = "cabeca", pai = 0, hub = Vector3.new(0.64, 3.00, 0.15), lado = 0, a = 0.7, d = 1.8 },
	{ n = "Cab4", j = "cabeca", pai = 0, hub = Vector3.new(-0.64, 3.00, 0.15), lado = 0, a = 0.7, d = 2.7 },
	{ n = "Cab5", j = "cabeca", pai = 0, hub = Vector3.new(0.26, 3.00, 0.15), lado = 0, a = 0.7, d = 3.6 },
	{ n = "Cab6", j = "cabeca", pai = 0, hub = Vector3.new(-0.26, 3.00, 0.15), lado = 0, a = 0.7, d = 4.5 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.00, -0.70), lado = 0, a = 0.8 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(1.05, 1.85, -0.24), lado = 1, a = 0.6 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-1.05, 1.85, -0.24), lado = -1, a = 0.6 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(1.14, 1.83, 1.99), lado = 1, a = 0.6, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-1.14, 1.82, 1.98), lado = -1, a = 0.6, d = 1 },
} }
J.tucano = { tam = Vector3.new(4.98, 4.62, 5.24), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Blades", j = "spin", pai = 0, hub = Vector3.new(2.30, 0.48, -0.90), lado = 0 },
	{ n = "AsaL", j = "asinha", pai = 0, hub = Vector3.new(1.49, 2.14, 0.20), lado = 1 },
	{ n = "AsaR", j = "asinha", pai = 0, hub = Vector3.new(-1.49, 2.14, 0.19), lado = -1 },
	{ n = "Bico", j = "bico", pai = 0, hub = Vector3.new(0.00, 2.30, -1.36), lado = 0, a = 9 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.43, 0.47, -0.18), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.43, 0.47, -0.18), lado = -1 },
} }
J.ursoisopor = { tam = Vector3.new(5.27, 3.46, 2.86), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "tampa", pai = 0, hub = Vector3.new(0.00, 3.00, 1.30), lado = 0, a = 8 },
	{ n = "Latas", j = "boia", pai = 0, hub = Vector3.new(0.52, 2.56, -0.20), lado = 0, a = 0.05 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.55, 2.20, -0.10), lado = 1, a = 0.7 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.55, 2.20, -0.10), lado = -1, a = 0.7 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.85, 0.73, -0.10), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.85, 0.73, -0.10), lado = -1 },
} }
J.urubu = { tam = Vector3.new(3.72, 5.90, 4.44), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Pescoco", j = "cobra", pai = 0, hub = Vector3.new(0.00, 3.60, 0.10), lado = 0, a = 6 },
	{ n = "Head", j = "cabeca", pai = 1, hub = Vector3.new(0.00, 4.55, -0.10), lado = 0, a = 1.2 },
	{ n = "AsaL", j = "asinha", pai = 0, hub = Vector3.new(1.00, 3.45, 0.25), lado = 1, a = 0.6 },
	{ n = "AsaR", j = "asinha", pai = 0, hub = Vector3.new(-1.00, 3.45, 0.25), lado = -1, a = 0.6 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.54, 0.94, 0.09), lado = 1, a = 0.8 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.54, 0.94, 0.09), lado = -1, a = 0.8 },
} }
J.vagalume = { tam = Vector3.new(2.91, 5.48, 2.70), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.60, 0.10), lado = 0, a = 0.6 },
	{ n = "WingL", j = "wingL", pai = 1, hub = Vector3.new(0.60, 4.00, 0.60), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 1, hub = Vector3.new(-0.60, 4.00, 0.60), lado = -1 },
	{ n = "AntenaL", j = "antena", pai = 1, hub = Vector3.new(0.41, 4.36, -0.61), lado = 1 },
	{ n = "AntenaR", j = "antena", pai = 1, hub = Vector3.new(-0.42, 4.37, -0.61), lado = -1 },
	{ n = "BracoL", j = "braco", pai = 1, hub = Vector3.new(1.08, 2.90, -0.60), lado = 1 },
	{ n = "BracoR", j = "braco", pai = 1, hub = Vector3.new(-1.08, 2.90, -0.60), lado = -1 },
	{ n = "PernaL", j = "balanga", pai = 0, hub = Vector3.new(0.76, 0.64, -0.08), lado = 1, a = 20 },
	{ n = "PernaR", j = "balanga", pai = 0, hub = Vector3.new(-0.76, 0.65, -0.07), lado = -1, a = 20 },
} }
J.ventilador = { tam = Vector3.new(4.06, 3.80, 3.86), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Blades", j = "spin", pai = 0, hub = Vector3.new(0.00, 4.20, 0.00), lado = 0 },
	{ n = "Tontas", j = "tontas", pai = 0, hub = Vector3.new(0.00, 3.40, 0.00), lado = 0 },
} }
return J

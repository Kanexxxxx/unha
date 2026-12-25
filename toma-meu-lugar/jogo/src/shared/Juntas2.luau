--!strict
-- GERADO por ferramentas-teste/esculpir/gen_juntas.py. Folha 2 de 3; quem junta é o Juntas.luau.
export type Peca = { n: string, j: string, pai: number, hub: Vector3, lado: number, a: number?, b: number?, d: number? }
export type Bicho = { tam: Vector3, olho: { number }, cab: number, pecas: { Peca } }
local J: { [string]: Bicho } = {}
J.loboguara = { tam = Vector3.new(2.91, 7.31, 5.21), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 4.20, -0.45), lado = 0 },
	{ n = "OrelhaL", j = "orelha", pai = 1, hub = Vector3.new(0.75, 5.80, -0.60), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 1, hub = Vector3.new(-0.75, 5.80, -0.60), lado = -1 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(0.52, 3.00, -0.35), lado = 0, d = 0 },
	{ n = "CanelaFL", j = "canela", pai = 4, hub = Vector3.new(0.60, 1.60, -0.23), lado = 0, d = 0 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-0.52, 3.00, -0.35), lado = 0, d = 0 },
	{ n = "CanelaFR", j = "canela", pai = 6, hub = Vector3.new(-0.60, 1.60, -0.23), lado = 0, d = 0 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(0.52, 3.00, 1.70), lado = 0, d = 1 },
	{ n = "CanelaTL", j = "canela", pai = 8, hub = Vector3.new(0.60, 1.60, 1.82), lado = 0, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-0.52, 3.00, 1.70), lado = 0, d = 1 },
	{ n = "CanelaTR", j = "canela", pai = 10, hub = Vector3.new(-0.60, 1.60, 1.82), lado = 0, d = 1 },
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 3.40, 1.95), lado = 0 },
	{ n = "Pisca", j = "rosto", pai = 1, hub = Vector3.new(0.00, 5.31, -1.70), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 1, hub = Vector3.new(0.00, 5.31, -1.70), lado = 0 },
} }
J.lua = { tam = Vector3.new(3.82, 5.93, 1.90), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Rato", j = "espia", pai = 0, hub = Vector3.new(-1.35, 2.40, 0.00), lado = 0, a = 0.1, b = 9 },
	{ n = "Touca", j = "antena", pai = 0, hub = Vector3.new(0.00, 5.00, 0.00), lado = 0, a = 6 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(2.20, 2.00, -0.20), lado = 1, a = 0.6 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.55, 1.90, -0.20), lado = -1, a = 0.6 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.06, 2.18, -0.60), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.06, 2.18, -0.60), lado = 0 },
} }
J.mandacaru = { tam = Vector3.new(5.58, 5.77, 2.54), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Chapeu", j = "chapeu", pai = 0, hub = Vector3.new(0.00, 5.00, 0.05), lado = 0, a = 5 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(0.95, 2.35, 0.00), lado = 1, a = 0.8 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-0.95, 2.35, 0.00), lado = -1, a = 0.8 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.52, 0.60, 0.00), lado = 1, d = 0 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.52, 0.60, 0.00), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(-0.04, 3.27, -0.96), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(-0.04, 3.27, -0.96), lado = 0 },
} }
J.mapinguari = { tam = Vector3.new(7.84, 7.92, 4.78), olho = { 2 }, cab = 2, pecas = {
	{ n = "Lingua", j = "lingua", pai = 0, hub = Vector3.new(0.00, 1.90, -0.50), lado = 0, a = 9 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 4.90, -0.20), lado = 0, a = 0.8 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.70, 4.30, 0.10), lado = 1, a = 0.7 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.70, 4.30, 0.10), lado = -1, a = 0.7 },
	{ n = "PernaL", j = "perna", pai = 0, hub = Vector3.new(0.88, 0.97, 0.25), lado = 1, a = 0.5 },
	{ n = "PernaR", j = "perna", pai = 0, hub = Vector3.new(-0.87, 1.01, 0.24), lado = -1, a = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 2, hub = Vector3.new(0.00, 5.57, -1.10), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 2, hub = Vector3.new(0.00, 5.57, -1.10), lado = 0 },
} }
J.mariposa = { tam = Vector3.new(4.27, 5.74, 2.57), olho = { 3, 3 }, cab = 3, pecas = {
	{ n = "WingL", j = "wingL", pai = 0, hub = Vector3.new(0.56, 2.95, 0.52), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 0, hub = Vector3.new(-0.54, 2.96, 0.51), lado = -1 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.50, -0.05), lado = 0 },
	{ n = "AntenaL", j = "antena", pai = 3, hub = Vector3.new(0.50, 5.04, -0.45), lado = 1, a = 11 },
	{ n = "AntenaR", j = "antena", pai = 3, hub = Vector3.new(-0.53, 5.05, -0.46), lado = -1, a = 11 },
	{ n = "Pisca", j = "rosto", pai = 3, hub = Vector3.new(0.00, 4.04, -1.00), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 3, hub = Vector3.new(0.00, 4.04, -1.00), lado = 0 },
} }
J.maritaca = { tam = Vector3.new(2.64, 5.27, 4.44), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.00, 0.00), lado = 0 },
	{ n = "Bobes", j = "antena", pai = 1, hub = Vector3.new(0.00, 4.80, 0.10), lado = 0, a = 4 },
	{ n = "Cauda", j = "rabinho", pai = 0, hub = Vector3.new(0.00, 1.00, 0.90), lado = 0, a = 12 },
	{ n = "AsaL", j = "braco", pai = 0, hub = Vector3.new(1.00, 2.60, 0.05), lado = 1 },
	{ n = "AsaR", j = "braco", pai = 0, hub = Vector3.new(-1.00, 2.60, 0.05), lado = -1 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.50, 0.55, 0.00), lado = 1, d = 0 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.50, 0.55, 0.00), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 1, hub = Vector3.new(0.10, 4.12, -1.13), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 1, hub = Vector3.new(0.10, 4.12, -1.13), lado = 0 },
} }
J.melancia = { tam = Vector3.new(6.20, 3.69, 1.70), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Chapeu", j = "chapeu", pai = 0, hub = Vector3.new(0.20, 3.60, 0.00), lado = 0, a = 6 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.85, 2.45, 0.00), lado = 1 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.85, 2.45, 0.00), lado = -1 },
	{ n = "PernaL", j = "pe", pai = 0, hub = Vector3.new(0.62, 1.20, 0.00), lado = 1, d = 0 },
	{ n = "PernaR", j = "pe", pai = 0, hub = Vector3.new(-0.62, 1.20, 0.00), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.01, 2.79, -0.95), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.01, 2.79, -0.95), lado = 0 },
} }
J.morcego = { tam = Vector3.new(2.90, 5.17, 4.00), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "WingL", j = "wingL", pai = 0, hub = Vector3.new(1.15, 3.00, 0.30), lado = 1 },
	{ n = "WingR", j = "wingR", pai = 0, hub = Vector3.new(-1.15, 3.00, 0.30), lado = -1 },
	{ n = "OrelhaL", j = "orelha", pai = 0, hub = Vector3.new(0.67, 3.28, 0.04), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 0, hub = Vector3.new(-0.67, 3.28, 0.04), lado = -1 },
	{ n = "PeL", j = "balanga", pai = 0, hub = Vector3.new(0.40, 1.17, -0.14), lado = 1, a = 18 },
	{ n = "PeR", j = "balanga", pai = 0, hub = Vector3.new(-0.40, 1.17, -0.15), lado = -1, a = 18 },
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(-0.01, 1.53, 0.86), lado = 0, a = 1.2 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.00, 2.94, -1.09), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.00, 2.94, -1.09), lado = 0 },
} }
J.morsa = { tam = Vector3.new(5.41, 6.00, 6.77), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.70, -0.20), lado = 0, a = 0.8 },
	{ n = "Pompom", j = "antena", pai = 1, hub = Vector3.new(0.00, 5.30, -0.45), lado = 0, a = 12 },
	{ n = "Presas", j = "pendulo", pai = 1, hub = Vector3.new(0.00, 2.60, -2.00), lado = 0, a = 3 },
	{ n = "BracoL", j = "perna", pai = 0, hub = Vector3.new(1.23, 1.85, -0.13), lado = 1, a = 0.6 },
	{ n = "BracoR", j = "perna", pai = 0, hub = Vector3.new(-1.23, 1.84, -0.13), lado = -1, a = 0.6 },
	{ n = "Cauda", j = "bate", pai = 0, hub = Vector3.new(0.00, 0.90, 3.20), lado = 0, a = 12 },
	{ n = "Pisca", j = "rosto", pai = 1, hub = Vector3.new(0.00, 3.76, -1.75), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 1, hub = Vector3.new(0.00, 3.76, -1.75), lado = 0 },
} }
J.mula = { tam = Vector3.new(2.70, 6.86, 5.82), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 4.20, -1.30), lado = 0, a = 0.8 },
	{ n = "ChamaL", j = "chama", pai = 1, hub = Vector3.new(0.56, 5.83, -1.34), lado = 1 },
	{ n = "ChamaR", j = "chama", pai = 1, hub = Vector3.new(-0.57, 5.84, -1.33), lado = -1, d = 0.5 },
	{ n = "ChamaC", j = "chama", pai = 1, hub = Vector3.new(-0.06, 5.70, -1.39), lado = 0, d = 0.3 },
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 3.30, 2.50), lado = 0 },
	{ n = "PernaFL", j = "perna", pai = 0, hub = Vector3.new(0.62, 2.40, -0.60), lado = 0 },
	{ n = "PernaFR", j = "perna", pai = 0, hub = Vector3.new(-0.62, 2.40, -0.60), lado = 0 },
	{ n = "PernaTL", j = "perna", pai = 0, hub = Vector3.new(0.62, 2.40, 1.95), lado = 0, d = 1 },
	{ n = "PernaTR", j = "perna", pai = 0, hub = Vector3.new(-0.62, 2.40, 1.95), lado = 0, d = 1 },
	{ n = "Pisca", j = "rosto", pai = 1, hub = Vector3.new(0.08, 5.41, -2.31), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 1, hub = Vector3.new(0.08, 5.41, -2.31), lado = 0 },
} }
J.nuvem = { tam = Vector3.new(5.55, 5.23, 6.30), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Gota1", j = "pinga", pai = 0, hub = Vector3.new(-0.95, 1.20, -0.35), lado = 0, a = 0.9, d = 0 },
	{ n = "Gota2", j = "pinga", pai = 0, hub = Vector3.new(0.00, 1.20, -0.60), lado = 0, a = 0.9, d = 0.21 },
	{ n = "Gota3", j = "pinga", pai = 0, hub = Vector3.new(0.95, 1.20, -0.30), lado = 0, a = 0.9, d = 0.42 },
	{ n = "Gota4", j = "pinga", pai = 0, hub = Vector3.new(-0.45, 1.20, 0.40), lado = 0, a = 0.9, d = 0.63 },
	{ n = "Gota5", j = "pinga", pai = 0, hub = Vector3.new(0.50, 1.20, 0.50), lado = 0, a = 0.9, d = 0.84 },
	{ n = "Poca", j = "pulsa", pai = 0, hub = Vector3.new(0.00, 0.10, 0.00), lado = 0, a = 0.05 },
	{ n = "Arco", j = "espia", pai = 0, hub = Vector3.new(0.95, 3.20, 0.85), lado = 0, a = 0.5, b = 0 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.80, 2.45, -0.10), lado = 1, a = 0.6 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.80, 2.45, -0.10), lado = -1, a = 0.6 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.08, 3.01, -1.39), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.08, 3.01, -1.39), lado = 0 },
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
	{ n = "Pisca", j = "rosto", pai = 2, hub = Vector3.new(0.00, 3.35, -2.36), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 2, hub = Vector3.new(0.00, 3.35, -2.36), lado = 0 },
} }
J.orelhao = { tam = Vector3.new(4.18, 4.55, 3.46), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Teclado", j = "pulsa", pai = 0, hub = Vector3.new(0.00, 1.20, -0.70), lado = 0, a = 0.02 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.50, 2.10, 0.10), lado = 1 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.50, 2.10, 0.10), lado = -1 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.50, 0.50, 0.10), lado = 1, d = 0 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.50, 0.50, 0.10), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.00, 3.00, -0.57), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.00, 3.00, -0.57), lado = 0 },
} }
J.ourico = { tam = Vector3.new(4.34, 5.41, 4.08), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Espinho", j = "pulsa", pai = 0, hub = Vector3.new(0.00, 2.70, 0.10), lado = 0, a = 0.018 },
	{ n = "Petisco1", j = "antena", pai = 1, hub = Vector3.new(0.00, 3.40, 0.50), lado = 0, a = 2.7, d = 1.7 },
	{ n = "Petisco2", j = "antena", pai = 1, hub = Vector3.new(0.00, 3.40, 0.50), lado = 0, a = 3.2, d = 3.4 },
	{ n = "Petisco3", j = "antena", pai = 1, hub = Vector3.new(0.00, 3.40, 0.50), lado = 0, a = 3.7, d = 5.1 },
	{ n = "Azeitona", j = "mastiga", pai = 0, hub = Vector3.new(0.00, 1.75, -1.00), lado = 0, a = 5 },
	{ n = "OrelhaL", j = "orelha", pai = 0, hub = Vector3.new(1.05, 3.35, -0.30), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 0, hub = Vector3.new(-1.05, 3.35, -0.30), lado = -1 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.00, 2.00, -0.45), lado = 1, a = 0.35 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.00, 2.00, -0.45), lado = -1, a = 0.35 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.62, 0.60, -0.10), lado = 1, d = 0 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.62, 0.60, -0.10), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.00, 3.06, -1.21), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.00, 3.06, -1.21), lado = 0 },
} }
J.panela = { tam = Vector3.new(5.90, 3.15, 3.69), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Tampa", j = "tampa", pai = 0, hub = Vector3.new(0.00, 2.90, 1.60), lado = 0, a = 8 },
	{ n = "Valve", j = "valve", pai = 1, hub = Vector3.new(0.00, 3.75, 0.00), lado = 0 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.85, 2.00, -0.20), lado = 1, a = 0.6 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.85, 2.00, -0.20), lado = -1, a = 0.6 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.95, 0.50, -0.40), lado = 1, d = 0 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.95, 0.50, -0.40), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.00, 1.87, -1.58), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.00, 1.87, -1.58), lado = 0 },
} }
J.paodequeijo = { tam = Vector3.new(4.20, 3.66, 3.89), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Topo", j = "tampa", pai = 0, hub = Vector3.new(0.00, 2.70, 1.20), lado = 0, a = 9 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.80, 1.70, -0.40), lado = 1, a = 0.7 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.80, 1.70, -0.40), lado = -1, a = 0.7 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.80, 0.50, -0.10), lado = 1, d = 0 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.80, 0.50, -0.10), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.00, 1.87, -1.67), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.00, 1.87, -1.67), lado = 0 },
} }
J.pastel = { tam = Vector3.new(4.70, 4.83, 2.64), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Vento", j = "pulsa", pai = 0, hub = Vector3.new(2.10, 2.90, 0.00), lado = 0, a = 0.14 },
	{ n = "Borda", j = "saia", pai = 0, hub = Vector3.new(0.00, 0.75, -0.95), lado = 0, a = 6 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.95, 1.65, 0.00), lado = 1, a = 0.8 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.95, 1.65, 0.00), lado = -1, a = 0.8 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.70, 0.70, 0.00), lado = 1, d = 0 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.70, 0.70, 0.00), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.00, 2.13, -1.08), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.00, 2.13, -1.08), lado = 0 },
} }
J.peixeboi = { tam = Vector3.new(5.07, 6.23, 5.66), olho = { 4, 4 }, cab = 4, pecas = {
	{ n = "NadL", j = "braco", pai = 0, hub = Vector3.new(1.30, 2.50, -0.30), lado = 1 },
	{ n = "NadR", j = "braco", pai = 0, hub = Vector3.new(-1.30, 2.50, -0.30), lado = -1 },
	{ n = "Tail", j = "bate", pai = 0, hub = Vector3.new(0.00, 1.00, 1.00), lado = 0, a = 8 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.90, 0.10), lado = 0, a = 0.7 },
	{ n = "Barco", j = "equilibra", pai = 4, hub = Vector3.new(0.00, 4.95, 0.05), lado = 0, a = 7 },
	{ n = "Peixe", j = "antena", pai = 0, hub = Vector3.new(-0.72, 1.70, -1.20), lado = 0, a = 9 },
	{ n = "Pisca", j = "rosto", pai = 4, hub = Vector3.new(0.00, 3.78, -1.28), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 4, hub = Vector3.new(0.00, 3.78, -1.28), lado = 0 },
} }
J.picole = { tam = Vector3.new(3.00, 5.15, 2.88), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Gorro", j = "chapeu", pai = 0, hub = Vector3.new(0.00, 4.70, 0.00), lado = 0, a = 4 },
	{ n = "Pompom", j = "antena", pai = 1, hub = Vector3.new(0.05, 5.50, 0.00), lado = 0, a = 16 },
	{ n = "BracoL", j = "mastiga", pai = 0, hub = Vector3.new(1.40, 2.45, -0.10), lado = 1, a = 5 },
	{ n = "BracoR", j = "mastiga", pai = 0, hub = Vector3.new(-1.40, 2.45, -0.10), lado = -1, a = 5 },
	{ n = "Manta", j = "saia", pai = 0, hub = Vector3.new(0.00, 2.20, 0.00), lado = 0, a = 3 },
	{ n = "Poca", j = "pulsa", pai = 0, hub = Vector3.new(0.00, 0.05, 0.00), lado = 0, a = 0.05 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.00, 3.59, -0.89), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.00, 3.59, -0.89), lado = 0 },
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
	{ n = "Pisca", j = "rosto", pai = 1, hub = Vector3.new(0.00, 3.95, -1.22), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 1, hub = Vector3.new(0.00, 3.95, -1.22), lado = 0 },
} }
J.piranha = { tam = Vector3.new(4.24, 4.84, 5.22), olho = { 0, 0 }, cab = 0, pecas = {
	{ n = "Crista", j = "crista", pai = 0, hub = Vector3.new(0.00, 3.70, 0.40), lado = 0, a = 8 },
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 2.50, 1.90), lado = 0, a = 1.4 },
	{ n = "NadadeiraL", j = "asinha", pai = 0, hub = Vector3.new(1.40, 2.00, 0.10), lado = 1 },
	{ n = "NadadeiraR", j = "asinha", pai = 0, hub = Vector3.new(-1.40, 2.00, 0.10), lado = -1 },
	{ n = "PernaL", j = "pe", pai = 0, hub = Vector3.new(0.70, 0.95, 0.00), lado = 1, d = 0 },
	{ n = "PernaR", j = "pe", pai = 0, hub = Vector3.new(-0.70, 0.95, 0.00), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.00, 2.89, -1.11), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.00, 2.89, -1.11), lado = 0 },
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
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.00, 3.91, -1.20), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.00, 3.91, -1.20), lado = 0 },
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
	{ n = "Pisca", j = "rosto", pai = 0, hub = Vector3.new(0.00, 2.20, -1.90), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 0, hub = Vector3.new(0.00, 2.20, -1.90), lado = 0 },
} }
J.potefeijao = { tam = Vector3.new(4.42, 5.54, 3.77), olho = { 2, 2 }, cab = 0, pecas = {
	{ n = "Tampa", j = "tampa", pai = 0, hub = Vector3.new(0.00, 3.20, 1.45), lado = 0, a = 12 },
	{ n = "Feijoes", j = "boia", pai = 0, hub = Vector3.new(0.00, 3.00, 0.00), lado = 0, a = 0.09 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(1.85, 2.10, -0.20), lado = 1, a = 0.7 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-1.85, 2.10, -0.20), lado = -1, a = 0.7 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.95, 0.50, -0.20), lado = 1, d = 0 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.95, 0.50, -0.20), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 2, hub = Vector3.new(0.00, 3.46, -1.34), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 2, hub = Vector3.new(0.00, 3.46, -1.34), lado = 0 },
} }
J.preguica = { tam = Vector3.new(4.18, 5.55, 4.00), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.70, 0.00), lado = 0, a = 0.8 },
	{ n = "Abraco", j = "abraca", pai = 0, hub = Vector3.new(0.00, 2.20, -0.10), lado = 0, a = 1 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.71, 0.64, -0.01), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.74, 0.63, 0.01), lado = -1 },
	{ n = "Pisca", j = "rosto", pai = 1, hub = Vector3.new(0.00, 3.47, -1.17), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 1, hub = Vector3.new(0.00, 3.47, -1.17), lado = 0 },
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
	{ n = "Pisca", j = "rosto", pai = 2, hub = Vector3.new(0.00, 3.53, -1.30), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 2, hub = Vector3.new(0.00, 3.53, -1.30), lado = 0 },
} }
J.queroquero = { tam = Vector3.new(3.04, 5.95, 4.00), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 3.10, 0.00), lado = 0, a = 1.1 },
	{ n = "Topete", j = "crista", pai = 1, hub = Vector3.new(0.00, 5.00, 0.20), lado = 0, a = 9 },
	{ n = "Cauda", j = "rabinho", pai = 0, hub = Vector3.new(0.00, 1.90, 1.10), lado = 0, a = 12 },
	{ n = "AsaL", j = "braco", pai = 0, hub = Vector3.new(1.00, 2.85, 0.10), lado = 1 },
	{ n = "AsaR", j = "braco", pai = 0, hub = Vector3.new(-1.00, 2.85, 0.10), lado = -1 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.48, 1.10, 0.10), lado = 1, d = 0 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.48, 1.10, 0.10), lado = -1, d = 0.5 },
	{ n = "Pisca", j = "rosto", pai = 1, hub = Vector3.new(0.00, 4.29, -0.98), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 1, hub = Vector3.new(0.00, 4.29, -0.98), lado = 0 },
} }
J.rasgamortalha = { tam = Vector3.new(4.64, 6.74, 3.89), olho = { 1, 1 }, cab = 1, pecas = {
	{ n = "Head", j = "coruja", pai = 0, hub = Vector3.new(0.00, 4.20, -0.05), lado = 0 },
	{ n = "OrelhaL", j = "orelha", pai = 1, hub = Vector3.new(0.81, 5.63, -0.10), lado = 1 },
	{ n = "OrelhaR", j = "orelha", pai = 1, hub = Vector3.new(-0.80, 5.63, -0.10), lado = -1 },
	{ n = "Tesoura", j = "pendulo", pai = 0, hub = Vector3.new(0.00, 3.30, -1.45), lado = 0, a = 13 },
	{ n = "Capa", j = "capa", pai = 0, hub = Vector3.new(0.00, 3.70, 0.40), lado = 0, a = 3 },
	{ n = "PeL", j = "pe", pai = 0, hub = Vector3.new(0.58, 0.96, -0.15), lado = 1 },
	{ n = "PeR", j = "pe", pai = 0, hub = Vector3.new(-0.59, 0.97, -0.15), lado = -1 },
	{ n = "Pisca", j = "rosto", pai = 1, hub = Vector3.new(0.00, 4.78, -1.31), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 1, hub = Vector3.new(0.00, 4.78, -1.31), lado = 0 },
} }
J.saci = { tam = Vector3.new(3.67, 5.99, 2.72), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Swirl", j = "swirl", pai = 0, hub = Vector3.new(0.00, 0.70, 0.00), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.85, 0.00), lado = 0 },
	{ n = "Gorro", j = "antena", pai = 2, hub = Vector3.new(0.00, 4.60, 0.10), lado = 0, a = 7 },
	{ n = "BracoL", j = "braco", pai = 0, hub = Vector3.new(0.80, 2.65, 0.00), lado = 1 },
	{ n = "BracoR", j = "braco", pai = 0, hub = Vector3.new(-0.80, 2.65, 0.00), lado = -1 },
	{ n = "Perna", j = "pula", pai = 0, hub = Vector3.new(0.00, 1.25, 0.00), lado = 0 },
	{ n = "Pisca", j = "rosto", pai = 2, hub = Vector3.new(0.00, 3.97, -1.05), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 2, hub = Vector3.new(0.00, 3.97, -1.05), lado = 0 },
} }
J.sagui = { tam = Vector3.new(4.89, 4.66, 2.71), olho = { 2, 2 }, cab = 2, pecas = {
	{ n = "Tail", j = "rabo", pai = 0, hub = Vector3.new(0.00, 0.90, 0.85), lado = 0 },
	{ n = "Head", j = "cabeca", pai = 0, hub = Vector3.new(0.00, 2.20, 0.00), lado = 0, a = 1.4 },
	{ n = "TufoL", j = "orelha", pai = 2, hub = Vector3.new(1.13, 3.34, -0.06), lado = 1, a = 0.8 },
	{ n = "TufoR", j = "orelha", pai = 2, hub = Vector3.new(-1.12, 3.35, -0.05), lado = -1, a = 0.8 },
	{ n = "Banana", j = "mastiga", pai = 0, hub = Vector3.new(-0.80, 1.30, -0.60), lado = 0, a = 7 },
	{ n = "PernaL", j = "pe", pai = 0, hub = Vector3.new(0.51, 0.81, 0.12), lado = 1 },
	{ n = "PernaR", j = "pe", pai = 0, hub = Vector3.new(-0.51, 0.80, 0.12), lado = -1 },
	{ n = "Pisca", j = "rosto", pai = 2, hub = Vector3.new(0.03, 3.13, -1.16), lado = 0 },
	{ n = "Feliz", j = "rosto", pai = 2, hub = Vector3.new(0.03, 3.13, -1.16), lado = 0 },
} }
return J

--!strict
-- GERADO por ferramentas-teste/esculpir/olhos_gente.py: olhos dos moradores (tamanho 1, cara para -Z).
export type Olho = { p: Vector3, n: Vector3, w: number, h: number, c: Color3 }
local olhos: { [string]: { Olho } } = {
	assobio = { { p = Vector3.new(-0.340, 4.550, -0.868), n = Vector3.new(-0.388, 0.081, -0.918), w = 0.215, h = 0.250, c = Color3.new(0.503, 0.369, 0.246) }, { p = Vector3.new(0.340, 4.550, -0.868), n = Vector3.new(0.388, 0.081, -0.918), w = 0.215, h = 0.250, c = Color3.new(0.503, 0.369, 0.246) } },
	astro = { { p = Vector3.new(-0.350, 4.360, -0.763), n = Vector3.new(-0.416, 0.047, -0.908), w = 0.284, h = 0.330, c = Color3.new(0.867, 0.659, 0.520) }, { p = Vector3.new(0.350, 4.360, -0.763), n = Vector3.new(0.416, 0.047, -0.908), w = 0.284, h = 0.330, c = Color3.new(0.874, 0.761, 0.710) } },
	caldo = { { p = Vector3.new(-0.400, 3.990, -0.880), n = Vector3.new(-0.334, 0.161, -0.929), w = 0.232, h = 0.270, c = Color3.new(0.424, 0.326, 0.524) }, { p = Vector3.new(0.400, 3.990, -0.880), n = Vector3.new(0.334, 0.161, -0.929), w = 0.232, h = 0.270, c = Color3.new(0.424, 0.326, 0.524) } },
	chica = { { p = Vector3.new(-0.400, 3.820, -0.864), n = Vector3.new(-0.352, 0.103, -0.930), w = 0.241, h = 0.280, c = Color3.new(0.830, 0.596, 0.146) }, { p = Vector3.new(0.400, 3.820, -0.864), n = Vector3.new(0.352, 0.103, -0.930), w = 0.241, h = 0.280, c = Color3.new(0.830, 0.596, 0.146) } },
	dirce = { { p = Vector3.new(-0.380, 3.860, -0.860), n = Vector3.new(-0.376, -0.140, -0.916), w = 0.267, h = 0.310, c = Color3.new(0.478, 0.258, 0.169) }, { p = Vector3.new(0.380, 3.860, -0.860), n = Vector3.new(0.376, -0.140, -0.916), w = 0.267, h = 0.310, c = Color3.new(0.478, 0.258, 0.169) } },
	genaro = { { p = Vector3.new(-0.400, 3.980, -0.840), n = Vector3.new(-0.386, 0.060, -0.920), w = 0.310, h = 0.360, c = Color3.new(0.790, 0.509, 0.188) } },
	lume = { { p = Vector3.new(-0.400, 3.600, -0.868), n = Vector3.new(-0.367, 0.035, -0.930), w = 0.318, h = 0.370, c = Color3.new(0.613, 0.379, 0.226) }, { p = Vector3.new(0.400, 3.600, -0.868), n = Vector3.new(0.367, 0.035, -0.930), w = 0.318, h = 0.370, c = Color3.new(0.609, 0.377, 0.226) } },
	nevinha = { { p = Vector3.new(-0.400, 3.740, -0.881), n = Vector3.new(-0.358, 0.034, -0.933), w = 0.292, h = 0.340, c = Color3.new(0.515, 0.735, 0.825) }, { p = Vector3.new(0.400, 3.740, -0.881), n = Vector3.new(0.358, 0.034, -0.933), w = 0.292, h = 0.340, c = Color3.new(0.515, 0.735, 0.825) } },
	severino = { { p = Vector3.new(-0.360, 4.020, -0.789), n = Vector3.new(-0.385, 0.045, -0.922), w = 0.258, h = 0.240, c = Color3.new(0.847, 0.822, 0.757) }, { p = Vector3.new(0.360, 4.020, -0.789), n = Vector3.new(0.385, 0.045, -0.922), w = 0.258, h = 0.240, c = Color3.new(0.847, 0.822, 0.757) } },
	tiao = { { p = Vector3.new(-0.400, 3.780, -0.842), n = Vector3.new(-0.359, 0.085, -0.929), w = 0.249, h = 0.290, c = Color3.new(0.345, 0.646, 0.563) }, { p = Vector3.new(0.400, 3.780, -0.842), n = Vector3.new(0.359, 0.085, -0.929), w = 0.249, h = 0.290, c = Color3.new(0.345, 0.646, 0.563) } },
	toninho = { { p = Vector3.new(-0.400, 3.400, -0.854), n = Vector3.new(-0.378, 0.036, -0.925), w = 0.301, h = 0.350, c = Color3.new(0.733, 0.507, 0.355) }, { p = Vector3.new(0.400, 3.400, -0.854), n = Vector3.new(0.378, 0.036, -0.925), w = 0.301, h = 0.350, c = Color3.new(0.733, 0.507, 0.355) } },
	zefa = { { p = Vector3.new(-0.380, 3.740, -0.882), n = Vector3.new(-0.360, 0.047, -0.932), w = 0.258, h = 0.300, c = Color3.new(0.604, 0.380, 0.243) }, { p = Vector3.new(0.380, 3.740, -0.882), n = Vector3.new(0.360, 0.047, -0.932), w = 0.258, h = 0.300, c = Color3.new(0.604, 0.380, 0.243) } },
}

return olhos

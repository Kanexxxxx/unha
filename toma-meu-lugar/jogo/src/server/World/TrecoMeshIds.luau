--!strict
-- GERADO por ferramentas (mesh/gen_luau.py). Não editar à mão.
-- Modelos esculpidos (malha lisa + rosto pintado na textura) enviados para a conta dona do jogo.
-- size/center em studs, no espaço do Treco (base em y = 0, cara para -Z).

export type Entry = { model: number, image: number, size: Vector3, center: Vector3 }

local M = {}
M.rot = CFrame.Angles(math.rad(0), math.rad(180), math.rad(0))
M.list = {} :: { [string]: Entry }
M.hubs = {} :: { [string]: { [string]: Vector3 } }
M.list["boto"] = { model = 79550600922469, image = 0, size = Vector3.new(3.945, 4.494, 4.728), center = Vector3.new(-0.001, 2.309, -0.621) }
M.list["brigadeiro"] = { model = 71287821344004, image = 0, size = Vector3.new(3.746, 5.512, 3.678), center = Vector3.new(0.002, 3.056, -0.001) }
M.list["caixadagua"] = { model = 136384431424279, image = 0, size = Vector3.new(4.694, 4.366, 3.997), center = Vector3.new(0.351, 2.164, -0.001) }
M.list["calhambeque"] = { model = 79014027460087, image = 0, size = Vector3.new(4.648, 3.950, 5.449), center = Vector3.new(0.074, 1.975, 0.125) }
M.list["capivara"] = { model = 102698643937834, image = 0, size = Vector3.new(3.697, 5.104, 5.343), center = Vector3.new(0.000, 2.553, -0.172) }
M.list["chinelo"] = { model = 73955574276665, image = 0, size = Vector3.new(3.477, 5.049, 1.561), center = Vector3.new(-0.001, 3.033, -0.070) }
M.list["chinelo__Hair"] = { model = 85078357082949, image = 0, size = Vector3.new(5.789, 1.598, 0.495), center = Vector3.new(0.000, 4.023, 0.590) }
M.list["coxinha"] = { model = 113020845811179, image = 0, size = Vector3.new(3.696, 5.291, 3.598), center = Vector3.new(0.000, 2.626, 0.001) }
M.list["curupira"] = { model = 120568361854610, image = 0, size = Vector3.new(3.306, 4.848, 2.499), center = Vector3.new(0.067, 2.425, 0.000) }
M.list["curupira__Hair"] = { model = 83817359961221, image = 0, size = Vector3.new(2.447, 2.109, 2.297), center = Vector3.new(0.045, 4.894, 0.150) }
M.list["galinha"] = { model = 102138565652305, image = 0, size = Vector3.new(4.045, 4.426, 4.249), center = Vector3.new(0.001, 2.266, -0.167) }
M.list["gamba_head"] = { model = 129148304367903, image = 0, size = Vector3.new(3.070, 3.610, 3.719), center = Vector3.new(0.001, 1.005, -0.335) }
M.list["mula"] = { model = 96394281422502, image = 0, size = Vector3.new(2.698, 6.855, 5.824), center = Vector3.new(0.000, 3.421, 0.014) }
M.list["orelhao"] = { model = 120002184271839, image = 0, size = Vector3.new(4.178, 4.552, 3.460), center = Vector3.new(0.339, 2.273, -0.181) }
M.list["panela"] = { model = 72665357730004, image = 0, size = Vector3.new(5.898, 3.150, 3.693), center = Vector3.new(-0.310, 1.825, 0.002) }
M.list["panela__Valve"] = { model = 129865895856695, image = 0, size = Vector3.new(0.600, 0.930, 0.600), center = Vector3.new(0.000, 3.715, 0.000) }
M.list["paodequeijo"] = { model = 90274165854951, image = 0, size = Vector3.new(4.198, 3.657, 3.894), center = Vector3.new(0.001, 1.841, 0.000) }
M.list["saci"] = { model = 134529977728215, image = 0, size = Vector3.new(3.674, 5.994, 2.715), center = Vector3.new(0.138, 2.999, 0.080) }
M.list["saci__Swirl"] = { model = 135307331190195, image = 0, size = Vector3.new(3.042, 1.389, 3.033), center = Vector3.new(0.003, 0.856, -0.004) }
M.list["tucano"] = { model = 88232620937470, image = 0, size = Vector3.new(4.982, 4.619, 5.236), center = Vector3.new(0.609, 2.309, -1.120) }
M.list["tucano__Blades"] = { model = 116484263071493, image = 0, size = Vector3.new(1.300, 0.080, 1.300), center = Vector3.new(2.300, 0.460, -0.900) }
M.list["ventilador"] = { model = 93503976571818, image = 0, size = Vector3.new(4.055, 3.799, 3.863), center = Vector3.new(0.121, 2.251, -0.184) }
M.list["ventilador__Blades"] = { model = 110013872042735, image = 0, size = Vector3.new(6.490, 0.442, 6.483), center = Vector3.new(-0.004, 4.200, 0.000) }
M.hubs["chinelo"] = { Hair = Vector3.new(0.000, 3.525, 0.579) }
M.hubs["ventilador"] = { Blades = Vector3.new(0.000, 4.200, 0.000) }
M.hubs["panela"] = { Valve = Vector3.new(0.000, 3.550, 0.000) }
M.hubs["tucano"] = { Blades = Vector3.new(2.300, 0.480, -0.900) }
M.hubs["saci"] = { Swirl = Vector3.new(0.000, 1.200, 0.000) }
M.hubs["curupira"] = { Hair = Vector3.new(0.000, 4.600, 0.000) }

return M

--!strict
-- GERADO por ferramentas (mesh/gen_luau.py). Não editar à mão.
-- Modelos esculpidos (malha lisa + rosto pintado na textura) enviados para a conta dona do jogo.
-- size/center em studs, no espaço do Treco (base em y = 0, cara para -Z).

export type Entry = { model: number, image: number, size: Vector3, center: Vector3 }

local M = {}
M.rot = CFrame.Angles(math.rad(0), math.rad(180), math.rad(0))
M.list = {} :: { [string]: Entry }
M.hubs = {} :: { [string]: { [string]: Vector3 } }
M.list["ac_antena"] = { model = 70773155108133, image = 0, size = Vector3.new(2.264, 2.089, 0.696), center = Vector3.new(0.058, 1.024, -0.005) }
M.list["ac_bone"] = { model = 126953679174145, image = 0, size = Vector3.new(2.187, 1.139, 3.167), center = Vector3.new(0.001, 0.568, -0.440) }
M.list["ac_cangaceiro"] = { model = 124520697845945, image = 0, size = Vector3.new(3.239, 1.327, 2.324), center = Vector3.new(-0.001, 0.655, 0.001) }
M.list["ac_coroa"] = { model = 92300520921524, image = 0, size = Vector3.new(2.099, 1.027, 2.060), center = Vector3.new(0.001, 0.543, 0.000) }
M.list["ac_flor"] = { model = 75573430604329, image = 0, size = Vector3.new(1.866, 1.883, 0.531), center = Vector3.new(-0.112, 0.115, -0.052) }
M.list["ac_laco"] = { model = 102652416233321, image = 0, size = Vector3.new(2.407, 1.464, 0.550), center = Vector3.new(0.000, 0.128, -0.021) }
M.list["ac_oculos"] = { model = 95801635812642, image = 0, size = Vector3.new(2.359, 1.208, 1.040), center = Vector3.new(0.000, 0.020, 0.390) }
M.list["ac_palha"] = { model = 121337605080977, image = 0, size = Vector3.new(3.728, 1.278, 3.676), center = Vector3.new(-0.038, 0.400, 0.036) }
M.list["ac_panela"] = { model = 137261910573824, image = 0, size = Vector3.new(3.218, 1.095, 2.266), center = Vector3.new(0.476, 0.503, 0.001) }
M.list["ach_abacaxi"] = { model = 106017833983201, image = 0, size = Vector3.new(1.429, 2.635, 1.285), center = Vector3.new(0.108, 1.345, -0.045) }
M.list["ach_acai"] = { model = 116847921891941, image = 0, size = Vector3.new(1.669, 2.359, 1.568), center = Vector3.new(0.057, 1.397, -0.008) }
M.list["ach_agulha"] = { model = 90527179695168, image = 0, size = Vector3.new(2.195, 2.386, 0.856), center = Vector3.new(0.108, 1.259, 0.005) }
M.list["ach_banana"] = { model = 134261074319453, image = 0, size = Vector3.new(1.871, 1.900, 1.023), center = Vector3.new(0.001, 1.271, -0.157) }
M.list["ach_caco"] = { model = 78122153441563, image = 0, size = Vector3.new(1.700, 1.521, 0.550), center = Vector3.new(0.000, 0.983, -0.175) }
M.list["ach_cebola"] = { model = 104134664251044, image = 0, size = Vector3.new(1.697, 2.120, 1.699), center = Vector3.new(-0.001, 1.023, 0.001) }
M.list["ach_cogumelo"] = { model = 106949928591261, image = 0, size = Vector3.new(2.136, 2.249, 2.062), center = Vector3.new(0.040, 0.964, -0.010) }
M.list["ach_dente"] = { model = 113168345921335, image = 0, size = Vector3.new(1.023, 1.997, 1.032), center = Vector3.new(-0.053, 1.031, 0.001) }
M.list["ach_ervilha"] = { model = 125342333379486, image = 0, size = Vector3.new(2.693, 1.356, 0.674), center = Vector3.new(-0.000, 1.010, -0.013) }
M.list["ach_feijao"] = { model = 135797882707765, image = 0, size = Vector3.new(2.024, 2.080, 1.017), center = Vector3.new(0.000, 1.332, -0.001) }
M.list["ach_figo"] = { model = 115719996579406, image = 0, size = Vector3.new(1.324, 1.939, 1.289), center = Vector3.new(0.012, 1.070, 0.027) }
M.list["ach_garapa"] = { model = 85335132899148, image = 0, size = Vector3.new(1.391, 2.347, 1.163), center = Vector3.new(-0.113, 1.243, -0.001) }
M.list["ach_ipe"] = { model = 88895706921902, image = 0, size = Vector3.new(2.008, 2.252, 0.796), center = Vector3.new(0.002, 1.159, -0.032) }
M.list["ach_lasca"] = { model = 87348721251623, image = 0, size = Vector3.new(2.080, 2.260, 1.410), center = Vector3.new(-0.008, 1.142, 0.006) }
M.list["ach_palito"] = { model = 105340578783096, image = 0, size = Vector3.new(0.913, 2.332, 0.140), center = Vector3.new(0.002, 1.202, 0.000) }
M.list["ach_pimenta"] = { model = 74155715074103, image = 0, size = Vector3.new(1.025, 2.354, 0.809), center = Vector3.new(0.018, 1.430, 0.001) }
M.list["ach_pinhao"] = { model = 74995882720038, image = 0, size = Vector3.new(0.994, 2.292, 0.996), center = Vector3.new(0.002, 1.149, 0.001) }
M.list["ach_pipoca"] = { model = 84435730703561, image = 0, size = Vector3.new(1.620, 1.860, 1.787), center = Vector3.new(0.018, 0.903, -0.052) }
M.list["ach_semente"] = { model = 82324411200765, image = 0, size = Vector3.new(1.623, 1.603, 0.560), center = Vector3.new(0.001, 1.067, -0.050) }
M.list["ach_sempreviva"] = { model = 98687059675546, image = 0, size = Vector3.new(1.883, 2.365, 0.537), center = Vector3.new(0.011, 1.175, -0.110) }
M.list["arara"] = { model = 118884786516335, image = 0, size = Vector3.new(6.649, 6.920, 5.035), center = Vector3.new(0.002, 3.463, 0.177) }
M.list["arara__WingL"] = { model = 128896348946133, image = 0, size = Vector3.new(1.521, 2.026, 1.555), center = Vector3.new(1.469, 2.335, 0.301) }
M.list["arara__WingR"] = { model = 131332530167567, image = 0, size = Vector3.new(1.522, 2.024, 1.559), center = Vector3.new(-1.469, 2.335, 0.301) }
M.list["boitata"] = { model = 106428434961532, image = 0, size = Vector3.new(4.163, 5.047, 5.534), center = Vector3.new(-0.016, 2.874, -0.420) }
M.list["boitata__Hair"] = { model = 139608716121563, image = 0, size = Vector3.new(1.298, 2.850, 2.506), center = Vector3.new(0.000, 4.955, -0.066) }
M.list["boiuna"] = { model = 127138462409519, image = 0, size = Vector3.new(6.325, 7.225, 6.560), center = Vector3.new(-0.204, 3.768, -0.012) }
M.list["boto"] = { model = 79550600922469, image = 0, size = Vector3.new(3.945, 4.494, 4.728), center = Vector3.new(-0.001, 2.309, -0.621) }
M.list["brigadeiro"] = { model = 71287821344004, image = 0, size = Vector3.new(3.746, 5.512, 3.678), center = Vector3.new(0.002, 3.056, -0.001) }
M.list["broto_agua_1"] = { model = 119162192152352, image = 0, size = Vector3.new(2.262, 3.597, 1.468), center = Vector3.new(0.382, 1.150, 0.021) }
M.list["broto_agua_2"] = { model = 83522884321862, image = 0, size = Vector3.new(2.015, 3.357, 1.799), center = Vector3.new(0.003, 1.018, -0.007) }
M.list["broto_agua_b"] = { model = 103143714588994, image = 0, size = Vector3.new(1.195, 1.950, 1.192), center = Vector3.new(-0.003, 1.026, 0.001) }
M.list["broto_encanto_1"] = { model = 74700753932682, image = 0, size = Vector3.new(1.406, 3.322, 0.734), center = Vector3.new(0.000, 1.591, 0.007) }
M.list["broto_encanto_2"] = { model = 81002516361867, image = 0, size = Vector3.new(2.032, 3.135, 0.937), center = Vector3.new(0.026, 1.452, -0.040) }
M.list["broto_encanto_b"] = { model = 139247504808647, image = 0, size = Vector3.new(1.946, 1.713, 0.991), center = Vector3.new(0.005, 0.783, -0.004) }
M.list["broto_fatuo_1"] = { model = 91609430463046, image = 0, size = Vector3.new(1.963, 3.543, 1.497), center = Vector3.new(0.021, 1.244, -0.006) }
M.list["broto_fatuo_2"] = { model = 117174714304488, image = 0, size = Vector3.new(1.742, 3.577, 1.351), center = Vector3.new(-0.122, 1.321, 0.047) }
M.list["broto_fatuo_b"] = { model = 88438704973168, image = 0, size = Vector3.new(1.353, 2.392, 1.339), center = Vector3.new(0.092, 0.816, -0.001) }
M.list["broto_fogo_1"] = { model = 76543116759783, image = 0, size = Vector3.new(1.963, 3.543, 1.497), center = Vector3.new(0.021, 1.244, -0.006) }
M.list["broto_fogo_2"] = { model = 84473236877885, image = 0, size = Vector3.new(1.742, 3.577, 1.351), center = Vector3.new(-0.122, 1.321, 0.047) }
M.list["broto_fogo_b"] = { model = 116142661906320, image = 0, size = Vector3.new(1.353, 2.392, 1.339), center = Vector3.new(0.092, 0.816, -0.001) }
M.list["broto_gelo_1"] = { model = 134378780863180, image = 0, size = Vector3.new(1.948, 2.954, 1.604), center = Vector3.new(-0.018, 1.290, 0.035) }
M.list["broto_gelo_2"] = { model = 92526423825056, image = 0, size = Vector3.new(1.661, 2.645, 0.974), center = Vector3.new(-0.093, 1.128, 0.011) }
M.list["broto_gelo_b"] = { model = 81031043067319, image = 0, size = Vector3.new(1.931, 1.858, 0.207), center = Vector3.new(0.021, 0.985, -0.006) }
M.list["broto_ipe_1"] = { model = 106462864637301, image = 0, size = Vector3.new(2.230, 3.131, 1.401), center = Vector3.new(-0.089, 1.355, 0.058) }
M.list["broto_ipe_2"] = { model = 84327225716638, image = 0, size = Vector3.new(1.743, 2.477, 1.736), center = Vector3.new(0.011, 1.085, -0.012) }
M.list["broto_ipe_b"] = { model = 106466941917035, image = 0, size = Vector3.new(1.941, 2.013, 0.457), center = Vector3.new(0.049, 0.999, 0.162) }
M.list["broto_luz_1"] = { model = 91820330795689, image = 0, size = Vector3.new(1.038, 3.416, 0.474), center = Vector3.new(0.071, 1.260, 0.000) }
M.list["broto_luz_2"] = { model = 87049189136473, image = 0, size = Vector3.new(1.675, 2.879, 0.752), center = Vector3.new(-0.016, 1.283, -0.023) }
M.list["broto_luz_b"] = { model = 90843820671800, image = 0, size = Vector3.new(1.409, 2.084, 0.482), center = Vector3.new(0.007, 1.075, 0.003) }
M.list["broto_maldito_1"] = { model = 86241584329969, image = 0, size = Vector3.new(1.963, 3.543, 1.497), center = Vector3.new(0.021, 1.244, -0.006) }
M.list["broto_maldito_2"] = { model = 140101735367869, image = 0, size = Vector3.new(1.742, 3.577, 1.351), center = Vector3.new(-0.122, 1.321, 0.047) }
M.list["broto_maldito_b"] = { model = 109554995138856, image = 0, size = Vector3.new(1.353, 2.392, 1.339), center = Vector3.new(0.092, 0.816, -0.001) }
M.list["broto_mata_1"] = { model = 92074008924758, image = 0, size = Vector3.new(1.917, 2.880, 0.607), center = Vector3.new(0.066, 1.218, 0.023) }
M.list["broto_mata_2"] = { model = 73303654416188, image = 0, size = Vector3.new(2.373, 2.474, 2.442), center = Vector3.new(0.116, 1.119, -0.084) }
M.list["broto_mata_b"] = { model = 124912515832933, image = 0, size = Vector3.new(0.606, 1.862, 0.122), center = Vector3.new(0.007, 1.077, 0.001) }
M.list["broto_noite_1"] = { model = 110590646861683, image = 0, size = Vector3.new(1.963, 3.543, 1.497), center = Vector3.new(0.021, 1.244, -0.006) }
M.list["broto_noite_2"] = { model = 107710233176405, image = 0, size = Vector3.new(1.742, 3.577, 1.351), center = Vector3.new(-0.122, 1.321, 0.047) }
M.list["broto_noite_b"] = { model = 94006970003072, image = 0, size = Vector3.new(2.076, 1.977, 0.466), center = Vector3.new(0.003, 1.298, 0.000) }
M.list["broto_pauta_1"] = { model = 99388982018772, image = 0, size = Vector3.new(1.212, 2.985, 0.930), center = Vector3.new(0.090, 1.440, 0.000) }
M.list["broto_pauta_2"] = { model = 95634749359162, image = 0, size = Vector3.new(1.405, 3.224, 0.340), center = Vector3.new(-0.081, 1.496, 0.000) }
M.list["broto_pauta_b"] = { model = 125846839048217, image = 0, size = Vector3.new(1.185, 2.101, 0.432), center = Vector3.new(-0.057, 1.175, -0.001) }
M.list["broto_peconha_1"] = { model = 97594081900145, image = 0, size = Vector3.new(1.963, 3.543, 1.497), center = Vector3.new(0.021, 1.244, -0.006) }
M.list["broto_peconha_2"] = { model = 110730712290610, image = 0, size = Vector3.new(1.742, 3.577, 1.351), center = Vector3.new(-0.122, 1.321, 0.047) }
M.list["broto_peconha_b"] = { model = 123570633614352, image = 0, size = Vector3.new(1.353, 2.392, 1.339), center = Vector3.new(0.092, 0.816, -0.001) }
M.list["broto_raio_1"] = { model = 89075104219799, image = 0, size = Vector3.new(0.897, 3.134, 0.493), center = Vector3.new(0.061, 1.437, 0.012) }
M.list["broto_raio_2"] = { model = 92092072409603, image = 0, size = Vector3.new(1.809, 2.938, 0.421), center = Vector3.new(0.166, 1.315, 0.014) }
M.list["broto_raio_b"] = { model = 138887427301770, image = 0, size = Vector3.new(1.392, 1.401, 0.510), center = Vector3.new(0.005, 1.000, -0.001) }
M.list["broto_sabao_1"] = { model = 137121245661160, image = 0, size = Vector3.new(2.699, 2.684, 2.691), center = Vector3.new(-0.001, 1.348, -0.003) }
M.list["broto_sabao_2"] = { model = 133013855278891, image = 0, size = Vector3.new(2.454, 2.036, 2.234), center = Vector3.new(0.018, 0.923, 0.000) }
M.list["broto_sabao_b"] = { model = 130789870886871, image = 0, size = Vector3.new(1.991, 1.995, 1.994), center = Vector3.new(-0.003, 1.002, 0.001) }
M.list["broto_sangue_1"] = { model = 100119545590766, image = 0, size = Vector3.new(1.963, 3.543, 1.497), center = Vector3.new(0.021, 1.244, -0.006) }
M.list["broto_sangue_2"] = { model = 113770894645622, image = 0, size = Vector3.new(1.742, 3.577, 1.351), center = Vector3.new(-0.122, 1.321, 0.047) }
M.list["broto_sangue_b"] = { model = 101746019420740, image = 0, size = Vector3.new(1.234, 2.045, 1.234), center = Vector3.new(0.002, 1.107, 0.000) }
M.list["broto_sombra_1"] = { model = 116390994605976, image = 0, size = Vector3.new(1.791, 3.262, 1.213), center = Vector3.new(0.133, 1.031, 0.001) }
M.list["broto_sombra_2"] = { model = 123874100087272, image = 0, size = Vector3.new(2.053, 3.031, 1.433), center = Vector3.new(0.034, 1.335, 0.001) }
M.list["broto_sombra_b"] = { model = 94851399336800, image = 0, size = Vector3.new(1.675, 2.070, 0.919), center = Vector3.new(0.217, 0.793, 0.001) }
M.list["broto_vento_1"] = { model = 70414903894163, image = 0, size = Vector3.new(1.464, 2.867, 0.994), center = Vector3.new(0.277, 1.373, 0.000) }
M.list["broto_vento_2"] = { model = 107075953148995, image = 0, size = Vector3.new(1.667, 3.289, 0.991), center = Vector3.new(-0.001, 1.450, -0.022) }
M.list["broto_vento_b"] = { model = 130020481893884, image = 0, size = Vector3.new(1.195, 2.486, 0.370), center = Vector3.new(-0.001, 0.992, 0.005) }
M.list["caixadagua"] = { model = 136384431424279, image = 0, size = Vector3.new(4.694, 4.366, 3.997), center = Vector3.new(0.351, 2.164, -0.001) }
M.list["calango"] = { model = 100137984287633, image = 0, size = Vector3.new(3.371, 4.597, 3.247), center = Vector3.new(0.002, 2.309, -0.175) }
M.list["calango__Tail"] = { model = 127923075399080, image = 0, size = Vector3.new(1.209, 2.916, 3.004), center = Vector3.new(0.106, 1.544, 1.904) }
M.list["calhambeque"] = { model = 79014027460087, image = 0, size = Vector3.new(4.648, 3.950, 5.449), center = Vector3.new(0.074, 1.975, 0.125) }
M.list["capivara"] = { model = 102698643937834, image = 0, size = Vector3.new(3.697, 5.104, 5.343), center = Vector3.new(0.000, 2.553, -0.172) }
M.list["caramelo"] = { model = 73789741467976, image = 0, size = Vector3.new(3.683, 5.097, 3.894), center = Vector3.new(-0.301, 2.550, -0.052) }
M.list["caramelo__Tail"] = { model = 87137552005739, image = 0, size = Vector3.new(0.583, 1.960, 1.274), center = Vector3.new(0.042, 2.631, 1.808) }
M.list["casca_base"] = { model = 121249950879166, image = 0, size = Vector3.new(2.756, 2.050, 2.754), center = Vector3.new(-0.001, 1.025, -0.000) }
M.list["casca_caco"] = { model = 77428939642779, image = 0, size = Vector3.new(1.318, 1.444, 0.505), center = Vector3.new(-0.152, 1.666, -1.125) }
M.list["casca_topo"] = { model = 102542507270525, image = 0, size = Vector3.new(2.714, 1.990, 2.731), center = Vector3.new(-0.022, 2.445, 0.004) }
M.list["chinelo"] = { model = 73955574276665, image = 0, size = Vector3.new(3.477, 5.049, 1.561), center = Vector3.new(-0.001, 3.033, -0.070) }
M.list["chinelo__Hair"] = { model = 85078357082949, image = 0, size = Vector3.new(5.789, 1.598, 0.495), center = Vector3.new(0.000, 4.023, 0.590) }
M.list["coxinha"] = { model = 113020845811179, image = 0, size = Vector3.new(3.696, 5.291, 3.598), center = Vector3.new(0.000, 2.626, 0.001) }
M.list["curupira"] = { model = 120568361854610, image = 0, size = Vector3.new(3.306, 4.848, 2.499), center = Vector3.new(0.067, 2.425, 0.000) }
M.list["curupira__Hair"] = { model = 83817359961221, image = 0, size = Vector3.new(2.447, 2.109, 2.297), center = Vector3.new(0.045, 4.894, 0.150) }
M.list["feijoada"] = { model = 109314323438625, image = 0, size = Vector3.new(5.394, 5.506, 4.099), center = Vector3.new(-0.003, 2.734, -0.000) }
M.list["frevo"] = { model = 125491745491773, image = 0, size = Vector3.new(4.216, 4.657, 2.199), center = Vector3.new(-0.111, 2.329, -0.021) }
M.list["frevo__Blades"] = { model = 97926484322487, image = 0, size = Vector3.new(4.828, 1.597, 4.818), center = Vector3.new(0.005, 5.240, 0.002) }
M.list["galinha"] = { model = 102138565652305, image = 0, size = Vector3.new(4.045, 4.426, 4.249), center = Vector3.new(0.001, 2.266, -0.167) }
M.list["galocha"] = { model = 113720122614733, image = 0, size = Vector3.new(3.276, 4.889, 4.117), center = Vector3.new(0.024, 2.374, -0.200) }
M.list["galotempo"] = { model = 72843038878489, image = 0, size = Vector3.new(3.128, 5.961, 4.086), center = Vector3.new(-0.001, 2.992, -0.245) }
M.list["galotempo__Hair"] = { model = 114929504084602, image = 0, size = Vector3.new(4.740, 2.958, 2.380), center = Vector3.new(0.003, 3.579, 2.341) }
M.list["galotempo__WingL"] = { model = 72603067056484, image = 0, size = Vector3.new(1.477, 1.565, 1.660), center = Vector3.new(1.770, 2.127, 0.480) }
M.list["galotempo__WingR"] = { model = 83945215832392, image = 0, size = Vector3.new(1.474, 1.568, 1.660), center = Vector3.new(-1.769, 2.125, 0.480) }
M.list["gamba_head"] = { model = 129148304367903, image = 0, size = Vector3.new(3.070, 3.610, 3.719), center = Vector3.new(0.001, 1.005, -0.335) }
M.list["gatochoque"] = { model = 95154924239060, image = 0, size = Vector3.new(3.992, 5.165, 2.863), center = Vector3.new(0.009, 2.584, 0.194) }
M.list["gatochoque__Tail"] = { model = 133438148833076, image = 0, size = Vector3.new(0.649, 3.773, 2.420), center = Vector3.new(0.024, 2.627, 1.900) }
M.list["ilha_abacaxizao"] = { model = 77169430037100, image = 0, size = Vector3.new(5.806, 10.592, 5.884), center = Vector3.new(0.073, 4.841, 0.003) }
M.list["ilha_abobora"] = { model = 86571027870810, image = 0, size = Vector3.new(4.470, 1.997, 2.856), center = Vector3.new(-0.363, 0.935, -0.403) }
M.list["ilha_acaizeiro"] = { model = 136022314212241, image = 0, size = Vector3.new(6.718, 8.060, 4.552), center = Vector3.new(0.201, 3.835, 0.228) }
M.list["ilha_alho"] = { model = 76270476086592, image = 0, size = Vector3.new(3.709, 3.145, 2.669), center = Vector3.new(0.521, 1.573, -0.004) }
M.list["ilha_araucaria"] = { model = 90334426217678, image = 0, size = Vector3.new(7.375, 10.887, 7.572), center = Vector3.new(-0.110, 4.659, 0.006) }
M.list["ilha_balanca"] = { model = 100478032826612, image = 0, size = Vector3.new(2.599, 5.560, 3.749), center = Vector3.new(0.001, 2.780, -0.576) }
M.list["ilha_bananeira"] = { model = 115182361444578, image = 0, size = Vector3.new(6.668, 6.618, 6.669), center = Vector3.new(0.152, 2.761, 0.101) }
M.list["ilha_barraca"] = { model = 125021475046377, image = 0, size = Vector3.new(6.407, 5.803, 4.529), center = Vector3.new(-0.002, 2.770, -0.107) }
M.list["ilha_bode"] = { model = 136004167056853, image = 0, size = Vector3.new(2.229, 4.689, 4.419), center = Vector3.new(-0.002, 2.319, -0.133) }
M.list["ilha_boicaveira"] = { model = 90067511811615, image = 0, size = Vector3.new(7.725, 9.343, 2.994), center = Vector3.new(-0.000, 4.226, 0.198) }
M.list["ilha_bonecodeneve"] = { model = 130729529693296, image = 0, size = Vector3.new(4.621, 5.391, 2.729), center = Vector3.new(-0.001, 2.598, -0.065) }
M.list["ilha_bromelia"] = { model = 139660742871567, image = 0, size = Vector3.new(2.628, 2.064, 2.362), center = Vector3.new(0.138, 0.840, -0.166) }
M.list["ilha_cactao"] = { model = 80434022223959, image = 0, size = Vector3.new(6.369, 10.946, 2.387), center = Vector3.new(0.004, 4.749, 0.000) }
M.list["ilha_caixote"] = { model = 93980136556792, image = 0, size = Vector3.new(3.400, 2.828, 3.400), center = Vector3.new(0.000, 1.414, 0.000) }
M.list["ilha_canastra"] = { model = 115713629138996, image = 0, size = Vector3.new(2.819, 1.500, 1.800), center = Vector3.new(0.000, 0.720, -0.030) }
M.list["ilha_canastratampa"] = { model = 122342403820135, image = 0, size = Vector3.new(2.720, 1.012, 2.040), center = Vector3.new(0.000, 0.286, -0.030) }
M.list["ilha_canelaema"] = { model = 135712976202253, image = 0, size = Vector3.new(3.140, 3.365, 2.762), center = Vector3.new(0.151, 1.204, -0.098) }
M.list["ilha_canoa"] = { model = 139393537410949, image = 0, size = Vector3.new(2.103, 1.653, 8.798), center = Vector3.new(0.051, 0.827, 0.000) }
M.list["ilha_carranca"] = { model = 82559755144384, image = 0, size = Vector3.new(4.319, 7.552, 4.099), center = Vector3.new(0.002, 3.721, -0.149) }
M.list["ilha_carroca"] = { model = 95977202295103, image = 0, size = Vector3.new(8.430, 6.875, 3.895), center = Vector3.new(-0.915, 3.319, -0.022) }
M.list["ilha_carrodeboi"] = { model = 74426078837065, image = 0, size = Vector3.new(3.320, 2.875, 6.407), center = Vector3.new(0.000, 1.341, -1.058) }
M.list["ilha_casabule_dentro"] = { model = 140241178632741, image = 0, size = Vector3.new(7.772, 5.381, 7.908), center = Vector3.new(0.000, 2.500, -0.182) }
M.list["ilha_casabule_fora"] = { model = 112104347280738, image = 0, size = Vector3.new(12.276, 8.067, 10.174), center = Vector3.new(0.320, 3.583, -0.003) }
M.list["ilha_casabule_porao"] = { model = 97268480441394, image = 0, size = Vector3.new(5.900, 3.729, 5.900), center = Vector3.new(0.000, -2.035, 0.000) }
M.list["ilha_casabule_porta"] = { model = 129020334641295, image = 0, size = Vector3.new(1.440, 2.250, 0.470), center = Vector3.new(0.000, 1.155, 0.000) }
M.list["ilha_casachapeu_dentro"] = { model = 109174442807550, image = 0, size = Vector3.new(7.756, 4.029, 7.520), center = Vector3.new(0.012, 1.825, -0.175) }
M.list["ilha_casachapeu_fora"] = { model = 95552647722004, image = 0, size = Vector3.new(10.792, 7.248, 9.983), center = Vector3.new(0.004, 2.801, 0.087) }
M.list["ilha_casachapeu_porao"] = { model = 90950066410951, image = 0, size = Vector3.new(5.900, 3.819, 5.900), center = Vector3.new(0.000, -2.081, 0.000) }
M.list["ilha_casachapeu_porta"] = { model = 101281045461913, image = 0, size = Vector3.new(1.440, 2.250, 0.408), center = Vector3.new(0.000, 1.155, -0.002) }
M.list["ilha_casaiglu_dentro"] = { model = 87289369591669, image = 0, size = Vector3.new(8.195, 4.328, 8.676), center = Vector3.new(0.030, 1.973, -0.498) }
M.list["ilha_casaiglu_fora"] = { model = 113573787660728, image = 0, size = Vector3.new(11.270, 7.647, 12.041), center = Vector3.new(0.000, 3.176, -0.030) }
M.list["ilha_casaiglu_porao"] = { model = 132702555359513, image = 0, size = Vector3.new(5.900, 3.729, 5.900), center = Vector3.new(0.000, -2.035, 0.000) }
M.list["ilha_casaiglu_porta"] = { model = 88522805469981, image = 0, size = Vector3.new(1.440, 2.250, 0.600), center = Vector3.new(0.000, 1.155, 0.040) }
M.list["ilha_casajaca_dentro"] = { model = 112846696736170, image = 0, size = Vector3.new(8.377, 5.977, 8.123), center = Vector3.new(0.022, 2.797, -0.173) }
M.list["ilha_casajaca_fora"] = { model = 124262969468587, image = 0, size = Vector3.new(10.353, 8.109, 10.552), center = Vector3.new(-0.003, 3.439, -0.211) }
M.list["ilha_casajaca_porao"] = { model = 74824099576030, image = 0, size = Vector3.new(5.900, 3.729, 5.900), center = Vector3.new(0.000, -2.035, 0.000) }
M.list["ilha_casajaca_porta"] = { model = 79198443585619, image = 0, size = Vector3.new(1.440, 2.250, 0.448), center = Vector3.new(0.000, 1.155, -0.001) }
M.list["ilha_casapeixe_dentro"] = { model = 140632381777059, image = 0, size = Vector3.new(7.848, 5.331, 10.041), center = Vector3.new(0.043, 2.474, -0.085) }
M.list["ilha_casapeixe_fora"] = { model = 120107005619601, image = 0, size = Vector3.new(11.059, 7.277, 13.840), center = Vector3.new(0.006, 2.940, 0.820) }
M.list["ilha_casapeixe_porao"] = { model = 131144893522447, image = 0, size = Vector3.new(5.900, 3.828, 5.900), center = Vector3.new(0.000, -2.085, 0.000) }
M.list["ilha_casapeixe_porta"] = { model = 118189377207440, image = 0, size = Vector3.new(1.440, 2.250, 0.360), center = Vector3.new(0.000, 1.155, 0.000) }
M.list["ilha_casataipa"] = { model = 70620094781610, image = 0, size = Vector3.new(6.700, 5.738, 6.616), center = Vector3.new(0.000, 2.849, -0.392) }
M.list["ilha_cataventoroda"] = { model = 123221081832308, image = 0, size = Vector3.new(4.559, 4.521, 0.240), center = Vector3.new(-0.000, 0.003, 0.000) }
M.list["ilha_cataventotorre"] = { model = 107556862056763, image = 0, size = Vector3.new(2.360, 10.180, 4.418), center = Vector3.new(-0.001, 4.573, 1.031) }
M.list["ilha_cebola"] = { model = 75607657992359, image = 0, size = Vector3.new(2.696, 2.988, 2.058), center = Vector3.new(0.000, 1.295, 0.319) }
M.list["ilha_cercapau"] = { model = 110195490936342, image = 0, size = Vector3.new(6.568, 3.003, 0.514), center = Vector3.new(-0.005, 1.051, -0.053) }
M.list["ilha_cipo"] = { model = 126585908248868, image = 0, size = Vector3.new(1.391, 4.158, 1.336), center = Vector3.new(0.026, -1.994, -0.030) }
M.list["ilha_colherpau"] = { model = 119373920924147, image = 0, size = Vector3.new(2.095, 8.723, 2.403), center = Vector3.new(-0.001, 3.713, -0.004) }
M.list["ilha_couve"] = { model = 108632026663920, image = 0, size = Vector3.new(3.545, 2.070, 3.153), center = Vector3.new(0.249, 0.536, -0.236) }
M.list["ilha_cristais"] = { model = 131169464228140, image = 0, size = Vector3.new(2.682, 3.374, 2.381), center = Vector3.new(-0.004, 1.000, -0.001) }
M.list["ilha_cristalraio"] = { model = 80295018784390, image = 0, size = Vector3.new(3.695, 5.139, 3.492), center = Vector3.new(-0.007, 2.002, 0.043) }
M.list["ilha_cubogelo"] = { model = 80262416404788, image = 0, size = Vector3.new(3.200, 3.200, 3.200), center = Vector3.new(0.000, 1.600, 0.000) }
M.list["ilha_embauba"] = { model = 117498869897282, image = 0, size = Vector3.new(5.966, 8.641, 5.460), center = Vector3.new(0.067, 3.783, -0.387) }
M.list["ilha_ervilhas"] = { model = 132536844940916, image = 0, size = Vector3.new(3.780, 2.817, 2.954), center = Vector3.new(-0.001, 1.093, -0.216) }
M.list["ilha_espantalhao"] = { model = 133507685154021, image = 0, size = Vector3.new(5.245, 7.716, 2.683), center = Vector3.new(0.003, 3.289, -0.001) }
M.list["ilha_fardofeno"] = { model = 100196435814791, image = 0, size = Vector3.new(1.900, 2.972, 3.062), center = Vector3.new(0.000, 1.466, -0.002) }
M.list["ilha_feijaozao"] = { model = 109851270033832, image = 0, size = Vector3.new(6.198, 2.922, 3.199), center = Vector3.new(0.000, 1.889, 0.001) }
M.list["ilha_florregia"] = { model = 104029293123890, image = 0, size = Vector3.new(5.070, 3.281, 5.074), center = Vector3.new(0.002, 0.420, 0.002) }
M.list["ilha_fogaozinho"] = { model = 116540241499853, image = 0, size = Vector3.new(5.586, 2.730, 5.585), center = Vector3.new(0.001, 1.365, -0.002) }
M.list["ilha_fogueira"] = { model = 127735910201233, image = 0, size = Vector3.new(4.890, 2.417, 4.908), center = Vector3.new(0.024, 0.952, 0.000) }
M.list["ilha_formagelo"] = { model = 84989927119777, image = 0, size = Vector3.new(5.563, 1.271, 3.214), center = Vector3.new(0.381, 0.554, -0.457) }
M.list["ilha_freezerzao"] = { model = 96787312782276, image = 0, size = Vector3.new(10.400, 10.003, 7.284), center = Vector3.new(0.000, 4.921, 0.542) }
M.list["ilha_frutas"] = { model = 102556200307005, image = 0, size = Vector3.new(2.961, 1.039, 2.392), center = Vector3.new(-0.181, 0.484, 0.189) }
M.list["ilha_garapa"] = { model = 101460545480606, image = 0, size = Vector3.new(3.480, 5.248, 2.150), center = Vector3.new(0.090, 2.604, -0.025) }
M.list["ilha_heliconia"] = { model = 111510006945478, image = 0, size = Vector3.new(4.028, 3.958, 3.951), center = Vector3.new(0.073, 1.719, -0.239) }
M.list["ilha_ipeamarelo"] = { model = 73718699629877, image = 0, size = Vector3.new(6.585, 8.694, 5.950), center = Vector3.new(0.086, 3.792, -0.256) }
M.list["ilha_iperoxo"] = { model = 75722865886169, image = 0, size = Vector3.new(6.585, 8.694, 5.950), center = Vector3.new(0.086, 3.792, -0.256) }
M.list["ilha_jatobao"] = { model = 91190517531119, image = 0, size = Vector3.new(10.205, 13.083, 9.750), center = Vector3.new(0.152, 5.202, 0.177) }
M.list["ilha_laranja"] = { model = 79513886018071, image = 0, size = Vector3.new(6.000, 0.700, 6.000), center = Vector3.new(0.000, 0.400, 0.000) }
M.list["ilha_linguica"] = { model = 71406842533686, image = 0, size = Vector3.new(10.623, 7.101, 2.517), center = Vector3.new(-0.001, 2.650, 0.011) }
M.list["ilha_loureiro"] = { model = 79623721520872, image = 0, size = Vector3.new(5.427, 8.062, 4.889), center = Vector3.new(0.375, 3.586, -0.307) }
M.list["ilha_luvona"] = { model = 136482648250182, image = 0, size = Vector3.new(4.099, 3.577, 5.499), center = Vector3.new(-0.151, 0.039, -0.200) }
M.list["ilha_manga"] = { model = 89097702969543, image = 0, size = Vector3.new(1.218, 1.803, 0.715), center = Vector3.new(0.136, -0.857, -0.040) }
M.list["ilha_mangueira"] = { model = 105148500139227, image = 0, size = Vector3.new(8.465, 10.078, 8.306), center = Vector3.new(0.018, 4.121, -0.146) }
M.list["ilha_melancionaca"] = { model = 116861463077148, image = 0, size = Vector3.new(10.397, 9.908, 4.387), center = Vector3.new(0.000, 4.410, 1.194) }
M.list["ilha_mesabar"] = { model = 75300331971830, image = 0, size = Vector3.new(5.690, 5.574, 5.695), center = Vector3.new(0.001, 2.688, 0.002) }
M.list["ilha_milho"] = { model = 137946309001024, image = 0, size = Vector3.new(3.328, 5.320, 2.642), center = Vector3.new(-0.086, 2.351, 0.367) }
M.list["ilha_moringa1"] = { model = 129508667189609, image = 0, size = Vector3.new(3.395, 3.584, 2.664), center = Vector3.new(0.000, 1.855, -0.083) }
M.list["ilha_moringa2"] = { model = 139705864667597, image = 0, size = Vector3.new(3.207, 3.170, 2.696), center = Vector3.new(0.001, 1.648, -0.100) }
M.list["ilha_moringa3"] = { model = 79838770569582, image = 0, size = Vector3.new(2.597, 3.147, 2.668), center = Vector3.new(0.000, 1.637, -0.086) }
M.list["ilha_paiol"] = { model = 123284622765109, image = 0, size = Vector3.new(6.299, 5.955, 5.719), center = Vector3.new(-0.004, 1.984, -0.260) }
M.list["ilha_palafita"] = { model = 75326412419817, image = 0, size = Vector3.new(6.566, 10.474, 6.815), center = Vector3.new(0.000, 2.083, -0.193) }
M.list["ilha_palma"] = { model = 133439788421272, image = 0, size = Vector3.new(3.167, 3.693, 0.590), center = Vector3.new(0.051, 1.898, -0.004) }
M.list["ilha_panelona"] = { model = 116846041123946, image = 0, size = Vector3.new(12.600, 7.775, 10.125), center = Vector3.new(0.000, 4.288, -0.537) }
M.list["ilha_pararraio"] = { model = 140720124174874, image = 0, size = Vector3.new(3.230, 10.102, 3.384), center = Vector3.new(0.024, 4.603, -0.156) }
M.list["ilha_pedracara"] = { model = 105595854977775, image = 0, size = Vector3.new(4.827, 3.492, 2.735), center = Vector3.new(-0.066, 1.302, -0.017) }
M.list["ilha_pedraequilibrio"] = { model = 76136327379836, image = 0, size = Vector3.new(3.390, 5.243, 2.794), center = Vector3.new(0.004, 2.471, -0.001) }
M.list["ilha_perigomelancia"] = { model = 138331636283916, image = 0, size = Vector3.new(5.076, 3.999, 4.000), center = Vector3.new(0.291, 2.000, 0.000) }
M.list["ilha_picolezao"] = { model = 95534445592483, image = 0, size = Vector3.new(3.150, 8.295, 2.197), center = Vector3.new(0.024, 3.771, -0.002) }
M.list["ilha_pimenta"] = { model = 105413118297601, image = 0, size = Vector3.new(2.577, 3.596, 2.569), center = Vector3.new(0.024, 1.476, 0.012) }
M.list["ilha_pinguim"] = { model = 103034372117333, image = 0, size = Vector3.new(4.466, 6.820, 3.547), center = Vector3.new(0.000, 3.390, -0.173) }
M.list["ilha_pneu"] = { model = 103346825538069, image = 0, size = Vector3.new(1.706, 3.864, 0.470), center = Vector3.new(0.000, -1.870, 0.000) }
M.list["ilha_ponte"] = { model = 77662342370818, image = 0, size = Vector3.new(2.706, 2.558, 9.064), center = Vector3.new(0.001, 0.777, -0.003) }
M.list["ilha_portafolha"] = { model = 83015085421874, image = 0, size = Vector3.new(2.840, 4.670, 0.798), center = Vector3.new(0.000, 2.685, -0.001) }
M.list["ilha_portal"] = { model = 75989802501627, image = 0, size = Vector3.new(5.934, 7.596, 1.700), center = Vector3.new(0.006, 3.348, 0.000) }
M.list["ilha_porteira"] = { model = 121049631008913, image = 0, size = Vector3.new(8.472, 6.563, 1.394), center = Vector3.new(0.002, 2.362, -0.001) }
M.list["ilha_postelampada"] = { model = 128333452100437, image = 0, size = Vector3.new(0.939, 6.175, 1.928), center = Vector3.new(0.004, 2.631, -0.544) }
M.list["ilha_potao"] = { model = 119584689257186, image = 0, size = Vector3.new(6.839, 4.019, 4.700), center = Vector3.new(-0.008, 2.010, 0.000) }
M.list["ilha_potebarro"] = { model = 74564384111661, image = 0, size = Vector3.new(3.349, 2.115, 2.398), center = Vector3.new(-0.075, 1.062, -0.100) }
M.list["ilha_potevagalume"] = { model = 121328762079587, image = 0, size = Vector3.new(1.101, 5.024, 2.000), center = Vector3.new(0.071, 2.043, -0.180) }
M.list["ilha_rede"] = { model = 127463439852176, image = 0, size = Vector3.new(6.702, 4.250, 2.114), center = Vector3.new(-0.004, 1.625, 0.000) }
M.list["ilha_sacofeijao"] = { model = 125404093921157, image = 0, size = Vector3.new(2.294, 3.113, 2.170), center = Vector3.new(-0.003, 1.363, 0.001) }
M.list["ilha_samambaiacu"] = { model = 140041581460381, image = 0, size = Vector3.new(4.261, 4.093, 3.803), center = Vector3.new(-0.034, 1.442, -0.248) }
M.list["ilha_samauma"] = { model = 76587240330793, image = 0, size = Vector3.new(11.062, 17.586, 11.599), center = Vector3.new(0.293, 4.499, -0.369) }
M.list["ilha_sanfonona"] = { model = 73956068042576, image = 0, size = Vector3.new(6.180, 7.630, 11.700), center = Vector3.new(0.000, 3.415, 0.050) }
M.list["ilha_sapo"] = { model = 119957109863828, image = 0, size = Vector3.new(2.734, 3.539, 2.394), center = Vector3.new(0.000, 1.720, -0.047) }
M.list["ilha_sempreviva"] = { model = 102196451451393, image = 0, size = Vector3.new(1.555, 1.883, 1.570), center = Vector3.new(-0.008, 0.867, 0.022) }
M.list["ilha_solcordel"] = { model = 108042176437331, image = 0, size = Vector3.new(10.472, 11.715, 2.196), center = Vector3.new(0.000, 5.579, -0.098) }
M.list["ilha_taboa"] = { model = 114290013543911, image = 0, size = Vector3.new(2.152, 4.392, 1.978), center = Vector3.new(0.002, 1.597, 0.064) }
M.list["ilha_tacho"] = { model = 89654648091134, image = 0, size = Vector3.new(6.990, 6.991, 1.126), center = Vector3.new(0.001, 4.001, -0.017) }
M.list["ilha_tachobase"] = { model = 132550324587788, image = 0, size = Vector3.new(6.279, 11.440, 3.800), center = Vector3.new(-0.001, 5.282, 0.200) }
M.list["ilha_toraoca"] = { model = 96039982327309, image = 0, size = Vector3.new(4.543, 4.485, 7.900), center = Vector3.new(0.463, 1.953, 0.000) }
M.list["ilha_troncocogumelo"] = { model = 134862630599090, image = 0, size = Vector3.new(6.119, 2.607, 1.617), center = Vector3.new(-0.060, 1.234, 0.090) }
M.list["ilha_varalcordel"] = { model = 77006684508397, image = 0, size = Vector3.new(5.984, 3.917, 0.725), center = Vector3.new(-0.002, 1.530, 0.232) }
M.list["ilha_vitoriaregia"] = { model = 113977662018016, image = 0, size = Vector3.new(8.297, 0.510, 8.299), center = Vector3.new(0.002, 0.365, -0.001) }
M.list["jacare"] = { model = 112129496928744, image = 0, size = Vector3.new(5.261, 3.920, 7.145), center = Vector3.new(0.002, 1.943, -0.676) }
M.list["jacare__Tail"] = { model = 107144407978709, image = 0, size = Vector3.new(2.115, 2.497, 3.908), center = Vector3.new(0.009, 1.719, 3.406) }
M.list["joaninha"] = { model = 109607721807186, image = 0, size = Vector3.new(4.157, 3.938, 4.349), center = Vector3.new(0.001, 1.960, -0.024) }
M.list["lobisomem"] = { model = 121323103064051, image = 0, size = Vector3.new(5.322, 6.246, 5.224), center = Vector3.new(-0.018, 3.117, -0.538) }
M.list["lobisomem__Tail"] = { model = 138900535785380, image = 0, size = Vector3.new(1.649, 2.183, 2.517), center = Vector3.new(0.244, 2.204, 2.258) }
M.list["loboguara"] = { model = 114433752231752, image = 0, size = Vector3.new(2.912, 7.307, 5.214), center = Vector3.new(0.002, 3.655, -0.258) }
M.list["loboguara__Tail"] = { model = 93241039920374, image = 0, size = Vector3.new(1.243, 2.599, 1.952), center = Vector3.new(0.180, 2.498, 2.777) }
M.list["lua"] = { model = 97321699083434, image = 0, size = Vector3.new(3.824, 5.933, 1.899), center = Vector3.new(-0.086, 2.837, -0.001) }
M.list["mandacaru"] = { model = 140403302596956, image = 0, size = Vector3.new(5.583, 5.768, 2.542), center = Vector3.new(-0.002, 2.865, 0.000) }
M.list["mapinguari"] = { model = 138239800359268, image = 0, size = Vector3.new(7.844, 7.921, 4.782), center = Vector3.new(0.012, 2.952, -0.025) }
M.list["mariposa"] = { model = 89593191408916, image = 0, size = Vector3.new(4.266, 5.745, 2.569), center = Vector3.new(0.004, 3.528, 0.037) }
M.list["mariposa__WingL"] = { model = 128606865438888, image = 0, size = Vector3.new(3.102, 4.475, 0.343), center = Vector3.new(2.051, 3.115, 0.553) }
M.list["mariposa__WingR"] = { model = 129152582298603, image = 0, size = Vector3.new(3.102, 4.472, 0.340), center = Vector3.new(-2.051, 3.117, 0.555) }
M.list["maritaca"] = { model = 112039019716257, image = 0, size = Vector3.new(2.638, 5.269, 4.438), center = Vector3.new(0.000, 2.635, 0.140) }
M.list["maritaca__WingL"] = { model = 111884292825329, image = 0, size = Vector3.new(1.160, 1.898, 1.598), center = Vector3.new(1.320, 2.150, 0.350) }
M.list["maritaca__WingR"] = { model = 85431761884353, image = 0, size = Vector3.new(1.159, 1.898, 1.598), center = Vector3.new(-1.320, 2.150, 0.351) }
M.list["melancia"] = { model = 125253461353580, image = 0, size = Vector3.new(6.198, 3.694, 1.700), center = Vector3.new(0.001, 1.813, -0.050) }
M.list["morcego"] = { model = 112715451276461, image = 0, size = Vector3.new(2.899, 5.166, 3.995), center = Vector3.new(0.000, 2.517, 0.471) }
M.list["morcego__WingL"] = { model = 87966373665288, image = 0, size = Vector3.new(3.023, 3.451, 0.518), center = Vector3.new(2.583, 3.067, 0.429) }
M.list["morcego__WingR"] = { model = 107302427902627, image = 0, size = Vector3.new(3.026, 3.444, 0.515), center = Vector3.new(-2.582, 3.067, 0.428) }
M.list["mula"] = { model = 96394281422502, image = 0, size = Vector3.new(2.698, 6.855, 5.824), center = Vector3.new(0.000, 3.421, 0.014) }
M.list["nuvem"] = { model = 96762625202055, image = 0, size = Vector3.new(5.546, 5.229, 6.304), center = Vector3.new(0.057, 2.576, 1.602) }
M.list["oncapreta"] = { model = 90959636184718, image = 0, size = Vector3.new(3.096, 4.951, 5.756), center = Vector3.new(0.002, 2.438, 0.102) }
M.list["oncapreta__Tail"] = { model = 107796043639201, image = 0, size = Vector3.new(1.191, 3.066, 2.457), center = Vector3.new(-0.004, 3.157, 3.671) }
M.list["orelhao"] = { model = 120002184271839, image = 0, size = Vector3.new(4.178, 4.552, 3.460), center = Vector3.new(0.339, 2.273, -0.181) }
M.list["ovo_abacaxi"] = { model = 138307683447288, image = 0, size = Vector3.new(3.113, 4.572, 3.079), center = Vector3.new(-0.004, 2.286, 0.000) }
M.list["ovo_arcoiris"] = { model = 95423090736930, image = 0, size = Vector3.new(2.968, 3.739, 2.947), center = Vector3.new(0.007, 1.869, -0.001) }
M.list["ovo_boitata"] = { model = 89874394618065, image = 0, size = Vector3.new(3.188, 3.440, 3.210), center = Vector3.new(0.023, 1.720, 0.004) }
M.list["ovo_brasa"] = { model = 116867684676658, image = 0, size = Vector3.new(2.955, 3.618, 2.961), center = Vector3.new(-0.003, 1.809, -0.006) }
M.list["ovo_cacto"] = { model = 131666423853555, image = 0, size = Vector3.new(3.103, 3.837, 3.133), center = Vector3.new(0.027, 1.919, 0.000) }
M.list["ovo_comum"] = { model = 92932408635380, image = 0, size = Vector3.new(2.757, 3.442, 2.758), center = Vector3.new(-0.002, 1.721, 0.000) }
M.list["ovo_cordel"] = { model = 134533322234575, image = 0, size = Vector3.new(2.758, 3.496, 2.814), center = Vector3.new(0.000, 1.748, 0.000) }
M.list["ovo_cristal"] = { model = 135432067651195, image = 0, size = Vector3.new(3.096, 3.682, 3.080), center = Vector3.new(0.001, 1.841, -0.006) }
M.list["ovo_epico"] = { model = 70619029551761, image = 0, size = Vector3.new(2.824, 3.504, 2.823), center = Vector3.new(-0.004, 1.752, -0.005) }
M.list["ovo_gelo"] = { model = 78393689654436, image = 0, size = Vector3.new(2.891, 3.579, 2.871), center = Vector3.new(-0.016, 1.790, -0.034) }
M.list["ovo_lampiao"] = { model = 99833585390212, image = 0, size = Vector3.new(2.855, 3.653, 2.901), center = Vector3.new(-0.003, 1.826, 0.002) }
M.list["ovo_lendario"] = { model = 110256980099589, image = 0, size = Vector3.new(2.879, 3.512, 2.879), center = Vector3.new(0.000, 1.756, 0.000) }
M.list["ovo_luar"] = { model = 84222202198809, image = 0, size = Vector3.new(2.813, 3.482, 2.781), center = Vector3.new(-0.010, 1.741, -0.008) }
M.list["ovo_marajoara"] = { model = 122716348529785, image = 0, size = Vector3.new(2.752, 3.370, 2.752), center = Vector3.new(0.000, 1.685, 0.000) }
M.list["ovo_melancia"] = { model = 109449881304855, image = 0, size = Vector3.new(2.752, 3.887, 2.753), center = Vector3.new(0.003, 1.944, -0.004) }
M.list["ovo_mitico"] = { model = 132792515422740, image = 0, size = Vector3.new(2.832, 3.520, 2.837), center = Vector3.new(0.004, 1.760, 0.007) }
M.list["ovo_musgo"] = { model = 101818968077164, image = 0, size = Vector3.new(2.941, 3.621, 3.019), center = Vector3.new(-0.026, 1.811, 0.047) }
M.list["ovo_palha"] = { model = 73442524735964, image = 0, size = Vector3.new(2.993, 3.652, 2.972), center = Vector3.new(-0.002, 1.826, 0.015) }
M.list["ovo_pirarucu"] = { model = 107902417872136, image = 0, size = Vector3.new(2.949, 3.599, 2.961), center = Vector3.new(-0.011, 1.799, -0.000) }
M.list["ovo_poca"] = { model = 90082904091318, image = 0, size = Vector3.new(2.796, 3.467, 2.863), center = Vector3.new(-0.001, 1.733, -0.028) }
M.list["ovo_raio"] = { model = 131702335196540, image = 0, size = Vector3.new(2.856, 3.617, 2.926), center = Vector3.new(-0.001, 1.809, -0.036) }
M.list["ovo_raro"] = { model = 126337508839735, image = 0, size = Vector3.new(2.778, 3.457, 2.783), center = Vector3.new(-0.003, 1.729, -0.000) }
M.list["ovo_sorvete"] = { model = 122974446636941, image = 0, size = Vector3.new(2.949, 3.560, 2.957), center = Vector3.new(0.004, 1.780, 0.000) }
M.list["ovo_temporal"] = { model = 140175403758587, image = 0, size = Vector3.new(3.178, 3.700, 3.176), center = Vector3.new(-0.024, 1.850, -0.015) }
M.list["panela"] = { model = 72665357730004, image = 0, size = Vector3.new(5.898, 3.150, 3.693), center = Vector3.new(-0.310, 1.825, 0.002) }
M.list["panela__Valve"] = { model = 129865895856695, image = 0, size = Vector3.new(0.600, 0.930, 0.600), center = Vector3.new(0.000, 3.715, 0.000) }
M.list["paodequeijo"] = { model = 90274165854951, image = 0, size = Vector3.new(4.198, 3.657, 3.894), center = Vector3.new(0.001, 1.841, 0.000) }
M.list["pastel"] = { model = 93618938545943, image = 0, size = Vector3.new(4.700, 4.832, 2.640), center = Vector3.new(0.000, 2.412, -0.120) }
M.list["picole"] = { model = 77255233995959, image = 0, size = Vector3.new(2.999, 5.149, 2.878), center = Vector3.new(0.000, 2.525, 0.001) }
M.list["piranha"] = { model = 125986379464295, image = 0, size = Vector3.new(4.239, 4.842, 5.224), center = Vector3.new(0.002, 2.462, 0.383) }
M.list["potefeijao"] = { model = 128842162319371, image = 0, size = Vector3.new(4.416, 5.535, 3.769), center = Vector3.new(0.000, 2.768, 0.187) }
M.list["preguica"] = { model = 96146527256253, image = 0, size = Vector3.new(4.180, 5.546, 3.995), center = Vector3.new(0.000, 2.189, -0.056) }
M.list["queroquero"] = { model = 111870121569055, image = 0, size = Vector3.new(3.038, 5.953, 3.999), center = Vector3.new(-0.001, 2.988, -0.250) }
M.list["queroquero__WingL"] = { model = 76703001334758, image = 0, size = Vector3.new(0.912, 1.758, 2.308), center = Vector3.new(1.253, 2.470, 0.654) }
M.list["queroquero__WingR"] = { model = 137901254539221, image = 0, size = Vector3.new(0.951, 1.758, 2.988), center = Vector3.new(-1.272, 2.471, 0.314) }
M.list["racha1"] = { model = 130483359048958, image = 0, size = Vector3.new(1.938, 1.648, 2.781), center = Vector3.new(0.419, 2.208, -0.028) }
M.list["racha2"] = { model = 120590621803630, image = 0, size = Vector3.new(2.804, 2.170, 2.838), center = Vector3.new(0.028, 1.955, -0.000) }
M.list["racha3"] = { model = 137756341382398, image = 0, size = Vector3.new(2.864, 2.630, 2.851), center = Vector3.new(-0.007, 1.733, 0.005) }
M.list["rasgamortalha"] = { model = 84844160791813, image = 0, size = Vector3.new(4.635, 6.735, 3.893), center = Vector3.new(-0.044, 3.413, 0.247) }
M.list["saci"] = { model = 134529977728215, image = 0, size = Vector3.new(3.674, 5.994, 2.715), center = Vector3.new(0.138, 2.999, 0.080) }
M.list["saci__Swirl"] = { model = 135307331190195, image = 0, size = Vector3.new(3.042, 1.389, 3.033), center = Vector3.new(0.003, 0.856, -0.004) }
M.list["sagui"] = { model = 119146592358393, image = 0, size = Vector3.new(4.888, 4.655, 2.707), center = Vector3.new(-0.004, 2.328, -0.356) }
M.list["sagui__Tail"] = { model = 93080859819564, image = 0, size = Vector3.new(0.644, 3.564, 2.023), center = Vector3.new(0.047, 2.193, 1.625) }
M.list["sanfona"] = { model = 82983790411733, image = 0, size = Vector3.new(6.851, 5.098, 2.748), center = Vector3.new(0.001, 2.550, -0.124) }
M.list["sapo"] = { model = 114673425457164, image = 0, size = Vector3.new(4.138, 4.682, 3.886), center = Vector3.new(0.000, 2.315, 0.083) }
M.list["tamandua"] = { model = 94981655398335, image = 0, size = Vector3.new(2.996, 3.899, 6.458), center = Vector3.new(0.001, 1.900, -1.030) }
M.list["tamandua__Tail"] = { model = 94429932417184, image = 0, size = Vector3.new(1.516, 2.529, 3.162), center = Vector3.new(0.014, 2.155, 3.085) }
M.list["tatubola"] = { model = 75713226793452, image = 0, size = Vector3.new(3.298, 3.954, 5.295), center = Vector3.new(0.001, 1.978, -0.450) }
M.list["tatubola__Tail"] = { model = 91225499220421, image = 0, size = Vector3.new(0.600, 0.899, 1.678), center = Vector3.new(0.000, 0.950, 2.539) }
M.list["tucano"] = { model = 88232620937470, image = 0, size = Vector3.new(4.982, 4.619, 5.236), center = Vector3.new(0.609, 2.309, -1.120) }
M.list["tucano__Blades"] = { model = 116484263071493, image = 0, size = Vector3.new(1.300, 0.080, 1.300), center = Vector3.new(2.300, 0.460, -0.900) }
M.list["urubu"] = { model = 82965148057370, image = 0, size = Vector3.new(3.719, 5.895, 4.442), center = Vector3.new(0.001, 2.967, -0.252) }
M.list["vagalume"] = { model = 74441758416458, image = 0, size = Vector3.new(2.913, 5.485, 2.697), center = Vector3.new(-0.003, 2.736, -0.049) }
M.list["vagalume__WingL"] = { model = 139124919649243, image = 0, size = Vector3.new(2.498, 1.667, 0.300), center = Vector3.new(1.750, 4.130, 0.600) }
M.list["vagalume__WingR"] = { model = 110320484271980, image = 0, size = Vector3.new(2.497, 1.666, 0.300), center = Vector3.new(-1.750, 4.129, 0.600) }
M.list["ventilador"] = { model = 93503976571818, image = 0, size = Vector3.new(4.055, 3.799, 3.863), center = Vector3.new(0.121, 2.251, -0.184) }
M.list["ventilador__Blades"] = { model = 110013872042735, image = 0, size = Vector3.new(6.490, 0.442, 6.483), center = Vector3.new(-0.004, 4.200, 0.000) }
M.hubs["chinelo"] = { Hair = Vector3.new(0.000, 3.525, 0.579) }
M.hubs["ventilador"] = { Blades = Vector3.new(0.000, 4.200, 0.000) }
M.hubs["panela"] = { Valve = Vector3.new(0.000, 3.550, 0.000) }
M.hubs["tucano"] = { Blades = Vector3.new(2.300, 0.480, -0.900) }
M.hubs["saci"] = { Swirl = Vector3.new(0.000, 1.200, 0.000) }
M.hubs["curupira"] = { Hair = Vector3.new(0.000, 4.600, 0.000) }
M.hubs["boitata"] = { Hair = Vector3.new(0.000, 4.900, 0.000) }
M.hubs["vagalume"] = { WingL = Vector3.new(0.600, 4.000, 0.600), WingR = Vector3.new(-0.600, 4.000, 0.600) }
M.hubs["morcego"] = { WingL = Vector3.new(1.150, 3.000, 0.300), WingR = Vector3.new(-1.150, 3.000, 0.300) }
M.hubs["galotempo"] = { WingL = Vector3.new(1.300, 2.400, 0.100), WingR = Vector3.new(-1.300, 2.400, 0.100), Hair = Vector3.new(0.000, 2.400, 1.450) }
M.hubs["frevo"] = { Blades = Vector3.new(0.000, 5.300, 0.000) }
M.hubs["gatochoque"] = { Tail = Vector3.new(0.000, 1.120, 0.850) }
M.hubs["oncapreta"] = { Tail = Vector3.new(0.000, 2.100, 2.700) }
M.hubs["lobisomem"] = { Tail = Vector3.new(0.000, 1.700, 1.300) }
M.hubs["jacare"] = { Tail = Vector3.new(0.000, 1.500, 2.500) }
M.hubs["caramelo"] = { Tail = Vector3.new(0.000, 1.900, 1.700) }
M.hubs["calango"] = { Tail = Vector3.new(0.000, 0.950, 0.900) }
M.hubs["sagui"] = { Tail = Vector3.new(0.000, 0.900, 0.850) }
M.hubs["tatubola"] = { Tail = Vector3.new(0.000, 1.100, 2.000) }
M.hubs["tamandua"] = { Tail = Vector3.new(0.000, 2.000, 2.000) }
M.hubs["loboguara"] = { Tail = Vector3.new(0.000, 3.500, 2.100) }
M.hubs["mariposa"] = { WingL = Vector3.new(0.560, 2.950, 0.520), WingR = Vector3.new(-0.540, 2.960, 0.510) }
M.hubs["queroquero"] = { WingL = Vector3.new(0.820, 2.770, 0.160), WingR = Vector3.new(-0.820, 2.790, 0.150) }
M.hubs["maritaca"] = { WingL = Vector3.new(0.780, 2.630, 0.100), WingR = Vector3.new(-0.760, 2.640, 0.100) }
M.hubs["arara"] = { WingL = Vector3.new(0.780, 2.850, 0.100), WingR = Vector3.new(-0.740, 2.840, 0.140) }

return M

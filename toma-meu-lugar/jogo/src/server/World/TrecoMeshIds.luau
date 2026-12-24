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
M.list["boitata"] = { model = 106428434961532, image = 0, size = Vector3.new(4.163, 5.047, 5.534), center = Vector3.new(-0.016, 2.874, -0.420) }
M.list["boitata__Hair"] = { model = 139608716121563, image = 0, size = Vector3.new(1.298, 2.850, 2.506), center = Vector3.new(0.000, 4.955, -0.066) }
M.list["boto"] = { model = 79550600922469, image = 0, size = Vector3.new(3.945, 4.494, 4.728), center = Vector3.new(-0.001, 2.309, -0.621) }
M.list["brigadeiro"] = { model = 71287821344004, image = 0, size = Vector3.new(3.746, 5.512, 3.678), center = Vector3.new(0.002, 3.056, -0.001) }
M.list["caixadagua"] = { model = 136384431424279, image = 0, size = Vector3.new(4.694, 4.366, 3.997), center = Vector3.new(0.351, 2.164, -0.001) }
M.list["calhambeque"] = { model = 79014027460087, image = 0, size = Vector3.new(4.648, 3.950, 5.449), center = Vector3.new(0.074, 1.975, 0.125) }
M.list["capivara"] = { model = 102698643937834, image = 0, size = Vector3.new(3.697, 5.104, 5.343), center = Vector3.new(0.000, 2.553, -0.172) }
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
M.list["lua"] = { model = 97321699083434, image = 0, size = Vector3.new(3.824, 5.933, 1.899), center = Vector3.new(-0.086, 2.837, -0.001) }
M.list["mandacaru"] = { model = 140403302596956, image = 0, size = Vector3.new(5.583, 5.768, 2.542), center = Vector3.new(-0.002, 2.865, 0.000) }
M.list["melancia"] = { model = 125253461353580, image = 0, size = Vector3.new(6.198, 3.694, 1.700), center = Vector3.new(0.001, 1.813, -0.050) }
M.list["morcego"] = { model = 112715451276461, image = 0, size = Vector3.new(2.899, 5.166, 3.995), center = Vector3.new(0.000, 2.517, 0.471) }
M.list["morcego__WingL"] = { model = 87966373665288, image = 0, size = Vector3.new(3.023, 3.451, 0.518), center = Vector3.new(2.583, 3.067, 0.429) }
M.list["morcego__WingR"] = { model = 107302427902627, image = 0, size = Vector3.new(3.026, 3.444, 0.515), center = Vector3.new(-2.582, 3.067, 0.428) }
M.list["mula"] = { model = 96394281422502, image = 0, size = Vector3.new(2.698, 6.855, 5.824), center = Vector3.new(0.000, 3.421, 0.014) }
M.list["nuvem"] = { model = 96762625202055, image = 0, size = Vector3.new(5.546, 5.229, 6.304), center = Vector3.new(0.057, 2.576, 1.602) }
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
M.list["racha1"] = { model = 130483359048958, image = 0, size = Vector3.new(1.938, 1.648, 2.781), center = Vector3.new(0.419, 2.208, -0.028) }
M.list["racha2"] = { model = 120590621803630, image = 0, size = Vector3.new(2.804, 2.170, 2.838), center = Vector3.new(0.028, 1.955, -0.000) }
M.list["racha3"] = { model = 137756341382398, image = 0, size = Vector3.new(2.864, 2.630, 2.851), center = Vector3.new(-0.007, 1.733, 0.005) }
M.list["saci"] = { model = 134529977728215, image = 0, size = Vector3.new(3.674, 5.994, 2.715), center = Vector3.new(0.138, 2.999, 0.080) }
M.list["saci__Swirl"] = { model = 135307331190195, image = 0, size = Vector3.new(3.042, 1.389, 3.033), center = Vector3.new(0.003, 0.856, -0.004) }
M.list["sanfona"] = { model = 82983790411733, image = 0, size = Vector3.new(6.851, 5.098, 2.748), center = Vector3.new(0.001, 2.550, -0.124) }
M.list["tucano"] = { model = 88232620937470, image = 0, size = Vector3.new(4.982, 4.619, 5.236), center = Vector3.new(0.609, 2.309, -1.120) }
M.list["tucano__Blades"] = { model = 116484263071493, image = 0, size = Vector3.new(1.300, 0.080, 1.300), center = Vector3.new(2.300, 0.460, -0.900) }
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

return M

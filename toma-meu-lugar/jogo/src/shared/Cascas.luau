--!strict
-- GERADO por ferramentas-teste/esculpir/gen_cascas.py. A casca quebrada de cada ovo: pintura do topo, da base e a cor dos cacos.

export type Casca = { topo: string, base: string, cor: Color3 }
local Cascas: { [string]: Casca } = {
	comum = { topo = "rbxassetid://81858333129140", base = "rbxassetid://109801314457786", cor = Color3.fromRGB(220, 172, 128) },
	raro = { topo = "rbxassetid://126462283808526", base = "rbxassetid://84362610322240", cor = Color3.fromRGB(188, 190, 216) },
	epico = { topo = "rbxassetid://93959407737666", base = "rbxassetid://140505420968046", cor = Color3.fromRGB(196, 58, 85) },
	lendario = { topo = "rbxassetid://135235215705005", base = "rbxassetid://70377227671929", cor = Color3.fromRGB(177, 115, 22) },
	mitico = { topo = "rbxassetid://133781840813519", base = "rbxassetid://86628176583530", cor = Color3.fromRGB(200, 142, 179) },
	melancia = { topo = "rbxassetid://85283965607758", base = "rbxassetid://83469242834825", cor = Color3.fromRGB(121, 143, 67) },
	abacaxi = { topo = "rbxassetid://122308340762072", base = "rbxassetid://117748526041964", cor = Color3.fromRGB(205, 176, 45) },
	marajoara = { topo = "rbxassetid://89057210234074", base = "rbxassetid://125777343951124", cor = Color3.fromRGB(211, 198, 170) },
	pirarucu = { topo = "rbxassetid://108575728485302", base = "rbxassetid://111824258638194", cor = Color3.fromRGB(134, 137, 120) },
	gelo = { topo = "rbxassetid://76098325831382", base = "rbxassetid://90592612263336", cor = Color3.fromRGB(145, 202, 233) },
	sorvete = { topo = "rbxassetid://138368776757859", base = "rbxassetid://95984398373496", cor = Color3.fromRGB(204, 137, 70) },
	cordel = { topo = "rbxassetid://78738816229607", base = "rbxassetid://112734662311998", cor = Color3.fromRGB(217, 202, 166) },
	cacto = { topo = "rbxassetid://121162220595341", base = "rbxassetid://138148177489554", cor = Color3.fromRGB(101, 156, 99) },
	brasa = { topo = "rbxassetid://70582823894377", base = "rbxassetid://138308635762260", cor = Color3.fromRGB(101, 46, 34) },
	boitata = { topo = "rbxassetid://134673779635495", base = "rbxassetid://107246125674950", cor = Color3.fromRGB(237, 175, 63) },
	musgo = { topo = "rbxassetid://87327483657159", base = "rbxassetid://81294813884123", cor = Color3.fromRGB(109, 106, 58) },
	cristal = { topo = "rbxassetid://109850257808768", base = "rbxassetid://119673622413386", cor = Color3.fromRGB(123, 109, 146) },
	palha = { topo = "rbxassetid://83221425930156", base = "rbxassetid://120159184468311", cor = Color3.fromRGB(210, 183, 113) },
	lampiao = { topo = "rbxassetid://127894535297759", base = "rbxassetid://140367436272320", cor = Color3.fromRGB(197, 169, 97) },
	luar = { topo = "rbxassetid://88484545856636", base = "rbxassetid://117602240379788", cor = Color3.fromRGB(243, 223, 175) },
	poca = { topo = "rbxassetid://117189232678004", base = "rbxassetid://108090565067358", cor = Color3.fromRGB(80, 156, 215) },
	temporal = { topo = "rbxassetid://110199065429667", base = "rbxassetid://125050223286649", cor = Color3.fromRGB(150, 164, 213) },
	raio = { topo = "rbxassetid://74734864806450", base = "rbxassetid://80177489065705", cor = Color3.fromRGB(35, 42, 77) },
	arcoiris = { topo = "rbxassetid://110580377677934", base = "rbxassetid://95469111279782", cor = Color3.fromRGB(207, 181, 191) },
}
return Cascas

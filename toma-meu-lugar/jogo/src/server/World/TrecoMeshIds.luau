--!strict
-- GERADO por ferramentas (mesh/gen_luau.py). Não editar à mão.
-- Modelos esculpidos (malha lisa + rosto pintado na textura) enviados para a conta dona do jogo.
-- size/center em studs, no espaço do Treco (base em y = 0, cara para -Z).

export type Entry = { model: number, image: number, size: Vector3, center: Vector3 }

local M = {}
M.rot = CFrame.Angles(math.rad(0), math.rad(0), math.rad(0))
M.list = {} :: { [string]: Entry }
M.hubs = {} :: { [string]: { [string]: Vector3 } }
M.hubs["chinelo"] = { Hair = Vector3.new(0.000, 3.525, 0.579) }
M.hubs["ventilador"] = { Blades = Vector3.new(0.000, 4.200, 0.000) }
M.hubs["panela"] = { Valve = Vector3.new(0.000, 3.550, 0.000) }
M.hubs["tucano"] = { Blades = Vector3.new(2.300, 0.480, -0.900) }
M.hubs["saci"] = { Swirl = Vector3.new(0.000, 1.200, 0.000) }
M.hubs["curupira"] = { Hair = Vector3.new(0.000, 4.600, 0.000) }

return M

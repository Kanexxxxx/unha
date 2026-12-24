local SSS = game:GetService("ServerScriptService")
local RS = game:GetService("ReplicatedStorage")
require(RS.Shared.Net).init()
local t0 = os.clock()
require(SSS.Server.Systems.World).init()
print("mundo s", os.clock() - t0)
local P = require(SSS.Server.World.Plantio)
local n, tris, por, reg = 0, 0, {}, {}
for _, d in workspace.Plantio:GetDescendants() do
	if d:GetAttribute("Arvore") then n += 1 por[d.Name] = (por[d.Name] or 0) + 1 reg[d.Parent.Name] = (reg[d.Parent.Name] or 0) + 1 end
end
print("arvores", n, P.arvores, "props", #P.props, "instancias", #workspace:GetDescendants())
for k, v in por do print(k, v) end
for k, v in reg do print("REG", k, v) end
return "ok"

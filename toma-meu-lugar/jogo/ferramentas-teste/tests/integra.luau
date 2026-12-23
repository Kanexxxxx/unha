-- liga os sistemas de verdade no servidor e confere as regras novas
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")
local out = {}
local function ok(name, v, extra) table.insert(out, (if v then "PASSOU " else "FALHOU ") .. name .. (if extra then "  " .. tostring(extra) else "")) end
require(RS.Shared.Net).init()
local Sys = SSS.Server.Systems
local t0 = os.clock()
for _, name in { "PlayerData", "Economy", "Monetization", "World", "Nests", "Viagem", "Thieves", "Ring", "Records", "Combat", "Body" } do
	local good, mod = pcall(require, Sys[name])
	if not good then ok("carregar " .. name, false, mod) continue end
	if mod.init then local g, e = pcall(mod.init); if not g then ok("init " .. name, false, e) end end
end
ok("tudo iniciou", true, string.format("%.1f s", os.clock() - t0))
local Ilhas = require(RS.Shared.Ilhas)
local Ovos = require(RS.Shared.Ovos)
local Trecos = require(RS.Shared.Trecos)
local Perigos = require(RS.Shared.Perigos)
local Relevo = require(RS.Shared.Relevo)
local Poderes = require(RS.Shared.Poderes)
local A = require(SSS.Server.World.Arquipelago)
local Nests = require(Sys.Nests)
local Viagem = require(Sys.Viagem)
local Ids = require(SSS.Server.World.TrecoMeshIds)
-- toda peça usada existe
local falta = {}
for _, o in Ovos.List do
	if not Ids.list["ovo_" .. o.id] then table.insert(falta, "ovo_" .. o.id) end
	for _, p in o.pool do if not Trecos.get(p.id) then table.insert(falta, "treco " .. p.id) end end
end
for _, t in Trecos.List do if not Ids.list[t.id] then table.insert(falta, t.id) end if not Poderes.get(t.id) and t.rarity ~= "comum" then table.insert(falta, "traje " .. t.id) end end
ok("todo ovo e Treco tem malha e traje", #falta == 0, table.concat(falta, ","))
local moldes = RS:FindFirstChild("Moldes")
local semMolde = {}
for _, k in { "racha1", "racha2", "racha3", "casca_topo", "casca_base", "casca_caco", "per_melancia", "per_piranha", "per_gelo", "per_feijao", "Ovo_feijao" } do if k ~= "Ovo_feijao" and not (moldes and moldes:FindFirstChild(k)) then table.insert(semMolde, k) end end
ok("moldes", #semMolde == 0, table.concat(semMolde, ","))
-- ilhas
local rp = RaycastParams.new()
for _, i in Ilhas.List do
	local info = A.list[i.id]
	if not info then ok("ilha " .. i.id, false, "não montou") continue end
	local n = 0
	for _, d in info.model:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
	-- chegada: tem chão perto e nada em cima da cabeça
	local l = Ilhas.landOut(i)
	local h = workspace:Raycast(l + Vector3.new(0, 30, 0), Vector3.new(0, -80, 0), rp)
	ok("chegada " .. i.id, h ~= nil and math.abs(h.Position.Y - l.Y) < 9, h and string.format("chão %.1f abaixo, bate em %s, %d peças, %d cantos", l.Y - h.Position.Y, h.Instance.Name, n, #info.spots))
	-- cantos de ovo: alcançáveis (não enterrados em peça)
	local ruins = {}
	for _, s in info.spots do
		local lp = info.frame:PointToObjectSpace(s)
		local up = workspace:Raycast(s + Vector3.new(0, 0.6, 0), Vector3.new(0, 6, 0), rp)
		local o = OverlapParams.new()
		local hit = workspace:GetPartBoundsInRadius(s + Vector3.new(0, 2.4, 0), 1.2, o)
		local bad = false
		for _, p in hit do if p.Parent == info.model and p.CanCollide then
			local r = workspace:Raycast(s + Vector3.new(0, 12, 0), Vector3.new(0, -11.6, 0), rp)
			if r and r.Instance ~= workspace.Terrain then bad = r.Instance.Name end end end
		if bad or s.Y < i.y - 7 or up then table.insert(ruins, string.format("(%d,%d %s%s)", lp.X, lp.Z, tostring(bad), if up then " teto " .. up.Instance.Name else "")) end
	end
	ok("cantos " .. i.id, #ruins == 0, table.concat(ruins, " "))
	-- perigo roda sem erro
	local g, e = pcall(function() for t = 0, 30, 0.37 do for _, p in Perigos.at(i.id, 1.7e9 + t) do assert(p.pos.X == p.pos.X and math.abs(p.pos.X) < 200 and math.abs(p.pos.Z) < 200, p.key) end end end)
	ok("perigos " .. i.id, g, e)
	-- voo de ida e volta não bate em nada no meio
	local from, to = Ilhas.padOut(i).Position + Vector3.new(0, 3, 0), l
	local hitN = nil
	local prev = Ilhas.flight(from, to, 0.04)
	for k = 5, 97 do local p = Ilhas.flight(from, to, k / 100); local r = workspace:Raycast(prev, p - prev, rp); if r then hitN = r.Instance.Name .. " u=" .. k break end prev = p end
	ok("voo " .. i.id, hitN == nil, hitN)
end
-- arco da melancia dá passagem; panela tem porta
local fe = A.list.feira
if fe then
	local a = (fe.frame * CFrame.new(0, Relevo.height("feira", 0, 60) + 4, 58)).Position
	local r = workspace:Raycast(a, -fe.frame.LookVector * 34, rp)
	ok("passar por dentro do arco de melancia", r == nil, r and r.Instance.Name)
end
-- ovos das ilhas não gastam a cota da Chocadeira
for _, i in Ilhas.List do for _ = 1, 4 do Viagem.sprout(i.id) end end
ok("ovo brota nas 5 ilhas", (function() for _, i in Ilhas.List do if Nests.wildCount(i.id) < 3 then return false end end return true end)())
ok("cota do quintal intacta", Nests.groundEggCount() == 0, Nests.groundEggCount())
-- poderes
local s = Poderes.sum({ "saci", "feijoada", "mula", "boitata", "coxinha" })
ok("poderes somam", math.abs(s.choca - 0.5) < 1e-6 and s.forca == 6 and math.abs(s.renda - 0.3) < 1e-6)
-- chances fecham
local cont = {}
for k = 0, 999 do local o = Ovos.get("boitata"); local id = Ovos.pickFrom(o.pool, k / 1000); cont[id] = (cont[id] or 0) + 1 end
local tx = {} for k, v in cont do table.insert(tx, k .. "=" .. v) end
ok("sorteio", true, table.concat(tx, " "))
table.insert(out, "instâncias " .. #workspace:GetDescendants())
return table.concat(out, "\n")

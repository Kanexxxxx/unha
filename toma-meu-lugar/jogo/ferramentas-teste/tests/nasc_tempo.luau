-- Nenhum nascimento pode sumir cedo: mede a cena do começo ao fim, a fila e o toque
require(game:GetService("ReplicatedStorage").Shared.Net).init()
local C = game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui = require(C.Lib.Ui)
local sg = Instance.new("SurfaceGui") sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize = Vector2.new(844, 390) sg.Parent = workspace
Ui.setTestHost(sg)
local N = require(C.Controllers.Nascimento) N.init()
local Config = require(game.ReplicatedStorage.Shared.Config)
local Trecos = require(game.ReplicatedStorage.Shared.Trecos)
local TM = require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes()
local ids, ovos = {}, {}
for _, t in Trecos.List do table.insert(ids, t.id) end
table.sort(ids)
TM.publishTemplates(ids, { "comum", "raro", "epico", "lendario", "mitico" })
local ok, ruim = 0, 0
local function ve(c, m) if c then ok += 1 else ruim += 1 print("FALHOU " .. m) end end
local MIN = { 7, 7.5, 9, 16, 18 }
local curtos = { math.huge, math.huge, math.huge, math.huge, math.huge }
local n = 0
for _, id in ids do
	local t = Trecos.get(id)
	local r = Config.RarityOrder[t.rarity]
	local c = N.build(N.root(), id, t.rarity, true, t.rarity)
	ve(c ~= nil, id .. " sem cena")
	if c then
		n += 1
		curtos[r] = math.min(curtos[r], c.total)
		ve(c.total >= MIN[r], `{id} curta: {c.total}`)
		ve(c.total - c.carta >= 3, `{id} pouco tempo de leitura: {c.total - c.carta}`)
		ve(c.burst >= 1.9, `{id} sem suspense: {c.burst}`)
		ve(#c.sons > 3, id .. " sem som de ovo")
		for i = 0, 24 do c.draw(c.total * i / 24) end
		c.root:Destroy()
	end
	if n % 8 == 0 then task.wait() end
end
print(`cenas {n}  menor duracao por raridade {table.concat(curtos, " ")}`)
-- ao vivo: dois pedidos juntos; o segundo espera o primeiro acabar
local fim = false
local t0 = os.clock()
task.spawn(function() N.show("coxinha", "comum", true, "comum") fim = true end)
task.wait(0.3)
N.show("sagui", "comum", false, "comum")
ve(N.esperando() == 1, "segundo nao ficou na fila")
local botao = N.root():FindFirstChild("SeguraToque", true)
ve(botao ~= nil and botao.Active and botao.AbsoluteSize.X >= 800, "toque nao e segurado")
task.wait(4)
ve(N.root():FindFirstChild("Nascimento") ~= nil, "sumiu antes de 4 s")
while not fim and os.clock() - t0 < 30 do task.wait(0.1) end
local d = os.clock() - t0
print("duas cenas ao vivo", d)
ve(fim and d > 13, "duas cenas acabaram cedo: " .. d)
ve(N.root():FindFirstChild("Nascimento") == nil, "sobrou cena na tela")
print("PASSOU " .. ok .. " FALHOU " .. ruim)
return ""

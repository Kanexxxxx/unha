-- liga todos os controladores do celular na ordem do jogo e acusa erro de carga, de montagem ou de partida
local RS=game:GetService("ReplicatedStorage") require(RS.Shared.Net).init()
local Client=game:GetService("StarterPlayer").StarterPlayerScripts.Client
local p=Instance.new("Part") p.Parent=workspace local sg=Instance.new("SurfaceGui") sg.CanvasSize=Vector2.new(844,390) sg.Parent=p
require(Client.Lib.Ui).setTestHost(sg)
local src=nil local ordem={} for _,m in Client.Controllers:GetChildren() do table.insert(ordem,m.Name) end
local ORD={
	"State",
	"Audio",
	"Music",
	"Hud",
	"Chamado",
	"Animate",
	"Vida",
	"Aura",
	"Combat",
	"Cards",
	"Vestir",
	"Ficha",
	"Shop",
	"Mochila",
	"Album",
	"Daily",
	"Renascer",
	"Filme",
	"Tutorial",
	"Nascimento",
	"Fx",
	"Ring",
	"Voo",
	"Luva",
	"Mundo",
	"Mexe",
	"Usos",
	"Cesta",
	"Ranking",
	"Moradores",
	"Balanco",
	"Mapa",
	"Transicao",
	"Portas",
	"Companheiro",
	"Quermesse",
	"Casas",
	"Clima",
	"Passos",
	"Sentir",
	"Olho",
}
local faltou={} for _,n in ordem do if not table.find(ORD,n) then table.insert(faltou,n) end end
print("fora da ordem:",table.concat(faltou," "))
local ok,bad=0,0 local mods={}
for _,n in ORD do local o,m=pcall(require,Client.Controllers[n]) if o then mods[n]=m ok+=1 else bad+=1 print("FALHOU carga",n,m) end end
for _,n in ORD do local m=mods[n] if m and type(m.init)=="function" then local o,e=pcall(m.init) if o then ok+=1 else bad+=1 print("FALHOU init",n,e) end end end
print("TOTAL",ok+bad,"falhas",bad)

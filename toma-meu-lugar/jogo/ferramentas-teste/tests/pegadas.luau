-- pegadas.luau: cada calçado e cada bicho deixa a sua marca; pé sujo suja o chão limpo; nada se acumula
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
require(RS.Shared.Net).init() require(SSS.Server.Systems.World).init()
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client
local T,F=0,0 local function t(n,c,x) T+=1 if not c then F+=1 print("FALHOU",n,x) end end
local P=require(Cl.Lib.Pegadas) local Pa=require(Cl.Controllers.Passos) local C=require(Cl.Controllers.Companheiro)
C.init() P.init()
local Cat=require(RS.Shared.Catalog) local Tr=require(RS.Shared.Trecos)
local M=Enum.Material local V=Vector3.new
local function vivas() local l={} for _,q in P._placas do if q.gone>0 then table.insert(l,q) end end return l end
local function limpa() for _,q in P._placas do q.gone=0 q.gui.Enabled=false end end
t("44 placas",#P._placas==44,#P._placas)
for _,s in Cat.Shoes do t("sola "..s.id,P.SOLA[s.id]~=nil) end
for _,m in Tr.List do t("rastro "..m.id,P.BICHO[m.id]~=nil) end
local usados={} for _,d in P.BICHO do usados[d.d]=true t("desenho existe",d.d>=0 and d.d<=19) end
local n=0 for _ in usados do n+=1 end t("rastros variados",n>=14,n)
-- direção: o topo do desenho aponta para onde anda; o Curupira ao contrário
limpa() Pa.bicho("caramelo",M.Snow,V(0,500,0),V(0,1,0),V(0,0,-6),1,1,nil) local q=vivas()[1]
t("deita para o céu",q and q.p.CFrame.LookVector:Dot(V(0,1,0))>.99) t("aponta para a frente",q and q.p.CFrame.UpVector:Dot(V(0,0,-1))>.99)
t("pata direita fica à direita",q and q.p.Position.X>0.1,q and q.p.Position)
limpa() Pa.bicho("curupira",M.Snow,V(0,500,0),V(0,1,0),V(0,0,-6),1,1,nil) q=vivas()[1] t("curupira ao contrário",q and q.p.CFrame.UpVector:Dot(V(0,0,1))>.99)
-- pé sujo: sai da lama e marca a madeira por alguns passos, cada vez mais fraco; no capim limpa
limpa() local pe=Pa.bicho("caramelo",M.Mud,V(0,500,0),V(0,1,0),V(0,0,-6),1,1,nil) t("lama gruda",pe~=nil and pe.resta==8)
local fracos={} for i=1,12 do limpa() pe=Pa.bicho("caramelo",M.WoodPlanks,V(0,500,-i),V(0,1,0),V(0,0,-6),1,1,pe) local v=vivas() table.insert(fracos,#v>0 and v[1].alfa or 1) end
t("suja a madeira",fracos[1]<.6,fracos[1]) t("vai sumindo",fracos[6]>fracos[1],fracos[6]) t("acaba",fracos[9]==1 and fracos[12]==1)
limpa() pe=Pa.bicho("caramelo",M.Mud,V(0,500,0),V(0,1,0),V(0,0,-6),1,1,nil) pe=Pa.bicho("caramelo",M.Grass,V(0,500,0),V(0,1,0),V(0,0,-6),1,1,pe) t("capim limpa o pé",pe==nil)
limpa() Pa.bicho("caramelo",M.Grass,V(0,500,0),V(0,1,0),V(0,0,-6),1,1,nil) t("capim não marca",#vivas()==0)
limpa() pe=Pa.bicho("caramelo",M.Water,V(0,500,0),V(0,1,0),V(0,0,-6),1,1,nil) t("água não marca, molha",#vivas()==0 and pe~=nil)
-- beira: metade do pé para fora do tronco não deixa marca no ar
do local b=Instance.new("Part") b.Anchored=true b.Size=V(2,1,20) b.Position=V(0,499.5,0) b.Parent=workspace local rq=RaycastParams.new()
 limpa() Pa.bicho("caramelo",M.Snow,V(0,500,0),V(0,1,0),V(0,0,-6),1,1,nil,rq) t("em cima da peça marca",#vivas()==1)
 limpa() Pa.bicho("caramelo",M.Snow,V(.9,500,0),V(0,1,0),V(0,0,-6),1,1,nil,rq) t("fora da beira não marca",#vivas()==0) b:Destroy() end
-- some sozinha
limpa() Pa.bicho("sapo",M.Snow,V(0,500,0),V(0,1,0),V(0,0,-6),1,1,nil) q=vivas()[1] P.passa(os.clock()+q.stay*.9) t("some devagar",q.img.ImageTransparency>q.alfa+.1) P.passa(os.clock()+q.stay+1) t("apaga",not q.gui.Enabled and q.gone==0)
-- companheiros de verdade andando na areia do sertão e na neve
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}
local anda,voa=0,0
local ch={} for x=-900,900,60 do for z=-900,900,60 do local h=workspace:Raycast(V(x,200,z),V(0,-400,0),rp) if h and (h.Material==M.Snow or h.Material==M.Sand) and h.Normal.Y>.97 then table.insert(ch,h.Position) end end end
t("achou neve ou areia",#ch>5,#ch)
for i,m in Tr.List do limpa() local a=ch[i%#ch+1] local c=C.make(m.id,a,nil) if c then local ti=os.clock()
  for s=1,150 do ti+=1/60 local p=a+V(s*12/60,2.2,0) local h=workspace:Raycast(p+V(0,40,0),V(0,-90,0),rp) if h then p=h.Position+V(0,2.2,0) end C.step(c,CFrame.lookAt(p,p+V(1,0,0)),12,false,ti,1/60,2.2) end
  local v=vivas() if c.air then voa+=1 t(m.id.." voa e não pisa",#v==0,#v) else anda+=1 local fim=workspace:Raycast(c.pos+V(0,3,0),V(0,-9,0),rp) t(m.id.." deixa rastro",#v>0 or fim~=nil and (fim.Material==M.Grass or fim.Material==M.Rock),`{#v} {a} {workspace:Raycast(c.pos+V(0,3,0),V(0,-9,0),rp)}`) for _,q in v do local tp=RaycastParams.new() tp.FilterDescendantsInstances={c.being.model} local h=workspace:Raycast(q.p.Position+V(0,.3,0),V(0,-12,0),tp) local d=h and q.p.Position.Y-h.Position.Y or 99 if math.abs(d)>.6 then t(m.id.." rastro no ar",false,`{d} {q.p.Position} {h and h.Instance.Name}`) break end end t(m.id.." rastro não emenda",#v<=40,#v) end
  c.being.model:Destroy() end end
print("andam",anda,"voam",voa) print("TOTAL",T,"falhas",F)

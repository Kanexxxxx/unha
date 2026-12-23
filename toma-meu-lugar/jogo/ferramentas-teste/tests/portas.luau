local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0
local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
require(RS.Shared.Net).init()
local Sv=SSS.Server
for _,name in {"PlayerData","Economy","Monetization","World","Nests","Viagem","Portas","Companheiro"} do
 local m=require(Sv.Systems[name]) if m.init then local g,e=pcall(m.init) if not g then t("init "..name,false,e) end end end
local Portas=require(Sv.Systems.Portas) local Plantio=require(Sv.World.Plantio)
t("nove portas",#Plantio.portas==9,#Plantio.portas)
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}
for _,d in Plantio.portas do
 local e=Portas.exit(d) local h=workspace:Raycast(e.Position+Vector3.new(0,12,0),Vector3.new(0,-40,0),rp)
 local gap=h and e.Position.Y-h.Position.Y
 t("saída de "..d.id.." no chão seco",h~=nil and h.Material~=Enum.Material.Water and gap>2.4 and gap<6,gap)
 local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Exclude op.FilterDescendantsInstances={workspace.Terrain,d.model}
 local hits={} for _,p in workspace:GetPartBoundsInBox(e*CFrame.new(0,0.6,0),Vector3.new(4,5,4),op) do if p.CanCollide then table.insert(hits,p:GetFullName()) end end
 t("saída de "..d.id.." sem nada no caminho",#hits==0,hits[1])
 t("porta "..d.id.." acha a si mesma",Portas.nearest(e.Position,20)==d)
end
-- cliente: portas e companheiros de verdade, sem gente
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client
local PC=require(Cl.Controllers.Portas)
for _,d in Plantio.portas do PC._setup(d.model) end
t("cliente achou as portas",#PC._doors==9,#PC._doors)
local q for _,d in PC._doors do if d.id=="quintal" then q=d end end
for i=1,120 do PC._step(q,q.at+Vector3.new(6,0,0),i/30,1/30) end
t("porta do quintal se escancara",q.open>90,q.open)
for i=1,200 do PC._step(q,q.at+Vector3.new(60,0,0),5+i/30,1/30) end
t("e volta a encostar",q.open<40 and q.open>10,q.open)
local f=Instance.new("Folder") f.Name="Companheiros" f.Parent=workspace
local CC=require(Cl.Controllers.Companheiro) pcall(CC.init)
local Vida=require(Cl.Controllers.Vida)
local Trecos=require(RS.Shared.Trecos)
local base=Plantio.ground(0,40)+Vector3.new(0,3,0)
local ruim={} local n=0
for _,d in Trecos.List do
 local m=CC.make(d.id,base+Vector3.new(4,-3,0),nil)
 if not m then table.insert(ruim,d.id.." não nasceu") continue end
 n+=1 local me=CFrame.new(base) local clock=os.clock() local far,low,high=0,99,-99
 for i=1,300 do
  local tt=clock+i/30 local sp=if i<150 then 20 else 0
  me=me*CFrame.new(0,0,-sp/30) local g=Plantio.ground(me.X,me.Z) me=CFrame.new(me.X,g.Y+3,me.Z)
  local good,err=pcall(function() CC.step(m,me,sp,i%60<4,tt,1/30) Vida._step(m.being,tt,1/30,me.Position) end)
  if not good then table.insert(ruim,d.id..": "..tostring(err)) break end
  if i>60 then far=math.max(far,(m.pos-me.Position).Magnitude) low=math.min(low,m.pos.Y-(me.Y-3)) high=math.max(high,m.pos.Y-(me.Y-3)) end
 end
 if far>22 then table.insert(ruim,("%s fica longe %.0f"):format(d.id,far)) end
 if low<-3 then table.insert(ruim,("%s afunda %.1f"):format(d.id,low)) end
 if high>12 then table.insert(ruim,("%s sobe %.1f"):format(d.id,high)) end
 Vida.release(m.being.model) m.being.model:Destroy()
end
t(n.." companheiros seguem a pessoa",#ruim==0,table.concat(ruim," | "))
print("TOTAL",ok,"falhas",bad)

-- X12: o bichinho acompanha sem teleporte, sem afundar e sem escalar, correndo, parando, pulando e dentro da gruta
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 if bad<40 and not (n:find("teto") and bad%8>0) then print("FALHOU",n,x) end end end
require(RS.Shared.Net).init() require(SSS.Server.Systems.World).init()
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local C=require(Cl.Controllers.Companheiro) C.init()
local Ma=require(RS.Shared.Marcos) local G=require(RS.Shared.Gruta) local f=Ma.frame(Ma.get("gruta"))
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}
local function chao(p,de) local h=workspace:Raycast(p+Vector3.new(0,de,0),Vector3.new(0,-160,0),rp) return h and h.Position.Y or p.Y end
local ids={} for _,m in require(RS.Shared.Trecos).List do table.insert(ids,m.id) end
local function percorre(nome,m,pts,vel,de,cave) local T=os.clock() local pos=pts[1] local ant=m.pos local teles,maior,longe,fundo=0,0,0,0 local look=Vector3.new(0,0,-1)
 local nesta=0 for i=2,#pts do local a,b=pts[i-1],pts[i] local d=b-a local L=d.Magnitude if L>0.1 then look=(d*Vector3.new(1,0,1)).Unit end local passos=if L<.1 then 90 else math.ceil(L/vel*60)
  for s=1,passos do T+=1/60 local p=a:Lerp(b,s/passos) p=Vector3.new(p.X,chao(p,de)+2.2,p.Z) C.step(m,CFrame.lookAt(p,p+look),if L<.1 then 0 else vel,(s%80)<8 and L>.1,T,1/60,2.2)
   nesta+=1 if nesta>60 then local q=(m.pos-ant).Magnitude maior=math.max(maior,q) if q>2.4 then teles+=1 end longe=math.max(longe,((m.pos-p)*Vector3.new(1,0,1)).Magnitude)
    local c=chao(Vector3.new(m.pos.X,p.Y,m.pos.Z),de) if not m.air then fundo=math.max(fundo,c-m.pos.Y) end
    if cave then local l=f:PointToObjectSpace(m.pos) if l.Z>20 then local _,_,te=G.ar(l.X,l.Z) t(nome.." não sai pelo teto",l.Y<te+3,l.Y-te) end end end ant=m.pos end end
 t(nome.." sem teleporte",teles==0,teles.." maior "..maior) t(nome.." fica perto",longe<17,longe) t(nome.." não afunda",fundo<1.6,fundo) return maior,longe,fundo end
local mm,ml,mf=0,0,0
for i,id in ids do do
 local a=Vector3.new(150,chao(Vector3.new(150,60,40),60),40) local m=C.make(id,a,nil) if not m then t("monta "..id,false) continue end
 local V=Vector3.new local x,y,z=percorre(id,m,{V(150,0,40)+V(0,a.Y,0),V(190,a.Y,40),V(190,a.Y,40),V(160,a.Y,70),V(150,a.Y,40),V(150,a.Y,40)},if i%2==0 then 11 else 22,40) mm=math.max(mm,x) ml=math.max(ml,y) mf=math.max(mf,z)
 if i%9==1 or m.air then local pts={} for _,q in {V(0,1,18),V(-5,1,31),V(5,-1,47),V(0,-3,58),V(10,-3,68),V(10,-3,68),V(28,-4,83),V(32,-5,100),V(28,-4,83)} do table.insert(pts,f*q) end m.floorAt,m.sniffAt,m.eggUntil,m.spotAt,m.parede,m.vel=0,0,0,0,0,V(0,0,0) m.pos=pts[1] percorre(id.." gruta",m,pts,11,3,true) end
 m.being.model:Destroy() end end
print("maior passo por quadro",mm,"mais longe",ml,"mais fundo",mf) print("TOTAL",ok+bad,"falhas",bad)

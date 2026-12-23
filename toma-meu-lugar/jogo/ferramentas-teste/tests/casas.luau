-- casas: dá para entrar, descer, abrir a canastra e voltar? nada atravessado, sem terra dentro, regra do dia
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService") local WS=workspace
local ok,bad=0,0
local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
require(RS.Shared.Net).init() local Sv=SSS.Server
for _,name in {"PlayerData","Economy","Monetization","World","Nests"} do local m=require(Sv.Systems[name]) if m.init then local g,e=pcall(m.init) if not g then t("init "..name,false,e) end end end
local C=require(RS.Shared.Casas) local H=require(Sv.World.Casinhas) local K=C.K local Rel=require(RS.Shared.Relevo) local Ar=require(Sv.World.Arquipelago)
local n=0 for _ in H.list do n+=1 end t("cinco casas em pé",n==5,n)
local up=Vector3.yAxis
for _,c in C.List do local h=H.list[c.id] if not h then continue end local m=h.model local B=h.frame
 local miss={} for _,k in {"Casca","Sala","Porao","Porta","Canastra"} do if not m:FindFirstChild(k) then table.insert(miss,k) end end t(c.id..": todas as peças",#miss==0,table.concat(miss,","))
 print("lugar",c.id,h.site[1],h.site[2],"mundo",B.Position)
 -- desnível em volta
 local lo,hi=1e9,-1e9 for i=0,15 do local a=i/16*math.pi*2 local y=Rel.height(c.ilha,h.site[1]+math.cos(a)*18,h.site[2]+math.sin(a)*18) lo=math.min(lo,y) hi=math.max(hi,y) end print("desnivel",c.id,lo,hi)
 -- peças de fora dentro da casa
 local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Exclude op.FilterDescendantsInstances={WS.Terrain,m} local hit={}
 for _,d in WS:GetDescendants() do if d:IsA("BasePart") and d.Transparency<1 and not d:IsDescendantOf(m) and d~=WS.Terrain then local p=B:PointToObjectSpace(d.Position)/K if math.abs(p.Y)<8 and p.X*p.X+p.Z*p.Z<4.9*4.9 then hit[d.Name]=true end end end
 local l={} for k in hit do table.insert(l,k) end t(c.id..": nada atravessado",#l==0,table.concat(l,", "))
 -- terra dentro da sala ou do porão
 local dirt=0 for x=-3.2,3.2,.4 do for z=-3.2,3.2,.4 do if x*x+z*z<2.7^2 then for _,y in {-3.2,-2.6,-1.6,1.3,2.2} do local p=(B*CFrame.new(x*K,y*K,z*K)).Position local mt,oc=WS.Terrain:ReadVoxels(Region3.new((p/4):Floor()*4,(p/4):Floor()*4+Vector3.one*4),4) if oc[1][1][1]>.02 and mt[1][1][1]~=Enum.Material.Air then dirt+=1 if dirt<4 then print("terra",c.id,x,y,z,oc[1][1][1]) end end end end end end t(c.id..": sem terra dentro",dirt==0,dirt)
 -- caminhada numa grade de 1 stud
 local box={WS.Terrain} local solid={WS.Terrain} for _,d in m:GetDescendants() do if d:IsA("BasePart") and d.CanCollide then d.CanQuery=true table.insert(solid,d) if d.Name~="Escada" then table.insert(box,d) end end end
 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances=solid
 local bp=OverlapParams.new() bp.FilterType=Enum.RaycastFilterType.Include bp.FilterDescendantsInstances=box bp.MaxParts=1
 local function walk(sx,sz,sy,shut) local seen={} local q={{sx,sz,sy}} local i=1 seen[sx..","..sz..","..math.floor(sy/4)]=true
  while q[i] do local a=q[i] i+=1 for _,d in {{1,0},{-1,0},{0,1},{0,-1},{1,1},{-1,-1},{1,-1},{-1,1}} do local x,z=a[1]+d[1]*.5,a[2]+d[2]*.5
   if x*x+z*z<24*24 and not (shut and z<c.door*K+.5 and z>c.door*K-1.5 and math.abs(x)<3) then
    local r=WS:Raycast((B*CFrame.new(x,a[3]+3,z)).Position,-up*8,rp) if r then local y=B:PointToObjectSpace(r.Position).Y
     if y-a[3]<1.6 and #WS:GetPartBoundsInBox(B*CFrame.new(x,y+3.5,z),Vector3.new(1.5,3,1.5),bp)==0 then local k=x..","..z..","..math.floor(y/4) if not seen[k] then seen[k]=true q[#q+1]={x,z,y} end end end end end if #q>40000 then break end end return q end
 local function near(q,x,z,y,r) for _,a in q do if math.abs(a[3]-y)<2.5 and (a[1]-x)^2+(a[2]-z)^2<r*r then return true end end return false end
 local door=c.door*K local q=walk(0,math.floor(door-5),0) 
 t(c.id..": entra na sala",near(q,-1*K,0,0,1.5),#q) t(c.id..": desce e chega na canastra",near(q,C.CHEST[1]*K,(C.CHEST[2]-.7)*K,C.DEEP*K,3.5))
 local q2=walk(0,3,C.DEEP*K) t(c.id..": sobe do porão e sai pela porta",near(q2,0,door-5,0,2.5),#q2)
 local q3=walk(-2,-2,0,true) local leak for _,a in q3 do if a[1]^2+a[2]^2>18*18 or a[3]<C.DEEP*K-2 then leak=a break end end t(c.id..": com a porta fechada ninguém vaza",leak==nil,leak and table.concat(leak," "))
 local top=0 for _,a in q do if math.abs(a[3])<.4 and (a[1]/K/c.rx)^2+(a[2]/K/c.rz)^2<1 then top+=1 end end print("piso livre",c.id,top/4,"studs2")
end
-- ovos e portais fora das casas
local V=require(Sv.Systems.Viagem) local egg for _,c in C.List do local h=H.list[c.id] for _,p in V.spots(c.ilha) do if (p-h.frame.Position).Magnitude<16 then egg=c.id end end end t("nenhum ovo nasce dentro de casa",egg==nil,egg)
-- regra do dia
local PD=require(Sv.Systems.PlayerData) local Ne=require(Sv.Systems.Nests) local Po=require(Sv.Systems.Porao)
local ch=Instance.new("Model") local root=Instance.new("Part") root.Name="HumanoidRootPart" root.Anchored=true root.Parent=ch ch.Parent=WS
local prof={coins=0,force=1,pique=0,rebirths=0,fichas=0,stats={},album={},missions={},nest={},porao={dia=0,abertas={},ovo=false}} local room=false local given={}
local fake={Character=ch,UserId=1,DisplayName="Ana_Lua",Parent=game}
PD.get=function() return prof end PD.passes=function() return {} end PD.markChanged=function() end PD.bump=function() end PD.hold=function() end
Ne.hasRoom=function() return room end Ne.give=function(_,id) if not room then return false end table.insert(given,id) return true end
local ans={} local N=require(RS.Shared.Net) N.event=function(k) return {FireClient=function(_,_,d) if k=="Bau" then table.insert(ans,d) end end,FireAllClients=function() end} end
root.CFrame=CFrame.new(0,5,0) Po.open(fake,"jaca") t("longe não abre",#ans==0 and prof.coins==0)
for _,x in {"casa",{},0/0,false} do Po.open(fake,x) end t("casa inventada é ignorada",#ans==0)
root.CFrame=CFrame.new(H.list.jaca.chest) Po.open(fake,"jaca") t("abre e paga",ans[1] and ans[1].ok and prof.coins>=90 and prof.fichas==1,prof.coins)
local c0=prof.coins Po.open(fake,"jaca") t("a mesma canastra só uma vez por dia",ans[2].ok==false and prof.coins==c0 and prof.fichas==1)
for _,id in {"peixe","iglu","chapeu","bule"} do root.CFrame=CFrame.new(H.list[id].chest) Po.open(fake,id) end t("as cinco com o ninho cheio: ovo espera",prof.fichas==5 and #given==0 and ans[#ans].full==true,prof.fichas)
local c1=prof.coins room=true Po.open(fake,"bule") t("com vaga, volta e recebe o ovo",given[1]==Po.EGG and prof.coins==c1 and prof.fichas==5) Po.open(fake,"bule") t("um ovo só",#given==1 and ans[#ans].ok==false)
local d=Po.today() Po.today=function() return d+1 end Po.open(fake,"bule") t("amanhã enche de novo",prof.fichas==6 and #prof.porao.abertas==1)
-- celular
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers local g,CC=pcall(require,Cl.Casas) t("controlador carrega",g,CC)
if g then require(Cl.Fx).banner=function() end for _,c in C.List do local m=H.list[c.id].model CC.setup(m) local h=CC._houses[c.id] local B=H.list[c.id].frame
 local none=function() return false end local yes=function() return true end
 local g2,e=pcall(function() for i=1,20 do CC.step((B*CFrame.new(0,1,-60)).Position,.05,none) end end) t(c.id..": de fora a casca aparece",g2 and h.shell.LocalTransparencyModifier==0,e)
 local shut=h.door.part.CFrame for i=1,30 do CC.step((B*CFrame.new(0,1,-1)).Position,.05,yes) end t(c.id..": dentro a casca some e a porta abre",h.shell.LocalTransparencyModifier==1 and CC.inside()==c.id and (h.door.part.Position-shut.Position).Magnitude>1.5)
 for i=1,40 do CC.step((B*CFrame.new(0,C.DEEP*K+.5,2)).Position,.05,none) end t(c.id..": no porão ainda é dentro, e a porta fecha igual",CC.inside()==c.id and (h.door.part.Position-shut.Position).Magnitude<.01)
 local open=B:PointToObjectSpace((h.door.hinge*CFrame.Angles(0,-math.rad(98),0)*h.door.rel).Position) print("porta aberta",c.id,open/K) end end
print("TOTAL",ok,"falhas",bad)

local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 print("FALHOU",n,x) end end
local N=require(RS.Shared.Net) N.init() local Sv=SSS.Server
for _,name in {"PlayerData","Economy","World","Nests","Viagem","Achados","Moradores","Portas","Quermesse","Ring","Chefe","Marcos","Passeio"} do local m=require(Sv.Systems[name]) if m.init then local g,e=pcall(m.init) if not g then print("aviso init",name,e) end end end
local R=require(RS.Shared.Rotina) local Pa=require(Sv.Systems.Passeio) local Mo=require(Sv.Systems.Moradores) local G=require(RS.Shared.Moradores) local Con=require(RS.Shared.Continente)
local M=require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers.Moradores)
local n=0 for _ in Pa.gente do n+=1 end t("quase todo mundo passeia",n>=10,n)
for _,d in G.List do local j=R.JEITO[d.id] t(d.id.." tem jeito",j~=nil and #j.diz>=2) if not Pa.gente[d.id] then print("fica em casa:",d.id) end end
local o=OverlapParams.new() o.FilterType=Enum.RaycastFilterType.Exclude
for id,g in Pa.gente do local def=G.get(id)
 o.FilterDescendantsInstances={workspace.Terrain,g.model}
 t(id.." anda o bastante",g.total>=(if g.jeito.agua then 9 else 7),g.total)
 local l=R.le(g.model:GetAttribute("Rota")) t(id.." rota viaja inteira",#l==#g.pontos and (l[#l]-g.pontos[#l]).Magnitude<.05)
 -- caminho livre do meio para o fim, degrau pequeno, seco (menos o do rio)
 for i=2,#l do local p=l[i] t(id.." sem degrau",math.abs(p.Y-l[i-1].Y)<1.4,p.Y-l[i-1].Y)
  if not g.jeito.agua then t(id.." no chão",math.abs(p.Y-Con.height(p.X,p.Z))<2.2,p.Y-Con.height(p.X,p.Z)) t(id.." seco",Con.water(p.X,p.Z,Con.height(p.X,p.Z))==nil) end end
 local bate=nil for _,q in workspace:GetPartBoundsInBox(CFrame.new(l[#l]+Vector3.new(0,3.4,0)),Vector3.new(2.6,4,2.6),o) do if q.CanCollide then bate=q:GetFullName() end end t(id.." destino livre",bate==nil,bate)
 if g.jeito.agua then local p=l[#l] local w=Con.water(p.X,p.Z,Con.height(p.X,p.Z)) t("Tião termina no rio",w~=nil) if w then t("chapéu de fora",p.Y+def.cabeca.Y*def.tam+1.2>w and p.Y+2<w,p.Y-w) end print("tiao",p,w) end
 -- a rotina, com gente inventada
 local t0=workspace:GetServerTimeNow() g.proxima=0
 Pa.decide(g,t0,100,true) t(id.." de noite "..(g.jeito.dorme and "fica" or "sai"),(g.andar.dir==0)==(g.jeito.dorme==true))
 g.andar={s=0,t=t0,dir=0} g.proxima=0 g.indo=false
 Pa.decide(g,t0,5,false) t(id.." não sai com gente perto",g.andar.dir==0)
 Pa.decide(g,t0,100,false) t(id.." sai",g.andar.dir==1) t(id.." não empurra andando",g.caixa.CanCollide==false)
 g.andar.t=t0-1.5 local s1=R.quanto(g.andar,g.jeito.vel,g.total,t0) Pa.decide(g,t0,4,false) if s1<g.total-.01 then t(id.." dá passagem",g.andar.dir==0 and math.abs(g.andar.s-s1)<.2,g.andar.s-s1) end
 t(id.." parado com gente colada não prende",g.caixa.CanCollide==false or 4>math.max(g.caixa.Size.X,g.caixa.Size.Z)/2+2.5)
 Pa.decide(g,t0+1,100,false) if s1<g.total-.01 then t(id.." espera antes de seguir",g.andar.dir==0) end
 Pa.decide(g,t0+4,100,false) t(id.." segue para onde ia",g.andar.dir==1 or s1>=g.total-.01)
 g.andar={s=0,t=t0-g.total/g.jeito.vel-1,dir=1} Pa.decide(g,t0,100,false) t(id.." chega",g.andar.dir==0 and math.abs(g.andar.s-g.total)<.02) t(id.." caixa foi junto",((g.caixa.Position-g.fim.Position)*Vector3.new(1,0,1)).Magnitude<4,(g.caixa.Position-g.fim.Position).Magnitude)
 t(id.." servidor sabe onde está",(Pa.onde(id)-g.fim.Position).Magnitude<.1)
 Pa.segura(id,14) local pr=g.proxima t(id.." conversa segura",pr>=t0+13.9)
 Pa.decide(g,pr+1,100,false) t(id.." volta",g.andar.dir==-1) g.andar.t=t0-300 Pa.decide(g,t0,100,false) t(id.." em casa de novo",g.andar.s==0 and g.andar.dir==0 and (g.caixa.CFrame.Position-(g.casa*g.meio).Position).Magnitude<.01)
 local a=R.leAndar(R.andarTexto({s=3.2,t=t0,dir=-1})) t(id.." texto vai e volta",a and math.abs(a.s-3.2)<.01 and math.abs(a.t-t0)<.01 and a.dir==-1)
end
-- cliente: em casa, andando, no passeio e dormindo nenhuma peça se perde do corpo
local pose=M._novaPose()
for _,d in G.List do local lar=CFrame.new(0,0,0) local em=CFrame.new(30,2,30)
 for _,q in {{0,0,0},{1,0,0},{0,1,0},{0,0,1},{.5,.5,0}} do for tt=0,20,.7 do local r=M.resolve(d,em,0,Vector2.zero,{t=tt,fala=0,festa=0,susto=0,perto=0,noite=0,vento=.5,anda=q[1],la=q[2],sono=q[3]},pose,lar)
  for k,x in r do if x.cf~=x.cf or x.s~=x.s then t(d.id.." conta quebrada",false,k) end
   if k~="Extra" and k~="Pet" and (x.cf.Position-em.Position).Magnitude>9 then t(d.id.." "..k.." longe",false,(x.cf.Position-em.Position).Magnitude) end end end end ok+=1 end
print("TOTAL",ok+bad,"falhas",bad)

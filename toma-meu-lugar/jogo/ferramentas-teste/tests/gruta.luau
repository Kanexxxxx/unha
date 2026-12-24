local RS=game:GetService("ReplicatedStorage"); local SSS=game:GetService("ServerScriptService")
require(RS.Shared.Net).init() require(SSS.Server.Systems.World).init()
local F=require(RS.Shared.Gruta) local M=require(RS.Shared.Marcos) local W=workspace
local f=M.frame(M.get("gruta")) local g=W.Ilhas.Marcos:FindFirstChild("gruta")
local tot,ruim=0,0 local function ok(b,n) tot+=1 if not b then ruim+=1 if ruim<60 then print("FALHOU",n) end end end
ok(g,"existe")
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={W.Terrain}
local function ray(a,d) local r=W:Raycast(f*a,f:VectorToWorldSpace(d),rp) return r and (r.Position-f*a).Magnitude or nil, r end
-- caminho: do lado de fora ate cada nicho, corpo de 5 de altura passa? chao firme e degrau pequeno?
local function Forma_ar(q) local s,c,t=F.ar(q.X,q.Z) return s>1 and q.Y>c and q.Y<t end
local rotas={}
for n=1,3 do local pts={Vector3.new(0,0,-6),Vector3.new(0,0,14),Vector3.new(-5,0,31),Vector3.new(5,0,47),Vector3.new(0,0,58)} 
 for i=#F.VOLTA[n],1,-1 do local v=F.VOLTA[n][i] table.insert(pts,Vector3.new(v.X,0,v.Z)) end rotas[n]=pts end
local minT,maxDeg=99,0
for n,pts in rotas do local ant
 for i=1,#pts-1 do local a,b=pts[i],pts[i+1] local L=(b-a).Magnitude
  for s=0,L,1 do local p=a:Lerp(b,s/L) local _,c=F.ar(p.X,p.Z) if p.Z<12 then c=0 end
   local top=Vector3.new(p.X,c+4,p.Z) local d=ray(top,Vector3.new(0,-14,0)) ok(d,`sem chao rota{n} {p}`) if not d then continue end
   local y=c+4-d ok(math.abs(y-c)<2.2,`chao fora rota{n} {math.floor(p.X)},{math.floor(p.Z)} y {string.format("%.1f",y)} quer {c}`)
   if ant then maxDeg=math.max(maxDeg,math.abs(y-ant)) ok(math.abs(y-ant)<1.8,`degrau rota{n} z{math.floor(p.Z)} {string.format("%.1f",y-ant)}`) end ant=y
   if p.Z>24 then local t=ray(Vector3.new(p.X,y+1,p.Z),Vector3.new(0,60,0)) ok(t,`sem teto rota{n} {math.floor(p.X)},{math.floor(p.Z)}`) if t then minT=math.min(minT,t+1) ok(t>5.5,`teto baixo z{math.floor(p.Z)} {string.format("%.1f",t)}`) end end
  end end end
print("teto minimo",minT,"degrau maximo",maxDeg)
-- casca fechada: de dentro, nenhum raio pode escapar
local fuga=0 local esc={}
for _,t in F.TRECHOS do local c=Vector3.new((t.a[1]+t.b[1])/2,(t.a[3]+t.b[3])/2+4,(t.a[2]+t.b[2])/2) if c.Z<26 then continue end
 for i=0,35 do for j=-2,4 do local a=i*math.pi/18 local e=j*math.pi/10 local d=Vector3.new(math.cos(a)*math.cos(e),math.sin(e),math.sin(a)*math.cos(e)) local r=ray(c,d*160) 
  local saiu = not r if saiu then fuga+=1 table.insert(esc,`{t.onde} {i*10}g {j}`) end ok(r or (t.onde=="corredor" and d.Z<0),`buraco {t.onde} ang{i*10} el{j}`) end end end
print("raios que escapam",fuga,table.concat(esc," | ",1,math.min(8,#esc)))
-- espessura da rocha para fora
local fino=99 for _,t in F.TRECHOS do if t.a[2]<30 then continue end for i=0,17 do local a=i*math.pi/9 local c=Vector3.new(t.b[1],t.b[3]+3,t.b[2]) local d=Vector3.new(math.cos(a),0,math.sin(a)) local r=ray(c,d*80) if r then local fora=c+d*(r+30) end end end
-- pecas grudadas: cristal e dente com base/ponta na rocha
local nA,nM,nP=0,0,0
for _,p in g:GetChildren() do if p:IsA("BasePart") then local l=f:PointToObjectSpace(p.Position)
 if p.Name=="Acende" then nA+=1 if l.Z>14 then local topo=l+Vector3.new(0,p.Size.Y/2,0) local z=ray(topo+Vector3.new(0,0.2,0),Vector3.new(0,20,0)) local de=nil for i=0,11 do local a=i*math.pi/6 local q=l+Vector3.new(math.cos(a)*5,1.5,math.sin(a)*5) if Forma_ar(q) then local dd=(topo-q) local h=ray(q,dd*0.95) if not h then de=true end end end ok(z and de,`cristal enterrado {math.floor(l.X)},{math.floor(l.Z)}`) end elseif string.find(p.Name,"Morcego") then nM+=1 
  local d=ray(l+Vector3.new(0,p.Size.Y/2-0.6,0),Vector3.new(0,6,0)) ok(d and d<2.2,`{p.Name} longe do teto {d}`)
  local ch=ray(l,Vector3.new(0,-30,0)) ok(ch and ch-p.Size.Y/2>4.5,`{p.Name} baixo {ch}`)
 elseif p:GetAttribute("Laje") then nP+=1 local d=ray(l+Vector3.new(0,-1,0),Vector3.new(0,-8,0)) ok(d and d<3,`{p.Name} flutua {d}`) end end end
ok(nA>=18+18+2,"cristais "..nA) ok(nM==9,"morcegos") ok(nP==3,"pinturas")
for n,at in F.NICHOS do local _,c=F.ar(at.X,at.Z) ok(F.lugar(at)=="nicho"..n,"nicho "..n.." "..tostring(F.lugar(at))) ok(g:FindFirstChild("Nucleo"..n),"nucleo") end
ok(F.lugar(F.OVO)=="salao","ovo no salao") ok(F.lugar(Vector3.new(0,0,-5))==nil,"fora")
-- fuga: sempre chega la fora e nunca atravessa parede
for n=1,3 do for _,s0 in {F.NICHOS[n]+Vector3.new(0,3,-5),F.BOCAS[n],Vector3.new(6,-2,66)} do local pts=F.fuga(s0) local t=0 local fim=false local p while not fim and t<20 do p,fim=F.voa(pts,t) if not fim and p.Z>15 then local s,c,te=F.ar(p.X,p.Z) ok(s>0.8,`fuga raspa {string.format("%.1f",s)} em {p}`) ok(p.Y>c and p.Y<te,`fuga fura {p}`) end t+=0.05 end ok(fim and t<9,"fuga demora "..t) end end
print("TOTAL",tot,"falhas",ruim)

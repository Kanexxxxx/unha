-- miudeza de chão: lugar certo, coisa certa, custo baixo, volta igual, reage a quem passa
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
require(RS.Shared.Net).init()
local W=require(SSS.Server.Systems.World) W.init()
local T=require(SSS.Server.World.TrecoModels) if not RS:FindFirstChild("Moldes") then T.publishTemplates({}, {}) end
local C=require(RS.Shared.Continente) local Cfg=require(RS.Shared.Config)
local Z=require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers.Miudezas) Z.init()
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 print("FALHOU",n,x) end end
for id,l in Z.LISTA do for _,q in l do t("molde "..q.k,RS.Moldes:FindFirstChild(q.k)~=nil) end end
local chao=RaycastParams.new() chao.FilterType=Enum.RaycastFilterType.Include chao.FilterDescendantsInstances={workspace.Terrain}
local agora=100 local pior,soma,n=0,0,0
local function anda(p) for i=1,40 do agora+=1/30 local c=os.clock() Z._passo(p,p-Vector3.new(0,1.8,0),1/30,agora) c=os.clock()-c pior=math.max(pior,c) soma+=c n+=1 end end
local function pos(a,r) local x,z=math.cos(math.rad(a))*r,math.sin(math.rad(a))*r local h=workspace:Raycast(Vector3.new(x,300,z),Vector3.new(0,-500,0),chao) return h and h.Position+Vector3.new(0,3,0) end
local tem={} local foto={}
for i=0,7 do for _,r in {250,420,640,820} do local a=22.5+i*45+(r==420 and 9 or 4) local p=pos(a,r)
 if p then anda(p) local id=C.at(p) t("teto",Z.conta()<=Z.TETO,Z.conta())
  local q=0 for _,v in Z.vivas do q+=1 local b=v.base.Position tem[id]=tem[id] or {} tem[id][v.k]=(tem[id][v.k] or 0)+1
   local h=workspace:Raycast(b+Vector3.new(0,3,0),Vector3.new(0,-6,0),chao) t("encosta no chão",h and math.abs(h.Position.Y-b.Y)<0.4,h and h.Position.Y-b.Y)
   t("não colide",not v.part.CanCollide and not v.part.CanQuery) end
  t("conta bate",q==Z.conta(),q.." "..Z.conta()) foto[#foto+1]={p=p,n=q} end end end
for id,k in tem do local s="" for a,b in k do s..=string.sub(a,9).." "..b.."  " end print(id,s) end
t("oito regiões com miudeza",(function() local c=0 for _ in tem do c+=1 end return c end)()>=8)
-- quintal: nada em ninho nem no caminho
for a=0,350,15 do for _,r in {70,118,150} do local p=pos(a,r) if p then anda(p) for _,v in Z.vivas do local b=v.base.Position if b.X^2+b.Z^2<196^2 then for k=0,Cfg.Nest.Count-1 do local g=k*math.pi*2/Cfg.Nest.Count local d=(Vector3.new(b.X,0,b.Z)-Vector3.new(math.cos(g),0,math.sin(g))*Cfg.Nest.Radius).Magnitude t("fora do ninho",d>=32.9,d) end end end end end end
-- ir embora e voltar mostra o mesmo
local p=pos(70,430) anda(p) local a={} for k,v in Z.vivas do a[k]=v.k end anda(pos(200,800)) anda(p) local dif=0 for k,v in Z.vivas do if a[k]~=v.k then dif+=1 end end t("volta igual",dif==0,dif)
-- planta deita e volta; folha pula
local function acha(j) for _,v in Z.vivas do if v.jeito==j then return v end end end
local pl for i=0,7 do for _,r in {300,420,600} do local q=pos(22.5+i*45+8,r) if q and not pl then anda(q) pl=acha("planta") end end end
if pl then local b=pl.base.Position local up0=pl.part.CFrame for i=1,20 do agora+=1/30 Z._passo(b+Vector3.new(0.6,3,0),b+Vector3.new(0.6,0.5,0),1/30,agora) end t("planta deita",pl.inc.X<-0.5,pl.inc) 
 for i=1,90 do agora+=1/30 Z._passo(b+Vector3.new(9,3,0),b+Vector3.new(9,0.5,0),1/30,agora) end t("planta levanta",pl.inc.Magnitude<0.05,pl.inc) else t("achou planta",false) end
local lv for i=0,7 do for _,r in {300,420,600} do local q=pos(22.5+i*45+8,r) if q and not lv then anda(q) lv=acha("leve") end end end
if lv then local b=lv.base.Position local alto=0 local antes=lv.base for i=-6,30 do agora+=1/30 local x=math.min(i,6)*0.6 local e=b+Vector3.new(x,0.4,0) Z._passo(e+Vector3.new(0,2,0),e,1/30,agora) alto=math.max(alto,lv.part.Position.Y-b.Y) end t("folha pula",alto>0.8,alto) t("folha pousa mais longe",(lv.base.Position-b).Magnitude>0.5 and (lv.base.Position-b).Magnitude<4,(lv.base.Position-b).Magnitude) else t("achou leve",false) end
print(string.format("custo medio %.3f ms  pior %.2f ms",soma/n*1000,pior*1000)) t("custo medio menor que 0.6 ms",soma/n<0.0006)
print("TOTAL",ok,"falhas",bad)

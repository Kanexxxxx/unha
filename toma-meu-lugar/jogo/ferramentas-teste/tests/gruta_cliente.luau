-- X14: os marcos no celular: cada peça quadro a quadro (sem salto, sem afundar, sem sumir) e o corpo de quem brinca
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 if bad<40 then print("FALHOU",n,x) end end end
local N=require(RS.Shared.Net) N.init() require(SSS.Server.Systems.World).init()
local mandou={} local real=N.event N.event=function(n) if n=="Marco" then return {FireServer=function(_,x) table.insert(mandou,x) end} end return real(n) end
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local Co=Cl.Controllers
local Hd=require(Co.Hud) local avisos={} Hd.toast=function(x) table.insert(avisos,x) t("aviso cabe",utf8.len(x)<=78,x) end Hd.punchFeedback=function() end
local Mp=require(Co.Mapa) Mp.avisa=function(a,b,i) t("aviso do mapa",utf8.len(a)<=24 and utf8.len(b)<=62,b) t("selo existe",require(RS.Shared.Formas).icons[i]~=nil,i) end
local Ba=require(Cl.Lib.Balao) local fala=nil Ba.fala=function(_,x) fala=x end local Us=require(Co.Usos) local fio=nil Us._EF.agulha=function(d) fio=d end
local Fxx=require(Co.Fx) Fxx.banner=function(a,b) t("faixa cabe",utf8.len(a)<=26 and utf8.len(b)<=48,a) end
local St=require(Co.State) local carga=nil St.carrying=function() return carga end
local Ma=require(RS.Shared.Marcos) local M=require(Co.Marcos) M._acha() local W=workspace.Ilhas.Marcos
local cam=workspace.CurrentCamera or Instance.new("Camera",workspace) workspace.CurrentCamera=cam
local G=require(Co.Gruta) local F=require(RS.Shared.Gruta) local Cl2=require(Co.Clima) local Ad=require(Co.Audio) local tocou={} local grupo=Instance.new("SoundGroup") Ad.musicGroup=function() return grupo end for _,n in {"at","play","on"} do Ad[n]=function(k) tocou[k]=true t("som existe "..tostring(k),Ad.has(k)) end end
local g=W.gruta local f=Ma.frame(Ma.get("gruta")) G._acha(g) M.outros.gruta=G._evento local e=G._estado() t("cristais",e.acendem>=40,e.acendem) t("três pinturas",e.pintas==3) t("nove morcegos",e.bichos==9)
local ch=Instance.new("Model") local r=Instance.new("Part") r.Size=Vector3.new(1.4,1.4,.7) r.Anchored=true r.Name="HumanoidRootPart" r.Parent=ch local hd=Instance.new("Part") hd.Size=Vector3.new(.8,.8,.8) hd.Anchored=true hd.Name="Head" hd.Parent=ch local h=Instance.new("Humanoid") h.Parent=ch ch.PrimaryPart=r ch.Parent=workspace M._eu=1 M._char=function(i) return i==1 and ch or nil end
local function camara(x,y,z) cam.CFrame=f*CFrame.new(x,y,z) end local rel=os.clock()
local function anda(s,cada) for i=1,s*30 do rel+=1/30 local g1,e1=pcall(G._passo,rel,1/30) if not g1 then t("passo",false,e1) return end if cada then cada() end end end
-- por fora: claro. entrando: escurece aos poucos; saindo: volta
camara(0,6,-20) anda(1) t("fora é claro",Cl2.breu==0) camara(0,3,60) local ant=Cl2.breu anda(2,function() t("escurece sem salto",math.abs(Cl2.breu-ant)<.06) ant=Cl2.breu end) t("dentro é escuro",Cl2.breu>.95,Cl2.breu) t("eco de caverna",game:GetService("SoundService").AmbientReverb==Enum.ReverbType.Cave) camara(0,40,-20) anda(2) t("saiu, claro de novo",Cl2.breu==0) task.wait(2) t("música volta",math.abs(grupo.Volume-.8)<.02,grupo.Volume) t("eco desliga",game:GetService("SoundService").AmbientReverb==Enum.ReverbType.NoReverb) camara(0,90,69) anda(1) t("em cima da serra é claro",Cl2.breu==0)
camara(0,1,58) anda(2)
local function claridade() local s=0 for _,p in g:GetChildren() do if p.Name=="Acende" then s+=1-p.Transparency end end return s end
local base=claridade() local antes=os.clock() 
r.CFrame=f*CFrame.new(F.OVO+Vector3.new(5,3,-4)) G._socou(r) rel=os.clock() local pico=0 local pint=1 local ims={} for _,x in g:GetDescendants() do if x:IsA("ImageLabel") then table.insert(ims,x) end end anda(3,function() pico=math.max(pico,claridade()) for _,x in ims do pint=math.min(pint,x.ImageTransparency) end end) t("soco acende a parede",pico>base*1.5,pico/base) t("pintura aparece",pint<.3,pint) anda(2) t("apaga de novo",math.abs(claridade()-base)<base*.25,claridade()/base)
-- resposta: só o túnel certo fica dourado
for n=1,3 do rel=os.clock() G._evento({k="responde",n=n,barulho=1}) local ouro={0,0,0,[0]=0} anda(4,function() for _,p in g:GetChildren() do if p.Name=="Acende" then local k=p:GetAttribute("Tunel") for _,l in p:GetChildren() do if l:IsA("PointLight") and k>0 then ouro[k]=math.max(ouro[k],l.Brightness) end end end if p.Name:sub(1,6)=="Nucleo" then local k=tonumber(p.Name:sub(7)) ouro[k]=math.max(ouro[k],p.PointLight.Brightness) end end end) for k=1,3 do t("túnel que responde "..n.." "..k,(ouro[k]>2)==(k==n),ouro[k]) end end
G._evento({k="responde",n=2,barulho=1}) task.wait(1.1)
-- barulho: olho abre e fecha
local function olhos() local m=1 for _,p in g:GetChildren() do if p.Name=="Olho" then m=math.min(m,p.Transparency) end end return m end t("18 olhos",(function() local n=0 for _,p in g:GetChildren() do if p.Name=="Olho" then n+=1 end end return n==18 end)()) anda(1) t("dormindo de olho fechado",olhos()>.9) rel=os.clock() G._evento({k="barulho",barulho=4}) anda(.5) t("espia",olhos()<.2,olhos()) anda(9) t("volta a dormir",olhos()>.9,olhos())
-- certo: cristais crescem até três
for i=1,3 do rel=os.clock() G._evento({k="certo",userId=1,n=i,certos=i}) anda(2) for j=1,3 do t("cresce "..i..j,(g["Cresce"..j].Transparency<.5)==(j<=i)) end end rel=os.clock() G._evento({k="abre",userId=1}) anda(4) t("abriu zera",G._estado().certos==0 and g.Cresce1.Transparency==1)
for _,k in {"certo","abre","leva","luz"} do local a,b=pcall(G._evento,{k=k,userId=2,n=1,certos=1,at=r.Position,motivo="errado"}) t("de outro "..k,a,b) end t("de outro sem corpo não voa",not G._estado().fuga) for _,k in {"volta","zera","nada"} do local a,b=pcall(G._evento,{k=k}) t("evento "..k,a,b) end
-- levado: sem salto, sem furar parede, solta do lado de fora
for n=1,3 do r.CFrame=f*CFrame.new(F.NICHOS[n]+Vector3.new(0,3,-4)) G._evento({k="leva",userId=1,motivo="errado"}) t("levado",M._leva()) local t0,ant=os.clock(),r.Position local mx,mb=0,0 while M._leva() and os.clock()-t0<9 do task.wait() M._corpo() rel=os.clock() G._passo(rel,1/60) if M._leva() then mx=math.max(mx,(r.Position-ant).Magnitude) ant=r.Position local l=f:PointToObjectSpace(r.Position) if l.Z>16 then local s,c,te=F.ar(l.X,l.Z) t("voo dentro do vão",s>.6 and l.Y>c and l.Y<te,`{l} {s}`) end end local v=workspace.Terrain:FindFirstChild("Voa_1") if v then mb=math.max(mb,(v.Position-r.Position).Magnitude) end end t("voo sem salto",mx<8,mx) t("bando chega",workspace.Terrain:FindFirstChild("AsaE_9")~=nil and v~=0) t("chegou",not M._leva() and os.clock()-t0<8,os.clock()-t0) print("voo",n,os.clock()-t0) t("largado lá fora",f:PointToObjectSpace(r.Position).Z<4,f:PointToObjectSpace(r.Position).Z) rel=os.clock() anda(5) t("bando some",not G._estado().fuga and workspace.Terrain.Voa_1.Position.Y<-100) end
for _,k in {"gt_soco","gt_eco","gt_guincho","gt_certo1","gt_certo2","gt_certo3","gt_revoada","gt_abre","gt_pingo"} do t("tocou "..k,tocou[k]) end
print("TOTAL",ok+bad,"falhas",bad)

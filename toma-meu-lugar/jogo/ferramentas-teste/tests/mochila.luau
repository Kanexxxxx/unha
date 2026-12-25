local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0
local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
local N=require(RS.Shared.Net) N.init()
local Sv=SSS.Server
for _,name in {"PlayerData","Economy","Monetization","World","Nests","Mochila"} do
 local m=require(Sv.Systems[name]) if m.init then local g,e=pcall(m.init) if not g then t("init "..name,false,e) end end end
local C=require(RS.Shared.Config) local F=require(RS.Shared.Formula) local En=require(RS.Shared.Enfeites)
local PD=require(Sv.Systems.PlayerData) local Ne=require(Sv.Systems.Nests) local Ec=require(Sv.Systems.Economy) local M=require(Sv.Systems.Mochila) local W=require(Sv.Systems.World)
local U=require(Sv.Lib.Util) U.allow=function() return true end
local fx={} local notes={}
N.event=function(n) return {FireClient=function(_,_,k,d) if n=="Notify" then table.insert(notes,k) else table.insert(fx,{k,d}) end end,FireAllClients=function(_,k,d) table.insert(fx,{k,d}) end} end
local function sawFx(k) for i=#fx,1,-1 do if fx[i][1]==k then return fx[i][2] end end return nil end
-- pessoas de mentira, com corpo de verdade
local function person(uid,name,at)
 local ch=Instance.new("Model") ch.Name=name
 local root=Instance.new("Part") root.Name="HumanoidRootPart" root.Size=Vector3.new(1.3,1.3,.7) root.Anchored=true root.CFrame=CFrame.new(at) root.Parent=ch ch.PrimaryPart=root
 for _,x in {-1,1} do local h=Instance.new("Part") h.Name=if x<0 then "LeftHand" else "RightHand" h.Size=Vector3.one*.6 h.Anchored=true h.CFrame=root.CFrame*CFrame.new(x,0,-.5) h.Parent=ch end
 local hum=Instance.new("Humanoid") hum.Parent=ch ch.Parent=workspace
 local at2={} local p={Character=ch,UserId=uid,DisplayName=name,Name=name,Parent=game}
 function p.SetAttribute(_,k,v) at2[k]=v end function p.GetAttribute(_,k) return at2[k] end
 return p,root,ch
end
local function prof() return {coins=0,force=1,pique=0,rebirths=0,fichas=0,stats={},album={},missions={},nest={},bag={},depois={},nestLevel=1,sack=0,pets={},aura="",correio=2,seen=0,owned={},mate="",glove="la",shoe="dedo",doors={},islands={},receipts={},dailyStreak=0,dailyLastDay=0,tutorialDone=true} end
local A,ra,ca=person(11,"Ana_Lua",Vector3.new(0,6,0)) local B,rb,cb=person(12,"Beto",Vector3.new(0,6,20))
local P={[A]=prof(),[B]=prof()} local pass={[A]={},[B]={}} local ni={[A]=0,[B]=0}
PD.get=function(p) return P[p] end PD.passes=function(p) return pass[p] or {} end PD.hasPass=function(p,k) return (pass[p] or {})[k]==true end
PD.markChanged=function() end PD.bump=function(p,k) P[p].stats[k]=(P[p].stats[k] or 0)+1 end PD.hold=function() end PD.setNestIndex=function(p,i) ni[p]=i end PD.nestIndex=function(p) return ni[p] end
PD.slotCount=function(p) return F.slotCount(P[p].rebirths,pass[p],P[p].nestLevel) end
local PL=game:GetService("Players")
local I=Ne._internal I.stand[ca]=A I.stand[cb]=B
P[A].nest={["1"]={kind="treco",id="chinelo",left=0},["2"]={kind="egg",id="raro",left=50}}
I.assign(A,P[A]) I.assign(B,P[B])
t("cada um ganha um ninho",Ne.nestOf(A)>0 and Ne.nestOf(B)>0 and Ne.nestOf(A)~=Ne.nestOf(B))
t("ninho devolve o que estava salvo",P[A].nest["1"]~=nil and P[A].nest["2"]~=nil)
local function count(p) local n=0 for _ in P[p].nest do n+=1 end return n end
-- guardar / pôr / trocar
t("guardar tira da vaga",M.op(A,"guardar",1)==true and P[A].nest["1"]==nil and #P[A].bag==1)
t("guardar vaga vazia não faz nada",M.op(A,"guardar",1)==false and #P[A].bag==1)
t("id errado é recusado",M.op(A,"por",1,"saci")==false and #P[A].bag==1)
t("pôr no ninho volta",M.op(A,"por",1,"chinelo")==true and #P[A].bag==0 and count(A)==2)
table.insert(P[A].bag,{kind="treco",id="saci",left=0})
t("trocar com uma vaga",M.op(A,"trocar",1,"saci",1)==true and P[A].nest["1"].id=="saci" and P[A].bag[1].id=="chinelo",P[A].nest["1"] and P[A].nest["1"].id)
for _,x in {0,-1,1.5,0/0,1/0,"1",{},false} do pcall(M.op,A,"por",x,"chinelo") pcall(M.op,A,"guardar",x) end
t("posição torta é ignorada",#P[A].bag==1 and count(A)==2,#P[A].bag)
local c0=P[A].coins t("vender da mochila paga",M.op(A,"vender",1,"chinelo")==true and P[A].coins>c0 and #P[A].bag==0)
table.insert(P[A].bag,{kind="egg",id="comum",left=20}) t("ovo não se vende",M.op(A,"vender",1,"comum")==false and #P[A].bag==1)
-- arrumar
P[A].bag={{kind="treco",id="boto",left=0},{kind="treco",id="capivara",left=0},{kind="treco",id="chinelo",left=0},{kind="treco",id="coxinha",left=0},{kind="egg",id="comum",left=9}}
M.tidy(A) local ids={} for _,s in P[A].nest do ids[s.id]=true end
t("arrumar escolhe os melhores",ids.saci and ids.boto and ids.capivara and count(A)==4 and #P[A].bag==3,count(A).." "..#P[A].bag)
local total=count(A)+#P[A].bag M.tidy(A) M.tidy(A) t("arrumar não cria nem some",count(A)+#P[A].bag==total,count(A)+#P[A].bag)
-- mochila cheia
local big={} for i=1,40 do big[i]={kind="treco",id="chinelo",left=0} end local save=P[A].bag P[A].bag=big
t("mochila cheia não guarda",M.op(A,"guardar",1)==false and #P[A].bag==40) t("cheio de tudo: hasRoom avisa",Ne.hasRoom(A)==false)
P[A].bag=save t("com lugar na mochila cabe",Ne.hasRoom(A)==true)
local b0=#P[A].bag t("ovo comprado com ninho cheio vai para a mochila",Ne.give(A,"comum")=="mochila" and #P[A].bag==b0+1)
-- enfeites
P[A].coins=5000 P[A].album.saci=1
Ec._buy(A,"acess","palha") t("compra chapéu",P[A].owned.ac_palha==true and P[A].coins==3500,P[A].coins)
Ec._buy(A,"acess","palha") t("não cobra duas vezes",P[A].coins==3500)
Ec._buy(A,"acess","coroa") t("sem moeda não compra",P[A].owned.ac_coroa==nil and P[A].coins==3500)
t("veste no bicho",M.adorn(A,"saci","acess","palha")==true) t("não veste o que não tem",M.adorn(A,"saci","acess","coroa")==false)
t("não veste bicho que não chocou",M.adorn(A,"boitata","acess","palha")==false)
local worn=false for _,m in workspace.Itens:GetChildren() do if m:GetAttribute("Id")=="saci" and m:GetAttribute("Nest")==Ne.nestOf(A) then worn=m:GetAttribute("Acess")=="palha" end end t("todo mundo vê o chapéu no ninho",worn)
t("aura que não tem é recusada",M.adorn(A,"","aura","ceu")==false) P[A].owned.au_varal=true t("aura na pessoa",M.adorn(A,"","aura","varal")==true and A:GetAttribute("Aura")=="varal")
P[A].mate="saci" M.show(A) t("companheiro leva o enfeite",A:GetAttribute("MateAcess")=="palha")
t("nome comprido é recusado",M.adorn(A,"saci","nome","abcdefghijklmnopqrstuvwxyz")==false)
-- ninho e sacola
P[A].coins=5000 local s0=PD.slotCount(A) Ec._buy(A,"ninho","") t("reforma do ninho dá uma vaga",P[A].nestLevel==2 and PD.slotCount(A)==s0+1 and P[A].coins==0) task.wait(.3) t("todo mundo vê a reforma",sawFx("nestUp")~=nil)
P[A].coins=15000 Ec._buy(A,"sacola","") t("sacola maior",P[A].sack==1 and F.carryMax(P[A].sack,{})==2)
-- caça ao ovo
local function ground(id,at) local it=Ne.spawnWild("feira",id,at) return it end
local far=Vector3.new(300,20,300) ra.CFrame=CFrame.new(far) rb.CFrame=CFrame.new(far+Vector3.new(6,0,0))
local e1=ground("lendario",far) task.wait(.1) I.pick(A) t("pega o lendário e vira caça",Ne.isCarrying(ca) and sawFx("hunt")~=nil and ca:GetAttribute("Cacado")~=nil)
local e2=ground("comum",ra.Position) I.pick(A) t("segundo ovo vai para a sacola",A:GetAttribute("Sacola")==1,A:GetAttribute("Sacola"))
local e3=ground("comum",ra.Position) I.pick(A) t("sacola cheia não pega o terceiro",A:GetAttribute("Sacola")==1)
Ne.spillSack(ca) t("soco derruba a sacola",A:GetAttribute("Sacola")==0 and sawFx("sackSpill")~=nil)
for _,it in table.clone(I.items) do if it.kind=="egg" and it.state=="ground" and it.id=="comum" then it.model:Destroy() end end
Ne.dropCarried(ca) local hc=P[B].coins
rb.CFrame=CFrame.new(ra.Position) for i=1,6 do if Ne.isCarrying(cb) then break end I.pick(B) if Ne.carriedBy(cb) and Ne.carriedBy(cb).id~="lendario" then Ne.loseCarried(cb) end end
t("outro intercepta e ganha",Ne.carriedBy(cb)~=nil and Ne.carriedBy(cb).id=="lendario" and sawFx("intercept")~=nil and P[B].coins>hc,P[B].coins)
-- pombo
local bc=count(B)+#P[B].bag t("pombo leva para casa",M.mail(B)==true and not Ne.isCarrying(cb) and P[B].correio==1 and count(B)+#P[B].bag==bc+1,P[B].correio)
t("pombo descansa",M.mail(B)==false) t("mão vazia não gasta pombo",P[B].correio==1)
-- economia: preço sobe mais rápido que a renda, e há sempre algo para comprar
local up=true for i=2,#C.NestLevels do up=up and C.NestLevels[i]>C.NestLevels[i-1]*3 end t("reformas ficam caras",up)
-- lendário por hora (Chocadeira + regiões)
local Ov=require(RS.Shared.Ovos) local rg=Random.new(3) local leg,mit=0,0 local H=400
for h=1,H do for i=1,480 do local x=rg:NextNumber(0,10000) for _,r in C.Eggs.Rarities do x-=r.weight if x<=0 then if r.id=="lendario" then leg+=1 elseif r.id=="mitico" then mit+=1 end break end end end
 for _,r in {"feira","igarape","freezer","sertao","panelao","mata","serra","milharal"} do local L=Ov.brota(r) for i=1,112 do local o=Ov.get(Ov.pickFrom(L,rg:NextNumber())) if o.rarity=="lendario" then leg+=1 elseif o.rarity=="mitico" then mit+=1 end end end if h%20==0 then task.wait() end end
print("lendários por hora no servidor",leg/H,"míticos",mit/H) t("lendário é raro de verdade",leg/H<3.5 and leg/H>.8,leg/H) t("mítico: menos de 1 a cada 10 horas",mit/H<.12,mit/H)
print("TOTAL",ok+bad,"falhas",bad)

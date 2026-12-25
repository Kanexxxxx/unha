-- X15: manda lixo em todos os pedidos que o celular pode fazer. Nada pode dar erro, criar moeda, criar bicho nem sumir com ele
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0
local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
local N=require(RS.Shared.Net) N.init() local Sv=SSS.Server
local H={} local H2={}
N.event=function(n) return {OnServerEvent={Connect=function(_,h) H[n]=h return {Disconnect=function() end} end},FireClient=function() end,FireAllClients=function() end} end
for _,name in {"PlayerData","Economy","Monetization","World","Nests","Mochila","Portas","Quermesse","Combat","Usos","Ring","Ranking","Viagem","Companheiro"} do
 local m=require(Sv.Systems[name]) if m.init then local g,e=pcall(m.init) if not g then t("init "..name,false,e) end end end
local C=require(RS.Shared.Config) local F=require(RS.Shared.Formula)
local PD=require(Sv.Systems.PlayerData) local Ne=require(Sv.Systems.Nests) local Ec=require(Sv.Systems.Economy) local M=require(Sv.Systems.Mochila)
local U=require(Sv.Lib.Util) local allow=U.allow U.allow=function() return true end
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

local EU=P[A]
EU.gratis={} EU.pendente={} EU.achados={} EU.cesta={} EU.frutas={} EU.escolha="" EU.paginas={} EU.fama={}
local function bichos() local n=#EU.bag for _,s in EU.nest do n+=1 end local ch=Ne.carriedBy and Ne.carriedBy(ca) if ch then n+=1 end return n end
EU.bag={{kind="treco",id="saci",left=0},{kind="egg",id="raro",left=30}} EU.album={saci=1}
local RUIM={"nil",0,-1,1,2,3,1.5,0/0,1/0,-1/0,1e308,2^53,"","saci","comum","ovo","roda","tacho:gratis","tacho","boi:gratis","moringa","compra","ninho","sacola","pombo","glove","aura","acess","nome",string.rep("a",5000),"\0\1\2","%s%d%%","\u{1F4A9}",true,false,{},{1,2,3},{x={y={}}},Vector3.zero,CFrame.identity,Color3.new(),workspace,ra,ca,Enum.Material.Grass}
local nomes={} for n in H do table.insert(nomes,n) end table.sort(nomes) print("pedidos",#nomes,table.concat(nomes," "))
t("todos os pedidos ligados",#nomes>=21,#nomes)
local function v(i) local x=RUIM[i] if x=="nil" then return nil end return x end
local rg=Random.new(7) local total=0
for _,n in nomes do
 local erros,ex=0,nil EU.coins=0 local c0=EU.coins local fi0=EU.fichas local reb=EU.rebirths local e0=bichos()
 local td=EU.tutorialDone EU.dailyLastDay=os.time()//86400
 local function um(a,b,c,d) total+=1 local g,e=pcall(function() local co=coroutine.create(H[n]) local g2,e2=coroutine.resume(co,A,a,b,c,d) if not g2 then error(e2) end if coroutine.status(co)=="suspended" then coroutine.close(co) end end) if not g then erros+=1 ex=ex or (tostring(e).." com "..typeof(a).."/"..typeof(b).."/"..typeof(c)) end end
 for i=1,#RUIM do um(v(i)) end
 for i=1,260 do um(v(rg:NextInteger(1,#RUIM)),v(rg:NextInteger(1,#RUIM)),v(rg:NextInteger(1,#RUIM)),v(rg:NextInteger(1,#RUIM))) end
 t(n.." não quebra com lixo",erros==0,erros.." "..tostring(ex))
 local venda=n=="Sell" or n=="Mochila"
 t(n.." não dá moeda nem ficha",(venda or EU.coins<=c0) and EU.fichas<=fi0 and EU.rebirths==reb and EU.coins==EU.coins,EU.coins)
 t(n.." não cria bicho",bichos()<=e0,bichos().." de "..e0)
 if n=="Mate" then EU.mate="" end
end
print("tentativas",total)
-- trocar com vaga que não existe não some com ninguém
EU.bag={{kind="treco",id="saci",left=0}} for s=1,3 do Ne.takeSlot(A,s) Ne.putSlot(A,s,{kind="treco",id="boto",left=0}) end Ne.sync(A)
local b0=bichos() for s=-2,14 do local q=EU.bag[1] if q then pcall(M.op,A,"trocar",1,q.id,s) end end t("trocar com vaga torta não some com bicho",bichos()==b0,bichos().." de "..b0)
-- passe que ainda não confirmou: o que estava na vaga extra vai para a mochila
local I2=Ne._internal I2.unassign(A) EU.nest={["1"]={kind="treco",id="saci",left=0},["5"]={kind="treco",id="boto",left=0},["6"]={kind="egg",id="raro",left=40}} EU.bag={} EU.nestLevel=1 EU.rebirths=0 I2.assign(A,EU) Ne.sync(A)
t("vaga fechada fica guardada",bichos()==3 and EU.nest["5"]~=nil and EU.nest["6"]~=nil,bichos())
Ne.sync(A) M.tidy(A) t("e continua lá depois de salvar e arrumar",bichos()==3 and EU.nest["5"].id=="boto",bichos())
pass[A].vip=true M.tidy(A) Ne.sync(A) t("passe confirmado atrasado devolve cada um à vaga",bichos()==3 and #EU.bag==0 and #workspace.Itens:GetChildren()>=3,bichos().." mochila "..#EU.bag)
local s1=0 for _,q in Ne._internal.nests[Ne.nestOf(A)].slots do s1+=1 end t("os três estão no ninho",s1==3,s1)
I2.unassign(A) I2.assign(A,EU) Ne.sync(A) t("sair e voltar não duplica nem some",bichos()==3,bichos())
-- limite de pedidos segura metralhadora
local n=0 for i=1,500 do if allow(A,"Teste",5,8) then n+=1 end end t("500 pedidos de uma vez: passam só os do limite",n<=9,n)
print("TOTAL",ok+bad,"falhas",bad)

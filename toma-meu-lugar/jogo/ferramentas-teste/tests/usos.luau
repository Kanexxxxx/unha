local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0
local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
local N=require(RS.Shared.Net) N.init()
local Sv=SSS.Server
for _,name in {"PlayerData","Economy","Monetization","World","Nests","Mochila","Viagem","Achados","Moradores","Thieves","Ring","Usos"} do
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

local L=require(RS.Shared.Usos) local MX=require(RS.Shared.Mexe) local G=require(RS.Shared.Moradores) local Us=require(Sv.Systems.Usos) local Ac=require(Sv.Systems.Achados) local Th=require(Sv.Systems.Thieves) local Co=require(Sv.Systems.Combat) local Mo=require(Sv.Systems.Moradores) local Mon=require(Sv.Systems.Monetization)
for _,p in {A,B} do P[p].achados={} P[p].cesta={} P[p].escolha="" P[p].moradores={} P[p].pique=0 end
local p=P[A] local at=Vector3.new(0,6,0)
-- catálogo
local n=0 for id,d in MX.Achados do if (d::any).come~=nil and L.get(id)==nil then t("fruta de comer na hora: "..id,(d::any).forca~=nil or (d::any).corre~=nil or (d::any).pula~=nil or (d::any).moedas~=nil) continue end n+=1 t("tem uso: "..id,L.get(id)~=nil and Us._acoes[id]~=nil) end t("21 usos",#L.List==21 and n==21,#L.List)
local vis={} local rep=0 for _,u in L.List do local o=L.recorte(u.id) local k=tostring(o) if vis[k] or vis[u.verbo] or vis[u.faz] then rep+=1 end vis[k]=true vis[u.verbo]=true vis[u.faz]=true end t("nenhum repetido",rep==0,rep)
for _,c in L.Cestas do local ok2=c.productId==0 for id,q in c.leva do ok2=ok2 and L.get(id)~=nil and q>0 end t(c.key.." desligada e com itens que existem",ok2) end t("punhado desligado",L.Punhado.productId==0)
-- quem não tem não usa
t("sem nada não usa",Us.usa(A,"garapa")==false)
for _,x in {0,-1,1.5,{},false,"","xyz","__index","compra"} do local g,r=pcall(Us.usa,A,x) t("lixo "..tostring(x),g and r==false,r) end
t("nil não quebra",pcall(Us.usa,A,nil))
-- comprado sai primeiro, achado fica
p.achados.garapa=2 p.cesta.garapa=1
t("usa garapa",Us.usa(A,"garapa")==true) t("gasta o comprado",p.cesta.garapa==0 and p.achados.garapa==2) t("ficou ligeiro",Ac.pressa(A)>1.2,Ac.pressa(A)) t("avisou a tela",sawFx("uso") and sawFx("uso").kind=="garapa" and sawFx("uso").segundos==25)
t("tem espera",Us.usa(A,"garapa")==false and p.achados.garapa==2)
Us._prontos[A]={} t("depois gasta o achado",Us.usa(A,"garapa")==true and p.achados.garapa==1 and p.achados.garapa~=nil)
local function dar(id,k) p.achados[id]=k or 1 Us._prontos[A]={} end
-- não gasta à toa
for _,id in {"manga","figo","pinhao","ervilha","cebola"} do dar(id) if id=="figo" then for s,x in I.items do if x.kind=="egg" then x.left=2 end end end t(id.." sem alvo não gasta",Us.usa(A,id)==false and p.achados[id]==1) end
-- manga
local st=I.nests[Ne.nestOf(A)] st.stored=500 local c0=p.coins dar("manga") t("manga esvazia o cofrinho",Us.usa(A,"manga") and p.coins>=c0+500 and st.stored<1,p.coins)
-- figo
local ovo for _,x in st.slots do if x.kind=="egg" then ovo=x end end if ovo then ovo.left=200 dar("figo") t("figo adianta 45",Us.usa(A,"figo") and math.abs(ovo.left-155)<1,ovo.left) else t("tinha ovo",false) end
-- ipê dobra a renda
I.tick(1) local r0=W.nests[Ne.nestOf(A)].piggy:GetAttribute("Income") dar("ipe") Us.usa(A,"ipe") I.tick(1) local r1=W.nests[Ne.nestOf(A)].piggy:GetAttribute("Income") t("ipê dobra",r0>0 and math.abs(r1/r0-2)<1e-6,tostring(r0).." "..tostring(r1)) A:SetAttribute("Ipe",0) I.tick(1) t("ipê acaba",math.abs(W.nests[Ne.nestOf(A)].piggy:GetAttribute("Income")-r0)<1e-6)
-- caco fecha com cadeado recarregando
st.lockedUntil=0 st.lockReadyAt=1e9 dar("caco") t("caco fecha",Us.usa(A,"caco") and Ne.isLocked(Ne.nestOf(A))) dar("caco") t("já fechado não gasta",Us.usa(A,"caco")==false and p.achados.caco==1)
-- alho, palito, lasca
dar("dente") t("alho guarda",Us.usa(A,"dente") and A:GetAttribute("Alho")>os.clock()+50) dar("palito") local pq=p.pique t("palito dá pique",Us.usa(A,"palito") and p.pique>pq,p.pique) t("palito usado não dá ficha",p.fichas==0,p.fichas)
dar("lasca") t("lasca",Us.usa(A,"lasca"))
-- agulha
dar("agulha") for _,x in I.items do if x.state=="ground" then x.model:Destroy() end end
local g1=Us.usa(A,"agulha") t("agulha gasta só se achou",(g1 and p.achados.agulha==0) or (not g1 and p.achados.agulha==1))
Ne.launchEgg("raro",Vector3.new(40,0,40)) task.wait(4) dar("agulha") t("agulha aponta",Us.usa(A,"agulha") and typeof(sawFx("uso").alvo)=="Vector3")
-- cogumelo
dar("cogumelo") t("cogumelo planta",Us.usa(A,"cogumelo")) local cg=workspace.Plantados:FindFirstChild("cogumelo_plantado") t("cogumelo é sólido",cg~=nil and cg.CanCollide and cg.CanQuery and MX.Pula[cg.Name]~=nil) if cg then t("no tamanho",cg.Size.X>6 and cg.Size.X<7,cg.Size.X) end
-- feijão com ovo na mão
dar("feijao") t("feijão",Us.usa(A,"feijao"))
-- gambás
Th.spawnNow() task.wait(.3) local gm for _,m in W.npcs:GetChildren() do if m:FindFirstChild("HumanoidRootPart") and not m:GetAttribute("Espantalho") then gm=m end end t("nasceu gambá",gm~=nil)
if gm then local gr=gm.HumanoidRootPart gm:PivotTo(CFrame.new(ra.Position+Vector3.new(30,0,0))) task.wait() dar("pinhao") t("pinhão acerta",Us.usa(A,"pinhao")) task.wait(.6) t("gambá tombou",gm:GetAttribute("Ragdolled")==true or not gm.Parent,gm:GetAttribute("Ragdolled")) end
Th.spawnNow() task.wait(.2) local g2 for _,m in W.npcs:GetChildren() do if m~=gm and m:FindFirstChild("HumanoidRootPart") and not m:GetAttribute("Espantalho") then g2=m end end
if g2 then g2:PivotTo(CFrame.new(ra.Position+Vector3.new(6,0,0))) dar("ervilha") t("ervilha empurra",Us.usa(A,"ervilha") and sawFx("uso").n>=1) end
Th.spawnNow() task.wait(.2) local g3 for _,m in W.npcs:GetChildren() do if m~=gm and m~=g2 and m:FindFirstChild("HumanoidRootPart") and not m:GetAttribute("Espantalho") then g3=m end end
if g3 then g3:PivotTo(CFrame.new(ra.Position+Vector3.new(-9,0,0))) dar("cebola") t("cebola espanta",Us.usa(A,"cebola"))
 dar("banana") t("banana",Us.usa(A,"banana") and #Us._cascas==1) for i=1,4 do dar("banana") Us.usa(A,"banana") end t("no máximo 3 cascas",#Us._cascas<=3,#Us._cascas)
 local cs=Us._cascas[1] g3:SetAttribute("Ragdolled",nil) g3:PivotTo(CFrame.new(cs.at+Vector3.new(0,2,0))) local q=#Us._cascas Us._passo() t("gambá escorrega",#Us._cascas<q and g3:GetAttribute("Ragdolled")==true,g3:GetAttribute("Ragdolled")) end
dar("pipoca") t("pipoca",Us.usa(A,"pipoca") and Th._iscaPerto(ra.Position)~=nil and Th._iscaPerto(Vector3.new(900,0,900))==nil)
-- marcas de luta
for _,q in {{"abacaxi","Espinho",2},{"acai","SocoRoxo",3}} do dar(q[1]) t(q[1].." marca",Us.usa(A,q[1]) and A:GetAttribute(q[2])>os.clock() and A:GetAttribute(q[2].."N")==q[3]) end
dar("semente") t("vira abóbora",Us.usa(A,"semente") and A:GetAttribute("Abobora")>os.clock()+10)
dar("pimenta") t("pimenta",Us.usa(A,"pimenta") and Ac.pressa(A)>1.5) Ac.trava(A,5,.6) t("cebola freia",Ac.pressa(A)<1,Ac.pressa(A))
dar("sempreviva") t("sempre-viva",Us.usa(A,"sempreviva")) t("mão vazia não gasta a flor",Ne.firme(ca)==false and A:GetAttribute("Firme")>os.clock())
-- mole não usa
ca:SetAttribute("Ragdolled",true) dar("garapa") t("caído não usa",Us.usa(A,"garapa")==false and p.achados.garapa==1) ca:SetAttribute("Ragdolled",nil)
-- comprado não vira ficha: morador só conta o que foi achado
local id=G.List[1].id local pede,q=G.pedido(G.List[1],0) p.moradores[id]=0 p.achados[pede]=0 p.cesta[pede]=99 local fr=workspace:FindFirstChild("Moradores",true) local fch=p.fichas
local mm=Mo and Mo.conversa local posto for _,m in (fr and fr:GetChildren() or {}) do if m.PrimaryPart and m.PrimaryPart:FindFirstChild("Morador") and m.PrimaryPart.Morador:GetAttribute("Morador")==id then posto=m end end
if posto then ra.CFrame=CFrame.new(posto.PrimaryPart.Position+Vector3.new(0,0,6)) task.wait(.7) local r=Mo.conversa(A,id) t("morador recusa comprado",r=="pede" or r=="falta",r) t("nenhuma ficha saiu disso",p.fichas==fch and p.cesta[pede]==99) else t("achou morador",false) end
-- venda
notes={} Us._compra(A,"punhado","lasca") t("venda fechada avisa",#notes==1 and P[A].escolha=="lasca") Us._compra(A,"punhado","xyz") Us._compra(A,"nada") Us._compra(A,{}) t("compra torta não quebra",P[A].escolha=="lasca")
p.cesta={} t("entrega",Us._entrega(A,L.Cestas[1].leva) and p.cesta.pimenta==5 and p.cesta.garapa==5 and p.cesta.feijao==4 and p.cesta.cogumelo==4) Us._entrega(A,L.Cestas[4].leva) local s2=0 for _,v in p.cesta do s2+=v end t("feira inteira 63",s2==18+63,s2)
print("TOTAL",ok+bad,"falhas",bad)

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


-- X02/X03: o laço inteiro entre duas pessoas
local Co=require(Sv.Systems.Combat) local Ri=require(Sv.Systems.Ring) local Hud=nil
Co._gente=function() return {A,B} end
for _,q in {P[A],P[B]} do q.gratis={} q.pendente={} q.achados={} q.cesta={} end
local Ec2=0 local eventos={} N.event=function(n) return {OnServerEvent={Connect=function() end},FireClient=function(_,_,k,d) table.insert(eventos,{n,k,d}) end,FireAllClients=function(_,k,d) table.insert(eventos,{n,k,d}) end} end
local PU=C.Punch local base=Vector3.new(0,300,0)
local function poe(dx,dz,olha) ra.CFrame=CFrame.new(base) rb.CFrame=CFrame.new(base+Vector3.new(dx,0,dz)) cb:SetAttribute("Ragdolled",nil) cb:SetAttribute("GraceUntil",nil) end
local function pega() local a=Co._findTarget(A,ra) return a~=nil and a.player==B end
poe(0,-3) t("na frente e perto acerta",pega()) poe(0,-PU.Range) t("no limite da mira acerta",pega())
poe(0,-(PU.Range+PU.Folga-.1)) t("folga do celular vale",pega()) poe(0,-(PU.Range+PU.Folga+.3)) t("longe demais não acerta",not pega())
poe(0,5.5) t("nas costas não acerta",not pega()) poe(0,2) t("colado acerta de qualquer lado",pega())
local casa=Instance.new("Model") casa.Name="Casa" local par=Instance.new("Part") par.Anchored=true par.Size=Vector3.new(12,10,1) par.CFrame=CFrame.new(base+Vector3.new(0,0,-2.5)) par.Parent=casa casa.Parent=workspace
poe(0,-5) t("soco não atravessa parede",not pega()) par.CanCollide=false t("pano e folha não seguram o soco",pega()) casa:Destroy()
poe(0,-4) cb:SetAttribute("GraceUntil",os.clock()+5) t("quem acabou de levantar não apanha",not pega()) cb:SetAttribute("GraceUntil",nil)
cb:SetAttribute("Ragdolled",true) t("quem está no chão não apanha",not pega()) cb:SetAttribute("Ragdolled",nil)
-- B rouba do ninho de A, A soca B, a coisa cai e volta
local nA=Ne.nestOf(A) for s=1,3 do Ne.takeSlot(A,s) end Ne.putSlot(A,1,{kind="treco",id="saci",left=0}) Ne.sync(A)
local alvo=Ne._internal.nests[nA].slots[1] t("tem um saci no ninho de A",alvo~=nil) Ne._internal.nests[nA].lockedUntil=0 alvo.nasceu=nil
rb.CFrame=CFrame.new(alvo.core.Position+Vector3.new(0,2,2)) Ne._internal.pick(B)
t("B pegou do ninho de A",Ne.isCarrying(cb)) t("o corpo de B avisa que é roubado",cb:GetAttribute("Roubado")==true) t("A deixou de ter no salvo",P[A].nest["1"]==nil)
local antes=Ec2 ra.CFrame=CFrame.new(rb.Position+Vector3.new(0,0,3)) local f0=P[A].force
Co._punch(A,Vector3.zAxis) t("A acertou B",cb:GetAttribute("Ragdolled")~=nil or cb:GetAttribute("GraceUntil")~=nil) t("B soltou",not Ne.isCarrying(cb)) t("aviso de roubo apagou",cb:GetAttribute("Roubado")==nil and cb:GetAttribute("Cacado")==nil)
t("bater dá Força",P[A].force>f0,P[A].force)
local soco=nil for _,e in eventos do if e[1]=="Fx" and e[2]=="punch" then soco=e[3] end end t("todo mundo vê o soco",soco~=nil and soco.victim==B.UserId)
local n0=#eventos Co._punch(A,Vector3.zAxis) local de=0 for q=n0+1,#eventos do if eventos[q][2]=="punch" then de+=1 end end t("dois toques não viram dois socos",de==0,de)
-- ovo dos bons: caça começa, soltar limpa
cb:SetAttribute("Ragdolled",nil) local it=Ne.spawnWild("feira","lendario",rb.Position) Ne._internal.pick(B)
t("achou lendário: caça ligada",typeof(cb:GetAttribute("Cacado"))=="number") Ne.dropCarried(cb) t("soltou: caça apaga na hora",cb:GetAttribute("Cacado")==nil)
-- força muito maior voa mais, mas tem teto; mais fraco ainda empurra
t("mais forte manda mais longe",F.launch(5000,100,1)>F.launch(100,100,1)) t("mais fraco ainda empurra",F.launch(1,1e6,1)>=PU.MinLaunch) t("tem teto",F.launch(1e9,1,3.6)<=PU.MaxLaunch)
-- a plaquinha da seta
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local g,hd=pcall(require,Cl.Controllers.Hud)
if g then local a,r=hd.estadoDaCarga("egg",0,false) t("ovo calmo",a=="LEVE O OVO" and not r,a) a,r=hd.estadoDaCarga("egg",12.2,false) t("caçado",a=="CORRA! 13s" and r,a) a,r=hd.estadoDaCarga("treco",0,true) t("roubado",a=="FUJA COM ELE" and r,a) else t("Hud abre",false,hd) end
print("TOTAL",ok+bad,"falhas",bad)

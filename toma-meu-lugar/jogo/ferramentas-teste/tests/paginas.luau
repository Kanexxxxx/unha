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

local PG=require(RS.Shared.Paginas) local T=require(RS.Shared.Trecos) local Ov=require(RS.Shared.Ovos) local Arte=require(RS.Shared.Arte) local S=require(Sv.Systems.Paginas)
local vez={} for _,p in PG.List do for _,id in p.bichos do vez[id]=(vez[id] or 0)+1 end t("pagina "..p.id.." tem pintura",Arte["pg_"..p.id]~=nil) t("pagina "..p.id.." cabe no livro",#p.bichos>=2 and #p.bichos<=8,#p.bichos) end
local fora,dobra=0,0 for _,d in T.List do if not vez[d.id] then fora+=1 elseif vez[d.id]>1 then dobra+=1 end end
local soma=0 for _ in vez do soma+=1 end
t("todo bicho tem página",fora==0,fora) t("nenhum bicho em duas",dobra==0,dobra) t("página só com bicho que existe",soma==#T.List,soma)
local p=P[A] p.paginas={} p.album={}
t("sem nada não fecha",S.conferir(A)==0 and p.fichas==0)
local pg=PG.List[8]
for i,id in pg.bichos do if i>1 then p.album[id]=1 end end
t("faltando um não fecha",S.conferir(A)==0)
p.album[pg.bichos[1]]=0 t("zero não conta",S.conferir(A)==0)
p.album[pg.bichos[1]]=2
t("completa fecha uma",S.conferir(A)==1 and p.paginas[pg.id]==true)
t("paga as fichas",p.fichas==#pg.bichos,p.fichas) t("avisa a tela",sawFx("pagina")~=nil and sawFx("pagina").id==pg.id)
t("não paga duas vezes",S.conferir(A)==0 and p.fichas==#pg.bichos,p.fichas)
t("bônus de uma",math.abs(PG.bonus(p.paginas)-.05)<1e-9) t("bônus sem nada",PG.bonus(nil)==0 and PG.bonus({})==0) t("página inventada não soma",PG.bonus({xyz=true})==0)
p.album={} t("bônus fica para sempre",S.conferir(A)==0 and PG.bonus(p.paginas)>0)
for _,d in T.List do p.album[d.id]=1 end t("álbum cheio fecha as outras 9",S.conferir(A)==9) t("bônus cheio 50%",math.abs(PG.bonus(p.paginas)-.5)<1e-9)
-- renda de verdade no ninho
local g=W.nests[Ne.nestOf(A)].piggy P[A].paginas={} I.tick(1) local antes=g:GetAttribute("Income") P[A].paginas={panelao=true,noite=true} I.tick(1) local depois=g:GetAttribute("Income")
t("ninho rende 10% a mais com duas",antes and antes>0 and math.abs(depois/antes-1.1)<1e-6,tostring(antes).." "..tostring(depois))
local Q={} t("quem não carregou não quebra",pcall(S.conferir,Q))
print("TOTAL",ok+bad,"falhas",bad)

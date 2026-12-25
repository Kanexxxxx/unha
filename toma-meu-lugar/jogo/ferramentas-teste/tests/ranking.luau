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
N.event=function(n) return {OnServerEvent={Connect=function() end},FireClient=function(_,_,k,d) if n=="Notify" then table.insert(notes,k) else table.insert(fx,{k,d}) end end,FireAllClients=function(_,k,d) table.insert(fx,{k,d}) end} end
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
local function prof() return {coins=0,force=1,pique=0,rebirths=0,fichas=0,stats={},album={},missions={},nest={},paginas={},semana={n=0,pontos={},velhaN=0,velha={}},bag={},depois={},nestLevel=1,sack=0,pets={},aura="",correio=2,seen=0,owned={},mate="",glove="la",shoe="dedo",doors={},islands={},receipts={},dailyStreak=0,dailyLastDay=0,tutorialDone=true} end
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


local Fa=require(RS.Shared.Fama) local T=require(RS.Shared.Trecos) local Es=require(Sv.World.Estandartes) local Pl=require(Sv.World.Plantio) local R=require(Sv.Systems.Ranking) local Con=require(RS.Shared.Continente) local Ov=require(RS.Shared.Ovos)
t("ganchos ligados",pcall(R.init))
-- conta
t("sem nada vale zero",Fa.total({}, {}, {})==0)
local um={} local por={} for _,d in T.List do por[d.rarity]=por[d.rarity] or d.id end
for r,v in Fa.PONTOS do t("um "..r.." vale "..v,Fa.total({[por[r]]=1},{},{})==v,Fa.total({[por[r]]=1},{},{})) end
t("repetido vale um décimo",Fa.total({[por.epico]=3},{},{})==24) t("repetido tem teto",Fa.total({[por.epico]=21},{},{})==Fa.total({[por.epico]=900},{},{}))
t("página, bacia e interceptada somam",Fa.total({}, {feira=true}, {kings=2,intercepts=3})==40+16+15) t("bicho inventado não soma",Fa.total({xyz=5},{},{})==0)
-- semana: vira segunda 0h de Brasília
local seg=1782702000 -- 29/06/2026 03:00 UTC = segunda, 0h em Brasília
t("vira na segunda de Brasília",Fa.semana(seg)==Fa.semana(seg-1)+1 and Fa.semana(seg+604799)==Fa.semana(seg)) t("falta a semana toda",Fa.falta(seg)==604800 and Fa.falta(seg-1)==1)
t("onze lugares, nove do mapa",#Fa.Lugares==11 and not Fa.semanal("mundo") and not Fa.semanal("brasil") and Fa.semanal("quintal") and Fa.semanal("milharal") and not Fa.semanal("lua"))
for _,g in Con.List do t("lugar "..g.id.." tem placar",Fa.semanal(g.id)) end
-- armazém de mentira
local B0={} local cai=false local escritas=0
local G={poe=function(q,u,v) if cai then error("caiu") end escritas+=1 B0[q]=B0[q] or {} B0[q][u]=v end,le=function(q,n) if cai then error("caiu") end local o={} for u,v in B0[q] or {} do table.insert(o,{u=u,v=v}) end table.sort(o,function(a,b) return a.v>b.v end) while #o>n do table.remove(o) end return o end}
local agora=seg+1000 R._teste(G,function() return agora end,{[A]=true})
local n0=Fa.semana(agora)
-- estandartes
Es.build() local pasta=workspace:FindFirstChild("Estandartes")
local cont=0 for _,m in pasta:GetChildren() do cont+=1 end t("um estandarte por porta",cont==#Pl.portas and cont==9,cont.." "..#Pl.portas)
local ruim="" for _,m in pasta:GetChildren() do local pano=m:FindFirstChild("Tecido") if not (pano and m:FindFirstChild("Mastro") and pano:GetAttribute("Estandarte")) then ruim..=m.Name end
 local c=pano.Position local h=Con.height(c.X,c.Z) if c.Y-pano.Size.Y/2-h<1.2 or c.Y-h>12 then ruim..=m.Name.." altura "..(c.Y-h).." " end
 for _,o in workspace:GetPartBoundsInBox(pano.CFrame,pano.Size*.9) do if not o:IsDescendantOf(m) and o.Transparency<1 then ruim..=m.Name.." x "..o:GetFullName().." " end end end
t("panos no ar e sem nada atravessando",ruim=="",ruim)
local function pano(id) return pasta["Estandarte_"..id].Tecido:FindFirstChildOfClass("SurfaceGui").Tela end
t("vago mostra o emblema",pano("feira").Foto.Visible==false)
-- pontos por lugar
local eggs={} for _,o in Ov.List do if o.ilha~="" then eggs[o.ilha]=eggs[o.ilha] or o.id end end
Ne.Hatched:Fire(A,por.lendario,"lendario",eggs.feira) Ne.Hatched:Fire(B,por.raro,"raro",eggs.feira) Ne.Intercepted:Fire(B,A,eggs.feira)
t("chocou na Feira conta na Feira",P[A].semana.pontos.feira==120 and P[A].semana.n==n0,P[A].semana.pontos.feira) t("interceptou também conta",P[B].semana.pontos.feira==9,P[B].semana.pontos.feira)
ra.CFrame=CFrame.new(Con.get("mata") and Pl.portas[2].frame.Position or Vector3.zero) local onde=Con.at(ra.Position)
local ev for _,o in Ov.List do if o.ilha=="" then ev=o.id end end Ne.Hatched:Fire(A,por.epico,"epico",ev) t("ovo de evento vale onde a pessoa está",onde~="feira" and P[A].semana.pontos[onde]==20,onde)
-- grava e lê
P[A].album={[por.lendario]=1,[por.epico]=1} P[B].album={[por.raro]=1}
R._grava(A) R._grava(B) local w=escritas R._grava(A) t("não grava de novo o que não mudou",escritas==w,escritas-w)
t("mundo tem os dois, Brasil só quem é daqui",B0.mundo[11]==140 and B0.mundo[12]==4 and B0.brasil[11]==140 and B0.brasil[12]==nil)
table.clear(fx) R._le("feira") R._le("mundo") local q=R._quadros() t("ordem certa",#q.feira==2 and q.feira[1].u==11 and q.feira[1].v==120 and q.feira[2].u==12)
t("estandarte mostra quem manda",pano("feira").Foto.Visible and string.find(pano("feira").Foto.Image,"id=11&",1,true)~=nil and pano("mata").Foto.Visible==(false))
t("manda para as telas",#fx==2 and fx[1][1].feira~=nil and fx[1][2]==nil)
Ne.Hatched:Fire(B,por.mitico,"mitico",eggs.feira) R._grava(B) R._le("feira") t("troca de dono",R._quadros().feira[1].u==12)
-- caiu o armazém: nada quebra, nada some
cai=true t("armazém fora do ar não quebra",pcall(R._grava,A) and pcall(R._le,"feira") and #R._quadros().feira==2) cai=false
-- virou a semana
agora=seg+604800+30 R._le("feira") t("virou: fica vago",#R._quadros().feira==0 and pano("feira").Foto.Visible==false)
R._grava(A) R._grava(B) t("semana guardada para conferir",P[A].semana.velha.feira==120 and P[A].semana.velhaN==n0 and next(P[A].semana.pontos)==nil)
local f0=P[A].fichas R._premia(A) t("espera os outros servidores",P[A].fichas==f0 and P[A].semana.velha.feira==120)
agora=seg+604800+500 table.clear(fx) cai=true R._premia(A) t("sem armazém não perde o prêmio",P[A].semana.velha.feira==120) cai=false
R._premia(A) R._premia(B) t("2º ganha 8 (e 1º no outro lugar 12)",P[A].fichas==f0+20,P[A].fichas-f0) t("1º ganha 12",P[B].fichas==12,P[B].fichas) t("avisa a pessoa",sawFx("semana")~=nil or #fx>=2)
local f1=P[A].fichas R._premia(A) t("não paga duas vezes",P[A].fichas==f1) R._grava(A) R._premia(A) t("nem depois de gravar",P[A].fichas==f1)
-- voltou só três semanas depois
Ne.Hatched:Fire(A,por.raro,"raro",eggs.serra) R._grava(A) local nn=P[A].semana.n agora+=604800*3 R._grava(A) t("quem some por semanas ainda confere",P[A].semana.velhaN==nn and P[A].semana.velha.serra==4) R._premia(A) t("e recebe",P[A].fichas==f1+12,P[A].fichas-f1)
t("perfil de quem não carregou não quebra",pcall(R._grava,{}) and pcall(R._premia,{}))
-- interceptar o mesmo ovo de novo não paga
print("TOTAL",ok+bad,"falhas",bad)

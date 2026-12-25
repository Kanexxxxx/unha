local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
local N=require(RS.Shared.Net) N.init() local Sv=SSS.Server
for _,name in {"PlayerData","Economy","World","Nests","Viagem","Achados"} do local m=require(Sv.Systems[name]) if m.init then local g,e=pcall(m.init) if not g then t("init "..name,false,e) end end end
local PD=require(Sv.Systems.PlayerData) local Ne=require(Sv.Systems.Nests) local Ac=require(Sv.Systems.Achados) local X=require(RS.Shared.Mexe)
local Pl=require(Sv.World.Plantio) local Ar=require(Sv.World.Arquipelago)
local fx={} N.event=function(n) return {FireClient=function(_,_,k,d) table.insert(fx,{k,d}) end,FireAllClients=function(_,k,d) table.insert(fx,{k,d}) end} end
local function last(k) for i=#fx,1,-1 do if fx[i][1]==k then return fx[i][2] end end return nil end
local ch=Instance.new("Model") local root=Instance.new("Part") root.Name="HumanoidRootPart" root.Size=Vector3.new(1.3,1.3,.7) root.Anchored=true root.Parent=ch ch.PrimaryPart=root Instance.new("Humanoid").Parent=ch ch.Parent=workspace
local at2={} local A={Character=ch,UserId=11,DisplayName="Ana_Lua",Name="Ana_Lua",Parent=game} function A.SetAttribute(_,k,v) at2[k]=v end function A.GetAttribute(_,k) return at2[k] end
local P={coins=0,force=1,pique=0,rebirths=0,fichas=0,stats={},album={},missions={{id="mexe6",progress=0,goal=9999,reward=1,force=1}},nest={},bag={},depois={},achados={},nestLevel=1}
PD.get=function() return P end PD.passes=function() return {} end PD.hasPass=function() return false end PD.markChanged=function() end PD.bump=function() end
-- cada tipo existe no mapa?
local um={} local quant={} for _,l in {Pl.props,Ar.props} do for _,p in l do local n=p.model.Name quant[n]=(quant[n] or 0)+1 um[n]=um[n] or p end end
local falta={} for k in X.Coisas do if not um[k] then table.insert(falta,k) end end
t("todo tipo da tabela existe no mapa",#falta==0,table.concat(falta," ")) local tot=0 for _,n in quant do tot+=n end print("coisas que reagem",tot,"tipos",(function() local n=0 for _ in X.Coisas do n+=1 end return n end)())
for id,a in X.Achados do if not RS.Moldes:FindFirstChild(a.molde or "ach_"..id) then t("molde do achado "..id,false) end end
for k,c in X.Coisas do if c.solta and not X.Achados[c.solta] then t("achado de "..k,false,c.solta) end end
-- soca cada uma até completar (longe das outras: usa a mira de verdade)
local ruins={} local semCair={} local Players=game:GetService("Players")
local eventos={}
for k,c in X.Coisas do local p=um[k] if p then
 if c.ato=="nota" or c.livre then continue end
 local dir=Vector3.new(0,0,1) local from=p.at-dir*(p.r+3)
 -- isola: só esta coisa na lista
 local g1,g2=Pl.props,Ar.props
 table.clear(eventos)
 local save=table.clone(Pl.props) local save2=table.clone(Ar.props) table.clear(Pl.props) table.clear(Ar.props) table.insert(Pl.props,p) p.ready=0
 local feito=false for g=1,c.golpes do from=p.at-dir*(p.r+3) local s=Ac.soco(A,from,dir) local d=last("prop") if not s or d.golpe~=g then table.insert(ruins,k..g) end if d.fim then feito=true eventos[k]=d end end
 if not feito then table.insert(ruins,k.." não completou") end
 if c.solta and not c.chance and not (eventos[k] and eventos[k].caem and #eventos[k].caem==(c.n or 1)) then table.insert(semCair,k) end
 local antes=P.coins local s=Ac.soco(A,p.at-dir*(p.r+3),dir) if c.some then if s then table.insert(ruins,k.." socou o que sumiu") end elseif P.coins~=antes or not last("prop").vazio then table.insert(ruins,k.." pagou duas vezes") end
 table.move(save,1,#save,1,Pl.props) table.move(save2,1,#save2,1,Ar.props)
 for _,cc in Ac._caidos do cc.nasceu=-99 end Ac._passo()
end end
t("cada coisa solta no golpe certo e não paga duas vezes",#ruins==0,table.concat(ruins,", ")) t("quem solta achado solta mesmo",#semCair==0,table.concat(semCair," "))
t("missão de mexer no mundo anda",P.missions[1].progress>30,P.missions[1].progress)
local vivos=0 for _ in Ac._caidos do vivos+=1 end t("achado velho some",vivos==0,vivos)
-- futebol de meia
do local bola for _,p in Ar.props do if p.model.Name=="bolameia" then bola=p end end
 t("bola e trave existem",bola~=nil and bola.gol~=nil) local s1,s2=table.clone(Pl.props),table.clone(Ar.props) table.clear(Pl.props) table.clear(Ar.props) table.insert(Ar.props,bola)
 local g=bola.gol local casa,cf0=bola.at,bola.model.CFrame local para=g.LookVector*-1 local function chuta(dir) bola.ready=0 local s=Ac.soco(A,bola.at-dir*(bola.r+2),dir) return s and last("prop") end
 local p0=g:PointToObjectSpace(bola.at) t("bola nasce na frente da trave",p0.Z<-5 and math.abs(p0.X)<1,tostring(p0))
 local c0=P.coins local d1=chuta(para) local n=1 while d1 and not d1.gol and not d1.fora and n<6 do d1=chuta(para) n+=1 end t("chute reto dá gol em até dois socos",d1 and d1.gol and n<=2,n) t("gol paga",P.coins>c0,P.coins-c0)
 task.wait(3) t("bola volta para a marca",(bola.at-casa).Magnitude<.01 and (bola.model.Position-cf0.Position).Magnitude<.01,tostring(bola.model.Position-cf0.Position))
 local c1=P.coins d1=chuta(para) n=1 while not d1.gol and n<6 do d1=chuta(para) n+=1 end t("segundo gol seguido vale, mas não paga de novo",d1.gol and P.coins==c1,P.coins-c1) task.wait(3)
 local lado=g.RightVector chuta(lado) local d2=chuta(lado) task.wait(1.3) t("dois socos seguidos: a peça para onde a conta diz",(Vector3.new(bola.model.Position.X-cf0.X,0,bola.model.Position.Z-cf0.Z)-Vector3.new(bola.at.X-casa.X,0,bola.at.Z-casa.Z)).Magnitude<.05)
 n=0 while not d2.fora and n<8 do d2=chuta(lado) n+=1 end t("longe demais volta sozinha",d2.fora and not d2.gol,n) task.wait(3) t("voltou",(bola.at-casa).Magnitude<.01)
 table.clear(Pl.props) table.clear(Ar.props) table.move(s1,1,#s1,1,Pl.props) table.move(s2,1,#s2,1,Ar.props) end
-- melodia: três cristais não bastam, repetir não conta, o quarto solta
local cr={} for _,p in Pl.props do if p.model.Name=="cristalraio" then table.insert(cr,p) end end
local save=table.clone(Pl.props) local function toca(p) table.clear(Pl.props) table.insert(Pl.props,p) Ac.soco(A,p.at-Vector3.zAxis*(p.r+3),Vector3.zAxis) return last("prop") end
local a=toca(cr[1]) local b=toca(cr[1]) local c3=toca(cr[2]) toca(cr[3]) local d4=toca(cr[4]) table.clear(Pl.props) table.move(save,1,#save,1,Pl.props)
t("melodia de quatro cristais",a.nota==1 and b.nota==-1 and c3.nota==2 and d4.fim and #d4.caem==1,d4.nota)
-- pegar andando
local id=d4.caem[1].id local to=d4.caem[1].to root.CFrame=CFrame.new(to+Vector3.new(30,2,0)) for _,q in Ac._caidos do q.nasceu=os.clock()-2 end Ac._passo() t("de longe não pega",Ac._caidos[id]~=nil)
root.CFrame=CFrame.new(to+Vector3.new(2,2,0)) local c0,f0=P.coins,P.fichas Ac._passo() t("passar por cima pega e paga",Ac._caidos[id]==nil and P.achados.lasca==1 and P.coins>=c0+22) t("primeiro de cada tipo dá uma ficha",P.fichas==f0+1,P.fichas-f0)
for _,k in {"pimenta","garapa","cebola","dente"} do local r=Ac.solta(A,k,root.Position) Ac._caidos[r.id].nasceu=os.clock()-2 Ac._caidos[r.id].at=root.Position Ac._passo() end
t("pegar só guarda: não acelera nem trava",Ac.pressa(A)==1,Ac.pressa(A)) t("pegar alho não gasta o alho",(at2.Alho or 0)<=os.clock())
Ac.acelera(A,8,1.55) Ac.acelera(A,25,1.25) t("usar pimenta acelera e garapa não diminui",Ac.pressa(A)==1.55,Ac.pressa(A))
for i=1,30 do Ac.solta(A,"manga",root.Position) end local n=0 for _ in Ac._caidos do n+=1 end t("teto de achados no chão",n<=14,n)
-- a pedra aponta um ovo de verdade
Ne.spawnWild("mata","musgo",um.pedracara.at+Vector3.new(60,0,0)) local fala,alvo=Ac._dica(um.pedracara.at,X.Coisas.pedracara.falas) t("a pedra aponta o ovo",alvo~=nil and not string.find(fala,"{"),fala) print("pedra disse:",fala)
-- tempo da mira com o mapa inteiro
local t0=os.clock() for i=1,200 do Ac._mira(Vector3.new(i*4-400,10,300),Vector3.zAxis,os.clock()) end print("mira ms",(os.clock()-t0)*5)
-- cliente: cada ato quadro a quadro, sem NaN e voltando ao lugar
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local M=require(Cl.Controllers.Mexe)
local torto={} for nome,ato in M._ATOS do for _,q in {0.34,1} do for i=0,60 do local cf,k=ato.f(i/60,Vector3.new(.6,0,.8),q) if cf~=cf or k~=k or k.Y<-0.01 or k.Y>2 or cf.Position.Magnitude>12 then table.insert(torto,nome..i) end end local cf,k=ato.f(1,Vector3.new(.6,0,.8),q) if q<1 and nome~="desliza" and (cf.Position.Magnitude>0.15 or math.abs(cf.UpVector.Y-1)>0.02 or (k-Vector3.one).Magnitude>0.12) then table.insert(torto,nome.." não volta "..tostring(k).." "..tostring(cf.UpVector.Y)) end end end
t("todos os atos lisos e voltando ao lugar",#torto==0,table.concat(torto,", "))
for k,c in X.Coisas do if not M._ATOS[c.ato] then t("ato de "..k,false,c.ato) end end
for k,c in X.Coisas do local g,e=pcall(M._prop,{model=um[k].model,at=um[k].at,dir=Vector3.xAxis,userId=11,golpe=c.golpes,total=c.golpes,fim=true,espera=5,coins=1,caem={{id=9000,achado="manga",to=um[k].at}},nota=4}) if not g then t("prop "..k,false,e) end end
local g,e=pcall(function() for i=1,20 do M._anima(os.clock()+i*0.1) M._desenha(os.clock()+i*0.1) end end) t("cliente anima tudo junto",g,e)
print("TOTAL",ok+bad,"falhas",bad)
local pior={} for nome,ato in M._ATOS do for _,q in {0.34,1} do local n=math.ceil(ato.dur*60) local ant,ka=ato.f(0,Vector3.new(.6,0,.8),q) local m,mk=(ant.UpVector-Vector3.yAxis).Magnitude,(ka-Vector3.one).Magnitude for i=1,n do local cf,k=ato.f(i/n,Vector3.new(.6,0,.8),q) m=math.max(m,(cf.UpVector-ant.UpVector).Magnitude) mk=math.max(mk,(k-ka).Magnitude) ant,ka=cf,k end if m>0.35 or mk>0.4 then table.insert(pior,string.format("%s %.2f %.2f",nome,m,mk)) end end end
print("SALTOS",#pior,table.concat(pior," | "))

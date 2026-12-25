local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
local N=require(RS.Shared.Net) N.init() local Sv=SSS.Server local t0=os.clock()
for _,name in {"PlayerData","Economy","World","Nests","Viagem","Achados","Moradores"} do local m=require(Sv.Systems[name]) if m.init then local g,e=pcall(m.init) if not g then t("init "..name,false,e) end end end
print("montar o mundo levou",math.floor(os.clock()-t0),"s")
local PD=require(Sv.Systems.PlayerData) local Ne=require(Sv.Systems.Nests) local Ac=require(Sv.Systems.Achados) local Mo=require(Sv.Systems.Moradores) local G=require(RS.Shared.Moradores) local X=require(RS.Shared.Mexe)
local Con=require(RS.Shared.Continente)
local fx={} N.event=function(n) return {FireClient=function(_,_,k,d) table.insert(fx,{k,d}) end,FireAllClients=function(_,k,d) table.insert(fx,{k,d}) end} end
local function last(k) for i=#fx,1,-1 do if fx[i][1]==k then return fx[i][2] end end return nil end
local ch=Instance.new("Model") local root=Instance.new("Part") root.Name="HumanoidRootPart" root.Size=Vector3.new(1.3,1.3,.7) root.Anchored=true root.Parent=ch ch.PrimaryPart=root Instance.new("Humanoid").Parent=ch ch.Parent=workspace
local at2={} local A={Character=ch,UserId=11,DisplayName="Ana_Lua",Name="Ana_Lua",Parent=game} function A.SetAttribute(_,k,v) at2[k]=v end function A.GetAttribute(_,k) return at2[k] end
local P={coins=0,force=1,pique=0,rebirths=0,fichas=0,shoe="",stats={},album={},missions={{id="favor2",progress=0,goal=9999,reward=1,force=1}},nest={},bag={},depois={},achados={},moradores={},nestLevel=1}
PD.get=function() return P end PD.passes=function() return {} end PD.hasPass=function() return false end PD.markChanged=function() end PD.bump=function() end
-- lugar de cada um
local n=0 local ruim={} local ps={} for _,d in G.List do local p=Mo.postos[d.id] if not p then table.insert(ruim,d.id.." sem lugar") continue end n+=1
 local f=p.frame local reg=Con.at(f.Position) local pecas=0 for _,c in p.model:GetChildren() do if c:IsA("MeshPart") then pecas+=1 end end
 local perto=nil local o=OverlapParams.new() o.FilterType=Enum.RaycastFilterType.Exclude o.FilterDescendantsInstances={workspace.Terrain,p.model} for _,q in workspace:GetPartBoundsInBox(f*CFrame.new(0,4,0),Vector3.new(3.4,5,3.4),o) do if q.Transparency<1 or q.CanCollide then perto=q.Name end end
 local tx=(d.id..": "..math.floor(f.X).." "..math.floor(f.Y).." "..math.floor(f.Z).." reg="..tostring(reg).." via="..math.floor(Con.road(f.X,f.Z)).." pecas="..pecas..(perto and " ENCOSTA "..perto or "")) print("LUGAR",tx)
 if perto then table.insert(ruim,d.id.." encosta em "..perto) end if d.regiao~="quintal" and reg~=d.regiao then table.insert(ruim,d.id.." fora da região") end if pecas<5 then table.insert(ruim,d.id.." faltam peças") end
 local h=Con.height(f.X,f.Z) if d.regiao~="quintal" and Con.water(f.X,f.Z,h) then table.insert(ruim,d.id.." dentro d'água") end ps[d.id]=p end
t("os doze têm lugar bom",n==12 and #ruim==0,table.concat(ruim,"; "))
for _,d in G.List do for _,q in d.quer do local a=X.Achados[q[1]] local cai=false for _,c in X.Coisas do if c.solta==q[1] then cai=true end end if not a or not cai then t("pedido de "..d.id,false,q[1]) end if q[2]>1 and not G.PLURAL[q[1]] then t("plural "..q[1],false) end end if #d.amigo~=3 or #d.oi<3 then t("falas "..d.id,false) end end
-- conversa
local function vai(id,longe) root.CFrame=ps[id].frame*CFrame.new(0,3,longe or -6) end
local function fala(id) task.wait(.62) return Mo.conversa(A,id) end
vai("caldo",-60) t("de longe não conversa",fala("caldo")==nil)
vai("caldo") t("primeiro ele se apresenta",fala("caldo")=="oi") t("depois pede",fala("caldo")=="pede" and last("morador").achado=="feijao" and last("morador").n==3)
P.achados.feijao=1 t("falta um pouco",fala("caldo")=="falta" and last("morador").tem==1)
P.achados.feijao=5 local f0=P.force t("entrega",fala("caldo")=="entrega") t("recolhe só o pedido e guarda a descoberta",P.achados.feijao==2) t("caldo dá Força",P.force>=f0+60,P.force-f0) t("missão de favor anda",P.missions[1].progress==1)
P.achados.dente=9 t("descansa antes do próximo",fala("caldo")=="descansa" and P.achados.dente==9)
t("clique repetido é ignorado",(function() task.wait(.62) Mo.conversa(A,"caldo") return Mo.conversa(A,"caldo")==nil end)())
t("id inventado não quebra",Mo.conversa(A,"xuxa")==nil)
-- todos os agrados
Ne.spawnWild("mata","musgo",ps.assobio.frame.Position+Vector3.new(60,0,0))
local quebra={} for _,d in G.List do if d.id~="caldo" then vai(d.id) Mo._zera(A) P.moradores[d.id]=2 local a,q=G.pedido(d,2) P.achados[a]=q local c0=P.fichas local g,e=pcall(fala,d.id) if not g or e~="entrega" then table.insert(quebra,d.id..":"..tostring(e)) elseif last("morador").amigo~=1 or P.fichas<c0+3 then table.insert(quebra,d.id.." amizade") end if P.achados[a]~=0 then table.insert(quebra,d.id.." não recolheu") end end end
t("os doze agrados funcionam e o terceiro favor vira amizade",#quebra==0,table.concat(quebra,"; "))
t("espantalho e banho valem",(at2.Alho or 0)>os.clock()+100 and (at2.Banho or 0)>os.clock()+30) t("vento empurra",Ac.pressa(A)>1.2,Ac.pressa(A))
vai("assobio") Mo._zera(A) P.moradores.assobio=0 P.achados.cogumelo=2 fala("assobio") t("assobio acha o ovo",last("morador").alvo~=nil) vai("tiao") Mo._zera(A) for _,c in Ac._caidos do c.nasceu=-99 end Ac._passo() P.moradores.tiao=0 P.achados.acai=3 fala("tiao") t("tião pesca três",last("morador").peixes and #last("morador").peixes==3)
-- cliente: poses lisas o dia inteiro, sem NaN, sem peça voando
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local sgT=Instance.new("SurfaceGui") sgT.Parent=workspace require(Cl.Lib.Ui).setTestHost(sgT) local M=require(Cl.Controllers.Moradores) local pose=M._novaPose()
local torto={} local salto={} for _,d in G.List do local ant={} for i=0,1500 do local tt=i/30 local q={t=tt,fala=if i>700 then 1 else 0,festa=if i>900 and i<954 then 1.8-(i-900)/30 else 0,susto=if i>1100 and i<1121 then .7-(i-1100)/30 else 0,perto=if i>600 then 1 else 0,noite=.5,vento=.5,anda=0,la=0,sono=0}
 local g,r=pcall(M.resolve,d,CFrame.new(0,0,0),0.4,Vector2.new(.2,.1),q,pose) if not g then table.insert(torto,d.id..r) break end
 for k,x in r do if x.cf~=x.cf or x.s~=x.s or x.s.Magnitude>4.5 or x.s.X<.2 then table.insert(torto,d.id..k..i) end local a=ant[k] if a and i~=601 and i~=701 and i~=1100 and i~=900 and i~=1121 and i~=954 then local dd=(a.Position-x.cf.Position).Magnitude local lim=if k=="Extra" and d.id=="tiao" then 3 elseif i>900 and i<954 then 1.8 else 1.3 if dd>lim and not salto[d.id..k] then salto[d.id..k]=string.format("%.2f@%d",dd,i) end end ant[k]=x.cf end end end
t("poses sem NaN",#torto==0,table.concat(torto," "):sub(1,300)) local st={} for k,v in salto do table.insert(st,k.."="..v) end t("movimento contínuo",#st==0,table.concat(st," "))
M.init() for _,d in G.List do M.liga(ps[d.id].model) end local viv=0 for _ in M._vivos do viv+=1 end t("cliente liga os doze",viv==12,viv)
local g,e=pcall(function() for i=1,600 do for _,v in M._vivos do M.desenha(v,i/20,1/20,if i%200<100 then v.base*Vector3.new(3,4,-9) else nil) end end end) t("cliente desenha trinta segundos",g,e)
local c0=os.clock() for i=1,100 do for _,v in M._vivos do M.desenha(v,i/30,1/30,nil) end end print("custo por quadro dos doze ms",(os.clock()-c0)*10)
local er={} for _,d in G.List do for _,es in {"oi","pede","falta","descansa","entrega"} do local gg,ee=pcall(M._fala,{id=d.id,estado=es,achado=d.quer[1][1],n=2,tem=1,favores=3,amizade=2,amigo=1,alvo=Vector3.new(0,0,300),peixes={}}) if not gg then table.insert(er,d.id..es..tostring(ee)) end end local gg,ee=pcall(M._oi,M._vivos[d.id]) if not gg then table.insert(er,tostring(ee)) end end task.wait(2.5) t("todas as falas saem",#er==0,table.concat(er," "):sub(1,300))
print("TOTAL",ok,"falhas",bad)

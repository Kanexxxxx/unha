-- P05: a briga inteira com o Bicho-Papelão, com gente de mentira e relógio de mentira
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 print("FALHOU",n,x) end end
local N=require(RS.Shared.Net) N.init() local eventos={}
N.event=function(n) return {OnServerEvent={Connect=function() end},FireClient=function(_,_,k,d) table.insert(eventos,{k,d}) end,FireAllClients=function(_,k,d) table.insert(eventos,{k,d}) end} end
local Sv=SSS.Server.Systems local PD=require(Sv.PlayerData) local Ec=require(Sv.Economy) local Vi=require(Sv.Viagem) local B=require(RS.Shared.Papelao) local Cf=require(RS.Shared.Config)
local Ch=require(Sv.Chefe) Ch.init()
local perf={} PD.get=function(p) return perf[p] end PD.markChanged=function() end PD.bump=function(p,k) perf[p].stats[k]=(perf[p].stats[k] or 0)+1 end PD.passes=function() return {} end
local tombos=0 Vi.knock=function(p) p.chao=p.agora+2.6 p.tombos+=1 tombos+=1 end
local hora=5000.0 local fila={} Ch._hora=function() return hora end
Ch._depois=function(s,f) table.insert(fila,{hora+s,f}) end
local gente={} local mundo=function(dt) end
Ch._pausa=function(s) hora+=s for i=#fila,1,-1 do if hora>=fila[i][1] then local f=table.remove(fila,i)[2] f() end end mundo(s) end
Ch._gente=function() local o={} for _,g in gente do if B.dentro(g.root.Position,6) then table.insert(o,{player=g,model=g.Character,root=g.root}) end end return o end
local R=Random.new(7)
local function pessoa(i,hab,forca) local ch=Instance.new("Model") local r=Instance.new("Part") r.Size=Vector3.new(1.4,1.4,.7) r.Anchored=true r.Name="HumanoidRootPart" r.Parent=ch local h=Instance.new("Humanoid") h.HipHeight=1.4 h.Parent=ch ch.Parent=workspace
 r.CFrame=CFrame.new(B.CENTRO+Vector3.new(i*3-6,2.1,-18))
 local g={UserId=i,DisplayName="P"..i,Name="P"..i,Parent=game,Character=ch,root=r,hab=hab,forca=forca,chao=0,tombos=0,agora=0,prox=0,combo=0,socos=0,pulo=0,decide={}}
 perf[g]={coins=0,force=forca,pique=0,rebirths=0,fichas=0,stats={},owned={}} function g.GetAttribute() return nil end function g.SetAttribute() end return g end
local ALT=B.CENTRO.Y+2.1
-- cada um: vai até ele, soca, pula o pisão se perceber, sai do X, devolve caixa, segue a caixa certa com os olhos
local function move(g,dt) g.agora=hora if hora<g.chao then return end
 local e,vida=Ch._estado() local pos=B.onde(e,hora) local r=g.root local p=r.Position local alvo=pos local perto=B.CORPO+4
 g.decide[e.n]=g.decide[e.n] or {esperto=R:NextNumber()<g.hab,qual=(R:NextNumber()<g.hab) and 2 or (R:NextNumber()<.5 and 1 or 3)} local d=g.decide[e.n]
 local y=ALT
 if e.f=="pisao" and d.esperto then local s=hora-e.t0-B.PISAO.bate if s>-.25 and s<.3 then y=ALT+4 end end
 local foge=false
 if e.f=="joga" and e.m and d.esperto then for i,m in e.m do local q=Vector3.new(m.x,p.Y,m.z) if hora<B.queda(e,i)+.1 and (p-q).Magnitude<B.JOGA.raio+1.5 then alvo=p+(p-q+Vector3.new(.1,0,0)).Unit*8 foge=true perto=0 end end end
 if e.f=="escolhe" then local ab=e.abertas or {} local q=d.qual if table.find(ab,q) then q=2 end alvo=B.copo(e,q,hora) perto=6.5 end
 local v=(alvo-p)*Vector3.new(1,0,1) local anda=math.min(math.max(0,v.Magnitude-perto),16*.7*dt)
 local np=p+(if v.Magnitude>.05 then v.Unit*anda else Vector3.zero) np=Vector3.new(np.X,y,np.Z)
 local olha=(alvo-np)*Vector3.new(1,0,1) r.CFrame=if olha.Magnitude>.1 then CFrame.lookAt(np,np+olha) else CFrame.new(np)
 if hora>=g.prox and not foge then g.prox=hora+Cf.Punch.Cooldown+.08 local forte=g.combo>=2 if Ch.soco(g,r,g.forca,forte) then g.combo=if forte then 0 else g.combo+1 g.socos+=1 end end end
mundo=function(dt) for _,g in gente do move(g,dt) end end
local function luta(n,hab,forca) gente={} tombos=0 table.clear(eventos) table.clear(fila) for i=1,n do gente[i]=pessoa(i,hab,forca) end local t0=hora local ok,v=pcall(Ch._briga,B.LUTA) if not ok then t("briga sem erro",false,v) return false,0 end
 return v,hora-t0 end
for _,c in {{1,.35,1},{1,.6,1},{1,.85,1},{1,.6,5000},{2,.6,50},{4,.6,50},{8,.5,50}} do local ganhou,tot,tb=0,0,0 for k=1,6 do local v,s=luta(c[1],c[2],c[3]) if v then ganhou+=1 end tot+=s-11.4 tb+=tombos/c[1] end
 print(("LUTA gente=%d habilidade=%.2f forca=%d ganhou %d/6 tempo %.0f s tombos por pessoa %.1f"):format(c[1],c[2],c[3],ganhou,tot/6,tb/6)) end
-- regras
local v=luta(2,1,50) t("dupla boa vence",v) local a,b=gente[1],gente[2] t("os dois ganham moeda",perf[a].coins>=300 and perf[b].coins>=300,perf[a].coins) t("fichas",perf[a].fichas==3) t("trofeu",perf[a].owned.ac_caixa==true) t("conta vitoria",perf[a].stats.chefes==1)
t("luta acabou",not Ch.lutando()) local e=Ch._estado() t("voltou para casa",e.f=="dorme" and (B.onde(e,hora+9)-B.CASA).Magnitude<.1)
t("de dia não apanha",Ch.soco(a,a.root,1,false)==nil)
gente={} local v2,s2=nil,nil do local p=pessoa(1,0,1) p.root.CFrame=CFrame.new(900,0,900) gente={} v2,s2=luta(0,0,1) end t("ninguém veio: ele vai embora sozinho",v2==false and s2<B.LUTA+20,s2)
-- parado olhando não ganha
gente={} mundo=function() end local p=pessoa(1,0,1) gente={p} local vv=Ch._briga(30) t("quem só olha não vence nem recebe",vv==false and perf[p].coins==0) t("quem só olha apanha",p.tombos>0)
-- copos: a conta termina com cada caixa num lugar só, e a pista do meio é a certa
for k=1,200 do local tr=Ch._trocas(8) local e={f="embaralha",t0=0,t1=4,n=1,a={0,0,0},b={0,0,0},tr=tr,passo=.5} local x={} for i=1,3 do x[i]=B.copo(e,i,99) end
 local e2=table.clone(e) e2.f="escolhe" e2.t0=4 for i=1,3 do t("copo não pula de lugar",(B.copo(e2,i,4)-x[i]).Magnitude<.01) end
 t("três lugares diferentes",(x[1]-x[2]).Magnitude>9 and (x[2]-x[3]).Magnitude>9 and (x[1]-x[3]).Magnitude>9)
 for i=2,#tr do t("troca não repete",tr[i][1]~=tr[i-1][1] or tr[i][2]~=tr[i-1][2]) end
 for s=0,4,.05 do for i=1,3 do local q=(B.copo(e,i,s+.05)-B.copo(e,i,s)).Magnitude if q>6.2 then t("copo dá salto",false,q) end end end end
local antes=nil for s=0,2,.02 do local e={f="anda",t0=0,t1=1.7,n=1,a={-100,220,3.0},b={-90,210,-3.0}} local q,g=B.onde(e,s) if antes then t("anda sem salto",(q-antes[1]).Magnitude<.5 and math.abs((g-antes[2]+math.pi)%(2*math.pi)-math.pi)<.1) end antes={q,g} end
print("TOTAL",ok+bad,"falhas",bad)

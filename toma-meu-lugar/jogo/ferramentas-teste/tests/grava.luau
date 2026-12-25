-- G12: gravar, sair, voltar, versão velha com perfil novo, conta quebrada, rede ruim e sala cheia
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService") local Http=game:GetService("HttpService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 print("FALHOU",n,x) end end
local N=require(RS.Shared.Net) N.init() local Sv=SSS.Server
local notes={} N.event=function(n) return {OnServerEvent={Connect=function() end},FireClient=function(_,_,k) if n=="Notify" then table.insert(notes,k) end end,FireAllClients=function() end} end
for _,name in {"PlayerData","Economy","Monetization","World","Nests","Mochila"} do local m=require(Sv.Systems[name]) if m.init then local g,e=pcall(m.init) if not g then t("init "..name,false,e) end end end
local PD=require(Sv.Systems.PlayerData) local Ne=require(Sv.Systems.Nests) local F=require(RS.Shared.Formula) local M=require(Sv.Systems.Mochila) local I=Ne._internal local T=PD._teste
-- cofre igual ao do Roblox: guarda texto, recusa número quebrado, roda a função duas vezes de vez em quando
local caixa={} local recusas,cai,duas=0,0,false local cofre={}
function cofre.UpdateAsync(_,k,f) if cai>0 then cai-=1 error("rede caiu") end
 local function le() return caixa[k] and Http:JSONDecode(caixa[k]) or nil end if duas then f(le()) end local novo=f(le()) if novo==nil then return le() end
 local function ruim(v) if type(v)=="number" then return v~=v or v==1/0 or v==-1/0 end if type(v)=="table" then for _,x in v do if ruim(x) then return true end end end return false end
 if ruim(novo) then recusas+=1 error("valor recusado") end caixa[k]=Http:JSONEncode(novo) return Http:JSONDecode(caixa[k]) end
T.cofre(cofre)
local function gente(uid) local ch=Instance.new("Model") local r=Instance.new("Part") r.Name="HumanoidRootPart" r.Anchored=true r.Size=Vector3.new(1.3,1.3,.7) r.Parent=ch ch.PrimaryPart=r Instance.new("Humanoid").Parent=ch ch.Parent=workspace
 local at={} local p={Character=ch,UserId=uid,DisplayName="Ana_Lua"..uid,Name="Ana_Lua"..uid,Parent=game} function p.SetAttribute(_,k,v) at[k]=v end function p.GetAttribute(_,k) return at[k] end function p.Kick(_,m) p.fora=m p.Parent=nil end function p.FindFirstChild() return nil end return p end
local mc=PD.markChanged PD.markChanged=function() end PD.setNestIndex=function() end
local function entra(p) local g,pf=T.carrega(p) t("carregou",g and pf~=nil) T.perfis[p]=pf I.assign(p,pf) Ne.sync(p) return pf end
local function sai(p) T.despede(p) T.perfis[p]=nil end
local function disco(p) return Http:JSONDecode(caixa["u_"..p.UserId]) end
local function conta(pf) local n=#pf.bag+#pf.depois for _ in pf.nest do n+=1 end return n end
-- ida e volta
local A=gente(11) local pa=entra(A) pa.coins=777 Ne.stow(A,{kind="treco",id="saci",left=0},true) Ne.stow(A,{kind="egg",id="raro",left=50},true) sai(A)
t("moeda gravada",disco(A).coins==777) t("trava solta",disco(A).lock==nil) pa=entra(A) t("bichos voltam",conta(pa)==2 and pa.coins==777,conta(pa))
-- número quebrado: só ele volta atrás
pa.coins=0/0 pa.force=1/0 pa.fichas=9 pa.stats={ovos=-1/0,socos=5} sai(A) local d=disco(A) t("gravou mesmo com conta quebrada",recusas==0 and d.fichas==9,recusas) t("moeda volta pro último valor bom",d.coins==777,d.coins) t("força volta",d.force==1,d.force) t("sem valor antigo vira zero",d.stats.ovos==0 and d.stats.socos==5)
-- tipo errado no cofre vira padrão, o resto fica
d.nest="oi" d.fichas="x" d.lock=nil caixa.u_11=Http:JSONEncode(d) pa=entra(A) t("tipo errado consertado",type(pa.fichas)=="number" and pa.coins==777)
-- versão velha lendo perfil de versão nova: campo e bicho desconhecidos não se perdem
sai(A) d=disco(A) d.campoNovo={x=1} d.nest={["1"]={kind="treco",id="bicho_do_futuro",left=0},["2"]={kind="treco",id="saci",left=0}} d.bag={{kind="egg",id="ovo_do_futuro",left=9},{kind="treco",id="boto",left=0}} caixa.u_11=Http:JSONEncode(d)
pa=entra(A) t("desconhecidos separados",#pa.depois==2,#pa.depois) t("conhecidos ficam",#pa.bag==1 and pa.nest["2"]~=nil) t("arrumar não quebra",pcall(M.tidy,A)) sai(A) d=disco(A) t("nada some",conta(d)==4,conta(d)) t("campo novo fica",d.campoNovo and d.campoNovo.x==1)
d.depois[1].id="saci" d.depois[2]={kind="egg",id="raro",left=9} caixa.u_11=Http:JSONEncode(d) pa=entra(A) t("quando conhece, volta",#pa.depois==0 and conta(pa)==4,#pa.depois)
-- sair com sacola cheia e mochila cheia
local cabe=F.bagSize({}) while #pa.bag<cabe do table.insert(pa.bag,{kind="treco",id="boto",left=0}) end local antes=conta(pa) I.sacks[A]={{kind="egg",id="raro",left=5},{kind="egg",id="epico",left=5}} sai(A) d=disco(A) t("ovo da sacola não some",conta(d)==antes+2 and #d.bag==cabe,conta(d).." de "..antes+2)
pa=entra(A) t("segue guardado",#pa.depois==2) table.clear(pa.bag) sai(A) pa=entra(A) t("volta quando abre lugar",#pa.bag==2 and #pa.depois==0)
-- sair duas vezes (servidor desligando e a pessoa caindo juntos)
T.despede(A) local c1=caixa.u_11 T.despede(A) t("sair duas vezes não duplica",conta(disco(A))==conta(Http:JSONDecode(c1))) T.perfis[A]=nil
-- rede caindo e função rodada duas vezes
duas=true pa=entra(A) pa.coins=900 local n0=conta(pa) cai=1 sai(A) t("gravou depois da queda",disco(A).coins==900 and conta(disco(A))==n0,disco(A).coins) duas=false
-- outro servidor é dono: não sobrescreve
pa=entra(A) d=disco(A) d.coins=5000 d.lock={job="outro",at=os.time()} caixa.u_11=Http:JSONEncode(d) pa.coins=1 PD.save(A,false) t("não grava por cima de outro servidor",disco(A).coins==5000) t("avisa e tira",A.fora~=nil) I.unassign(A)
-- sala cheia: 8 com ninho, o 9º espera e entra quando vaga
local g={} for i=1,9 do g[i]=gente(100+i) entra(g[i]) end local usados={} for i=1,8 do local n=Ne.nestOf(g[i]) t("ninho próprio "..i,n>0 and not usados[n],n) usados[n]=true end t("nono espera",Ne.nestOf(g[9])==0)
for i=1,8 do for k=1,3 do Ne.stow(g[i],{kind="treco",id=({"saci","boto","sapo"})[k],left=0},true) end end for i=1,8 do t("bichos de cada um "..i,conta(T.perfis[g[i]])==3,conta(T.perfis[g[i]])) end
local t0=os.clock() for k=1,100 do I.tick(1) end print("100 segundos de ninhos cheios em ms",math.floor((os.clock()-t0)*1000))
local vago=Ne.nestOf(g[3]) sai(g[3]) t("saiu do ninho",Ne.nestOf(g[3])==0) I.chama(g[3],g) t("nono entra no vago",Ne.nestOf(g[9])==vago,Ne.nestOf(g[9])) t("levou só o seu",conta(T.perfis[g[9]])==0) t("o que saiu está salvo",conta(disco(g[3]))==3)
print("TOTAL",ok+bad,"falhas",bad)

-- X14: os sete marcos com gente de mentira e relógio de mentira
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 if bad<40 then print("FALHOU",n,x) end end end
local N=require(RS.Shared.Net) N.init() require(SSS.Server.Systems.World).init()
local ev={} N.event=function(n) return {OnServerEvent={Connect=function() end},FireClient=function(_,p,k,d) table.insert(ev,{k=k,d=d,p=p}) end,FireAllClients=function(_,k,d) table.insert(ev,{k=k,d=d}) end} end
local function viu(k) for i=#ev,1,-1 do if ev[i].k=="marco" and ev[i].d.k==k then return ev[i].d end end return nil end
local Sv=SSS.Server.Systems local PD=require(Sv.PlayerData) local Ec=require(Sv.Economy) local Vi=require(Sv.Viagem) local Ne=require(Sv.Nests) local Mo=require(Sv.Moradores) local Ma=require(RS.Shared.Marcos) local M=require(Sv.Marcos) local Cb=require(RS.Shared.Config) local Co=require(RS.Shared.Continente)
local perf={} PD.get=function(p) return perf[p] end PD.markChanged=function() end PD.passes=function() return {} end
local tombo=0 local vel=nil Vi.knock=function(p,_,v) tombo+=1 vel=v end local mao=false Ne.isCarrying=function() return mao end
local hora,rel,dia=100000,500,1.8e9 M._agora=function() return hora end M._rel=function() return rel end M._data=function() return dia end
local gente={} M._gente=function() return gente end
local function pessoa(i) local ch=Instance.new("Model") local r=Instance.new("Part") r.Size=Vector3.new(1.4,1.4,.7) r.Anchored=true r.Name="HumanoidRootPart" r.Parent=ch local h=Instance.new("Humanoid") h.Parent=ch ch.PrimaryPart=r ch.Parent=workspace
 local a={} local g={UserId=i,DisplayName="P"..i,Name="P"..i,Parent=game,Character=ch,root=r} perf[g]={coins=0,force=1,pique=0,rebirths=0,fichas=0,stats={},owned={},marcos={}} function g.GetAttribute(_,k) return a[k] end function g.SetAttribute(_,k,v) a[k]=v end table.insert(gente,g) return g end
require(SSS.Server.Lib.Util).allow=function() return true end
local function poe(g,id,x,y,z) g.root.CFrame=Ma.frame(Ma.get(id))*CFrame.new(x,y,z) end
local g=pessoa(1) local p=perf[g]
-- endereço e chão de verdade
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}
for _,m in Ma.List do local f=Ma.frame(m) t("região "..m.id,Co.at(f.Position)==m.regiao,Co.at(f.Position)) for a=0,11 do for _,k in {0,.4,.8} do local q=f.Position+Vector3.new(math.cos(a*math.pi/6),0,math.sin(a*math.pi/6))*m.raio*k local h=workspace:Raycast(q+Vector3.new(0,30,0),Vector3.new(0,-60,0),rp) t("terreiro plano "..m.id,h and math.abs(h.Position.Y-m.y)<.8,h and h.Position.Y-m.y) end end
 local mod=workspace.Ilhas.Marcos:FindFirstChild(m.id) t("montou "..m.id,mod~=nil and #mod:GetChildren()>3)
 -- nada plantado dentro
 local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Exclude op.FilterDescendantsInstances={workspace.Terrain,mod} for _,x in workspace:GetPartBoundsInRadius(f.Position+Vector3.new(0,4,0),m.raio-4,op) do local d=((x.Position-f.Position)*Vector3.new(1,0,1)).Magnitude if x.CanCollide and x.Parent and d<m.raio-2 then t("limpo "..m.id.." "..x.Name,false,x:GetFullName().." d="..math.round(d)) end end
 for _,x in mod:GetDescendants() do if x:IsA("ProximityPrompt") then t("botão tem dono",Ma.get(x:GetAttribute("Marco"))~=nil) end end end
for _,n in {"orelhao/Fone","orelhao/Gancho","pinguim/Pinguim","chaleira/Tampa","disco/Disco","sebo/Sino","jacare/mcjacare","osso/Costela1","osso/Costela5"} do local a,b=n:match("(.+)/(.+)") t("peça "..n,workspace.Ilhas.Marcos[a]:FindFirstChild(b)~=nil) end
-- longe um do outro
for i,a in Ma.List do for j,b in Ma.List do if i<j then t("marcos separados",(Vector2.new(a.x,a.z)-Vector2.new(b.x,b.z)).Magnitude>250) end end end
-- descobrir: uma vez só
poe(g,"orelhao",0,3,-30) M._descobre() t("achou",viu("achou") and viu("achou").m=="orelhao") local c0=p.coins t("achar paga pouco",c0>0) table.clear(ev) M._descobre() t("achar só uma vez",viu("achou")==nil and p.coins==c0)
-- pagamento: ficha por dia, moedas por descanso
local m1,f1=M.paga(g,"orelhao","x") t("primeira vez dá ficha",f1==1 and m1>0,f1) local m2=M.paga(g,"orelhao","x") t("descansa",m2==0) dia+=Ma.DESCANSO+1 local m3,f3=M.paga(g,"orelhao","x") t("volta a dar moeda sem ficha",m3>0 and f3==0,f3) dia+=86400 local _,f4=M.paga(g,"orelhao","x") t("outro dia, outra ficha",f4==1) t("marco inventado não paga",M.paga(g,"nada","x")==0)
-- orelhão
Mo.melhorOvo=function() return Vector3.new(50,3,60),"Ovo Teste" end poe(g,"orelhao",0,3,-3) table.clear(ev) M.botao(g,"orelhao") t("alô",viu("alo") and viu("alo").ovo=="Ovo Teste") rel+=5 table.clear(ev) M.botao(g,"orelhao") t("ocupado",viu("ocupado")~=nil and viu("alo")==nil) rel+=200
for _,x in {nil,5,{},"nada","chaleira",0/0} do local n=#ev M.botao(g,x) t("pedido torto ignorado",#ev==n) end
poe(g,"orelhao",0,3,-90) table.clear(ev) M.botao(g,"orelhao") t("de longe não atende",#ev==0)
mao=true poe(g,"orelhao",0,3,-3) table.clear(ev) M.botao(g,"orelhao") t("de mão cheia não",viu("alo")==nil) mao=false
-- pinguim: a conta das fases
local Q=Ma.PINGUIM local tot={} for n=0,40 do local s=0 local ult=nil for x=0,Q.BLOCO-.01,.05 do local f,u,d,v=Ma.pinguim(n*Q.BLOCO+x) tot[f]=(tot[f] or 0)+.05 t("fase cabe",u>=0 and u<=d) if f=="canta" then t("canto entre 0,9 e 4,5 s",d>.9 and d<4.5,d) end local k=Ma.cara(n*Q.BLOCO+x) if ult then t("cara sem salto",math.abs(k-ult)<.25,k-ult) end ult=k end end print("PINGUIM canta",math.round(tot.canta),"olha",math.round(tot.olha))
local function corre(passo,para) tombo=0 table.clear(ev) M._zera(g) poe(g,"pinguim",0,3,Q.PARTIDA-6) local z=Q.PARTIDA-6 local t0=hora for i=1,3000 do hora+=.1 rel+=.1 local f=Ma.pinguim(hora) if not (para and (f~="canta" or z>Q.CHEGADA+2)) then z+=passo end poe(g,"pinguim",0,3,z) M._pinguim() if viu("ganhou") then return true,hora-t0 end if tombo>0 then return false,hora-t0 end end return nil end
local g1,s1=corre(1.6,true) t("quem para ganha",g1==true,s1) print("PINGUIM honesto levou",s1 and math.round(s1)) local perde,ganha=0,0 for i=1,30 do hora+=7.3 local r=corre(1.6,false) if r==false then perde+=1 elseif r then ganha+=1 end end print("PINGUIM correndo direto: pego",perde,"passou",ganha) t("correr direto nunca ganha",ganha==0 and perde>=20,perde)
t("empurrão manda de volta",vel and vel.Y>20)
-- entrar pelo lado perto da chegada não vale
M._zera(g) table.clear(ev) while Ma.pinguim(hora)~="canta" do hora+=.1 end poe(g,"pinguim",20,3,5) M._pinguim() poe(g,"pinguim",5,3,5) M._pinguim() poe(g,"pinguim",5,3,Q.CHEGADA+2) M._pinguim() t("atalho pelo lado não ganha",viu("ganhou")==nil)
-- galinhossauro: toca a sequência certa até o fim
local function soca(n) local c=Ma.COSTELAS[n] local x=1.36*3*c[3] poe(g,"osso",x+4,3.2,c[2]*3) g.root.CFrame=CFrame.lookAt(g.root.Position,(Ma.frame(Ma.get("osso"))*CFrame.new(x,3.2,c[2]*3)).Position) return M.soco(g,g.root) end
rel+=10 poe(g,"osso",0,3,-34) M.botao(g,"osso") t("começou",M._musica()~=nil) for r=1,4 do local mu=M._musica() if not mu then t("ainda na música",false,r) break end local seq=table.clone(mu.seq) t("cresce",#seq==r+2,#seq) hora=mu.abre+.1 for _,n in seq do local at=soca(n) t("soco acerta costela",at~=nil) t("nota certa",viu("toca").n==n,viu("toca").n) end end t("ganhou a música",viu("ganhou") and viu("ganhou").m=="osso") t("acabou",M._musica()==nil)
rel+=10 poe(g,"osso",0,3,-34) M.botao(g,"osso") local mu=M._musica() hora=mu.abre+.1 table.clear(ev) soca(mu.seq[1]%5+1) t("errou acaba",viu("errou")~=nil and M._musica()==nil)
rel+=10 poe(g,"osso",0,3,-34) M.botao(g,"osso") mu=M._musica() hora=mu.abre-.5 soca(mu.seq[1]%5+1) t("bater durante a demonstração não estraga",M._musica()~=nil) hora=mu.fim+1 M._osso() t("demorou acaba",M._musica()==nil)
rel+=10 poe(g,"osso",0,3,-34) M.botao(g,"osso") local g2=pessoa(2) rel+=10 g2.root.CFrame=g.root.CFrame M.botao(g2,"osso") t("um de cada vez",M._musica().player==g) poe(g,"osso",0,3,-60) M._osso() t("foi embora acaba",M._musica()==nil) t("longe não toca",M.soco(g,g.root)==nil)
for r=1,300 do local s={} end
-- chaleira
local Z=Ma.CHALEIRA hora=Z.VOLTA*7000+1 t("ferve",Ma.chaleira(hora)=="ferve") hora=Z.VOLTA*7000+Z.APITA+.1 t("apita",Ma.chaleira(hora)=="apita") M._zera(g) p.marcos.chaleira=nil poe(g,"chaleira",0,Z.TOPO+1.5,0) poe(g2,"chaleira",12,3,0) perf[g2].marcos={} M._chaleira() t("antes da hora não paga",p.marcos.chaleira==nil) hora=Z.VOLTA*7000+Z.SOLTA+.1 M._chaleira() t("na tampa paga",(p.marcos.chaleira or 0)>1) t("embaixo não paga",perf[g2].marcos.chaleira==nil) t("na tampa conta",Ma.naTampa(Vector3.new(1,Z.TOPO+1.4,1)) and not Ma.naTampa(Vector3.new(0,2,0)) and not Ma.naTampa(Vector3.new(6,Z.TOPO+1,0)))
-- disco: fica na luz, sobe e cai perto do ovo, em chão firme
local espera=Ma.DISCO.SOBE local alvo=nil for _,s in Vi.spots("quintal") do alvo=s end alvo=alvo or Vi.spots("feira")[1] Mo.melhorOvo=function() return alvo,"Ovo Teste" end
M._zera(g) table.clear(ev) poe(g,"disco",2,3,1) M._disco() t("luz avisa",viu("luz")~=nil) rel+=.5 M._disco() t("cedo demais",viu("sobe")==nil) rel+=1 M._disco() t("sobe",viu("sobe")~=nil) task.wait(espera+.3) t("desce",viu("desce")~=nil) local d=((g.root.Position-alvo)*Vector3.new(1,0,1)).Magnitude t("cai perto do ovo",d<14,d) local h=workspace:Raycast(g.root.Position,Vector3.new(0,-60,0)) t("chão embaixo",h~=nil)
table.clear(ev) poe(g,"disco",2,3,1) M._disco() rel+=2 M._disco() t("descansa 90 s",viu("sobe")==nil) M._zera(g) mao=true M._disco() rel+=2 M._disco() t("com ovo não sobe",viu("sobe")==nil) mao=false M._zera(g) poe(g,"disco",2,3,1) M._disco() poe(g,"disco",30,3,1) M._disco() rel+=2 M._disco() t("saiu da luz",viu("sobe")==nil)
local firme,tudo=0,0 for _,r in Co.List do for i,s in Vi.spots(r.id) do if i%4==0 then tudo+=1 local q=M._pouso(s) if q and not Co.water(q.X,q.Z,q.Y) and (q-s).Magnitude<16 then firme+=1 end end end end print("POUSOS firmes",firme,"de",tudo) t("quase todo ovo tem pouso",firme>=tudo*.97,firme.."/"..tudo)
-- jacaré
M._zera(g) table.clear(ev) rel+=10 poe(g,"jacare",0,3,-20) M.botao(g,"jacare") t("engoliu",viu("engole")~=nil) table.clear(ev) M.botao(g,"jacare") t("um gole por vez",viu("engole")==nil) local ant=nil for s=0,3,.033 do local q=Ma.engolido(Vector3.new(0,3,-20),s) t("caminho sem salto",not ant or (q-ant).Magnitude<4,ant and (q-ant).Magnitude) ant=q end
-- pau de sebo: puxar no ritmo sobe; devagar não sobe; rajada de robô não passa do limite
local function sobe(ritmo,seg) M._zera(g) table.clear(ev) rel+=10 poe(g,"sebo",0,3,-2) M.botao(g,"sebo") t("agarrou",viu("agarra")~=nil) local t0=rel local alto=0 while rel-t0<seg do rel+=1/ritmo M.puxa(g) alto=math.max(alto,M._altura(g) or 0) if viu("sino") then return true,rel-t0 end end return false,alto end
for _,r in {3,4,5,6,7,8} do local a,b=sobe(r,40) print("SEBO",r,"batidas por segundo:",a and "sino em" or "parou em",math.round(b*10)/10) if r>=6 then t("ritmo bom chega",a) elseif r<=3 then t("devagar não chega",not a) end end
M._zera(g) M.puxa(g) t("puxar sem agarrar não faz nada",M._altura(g)==nil) sobe(6,1) rel+=9 M._sebo() t("parou, escorregou e soltou",M._altura(g)==nil)
-- textos
local Bl=nil for _,s in Ma.LIGACOES do local x=s:gsub("{ovo}","um Ovo de Mandacaru"):gsub("{onde}","no Milharal") t("ligação cabe",utf8.len(x)<=150,utf8.len(x)) t("ligação tem ovo e lugar",s:find("{ovo}") and s:find("{onde}")) end
print("TOTAL",ok+bad,"falhas",bad)

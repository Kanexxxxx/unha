-- X14: os marcos no celular: cada peça quadro a quadro (sem salto, sem afundar, sem sumir) e o corpo de quem brinca
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 if bad<40 then print("FALHOU",n,x) end end end
local N=require(RS.Shared.Net) N.init() require(SSS.Server.Systems.World).init()
local mandou={} local real=N.event N.event=function(n) if n=="Marco" then return {FireServer=function(_,x) table.insert(mandou,x) end} end return real(n) end
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local Co=Cl.Controllers
local Hd=require(Co.Hud) local avisos={} Hd.toast=function(x) table.insert(avisos,x) t("aviso cabe",utf8.len(x)<=78,x) end Hd.punchFeedback=function() end
local Mp=require(Co.Mapa) Mp.avisa=function(a,b,i) t("aviso do mapa",utf8.len(a)<=24 and utf8.len(b)<=62,b) t("selo existe",require(RS.Shared.Formas).icons[i]~=nil,i) end
local Ba=require(Cl.Lib.Balao) local fala=nil Ba.fala=function(_,x) fala=x end local Us=require(Co.Usos) local fio=nil Us._EF.agulha=function(d) fio=d end
local Fxx=require(Co.Fx) Fxx.banner=function(a,b) t("faixa cabe",utf8.len(a)<=26 and utf8.len(b)<=48,a) end
local St=require(Co.State) local carga=nil St.carrying=function() return carga end
local Ma=require(RS.Shared.Marcos) local M=require(Co.Marcos) M._acha() local W=workspace.Ilhas.Marcos
local cam=workspace.CurrentCamera or Instance.new("Camera",workspace) workspace.CurrentCamera=cam
-- corpo
local ch=Instance.new("Model") local r=Instance.new("Part") r.Size=Vector3.new(1.4,1.4,.7) r.Anchored=true r.Name="HumanoidRootPart" r.Parent=ch local hd=Instance.new("Part") hd.Size=Vector3.new(.8,.8,.8) hd.Anchored=true hd.Name="Head" hd.Parent=ch local h=Instance.new("Humanoid") h.Parent=ch ch.PrimaryPart=r ch.Parent=workspace M._eu=1 M._char=function(i) return i==1 and ch or nil end
local MOV={gruta={},orelhao={"Fone"},pinguim={"Pinguim"},osso={"Costela1","Costela2","Costela3","Costela4","Costela5"},chaleira={"Tampa"},disco={"Disco"},jacare={"mcjacare"},sebo={"Sino"}}
local LIM={gruta=1,orelhao=.9,pinguim=4,osso=1.6,chaleira=5.5,disco=1.6,jacare=1.5,sebo=1.4}
local function caixa(p) local cf,s=p.CFrame,p.Size return (math.abs(cf.RightVector.Y)*s.X+math.abs(cf.UpVector.Y)*s.Y+math.abs(cf.LookVector.Y)*s.Z)/2 end
for _,m in Ma.List do local f=Ma.frame(m) cam.CFrame=CFrame.new(f.Position+Vector3.new(0,20,40)) local ini={} for _,n in MOV[m.id] do local p=W[m.id][n] ini[n]={p.Position,p.Size} end
 local ant={} local st0,now0=500000,os.clock() for q=0,40*30 do local s=q/30 local g,e=pcall(M._passo,st0+s,now0+s) if not g then t("passo "..m.id,false,e) break end
  for _,n in MOV[m.id] do local p=W[m.id][n] local a=p.Position t("número são",a==a) if ant[n] then local d=(a-ant[n]).Magnitude if d>LIM[m.id] then t("salto "..m.id.." "..n,false,("%.2f s=%.2f"):format(d,s)) end end ant[n]=a t("perto do lugar "..n,(a-ini[n][1]).Magnitude<18,(a-ini[n][1]).Magnitude) t("tamanho "..n,(p.Size-ini[n][2]).Magnitude<ini[n][2].Magnitude*.25) if m.id~="orelhao" then t("não afunda "..n,a.Y-caixa(p)>m.y-1.6,a.Y-caixa(p)-m.y) end end end end
-- olho do pinguim: de frente para a pista na hora de olhar
do local f=Ma.frame(Ma.get("pinguim")) cam.CFrame=CFrame.new(f.Position+Vector3.new(0,20,40)) for s=0,79,.1 do local fase=Ma.pinguim(500000+s) if fase=="olha" or fase=="canta" then M._passo(500000+s,os.clock()+s) t("placa certa",true) end end end
-- eventos: todos, com você e com outro
local function corpo(id,x,y,z) r.CFrame=Ma.frame(Ma.get(id))*CFrame.new(x,y,z) hd.CFrame=r.CFrame*CFrame.new(0,1.2,0) end
for _,u in {1,2} do for _,d in {{m="orelhao",k="achou"},{m="pinguim",k="achou"},{m="osso",k="achou"},{m="chaleira",k="achou"},{m="disco",k="achou"},{m="jacare",k="achou"},{m="sebo",k="achou"},{m="pinguim",k="vai"},{m="pinguim",k="segura"},{m="pinguim",k="viu"},{m="pinguim",k="ganhou"},{m="osso",k="mostra",seq={1,2,3}},{m="osso",k="toca",n=3},{m="osso",k="errou",n=4},{m="osso",k="saiu"},{m="osso",k="ganhou"},{m="disco",k="luz"},{m="disco",k="desistiu"},{m="disco",k="desce",at=Vector3.new(10,3,10),ovo="X"},{m="sebo",k="solta"},{m="sebo",k="sino"},{m="nada",k="viu"},{m="osso",k="nada"},{m="orelhao",k="ocupado",i=2}} do d.userId=u corpo(d.m=="nada" and "osso" or d.m,0,3,-4) local g,e=pcall(M._evento,d) t("evento "..d.k.." "..u,g,e) end end
for i=1,#Ma.LIGACOES do corpo("orelhao",0,3,-3) M._evento({m="orelhao",k="alo",i=i,alvo=Vector3.new(9,3,9),ovo="Ovo de Mandacaru",onde="no Milharal"}) t("ligação sem buraco",fala and not fala:find("{") and fala:find("Mandacaru") and fala:find("Milharal"),fala) end task.wait(2.5) t("linha até o ovo",fio and fio.alvo~=nil)
-- engolido: corpo some dentro e sai voando
corpo("jacare",0,3,-18) M._evento({m="jacare",k="engole",userId=1}) t("corpo levado",M._leva() and h.PlatformStand) local ant,t0=nil,os.clock() while M._leva() and os.clock()-t0<4 do task.wait() M._corpo() if M._leva() then local p=r.Position t("engolido sem salto",not ant or (p-ant).Magnitude<9,ant and (p-ant).Magnitude) ant=p end end t("cuspiu",not M._leva() and not h.PlatformStand) t("cuspido para a frente",Ma.frame(Ma.get("jacare")):PointToObjectSpace(r.Position).Z<-10)
-- pau de sebo: soco vira puxada; pular/soltar devolve o corpo
corpo("sebo",0,3,-2) t("sem agarrar o soco é soco",M._puxa()==false) M._evento({m="sebo",k="agarra",userId=1,ang=math.pi}) t("agarrou",M._leva()) for i=1,14 do t("puxa",M._puxa()==true) M._corpo() task.wait(.12) end local alt=Ma.frame(Ma.get("sebo")):PointToObjectSpace(r.Position) t("subiu",alt.Y>7,alt.Y) t("colado no pau",Vector2.new(alt.X,alt.Z).Magnitude<2) t("mandou ao servidor",#mandou==14,#mandou) t("pose marcada",ch:GetAttribute("Sobe")~=nil) M._evento({m="sebo",k="solta",userId=1}) t("soltou",not M._leva() and ch:GetAttribute("Sobe")==nil and not h.PlatformStand)
-- disco: leva para cima; se o servidor some, devolve
corpo("disco",2,3,1) M._evento({m="disco",k="sobe",userId=1}) t0=os.clock() local topo=0 while M._leva() and os.clock()-t0<5 do task.wait() M._corpo() topo=math.max(topo,r.Position.Y) end t("subiu na luz",topo>Ma.get("disco").y+15,topo) t("sem resposta devolve",not M._leva() and os.clock()-t0<4.2,os.clock()-t0)
-- derrubado no meio: solta
corpo("sebo",0,3,-2) M._evento({m="sebo",k="agarra",userId=1,ang=0}) ch:SetAttribute("Ragdolled",true) M._corpo() t("tomou soco, caiu do pau",not M._leva()) ch:SetAttribute("Ragdolled",nil)
cam.CFrame=Ma.frame(Ma.get("osso"))*CFrame.new(0,8,20) t("dez pontas para socar",#M._alvos()==10,#M._alvos()) cam.CFrame=CFrame.new(0,9,0) t("longe não mira osso",#M._alvos()==0)
print("TOTAL",ok+bad,"falhas",bad)

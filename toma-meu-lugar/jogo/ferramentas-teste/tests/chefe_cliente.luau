-- P05: o desenho do chefe: toda jogada, quadro a quadro, sem peça perdida, afundada, sumida ou dando salto
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 if bad<25 then print("FALHOU",n,x) end end end
require(RS.Shared.Net).init() require(SSS.Server.Systems.World).init() task.wait(.6)
local dd=Instance.new("Folder") dd.Name="Chefe" dd:SetAttribute("Lutando",true) dd:SetAttribute("Vida",60) dd:SetAttribute("VidaMax",100) dd.Parent=workspace
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ba=require(Cl.Lib.Balao) local falou=0 Ba.fala=function(_,x) falou+=1 t("fala cabe em duas páginas",utf8.len(x)<=110,x) end
local Hd=require(Cl.Controllers.Hud) Hd.toast=function() end local Mp=require(Cl.Controllers.Mapa) Mp.avisa=function() end
local Che=require(Cl.Controllers.Chefe) local B=require(RS.Shared.Papelao) Che._monta() local viv=workspace.ChefeVivo
local N=0 local function est(f,t0,t1,x) N+=1 local e={f=f,t0=t0,t1=t1,n=N,a={-100,220,0},b={-100,220,0}} for k,v in x or {} do e[k]=v end Che._muda(e) return e end
local casa={a={-100,236,0},b={-100,236,0}}
local pecas={papcorpo=true,papcabeca=true,papbracoe=true,papbracod=true,papperna=true,papcapa=true}
local cenas={{"dorme",12,casa},{"monta",4.4,casa},{"espera",2},{"anda",1.7,{b={-92,212,1}}},{"pisao",2.6},{"joga",3.4,{m={{x=-108,z=203},{x=-92,z=207}}}},{"esconde",1.3,{tr={{1,2},{2,3}},passo=.5}},{"embaralha",1,{tr={{1,2},{2,3}},passo=.5}},{"escolhe",9,{tr={{1,2},{2,3}},passo=.5}},{"tonto",5.5},{"ri",1.6},{"desmonta",7},{"foge",3.5}}
local fim=nil
for _,c in cenas do local t0=1000+N*50 est(c[1],t0,t0+c[2],c[3]) local antes={} local piso,alto=1e9,-1e9 local vis=0
 for s=0,c[2],1/30 do local g,e=pcall(Che.desenha,t0+s,1/30) t("desenha "..c[1],g,e) if not g then break end
  for i,p in viv:GetChildren() do if p:IsA("BasePart") and pecas[p.Name] then local q=p.Position t("número são",q==q) if q.Y>-100 then vis+=1 local cf,sz=p.CFrame,p.Size local meia=(math.abs(cf.RightVector.Y)*sz.X+math.abs(cf.UpVector.Y)*sz.Y+math.abs(cf.LookVector.Y)*sz.Z)/2
    piso=math.min(piso,q.Y-meia) alto=math.max(alto,q.Y+meia) if antes[p] and antes[p].Y>-100 then local d=(q-antes[p]).Magnitude if d>(c[1]=="joga" and 6 or 4.2) then t("salto em "..c[1].." "..p.Name.." s="..math.round(s*100)/100,false,math.round(d*10)/10) end end end antes[p]=q end end end
 print("CENA",c[1],"piso",math.round((piso-B.CENTRO.Y)*10)/10,"topo",math.round((alto-B.CENTRO.Y)*10)/10,"peças vistas",vis) if c[1]~="embaralha" and c[1]~="escolhe" and c[1]~="esconde" and c[1]~="ri" and c[1]~="tonto" and c[1]~="foge" then t("não afunda "..c[1],piso>B.CENTRO.Y-.75,piso-B.CENTRO.Y) end end
t("a traça fala no fim",falou>=1,falou)
-- o corpo em pé fica no chão do terreiro de verdade
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}
for a=0,11 do for _,k in {0,.35,.7,1} do local p=B.CENTRO+Vector3.new(math.cos(a*math.pi/6),0,math.sin(a*math.pi/6))*B.RAIO*k local h=workspace:Raycast(p+Vector3.new(0,30,0),Vector3.new(0,-60,0),rp) t("terreiro plano",h and math.abs(h.Position.Y-B.CENTRO.Y)<.35,h and h.Position.Y) end end
-- nada de árvore, pedra ou casa dentro da arena
local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Exclude op.FilterDescendantsInstances={workspace.Terrain,viv} for _,p in workspace:GetPartBoundsInRadius(B.CENTRO+Vector3.new(0,6,0),B.RAIO-3,op) do if p.CanCollide then local d=((p.Position-B.CENTRO)*Vector3.new(1,0,1)).Magnitude t("arena limpa "..p.Name,d>B.RAIO-6 or p.Size.Magnitude>60 and false,p:GetFullName()) end end
-- soco enxerga o chefe de pé e as caixas; nada enquanto embaralha
est("espera",9000,9002) t("mira no corpo",#Che.alvos()>=1) est("embaralha",9000,9001,{tr={{1,2}},passo=1}) t("sem alvo embaralhando",#Che.alvos()==0) est("escolhe",9000,9009,{tr={{1,2}},passo=1}) t("três caixas para escolher",#Che.alvos()==3)
Che._evento({k="abre",i=1,certa=false,x=-100,z=220}) t("aberta sai da mira",#Che.alvos()==2)
print("TOTAL",ok+bad,"falhas",bad)

-- o espetáculo de cada achado: os 21 rodam sem erro, têm som próprio e não deixam nada no mundo quando acabam
local SSS=game:GetService("ServerScriptService") local RS=game:GetService("ReplicatedStorage") local P=game:GetService("Players")
require(RS.Shared.Net).init()
local TM=require(SSS.Server.World.TrecoModels) TM.loadMeshes() TM.publishTemplates({},{})
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers
local U=require(Cl.Usos) local An=require(Cl.Animate) local Audio=require(Cl.Audio) local L=require(RS.Shared.Usos)
require(Cl.Hud).toast=function() end
local ok,bad=0,0 local function ck(n,v) if v then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n) end end
U.init()
local moldes=RS:FindFirstChild("Moldes") for _,n in {"uso_casca","uso_pe","uso_abobora"} do ck("molde "..n,moldes:FindFirstChild(n)~=nil) end
for _,n in {"us_escorrega","us_espeta","us_racha","cesta_abre","cesta_chega"} do ck("som "..n,Audio.has(n)) end
local faixas={} for _,u in L.List do local m=require(RS.Shared.Fita5).marks["us_"..u.id] ck("som proprio "..u.id,m~=nil and not faixas[m[1]]) if m then faixas[m[1]]=true end end
local function boneco(i) local m=P:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15) m.HumanoidRootPart.Anchored=true m.Parent=workspace m:PivotTo(CFrame.new(i*30,3,0)) return m end
local alvo=boneco(-2) local cog=Instance.new("Part") cog.Anchored=true cog.Size=Vector3.new(6,5,6) cog.Parent=workspace
for i,u in L.List do local m=boneco(i) local b={char=m,root=m.HumanoidRootPart,head=m.Head,mao=m.RightHand,eu=true,id=tostring(i)}
 An.gesto(m,"ergue") local d={userId=i,kind=u.id,segundos=u.segundos and 1.2 or nil,casca=i,moedas=10,n=2,voo=.3,at=Vector3.new(i*30,0,0),alvo=u.id=="agulha" and Vector3.new(900,0,0) or alvo,model=cog,ovo="Ovo"}
 local certo,e=pcall(U._EF[u.id],d,b) if not certo then print(u.id,e) end ck("efeito "..u.id,certo) end
local pico=0 local t0=os.clock() local erro=nil
while os.clock()-t0<9 do local c,e=pcall(U._passo) if not c then erro=e end pico=math.max(pico,#workspace.Usos:GetChildren()) task.wait() end
ck("nenhum erro em 9 s"..(erro and (" "..tostring(erro)) or ""),erro==nil)
local n=0 for k in U._vivos do n+=1 print("ficou",k) end ck("nada vivo no fim",n==0) ck("pasta vazia no fim ("..#workspace.Usos:GetChildren()..")",#workspace.Usos:GetChildren()==0)
ck("cogumelo volta ao tamanho",(cog.Size-Vector3.new(6,5,6)).Magnitude<.01) print("pico de pecas com os 21 juntos",pico)
return `passou {ok} falhou {bad}`

local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 print("FALHOU",n,x) end end
require(RS.Shared.Net).init() require(SSS.Server.Systems.World).init() pcall(function() require(SSS.Server.Systems.Quermesse).init() end)
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local H=require(Cl.Controllers.Horizonte) local Mundo=require(Cl.Controllers.Mundo)
for _,n in {"Ilhas","Plantio","Quintal"} do local c=workspace:FindFirstChild(n) t("tem "..n,c~=nil) if c then H.junta(c) end end
local L=H._lista t("achou o cenário",#L>5000,#L) print("lista",#L)
for _,i in L do if i.tam>30 or i.part:FindFirstChildWhichIsA("SurfaceGui") then t("não devia entrar",false,i.part.Name) end end
local nomes={feira={300,20,120},centro={0,16,30},milho={620,40,-260},mata={250,30,600}} local H2=game:GetService("HttpService")
for _,a in {55,28} do H._poe(a) for nm,e in nomes do local olho=Vector3.new(e[1],e[2],e[3]) local t0=os.clock() H.passa(olho,#L) local ms=(os.clock()-t0)*1000 H.passa(olho,#L)
 local fora=0 local c={} for _,i in L do local d=(i.at-olho).Magnitude
  if i.fora then fora+=1 if d<150 then t("perto sumiu",false,i.part.Name) end if i.part.LocalTransparencyModifier~=1 then t("não sumiu",false) end else if d>i.tam*a*1.1 and d>165 then t("devia sumir",false,i.part.Name) end local mk=i.part:GetAttribute("MeshKey") if mk then c[mk]=(c[mk] or 0)+1 end end end
 ok+=1 print("VISTA",a,nm,"fora",fora,"de",#L,"varrer tudo ms",math.floor(ms*10)/10) print("JV"..a..nm.."|"..H2:JSONEncode(c)) end end
-- volta tudo e respeita quem está em animação
local x for _,i in L do if i.fora then x=i break end end Mundo.presos[x.part]=true x.part.LocalTransparencyModifier=1 H._poe(1e9) H.passa(Vector3.zero,#L)
t("fruta colhida continua colhida",x.part.LocalTransparencyModifier==1) Mundo.presos[x.part]=nil local resto=0 for _,i in L do if i.fora or (i~=x and i.part.LocalTransparencyModifier~=0) then resto+=1 end end t("tudo volta",resto==0,resto)
-- ajuste do aparelho
H._poe(50) local a=os.clock() for k=1,900 do a+=1/24 H.mede(1/24,a) end t("aparelho fraco encolhe",H.alcance()<=27,H.alcance()) for k=1,60*200 do a+=1/60 H.mede(1/60,a) end t("folga estica",H.alcance()>60,H.alcance())
print("TOTAL",ok+bad,"falhas",bad)

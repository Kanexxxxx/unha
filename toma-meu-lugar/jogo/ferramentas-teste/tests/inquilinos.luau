local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService") local WS=game:GetService("Workspace")
require(RS.Shared.Net).init() require(SSS.Server.Systems.World).init() local X=require(RS.Shared.Mexe)
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 print("FALHOU",n,x) end end
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={WS.Terrain}
local q={} local L={} for _,d in WS.Plantio:GetDescendants() do if d:GetAttribute("Pende")=="inquilino" then q[d.Name]=(q[d.Name] or 0)+1 table.insert(L,d) end end
for k,c in X.Coisas do if c.ato=="pendulo" then print("QTD",k,q[k] or 0) t("existe "..k,(q[k] or 0)>0) end end
local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Exclude op.FilterDescendantsInstances={WS.Terrain}
for _,d in L do local top=d:GetAttribute("Preso") local h=WS:Raycast(top,Vector3.new(0,-60,0),rp) local pe=h and (d.Position.Y-d.Size.Y/2-h.Position.Y) or -99
 t("altura "..d.Name,pe>3.2 and pe<11,pe) t("preso "..d.Name,math.abs(d.Position.Y+d.Size.Y/2-top.Y)<.6)
 local vis={} local s=d.Size.Y/5 for _,o in WS:GetPartBoundsInBox(CFrame.new(top.X,top.Y-4*s,top.Z),Vector3.new(1.4*s,1.6*s,1.4*s),op) do if o~=d and o.Transparency<1 and o.Size.Magnitude<60 and not o:GetAttribute("Bob") and not o:GetAttribute("Arvore") then vis[o.Name]=true end end
 for n in vis do bad+=1 print("ENCOSTA",d.Name,n,math.floor(top.X),math.floor(top.Z)) end end
-- cliente: soco balança pelo nó e volta ao lugar
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local Mx=require(Cl.Controllers.Mexe) local a=Mx._ATOS.pendulo local mx=0 for i=0,100 do local cf=a.f(i/100,Vector3.zAxis,1) local p=(cf*Vector3.new(0,-8,0)) mx=math.max(mx,Vector3.new(p.X,0,p.Z).Magnitude) t("não passa do galho",p.Y<0,p.Y) end t("balança bastante",mx>4,mx) local fim=a.f(1,Vector3.zAxis,1) t("para no lugar",(fim*Vector3.new(0,-8,0)-Vector3.new(0,-8,0)).Magnitude<.01)
print("inquilinos",#L) for i=1,3 do local d=L[i*7] if d then print("ONDE",d.Name,d.Position) end end
for _,n in {"inqpipa","inqonca","inqjabuti","inqmorcego","inqmeia","inqescorredor","inqcalango","inqbalao"} do for _,d in L do if d.Name==n then print("ONDE",n,math.floor(d.Position.X),math.floor(d.Position.Y),math.floor(d.Position.Z),"olha",math.floor(d.CFrame.LookVector.X*10),math.floor(d.CFrame.LookVector.Z*10)) break end end end
print("TOTAL",ok,"falhas",bad)

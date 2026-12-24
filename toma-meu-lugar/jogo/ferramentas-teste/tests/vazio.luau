-- X14: onde o mapa está vazio? distância de cada ponto andável até a coisa interessante mais perto (casa, morador, porta, achado, marco)
local SSS=game:GetService("ServerScriptService") local RS=game:GetService("ReplicatedStorage")
require(RS.Shared.Net).init() require(SSS.Server.Systems.World).init() task.wait(1)
local C=require(RS.Shared.Continente)
local nomes={} local pts={}
local function add(n,p) table.insert(pts,{p.X,p.Z,n}) nomes[n]=(nomes[n] or 0)+1 end
local seen={}
for _,d in workspace:GetDescendants() do if d:IsA("MeshPart") and d.Size.Magnitude>16 and d:GetAttribute("Arvore")==nil and d.Transparency<.9 then local s=d.Size.Magnitude local k=d.Name seen[k]=seen[k] or {0,0} seen[k][1]+=1 seen[k][2]=math.max(seen[k][2],s) end end
local rare={} for k,v in seen do if v[1]<=6 then rare[k]=true end end
for _,d in workspace:GetDescendants() do if d:IsA("BasePart") then if rare[d.Name] and d:IsA("MeshPart") and d.Size.Magnitude>16 then add("marco",d.Position) end elseif d:IsA("ProximityPrompt") and d.Parent:IsA("BasePart") then add("uso",d.Parent.Position) end end
for k,v in nomes do print("PONTO",k,v) end
local tot,vaz=0,0 local cel={}
for x=-1000,1000,20 do for z=-1000,1000,20 do local g=C.region(x,z) if g and C.edge(x,z)-30>math.sqrt(x*x+z*z) then local h=C.height(x,z) if not C.water(x,z,h) then tot+=1 local m=1e9 for _,p in pts do local q=(p[1]-x)^2+(p[2]-z)^2 if q<m then m=q end end m=math.sqrt(m) if m>85 then vaz+=1 table.insert(cel,{m,x,z,g.id}) end end end end end
print("PONTOS",tot,"VAZIOS >85",vaz)
table.sort(cel,function(a,b) return a[1]>b[1] end)
local dito={} local n=0
for _,c in cel do local longe=true for _,o in dito do if (o[2]-c[2])^2+(o[3]-c[3])^2<130^2 then longe=false end end if longe then table.insert(dito,c) n+=1 print("VAZIO",math.round(c[1]),c[2],c[3],c[4]) if n>24 then break end end end

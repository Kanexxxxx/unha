local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
require(RS.Shared.Net).init()
local Sv=SSS.Server local W=require(Sv.Systems.World) W.init()
local P=workspace.Plantio local n={manga=0,cipo=0,pneu=0,arv=0} local loose,low=0,0 local first
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain}
for _,d in P:GetDescendants() do
 local k=d:GetAttribute("Pende") if k then n[d.Name]=(n[d.Name] or 0)+1 local p=d:GetAttribute("Preso") if math.abs((d.Position.Y+d.Size.Y/2)-p.Y)>0.6 then loose+=1 end end
 if d:IsA("Seat") then n.pneu+=1 first=first or d local h=workspace:Raycast(d.Position,Vector3.new(0,-40,0),rp) local g=h and h.Distance or 99 if g<0.9 or g>6 then low+=1 print("altura do assento",g,d.Position) end end
 if d.Name=="mangueira" then n.arv+=1 end end
print("mangas",n.manga,"cipós",n.cipo,"balanços",n.pneu,"mangueiras",n.arv)
t("tem cipó e balanço",n.cipo>20 and n.pneu>=3) t("tudo preso por cima",loose==0,loose) t("assento na altura de sentar",low==0,low)
if first then print("lugar do balanço",first.Position,first:GetAttribute("Preso")) end
-- cliente: o pêndulo mexe, o soco derruba manga e ela volta
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local M=require(Cl.Controllers.Mundo)
for _,d in P:GetDescendants() do M._collect(d) end
local mg for _,d in P:GetDescendants() do if d:GetAttribute("Pende")=="fruta" then mg=d break end end
local c0=mg.CFrame local mx=0 for i=1,240 do M._sway(i/60+100,mg.Position,1/60) mx=math.max(mx,(mg.Position-c0.Position).Magnitude) end
t("fruta balança no vento",mx>0.02 and mx<3,mx) print("maior balanço",mx)
-- músicas
local Mu=require(RS.Shared.Musicas) local CP=game:GetService("ContentProvider") local mus={} for _,l in Mu do for _,f in l do local s=Instance.new("Sound") s.SoundId="rbxassetid://"..f.id s.Parent=workspace table.insert(mus,s) end end
local fail=0 CP:PreloadAsync(mus,function(id,st) if st~=Enum.AssetFetchStatus.Success then fail+=1 print("música",id,st) end end) t("todas as músicas carregam",fail==0,fail)
local ML=require(Cl.Controllers.Music) local lists={} for tt=0,4000,60 do for k=0,1 do lists[ML.listFor("feira",tt,k)]=true end end t("noite e chuva entram na fila",lists.noite and lists.chuva and lists.feira)
print("TOTAL",ok+bad,"falhas",bad)

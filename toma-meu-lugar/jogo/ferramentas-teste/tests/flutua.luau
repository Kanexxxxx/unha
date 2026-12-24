local SSS=game:GetService("ServerScriptService") local RS=game:GetService("ReplicatedStorage")
require(RS.Shared.Net).init() require(SSS.Server.Systems.World).init()
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} rp.IgnoreWater=true
local r={} local tot=0
for _,f in {"Ilhas","Plantio"} do for _,p in workspace[f]:GetDescendants() do if p:IsA("MeshPart") and math.max(p.Size.X,p.Size.Y,p.Size.Z)>1.5 then
 local up=p.CFrame local hy=(math.abs(up.RightVector.Y)*p.Size.X+math.abs(up.UpVector.Y)*p.Size.Y+math.abs(up.LookVector.Y)*p.Size.Z)/2 local base=p.Position.Y-hy
 local w=math.min(p.Size.X,p.Size.Z)*.22 local pior,mel=-99,99
 for _,o in {Vector3.zero,Vector3.new(w,0,0),Vector3.new(-w,0,0),Vector3.new(0,0,w),Vector3.new(0,0,-w)} do local h=workspace:Raycast(Vector3.new(p.Position.X+o.X,base+hy*2+30,p.Position.Z+o.Z),Vector3.new(0,-300,0),rp) if h then local d=base-h.Position.Y pior=math.max(pior,d) mel=math.min(mel,d) end end
 tot+=1 local k=f.."/"..p.Name local e=r[k] or {n=0,ruim=0,max=0,parc=0,at=nil} r[k]=e e.n+=1 if mel>.25 and mel<90 then e.ruim+=1 if mel>e.max then e.max=mel e.at=p.Position e.pai=p.Parent.Name end elseif pior>.9 and pior<90 then e.parc+=1 end end end end
local l={} for k,e in r do if e.ruim>0 or e.parc>0 then table.insert(l,{k,e}) end end table.sort(l,function(a,b) return a[2].max>b[2].max end)
print("total",tot) for i,x in l do local e=x[2] print(x[1],"n",e.n,"solto",e.ruim,"parcial",e.parc,string.format("max %.1f",e.max),e.at and (math.floor(e.at.X).." "..math.floor(e.at.Y).." "..math.floor(e.at.Z)) or "",e.pai) if i>70 then break end end

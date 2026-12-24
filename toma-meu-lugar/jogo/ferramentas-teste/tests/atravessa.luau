-- C15: que peças grandes o corpo atravessa? varre cada peça do mapa com um corpo de 2x3x1 na altura do peito
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
require(RS.Shared.Net).init()
local Sv=SSS.Server local W=require(Sv.Systems.World) W.init()
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.RespectCanCollide=true
local op=RaycastParams.new() op.FilterType=Enum.RaycastFilterType.Include op.FilterDescendantsInstances={workspace.Terrain} op.IgnoreWater=true
local passa,bate={}, {} local n=0
local t0=os.clock()
for _,d in workspace:GetDescendants() do
 if d:IsA("MeshPart") and d.Transparency<0.9 and math.max(d.Size.X,d.Size.Z)>2.4 and d.Size.Y>3 then
  local c=d.Position local g=workspace:Raycast(Vector3.new(c.X,c.Y+d.Size.Y/2,c.Z),Vector3.new(0,-d.Size.Y-30,0),op)
  local chao=g and g.Position.Y or (c.Y-d.Size.Y/2)
  if c.Y-d.Size.Y/2 < chao+2.2 then
   n+=1
   local pai=d.Parent local lista={d} for _,x in pai:GetChildren() do if x:IsA("BasePart") and x~=d and (Vector3.new(x.Position.X,0,x.Position.Z)-Vector3.new(c.X,0,c.Z)).Magnitude<math.max(4,d.Size.X*0.7) and x.CanCollide then table.insert(lista,x) end end
   rp.FilterDescendantsInstances=lista
   local tocou=0
   for a=0,3 do local dir=Vector3.new(math.cos(a*math.pi/4),0,math.sin(a*math.pi/4)) local L=math.max(d.Size.X,d.Size.Z)+6
    if workspace:Blockcast(CFrame.lookAt(Vector3.new(c.X,chao+2.4,c.Z)-dir*L/2,Vector3.new(c.X,chao+2.4,c.Z)),Vector3.new(1.6,2.4,1),dir*L,rp) then tocou+=1 end end
   local k=pai.Name.."/"..d.Name local alvo=if tocou>=3 then bate else passa
   alvo[k]=(alvo[k] or 0)+1
  end
 end
end
local l={} for k,v in passa do table.insert(l,k.."="..v) end table.sort(l) print("medidas",n,"tempo",os.clock()-t0)
for i=1,#l,12 do print("PASSA",table.concat(l,"  ",i,math.min(#l,i+11))) end
return ""

local SSS=game:GetService("ServerScriptService") local RS=game:GetService("ReplicatedStorage") local P=game:GetService("Players")
require(RS.Shared.Net).init()
local TM=require(SSS.Server.World.TrecoModels) TM.loadMeshes() TM.publishTemplates({},{})
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers
local U=require(Cl.Usos) local An=require(Cl.Animate)
workspace.Terrain:FillBlock(CFrame.new(0,-10,0),Vector3.new(400,20,400),Enum.Material.Grass)
local g=Instance.new("Part") g.Anchored=true g.Size=Vector3.new(400,1,400) g.Position=Vector3.new(0,-.5,0) g.Color=Color3.fromRGB(126,170,84) g.Parent=workspace
local ok,e=pcall(U.init) if not ok then print("init",e) end
local cores={{234,184,146},{160,95,53},{204,142,105},{105,64,40}}
local function boneco(x,z,i,nu)
 local d=Instance.new("HumanoidDescription") local c=Color3.fromRGB(table.unpack(cores[i%4+1])) d.HeadColor=c d.LeftArmColor=c d.RightArmColor=c d.LeftLegColor=Color3.fromRGB(40,60,110) d.RightLegColor=d.LeftLegColor d.TorsoColor=Color3.fromHSV(i*.17%1,.65,.8)
 local m=P:CreateHumanoidModelFromDescription(d,Enum.HumanoidRigType.R15) m:ScaleTo(.7) m.HumanoidRootPart.Anchored=true m.Parent=workspace
 local r=m.HumanoidRootPart m:PivotTo(CFrame.new(x,r.Size.Y/2+m.Humanoid.HipHeight,z)) return m
end
local function pose(m)
 local J={} for _,j in m:GetDescendants() do if j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then J[j.Attachment1.Parent]=j end end
 local cf={[m.HumanoidRootPart]=m.HumanoidRootPart.CFrame}
 local function vai(p) if cf[p] then return cf[p] end local j=J[p] cf[p]=vai(j.Attachment0.Parent)*j.Attachment0.CFrame*j.Transform*j.Attachment1.CFrame:Inverse() return cf[p] end
 for p in J do vai(p) end
 for _,j in J do j:Destroy() end for _,j in m:GetDescendants() do if j:IsA("JointInstance") or j:IsA("Constraint") then j:Destroy() end end
 for p,c in cf do p.Anchored=true p.CFrame=c end
end
require(Cl.Hud).toast=function() end
local CENAS={ LISTA } local G=GG
local T=0 for _,c in CENAS do T=math.max(T,c[2]) end
local bs={}
for i,c in CENAS do local x=(( i-1)%COLS)*PASSO local z=math.floor((i-1)/COLS)*22 local m=boneco(x,z,i)
 local b={char=m,root=m.HumanoidRootPart,head=m.Head,mao=m:FindFirstChild("RightHand"),eu=c[1]=="agulha",id=tostring(i)} bs[i]={m=m,b=b,c=c,foi=false}
 if c[3] then for k=1,c[3] do boneco(x+math.cos(k*2.4)*5,z+math.sin(k*2.4)*5,i+k) end end
end
for _,m in workspace:GetChildren() do if m:FindFirstChild("Humanoid") then An.track(m) end end
local t0=os.clock()
while true do
 local t=os.clock()-t0
 for i,s in bs do if not s.foi and t>=T-s.c[2] then s.foi=true local id=s.c[1] local p=s.b.root.Position
   local d={userId=i,kind=id,segundos=60,casca=i,moedas=1250,n=2,at=Vector3.new(p.X,0,p.Z)+(id=="banana" and Vector3.new(4,0,0) or id=="cogumelo" and Vector3.new(5,0,0) or Vector3.zero),alvo=id=="agulha" and Vector3.new(p.X+70,0,p.Z) or nil}
   An.gesto(s.m,G[id] or "ergue") local ok,e=pcall(U._EF[id],d,s.b) if not ok then print(id,e) end end end
 U._passo() for _,s in bs do An.track(s.m).npc=false pcall(An._step,An.track(s.m),os.clock(),1/30) end
 if t>=T then break end task.wait()
end
for _,s in bs do pose(s.m) if s.c[1]=="semente" then for _,p in s.m:GetDescendants() do if p:IsA("BasePart") then p.Transparency=1 end end end end U._passo()
local n=0 for _ in U._vivos do n+=1 end print("vivos",n)
local roots={g,workspace.Usos} for _,m in workspace:GetChildren() do if m:FindFirstChild("Humanoid") then table.insert(roots,m) end end
local sc=exportScene(roots) sc.frame=cfArr(CFrame.new(0,0,0)) return game:GetService("HttpService"):JSONEncode(sc)

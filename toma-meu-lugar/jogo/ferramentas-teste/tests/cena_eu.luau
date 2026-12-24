-- bonecos vestidos com cada luva e calçado (frente e costas)
local SSS=game:GetService("ServerScriptService") local RS=game:GetService("ReplicatedStorage") local P=game:GetService("Players")
require(RS.Shared.Net).init()
local TM=require(SSS.Server.World.TrecoModels) TM.loadMeshes()
local Cat=require(RS.Shared.Catalog)
local g=Instance.new("Part") g.Anchored=true g.Size=Vector3.new(400,1,400) g.Position=Vector3.new(0,-.5,0) g.Color=Color3.fromRGB(150,186,110) g.Parent=workspace
local B=require(SSS.Server.Systems.Body)
local cores={{234,184,146},{160,95,53},{204,142,105},{105,64,40}}
local roots={g}
for i=1,12 do
 local d=Instance.new("HumanoidDescription") local c=Color3.fromRGB(table.unpack(cores[i%4+1])) d.HeadColor=c d.LeftArmColor=c d.RightArmColor=c d.LeftLegColor=Color3.fromRGB(40,60,110) d.RightLegColor=d.LeftLegColor d.TorsoColor=Color3.fromHSV(i*.17%1,.5,.85)
 local m=P:CreateHumanoidModelFromDescription(d,Enum.HumanoidRigType.R15) m:ScaleTo(.7) m.HumanoidRootPart.Anchored=true m.Parent=workspace
 local r=m.HumanoidRootPart m:PivotTo(CFrame.new(((i-1)%6)*3.4,r.Size.Y/2+m.Humanoid.HipHeight,i>6 and 26 or 0)*CFrame.Angles(0,i>6 and math.pi+.5 or -.35,0))
 task.wait()
 if i<=6 then local J=m:FindFirstChild("RightUpperArm") end
 local f=Instance.new("Folder") f.Name="Equipamento"
 local gl=Cat.Gloves[(i-1)%6+1] local s=Cat.Shoes[(i-1)%5+1]
 B._veste.luva(f,m.RightHand,gl,1) B._veste.luva(f,m.LeftHand,gl,-1) B._veste.pe(f,m.RightFoot,s) B._veste.pe(f,m.LeftFoot,s)
 f.Parent=m
 local Boneco=require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Lib.Boneco) local b=Boneco.novo(m)
 local ts={0,.8,1.96,3.4,0,0,0,0,0,0,2.8,5}
 if i>=5 and i<=10 then Boneco.mostra(b,10) Boneco.posa(b,10+({.1,.25,.4,.6,1,1.5})[i-4]) else Boneco.posa(b,ts[i]) end
 table.insert(roots,m)
end
local sc=exportScene(roots) sc.frame=cfArr(CFrame.new(0,0,0)) return game:GetService("HttpService"):JSONEncode(sc)

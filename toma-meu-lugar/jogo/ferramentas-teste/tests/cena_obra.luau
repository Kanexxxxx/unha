local SSS=game:GetService("ServerScriptService") local RS=game:GetService("ReplicatedStorage") require(RS.Shared.Net).init()
local TM=require(SSS.Server.World.TrecoModels) TM.loadMeshes()
local C=game:GetService("StarterPlayer").StarterPlayerScripts.Client local Ui=require(C.Lib.Ui) local sg=Instance.new("ScreenGui") sg.Parent=game:GetService("StarterGui") Ui.setTestHost(sg)
local cam=Instance.new("Camera") cam.Parent=workspace workspace.CurrentCamera=cam
local R=require(C.Controllers.Reforma) R.init() local NM=require(SSS.Server.World.NestModel)
local g=Instance.new("Part") g.Anchored=true g.Size=Vector3.new(600,1,600) g.Position=Vector3.new(0,-.5,0) g.Color=Color3.fromRGB(120,170,80) g.Parent=workspace
local roots={g}
for k,q in {{2,2.1},{4,1.5},{6,1.5}} do
 local f=CFrame.new((k-1)*120,0,0) cam.CFrame=f*CFrame.new(0,20,-60)
 local i=NM.build(workspace,k,f) for n=2,q[1] do NM.level(i,n) end
 local t0=os.clock() R.comeca(i.model,q[1],f) for s=0,q[2],.03 do R._passo(t0+s) end
 local e=cam.CFrame local a=e.Position local b=a+e.LookVector*30 print(("%s=%.1f,%.1f,%.1f,%.1f,%.1f,%.1f,50"):format(string.char(96+k),a.X,a.Y,a.Z,b.X,b.Y,b.Z))
 -- congela a foto: some com a cena sem devolver as peças
 local c=i.model:Clone() R.acaba() i.model:Destroy() c.Parent=workspace table.insert(roots,c)
end
local sc=exportScene(roots) sc.frame=cfArr(CFrame.new(0,0,0)) return game:GetService("HttpService"):JSONEncode(sc)

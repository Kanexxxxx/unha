local RS=game:GetService("ReplicatedStorage") require(RS.Shared.Net).init()
local Client=game:GetService("StarterPlayer").StarterPlayerScripts.Client
local Ui=require(Client.Lib.Ui) local B=require(Client.Lib.Balao) local G=require(RS.Shared.Moradores)
local TM=require(game.ServerScriptService.Server.World.TrecoModels) TM.loadMeshes() TM.publishTemplates({},{})
local p=Instance.new("Part") p.Anchored=true p.Size=Vector3.new(16,8,1) p.Position=Vector3.new(0,500,0) p.Parent=workspace
local sg=Instance.new("SurfaceGui") sg.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize sg.CanvasSize=Vector2.new(844,390) sg.Parent=p
workspace.CurrentCamera.CFrame=CFrame.new(0,500,20)
local C={{"caldo","pede"},{"dirce","falta"},{"nevinha","oi"},{"severino","obrigado"},{"genaro","chuva"},{"lume","pede"}}
local n=0
for i,c in C do local d=G.get(c[1]) local a,q=G.pedido(d,0) local l=d[c[2]] local s=if typeof(l)=="table" then l[1] else l
 s=s:gsub("{item}","feijões brotados"):gsub("{n}",tostring(q)):gsub("{falta}","2"):gsub("{nome}","Ana_Lua"):gsub("{bicho}","Tia Lourdes")
 local alvo=Instance.new("Part") alvo.Size=Vector3.one alvo.Anchored=true alvo.Position=Vector3.new(0,500,0) alvo.Parent=workspace
 B.fala(alvo,s,{nome=d.nome,cor=d.cor,item=if c[2]=="pede" or c[2]=="falta" then a else nil,conta="1/"..q,segundos=30})
 local bb=alvo:FindFirstChild("Balao") if bb then local f=Instance.new("Frame") f.BackgroundTransparency=1 f.Size=bb.Size f.Position=UDim2.fromOffset(20+((i-1)%3)*275,40+((i-1)//3)*150) f.Parent=sg for _,x in bb:GetChildren() do x.Parent=f end n+=1 end B.cala(alvo) end
for _,x in sg:GetDescendants() do if x:IsA("TextLabel") then x.MaxVisibleGraphemes=-1 end end
task.wait(1) print("baloes",n) return game:GetService("HttpService"):JSONEncode({balao=guiRoot(sg)})

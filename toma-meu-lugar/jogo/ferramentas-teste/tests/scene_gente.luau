local SSS=game:GetService("ServerScriptService") local RS=game:GetService("ReplicatedStorage")
local TM=require(SSS.Server.World.TrecoModels) TM.loadMeshes() TM.publishTemplates({},{})
local G=require(RS.Shared.Moradores) local M=require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers.Moradores) local Mo=require(SSS.Server.Systems.Moradores)
local root=Instance.new("Folder") root.Parent=workspace local pose=M._novaPose()
local T={ LL } local n=0
for r,id in T do local d=G.get(id) for c,tt in TT[id] do
 local base=CFrame.new((c-1)*18,0,(r-1)*18) local m=Mo.monta(d,base,root) local q={t=tt[1],fala=0,festa=tt[2] or 0,susto=0,perto=0,noite=0,vento=.5}
 local res=M.resolve(d,base,0,Vector2.new(0,0),q,pose)
 for _,p in m:GetChildren() do local so=p:GetAttribute("Solto") if so and res[p.Name] then local x=res[p.Name] p.CFrame=M.assenta(d,p.Name,x,so) p.Size=p.Size*x.s n+=1 elseif not so then p:Destroy() end end
end end print("pecas",n)
local sc=exportScene({root}) sc.frame=cfArr(CFrame.new(0,0,0)) return game:GetService("HttpService"):JSONEncode(sc)

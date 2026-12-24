-- G08: tem alguma peça do cenário solta (que a física pode derrubar)?
local RS=game:GetService("ReplicatedStorage") require(RS.Shared.Net).init() local W=require(game.ServerScriptService.Server.Systems.World) W.init()
local c={} local n,arv=0,0 for _,d in workspace:GetDescendants() do if d:IsA("BasePart") and not d:IsA("Terrain") then n+=1 if d:GetAttribute("Arvore") then arv+=1 end if not d.Anchored then local k=(d.Parent and d.Parent.Name or "?").."/"..d.Name c[k]=(c[k] or 0)+1 end end end
print("peças",n,"arvores",arv) for k,v in c do print("SOLTA",k,v) end

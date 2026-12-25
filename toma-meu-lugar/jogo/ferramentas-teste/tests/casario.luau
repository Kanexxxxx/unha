-- cada casa: tem costas no mesmo lugar, nada atravessa, o chão chega embaixo do que está no chão atrás dela
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService") local WS=game:GetService("Workspace")
require(RS.Shared.Net).init() require(SSS.Server.Systems.World).init()
local X=require(RS.Shared.Mexe) local bad,ok=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 print("FALHOU",n,x) end end
local casas={} for _,d in WS:GetDescendants() do if d:IsA("BasePart") and X.Coisas[d.Name] and X.Coisas[d.Name].ato=="casa" then table.insert(casas,d) end end
t("quatorze casas",#casas==14,#casas)
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={WS.Terrain}
for _,c in casas do local m=c.Parent local k=m:FindFirstChild("Costas") local novo=c.Name=="casatatu" or c.Name=="casamoringa" or c.Name=="casalampiao"
 print("CASA",c.Name,math.floor(c.Position.X),math.floor(c.Position.Y),math.floor(c.Position.Z),"tam",math.floor(c.Size.X),math.floor(c.Size.Y),math.floor(c.Size.Z),if k then "costas "..math.floor((k.Position-c.Position).Magnitude) else "")
 t("costas "..c.Name,novo or (k~=nil and (k.Position-c.Position).Magnitude<c.Size.Magnitude/2)) t("reage "..c.Name,c:GetAttribute("Soco")==true)
 local fora={m} if novo then fora={c} end table.insert(fora,WS.Terrain) local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Exclude op.FilterDescendantsInstances=fora op.RespectCanCollide=false
 for _,a in {c,k} do local vis={} for _,h in WS:GetPartsInPart(a,op) do if h.Transparency<1 and h.Size.Magnitude<300 then vis[h.Name]=(vis[h.Name] or 0)+1 end end local n={} for q,v in vis do table.insert(n,q.." x"..v) end if #n>0 then print("ENCOSTA",c.Name,a.Name,table.concat(n,", ")) bad+=1 end end
 local pe=c.Position.Y-c.Size.Y/2 local cf=c.CFrame local ys={} for ix=-1,1 do for iz=-1,1 do local p=cf*Vector3.new(ix*c.Size.X*.42,0,iz*c.Size.Z*.42) if k and iz==1 then p=k.CFrame*Vector3.new(ix*k.Size.X*.42,0,k.Size.Z*.42) end local r=WS:Raycast(Vector3.new(p.X,pe+40,p.Z),Vector3.new(0,-80,0),rp) table.insert(ys,if r then string.format("%.1f",r.Position.Y-pe) else "nada") end end print("  chao-pe",table.concat(ys," "))
end print("TOTAL",ok,"falhas",bad)

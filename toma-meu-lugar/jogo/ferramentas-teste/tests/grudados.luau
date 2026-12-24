-- item 15: duas coisas sólidas soltas no mapa não podem ficar uma dentro da outra, e coisa dura pequena também tem que segurar o corpo
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
require(RS.Shared.Net).init()
local W=require(SSS.Server.Systems.World) W.init()
local MOLE={bromelia=1,heliconia=1,canelaema=1,sempreviva=1,pimenta=1,couve=1,milho=1,taboa=1,cipo=1}
local L={} local fura={}
for _,d in workspace:GetDescendants() do
 if d:IsA("MeshPart") and d.Transparency<.9 and d.Size.Y>1.2 and d:GetAttribute("Arvore")==nil and d.Parent and not MOLE[d.Name] then
  if d.CanCollide then d.CanQuery=true table.insert(L,d)
  elseif d:GetAttribute("Soco") or d.Name=="cactao" or d.Name=="palma" then fura[d.Name]=(fura[d.Name] or 0)+1 end
 end
end
local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Include op.FilterDescendantsInstances=L op.MaxParts=20
local par={} local n,ex=0,{}
local SO={cactao=1,palma=1,potebarro=1,bode=1,boicaveira=1,cercapau=1,caixote=1,sacofeijao=1,abacaxizao=1,garapa=1,pedracara=1,troncocogumelo=1,sapo=1,cristalraio=1,pedraequilibrio=1,picolezao=1,cristais=1,bonecodeneve=1,ervilhas=1,formagelo=1,potao=1,cubogelo=1,alho=1,cebola=1,feijaozao=1,colherpau=1,fogaozinho=1,abobora=1,fardofeno=1,carrodeboi=1}
local v={}
for _,d in L do if SO[d.Name] then
 for _,o in workspace:GetPartsInPart(d,op) do if o~=d and not v[o] then
  -- quanto entra: distância dos centros contra a soma dos raios
  local k=d.Name.." + "..o.Name par[k]=(par[k] or 0)+1 n+=1
  if not ex[k] then ex[k]=string.format("%d,%d,%d",d.Position.X,d.Position.Y,d.Position.Z) end
 end end v[d]=true
end end
local o={} for k,q in par do table.insert(o,{k,q}) end table.sort(o,function(a,b) return a[2]>b[2] end)
print("solidas",#L,"grudadas",n) for i=1,math.min(45,#o) do print(o[i][2],o[i][1],ex[o[i][1]]) end
for k,q in fura do print("FURA",k,q) end
print("TOTAL medidas",#L,"falhas",n)

-- C12 C42 C44 C61: nada entre a câmera e a pessoa. Mundo de verdade, 14 studs de câmera, muitos lugares e ângulos.
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
require(RS.Shared.Net).init()
local Sv=SSS.Server local W=require(Sv.Systems.World) W.init()
local O=require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers.Olho)
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
local c0=os.clock() O.registra() print("registro ms",(os.clock()-c0)*1000)
-- o que a câmera do Roblox faz: anda da pessoa até a lente e para no primeiro sólido com menos de 25% de transparência
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude rp.IgnoreWater=true
local function trava(p,l) local lista={} local v=l-p for _=1,20 do rp.FilterDescendantsInstances=lista local h=workspace:Raycast(p,v,rp) if not h then return nil end
 local d=h.Instance if d:IsA("Terrain") then return nil end
 local tt=1-(1-d.Transparency)*(1-d.LocalTransparencyModifier) if tt<0.25 and d.CanCollide then return d end table.insert(lista,d) end end
local chao=RaycastParams.new() chao.FilterType=Enum.RaycastFilterType.Include chao.FilterDescendantsInstances={workspace.Terrain}
local lugares={} local rng=Random.new(5)
for i=1,8 do local n=W.nests[i] local q=n.model:GetBoundingBox().Position for a=0,5 do table.insert(lugares,{"ninho",Vector3.new(q.X+rng:NextNumber(-9,9),q.Y,q.Z+rng:NextNumber(-9,9))}) end end
for i=1,420 do local a,r=rng:NextNumber(0,6.28),rng:NextNumber(20,900) table.insert(lugares,{"mapa",Vector3.new(math.cos(a)*r,60,math.sin(a)*r)}) end
local antes,depois,olhares,tempo=0,0,0,0 local culpa={} local agora=100
for _,l in lugares do
 local h=workspace:Raycast(l[2]+Vector3.new(0,120,0),Vector3.new(0,-400,0),chao)
 if h then local p=h.Position+Vector3.new(0,4,0)
  for g=0,3 do local ang=g*1.57+rng:NextNumber(0,1.5) local lente=p+Vector3.new(math.cos(ang)*13,rng:NextNumber(2,8),math.sin(ang)*13)
   olhares+=1 agora+=5 O.limpa()
   if trava(p,lente) then antes+=1 end
   local c=os.clock() O.olha(p,lente,agora) tempo+=os.clock()-c O.passo(1/60,agora)
   local x=trava(p,lente) if x then depois+=1 culpa[x:GetFullName()]=(culpa[x:GetFullName()] or 0)+1 end
  end end end
print("olhares",olhares,"camera travaria antes",antes,"depois",depois,"ms por olhada",tempo/olhares*1000)
local k=0 for n,q in culpa do k+=1 if k<8 then print("culpa",n,q) end end
t("nenhum sólido puxa a câmera",depois==0,depois) t("custo por olhada menor que 1 ms",tempo/olhares<0.001)
-- volta sozinho e não pisca
local function peca(size,cf,colide,nome) local p=Instance.new("Part") p.Anchored=true p.Size=size p.CFrame=cf p.CanCollide=colide if not colide then p.CanQuery=false end p.Name=nome p.Parent=workspace return p end
O.limpa()
local base=Vector3.new(0,900,0)
local parede=peca(Vector3.new(10,10,1),CFrame.new(base+Vector3.new(0,0,7)),true,"Parede") local sg=Instance.new("SurfaceGui") sg.Parent=parede
local folha=peca(Vector3.new(2,3,0.2),CFrame.new(base+Vector3.new(1,0,13)),false,"Folha") O.guarda(folha)
local longe=peca(Vector3.new(4,4,4),CFrame.new(base+Vector3.new(9,0,7)),false,"Longe") O.guarda(longe)
local p,l=base,base+Vector3.new(0,0,14)
O.olha(p,l,agora) O.passo(1/60,agora) t("primeiro quadro já passa de 25%",parede.LocalTransparencyModifier>=0.25,parede.LocalTransparencyModifier)
for i=1,30 do agora+=1/60 O.olha(p,l,agora) O.passo(1/60,agora) end
t("parede vira vidro",math.abs(parede.LocalTransparencyModifier-O.VIDRO)<0.03,parede.LocalTransparencyModifier) t("letreiro da parede some junto",not sg.Enabled)
t("folha na lente quase some",folha.LocalTransparencyModifier>0.9,folha.LocalTransparencyModifier) t("o que está ao lado não muda",longe.LocalTransparencyModifier==0)
local l2=base+Vector3.new(0,0,-14) local ant=parede.LocalTransparencyModifier local pulo=0
for i=1,60 do agora+=1/60 O.olha(p,l2,agora) O.passo(1/60,agora) pulo=math.max(pulo,math.abs(parede.LocalTransparencyModifier-ant)) ant=parede.LocalTransparencyModifier end
t("volta a ser parede, sem estalo",parede.LocalTransparencyModifier==0 and pulo<0.08 and sg.Enabled,pulo)
-- piscar na beirada: um quadro sim, um não
for i=1,60 do agora+=1/60 if i%2==0 then O.olha(p,l,agora) else O.olha(p,l2,agora) end O.passo(1/60,agora) end t("na beirada não pisca",parede.LocalTransparencyModifier>0.7,parede.LocalTransparencyModifier)
-- outra cena esconde a parede: o Olho larga
O.limpa() parede.LocalTransparencyModifier=1 O.olha(p,l,agora) O.passo(1/60,agora) t("não briga com quem já escondeu",parede.LocalTransparencyModifier==1)
t("arco: pessoa embaixo dele não o apaga",select(1,O.cruza(peca(Vector3.new(12,12,12),CFrame.new(base),false,"Arco"),base,l))==false)
print("TOTAL",ok+bad,"falhas",bad)

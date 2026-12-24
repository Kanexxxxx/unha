local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0
local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
require(RS.Shared.Net).init()
local Sv=SSS.Server
for _,name in {"PlayerData","Economy","Monetization","World","Nests","Quermesse"} do
 local m=require(Sv.Systems[name]) if m.init then local g,e=pcall(m.init) if not g then t("init "..name,false,e) end end end
local R=require(RS.Shared.Quermesse) local Ovos=require(RS.Shared.Ovos) local Q=require(Sv.Systems.Quermesse)
-- regra: preço nunca dá lucro na revenda, com qualquer multiplicador
local ruim={} for _,o in Ovos.List do for _,m in {1,1.25,2,5,17} do if R.price(o.id,m)<=R.worth(o.id)*m*1.5 then table.insert(ruim,o.id.." "..m) end end end
t("comprar e revender nunca dá lucro",#ruim==0,table.concat(ruim,", "))
local proib={} local vistos={} for e=1,3000 do local st=R.stock(e) if #st~=3 or st[1]==st[2] or st[2]==st[3] or st[1]==st[3] then table.insert(proib,"repetido "..e) end
 for _,id in st do local o=Ovos.get(id) vistos[id]=true if o.quando or o.rarity=="mitico" then table.insert(proib,id) end end end
t("estoque: 3 diferentes, sem mítico nem ovo de tempo",#proib==0,proib[1])
local nv=0 for _ in vistos do nv+=1 end t("estoque passa por muitos ovos",nv>=12,nv)
for _,p in R.Pots do local soma=0 for _,o in p.odds do soma+=o.w end t("chances de "..p.id.." somam 100",soma==100,soma)
 local c={} local rg=Random.new(7) for i=1,40000 do local pr=R.draw(p.odds,rg:NextNumber()) c[pr.text]=(c[pr.text] or 0)+1 end
 local pior=0 for _,o in p.odds do pior=math.max(pior,math.abs(c[o.prize.text]/400-o.w)) end t("sorteio de "..p.id.." bate com a tela",pior<1,pior) end
-- mundo
local info=Q.info() t("arraial montado",info~=nil) local m=info.model
for _,n in {"Carroca","Cavalete","Roda","Moringa_moringa1","Moringa_moringa2","Moringa_moringa3","Fogueira","Vitrine"} do t("tem "..n,m:FindFirstChild(n)~=nil) end
t("três ovos expostos",#m.Vitrine:GetChildren()==3,#m.Vitrine:GetChildren())
local np=0 for _,d in m:GetDescendants() do if d:IsA("ProximityPrompt") then np+=1 end end t("cinco botões de chegar perto",np==5,np)
-- nada do quintal atravessado
local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Exclude op.FilterDescendantsInstances={workspace.Terrain,m}
for _,n in {"Carroca","Cavalete","Fogueira","Moringa_moringa3"} do local x=m[n] local p=if x:IsA("BasePart") then x else x.Bojo local hit={} for _,q in workspace:GetPartBoundsInBox(p.CFrame,p.Size*0.9,op) do if q.Transparency<1 then table.insert(hit,q:GetFullName()) end end t(n.." sem nada atravessado",#hit==0,hit[1]) end
-- pedidos: jogador de mentira
local PD=require(Sv.Systems.PlayerData) local Ne=require(Sv.Systems.Nests) local Ec=require(Sv.Systems.Economy)
local ch=Instance.new("Model") local root=Instance.new("Part") root.Name="HumanoidRootPart" root.Anchored=true root.Parent=ch ch.Parent=workspace
local prof={coins=0,force=1,pique=0,rebirths=0,fichas=0,stats={},album={},missions={},nest={},pendente={}} local room=true local given={}
local fake={Character=ch,UserId=1,DisplayName="Ana_Lua",Parent=game} local atr={} function fake.GetAttribute(_,k) return atr[k] end function fake.SetAttribute(_,k,v) atr[k]=v end
local o1,o2,o3,o4,o5=PD.get,PD.passes,PD.markChanged,PD.bump,PD.hold PD.get=function() return prof end PD.passes=function() return {} end PD.markChanged=function() end PD.bump=function() end PD.hold=function() end
Ne.hasRoom=function() return room end Ne.give=function(_,id) if not room then return false end table.insert(given,id) return "ninho" end
local ans={} local U=require(Sv.Lib.Util) U.allow=function() return true end
local N=require(RS.Shared.Net) local ev=N.event N.event=function(n) return {FireClient=function(_,_,k,d) if n=="FairBack" then table.insert(ans,{k,d}) end end,FireAllClients=function() end} end
local function last() return ans[#ans] and ans[#ans][2] or {} end
local st=R.stock(R.epoch(workspace:GetServerTimeNow())) local pr=R.price(st[1],1)
root.CFrame=CFrame.new(0,5,200) prof.coins=pr Q.request(fake,"ovo",1) t("longe não compra",#given==0 and prof.coins==pr)
root.CFrame=CFrame.new(info.stall) prof.coins=pr-1 Q.request(fake,"ovo",1) t("sem moeda não compra",#given==0 and prof.coins==pr-1 and last().ok==false)
prof.coins=pr+5 room=false Q.request(fake,"ovo",1) t("ninho cheio não cobra",#given==0 and prof.coins==pr+5)
room=true Q.request(fake,"ovo",1) t("compra certa: cobra e entrega",given[1]==st[1] and prof.coins==5,prof.coins)
for _,x in {0,4,1.5,0/0,"1",-1} do prof.coins=1e9 Q.request(fake,"ovo",x) end t("número torto é ignorado",#given==1 and prof.coins==1e9)
prof.coins=0 root.CFrame=CFrame.new(info.wheel) Q.request(fake,"roda") t("sem ficha não gira",last().ok==false and prof.fichas==0)
prof.fichas=3 room=false Q.request(fake,"roda") t("ninho cheio não gasta ficha",prof.fichas==3)
room=true local n0=#ans Q.request(fake,"roda") local sl=last().slice t("gira e cobra 2 fichas",last().ok==true and sl>=1 and sl<=10,sl) local f1=prof.fichas
 t("nada entregue enquanto a roda gira (C45)",f1==1 and #prof.pendente==1,f1.." "..#prof.pendente) Q.entrega(fake) t("pedir a entrega no meio do giro nao adianta",#prof.pendente==1)
 Q._busy[fake]=nil local a0=#ans Q.entrega(fake) f1=prof.fichas t("roda parou: entregue uma vez, com o lugar",#prof.pendente==0 and ans[a0+1][1]=="entrega" and ans[a0+1][2].onde~=nil) Q.entrega(fake) t("nao entrega duas vezes",prof.fichas==f1 and #ans==a0+1) Q._busy[fake]=os.clock()+9
local w=R.Wheel[sl] t("ficha certa depois do prêmio",f1==1+(w.kind=="ficha" and w.n or 0),f1)
local n1=#ans Q.request(fake,"roda") t("não gira duas ao mesmo tempo",#ans==n1 and prof.fichas==f1)
Q._busy[fake]=nil prof.fichas=R.pot("moringa3").cost root.CFrame=CFrame.new(info.pots.moringa3) Q.request(fake,"moringa","moringa3") t("quebra a Banguela",last().ok==true and prof.fichas==0,prof.fichas) prof.pendente={{kind="egg",n=1,egg=st[1]}} Q._busy[fake]=nil room=false Q.entrega(fake) t("sem vaga o ovo fica guardado",#prof.pendente==1) room=true Q.entrega(fake) t("abriu vaga: chega",#prof.pendente==0)
Q._busy[fake]=nil prof.fichas=99 Q.request(fake,"moringa","moringa9") Q.request(fake,"moringa",{}) t("moringa inventada é ignorada",prof.fichas==99)
local c={} for i=1,4000 do Q._busy[fake]=nil prof.pendente={} prof.fichas=9 Q.request(fake,"roda") if i==1 then root.CFrame=CFrame.new(info.wheel) else local s=last().slice c[s]=(c[s] or 0)+1 end end
local mi,ma=1e9,0 for i=1,10 do mi=math.min(mi,c[i] or 0) ma=math.max(ma,c[i] or 0) end t("fatias saem por igual",mi>320 and ma<480,mi.." a "..ma)
N.event=ev PD.get=o1
-- tela: o desenho para na fatia sorteada
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local CQ=require(Cl.Controllers.Quermesse)
local err=0 local rg=Random.new(3) local a=0 for i=1,2000 do local s=rg:NextInteger(1,10) a=CQ.target(a,s,rg:NextNumber(-11.8,11.8)) if CQ.sliceAt(a)~=s then err+=1 end a=a%360 end t("o bico para na fatia sorteada",err==0,err)
CQ.setup(m) for id,p in CQ._pots do local g,e=pcall(function() for i=1,200 do CQ._stepPot(p,i/20) end p.mood="treme" p.t0=10 for i=1,260 do CQ._stepPot(p,10+i/30) end end) t(id.." vive, quebra e volta",g and p.mood=="viva" and p.clay.Transparency==0,e or p.mood) end
print("TOTAL",ok,"falhas",bad)

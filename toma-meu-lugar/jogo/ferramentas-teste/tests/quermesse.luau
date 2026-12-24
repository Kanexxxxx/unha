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
for _,r in R.Rodas do local soma=0 for _,o in r.fatias do soma+=o.w end t("chances da "..r.id.." somam 100",soma==100,soma) end
for _,p in R.Pots do local soma=0 for _,o in p.odds do soma+=o.w end t("chances de "..p.id.." somam 100",soma==100,soma)
 local c={} local rg=Random.new(7) for i=1,40000 do local pr=R.draw(p.odds,rg:NextNumber()) c[pr.text]=(c[pr.text] or 0)+1 end
 local pior=0 for _,o in p.odds do pior=math.max(pior,math.abs(c[o.prize.text]/400-o.w)) end t("sorteio de "..p.id.." bate com a tela",pior<1,pior) end
-- mundo
local info=Q.info() t("arraial montado",info~=nil) local m=info.model
for _,n in {"Carroca","Cavalete_tacho","Cavalete_boi","Roda_tacho","Roda_boi","Moringa_moringa1","Moringa_moringa2","Moringa_moringa3","Fogueira","Vitrine"} do t("tem "..n,m:FindFirstChild(n)~=nil) end
t("três ovos expostos",#m.Vitrine:GetChildren()==3,#m.Vitrine:GetChildren())
local np=0 for _,d in m:GetDescendants() do if d:IsA("ProximityPrompt") then np+=1 end end t("seis botões de chegar perto",np==6,np)
-- nada do quintal atravessado
local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Exclude op.FilterDescendantsInstances={workspace.Terrain,m}
for _,n in {"Carroca","Cavalete_tacho","Cavalete_boi","Fogueira","Moringa_moringa3"} do local x=m[n] local p=if x:IsA("BasePart") then x else x.Bojo local hit={} for _,q in workspace:GetPartBoundsInBox(p.CFrame,p.Size*0.9,op) do if q.Transparency<1 then table.insert(hit,q:GetFullName()) end end t(n.." sem nada atravessado",#hit==0,hit[1]) end
-- pedidos: jogador de mentira
local PD=require(Sv.Systems.PlayerData) local Ne=require(Sv.Systems.Nests) local Ec=require(Sv.Systems.Economy)
local ch=Instance.new("Model") local root=Instance.new("Part") root.Name="HumanoidRootPart" root.Anchored=true root.Parent=ch ch.Parent=workspace
local prof={coins=0,force=1,pique=0,rebirths=0,fichas=0,stats={},album={},missions={},nest={},pendente={},gratis={}} local room=true local given={}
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
prof.coins=0 root.CFrame=CFrame.new(info.wheels.tacho) Q.request(fake,"roda","tacho") t("sem ficha não gira",last().ok==false and prof.fichas==0)
prof.fichas=3 room=false Q.request(fake,"roda","tacho") t("ninho cheio não gasta ficha",prof.fichas==3)
room=true local n0=#ans Q.request(fake,"roda","tacho") local sl=last().slice t("gira e cobra 2 fichas",last().ok==true and sl>=1 and sl<=10,sl) local f1=prof.fichas
 t("nada entregue enquanto a roda gira (C45)",f1==1 and #prof.pendente==1,f1.." "..#prof.pendente) Q.entrega(fake) t("pedir a entrega no meio do giro nao adianta",#prof.pendente==1)
 Q._busy[fake]=nil local a0=#ans Q.entrega(fake) f1=prof.fichas t("roda parou: entregue uma vez, com o lugar",#prof.pendente==0 and ans[a0+1][1]=="entrega" and ans[a0+1][2].onde~=nil) Q.entrega(fake) t("nao entrega duas vezes",prof.fichas==f1 and #ans==a0+1) Q._busy[fake]=os.clock()+9
local w=R.Rodas.tacho.fatias[sl].prize t("ficha certa depois do prêmio",f1==1+(w.kind=="ficha" and w.n or 0),f1)
local n1=#ans Q.request(fake,"roda","tacho") t("não gira duas ao mesmo tempo",#ans==n1 and prof.fichas==f1)
Q._busy[fake]=nil prof.fichas=R.pot("moringa3").cost root.CFrame=CFrame.new(info.pots.moringa3) Q.request(fake,"moringa","moringa3") t("quebra a Banguela",last().ok==true and prof.fichas==0,prof.fichas) prof.pendente={{kind="egg",n=1,egg=st[1]}} Q._busy[fake]=nil room=false Q.entrega(fake) t("sem vaga o ovo fica guardado",#prof.pendente==1) room=true Q.entrega(fake) t("abriu vaga: chega",#prof.pendente==0)
Q._busy[fake]=nil prof.fichas=99 Q.request(fake,"moringa","moringa9") Q.request(fake,"moringa",{}) t("moringa inventada é ignorada",prof.fichas==99)
-- giro de graça: a hora é do servidor, vale uma vez, e nunca vira pago sozinho
Q._busy[fake]=nil prof.pendente={} prof.fichas=5 prof.gratis={} root.CFrame=CFrame.new(info.wheels.tacho)
Q.request(fake,"roda","tacho:gratis") t("giro de graça não cobra",last().ok==true and last().gratis==true and prof.fichas==5 and prof.gratis.tacho~=nil,prof.fichas)
Q._busy[fake]=nil prof.pendente={} Q.request(fake,"roda","tacho:gratis") t("segundo giro de graça é recusado e não cobra",last().ok==false and prof.fichas==5 and #prof.pendente==0)
prof.gratis.tacho=os.time()-R.Rodas.tacho.espera+30 Q.request(fake,"roda","tacho:gratis") t("faltando meio minuto ainda não vale",last().ok==false)
prof.gratis.tacho=os.time()-R.Rodas.tacho.espera Q.request(fake,"roda","tacho:gratis") t("passadas 4 horas, vale",last().ok==true and prof.fichas==5)
Q._busy[fake]=nil prof.pendente={} Q.request(fake,"roda","boi:gratis") t("longe da roda do Boi não gira",last().ok==false)
root.CFrame=CFrame.new(info.wheels.boi) Q.request(fake,"roda","boi:gratis") t("sem renascer o Boi não gira",last().ok==false and #prof.pendente==0 and prof.gratis.boi==nil)
prof.rebirths=1 Q.request(fake,"roda","boi:gratis") t("renasceu: o Boi gira",last().ok==true and last().id=="boi" and #prof.pendente==1)
Q._busy[fake]=nil prof.pendente={} local n9=#ans for _,x in {"","boi:x","tacho:gratis:gratis","urso",7,{},"BOI"} do Q.request(fake,"roda",x) end Q.request(fake,"roda") t("pedido torto é ignorado",#ans==n9 and #prof.pendente==0)
for id,r in R.Rodas do root.CFrame=CFrame.new(info.wheels[id]) local c={} for i=1,6000 do Q._busy[fake]=nil prof.pendente={} prof.fichas=99 Q.request(fake,"roda",id) local s=last().slice c[s]=(c[s] or 0)+1 end
 local pior=0 for i,o in r.fatias do pior=math.max(pior,math.abs((c[i] or 0)/60-o.w)) end t(id..": o que sai bate com a chance da tela",pior<2,pior) end
N.event=ev PD.get=o1
-- tela: o desenho para na fatia sorteada
local Cl=game:GetService("StarterPlayer").StarterPlayerScripts.Client local CQ=require(Cl.Controllers.Quermesse) local W=require(Cl.Lib.Rodas) local rg=Random.new(3)
for id,r in R.Rodas do local mu=W.monta(m,id) t(id.." monta no cliente",mu~=nil and mu.disco~=nil and mu.cabeca~=nil) if mu then
 local err,fora,volta=0,0,0 local a=0 for i=1,600 do local s=rg:NextInteger(1,#r.fatias) local g={de=a,ate=W.alvo(r,a,s,rg:NextNumber(-1,1)),t0=0,slice=s,meu=true} if g.ate-g.de<W.VOLTAS*360 or g.ate-g.de>(W.VOLTAS+1)*360 then volta+=1 end
  for u=W.para(r),r.tempo+3,0.05 do if R.sob(r,W.giroEm(r,g,u))~=s then err+=1 end end a=g.ate%360 end
 t(id..": o ponteiro para na fatia sorteada e o balanço não sai dela",err==0,err) t(id..": dá as voltas certas",volta==0,volta)
 local salto=0 mu.gira={de=0,ate=W.alvo(r,0,3,0),t0=0,slice=3,meu=true} local ant,antg=nil,nil for u=0,r.tempo+2,1/60 do W.move(mu,u,u) local c=W.camera(r,u,u) if ant then salto=math.max(salto,(c.Position-ant).Magnitude) end ant=c.Position if antg and u>W.para(r)+0.1 and math.abs(mu.giro-antg)>1 then salto=99 end antg=mu.giro local p,k=W.premioEm(r,u,W.pescocoLocal(mu,u,u)) if p and (p.Position~=p.Position or k<0 or k>1.2) then salto=98 end end t(id..": câmera e disco sem tranco",salto<1.2,salto) mu.gira=nil W.move(mu,nil,3)
 t(id..": prêmio aparece antes da entrega e o disco para antes do prêmio",W.para(r)<W.sai(r) and W.sai(r)<=r.tempo) end end
CQ.setup(m) for id,p in CQ._pots do local g,e=pcall(function() for i=1,200 do CQ._stepPot(p,i/20) end p.mood="treme" p.t0=10 for i=1,260 do CQ._stepPot(p,10+i/30) end end) t(id.." vive, quebra e volta",g and p.mood=="viva" and p.clay.Transparency==0,e or p.mood) end
print("TOTAL",ok,"falhas",bad)

-- C59, X01, X04, C58: compra da luva, soco que conta, números com ponto
local RS=game:GetService("ReplicatedStorage") local Sv=game.ServerScriptService.Server
local ok,bad=0,0
local function t(n,c,x) if c then ok+=1 print("PASSOU",n) else bad+=1 print("FALHOU",n,x) end end
require(RS.Shared.Net).init()
local F=require(RS.Shared.Formula)
for n,s in {[0]="0",[7]="7",[999]="999",[1000]="1.000",[109432]="109.432",[1234567]="1.234.567"} do t("pontos "..s,F.pontos(n)==s,F.pontos(n)) end
t("negativo",F.pontos(-1500)=="-1.500",F.pontos(-1500))
t("placar mostra o +16",F.placar(109432)~=F.placar(109448),F.placar(109448))
t("placar curto em milhão",F.placar(2500000)=="2,5M",F.placar(2500000))
for _,name in {"PlayerData","Economy","World","Nests","Viagem","Achados"} do local m=require(Sv.Systems[name]) if m.init then local g,e=pcall(m.init) t("init "..name,g,e) end end
local Ilhas=require(RS.Shared.Ilhas) local PD=require(Sv.Systems.PlayerData) local V=require(Sv.Systems.Viagem) local Ec=require(Sv.Systems.Economy)
local prof={coins=999999,force=1,pique=0,rebirths=0,fichas=0,stats={},album={},islands={},missions={},nest={},bag={},depois={},pendente={}}
local avisos={}
PD.get=function() return prof end PD.markChanged=function() end Ec.notify=function(_,tx) table.insert(avisos,tx) end
local eu={UserId=1,Name="Ana_Lua",GetAttribute=function() end,SetAttribute=function() end}
local i=Ilhas.get("panelao")
t("faltando 1 moeda não libera",V.unlock(eu,i)==false and prof.coins==999999,prof.coins) t("diz quanto falta",avisos[1] and avisos[1]:find("1 moeda")~=nil,avisos[1])
prof.coins=1000000 local g,r=pcall(V.unlock,eu,i) t("com 1000000 libera e desconta uma vez",g and r and prof.coins==0 and prof.islands.panelao,tostring(r)..prof.coins)
prof.coins=9000000 pcall(V.unlock,eu,i) t("não cobra duas vezes",prof.coins==9000000,prof.coins)
-- botões das luvas
local n=0 for _,d in workspace.Ilhas:GetDescendants() do if d:IsA("ProximityPrompt") and d.Name=="Liberar" then n+=1 t("luva "..tostring(d:GetAttribute("Ilha")),d.HoldDuration==0 and Ilhas.get(d:GetAttribute("Ilha"))~=nil and d.MaxActivationDistance>=20) end end t("quatro luvas pagas",n==4,n)
-- soco conta em cada tipo de alvo do mundo
local cont=0 Ec.progress=function(_,s,q) if s=="hit" then cont+=(q or 1) end end Ec.addCoins=function(_,q) return q end Ec.addForce=function() end Ec.addFicha=function() end
local Ach=require(Sv.Systems.Achados) local tipos,falhou={},{}
for _,l in {require(Sv.World.Arquipelago).props,require(Sv.World.Plantio).props} do for _,pr in l do local nome=pr.model.Name if not tipos[nome] then local c0=cont
 local de=Vector3.new(pr.at.X,pr.at.Y,pr.at.Z)+Vector3.new(0,0,(pr.r or 1)+1.6) local g2,r2=pcall(Ach.soco,eu,de,Vector3.new(0,0,-1)) if g2 and r2 then tipos[nome]=true if cont~=c0+1 then table.insert(falhou,nome) end elseif not g2 then table.insert(falhou,nome..tostring(r2)) end end end end
local q=0 for _ in tipos do q+=1 end t("todo soco em alvo do mundo conta 1",#falhou==0,falhou[1]) t("muitos tipos de alvo",q>20,q) print("tipos de alvo",q)
local c0=cont Ach.soco(eu,Vector3.new(0,900,0),Vector3.new(0,0,-1)) t("soco no vento não conta",cont==c0)
print("TOTAL",ok,"passou",bad,"falhou")

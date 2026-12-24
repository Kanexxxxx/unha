local RS=game:GetService("ReplicatedStorage") local F=require(RS.Shared.Formula) local Cf=require(RS.Shared.Config)
local R=require(game:GetService("StarterPlayer").StarterPlayerScripts.Client.Controllers.Renascer)
local ok,f=0,0 local function t(n,c,x) if c then ok+=1 else f+=1 print("FALHOU",n,x) end end
local function v(r,co) return {rebirths=r,coins=co,force=152340.6,pique=16700,passes={},nestLevel=2,slotCount=F.slotCount(r,{},2),rebirthCost=F.rebirthCost(r),album={a=1,b=2}} :: any end
for r=0,Cf.Rebirth.MaxRebirths-1 do local c=F.rebirthCost(r) local a=R.conta(v(r,c*2)) t("sobra "..r,string.find(a.aviso,"sobram")~=nil,a.aviso) t("falta "..r,string.find(R.conta(v(r,c*0.5)).aviso,"Faltam")~=nil) t("certo "..r,R.conta(v(r,c)).aviso=="Bem na conta!") t("rende mais "..r,a.mforca~=a.mforca2 and a.mpique~=a.mpique2 and a.mmoedas~=a.mmoedas2) end
local a=R.conta(v(0,9000000)) t("pique aparece",a.pique=="16.700",a.pique) t("forca",a.forca=="152.340",a.forca) t("moedas",a.moedas=="9.000.000",a.moedas) t("x forca",a.mforca=="×1" and a.mforca2=="×1,5",a.mforca2) t("x pique",a.mpique2=="×1,25",a.mpique2) t("x moedas",a.mmoedas2=="×1,25",a.mmoedas2)
t("no maximo",string.find(R.conta(v(Cf.Rebirth.MaxRebirths,1)).aviso,"tudo")~=nil)
print("TOTAL",ok+f,"falhas",f)

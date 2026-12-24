-- P06: a Gruta do Eco com gente de mentira e relógio de mentira
local RS=game:GetService("ReplicatedStorage") local SSS=game:GetService("ServerScriptService")
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 if bad<40 then print("FALHOU",n,x) end end end
local N=require(RS.Shared.Net) N.init() require(SSS.Server.Systems.World).init()
local ev={} N.event=function(n) return {OnServerEvent={Connect=function() end},FireClient=function(_,p,k,d) table.insert(ev,{k=k,d=d,p=p}) end,FireAllClients=function(_,k,d) table.insert(ev,{k=k,d=d}) end} end
local function viu(k) for i=#ev,1,-1 do if ev[i].k=="marco" and ev[i].d.k==k then return ev[i].d end end return nil end
local Sv=SSS.Server.Systems local PD=require(Sv.PlayerData) local Ec=require(Sv.Economy) local Vi=require(Sv.Viagem) local Ne=require(Sv.Nests) local Mo=require(Sv.Moradores) local Ma=require(RS.Shared.Marcos) local M=require(Sv.Marcos) local Cb=require(RS.Shared.Config) local Co=require(RS.Shared.Continente)
local perf={} PD.get=function(p) return perf[p] end PD.markChanged=function() end PD.passes=function() return {} end
local tombo=0 local vel=nil Vi.knock=function(p,_,v) tombo+=1 vel=v end local mao=false Ne.isCarrying=function() return mao end
local hora,rel,dia=100000,500,1.8e9 M._agora=function() return hora end M._rel=function() return rel end M._data=function() return dia end
local gente={} M._gente=function() return gente end
local function pessoa(i) local ch=Instance.new("Model") local r=Instance.new("Part") r.Size=Vector3.new(1.4,1.4,.7) r.Anchored=true r.Name="HumanoidRootPart" r.Parent=ch local h=Instance.new("Humanoid") h.Parent=ch ch.PrimaryPart=r ch.Parent=workspace
 local a={} local g={UserId=i,DisplayName="P"..i,Name="P"..i,Parent=game,Character=ch,root=r} perf[g]={coins=0,force=1,pique=0,rebirths=0,fichas=0,stats={},owned={},marcos={}} function g.GetAttribute(_,k) return a[k] end function g.SetAttribute(_,k,v) a[k]=v end table.insert(gente,g) return g end
require(SSS.Server.Lib.Util).allow=function() return true end
local G=require(RS.Shared.Gruta) local g=pessoa(1) local p=perf[g] local h=pessoa(2)
local function em(q,v) q.root.CFrame=Ma.frame(Ma.get("gruta"))*CFrame.new(v) end
local function soco(q) table.clear(ev) M.soco(q,q.root) return ev end
local OV=G.OVO+Vector3.new(6,3,0) local NI={} for i,n in G.NICHOS do NI[i]=n+Vector3.new(0,3,-4) end
em(g,Vector3.new(0,3,-6)) soco(g) t("fora da gruta é soco normal",#ev==0 and M._explora(g)==nil)
em(g,OV) soco(g) t("eco responde",viu("responde") and viu("responde").n>=1 and viu("responde").n<=3) t("luz para todos",viu("luz") and viu("luz").userId==1)
-- honesto: pergunta, vai, acerta tres; ovo; paga uma vez
local function honesto(q) for i=1,3 do em(q,OV) soco(q) local r=viu("responde") if not r then return false,"sem resposta "..i end rel+=6 em(q,NI[r.n]) soco(q) local c=viu("certo") if not c or c.certos~=i then return false,"não acertou "..i end rel+=6 end em(q,OV) local c0=perf[q].coins soco(q) return viu("abre")~=nil,perf[q].coins-c0 end
local a,b=honesto(g) t("caminho honesto abre o ovo",a,b) t("paga",type(b)=="number" and b>0,b) print("GRUTA paga",b,"fichas",p.fichas) t("ficha",p.fichas==1)
local a2,b2=honesto(g) t("logo depois abre sem pagar",a2 and b2==0,b2)
-- não dá para abrir o ovo sem os tres
em(h,OV) soco(h) t("ovo fechado não abre",viu("abre")==nil)
-- errar o tunel: revoada, zera, tempo de voo
local e=M._explora(h) local errado=e.tunel%3+1 e.certos=2 em(h,NI[errado]) soco(h) t("errado leva embora",viu("leva") and viu("leva").motivo=="errado" and M._explora(h).certos==0) soco(h) t("voando não faz nada",viu("certo")==nil and viu("leva")==nil) rel+=7
-- barulho: cinco rapidos acordam; devagar nunca
em(h,OV) local n=0 for i=1,12 do soco(h) n+=1 rel+=.45 if viu("leva") then break end end t("bater sem parar acorda",viu("leva") and viu("leva").motivo=="barulho" and n>=5 and n<=8,n) rel+=7 M._explora(h).barulho=0
local acordou=false for i=1,40 do soco(h) rel+=2.4 if viu("leva") then acordou=true end end t("com calma ninguém acorda",not acordou)
-- cada um tem o seu tunel; nunca tres iguais seguidos
local seq={} for i=1,300 do local x=M._explora(g) x.certos=0 x.foge=0 em(g,NI[x.tunel]) table.insert(seq,x.tunel) soco(g) rel+=4 end local cont={0,0,0} for i,x in seq do cont[x]+=1 if i>2 then t("três iguais seguidos",not(seq[i-1]==x and seq[i-2]==x)) end end for i=1,3 do t("túneis equilibrados",cont[i]>70 and cont[i]<130,cont[i]) end
-- chute: quem não escuta quase nunca abre
local r=Random.new(3) local abriu=0 for k=1,3000 do local x=M._explora(g) x.certos=0 local bom=true for i=1,3 do if r:NextInteger(1,3)~=x.tunel then bom=false break end x.foge=0 em(g,NI[x.tunel]) soco(g) rel+=4 end if bom then abriu+=1 end end print("GRUTA chutando abre",abriu/3000) t("chutar é ruim",abriu/3000<.08)
-- fora de alcance do cristal dentro do nicho: é só barulho
local x=M._explora(g) x.certos=0 x.barulho=0 em(g,G.NICHOS[1]+Vector3.new(9,3,0)) soco(g) t("longe do cristal",viu("certo")==nil and viu("leva")==nil)
-- foi embora: zera
em(g,Vector3.new(0,3,-60)) rel+=10 M._gruta() t("saiu, zera",M._explora(g)==nil and viu("zera")~=nil)
-- chega de costas para a parede: por fora da serra não vale
em(g,Vector3.new(0,60,69)) soco(g) t("em cima da serra não conta",M._explora(g)==nil)
print("TOTAL",ok+bad,"falhas",bad)

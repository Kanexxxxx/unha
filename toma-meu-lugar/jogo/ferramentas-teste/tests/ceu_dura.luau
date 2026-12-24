-- X11: quanto dura cada evento, de quanto em quanto tempo vem, e se foi avisado antes
local Ceu=require(game.ReplicatedStorage.Shared.Ceu)
local ok,bad=0,0 local function t(n,c,x) if c then ok+=1 else bad+=1 print("FALHOU",n,x) end end
local T0=1766600000 local HORAS=30
local ini,durs,vez={}, {}, {}
local antes=nil
for s=0,HORAS*3600,1 do local on=Ceu.eventsNow(T0+s)
 if antes then for id,v in on do
  if v and not antes[id] then ini[id]=s vez[id]=(vez[id] or 0)+1
   if Ceu.vem and s>60 then t("avisado "..id,table.find(Ceu.vem(T0+s-Ceu.AVISO+1),id)~=nil,s) end
  elseif antes[id] and not v and ini[id] then durs[id]=durs[id] or {} table.insert(durs[id],s-ini[id]) end end end
 antes=on end
for id,d in durs do table.sort(d) local curtos=0 for _,x in d do if x<60 then curtos+=1 end end
 print("EVENTO",id,"vezes por hora",math.round(vez[id]/HORAS*10)/10,"menor",d[1],"meio",d[#d//2+1],"maior",d[#d],"com menos de 1 min",curtos)
 t("dura o bastante "..id,d[1]>=60,d[1]) end
print("TOTAL",ok+bad,"falhas",bad)

# Gera shared/Cascas.luau: a pintura da casca quebrada e a cor dos cacos de cada ovo (cascas.py + upimg.py antes).
import json
i=json.load(open('ids_img.json')); c=json.load(open('cascas_cor.json'))
L=['--!strict','-- GERADO por ferramentas-teste/esculpir/gen_cascas.py. A casca quebrada de cada ovo: pintura do topo, da base e a cor dos cacos.','','export type Casca = { topo: string, base: string, cor: Color3 }','local Cascas: { [string]: Casca } = {']
L+=['\t%s = { topo = "rbxassetid://%s", base = "rbxassetid://%s", cor = Color3.fromRGB(%d, %d, %d) },'%(k,i['cq_%s_topo'%k],i['cq_%s_base'%k],*v) for k,v in c.items()]
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Cascas.luau','w').write('\n'.join(L+['}','return Cascas',''])); 
P='../render/imgs.json'; m=json.load(open(P)); m.update({str(v):k+'.png' for k,v in i.items() if k[:3]=='cq_' or k in('furo','luzmole')}); json.dump(m,open(P,'w')); print(len(c))

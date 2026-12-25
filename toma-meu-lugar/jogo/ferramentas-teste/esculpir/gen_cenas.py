# Gera shared/Cenarios.luau (o lugar onde cada bicho nasce) a partir de ids_img.json. Também ensina o renderizador de fotos.
import json
ids=json.load(open('ids_img.json')); ks=sorted(k[3:] for k in ids if k.startswith('fd_'))
L=['--!strict','-- GERADO por ferramentas-teste/fundos (gen_cenas.py). O cenário de cada Treco: um lugar pintado só para ele.',
'-- 1024 x 512. fundo = a paisagem inteira; frente = o que passa na frente dele (transparente), para dar profundidade.',
'-- O bicho pisa em PE; o documento cai na metade direita, que foi pintada mais calma de propósito.','',
'export type Cenario = { fundo: string, frente: string }','local Cenarios = {}','Cenarios.W, Cenarios.H = 1024, 512','Cenarios.PE = Vector2.new(318, 381)','',
'local C: { [string]: Cenario } = {']
L+=['\t%s = { fundo = "rbxassetid://%s", frente = "rbxassetid://%s" },'%(k,ids['fd_'+k],ids['fr_'+k]) for k in ks]
L+=['}','function Cenarios.get(id: string): Cenario?','\treturn C[id]','end','','return Cenarios','']
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Cenarios.luau','w').write('\n'.join(L))
P='../render/imgs.json'; m=json.load(open(P))
for k,v in ids.items():
    if k[:3] in ('fd_','fr_'): m[str(v)]=k+'.png'
json.dump(m,open(P,'w')); print(len(ks))

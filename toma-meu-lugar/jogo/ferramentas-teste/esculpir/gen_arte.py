# Gera shared/Arte.luau (peças pintadas do álbum, da estante e da ficha) a partir de ids_img.json, e ensina o renderizador de fotos.
import json
ids=json.load(open('ids_img.json')); ks=sorted(k for k in ids if k[:3] in('ca_','mg_','ef_','pg_','mo_','es_','al_','fi_','ce_','rk_','ch_','rl_','vd_','nf_','gl_','rn_','dz_','cp_','av_') or k in('ui_rodaboi','gente_mapa'))
L=['--!strict','-- GERADO por ferramentas-teste/album/gen_arte.py. Peças pintadas das telas: páginas do álbum (pg), molduras por raridade (mo),','-- estante da mochila (es), livro (al) e ficha (fi).','','local Arte = {']
L+=['\t%s = "rbxassetid://%s",'%(k,ids[k]) for k in ks]+['}','','return Arte','']
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Arte.luau','w').write('\n'.join(L))
P='../render/imgs.json'; m=json.load(open(P)); m.update({str(ids[k]):k+'.png' for k in ks}); json.dump(m,open(P,'w')); print(len(ks))

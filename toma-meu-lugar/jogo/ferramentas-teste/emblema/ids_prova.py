# ids de mentira para fotografar antes de enviar; com --real usa os números de verdade (mesh/ids_img.json)
import json,glob,os,sys
S='/tmp/claude-0/s/139897283381/scratchpad/'; real='--real' in sys.argv; P=S+'render/imgs.json'; d=json.load(open(P)); d={k:v for k,v in d.items() if not k.startswith('90000')}
R=json.load(open(S+'mesh/ids_img.json')) if real else {}; n=9000001; m={}
for f in sorted(glob.glob(S+'render/emblema/out/*.png')):
    k=os.path.basename(f)[:-4]; m[k]=R[k] if real else n; d[str(m[k])]='../../render/emblema/out/'+k+'.png'; n+=1
json.dump(d,open(P,'w')); au=sorted({k.split('_')[1] for k in m if k[:3]=='em_'})
L=['--!strict','-- GERADO por ferramentas-teste/emblema/ids_prova.py. Desenhos nossos: linha de neon das auras (desenha.js) e energia (energia.py).','local F: { [string]: { c1: string, c2: string, e1: string, e2: string } } = {']
for a in au: L.append('\t%s = { %s },'%(a,', '.join('%s = "rbxassetid://%s"'%(q,m['em_%s_%s'%(a,q)]) for q in('c1','c2','e1','e2'))))
L+=['}','local E: { [string]: string } = {']+['\t%s = "rbxassetid://%s",'%(k[3:],m[k]) for k in sorted(m) if k[:3]=='fl_']+['}','return { list = F, energia = E }','']
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Fulgores.luau','w').write('\n'.join(L)); print(len(m),'figuras')

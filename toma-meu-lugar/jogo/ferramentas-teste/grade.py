# grade.py nome linhas colunas [passo] : junta fotos de cada célula do scene_broto numa folha
import json,subprocess,sys,math
from PIL import Image
n,r,c=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); p=float(sys.argv[4]) if len(sys.argv)>4 else 9
v={f'g_{n}_{i}_{j}':[j*p+1.5,4.6,i*p-13,j*p,3.1,i*p,34] for i in range(r) for j in range(c)}
# cada foto vê só a sua linha: as de trás somem na névoa? não; por isso recorta as peças por linha
d=json.load(open(f'i_{n}.json')); procs=[]
for i in range(r):
    e=dict(d); e['parts']=[q for q in d['parts'] if abs((q.get('cf') or q.get('c'))[2]-i*p)<p/2]; json.dump(e,open(f'i_{n}_r{i}.json','w'))
    procs.append(subprocess.Popen(['node','shoot.js',f'i_{n}_r{i}.json',json.dumps({k:x for k,x in v.items() if k.startswith(f'g_{n}_{i}_')}),'shots4','420','420']))
    if len(procs)%4==0: [q.wait() for q in procs]
[q.wait() for q in procs]
W=Image.new('RGB',(c*420,r*420))
for i in range(r):
    for j in range(c): W.paste(Image.open(f'shots4/g_{n}_{i}_{j}.png'),(j*420,i*420))
W.save(f'shots4/folha_{n}.png')

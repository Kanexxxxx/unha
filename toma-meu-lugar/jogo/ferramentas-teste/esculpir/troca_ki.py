# põe no jogo só as linhas ki_ novas, sem mexer nas dos bichos (enquanto o forno deles não termina)
import re,json,numpy as np
p='/home/user/unha/toma-meu-lugar/jogo/src/server/World/TrecoMeshIds.luau'; s=open(p).read()
i=json.load(open('out/info_ki3.json')); ids=json.load(open('ids.json')); v=lambda a:' '.join('%.3f'%x for x in a)
s=re.sub(r'(?m)^ki_\S+_[fmcot] .*\n','',s); L=[]
for k in sorted(i):
    mn,mx=np.array(i[k]['min']),np.array(i[k]['max']); L.append('%s %d 0 0 %s %s'%(k,ids[k]['model'],v(mx-mn),v((mx+mn)/2)))
open(p,'w').write(s.replace('local DADOS = [[\n','local DADOS = [[\n'+'\n'.join(L)+'\n',1)); print(len(L))

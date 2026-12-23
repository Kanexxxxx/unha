# mede a cabeça de cada bicho: olhos (gravados do desenho) e topo (da malha)
import sys, json, glob, numpy as np, trimesh, re, os
import chars; A=dict(chars.C)
import chars2; A.update(chars2.C)
import chars3; A.update(chars3.C)
rec={}
cur=[None]
def wrap(mod):
    if hasattr(mod,'eye'):
        o=mod.eye
        def e(S,p,n,d,*a,**k): rec.setdefault(cur[0],[]).append((list(map(float,p)),float(d))); return o(S,p,n,d,*a,**k)
        mod.eye=e
for m in (chars,chars2,chars3): wrap(m)
s=open('/home/user/unha/toma-meu-lugar/jogo/src/server/World/TrecoMeshIds.luau').read()
ids=[k for k in re.findall(r'M.list\["([^"]+)"\]',s) if not k.startswith(('ilha','ovo','casca','racha','ac_')) and '__' not in k and k!='gamba_head']
out={}
for k in ids:
    cur[0]=k
    fn=A.get(k)
    try: fn()
    except Exception as ex: print(k,'ERRO',ex)
    V=[]
    for f in glob.glob('out/%s.glb'%k): V.append(trimesh.load(f,force='mesh').vertices)
    V=np.vstack(V); 
    es=rec.get(k,[])
    ey=np.mean([p for p,_ in es],axis=0) if es else None
    out[k]={'eyes':es,'bb':[V.min(0).tolist(),V.max(0).tolist()]}
    print(k, 'olhos',len(es), None if ey is None else np.round(ey,2), 'bb', np.round(V.min(0),1), np.round(V.max(0),1), flush=True)
json.dump(out,open('cabecas.json','w'))

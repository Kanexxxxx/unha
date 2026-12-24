import json,numpy as np,trimesh
D=json.load(open('cabecas.json')); man={'boitata':((0,3.3,-1.6),.55),'gatochoque':((0,3.2,-1.0),.55),'ventilador':((0,3.0,-1.7),.5)}
fix={}
try: fix=json.load(open('cabecas_fix.json'))
except Exception: pass
O={}
for k,d in D.items():
    m=trimesh.load('out/%s.glb'%k,force='mesh'); V=m.vertices
    if d['eyes']:
        P=np.array([p for p,_ in d['eyes'][:2]]); e=P.mean(0); gap=abs(P[0,0]-P[-1,0])/2
        if len(d['eyes'])>1 and gap<.1: gap=.5
        de=np.mean([q for _,q in d['eyes'][:2]])
    else: e,gap=man[k]; e=np.array(e,float); de=.7
    # raio que desce: alturas do topo da cabeça em volta do eixo dos olhos
    best=None
    for dz in np.arange(.2,2.4,.2):
        z=e[2]+dz; q=V[(np.abs(V[:,0]-e[0])<.35)&(np.abs(V[:,2]-z)<.25)&(V[:,1]>e[1])]
        if len(q): y=q[:,1].max(); 
        else: continue
        if best is None or y>best[0]+.05: best=(y,z)
    top=best or (d['bb'][1][1],0)
    y,z=top
    ring=V[(np.abs(V[:,1]-(y-.45))<.18)&(np.abs(V[:,2]-z)<1.6)&(np.abs(V[:,0]-e[0])<2)]
    r=float(np.clip(np.percentile(np.abs(ring[:,0]-e[0]),88) if len(ring) else 1,.5,1.35))
    o=dict(top=[float(e[0]),float(y),float(z)],r=r,eye=[float(x) for x in e],gap=float(max(gap,.25)),d=float(de))
    o.update(fix.get(k,{})); O[k]=o
json.dump(O,open('cabecas_final.json','w'),indent=0)
L=['--!strict','-- GERADO por ferramentas-teste/esculpir/cabecas2.py: onde fica a cabeça de cada bicho (tamanho 1, cara para -Z).','-- top = onde o chapéu assenta; r = largura da cabeça ali; eye = meio dos olhos; gap = metade da distância entre eles.','return {']
for k,o in sorted(O.items()): L.append('\t%s = { top = Vector3.new(%.2f, %.2f, %.2f), r = %.2f, eye = Vector3.new(%.2f, %.2f, %.2f), gap = %.2f },'%(k,*o['top'],o['r'],*o['eye'],o['gap']))
L.append('} :: { [string]: { top: Vector3, r: number, eye: Vector3, gap: number } }'); open('Cabecas.luau','w').write('\n'.join(L)+'\n')

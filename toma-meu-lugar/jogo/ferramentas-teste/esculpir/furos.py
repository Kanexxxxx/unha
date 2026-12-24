# furo na malha: aresta que só tem triângulo de um lado (depois de juntar os pontos iguais)
import trimesh,glob,numpy as np,os,sys
r=[]
for f in sorted(glob.glob((sys.argv[1] if sys.argv[1:] else 'vivo/p')+'/*.glb')):
    m=trimesh.load(f,force='mesh',process=False); q=np.round(m.vertices*2000).astype(np.int64); _,inv=np.unique(q,axis=0,return_inverse=True); F=inv.ravel()[m.faces]; v=np.zeros((inv.max()+1,3)); v[inv.ravel()]=m.vertices
    e=np.sort(np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,0]]]),1); e=e[e[:,0]!=e[:,1]]; u,c=np.unique(e,axis=0,return_counts=True); b=u[c==1]; L=np.linalg.norm(v[b[:,0]]-v[b[:,1]],axis=1).sum() if len(b) else 0
    if L>.05: r.append((round(float(L),2),len(b),os.path.basename(f)[:-4]))
r.sort(reverse=True); print(len(r),r)

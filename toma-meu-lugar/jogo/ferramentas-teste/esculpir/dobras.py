# conta triângulo dobrado (normal ao contrário dos vizinhos) em cada peça
import trimesh,glob,numpy as np,os,sys
for d in sys.argv[1:]:
    r=[]
    for f in sorted(glob.glob(d+'/*.glb')):
        m=trimesh.load(f,force='mesh',process=False); q=np.round(m.vertices*2000).astype(np.int64); _,inv=np.unique(q,axis=0,return_inverse=True); g=trimesh.Trimesh(np.zeros((inv.max()+1,3)),inv.ravel()[m.faces],process=False)
        v=np.zeros((inv.max()+1,3)); v[inv.ravel()]=m.vertices; g=trimesh.Trimesh(v,inv.ravel()[m.faces],process=False); a=g.face_adjacency_angles; k=(a>2.2).sum(); s=(g.area_faces<1e-7).sum(); r.append((k,s,len(m.faces),os.path.basename(f)[:-4]))
    r.sort(reverse=True); print(d,sum(x[0] for x in r),r[:14])

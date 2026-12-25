# magro.py <nome> <alvo>: reduz triângulos de out/<nome>.glb mantendo a MESMA textura e os mesmos UVs; grava em ../leve/<nome>.glb
import sys,os; sys.path.append('/tmp/claude-0/s/139897283381/scratchpad/tools/py')
import numpy as np,trimesh,pymeshlab,tempfile
from trimesh.visual import TextureVisuals
nm,alvo=sys.argv[1],int(sys.argv[2]); S='/tmp/claude-0/s/139897283381/scratchpad/'
sc=trimesh.load(S+f'mesh/out/{nm}.glb',process=False); m=list(sc.geometry.values())[0] if hasattr(sc,'geometry') else sc
V=np.asarray(m.vertices); F=np.asarray(m.faces); uv=np.asarray(m.visual.uv); mat=m.visual.material
folha=None
if alvo<0: # árvore: só tronco e frutas emagrecem (alvo = -porcentagem); as folhas passam iguaizinhas, com as normais delas
    from trimesh.graph import connected_components
    P0,i0=np.unique(np.round(V,4),axis=0,return_inverse=True); F0=i0.reshape(-1)[F]
    cc=connected_components(trimesh.Trimesh(P0,F0,process=False).face_adjacency,nodes=np.arange(len(F)),min_len=1)
    g=np.zeros(len(F),bool)
    for c in cc:
        if len(c)>=100: g[c]=True
    N=np.asarray(m.vertex_normals); folha=(V,N,uv,F[~g]); F=F[g]; alvo=int(len(F)*-alvo/100)
P,inv=np.unique(np.round(V,5),axis=0,return_inverse=True); inv=inv.reshape(-1)
d=tempfile.mkdtemp(); 
open(d+'/a.mtl','w').write('newmtl m\nmap_Kd t.png\n')
im=mat.baseColorTexture if hasattr(mat,'baseColorTexture') else mat.image
im.convert('RGB').resize((64,64)).save(d+'/t.png')
with open(d+'/a.obj','w') as f:
    f.write('mtllib a.mtl\nusemtl m\n'); f.write(''.join('v %.6f %.6f %.6f\n'%tuple(p) for p in P)); f.write(''.join('vt %.7f %.7f\n'%tuple(p) for p in uv))
    f.write(''.join('f '+' '.join(f'{inv[i]+1}/{i+1}' for i in t)+'\n' for t in F if len({inv[i] for i in t})==3))
ms=pymeshlab.MeshSet(verbose=False); ms.load_new_mesh(d+'/a.obj')
ms.apply_filter('meshing_decimation_quadric_edge_collapse_with_texture',targetfacenum=alvo,qualitythr=.35,extratcoordw=1.2,preserveboundary=True,boundaryweight=2,optimalplacement=True,preservenormal=True,planarquadric=False)
q=ms.current_mesh(); v=q.vertex_matrix(); f=q.face_matrix(); w=q.wedge_tex_coord_matrix().reshape(-1,3,2)
k=np.concatenate([f.reshape(-1,1).astype(float),np.round(w.reshape(-1,2),6)],1); u,i2=np.unique(k,axis=0,return_inverse=True); i2=i2.reshape(-1)
o=trimesh.Trimesh(v[u[:,0].astype(int)],i2.reshape(-1,3),process=False); 
# normais suaves pela posição (o corte do UV não pode virar risco na peça)
g=trimesh.Trimesh(v,f,process=False); o.visual=TextureVisuals(uv=u[:,1:],material=mat); o._cache.cache.pop('vertex_normals',None); o.vertex_normals=g.vertex_normals[u[:,0].astype(int)]
tris=len(f)
if folha is not None:
    v2,n2,t2,f2=folha; us=np.unique(f2); mp=-np.ones(len(v2),int); mp[us]=np.arange(len(us)); no=len(o.vertices)
    VV=np.concatenate([o.vertices,v2[us]]); NN=np.concatenate([o.vertex_normals,n2[us]]); TT=np.concatenate([o.visual.uv,t2[us]]); FF=np.concatenate([o.faces,mp[f2]+no])
    o=trimesh.Trimesh(VV,FF,process=False,vertex_normals=NN); o.visual=TextureVisuals(uv=TT,material=mat); tris=len(FF)
o.export(S+f'leve/{nm}.glb',include_normals=True)
b0,b1=m.bounds,o.bounds; print(nm,len(m.faces),'->',tris,'caixa',float(np.abs(b0-b1).max().round(3)))

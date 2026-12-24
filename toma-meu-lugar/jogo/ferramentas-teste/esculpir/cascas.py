# Pinta a casca quebrada (topo e base) com o desenho de cada ovo: cada ponto do lado de fora da casca busca a cor do ovo
# na mesma direção; dentro e na beirada fica o branco de casca. Uso: python3 cascas.py -> ../render/album/out/cq_<ovo>_topo.png
import json,re,sys,numpy as np,trimesh
from PIL import Image,ImageFilter
from scipy.spatial import cKDTree
from concurrent.futures import ProcessPoolExecutor
O='../render/album/out/'; R=512
ids=re.findall(r'\{ id = "(\w+)", name = "Ovo',open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Ovos.luau').read())
def carrega(n):
    m=trimesh.load('out/%s.glb'%n,process=False,force='mesh'); mt=m.visual.material
    im=getattr(mt,'baseColorTexture',None) or getattr(mt,'image',None)
    return m,np.asarray(im.convert('RGB'),float)
def cor(tex,uv):
    h,w=tex.shape[:2]; return tex[np.clip(((1-uv[:,1])%1*h).astype(int),0,h-1),np.clip((uv[:,0]%1*w).astype(int),0,w-1)]
def direc(p,c,e): d=(p-c)/e; return d/np.linalg.norm(d,axis=1,keepdims=True)
def mapa(n):  # texel -> posição e normal
    m,tex=carrega(n); uv=np.array(m.visual.uv); uv=np.c_[uv[:,0],1-uv[:,1]]; pos=np.full((R,R,3),np.nan); nor=np.zeros((R,R,3))
    for f in m.faces:
        t=uv[f]*R; lo=np.floor(t.min(0)-1).astype(int).clip(0,R-1); hi=np.ceil(t.max(0)+1).astype(int).clip(0,R-1)
        X,Y=np.meshgrid(np.arange(lo[0],hi[0]+1),np.arange(lo[1],hi[1]+1)); P=np.c_[X.ravel()+.5,Y.ravel()+.5]
        a,b,c=t; d=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
        if abs(d)<1e-9: continue
        u=((b[1]-c[1])*(P[:,0]-c[0])+(c[0]-b[0])*(P[:,1]-c[1]))/d; v=((c[1]-a[1])*(P[:,0]-c[0])+(a[0]-c[0])*(P[:,1]-c[1]))/d; w=1-u-v
        k=(u>-.12)&(v>-.12)&(w>-.12)
        if not k.any(): continue
        B=np.c_[u,v,w][k]; yy,xx=Y.ravel()[k],X.ravel()[k]; pos[yy,xx]=B@m.vertices[f]; nor[yy,xx]=B@m.vertex_normals[f]
    return m,tex,pos,nor
C=np.array([0,1.72,0]); E_=np.array([1.38,1.72,1.38])
def faz(id):
    m,tex=carrega('ovo_'+id); p,fi=trimesh.sample.sample_surface_even(m,120000,seed=1) if False else trimesh.sample.sample_surface(m,140000,seed=1)
    bc=trimesh.triangles.points_to_barycentric(m.triangles[fi],p); uv=(np.array(m.visual.uv)[m.faces[fi]]*bc[...,None]).sum(1); c=cor(tex,uv)
    lo,hi=m.bounds; ce=(lo+hi)/2; T=cKDTree(direc(p,ce,(hi-lo)/2)); out={}
    for q in ('topo','base'):
        _,tx,pos,nor=PE[q]; base=np.asarray(Image.fromarray(tx.astype('uint8')).resize((R,R)),float).copy()
        ok=~np.isnan(pos[...,0]); P=pos[ok]; d=direc(P,C,E_); r=np.linalg.norm((P-C)/E_,axis=1); fora=((nor[ok]*d).sum(1)>.35)&(r>.8)
        w,i=T.query(d[fora],k=6); w=1/(w+1e-3)**2; cc=(c[i]*w[...,None]).sum(1)/w.sum(1)[:,None]
        tmp=base[ok]; tmp[fora]=cc; base[ok]=tmp
        Image.fromarray(base.clip(0,255).astype('uint8')).save(O+'cq_%s_%s.png'%(id,q))
    return id,[int(x) for x in np.median(c,0)]
PE={q:mapa('casca_'+q) for q in ('topo','base')}
if __name__=='__main__':
    ids=sys.argv[1:] or ids
    with ProcessPoolExecutor(3) as ex: r=dict(ex.map(faz,ids))
    json.dump(r,open('cascas_cor.json','w')); print(len(r))

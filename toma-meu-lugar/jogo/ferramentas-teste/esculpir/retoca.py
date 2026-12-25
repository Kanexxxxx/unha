# Retoque de textura já assada, sem reesculpir: cura (preenche um círculo com a cor da vizinhança), pinta (cor lisa), escama (penas) e pano (só duas cores).
# Guarda a peça original em antes/retoca/. Uso: python3 retoca.py
import trimesh,numpy as np,os,shutil,json
from PIL import Image,ImageDraw
from scipy.ndimage import gaussian_filter as gf
D='vivo/p/'; os.makedirs('antes/retoca',exist_ok=True)
def disco(h,w,x,y,rx,ry): Y,X=np.mgrid[:h,:w]; return ((X/w-x)/rx)**2+((Y/h-y)/ry)**2<=1
def cura(a,x,y,rx,ry=None):
    h,w=a.shape[:2]; m=disco(h,w,x,y,rx,ry or rx); b=a.copy(); s=max(rx,ry or rx)*w; k=1.*~m; out=None
    for q in (s,s*.5,s*.25,s*.12,s*.05):
        c=np.dstack([gf(a[...,i]*k,q) for i in range(3)]); g=gf(k,q)[...,None]; f=c/np.maximum(g,1e-6); t=np.clip(g*4,0,1); out=f if out is None else out*(1-t)+f*t
    s2=gf(m*1.,max(1,w/200))[...,None]; b=np.where(m[...,None],out,a); return b
def pinta(a,x,y,rx,ry,c):
    m=gf(disco(*a.shape[:2],x,y,rx,ry)*1.,a.shape[1]/160)[...,None]; return a*(1-m)+np.array([int(c[i:i+2],16) for i in (0,2,4)])*m
def escama(a,c,f=.3,n=9):
    h,w=a.shape[:2]; im=Image.new('L',(w*2,h*2)); d=ImageDraw.Draw(im); L=2*w/n
    for j in range(n*2+2):
        for i in range(-1,n+1): X=i*L+(j%2)*L/2; Y=j*L/2; d.arc((X,Y-L*.6,X+L,Y+L*.4),0,180,255,max(2,int(L*.07)))
    m=np.asarray(im.resize((w,h),1))[...,None]/255*f; return a*(1-m)+np.array([int(c[i:i+2],16) for i in (0,2,4)])*m
def pano(a,c1,c2):
    mx=a.max(2); mn=a.min(2); s=gf((mx-mn)/np.maximum(mx,1),.8); m=np.clip((s-.42)/.12,0,1)[...,None]; q=lambda c:np.array([int(c[i:i+2],16) for i in (0,2,4)]); l=.86+.14*(mx/255)[...,None]; return (q(c2)*(1-m)+q(c1)*m)*l
FAZ={'galinha__AsaL':[(cura,.5,.17,.24,.17),(escama,'d89a4a')],'galinha__AsaR':[(cura,.26,.09,.08),(cura,.5,.38,.2,.12),(escama,'d89a4a')],
'galinha__PeL':[(pinta,.13,.15,.17,.17,'7a4420')],'galinha__PeR':[(pinta,.6,.15,.17,.17,'7a4420')],
'loboguara__PernaFL':[(cura,.6,.6,.15)],'loboguara__PernaFR':[(cura,.19,.17,.13)],'coxinha__Faixa':[(pano,'d8201c','fff6e6')],
'galocha':[(cura,.33,.38,.23,.17),(cura,.68,.54,.11)],'saci__Perna':[(pinta,.645,.47,.13,.2,'ffc82e')],
'chinelo':[(cura,.64,.355,.05),(cura,.475,.53,.065),(cura,.53,.15,.05),(cura,.6,.07,.06),(cura,.84,.72,.06)]}
if __name__=='__main__':
    ids=set()
    for n,ops in FAZ.items():
        f=D+n+'.glb'; o='antes/retoca/'+n+'.glb'
        if not os.path.exists(o) or os.path.getmtime(f)>os.path.getmtime(o)+5 and not os.path.exists(f+'.ok'): shutil.copy2(f,o)
        m=trimesh.load(o,force='mesh',process=False); t=m.visual.material.baseColorTexture; a=np.asarray(t.convert('RGB')).astype(float)
        for g,*p in ops: a=g(a,*p)
        m.visual.material.baseColorTexture=Image.fromarray(np.clip(a,0,255).astype('uint8')); m.export(f,include_normals=True); ids.add(n.split('__')[0]); open(f+'.ok','w')
    import vivos
    for i in ids: print(vivos.alisa(i))

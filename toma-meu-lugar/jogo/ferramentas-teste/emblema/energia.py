# Texturas de energia da aura (brancas, o jogo tinge): labareda e arco em folha 4x4, chão rasgado, névoa, halo, anel, feixe.
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter as G, map_coordinates as MC
R=np.random.default_rng(7)
def fbm(shape,s0,oct=4,wrap=True,seed=0):
    r=np.random.default_rng(seed); t=np.zeros(shape); a=1
    for o in range(oct):
        n=G(r.standard_normal(shape),[max(.6,s/2**o) for s in s0],mode='wrap'); t+=a*n/n.std(); a*=.55
    t-=t.min(); return t/t.max()
def liso(a,b,x): u=np.clip((x-a)/(b-a),0,1); return u*u*(3-2*u)
def salva(nome,al,cor=None):
    al=np.clip(al,0,1); im=np.zeros(al.shape+(4,),np.uint8); im[...,:3]=255 if cor is None else cor; im[...,3]=(al*255).astype(np.uint8); Image.fromarray(im).save('out/'+nome+'.png'); print(nome,round(float(al.mean()),3))
# labareda: fiapos de energia que nascem juntos no chão, sobem se enrolando e se soltam
N=256; y,x=np.mgrid[0:N,0:N]/(N-1.); X=(x-.5)*2; Y=1-y
F=np.zeros((N*4,N*4)); K=3; fios=[(R.uniform(-.30,.30),R.uniform(.55,1.0),R.uniform(0,6.28),R.uniform(.7,1.5),R.uniform(.5,1.),R.uniform(-.16,.16)) for _ in range(11)]
for f in range(16):
    u=(f+.5)/16; lay=np.zeros((N,N))
    for (x0,alt,fa,fr,gr,ab) in fios:
        im=Image.new('L',(N*K,N*K)); D=ImageDraw.Draw(im); s=np.linspace(0,1,40)
        pe=.02+.62*max(0,u-.45)**1.3*(1.2+.4*np.sin(fa)); topo=min(.95,pe+alt*(.22+.75*liso(0,.6,u))); yy0=pe+(topo-pe)*s
        cx=.5+x0*(.55+.6*u)*(1-.35*s)+(.05+.11*s)*np.sin(fa+s*3.6*fr+u*5.2)+ab*s**2
        w=.075*gr*(np.sin(np.pi*np.clip(s*.93+.07,0,1))**.8)*(1-.55*s)*(1-.75*liso(.45,1,u))*(.45+.55*liso(0,.2,u))+.001
        pts=[((c-q)*N*K,(1-h)*N*K) for c,q,h in zip(cx,w,yy0)]+[((c+q)*N*K,(1-h)*N*K) for c,q,h in zip(cx[::-1],w[::-1],yy0[::-1])]
        D.polygon(pts,fill=255); t=np.asarray(im.resize((N,N),Image.LANCZOS))/255.; lay+=t*(.30+.35*gr)
    n=fbm((N,N),(22,9),3,seed=40+f//3); lay*=.62+.75*n
    d=1-np.exp(-.72*lay); d=d*.8+.5*G(d,4)+.7*G(d,15); d*=liso(0,.08,u)*(1-liso(.6,1,u))
    d*=liso(1,.82,np.abs(X))*liso(0,.24,Y)*liso(1,.92,Y); r,c=divmod(f,4); F[r*N:r*N+N,c*N:c*N+N]=d
salva('fl_labareda',F)
# arco elétrico
def linha(p,q,d):
    if d<3: return [p,q]
    m=((p[0]+q[0])/2+R.normal()*d*.24,(p[1]+q[1])/2+R.normal()*d*.24); return linha(p,m,d/2)[:-1]+linha(m,q,d/2)
A=np.zeros((N*4,N*4))
for f in range(16):
    im=Image.new('L',(N*2,N*2)); D=ImageDraw.Draw(im); a=R.uniform(0,6.28); rr=R.uniform(.55,.8)*N
    p=(N+np.cos(a)*rr,N+np.sin(a)*rr); b=a+R.uniform(1.4,3.4); q=(N+np.cos(b)*rr,N+np.sin(b)*rr); L=linha(p,q,N*1.1); D.line(L,fill=255,width=7,joint='curve')
    for k in range(3):
        i=R.integers(4,len(L)-4); g=R.uniform(0,6.28); e=(L[i][0]+np.cos(g)*N*.36,L[i][1]+np.sin(g)*N*.36); D.line(linha(L[i],e,N*.36),fill=200,width=4)
    t=np.asarray(im.resize((N,N),3))/255.; t=t+.75*G(t,4)+.5*G(t,11); t*=liso(1,.88,np.abs(X))*liso(1,.88,np.abs(y-.5)*2)
    r,c=divmod(f,4); A[r*N:r*N+N,c*N:c*N+N]=t
salva('fl_arco',A)
# chão: rasgos de energia saindo do meio
M=1024; yy,xx=np.mgrid[0:M,0:M]; dx,dy=(xx-511.5)/512,(yy-511.5)/512; r=np.hypot(dx,dy); th=(np.arctan2(dy,dx)/6.283185+1)%1
P=fbm((512,2048),(60,7),4,seed=21); P2=fbm((512,2048),(24,26),4,seed=5); T=th*2048
warp=(MC(P2,[r*400,T],order=1,mode='wrap')-.5)
n=MC(P,[(r**.6*300)%512,(T+warp*130)%2048],order=1,mode='wrap'); n2=MC(P2,[(r*380+90)%512,(T+warp*60)%2048],order=1,mode='wrap')
rid=np.clip(1-np.abs(n-.5)*7,0,1)**1.5; comp=.62+.38*MC(P[40],[T],order=1,mode='wrap').reshape(M,M)*1.3
q=liso(1.02*comp,.12,r); g=rid*q*(.35+.9*n2)+np.clip(n2-.42,0,1)*1.5*q**1.6
g=g+.5*G(g,7); salva('fl_rasgo',(g*1.15+np.exp(-(r/.26)**2)*.8)*liso(1,.93,r))
# chão: nuvem de luz com lascas
C=fbm((M,M),(46,46),6,seed=33); C2=fbm((M,M),(70,70),3,seed=34); wx=(C2-.5)*260; c=MC(C,[(yy+wx)%M,(xx+wx[::-1])%M],order=1,mode='wrap')
las=np.zeros((M,M))
for k in range(30):
    a=R.uniform(0,1); w=R.uniform(.002,.007); l=R.uniform(.45,.97); d=np.abs((th-a+.5)%1-.5); las+=np.exp(-(d/w)**2)*liso(l,l*.35,r)*liso(.06,.22,r)*R.uniform(.25,.8)
q=liso(.98,.05,r+.35*(C2-.5)); nv=np.clip(c-.40,0,1)*1.55*q**1.2+np.exp(-(r/.17)**2)*.45
salva('fl_nevoa',(nv+las*.55)*liso(1,.92,r))
m=256; yy,xx=np.mgrid[0:m,0:m]; r=np.hypot((xx-127.5)/128,(yy-127.5)/128); salva('fl_halo',(np.clip(1-r,0,1)**1.7))
# estrela de quatro pontas para a poeira
dx,dy=np.abs((xx-127.5)/128),np.abs((yy-127.5)/128); st=np.clip(1-(dx**.52+dy**.52),0,1)**.7+.55*np.exp(-(r/.16)**2)+.2*np.clip(1-r,0,1)**2; salva('fl_cintila',st*liso(1,.9,r))
# anel de órbita: três fitas com cabeça acesa e cauda
im=np.zeros((M,M)); yy,xx=np.mgrid[0:M,0:M]; r=np.hypot((xx-511.5)/512,(yy-511.5)/512); th=(np.arctan2(yy-511.5,xx-511.5)/6.283185+1)%1
for raio,a0,comp,w in((.93,.0,.78,.010),(.93,.5,.3,.017),(.86,.3,.55,.006),(.80,.72,.42,.008)):
    u=(th-a0)%1; k=np.where(u<comp,(u/comp)**1.4*liso(1,.94,u/comp),0); d=np.abs(r-raio); im+=k*(np.exp(-(d/(w*(.35+.65*k)))**2)+.4*np.exp(-(d/(w*3.6))**2))
salva('fl_anel',im)
# feixe que desce do céu
b=fbm((1,512),(1,9),4,seed=77)[0]; xs=np.linspace(-1,1,512); col=(b**2*1.5+.15)*np.exp(-(xs/.52)**2)+.7*np.exp(-(xs/.16)**2); vy=np.linspace(0,1,512)[:,None]; salva('fl_feixe',np.repeat(col[None],512,0)*liso(0,.35,vy)*(.55+.45*vy)*liso(1,.96,vy)*.8*liso(1,.8,np.abs(xs))[None])

# breu: fumaça escura que fica atrás de tudo, para o neon saltar até de dia
yy,xx=np.mgrid[0:512,0:512]; r=np.hypot((xx-255.5)/256,(yy-255.5)/256); f=fbm((512,512),(34,34),5,seed=91)-.5
salva('fl_breu',liso(1.0,.56,r+f*.5)*(.96+.1*f)*liso(1,.9,r))

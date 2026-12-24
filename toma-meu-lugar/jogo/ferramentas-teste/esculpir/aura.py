# Auras animadas: 16 quadros em laço perfeito (folha 4x4 de 256), pintadas em degraus de cor com contorno.
# Cada tipo sai em duas folhas: "t" (atrás do bicho) e "f" (na frente dele). Uso: python3 aura.py fogo sombra ...
import numpy as np, sys, math
from PIL import Image, ImageDraw, ImageFilter
N=16; Q=256; SS=2; W=Q*SS
def smooth(a): return a*a*a*(a*(a*6-15)+10)
class Ruido: # ruído de valor/gradiente que emenda em y (período py) e em x
    def __init__(s,seed,px,py):
        r=np.random.RandomState(seed); a=r.rand(py,px)*2*np.pi; s.gx=np.cos(a); s.gy=np.sin(a); s.px=px; s.py=py
    def __call__(s,x,y):
        xi=np.floor(x).astype(int); yi=np.floor(y).astype(int); xf=x-xi; yf=y-yi; u=smooth(xf); v=smooth(yf)
        def g(i,j): return s.gx[(yi+j)%s.py,(xi+i)%s.px]*(xf-i)+s.gy[(yi+j)%s.py,(xi+i)%s.px]*(yf-j)
        a=g(0,0); b=g(1,0); c=g(0,1); d=g(1,1)
        return ((a+(b-a)*u)*(1-v)+(c+(d-c)*u)*v)*1.5
n1,n2,n3,n4=Ruido(1,16,4),Ruido(2,32,8),Ruido(3,16,4),Ruido(5,64,16)
yy,xx=np.mgrid[0:W,0:W]; X=(xx+.5)/W*2-1; Y=1-(yy+.5)/W # x -1..1, y 0 embaixo
def hexc(h): h=h.lstrip('#'); return np.array([int(h[i:i+2],16) for i in(0,2,4)],float)
def degrau(F,passos): # passos [(limiar,cor,alfa)] do mais fraco ao mais forte -> RGBA com borda macia de 1px
    gy,gx=np.gradient(F); w=np.minimum(np.sqrt(gx*gx+gy*gy),.02)+1e-5
    rgb=np.zeros(F.shape+(3,)); al=np.zeros(F.shape)
    for lim,cor,a in passos:
        m=np.clip((F-lim)/w+.5,0,1); c=hexc(cor)
        rgb=rgb*(1-m[...,None])+c*m[...,None]; al=al*(1-m)+a*m
    # onde o alfa é 0 a cor é a do primeiro degrau (sem franja escura)
    rgb=np.where((al<.02)[...,None],hexc(passos[0][1]),rgb)
    return np.dstack([rgb,al*255])
def over(a,b):
    A=a[...,3:]/255; B=b[...,3:]/255; o=B+A*(1-B); c=(b[...,:3]*B+a[...,:3]*A*(1-B))/np.maximum(o,1e-4)
    return np.dstack([c,o*255])
def fagulhas(img,t,cor,cor2,n,seed,sobe=1.0,larg=.72,tam=.02): # losangos que sobem e somem, em laço
    r=np.random.RandomState(seed); im=Image.new('RGBA',(W,W),tuple(int(v) for v in hexc(cor))+(0,)); d=ImageDraw.Draw(im)
    for i in range(n):
        u=(r.rand()+t*(1+int(r.rand()*2)))%1; x=(r.rand()*2-1)*larg+math.sin((u*2+r.rand())*2*math.pi)*.05; y=.06+u*.88*sobe
        s=tam*(1+r.rand())*math.sin(math.pi*u)**.6*W/2; px=(x+1)/2*W; py=(1-y)*W
        for k,c in((1.0,cor),(.5,cor2)): d.polygon([(px,py-s*1.9*k),(px+s*.8*k,py),(px,py+s*1.9*k),(px-s*.8*k,py)],fill=tuple(int(v) for v in hexc(c))+(255,))
    return over(img,np.asarray(im,float))
# ---------------------------------------------------------------- chamas
def anel(x,frente,L=.80): # linha do chão em roda: a parte da frente desce no meio, a de trás sobe
    c=np.sqrt(np.clip(1-(x/L)**2,0,1)); return .135-.105*c if frente else .135+.075*c
def dentro(x,L=.80): return np.clip(1-(np.abs(x)/L)**5,0,1)
def chama(t,frente,seed=0,altura=1.0,afina=1.0,larg=.78,turb=1.0):
    o=seed*3.7; s1=t*4; s2=t*8
    y0=anel(X,frente,larg+.02); y=Y-y0+(.05 if not frente else 0); borda=np.clip((larg+.05-np.abs(X))/.16,0,1)
    sobe=np.clip(y*1.8,0,1)
    x=X+(.17*turb*n1(X*2+o,y*2.4-s1)+.045*turb*n2(X*5+o,y*6-s2))*sobe
    x=x*(1+.38*np.clip(y,0,1)**1.4*(0 if frente else 1)) # fecha em cima, como gota
    r=np.random.RandomState(40+seed+(9 if frente else 0)); H=np.zeros_like(X); m=11 if not frente else 9
    for i in range(m):
        c=(-1+2*(i+.5)/m)*larg*.93+r.uniform(-.04,.04); w=r.uniform(.11,.21)*(1 if not frente else .72)
        arco=max(0,1-(c/(larg+.06))**2)**.62; k=1+int(r.rand()*2); resp=.78+.22*math.sin(2*math.pi*(t*k+r.rand()))
        alt=r.choice([.62,.82,1.0,1.08]) if not frente else r.uniform(.6,1.1)
        h=((.10+.74*arco) if not frente else (.30-.13*arco)*max(0,1-(abs(c)/(larg+.04))**6))*resp*altura*alt
        d=np.abs(x-c)/w; H=np.maximum(H,h*np.clip(1-d**(1.2*afina),0,1)**.66)
    H=np.maximum(H,(.15 if not frente else .05)*np.sqrt(np.clip(1-(X/(larg+.03))**2,0,1)))
    F=(H-y)+.075*turb*n2(X*4+o,y*4-s2)*sobe+.045*turb*n4(X*9+o,y*9-t*16)*sobe
    F=F-(1-borda)**2*(.10 if frente else .16)
    F=np.minimum(F,(y+(.0 if frente else .05))*3+.012)
    F=np.where(np.abs(X)>larg-.10,np.minimum(F,(larg+.035-np.abs(X))*2.2),F)
    if not frente:
        r=np.random.RandomState(90+seed)
        for i in range(5): # línguas que se soltam e sobem encolhendo
            u=(r.rand()+t)%1; cx=r.uniform(-.42,.42)*(1-.4*u); cy=.52*altura+.40*u; R0=.085*(1-u)*min(1,u*6)
            dx=X-cx-.05*np.sin(Y*16-t*4*math.pi+i); dy=(Y-cy)*2; F=np.maximum(F,(R0-np.sqrt((dx*1.5)**2+(dy*.62*(1+.5*np.sign(-dy)*0))**2+.0))*.9)
    return np.where((np.abs(X)>.955)|(Y>.985),-1,F)
PAL={ # contorno, fora, corpo, claro, miolo
 'fogo':('#5a0d10','#c9241a','#f2601c','#ffb02a','#fff2b0'),
 'fatuo':('#0b2a4a','#125fb0','#18a7e0','#6df0ea','#f2ffff'),
 'maldito':('#160524','#4c1187','#8a22d6','#d667ff','#ffe6ff'),
 'peconha':('#0c2412','#1f6b22','#49b52a','#b6ee3c','#fbffd0'),
 'noite':('#060a24','#141c5a','#26348f','#4a5fd0','#ffd76a'),
 'sangue':('#1a0408','#5c0713','#a80f22','#ea3340','#ffc9b8'),
}
def fazer_chama(p,**k):
    def f(t,fr):
        F=chama(t,fr,**k); c=PAL[p]
        im=degrau(F,[(0,c[0],1),(.020,c[1],1),(.085,c[2],1),(.24 if not fr else .13,c[3],1),(.43 if not fr else .19,c[4],1)])
        return fagulhas(im,t,c[2],c[4],16 if not fr else 7,3+fr)
    return f
# ---------------------------------------------------------------- sombra: fumaça grossa com olhos que abrem e fecham
def sombra(t,fr):
    s1=t*4; S_=np.zeros_like(X); r=np.random.RandomState(77+fr); x=X+.05*n1(X*3+3,Y*3-s1); y=Y+.03*n3(X*3+9,Y*3-s1)
    n=46 if not fr else 26
    for i in range(n): # rolos de fumaça: nascem na roda do chão, incham, afinam e viram garra lá em cima
        u=(r.rand()+t*(1+(i%2)))%1; a=r.uniform(0,math.pi)+(0 if not fr else math.pi); bx=math.cos(a)*.74; z=math.sin(a)
        if not fr: cx=bx*(1-.45*u*u)+.10*math.sin(2*math.pi*(u*1.5+i*.37)); cy=.12+.07*z+u*(.80-.34*abs(bx)); R0=.20*(1-u)**.75*min(1,u*5+.35)*r.uniform(.8,1.2)
        else: cx=bx*(1+.06*u); cy=.11+.07*z+u*(.10+.20*abs(bx)); R0=.115*(1-u)**.7*min(1,u*5+.4)*r.uniform(.8,1.2)
        d=np.sqrt((x-cx)**2+((y-cy)*2)**2); S_+=np.exp(np.clip((R0*1.12-d)*17,-40,20))
    F=np.log(S_+1e-9)/17-.05+.02*n4(X*10,Y*10-t*16)
    F=np.where((np.abs(X)>.955)|(Y>.985)|(Y<.012),-1,F)
    im=degrau(F,[(0,'#a94bff',1),(.013,'#3a1470',1),(.036,'#1d0c3a',1),(.085,'#10071f',1),(.13,'#07030e',1)])
    I=Image.new('RGBA',(W,W),(255,60,60,0)); d=ImageDraw.Draw(I)
    if not fr: # olhos que abrem um par de cada vez dentro da fumaça
        for i,(ex,ey,es) in enumerate(((-.50,.42,.070),(.52,.50,.062),(-.30,.70,.050),(.30,.74,.044),(.58,.28,.046),(-.60,.24,.044))):
            ab=max(0,math.sin(2*math.pi*(t+i/6)))**.4
            if ab<.1: continue
            for sx in(-1,1):
                cx=(ex+sx*es*1.25+1)/2*W; cy=(1-ey)*W; A=es*W/2
                for k,c in((1.45,(60,6,22,255)),(1,(255,46,60,255)),(.55,(255,190,90,255))):
                    q=A*k; h=q*ab; d.polygon([(cx-q*sx*.95,cy-h*.15),(cx-q*sx*.2,cy-h*.45),(cx+q*sx,cy-h*.95),(cx+q*sx*.7,cy+h*.35),(cx,cy+h*.62),(cx-q*sx*.6,cy+h*.3)],fill=c)
                d.ellipse([cx-A*.13,cy-A*.42*ab,cx+A*.13,cy+A*.42*ab],fill=(30,0,10,255))
    return fagulhas(over(im,np.asarray(I,float)),t,'#a04dff','#f0d0ff',10,5+fr)
# ---------------------------------------------------------------- fitas em hélice (água, vento, encanto, mata): frente e costas de verdade
def helice(t,fr,fitas,passo,cores,enfeite=None):
    im=Image.new('RGBA',(W*1,W*1),(255,255,255,0)); d=ImageDraw.Draw(im); seg=[]
    M=260
    for (fase,volta,y0,y1,r0,r1,gros,rapid) in fitas:
        P=[]
        for i in range(M+1):
            s=i/M; a=2*math.pi*(fase+volta*s+t*rapid); y=y0+(y1-y0)*s+.012*math.sin(2*math.pi*(3*s+t)); r=r0+(r1-r0)*s+.02*math.sin(2*math.pi*(4*s-t*2))
            z=math.sin(a); g=gros*math.sin(math.pi*s)**.55*(.80+.28*z)*(1+.18*math.sin(2*math.pi*(5*s-2*t)))
            g*=1 if not fr else min(1,max(0,(abs(y-.53)-.13)/.09))  # na frente do rosto a fita some
            P.append(((r*math.cos(a)+1)/2*W,(1-(y-z*.055))*W,z,g*W/2,s))
        seg.append(P)
    cores=[tuple(int(v) for v in hexc(c))+(255,) for c in cores]
    for camada,(esc,off) in enumerate(((1.0,0),(.80,0),(.46,-.20),(.18,-.34))):
        for P in seg:
            for i in range(M):
                x0,y0,z0,g0,s=P[i]; x1,y1,z1,g1,_=P[i+1]; z=(z0+z1)/2
                if (z>=-.02)!=bool(fr): continue
                cor=cores[camada] if fr or camada<2 else cores[max(0,camada-1)]
                k0=g0*esc; k1=g1*esc; o=off*g0
                if g0<.3 and g1<.3: continue
                if camada==0: k0+=3.2*SS*min(1,g0/6); k1+=3.2*SS*min(1,g1/6)
                if k0<.4: continue
                d.polygon([(x0,y0-k0+o),(x1,y1-k1+o),(x1,y1+k1+o),(x0,y0+k0+o)],fill=cor); d.ellipse([x1-k1*.5,y1-k1+o,x1+k1*.5,y1+k1+o],fill=cor)
    if enfeite: enfeite(d,seg,fr,t)
    return np.asarray(im,float)
def gotas(d,seg,fr,t):
    r=np.random.RandomState(8)
    for i in range(26):
        u=(r.rand()+t)%1; a=r.rand()*2*math.pi; z=math.sin(a)
        x=math.cos(a)*(.62+.24*u); y=.12+r.rand()*.55+.30*u-.42*u*u; s=(.012+.02*r.rand())*W*(1-u*.6)
        if (z>=0)!=bool(fr): continue
        px=(x+1)/2*W; py=(1-y)*W
        for k,c in((1.35,(11,61,110,255)),(1,(60,170,232,255)),(.42,(232,252,255,255))): d.ellipse([px-s*k*.8-(s*.2 if k<.5 else 0),py-s*k-(s*.25 if k<.5 else 0),px+s*k*.8-(s*.2 if k<.5 else 0),py+s*k-(s*.25 if k<.5 else 0)],fill=c)
def agua(t,fr):
    im=helice(t,fr,[(0,1.6,.10,.86,.70,.44,.085,1),(.5,1.6,.10,.86,.70,.44,.085,1)],0,('#0b3d6e','#1c86d1','#63c9f2','#f0fdff'),gotas)
    b=coroa(t,fr); return over(b,im) if fr else over(im,b)
def coroa(t,fr):
    y=Y-anel(X,fr,.84); F=np.full_like(X,-1.0); r=np.random.RandomState(12+fr)
    for i in range(12):
        c=(-1+2*(i+.5)/12)*.78; h=(.13 if fr else .16)*(.7+.4*math.sin(2*math.pi*(t+r.rand()))); xx_=X-c*(1+.5*np.clip(y,0,1)); w=.075
        F=np.maximum(F,h*np.clip(1-(np.abs(xx_)/w)**1.7,0,1)**.7-y)
    F=np.maximum(F,.045*dentro(X,.84)-y); F=np.minimum(F,(y+.02)*3); F=np.where(np.abs(X)>.86,-1,F)
    return degrau(F,[(0,'#0b3d6e',1),(.013,'#1c86d1',1),(.040,'#63c9f2',1),(.085,'#f0fdff',1)])
def vento(t,fr):
    r=np.random.RandomState(4); f=[(r.rand(),.62+.3*r.rand(),.06+i*.095,.16+i*.10,.26+i*.062,.31+i*.066,.026+.014*r.rand(),1+(i%2)) for i in range(9)]
    def folhinhas(d,seg,fr,t):
        r=np.random.RandomState(3)
        for i in range(12):
            a=2*math.pi*(r.rand()+t*(1+i%2)); z=math.sin(a); y=.10+r.rand()*.8; R0=.30+y*.55
            if (z>=0)!=bool(fr): continue
            px=(math.cos(a)*R0+1)/2*W; py=(1-y+z*.05)*W; s=.030*W; q=a*3
            pts=[(px+math.cos(q+b)*s*k,py+math.sin(q+b)*s*k) for b,k in((0,1),(1.2,.45),(math.pi,1),(math.pi+1.2,.45))]
            d.polygon(pts,fill=(214,64,48,255),outline=(70,20,24,255))
    return helice(t,fr,f,0,('#3b5a78','#a9cfe4','#e4f5fc','#ffffff'),folhinhas)
def encanto(t,fr):
    def cor(d,seg,fr,t):
        r=np.random.RandomState(6)
        for i in range(14):
            u=(r.rand()+t)%1; a=2*math.pi*(r.rand()+t); z=math.sin(a)
            if (z>=0)!=bool(fr): continue
            px=(math.cos(a)*.74+1)/2*W; py=(1-(.08+u*.84))*W; s=(.026+.02*r.rand())*W*math.sin(math.pi*u)**.5
            for k,c in((1.32,(94,14,60,255)),(1,(255,86,150,255)),(.45,(255,226,238,255))):
                q=s*k; ox=-s*.16 if k<.5 else 0
                d.ellipse([px-q+ox,py-q*.9,px+ox,py+q*.15],fill=c); d.ellipse([px+ox,py-q*.9,px+q+ox,py+q*.15],fill=c); d.polygon([(px-q*.95+ox,py-q*.18),(px+q*.95+ox,py-q*.18),(px+ox,py+q)],fill=c)
    return helice(t,fr,[(0,1.25,.08,.90,.74,.50,.075,1),(.5,1.25,.08,.90,.74,.50,.050,1)],0,('#5e0e3c','#e0357f','#ff8dbd','#fff0f6'),cor)
def mata(t,fr):
    def folhas(d,seg,fr,t):
        for P in seg:
            for i in range(8,250,13):
                x,y,z,g,s=P[i]
                if (z>=0)!=bool(fr) or (fr and g<.004*W): continue
                lado=1 if (i//13)%2 else -1; q=-math.pi/2+lado*(.95+.2*math.sin(2*math.pi*(t+s*3))); L=(.105*math.sin(math.pi*s)**.4)*W
                def pt(u,v): return (x+math.cos(q)*u*L-math.sin(q)*v*L, y+math.sin(q)*u*L+math.cos(q)*v*L)
                forma=[pt(0,0),pt(.25,.24),pt(.55,.27),pt(1.05,0),pt(.55,-.27),pt(.25,-.24)]
                esc=[(x+(a-x)*1.16,y+(b-y)*1.16) for a,b in forma]
                d.polygon(esc,fill=(14,48,28,255)); d.polygon(forma,fill=(74,168,62,255) if fr else (44,120,52,255)); d.polygon([pt(0,0),pt(.25,.24),pt(.55,.27),pt(1.05,0)],fill=(140,214,84,255) if fr else (74,156,64,255)); d.line([pt(0,0),pt(.95,0)],fill=(20,66,34,255),width=2*SS)
    im=helice(t,fr,[(0,1.4,.04,.92,.70,.46,.034,1),(.5,1.4,.04,.92,.70,.46,.034,1)],0,('#1c1208','#5d3a1c','#8a5c2c','#c99650'),folhas)
    return fagulhas(im,t,'#d8f36a','#ffffe0',9,21+fr)
# ---------------------------------------------------------------- raio: arcos que saltam em volta e casca de plasma
def raio(t,fr):
    k=int(round(t*N)); im=Image.new('RGBA',(W,W),(255,240,120,0)); d=ImageDraw.Draw(im)
    def arco(r,p,q,gros,niv=0):
        pts=[p]; m=9
        for i in range(1,m): 
            u=i/m; b=.075*(1 if niv==0 else .6)*math.sin(math.pi*u)**.4; pts.append((p[0]+(q[0]-p[0])*u+r.uniform(-b,b)*W,p[1]+(q[1]-p[1])*u+r.uniform(-b,b)*W))
        pts.append(q); out=[(pts,gros)]
        if niv<2:
            for j in(3,6):
                if r.rand()<.75: a=pts[j]; ang=r.uniform(0,2*math.pi); L=r.uniform(.10,.2)*W; out+=arco(r,a,(a[0]+math.cos(ang)*L,a[1]+math.sin(ang)*L),gros*.55,niv+1)
        return out
    L=[]
    for i in range(6 if not fr else 3): # cada arco vive 3 quadros: nasce fino, estoura, apaga
        ph=(k+i*5)%N; vida=ph//4; f=ph%4
        if f==3: continue
        r=np.random.RandomState(1000+i*50+vida+(500 if fr else 0)); a=r.uniform(0,2*math.pi) if not fr else r.uniform(-.5,math.pi+.5)
        e=lambda a,R0=.72:((math.cos(a)*R0*r.uniform(.85,1.1)+1)/2*W,(1-(.46+math.sin(a)*.40*r.uniform(.85,1.05)))*W)
        if fr: p=((r.uniform(-.7,.7)+1)/2*W,(1-r.uniform(.05,.12))*W); q=((r.uniform(-.75,.75)+1)/2*W,(1-r.uniform(.12,.34))*W)
        else: p=e(a); q=e(a+r.uniform(1.0,1.9)*(1 if r.rand()<.5 else -1))
        L+=arco(r,p,q,(.013,.021,.009)[f]*W)
    for esc,c in((2.5,(24,38,110,255)),(1.75,(70,140,255,255)),(1.0,(255,226,70,255)),(.42,(255,255,240,255))):
        for pts,g in L:
            w=max(1,int(g*esc)); d.line(pts,fill=c,width=w,joint='curve')
            for x,y in pts[::1]: d.ellipse([x-w/2,y-w/2,x+w/2,y+w/2],fill=c)
    F=chama(t,fr,seed=5,altura=.60 if not fr else .8,afina=1.35,turb=1.5)
    casca=degrau(F,[(0,'#101a55',1),(.020,'#2a55d8',1),(.075,'#3f8cff',1),(.22,'#7cc4ff',1)])
    return fagulhas(over(casca,np.asarray(im,float)),t,'#ffe246','#fffff0',10,31+fr)
# ---------------------------------------------------------------- luz: resplendor de altar girando, com aro cravejado
def luz(t,fr):
    cx,cy=0,.50; dx=X-cx; dy=(Y-cy)*2; R0=np.sqrt(dx*dx+dy*dy); A=np.arctan2(dy,dx)
    if fr: 
        F=np.full_like(X,-1.0); im=degrau(F,[(0,'#ffd34a',0)])
        d=ImageDraw.Draw(I:=Image.new('RGBA',(W,W),(255,220,90,0)))
        for i in range(9): # moedinhas de luz em roda, na frente dos pés
            a=2*math.pi*(i/9+t/9*2)
            if math.sin(a)<0: continue
            px=(math.cos(a)*.74+1)/2*W; py=(1-(.13-math.sin(a)*.085))*W; s=.030*W
            for k,c in((1.4,(110,60,10,255)),(1,(255,196,50,255)),(.5,(255,250,214,255))): d.polygon([(px,py-s*1.8*k),(px+s*.8*k,py),(px,py+s*1.8*k),(px-s*.8*k,py)],fill=c)
        return fagulhas(np.asarray(I,float),t,'#ffd34a','#fffbe0',9,51)
    n=12; def_=lambda gir,comp,fino,m: comp*(np.abs(np.cos((A+gir)*m/2))**fino)
    g=2*math.pi/n*t
    raioA=.62+.34*np.abs(np.cos((A+g)*n/2))**7*(1+.06*np.sin(2*math.pi*t*2+np.round((A+g)/(2*math.pi/n))*2.1)); raioB=.60+.18*np.abs(np.cos((A-g*1+math.pi/n)*n/2))**5
    F1=(raioA-R0)*.9; F2=(raioB-R0)*.9
    im=degrau(F1,[(0,'#7a3d08',1),(.018,'#f0a020',1),(.07,'#ffd24a',1)])
    im=over(im,degrau(F2,[(0,'#7a3d08',1),(.018,'#ffe27a',1),(.06,'#fff6c8',1)]))
    aro=.045-np.abs(R0-.60); im=over(im,degrau(aro,[(0,'#7a3d08',1),(.012,'#e08a18',1),(.026,'#ffcf4a',1)]))
    d=ImageDraw.Draw(I:=Image.new('RGBA',(W,W),(255,220,90,0)))
    for i in range(24):
        a=2*math.pi*(i/24)-g*2; px=(math.cos(a)*.60+1)/2*W; py=(1-(cy+math.sin(a)*.30))*W; s=(.017 if i%2 else .024)*W; c=(255,255,240,255) if (i+int(t*N)//2)%4 else (232,60,70,255)
        d.ellipse([px-s*1.35,py-s*1.35,px+s*1.35,py+s*1.35],fill=(110,54,8,255)); d.ellipse([px-s,py-s,px+s,py+s],fill=c)
    im=over(im,np.asarray(I,float))
    dentro=.555-R0; im=over(im,degrau(dentro,[(0,'#b5590c',1),(.02,'#e88f1c',1),(.12,'#f7b53a',1),(.26,'#ffd976',1)]))
    ra=np.abs(np.cos((A+g*2)*8))**3*.5; im2=degrau(np.minimum(dentro-.02,ra-.32),[(0,'#ffe9a0',1)]); return over(im,im2)
# ---------------------------------------------------------------- gelo: cristais que crescem, brilho que corre por eles
def gelo(t,fr):
    im=Image.new('RGBA',(W,W),(190,235,255,0)); d=ImageDraw.Draw(im); r=np.random.RandomState(9+fr*4); L=[]
    n=15 if not fr else 9
    for i in range(n):
        c=(-1+2*(i+.5)/n)*.74; arco=math.sqrt(max(0,1-(c/.86)**2)); h=((.20+.52*arco)*r.uniform(.62,1.05)) if not fr else r.uniform(.10,.22)
        h*=.93+.07*math.sin(2*math.pi*(t+r.rand())); a=math.radians(c*38+r.uniform(-7,7)); L.append((c,h,a,r.uniform(.050,.085)*(1 if not fr else .85),r.rand()))
    for c,h,a,w,q in sorted(L,key=lambda v:-v[1]):
        def pt(u,v): # u ao longo, v de lado
            x=c+math.sin(a)*u*2*h+math.cos(a)*v*w; y=float(anel(np.array(c),fr,.90))-.02+math.cos(a)*u*h-math.sin(a)*v*w*.5; return((x+1)/2*W,(1-y)*W)
        def cx(k): return [pt(0,-1*k),pt(.74,-1.12*k),pt(1 if k==1 else .985,0),pt(.80,1.0*k),pt(0,1*k)]
        g=[pt(-.02,-1.32),pt(.75,-1.42),pt(1.06,0),pt(.81,1.34),pt(-.02,1.32)]
        d.polygon(g,fill=(18,52,104,255)); d.polygon(cx(1),fill=(96,178,232,255)); d.polygon([pt(0,-.95),pt(.74,-1.05),pt(1,0),pt(0,-.10)],fill=(178,228,250,255)); d.polygon([pt(0,.35),pt(.80,.42),pt(.80,1.0),pt(0,.95)],fill=(52,120,196,255))
        b=(t*1+q)%1; 
        if b<.5: u=b*2*.9; d.polygon([pt(u,-1),pt(u+.10,-1),pt(u+.04,.9),pt(u-.06,.9)],fill=(250,255,255,255))
    im=np.asarray(im,float)
    yb=Y-anel(X,fr,.88); F=(.06 if fr else .03)*dentro(X,.88)+.015*n2(X*6,Y*0+1)-yb; F=np.minimum(F,(yb+.035)*3); F=np.where(np.abs(X)>.9,-1,F); im=over(im,degrau(F,[(0,'#12346a',1),(.014,'#bfe6fa',1),(.04,'#ffffff',1)]))
    return fagulhas(im,t,'#bfeaff','#ffffff',14,61+fr,tam=.014)
# ---------------------------------------------------------------- da loja
def sabao(t,fr):
    im=Image.new('RGBA',(W,W),(190,230,255,0)); d=ImageDraw.Draw(im); r=np.random.RandomState(14); L=[]
    for i in range(26):
        u=(r.rand()+t)%1; a=2*math.pi*(r.rand()+t*(1 if i%2 else -1)); z=math.sin(a); s=(.030+.075*r.rand()**2)*W*min(1,u*5)
        if (z>=0)!=bool(fr): continue
        L.append((z,(math.cos(a)*(.56+.24*r.rand())+1)/2*W,(1-(.08+u*.84))*W,s,u,i))
    for z,x,y,s,u,i in sorted(L):
        w=1+.10*math.sin(2*math.pi*(t*2+i*.3)); a_,b_=s*w,s/w
        if u>.93: # estoura
            for k in range(8): q=k*math.pi/4; d.line([(x+math.cos(q)*s*1.0,y+math.sin(q)*s),(x+math.cos(q)*s*1.45,y+math.sin(q)*s*1.45)],fill=(255,255,255,255),width=3*SS)
            continue
        d.ellipse([x-a_,y-b_,x+a_,y+b_],outline=(36,72,140,255),width=max(2,int(s*.09)))
        g=s*.10
        for k,c in enumerate(((120,222,255,255),(255,140,214,255),(255,232,130,255))): d.arc([x-a_+g*(1+k),y-b_+g*(1+k),x+a_-g*(1+k),y+b_-g*(1+k)],20+k*70+360*t,130+k*70+360*t,fill=c,width=max(2,int(g*1.1)))
        d.ellipse([x-a_*.58,y-b_*.62,x-a_*.22,y-b_*.30],fill=(255,255,255,255)); d.ellipse([x+a_*.36,y+b_*.40,x+a_*.52,y+b_*.56],fill=(255,255,255,255))
    return np.asarray(im,float)
def ipe(t,fr):
    def flores(d,seg,fr,t):
        def flor(x,y,s,q,c1,c2):
            for esc,c in((1.22,(110,58,6,255)),(1,c1)):
                for k in range(5): a=q+k*2*math.pi/5; X0=x+math.cos(a)*s*.62; Y0=y+math.sin(a)*s*.62; e=s*.52*esc; d.ellipse([X0-e,Y0-e,X0+e,Y0+e],fill=c)
            for k in range(5): a=q+k*2*math.pi/5; X0=x+math.cos(a)*s*.72; Y0=y+math.sin(a)*s*.72; e=s*.24; d.ellipse([X0-e,Y0-e,X0+e,Y0+e],fill=c2)
            e=s*.30; d.ellipse([x-e,y-e,x+e,y+e],fill=(214,104,18,255))
        for P in seg:
            for i in range(10,250,15):
                x,y,z,g,s=P[i]
                if (z>=0)!=bool(fr) or (fr and g<.004*W): continue
                flor(x,y,.050*W*math.sin(math.pi*s)**.4,i+2*math.pi*t/5,(255,208,32,255) if fr else (232,168,20,255),(255,240,130,255) if fr else (255,208,60,255))
        r=np.random.RandomState(2)
        for i in range(12): # pétalas que caem
            u=(r.rand()+t)%1; a=2*math.pi*r.rand(); 
            if (math.sin(a)>=0)!=bool(fr): continue
            x=(math.cos(a)*.76+.06*math.sin(2*math.pi*(u*2))+1)/2*W; y=(.05+u*.88)*W; s=.022*W; q=u*9+i
            for k,c in((1.4,(110,58,6,255)),(1,(255,214,48,255))): d.polygon([(x+math.cos(q)*s*k*1.5,y+math.sin(q)*s*k*1.5),(x-math.sin(q)*s*k*.8,y+math.cos(q)*s*k*.8),(x-math.cos(q)*s*k*1.5,y-math.sin(q)*s*k*1.5),(x+math.sin(q)*s*k*.8,y-math.cos(q)*s*k*.8)],fill=c)
    return helice(t,fr,[(0,1.4,.05,.92,.70,.46,.030,1),(.5,1.4,.05,.92,.70,.46,.030,1)],0,('#1c1208','#5d3a1c','#8a5c2c','#c99650'),flores)
def pauta(t,fr):
    def notas(d,seg,fr,t):
        P=seg[2]
        for j,i in enumerate(range(12,250,24)):
            x,y,z,g,s=P[i]
            if (z>=0)!=bool(fr) or (fr and g<.0015*W): continue
            e=.036*W*math.sin(math.pi*s)**.4*(1+.2*z); y+=(-1)**j*.030*W; cor=((255,206,64,255),(255,110,150,255),(110,214,255,255))[j%3]; esc=(24,18,54,255)
            for k,c in((1.45,esc),(1,cor)):
                q=e*k; o=e*(k-1)
                d.ellipse([x-q*1.15,y-q*.85,x+q*1.15,y+q*.85],fill=c); d.rectangle([x+e*.72-o,y-e*4.2-o,x+e*1.12+o,y+o],fill=c)
                d.polygon([(x+e*.72-o,y-e*4.2-o),(x+e*2.6+o,y-e*3.0-o),(x+e*2.5+o,y-e*1.7+o),(x+e*1.1,y-e*2.9+o)],fill=c)
    im=helice(t,fr,[(0,1.35,.10+i*.030,.80+i*.030,.74,.48,.016,1) for i in range(5)],0,('#181236','#7a5cff','#c9b8ff','#ffffff'),notas)
    return fagulhas(im,t,'#ffd15c','#ffffff',8,71+fr,tam=.014)
def noite(t,fr):
    im=fazer_chama('noite',seed=11,altura=.98,afina=1.1)(t,fr); I=Image.new('RGBA',(W,W),(255,214,90,0)); d=ImageDraw.Draw(I); r=np.random.RandomState(22+fr); a_=im[...,3]
    for i in range(30 if not fr else 9):
        x=(r.uniform(-.7,.7)+1)/2*W; y=(1-r.uniform(.10,.80 if not fr else .2))*W; b=.35+.65*abs(math.sin(math.pi*(t+r.rand()))); s=r.uniform(.008,.024)*W*b
        if a_[int(y),int(x)]<200: continue
        p=[(x+math.cos(k*math.pi/4)*s*(1.6 if k%2==0 else .5),y+math.sin(k*math.pi/4)*s*(1.6 if k%2==0 else .5)) for k in range(8)]; d.polygon(p,fill=(255,236,150,255))
    if not fr:
        for i,(cx,cc) in enumerate(((-.66,(232,64,80)),(.64,(255,180,40)),(-.30,(60,190,150)))): # balõezinhos de papel subindo
            u=(t+i/3)%1; x=(cx+.05*math.sin(2*math.pi*u*2)+1)/2*W; y=(1-(.12+u*.78))*W; s=.055*W*math.sin(math.pi*u)**.4
            d.polygon([(x,y-s*1.5),(x+s,y-s*.2),(x+s*.45,y+s),(x-s*.45,y+s),(x-s,y-s*.2)],fill=(18,14,40,255)); q=s*.80; d.polygon([(x,y-q*1.5),(x+q,y-q*.2),(x+q*.45,y+q),(x-q*.45,y+q),(x-q,y-q*.2)],fill=cc+(255,)); d.polygon([(x,y-q*1.5),(x+q*.4,y-q*.2),(x+q*.2,y+q),(x-q*.2,y+q),(x-q*.4,y-q*.2)],fill=(255,240,200,255)); d.ellipse([x-q*.28,y+q*.8,x+q*.28,y+q*1.5],fill=(255,150,40,255))
    return over(im,np.asarray(I,float))
def renda(): # toalhinha de crochê da Dona Chica: o desenho aceso no chão dos míticos
    M=2048; im=Image.new('L',(M,M),0); d=ImageDraw.Draw(im); c=M/2
    def aro(R0,w): d.ellipse([c-R0-w,c-R0-w,c+R0+w,c+R0+w],outline=255,width=int(w*2))
    P=lambda R0,a:(c+math.cos(a)*R0,c+math.sin(a)*R0)
    def bola(R0,a,s,w=0): x,y=P(R0,a); d.ellipse([x-s,y-s,x+s,y+s],**({'fill':255} if not w else {'outline':255,'width':w}))
    for R0,w in((960,0),(120,7),(250,6),(268,4),(470,7),(496,4),(720,8),(752,4)): 
        if w: aro(R0,w)
    for k in range(8): # flor do meio
        a=k*math.pi/4; pts=[P(120,a-.20),P(190,a-.24),P(244,a),P(190,a+.24),P(120,a+.20)]; d.line(pts,fill=255,width=11,joint='curve'); bola(178,a,15)
    bola(0,0,54); [bola(84,k*math.pi/6,11) for k in range(12)]
    for k in range(16): # leque de pontos altos
        a=k*math.pi/8
        for j in range(-3,4): d.line([P(272,a),P(452,a+j*.052)],fill=255,width=8); bola(456,a+j*.052,11)
        d.line([P(272,a+math.pi/16),P(330,a+math.pi/16)],fill=255,width=7); bola(344,a+math.pi/16,17,7)
    for k in range(24): # abacaxizinhos do crochê
        a=k*math.pi/12
        for s_ in(-1,1): d.line([P(500,a),P(560,a+s_*.075),P(640,a+s_*.062),P(706,a)],fill=255,width=10,joint='curve')
        for q in range(4): d.line([P(545+q*36,a-.05+q*.006),P(575+q*30,a+.05-q*.006)],fill=255,width=6); d.line([P(545+q*36,a+.05-q*.006),P(575+q*30,a-.05+q*.006)],fill=255,width=6)
        bola(604,a+math.pi/24,20,8); bola(604,a+math.pi/24,7)
    for k in range(32): # barrado de concha com bolinhas
        a=k*math.pi/16
        for j in range(-4,5): d.line([P(756,a),P(872-abs(j)*7,a+j*.019)],fill=255,width=7)
        d.line([P(876-abs(j)*7,a+j*.0205) for j in range(-4,5)],fill=255,width=11,joint='curve')
        for j in range(-2,3): bola(912-abs(j)*12,a+j*.040,12)
    g=im.resize((1024,1024),Image.LANCZOS); o=Image.new('RGBA',(1024,1024),(255,255,255,0)); o.putalpha(g); o.save('out/au_renda.png')
TIPOS={'fogo':fazer_chama('fogo'),'fatuo':fazer_chama('fatuo',seed=2,altura=1.02,afina=1.15),'maldito':fazer_chama('maldito',seed=4,altura=1.0,afina=1.45,turb=1.5),
 'peconha':fazer_chama('peconha',seed=6,altura=.86,afina=.8,turb=.8),'sangue':fazer_chama('sangue',seed=8,altura=1.0,afina=1.7,turb=.7),
 'sombra':sombra,'agua':agua,'vento':vento,'encanto':encanto,'mata':mata,'raio':raio,'luz':luz,'gelo':gelo,'sabao':sabao,'ipe':ipe,'pauta':pauta,'noite':noite}
def folha(n):
    for lado,fr in(('t',0),('f',1)):
        o=Image.new('RGBA',(4*Q,4*Q))
        for i in range(N):
            a=TIPOS[n](i/N,fr); p=a.copy(); p[...,:3]*=p[...,3:]/255 # reduz com alfa pré-multiplicado: sem franja
            p=p.reshape(Q,SS,Q,SS,4).mean((1,3)); al=p[...,3:]; c=np.where(al>0.5,p[...,:3]*255/np.maximum(al,.5),a[::SS,::SS,:3])
            q=np.dstack([c,al]).clip(0,255); q[:2]*=[1,1,1,0]; q[-2:]*=[1,1,1,0]; q[:,:2]*=[1,1,1,0]; q[:,-2:]*=[1,1,1,0] # respiro entre quadros
            o.paste(Image.fromarray(q.astype('uint8'),'RGBA'),((i%4)*Q,(i//4)*Q))
        o.save(f'out/au_{n}_{lado}.png')
if __name__=='__main__' and sys.argv[1:]==['renda']: renda(); sys.exit()
if __name__=='__main__':
    for n in sys.argv[1:] or TIPOS: folha(n); print(n,flush=True)

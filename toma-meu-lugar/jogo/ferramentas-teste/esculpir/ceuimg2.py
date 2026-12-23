# Sol de cordel com 6 caras, lua de queijo com 8 mordidas e faixa de arco-íris em pincelada.
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
from math import *
S=1024; c=512; INK=(150,70,16)
def salva(im,n): im.resize((512,512),Image.LANCZOS).save('out/%s.png'%n)
# ---------------- sol
def sol(nome,giro=0,cara='riso',cor=((255,226,110),(255,244,190),(255,214,92),(255,190,84))):
    im=Image.new('RGBA',(S,S)); D=ImageDraw.Draw(im); base,aro,r1,boch=cor
    # raios alternados: chama ondulada e lança entalhada
    for k in range(16):
        t=k*pi/8+giro
        if k%2==0:
            L=490; pts=[]
            for i in range(13):
                u=i/12; w=(1-u)**.8*58; s=sin(u*7+giro*20)*22*u; r=285+(L-285)*u; pts.append((r,s+w,s-w))
            P=[(c+cos(t)*r-sin(t)*a,c+sin(t)*r+cos(t)*a) for r,a,b in pts]+[(c+cos(t)*r-sin(t)*b,c+sin(t)*r+cos(t)*b) for r,a,b in reversed(pts)]
            D.polygon(P,fill=r1,outline=INK,width=9)
        else:
            w=.12; D.polygon([(c+cos(t-w)*288,c+sin(t-w)*288),(c+cos(t)*415,c+sin(t)*415),(c+cos(t+w)*288,c+sin(t+w)*288)],fill=aro,outline=INK,width=9)
            for g in (320,345,368): h=w*(415-g)/127*.75; D.line((c+cos(t-h)*g,c+sin(t-h)*g,c+cos(t+h)*g,c+sin(t+h)*g),fill=INK,width=6)
    D.ellipse((c-300,c-300,c+300,c+300),fill=aro,outline=INK,width=12); D.ellipse((c-254,c-254,c+254,c+254),fill=base,outline=INK,width=9)
    for k in range(48): t=k*pi/24; D.line((c+cos(t)*264,c+sin(t)*264,c+cos(t)*286,c+sin(t)*286),fill=INK,width=7)
    # hachura de madeira na sombra do rosto
    for k in range(13):
        t=.35+k*.075; r=236-abs(k-6)*2; D.line((c+cos(t)*r,c+sin(t)*r,c+cos(t)*(r-44+abs(k-6)*5),c+sin(t)*(r-44+abs(k-6)*5)),fill=(226,150,44),width=8)
    o=INK
    for s in (-1,1): D.ellipse((c+s*168-46,c+34,c+s*168+46,c+112),fill=boch); [D.line((c+s*168-20+q*20,c+56,c+s*168-28+q*20,c+92),fill=o,width=6) for q in range(3)]
    D.line((c+6,c-70,c-34,c+44,c+16,c+54),fill=o,width=17,joint='curve')
    def olho_aberto(s,dx=0,h=52):
        x=c+s*108; D.ellipse((x-56,c-50-h,x+56,c-50+h),fill=(255,252,240),outline=o,width=12); D.ellipse((x-26+dx,c-50-26,x+26+dx,c-50+26),fill=(60,40,30)); D.ellipse((x-16+dx,c-72,x+2+dx,c-54),fill=(255,255,255))
        for q in (-1,0,1): D.line((x+q*34,c-52-h,x+q*46,c-80-h),fill=o,width=9)
    def olho_riso(s): x=c+s*108; D.arc((x-62,c-96,x+62,c+16),195,345,fill=o,width=20)
    def olho_dorme(s): x=c+s*108; D.arc((x-60,c-120,x+60,c-14),20,160,fill=o,width=18); [D.line((x+q*34,c-22+abs(q)*-8,x+q*42,c+6-abs(q)*8),fill=o,width=9) for q in (-1,0,1)]
    def boca_riso(g=0): D.pieslice((c-128,c-18,c+128,c+186),18,162,fill=(120,40,24),outline=o,width=13); D.pieslice((c-60,c+90,c+60,c+184),30,150,fill=(238,110,90)); D.rectangle((c-96,c+98,c+96,c+118),fill=(255,250,235),outline=o,width=7)
    def sobr(s,t=0): x=c+s*108; D.line((x-58,c-150+t*s,x+58,c-150-t*s),fill=o,width=17)
    if cara=='riso': olho_aberto(-1); olho_aberto(1); boca_riso()
    if cara=='pisca': olho_aberto(-1,8); olho_riso(1); boca_riso()
    if cara=='sono':
        olho_dorme(-1); olho_aberto(1,0,22); sobr(-1); sobr(1); D.arc((c-70,c+70,c+70,c+140),20,160,fill=o,width=15)
        D.polygon([(c-250,c-190),(c-196,c-318),(c-120,c-420),(c-20,c-478),(c+90,c-488),(c+210,c-462),(c+320,c-404),(c+410,c-312),(c+366,c-300),(c+290,c-352),(c+232,c-352),(c+224,c-290),(c+246,c-205)],fill=(90,120,210),outline=o,width=12)  # touca de dormir
        D.ellipse((c+356,c-350,c+440,c-266),fill=(255,250,240),outline=o,width=10); [D.ellipse((c-150+q*110,c-290-q*28,c-110+q*110,c-250-q*28),fill=(255,226,110)) for q in range(4)]
        D.rounded_rectangle((c-276,c-226,c+266,c-164),30,fill=(255,250,240),outline=o,width=10)
    if cara=='oculos':
        for s in (-1,1): D.rounded_rectangle((c+s*114-92,c-112,c+s*114+92,c+14),44,fill=(34,40,58),outline=o,width=12); D.line((c+s*114-54,c-84,c+s*114-8,c-84),fill=(150,200,255),width=15); D.line((c+s*114-54,c-54,c+s*114-30,c-54),fill=(150,200,255),width=12)
        D.line((c-30,c-70,c+30,c-70),fill=(34,40,58),width=26); D.arc((c-130,c-20,c+110,c+160),22,140,fill=o,width=22); D.ellipse((c+175,c-205,c+215,c-140),fill=(130,205,255),outline=o,width=8)
    if cara=='bocejo': olho_dorme(-1); olho_dorme(1); sobr(-1,-14); sobr(1,-14); D.ellipse((c-72,c+66,c+72,c+216),fill=(120,40,24),outline=o,width=14); D.pieslice((c-50,c+130,c+50,c+230),200,340,fill=(238,110,90)); D.ellipse((c+215,c-30,c+245,c+22),fill=(130,205,255),outline=o,width=7)
    if cara=='noiva':  # chuva com sol: casamento de viúva
        olho_riso(-1); olho_riso(1); boca_riso()
        D.pieslice((c-330,c-440,c+330,c+110),188,352,fill=(255,255,255,205)); [D.ellipse((c+cos(a)*305-30,c-165+sin(a)*245-30,c+cos(a)*305+30,c-165+sin(a)*245+30),fill=(255,255,255),outline=(214,190,170),width=6) for a in [pi+.12+q*(pi-.24)/11 for q in range(12)]]
        for q,f in enumerate(((255,120,150),(255,255,255),(255,170,90),(255,255,255),(255,120,150))): x=c-150+q*75; y=c-268-26*(2-abs(q-2)); [D.ellipse((x+cos(a)*20-17,y+sin(a)*20-17,x+cos(a)*20+17,y+sin(a)*20+17),fill=f,outline=o,width=4) for a in [k*pi*2/5 for k in range(5)]]; D.ellipse((x-12,y-12,x+12,y+12),fill=(255,214,60))
    salva(im.filter(ImageFilter.GaussianBlur(1)),nome)
OURO=((255,196,96),(255,226,160),(255,150,70),(255,130,80))
sol('sol_riso1'); sol('sol_riso2',.1); sol('sol_pisca',.05,'pisca'); sol('sol_sono',0,'sono',((255,206,120),(255,232,176),(255,170,96),(255,150,100))); sol('sol_oculos',.03,'oculos',((255,236,120),(255,250,214),(255,228,96),(255,180,84))); sol('sol_bocejo',.02,'bocejo',OURO); sol('sol_noiva',.04,'noiva')
# ---------------- lua: a mesma peça de queijo, cada noite mais comida
y,x=np.mgrid[-1:1:S*1j,-1:1:S*1j]; q=np.hypot(x,y); ang=np.arctan2(y,x)
F=lambda a,b,s: np.sin(x*a+y*b+s)
base=np.array([255,242,206.])*(1-.17*np.clip((x*.5+y*.7)+.25,0,1)[...,None]**1.4)+(F(6,3,1)*3+F(17,-9,2)*2+F(-31,22,4)*1.6)[...,None]*np.array([1,1.1,1.6])
g=np.abs(((x*.8+y*.6+.035*np.sin(y*6))%.34)-.17); bar=np.clip((.036-g)/.012,0,1)[...,None]; base=base*(1-bar*.8)+np.array([186,112,48.])*bar*.8; halo=np.exp(-(((g-.045)/.02)**2))[...,None]*(1-bar); base=base*(1-halo*.18)+np.array([224,160,80.])*halo*.18
def furo(cx,cy,r):
    global base
    d=np.hypot(x-cx,y-cy); m=np.clip((r-d)/.012,0,1)[...,None]; sh=np.clip((np.hypot(x-cx-.03,y-cy-.04)-r*.72)/.06,0,1)[...,None]; base=base*(1-m)+m*(np.array([232,198,138.])*(1-sh)+np.array([168,122,70.])*sh)
    rim=np.exp(-((d-r-.012)/.012)**2)[...,None]*np.clip((x-cx+y-cy)/r,0,1)[...,None]; base=base*(1-rim*.6)+255*rim*.6
for f in ((-.42,-.42,.12),(.44,.34,.15),(-.2,.6,.09),(.6,-.3,.08),(-.68,.18,.07),(.12,-.72,.09),(.2,.72,.05),(-.1,-.55,.04)): furo(*f)
for px,py in np.random.default_rng(4).uniform(-.8,.8,(46,2)):  # orégano
    if hypot(px,py)<.84: a=px*9; u=(x-px)*cos(a)+(y-py)*sin(a); v=-(x-px)*sin(a)+(y-py)*cos(a); m=np.clip((1-np.hypot(u/.022,v/.009))*3,0,1)[...,None]; base=base*(1-m)+np.array([86,116,52.])*m
disc=.9
def lua(nome,k,cara):
    al=np.clip((disc-q)/.008,0,1); edge=np.zeros_like(q)
    # mordidas entram pela direita, com marca de dentinho
    rr=np.random.default_rng(8); B=[]
    L=[(.98,-.2,.3),(.8,.42,.34),(.66,-.52,.36),(.42,.08,.42),(.26,.62,.4),(.12,-.6,.44),(-.12,.1,.46)][:k]
    for bx,by,br in L:
        t=np.arctan2(y-by,x-bx); d=np.hypot(x-bx,y-by)-br+.028*np.abs(np.sin(t*7)); al*=np.clip(d/.008,0,1); edge=np.maximum(edge,np.exp(-(np.clip(d,0,9)/.05)**2))
    from scipy.ndimage import label
    lb,nn=label(al>.02)
    if nn>1: al=al*(lb==np.bincount(lb.ravel())[1:].argmax()+1)
    edge=edge*(al>0)
    col=base*(1-edge[...,None]*.75)+np.array([255,250,228.])*edge[...,None]*.75
    glow=np.exp(-((q-disc).clip(0)/.035)**2)*.22*(al.max()); A=np.maximum(al,glow*(k==0))
    im=Image.fromarray(np.dstack([col.clip(0,255),A.clip(0,1)*255]).astype(np.uint8)); D=ImageDraw.Draw(im); o=(120,74,40); X=lambda a:int(c+a*c)
    ex=-.22 if k<4 else -.47
    if cara and k<6:
        for s in (-1,1):
            u=ex+s*.17
            if cara=='dorme': D.arc((X(u-.1),X(-.12),X(u+.1),X(.04)),20,160,fill=o,width=15)
            elif cara=='susto': D.ellipse((X(u-.09),X(-.17),X(u+.09),X(.03)),fill=(255,255,255),outline=o,width=9); D.ellipse((X(u-.01),X(-.1),X(u+.06),X(-.03)),fill=(50,34,26))
        if cara=='dorme': D.arc((X(ex-.12),X(.02),X(ex+.12),X(.2)),25,155,fill=o,width=14)
        else: D.ellipse((X(ex-.06),X(.12),X(ex+.06),X(.24)),fill=(120,50,36),outline=o,width=8)
        for s in (-1,1): D.ellipse((X(ex+s*.29-.06),X(.03),X(ex+s*.29+.06),X(.11)),fill=(244,170,130))
    if k>=1:  # o ratinho mora na última mordida
        bx,by,br=L[-1]; m,n=X(min(bx-br*.35,.62)),X(by+br*.42); s=1.0
        D.ellipse((m-58,n-44,m+52,n+50),fill=(150,144,160),outline=(60,50,64),width=7); D.ellipse((m-104,n-62,m-14,n+16),fill=(166,160,176),outline=(60,50,64),width=7)
        for e in (-84,-34): D.ellipse((m+e-24,n-96,m+e+24,n-46),fill=(240,170,180),outline=(60,50,64),width=7)
        D.ellipse((m-84,n-36,m-66,n-16),fill=(30,24,34)); D.ellipse((m-112,n-22,m-94,n-6),fill=(240,120,140)); D.arc((m+20,n-20,m+130,n+70),300,120,fill=(240,170,180),width=11); D.ellipse((m-44,n+6,m-18,n+30),fill=(166,160,176),outline=(60,50,64),width=5); D.polygon([(m-70,n+4),(m-36,n+2),(m-50,n+30)],fill=(255,240,190),outline=(60,50,64),width=4)
    salva(im,nome)
for k,f in enumerate(('dorme','susto','susto','susto','susto','susto',None,None)): lua('lua_%d'%k,k,f)
# ---------------- faixa do arco-íris: tinta escorrida, com brilho e estrela; a faixa se repete na horizontal
W,H=1024,256; y,x=np.mgrid[0:H,0:W]; u=x/W*2*pi; v=y/H; w=v+.012*np.sin(u*3)+.008*np.sin(u*7+v*9)
C=np.array([[236,52,64],[250,132,40],[255,216,60],[96,200,88],[64,176,236],[84,96,214],[166,78,196.]]); t=np.clip((w-.07)/.86,0,.999)*7; i=t.astype(int); f=np.clip((t-i-.82)/.18,0,1)[...,None]; col=C[i]*(1-f)+C[np.minimum(i+1,6)]*f
cerda=.5+.5*np.sin(v*420+3*np.sin(u*2)+2*np.sin(u*5)); luz=np.clip(np.sin(u*2+v*5),0,1)**6; col=col*(.9+.1*cerda[...,None])+255*(luz*.35)[...,None]
al=np.clip((w-.05)/.04,0,1)*np.clip((.95-w)/.04,0,1)*(.66+.14*cerda+.2*luz); im=Image.fromarray(np.dstack([col.clip(0,255),al.clip(0,1)*255]).astype(np.uint8)); D=ImageDraw.Draw(im); r=np.random.default_rng(6)
for _ in range(34): a,b,s=r.integers(20,W-20),r.integers(24,H-24),r.uniform(3,10); D.polygon([(a+cos(k*pi/4)*(s if k%2==0 else s*.3),b+sin(k*pi/4)*(s if k%2==0 else s*.3)) for k in range(8)],fill=(255,255,255,235))
im.save('out/arco_faixa.png')
sh=Image.new('RGB',(1680,740),(86,140,200)); ImageDraw.Draw(sh).rectangle((0,240,1680,480),fill=(28,34,80))
for j,n in enumerate(('riso1','pisca','sono','oculos','bocejo','noiva')): p=Image.open('out/sol_%s.png'%n).resize((236,236)); sh.paste(p,(j*250+4,2),p)
for k in range(8): p=Image.open('out/lua_%d.png'%k).resize((200,200)); sh.paste(p,(k*208+4,260),p)
p=Image.open('out/arco_faixa.png'); sh.paste(p,(10,482),p); sh.save('ceu2.png')

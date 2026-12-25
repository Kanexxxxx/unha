# Desenhos do clima (v82): risco de chuva em pé, cortina d'água, geada de canto de tela e poeira de neve.
from PIL import Image, ImageDraw, ImageFilter
import numpy as np, math, random
def salva(a,n):
    a=a.convert('L'); w=Image.new('L',a.size,255); Image.merge('RGBA',(w,w,w,a)).save('out/cl_%s.png'%n)
S=512
# risco: fio em pé, ponta fina em cima e gota gorda embaixo
y,x=np.mgrid[0:S,0:S]; v=y/S; w=2+9*np.clip(v,0,1)**2.2
al=np.exp(-((x-256)/w)**2)*np.clip((v-.03)/.75,0,1)**1.3*np.clip((.985-v)/.03,0,1)
salva(Image.fromarray((np.clip(al*1.25,0,1)*255).astype('u1')).resize((256,256),Image.LANCZOS),'risco')
# cortina: muitos fios de tamanhos diferentes, some nas bordas para não aparecer quadrado
random.seed(7); im=Image.new('L',(1024,1024),0)
acc=np.zeros((1024,1024))
for i in range(210):
    X=random.gauss(512,210); L=random.uniform(110,360); Y=random.uniform(20,1000-L); b=random.uniform(.18,.75); ww=random.uniform(1.0,2.4)
    x0,x1=int(max(0,X-8)),int(min(1023,X+8)); 
    if x1<=x0: continue
    yy,xx=np.mgrid[int(Y):int(Y+L),x0:x1]; t=(yy-Y)/L
    acc[int(Y):int(Y+L),x0:x1]=np.maximum(acc[int(Y):int(Y+L),x0:x1],b*np.exp(-((xx-X)/ww)**2)*np.sin(np.clip(t,0,1)*math.pi)**.7)
yy,xx=np.mgrid[0:1024,0:1024]; edge=np.clip(1-np.abs(xx-512)/512,0,1)**.6*np.clip(1-np.abs(yy-512)/512,0,1)**.6
salva(Image.fromarray((np.clip(acc*edge*1.3,0,1)*255).astype('u1')).resize((512,512),Image.LANCZOS),'cortina')
# geada: samambaia de gelo que cresce do canto (0,0). Agulhas com espinhos a 60 graus, como cristal de verdade
def geada(seed,n):
    r=random.Random(seed); N=2048; im=Image.new('L',(N,N),0); d=ImageDraw.Draw(im)
    def agulha(x,y,a,L,w,nv,br):
        if L<14: return
        px,py=x,y; seg=max(4,int(L/(48 if nv==0 else 30))); a0=a
        for i in range(seg):
            t=i/seg; a+=r.gauss(0,.022); q=L/seg; nx,ny=px+math.cos(a)*q,py+math.sin(a)*q
            c=int(255*br*(1-.45*t)); d.line((px,py,nx,ny),fill=c,width=max(1,int(w*(1-t*.8))))
            if nv<3 and i>0:
                for s in (-1,1):
                    if r.random()<.8: agulha(nx,ny,a+s*math.radians(60+r.gauss(0,3)),L*(.3 if nv==0 else .26)*(1-t*.75)*r.uniform(.6,1.15),w*.6,nv+1,br*.86)
            px,py=nx,ny
    for k in range(6):
        a=math.radians(3+84*k/5+r.gauss(0,3)); agulha(-20,-20,a,r.uniform(.55,1)*N*(.95 if k in(0,5) else .72),13,0,1)
    for k in range(9): # tufos curtos nas duas beiradas
        u=r.uniform(.1,.9)*N; agulha(u,-10,math.radians(90+r.gauss(0,16)),r.uniform(.06,.2)*N*(1.15-u/N),10,1,.9); agulha(-10,u,math.radians(r.gauss(0,16)),r.uniform(.06,.2)*N*(1.15-u/N),10,1,.9)
    a=np.asarray(im).astype(float)/255; g=np.asarray(im.filter(ImageFilter.GaussianBlur(26))).astype(float)/255
    yy,xx=np.mgrid[0:N,0:N]/N; rr=np.hypot(xx,yy); vel=np.clip(1-rr/.62,0,1)**1.5*.62  # véu fosco no canto
    fio=np.asarray(im.filter(ImageFilter.GaussianBlur(5))).astype(float)/255; o=np.clip(np.clip(a-fio*.55,0,1)*1.7+g*.16+vel*.55,0,.96)*np.clip((1.02-rr)/.25,0,1)
    salva(Image.fromarray((o*255).astype('u1')).resize((512,512),Image.LANCZOS),n)
geada(3,'geada1'); geada(11,'geada2')
sh=Image.new('RGB',(5*300,300),(40,70,110))
for i,n in enumerate(('risco','cortina','geada1','geada2')):
    q=Image.open('out/cl_%s.png'%n).resize((290,290),Image.LANCZOS); sh.paste(q,(i*300+5,5),q)
p=Image.open('out/fx_pingo.png').resize((290,290)); sh.paste(p,(1205,5),p)
sh.save('clima_folha.png')

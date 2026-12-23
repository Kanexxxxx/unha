# Mapa ilustrado do mundo + ícones do tempo + partículas de chuva. Saída em out/ui_*.png e out/fx_*.png
from PIL import Image, ImageDraw, ImageFilter
import numpy as np, math
from scipy.ndimage import zoom, gaussian_filter, binary_dilation
INK=(27,34,48)
def hx(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))
# ---------------- mapa
d=np.load('../map/sat.npz'); h,wat,rd,reg=d['h'],d['wat'],d['rd'],d['reg']; W=1536; n=h.shape[0]
up=lambda a,o=1: zoom(a.astype(float),W/n,order=o)
PAL=['3c3c46','e9b45a','2f8a4a','6fbf58','8f83b0','eef6fb','b0563c','e2703a','edc844']
H=up(h); land=gaussian_filter(up((h>-34)*1.),2.2)>.5; img=np.zeros((W,W,3))
idx=np.arange(9); lab=np.stack([gaussian_filter(up((reg==i)*1.),2.6) for i in idx],-1); lab[...,0]=0; R=lab.argmax(-1)
pal=np.array([hx(p) for p in PAL],float); img=pal[R]
yy,xx=np.mgrid[0:W,0:W]; wx=(xx+.5)/W*2240-1120; wz=(yy+.5)/W*2240-1120; rr=np.hypot(wx,wz); yard=rr<196; img[yard]=hx('8fcf5c')
gy,gx=np.gradient(gaussian_filter(H,3)); sh=np.clip(1+(gx+gy)*.55,.62,1.28); lev=np.round(sh*5)/5; img=img*lev[...,None]
hat=((xx+yy)%9<2)&(lev<.95); img[hat]*=.86  # hachura de xilogravura na sombra
bord=np.zeros((W,W),bool)
for dy,dx in ((0,2),(2,0)): bord|=np.roll(R,(dy,dx),(0,1))!=R
bord=binary_dilation(bord,iterations=1)&land&(rr>200); img[bord]=img[bord]*.35+np.array(INK)*.65
road=gaussian_filter(up(rd*1.),1.6)>.42; ro=binary_dilation(road,iterations=3); img[ro&land]=hx('7a4a2c'); img[road&land]=hx('ffe9bd')
wm=gaussian_filter(up(wat*1.),2)>.5; wo=binary_dilation(wm,iterations=3); img[wo&land]=INK; img[wm&land]=hx('3f9fe0'); img[wm&land&(np.sin(yy*.35+np.sin(xx*.1)*2)>.82)]=hx('9fd8ff')
out=binary_dilation(land,iterations=9); im=np.zeros((W,W,4),np.uint8); im[...,:3]=np.clip(img,0,255); im[~land,:3]=INK; im[...,3]=(gaussian_filter(out*1.,1)*255).astype(np.uint8); im=Image.fromarray(im); D=ImageDraw.Draw(im); px=lambda x,z:((x+1120)/2240*W,(z+1120)/2240*W)
rng=np.random.default_rng(5)
def tree(x,y,s,c): D.rectangle((x-s*.12,y,x+s*.12,y+s*.5),fill=INK); D.ellipse((x-s*.5,y-s*.7,x+s*.5,y+s*.3),fill=c,outline=INK,width=3)
def pine(x,y,s,c): [D.polygon([(x,y-s*(1-.3*k)),(x-s*(.3+.12*k),y-s*(.4-.35*k)),(x+s*(.3+.12*k),y-s*(.4-.35*k))],fill=c,outline=INK) for k in range(3)]
def mont(x,y,s,c): D.polygon([(x-s,y+s*.5),(x-s*.1,y-s*.8),(x+s*.8,y+s*.5)],fill=c,outline=INK); D.line([(x-s,y+s*.5),(x-s*.1,y-s*.8),(x+s*.8,y+s*.5)],fill=INK,width=4); D.polygon([(x-s*.1,y-s*.8),(x-s*.4,y-s*.3),(x-s*.1,y-s*.4),(x+s*.2,y-s*.28)],fill=(255,255,255))
def cacto(x,y,s,c): D.line((x,y+s*.6,x,y-s*.7),fill=INK,width=int(s*.42)); D.line((x-s*.5,y-s*.3,x-s*.5,y,x,y+s*.1),fill=INK,width=int(s*.34)); D.line((x+s*.5,y-s*.5,x+s*.5,y-s*.1,x,y),fill=INK,width=int(s*.34)); D.line((x,y+s*.55,x,y-s*.63),fill=c,width=int(s*.22)); D.line((x-s*.5,y-s*.26,x-s*.5,y,x,y+s*.1),fill=c,width=int(s*.16)); D.line((x+s*.5,y-s*.46,x+s*.5,y-s*.1,x,y),fill=c,width=int(s*.16))
def milho(x,y,s,c): D.line((x,y+s*.6,x,y-s*.3),fill=hx('3f7a2c'),width=5); D.ellipse((x-s*.2,y-s*.8,x+s*.2,y+s*.1),fill=c,outline=INK,width=3); D.arc((x-s*.5,y-s*.2,x+.1*s,y+s*.7),200,330,fill=hx('3f7a2c'),width=5)
def picole(x,y,s,c): D.rectangle((x-s*.08,y+s*.2,x+s*.08,y+s*.7),fill=hx('d8a868'),outline=INK); D.rounded_rectangle((x-s*.32,y-s*.7,x+s*.32,y+s*.3),s*.3,fill=c,outline=INK,width=3)
def barraca(x,y,s,c): D.rectangle((x-s*.5,y,x+s*.5,y+s*.5),fill=hx('8a5a34'),outline=INK,width=3); [D.polygon([(x-s*.6+k*s*.3,y),(x-s*.3+k*s*.3,y),(x-s*.25+k*s*.18,y-s*.5),(x-s*.42+k*s*.2,y-s*.5)],fill=c if k%2 else (255,255,255),outline=INK) for k in range(4)]
def fogo(x,y,s,c): D.ellipse((x-s*.6,y-s*.1,x+s*.6,y+s*.6),fill=INK); D.polygon([(x-s*.35,y),(x-s*.1,y-s*.8),(x+.05*s,y-s*.35),(x+s*.2,y-s*.65),(x+s*.4,y)],fill=c,outline=INK)
def palm(x,y,s,c): D.line((x,y+s*.6,x+s*.1,y-s*.4),fill=INK,width=6); [D.line((x+s*.1,y-s*.4,x+s*.1+math.cos(a)*s*.6,y-s*.4+math.sin(a)*s*.35-.1*s),fill=c,width=7) for a in (0,.8,2.3,3.14,4,5.4)]
ST={1:(barraca,['e0503a'],30),2:(tree,['1f6a38','2f8a48','257a40'],26),3:(palm,['1f7a3c'],28),4:(mont,['7a6ea0','6a5e92'],36),5:(picole,['7fd0f4','ff9ac0','fff0b0'],27),6:(fogo,['ff8a2e'],28),7:(cacto,['4f9a4a'],26),8:(milho,['ffd23a'],25)}
used=[]
for t in range(5200):
    x,z=rng.uniform(-960,960,2); i=int((z+1120)/2240*W),int((x+1120)/2240*W); k=R[i]
    if k==0 or yard[i] or np.hypot(x,z)<240 or np.hypot(x,z)>930 or not land[i] or ro[max(0,i[0]-20):i[0]+24,max(0,i[1]-22):i[1]+22].any() or wo[max(0,i[0]-20):i[0]+24,max(0,i[1]-22):i[1]+22].any(): continue
    fn,cs,s=ST[k]; gap={2:58,8:66}.get(k,92)
    if any((x-a)**2+(z-b)**2<gap**2 for a,b in used) or R[max(0,i[0]-22):i[0]+22,max(0,i[1]-22):i[1]+22].min()!=k or R[max(0,i[0]-22):i[0]+22,max(0,i[1]-22):i[1]+22].max()!=k: continue
    used.append((x,z)); 
for x,z in sorted(used,key=lambda q:q[1]): k=R[int((z+1120)/2240*W),int((x+1120)/2240*W)]; fn,cs,s=ST[k]; a,b=px(x,z); fn(a,b,s,hx(cs[int(rng.integers(len(cs)))]))
a,b=px(0,0); r=196/2240*W; D.ellipse((a-r,b-r,a+r,b+r),outline=INK,width=7)
for k in range(8): q=k*math.pi/4; x,y=a+math.cos(q)*r*.62,b+math.sin(q)*r*.62; D.ellipse((x-13,y-10,x+13,y+10),fill=hx('d8a050'),outline=INK,width=3); D.ellipse((x-6,y-9,x+6,y+4),fill=(255,248,230))
D.rounded_rectangle((a-15,b-24,a+15,b+20),5,fill=(245,245,240),outline=INK,width=4); D.line((a-15,b-6,a+15,b-6),fill=INK,width=3)
im.resize((1024,1024),Image.LANCZOS).save('out/ui_mapa.png')
# ---------------- ícones do céu (tinta grossa, cor chapada, brilho num canto)
S=512
def novo(): i=Image.new('RGBA',(S,S)); return i,ImageDraw.Draw(i)
def nuvem(D,ox,oy,s,c,o=INK):
    B=[(-110,30,80),(-30,-30,105),(80,-5,90),(140,45,62)]
    for e,col in ((16,o),(0,c)):
        for x,y,r in B: D.ellipse((ox+x*s-r*s-e,oy+y*s-r*s-e,ox+x*s+r*s+e,oy+y*s+r*s+e),fill=col)
        D.rounded_rectangle((ox-190*s-e,oy+30*s-e,ox+202*s+e,oy+108*s+e),50*s,fill=col)
def gotas(D,pts,c='4aa8f0'):
    for x,y,r in pts:
        for e,col in ((11,INK),(0,hx(c))): D.ellipse((x-r-e,y-r-e,x+r+e,y+r+e),fill=col); D.polygon([(x+r*.9,y-r*2.4-e*1.3),(x-r-e*.8,y-r*.1),(x+r+e*.8,y-r*.1)],fill=col)
I={}
i,D=novo(); 
for k in range(12): a=k*math.pi/6; D.polygon([(256+math.cos(a+q)*rr_,256+math.sin(a+q)*rr_) for q,rr_ in ((-.17,150),(0,250 if k%2==0 else 222),(.17,150))],fill=hx('f2b705'),outline=INK,width=10)
D.ellipse((118,118,394,394),fill=hx('ffd23a'),outline=INK,width=16); D.pieslice((150,150,300,300),180,265,fill=(255,244,190)); D.arc((205,215,250,265),200,340,fill=INK,width=12); D.arc((270,215,315,265),200,340,fill=INK,width=12); D.arc((200,235,320,330),25,155,fill=INK,width=13); I['sol']=i
i,D=novo(); m=Image.new('L',(S,S)); q=ImageDraw.Draw(m); q.ellipse((70,40,470,440),fill=255); q.ellipse((190,-10,540,340),fill=0); e=m.filter(ImageFilter.MaxFilter(31)); i.paste(INK+(255,),(0,0),e); i.paste(hx('ffe9b0')+(255,),(0,0),m); D=ImageDraw.Draw(i)
for x,y,r in ((150,300,26),(230,385,20),(120,215,15)): D.ellipse((x-r,y-r,x+r,y+r),fill=hx('d9ab5a'),outline=INK,width=6)
for x,y,r in ((400,120,44),(330,230,26)): D.polygon([(x+math.cos(k*math.pi/4-math.pi/2)*(r if k%2==0 else r*.36),y+math.sin(k*math.pi/4-math.pi/2)*(r if k%2==0 else r*.36)) for k in range(8)],fill=(255,255,255),outline=INK,width=5)
I['lua']=i
i,D=novo(); nuvem(D,245,175,1.02,hx('dfe9f4')); gotas(D,[(130,400,24),(250,440,26),(370,395,24)]); I['chuva']=i
i,D=novo(); nuvem(D,245,165,1.02,hx('6a72a0')); D.polygon([(275,240),(170,375),(250,372),(205,495),(355,330),(272,334),(330,240)],fill=hx('ffd91e'),outline=INK,width=13); I['tempestade']=i
i,D=novo()
for y,x1,r,s in ((175,330,62,1),(270,400,70,1),(360,270,52,-1)):
    for w,col in ((56,INK),(30,hx('9fdce8'))):
        D.line((60,y,x1,y),fill=col,width=w); D.arc((x1-r-w/2,(y-2*r if s>0 else y)-w/2,x1+r+w/2,(y if s>0 else y+2*r)+w/2),*( (-150,92) if s>0 else (-92,150)),fill=col,width=w); D.ellipse((60-w/2,y-w/2,60+w/2,y+w/2),fill=col)
I['vento']=i
i,D=novo(); nuvem(D,245,175,1.02,hx('eaf4ff'))
for x,y in ((130,400),(250,440),(370,395)):
    for w,col in ((22,INK),(10,(255,255,255))): [D.line((x-math.cos(k*math.pi/3)*34,y-math.sin(k*math.pi/3)*34,x+math.cos(k*math.pi/3)*34,y+math.sin(k*math.pi/3)*34),fill=col,width=w) for k in range(3)]
I['neve']=i
for n_,i in I.items(): i.resize((256,256),Image.LANCZOS).save('out/ui_%s.png'%n_)
# ---------------- partículas
def salva(n_,a): a=np.clip(a,0,1); z=np.full(a.shape+(4,),255,np.uint8); z[...,3]=(a*255).astype(np.uint8); Image.fromarray(z).save('out/fx_%s.png'%n_)
y,x=np.mgrid[-1:1:256j,-1:1:256j]; q=np.hypot(x,y)
salva('pingo',np.exp(-(x/.045)**2)*np.clip(1-abs(y),0,1)**.6*(.55+.45*(y*.5+.5)))
salva('anel',np.exp(-((q-.72)/.07)**2)+.45*np.exp(-((q-.4)/.05)**2))
salva('brilho',np.exp(-(q/.2)**2)+.45*np.exp(-(q/.5)**2)*(1-q).clip(0))
a=Image.new('L',(512,512)); dd=ImageDraw.Draw(a); [dd.polygon([(256+s*34+t*150-14,430),(256+s*34+t*250,430-190+abs(t)*60),(256+s*34+t*150+16,430)],fill=255) for s,t in ((0,-1),(0,-.5),(0,0),(0,.5),(0,1))]; [dd.ellipse((256+t*270-13,190+abs(t)*70-13,256+t*270+13,190+abs(t)*70+13),fill=255) for t in (-.9,-.45,0,.45,.9)]; dd.ellipse((90,405,422,455),fill=200); salva('respingo',np.asarray(a.resize((256,256),Image.LANCZOS))/255.)
a=Image.new('L',(512,512)); ImageDraw.Draw(a).polygon([(300,20),(110,290),(240,285),(165,495),(410,205),(270,215),(385,20)],fill=255); salva('raio',np.asarray(a.resize((256,256),Image.LANCZOS))/255.)
sheet=Image.new('RGB',(1500,1060),(120,150,170)); m=Image.open('out/ui_mapa.png'); sheet.paste(m,(10,10),m)
for k,n_ in enumerate(list(I)+['pingo','anel','brilho','respingo','raio']): p=Image.open(('out/ui_%s.png' if n_ in I else 'out/fx_%s.png')%n_).resize((200,200)); sheet.paste(p,(1060+(k%2)*210,10+(k//2)*172),p)
sheet.save('icones.png')

# Face da roleta: dez fatias iguais (10% cada), com foto dos ovos de verdade. Saída out/ui_roda.png
import json, subprocess, os, math, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R=os.path.abspath('../render'); info={}
eggs=['ovo_comum','ovo_raro','ovo_epico']; items=[['../mesh/out/%s.glb'%e,i*20,0,.25] for i,e in enumerate(eggs)]
subprocess.run(['node','shootglb_t.js',json.dumps(items),json.dumps({e:[i*20,2.4,-9,i*20,1.75,0,28] for i,e in enumerate(eggs)}),'shots4','500','500'],cwd=R,check=True)
E={e:Image.open(R+'/shots4/%s.png'%e).convert('RGBA') for e in eggs}
E={k:v.crop(v.getbbox()) for k,v in E.items()}
INK=(27,34,48,255); hx=lambda h:tuple(int(h[i:i+2],16) for i in(0,2,4))+(255,)
Z=2048; c=Z/2; Q=c-6; im=Image.new('RGBA',(Z,Z),(0,0,0,0)); D=ImageDraw.Draw(im)
import glob
fp=R+'/node_modules/@fontsource/oswald/files/oswald-latin-700-normal.woff'
F=lambda s:ImageFont.truetype(fp,s)
def moeda(s,k):
    o=Image.new('RGBA',(s,s),(0,0,0,0)); d=ImageDraw.Draw(o); r=s*.21
    pos=[(.5,.5)] if k==1 else [(.3,.62),(.7,.62),(.5,.34)] if k==3 else [(.27,.66),(.5,.71),(.73,.66),(.38,.47),(.62,.47),(.5,.25)]
    if k==1: r=s*.34
    for x,y in pos:
        x*=s;y*=s; d.ellipse((x-r,y-r+s*.05,x+r,y+r+s*.05),fill=hx('a86a08'),outline=INK,width=max(5,s//40)); d.ellipse((x-r,y-r,x+r,y+r),fill=hx('f2b705'),outline=INK,width=max(5,s//40)); d.ellipse((x-r*.68,y-r*.68,x+r*.68,y+r*.68),outline=hx('b87c06'),width=max(4,s//50)); d.arc((x-r*.8,y-r*.8,x+r*.8,y+r*.8),200,260,fill=(255,244,200,255),width=max(5,s//40))
        q=r*.34; d.ellipse((x-q*.8,y-q*1.1,x+q*.8,y+q),fill=hx('fff0b8'),outline=hx('b87c06'),width=max(3,s//70))
    return o
def luva(s,n):
    o=Image.new('RGBA',(s,s),(0,0,0,0)); d=ImageDraw.Draw(o); w=max(7,s//32)
    d.rounded_rectangle((s*.34,s*.66,s*.74,s*.9),s*.05,fill=hx('fff6e2'),outline=INK,width=w); d.line((s*.38,s*.78,s*.7,s*.78),fill=hx('d23b2e'),width=w)
    d.ellipse((s*.12,s*.38,s*.42,s*.68),fill=hx('b02c22'),outline=INK,width=w); d.rounded_rectangle((s*.24,s*.12,s*.84,s*.7),s*.24,fill=hx('d23b2e'),outline=INK,width=w); d.arc((s*.32,s*.2,s*.6,s*.5),190,270,fill=(255,170,150,255),width=w); d.arc((s*.2,s*.3,s*.5,s*.66),300,70,fill=INK,width=w)
    if n>1:
        for a in(-60,-25,10): a=math.radians(a); d.line((s*.56+math.cos(a)*s*.36,s*.4+math.sin(a)*s*.36,s*.56+math.cos(a)*s*.45,s*.4+math.sin(a)*s*.45),fill=hx('f2b705'),width=w+3)
    return o
def ficha(s,k):
    o=Image.new('RGBA',(s,s),(0,0,0,0)); d=ImageDraw.Draw(o); w=max(6,s//36)
    for x,y in ([(.5,.5)] if k==1 else [(.36,.38),(.63,.63)]):
        r=s*(.34 if k==1 else .27); x*=s;y*=s; pts=[(x+math.cos(i*math.pi/12)*r*(1.06 if i%2 else .93),y+math.sin(i*math.pi/12)*r*(1.06 if i%2 else .93)) for i in range(24)]
        d.polygon(pts,fill=hx('2f8f86'),outline=INK); d.line(pts+[pts[0]],fill=INK,width=w,joint='curve'); d.ellipse((x-r*.66,y-r*.66,x+r*.66,y+r*.66),fill=hx('fff6e2'),outline=INK,width=w-1)
        z=max(5,int(r*.17)); b0=(x,y+r*.12)
        for q in ((x,y-r*.44),(x-r*.36,y-r*.24),(x+r*.36,y-r*.24),(x,y+r*.42)): d.line((b0,q),fill=hx('d8860c'),width=z); d.ellipse((q[0]-z*.62,q[1]-z*.62,q[0]+z*.62,q[1]+z*.62),fill=hx('d8860c'))
        d.ellipse((b0[0]-z*.75,b0[1]-z*.75,b0[0]+z*.75,b0[1]+z*.75),fill=hx('d8860c'))
    return o
def ovo(e,s):
    o=Image.new('RGBA',(s,s),(0,0,0,0)); v=E[e]; h=int(s*.86); v=v.resize((int(v.width*h/v.height),h),Image.LANCZOS); sh=Image.new('RGBA',v.size,INK); sh.putalpha(v.split()[3])
    p=((s-v.width)//2,(s-h)//2)
    for a in range(16): o.alpha_composite(sh,(max(0,int(p[0]+math.cos(a*math.pi/8)*8)),max(0,int(p[1]+math.sin(a*math.pi/8)*8))))
    o.alpha_composite(v,p); return o
W=[('f2b705',lambda s:moeda(s,1),'150'),('2f5fa8',lambda s:ovo('ovo_comum',s),''),('fff3dc',lambda s:luva(s,1),'+80'),('3c8d3f',lambda s:moeda(s,3),'400'),('d23b2e',lambda s:ficha(s,2),'2'),
   ('fff3dc',lambda s:ovo('ovo_raro',s),''),('f08a24',lambda s:luva(s,2),'+250'),('2f5fa8',lambda s:moeda(s,6),'1000'),('d23b2e',lambda s:ovo('ovo_epico',s),''),('3c8d3f',lambda s:ficha(s,1),'1')]
n=len(W)
for i,(cor,_,_) in enumerate(W): D.pieslice((c-Q,c-Q,c+Q,c+Q),i*36-90-18,i*36-90+18,fill=hx(cor))
a=np.asarray(im).astype(float); yy,xx=np.mgrid[0:Z,0:Z]; rr=np.hypot(xx-c,yy-c)/Q; grain=np.random.default_rng(2).normal(0,1,(Z//4,Z//4)); g=np.asarray(Image.fromarray(grain.astype(np.float32)).resize((Z,Z),Image.BICUBIC)); ring=np.sin(rr*90+g*.4); a[...,:3]*=(1-.03*(ring>.7)-.05*np.clip(rr-.8,0,.2)*5+.012*g)[...,None]; im=Image.fromarray(np.clip(a,0,255).astype(np.uint8)); D=ImageDraw.Draw(im)
for i in range(n):
    t=math.radians(i*36-90-18); D.line((c,c,c+math.cos(t)*Q,c+math.sin(t)*Q),fill=INK,width=14)
D.ellipse((c-Q,c-Q,c+Q,c+Q),outline=INK,width=22); D.ellipse((c-Q+34,c-Q+34,c+Q-34,c+Q-34),outline=hx('fff6e2'),width=8)
for i,(cor,fn,txt) in enumerate(W):
    s=430 if not txt else 330; o=Image.new('RGBA',(700,900),(0,0,0,0)); o.alpha_composite(fn(s),((700-s)//2,95 if not txt else 80))
    if txt:
        d=ImageDraw.Draw(o); f=F(118); b=d.textbbox((0,0),txt,font=f,stroke_width=12); d.text((350-(b[2]+b[0])/2,415),txt,font=f,fill=(255,255,255,255) if cor!='fff3dc' else hx('fff6e2'),stroke_width=13,stroke_fill=INK)
    L=Image.new('RGBA',(Z,Z),(0,0,0,0)); L.alpha_composite(o,(int(c-350),int(c-Q+20))); im.alpha_composite(L.rotate(-i*36,resample=Image.BICUBIC,center=(c,c)))
D=ImageDraw.Draw(im)  # miolo: ovo estrelado
rng=np.random.default_rng(4); pts=[(c+math.cos(t)*(250+30*math.sin(t*3+1)+18*math.sin(t*5)),c+math.sin(t)*(250+30*math.sin(t*3+1)+18*math.sin(t*5))) for t in np.linspace(0,2*math.pi,160)]
D.polygon(pts,fill=hx('fffaf0')); D.line(pts+pts[:2],fill=INK,width=16,joint='curve'); D.ellipse((c-128,c-128,c+128,c+128),fill=hx('d8860c')); D.ellipse((c-122,c-126,c+122,c+114),fill=hx('f7ab17')); D.ellipse((c-80,c-88,c-18,c-44),fill=(255,244,205,255))
im=im.resize((1024,1024),Image.LANCZOS); im.save('out/ui_roda.png')
f2=lambda n,o:o.resize((256,256),Image.LANCZOS).save('out/%s.png'%n); f2('ui_ficha',ficha(1024,1)); f2('ui_moeda',moeda(1024,6)); f2('ui_luva',luva(1024,2)); print('ok')

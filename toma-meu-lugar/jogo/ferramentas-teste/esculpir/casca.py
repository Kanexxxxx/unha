import numpy as np
from PIL import Image, ImageDraw, ImageFilter
# as duas metades da casca que fecham a tela na viagem pelas portas
W,H,K=1024,600,2; r=np.random.default_rng(5)
xs=[-20]; 
while xs[-1]<W+20: xs.append(xs[-1]+r.uniform(26,74))
ys=[500+(-1)**i*r.uniform(12,46)+14*np.sin(i*.9) for i in range(len(xs))]
def half(top):
    im=Image.new('RGBA',(W*K,H*K),(0,0,0,0)); m=Image.new('L',im.size,0)
    dy=0 if top else -400
    pts=[(x*K,(y+dy)*K) for x,y in zip(xs,ys)]
    poly=pts+([(W*K+90,-90),(-90,-90)] if top else [(W*K+90,H*K+90),(-90,H*K+90)])
    ImageDraw.Draw(m).polygon(poly,fill=255)
    yy=np.linspace(0,1,H*K)[:,None]; xx=np.linspace(-1,1,W*K)[None,:]
    if not top: yy=1-yy
    sh=np.clip(1.02-.16*xx**2-.13*(1-yy)**2,0,1.02)
    base=np.array([250,236,208.])[None,None]*sh[...,None]
    a=np.dstack([np.clip(base,0,255),np.array(m,float)]).astype('uint8'); im=Image.fromarray(a,'RGBA')
    d=ImageDraw.Draw(im)
    for _ in range(230):   # pintas de ovo caipira
        x,y=r.uniform(0,W)*K,r.uniform(0,H)*K; s=r.gamma(2,1.5)*K; c=[(214,170,120),(196,146,98),(228,196,150)][r.integers(3)]
        d.ellipse([x-s,y-s*.8,x+s,y+s*.8],fill=c+(255,))
    # lasca: beirada grossa e branca por dentro, com fio de tinta
    off=-1 if top else 1
    inner=[(x,y+off*13*K) for x,y in pts]
    d.polygon(pts+inner[::-1],fill=(255,252,244,255)); d.line(inner,fill=(206,172,128,255),width=3*K,joint='curve')
    for i in range(1,len(pts)-1,2):  # rachadinhas subindo da beirada
        x,y=inner[i]; L=[(x,y)]
        for _ in range(r.integers(2,5)): x+=r.uniform(-18,18)*K; y+=off*r.uniform(12,30)*K; L.append((x,y))
        d.line(L,fill=(150,112,76,255),width=int(2.4*K),joint='curve')
    d.line(pts,fill=(52,36,44,255),width=7*K,joint='curve')
    im.putalpha(Image.fromarray(np.minimum(np.array(im)[...,3],np.array(m.filter(ImageFilter.MaxFilter(5))))))
    return im.resize((W,H),Image.LANCZOS)
half(True).save('out/ui_casca_cima.png'); half(False).save('out/ui_casca_baixo.png')
a,b=Image.open('out/ui_casca_cima.png'),Image.open('out/ui_casca_baixo.png'); o=Image.new('RGB',(1024,1000),(60,140,150))
o.paste(a,(0,-30),a); o.paste(b,(0,430),b); o.save('casca_teste.png')

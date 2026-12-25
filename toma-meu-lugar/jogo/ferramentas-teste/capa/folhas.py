# junta as figuras da capa viva em folhas 3x3 de 1024 (casas de 341) com contorno de tinta
from PIL import Image, ImageFilter, ImageChops
import sys
S='/tmp/claude-0/s/139897283381/scratchpad/'; O=S+'render/capa/out/'
def tinta(a,e=9):
    m=a.getchannel('A').point(lambda v:255 if v>140 else 0)
    from PIL import ImageDraw
    import numpy as np
    n=np.zeros((a.height,a.width),bool); M=np.array(m)>0
    for k in range(48):
        import math
        for r in (e,e*.5):
            n|=np.roll(np.roll(M,round(math.sin(k/48*6.2832)*r),0),round(math.cos(k/48*6.2832)*r),1)
    c=Image.fromarray((n*255).astype('uint8')).filter(ImageFilter.GaussianBlur(1)); b=Image.new('RGBA',a.size,'#23141c'); b.putalpha(c); b.alpha_composite(a); return b
def par(n):
    l=[tinta(Image.open(O+f's_{n}_{k}.png').convert('RGBA')) for k in 'ab']; bs=[a.getbbox() for a in l]
    if min(b[0] for b in bs)<2 or min(b[1] for b in bs)<2 or max(b[2] for b in bs)>718 or max(b[3] for b in bs)>718: print('CORTADO',n,bs)
    x0,y0,x1,y1=min(b[0] for b in bs),min(b[1] for b in bs),max(b[2] for b in bs),max(b[3] for b in bs); q=max(x1-x0,y1-y0); cx=(x0+x1)//2
    return [a.crop((cx-q//2,y1-q,cx-q//2+q,y1)).resize((335,335),Image.LANCZOS) for a in l]  # os pés ficam na base da casa
def folha(nome,l):
    f=Image.new('RGBA',(1024,1024),(0,0,0,0))
    for i,a in enumerate(l): f.paste(a,(i%3*341+3,i//3*341+3))
    f.save(S+'mesh/out/'+nome+'.png')
N=['capivara','boitata','boifitas','saci','gatochoque','curupira','siri','melancia','arraia']
P=[par(n) for n in N]; folha('cv_a',[p[0] for p in P]); folha('cv_b',[p[1] for p in P])
Image.open(O+'_sol.png').convert('RGB').save(S+'mesh/out/cv_sol.png'); Image.open(O+'_chao.png').resize((1024,576),Image.LANCZOS).save(S+'mesh/out/cv_chao.png'); Image.open(O+'_pecas.png').save(S+'mesh/out/cv_c.png')
c=Image.new('RGB',(1500,1000),(120,170,150))
for i,n in enumerate(['cv_a','cv_b','cv_c','cv_sol','cv_chao']):
    a=Image.open(S+f'mesh/out/{n}.png').convert('RGBA'); a.thumbnail((500,500),Image.LANCZOS); c.paste(a,(500*(i%3),500*(i//3)),a)
c.save(S+'cp6.png')

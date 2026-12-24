from PIL import Image, ImageDraw, ImageFilter
import math
C={'orelhao':('#2f7d57','#8ccf7a'),'pinguim':('#2f74b5','#bfe6f5'),'osso':('#e58a2e','#f7d67c'),'chaleira':('#b63a2e','#f2a25c'),'disco':('#3b3f7d','#f0c84a'),'jacare':('#1f8f9c','#bfe39a'),'sebo':('#d6453a','#ffe08a'),'gruta':('#46347f','#8fd8c4')}
N=512; L=[]
for n,(a,b) in C.items():
    im=Image.new('RGBA',(N,N),(0,0,0,0)); d=ImageDraw.Draw(im)
    d.rectangle((40,40,N-40,N-40),fill='#fdf6e2')
    r=17; k=11; st=(N-80)/k
    for i in range(k+1):
        for x,y in ((40+i*st,40),(40+i*st,N-40),(40,40+i*st),(N-40,40+i*st)): d.ellipse((x-r,y-r,x+r,y+r),fill=(0,0,0,0))
    d.rectangle((78,78,N-78,N-78),fill=a)
    m=Image.new('L',(N,N),0); ImageDraw.Draw(m).rectangle((78,78,N-78,N-78),fill=255)
    ch=Image.new('RGBA',(N,N),(0,0,0,0)); cd=ImageDraw.Draw(ch); cd.ellipse((-40,330,N+40,N+260),fill=b)
    im.paste(ch,(0,0),Image.composite(ch.split()[3],Image.new('L',(N,N),0),m))
    s=Image.open(f'ico/{n}.png').convert('RGBA'); s=s.crop(s.getbbox()); k=min(330/s.width,350/s.height); s=s.resize((int(s.width*k),int(s.height*k)),Image.LANCZOS)
    x,y=(N-s.width)//2,(N-s.height)//2+2
    al=s.split()[3]; o=Image.new('RGBA',(N,N),(0,0,0,0)); o.paste((38,28,46,255),(x,y),al); o=Image.composite(Image.new('RGBA',(N,N),(38,28,46,255)),Image.new('RGBA',(N,N),(0,0,0,0)),o.split()[3].filter(ImageFilter.MaxFilter(11)).filter(ImageFilter.GaussianBlur(1)))
    im.alpha_composite(o); im.alpha_composite(s,(x,y)); im=im.resize((256,256),Image.LANCZOS); im.save(f'ico/mc_{n}.png'); L.append(im)
c=Image.new('RGB',(8*256,256),'#6b6f78')
for i,x in enumerate(L): c.paste(x,(i*256,0),x)
c.save('_t.png')

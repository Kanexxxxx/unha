# Folha de formas para auras e rastros (partículas próprias, brancas com alfa; a cor vem do jogo)
from PIL import Image, ImageDraw, ImageFilter; import numpy as np, math
S=512
def cv(): im=Image.new('L',(S,S),0); return im,ImageDraw.Draw(im)
F={}
def f(fn): F[fn.__name__]=fn; return fn
@f
def coracao():
    im,d=cv(); d.polygon([(256+15*16*math.sin(t)**3, 235-15*(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t))) for t in np.linspace(0,6.283,120)],fill=255); return im
@f
def nota():
    im,d=cv(); d.ellipse((90,330,230,440),fill=255); d.ellipse((290,290,430,400),fill=255); d.rectangle((200,100,232,385),fill=255); d.rectangle((400,60,432,345),fill=255); d.polygon([(200,100),(432,60),(432,130),(200,170)],fill=255); return im
@f
def folha():
    im,d=cv(); d.polygon([(256+150*math.sin(t)*abs(math.cos(t/2))**.5,256-215*math.cos(t)) for t in np.linspace(0,6.283,100)],fill=255); d.line((256,90,256,500),fill=90,width=12)
    for y in (180,260,340): d.line((256,y+40,170,y-15),fill=90,width=9); d.line((256,y+40,342,y-15),fill=90,width=9)
    return im
@f
def floco():
    im,d=cv()
    for k in range(6):
        a=k*math.pi/3; c=lambda r,b=0:(256+r*math.cos(a+b),256+r*math.sin(a+b)); d.line((c(0),c(220)),fill=255,width=30)
        for r in (100,165): d.line((c(r),(c(r)[0]+62*math.cos(a+.8),c(r)[1]+62*math.sin(a+.8))),fill=255,width=22); d.line((c(r),(c(r)[0]+62*math.cos(a-.8),c(r)[1]+62*math.sin(a-.8))),fill=255,width=22)
    return im
@f
def gota():
    im,d=cv(); d.ellipse((130,220,382,472),fill=255); d.polygon([(256,40),(140,300),(372,300)],fill=255); d.ellipse((175,310,225,390),fill=110); return im
@f
def pena():
    im,d=cv(); d.polygon([(256+90*math.sin(t)*(1 if math.sin(t)>0 else .7),240-200*math.cos(t)) for t in np.linspace(0,6.283,100)],fill=255); d.line((256,80,250,500),fill=120,width=12)
    for y in (150,220,300): d.polygon([(340,y),(262,y+36),(345,y+16)],fill=0)
    return im
@f
def bolha():
    im,d=cv(); d.ellipse((50,50,462,462),fill=70); d.ellipse((50,50,462,462),outline=255,width=26); d.pieslice((105,105,250,250),160,290,fill=255); d.ellipse((340,350,380,390),fill=220); return im
@f
def semente():
    im,d=cv(); d.ellipse((140,150,372,470),fill=255); d.polygon([(256,50),(165,240),(347,240)],fill=255); d.ellipse((190,240,240,340),fill=120); return im
@f
def chama():
    im,d=cv(); d.polygon([(256,20),(330,150),(400,250),(400,370),(330,470),(256,492),(182,470),(112,370),(130,230),(190,280),(200,150)],fill=255); im=im.filter(ImageFilter.GaussianBlur(12)).point(lambda v:255 if v>120 else 0); d=ImageDraw.Draw(im); d.polygon([(256,250),(320,370),(300,450),(256,470),(212,450),(192,370)],fill=140); return im
@f
def vento():
    im,d=cv(); d.arc((60,120,452,400),180,20,fill=255,width=30); d.arc((130,190,382,380),190,60,fill=220,width=24); d.arc((200,240,320,350),200,120,fill=180,width=20); return im
@f
def brasa():
    y,x=np.mgrid[0:S,0:S]; u=np.abs(x-256)/256; v=np.abs(y-256)/256; return Image.fromarray((np.clip(1.15-(u**.5+v**.5),0,1)**.8*255).astype('u1'))
@f
def estrela():
    im,d=cv(); d.polygon([(256+(230 if k%2==0 else 105)*math.sin(k*math.pi/5),256-(230 if k%2==0 else 105)*math.cos(k*math.pi/5)) for k in range(10)],fill=255); return im
@f
def fumaca():
    im,d=cv()
    for x,y,r in ((180,290,120),(320,280,130),(250,190,120),(250,350,120)): d.ellipse((x-r,y-r,x+r,y+r),fill=230)
    return im.filter(ImageFilter.GaussianBlur(16))
sheet=Image.new('RGB',(7*200,400),(60,70,90))
for i,(n,fn) in enumerate(F.items()):
    a=fn().filter(ImageFilter.GaussianBlur(2)); lum=a.point(lambda v:255 if v>0 else 255); alpha=a.point(lambda v:min(255,int(v*1.0)) ); im=Image.merge('RGBA',(lum,lum,lum,alpha)).resize((256,256),Image.LANCZOS); im.save('out/fx_%s.png'%n); sheet.paste(im.resize((190,190)),((i%7)*200+5,(i//7)*200+5),im.resize((190,190)))
sheet.save('formas.png'); print(list(F))

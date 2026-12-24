# a beirada mordida que o ratinho da Lua deixa no escuro (branca; o jogo pinta). 256x1024, preto->branco com alfa
from PIL import Image, ImageDraw
import random
K=3; W,H=256,1024; im=Image.new('L',(W*K,H*K),0); d=ImageDraw.Draw(im)
d.rectangle((0,0,150*K,H*K),fill=255)
random.seed(4); y=-40
while y<H+40: # pontas entre as dentadas
    h=random.randint(120,170); d.polygon([(148*K,(y-26)*K),(238*K,y*K),(148*K,(y+26)*K)],fill=255); d.rectangle((140*K,(y-60)*K,200*K,(y+60)*K),fill=255); y+=h
y=-40; random.seed(4)
while y<H+40:
    h=random.randint(120,170); m=y+h/2; r=h/2-2; cx=206
    d.ellipse(((cx-r*1.15)*K,(m-r)*K,(cx+r*1.6)*K,(m+r)*K),fill=0)
    # marca dos dois dentinhos
    d.ellipse(((cx-r*1.15-9)*K,(m-20)*K,(cx-r*1.15+22)*K,(m-2)*K),fill=0); d.ellipse(((cx-r*1.15-9)*K,(m+2)*K,(cx-r*1.15+22)*K,(m+20)*K),fill=0); y+=h
im=im.resize((W,H),Image.LANCZOS); out=Image.new('RGBA',(W,H),(255,255,255,0)); out.putalpha(im); out.save('mordida.png')
bg=Image.new('RGB',(W,H),(90,90,200)); bg.paste((9,7,16),(0,0,W,H),im); bg.resize((128,512)).save('prova.png')

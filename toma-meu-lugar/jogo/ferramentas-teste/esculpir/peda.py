# pedaço rasgado de papelão e pipoca estourada: brancos, para o jogo tingir. Uso: python3 peda.py (saída na pasta atual)
from PIL import Image, ImageDraw, ImageFilter
import math, random
K=4; S=256*K
def fim(im,n): im.resize((256,256),Image.LANCZOS).save(n)
R=random.Random(4)
# papelão: borda rasgada, faixa de onda aparecendo num lado
def rasgo(a,b,n,k):
    o=[]
    for i in range(n):
        t=i/n; o.append((a[0]+(b[0]-a[0])*t+R.uniform(-k,k)*K,a[1]+(b[1]-a[1])*t+R.uniform(-k,k)*K))
    return o
q=[(46,62),(214,40),(222,176),(150,214),(40,196)]; q=[(x*K,y*K) for x,y in q]; pts=[]
for i in range(5): pts+=rasgo(q[i],q[(i+1)%5],[9,3,7,8,3][i],[7,1.5,8,7,1.5][i])
im=Image.new('RGBA',(S,S)); D=ImageDraw.Draw(im); D.polygon(pts,fill=(214,214,214,255))
top=[(x*.86+128*K*.14-4*K,y*.84+128*K*.16-7*K) for x,y in pts]
m=Image.new('L',(S,S)); ImageDraw.Draw(m).polygon(pts,fill=255); on=Image.new('RGBA',(S,S)); d=ImageDraw.Draw(on)
for x in range(-40,300,15): # onda do miolo
    d.arc((x*K,(150)*K,(x+15)*K,(230)*K),180,360,fill=(150,150,150,255),width=4*K)
im.paste(on,(0,0),Image.composite(on.split()[3],Image.new('L',(S,S)),m)); D.polygon(top,fill=(255,255,255,255))
D.line([(78*K,70*K),(92*K,168*K)],fill=(222,222,222,255),width=5*K); D.line([(168*K,58*K),(176*K,150*K)],fill=(232,232,232,255),width=3*K)
fim(im,'papelao.png')
# pipoca: nuvem torta saindo da casca do milho, que fica embaixo
im=Image.new('RGBA',(S,S)); D=ImageDraw.Draw(im)
D.polygon([(p[0]*K,p[1]*K) for p in [(86,168),(176,160),(168,206),(138,236),(112,228),(92,202)]],fill=(150,150,150,255))
D.polygon([(p[0]*K,p[1]*K) for p in [(98,176),(128,172),(124,222),(106,204)]],fill=(186,186,186,255))
G=[(64,132,38),(92,70,42),(150,50,34),(196,92,44),(188,146,36),(128,118,58),(112,164,30),(154,162,28)]
for x,y,r in G: D.ellipse(((x-r)*K,(y-r+7)*K,(x+r)*K,(y+r+7)*K),fill=(206,206,206,255))
for x,y,r in G: D.ellipse(((x-r)*K,(y-r)*K,(x+r)*K,(y+r)*K),fill=(255,255,255,255))
for x,y,r,a,b in [(92,78,34,20,95),(188,96,34,95,175),(142,60,30,60,130),(80,130,30,-60,20)]: D.arc(((x-r)*K,(y-r)*K,(x+r)*K,(y+r)*K),a,b,fill=(212,212,212,255),width=5*K)
fim(im,'pipoca.png')

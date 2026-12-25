# quadros simulados do soco: 6 luvas, no instante 0,14 s e 0,45 s; mesma conta do pula()/golpe()
from PIL import Image; import random, math
O='/tmp/claude-0/s/139897283381/scratchpad/mesh/out/'
P=Image.open(O+'ef_pancada.png'); L=['la','pano','remendo','panela','feira','trovao']; K=34 # px por stud
W=Image.new('RGB',(6*330,660),'#7fae62')
for g,n in enumerate(L):
    F=Image.open(O+f'ef_l_{n}.png'); c=F.width//2; random.seed(g)
    ps=[(random.uniform(0,6.28),random.uniform(0,1.08),random.uniform(.55,1)*(13+.6*9),random.randrange(4),random.uniform(-260,260),random.uniform(0,360)) for _ in range(5)]
    for lin,t in enumerate((.14,.42)):
        T=Image.new('RGBA',(330,330),(0,0,0,0)); px,py=165,190
        T.paste((70,60,80,255),(px-22,py-40,px+22,py+90)) # boneco (4 studs)
        if t<.32:
            l=int((3.2+.6*2.6)*K); im=P.crop((g%3*340,g//3*340,g%3*340+340,g//3*340+340)).resize((l,l)); T.alpha_composite(im,(px-l//2,py-l//2))
        for a,inc,v,cel,w,r0 in ps:
            sp=v; vx=sp*math.sin(inc)*math.cos(a); vy=sp*math.cos(inc); ac=(13+.6*9)*1.7
            x=vx*t*.9; y=vy*t*.9-.5*ac*t*t; s=int(.9*K); im=F.crop((cel%2*c,cel//2*c,cel%2*c+c,cel//2*c+c)).resize((s,s),1).rotate(r0+w*t,expand=True)
            X,Y=int(px+x*K-im.width/2),int(py-y*K-im.height/2)
            if 0<=X<330-im.width and 0<=Y<330-im.height: T.alpha_composite(im,(X,Y))
        W.paste(T,(g*330,lin*330),T)
W.save('/tmp/claude-0/s/139897283381/scratchpad/sim.png')

# Terceira fita: gente do mapa. Cada morador tem garganta própria (4 sílabas), um agradecimento e o som do bichinho dele.
from sons import *
import sons
C.clear()
trif=lambda m,d=.4,v=.7:modal(440*2**((m-69)/12),d,((1,1,.22),(2.76,.6,.14),(5.4,.35,.07)))*v
# id: tom da voz, vogais, escala da garganta (menor = garganta grande), rouquidão, sopro, jeito da frase
G={
 'chica':(235,('AE','OI','EU','AO'),1.12,14,.22,(1.12,.86)), 'dirce':(330,('AI','OA','EA','IA'),1.05,0,.06,(.8,1.35)),
 'toninho':(430,('IA','EI','UA','OI'),1.42,0,.1,(.9,1.25)), 'assobio':(98,('UO','OU','AO','UA'),.68,9,.4,(1.05,.85)),
 'zefa':(275,('EA','UI','AU','OE'),1.0,0,.1,(1.2,.9)), 'tiao':(150,('OA','UO','AO','OU'),.82,28,.18,(.9,1.05)),
 'astro':(205,('AI','IE','EI','OI'),.95,48,.12,(.75,1.5)), 'nevinha':(360,('UU','OU','IU','UI'),.9,6,.3,(1.0,1.3)),
 'caldo':(82,('OA','AO','OM','AM'),.6,20,.2,(1.0,.8)), 'severino':(180,('EO','AO','IA','OE'),.92,0,.05,(1.1,1.02)),
 'genaro':(210,('AE','EA','UE','AI'),.86,60,.5,(1.35,.8)), 'lume':(520,('II','EI','UI','IA'),1.6,0,.16,(1.0,1.45)),
}
for id,(f,vs,sc,am,so,(a,b)) in G.items():
    for k,v in enumerate(vs,1):
        C['fala_%s%d'%(id,k)]=(lambda f=f*(1+.07*(k-2.5)),v=v,sc=sc,am=am,so=so,a=a,b=b,k=k:voz([(0,f*a),(.4,f),(1,f*b)],.1+.012*(k%2),v,sc,'sin' if am==0 and f>400 else 'saw',a=.008,r=.03,am=am,sopro=so,seed=k*7,jit=.02))
def V_(id,pts,d,v,**k): f,_,sc,am,so,_2=G[id]; return voz([(t,f*m) for t,m in pts],d,v,sc,am=am,sopro=so,**k)
passar=lambda f,n,s:seq(*[(k*.09,(lambda q:np.sin(ph(cur([(0,q),(.5,q*1.35),(1,q*.95)],int(.07*SR))))*env(int(.07*SR),.004,.03))(f*(1+.12*np.sin(k*2.1+s)))) for k in range(n)])
T_={
 'chica':(lambda:seq((0,V_('chica',[(0,1.1),(.5,1.5),(1,.9)],.34,'AE')),(.36,risada(300,4,.1,1.1,'E',.97),.8)),lambda:seq(*[(t,voz([(0,480),(.4,640),(1,430)],d,'OA',1.5,seed=3+i,sopro=.15,jit=.04),g) for i,(t,d,g) in enumerate(((0,.08,.7),(.13,.08,.7),(.26,.3,1)))])),
 'dirce':(lambda:seq((0,nt('cavaco',69,.12),.5),(.08,nt('cavaco',74,.12),.5),(.14,V_('dirce',[(0,.9),(.5,1.7),(1,1.4)],.4,'OAE'))),lambda:seq(*[(k*.075,voz([(0,1500+110*k),(1,1900+60*k)],.055,'I',1.9,'sin',seed=k,sopro=.08)) for k in range(6)])),
 'toninho':(lambda:seq((0,V_('toninho',[(0,1),(.7,1.9),(1,1.7)],.32,'UI')),(.34,assobio(79,.16,.8),.5),(.5,assobio(84,.26,.8),.5)),lambda:seq((0,click(9,.03,.05,1),.8),(.09,siss(.16,4),.5))),
 'assobio':(lambda:seq((0,pifano(62,.3,.8),.5),(.26,pifano(69,.45,.8),.5),(.1,V_('assobio',[(0,1),(1,.8)],.6,'UO',a_=0) if False else V_('assobio',[(0,1),(1,.8)],.6,'UO'),.7)),lambda:passar(2900,5,1)),
 'zefa':(lambda:seq((0,V_('zefa',[(0,1),(.3,1.5),(1,1.1)],.3,'EA')),(.22,bolhas(9,.4,3,500,1800),.6)),lambda:seq(*[(k*.17,voz([(0,560),(.3,720),(1,420)],.12,'AE',1.7,seed=k,am=70,sopro=.1)) for k in range(3)])),
 'tiao':(lambda:seq((0,V_('tiao',[(0,.9),(.5,1.25),(1,.8)],.45,'OA')),(.3,splash(.4,5,300,3500),.45)),lambda:seq(*[(t,modal(2300+200*i,.05,((1,1,.007),(2.3,.6,.004)))) for i,t in enumerate((0,.06,.2,.26,.32))])),
 'astro':(lambda:seq((0,np.sin(ph(cur([(0,200),(1,2600)],int(.3*SR))))*env(int(.3*SR),.02,.05),.35),(.12,V_('astro',[(0,.8),(.6,2.2),(1,1.8)],.42,'EAI')),(.5,graos(16,.14,3,2500,11000,.002),.7)),lambda:seq((0,voz([(0,520),(.35,980),(1,560)],.42,'IAU',1.25,sopro=.08)),(.3,graos(8,.1,5,3000,11000,.002),.5))),
 'nevinha':(lambda:seq((0,trif(88,.5,.6),.5),(.12,trif(93,.5,.6),.45),(.1,V_('nevinha',[(0,1),(.5,1.5),(1,1.2)],.4,'UIU'))),lambda:seq((0,voz([(0,300),(.5,520),(1,330)],.18,'AU',1.4,am=42,seed=2)),(.22,voz([(0,340),(.5,600),(1,350)],.26,'AU',1.4,am=42,seed=4)))),
 'caldo':(lambda:seq((0,V_('caldo',[(0,.9),(.4,1.3),(1,.9)],.5,'OAO')),(.52,risada(100,4,.13,.62,'O',.97),.9),(.1,p('panela1'),.25)),lambda:seq(*[(k*.08,voz([(0,2300+200*(k%2)),(1,2800)],.045,'I',2.1,'sin',seed=k)) for k in range(4)])),
 'severino':(lambda:seq(*[(k*.09,nt('viola',m,.5),.8) for k,m in enumerate((50,57,62,66,69))],(.5,V_('severino',[(0,1),(.5,1.2),(1,1)],.4,'EA'),.8)),lambda:seq((0,trif(81,.12,.7),.7),(.14,trif(81,.12,.5),.5),(.28,trif(81,.4,.8),.7))),
 'genaro':(lambda:seq((0,graos(24,.3,3,1500,7000,.004),.5),(.08,V_('genaro',[(0,1.3),(.5,.9),(1,1.4)],.4,'AEA'))),lambda:seq((0,voz([(0,430),(.3,520),(1,380)],.2,'OA',.95,am=52,sopro=.45,seed=6)),(.26,voz([(0,450),(.3,560),(1,370)],.24,'OA',.95,am=52,sopro=.45,seed=8)))),
 'lume':(lambda:seq(*[(k*.07,nt('celesta',m,.5),.5) for k,m in enumerate((79,83,86,91))],(.1,V_('lume',[(0,1),(.6,1.6),(1,1.4)],.32,'II'))),lambda:seq((0,zum(.3,260,5),.5),(.18,nt('celesta',88,.4),.35))),
}
for id,(a,b) in T_.items(): C['graca_'+id]=a; C['pet_'+id]=b
# coisas do ofício
C['vassoura']=lambda:norm(bp(nz(int(.34*SR),5),900,5200))*env(int(.34*SR),.12,.2)*.8
C['esfrega']=lambda:seq(*[(k*.13,norm(bp(nz(int(.1*SR),k),500,2600))*env(int(.1*SR),.03,.05),1-.2*(k%2)) for k in range(4)])
C['sininho']=lambda:seq((0,trif(91,.5,.8)),(.13,trif(91,.6,.6)))
C['fisgou']=lambda:seq((0,splash(.5,2,250,4500)),(.05,glis(300,900,.18),.4))
C['tachobolha']=lambda:bolhas(8,.5,7,120,420)
C['faisca']=lambda:seq((0,graos(26,.16,2,2500,12000,.0016)),(.02,np.sign(np.sin(2*np.pi*110*T(.12)))*env(int(.12*SR),.004,.06),.12))
C['pipavento']=lambda:norm(bp(nz(int(.8*SR),9),350,1500))*(.4+.6*np.sin(ph(cur([(0,14),(.5,26),(1,12)],int(.8*SR))))**2)*env(int(.8*SR),.2,.35)
C['amizade']=lambda:seq(*[(k*.11,nt('kalimba',m,.6),.8) for k,m in enumerate((62,66,69,74))],(.33,nt('sanfona',50,.7),.3),(.44,nt('viola',78,.7),.5))
if __name__=='__main__':
    from musicas import grava
    for n in list(C):
        try: C[n]()
        except Exception as e: print('FALHOU',n,repr(e)[:140])
    sons.C=C; x,idx=render(); grava('gente3',x); json.dump(idx,open('sons_3.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/gente3.wav -c:a libvorbis -q:a 6 out/gente3.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<16))**2; f=np.fft.rfftfreq(1<<16,1/SR); print(n,round(b-a,2),int((X*f).sum()/X.sum()),round(np.abs(w).max(),2),end=' | ')

# Décima terceira fita: vozes da leva 7. chamado, alegria, susto. Tudo sintetizado por nós.
from sons4 import *
import sons
from sons2 import *
from sons import *
sons.C.clear(); C=sons.C; bicho=sons.bicho; S_=lambda *a:seq(*a)
# ouriço paliteiro: fungadinha de focinho curto, palito batendo no palito
pal=lambda f,s:modal(f,.12,((1,1,.018),(2.76,.6,.011),(5.4,.3,.006)))
fung=lambda f,d,s:voz([(0,f),(.5,f*1.35),(1,f*.95)],d,'IU',1.8,seed=s,sopro=.55,jit=.04)
bicho('ourico',lambda:S_((0,fung(820,.08,1),.8),(.11,fung(900,.08,2),.8),(.24,fung(1050,.12,3)),(.38,pal(1900,1),.5)),
 lambda:S_(*[(.06*k,pal((1500,1900,1700,2250,2000,2550)[k],k),.7) for k in range(6)],(.12,fung(1100,.13,5),.8),(.36,voz([(0,1250),(.5,1900),(1,1700)],.2,'II',1.8,seed=6,sopro=.2),.8)),
 lambda:S_((0,voz([(0,2100),(.2,2500),(1,1200)],.2,'IE',1.8,seed=7,jit=.05,sopro=.3)),(.04,click(16,.014,.014,8),.7),(.3,pal(2600,3),.5)))
# siri na lata: estalo de pinça, resmungo de quem mora numa lata (ressonância metálica)
lat=lambda x,f=640:norm(x+.55*bp(x,f,f*1.35)+.4*bp(x,f*2.7,f*3.2))
pin=lambda s:S_((0,burst(.03,1400,6500,.006,s)),(.045,burst(.04,900,5200,.01,s+1),.9))
bicho('siri',lambda:S_((0,pin(1),.8),(.14,pin(3),.8),(.26,lat(voz([(0,250),(.4,310),(1,225)],.32,'EA',1.15,seed=2,am=22,sopro=.25)),.9)),
 lambda:S_(*[(t,pin(k*2),.7) for k,t in enumerate((0,.12,.24,.3,.42))],(.1,modal(620,.4,((1,1,.09),(2.32,.6,.06),(4.1,.35,.03))),.4),(.44,lat(voz([(0,240),(.6,350),(1,300)],.24,'AE',1.2,seed=4,am=18)),.8)),
 lambda:S_((0,modal(520,.5,((1,1,.13),(2.32,.7,.08),(3.9,.5,.05),(6.2,.3,.02))),.8),(.06,lat(voz([(0,420),(.2,520),(1,210)],.34,'EO',1.15,seed=6,am=26,sopro=.3))),(.36,pin(9),.7)))
# anta regador: assobio de anta que termina em chuveirinho
chuv=lambda d,s:norm(bp(nz(N_(d),s),2600,8200))*env(N_(d),.03,.12)*(.75+.25*np.sin(2*np.pi*17*T(d)))
bicho('anta',lambda:S_((0,voz([(0,1250),(.35,1650),(1,980)],.42,'UI',1.4,'sin',seed=1,sopro=.35)),(.38,chuv(.26,2),.35)),
 lambda:S_((0,voz([(0,900),(1,1500)],.15,'UI',1.4,'sin',sopro=.3)),(.17,voz([(0,1100),(1,1900)],.17,'UI',1.4,'sin',sopro=.3)),(.3,chuv(.4,3),.45),*[(.4+.07*k,bolha(700+160*k,.05),.6) for k in range(4)]),
 lambda:S_((0,norm(bp(nz(N_(.16),5),500,4200))*env(N_(.16),.004,.12)),(.05,voz([(0,700),(.2,1700),(1,520)],.36,'AU',1.2,seed=7,am=16,sopro=.4)),(.24,chuv(.3,8),.5)))
# coruja bule: pio que é apito de chaleira começando a ferver; tampinha batendo
tamp=lambda s:modal(1350+90*(s%3),.14,((1,1,.028),(2.51,.6,.018),(4.6,.35,.01)))
apito=lambda a,b,d,s:norm(np.sin(2*np.pi*np.cumsum(cur([(0,a),(.6,b),(1,b*.96)],N_(d))*(1+.012*np.sin(2*np.pi*22*T(d))))/SR)+.5*bp(nz(N_(d),s),a*.9,b*1.6))*env(N_(d),.05,.09)
bicho('coruja',lambda:S_((0,voz([(0,390),(.5,440),(1,380)],.2,'UU',1.1,'sin',seed=1,sopro=.2)),(.27,voz([(0,390),(.4,480),(1,350)],.42,'UU',1.1,'sin',seed=2,sopro=.25,am=6)),(.62,tamp(1),.4)),
 lambda:S_((0,tamp(1),.6),(.08,tamp(2),.6),(.16,tamp(3),.6),(.1,bolhas(8,.4,4,260,700),.5),(.22,apito(900,1700,.45,5),.6)),
 lambda:S_((0,apito(1500,2700,.36,6),.9),(.05,voz([(0,760),(.2,900),(1,420)],.34,'UO',1.1,seed=7,jit=.05),.6),*[(.06*k,tamp(k),.5) for k in range(6)]))
# jabuti vitrola: chiado de agulha, disco que começa devagar e acerta a rotação
chiado=lambda d,s:S_((0,graos(int(60*d),d,s,2200,8000,.0016),.5),(0,norm(bp(nz(N_(d),s+1),900,4200))*env(N_(d),.02,.05),.12))
def disco(notas,p,d,v0,v1,s):  # toca as notas com a rotação mudando de v0 para v1
    t=T(d); r=cur([(0,v0),(.55,v1),(1,v1)],len(t)); tt=np.cumsum(r)/SR; k=np.minimum((tt/p).astype(int),len(notas)-1); f=np.array(notas)[k]*r*(1+.008*np.sin(2*np.pi*5.5*t)); u=(tt%p)/p
    x=np.sin(ph(f))+.5*np.sin(2*ph(f))+.3*np.sin(3*ph(f)); return norm(bp(x*np.exp(-u*2.2)*np.minimum(1,u*30),420,3400))*env(len(t),.02,.08)
bicho('jabuti',lambda:S_((0,chiado(.75,1),.35),(.1,disco((392,494,587,494),.15,.62,.55,1.,2),.85)),
 lambda:S_((0,chiado(.8,3),.3),(.02,disco((587,698,784,698,880,784),.115,.74,.7,1.12,4),.9),(.3,voz([(0,240),(.5,330),(1,280)],.3,'OA',.85,seed=4),.5)),
 lambda:S_((0,norm(bp(saw(cur([(0,900),(.3,2300),(1,700)],N_(.2)),N_(.2)),700,5200)*(.5+.5*nz(N_(.2),6)))*env(N_(.2),.004,.05),.8),(.18,disco((587,494,392,330),.1,.5,1.1,.3,7),.8)))
# peixe-boi de capa: assobio gordo debaixo d'água, bota de borracha, pingo na capa
pingo=lambda n,d,s:graos(n,d,s,1200,3600,.006)
bicho('peixeboi',lambda:S_((0,bolhas(5,.3,1,240,520),.45),(.05,voz([(0,300),(.3,430),(.7,390),(1,470)],.55,'UOU',.8,'sin',seed=1,sopro=.15,a=.06,r=.15))),
 lambda:S_((0,voz([(0,420),(1,560)],.16,'UO',.85,'sin',sopro=.15)),(.18,voz([(0,500),(.5,720),(1,640)],.3,'UA',.85,seed=3,am=7,sopro=.15)),(.1,pingo(16,.5,4),.5),(.46,bolhas(5,.2,5,400,900),.6)),
 lambda:S_((0,norm(bp(nz(N_(.4),5),260,2600))*env(N_(.4),.006,.32),.7),(.03,voz([(0,560),(.2,700),(1,300)],.34,'UO',.85,seed=6,am=14)),(.24,pingo(14,.3,7),.6)))
# arraia do arraial: planada de vento com sininhos de estrela; susto é bombinha de estalo bem fraquinha
sino=lambda f:modal(f,.5,((1,1,.16),(2.01,.45,.1),(3.02,.25,.06)))
plana=lambda d,a,b,s:norm(bp(nz(N_(d),s),a,b))*env(N_(d),d*.35,d*.5)
bicho('arraia',lambda:S_((0,plana(.7,420,1500,1),.55),*[(.1+.1*k,sino(880*2**(q/12)),.6) for k,q in enumerate((0,7,12,16))],(.2,voz([(0,300),(.5,420),(1,360)],.5,'UO',1.,'sin',seed=2,a=.12,r=.2),.5)),
 lambda:S_(*[(.075*k,sino(988*2**(q/12)),.6) for k,q in enumerate((0,4,7,12,7,12,16,19))],(0,plana(.6,600,2600,3),.4),(.2,fole([(0,494),(.5,494),(.52,659),(1,659)],.45),.35)),
 lambda:S_(*[(.09*k,burst(.05,900,6000,.009,k+4),.8) for k in range(3)],(.05,voz([(0,900),(.3,1150),(1,420)],.42,'IO',1.05,seed=5,am=12,sopro=.25)),(.3,sino(1480),.35)))
# boi de fitas: mugido com tambor de couro, matraca e chocalho de guizo
matr=lambda s:modal(1050+120*(s%2),.09,((1,1,.014),(2.2,.7,.01),(3.7,.4,.006)))
guiz=lambda n,d,s:graos(n,d,s,4200,9000,.012)
mu=lambda a,b,d,s:voz([(0,a),(.35,b),(.8,b*.94),(1,a*.8)],d,'UOU',.72,seed=s,am=0,sopro=.22,jit=.03,a=.07,r=.18)
cour=lambda f,g=.24:S_((0,modal(f,g,((1,1,.09),(1.59,.6,.06),(2.3,.4,.04),(3.4,.25,.02)))),(0,burst(.02,500,2500,.006,3),.4))
bicho('boifitas',lambda:S_((0,cour(290),.5),(.08,mu(215,290,.72,1)),(.1,bp(mu(430,580,.7,8),500,1800),.55),(.3,guiz(14,.4,2),.25)),
 lambda:S_(*[(t,matr(k),.65) for k,t in enumerate((0,.1,.2,.25,.35,.45,.55,.6))],*[(t,cour(f),.8) for t,f in ((0,190),(.25,240),(.35,190),(.6,280))],(.14,mu(210,310,.45,4),.75),(.1,guiz(20,.55,5),.3)),
 lambda:S_((0,cour(150,.35)),(.03,mu(300,380,.36,6)),(.02,guiz(22,.4,7),.45),(.32,matr(1),.6),(.4,matr(2),.6)))
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    ruim=0
    for n in list(C):
        try: C[n]()
        except Exception as e: ruim=1; print('FALHOU',n,repr(e)[:160])
    if ruim: raise SystemExit
    x,idx=render(); grava('bichos13',x); json.dump(idx,open('sons_13.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/bichos13.wav -c:a libvorbis -q:a 6 out/bichos13.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<17))**2; f=np.fft.rfftfreq(1<<17,1/SR); print(n,round(b-a,2),int((X*f).sum()/X.sum()),'pico',round(np.abs(w).max(),2),'rms',round(float(np.sqrt((w**2).mean())),3),'grave<250',round(float(X[f<250].sum()/X.sum()),2))

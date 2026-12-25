# Décima quarta fita: as quatro aberturas de nascimento que estavam mudas. Sincronizadas com client/Lib/Abertura (tempo = u x duração).
from sons4 import *
import sons
from sons2 import *
from sons import *
sons.C.clear(); C=sons.C; S_=lambda *a:seq(*a)
swish=lambda d,s,a=600,b=4200:norm(bp(nz(N_(d),s),a,b))*env(N_(d),d*.4,d*.45)
sino=lambda f:modal(f,.5,((1,1,.16),(2.01,.45,.1),(3.02,.25,.06)))
matr=lambda s:modal(1050+120*(s%2),.09,((1,1,.014),(2.2,.7,.01),(3.7,.4,.006)))
cour=lambda f,g=.24:S_((0,modal(f,g,((1,1,.09),(1.59,.6,.06),(2.3,.4,.04),(3.4,.25,.02)))),(0,burst(.02,500,2500,.006,3),.4))
# colcha (2,4 s): dez lanternas pegam fogo numa escadinha, a linha costura as estrelas, duas batidas de asa, o céu sobe
D=2.4; esc=(0,2,4,7,9,12,14,16,19,21)
C['ab_colcha']=lambda:S_(*[((.05+.032*(k+1))*D,norm(bp(nz(N_(.12),k+2),900,5200))*env(N_(.12),.02,.08),.4) for k in range(10)],*[((.06+.032*(k+1))*D,sino(523*2**(esc[k]/12)),.38) for k in range(10)],
 *[(.40*D+.028*k,click(1,.01,.01,k+3),.4) for k in range(9)],(.44*D,sino(1568),.35),(.5*D,swish(.2,4,260,1700),.7),(.58*D,swish(.2,5,300,2000),.8),
 (.63*D,norm(bp(nz(N_(.86),9),380,4600)*(1+.5*np.sin(2*np.pi*15*T(.86))))*env(N_(.86),.3,.45),.9),*[(.68*D+.05*k,nt('sanfona',62+q,.5),.33) for k,q in enumerate((0,4,7,12))])
# fitas (2,2 s): matraca de boi-bumbá, cada batida arrasta pano; ele bufa, risca o chão e vem
E_=2.2; bate=(.07,.15,.23,.27,.35,.43)
C['ab_fitas']=lambda:S_(*[(u*E_,matr(k),.85) for k,u in enumerate(bate)],*[(u*E_+.045,matr(k+1),.5) for k,u in enumerate(bate)],*[(u*E_+.02,swish(.16,k+20,900,5200),.4) for k,u in enumerate(bate)],
 (.45*E_,norm(bp(nz(N_(.24),7),350,2600)*(1+.6*np.sin(2*np.pi*28*T(.24))))*env(N_(.24),.03,.16),.8),(.56*E_,arranha(.18,6,1),.45),
 *[(.65*E_+.085*k,cour((230,300)[k%2],.16),.75) for k in range(6)],(.66*E_,voz([(0,240),(.35,330),(1,250)],.62,'UOU',.72,seed=4,sopro=.25,jit=.03),.8),(.68*E_,swish(.62,11,500,6000),.7),(.7*E_,graos(34,.6,5,4200,9000,.012),.3))
# porta (1,9 s): toc toc toc, a chave roda sozinha, a dobradiça range, a porta despenca
P_=1.9; toc=lambda f,s:S_((0,modal(f,.16,((1,1,.035),(2.4,.6,.02),(4.3,.35,.01)))),(0,burst(.02,700,3600,.005,s),.6))
def range_(d,s): t=T(d); f=cur([(0,430),(.4,610),(.7,520),(1,780)],len(t)); q=np.sign(np.sin(ph(f*.5)))*np.exp(-((ph(f*.5)/np.pi)%1)*5); return norm(bp(q+.25*nz(len(t),s),500,4200))*env(len(t),.05,.08)
C['ab_porta']=lambda:S_((.01,toc(330,1)),(.1*P_,toc(350,2)),(.2*P_,toc(310,3)),(.38*P_,click(5,.03,.024,4),.8),(.46*P_,modal(1500,.08,((1,1,.015),(2.6,.5,.008))),.7),(.47*P_,range_(.26,5),.6),
 (.62*P_,swish(.62,8,280,2600),.6),(.93*P_,S_((0,modal(240,.4,((1,1,.1),(1.7,.8,.07),(2.9,.6,.05),(4.6,.4,.03)))),(0,burst(.22,400,5200,.05,9),.8),(.09,modal(330,.2,((1,1,.05),(2.2,.6,.03))),.5))))
# gruta (1,9 s): olho por olho se abrindo com um pingo de mel, os dentes batem, o ronco faz tremer, a boca arrasta pedra
G_=1.9; hora=(.04,.174,.186,.27,.3,.33,.36); ronco=lambda d,s:norm(bp(nz(N_(d),s)*(.35+.65*np.abs(np.sin(2*np.pi*13*T(d)))),260,1500))*env(N_(d),.03,.2)
C['ab_gruta']=lambda:S_(*[(u*G_,bolha(420+95*k,.09),.75) for k,u in enumerate(hora)],*[(u*G_+.03,modal(1900-120*k,.1,((1,1,.02),(2.4,.3,.012))),.25) for k,u in enumerate(hora)],
 (.545*G_,S_((0,dente(4)),(0,modal(560,.3,((1,1,.05),(2.1,.7,.035),(3.6,.5,.02))),.9),(.012,burst(.08,800,6000,.015,6),.8))),(.56*G_,ronco(.42,7),.75),(.56*G_,voz([(0,150),(.4,190),(1,120)],.45,'OA',.7,seed=8,am=24,sopro=.35),.6),
 (.64*G_,norm(bp(nz(N_(.66),12),350,3000))*env(N_(.66),.15,.35),.7),(.64*G_,graos(46,.62,3,500,3200,.012),.7))
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    ruim=0
    for n in list(C):
        try: C[n]()
        except Exception as e: ruim=1; print('FALHOU',n,repr(e)[:160])
    if ruim: raise SystemExit
    x,idx=render(); grava('aberturas14',x); json.dump(idx,open('sons_14.json','w'),indent=0); subprocess.run('ffmpeg -y -loglevel error -i out/aberturas14.wav -c:a libvorbis -q:a 5 out/aberturas14.ogg',shell=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<18))**2; f=np.fft.rfftfreq(1<<18,1/SR); g=X[f<250].sum()/X.sum(); h=int(.1*SR)
        print(n,round(b-a,2),'grave %.2f'%g,'pico %.2f'%np.abs(w).max(),'rms %.2f'%np.sqrt((w**2).mean()),' '.join('%d'%(100*np.sqrt((w[i:i+h]**2).mean())) for i in range(0,len(w),h)))

# Quinta fita: um som para cada achado usado, mais o tombo na casca, o espeto do abacaxi, a abóbora rachando e a cesta.
from sons4 import *
import sons
sons.C.clear(); C=sons.C
P5=lambda *a:seq(*a)
C['us_banana']=lambda:P5((0,norm(bp(nz(N_(.3),4),700,3800))*env(N_(.3),.05,.22),.7),(.06,arranha(.18,7,1),.4),(.34,tapa(4,.35),.8),(.36,bolha(260,.09),.7))
C['us_escorrega']=lambda:P5((0,np.sin(ph(cur([(0,420),(.7,1500),(1,1750)],N_(.34))))*env(N_(.34),.03,.1),.6),(.02,norm(bp(nz(N_(.3),8),900,4200))*env(N_(.3),.02,.2),.4),(.42,tapa(7,.6)),(.42,tom(240,110,.2,.05),.7))
C['us_manga']=lambda:P5((0,norm(bp(nz(N_(.42),3),400,2600))*(.5+.5*np.sin(ph(cur([(0,22),(1,46)],N_(.42)))))*env(N_(.42),.1,.1),.7),(.1,glug(230,.13),.7),(.26,glug(280,.13),.8),(.46,bolha(500,.05)),(.55,modal(1560,.5,((1,1,.12),(2.4,.5,.06))),.5),(.63,modal(1960,.5,((1,1,.12),(2.4,.5,.06))),.5))
C['us_abacaxi']=lambda:P5(*[(k*.045,modal(1250+170*k,.18,((1,1,.03),(2.7,.5,.02))),.5) for k in range(6)],(.26,nt('trompete',60,.14,.7),.5),(.4,nt('trompete',67,.4,.8),.55))
C['us_espeta']=lambda:P5(*[(k*.028,modal(2100+240*k,.12,((1,1,.02),(1.9,.7,.012))),.6) for k in range(5)],(.02,burst(.1,900,8000,.02,5),.8),(.12,voz([(0,520),(.3,980),(1,640)],.34,'I',1.6),.6))
C['us_garapa']=lambda:P5(*[(k*.17,glug(190+34*k,.12),.85) for k in range(4)],(.04,arranha(.5,3,1),.16),(.74,voz([(0,240),(1,170)],.36,'A',1.0,sopro=.6),.55))
C['us_feijao']=lambda:P5((0,graos(24,.25,5,500,2600,.012),.6),(.12,np.sin(ph(cur([(0,120),(.5,380),(1,900)],N_(.62))))*env(N_(.62),.08,.12),.55),*[(.16+.075*k,nt('kalimba',57+[0,4,7,12,16,19][k],.3),.5) for k in range(6)],(.6,norm(bp(nz(N_(.6),6),500,3200))*env(N_(.6),.12,.4),.6))
C['us_cogumelo']=lambda:P5((0,arranha(.14,5,1),.6),(.14,tom(150,300,.12,.05)),(.16,burst(.08,300,2600,.02,3),.7),(.24,np.sin(ph(260+130*np.sin(np.linspace(0,1,N_(.55))*48)*np.exp(-np.linspace(0,1,N_(.55))*4)))*env(N_(.55),.004,.4),.6))
C['us_acai']=lambda:P5((0,bolhas(12,.4,3,240,900),.7),(.32,tom(110,230,.4,.18),.8),(.34,nt('viola',45,.7),.55),(.42,nt('viola',52,.7),.5),(.5,nt('viola',57,.8),.5))
C['us_pinhao']=lambda:P5((0,np.sin(ph(cur([(0,180),(1,320)],N_(.16))))*env(N_(.16),.05,.02),.4),(.16,tapa(6,.3),.8),(.18,norm(bp(nz(N_(.3),2),1400,6000))*env(N_(.3),.02,.24),.45),(.48,claq(740,.08,3)))
C['us_lasca']=lambda:P5(*[(k*.1,modal([1319,1568,1976,2349,2637,3136][k],1.1-.1*k,((1,1,.4),(2.76,.3,.16),(5.4,.12,.05))),.4) for k in range(6)])
C['us_sempreviva']=lambda:P5((0,graos(14,.2,4,1500,7000,.006),.4),(.1,nt('kalimba',72,.7),.6),(.22,nt('kalimba',76,.7),.55),(.34,nt('kalimba',79,.9),.55),(.34,click(3,.02,.012,5),.4))
C['us_ipe']=lambda:hp(P5((0,norm(bp(nz(N_(.9),9),900,5200))*env(N_(.9),.3,.45),.4),*[(.08+.11*k,nt('viola',[62,66,69,74,78][k],.8),.45) for k in range(5)],(.62,rv(np.asarray(assobio(78,.35,.8))),.35)),190)
C['us_palito']=lambda:P5((0,claq(980,.05,4),.7),(.1,dente(4),.8),(.13,graos(12,.14,7,1800,8000,.004),.7),(.32,dente(6),.7),(.5,nt('sanfona',74,.3,.6),.45),(.6,nt('sanfona',78,.4,.6),.45))
C['us_ervilha']=lambda:P5(*[(.03*k*(1+.12*k),seq((0,bolha(420+90*(k%3),.05)),(0,burst(.05,700,5000,.01,k+3),.7)),.9) for k in range(7)],(0,arranha(.08,3,1),.5))
C['us_dente']=lambda:P5((0,vira(.2,5,600,3000),.5),(.2,claq(420,.07,3),.7),(.32,claq(380,.07,5),.6),(.42,siss(.4,6),.3),(.5,voz([(0,300),(.4,210),(1,150)],.36,'E',.9,am=18),.5))
C['us_cebola']=lambda:P5(*[(k*.13,norm(bp(nz(N_(.12),k+4),800+260*k,5200))*env(N_(.12),.01,.08),.6) for k in range(4)],(.5,bua(430,.5,3),.6),(.8,bua(510,.45,5),.4))
C['us_pimenta']=lambda:P5((0,dente(8),.8),(.1,siss(.24,3),.4),(.3,fogo(.7,4),.9),(.3,voz([(0,340),(.3,760),(1,620)],.5,'A',1.4),.5))
C['us_figo']=lambda:P5((0,bolha(330,.08),.8),(.1,norm(bp(nz(N_(.7),4),240,1500))*env(N_(.7),.25,.35),.5),(.2,nt('kalimba',60,.8),.5),(.38,nt('kalimba',64,.8),.5),(.56,nt('kalimba',67,1.0),.5))
C['us_caco']=lambda:P5((0,modal(480,.3,((1,1,.05),(2.3,.7,.03),(3.9,.4,.02)))),(.03,graos(16,.2,6,900,6000,.008),.6),(.2,arranha(.2,8,1),.6),(.4,tapa(9,.6)),(.4,modal(240,.5,((1,1,.12),(1.7,.6,.08),(2.9,.3,.04))),.8))
C['us_semente']=lambda:P5((0,arranha(.16,4,1),.4),(.14,bolha(210,.13)),(.16,tom(330,150,.2,.07),.7),(.3,burst(.09,260,1900,.03,6),.8),(.42,voz([(0,560),(.5,720),(1,520)],.18,'U',1.7,'sin'),.35))
C['us_racha']=lambda:P5((0,claq(300,.1,6)),(.05,burst(.18,260,4200,.05,8)),(.08,graos(18,.3,9,500,3200,.012),.6),(.12,splash(.3,6,240,2600),.4))
C['us_pipoca']=lambda:P5(*[(.5*r_,seq((0,bolha(380+260*r2,.045)),(0,burst(.035,800,6000,.008,k+2),.8)),.55+.35*r2) for k,(r_,r2) in enumerate(np.random.default_rng(6).uniform(0,1,(15,2)))])
C['us_agulha']=lambda:P5((0,modal(3300,.5,((1,1,.18),(2.1,.3,.08))),.5),*[(.14+.13*k,norm(bp(nz(N_(.1),k+5),1600,7000))*env(N_(.1),.05,.03),.45) for k in range(5)],(.2,np.sin(ph(cur([(0,880),(1,1760)],N_(.6))))*env(N_(.6),.1,.3),.22))
C['cesta_abre']=lambda:P5((0,arranha(.26,9,1),.55),(.06,graos(26,.3,3,500,3400,.01),.6),(.24,vira(.2,7,500,3600),.5),(.36,nt('viola',59,.5),.4),(.44,nt('viola',66,.6),.4))
C['cesta_chega']=lambda:P5((0,tapa(3,.6),.7),(.04,graos(30,.4,8,500,4200,.01),.6),*[(.12+.09*k,nt('sanfona',[62,66,69,74][k],.28,.7),.45) for k in range(4)],(.52,nt('viola',74,.8),.5))
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    ruim=0
    for n in list(C):
        try: C[n]()
        except Exception as e: ruim=1; print('FALHOU',n,repr(e)[:160])
    if ruim: raise SystemExit
    x,idx=render(); grava('usos5',x); json.dump(idx,open('sons_5.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/usos5.wav -c:a libvorbis -q:a 6 out/usos5.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<17))**2; f=np.fft.rfftfreq(1<<17,1/SR); print(n,round(b-a,2),int((X*f).sum()/X.sum()),'pico',round(np.abs(w).max(),2),'rms',round(float(np.sqrt((w**2).mean())),3),'<150Hz',round(float(X[f<150].sum()/X.sum()),2))

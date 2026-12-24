# Quarta fita: o filme de nascimento dos superiores. Coração, sucção, impacto, o livro de dobradura e um som de abertura por bicho.
from sons import *
import sons
sons.C.clear(); C=sons.C
def rv(x): return np.asarray(x)[::-1].copy()
def soma_(*xs): return seq(*[(0,x,g) for x,g in xs])
N_=lambda s: int(s*SR)
# o grave do coração some no alto-falante do celular: as camadas de 180-420 Hz é que se ouvem lá
def bum(f,d,k): return seq((0,tom(f,f*.55,d,.1),.8),(0,tom(f*3.1,f*1.7,d*.6,.05),.75),(0,tom(f*5.4,f*2.6,d*.35,.028),.45),(.004,norm(lp(nz(N_(.1),k),700))*env(N_(.1),.004,.08),.55))
C['sus_batida']=lambda:seq((0,bum(76,.34,3)),(.19,bum(64,.4,5),.8))
C['sus_engole']=lambda:seq((0,rv(norm(bp(nz(N_(.48),7),300,6500))*np.exp(-np.linspace(0,1,N_(.48))*5)),.8),(0,np.sin(ph(cur([(0,70),(.6,140),(1,620)],N_(.48))))*np.linspace(0,1,N_(.48))**2.4*env(N_(.48),.02,.012),.5))
C['sus_impacto']=lambda:seq((0,tom(150,27,1.5,.5)),(0,burst(.5,120,7000,.1,41),.8),(.03,modal(92,1.8,((1,1,.7),(1.51,.6,.5),(2.27,.45,.35),(3.2,.25,.2)))),(.12,norm(lp(nz(N_(1.4),8),420))*env(N_(1.4),.02,1.3),.4))
C['sus_nome']=lambda:seq((0,tom(210,70,.3,.09)),(0,burst(.09,700,8000,.012,12),.8),(.02,nt('viola',38,1.0),.6),(.02,nt('viola',45,1.0),.5),(.04,modal(620,.6,((1,1,.16),(1.48,.5,.1),(2.6,.3,.06))),.3))
C['livro_abre']=lambda:seq(*[(k*.055,norm(bp(nz(N_(.09),k+2),500+90*k,4200))*env(N_(.09),.012,.06),.55+.08*k) for k in range(5)],(.3,tapa(5,.7),.8),(.32,nt('kalimba',67,.5),.35),(.38,nt('kalimba',74,.6),.35))
C['livro_fecha']=lambda:seq((0,norm(bp(nz(N_(.26),6),380,2600))*env(N_(.26),.16,.06),.7),(.25,tapa(9,.5)),(.25,tom(130,60,.16,.04),.8))
C['vira_papel']=lambda:seq((0,vira(.34,4,700,5200),.8),(.33,burst(.05,300,3600,.012,6),.7))
# aberturas
C['ab_garra']=lambda:seq(*[(k*.115,norm(arranha(.16,10+k,1))*env(N_(.16),.01,.05)[:N_(.16)],1) for k in range(4)],*[(k*.115,burst(.14,900,9000,.03,20+k),.7) for k in range(4)],(.55,norm(pano(.5,3,9)),.8),(.5,voz([(0,70),(.3,105),(1,48)],.7,'OA',.55,am=26,sopro=.4),.7))
C['ab_pano']=lambda:seq(*[(.05+k*.052,click(1,.01,.01,k+2),.7) for k in range(9)],(.46,norm(hp(nz(N_(.6),5),900)*(np.random.default_rng(3).uniform(0,1,N_(.6))>.9))*env(N_(.6),.05,.3),1),(.46,norm(bp(nz(N_(.6),15),700,3800))*env(N_(.6),.05,.4),.6),(.62,voz([(0,1500),(.3,2100),(1,900)],.5,'IA',1.2,am=70,sopro=.5),.45))
C['ab_mare']=lambda:seq((0,norm(bp(nz(N_(1.3),9),160,1500))*env(N_(1.3),.35,.8)),(.2,bolhas(16,1.0,4,140,700),.6),(.55,voz([(0,96),(.4,128),(1,72)],.8,'UO',.6,sopro=.15),.7))
C['ab_enchente']=lambda:seq((0,modal(520,.4,((1,1,.08),(2.7,.6,.05),(4.1,.4,.03)))),(.04,norm(bp(nz(N_(1.1),2),300,5000))*env(N_(1.1),.4,.3),.9),(.1,bolhas(26,.9,6,300,1700),.6),(.95,splash(.5,8,200,5000),.9))
C['ab_fogo']=lambda:seq((0,fogo(1.2,5)),(.1,norm(lp(nz(N_(1.0),6),500))*env(N_(1.0),.5,.35),.8),*[(.35+k*.13,claq(620,.06,k+2),.7-.05*k) for k in range(6)])
C['ab_vapor']=lambda:seq((0,siss(.9,5),.7),(.05,glug(180,.12),.8),(.2,glug(150,.14),.8),(.38,glug(210,.12),.8),(.5,p('panela1'),.5),(.55,norm(bp(nz(N_(.7),6),900,3000))*env(N_(.7),.2,.4),.6))
C['ab_cinema']=lambda:seq(*[(k*.23,modal(1000,.12,((1,1,.05),(2,.3,.03))),.7) for k in range(3)],(0,click(26,.028,.024,5),.35),(.7,norm(bp(nz(N_(.5),4),300,2200))*env(N_(.5),.1,.3),.6),(.78,nt('trompete',67,.16,.8),.5),(.95,nt('trompete',72,.4,.8),.5))
C['ab_raio']=lambda:seq((.13,raio(.32,4),.9),(.14,burst(.4,200,9000,.07,9)),(.3,norm(lp(nz(N_(1.0),3),300))*env(N_(1.0),.02,.8),.8),*[(.4+.08*k,modal(2100+260*k,.16,((1,1,.03),(1.9,.6,.02))),.35) for k in range(6)])
C['ab_folhas']=lambda:seq((0,graos(60,.4,5,1800,9000,.006),.7),(.4,norm(bp(nz(N_(.7),7),500,4200))*env(N_(.7),.3,.3)),(.42,graos(70,.6,8,1500,8000,.006),.7),(.5,rv(np.asarray(assobio(74,.4,.8))),.5))
C['ab_mordida']=lambda:seq(*[(.1+k*.215,seq((0,dente(k+3)),(.03,burst(.09,700,5200,.02,k+9),.8),(.09,graos(6,.08,k,1200,6000,.004),.6)),1) for k in range(4)],(1.0,voz([(0,1500),(.5,1900),(1,1500)],.09,'I',2.0,'sin'),.6))
C['ab_chuva']=lambda:seq(*[(.02+.07*k*(1-.03*k),bolha(620+180*(k%4),.06),.5+.03*k) for k in range(12)],(.45,norm(hp(nz(N_(.8),4),1800))*env(N_(.8),.3,.4),.6),(.6,bua(420,.5,3),.5))
C['ab_fole']=lambda:seq((0,fole([(0,190),(.5,240),(1,210)],.24),.5),(.22,rv(fole([(0,160),(1,200)],.2)),.4),(.44,fole([(0,220),(1,300)],.16),.5),(.6,nt('sanfona',62,.6),.6),(.6,nt('sanfona',66,.6),.5),(.6,nt('sanfona',69,.6),.5),(.7,claq(300,.1,3),.6))
C['ab_tampa']=lambda:seq((0,modal(410,.12,((1,1,.02),(2.3,.5,.01))),.6),(.14,arranha(.14,6,1),.5),(.4,click(9,.018,.014,4),.8),(.56,tom(180,520,.12,.05)),(.57,burst(.1,500,7000,.02,7),.9),(.64,siss(.5,8),.4),(.7,risada(330,4,.09,1.2),.45))
C['ab_olho']=lambda:seq(*[(k*.045,modal(2600-60*k,.12,((1,1,.03),(2.4,.3,.02))),.35) for k in range(9)],(.45,voz([(0,58),(.4,84),(1,50)],.85,'UO',.5,am=22,sopro=.5)),(.5,norm(lp(nz(N_(.7),6),380))*env(N_(.7),.3,.35),.5))
C['ab_calendario']=lambda:seq(*[(.06+.1*k,norm(vira(.12,k+3,900,6000)),.7) for k in range(4)],(.55,modal(196,1.1,((1,1,.5),(2.01,.5,.35),(2.9,.35,.2),(4.2,.2,.1)))),(.78,voz([(0,260),(.35,470),(.8,430),(1,300)],.62,'UO',.8,sopro=.2),.6))
C['ab_redemoinho']=lambda:seq((0,norm(bp(nz(N_(1.25),8),300,2400))*(.35+.65*np.sin(ph(cur([(0,3),(.5,9),(1,16)],N_(1.25))))**2)*env(N_(1.25),.3,.3)),(.5,risada(560,5,.085,1.5,'I',1.03),.5),(.1,assobio(81,.35,.6),.35))
C['ab_chapeu']=lambda:seq((.1,claq(520,.06,4),.7),(.4,norm(bp(nz(N_(.45),5),400,2600))*env(N_(.45),.25,.15),.8),(.62,nt('viola',57,.6),.6),(.7,nt('viola',61,.6),.6),(.78,nt('viola',64,.7),.6),(.86,nt('viola',69,.9),.6),(.8,voz([(0,900),(.4,1500),(1,1250)],.3,'IU',1.5,'sin'),.4))
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    ruim=0
    for n in list(C):
        try: C[n]()
        except Exception as e: ruim=1; print('FALHOU',n,repr(e)[:160])
    if ruim: raise SystemExit
    x,idx=render(); grava('nasce4',x); json.dump(idx,open('sons_4.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/nasce4.wav -c:a libvorbis -q:a 6 out/nasce4.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<17))**2; f=np.fft.rfftfreq(1<<17,1/SR); print(n,round(b-a,2),int((X*f).sum()/X.sum()),'pico',round(np.abs(w).max(),2),'rms',round(float(np.sqrt((w**2).mean())),2))

# Nona fita: os marcos do mapa. Batida de dentro da casca, quique, rolada, pião, soluço, respiração, lamparina,
# rachadura e o estouro; e a roda da sorte (dente da catraca, freada, prêmio e "quase").
from sons4 import *
import sons
sons.C.clear(); C=sons.C
P5=lambda *a:seq(*a)
cas=lambda f,d=.1,k=1:P5((0,modal(f,d,((1,1,.022),(1.83,.55,.014),(3.1,.3,.008),(4.7,.15,.005)))),(0,burst(.03,700,4200,.005,k),.45))   # casca de ovo: seca, curta, oca
C['mc_trim']=lambda:P5(*[(t+k*.045,modal(1480 if k%2 else 1240,.12,((1,1,.05),(2.4,.6,.03),(4.1,.3,.015))),.6) for t in (0,.62) for k in range(9)])
C['mc_gancho']=lambda:P5((0,claq(520,.06,3),.8),(.07,claq(380,.07,5),.7),(.09,modal(1240,.2,((1,1,.05),(2.4,.4,.03))),.25))
C['mc_apito']=lambda:P5((0,norm(np.sin(ph(cur([(0,900),(.35,1500),(1,2350)],N_(2.4)))+.5*np.sin(2*np.pi*27*T(2.4))[:N_(2.4)]))*np.linspace(0,1,N_(2.4))**1.6*env(N_(2.4),.05,.08),.45),(0,norm(bp(nz(N_(2.4),5),1200,6000))*np.linspace(0,1,N_(2.4))**1.4*env(N_(2.4),.05,.08),.35),*[(.2+k*.19-(k*k*.004),bolha(260+30*(k%4),.07),.35) for k in range(11)])
C['mc_tampa']=lambda:P5((0,tapa(7,1.),.8),(0,modal(310,.5,((1,1,.12),(2.3,.7,.09),(3.9,.4,.05))),.7),(.01,norm(bp(nz(N_(.9),8),500,7000))*np.exp(-np.linspace(0,1,N_(.9))*4),.7))
for _k,_n in enumerate((62,65,67,69,72)): C['mc_osso%d'%(_k+1)]=lambda n=_n,k=_k:P5((0,modal(440*2**((n-69)/12),.5,((1,1,.13),(3.93,.35,.035),(9.2,.12,.01)))),(0,burst(.02,900,5000,.004,k+2),.35))
C['mc_errou']=lambda:P5((0,modal(196,.35,((1,1,.06),(1.41,.8,.05),(2.7,.4,.03)))),(.13,modal(165,.4,((1,1,.07),(1.41,.8,.05),(2.7,.4,.03))),.9),(.02,graos(9,.3,5,700,4000,.006),.4))
C['mc_batata']=lambda:P5(*[(t,nt('pifano',n,d,.8),.6) for t,n,d in ((0,72,.2),(.22,72,.2),(.44,76,.2),(.66,72,.24),(.92,69,.2),(1.14,67,.34),(1.62,67,.26),(1.96,69,.26),(2.3,72,.42))],*[(t,claq(700,.05,3),.4) for t in (0,.44,.92,1.62,1.96,2.3)])
C['mc_vira']=lambda:P5((0,norm(bp(nz(N_(.22),3),300,2400))*(.4+.6*np.abs(np.sin(2*np.pi*38*T(.22))[:N_(.22)]))*env(N_(.22),.02,.04),.6),(.2,tapa(5,.9),.7),(.2,modal(880,.4,((1,1,.1),(1.5,.5,.06))),.4))
C['mc_disco']=lambda:P5((0,np.sin(ph(cur([(0,210),(.4,420),(1,980)],N_(1.9)))+2.2*np.sin(2*np.pi*9*T(1.9))[:N_(1.9)])*env(N_(1.9),.15,.4),.5),*[(.15*k,modal(1100+170*(k%5),.2,((1,1,.05),(2.7,.4,.03))),.22) for k in range(11)])
C['mc_sino']=lambda:modal(523,2.6,((1,1,.7),(2.0,.6,.5),(2.76,.5,.35),(4.1,.3,.2),(5.4,.2,.1)))
C['mc_lingua']=lambda:P5((0,norm(bp(nz(N_(1.1),6),260,1700))*(.6+.4*np.sin(ph(cur([(0,4),(1,13)],N_(1.1)))))*env(N_(1.1),.1,.3),.7),(.1,np.sin(ph(cur([(0,760),(1,250)],N_(.9))))*env(N_(.9),.08,.3),.3),(.98,bolha(300,.12),.7))
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    ruim=0
    for n in list(C):
        try: C[n]()
        except Exception as e: ruim=1; print('FALHOU',n,repr(e)[:160])
    if ruim: raise SystemExit
    x,idx=render(); grava('marco9',x); json.dump(idx,open('sons_9.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/marco9.wav -c:a libvorbis -q:a 6 out/marco9.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<17))**2; f=np.fft.rfftfreq(1<<17,1/SR); print(n,round(b-a,2),int((X*f).sum()/X.sum()),'pico',round(np.abs(w).max(),2),'rms',round(float(np.sqrt((w**2).mean())),3),'<180Hz',round(float(X[f<180].sum()/X.sum()),2))

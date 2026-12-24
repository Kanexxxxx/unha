# Oitava fita: o ovo antes de abrir. Batida de dentro da casca, quique, rolada, pião, soluço, respiração, lamparina,
# rachadura e o estouro; e a roda da sorte (dente da catraca, freada, prêmio e "quase").
from sons4 import *
import sons
sons.C.clear(); C=sons.C
P5=lambda *a:seq(*a)
cas=lambda f,d=.1,k=1:P5((0,modal(f,d,((1,1,.022),(1.83,.55,.014),(3.1,.3,.008),(4.7,.15,.005)))),(0,burst(.03,700,4200,.005,k),.45))   # casca de ovo: seca, curta, oca
C['ov_toc1']=lambda:P5((0,cas(640,.1,2)),(.004,tom(260,190,.07,.02),.5))
C['ov_toc2']=lambda:P5((0,cas(720,.1,3)),(.11,cas(690,.1,4),.75),(.004,tom(270,190,.07,.02),.4))
C['ov_toc3']=lambda:P5((0,cas(560,.1,5)),(.13,cas(760,.1,6),.8),(.2,cas(800,.1,7),.7))
C['ov_quica']=lambda:P5((0,cas(430,.14,8)),(0,tom(210,120,.12,.035),.9),(.01,burst(.05,300,2200,.012,9),.5))
C['ov_rola']=lambda:P5((0,norm(bp(nz(N_(1.1),4),240,1300))*(.4+.6*np.abs(np.sin(ph(cur([(0,5.2),(1,2.2)],N_(1.1))))))*env(N_(1.1),.05,.3),.7),*[(t,cas(400+40*(k%2),.08,k+3),.45-.05*k) for k,t in enumerate((.1,.3,.52,.77,1.02))])
C['ov_piao']=lambda:P5((0,norm(bp(nz(N_(1.7),6),700,2600))*(.35+.65*np.abs(np.sin(ph(cur([(0,17),(.5,10),(1,2.6)],N_(1.7))))))*env(N_(1.7),.06,.3),.8),(0,np.sin(ph(cur([(0,520),(.6,340),(1,190)],N_(1.7))))*env(N_(1.7),.05,.4),.22),*[(1.25+t,cas(420,.09,k),.6) for k,t in enumerate((0,.13,.24,.32))])
C['ov_solu']=lambda:P5((0,voz([(0,380),(.3,820),(1,460)],.13,'IU',1.7,sopro=.2),.85),(.02,cas(610,.09,3),.6),(.1,bolha(420,.06),.4))
C['ov_sopro']=lambda:P5((0,norm(bp(nz(N_(.55),9),320,1900))*env(N_(.55),.3,.2),.6),(.05,np.sin(ph(cur([(0,190),(1,300)],N_(.5)))+.8*np.sin(2*np.pi*31*T(.5))[:N_(.5)])*env(N_(.5),.25,.15),.35),(.42,reco(5,.016,.03,3),.5))
C['ov_lampada']=lambda:P5((0,click(2,.05,.05,3),.9),(.05,modal(1240,.3,((1,1,.07),(2.02,.5,.05),(3.4,.2,.02))),.35),(.06,norm(lp(nz(N_(.5),4),900))*env(N_(.5),.1,.35),.25))
C['ov_apaga']=lambda:P5((0,click(1,.02,.02,6),.8),(.01,np.sin(ph(cur([(0,620),(1,150)],N_(.35))))*env(N_(.35),.005,.25),.45),(.02,tom(180,70,.3,.09),.6))
C['ov_olho']=lambda:P5((0,bolha(760,.05),.7),(.13,bolha(980,.05),.7))
C['ov_racha1']=lambda:P5((0,burst(.05,1400,8000,.006,2)),(.01,cas(980,.08,4),.6),(.03,graos(7,.14,5,1800,8000,.004),.5))
C['ov_racha2']=lambda:P5((0,burst(.06,1100,7600,.008,7)),(.01,cas(840,.09,5),.7),(.05,burst(.04,1600,8000,.005,8),.7),(.08,graos(12,.2,9,1500,8000,.004),.55))
C['ov_prende']=lambda:P5((0,rv(norm(bp(nz(N_(.42),7),500,3600))*np.exp(-np.linspace(0,1,N_(.42))*4)),.5),(.1,np.sin(ph(cur([(0,280),(1,560)],N_(.32))))*np.linspace(0,1,N_(.32))**2*env(N_(.32),.02,.01),.3))
C['ov_abre']=lambda:P5((0,burst(.2,500,8000,.03,11)),(0,tapa(7,1.),.8),(.01,cas(520,.12,4),.9),(.03,graos(26,.45,12,1400,8500,.005,1.6),.7),(.02,np.sin(ph(cur([(0,260),(.5,900),(1,1250)],N_(.22))))*env(N_(.22),.01,.14),.4))
C['ov_cai']=lambda:P5((0,np.sin(ph(cur([(0,1500),(1,430)],N_(.45))))*env(N_(.45),.12,.03),.35),(0,norm(bp(nz(N_(.45),3),600,3000))*env(N_(.45),.2,.04),.3))
C['ov_zabumba']=lambda:P5((0,tom(170,84,.26,.08)),(0,tapa(4,.7),.6),(.01,cas(480,.1,2),.5))
C['ov_triangulo']=lambda:modal(2650,.34,((1,1,.13),(1.48,.7,.1),(2.31,.5,.07),(3.4,.3,.04)))
# a roda da sorte
C['rd_dente']=lambda:P5((0,claq(760,.045,3)),(.002,modal(2050,.05,((1,1,.012),(1.7,.5,.008))),.45))
C['rd_solta']=lambda:P5((0,claq(300,.09,4),.8),(.02,norm(bp(nz(N_(.55),6),350,2600))*(.5+.5*np.sin(ph(cur([(0,9),(1,26)],N_(.55)))))*env(N_(.55),.1,.25),.6))
C['rd_treme']=lambda:P5(*[(t,claq(700-30*k,.05,k+3),.7-.1*k) for k,t in enumerate((0,.16,.36,.6))])
C['rd_premio']=lambda:P5((0,tapa(3,.8),.7),*[(.09*k,nt('sanfona',n,.5,.8),.5) for k,n in enumerate((62,66,69,74))],*[(.36,nt('trompete',n,.7,.8),.35) for n in (66,69,74)],*[(.4+.06*k,modal(2900+350*(k%4),.3,((1,1,.09),(1.5,.5,.06))),.2) for k in range(9)])
C['rd_poxa']=lambda:P5((0,nt('sanfona',69,.22,.8),.6),(.2,nt('sanfona',67,.22,.8),.6),(.4,nt('sanfona',62,.6,.8),.6),(.42,tapa(8,.5),.4))
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    ruim=0
    for n in list(C):
        try: C[n]()
        except Exception as e: ruim=1; print('FALHOU',n,repr(e)[:160])
    if ruim: raise SystemExit
    x,idx=render(); grava('ovo8',x); json.dump(idx,open('sons_8.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/ovo8.wav -c:a libvorbis -q:a 6 out/ovo8.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<17))**2; f=np.fft.rfftfreq(1<<17,1/SR); print(n,round(b-a,2),int((X*f).sum()/X.sum()),'pico',round(np.abs(w).max(),2),'rms',round(float(np.sqrt((w**2).mean())),3),'<180Hz',round(float(X[f<180].sum()/X.sum()),2))

# Sexta fita: o filminho de abertura (cordel animado): papel no varal, geladeira soluçando, porta, ovos, carimbo.
from sons4 import *
import sons
sons.C.clear(); C=sons.C
P5=lambda *a:seq(*a)
C['fi_papel']=lambda:P5((0,vira(.34,3,500,4200),.9),(.3,modal(1700,.12,((1,1,.02),(2.3,.4,.01))),.35),(.36,modal(1450,.12,((1,1,.02),(2.3,.4,.01))),.3))
C['fi_soluco']=lambda:P5((0,norm(bp(nz(N_(.16),6),180,900))*env(N_(.16),.02,.12),.5),(.05,voz([(0,170),(.25,430),(1,210)],.2,'U',1.0,sopro=.3),.8),(.09,bolha(240,.08),.6),(.12,modal(310,.4,((1,1,.09),(1.7,.6,.06),(2.6,.35,.03))),.45))
C['fi_porta']=lambda:P5((0,claq(260,.08,4),.8),(.06,norm(bp(nz(N_(.5),5),500,2300))*(.5+.5*np.sin(ph(cur([(0,34),(.5,58),(1,30)],N_(.5)))))*env(N_(.5),.05,.2),.5),(.5,graos(12,.4,4,1500,7000,.01),.4),(.52,nt('viola',57,.8),.4))
C['fi_ovo']=lambda:P5((0,bolha(300,.07),.9),(.03,np.sin(ph(cur([(0,340),(.6,980),(1,1240)],N_(.2))))*env(N_(.2),.02,.12),.45))
C['fi_racha']=lambda:P5(*[(t,claq(f,.05,k+2),.8) for k,(t,f) in enumerate(((0,900),(.16,760),(.3,1020)))],(.42,burst(.12,500,5000,.02,5),.9),(.44,graos(14,.25,6,900,6000,.008),.6))
C['fi_longe']=lambda:P5((0,np.sin(ph(cur([(0,1900),(1,520)],N_(1.0))))*env(N_(1.0),.2,.3),.35),(0,norm(bp(nz(N_(1.),7),700,3800))*env(N_(1.),.3,.3),.3),(1.0,tapa(4,.5),.7),(1.02,nt('kalimba',84,.7),.5),(1.12,nt('kalimba',88,.9),.45))
C['fi_corre']=lambda:hp(P5(*[(.15*k,burst(.06,420+90*(k%2),2400,.014,k+3),.8) for k in range(20)],*[(.15*k,modal(330+40*(k%2),.07,((1,1,.02),(2.1,.4,.012))),.5) for k in range(20)],*[(.15*k+.04,graos(5,.06,k+2,900,4200,.006),.3) for k in range(20)]),200)
C['fi_mola']=lambda:P5((0,np.sin(ph(cur([(0,150),(.5,520),(1,900)],N_(.3))))*(.6+.4*np.sin(np.linspace(0,1,N_(.3))*150))*env(N_(.3),.02,.06),.6),*[(.03*k,modal(900+90*k,.09,((1,1,.015),(2.4,.5,.01))),.35) for k in range(9)])
C['fi_pof']=lambda:P5((0,tapa(8,1.)),(0,burst(.14,220,3200,.03,4),.9),(.02,tom(190,80,.25,.07),.9),(.12,np.sin(ph(cur([(0,700),(.3,1400),(1,420)],N_(.6))))*env(N_(.6),.02,.3),.35),(.5,nt('kalimba',79,.5),.4),(.6,nt('kalimba',83,.5),.35))
C['fi_carimbo']=lambda:P5((0,vira(.12,2,400,2200),.5),(.14,tapa(3,.9)),(.14,tom(150,72,.24,.06),.9),(.16,burst(.06,300,1800,.02,6),.6),(.3,nt('sanfona',62,.6,.7),.45),(.3,nt('sanfona',66,.6,.7),.4),(.3,nt('sanfona',69,.6,.7),.4),(.3,nt('sanfona',74,.6,.7),.4))
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    x,idx=render(); grava('filme6',x); json.dump(idx,open('sons_6.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/filme6.wav -c:a libvorbis -q:a 6 out/filme6.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<17))**2; f=np.fft.rfftfreq(1<<17,1/SR); print(n,round(b-a,2),int((X*f).sum()/X.sum()),'pico',round(np.abs(w).max(),2),'rms',round(float(np.sqrt((w**2).mean())),3),'<180Hz',round(float(X[f<180].sum()/X.sum()),2))

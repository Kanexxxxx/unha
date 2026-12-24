# Sétima fita: a parede de retratos da Dona Chica (molduras assentando no prego, pano de estandarte virando, retrato novo na moldura dourada).
from sons4 import *
import sons
sons.C.clear(); C=sons.C
P5=lambda *a:seq(*a)
mad=lambda f,d=.09:modal(f,d,((1,1,.03),(2.4,.45,.016),(3.9,.25,.009)))
C['pa_abre']=lambda:hp(P5(*[(.05*k+.02*(k%3),mad(430+70*((k*5)%7)),.75-.03*k) for k in range(10)],*[(.05*k+.03,modal(2100+260*((k*3)%5),.1,((1,1,.02),(1.7,.5,.012))),.22) for k in range(10)],(.62,nt('kalimba',74,.7),.4),(.7,nt('kalimba',81,.8),.35)),200)
C['pa_pano']=lambda:P5((0,vira(.2,3,420,2600),.85),(.13,mad(620,.07),.5),(.15,modal(2900,.09,((1,1,.018),(1.5,.6,.012))),.3))
C['pa_dono']=lambda:P5((0,mad(520),.8),(.12,mad(640),.7),(.26,burst(.05,900,6000,.012,3),.35),*[(.3+.09*k,nt('kalimba',n,.9),.5) for k,n in enumerate((67,71,74,79,83))],(.8,nt('sanfona',67,1.1,.8),.4),(.8,nt('sanfona',71,1.1,.8),.35),(.8,nt('sanfona',74,1.1,.8),.35),*[(.86+.07*k,modal(3100+420*(k%3),.3,((1,1,.08),(1.52,.5,.05))),.16) for k in range(6)])
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    x,idx=render(); grava('parede7',x); json.dump(idx,open('sons_7.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/parede7.wav -c:a libvorbis -q:a 6 out/parede7.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<17))**2; f=np.fft.rfftfreq(1<<17,1/SR); print(n,round(b-a,2),int((X*f).sum()/X.sum()),'pico',round(np.abs(w).max(),2),'rms',round(float(np.sqrt((w**2).mean())),3),'<180Hz',round(float(X[f<180].sum()/X.sum()),2))

# Décima fita: a Gruta do Eco. Palma de luva que reverbera na pedra, a resposta do túnel, cristal que acende, morcego que reclama,
# a revoada, pingo de caverna e o ovo de pedra abrindo. Tudo sintetizado aqui.
from sons4 import *
import sons
sons.C.clear(); C=sons.C
P5=lambda *a:seq(*a)
def gruta(x,s=1.8,k=.5,sem=1):  # reverberação de caverna: rebatidas esparsas que vão ficando abafadas
    r=np.random.default_rng(sem); n=N_(s); y=np.zeros(len(x)+n); y[:len(x)]+=x
    for i in range(46):
        t=.035+s*(i/46)**1.35*.8+r.uniform(0,.012); g=k*np.exp(-t*2.6/s*1.6)*r.uniform(.5,1)*(-1 if i%2 else 1); a=int(t*SR); w=lp(x,max(500,5200*np.exp(-t*1.5))); b=min(len(y),a+len(w)); y[a:b]+=w[:b-a]*g
    return norm(y)*.95
soco=lambda f=150:P5((0,tapa(3,1.),.8),(0,modal(f,.25,((1,1,.06),(1.7,.5,.04),(2.9,.25,.02)))),(0,burst(.03,800,5200,.005,2),.5))
C['gt_soco']=lambda:gruta(soco(),1.5,.42,2)
C['gt_eco']=lambda:gruta(lp(P5((0,soco(190),.9),(.42,soco(190),.6),(.84,soco(190),.38)),2600),1.3,.4,5)
for _k,_n in enumerate((69,74,81)): C['gt_certo%d'%(_k+1)]=lambda n=_n,k=_k:gruta(P5(*[(.07*j,modal(440*2**((n+q-69)/12),1.1,((1,1,.4),(2.76,.4,.22),(5.4,.2,.1))),.8-j*.12) for j,q in enumerate((0,7,12))]),1.4,.3,7+k)
C['gt_guincho']=lambda:gruta(P5(*[(t,np.sin(ph(cur([(0,f*1.25),(.05,f*1.5),(.12,f)],N_(.12))))*env(N_(.12),.01,.05),g) for t,f,g in ((0,2600,.6),(.15,3000,.5),(.34,2450,.55))]),.8,.25,9)
C['gt_revoada']=lambda:P5(*[(.035*i+.05*np.sin(i),norm(bp(nz(N_(.07),i),260,1900))*env(N_(.07),.01,.04),.35+.3*np.sin(np.pi*i/70)) for i in range(70)],*[(.2+.21*i,np.sin(ph(cur([(0,2500+160*(i%4)),(.1,3100),(.16,2300)],N_(.16))))*env(N_(.16),.01,.08),.16) for i in range(10)])
C['gt_pingo']=lambda:gruta(np.sin(ph(cur([(0,900),(.05,1500),(.09,1250)],N_(.1))))*env(N_(.1),.002,.07),1.2,.4,11)
C['gt_abre']=lambda:gruta(P5((0,modal(98,1.2,((1,1,.35),(1.5,.6,.22),(2.3,.4,.12)))),(.05,norm(bp(nz(N_(.9),4),200,1500))*np.exp(-np.linspace(0,1,N_(.9))*3),.6),*[(.5+.09*i,modal(440*2**((n-69)/12),1.3,((1,1,.5),(2.76,.35,.25),(5.4,.15,.1))),.55) for i,n in enumerate((69,74,76,81,86,88,93))]),1.8,.3,13)
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    ruim=0
    for n in list(C):
        try: C[n]()
        except Exception as e: ruim=1; print('FALHOU',n,repr(e)[:160])
    if ruim: raise SystemExit
    x,idx=render(); grava('gruta10',x); json.dump(idx,open('sons_10.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/gruta10.wav -c:a libvorbis -q:a 6 out/gruta10.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<17))**2; f=np.fft.rfftfreq(1<<17,1/SR); print(n,round(b-a,2),int((X*f).sum()/X.sum()),'pico',round(np.abs(w).max(),2),'rms',round(float(np.sqrt((w**2).mean())),3),'<180Hz',round(float(X[f<180].sum()/X.sum()),2))

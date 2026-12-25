# Décima segunda fita: a voz de cada luva (soco leve em duas versões e soco forte), a catapulta, o saco de treino,
# a turma de papelão do chefe e acontecimentos que usavam som emprestado. Tudo sintetizado aqui.
from sons4 import *
import sons
sons.C.clear(); C=sons.C
S_=lambda *a:seq(*a)
# corpo comum bem curto: o peso do soco. Cada luva põe a sua voz por cima
soco=lambda f,k,g=1.:S_((0,tom(230*f,92*f,.13,.035),.9),(0,burst(.05,260,2600,.011,k),.8*g))
pesado=lambda k:S_((0,tom(168,48,.3,.09)),(0,burst(.1,180,3600,.026,k),.9),(.012,tom(420,150,.1,.03),.5))
ar=lambda d,s,a=500,b=4200:norm(bp(nz(N_(d),s),a,b))*env(N_(d),d*.55,d*.4)
# no celular o grave some: a saturação faz nascer harmônico no meio, que é o que se ouve
grita=lambda x,k=4.:norm(np.tanh(k*norm(x))-.55*np.tanh(k*norm(lp(x,170))))
# lã: fofo de almofada e o fio esticando "tuim"
fio=lambda a,b,d:norm(np.sin(ph(cur([(0,a),(.3,b),(1,b*.93)],N_(d))+a*.03*np.sin(2*np.pi*23*T(d))[:N_(d)])))*np.exp(-T(d)[:N_(d)]/(d*.35))
fofo=lambda k:S_((0,norm(lp(nz(N_(.16),k),900))*env(N_(.16),.004,.13)),(0,tom(190,80,.12,.04),.8))
C['lv_la1']=lambda:S_((0,fofo(1)),(.03,fio(520,880,.2),.32))
C['lv_la2']=lambda:S_((0,fofo(4)),(.03,fio(610,740,.2),.32))
C['lvf_la']=lambda:S_((0,pesado(2),.7),(0,fofo(6)),*[(.04+.05*k,fio(420+130*k,760+190*k,.24),.34) for k in range(4)])
# pano de prato: chicotada molhada
estalo=lambda k:S_((0,ar(.035,k),.6),(.025,burst(.05,1500,9500,.006,k+1)),(.026,burst(.12,350,2600,.03,k+2),.7))
C['lv_panodeprato1']=lambda:S_((0,estalo(3)),(.025,soco(1.15,5),.55),(.1,pano(.16,8,3),.3))
C['lv_panodeprato2']=lambda:S_((0,estalo(9)),(.025,soco(1.25,12),.55),(.1,pano(.16,17,3),.3))
C['lvf_panodeprato']=lambda:S_((0,estalo(21)),(.025,pesado(8),.85),(.1,pano(.4,30,7),.4),(.2,estalo(33),.35))
# remendada: a costura estoura e a mola do enchimento escapa
costura=lambda n,k:click(n,.011,.007,k)
C['lv_remendada1']=lambda:S_((0,soco(.95,7)),(.02,costura(9,2),.5),(.07,mola(210,.3),.3))
C['lv_remendada2']=lambda:S_((0,soco(.9,17)),(.02,costura(8,12),.5),(.07,mola(260,.3),.3))
C['lvf_remendada']=lambda:S_((0,grita(S_((0,pesado(9)),(.03,costura(22,3),.6),(.1,mola(150,.6),.42),(.22,mola(240,.45),.26),(.3,pano(.25,6,4),.2))),1),(.1,mola(420,.5),.3))
# panela: PLÉM com a tampa bamboleando
plem=lambda f,d:modal(f,d,((1,1,.2),(1.47,.75,.16),(2.09,.6,.12),(2.83,.45,.09),(4.1,.3,.05),(5.3,.2,.03)))
bamba=lambda f,n:S_(*[(sum(.085*.86**j for j in range(i)),modal(f*(1+.04*(i%2)),.1,((1,1,.02),(2.3,.6,.014),(3.9,.4,.008))),.8*.9**i) for i in range(n)])
C['lv_panela1']=lambda:S_((0,plem(430,.6)),(0,soco(1.1,3),.5),(.16,bamba(1250,5),.2))
C['lv_panela2']=lambda:S_((0,plem(382,.6)),(0,soco(1.05,13),.5),(.16,bamba(1140,5),.2))
C['lvf_panela']=lambda:S_((0,plem(262,1.1)),(0,pesado(4),.8),(.05,plem(655,.6),.35),(.22,bamba(900,11),.4))
# ouro de feira: lata fina, moedinha e um "blim" que promete mais do que entrega
blim=lambda ns,dt:S_(*[(k*dt,modal(N(n),.4,((1,1,.12),(2.76,.45,.06),(5.4,.2,.03))),.7) for k,n in enumerate(ns)])
latinha=lambda k:S_((0,modal(980,.12,((1,1,.018),(1.73,.8,.014),(2.9,.6,.01))),.9),(.01,graos(6,.12,k,2600,9000,.003),.4))
C['lv_feira1']=lambda:S_((0,soco(1.1,6),.7),(0,latinha(2),.6),(.05,blim((88,93),.05),.4))
C['lv_feira2']=lambda:S_((0,soco(1.1,16),.7),(0,latinha(7),.6),(.05,blim((86,91),.05),.4))
C['lvf_feira']=lambda:S_((0,pesado(6),.8),(0,latinha(3),.7),(.05,blim((81,85,88,93,97,100),.05),.45),(.3,graos(16,.5,8,3000,9500,.004),.4),(.72,latinha(11),.25))
# trovão: faísca seca e o ronco rolando longe
rola=lambda d,k:norm(lp(nz(N_(d),k),420))*(.55+.45*np.abs(np.sin(ph(cur([(0,9),(1,3)],N_(d))))))*env(N_(d),.02,d*.75)
C['lv_trovao1']=lambda:S_((0,raio(.13,3),.6),(.01,soco(.85,8)),(.05,rola(.5,2),.55))
C['lv_trovao2']=lambda:S_((0,raio(.15,9),.6),(.01,soco(.8,18)),(.05,rola(.5,12),.55))
C['lvf_trovao']=lambda:S_((0,raio(.22,5),.8),(.05,burst(.28,300,8000,.05,14)),(.06,pesado(12)),(.12,rola(1.4,6),.9),(.3,raio(.12,15),.25))
# saco de treino: couro e corrente
elos=lambda n,k:S_(*[(.06*i,modal(1900+260*((i*5+k)%3),.09,((1,1,.018),(1.41,.7,.014),(2.9,.4,.008))),.8-.08*i) for i in range(n)])
C['saco_bate1']=lambda:S_((0,grita(S_((0,tom(150,72,.2,.06)),(0,burst(.06,240,1500,.018,3),.9),(.05,elos(5,1),.22))),1),(0,modal(470,.1,((1,1,.022),(1.9,.5,.013))),.5))
C['saco_bate2']=lambda:S_((0,grita(S_((0,tom(162,76,.2,.06)),(0,burst(.06,240,1700,.018,11),.9),(.05,elos(5,2),.22))),1),(0,modal(470,.1,((1,1,.022),(1.9,.5,.013))),.5))
# catapulta: a tira de borracha range esticando; solta com um "tóim" gordo
C['cata_arma']=lambda:S_((0,norm(arranha(.5,4,3))*env(N_(.5),.05,.1)[:N_(.5)],.4),(0,np.sin(ph(cur([(0,90),(1,190)],N_(.55))))*env(N_(.55),.1,.1),.4))
C['cata_solta']=lambda:S_((0,grita(S_((0,burst(.04,400,5000,.008,2)),(.005,mola(96,.8)),(.01,tom(260,70,.25,.07),.9),(.05,ar(.4,6,500,5200),.45))),1),(.005,mola(330,.7),.5))
# ovo atirado pelo rabo de espanador: "flup" de pena com quique de borracha
C['espana1']=lambda:S_((0,ar(.1,2,900,5200),.6),(.07,glis(180,620,.12,.05)),(.08,pano(.2,4,5),.45))
C['espana2']=lambda:S_((0,ar(.1,8,900,5200),.6),(.07,glis(200,540,.12,.05)),(.08,pano(.2,14,5),.45))
# papelão do chefe
papelao=lambda f,k:S_((0,modal(f,.2,((1,1,.035),(1.6,.7,.024),(2.4,.45,.016)))),(0,burst(.08,300,2400,.02,k),.7))
C['px_peca1']=lambda:S_((0,grita(S_((0,papelao(236,2)),(.06,papelao(300,3),.4))),1),(0,modal(620,.1,((1,1,.02),(1.7,.6,.012))),.4)); C['px_peca2']=lambda:S_((0,grita(S_((0,papelao(262,6)),(.07,papelao(222,7),.4))),1),(0,modal(620,.1,((1,1,.02),(1.7,.6,.012))),.4)); C['px_peca3']=lambda:S_((0,grita(S_((0,papelao(208,9)),(.06,papelao(270,10),.4))),1),(0,modal(620,.1,((1,1,.02),(1.7,.6,.012))),.4))
C['px_passo1']=lambda:S_((0,grita(S_((0,tom(120,46,.26,.08)),(0,papelao(98,4),.8))),1),(0,modal(410,.16,((1,1,.03),(1.6,.7,.02),(2.7,.4,.012))),.7)); C['px_passo2']=lambda:S_((0,grita(S_((0,tom(112,42,.26,.08)),(0,papelao(88,14),.8))),1),(0,modal(410,.16,((1,1,.03),(1.6,.7,.02),(2.7,.4,.012))),.7))
C['px_ri']=lambda:S_(*[(.19*k,lp(voz([(0,150-9*k),(.4,176-10*k),(1,120-8*k)],.17,'OA',.58,seed=k+1,am=18,sopro=.35),2300),1-.06*k) for k in range(6)])
C['px_desmonta']=lambda:S_(*[(.11*k+.02*(k%3),papelao(210-14*k,k+20),1-.05*k) for k in range(9)],(.1,norm(bp(nz(N_(.8),5),500,3800)*(np.repeat(np.random.default_rng(4).uniform(0,1,N_(.8)//220+1),220)[:N_(.8)]>.45))*env(N_(.8),.05,.4),.5))
C['px_vassoura']=lambda:S_((0,ar(.2,3,700,6000),.8),(.18,claq(300,.12,4)),(.19,norm(bp(nz(N_(.24),9),2200,8500))*env(N_(.24),.01,.2),.45))
# acontecimentos
C['ninho_sobe']=lambda:S_(*[(t,claq(f,.08,k),.8) for k,(t,f) in enumerate(((0,620),(.17,700),(.34,560),(.5,780)))],*[(.66+.1*k,nt('pifano',n,.24,.8),.5) for k,n in enumerate((74,78,81,86))],(1.06,nt('viola',50,1.),.5),(1.08,nt('viola',62,1.),.45),(1.1,nt('viola',66,1.),.4),(1.06,graos(14,.5,3,2500,9000,.004),.25))
C['intercepta']=lambda:S_((0,ar(.16,4,600,6500)),(.13,tapa(4,1.1)),(.2,apita(1900,2500,.12),.4),(.36,apita(2100,2900,.26),.45))
C['escapou']=lambda:S_(*[(.1*k,prrr(.09,260+34*k,30),.5) for k in range(4)],*[(.42+.13*k,cui(260+60*k,520+90*k,.12),.7) for k in range(4)],(.98,tapa(8,1.2),.7))
C['sacola_rasga']=lambda:S_((0,norm(hp(nz(N_(.42),6),700)*(np.repeat(np.random.default_rng(8).uniform(0,1,N_(.42)//140+1),140)[:N_(.42)]>.35))*np.linspace(.4,1,N_(.42))*env(N_(.42),.01,.05)),*[(.44+.11*k,modal(1100-90*k,.12,((1,1,.022),(1.83,.55,.014),(3.1,.3,.008))),.6-.08*k) for k in range(4)])
C['chuva_ovos']=lambda:S_(*[(.09*k,glis(1500-70*k,500-20*k,.16,.09),.35) for k in range(9)],*[(.16+.11*k,modal(1180+110*((k*3)%5),.1,((1,1,.02),(1.83,.55,.012),(3.1,.3,.007))),.6) for k in range(9)],*[(1.16+.09*k,nt('kalimba',n,.5),.5) for k,n in enumerate((72,76,79,84))])
C['reforma_fim']=lambda:S_(*[(.11*k,claq(520+60*k,.07,k),.7) for k in range(3)],(.36,plem(523,.8),.35),*[(.36+.13*k,nt('trompete',n,.3 if k<3 else .8,.9),.5) for k,n in enumerate((67,72,76,79))],(.75,graos(26,.8,5,2500,9500,.004),.3))
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    ruim=0
    for n in list(C):
        try: C[n]()
        except Exception as e: ruim=1; print('FALHOU',n,repr(e)[:160])
    if ruim: raise SystemExit
    x,idx=render(); grava('luvas12',x); json.dump(idx,open('sons_12.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/luvas12.wav -c:a libvorbis -q:a 6 out/luvas12.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<17))**2; f=np.fft.rfftfreq(1<<17,1/SR); m=(f>250); e=np.abs(w); at=np.argmax(e>.4*e.max())/SR; print(f'{n:18}',round(b-a,2),'centro',int((X*f).sum()/X.sum()),'pico',round(e.max(),2),'rms',round(float(np.sqrt((w**2).mean())),3),'>250Hz',round(float(X[m].sum()/X.sum()),2),'ataque',round(at,3))

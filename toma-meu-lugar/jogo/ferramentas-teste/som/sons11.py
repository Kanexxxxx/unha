# Décima primeira fita: a voz dos doze novos (chamado, alegria, susto). Cada um tem uma "garganta" só dele. Tudo sintetizado aqui.
from sons4 import *
import sons
from sons2 import *
from sons import *
sons.C.clear(); C=sons.C; bicho=sons.bicho
S_=lambda *a:seq(*a)
lata=lambda f,d=.35:modal(f,d,((1,1,.09),(1.83,.7,.07),(2.71,.5,.05),(4.3,.35,.03)))
pio=lambda a,b,d,s=1:voz([(0,a),(.35,b),(1,a*.9)],d,'IU',1.8,'sin',seed=s,a=.006,r=.04,sopro=.05)
isop=lambda d,s:norm(bp(nz(N_(d),s),1900,6200)*np.repeat(np.random.default_rng(s).uniform(0,1,N_(d)//150+1),150)[:N_(d)])*env(N_(d),.02,.06)
ronco=lambda f,d,s:voz([(0,f),(.5,f*1.3),(1,f*.9)],d,'OE',.8,seed=s,am=38,jit=.08,sopro=.45)
esc=lambda f,n,dt,g=.6:[(i*dt,modal(f*2**(q/12),.22,((1,1,.07),(2.76,.3,.04))),g) for i,q in enumerate(n)]
# pinto no lixo: pia de dentro da lata, tudo com um "tlém"
bicho('pintolixo',lambda:S_((0,lata(410),.35),(.08,pio(1750,2500,.13,1)),(.24,pio(1850,2700,.15,2))),lambda:S_(*[(.09*k,pio(1700+170*k,2500+190*k,.08,k),.9) for k in range(5)],(.46,lata(520),.5),(.55,lata(640),.35)),lambda:S_((0,lata(240,.5),.9),(.05,pio(3000,1500,.22,8)),(.3,lata(310,.4),.4)))
# barata: patinha correndo no azulejo, motorzinho de brinquedo
bicho('barata',lambda:S_((0,click(14,.034,.018,3),.8),(.36,zum(.2,190,5),.45)),lambda:S_((0,zum(.42,240,6),.5),(.1,click(18,.03,.012,7),.7),(.44,voz([(0,900),(1,1500)],.12,'IE',2.,'sin'),.6)),lambda:S_((0,burst(.05,700,5200,.012,4),.9),(.06,click(30,.009,.02,9),.9)))
# urso de isopor: isopor esfregando + gelo batendo + urro abafado de caixa
bicho('ursoisopor',lambda:S_((0,isop(.14,1),.35),(.12,lp(urro(118,.55,2),1500))),lambda:S_(*[(.11*k,modal(1500+230*k,.16,((1,1,.03),(2.3,.5,.02),(3.9,.3,.012))),.55) for k in range(4)],(.1,lp(voz([(0,150),(.5,260),(1,210)],.42,'UOA',.7,sopro=.2),1900))),lambda:S_((0,isop(.35,5),.5),(.05,lp(voz([(0,280),(.2,360),(1,140)],.4,'OU',.7,am=11,sopro=.25),2000))))
# porco-espiga: ronco e pipoca estourando
bicho('porcoespiga',lambda:S_((0,ronco(140,.17,1)),(.22,ronco(165,.15,2)),(.4,tom(620,260,.05,.012),.6)),lambda:S_((0,pipoca_(5),.6),(.05,ronco(180,.14,3)),(.24,ronco(215,.14,4)),(.42,ronco(250,.18,5))),lambda:S_((0,voz([(0,700),(.3,1500),(1,820)],.36,'IE',1.1,seed=6,jit=.05,sopro=.2)),(.3,pipoca_(9),.5)))
# tartaruga: voz funda e sem pressa, porta de palafita rangendo, água embaixo
range_=lambda a,b,d,s:norm(bp(saw(cur([(0,a),(.6,b),(1,a*1.1)],N_(d)),N_(d),5000)*(.5+.5*np.sign(np.sin(2*np.pi*np.cumsum(cur([(0,24),(1,46)],N_(d)))/SR))),500,2600))*env(N_(d),.03,.08)
bicho('tartaruga',lambda:S_((0,bolhas(4,.3,2),.3),(.1,voz([(0,96),(.4,130),(1,88)],.75,'UOM',.7,seed=1,sopro=.25,a=.12,r=.25))),lambda:S_((0,range_(60,84,.3,3),.3),(.25,voz([(0,120),(.5,180),(1,150)],.4,'OA',.75,sopro=.2,a=.06)),(.66,tapa(3,.7),.4)),lambda:S_((0,tapa(5,.6),.8),(.05,range_(110,70,.22,6),.4),(.24,bolhas(7,.35,7),.55)))
# quati: assobio curto de nariz, picareta na pedra
nar=lambda a,b,d,s:voz([(0,a),(.5,b),(1,a)],d,'IE',1.7,seed=s,am=0,sopro=.3,jit=.03)
bicho('quati',lambda:S_((0,nar(620,1100,.1,1)),(.14,nar(700,1300,.1,2)),(.3,modal(2300,.3,((1,1,.07),(1.49,.6,.05),(2.6,.4,.03))),.45)),lambda:S_(*[(.08*k,nar(760+90*k,1300+130*k,.07,k+3),.9) for k in range(4)],(.36,modal(2600,.5,((1,1,.13),(1.5,.6,.1),(2.4,.4,.06))),.5),(.46,modal(3300,.5,((1,1,.13),(1.5,.6,.1))),.35)),lambda:S_((0,nar(1500,700,.24,9)),(.12,graos(16,.24,4,700,3200,.006),.6)))
# polvo feirante: pregão borbulhado, oito ventosas soltando
vent=lambda f,s:S_((0,glis(f*.5,f*2.2,.05,.03,1.5)),(.03,burst(.02,900,4000,.005,s),.4))
bicho('polvo',lambda:S_((0,bolhas(6,.3,1),.3),(.05,voz([(0,250),(.2,420),(.7,390),(1,260)],.6,'OAO',1.05,seed=2,am=14,jit=.02))),lambda:S_(*[(.055*k,vent(420*2**(k*2/12),k),.8) for k in range(8)],(.46,voz([(0,380),(.5,560),(1,480)],.24,'IA',1.1,seed=3,am=12))),lambda:S_((0,norm(bp(nz(N_(.45),5),220,2100))*env(N_(.45),.005,.4),.8),(.02,voz([(0,700),(1,230)],.3,'UO',1.05,am=18),.7),(.2,bolhas(8,.4,8),.5)))
# jegue: i-ó que vira nota de sanfona
bicho('jegue',lambda:S_((0,voz([(0,430),(1,560)],.2,'II',.9,seed=1,am=24,sopro=.35,jit=.04)),(.2,voz([(0,230),(.3,260),(1,170)],.36,'OA',.8,seed=2,am=30,sopro=.4,jit=.05))),lambda:S_((0,fole([(0,392),(.5,392),(.52,494),(1,494)],.34),.45),(.34,fole([(0,587),(1,587)],.26),.45),(.1,voz([(0,480),(1,640)],.16,'IE',.95,am=20,sopro=.3),.7),(.3,voz([(0,300),(1,360)],.3,'AO',.9,am=20,sopro=.3),.7)),lambda:S_((0,voz([(0,640),(1,900)],.16,'II',.9,seed=4,am=30,sopro=.45)),(.15,voz([(0,300),(1,150)],.4,'OA',.75,seed=5,am=34,sopro=.5)),(.05,puf(.3,6,300,1600),.3)))
# morsa: arroto de foca grande com saquinho gelado estralando
bicho('morsa',lambda:S_((0,voz([(0,88),(.25,124),(1,76)],.6,'OAO',.62,seed=1,am=21,sopro=.4,jit=.05)),(.1,graos(8,.3,2,2500,9000,.003),.3)),lambda:S_(*[(.17*k,voz([(0,130+18*k),(.3,190+22*k),(1,140)],.14,'AO',.7,seed=k+3,am=26,sopro=.4)) for k in range(3)],*[(.55+.05*k,modal(2100+400*k,.12,((1,1,.025),(2.2,.5,.015))),.35) for k in range(4)]),lambda:S_((0,siss(.18,4),.35),(.08,voz([(0,240),(.3,200),(1,84)],.5,'AU',.62,seed=8,am=17,sopro=.45))))
# tanajura: asa pesada zunindo e farofa pulando
bicho('tanajura',lambda:S_((0,zum(.5,122,1),.7),(.4,graos(12,.16,2,1500,6000,.004),.6)),lambda:S_((0,zum(.2,140,3),.6),(.18,zum(.2,176,4),.6),(.36,zum(.26,212,5),.6),(.1,reco(7,.05,.07,6),.45)),lambda:S_((0,zum(.34,300,7),.7),(.05,fogo(.4,8),.35),(.02,dente(4),.6)))
# cabriola: berro de cabra que tenta imitar mãe; por baixo a corrente
cor=lambda n,s:S_(*[(.05*k,modal(1700+300*((k*7+s)%4),.1,((1,1,.02),(1.41,.7,.018),(2.9,.5,.01))),.8) for k in range(n)])
bicho('cabriola',lambda:S_((0,voz([(0,210),(.3,250),(1,190)],.7,'EE',.85,seed=1,am=9,sopro=.35,jit=.05,a=.05,r=.2)),(.5,cor(4,1),.3)),lambda:S_((0,tapa(1,.55),.6),(.16,tapa(2,.55),.6),(.32,tapa(3,.55),.6),(.5,voz([(0,300),(.4,360),(1,300)],.45,'IE',1.05,seed=3,am=7,sopro=.25,r=.15),.8)),lambda:S_((0,cor(7,2),.5),(.03,voz([(0,420),(.2,480),(1,160)],.55,'EA',.75,seed=5,am=13,sopro=.5,jit=.08))))
# teju jaguá: sete gargantas quase juntas, no fundo da caverna, e uma gota de mel
def sete(b,d,v,sm): 
    r=np.random.default_rng(sm); return S_(*[(.022*k+r.uniform(0,.02),voz([(0,f*.8),(.3,f*1.25),(1,f*.75)],d*r.uniform(.8,1.05),v,.62+.06*k,seed=sm+k,am=20+5*k,sopro=.4,jit=.06),.5 if k else .9) for k,f in enumerate((b,b*1.5,b*1.26,b*2,b*1.78,b*2.52,b*3))])
bicho('teju',lambda:S_((0,sete(74,.7,'OAU',1)),(.62,bolha(420,.08),.4)),lambda:S_(*esc(660,(0,4,7,12),.09,.4),(.05,sete(110,.42,'UA',11),.8),(.5,sete(138,.36,'AO',21),.7)),lambda:S_((0,tom(62,36,.4,.16),.7),(.03,sete(128,.6,'AE',31)),(.3,graos(18,.4,5,300,1900,.008),.4)))
if __name__=='__main__':
    from musicas import grava
    import subprocess,json
    ruim=0
    for n in list(C):
        try: C[n]()
        except Exception as e: ruim=1; print('FALHOU',n,repr(e)[:160])
    if ruim: raise SystemExit
    x,idx=render(); grava('bichos11',x); json.dump(idx,open('sons_11.json','w'),indent=0); print(len(idx),'sons',round(len(x)/SR,1),'s'); subprocess.run('ffmpeg -y -loglevel error -i out/bichos11.wav -c:a libvorbis -q:a 6 out/bichos11.ogg',shell=True,check=True)
    for n,(a,b) in idx.items():
        w=x[int(a*SR):int(b*SR)]; X=np.abs(np.fft.rfft(w,1<<17))**2; f=np.fft.rfftfreq(1<<17,1/SR); print(n,round(b-a,2),int((X*f).sum()/X.sum()),'pico',round(np.abs(w).max(),2),'rms',round(float(np.sqrt((w**2).mean())),3))

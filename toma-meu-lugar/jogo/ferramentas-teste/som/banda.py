# A Banda do Quintal: instrumentos feitos das coisas da casa. Sem saturação, sem compressor, com espaço.
from inst import *
import re
ESC=dict(maior=(0,2,4,5,7,9,11),mixo=(0,2,4,5,7,9,10),nord=(0,2,4,6,7,9,10),menor=(0,2,3,5,7,8,10),harm=(0,2,3,5,7,8,11),dor=(0,2,3,5,7,9,10),fridom=(0,1,4,5,7,8,10))
hz=lambda m:440*2**((m-69)/12)
B={}
def b(f): B[f.__name__]=f; return f
def cl(n,s,a,g): x=lp(nz(n,s),a,1); return x*np.linspace(1,0,n)**3*g      # estalinho de contato macio
def juntar(x,c): x[:len(c)]+=c; return x
# ---- batidos e beliscados: f(hz, duração, força 0..1, k = variação da mão)
@b
def copo(f,d,v,k):  # copo com água: o som "mergulha" um tiquinho
    t=T(1.7); g=f*(1+.006*np.exp(-t/.05)-.003*np.clip(t,0,.5)); y=0
    for r,a,dc in ((1,1,.62),(2.71+.02*k,.16+.2*v,.2),(5.15,.05+.1*v,.07)): y=y+a*np.sin(ph(g*r)+k)*np.exp(-t/dc)
    return fade(juntar(y,cl(260,k,6000,.12*v)),.4)
@b
def xicara(f,d,v,k):
    t=T(.5); y=modal(f,.5,((1,1,.11),(2.42+.03*k,.35*v+.1,.05),(4.3,.14*v,.02))); return fade(juntar(y,cl(200,k+9,7000,.2*v)),.1)
@b
def tabua(f,d,v,k):  # marimba de tábua do galpão
    y=modal(f,.8,((1,1,.2+30/f),(3.9+.05*k,.10+.22*v,.05),(9.6,.05*v,.015))); return fade(juntar(y,cl(350,k+20,2600,.2)),.15)
@b
def elastico(f,d,v,k):  # elástico esticado numa caixa: baixo gordinho com "bóim"
    n=int((min(d,.55)+.12)*SR); t=np.arange(n)/SR; g=f*(1+(.05+.04*v)*np.exp(-t/.03)); y=0
    for h,a,dc in ((1,1,.34),(2,.55,.22),(3,.34,.13),(4,.2*v+.05,.08),(5,.12*v,.05),(6,.08*v,.04)): y=y+a*np.sin(ph(g*h)*(1+.0004*h)+.3*h)*np.exp(-t/dc)
    return y*env(n,.003,.09)
@b
def nylon(f,d,v,k):
    d=max(d,.25)+.5; x=ks(f*(1+.0006*(k-1.5)),d,.16+.22*v,.9958,30+k,.16+.03*k); x=lp(x,1400+3600*v,1); x=x+.35*bp(x,95,230,1); return fade(juntar(x/np.abs(x).max(),cl(300,k+40,1800,.06)),.22)
@b
def viola(f,d,v,k):
    d=max(d,.35)+.8; x=ks(f*(1+.0005*(k-1.5)),d,.42+.3*v,.9968,50+k,.12+.02*k)+.42*ks(f*2.003,d,.5+.25*v,.995,60+k,.14); return fade(lp(hp(x,120,1),6500,1),.3)
@b
def caixinha(f,d,v,k): return fade(modal(f,2,((1,1,.7),(1.002,.4,.8),(3.0,.1+.1*v,.2),(6.2,.1*v,.08))),.4)
@b
def tampa(f,d,v,k):  # tampa de panela afinada
    y=modal(f,1.3,((1,1,.42),(1.006,.6,.4),(2.74,.4*v+.12,.22),(5.2,.2*v,.1),(7.9,.08*v,.05))); return fade(juntar(y,cl(250,k+70,4500,.1)),.3)
@b
def pingo(f,d,v,k):  # goteira afinada: sobe e some
    t=T(.34); g=f*(1+.28*(1-np.exp(-np.maximum(t-.012,0)/.03))/1)/1.28; return np.sin(ph(g))*np.exp(-t/.075)*np.clip(t/.002,0,1)+.12*np.sin(ph(g*2.02))*np.exp(-t/.03)
@b
def garrafa(f,d,v,k):  # soprar no gargalo: começa no ar, depois a nota acende
    n=int((max(d,.12)+.1)*SR); t=np.arange(n)/SR; g=f*(1-.018*np.exp(-t/.035)+.0012*np.sin(2*np.pi*4.3*t+k)); a=env(n,.045,.1); ar=bp(nz(n,80+k+f),f*.75,f*1.4,1); so=bp(nz(n,90+k+f),1200,4200,1)
    return (np.sin(ph(g))+.10*np.sin(ph(g*2))+.05*np.sin(ph(g*3)))*a+(.30*ar+.05*so)*a*(.45+.9*np.exp(-t/.05))
@b
def pente2(f,d,v,k): return linha_pente(np.full(int((d+.05)*SR),f),env(int((d+.05)*SR),.02,.05))
# ---- cantados: recebem a curva inteira da frase (a nota escorrega de uma para outra, como gente)
def linha_assobio(f,a): n=len(f); p=ph(f); ar=bp(nz(n,7),900,3800,1); return np.sin(p)*a+.035*np.sin(2*p)*a**2+.045*ar*a**.7
def linha_serrote(f,a): p=ph(f); return (np.sin(p)+.12*np.sin(2*p)+.05*np.sin(3*p))*a+.012*bp(nz(len(f),8),1500,5000,1)*a
def linha_pente(f,a):  # pente com papel: zumbido engraçado, sem ardido
    x=saw(f,len(f),4200)*(1+.12*bp(nz(len(f),9),20,90,1)); y=.5*x+.9*formant(x,((620,1,260),(1350,.55,380))); return lp(y,2900)*a
def linha_cano(f,a):  # flauta de cano de PVC
    n=len(f); p=ph(f); ar=bp(nz(n,10),700,5200,1); return (np.sin(p)+.22*np.sin(2*p)+.07*np.sin(3*p))*a+.10*ar*a**.8
def linha_boca(f,a):  # boca-chiusa: gente cantarolando "hum"
    x=saw(f,len(f),2600)+.7*saw(f*1.004,len(f),2600); return lp(formant(x,((280,1.3,160),(900,.35,260)))+.12*x,1900)*a
L=dict(assobio=linha_assobio,serrote=linha_serrote,pente=linha_pente,cano=linha_cano,boca=linha_boca)
MODO=dict(assobio=(.030,5.3,.010,.02),serrote=(.075,5.6,.016,.05),pente=(.022,5.5,.008,.012),cano=(.016,5.0,.006,.018),boca=(.045,4.8,.008,.05))  # portamento, vibrato hz, fundo, ataque
# ---- batucada de casa
Q={}
def q(f): Q[f.__name__]=f; return f
@q
def fosforo(k): t=T(.075); return soma(bp(nz(len(t),k),1900,6200,1)*np.exp(-t/.013)*np.clip(t/.002,0,1),.4*tom(520+12*k,430,.05,.012))
@q
def fosforoab(k): return soma(.9*tom(330+8*k,250,.09,.022),.35*burst(.05,1200,4200,.012,k+5))
@q
def balde(k): return soma(tom(150+3*k,72,.3,.085,.025),.3*modal(395+6*k,.2,((1,1,.05),(1.6,.5,.03))),.12*burst(.02,900,3000,.006,k))
@q
def baldeb(k): return soma(modal(410+9*k,.22,((1,1,.06),(1.59,.7,.05),(2.3,.4,.03))),.3*burst(.03,1400,5000,.007,k))
@q
def garrafao(k): return soma(tom(98,58,.42,.15,.04),.25*tom(196,120,.2,.05,.03))
@q
def colher(k): return modal(2350+60*k,.09,((1,1,.016),(1.37,.7,.013),(2.1,.4,.008)))
def tampinha(k):  # três tampinhas de garrafa num prego: o "triângulo" desta banda
    r=np.random.default_rng(k); y=np.zeros(int(.2*SR))
    for j in range(5): x=modal(r.uniform(3300,5200),.11,((1,1,.028),(1.43,.7,.02),(1.9,.4,.014))); o=int(r.uniform(0,.03)*SR); y[o:o+len(x)]+=x*r.uniform(.4,1)
    return lp(y,8500,1)
Q['tampinha']=tampinha
@q
def vassoura(k): t=T(.16); return bp(nz(len(t),k+3),1500,5200,1)*np.sin(np.pi*np.clip(t/.16,0,1))**1.7
@q
def pratofaca(k): t=T(.12); return bp(nz(len(t),k+13),3000,7000,1)*(.35+.65*(np.sin(2*np.pi*62*t)>.2))*np.sin(np.pi*t/.12)*.5+.35*modal(1890,.12,((1,1,.05),(1.52,.6,.04)))
@q
def pratotoque(k): return modal(1890+10*k,.4,((1,1,.12),(1.52,.6,.1),(2.4,.35,.05)))
@q
def pe(k): return soma(tom(112,64,.13,.04,.012),.3*burst(.05,180,800,.014,k))
@q
def palmas(k): return soma(*[np.r_[np.zeros(int(z*SR)),burst(.07,700,3000,.014,k+j)] for j,z in enumerate((0,.011,.019))])
@q
def rede(k):  # rede rangendo no gancho
    t=T(.42); f=cur_([(0,410),(.5,560 if k%2 else 500),(1,430)],len(t)); return bp(np.sign(np.sin(ph(f/9)))*(.6+.4*np.sin(ph(f))),500,2300,1)*np.sin(np.pi*t/.42)**2
@q
def gelinho(k): r=np.random.default_rng(k); return soma(*[np.r_[np.zeros(int(z*SR)),modal(r.uniform(2300,3700),.12,((1,1,.03),(1.52,.6,.02)))*r.uniform(.4,1)] for z in (0,r.uniform(.03,.06),r.uniform(.08,.13))])
@q
def glup(k): return np.concatenate([tom(230,520,.09,.05,.05),np.zeros(1200),.6*tom(300,640,.07,.04,.04)])
@q
def grilo(k): t=T(.2); return np.sin(2*np.pi*(3650+40*k)*t)*np.clip(np.sin(2*np.pi*23*t),0,1)*np.sin(np.pi*t/.2)
@q
def goteira(k): return pingo_(620+70*k)
@q
def pipoca(k): f=(620,740,830,990)[k%4]; return soma(tom(f*.6,f*1.5,.05,.014,.01),.3*burst(.02,1500,5000,.004,k))
def pingo_(f): return B['pingo'](f,.2,.7,0)
def cur_(pts,n): a=np.array(pts,float); return np.interp(np.linspace(0,1,n),a[:,0],a[:,1])
# ---- sala: um quintal pequeno, reflexos difusos e escuros
@lru_cache(20)
def quintal_ir(d,esc,seed=3):
    n=int(d*SR*1.2); t=np.arange(n)/SR; o=[]
    for c in (0,1):
        r=np.random.default_rng(seed+c); x=np.zeros(n); k=np.arange(0,n-30,24); x[k+r.integers(0,24,len(k))]=r.choice([-1,1],len(k)); x=lp(x*np.exp(-6.9*t/d),esc,1)*np.clip(t/.018,0,1); o.append(hp(x,220,1))
    y=np.stack(o,1); return y/np.sqrt((y**2).sum(0).mean())
@lru_cache(9000)
def nota(i,m,d,v,k): return norm(B[i](hz(m),d,v,k)).astype(np.float32)
@lru_cache(400)
def bate(i,k): return norm(Q[i](k)).astype(np.float32)
CEDO=dict(tampinha=-.004,fosforo=.003,elastico=.004,nylon=.006,assobio=.012,pente=.008)   # cada músico tem o seu jeito de atrasar
class Banda:
    def __init__(s,bpm,bars,root,esc,steps=16,sw=0.,sala=(.9,3800),wet=.2,seed=1,acentos=None):
        s.st=60/bpm/4; s.steps=steps; s.bars=bars; s.root=root; s.e=ESC[esc]; s.sw=sw; s.n=int(bars*steps*s.st*SR); s.dry=np.zeros((s.n+7*SR,2)); s.snd=np.zeros((s.n+7*SR,2)); s.wet=wet; s.sala=sala; s.r=np.random.default_rng(seed); s.rr={}; s.din=np.ones(bars)
    def t(s,step): return (step+(s.sw if int(step)%2 and abs(step-int(step))<1e-6 else 0))*s.st
    def put(s,x,seg,g,pan,send):
        k=max(0,int(seg*SR)); a=(pan*.7+1)*np.pi/4; y=np.stack([x*np.cos(a),x*np.sin(a)],1)*g; m=min(len(y),len(s.dry)-k); s.dry[k:k+m]+=y[:m]; s.snd[k:k+m]+=y[:m]*send
    def grau(s,d,o=0): z=d-1; return s.root+12*(o+z//7)+s.e[z%7]
    def acordes(s,txt):
        s.ch=[]
        for bb in txt.replace('|',' ').split():
            h=[]
            for c in bb.split('/'):
                acc,d,qq,ext=re.match(r'([b#]?)(\d)(M|m|o)?([79]*)$',c).groups(); a=(acc=='#')-(acc=='b'); d=int(d); r=s.grau(d)+a; t=[r,s.grau(d+2)+a,s.grau(d+4)+a]
                if qq: t=[r,r+(4 if qq=='M' else 3),r+(6 if qq=='o' else 7)]
                t.append((r+10) if qq else s.grau(d+6)+a); t.append(s.grau(d+8)+a if not qq else r+14); h.append(t)
            s.ch.append(h)
    def ac(s,bar,step): h=s.ch[bar%len(s.ch)]; return h[min(len(h)-1,int(step)*len(h)//s.steps)]
    def rob(s,i): s.rr[i]=(s.rr.get(i,-1)+1+int(s.r.integers(0,2)))%4; return s.rr[i]
    def perc(s,i,pat,g,pan=0,bars=None,send=.5):
        pat=pat.replace(' ',''); LL=len(pat); g*=1.0 if i in('garrafao','grilo') else 1.55
        for bb in (range(s.bars) if bars is None else bars):
            for k in range(s.steps):
                c=pat[(bb*s.steps+k)%LL]
                if c!='.': s.put(bate(i,s.rob(i)),s.t(bb*s.steps+k)+CEDO.get(i,0)+s.r.normal(0,.0035),g*{'X':1,'x':.6,'o':.32}[c]*s.r.uniform(.86,1.08)*s.din[bb],pan,send)
    def arp(s,i,pat,g,pan=0,bars=None,o=0,mult=.9,send=.7,lim=None):
        pat=pat.replace(' ',''); LL=len(pat)
        for bb in (range(s.bars) if bars is None else bars):
            k=0
            while k<s.steps:
                c=pat[(bb*s.steps+k)%LL]; j=k+1
                while j<s.steps and pat[(bb*s.steps+j)%LL]=='-': j+=1
                if c.isdigit():
                    t=s.ac(bb,k); m={'1':t[0],'3':t[1],'5':t[2],'7':t[3],'9':t[4],'8':t[0]+12,'0':t[1]+12,'4':t[2]-12,'2':t[2]+12,'6':t[1]-12}[c]+12*o
                    if lim: m=(m-lim)%12+lim
                    v=(.95 if k%4==0 else .7)*s.r.uniform(.88,1.05); s.put(nota(i,m,round((j-k)*s.st*mult,2),round(v,1),s.rob(i)),s.t(bb*s.steps+k)+CEDO.get(i,0)+s.r.normal(0,.004),g*(.45+.55*v)*s.din[bb],pan,send)
                k=j
    def mao(s,i,pat,g,pan=0,bars=None,lo=52,ras=.014,mult=.85,send=.7,tam=4):  # acorde na mão: conduz a voz mais perto, sem pular
        pat=pat.replace(' ',''); LL=len(pat)
        for bb in (range(s.bars) if bars is None else bars):
            for k in range(s.steps):
                c=pat[(bb*s.steps+k)%LL]
                if c in 'Xxo':
                    j=k+1
                    while j<s.steps and pat[(bb*s.steps+j)%LL]=='-': j+=1
                    N=sorted({(z-lo)%12+lo for z in s.ac(bb,k)[:tam]}); v={'X':.9,'x':.65,'o':.4}[c]*s.r.uniform(.9,1.06); t0=s.t(bb*s.steps+k)+CEDO.get(i,0)
                    for z,m in enumerate(N): s.put(nota(i,m,round((j-k)*s.st*mult,2),round(v,1),s.rob(i)),t0+z*ras*s.r.uniform(.7,1.3),g*v/len(N)**.6*s.din[bb],pan+(z-1.5)*.05,send)
    def ler(s,txt,bar,o):
        ev=[]
        for bi,bb in enumerate(txt.split('|')):
            k=0.
            for w in bb.split():
                qq,_,l=w.partition(':'); l=float(l or 2)
                if qq!='r':
                    for d in qq.split('+'):
                        gr=d.startswith('~'); acc,dg,oc=re.match(r"~?([#b]?)(\d)([',]*)$",d).groups(); ev.append(((bar+bi)*s.steps+k,l,s.grau(int(dg),o+oc.count("'")-oc.count(','))+(acc=='#')-(acc=='b'),gr))
                k+=l
            assert abs(k-s.steps)<1e-6,('compasso',bi+1,k,bb)
        return ev
    def toca(s,i,txt,bar=0,g=.4,pan=0,o=0,send=.8,harm=None,hg=.55,mult=.9):  # instrumento de bater/beliscar
        E=s.ler(txt,bar,o); hi=max(e[2] for e in E); lo_=min(e[2] for e in E)
        for st,l,m,gr in E:
            v=min(1,.55+.3*(m-lo_)/max(1,hi-lo_)+(.15 if st%4==0 else 0))*s.r.uniform(.93,1.05); t=s.t(st)+CEDO.get(i,0)+s.r.normal(0,.005); bb=int(st//s.steps)%s.bars
            if gr: s.put(nota(i,m-1,.08,.4,s.rob(i)),t-.055,g*.35,pan,send)
            s.put(nota(i,m,round(l*s.st*mult,2),round(v,1),s.rob(i)),t,g*(.4+.6*v)*s.din[bb],pan,send)
            if harm:
                cand=[z for z in s.ac(bb,st%s.steps)[:4]]; h=max([z+12*q_ for z in cand for q_ in range(-3,4) if 2<m-(z+12*q_)<10],default=None)
                if h: s.put(nota(i,h,round(l*s.st*mult,2),round(v*.8,1),s.rob(i)),t+.008,g*hg*v,pan,send)
    def canta(s,i,txt,bar=0,g=.3,pan=0,o=0,send=1.,harm=0,hg=.5,eco=None):  # frase inteira num fôlego só
        E=s.ler(txt,bar,o); po,vh,vd,at=MODO[i]; fr=[]; 
        for e in E:
            if fr and abs(fr[-1][-1][0]+fr[-1][-1][1]-e[0])<1e-6: fr[-1].append(e)
            else: fr.append([e])
        for F in fr:
            t0=s.t(F[0][0])+CEDO.get(i,0)+s.r.normal(0,.006); dur=(F[-1][0]+F[-1][1]-F[0][0])*s.st; n=int((dur+.02)*SR); tt=np.arange(n)/SR; f=np.zeros(n); a=np.zeros(n); vb=np.zeros(n); ms=[e[2] for e in F]; top=max(ms); 
            for j,(st,l,m,gr) in enumerate(F):
                q0=int((s.t(st)-s.t(F[0][0]))*SR); q1=n if j==len(F)-1 else int((s.t(F[j+1][0])-s.t(F[0][0]))*SR); N=q1-q0; u=np.arange(N)/SR; f[q0:q1]=m; 
                if gr: f[q0:q0+int(.05*SR)]=m-2
                rep=j and F[j-1][2]==m; am=.72+.28*(1-(top-m)/14)+(.06 if st%4==0 else 0); e_=np.minimum(1,(.25 if j and not rep else 0)+u/at)*am*(1-.12*u/max(.01,N/SR)); k=min(N,int(.035*SR)); e_[-k:]*=np.linspace(1,(.12 if j<len(F)-1 and F[j+1][2]==m else .6) if j<len(F)-1 else 0,k); a[q0:q1]=e_; vb[q0:q1]=np.clip((u-.16)/.22,0,1)
            k=int(po*SR); w=np.hanning(k*2+1); w/=w.sum(); f=np.convolve(np.pad(f,k,'edge'),w,'valid'); f[:int(.04*SR)]-=.7*np.linspace(1,0,int(.04*SR))[:n]**2; vb=vb*(1+.15*np.sin(2*np.pi*.7*tt)); hzs=hz(f)*(1+vd*vb*np.sin(2*np.pi*vh*tt)+.0015*np.sin(2*np.pi*1.7*tt)); a=np.convolve(np.pad(a,200,'edge'),np.hanning(401)/200,'valid')*(1+.05*vb*np.sin(2*np.pi*vh*tt+1)); a[:60]*=np.linspace(0,1,60); a[-300:]*=np.linspace(1,0,300)
            arco=.82+.18*np.sin(np.pi*np.clip(tt/max(dur,.1),0,1)); y=L[i](hzs,a*arco); y=y/1.1; bb=int(F[0][0]//s.steps)%s.bars; s.put(y,t0,g*s.din[bb],pan,send)
            if harm: 
                hh=np.array([s.grau_perto(m,harm) for m in ms]); d_=np.zeros(n)
                for j,e in enumerate(F): q0=int((s.t(e[0])-s.t(F[0][0]))*SR); d_[q0:]=hh[j]-ms[j]
                d_=np.convolve(np.pad(d_,k,'edge'),w,'valid'); s.put(L[i](hzs*2**(d_/12),a*arco)/1.1,t0+.012,g*hg*s.din[bb],pan+.3,send)
            if eco: s.put(lp(y,1800,1),t0+eco*s.st,g*.3*s.din[bb],-pan if abs(pan)>.1 else .5,1.6)
    def grau_perto(s,m,h):  # terça/sexta dentro da escala
        for d in range(-21,36):
            if s.grau(d)==m: return s.grau(d+h)
        return m+(3 if h>0 else -3)
    def fim(s):
        ir=quintal_ir(*s.sala); w=np.stack([fftconvolve(s.snd[:,c],ir[:,c]) for c in (0,1)],1)[:len(s.dry)]; y=s.dry+w*s.wet; out=y[:s.n].copy(); tail=y[s.n:]
        for k in range(0,len(tail),s.n): z=tail[k:k+s.n]; out[:len(z)]+=z
        out=np.stack([hp(np.r_[out[-SR:,c],out[:,c]],60)[SR:] for c in (0,1)],1); return out*.5/np.abs(out).max()

# Cantigas do Quintal, versão 2. Uma frase só ("tema do ninho": sobe o acorde até a sétima e desce, com um
# rabicho de nota repetida: to-ma-meu lu-gar) viaja por todas as regiões e muda de roupa em cada uma.
from banda import *
import sys, wave, json
M={}
def cantiga(f): M[f.__name__]=f; return f
A=range
TEMA="r:2 1:1 3:1 5:3 7:3 6:2 5:4|r:2 3:1 3:1 3:2 2:2 1:4 r:4|r:2 1:1 3:1 5:3 7:3 1':2 7:4|r:2 6:1 6:1 6:2 5:2 3:4 r:4|r:2 4:1 6:1 1':3 2':3 1':2 6:4|r:2 5:1 5:1 5:2 3:2 1:4 r:4|r:2 2:1 2:1 4:3 3:3 2:2 7,:4|1:6 r:10"
R=lambda n,st=16:"|".join(["r:%d"%st]*n)
@cantiga
def quintal():  # alguém lava louça assobiando e a cozinha responde
    s=Banda(104,40,62,'mixo',sw=.12); s.acordes('1 1 1 4 4 1 5m7 1  1 1 1 4 4 1 5m7 1  4 7M 1 6m7 4 7M 5m7 5m7  1 1 1 4 4 1 5m7 1  1 1 1 1 1 1 5m7 1')
    s.canta('assobio',TEMA,0,.24,.1,1); s.canta('pente',TEMA,8,.29,-.15,0)
    s.canta('assobio',"r:12 5':1 5':1 3':2|1':4 r:12|r:16|r:12 6':1 5':1 3':2|1':4 r:12|r:10 1':2 3':2 5':2|r:16|r:8 5':2 3':1 1':1 r:4",8,.2,.5,1)
    s.toca('garrafa',"r:16|r:12 5+1':2 5+1':2|r:16|r:12 6+1':2 6+1':2|r:16|r:12 5+1':2 5+1':2|r:16|r:6 5:2 7:2 1':2 3':4",0,.2,-.5,0)
    s.toca('viola',"6:6 1':2 4':6 3':2|2':10 r:6|1':3 7:3 1':2 5:6 r:2|3:4 5:4 6:6 r:2|6:6 1':2 4':4 5':4|4':3 2':3 1':2 2':8|r:2 7:1 7:1 7:2 6:2 5:4 4:4|5:8 r:8",16,.8,-.1,0,harm=1)
    s.canta('assobio',TEMA,24,.22,.1,1,harm=-2,hg=.45); s.toca('garrafa',"1:3 5:3 3:2 1:3 5:3 3:2|1:3 5:3 3:2 1:3 5:3 3:2|1:3 5:3 3:2 1:3 5:3 3:2|1:3 6:3 4:2 1:3 6:3 4:2|1:3 6:3 4:2 1:3 6:3 4:2|1:3 5:3 3:2 1:3 5:3 3:2|2:3 7:3 5:2 2:3 7:3 5:2|1:3 5:3 3:2 1:8",24,.15,-.5)
    s.canta('assobio',"r:16|r:16|r:16|r:12 5:1 5:1 7:2|1':4 r:12|r:12 5:1 5:1 7:2|2':3 1':3 7:2 5:8|1':4 r:12",32,.24,.3,1)
    s.arp('elastico','1--1----5--1----',.42,0,[*A(0,16),*A(24,40)],o=-1,lim=36); s.arp('elastico','1-------5-------',.34,0,A(16,24),o=-1,lim=36)
    s.mao('nylon','..x..x....x..x..',.3,.35,[*A(8,16),*A(24,32)],lo=54); s.mao('nylon','x-----x---x-----',.26,.35,A(16,24),lo=54,ras=.03)
    s.perc('fosforo','xooXxooXxooXxooX',.13,.25,[*A(4,16),*A(24,40)]); s.perc('fosforoab','X..x....X..x....',.24,.1,[*A(2,16),*A(24,40)]); s.perc('tampinha','..X...X...X...X.',.12,-.35,[*A(8,16),*A(24,40)])
    s.perc('garrafao','X..x..x.X.......',.42,0,[*A(8,16),*A(24,40)]); s.perc('pe','X.......X.......',.35,0,A(16,24)); s.perc('palmas','....X.......X...',.12,.4,A(20,24)); s.perc('colher','................ ............x.xx',.09,.5,[*A(0,16),*A(24,32)])
    s.perc('baldeb','X.xx..X.x.x.X...',.2,-.3,A(32,36)); s.perc('colher','..x..x..x..x..xx',.11,.4,A(32,36)); s.perc('glup','................ ............X...',.3,-.1,A(34,36)); return s.fim()
@cantiga
def freezer():  # copos com água na prateleira do congelador, dançando valsa para esquentar
    s=Banda(112,48,69,'menor',steps=12,sala=(1.8,6000),wet=.32); s.acordes('1 1 1 6 6 4 5m 1  1 1 1 6 6 4 5M7 1  6 6 3 3 4 4 5M7 5M7  4 4 1 1 2o 5M7 1 1  1 1 1 6 6 4 5m 1  1 6 4 5M7 1 1 1 1')
    v="r:2 1:1 3:1 5:4 7:2 6:2|5:8 r:4|r:2 3:1 3:1 5:4 1':2 7:2|6:8 r:4|r:2 6:1 6:1 1':4 3':2 1':2|2':3 1':3 6:2 4:4|r:2 5:1 5:1 7:2 5:2 2:4|1:8 r:4"
    s.toca('copo',v,0,.40,.1,0); s.toca('copo',v.replace("7:2 5:2 2:4","#7:2 5:2 2:4"),8,.36,.1,0,harm=1,hg=.45); s.toca('caixinha',"r:6 5:2 3:2 5:2|r:12|r:6 5:2 3:2 5:2|r:12|r:12|r:6 6:2 4:2 6:2|r:12|r:4 1:2 3:2 5:2 1':2",8,.2,-.5,1)
    s.canta('serrote',"3':10 2':2|1':12|7:6 5:6|7:9 r:3|1':10 2':2|4':8 3':4|2':12|#7:9 r:3|6:6 1':6|4':10 3':2|3':8 1':4|5:9 r:3|2':6 4':6|#7:6 2':6|1':12|r:12",16,.2,-.2,0)
    s.toca('copo',v,32,.36,.1,0); s.toca('xicara',v,32,.12,.5,1); s.toca('copo',"1:2 5:2 3:2 5:2 1':4|1:2 6:2 3:2 6:2 1':4|1:2 6:2 4:2 6:2 1':4|2:2 #7:2 5:2 #7:2 2':4|1':12|r:2 3:1 3:1 3:2 2:2 1:4|r:12|r:12",40,.34,.1)
    s.arp('nylon','1---........',.42,-.1,o=-2,lim=40); s.mao('nylon','....x---x---',.24,.3,[*A(4,16),*A(20,40)],lo=57,ras=.02); s.arp('caixinha','..5.8.0.8.5.',.10,.55,A(24,48),o=0)
    s.perc('gelinho','............ ........x...',.12,.5); s.perc('gelinho','............ ............ ......x..... ............',.1,-.6); s.perc('colher','....x...o...',.06,-.3,[*A(8,16),*A(24,46)]); s.perc('vassoura','x.....o.....',.06,.2,A(16,46)); return s.fim()
@cantiga
def feira():  # partido-alto na caixa de fósforo; o feirante chama no pente e a freguesia assobia de volta
    s=Banda(90,36,60,'maior',sw=.16,sala=(.7,4200),wet=.16); s.acordes('17 6M7 2m7 5M7 17 6M7 2m7/5M7 1  4 #4o 1/6M7 2M7 2m7 5M7 1 5M7  17 6M7 2m7 5M7 17 6M7 2m7/5M7 1  4 #4o 1/6M7 2M7 2m7 5M7 1 5M7  17 6M7 2m7/5M7 1')
    a="r:1 1:1 3:1 5:3 6:3 5:3 r:4|r:16|r:1 2:1 4:1 6:3 1':3 6:3 r:4|r:16|r:1 1:1 3:1 5:3 6:3 1':3 3':2 r:2|r:16|r:2 2':1 2':1 1':3 6:3 7:2 5:4|1':3 r:13"
    b="r:16|r:1 #1':1 3':1 5':3 3':3 #1':3 r:4|r:16|r:1 7:1 2':1 4':3 3':3 2':3 r:4|r:16|r:1 #1':1 3':1 5':3 6':3 5':3 r:4|r:16|r:4 5':1 5':1 3':2 1':4 r:4"
    s.canta('pente',a,0,.27,-.35,0); s.canta('assobio',b,0,.21,.45,1); s.canta('pente',a,16,.25,-.35,0,harm=2,hg=.4); s.canta('assobio',b,16,.21,.45,1)
    c="1':3 6:3 4:2 6:2 1':2 4':4|1':3 b6:3 #4:2 6:2 1':2 b3':4|3':3 5:3 3':2 #1':2 6:2 5:4|r:2 2':1 #1':1 2':2 #4':4 2':2 6:4|2':3 1':3 6:2 4:2 6:2 1':4|7:3 6:3 5:2 7:2 2':2 4':4|3':3 2':3 1':2 5:4 r:4|r:16"
    s.canta('cano',c,8,.24,.15,0); s.canta('cano',c,24,.22,.15,0); s.canta('pente',"r:12 5:1 5:1 3:2|1:4 r:12|r:16|r:16|r:12 6:1 6:1 5:2|4:4 r:12|r:8 1:1 1:1 1:2 r:4|5:2 5:2 r:2 5:2 6:2 7:2 r:4",24,.2,-.35)
    s.canta('assobio',"r:1 1':1 3':1 5':3 6':3 5':3 r:4|r:16|r:2 2':1 2':1 1':3 6:3 7:2 5:4|1':3 r:13",32,.2,.45,1)
    s.arp('nylon','1--.5--.4--5.1.5',.34,-.05,o=-1,lim=38); s.mao('nylon','X.xX.xX.x.X.xX.x',.28,.3,[*A(4,8),*A(8,36)],lo=55,ras=.008,mult=.6)
    s.perc('fosforo','XooxxooXoxXooxxo',.17,.2); s.perc('fosforoab','X...X..x....X..x',.2,.15); s.perc('pratofaca','x.xx.xx.x.xx.xx.',.10,-.4,A(8,36)); s.perc('garrafao','........X.......',.42,0,A(4,36)); s.perc('garrafao','o.............o.',.4,0,A(8,36)); s.perc('palmas','....X..X....X...',.1,.5,[*A(16,24),*A(32,36)]); s.perc('colher','................ ..........x.x.xx',.09,-.5); return s.fim()
@cantiga
def noite():  # rede rangendo, caixinha de música e um serrote cantando para os vaga-lumes
    s=Banda(76,32,64,'maior',steps=12,sala=(2.1,3600),wet=.36); s.acordes('17 17 37 67 47 4m 1 57  17 17 37 67 47 5M7 1 1  47 47 3m7 6m7 2m7 5M7 17 6M7  2m7 4m 17 6m7 47 5M7 1 1')
    s.canta('serrote',"r:2 1:1 3:1 5:8|7:6 6:3 5:3|r:2 3:1 3:1 5:8|6:9 r:3|r:2 4:1 6:1 1':8|b6:6 4:6|5:9 r:3|r:12|r:2 1:1 3:1 5:8|7:6 1':3 3':3|2':8 7:4|6:9 r:3|r:2 6:1 6:1 1':6 6:2|7:6 2:6|1:11 r:1|r:12",0,.22,.1,0,eco=6)
    s.canta('boca',"6:12|1':9 7:3|7:12|1':9 r:3|2':8 1':4|7:6 2':6|7:12|#1':9 r:3|4':8 2':4|1':6 b6:6|7:12|1':9 r:3|6:6 1':6|7:12|1':12|r:12",16,.19,-.1,-1,harm=-2,hg=.6); s.toca('caixinha',"r:4 1':1 3':1 5':2 3':2 1':2|r:12|r:4 7:1 2':1 5':2 2':2 7:2|r:12|r:4 6:1 1':1 4':2 1':2 6:2|r:12|r:4 5:1 7:1 3':2 7:2 5:2|r:12|r:4 6:1 1':1 4':2 1':2 6:2|r:12|r:4 5:1 7:1 3':2 7:2 5:2|r:12|r:2 6:2 1':2 3':2 4':4|r:2 7:2 2':2 4':2 6':4|5':6 3':6|1':12",16,.26,.4,1)
    s.arp('caixinha','1.5.8.0.8.5.',.2,.3,A(0,16),o=0); s.arp('nylon','1.5.8.0.8.5.',.26,-.3,A(8,32),o=-1); s.arp('nylon','1-----......',.36,0,o=-2,lim=40)
    s.perc('rede','X.....x.....',.05,-.5); s.perc('grilo','x...x.......',.022,.7); s.perc('grilo','............ ......x..x..',.018,-.8); s.perc('vassoura','o.....x.....',.05,.2,A(8,32)); return s.fim()
@cantiga
def chuva():  # goteira no balde faz a conta de cinco, o violão a de quatro: é o telhado tocando bossa
    s=Banda(100,36,65,'maior',sala=(1.1,4200),wet=.24); s.acordes('17 17 6m7 6m7 2m7 5M7 3m7/6M7 2m7/5M7  17 17 47 b7M7 3m7 6M7 2m7/5M7 1  4 4m 3m7 6m7 2M7 2M7 2m7 5M7  17 17 6m7 6m7 2m7 5M7 3m7/6M7 2m7/5M7  17 17 17 17')
    s.canta('cano',"r:2 1:1 3:1 5:3 7:7 r:2|r:2 6:1 6:1 6:2 5:6 r:4|r:2 6:1 1':1 3':3 2':7 r:2|r:2 1':1 1':1 1':2 7:2 6:4 r:4|r:2 2:1 4:1 6:3 1':5 6:2 r:2|7:6 6:2 4:4 r:4|3:4 5:2 7:2 #1':6 r:2|6:4 4:4 5:4 7:4",0,.25,.2,0)
    s.toca('garrafa',"3:6 5:2 7:8|r:2 6:1 6:1 6:2 5:2 3:8|1':6 6:2 3:8|r:2 2':1 2':1 1':2 b7:2 6:8|7:6 5:2 3:8|r:2 5:1 5:1 5:2 3:2 #1:8|2:4 4:4 7:6 6:2|1':10 r:6",8,.3,-.2,0); s.canta('assobio',"6:6 1':2 4':6 3':2|b3':10 r:6|2':3 1':3 7:2 5:6 r:2|3':3 2':3 1':2 6:6 r:2|#4':6 3':2 2':4 1':4|7:3 1':3 2':2 6:6 r:2|r:2 4':1 4':1 4':2 2':2 1':4 6:4|7:6 r:10",16,.2,.35,0)
    s.canta('cano',"r:2 1:1 3:1 5:3 7:7 r:2|r:2 6:1 6:1 6:2 5:6 r:4|r:2 6:1 1':1 3':3 2':7 r:2|r:2 1':1 1':1 1':2 7:2 6:4 r:4|r:2 2:1 4:1 6:3 1':5 6:2 r:2|7:6 6:2 4:4 r:4|3:4 5:2 7:2 #1':6 r:2|6:4 4:4 5:4 7:4|1':8 r:8|r:16|r:2 3:1 3:1 3:2 2:2 1:4 r:4|r:16",24,.22,.2,0)
    s.arp('pingo','8..5.0..9.8..5.0..9.',.17,.5,o=1); s.arp('pingo','5....8....0....',.13,-.6,o=0)   # 20 e 15 passos sobre 16: nunca cai igual
    s.mao('nylon','x..x..x...x..x..',.29,-.2,A(4,36),lo=53,ras=.005,mult=.7); s.arp('nylon','1-----5-1-----5-',.4,0,A(2,36),o=-1,lim=36)
    s.perc('vassoura','o.x.o.x.o.x.o.x.',.09,.1,A(8,36)); s.perc('fosforoab','...x..x....x..x.',.13,.3,A(16,34)); s.perc('goteira','................ .......x........',.12,-.7); s.perc('baldeb','................ ................ ................ ..........x.....',.13,.6); return s.fim()
def grava(n,x): 
    w=wave.open('out/%s.wav'%n,'wb'); w.setnchannels(x.shape[1] if x.ndim>1 else 1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x,-1,1)*32767).astype('<i2').tobytes()); w.close()
def lufs(n):
    import subprocess; t=subprocess.run(['ffmpeg','-hide_banner','-nostats','-i','out/%s.wav'%n,'-af','ebur128=peak=true','-f','null','-'],capture_output=True,text=True).stderr.split('Summary')[-1]
    return float(re.search(r'I:\s+(-?[\d.]+)',t)[1]),float(re.search(r'LRA:\s+(-?[\d.]+)',t)[1]),float(re.search(r'Peak:\s+(-?[\d.]+)',t)[1])
ALVO=-19.
if __name__=='__main__':
    import os,time
    for n in (sys.argv[1:] or M):
        t=time.time(); x=M[n](); grava(n,x); i,l,p=lufs(n); g=min(10**((ALVO-i)/20),10**((-3-p)/20)); x=x*g; grava(n,x); np.save('out/%s.npy'%n,x.astype(np.float32)); i,l,p=lufs(n)
        m=x.mean(1); X=np.abs(np.fft.rfft(m))**2; f=np.fft.rfftfreq(len(m),1/SR); bd=' '.join('%.0f'%(X[(f>=a)&(f<c)].sum()/X.sum()*100) for a,c in((0,120),(120,400),(400,1500),(1500,5000),(5000,2e4)))
        print('%-9s %5.1fs  volume %.1f LUFS  pico %.1f dB  variação %.1f  faixas %s  (%.0fs)'%(n,len(x)/SR,i,p,l,bd,time.time()-t),flush=True)

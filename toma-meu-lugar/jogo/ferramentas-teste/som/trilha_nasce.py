# trilha_nasce.py <bicho> <abre> <mitico 0/1> <saida.wav>: mesma ordem de sons de Nascimento.play
import re,sys,numpy as np
from scipy.io import wavfile
from scipy.signal import resample
id_,ab,mit,out=sys.argv[1],sys.argv[2],int(sys.argv[3]),sys.argv[4]
J='/home/user/unha/toma-meu-lugar/jogo/src/shared/'; M={}
for f,w in (('Fita','efeitos'),('Fita2','vozes2'),('Fita3','gente3'),('Fita4','nasce4')):
    import os
    if not os.path.exists(f'out/{w}.wav'): print('sem',w); continue
    sr,x=wavfile.read(f'out/{w}.wav'); x=x.astype(float)/(32768 if x.dtype==np.int16 else 1); x=x if x.ndim==1 else x.mean(1)
    for n,a,b in re.findall(r'(\w+) = \{ ([\d.]+), ([\d.]+) \}',open(J+f+'.luau').read()): M[n]=(sr,x[int(float(a)*sr):int(float(b)*sr)])
SR=44100; T=np.zeros(int(14*SR))
def em(t,n,v,p=1.):
    if n not in M: print('falta',n); return
    sr,x=M[n]; y=resample(x,int(len(x)*SR/sr/p))*v; i=int(t*SR); y=y[:len(T)-i]; T[i:i+len(y)]+=y
B=[.9,1.85,2.8]+([4.05,4.36,4.6,4.78] if mit else []); bu=5.2 if mit else 3.75; ca=bu+2.35; tot=bu+(8 if mit else 7.2)
for i,q in enumerate(B,1): em(q,'sus_batida',min(.95,.55+.13*i),1+.03*i)
em(B[1]+.42,f'v_{id_}1',.3,.8); em(bu-.5,'sus_engole',.75); em(bu,'sus_impacto',.95); em(bu+.15,'ab_'+ab,.8); em(bu+.75,f'v_{id_}2',.85); em(bu+1.08,'sus_nome',.8)
em(ca+.02,'vira_papel',.6); em(ca+1.08,'carta',.7); em(ca+1.38,'carta',.8,.8)
print('pico',np.abs(T).max()); T/=max(1,np.abs(T).max()/.95); wavfile.write(out,SR,(T*32767).astype(np.int16))

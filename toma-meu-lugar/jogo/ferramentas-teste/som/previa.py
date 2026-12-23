import numpy as np, subprocess, sys
from cantigas import grava, SR
P=[('quintal',0,18.5),('quintal',55.4,18.5),('feira',0,21.4),('freezer',25.7,25.7),('noite',0,19),('noite',37.9,19),('chuva',0,24)]; p=[]
for n,a,d in P:
    x=np.load('out/%s.npy'%n)[int(a*SR):int((a+d)*SR)].copy(); k=int(.5*SR); x[-k:]*=np.linspace(1,0,k)[:,None]**1.3; x[:2000]*=np.linspace(0,1,2000)[:,None]; p+=[x,np.zeros((int(.35*SR),2))]
grava('previa2',np.concatenate(p)); subprocess.run('ffmpeg -y -loglevel error -i out/previa2.wav -b:a 192k out/previa_cantigas_v2.mp3',shell=True,check=True)

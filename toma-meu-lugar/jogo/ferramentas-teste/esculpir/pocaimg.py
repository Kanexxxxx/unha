# Três poças de chuva: beira torta, orla de terra molhada, espelho de céu claro no meio. O jogo tinge com a cor do céu.
import numpy as np, sys
from PIL import Image
from scipy.ndimage import gaussian_filter as gf, zoom
N=512; y,x=np.mgrid[0:N,0:N]/N*2-1
for k in range(3):
    r=np.random.default_rng(40+k); a=np.arctan2(y,x); q=np.hypot(x*(1+.12*k),y*(1.25-.2*k))
    R=.62+sum(r.uniform(.02,.075)*np.sin(n*a+r.uniform(0,6.28)) for n in (2,3,4,5,7))
    if k==1: q=np.minimum(q,np.hypot(x-.52,y+.38)*2.1)      # uma poça pequena encostada
    if k==2: q=np.minimum(np.hypot((x+.26)*1.5,y*1.7),np.hypot((x-.3)*1.7,(y-.16)*1.9))*1.0
    d=(R-q); n=gf(r.standard_normal((N,N)),3); n/=n.std(); d=d+n*.006
    agua=np.clip(d/.03,0,1); orla=np.clip((d+.11)/.11,0,1)*(1-agua)
    # espelho: claro de um lado, mais fundo do outro, com duas faixas de nuvem
    g=np.clip(.62+.3*(-y*.8+x*.25),0,1); nuv=gf(r.standard_normal((N,N)),(9,34)); nuv/=nuv.std(); nuv=np.clip(nuv*.5-.15,0,1)
    C=(.62+.3*g)[...,None]*np.array([1,1,1.]); C=C+(1-C)*(nuv*.55)[...,None]
    borda=np.exp(-((d-.035)/.022)**2)*agua; C*=(1-.32*np.exp(-(d/.05)**2))[...,None]; C=C+(1-C)*(borda*(.25+.75*np.clip(-(x+y)*1.2,0,1)))[...,None]
    P=np.array([.30,.24,.19]); rgb=C*agua[...,None]+P*(1-agua[...,None]); al=agua*(.80-.16*np.clip(1-d/.3,0,1))+orla**1.6*.55
    Image.fromarray((np.dstack([rgb,al]).clip(0,1)*255).astype(np.uint8),'RGBA').save(f'out/poca{k+1}.png')

from PIL import Image, ImageDraw, ImageFilter
import numpy as np
from math import *
S=1024; y,x=np.mgrid[-1:1:S*1j,-1:1:S*1j]; q=np.hypot(x,y); rng=np.random.default_rng(3)
# lua de queijo coalho: disco creme com marca de grelha e furinho
nz=sum(np.sin(x*a+y*b+c)*w for a,b,c,w in ((5,3,1,.5),(9,-7,2,.3),(-14,11,4,.2)))
base=np.array([255,240,200.])*(1-.13*np.clip(q,0,1)[...,None]**3)+nz[...,None]*np.array([4,5,8.])
gr=np.abs(((x*.8+y*.6+.04*np.sin(y*6))%.36)-.18)<.035; base[gr]=base[gr]*.45+np.array([196,130,64.])*.55
for cx,cy,r in ((-.35,-.3,.13),(.3,.05,.18),(-.1,.45,.1),(.48,-.45,.08),(-.55,.25,.07),(.12,-.6,.09)):
    d=np.hypot(x-cx,y-cy); m=np.clip((r-d)/.02,0,1)[...,None]; sh=np.clip((np.hypot(x-cx-.02,y-cy-.03)-r*.75)/.05,0,1)[...,None]; base=base*(1-m)+m*(np.array([222,188,130.])*(1-sh)+np.array([176,134,82.])*sh)
a=np.clip((.93-q)/.012,0,1)+np.exp(-((q-.93).clip(0)/.03)**2)*.25; Image.fromarray(np.dstack([base.clip(0,255),a.clip(0,1)*255]).astype(np.uint8)).resize((512,512),Image.LANCZOS).save('out/ceu_lua.png')
# sol de cordel: rosto entalhado, raio torto
im=Image.new('RGBA',(S,S)); D=ImageDraw.Draw(im); c=512
for k in range(16):
    t=k*pi/8; L=470 if k%2==0 else 400; w=.15; D.polygon([(c+cos(t-w)*290,c+sin(t-w)*290),(c+cos(t+.07)*L,c+sin(t+.07)*L),(c+cos(t+w)*290,c+sin(t+w)*290)],fill=(255,214,92) if k%2 else (255,236,150))
D.ellipse((c-300,c-300,c+300,c+300),fill=(255,244,190)); D.ellipse((c-268,c-268,c+268,c+268),fill=(255,226,110))
o=(214,132,30)
for s in (-1,1):
    D.arc((c+s*115-70,c-110,c+s*115+70,c+20),190,350,fill=o,width=20); D.ellipse((c+s*175-44,c+40,c+s*175+44,c+110),fill=(255,190,84))
D.line((c,c-60,c-26,c+50,c+10,c+56),fill=o,width=16,joint='curve'); D.arc((c-120,c-20,c+120,c+165),25,155,fill=o,width=22)
im.filter(ImageFilter.GaussianBlur(1.5)).resize((512,512),Image.LANCZOS).save('out/ceu_sol.png')
# arco-íris: pincelada, não faixa de régua
W,Hh=1024,512; y,x=np.mgrid[0:Hh,0:W]; X=(x-W/2)/(W/2); Y=(Hh-y)/(W/2); r=np.hypot(X,Y); t=np.arctan2(Y,X); r=r+.004*np.sin(t*23)+.003*np.sin(t*57+1)
C=np.array([[232,60,60],[245,140,40],[252,214,60],[90,190,90],[70,160,230],[90,100,200],[150,80,180.]]); u=(.96-r)/.032; i=np.clip(np.floor(u),0,6).astype(int); f=np.clip((u-i-.8)/.2,0,1)[...,None]; col=C[i]*(1-f)+C[np.minimum(i+1,6)]*f
al=np.clip(u/.5,0,1)*np.clip((7-u)/.7,0,1)*(.62+.12*np.sin(t*31+r*90))*np.clip(np.sin(t)*3.2,0,1); Image.fromarray(np.dstack([col,al.clip(0,1)*255]).astype(np.uint8)).save('out/ceu_arco.png')
sh=Image.new('RGB',(1500,520),(70,90,150)); [sh.paste(p,(x0,4),p) for p,x0 in ((Image.open('out/ceu_lua.png').resize((420,420)),0),(Image.open('out/ceu_sol.png').resize((420,420)),430),(Image.open('out/ceu_arco.png').resize((640,320)),855))]; sh.save('ceu.png')

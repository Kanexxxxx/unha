# sat.py: manda os módulos embutidos no script (sem publicar), calcula o mapa e desenha
import re,subprocess,sys,numpy as np
from PIL import Image, ImageDraw
SRC='/home/user/unha/toma-meu-lugar/jogo/src/shared/'
def mod(n):
    s=open(SRC+n+'.luau').read().replace('export type','type')
    s=re.sub(r'require\((?:script\.Parent|ReplicatedStorage\.Shared|script\.Parent\.Parent)\.(\w+)\)',r'M_\1',s)
    s=re.sub(r'^--!.*$','',s,flags=re.M)
    return f'local M_{n} = (function()\n{s}\nend)()\n'
lua='--!native\n--!optimize 2\n'
ilh=open(SRC+'Ilhas.luau').read()
for n in ['Relevo','Ilhas','Continente']: lua+=mod(n)
lua+='''
local C=M_Continente
local out=table.create(80000)
local t0=os.clock()
local n=0
local ids={} for i,r in C.List do ids[r.id]=i end
for z=-1120,1120,8 do for x=-1120,1120,8 do
 local h=C.height(x,z); n+=1
 local w=C.water(x,z,h)
 local g=C.region(x,z)
 local v=math.clamp(math.round((h+120)*10),0,8190)
 out[#out+1]=string.char(48+bit32.rshift(v,7),40+bit32.band(v,63)+0,40+bit32.rshift(bit32.band(v,64),6)+ (if w then 2 else 0) + (if C.road(x,z)<7 then 4 else 0), 65+(if g then ids[g.id] else 0))
end end
print("chamadas",n,"s",os.clock()-t0)
return table.concat(out)
'''
open('_sat.luau','w').write(lua)
V=open('../ver.txt').read().strip().lstrip('v')
import os
r=subprocess.run(['python3','../tests/run_luau.py',V,'_sat.luau','180s'],capture_output=True,text=True).stdout
L=r.split('\n')
big=max(L,key=len)
print('\n'.join(l[:300] for l in L if l is not big)[:1500])
N=281
b=np.frombuffer(big.encode('latin1'),np.uint8)
if len(b)!=N*N*4: print('tam',len(b),big[:300]); sys.exit(1)
b=b.reshape(N,N,4).astype(int)
f=b[...,2]-40
h=((b[...,0]-48)*128+(b[...,1]-40)+(f&1)*64)/10-120
wat=(f>>1)&1; rd=(f>>2)&1; reg=b[...,3]-65
np.savez('sat.npz',h=h,wat=wat,rd=rd,reg=reg)
pal=np.array([[60,60,70],[214,186,120],[60,120,60],[110,160,70],[130,125,140],[235,243,250],[150,95,80],[205,95,55],[222,190,70]],float)
c=pal[reg].copy(); r=np.hypot(*np.meshgrid(np.arange(N)*8-1120,np.arange(N)*8-1120)); c[r<196]=[120,190,90]
gy,gx=np.gradient(h,8); sh=np.clip(1-(gx*-.5+gy*-.5)*.9,.45,1.5)
c=c*sh[...,None]; c[rd==1]=c[rd==1]*.4+np.array([240,215,170])*.6; c[wat==1]=[50,130,190]; c[h<-30]=[200,218,228]
im=Image.fromarray(np.clip(c,0,255).astype(np.uint8)).resize((1124,1124),Image.BICUBIC)
im.save('sat.png'); print('h',h[h>-40].min(),h.max())

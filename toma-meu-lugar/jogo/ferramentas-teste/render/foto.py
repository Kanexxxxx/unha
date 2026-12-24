# foto.py ilha [WxH] nome=lx,ly,lz,tx,ty,tz,fov ...  (coordenadas LOCAIS da ilha; -Z = lado do Quintal)
import json,sys,subprocess
i=sys.argv[1]; W,H=sys.argv[2].split('x'); f=json.load(open(f'i_{i}.json'))['frame']
def w(p): return [f[0]+f[3]*p[0]+f[4]*p[1]+f[5]*p[2], f[1]+f[6]*p[0]+f[7]*p[1]+f[8]*p[2], f[2]+f[9]*p[0]+f[10]*p[1]+f[11]*p[2]]
d=json.load(open(f'i_{i}.json')); d['lighting']['amb']='6e6478'; d['lighting']['oamb']='9696aa'; d['sunPos']=w([-150,300,-230]); d['sunColor']='fff2dc'; d['sunPower']=3.4; 
import os
if os.environ.get('BREU'):  # escuro de caverna: a mesma conta do cliente (Clima.breu = 1) com a onda do soco em BREU=x,y,z local
    d['lighting']['amb']='2c264a'; d['lighting']['oamb']='2c264a'; d['sunPower']=0; d['fog']=['14102a',60,400]; d['sky']='14102a'
    o=w([float(x) for x in os.environ['BREU'].split(',')]); L=[]; n=0
    for q in d['parts']:
        if q.get('m')=='Neon' and 'gtcristal' in str(q.get('mk')):
            import math
            dist=math.dist(q['c'][:3],o); k=max(0,1-dist/45); q['t']=.82-.62*(.3+.7*k); n+=1
            if n%3==0 or q['z'][1]>3.4: L.append({'k':'PointLight','b':.35+1.5*k,'rg':16,'col':q['k'],'c':q['c'][:3]+[1,0,0,0,1,0,0,0,1]})
    L.append({'k':'PointLight','b':3.4,'rg':50,'col':'b0aaff','c':o+[1,0,0,0,1,0,0,0,1]}); d['lights']=L
json.dump(d,open(f'i_{i}_tmp.json','w'))
v={}
for a in sys.argv[3:]:
    n,c=a.split('='); c=[float(x) for x in c.split(',')]; v[f'{i}_{n}']=w(c[:3])+w(c[3:6])+[c[6]]
print(subprocess.run(['node','shoot.js',f'i_{i}_tmp.json',json.dumps(v),'shots4',W,H],capture_output=True,text=True))

# foto.py ilha [WxH] nome=lx,ly,lz,tx,ty,tz,fov ...  (coordenadas LOCAIS da ilha; -Z = lado do Quintal)
import json,sys,subprocess
i=sys.argv[1]; W,H=sys.argv[2].split('x'); f=json.load(open(f'i_{i}.json'))['frame']
def w(p): return [f[0]+f[3]*p[0]+f[4]*p[1]+f[5]*p[2], f[1]+f[6]*p[0]+f[7]*p[1]+f[8]*p[2], f[2]+f[9]*p[0]+f[10]*p[1]+f[11]*p[2]]
d=json.load(open(f'i_{i}.json')); d['lighting']['amb']='6e6478'; d['lighting']['oamb']='9696aa'; d['sunPos']=w([-150,300,-230]); d['sunColor']='fff2dc'; d['sunPower']=3.4; json.dump(d,open(f'i_{i}.json','w'))
v={}
for a in sys.argv[3:]:
    n,c=a.split('='); c=[float(x) for x in c.split(',')]; v[f'{i}_{n}']=w(c[:3])+w(c[3:6])+[c[6]]
print(subprocess.run(['node','shoot.js',f'i_{i}.json',json.dumps(v),'shots4',W,H],capture_output=True,text=True))

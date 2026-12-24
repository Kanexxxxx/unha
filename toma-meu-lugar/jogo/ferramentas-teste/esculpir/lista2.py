import sys,re
L=open('lista.txt').read().split('\n')
for a,b in zip(L[::2],L[1::2]):
    n=a.split()[1]
    if sys.argv[1:] and n not in sys.argv[1:]: continue
    f=[re.match(r'(\d+)(-?) (\S+) c(\S+) s(\S+)',x).groups() for x in b.split(' | ')]
    f=[(i,s,c[:3],[float(v) for v in p.split(',')],[float(v) for v in z.split(',')]) for i,s,c,p,z in f]
    o=[]
    mn=.7 if len(f)>60 else .5 if len(f)>40 else .3
    for i,s,c,p,z in f:
        if max(z)<mn: continue
        m=[y for y in f if abs(y[3][0]+p[0])<.11 and abs(y[3][1]-p[1])<.11 and abs(y[3][2]-p[2])<.11 and y[0]!=i] if abs(p[0])>.1 else []
        if m and p[0]<0: continue
        o.append('%s%s%s%s:%g,%g,%g/%g,%g,%g'%(i,'~' if m else '',s,c,*p,*z))
    print('#',n,a.split(']')[0].split('[')[1]); print(' '.join(o))

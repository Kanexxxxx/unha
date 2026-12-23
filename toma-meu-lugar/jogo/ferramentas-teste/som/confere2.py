import cantigas, banda, sys; from banda import *
def run(n):
    st={}; cl=[]; cur=['?']; op=Banda.put; ol={}
    def put(s,x,seg,g,pan,send): e=float((hp(np.asarray(x,float),200,1)**2).sum())*g*g if len(x)>30 else 0; a=st.setdefault(cur[0],[0,0]); a[0]+=e; a[1]+=len(x)/SR; op(s,x,seg,g,pan,send)
    for nm in('perc','arp','mao','toca','canta'):
        f=getattr(Banda,nm); ol[nm]=f
        def h(s,i,*a,_f=f,_n=nm,**k): cur[0]=('*' if _n in('toca','canta') else '')+i; return _f(s,i,*a,**k)
        setattr(Banda,nm,h)
    ler=Banda.ler
    def l2(s,txt,bar,o):
        E=ler(s,txt,bar,o)
        for stp,l,m,_ in E:
            bb=int(stp//s.steps); t=s.ac(bb,stp%s.steps); al=[t[0],t[1],t[2],t[3],t[0]+14]
            if l>=3 and m%12 not in [z%12 for z in al] and any((m-z)%12 in(1,) for z in t[:3]): cl.append('%s c%d p%g nota%+d acorde %s'%(cur[0],bb+1,stp%s.steps,(m-s.root)%12,[(z-s.root)%12 for z in t[:4]]))
        return E
    Banda.ler=l2; Banda.put=put; x=cantigas.M[n](); Banda.put=op; Banda.ler=ler
    for k,f in ol.items(): setattr(Banda,k,f)
    tot=sum(v[0] for v in st.values()); d=np.abs(np.diff(x.mean(1),2)); w=np.array([d[k:k+441].max() for k in range(0,len(d)-441,441)]); 
    print('\n##',n,'\n  ',' '.join('%s %.0f'%(k,10*np.log10(v[0]/tot+1e-9)) for k,v in sorted(st.items(),key=lambda z:-z[1][0])),'\n   brigas %d: %s'%(len(cl),'; '.join(cl[:12])),'\n   estalo máx/mediana %.0f'%(w.max()/np.median(w)))
for n in sys.argv[1:]: run(n)

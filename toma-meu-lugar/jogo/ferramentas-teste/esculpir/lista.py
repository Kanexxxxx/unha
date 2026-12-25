# lista as formas de cada bicho: indice cor centro tamanho
import base4  # troca o escultor antes de todo mundo
import sys, importlib, numpy as np, json
from sculpt import *
import base4
g = np.stack(np.meshgrid(np.arange(-5,5,.14),np.arange(-.6,8.6,.14),np.arange(-5,6,.14),indexing='ij'),-1).reshape(-1,3)
def todos():
    R={}
    for m in ('chars','chars2','chars3','chars4','chars5','chars6','chars7','chars8'):
        M=importlib.import_module(m); R.update(M.C)
    return R
def formas(S):
    o=[]
    for i,(fn,col,k,sub) in enumerate(S.shapes):
        d=fn(g); q=g[d<.05]
        if len(q)==0: j=d.argmin(); q=g[j:j+1]
        lo,hi=q.min(0),q.max(0); o.append((i,''.join('%02x'%int(x*255) for x in col),(lo+hi)/2,hi-lo,sub))
    return o
def um(n):
    r=T[n](); r=r if isinstance(r,dict) else {'body':r}; S=r['body']; F=formas(S)
    return n,[p for p in r if p!='body'],F
T=todos()
if __name__=='__main__':
    from multiprocessing import Pool
    ns=sys.argv[1:] or list(T)
    with Pool(4) as p:
        for n,ps,F in p.imap(um,ns):
            print('##',n,ps,len(F)); print(' | '.join('%d%s %s c%.1f,%.1f,%.1f s%.1f,%.1f,%.1f'%(i,'-' if sub else '',c[:6],*a,*b) for i,c,a,b,sub in F))

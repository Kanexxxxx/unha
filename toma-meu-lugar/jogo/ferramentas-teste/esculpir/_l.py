import sys; from lista import *; import lista; from articula import *
lista.T=todos()
for a in sys.argv[1:]:
    S,_=abre(a); FS,dono,_f=reparte(a,S)
    print('==',a)
    for i,c,p,z,s in FS: print(i,c,p.round(2).tolist(),z.round(2).tolist(),'cava' if s else '',dono.get(i,'-'))

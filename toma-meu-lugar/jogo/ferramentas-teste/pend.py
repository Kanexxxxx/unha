# pend.py            -> gera jogo/docs/PENDENCIAS.md a partir de pend.txt (estado|id|título|como deve ficar|nota)
# pend.py set ID estado "nota"   estado: a fazer | meio | falta conferir | pronto | decisão da pessoa
import sys,os
B='/home/user/unha/toma-meu-lugar/jogo/docs/'; F=B+'pendencias.txt'
L=[l.rstrip('\n') for l in open(F)]
if len(sys.argv)>3 and sys.argv[1]=='set':
    ok=0
    for i,l in enumerate(L):
        c=l.split('|')
        if len(c)==5 and c[1] in sys.argv[2].split(','): c[0]=sys.argv[3]; c[4]=sys.argv[4] if len(sys.argv)>4 else c[4]; L[i]='|'.join(c); ok+=1
    assert ok==len(sys.argv[2].split(',')),ok
    open(F,'w').write('\n'.join(L)+'\n')
M={'a fazer':'⬜','meio':'🟨','falta conferir':'🟦','pronto':'✅','decisão da pessoa':'🙋'}
n={k:0 for k in M}; o=[]
for l in L:
    if l.startswith('#'): o.append('\n## '+l[1:].strip()+'\n'); continue
    c=l.split('|')
    if len(c)!=5: assert not l,l; continue
    n[c[0]]+=1; o.append(f"- {M[c[0]]} **{c[1]}** {c[2]}"+(f". Deve ficar: {c[3]}" if c[3] else '')+(f" _{c[4]}_" if c[4] else ''))
open(B+'PENDENCIAS.md','w').write('# Caderno de pendências\n\nNada sai daqui sem estar corrigido e conferido. Erro novo entra na lista e o trabalho do meio continua. Gerado de `pendencias.txt`.\n\n'+' · '.join(f"{M[k]} {k}: {v}" for k,v in n.items())+'\n'+'\n'.join(o)+'\n'); print(n)

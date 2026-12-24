#!/usr/bin/env python3
"""Simula a economia do Soco no Ninho com os números de verdade dos arquivos do jogo.
Uso: python3 economia.py [src]   — mostra o tempo até cada marco e quanto da moeda vem de jogar e quanto vem de esperar.
Suposições (não são medidas de gente): uma viagem de ovo a cada 35 s no quintal e 55 s nas regiões, uma missão a cada
4 min, um soco que rende a cada 12 s, uma disputa de ovo a cada 12 min. Troque em SUP e rode de novo."""
import re,random,sys,statistics as st
S=(sys.argv[1] if len(sys.argv)>1 else 'src')+'/shared/'
SUP=dict(viagem=35,viagem_regiao=55,missao=240,soco=12,disputa=720,ringue=600,p_ringue=.35)
T={}
for f in('Trecos','Novos'):
    for m in re.finditer(r'id = "(\w+)", name = "[^"]*", rarity = "(\w+)", income = ([\d.]+)',open(S+f+'.luau').read()): T[m[1]]=(m[2],float(m[3]))
O={}
for l in open(S+'Ovos.luau'):
    m=re.search(r'id = "(\w+)", name = "[^"]*", ilha = "(\w*)".*rarity = "(\w+)", hatch = (\d+), weight = (\d+), pool = (.*)',l)
    if m: O[m[1]]=dict(ilha=m[2],r=m[3],hatch=int(m[4]),w=int(m[5]),pool=[(a,float(b)) for a,b in re.findall(r'id = "(\w+)", w = ([\d.]+)',m[6])])
cfg=open(S+'Config.luau').read()
nivel=[int(x) for x in re.search(r'NestLevels = \{([^}]*)\}',cfg)[1].split(',')]
sacola=[int(x) for x in re.search(r'Sack = \{ Prices = \{([^}]*)\}',cfg)[1].split(',')]
base,cres=[float(re.search(k+r' = ([\d.]+)',cfg)[1]) for k in('BaseCost','CostGrowth')]
MIS=[int(x) for x in re.findall(r'goal = \d+, reward = (\d+)',open(S+'Missions.luau').read())]
ILHA=[(m[1],int(m[2])) for m in re.finditer(r'id = "(\w+)", name = .*?price = (\d+)',open(S+'Ilhas.luau').read())]
QUINTAL=[o for o in O if O[o]['ilha']=='quintal']
SEG=dict(missao=0,soco=0,disputa=0,ringue=0) # quantos segundos da renda da pessoa cada feito paga a mais
for k in SEG:
    m=re.search(r'Feitos = \{[^}]*\b'+k+r' = ([\d.]+)',cfg)
    if m: SEG[k]=float(m[1])
def sorteia(R,par): return R.choices([a for a,_ in par],[b for _,b in par])[0]
def joga(seed,horas,ativo=True):
    R=random.Random(seed); t=0; moeda=100.; tot={'jogar':0.,'esperar':0.}; vagas=[]; bolsa=[]; nv=1; sc=0; ren=0; abertas=[]; marco={}
    prox={k:SUP[k]*R.random() for k in('missao','soco','disputa','ringue')}
    def ganha(q,como):
        nonlocal moeda
        q*=1+ren*.25; moeda+=q; tot[como]+=q
    def renda(): return sum(T[v][1] for v,q in vagas if q<=0)
    while t<horas*3600:
        reg=[i for i in abertas if R.random()<.7]
        d=SUP['viagem_regiao'] if reg else SUP['viagem']
        for _ in range(int(d)):
            t+=1
            ganha(sum(T[v][1] for v,q in vagas if q<=0),'esperar')
            vagas=[(v,q-1) if q>0 else (v,q) for v,q in vagas]
            for i,(v,q) in enumerate(vagas):
                if v in O and q<=0:
                    b=sorteia(R,O[v]['pool']); vagas[i]=(b,0); marco.setdefault('1º '+T[b][0],t)
            if ativo:
                for k in prox:
                    if t>=prox[k]:
                        prox[k]=t+SUP[k]*R.uniform(.7,1.3)
                        if k!='ringue': ganha(SEG[k]*renda(),'jogar')
                        if k=='missao': ganha(R.choice(MIS)*(1+ren*.6),'jogar')
                        elif k=='soco': ganha(R.randint(3,9),'jogar')
                        elif k=='disputa': ganha(400,'jogar')
                        elif R.random()<SUP['p_ringue']: ganha(700+SEG[k]*renda(),'jogar')
        if ativo:
            onde=R.choice(reg) if reg else 'quintal'
            par=[(o,O[o]['w']) for o in O if O[o]['ilha']==onde] or [(o,O[o]['w']) for o in QUINTAL]
            if onde!='quintal':
                resto=max(0,10000-sum(w for _,w in par)); par+= [('comum',resto*.7),('raro',resto*.3)]
            for _ in range(1+sc): bolsa.append(sorteia(R,par))
        cab=min(10,4+min(ren,2)+nv-1); ORD=['comum','raro','epico','lendario','mitico']
        bolsa.sort(key=lambda o:-ORD.index(O[o]['r'])); bolsa=bolsa[:20]
        while bolsa:
            if len(vagas)<cab: o=bolsa.pop(0); vagas.append((o,O[o]['hatch'])); continue
            pr=[(T[v][1],i) for i,(v,q) in enumerate(vagas) if v in T]
            if len(pr)<=max(1,cab-2): break # duas vagas ficam para chocar
            inc,i=min(pr); ganha(inc*90/(1+ren*.25),'jogar'); o=bolsa.pop(0); vagas[i]=(o,O[o]['hatch'])
        for n,(i,p) in enumerate(ILHA):
            if i not in abertas and i!='feira' and moeda>=p*1.3 or i=='feira' and i not in abertas: moeda-=p; abertas.append(i); marco.setdefault('abre '+i,t)
        if nv-1<len(nivel) and moeda>=nivel[nv-1]: moeda-=nivel[nv-1]; nv+=1; marco[f'ninho {nv}']=t
        elif sc<len(sacola) and moeda>=sacola[sc]: moeda-=sacola[sc]; sc+=1; marco[f'sacola {sc}']=t
        elif nv>=min(3+ren,7) and moeda>=base*cres**ren: moeda=0; ren+=1; marco[f'renasce {ren}']=t
    return marco,tot,sum(T[v][1] for v,q in vagas if v in T)*(1+ren*.25)
if __name__=='__main__':
    H=20; N=24; R=[joga(s,H) for s in range(N)]
    ks={k for m,_,_ in R for k in m}; med={k:(st.median([m.get(k,1e9) for m,_,_ in R]),sum(k in m for m,_,_ in R)) for k in ks}
    print(f'{N} jogadores de mentira, {H} h de jogo cada')
    for k,(v,n) in sorted(med.items(),key=lambda x:x[1][0]): print(f"  {k:16s} {'mais de %d h'%H if v>=1e9 else '%d h %02d min'%(v//3600,v%3600//60)}   chegaram {n}/{N}")
    for h in(1,5,H):
        X=[joga(s,h) for s in range(10)]; j=st.mean(x[1]['jogar'] for x in X); e=st.mean(x[1]['esperar'] for x in X)
        print(f'  até {h:2d} h: jogar {100*j/(j+e):.0f}% da moeda, esperar {100*e/(j+e):.0f}%   renda {st.mean(x[2] for x in X):.0f}/s')

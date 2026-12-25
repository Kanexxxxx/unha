#!/bin/bash
# palco.sh <rank> <nome> ids… : fotografa a aura inteira no rascunho atual, de dia e de noite -> /tmp/<nome>.png. env ZOOM APERTO TT
S=/tmp/claude-0/s/139897283381/scratchpad; K=$1; n=$2; shift 2; cd $S/tests
L=$(printf '"%s",' "$@"); sed "s/ LL / $L /;s/\bRR\b/$K/;s/\bZOOM\b/${ZOOM:-1}/;s/\bAPERTO\b/${APERTO:-nil}/;s/\bTT\b/${TT:-2.3}/" ${CENA:-scene_palco}.luau | cat lib_export.luau - > _b_$n.luau
python3 run_luau.py $(cat $S/rasc.txt) _b_$n.luau 90s > _b_$n.txt 2>&1; grep -v '^{"' _b_$n.txt | head -8 | cut -c1-300
cd $S/render; python3 - $n "$@" <<'P'
import json,sys,subprocess
from PIL import Image
n=sys.argv[1]; ids=sys.argv[2:]
d=json.loads([l for l in open(f'../tests/_b_{n}.txt') if l.startswith('{"')][0]); print('peças',len(d['parts']),'efeitos',len(d['fx'])); LUZ={'d':dict(sky='9fd4f2',sunPower=2.6,sunColor='fff6e8'),'n':dict(sky='141832',sunPower=.35,sunColor='9fb0ff')}
pr=[]
for i,v in enumerate(d['vistas']):
    zc=(i+1)*60; f=lambda q:abs((q.get('c') or [0,0,0])[2]-zc)<30 if 'a' not in q or 'pe' in q else abs(q['a'][2]-zc)<30
    for h,l in LUZ.items():
        e=dict(d,**l); e['indoor']=False; e['fog']=[l['sky'],120,600]; e['sunPos']=[-120,200,-200]; e['parts']=[dict(p,k='26321f' if h=='n' and p.get('n')=='Piso' else p['k']) for p in d['parts'] if f(p)]; e['fx']=[p for p in d['fx'] if f(p)]; e['lights']=[]
        if h=='n': e['lighting']=dict(d['lighting'],amb='30304a',oamb='30304a')
        json.dump(e,open(f'i_{n}_{i}{h}.json','w')); pr.append(['node','shoot.js',f'i_{n}_{i}{h}.json',json.dumps({f'q_{n}_{i}{h}':v}),'shots4','520','620'])
at=[]
for c in pr:
    at.append(subprocess.Popen(c,stdout=subprocess.DEVNULL)); 
    if len(at)==4: [q.wait() for q in at]; at=[]
[q.wait() for q in at]
c=min(len(ids),4) if len(ids)!=3 else 3; k=-(-len(ids)//c); W=Image.new('RGB',(c*520,k*2*620))
for i in range(len(ids)):
    for a,h in enumerate('dn'): W.paste(Image.open(f'shots4/q_{n}_{i}{h}.png'),(i%c*520,(i//c*2+a)*620))
W.save(f'/tmp/{n}.png'); print(W.size)
P

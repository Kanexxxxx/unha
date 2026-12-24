#!/bin/bash
# filme.sh <versao> <base: i_nome.json> <ninho k> <t1,t2,…>  -> render/shots4/f_XXXX.png (cena) e ui_f_XXXX.json (papéis)
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S/tests
R=_fm_$2
(echo "local NINHO = $3"; sed "s/{ TT }/{ $4 }/" cena_filme.luau) | cat lib_export.luau - > $R.luau
python3 run_luau.py $1 $R.luau 200s > $R.txt 2>&1
grep -v '^{' $R.txt | head -20 | cut -c1-300
grep '^{' $R.txt > $S/render/fm_$2.json; cd $S/render
python3 - $2 <<'P'
import json,sys,subprocess,math
b=json.load(open(f'i_{sys.argv[1]}.json')); d=json.load(open(f'fm_{sys.argv[1]}.json'))
def fora(p):  # tira a geladeira de verdade: na cena entra a de mentira
    x,y,z=p['c'][:3]; return p.get('mk') in ('ilha_geladeira','ilha_visorchoca','ilha_cabecachoca','geladeira','visorchoca','cabecachoca') or (p.get('n') in ('Window','Needle','DialFace') and abs(x)<14 and abs(z)<14)
base=[p for p in b['parts'] if not fora(p)]
procs=[]; import os
for k,f in sorted(d.items()):
    h=f['hora']; noite=h>18.6 or h<5.6; meio=5.6<=h<7
    s=dict(b); s['parts']=base+f['parts']; s['lights']=(b['lights'] if noite else [])[:20]+[l for l in f['lights'] if l.get('rg',0)<40]; s['boards']=f['boards']
    s['sky']='26305e' if noite else ('f2b48c' if meio else 'bfe3ff'); s['fog']=[s['sky'],500,2400]
    s['sunColor']='9fb0ff' if noite else ('ffc890' if meio else 'fff2dc'); s['sunPower']=1.0 if noite else 2.6; s['sunPos']=[-150,300,-230]
    s['lighting']=dict(b['lighting'],amb='4c5078' if noite else '6e6478',oamb='5c6494' if noite else '9696aa')
    json.dump(s,open(f'_f_{sys.argv[1]}_{k}.json','w')); json.dump(f['ui'],open(f'ui_f_{k}.json','w'))
    c=f['cam']; v=c[:3]+[c[0]-c[5]*30,c[1]-c[8]*30,c[2]-c[11]*30]+[f['fov']]
    procs.append((k,v))
rod=[]
for k,v in procs:
    rod.append(subprocess.Popen(['node','shoot.js',f'_f_{sys.argv[1]}_{k}.json',json.dumps({f'f_{k}':v}),'shots4','1010','466'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL))
    if len(rod)>=2: [r.wait() for r in rod]; rod=[]
[r.wait() for r in rod]
for k,_ in procs: os.remove(f'_f_{sys.argv[1]}_{k}.json')
print('fotos',' '.join('f_'+k for k,_ in procs))
P

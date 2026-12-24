#!/bin/bash
# chao.sh <saida.png> nome:x,y,z,tx,ty,tz,fov ... : cada vista em foto normal e em "celular fraco" (textura borrada)
cd /tmp/claude-0/s/139897283381/scratchpad/render; out=$1; shift; L=""
for a in "$@"; do n=${a%%:*}; b=${n%%+*}; L="$L $n"
 python3 - "$b" <<'P'
import json,sys
b=sys.argv[1]; d=json.load(open(f'i_{b}.json')); d['liso']=True; json.dump(d,open(f'i_{b}L.json','w'))
P
 k=v${n##*+}; (python3 foto.py $b 800x450 $k=${a#*:} >/dev/null 2>&1; python3 foto.py ${b}L 800x450 $k=${a#*:} > /dev/null 2>&1) &
 while [ $(jobs -r|wc -l) -ge 3 ]; do sleep .3; done
done; wait
python3 - $out $L <<'P'
import sys; from PIL import Image
o,L=sys.argv[1],sys.argv[2:]; im=Image.new('RGB',(1600,450*len(L)))
for i,n in enumerate(L):
    b,k=(n.split('+')+[n])[:2]
    for j,q in enumerate((b,b+'L')): im.paste(Image.open(f'shots4/{q}_v{k}.png').convert('RGB').resize((800,450)),(800*j,450*i))
im.save(o)
P

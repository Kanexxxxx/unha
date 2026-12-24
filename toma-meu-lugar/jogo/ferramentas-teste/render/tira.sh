#!/bin/bash
# tira.sh <nome da área> <saida.png> cam… : fotos do mapa empilhadas numa folha só
cd "$(dirname "$0")"; n=$1; o=$2; shift 2; python3 foto.py $n 1200x700 "$@" >/dev/null 2>&1
python3 - $n $o "$@" <<'P'
import sys
from PIL import Image
n,o=sys.argv[1:3]; L=[Image.open(f'shots4/{n}_{a.split("=")[0]}.png').convert('RGB').resize((1000,583)) for a in sys.argv[3:]]
c=Image.new('RGB',(1000,583*len(L)))
for i,x in enumerate(L): c.paste(x,(0,583*i))
c.save(o)
P

#!/bin/bash
# pecas.sh <saida> <colunas> peca:altura:dist … : retrato de peças soltas (frente em 3/4)
cd /tmp/claude-0/s/139897283381/scratchpad/render; o=$1; c=$2; shift 2; rm -f /tmp/_pc_*; i=0
for x in "$@"; do IFS=: read n h d a <<< "$x"; a=${a:-0.5}; v=$(python3 -c "import math;a=$a;print(json:=0) if 0 else print('{\"_pc_$n%s\":[%.2f,%.2f,%.2f,0,%s,0,35]}'%('',-$d*math.sin(a),$h+$d*.32,-$d*math.cos(a),$h))"); node shootglb.js "[[\"../mesh/out/ilha_$n.glb\",0,0,0]]" "$v" /tmp 900 760 & i=$((i+1)); [ $((i%4)) = 0 ] && wait; done; wait
python3 - $o $c "$@" <<'P'
import sys
from PIL import Image
o,c,*n=sys.argv[1:]; c=int(c); n=[q.split(':')[0] for q in n]; W=Image.new('RGB',(900*c,760*((len(n)-1)//c+1)))
for i,q in enumerate(n): W.paste(Image.open(f'/tmp/_pc_{q}.png').convert('RGB'),(i%c*900,i//c*760))
W.save(o)
P

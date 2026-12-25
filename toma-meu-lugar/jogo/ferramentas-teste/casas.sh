#!/bin/bash
# casas.sh <saida> <colunas> <angulo> casa:altura:dist … : casa + costas (peça "d") na mesma foto
cd /tmp/claude-0/s/139897283381/scratchpad/render; o=$1; c=$2; a=$3; shift 3; i=0; t=_h$$_
for x in "$@"; do IFS=: read n h d <<< "$x"; v=$(python3 -c "import math;print('{\"$t$n\":[%.2f,%.2f,%.2f,0,%s,0,35]}'%(-$d*math.sin($a),$h+$d*.3,-$d*math.cos($a),$h))"); L="[\"../mesh/out/ilha_$n.glb\",0,0,0]"; [ -f ../mesh/out/ilha_${n}d.glb ] && L="$L,[\"../mesh/out/ilha_${n}d.glb\",0,0,0]"; node shootglb.js "[$L]" "$v" /tmp 900 760 & i=$((i+1)); [ $((i%4)) = 0 ] && wait; done; wait
python3 - $o $c $t "$@" <<'P'
import sys
from PIL import Image
o,c,t,*n=sys.argv[1:]; c=int(c); n=[q.split(':')[0] for q in n]; W=Image.new('RGB',(900*c,760*((len(n)-1)//c+1)))
for i,q in enumerate(n): W.paste(Image.open(f'/tmp/{t}{q}.png').convert('RGB'),(i%c*900,i//c*760))
W.save(o)
P
rm -f /tmp/$t*

#!/bin/bash
# aura3.sh <versao> <nome> <colunas> <giro> <rank> ids… -> render/i_<nome>.json
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S/tests; v=$1; n=$2; c=$3; y=$4; k=$5; shift 5
L=$(printf '"%s",' "$@"); sed "s/ LL / $L /;s/\bCC\b/$c/;s/\bYY\b/$y/;s/\bRR\b/$k/" scene_aura3.luau | cat lib_export.luau - > _b_$n.luau
python3 run_luau.py $v _b_$n.luau 90s > _b_$n.txt 2>&1; grep -v '^{"' _b_$n.txt | head -8 | cut -c1-300
grep '^{"' _b_$n.txt | python3 -c "
import json,sys
d=json.loads(sys.stdin.read()); d['indoor']=False; d['fog']=['bfe3ff',500,2400]; d['sky']='34406a'; d['sunColor']='fff6e8'; d['sunPower']=2.4; d['sunPos']=[-120,200,-200]
json.dump(d,open('$S/render/i_$n.json','w')); print('parts',len(d['parts']))"

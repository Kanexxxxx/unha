#!/bin/bash
# vivo.sh <versao> <nome> <colunas> <giro> ids... -> folha render/shots4/folha_<nome>.png
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S/tests; v=$1; n=$2; c=$3; y=$4; shift 4
L=$(printf '"%s",' "$@"); sed "s/ LL / $L /;s/\bCC\b/$c/;s/\bYY\b/$y/" ${CENA:-scene_vivo.luau} | cat lib_export.luau - > _b_$n.luau
python3 run_luau.py $v _b_$n.luau 200s > _b_$n.txt 2>&1; grep -v '^{"' _b_$n.txt | head -8 | cut -c1-300
grep '^{"' _b_$n.txt | python3 -c "
import json,sys
d=json.loads(sys.stdin.read()); d['indoor']=False; d['fog']=['bfe3ff',500,2400]; d['sky']='bfe3ff'; d['sunColor']='fff6e8'; d['sunPower']=2.4; d['sunPos']=[-120,200,-200]
json.dump(d,open('$S/render/i_$n.json','w')); print('parts',len(d['parts']))" && cd $S/render && python3 grade3.py $n $# $c

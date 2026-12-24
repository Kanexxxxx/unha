#!/bin/bash
# gente.sh <versao> <nome> id1 id2 ... (quatro instantes de cada)
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S/tests; v=$1; n=$2; shift 2
TT='local TT={chica={{1},{2.1},{11.6},{0,1.4}},dirce={{.3},{.6},{3.65},{1,1.4}},toninho={{.7},{2},{5},{0,1.4}},assobio={{.5},{3.8},{5},{0,1.4}},lume={{0},{1.4},{2.8},{4,1.4}},zefa={{.2},{.65},{7.5},{0,1.4}},tiao={{2},{11.8},{13.9},{0,1.4}},astro={{1},{7.9},{8.15},{0,1.4}},nevinha={{.5},{5},{5.6},{0,1.4}},caldo={{0},{1.4},{10.2},{3,1.4}},severino={{0},{1},{2.4},{4,1.4}},genaro={{0},{3},{6.4},{0,1.4}}}'
L=$(printf '"%s",' "$@"); (cat lib_export.luau; echo "$TT"; sed "s/ LL / $L /" scene_gente.luau) > _b_$n.luau
python3 run_luau.py $v _b_$n.luau 200s > _b_$n.txt 2>&1; grep -v '^{"' _b_$n.txt | head -8 | cut -c1-300
grep '^{"' _b_$n.txt | python3 -c "
import json,sys
d=json.loads(sys.stdin.read()); d['indoor']=False; d['fog']=['bfe3ff',500,2400]; d['sky']='bfe3ff'; d['sunColor']='fff6e8'; d['sunPower']=2.4; d['sunPos']=[-120,200,-200]
json.dump(d,open('$S/render/i_$n.json','w')); print('parts',len(d['parts']))"

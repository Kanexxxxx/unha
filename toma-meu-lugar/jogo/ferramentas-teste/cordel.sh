#!/bin/bash
# cordel.sh <versao> <letra> "t1,t2,…"
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S/tests; sed "s/{ TT }/{ $3 }/" ui_cordel.luau | cat lib_export.luau - > _co_$2.luau
python3 run_luau.py $1 _co_$2.luau 200s > _co_$2.txt 2>&1; grep -v '^{' _co_$2.txt | head -5 | cut -c1-300
grep '^{' _co_$2.txt | python3 -c "
import json,sys
d=json.loads(sys.stdin.read())
for k,v in d.items(): json.dump(v,open('$S/render/ui_'+k+'.json','w')); print(k,end=' ')"

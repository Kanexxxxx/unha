#!/bin/bash
# video.sh <versao> <bicho> <quadro ini> <quadro fim> : exporta um trecho (até 3 trechos juntos)
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S/tests; R=_vd_$3
sed "s/BICHO/$2/g; s/INI/$3/; s/FIM/$4/" video_nasce.luau | cat lib_export.luau - > $R.luau
python3 run_luau.py $1 $R.luau 200s > $R.txt 2>&1
grep '^{' $R.txt | python3 -c "
import json,sys
d=json.loads(sys.stdin.read())
for k,v in d.items(): json.dump(v,open('$S/render/ui_'+k+'.json','w'))
print(len(d),'quadros')" || head -3 $R.txt | cut -c1-300

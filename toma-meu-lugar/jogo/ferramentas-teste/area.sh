#!/bin/bash
# area.sh <versao> <nome> <cx> <cz> <meia-largura> <ymin> <ymax>: exporta um pedaço do mundo para render/i_<nome>.json
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S/tests
sed "s/\bCX\b/$3/g;s/\bCZ\b/$4/g;s/\bHALF\b/$5/g;s/\bYA\b/$6/g;s/\bYB\b/$7/g" scene_area.luau | cat <([ -n "$VOX" ] && echo "_G.VOXEL=true") lib_export.luau - > _a_$2.luau
python3 run_luau.py $1 _a_$2.luau 300s > _a_$2.txt 2>&1
echo "== $2"; grep -v '^{"lights"' _a_$2.txt | head -12 | cut -c1-300
grep '^{"lights"' _a_$2.txt | python3 -c "
import json,sys
d=json.loads(sys.stdin.read()); d['indoor']=False; d['fog']=['bfe3ff',500,2400]; d['sky']='bfe3ff'; d['sunColor']='fff6e8'; d['sunPower']=2.4
f=d['frame']; d['sunPos']=[f[0]+260,f[1]+420,f[2]+320]
json.dump(d,open('$S/render/i_$2.json','w')); print('parts',len(d['parts']))"

#!/bin/bash
# vila.sh <versao> <id> <t> <meia-largura>: cena real do mapa em volta do morador, na pose do instante t
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S/tests
sed "s/\bQUEM\b/$2/g;s/\bTT\b/$3/g;s/\bHALF\b/$4/g" scene_vila.luau | cat lib_export.luau - > _v_$2.luau
timeout 160 python3 run_luau.py $1 _v_$2.luau 150s > _v_$2.txt 2>&1
echo "== $2"; grep -v '^{"lights"' _v_$2.txt | head -12 | cut -c1-200
grep '^{"lights"' _v_$2.txt | python3 -c "
import json,sys
d=json.loads(sys.stdin.read()); d['indoor']=False; d['fog']=['bfe3ff',300,1500]; d['sky']='bfe3ff'; d['sunColor']='fff6e8'; d['sunPower']=2.4; d['sunPos']=[0,1,0]
json.dump(d,open('$S/render/i_v_$2.json','w')); print('parts',len(d['parts']))"
cd $S/render; timeout 90 python3 foto.py v_$2 1000x640 a=4,7.5,-17,0,3.4,0,46 >/dev/null

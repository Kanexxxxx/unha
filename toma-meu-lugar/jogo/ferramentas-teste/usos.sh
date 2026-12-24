#!/bin/bash
# usos.sh <versao> <nome> <cols> <passo> '{"banana",1.2},{...}' : cada boneco usando um achado, no instante pedido
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S/tests
G=$(grep -A4 '^local GESTO' /home/user/unha/toma-meu-lugar/jogo/src/client/Controllers/Usos.luau | sed -n '2,3p' | tr -d '\n\t')
(cat lib_export.luau; sed "s/ LISTA / $5 /;s/=GG/={$G}/;s/COLS/$3/g;s/PASSO/$4/g" scene_usos.luau) > _u_$2.luau
timeout 160 python3 run_luau.py $1 _u_$2.luau 150s > _u_$2.txt 2>&1; grep -v '^{"' _u_$2.txt | head -12 | cut -c1-300
grep '^{"' _u_$2.txt | python3 -c "
import json,sys
d=json.loads(sys.stdin.read()); d['indoor']=False; d['fog']=['bfe3ff',300,1500]; d['sky']='bfe3ff'
json.dump(d,open('$S/render/i_$2.json','w')); print('parts',len(d['parts']))"

#!/bin/bash
# filma.sh <versao> <nome> <quadros> <fps> <WxH> <camera> '<elenco luau>' [passo]  -> render/filmes/<nome>/f*.png
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S/tests
sed "s/ LL / $7 /;s/QQ/$3/g;s/FF/$4/g" scene_anima.luau > _an_$2.luau
python3 run_luau.py $1 _an_$2.luau 200s > _an_$2.txt 2>&1; grep -v '^{' _an_$2.txt | head -5 | cut -c1-300
grep '^{' _an_$2.txt > $S/render/an_$2.json; cd $S/render; rm -rf filmes/$2; n=$(python3 -c "import json;print(len(json.load(open('an_$2.json'))['q']))"); echo quadros $n
W=${5%x*}; H=${5#*x}; k=$(( (n+2)/3 ))
for i in 0 1 2; do node anima.js an_$2.json filmes/$2 $W $H "$6" $((i*k)) $(((i+1)*k)) ${8:-1} & done; wait; ls filmes/$2 | wc -l

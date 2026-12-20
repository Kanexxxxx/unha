#!/bin/bash
# uso: cycle.sh <saida.json> <script-de-teste.luau> ; publica, roda no servidor e grava a cena
set -e
S=${S:-$(cd "$(dirname "$0")" && pwd)}
T=${T:-$S/tools}
cd "$S/.."
$T/rojo build -o build/jogo.rbxlx >/dev/null
V=$(curl -s -X POST "https://apis.roblox.com/universes/v1/10773597787/places/137970458750917/versions?versionType=Published" -H "x-api-key: proxy-injected" -H "Content-Type: application/xml" --data-binary @build/jogo.rbxlx | python3 -c "import json,sys;print(json.load(sys.stdin)['versionNumber'])")
echo "versao $V"
cat $S/tests/lib_export.luau $2 > $S/tests/_run.luau
cd $S/tests && python3 run_luau.py $V _run.luau 300s > _out.txt 2>&1
grep -v '^{"lights"' _out.txt | head -20
grep '^{"lights"' _out.txt | python3 -c "
import json,sys
d=json.loads(sys.stdin.read()); d['indoor']=True; d['fog']=['2a1c3c',160,760]
json.dump(d,open('$1','w')); print('parts',len(d['parts']))"

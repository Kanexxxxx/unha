#!/bin/bash
# uso: ui_cycle.sh <teste.luau> [versao]  ; publica (se não der versão), roda e grava render/ui_<nome>.json
set -e
S=${S:-$(cd "$(dirname "$0")" && pwd)}
T=${T:-$S/tools}
V=$2
if [ -z "$V" ]; then
cd "$S/.."
$T/rojo build -o build/jogo.rbxlx >/dev/null
V=$(curl -s -X POST "https://apis.roblox.com/universes/v1/10773597787/places/137970458750917/versions?versionType=Published" -H "x-api-key: proxy-injected" -H "Content-Type: application/xml" --data-binary @build/jogo.rbxlx | python3 -c "import json,sys;print(json.load(sys.stdin)['versionNumber'])")
fi
echo "versao $V"
cat $S/tests/lib_export.luau $1 > $S/tests/_run.luau
cd $S/tests && python3 run_luau.py $V _run.luau 300s > _out.txt 2>&1
grep -v '^{' _out.txt | head -20
grep '^{' _out.txt | python3 -c "
import json,sys
d=json.loads(sys.stdin.read())
for k,v in d.items():
    json.dump(v,open('$S/render/ui_'+k+'.json','w')); print('tela',k)"

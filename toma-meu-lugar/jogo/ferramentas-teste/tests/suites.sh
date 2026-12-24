#!/bin/bash
# suites.sh <versao> <teste> [teste] [teste]  — no máximo 3 juntos
cd "$(dirname "$0")"; V=$1; shift
for t in "$@"; do (timeout 240 python3 run_luau.py $V $t.luau 90s > _r_$t.txt 2>&1) & sleep 2; done; wait
for t in "$@"; do echo "== $t: $(grep -o 'TOTAL.*\|instâncias.*' _r_$t.txt | head -2 | tr '\n' ' ')"; grep -i "falhou\|FALHA \|error\|429" _r_$t.txt | head -6; done

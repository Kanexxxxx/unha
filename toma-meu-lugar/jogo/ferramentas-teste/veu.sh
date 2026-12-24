#!/bin/bash
# veu.sh <nome> <ids...> : publica, monta e fotografa 4 instantes (linhas até 4)
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S; n=$1; shift; ./broto.sh $(tr -d v<ver.txt) $n 4 0.42 "$@" | tail -2; cd render; python3 grade3.py $n $# 4

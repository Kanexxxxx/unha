#!/bin/bash
# foto3.sh <rank> <nome> ids(até 6)… : fotografa auras no rascunho atual -> /tmp/<nome>.png (1 instante cada, 3 por linha)
S=/tmp/claude-0/s/139897283381/scratchpad; cd $S; K=$1; n=$2; shift 2; ./aura3b.sh $(cat rasc.txt) $n 1 0.42 $K "$@" | grep "LOG\|rror\|parts"; cd render; python3 grade5.py $n $# > /dev/null 2>&1

#!/bin/bash
# fotos.sh saida cols nomes... : vitrines 3D (2 em paralelo) + interface (3 em paralelo) + folha
cd /tmp/claude-0/s/139897283381/scratchpad/render; O=$1; C=$2; shift 2; N=("$@"); m=$(( (${#N[@]}+1)/2 ))
( node vistas.js $(printf 'ui_%s.json ' "${N[@]:0:m}") >/dev/null ) & a=$!
[ ${#N[@]} -gt $m ] && ( node vistas.js $(printf 'ui_%s.json ' "${N[@]:m}") >/dev/null )
wait $a
rm -f $(printf 'p_%s.png ' "${N[@]}")  # nunca reaproveita foto velha
printf '%s\n' "${N[@]}" | xargs -P 3 -I{} node shootui.js ui_{}.json p_{}.png shots4/milha_rua.png 1
for n in "${N[@]}"; do [ -f p_$n.png ] || { echo "FALHOU: $n"; F=1; }; done; [ -z "$F" ] || exit 1
python3 folha.py $O $C "${N[@]}"

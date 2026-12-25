#!/bin/bash
# bateria.sh <versao>: tudo, 3 por vez
cd "$(dirname "$0")"; V=$1
L="integra eventos portas quermesse roleta_cliente casas mochila pendura mexe moradores paginas usos usos_cliente ranking nasc_tempo avisos olho luva renasce loja miudeza telas telas_cheia carimbos chao marcas marca_ovo regras_tela malicia soco ceu_dura chefe chefe_cliente grudados casario inquilinos efeitos pegadas boot_cliente marcos marcos_cliente gruta gruta_regra gruta_cliente companheiro passeio mapa_gente horizonte grava capa"
set -- $L; while [ $# -gt 0 ]; do ./suites.sh $V $1 $2 $3; shift; [ $# -gt 0 ] && shift; [ $# -gt 0 ] && shift; done

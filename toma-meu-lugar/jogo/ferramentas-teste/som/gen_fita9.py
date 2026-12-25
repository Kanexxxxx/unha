import json
S='/tmp/claude-0/s/139897283381/scratchpad/som/'; j=json.load(open(S+'sons_9.json')); i=json.load(open(S+'ids_som.json'))['marco9']
L=['--!strict','-- GERADO por ferramentas-teste/som/sons9.py. Nona fita: os marcos do mapa (telefone, chaleira, ossos afinados,','-- cantiga do pinguim, disco voador, sino, língua do jacaré). Tudo sintetizado por nós.','local marks: { [string]: { number } } = {']
L+=['\t%s = { %.3f, %.3f },'%(k,a,b) for k,(a,b) in j.items()]+['}','return { id = "rbxassetid://%s", marks = marks }'%i]
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Fita9.luau','w').write('\n'.join(L)+'\n')

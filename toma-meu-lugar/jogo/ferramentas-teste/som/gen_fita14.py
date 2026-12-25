import json
S='/tmp/claude-0/s/139897283381/scratchpad/som/'; j=json.load(open(S+'sons_14.json')); i=json.load(open(S+'ids_som.json'))['aberturas14']
L=['--!strict','-- GERADO por ferramentas-teste/som/sons14.py. Décima quarta fita: as aberturas de nascimento','-- que faltavam (colcha, fitas, porta, gruta). Tudo sintetizado por nós.','local marks: { [string]: { number } } = {']
L+=['\t%s = { %.3f, %.3f },'%(k,a,b) for k,(a,b) in j.items()]+['}','return { id = "rbxassetid://%s", marks = marks }'%i]
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Fita14.luau','w').write('\n'.join(L)+'\n')

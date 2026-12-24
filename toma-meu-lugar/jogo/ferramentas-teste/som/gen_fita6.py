import json
S='/tmp/claude-0/s/139897283381/scratchpad/som/'; j=json.load(open(S+'sons_6.json')); i=json.load(open(S+'ids_som.json'))['filme6']
L=['--!strict','-- GERADO por ferramentas-teste/som/sons6.py. Sexta fita: o filminho de abertura (papel no varal,','-- soluço da geladeira, porta, ovos, luva, carimbo). Tudo sintetizado por nós.','local marks: { [string]: { number } } = {']
L+=['\t%s = { %.3f, %.3f },'%(k,a,b) for k,(a,b) in j.items()]+['}','return { id = "rbxassetid://%s", marks = marks }'%i]
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Fita6.luau','w').write('\n'.join(L)+'\n')

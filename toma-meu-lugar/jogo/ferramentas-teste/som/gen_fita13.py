import json
S='/tmp/claude-0/s/139897283381/scratchpad/som/'; j=json.load(open(S+'sons_13.json')); i=json.load(open(S+'ids_som.json'))['bichos13']
L=['--!strict','-- GERADO por ferramentas-teste/som/sons13.py. Décima terceira fita: chamado, alegria e susto','-- da leva 7. Tudo sintetizado por nós.','local marks: { [string]: { number } } = {']
L+=['\t%s = { %.3f, %.3f },'%(k,a,b) for k,(a,b) in j.items()]+['}','return { id = "rbxassetid://%s", marks = marks }'%i]
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Fita13.luau','w').write('\n'.join(L)+'\n')

import json
S='/tmp/claude-0/s/139897283381/scratchpad/som/'; j=json.load(open(S+'sons_5.json')); i=json.load(open(S+'ids_som.json'))['usos5']
L=['--!strict','-- GERADO por ferramentas-teste/som/sons5.py. Quinta fita: um som para cada achado usado,','-- o tombo na casca, o espeto do abacaxi e a cesta. Tudo sintetizado por nós.','local marks: { [string]: { number } } = {']
L+=['\t%s = { %.3f, %.3f },'%(k,a,b) for k,(a,b) in j.items()]+['}','return { id = "rbxassetid://%s", marks = marks }'%i]
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Fita5.luau','w').write('\n'.join(L)+'\n')

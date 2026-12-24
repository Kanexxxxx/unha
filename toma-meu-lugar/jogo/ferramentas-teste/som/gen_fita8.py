import json
S='/tmp/claude-0/s/139897283381/scratchpad/som/'; j=json.load(open(S+'sons_8.json')); i=json.load(open(S+'ids_som.json'))['ovo8']
L=['--!strict','-- GERADO por ferramentas-teste/som/sons8.py. Oitava fita: o ovo antes de abrir (batida, quique, rolada, pião,','-- soluço, sopro, lamparina, rachadura, estouro) e a roda da sorte. Tudo sintetizado por nós.','local marks: { [string]: { number } } = {']
L+=['\t%s = { %.3f, %.3f },'%(k,a,b) for k,(a,b) in j.items()]+['}','return { id = "rbxassetid://%s", marks = marks }'%i]
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Fita8.luau','w').write('\n'.join(L)+'\n')

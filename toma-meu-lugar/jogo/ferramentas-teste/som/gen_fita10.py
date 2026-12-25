import json
S='/tmp/claude-0/s/139897283381/scratchpad/som/'; j=json.load(open(S+'sons_10.json')); i=json.load(open(S+'ids_som.json'))['gruta10']
L=['--!strict','-- GERADO por ferramentas-teste/som/sons10.py. Décima fita: a Gruta do Eco (soco que reverbera, resposta do túnel,','-- cristal, morcegos, pingo, ovo de pedra). Tudo sintetizado por nós.','local marks: { [string]: { number } } = {']
L+=['\t%s = { %.3f, %.3f },'%(k,a,b) for k,(a,b) in j.items()]+['}','return { id = "rbxassetid://%s", marks = marks }'%i]
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Fita10.luau','w').write('\n'.join(L)+'\n')

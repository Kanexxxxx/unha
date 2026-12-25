import json
S='/tmp/claude-0/s/139897283381/scratchpad/som/'; j=json.load(open(S+'sons.json')); i=json.load(open(S+'ids_som.json'))['efeitos']
L=['--!strict','-- GERADO por ferramentas-teste/som/gen_fita.py. Não editar à mão.','-- Todos os efeitos do jogo moram num áudio só, feito do zero por nós (nada gravado, nada copiado).','-- Cada nome aponta o trecho {começo, fim} em segundos.','local marks: { [string]: { number } } = {']
L+=['\t%s = { %.3f, %.3f },'%(k,a,b) for k,(a,b) in j.items()]+['}','return { id = "rbxassetid://%s", marks = marks }'%i]
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Fita.luau','w').write('\n'.join(L)+'\n')

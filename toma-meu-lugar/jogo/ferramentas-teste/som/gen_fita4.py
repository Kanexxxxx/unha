import json
S='/tmp/claude-0/s/139897283381/scratchpad/som/'; j=json.load(open(S+'sons_4.json')); i=json.load(open(S+'ids_som.json'))['nasce4']
L=['--!strict','-- GERADO por ferramentas-teste/som/sons4.py. Quarta fita: o filme de nascimento dos superiores (coração, sucção,','-- impacto, um som de abertura por bicho) e o livro de dobradura dos outros. Tudo sintetizado por nós.','local marks: { [string]: { number } } = {']
L+=['\t%s = { %.3f, %.3f },'%(k,a,b) for k,(a,b) in j.items()]+['}','return { id = "rbxassetid://%s", marks = marks }'%i]
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Fita4.luau','w').write('\n'.join(L)+'\n')

# Gera shared/Documentos.luau: a imagem do papel de cada bicho e onde o jogo escreve em cima dela.
import json
ids=json.load(open('ids_img.json')); sl=json.load(open('../render/docs/slots.json'))
R={'osw':'Oswald','bun':'LuckiestGuy','lob':'Kalam','abr':'Merriweather','alf':'LuckiestGuy','ult':'Merriweather','lim':'Oswald','rye':'Merriweather','mao':'PatrickHand','kal':'Kalam','cav':'Kalam','maq':'SpecialElite','pin':'PermanentMarker','pac':'Kalam','vt':'Inconsolata','cre':'Creepster','got':'GrenzeGotisch','che':'FredokaOne','giz':'PatrickHand','cin':'Balthazar','ban':'Bangers','luc':'LuckiestGuy','mon':'Montserrat'}
L=['--!strict','-- GERADO por ferramentas-teste/documentos (gen_docs.py). O documento de cada Treco: um objeto diferente para cada um.',
'-- A folha tem 640 x 600. x, y, w, h = espaço que o jogo preenche na hora; t = tamanho da letra; r = giro; a = alinhamento.','',
'export type Vao = { x: number, y: number, w: number, h: number, t: number, f: string, c: string, r: number, a: string }',
'export type Papel = { img: string, tinta: string, hora: Vao, dono: Vao, renda: Vao, selo: Vao }','',
'local D: { [string]: Papel } = {']
# carimbo que cobria texto (tests/carimbos.luau): quanto cada um anda
for k,(dx,dy) in {'tamandua':(0,9),'tucano':(0,10),'mandacaru':(0,6),'mariposa':(0,17),'feijoada':(0,13),'lua':(0,8),'mapinguari':(18,0),'picole':(0,-22)}.items(): sl[k]['selo']['x']+=dx; sl[k]['selo']['y']+=dy
for k in sorted(sl):
    q=sl[k]; i=ids.get('doc2_'+k) or ids.get('doc_'+k)
    if not i: print('sem imagem',k); continue
    v=lambda n: '%s = { x = %d, y = %d, w = %d, h = %d, t = %d, f = "%s", c = "%s", r = %g, a = "%s" }'%(n,q[n]['x'],q[n]['y'],q[n]['w'],q[n]['h'],q[n]['t'],R[q[n]['f']],(q[n]['cor'] or q['tinta']).lstrip('#').replace('fff','ffffff') if len((q[n]['cor'] or q['tinta']))==4 else (q[n]['cor'] or q['tinta']).lstrip('#'),q[n]['rot'],q[n]['al'])
    L.append('\t%s = { img = "rbxassetid://%s", tinta = "%s", %s },'%(k,i,q['tinta'].lstrip('#'),', '.join(v(n) for n in ('hora','dono','renda','selo'))))
L+=['}','','return D','']
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Documentos.luau','w').write('\n'.join(L))
P='../render/imgs.json'; m=json.load(open(P))
for k,v in ids.items():
    if k.startswith('doc_'): m[str(v)]=k+'.png'
    if k.startswith('doc2_'): m[str(v)]='../../render/docs/out/doc_'+k[5:]+'.png'
json.dump(m,open(P,'w')); print(len(L)-11)

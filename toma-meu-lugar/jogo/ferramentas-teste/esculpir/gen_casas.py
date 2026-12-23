# medidas das casas (out/medidas_*.json) -> src/server/World/CasasMedidas.luau
import json
L = ['--!strict', '-- GERADO por ferramentas-teste/esculpir/gen_casas.py: raio livre (em unidades da escultura) a cada 1/28 de volta.', '-- dentro = até a parede ou o móvel; porao = idem, embaixo; fora = onde a casca começa.', 'export type Medida = { dentro: { number }, porao: { number }, fora: { number } }', 'return {']
for n in ('jaca', 'peixe', 'iglu', 'chapeu', 'bule'):
    m = json.load(open('out/medidas_%s.json' % n)); L.append('\t%s = { %s },' % (n, ', '.join('%s = { %s }' % (k, ', '.join('%g' % v for v in m[k])) for k in ('dentro', 'porao', 'fora'))))
L += ['} :: { [string]: Medida }', '']; open('/home/user/unha/toma-meu-lugar/jogo/src/server/World/CasasMedidas.luau', 'w').write('\n'.join(L))

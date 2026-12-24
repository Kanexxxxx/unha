# mede só os olhos da cabeça dos moradores (sem esculpir a malha) -> shared/OlhosGente.luau
import sys, json, numpy as np
from gente import *
from base4 import C
S_n = lambda H, Q: H.normal(Q) * H.sdf(Q)[:, None]
L = ['--!strict', '-- GERADO por ferramentas-teste/esculpir/olhos_gente.py: olhos dos moradores (tamanho 1, cara para -Z).',
     'export type Olho = { p: Vector3, n: Vector3, w: number, h: number, c: Color3 }', 'local olhos: { [string]: { Olho } } = {']
v = lambda a: 'Vector3.new(%s)' % ', '.join('%.3f' % x for x in a)
for nm in sorted(k for k in C if k.startswith('npc_')):
    H = C[nm]()['Head']; r = []
    for p, n, d, sq in H.olhos[:2]:
        if d < .05: continue
        R = frame(n); Q = np.stack([p + R[:, 0] * d * a + R[:, 1] * d * e for a, e in ((.72, 0), (-.72, 0), (0, -.7), (.55, -.5), (-.55, -.5))]); Q = Q - S_n(H, Q)
        c = np.median(H.color(Q), axis=0) * .93; r.append('{ p = %s, n = %s, w = %.3f, h = %.3f, c = Color3.new(%s) }' % (v(p), v(n), d * .43, d * .5 * sq, ', '.join('%.3f' % x for x in c)))
    L.append('\t%s = { %s },' % (nm[4:], ', '.join(r)))
L += ['}', '', 'return olhos', '']
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/OlhosGente.luau', 'w').write('\n'.join(L)); print('\n'.join(L)[:900])

# Acha os olhos de cada personagem na própria escultura (para a pálpebra piscar no lugar certo).
# Uso: python3 olhos.py  -> src/shared/Olhos.luau
import sys, numpy as np, json, os
os.environ['OPENBLAS_NUM_THREADS'] = '1'
import chars, copy
C1 = dict(chars.C)
import chars2; C2 = dict(chars2.C); chars2.C.clear()
import chars3; C3 = dict(chars3.C)
from sculpt import frame
REC = []
def wrap(mod):
    old = mod.eye
    def eye(S, p, n, d, squash=1.0, happy=False, **o):
        if not happy: REC.append((S, np.array(p), np.array(n), d, squash))
        return old(S, p, n, d, squash=squash, happy=happy, **o)
    mod.eye = eye
for m in (chars, chars2, chars3): wrap(m)
FONT = {}
for C in (C1, C2, C3): FONT.update(C)
L = ['--!strict', '-- GERADO por ferramentas-teste/esculpir/olhos.py. Onde ficam os olhos de cada Treco, para a pálpebra', '-- piscar, a pupila seguir e a lágrima cair do lugar certo.', '-- p = centro, n = para onde o olho olha, w/h = metade da largura/altura, c = cor da pele em volta.', '', 'export type Olho = { p: Vector3, n: Vector3, w: number, h: number, c: Color3 }', 'local O: { [string]: { Olho } } = {']
v = lambda a: 'Vector3.new(%s)' % ', '.join('%.3f' % x for x in a)
FL = open('../../../../../../dev/null') if False else None
for nm, fn in FONT.items():
    REC.clear()
    try: fn()
    except Exception as e: print('!!', nm, e); continue
    if nm == 'gatochoque':
        r = C3[nm]; S = r(); S = S['body'] if isinstance(S, dict) else S
        for sx in (1, -1): p, n = chars3.Fz(S, -sx * .6, 3.2); REC.append((S, p, n, 1.12, 1.0))
        REC[:] = REC[-2:]
    it = []
    for S, p, n, d, sq in REC:
        R = frame(n); Q = np.stack([p + R[:, 0] * d * a + R[:, 1] * d * b for a, b in ((.62, 0), (-.62, 0), (0, -.66), (.5, -.45), (-.5, -.45))])
        N = S.normal(Q); Q = Q - N * S.sdf(Q)[:, None]; col = np.median(S.color(Q), axis=0) * .93
        it.append('{ p = %s, n = %s, w = %.3f, h = %.3f, c = Color3.new(%s) }' % (v(p), v(n), d * .43, d * .5 * sq, ', '.join('%.3f' % x for x in col)))
    print(nm, len(it)); L.append('\t%s = { %s },' % (nm, ', '.join(it)))
L += ['}', '', 'return O', '']
open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Olhos.luau', 'w').write('\n'.join(L))

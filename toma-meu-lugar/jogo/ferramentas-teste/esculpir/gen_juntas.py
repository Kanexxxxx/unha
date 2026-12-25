# Depois de vivos.py: shared/Juntas.luau, e a parte dos bichos em TrecoMeshIds e Poros.  python3 gen_juntas.py
import json, glob, re, os, numpy as np, trimesh
from scipy.spatial import cKDTree
src = '/home/user/unha/toma-meu-lugar/jogo/src/'
def v(a, n=3): return 'Vector3.new(%s)' % ', '.join(('%.' + str(n) + 'f') % (round(x, n) + 0) for x in a)
I = {os.path.basename(f)[5:-5]: json.load(open(f)) for f in sorted(glob.glob('vivo/info_*.json'))}
full = {}
for f in glob.glob('out/info_*.json'): full.update(json.load(open(f)))
L = ['--!strict', '-- GERADO por ferramentas-teste/esculpir/gen_juntas.py. Os pedaços que mexem em cada bicho (tamanho 1, cara para -Z).',
     '-- hub = onde dobra; j = o jeito (client/Lib/Jeitos); pai = número da peça que o carrega (0 = corpo).',
     '-- olho = em que peça está cada olho; cab = peça onde vai o chapéu; tam = tamanho do bicho inteiro.',
     'export type Peca = { n: string, j: string, pai: number, hub: Vector3, lado: number, a: number?, b: number?, d: number? }',
     'export type Bicho = { tam: Vector3, olho: { number }, cab: number, pecas: { Peca } }', 'local J: { [string]: Bicho } = {}']
P = ['--!strict', '-- GERADO por ferramentas-teste/esculpir/gen_juntas.py. Pontos da pele de onde a aura brota em cada bicho.',
     '-- Sete números por ponto: peça (0 = corpo), posição dividida pelo tamanho da peça (de -0.5 a 0.5) e para onde a pele aponta.', 'local P: { [string]: { number } } = {']
G = np.array([-1, 1, -1]); NAO = {'roda', 'spin', 'valve', 'swirl', 'pinga', 'tontas', 'parasol', 'lingua', 'espia', 'boia', 'elitro', 'coruja', 'pulsa', 'papo', 'bigode', 'pe', 'rosto'}
velho = json.load(open('poros_velho.json'))
ordem = {}
for id, d in I.items():
    f = d['ficha']; o = []
    for n in f:
        if f[n]['lado'] == 0 and n[-1] in 'LR' and n[-2].islower(): f[n]['lado'] = 1 if n[-1] == 'L' else -1
    def poe(n):
        if n in o: return
        if f[n]['pai'] != 'Corpo': poe(f[n]['pai'])
        o.append(n)
    for n in f: poe(n)
    ordem[id] = o; idx = lambda n: o.index(n) + 1 if n in o else 0
    b = full[id]; tam = np.array(b['max']) - np.array(b['min']); cab = 'Head' if 'Head' in o else 'Cabine' if 'Cabine' in o else 'Corpo'
    q = ['{ n = "%s", j = "%s", pai = %d, hub = %s, lado = %d%s }' % (n, f[n]['jeito'], idx(f[n]['pai']), v(f[n]['hub'], 2), f[n]['lado'], ''.join(', %s = %g' % (k, f[n][k]) for k in 'abd' if k in f[n])) for n in o]
    L.append('J.%s = { tam = %s, olho = { %s }, cab = %d, pecas = {\n\t%s,\n} }' % (id, v(tam, 2), ', '.join(str(idx(x)) for x in d['face']), idx(cab), ',\n\t'.join(q)))
    # poros: o mesmo ponto de antes, agora preso na peça que está ali
    ks = [n for n in ['Corpo'] + o if n == 'Corpo' or f[n]['jeito'] not in NAO]; T = {}
    for n in ks:
        m = trimesh.load('vivo/p/%s.glb' % (id if n == 'Corpo' else id + '__' + n), force='mesh'); p, fi = trimesh.sample.sample_surface(m, 2500, seed=1); T[n] = (cKDTree(p), p, m.face_normals[fi])
    c = (np.array(b['max']) + np.array(b['min'])) / 2; nums = []
    for k in range(0, len(velho.get(id, [])), 6):
        w = np.array(velho[id][k:k + 6]); at = w[:3] * G * tam + c; n = min(ks, key=lambda n: T[n][0].query(at)[0]); _, j = T[n][0].query(at); at = T[n][1][j]
        pb = d['pecas'][n]; mn, mx = np.array(pb['min']), np.array(pb['max']); r = (at - (mn + mx) / 2) / (mx - mn) * G; nums += [idx(n), *(round(float(x), 2) + 0 for x in r), *(round(float(x), 2) + 0 for x in w[3:])]
    if nums: P.append('\t%s = { %s },' % (id, ', '.join('%g' % x for x in nums)))
L += ['return J', '']; P += ['}', 'return P', '']
# o verificador de tipos não aguenta uma tabela só com todos: divide em folhas de 30
cab, corpo = L[:next(k for k, x in enumerate(L) if x.startswith('J.'))], [x for x in L if x.startswith('J.')]
nf = -(-len(corpo) // 30); tipo = [x for x in cab if x.startswith('export type')]; com = [x for x in cab if x.startswith('--')]
for f in range(nf): open(src + 'shared/Juntas%d.luau' % (f + 1), 'w').write('\n'.join(['--!strict', '-- GERADO por ferramentas-teste/esculpir/gen_juntas.py. Folha %d de %d; quem junta é o Juntas.luau.' % (f + 1, nf)] + tipo + ['local J: { [string]: Bicho } = {}'] + corpo[f * 30:f * 30 + 30] + ['return J', '']))
open(src + 'shared/Juntas.luau', 'w').write('\n'.join(com + tipo + ['local J: { [string]: Bicho } = {}', 'for _, folha in { %s } do' % ', '.join('require(script.Parent.Juntas%d)' % (f + 1) for f in range(nf)), '\tfor id, b in folha do', '\t\tJ[id] = b', '\tend', 'end', 'return J', ''])); open(src + 'shared/Poros.luau', 'w').write('\n'.join(P))
print(len(I), 'bichos', sum(len(o) for o in ordem.values()), 'peças')

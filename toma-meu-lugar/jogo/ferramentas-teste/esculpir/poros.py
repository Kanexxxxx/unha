# De onde a aura brota em cada bicho: pontos da pele (fora do rosto, da sola e dos vãos), dos mais altos para os mais baixos.
# Uso: python3 poros.py -> poros_velho.json; DEPOIS python3 gen_juntas.py prende cada ponto na peça certa e escreve src/shared/Poros.luau.
# Este programa nunca escreve no jogo: escrever direto apagava o número da peça e quebrava o nascimento.
import re, json, glob, os, numpy as np, trimesh
from scipy.spatial import cKDTree
src = '/home/user/unha/toma-meu-lugar/jogo/src/'
eyes = {}; G = np.array([-1, 1, -1])  # a malha chega ao Roblox virada 180 graus em Y
for m in re.finditer(r'\n\t(\w+) = \{ (\{ p = .*) \},', open(src + 'shared/Olhos.luau').read()): eyes[m[1]] = [np.array([float(x) for x in q.split(',')]) for q in re.findall(r'p = Vector3.new\(([^)]*)\)', m[2])]
for f in glob.glob('out/olhos_*.json'): eyes[f[10:-5]] = [np.array(o['p']) for o in json.load(open(f))]
for m in re.finditer(r"\{ id = '?\"?(\w+)\"?", open(src + 'shared/Trecos.luau').read()): eyes.setdefault(m[1], [])
info = {}
for f in glob.glob('out/info_*.json'): info.update(json.load(open(f)))
D0 = {}
for k in sorted(eyes):
    if not os.path.exists('out/%s.glb' % k): continue
    m = trimesh.load('out/%s.glb' % k, force='mesh'); lo, hi = np.array(info[k]['min']), np.array(info[k]['max']); sz = hi - lo; c = (lo + hi) / 2; H = sz[1]
    np.random.seed(1); P, fi = trimesh.sample.sample_surface(m, 6000); N = m.face_normals[fi]; T = cKDTree(P); E = np.array(eyes[k][:2]); e = E.mean(0) if len(E) else np.array([0, H * .6, lo[2]])
    ok = (N[:, 1] > -.35) & (P[:, 1] > lo[1] + H * .1) & ~((N[:, 2] < -.55) & (np.abs(P[:, 0] - e[0]) < sz[0] * .36)) & ~((P[:, 2] < e[2] + .55) & (np.abs(P[:, 1] - e[1]) < 1.0) & (np.abs(P[:, 0] - e[0]) < 1.35)) & ~((P[:, 2] < e[2] + .25) & (P[:, 1] < e[1]))
    if k == 'boiuna': ok &= P[:, 2] > e[2] + 1.9  # cabeça erguida: a onda nasce da nuca, nunca na frente do rosto
    d = N * .55 + np.array([0, .8, 0]); d /= np.linalg.norm(d, axis=1)[:, None]
    for q in (.5, .9): ok &= T.query(P + d * q)[0] > q * .55  # há espaço livre para crescer
    I = np.flatnonzero(ok)
    if len(I) < 30: I = np.flatnonzero((N[:, 1] > .1) & (P[:, 2] > e[2] + .4))
    # crina: cerrada no alto e nas costas (as peças se encostam e viram uma coisa só); rala no resto do corpo
    h = (P[I, 1] - lo[1]) / H; crina = (h > .5) & ((N[I, 1] > .25) | (N[I, 2] > .3)); w = np.where(crina, 1.75, .8) * (.8 + .4 * h)
    s = [I[np.argmax(P[I, 1] + .35 * P[I, 2] - .3 * np.abs(P[I, 0]))]]; D = np.linalg.norm(P[I] - P[s[0]], axis=1)
    for _ in range(25): j = np.argmax(D * w); s.append(I[j]); D = np.minimum(D, np.linalg.norm(P[I] - P[I[j]], axis=1))
    D0[k] = [round(float(x), 2) for i in s for x in (*((P[i] - c) / sz * G), *(N[i] * G))]
json.dump(D0, open('poros_velho.json', 'w')); print(len(D0), 'bichos')
# Atenção: depois de gen_juntas.py, os bichos antigos devem manter a linha que já estava no jogo (só entram os novos).

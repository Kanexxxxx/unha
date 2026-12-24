# Véu ("ki"): peças finas que envolvem o corpo inteiro. Sem textura: o jogo pinta com a cor da aura e deixa meio transparente.
# Base em y=0, altura 1, frente (lado de fora) para +Z. python3 ki.py -> out/ki_*.glb
import numpy as np, trimesh, json
from trimesh.visual import ColorVisuals
pi = np.pi
def folha(w, cx, z, h=1., nv=26, nu=7, esp=.035, y0=0., arq=.55):  # w(v) meia largura, cx(v) eixo, z(v) para fora; arq = quanto abraça
    v = np.linspace(0, 1, nv); u = np.linspace(-1, 1, nu); P = []
    for lado in (1, -1):
        for a in v:
            for b in u:
                W = max(w(a), .0015); P.append((cx(a) + b * W, y0 + a * h, z(a) - arq * (b * W) ** 2 * 2 + lado * esp * np.sqrt(max(0, 1 - b * b)) * min(1, W * 6)))
    F = []; n = nv * nu; I = lambda s, i, j: s * n + i * nu + j
    for i in range(nv - 1):
        for j in range(nu - 1):
            a, b, c, d = I(0, i, j), I(0, i, j + 1), I(0, i + 1, j + 1), I(0, i + 1, j); F += [(a, b, c), (a, c, d)]
            a, b, c, d = I(1, i, j), I(1, i, j + 1), I(1, i + 1, j + 1), I(1, i + 1, j); F += [(a, c, b), (a, d, c)]
    m = trimesh.Trimesh(np.array(P), np.array(F), process=False); m.merge_vertices(); m.update_faces(m.nondegenerate_faces()); return m
def ling(L, A, b, k=.45, s=.5):  # labareda: barriga em baixo, S no corpo, ponta fina. b = barriga para fora
    return dict(w=lambda v: L * 1.12 * (np.sin(pi * min(1, max(0., v)) ** .66) ** .8) * (1 - v) ** .3, cx=lambda v: A * np.sin(v * 5.2 + s) * v, z=lambda v: b * np.sin(pi * v ** .7) - .3 * v ** 2 - .16 * (1 - v) ** 4)
def junta(*l): return trimesh.util.concatenate(l)
def desl(m, x=0, y=0, z=0, ry=0, rz=0, e=1):
    R = trimesh.transformations.euler_matrix(0, ry, rz); m = m.copy(); m.apply_scale(e); m.apply_transform(R); m.apply_translation((x, y, z)); return m
G = {}
G['chama1'] = lambda: junta(folha(**ling(.2, .13, .13)), desl(folha(**ling(.13, -.12, .1), h=.62), x=.17, y=.03), desl(folha(**ling(.1, .1, .1, s=2), h=.44), x=-.2, y=.05))
G['chama2'] = lambda: junta(folha(**ling(.17, -.17, .16, s=1.2)), desl(folha(**ling(.12, .14, .1), h=.74), x=-.15, y=.02), desl(folha(**ling(.07, -.1, .06, s=3), h=.3), x=.2, y=.22))
def onda():  # parede d'água que sobe e enrola para fora, com três dentes de espuma
    def um(L, A, H, x): return desl(folha(w=lambda v: L * (.25 + .75 * min(1, v / .22) ** .7) * (1 - .45 * v) * (1 - max(0, v - .86) / .14) ** .5, cx=lambda v: A * np.sin(v * 4), z=lambda v: .1 * np.sin(pi * v) + (.32 * max(0, v - .62) ** 1.2 / .38 ** 1.2 if v > .62 else 0), h=H, esp=.05), x=x)
    m = junta(um(.17, .05, 1., 0), um(.12, -.04, .8, .22), um(.11, .05, .7, -.21)); g = np.random.default_rng(2)
    for x, y, r in ((0, .99, .06), (.1, .95, .045), (-.1, .94, .04), (.24, .79, .05), (.33, .74, .035), (-.24, .69, .045), (.03, 1.08, .025), (-.31, .75, .022)): s = trimesh.creation.icosphere(2, r); s.apply_translation((x, y, .28)); m = junta(m, s)
    return m
G['onda'] = onda
def fita(voltas=.5, L=.05):  # serpentina que dá meia-volta no corpo: raio 1 no chão, sobe 1
    n = 40; V = []; F = []
    for i in range(n + 1):
        t = i / n; a = t * voltas * 2 * pi; w = L * np.sin(pi * t) ** .6 + .002; r = 1 - .18 * t; o = .05 * np.sin(t * 9)
        for q, s in ((-1, 1), (1, 1), (1, -1), (-1, -1)): V.append((np.cos(a) * (r + o + s * .012), t + q * w, np.sin(a) * (r + o + s * .012)))
    for i in range(n):
        for j in range(4): a, b = i * 4 + j, i * 4 + (j + 1) % 4; F += [(a, b, b + 4), (a, b + 4, a + 4)]
    m = trimesh.Trimesh(np.array(V), np.array(F)); m.fix_normals(); return m
G['fita'] = fita
def raio():  # descarga em zigue-zague com dois galhos
    def z(p, w0):
        p = np.array(p, float); L = []
        for i in range(len(p) - 1):
            a, b = p[i], p[i + 1]; d = (b - a) / np.linalg.norm(b - a); n = np.array([-d[1], d[0]]); wa, wb = w0 * (1 - i / (len(p) - 1)) + .004, w0 * (1 - (i + 1) / (len(p) - 1)) + .004; q = [a - n * wa - d * wa * .6, a + n * wa - d * wa * .6, b + n * wb + d * wb * .4, b - n * wb + d * wb * .4]
            V = [(x, y, s * .018) for s in (1, -1) for x, y in q]; L.append(trimesh.convex.convex_hull(np.array(V)))
        return L
    return junta(*z([(0, 0), (.09, .17), (-.05, .25), (.1, .46), (-.04, .53), (.07, .74), (-.02, .8), (.05, 1)], .05), *z([(.1, .46), (.22, .56), (.17, .6), (.3, .74)], .028), *z([(-.05, .25), (-.17, .37), (-.12, .4), (-.24, .52)], .026))
G['raio'] = raio
def cristal():  # agulha lapidada com duas filhas
    def c(h, r, k=6):
        a = np.arange(k) / k * 2 * pi; P = [(0, 0, 0), (0, h, 0)] + [(np.cos(q) * r * .7, h * .12, np.sin(q) * r * .7) for q in a] + [(np.cos(q) * r, h * .68, np.sin(q) * r) for q in a]; return trimesh.convex.convex_hull(np.array(P))
    return junta(c(1., .13), desl(c(.55, .08), x=.13, y=.04, rz=-.42), desl(c(.42, .07), x=-.12, y=.05, rz=.5))
G['cristal'] = cristal
def ramo():  # broto de folhas em arco
    m = [folha(w=lambda v: .022 * (1 - v) + .006, cx=lambda v: .1 * np.sin(v * 3), z=lambda v: .12 * np.sin(pi * v) - .2 * v ** 2, esp=.02, nu=5, nv=18)]
    for i, v in enumerate(np.linspace(.12, .93, 8)):
        s = 1 if i % 2 else -1; f = folha(w=lambda q: .075 * np.sin(pi * q ** .75) ** .8, cx=lambda q: .03 * np.sin(q * 3), z=lambda q: .05 * np.sin(pi * q), h=.3 - .012 * i, nv=12, nu=5, esp=.014); m.append(desl(f, x=.1 * np.sin(v * 3), y=v, z=.12 * np.sin(pi * v) - .2 * v * v, rz=-s * (1.0 - .35 * v)))
    m = junta(*m); m.apply_scale((1, 1 / m.bounds[1][1], 1)); return m
G['ramo'] = ramo
def fumo():  # fio de fumaça de desenho: sobe em S, afina e fecha em caracol; mais um fiapo do lado
    def um(P, L, esp=.03):
        n = len(P) - 1; d = np.gradient(P, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; N = np.c_[-d[:, 1], d[:, 0]]; V = []; F = []
        for i, (p, q) in enumerate(zip(P, N)):
            t = i / n; w = L * np.sin(np.pi * min(1, t * 1.02 + .0) ** .55) ** .7 * (1 - .55 * t) + .003; z = .1 * np.sin(np.pi * t)
            for k, e in ((-1, 0), (0, 1), (1, 0), (0, -1)): V.append((p[0] + q[0] * w * k, p[1] + q[1] * w * k, z + esp * e * min(1, w * 14)))
        for i in range(n):
            for j in range(4): a, b = i * 4 + j, i * 4 + (j + 1) % 4; F += [(a, b, b + 4), (a, b + 4, a + 4)]
        m = trimesh.Trimesh(np.array(V), np.array(F)); m.fix_normals(); return m
    def fio(lado, R0, volta):
        t = np.linspace(0, 1, 20); q = np.c_[.1 * np.sin(t * 5.6) * lado, t * .66]; a = np.linspace(pi, pi - volta * 2 * pi, 38); R = np.linspace(R0, R0 * .16, 38); c = q[-1] + (R0 * lado, 0); return np.vstack([q[:-1], np.c_[c[0] + np.cos(a) * R * lado, c[1] + np.sin(a) * R]])
    m = junta(um(fio(1, .19, 1.35), .085), desl(um(fio(-1, .12, 1.1) * .62, .055), x=-.07, y=.02, z=.05)); m.apply_translation((0, -m.bounds[0][1], 0)); m.apply_scale((1, 1 / m.bounds[1][1], 1)); return m
G['fumo'] = fumo
def anel():  # estouro no chão: coroa de línguas, raio 1
    m = []; n = 22
    for i in range(n): a = i / n * 2 * pi; h = .34 + .2 * ((i * 7) % 3) / 2; f = folha(w=lambda v: .17 * (1 - v) ** .7, cx=lambda v: .06 * np.sin(v * 4 + i), z=lambda v: .55 * v ** 1.6, h=h, nv=9, nu=5, esp=.02, arq=.3); m.append(desl(f, x=np.sin(a) * .92, z=np.cos(a) * .92, ry=a))
    return junta(*m)
G['anel'] = anel
def pedra():  # pedrisco que levanta do chão com a força
    g = np.random.default_rng(5); m = trimesh.convex.convex_hull(g.normal(size=(16, 3)) * (.34, .24, .3)); m.apply_translation((0, -m.bounds[0][1], 0)); m.apply_scale(1 / m.bounds[1][1]); return m
G['pedra'] = pedra
if __name__ == '__main__':
    info = {}
    for k, f in G.items():
        m = f(); m.visual = ColorVisuals(m, vertex_colors=np.full((len(m.vertices), 4), 255, np.uint8)); trimesh.repair.fix_normals(m, multibody=True); (m.unmerge_vertices() if k in ('pedra', 'cristal', 'raio') else None); vn = np.array(m.vertex_normals); assert np.isfinite(vn).all(), k; m = trimesh.Trimesh(m.vertices, m.faces, vertex_normals=vn, vertex_colors=np.full((len(m.vertices), 4), 255, np.uint8), process=False); assert (np.linalg.norm(m.vertex_normals, axis=1) > .5).all(), k; m.export('out/ki_%s.glb' % k, include_normals=True); info['ki_' + k] = dict(min=m.bounds[0].tolist(), max=m.bounds[1].tolist()); print(k, len(m.faces), np.round(m.bounds, 2).tolist())
    json.dump(info, open('out/info_ki.json', 'w'))

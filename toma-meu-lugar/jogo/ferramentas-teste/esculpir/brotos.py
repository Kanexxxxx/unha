# Brotos: as peças 3D da aura. Cada uma nasce na pele do bicho: base em (0,0,0), cresce para +Y (~3 de altura).
# Uso: python3 brotos.py fogo_1 fogo_2 fogo_b ...   (_1 e _2 = duas formas de broto, _b = o pedacinho que se solta)
from base4 import *
B = {}
def peca(nm):
    def d(fn): B[nm] = fn; return fn
    return d
def ruido(P, f, s): return np.sin(P[:, 0] * f + s) * np.cos(P[:, 2] * f * 1.3 + s * 2) + .6 * np.sin(ang(P) * 5 + P[:, 1] * 2.4 + s)
def faixas(S, cores, cortes, amp=.22, s=0.):  # tinta em degraus, com a divisa em língua de fogo
    for c, y in zip(cores, cortes): S.paint(lambda P, y=y: P[:, 1] - y - amp * ruido(P, 3.2, s) - .28 * np.abs(((ang(P) * 5 / TAU) % 1) * 2 - 1), c, soft=.02)
FOGO = {  # ponta, meio, base, miolo
    'fogo': ('d8281a', 'ff6a14', 'ffb01e', 'fff2a8'), 'fatuo': ('1240b8', '1e8af0', '4ad8ff', 'e4ffff'), 'maldito': ('2a0a4a', '6a1ec0', 'c04aff', 'ffd0ff'),
    'peconha': ('145a1e', '3aa81e', '9ae81e', 'f4ffa0'), 'sangue': ('3a0410', '9a0a1e', 'e8282e', 'ff9a7a'), 'noite': ('0c1036', '1e2a78', '3a4ab8', '8aa0ff') }
def estrela(S, c, r, col='ffe27a'):
    c = V(*c); S.paint(lambda P: np.maximum(np.linalg.norm(P - c, axis=1) - r * 1.6, np.minimum(np.abs(P[:, 1] - c[1]) * 2.4 + np.hypot(P[:, 0] - c[0], P[:, 2] - c[2]), np.abs(P[:, 1] - c[1]) + 2.4 * np.hypot(P[:, 0] - c[0], P[:, 2] - c[2])) - r), col)
def lingua(S, pts, r0, c, k=.12):  # labareda: gorda embaixo, barriga, ponta fina e torta
    p = curva(pts, 7); n = len(p) - 1; r = lambda t: r0 * (1 - t) ** .75 * (.8 + .75 * np.sin(np.pi * min(1, t * 1.5)) * (1 - t)) + .02
    for i in range(n): S.cap(p[i], p[i + 1], r(i / n), c, rb=r((i + 1) / n), k=k)
for t, (c1, c2, c3, c4) in FOGO.items():
    def f1(t=t, c1=c1, c2=c2, c3=c3, c4=c4):
        S = Sculpt('x'); lingua(S, [(0, 0, 0), (.1, .7, 0), (-.16, 1.5, .08), (.12, 2.3, 0), (.42, 3.0, -.05)], .62, c1); lingua(S, [(.2, .1, .1), (.55, .7, .1), (.5, 1.3, .1), (.78, 1.85, .05)], .4, c1); lingua(S, [(-.2, .1, -.05), (-.55, .55, 0), (-.62, 1.05, .0), (-.45, 1.5, -.1)], .36, c1)
        faixas(S, (c2, c3, c4), (1.75, 1.0, .35), s=1.); 
        if t == 'noite': [estrela(S, surface_point(S, (np.cos(a) * 3, y, np.sin(a) * 3), (-np.cos(a), 0, -np.sin(a)))[0], q) for a, y, q in ((-1.4, .7, .2), (.6, 1.1, .17), (2.4, .6, .2), (3.6, 1.4, .17), (-1.2, 1.9, .13))]
        return S
    def f2(t=t, c1=c1, c2=c2, c3=c3, c4=c4):
        S = Sculpt('x'); lingua(S, [(0, 0, 0), (-.18, .6, .05), (.22, 1.3, 0), (0, 2.0, 0), (-.55, 2.75, .1), (-.35, 3.05, .1)], .55, c1); lingua(S, [(-.1, .2, 0), (-.6, .8, .1), (-.95, 1.2, .1)], .3, c1); faixas(S, (c2, c3, c4), (1.6, .9, .28), s=4.)
        if t == 'noite': [estrela(S, surface_point(S, (np.cos(a) * 3, y, np.sin(a) * 3), (-np.cos(a), 0, -np.sin(a)))[0], q) for a, y, q in ((-1.5, .8, .2), (1.2, .7, .18), (3.0, 1.3, .18))]
        return S
    def fb(t=t, c1=c1, c2=c2, c3=c3, c4=c4):
        S = Sculpt('x')
        if t == 'noite': [S.add(lambda P, a=a: np.maximum(d_cone(P, V(0, 1.2, 0), V(np.cos(a) * 1.05, 1.2 + np.sin(a) * 1.05, 0), .42, .05), np.abs(P[:, 2]) - .2), 'ffd85a', .06) for a in np.pi / 2 + np.arange(5) * TAU / 5]; S.paint(lambda P: np.linalg.norm(P - V(-.1, 1.3, -.2), axis=1) - .4, 'fff6c0', soft=.2); return S
        if t == 'sangue': S.ell((0, .7, 0), (.62, .62, .62), c2, k=0); cone(S, (0, .9, 0), (0, 2.1, 0), .5, c2, k=.15); S.paint(lambda P: np.linalg.norm(P - V(-.25, .85, -.5), axis=1) - .22, c4, soft=.05); return S
        lingua(S, [(0, .1, 0), (.12, .7, 0), (-.1, 1.4, 0), (.25, 2.0, 0)], .55, c1); faixas(S, (c2, c3, c4), (1.2, .75, .3), s=2.); return S
    B[t + '_1'] = f1; B[t + '_2'] = f2; B[t + '_b'] = fb

def espiral(c, r0, a0, voltas, n=22, s=1):  # caracol no plano XY que fecha
    return [V(c[0] + s * np.cos(a0 + i / n * voltas * TAU) * r0 * (1 - .82 * i / n), c[1] + np.sin(a0 + i / n * voltas * TAU) * r0 * (1 - .82 * i / n), c[2]) for i in range(n + 1)]
def fio(S, p, r, col, k=.03):
    n = len(p) - 1
    for i in range(n): S.cap(p[i], p[i + 1], r(i / n), col, rb=r((i + 1) / n), k=k)
@peca('sombra_1')
def _():
    S = Sculpt('x'); p = curva([(0, 0, 0), (.25, .7, 0), (-.2, 1.4, 0), (-.25, 1.95, 0)], 5) + espiral((.32, 2.15, 0), .6, np.pi, .95, s=1)[1:]; fio(S, p, lambda t: .5 * (1 - t) ** .6 + .1, '1a1222', k=.06)
    S.ell((.35, .3, .1), (.42, .36, .4), '1a1222', k=.2); S.ell((-.35, .35, -.05), (.4, .4, .38), '1a1222', k=.2); S.paint(lambda P: P[:, 1] - 1.3 - .3 * ruido(P, 3, 1), '34204a', soft=.5); S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 1] * 4.2 + ang(P) * 1.0)) - .16, P[:, 1] * -1 + .3) , '7a4ab0', soft=.06); return S
@peca('sombra_2')
def _():
    S = Sculpt('x'); [S.ell(c, (r, r * .95, r), '1a1222', k=.16) for c, r in (((0, .5, 0), .72), ((-.5, 1.0, .1), .5), ((.5, 1.15, 0), .56), ((.0, 1.7, 0), .52), ((-.25, 2.25, 0), .36))]; fio(S, espiral((-.05, 2.55, 0), .38, -np.pi / 2 - .6, .8, 16), lambda t: .2 * (1 - t) + .06, '1a1222', k=.05)
    S.paint(lambda P: P[:, 1] - .9 - .3 * ruido(P, 3, 2), '34204a', soft=.5)
    for a, y in ((-np.pi / 2, .62), (np.pi / 2, .8), (.2, 1.2)):  # olhos no escuro
        for q in (-.2, .2): p, n = surface_point(S, (np.cos(a + q) * 4, y, np.sin(a + q) * 4), (-np.cos(a + q), 0, -np.sin(a + q))); R = frame(n) @ rotm(rz=np.sign(q) * -.45); S.paint(lambda P, p=p, R=R: np.maximum(d_ell(P, p, V(.19, .13, .3), R), ((P - p) @ R)[:, 1] - .05), 'ff2a2a'); S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .05, 'ffe0a0')
    return S
@peca('sombra_b')
def _():
    S = Sculpt('x'); fio(S, espiral((0, 1, 0), .8, -np.pi / 2, 1.1), lambda t: .34 * (1 - t) + .12, '241830', k=.06); S.paint(lambda P: P[:, 1] - .7, '4a2a6a', soft=.5); return S

AG = ('1458c8', '2a8af0', '7ad0ff', 'f4fdff')
def espuma(S, c, r, n, seed=1):
    g = np.random.default_rng(seed); c = V(*c)
    for i in range(n): d = g.normal(size=3); d /= np.linalg.norm(d); q = r * g.uniform(.35, .6); S.ell(tuple(c + d * r * .75), (q, q, q), AG[3], k=.04)
@peca('agua_1')
def _():  # onda-tentáculo com crista
    S = Sculpt('x'); p = curva([(0, 0, 0), (-.15, .8, 0), (-.05, 1.6, 0), (.35, 2.3, 0)], 6) + espiral((.75, 1.95, 0), .62, 2.3, .62, 14, s=1)[::1]; p = p[:-15] + [V(.75 + np.cos(a) * r, 2.0 + np.sin(a) * r, 0) for a, r in zip(np.linspace(2.4, -1.6, 12), np.linspace(.62, .34, 12))]
    fio(S, p, lambda t: .56 * (1 - t) ** .55 + .09, AG[1], k=.05); S.paint(lambda P: np.sin(ang(P) * 3 + P[:, 1] * 3.2) - .55, AG[2], soft=.1); S.paint(lambda P: -np.sin(ang(P) * 3 + P[:, 1] * 3.2) - .72, AG[0], soft=.15); espuma(S, p[-1], .26, 7); espuma(S, (0, .12, 0), .6, 9, 3); return S
@peca('agua_2')
def _():  # esguicho em coroa
    S = Sculpt('x'); S.ell((0, .15, 0), (.7, .35, .7), AG[1], k=0)
    for i in range(6): a = i / 6 * TAU; h = 1.7 + .7 * (i % 2); q = V(np.cos(a), 0, np.sin(a)); fio(S, curva([q * .3, q * .5 + V(0, h * .5, 0), q * .8 + V(0, h, 0)], 5), lambda t: .26 * (1 - t) + .07, AG[1], k=.08); S.ell(tuple(q * .84 + V(0, h + .1, 0)), (.17, .2, .17), AG[2], k=.05)
    S.paint(lambda P: np.sin(P[:, 1] * 6 + ang(P) * 6) - .5, AG[2], soft=.1); espuma(S, (0, .15, 0), .75, 12, 5); return S
@peca('agua_b')
def _():
    S = Sculpt('x'); S.ell((0, .65, 0), (.6, .6, .6), AG[1], k=0); cone(S, (0, .85, 0), (0, 2.0, 0), .5, AG[1], k=.15); S.paint(lambda P: np.linalg.norm(P - V(-.25, .8, -.5), axis=1) - .24, AG[3], soft=.04); S.paint(lambda P: np.linalg.norm(P - V(.2, .4, -.55), axis=1) - .3, AG[2], soft=.2); return S

VE = ('9ab8d8', 'dcecfa', 'ffffff')
def fita(S, p, w, esp, col, k=.02):  # fita chata, larga em Z
    n = len(p) - 1
    for i in range(n):
        t = (i + .5) / n; m = (p[i] + p[i + 1]) / 2; d = p[i + 1] - p[i]; L = np.linalg.norm(d); a = np.arctan2(d[1], d[0]); S.rbox(tuple(m), (L / 2 + .05, esp, w(t)), min(esp, .05), col, k=k, R=rotm(rz=a))
@peca('vento_1')
def _():
    S = Sculpt('x'); p = curva([(0, 0, 0), (-.35, .6, 0), (-.3, 1.4, 0), (.1, 2.1, 0)], 5)[:-1] + [V(.5 + np.cos(a) * r, 2.2 + np.sin(a) * r, 0) for a, r in zip(np.linspace(3.0, -4.2, 22), np.linspace(.62, .16, 22))]; fita(S, p, lambda t: .42 * (1 - t) ** .5 + .08, .075, VE[1]); S.paint(lambda P: np.abs(P[:, 2]) * -1 + .22, VE[2], soft=.08); S.paint(lambda P: np.abs(np.abs(P[:, 2]) - .1) - .025, VE[0]); return S
@peca('vento_2')
def _():
    S = Sculpt('x')
    for z, h, f in ((-.35, 2.5, 1), (.3, 1.8, -1), (0, 3.0, -1)): p = curva([(0, 0, z * .5), (f * .4, h * .3, z), (-f * .15, h * .6, z), (f * .25, h * .85, z)], 5)[:-1] + [V(f * (.5 + np.cos(a) * r), h * .9 + np.sin(a) * r, z) for a, r in zip(np.linspace(3.0, -3.2, 14), np.linspace(.36, .12, 14))]; fio(S, p, lambda t: .15 * (1 - t) + .045, VE[1] if z else VE[2], k=.02)
    return S
@peca('vento_b')
def _():
    S = Sculpt('x'); R = rotm(rz=.5); S.add(lambda P: np.maximum(np.maximum(np.linalg.norm((P - V(.55, 1, 0)) * [1, .8, 1], axis=1) - 1.15, np.linalg.norm((P - V(-.55, 1, 0)) * [1, .8, 1], axis=1) - 1.15), np.abs(P[:, 2] - .12 * np.sin(P[:, 1] * 2)) - .07), 'd8743a', 0); S.paint(lambda P: np.abs(P[:, 0]) - .05, '8a3a1a'); S.paint(lambda P: np.maximum(np.abs(((P[:, 1] - np.abs(P[:, 0]) * .8) % .42) - .21) - .03, .06 - np.abs(P[:, 0])), 'a8501e'); return S

def coracao(S, c, r, col, k=0., R=None):
    c = V(*c)
    for s in (1, -1): S.ell(tuple(c + (V(s * .42, .3, 0) if R is None else R @ V(s * .42, .3, 0)) * r), (.56 * r, .54 * r, .42 * r), col, k=k if s == 1 else .1 * r)
    a = lambda u: c + (u if R is None else R @ u) * r
    for s in (1, -1): S.cap(tuple(a(V(s * .4, .22, 0))), tuple(a(V(0, -.75, 0))), .5 * r, col, rb=.1 * r, k=.1 * r)
def brilhos(S, c, r): S.paint(lambda P: np.linalg.norm((P - V(*c)) * [1, 1, .3], axis=1) - r, 'fff0f6', soft=.04)
@peca('encanto_1')
def _():
    S = Sculpt('x'); p = curva([(0, 0, 0), (.45, .6, .1), (-.4, 1.25, 0), (.25, 1.8, -.05), (0, 2.1, 0)], 7); fita(S, p, lambda t: .3 - .12 * t, .08, 'e8488a'); S.paint(lambda P: np.abs(np.abs(P[:, 2]) - .17) - .03, 'ffd0e4'); coracao(S, (0, 2.65, 0), .72, 'ff4a7e', k=.05); brilhos(S, (-.32, 2.98, -.25), .13); brilhos(S, (.32, 2.98, .25), .13); return S
@peca('encanto_2')
def _():
    S = Sculpt('x')
    for (x, z), h, r, c in (((-.5, 0), 1.5, .5, 'ff7eb0'), ((.5, .15), 1.9, .56, 'ff4a7e'), ((0, -.2), 2.5, .62, 'e8286a')): fio(S, curva([(0, 0, 0), (x * .3, h * .5, z), (x, h - .4 * r, z)], 5), lambda t: .1, '7ac04a', k=.04); coracao(S, (x, h, z), r, c, k=.02); brilhos(S, (x - .3 * r, h + .42 * r, z - .4 * r), .1); brilhos(S, (x + .3 * r, h + .42 * r, z + .4 * r), .1)
    return S
@peca('encanto_b')
def _(): S = Sculpt('x'); coracao(S, (0, .8, 0), 1.0, 'ff4a7e'); brilhos(S, (-.42, 1.25, -.35), .17); brilhos(S, (.42, 1.25, .35), .17); return S

def folha(S, a, d, L, w, col, k=.03, up=V(0, 0, 1)):
    a = V(*a); d = V(*d); d = d / np.linalg.norm(d); x = np.cross(d, up); x /= np.linalg.norm(x); R = np.stack([x, d, np.cross(x, d)], 1); c = a + d * L * .55
    S.add(lambda P: np.maximum(np.maximum(np.linalg.norm((P - c) @ R * [1, w / L * 2, 1] - V(w * .55, 0, 0), axis=1) - w * 1.05, np.linalg.norm((P - c) @ R * [1, w / L * 2, 1] + V(w * .55, 0, 0), axis=1) - w * 1.05), np.abs(((P - c) @ R)[:, 2]) - .06), col, k); S.paint(lambda P: np.maximum(np.maximum(np.abs(((P - c) @ R)[:, 0]) - .035, np.abs(((P - c) @ R)[:, 1]) - L * .5), np.abs(((P - c) @ R)[:, 2]) - .1), 'c8f07a')
@peca('mata_1')
def _():  # cipó que se enrola na ponta
    S = Sculpt('x'); p = curva([(0, 0, 0), (.4, .6, .1), (-.3, 1.3, -.1), (.1, 2.0, .05)], 6)[:-1] + [V(.42 + np.cos(a) * r, 2.2 + np.sin(a) * r, .05) for a, r in zip(np.linspace(3.2, -3.4, 18), np.linspace(.4, .1, 18))]; fio(S, p, lambda t: .17 * (1 - t) + .06, '7a4a26', k=.03)
    for i, (d, c) in enumerate((((1, .4, .3), '4ab83a'), ((-1, .5, -.2), '2f8a3a'), ((1, .3, -.4), '3aa03a'), ((-1, .4, .4), '5ac84a'), ((.9, .7, 0), '2f8a3a'), ((-.9, .8, 0), '4ab83a'))): folha(S, p[2 + i * 3], d, .95 - .06 * i, .34, c)
    return S
@peca('mata_2')
def _():  # broto de samambaia
    S = Sculpt('x')
    for a, h in ((.2, 2.5), (2.3, 1.9), (4.4, 2.1)):
        q = V(np.cos(a), 0, np.sin(a)); p = curva([(0, 0, 0), q * .25 + V(0, h * .45, 0), q * .75 + V(0, h * .85, 0), q * 1.35 + V(0, h * .92, 0)], 5); fio(S, p, lambda t: .08 * (1 - t) + .03, '2f7a2a', k=.02); s = np.cross(q, V(0, 1, 0))
        for i in range(3, len(p) - 1): L = .5 * np.sin(np.pi * (i - 1) / len(p)) + .1; [S.cap(p[i], p[i] + s * e * L + V(0, -.06, 0), .1, ['4ab83a', '6ad04a'][i % 2], rb=.035, k=.02) for e in (1, -1)]
    return S
@peca('mata_b')
def _(): S = Sculpt('x'); folha(S, (0, .1, 0), (0, 1, 0), 1.9, .62, '4ab83a'); S.cap((0, 0, 0), (0, .3, 0), .06, '7a4a26', k=.02); return S

def bolt(S, pts, w, k=.0):
    p = [V(*q) for q in pts]; n = len(p) - 1
    for i in range(n): S.cap(p[i], p[i + 1], w[i], 'ffe23a', rb=w[i + 1], k=k)
    for i in range(n): S.paint(lambda P, a=p[i], b=p[i + 1], q=(w[i] + w[i + 1]) / 2: d_cap(P * [1, 1, 0], a * [1, 1, 0], b * [1, 1, 0], q * .5), 'fffde0')
@peca('raio_1')
def _(): S = Sculpt('x'); bolt(S, [(0, 0, 0), (.32, .62, .05), (-.2, .82, -.05), (.25, 1.55, .08), (-.18, 1.75, 0), (.08, 3.0, 0)], [.13, .19, .19, .18, .17, .03]); return S
@peca('raio_2')
def _(): S = Sculpt('x'); bolt(S, [(0, 0, 0), (-.3, .7, 0), (.22, .95, 0), (-.05, 1.7, 0), (.35, 1.9, 0), (.15, 2.8, 0)], [.16, .2, .18, .16, .14, .03]); bolt(S, [(.22, .95, 0), (.7, 1.35, .1), (.6, 1.6, .1), (1.05, 2.1, .1)], [.13, .13, .11, .03]); bolt(S, [(-.05, 1.7, 0), (-.5, 2.1, 0), (-.4, 2.3, 0), (-.75, 2.65, 0)], [.11, .11, .1, .02]); S.paint(lambda P: P[:, 1] - .35, '5ad8ff', soft=.25); return S
@peca('raio_b')
def _():
    S = Sculpt('x')
    for i in range(8): a = i / 8 * TAU; L = 1.0 if i % 2 else .55; cone(S, (0, 1, 0), (np.cos(a) * L, 1 + np.sin(a) * L, 0), .24, 'ffe23a', rb=.02, k=.04)
    S.paint(lambda P: np.linalg.norm(P - V(0, 1, 0), axis=1) - .4, 'fffde0', soft=.1); return S
@peca('luz_1')
def _():  # raio de sol torto, de xilogravura
    S = Sculpt('x'); p = curva([(0, 0, 0), (.22, .8, 0), (-.2, 1.6, 0), (.12, 2.3, 0), (0, 3.0, 0)], 6); n = len(p) - 1
    for i in range(n): t = i / n; S.add(lambda P, a=p[i], b=p[i + 1], r=.42 * (1 - t) + .03, r2=.42 * (1 - (i + 1) / n) + .03: d_cap(P * [1, 1, 1.9], a, b, r, r2), 'ffb81e', .03)
    S.paint(lambda P: np.abs(P[:, 0] - np.interp(P[:, 1], [q[1] for q in p], [q[0] for q in p])) - .15 * (1 - P[:, 1] / 3.2), 'fff2a0'); S.paint(lambda P: np.abs(np.abs(P[:, 0] - np.interp(P[:, 1], [q[1] for q in p], [q[0] for q in p])) - .25 * (1 - P[:, 1] / 3.2)) - .025, 'c8641a'); return S
@peca('luz_2')
def _(): S = Sculpt('x'); [S.add(lambda P, x=x, h=h, r=r, tz=tz: np.maximum(np.abs((P @ rotm(rz=tz)))[:, 0] * .9 + np.abs((P @ rotm(rz=tz)))[:, 2] * .9 - r * (1 - (P @ rotm(rz=tz))[:, 1] / h), -(P @ rotm(rz=tz))[:, 1] - .05) * .7, ['ffd23a', 'ff9a2e', 'ffe88a'][int(x)], .0) for x, h, r, tz in ((0, 2.9, .36, 0), (1, 2.0, .27, .5), (2, 1.8, .25, -.55))]; S.paint(lambda P: np.maximum(P[:, 0], P[:, 1] * 0 - 1) , 'fff2b0', soft=.0) if False else None; S.paint(lambda P: P[:, 1] - .4, 'fffbe0', soft=.4); return S
@peca('luz_b')
def _(): S = Sculpt('x'); [cone(S, (0, 1, 0), (np.cos(a) * L, 1 + np.sin(a) * L, 0), .22, 'ffd23a', rb=.02, k=.05) for a, L in ((np.pi / 2, 1.1), (-np.pi / 2, 1.0), (0, .7), (np.pi, .7))]; S.paint(lambda P: np.linalg.norm(P - V(0, 1, 0), axis=1) - .32, 'fffbe0', soft=.12); return S

def cristal(S, a, d, L, r, c1, c2, c3):  # prisma de seis lados com ponta, face clara e face escura
    a = V(*a); d = V(*d); d /= np.linalg.norm(d); x = np.cross(d, V(.2, .1, 1.)); x /= np.linalg.norm(x); R = np.stack([x, d, np.cross(x, d)], 1)
    def f(P): q = (P - a) @ R; h = np.max(np.stack([q[:, 0] * np.cos(w) + q[:, 2] * np.sin(w) for w in np.arange(6) * TAU / 6]), 0); return np.maximum(np.maximum(h - r, (h - r + (q[:, 1] - L * .72) * r / (L * .28)) * .75), -q[:, 1] - .1)
    S.add(f, c1, .0); fa = lambda P: np.floor((np.arctan2(((P - a) @ R)[:, 2], ((P - a) @ R)[:, 0]) / TAU * 6 + .5)) % 6
    S.paint(lambda P: np.where(np.isin(fa(P), (0, 3)) & (f(P) < .03), -1, 1), c2); S.paint(lambda P: np.where(np.isin(fa(P), (1,)) & (f(P) < .03), -1, 1), c3); S.paint(lambda P: np.maximum(np.abs(((P - a) @ R)[:, 1] - L * .72) - .025, f(P) - .02), 'ffffff')
GE = ('6ac0f0', 'bce8ff', '3a86d0')
@peca('gelo_1')
def _(): S = Sculpt('x'); [cristal(S, (0, 0, 0), d, L, r, *GE) for d, L, r in (((0, 1, 0), 2.9, .34), ((.6, 1, .1), 1.9, .26), ((-.55, 1, -.1), 2.1, .27), ((.1, 1, .7), 1.5, .22), ((-.1, 1, -.7), 1.4, .22))]; S.paint(lambda P: P[:, 1] - .35, 'f4fcff', soft=.3); return S
@peca('gelo_2')
def _(): S = Sculpt('x'); cristal(S, (0, 0, 0), (.15, 1, 0), 2.6, .44, *GE); cristal(S, (-.2, 0, 0), (-.7, 1, .2), 1.3, .24, *GE); S.paint(lambda P: P[:, 1] - .3, 'f4fcff', soft=.3); return S
@peca('gelo_b')
def _():
    S = Sculpt('x')
    for i in range(6): a = i / 6 * TAU; d = V(np.cos(a), np.sin(a), 0); o = V(0, 1, 0); S.cap(o, o + d * .95, .1, 'e4f6ff', rb=.07, k=.02); [S.cap(o + d * q, o + d * q + V(np.cos(a + s * .95), np.sin(a + s * .95), 0) * .32, .065, 'bce8ff', k=.02) for q in (.42, .68) for s in (1, -1)]
    return S

def bolha(S, c, r):
    c = V(*c); S.ell(tuple(c), (r, r, r), 'a8dcf4', k=.0); q = lambda P: (P - c) / r
    for i, col in enumerate(('f4a8d8', 'ffe8a0', 'a8f0c8')): S.paint(lambda P, i=i: np.maximum(np.abs(np.sin(q(P)[:, 1] * 3.2 + q(P)[:, 0] * 1.6 + np.sin(q(P)[:, 2] * 2.6) + i * 2.1)) * .4 - .07, np.linalg.norm(q(P), axis=1) - 1.1), col, soft=.09)
    for s in (1, -1): S.paint(lambda P, s=s: d_ell(P, c + V(-.42, .5, -.72 * s) * r, V(.26, .15, .3) * r, rotm(rz=.6)), 'ffffff'); S.paint(lambda P, s=s: np.linalg.norm(P - c - V(.5, -.45, -.72 * s) * r, axis=1) - .1 * r, 'ffffff')
@peca('sabao_1')
def _(): S = Sculpt('x'); bolha(S, (0, 1.35, 0), 1.35); return S
@peca('sabao_2')
def _(): S = Sculpt('x'); [bolha(S, c, r) for c, r in (((0, .6, 0), .7), ((.75, .5, .1), .5), ((-.7, .45, -.1), .52), ((.3, 1.45, 0), .5), ((-.35, 1.3, .1), .38), ((.0, .4, -.7), .42), ((.1, .4, .7), .42))]; return S
@peca('sabao_b')
def _(): S = Sculpt('x'); bolha(S, (0, 1, 0), 1); return S

def flor(S, c, r, R, col='ffc81e'):
    c = V(*c)
    for i in range(5): a = i / 5 * TAU; q = c + R @ V(np.cos(a) * r * .58, r * .08, np.sin(a) * r * .58); S.ell(tuple(q), (r * .46, r * .13, r * .46), col, k=.03, R=R); S.paint(lambda P, q=q, c=c: np.maximum(d_cap(P, c, q, r * .06), 0 * P[:, 0] - 1), 'e88a14')
    S.ell(tuple(c + R @ V(0, r * .16, 0)), (r * .24, r * .2, r * .24), 'e8641e', k=.02)
@peca('ipe_1')
def _():
    S = Sculpt('x'); p = curva([(0, 0, 0), (.25, .7, 0), (-.15, 1.4, .1), (.3, 2.1, 0), (.15, 2.7, 0)], 5); fio(S, p, lambda t: .15 * (1 - t) + .06, '6a4426', k=.03); fio(S, [p[8], p[8] + V(-.5, .4, .1), p[8] + V(-.75, .75, .1)], lambda t: .08, '6a4426', k=.03)
    for c, r, a, b in ((p[-1], .62, .2, 0), (p[8] + V(-.78, .85, .1), .5, 0, .6), (p[5] + V(.35, .1, -.2), .5, -.7, -.7), (p[12] + V(-.3, .1, .3), .46, .8, .5), (p[3] + V(-.3, .1, -.15), .42, -.6, .8)): flor(S, c, r, rotm(rx=a, rz=b))
    return S
@peca('ipe_2')
def _():
    S = Sculpt('x'); fio(S, curva([(0, 0, 0), (0, .5, 0), (0, 1.1, 0)], 4), lambda t: .16, '6a4426', k=.03)
    for i in range(9): y = 1 - 1.5 * (i + .5) / 9; q = np.sqrt(max(0, 1 - y * y)); a = i * 2.4; d = V(q * np.cos(a), y, q * np.sin(a)); R = frame(d, V(.1, .2, 1)); flor(S, V(0, 1.45, 0) + d * .68, .5, np.stack([R[:, 0], R[:, 2], R[:, 1]], 1) * [1, 1, -1], ['ffc81e', 'ffd84a'][i % 2])
    return S
@peca('ipe_b')
def _(): S = Sculpt('x'); flor(S, (0, 1, 0), 1.0, rotm(rx=np.pi / 2)); return S

@peca('pauta_1')
def _():  # tira de partitura que se desenrola, com nota em pé
    S = Sculpt('x'); p = curva([(0, 0, 0), (-.45, .6, 0), (.35, 1.3, 0), (-.3, 2.0, 0), (.1, 2.5, 0)], 7) + [V(.42 + np.cos(a) * r, 2.6 + np.sin(a) * r, 0) for a, r in zip(np.linspace(3.0, -1.2, 9), np.linspace(.34, .16, 9))]; fita(S, p, lambda t: .46, .06, 'fff4d8')
    for z in (-.3, -.15, 0, .15, .3): S.paint(lambda P, z=z: np.abs(P[:, 2] - z) - .018, '2a2028')
    for i in (4, 10, 17, 23): S.paint(lambda P, c=p[i] + V(0, 0, [.15, -.15, .22, 0][i % 4]): np.linalg.norm((P - c) * [1, 1, .8], axis=1) - .13, '2a2028')
    return S
def nota(S, x, y, col='2a2a4a', dup=False, k=1.):
    R = rotm(rz=.35)
    for q in ((0, .95) if dup else (0,)): S.ell((x + q, y, 0), (.36 * k, .27 * k, .22), col, k=.0, R=R); S.rbox((x + q + .28, y + .85, 0), (.065, .85, .065), .03, col, k=.02)
    if dup: S.rbox((x + .28 + .475, y + 1.62, 0), (.53, .16, .08), .04, col, k=.01, R=rotm(rz=.06))
    else: seg(S, curva([(x + .28, y + 1.7, 0), (x + .75, y + 1.35, 0), (x + .62, y + .85, 0)], 4), .13, .04, col, k=.02)
@peca('pauta_2')
def _():  # clave de sol dourada
    S = Sculpt('x'); p = curva([(-.25, .15, 0), (.05, 0, 0), (.2, .3, 0), (.02, 1.4, 0), (-.12, 2.4, 0), (.12, 2.95, 0), (.3, 2.5, 0), (-.2, 1.85, 0), (-.62, 1.25, 0), (-.2, .72, 0), (.42, .85, 0), (.42, 1.35, 0), (.0, 1.45, 0), (-.2, 1.15, 0)], 5); fio(S, p, lambda t: .11 + .06 * np.sin(np.pi * t), 'e8a81e', k=.0); S.ell((-.28, .22, 0), (.18, .18, .15), 'e8a81e', k=.03); S.paint(lambda P: -P[:, 0] * .5 + (P[:, 1] % .9) - .3 - .3, 'ffe07a', soft=.4); return S
@peca('pauta_b')
def _(): S = Sculpt('x'); nota(S, -.3, .4, 'e8386a'); S.paint(lambda P: np.linalg.norm(P - V(-.42, .5, -.2), axis=1) - .1, 'ffd0e0'); S.paint(lambda P: np.linalg.norm(P - V(-.42, .5, .2), axis=1) - .1, 'ffd0e0'); return S

if __name__ == '__main__':
    out = {}
    for nm in (sys.argv[1:] or B): S = B[nm](); out = {'broto_' + nm: S.build('out/broto_' + nm, step=.045, faces=int(os.environ.get('FACES', 900 if nm[-1] != 'b' else 420)), tex=256)}; json.dump(out, open('out/info_broto_%s.json' % nm, 'w')); print(nm, out['broto_' + nm]['tris'], flush=True)

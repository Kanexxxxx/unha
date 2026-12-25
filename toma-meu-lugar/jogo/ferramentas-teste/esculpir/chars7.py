# Reesculpidos: os bichos das primeiras levas, refeitos do zero com história, material e mãos de verdade.
from base4 import *
from chars5 import rosto, bochecha
from chars6 import pele
from sculpt import colar, OLHOS_D
import pintura
C = {}
def reg(fn): C[fn.__name__] = fn; return fn
def d_box2(q, a, b): d = np.abs(q) - V(a, b); return np.linalg.norm(np.maximum(d, 0), axis=1) + np.minimum(d.max(1), 0)
import types
import importlib
def _congela(f, fundo=0):  # guarda as medidas do momento: variável reaproveitada depois não estraga a peça
    if not isinstance(f, types.FunctionType) or not f.__closure__ or f.__module__ != __name__ or fundo > 4: return f
    cel = []
    for c in f.__closure__:
        try: v = c.cell_contents
        except ValueError: cel.append(c); continue
        cel.append(types.CellType(v.copy() if isinstance(v, np.ndarray) else _congela(v, fundo + 1) if isinstance(v, types.FunctionType) and v is not f else v))
    g = types.FunctionType(f.__code__, f.__globals__, f.__name__, f.__defaults__, tuple(cel)); g.__kwdefaults__ = f.__kwdefaults__; return g
def _prende(S):
    for n in ('add', 'carve', 'paint'):
        o = getattr(S, n); setattr(S, n, (lambda o: lambda f, *a, **k: o(_congela(f), *a, **k))(o))
    return S
def novo(id): S = Sculpt(id); S.peca = ''; S.nitido = True; return _prende(S)
class em:  # with em(S, 'BracoL'): tudo que entrar aqui é daquela peça
    def __init__(s, S, n): s.S, s.n = S, n
    def __enter__(s): s.v = s.S.peca; s.S.peca = s.n
    def __exit__(s, *a): s.S.peca = s.v
def LR(): return (('L', 1), ('R', -1))
def rugoso(fn, amp, f, g=pintura.ruido): return lambda P: fn(P) - amp * (g(P, f) - .5)
def grude(S, pts, r0, r1, col, k=.06, afunda=.0):  # cordão que gruda na superfície (alça, costura, calda)
    q = curva(pts, 4); q = [p - S.normal(p[None])[0] * (S.sdf(p[None])[0] + afunda) for p in q]; seg(S, q, r0, r1, col, k=k); return q
def casca(S, reg_, esp, col, k=.0, n=None):  # roupa: a própria pele engrossada, só onde reg_ < 0
    shs = list(S.shapes)[:n]
    def corpo(P):
        d = None
        for fn, _, kk, sub in shs: v = fn(P); d = v if d is None else smax(d, -v, kk) if sub else smin(d, v, kk)
        return d
    S.add(lambda P: smax(corpo(P) - esp, reg_(P), .05), col, k); return corpo
def mao(S, c, d, col, r=.27, dedos=3, abre=.5, fecha=.25, pol=1, k=.07, up=V(0, 1, 0)):  # palma, dedos e polegar; d = para onde aponta
    c = V(*c); d = V(*d) / np.linalg.norm(d); lado = np.cross(d, up); lado /= np.linalg.norm(lado) + 1e-9; cima = np.cross(lado, d)
    S.ell(tuple(c), (r, r * .92, r), col, k=k)
    for i in range(dedos):
        t = (i - (dedos - 1) / 2) * abre; e = d * np.cos(t) + lado * np.sin(t); a = c + e * r * .7; m = a + e * r * .75; f = m + (e * (1 - fecha) - cima * fecha) * r * .6
        S.cap(tuple(a), tuple(m), r * .42, col, rb=r * .4, k=.05); S.cap(tuple(m), tuple(f), r * .4, col, rb=r * .36, k=.03)
    e = lado * pol * .85 + d * .45 + cima * .2; S.cap(tuple(c + e * r * .5), tuple(c + e * r * 1.35), r * .42, col, rb=r * .36, k=.05)
def punho(S, c, d, col, r=.3, pol=1, k=.07):  # mão fechada com nó de dedo
    c = V(*c); d = V(*d) / np.linalg.norm(d); lado = np.cross(d, V(0, 1, 0)); lado /= np.linalg.norm(lado) + 1e-9; cima = np.cross(lado, d); S.ell(tuple(c), (r, r * .95, r), col, k=k)
    for i in range(4): t = (i - 1.5) * r * .5; S.cap(tuple(c + d * r * .72 + lado * t + cima * r * .35), tuple(c + d * r * .8 + lado * t - cima * r * .3), r * .3, col, k=.035)
    S.cap(tuple(c + d * r * .75 + lado * pol * r * .9 + cima * .0), tuple(c + d * r * 1.02 + cima * r * .02 + lado * pol * r * .1), r * .28, col, k=.04)
def labio(S, y, L, x=0., id=None, incl=None):  # boca desenhada (render/olhos/bocas.js) colada na pele; L = largura do quadro
    p, n = Fz(S, x, y); n = n if incl is None else V(*incl) / np.linalg.norm(V(*incl)); colar(S, OLHOS_D + (id or S.name) + '_boca.png', p, n, L); return p, n
def sapato(S, x, z, col, sola, r=.42, L=.55, k=.05):
    S.ell((x, .3, z - .1), (r, .3, L), col, k=k); S.add(lambda P: np.maximum(d_ell(P, V(x, .14, z - .1), V(r * 1.12, .22, L * 1.1)), P[:, 1] - .15), sola, .02)

@reg
def coxinha():  # Coxinha Brava: mordida de um lado, faixa de guardanapo na testa, punho em guarda
    S = novo('coxinha'); g = 'e88f34'; S.mats = [('fff0d2', 'liso'), ('ffffff', 'pano'), ('fff6d8', 'liso')]
    S.add(rugoso(lambda P: d_ell(P, V(0, 1.6, 0), V(1.72, 1.45, 1.62)), .11, 6.5), g, 0); S.add(rugoso(lambda P: d_ell(P, V(0, 2.8, .05), V(1.24, 1.35, 1.2)), .1, 6.5), g, .75)
    with em(S, 'Ponta'): seg(S, curva([(0, 3.7, .08), (.08, 4.35, .1), (.38, 4.85, .05), (.85, 4.9, -.05)], 4), .52, .13, 'd97a22', k=.3)
    n0 = 2
    # mordida em três dentadas, com massa, frango desfiado e catupiry escorrendo
    for c, r in (((1.35, 3.35, -.3), .62), ((1.45, 2.8, -.05), .55), ((1.25, 3.72, .25), .5)): S.carve(lambda P, c=V(*c), r=r: np.linalg.norm(P - c, axis=1) - r, 'fff0d2', k=.03)
    q = np.random.default_rng(5)
    for i in range(20): a = V(1.0, 3.2, -.02) + q.uniform(-1, 1, 3) * V(.16, .5, .4); d = q.uniform(-1, 1, 3) * V(.12, .18, .2); a = a - S.normal(a[None])[0] * (S.sdf(a[None])[0] + .0); S.cap(tuple(a - d), tuple(a + d), .06, ('f3c98a', 'ffe6bc', 'd9a05e')[i % 3], rb=.035, k=.015)
    grude(S, [(1.1, 2.75, -.62), (1.32, 2.4, -.72), (1.42, 1.95, -.72)], .16, .12, 'fff6d8', k=.07); grude(S, [(1.15, 2.6, -.3), (1.5, 2.3, -.3)], .15, .17, 'fff6d8', k=.07); grude(S, [(1.4, 1.95, -.72), (1.45, 1.72, -.72)], .12, .16, 'fff6d8', k=.05)
    # guardanapo de lanchonete virou faixa de luta
    f = lambda P: np.abs(P[:, 1] - 3.12 - .1 * P[:, 0] + .12 * P[:, 2]) - .2
    corpo = casca(S, f, .09, 'ffffff', n=n0); S.paint(lambda P: np.maximum(np.maximum(f(P) - .02, np.abs(corpo(P) - .08) - .07), -np.sin(np.arctan2(P[:, 0], -P[:, 2]) * 13) * np.sin((P[:, 1] - .1 * P[:, 0] + .12 * P[:, 2]) * 16) * .1), 'e0322a')
    with em(S, 'Faixa'):
        S.ell((0, 2.88, 1.32), (.24, .22, .2), 'ffffff', k=.04)
        for sx in (1, -1): q = curva([(0, 2.88, 1.35), (sx * .4, 2.75, 1.75), (sx * .55, 2.2, 2.0), (sx * .95, 1.9, 2.3)], 4); [S.add(lambda P, a=q[i], b=q[i + 1]: smax(d_cap(P, a, b, .26), np.abs((P - a) @ (np.cross(b - a, V(1, 0, 0)) / np.linalg.norm(np.cross(b - a, V(1, 0, 0))))) - .045, .03), ('ffffff', 'e0322a')[i % 2], .02) for i in range(len(q) - 1)]
    for l, sx in LR():
        with em(S, 'Braco' + l): seg(S, curva([(sx * 1.45, 1.8, -.2), (sx * 2.1, 1.5, -.55), (sx * 1.95, 2.0 + (.35 if sx > 0 else 0), -1.15)], 4), .25, .2, g, k=.1); punho(S, (sx * 1.92, 2.2 + (.35 if sx > 0 else 0), -1.3), (-sx * .35, .1, -1), 'f0a04a', r=.34, pol=-sx)
        with em(S, 'Pe' + l): seg(S, [(sx * .72, .75, 0), (sx * .78, .25, -.15)], .24, .2, 'd97a22', k=.12); [S.cap((sx * .78, .2, -.15), (sx * .78 + t * .32, .14, -.78 + abs(t) * .12), .17, 'f0a83a', rb=.13, k=.05) for t in (-1, 0, 1)]; S.cap((sx * .78, .2, -.1), (sx * .78, .14, .35), .14, 'f0a83a', rb=.1, k=.05)
    rosto(S, 2.2, .66, .9, 'c8541a', brow=.5, browUp=-.1); bochecha(S, 1.5, 1.2, .46, 'f2683a')
    labio(S, 1.2, 1.35)
    return S

@reg
def paodequeijo():  # Pão de Queijo Bochechudo: rasgado ao meio, com o queijo esticando, e um cafezinho na mão
    S = novo('paodequeijo'); g = 'f2c860'; S.mats = [('fbf8ee', 'liso'), ('ffe06a', 'liso'), ('5a3018', 'liso')]
    S.add(rugoso(lambda P: d_ell(P, V(0, 1.7, 0), V(1.95, 1.45, 1.75)), .2, 1.7, pintura.fbm), g, 0)
    for sx in (1, -1): S.ell((sx * 1.15, 1.4, -1.1), (.78, .7, .66), 'f8d47c', k=.3)
    S.carve(lambda P: P[:, 1] * -1 + 2.62 + .16 * (pintura.ruido(P, 3.2) - .5) + .1 * P[:, 2], 'fff2b8', k=.12)
    S.add(rugoso(lambda P: d_ell(P, V(0, 2.62, .05), V(1.5, .24, 1.35)), .22, 3.), 'ffe06a', .08)
    with em(S, 'Topo'):
        R = rotm(rx=.3, rz=-.05); S.add(rugoso(lambda P: smax(d_ell(P, V(0, 3.0, .35), V(1.72, 1.02, 1.55), R), -((P - V(0, 3.0, .35)) @ R[:, 1]) - .05, .14), .2, 1.9, pintura.fbm), 'e8b048', 0)
        S.add(rugoso(lambda P: d_ell(P, V(0, 2.95, .32), V(1.45, .16, 1.32), R), .16, 3.), 'ffe06a', .05)
        S.paint(lambda P: np.maximum(3.45 - P[:, 1], .47 - pintura.fbm(P, 2.1)), 'b8702a', soft=.22)
        for x, z in ((-.5, .1), (.35, -.35), (.75, .6)): p = pele(S, (x, 4.2, z)); S.ell(tuple(p), (.32, .1, .28), 'c98434', k=.12)
    q = np.random.default_rng(3)
    for x, z, m in ((-1.15, -.7, .1), (-.72, -1.02, .2), (-.25, -1.18, .06), (.22, -1.16, .22), (.68, -1.02, .1), (1.1, -.72, .16), (1.35, -.3, .08)):
        t = q.uniform(.035, .075); a = V(x, 2.5, z); b = V(x * 1.06 + m * .5, 3.32 + .05 * x, z * 1.05 + .06); c = (a + b) / 2 + V(m * .4, -.02, -.1)
        [S.cap(tuple(u), tuple(v), ra, 'ffe06a', rb=rb, k=.09) for u, v, ra, rb in ((a, c, t * 3.2, t), (c, b, t, t * 3.2))]
    grude(S, [(1.45, 2.6, -.75), (1.75, 2.2, -.95)], .16, .17, 'ffe06a', k=.07)
    for l, sx in LR():
        with em(S, 'Braco' + l):
            if sx > 0: seg(S, curva([(1.75, 1.75, -.35), (2.35, 1.55, -.7), (2.2, 1.75, -1.35)], 4), .24, .19, g, k=.1); mao(S, (2.15, 1.85, -1.5), (-.3, .15, -1), 'f8d47c', r=.25, pol=1, fecha=.7)
            else: seg(S, curva([(-1.75, 1.75, -.35), (-2.35, 2.05, -.5), (-2.45, 2.65, -.75)], 4), .24, .19, g, k=.1); mao(S, (-2.47, 2.85, -.8), (-.1, 1, -.2), 'f8d47c', r=.25, pol=1, fecha=.05, up=V(0, 0, 1))
        with em(S, 'Pe' + l): S.ell((sx * .8, .32, -.2), (.5, .34, .66), 'e0a840', k=.14)
    with em(S, 'BracoL'):  # caneca de ágata lascada, com café e fumaça
        c = V(1.95, 2.05, -1.95); S.cyl(tuple(c), .36, .66, 'fbf8ee', rad=.06, k=.0); S.carve(lambda P: d_cyl(P, c + V(0, .3, 0), .29, .5, .03), 'e8e4d8', k=.02); S.add(lambda P: d_cyl(P, c + V(0, .16, 0), .3, .1, .02), '5a3018', 0); S.torus(tuple(c + V(0, .33, 0)), .34, .045, '2a5ab8', k=.01); S.torus(tuple(c + V(.4, 0, 0)), .19, .055, 'fbf8ee', k=.02, R=rotm(rx=np.pi / 2)); S.paint(lambda P: np.linalg.norm(P - c - V(-.15, -.2, -.33), axis=1) - .09, '2a2a3a')
        seg(S, curva([tuple(c + V(0, .5, 0)), tuple(c + V(.16, .8, .05)), tuple(c + V(-.12, 1.1, 0)), tuple(c + V(.1, 1.45, .05))], 5), .1, .03, 'fffdf4', k=.02)
    rosto(S, 1.9, .74, .92, 'b8701a'); bochecha(S, 1.32, 1.38, .56, 'ff8f6a'); labio(S, 1.18, 1.35)
    return S

@reg
def brigadeiro():  # Brigadeiro Granulado: rei da festa, granulado em volume, forminha plissada e língua de sogra
    S = novo('brigadeiro'); g = '7a3a1c'; S.mats = [('f04a94', 'liso'), ('ffd23a', 'liso'), ('8ad8ff', 'liso'), ('ffffff', 'liso')]
    S.add(rugoso(lambda P: d_ell(P, V(0, 2.55, 0), V(1.72, 1.68, 1.66)), .06, 3.), g, 0)
    q = np.random.default_rng(8); gr = {c: [] for c in ('4a1e0e', '9a5426', '5e2a12', 'ff6a9a', 'ffd23a', '5ad0ff', 'fff4e0')}
    for i in range(230):  # espalha em espiral; só cor viva lá em cima
        y = 1 - 2 * (i + .5) / 230; r = np.sqrt(1 - y * y); a = i * 2.39996; d = V(r * np.cos(a), y, r * np.sin(a))
        if d[2] < -.3 and -.62 < y < .56 and abs(d[0]) < .78: continue  # rosto limpo
        if y < -.55: continue
        p = V(0, 2.55, 0) + d * V(1.73, 1.69, 1.67); t = np.cross(d, q.normal(size=3)); t /= np.linalg.norm(t); c = ('4a1e0e', '9a5426', '5e2a12')[i % 3] if q.random() < (.86 if y < .45 else .5) else ('ff6a9a', 'ffd23a', '5ad0ff', 'fff4e0')[i % 4]; gr[c].append((p - t * .15, p + t * .15))
    for c, L in gr.items():
        if L: A = np.array([l[0] for l in L]); B = np.array([l[1] for l in L]); S.add(lambda P, A=A, B=B: np.min(np.stack([d_cap(P, a, b, .072) for a, b in zip(A, B)]), 0), c, .015)
    with em(S, 'Saia'):  # forminha de papel plissada, com beirada dourada
        def saia(P): a = np.arctan2(P[:, 2], P[:, 0]); r = np.hypot(P[:, 0], P[:, 2]); y = P[:, 1]; Rr = 1.18 + .56 * np.clip((y - .3) / 1.35, 0, 1.1) + .1 * np.cos(a * 26) * np.clip((y - .2) / .9, .2, 1.2); return np.maximum(np.maximum((r - Rr) * .72, .32 - y), y - 1.62 - .1 * np.cos(a * 26 + 0) * .6)
        S.add(lambda P: np.maximum(saia(P), 1.3 - np.linalg.norm((P - V(0, 2.5, 0)) / V(1.32, 1.28, 1.28), axis=1)), 'f04a94', 0); S.paint(lambda P: np.abs(P[:, 1] - 1.55 - .06 * np.cos(np.arctan2(P[:, 2], P[:, 0]) * 26)) - .07 + np.where(np.hypot(P[:, 0], P[:, 2]) < 1.62, 9, 0), 'ffd23a'); S.paint(lambda P: np.maximum(np.cos(np.arctan2(P[:, 2], P[:, 0]) * 26) + .55, np.abs(P[:, 1] - 1.0) - .45) + np.where(np.hypot(P[:, 0], P[:, 2]) < 1.05, 9, 0), 'c8306e', soft=.5)
    with em(S, 'Chapeu'):
        R = rotm(rz=-.28); o = V(.45, 4.0, .1); S.add(lambda P: smax(d_cap(P, o, o + R @ V(0, 1.7, 0), .74, .04), -((P - o) @ R[:, 1]) - .05, .05), '8ad8ff', 0)
        S.paint(lambda P: np.where((np.abs(P[:, 1] - 4.9) < 1.2) & ((P - o) @ R[:, 1] > .1), np.sin((P - o) @ R[:, 1] * 8 + np.arctan2((P - o) @ R[:, 2], (P - o) @ R[:, 0]) * 2) * .12, 9), 'ffffff')
        for i in range(16): d = V(np.cos(i * 2.4) * np.sqrt(1 - ((i + .5) / 8 - 1) ** 2), (i + .5) / 8 - 1, np.sin(i * 2.4) * np.sqrt(1 - ((i + .5) / 8 - 1) ** 2)); a = o + R @ V(0, 1.72, 0); S.cap(tuple(a), tuple(a + d * .3), .07, ('ffd23a', 'ff6a9a')[i % 2], rb=.09, k=.03)
        for i in range(14): a = i / 14 * TAU; p = o + R @ V(np.cos(a) * .74, .0, np.sin(a) * .74); S.ell(tuple(p), (.13, .13, .13), 'ffd23a', k=.03)
    for l, sx in LR():
        with em(S, 'Braco' + l): seg(S, curva([(sx * 1.55, 2.2, -.25), (sx * 2.15, 1.95, -.5), (sx * 2.3, 2.55 if sx > 0 else 1.7, -.95)], 4), .19, .16, g, k=.08); mao(S, (sx * 2.3, 2.72 if sx > 0 else 1.6, -1.05), (-sx * .1, 1 if sx > 0 else -.2, -.5), 'ffffff', r=.25, pol=-sx, fecha=.1, up=V(0, 0, 1) if sx > 0 else V(0, 1, 0))
        with em(S, 'Pe' + l): sapato(S, sx * .68, -.35, 'd8241e', 'fff4e0')
    rosto(S, 2.78, .68, .94, '7a2a18'); bochecha(S, 2.15, 1.18, .46, 'ff7aa0')
    with em(S, 'Lingua'):  # língua de sogra enrolando
        S.cap((.1, 2.0, -1.55), (.12, 1.98, -2.05), .12, 'ffd23a', rb=.2, k=.02); w = curva([(.12, 1.98, -2.05), (.14, 2.0, -2.7), (.16, 2.05, -3.2), (.17, 2.38, -3.45), (.17, 2.6, -3.2), (.17, 2.42, -2.98), (.17, 2.28, -3.14)], 5)
        for i in range(len(w) - 1): S.add(lambda P, a=w[i], b=w[i + 1]: smax(d_cap(P, a, b, .24), np.abs((P - a) @ (np.cross(b - a, V(1, 0, 0)) / np.linalg.norm(np.cross(b - a, V(1, 0, 0))))) - .06, .03), ('22b8ac', 'fff4e0')[i // 2 % 2], .02)
    return S

@reg
def capivara():  # Capivara de Óculos: caixote de paz, toalha, laranja e passarinhos de carona
    S = novo('capivara'); f = 'b4763c'; e = '7e4e28'; b = 'd8a468'; S.mats = [('fdf8ec', 'pano'), ('ff9a1e', 'fruta'), ('e8b83a', 'metal'), ('ffd84a', 'pena'), ('8a96a8', 'pena')]
    S.ell((0, 2.15, .75), (1.42, 1.3, 1.75), f, k=0); S.ell((0, 2.2, 1.7), (1.38, 1.28, 1.15), f, k=.35); S.ell((0, 2.55, -.35), (1.12, 1.12, 1.0), f, k=.4); S.ell((0, 1.45, .7), (1.05, .7, 1.4), b, k=.3)
    pelo(S, (0, 2.3, 1.0), (1.42, 1.25, 1.95), 80, .4, '9a6230', seed=4, filtro=lambda d: d[2] > -.2 and d[1] > -.25 and (d[1] < .8 or d[2] > .55), cai=.75, base=.17, k=.13, ponta='c98a4a')
    with em(S, 'Head'):  # cabeça de caixote, focinho reto
        S.rbox((0, 3.5, -1.15), (.98, .86, 1.12), .62, f, k=.35, R=rotm(rx=.08)); S.rbox((0, 3.22, -2.05), (.86, .7, .5), .42, '9c6432', k=.22); S.ell((0, 2.72, -1.6), (.72, .4, .8), b, k=.2)
        for sx in (1, -1):
            S.ell((sx * .4, 3.02, -2.42), (.48, .42, .28), '9c6432', k=.12); S.carve(lambda P, sx=sx: d_ell(P, V(sx * .3, 3.62, -2.55), V(.13, .1, .2), rotm(rz=sx * .5)), '2e1810', k=.05)
            for i in range(3): p = V(sx * (.62 + i * .12), 3.05 - i * .16, -2.45 + i * .1); S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .06, e); S.cap(tuple(p), tuple(p + V(sx * .75, -.05 - i * .1, .12)), .02, 'f6e6c8', rb=.012, k=.0)
        S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .035, np.maximum(P[:, 2] + 2.3, np.abs(P[:, 1] - 3.05) - .2)), e); [S.paint(lambda P, sx=sx: d_cap(P, V(0, 2.84, -2.75), V(sx * .55, 2.95, -2.6), .05), e) for sx in (1, -1)]
        for x in (-.09, .09): S.rbox((x, 2.72, -2.52), (.075, .12, .05), .03, 'fff4d8', k=.0)
        pelo(S, (0, 3.85, -.75), (.95, .72, .85), 34, .3, '9a6230', seed=9, filtro=lambda d: d[1] > .2 or abs(d[0]) > .75, cai=.35, base=.14, k=.1, ponta='c98a4a')
    for l, sx in LR():
        with em(S, 'Orelha' + l): S.ell((sx * .85, 4.42, -.5), (.27, .34, .17), e, k=.06, R=rotm(rz=-sx * .45)); S.carve(lambda P, sx=sx: d_ell(P, V(sx * .87, 4.45, -.68), V(.15, .2, .12), rotm(rz=-sx * .45)), 'c08a5a', k=.04)
        for q, z in (('PataF', -.45), ('PataT', 1.85)):
            with em(S, q + l): seg(S, curva([(sx * .82, 1.7, z), (sx * .95, .95, z + (.1 if q == 'PataF' else .28)), (sx * .95, .3, z - .05)], 4), .46, .27, f, k=.18); [S.cap((sx * .95, .2, z - .1), (sx * .95 + t * .3, .13, z - .62 + abs(t) * .1), .17, e, rb=.12, k=.06) for t in (-1, 0, 1)]; [S.ell((sx * .95 + t * .33, .13, z - .74 + abs(t) * .1), (.07, .06, .1), '2e1810', k=.02) for t in (-1, 0, 1)]
    with em(S, 'Head'):
        for sx in (1, -1): p, n = Fz(S, -sx * .5, 3.98); olho(S, p, n, .84, sx=sx, iris='7a3a12')
        for sx in (1, -1): p, n = Fz(S, sx * .5, 3.98); S.torus(tuple(p + V(0, -.02, -.2)), .56, .06, 'e8b83a', k=.0, R=frame(V(sx * .12, .1, -1)) @ rotm(rx=np.pi / 2)); seg(S, curva([tuple(p + V(sx * .5, .05, -.12)), (sx * 1.1, 4.05, -1.5), (sx * 1.0, 4.1, -.6)], 4), .045, .045, 'e8b83a', k=.0)
        S.cap((-.1, 4.02, -2.28), (.1, 4.02, -2.28), .055, 'e8b83a', k=.0); bochecha(S, 3.4, .78, .42, 'f07a5a')
    with em(S, 'Laranja'):  # toalha dobrada, laranja e folha
        for i in range(3): S.rbox((0, 4.52 + i * .13, -.95), (.62 - i * .03, .075, .5 - i * .02), .06, 'fdf8ec', k=.015)
        S.paint(lambda P: np.maximum(np.abs(np.abs(P[:, 0]) - .42) - .05, np.abs(P[:, 1] - 4.66) - .28), '3a8ac8')
        S.add(rugoso(lambda P: d_ell(P, V(.02, 5.3, -.95), V(.56, .52, .56)), .03, 14.), 'ff9a1e', 0); S.ell((.02, 5.82, -.95), (.09, .06, .09), '6a8a2a', k=.03); S.cap((.02, 5.82, -.95), (.06, 6.02, -.95), .04, '6a5a2a', k=.02); S.add(lambda P: d_ell(P, V(.38, 6.02, -.98), V(.36, .045, .17), rotm(rz=.25)), '3aa03a', .02)
    with em(S, 'Passaro'):  # suiriri de verdade e o filhote dormindo
        o = V(.3, 3.95, 1.05); S.ell(tuple(o), (.36, .36, .46), 'ffd84a', k=0); S.ell(tuple(o + V(0, .06, .1)), (.37, .34, .42), '8a96a8', k=.06); S.ell(tuple(o + V(0, .5, -.22)), (.3, .29, .3), 'aab4c4', k=.08); cone(S, o + V(0, .48, -.46), o + V(0, .44, -.8), .09, '2a2a34', rb=.02); [S.ell(tuple(o + V(sx * .16, .56, -.44)), (.06, .07, .05), '14101c', k=.0) for sx in (1, -1)]; [S.ell(tuple(o + V(sx * .14, .6, -.485)), (.022, .022, .02), 'ffffff', k=.0) for sx in (1, -1)]; cone(S, o + V(0, .02, .4), o + V(0, .1, 1.05), .17, '5a6678', rb=.09); [S.cap(tuple(o + V(sx * .12, -.3, 0)), tuple(o + V(sx * .12, -.58, -.02)), .035, '3a3a44', k=.02) for sx in (1, -1)]
        o = V(-.45, 3.62, 1.65); S.ell(tuple(o), (.3, .25, .32), 'ffe07a', k=0); S.ell(tuple(o + V(0, .22, -.14)), (.23, .21, .22), 'aab4c4', k=.06); cone(S, o + V(0, .2, -.3), o + V(0, .15, -.5), .06, '2a2a34', rb=.02); [S.paint(lambda P, sx=sx: d_cap(P, o + V(sx * .05, .24, -.36), o + V(sx * .15, .26, -.32), .02), '14101c') for sx in (1, -1)]
    with em(S, 'Palha'): seg(S, [(.32, 2.86, -2.62), (.8, 2.72, -3.15), (1.35, 2.85, -3.5)], .06, .045, '7ac04a', k=.0); [S.ell((1.4 + i * .08, 2.88 + i * .08, -3.52 - i * .03), (.09, .12, .08), 'd8d84a', k=.02) for i in range(5)]
    return S

@reg
def boto():  # Boto de Boné: galã do rio, paletó branco, corrente, e o esguicho que o boné não esconde
    S = novo('boto'); f = 'f47aac'; b = 'ffdce8'; a = '3ab4ea'; S.mat = 'liso'; S.mats = [('fdfaf0', 'pano'), ('e23a3a', 'pano'), ('ffc83a', 'metal')]
    S.ell((0, 2.15, .1), (1.02, 1.25, .92), f, k=0); S.ell((0, 1.3, .35), (.85, .95, .85), f, k=.35); S.ell((0, 2.0, -.35), (.72, 1.2, .62), b, k=.12); n0 = len(S.shapes)
    with em(S, 'Cauda'): seg(S, curva([(0, 1.0, .55), (0, .72, 1.3), (0, .85, 2.0), (0, 1.35, 2.5)], 5), .72, .26, f, k=.25); [S.add(lambda P, sx=sx: d_ell(P, V(sx * .62, 1.62, 2.75), V(.78, .13, .4), rotm(ry=sx * .5, rz=sx * .3)), 'c04a94', .1) for sx in (1, -1)]; S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 2] * 4.6 + P[:, 1] * 1.2)) - .3, np.maximum(1.0 - P[:, 2], P[:, 2] - 2.45)) * .2, 'fff0d8', soft=.03)
    # onda que carrega ele: espuma na crista e gotas
    S.add(lambda P: smax(d_ell(P, V(0, .32, .35), V(1.75, .42, 1.6)) - .07 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 7 + P[:, 1] * 3), -P[:, 1] + .02, .05), a, .12)
    for i in range(7): t = i / 7 * TAU + .3; c = V(np.cos(t) * 1.6, .3, .35 + np.sin(t) * 1.45); d = V(np.cos(t), 0, np.sin(t)); q = curva([tuple(c - d * .3), tuple(c + d * .15 + V(0, .5, 0)), tuple(c + d * .42 + V(0, .72, 0)), tuple(c + d * .62 + V(0, .5, 0))], 4); seg(S, q, .34, .1, a, k=.12); S.ell(tuple(q[-3]), (.2, .16, .2), 'f4feff', k=.06); S.ell(tuple(c + d * .8 + V(0, .95 + .2 * (i % 2), 0)), (.1, .13, .1), 'a8e8ff', k=.0)
    # paletó branco aberto, lapela e flor vermelha
    ab = lambda P: np.where(P[:, 2] < 0, .2 + .22 * np.clip(P[:, 1] - 1.2, 0, 2) - np.abs(P[:, 0]), -9.)
    casca(S, lambda P: np.maximum(np.maximum(1.05 + .12 * P[:, 2] - P[:, 1], P[:, 1] - 3.02), ab(P)), .1, 'fdfaf0', n=n0)
    for sx in (1, -1): S.add(lambda P, sx=sx: smax(d_rbox(P, V(sx * .5, 2.55, -.72), V(.2, .5, .07), .05, frame(V(sx * .45, .1, -1)) @ rotm(rz=-sx * .38)), -9 + 0 * P[:, 0], .01), 'ece6d6', .02); S.ell((sx * .42, 1.62, -.88), (.06, .06, .04), 'ffc83a', k=.0)
    for i in range(6): t = i / 6 * TAU; S.ell((-.66 + np.cos(t) * .12, 2.85 + np.sin(t) * .12, -.86), (.1, .1, .06), 'e23a3a', k=.02)
    S.ell((-.66, 2.85, -.92), (.06, .06, .05), 'ffc83a', k=.0)
    for i in range(15): t = (i / 14 - .5) * 2.5; p = pele(S, (np.sin(t) * .8, 2.75 - .55 * np.cos(t) ** 2, -np.cos(t) * .95)); S.torus(tuple(p - V(0, 0, .03)), .075, .03, 'ffc83a', k=.0, R=rotm(rx=np.pi / 2 if i % 2 else .3, rz=t))
    S.add(lambda P: d_ell(P, V(0, 2.0, -1.06), V(.17, .1, .05)), 'ffc83a', .0); cone(S, (.13, 2.0, -1.06), (.28, 2.0, -1.06), .03, 'ffc83a', rb=.1)
    with em(S, 'Head'):
        S.ell((0, 3.85, -.05), (1.12, 1.02, 1.05), f, k=.4); S.ell((0, 4.02, -.86), (.8, .62, .58), f, k=.2); S.ell((0, 3.35, -.5), (.75, .5, .7), b, k=.2)
        seg(S, curva([(0, 3.58, -.9), (0, 3.44, -1.9), (0, 3.6, -2.95)], 5), .4, .19, f, k=.12); seg(S, curva([(0, 3.36, -.9), (0, 3.2, -1.85), (0, 3.38, -2.82)], 5), .33, .15, b, k=.06)
        S.carve(lambda P: np.minimum.reduce([d_cap(P, V(sx * .72, 3.72, -.72), V(sx * .36, 3.36, -1.5), .05) for sx in (1, -1)] + [d_cap(P, V(sx * .36, 3.36, -1.5), V(sx * .1, 3.48, -3.0), .04) for sx in (1, -1)]), '9a2a5a', k=.03)
        for sx in (1, -1): 0
        for sx in (1, -1): p, n = Fz(S, -sx * .62, 3.98); olho(S, p, n, .86, sx=sx, iris='e0409a', brow=.12, browUp=.02)
        bochecha(S, 3.5, .82, .42, 'ff4a8a')
    with em(S, 'Bone'):
        S.add(lambda P: smax(d_ell(P, V(0, 4.12, .08), V(1.18, 1.08, 1.12)), 4.52 - .12 * P[:, 2] - P[:, 1], .05), 'e23a3a', 0); R = rotm(rx=.12, ry=.6); S.add(lambda P: smax(d_ell(P, V(-.55, 4.5, -.98), V(.85, .1, .75), R), -9 + 0 * P[:, 0], .01), 'fdfaf0', .02)
        S.torus((0, 4.55, .08), 1.1, .07, 'fdfaf0', k=.02, R=rotm(rx=-.0)); S.ell((0, 5.2, .08), (.12, .08, .12), 'fdfaf0', k=.02)
        [S.paint(lambda P, t=t: np.maximum(np.abs(P[:, 0] * np.cos(t) + (P[:, 2] - .08) * np.sin(t)) - .03, np.maximum(4.62 - P[:, 1], np.linalg.norm(P - V(0, 4.12, .08), axis=1) - 1.16)), 'a81e24') for t in np.arange(3) * np.pi / 3]
    with em(S, 'Esguicho'):
        seg(S, curva([(0, 5.15, .2), (0, 5.6, .22), (0, 6.0, .2)], 4), .1, .16, 'a8e8ff', k=.03)
        for i in range(6): t = i / 6 * TAU; seg(S, curva([(0, 5.95, .2), (np.cos(t) * .35, 6.3, .2 + np.sin(t) * .35), (np.cos(t) * .62, 6.1, .2 + np.sin(t) * .62), (np.cos(t) * .7, 5.8, .2 + np.sin(t) * .7)], 4), .12, .06, ('a8e8ff', 'f4feff')[i % 2], k=.05)
    for l, sx in LR():
        with em(S, 'Braco' + l):
            q = curva([(sx * .9, 2.75, 0), (sx * 1.5, 2.3, -.15), (sx * (1.6 if sx > 0 else 1.55), 2.75 if sx > 0 else 1.75, -.85)], 5); seg(S, q[:7], .3, .27, 'fdfaf0', k=.08); S.torus(tuple(q[6]), .25, .06, 'ece6d6', k=.02, R=frame((q[7] - q[5]) / np.linalg.norm(q[7] - q[5])) @ rotm(rx=np.pi / 2)); seg(S, q[6:], .22, .24, f, k=.05); e = q[-1]; S.add(lambda P, e=e, sx=sx: d_ell(P, e + V(0, .2 if sx > 0 else -.15, -.15), V(.3, .42, .14), rotm(rx=.4, rz=sx * .3)), f, .1)
    with em(S, 'BracoL'):  # flor de vitória-régia que ele oferece
        o = V(1.62, 3.3, -1.1); S.cap(tuple(o - V(0, .5, -.1)), tuple(o), .05, '3a9a4a', k=.02)
        for k, (n, r, y, c) in enumerate(((8, .42, .0, 'ffffff'), (7, .3, .1, 'ff9ac8'))): [S.add(lambda P, t=t, r=r, y=y: d_ell(P, o + V(np.cos(t) * r * .75, y + .1, np.sin(t) * r * .75), V(.24, .07, .12), rotm(rz=.5) if 0 else frame(V(np.cos(t), .9, np.sin(t)) / 1.35, V(0, 1, 0)) @ rotm(rx=np.pi / 2, rz=0)), c, .02) for t in np.arange(n) / n * TAU + k * .3]
        S.ell(tuple(o + V(0, .2, 0)), (.12, .1, .12), 'ffd23a', k=.02)
    return S

@reg
def panela():  # Panela de Pressão Apitona: tampa travada, luva de forno e feijão grudado
    S = novo('panela'); m = 'c4ccd6'; k_ = '2a2630'; S.mats = [('d8302a', 'pano'), ('fff0e0', 'pano'), ('2a2630', 'liso'), ('5a2418', 'liso')]
    S.cyl((0, 1.65, 0), 1.75, 2.1, m, rad=.22, k=0); S.cyl((0, .72, 0), 1.7, .32, '8a94a2', rad=.1, k=.06); S.torus((0, 2.62, 0), 1.76, .11, 'dfe5ec', k=.05)
    for c, r in (((1.5, 1.2, -1.0), .5), ((-1.3, 2.2, 1.1), .45)): S.carve(lambda P, c=V(*c), r=r: np.linalg.norm(P - c - c * V(.22, 0, .22), axis=1) - r, 'a8b0bc', k=.22)
    S.paint(lambda P: np.maximum(1.05 - P[:, 1] + .3 * pintura.fbm(P, 1.7), -9 + 0 * P[:, 0]) * -1 + 0, m) if False else None
    S.paint(lambda P: P[:, 1] - .95 - .55 * (pintura.fbm(P * V(1.4, .7, 1.4), 1.5) - .3), '6e5a56', soft=.35)  # queimado do fogão
    with em(S, 'Tampa'):
        S.torus((0, 2.76, 0), 1.72, .1, 'd8302a', k=.0); S.add(lambda P: smax(d_ell(P, V(0, 2.72, 0), V(1.86, .82, 1.86)), 2.78 - P[:, 1], .08), 'dfe5ec', .03); S.torus((0, 2.86, 0), 1.84, .1, m, k=.05); S.torus((0, 3.3, 0), 1.1, .05, m, k=.06)
        S.rbox((0, 3.62, .85), (.2, .13, 1.0), .1, k_, k=.03, R=rotm(rx=-.2)); S.rbox((0, 3.38, 2.35), (.24, .17, .8), .13, k_, k=.04); [S.ell((0, 3.62 - i * .07, .5 + i * .55), (.08, .05, .08), 'c8ccd4', k=.0) for i in range(3)]; S.paint(lambda P: np.maximum(np.abs(P[:, 2] - 2.75) - .08, np.abs(P[:, 1] - 3.4) - .3) + np.where(np.abs(P[:, 0]) > .4, 9, 0), 'd8302a')
        S.cyl((.72, 3.42, -.6), .14, .2, 'd8302a', rad=.05, k=.03)
    with em(S, 'Valve'):
        S.cyl((0, 3.7, 0), .22, .4, 'c8a24a', rad=.05, k=.0); S.cyl((0, 3.98, 0), .36, .16, k_, rad=.06, k=.0); S.ell((0, 4.25, 0), (.24, .26, .24), 'd8302a', k=.03); S.cyl((0, 4.5, 0), .1, .12, 'c8a24a', rad=.03, k=.01)
        for i in range(8): t = i / 8 * TAU; S.cap((np.cos(t) * .36, 3.93, np.sin(t) * .36), (np.cos(t) * .36, 4.03, np.sin(t) * .36), .05, k_, k=.02)
    for l, sx in LR():
        S.rbox((sx * 1.98, 2.28, 0), (.26, .13, .42), .11, k_, k=.03); [S.ell((sx * 1.86, 2.28, z), (.07, .07, .07), 'c8ccd4', k=.0) for z in (-.52, .52)]
        with em(S, 'Braco' + l):  # luva de forno xadrez na cintura
            q = curva([(sx * 1.7, 1.95, -.3), (sx * 2.5, 1.7, -.5), (sx * 2.15, 1.15, -1.15)], 4); seg(S, q, .17, .15, '8a94a2', k=.05); e = q[-1]; S.torus(tuple(q[-2]), .25, .09, 'fff0e0', k=.03, R=frame((q[-1] - q[-3]) / np.linalg.norm(q[-1] - q[-3])) @ rotm(rx=np.pi / 2))
            S.ell(tuple(e + V(-sx * .08, -.12, -.15)), (.34, .4, .3), 'd8302a', k=.06); S.cap(tuple(e + V(-sx * .1, .05, -.3)), tuple(e + V(-sx * .3, .28, -.5)), .16, 'd8302a', rb=.14, k=.06)
            o = e + V(-sx * .08, -.12, -.15); S.paint(lambda P, o=o, e=e: np.maximum(np.minimum(np.abs(((P - o)[:, 0] * 5) % 1 - .5), np.abs(((P - o)[:, 1] * 5) % 1 - .5)) - .1, np.linalg.norm(P - o, axis=1) - .55), 'fff0e0')
        with em(S, 'Pe' + l): S.cap((sx * .95, .6, -.4), (sx * 1.0, .2, -.45), .24, k_, rb=.3, k=.05); S.ell((sx * 1.0, .2, -.6), (.32, .22, .42), k_, k=.06)
    q = np.random.default_rng(2)
    for i in range(7): t = q.uniform(.7, 2.4) * (1 if i % 2 else -1); p = pele(S, (np.sin(t) * 1.9, q.uniform(1.2, 2.5), -np.cos(t) * 1.9)); S.ell(tuple(p), (.13, .17, .1), '5a2418', k=.02, R=frame(S.normal(p[None])[0]) @ rotm(rz=t))
    rosto(S, 2.0, .7, .92, '3a62c8', brow=.55, browUp=-.12); bochecha(S, 1.42, 1.25, .46, 'ff6a4a')
    labio(S, 1.2, 1.35)
    return S

@reg
def orelhao():  # Orelhão Fofoqueiro: casca de ovo de fibra, fone-boca de tagarela, ficha caindo e recado colado
    S = novo('orelhao'); f = 'ff7a1a'; S.mats = [('ff7a1a', 'liso'), ('2a2a34', 'liso'), ('b8c2cc', 'metal'), ('fff6e0', 'pano')]
    ovo = lambda P, e=0.: d_ell(P, V(0, 2.75, .35), V(1.75 + e, 1.95 + e, 1.6 + e))
    S.add(lambda P: smax(ovo(P), -d_ell(P, V(0, 2.62, -.9), V(1.36, 1.55, 1.1)), .12), f, 0); S.add(lambda P: smax(np.abs(ovo(P) + .06) - .08, np.abs(d_ell(P, V(0, 2.62, -.9), V(1.36, 1.55, 1.1))) - .1, .06), 'ffb03a', .04)
    S.ell((0, 2.55, .05), (1.32, 1.45, .72), 'ffcf7a', k=.0)  # rosto lá dentro, protegido da chuva
    S.cyl((0, .62, .5), .32, .9, 'b8c2cc', rad=.05, k=.04); S.ell((0, 4.72, .4), (.3, .12, .3), 'ffb03a', k=.06)
    for a, y in ((.55, 3.9), (-.6, 3.7), (2.2, 3.0), (-2.4, 2.6)): p = pele(S, (np.sin(a) * 1.8, y, .35 + np.cos(a) * 1.6)); S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .16, 'ffa04a', soft=.12)
    # recados na casca: coração, "amo", ficha desenhada
    p = V(1.55, 2.6, -.35); S.rbox((1.72, 2.55, .2), (.05, .42, .32), .03, 'fff6e0', k=.0, R=rotm(rz=.08, rx=.1)); [S.paint(lambda P, y=y: np.maximum(np.maximum(np.abs(P[:, 1] - y) - .035, np.abs(P[:, 2] - .2) - .2), 1.55 - P[:, 0]), '3a5ac8') for y in (2.75, 2.6, 2.45)]
    with em(S, 'Teclado'):  # aparelho de metal com teclas e fenda de ficha
        S.rbox((0, 1.18, -.72), (.62, .4, .16), .09, 'b8c2cc', k=.02, R=rotm(rx=.25)); [S.rbox((x * .26, 1.28 + y * .2, -.93 + y * .06), (.09, .07, .05), .03, '2a2a34', k=.0, R=rotm(rx=.25)) for x in (-1, 0, 1) for y in (-1, 0, 1)]; S.ell((.46, 1.48, -.82), (.1, .14, .06), 'ffd23a', k=.0)
    for l, sx in LR():
        with em(S, 'Braco' + l):
            if sx > 0:
                seg(S, curva([(1.5, 2.1, .1), (2.25, 1.75, -.2), (2.15, 2.5, -.85)], 5), .2, .17, f, k=.08); mao(S, (2.1, 2.65, -1.0), (-.35, .6, -.7), 'ffb03a', r=.26, pol=1, fecha=.8)
                a, b = V(1.72, 2.15, -1.35), V(2.1, 3.35, -1.15); S.cap(tuple(a), tuple(b), .13, '2a2a34', k=.0); d = V(-.8, .15, .1); [S.cap(tuple(e), tuple(e + d * .32), .24, '2a2a34', rb=.27, k=.05) for e in (a, b)]; [S.ell(tuple(e + d * .52), (.1, .2, .2), '5a5a68', k=.0) for e in (a, b)]
                h = [a + V(0, -.12, 0) + (V(.35, 1.0, -.55) - a) * t + V(0, -.75 * np.sin(np.pi * t), 0) + V(np.cos(t * 50) * .09, np.sin(t * 50) * .09, 0) for t in np.linspace(0, 1, 60)]; seg(S, h, .055, .055, '3a3a48', k=.0)
            else: seg(S, curva([(-1.5, 2.1, .1), (-2.2, 2.2, -.3), (-1.55, 2.15, -1.15)], 5), .2, .17, f, k=.08); mao(S, (-1.4, 2.2, -1.2), (.75, .55, -.1), 'ffb03a', r=.25, pol=-1, fecha=.1)
        with em(S, 'Pe' + l): sapato(S, sx * .52, -.1, '3a5ac8', 'fffaf0', r=.4, L=.56); S.cap((sx * .2, .5, .35), (sx * .5, .35, .1), .16, 'b8c2cc', k=.05)
    for sx in (1, -1): p, n = Fz(S, -sx * .55, 3.0); olho(S, p, n, .84, sx=sx, iris='2a9ae0', )
    bochecha(S, 2.35, .92, .4, 'ff6a5a'); labio(S, 2.02, 1.3)
    return S

@reg
def galinha():  # Galinha de Botina: peito estufado, rabo em leque, botina de bico de ferro chutando
    S = novo('galinha'); S.mat = 'liso'; f = 'fffaf0'; S.mats = [('8a4a24', 'madeira'), ('b8c2cc', 'metal'), ('e8302a', 'liso'), ('ffb01e', 'liso'), ('2a6ac8', 'pano')]
    S.ell((0, 2.15, .15), (1.35, 1.2, 1.5), f, k=0); S.ell((0, 2.2, -.85), (1.0, 1.05, .8), f, k=.35); S.ell((0, 1.6, .55), (1.05, .72, 1.05), 'f4dcb8', k=.3)
    pelo(S, (0, 1.85, .3), (1.32, 1.05, 1.45), 70, .42, 'f0dcc0', seed=3, filtro=lambda d: d[1] < .25 and d[2] > -.75, cai=.7, base=.2, k=.09, ponta='d8a878')
    with em(S, 'Head'):
        S.cap((0, 2.7, -.55), (0, 3.6, -.75), .82, f, rb=.72, k=.3); S.ell((0, 3.95, -.8), (.86, .8, .8), f, k=.2)
        pelo(S, (0, 2.85, -.6), (.88, .5, .82), 34, .42, 'ffe2ae', seed=7, filtro=lambda d: abs(d[1]) < .85, cai=1.1, base=.16, k=.05, ponta='f0a85a')
        S.add(lambda P: d_cone(P, V(0, 3.88, -1.5), V(0, 3.72, -2.15), .3, .06), 'ffb01e', .03); S.add(lambda P: d_cone(P, V(0, 3.66, -1.48), V(0, 3.52, -1.88), .2, .05), 'e8901a', .02); [S.ell((sx * .12, 3.95, -1.76), (.035, .03, .05), '7a4a0a', k=.0) for sx in (1, -1)]
        for sx in (1, -1): p, n = Fz(S, -sx * .46, 4.08); olho(S, p, n, .74, sx=sx, iris='ff9a1a', brow=.45, browUp=-.12)
        bochecha(S, 3.65, .62, .34, 'ff7a7a')
    with em(S, 'Crista'): [S.cap((0, 4.6, z), (0, 4.6 + h, z + .16), .2, 'e8302a', rb=.17, k=.1) for z, h in ((-1.25, .3), (-.92, .55), (-.55, .62), (-.2, .4))]
    with em(S, 'Barbela'): [S.cap((sx * .12, 3.45, -1.55), (sx * .15, 3.05, -1.62), .12, 'e8302a', rb=.17, k=.06) for sx in (1, -1)]
    with em(S, 'Cauda'):
        for i in range(7): a = (i - 3) * .3; d = V(np.sin(a), 1.25 * np.cos(a), .75); d /= np.linalg.norm(d); o = V(np.sin(a) * .3, 2.5, 1.35); S.add(lambda P, o=o, d=d, a=a: d_ell(P, o + d * .85, V(.3, 1.0, .11), frame(V(0, -.5, 1) / 1.118, d) if 0 else rotm(rx=.6, rz=-a)), (f, 'ffd9a0')[i % 2], .05)
        [S.paint(lambda P, a=a: np.linalg.norm(P - V(np.sin(a) * 1.6, 2.6 + 1.5 * np.cos(a), 2.4), axis=1) - .5, 'e07a3a', soft=.3) for a in (-.9, -.6, -.3, 0, .3, .6, .9)]
    for l, sx in LR():
        with em(S, 'Asa' + l):  # três fileiras de penas
            S.ell((sx * 1.28, 2.35, .1), (.26, .72, .95), f, k=.08, R=rotm(rz=sx * .2, rx=-.3))
            for r_ in range(2):
                for i in range(4): a = V(sx * (1.42 + r_ * .06), 2.35 - r_ * .32, -.35 + i * .36 + r_ * .15); S.cap(tuple(a), tuple(a + V(sx * .08, -.42, .32)), .2, ('ffe8c4', 'ffd9a0')[r_], rb=.11, k=.04)
        with em(S, 'Pe' + l):
            ch = sx > 0; x, y, z = sx * .62, (.55 if ch else 0), (-.55 if ch else .1); S.cap((sx * .55, 1.25, .1), (x, y + .75, z + .25), .15, 'ffb01e', k=.05)
            R = rotm(rx=-.5 if ch else 0); o = V(x, y + .3, z); W = lambda q: tuple(o + R @ V(*q)); S.cap(W((0, .45, .22)), W((0, .05, .15)), .33, '8a4a24', rb=.36, k=.04); S.cap(W((0, -.02, .1)), W((0, -.05, -.42)), .32, '8a4a24', rb=.34, k=.08); S.add(lambda P, o=o, R=R: smax(np.linalg.norm(P - (o + R @ V(0, -.03, -.5)), axis=1) - .37, ((P - o) @ R)[:, 2] + .42, .03), 'b8c2cc', .01)
            S.rbox(W((0, -.32, -.18)), (.36, .08, .62), .06, '2a2a34', k=.0, R=R); S.torus(W((0, .55, .22)), .33, .07, 'fff0d0', k=.02, R=R); [S.cap(W((-.18, .1 + i * .13, -.2 + i * .1)), W((.18, .16 + i * .13, -.2 + i * .1)), .035, 'fff0d0', k=.0) for i in range(3)]
    return S

@reg
def picole():  # Picolé Friorento: mordida na quina, calda escorrendo, xale de tricô, gorro e nariz pingando
    S = novo('picole'); a = 'ffb52e'; r = 'ff4a78'; S.mat = 'gelo'; S.mats = [('e8b878', 'madeira'), ('3a9ad8', 'pano'), ('fff6e8', 'pano'), ('f0483a', 'pano'), ('ffd46a', 'liso')]
    S.add(lambda P: d_rbox(P, V(0, 3.05, 0), V(1.42, 1.75, .82), .62) + .06 * np.exp(-((np.abs(P[:, 0]) - .5) / .1) ** 2) * (P[:, 1] < 2.6), a, 0)
    S.add(lambda P: smax(d_rbox(P, V(0, 3.05, 0), V(1.48, 1.81, .88), .64), 4.22 + .16 * np.sin(P[:, 0] * 4.2 + P[:, 2] * 3) - P[:, 1], .06), r, .03)
    S.carve(lambda P: np.minimum.reduce([np.linalg.norm(P - V(x, y, -.3), axis=1) - q for x, y, q in ((1.5, 1.95, .34), (1.62, 2.4, .28), (1.2, 1.55, .3))]), 'fff0c8', k=.03)
    S.rbox((0, .82, 0), (.34, .8, .15), .13, 'e8b878', k=.0); S.paint(lambda P: np.maximum(P[:, 1] - 1.1, np.abs(np.sin(P[:, 0] * 16 + np.sin(P[:, 1] * 3))) - .22), 'c8904a', soft=.1)
    [S.cap((x, 1.5, z), (x, 1.5 - h, z), .22, a, rb=.12, k=.14) for x, z, h in ((-.85, -.35, .45), (.72, -.3, .7), (.95, .3, .35), (-.3, .4, .55))]
    with em(S, 'Poca'): S.add(lambda P: smax(d_ell(P, V(.05, .1, 0), V(1.15, .2, .85)) - .08 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 5), .01 - P[:, 1], .02), 'ffd46a', .05); S.ell((.72, .48, -.3), (.11, .16, .11), 'ffd46a', k=.0)
    with em(S, 'Manta'):  # cachecol de tricô: duas voltas e pontas com franja
        for y, w in ((1.98, 0), (2.26, .05)): S.add(lambda P, y=y, w=w: np.sqrt(d_rbox(P * V(1, 0, 1), V(0, 0, 0), V(1.5 - w, 9, .92), .64) ** 2 + (P[:, 1] - y - .05 * P[:, 0] * (-1 if w else 1)) ** 2) - .23 - .03 * np.sin((P[:, 0] - P[:, 2] + P[:, 1] * 1.2) * 13), '3a9ad8', .02)
        S.paint(lambda P: np.abs(((P[:, 0] - P[:, 2]) * .9) % 1 - .5) - .2, 'fff6e8')
        for x, L, z in ((-.62, 1.05, -1.18), (-.95, .75, -1.08)): S.rbox((x, 2.0 - L / 2, z), (.2, L / 2, .1), .08, '3a9ad8', k=.03, R=rotm(rz=-.1)); S.paint(lambda P, x=x, L=L: np.maximum(np.abs(((P[:, 1]) * 2.4) % 1 - .5) - .2, np.maximum(np.abs(P[:, 0] - x) - .3, P[:, 1] - 1.82)), 'f0483a'); [S.cap((x - .12 + i * .12 - .05, 2.0 - L, z), (x - .15 + i * .13 - .07, 1.78 - L, z), .06, 'fff6e8', rb=.05, k=.02) for i in range(3)]
    for l, sx in LR():
        with em(S, 'Braco' + l): seg(S, curva([(sx * 1.4, 2.45, -.1), (sx * 1.95, 2.05, -.5), (sx * 1.25, 1.9 + (.18 if sx > 0 else 0), -1.35)], 5), .2, .17, a, k=.08); mao(S, (sx * 1.02, 1.98 + (.18 if sx > 0 else 0), -1.45), (-sx, .15, -.1), 'ffd46a', r=.25, pol=sx, fecha=.6)
    with em(S, 'Gorro'):
        S.add(lambda P: smax(d_ell(P, V(0, 4.62, 0), V(1.55, 1.05, 1.08)) - .035 * np.abs(np.sin(np.arctan2(P[:, 0], P[:, 2]) * 11)), 4.72 - .1 * P[:, 0] - P[:, 1], .05), 'f0483a', 0); S.add(lambda P: smax(np.abs(d_ell(P, V(0, 4.62, 0), V(1.6, 1.1, 1.13))) - .12, np.abs(P[:, 1] - 4.76 + .1 * P[:, 0]) - .2, .07), 'fff6e8', .02)
        S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 5.2 - .09 * np.sin(np.arctan2(P[:, 0], P[:, 2]) * 11)) - .07, 5.0 - P[:, 1]), 'ffe06a')
        for sx in (1, -1): S.ell((sx * 1.42, 4.05, 0), (.2, .5, .42), 'f0483a', k=.08); S.cap((sx * 1.46, 3.65, 0), (sx * 1.5, 3.05, 0), .06, 'fff6e8', k=.03); S.add(rugoso(lambda P, sx=sx: np.linalg.norm(P - V(sx * 1.5, 2.95, 0), axis=1) - .19, .1, 9.), 'fff6e8', .02)
    with em(S, 'Pompom'): S.add(rugoso(lambda P: np.linalg.norm(P - V(.1, 5.85, 0), axis=1) - .42, .22, 7.), 'fff6e8', 0)
    rosto(S, 3.62, .56, .86, '4ac0f0', brow=-.35); bochecha(S, 3.08, 1.0, .4, '9a7aff'); labio(S, 2.82, 1.15)
    S.ell((0, 3.28, -.86), (.15, .13, .13), 'ff6a5a', k=.03); S.cap((.03, 3.16, -.95), (.04, 3.04, -.98), .05, 'c8f4ff', rb=.08, k=.02)
    return S

@reg
def melancia():  # Melancia Banguela: fatia gorda de verdade, chapéu de palha, um dente só e caroço na mira
    S = novo('melancia'); v = 'ff4a4a'; S.mat = 'fruta'; S.mats = [('e8c060', 'madeira'), ('e8302a', 'pano')]
    o = V(0, 3.35, 0); disco = lambda P, r, z: np.maximum(np.linalg.norm((P - o)[:, :2] / V(1.0, .95), axis=1) - r, np.abs(P[:, 2]) - z); topo = lambda P: P[:, 1] - 3.42 - .1 * np.sin(P[:, 0] * 3.1)
    S.add(lambda P: smax(disco(P, 2.3, .74), topo(P), .14) - .1, '2a8a3a', 0); S.paint(lambda P: np.maximum(np.sin(np.arctan2(P[:, 1] - 3.35, P[:, 0]) * 17 + np.sin(P[:, 2] * 5) * .6) + .1, 2.18 - np.linalg.norm((P - o)[:, :2] / V(1, .95), axis=1)), '0f5a26', soft=.2)
    S.add(lambda P: smax(disco(P, 2.0, .8), topo(P) - .05, .06) - .06, 'e8f6c0', .02); S.add(lambda P: smax(disco(P, 1.82, .8), topo(P) - .1, .12) - .08 + .03 * pintura.ruido(P, 9.), v, .02)
    S.paint(lambda P: np.abs(np.linalg.norm((P - o)[:, :2], axis=1) - 1.78) - .06, 'ff9a8a', soft=.12); S.carve(lambda P: np.minimum(np.linalg.norm(P - V(-1.5, 3.7, -.3), axis=1) - .42, np.linalg.norm(P - V(-1.98, 3.55, 0), axis=1) - .4), 'ff7a6a', k=.03)
    for x, y in ((-1.45, 2.6), (-1.0, 1.95), (1.42, 2.75), (1.1, 1.98), (-.45, 1.72), (.55, 1.7), (.05, 3.1), (-1.25, 3.12), (1.6, 3.2)):
        p, n = Fz(S, x, y); S.ell(tuple(p + n * .01), (.085, .13, .06), '2a1418', k=.02, R=rotm(rz=x * .4)); S.ell(tuple(p + n * .055 + V(-.02, .04, 0)), (.02, .03, .015), 'ffffff', k=.0)
    [S.cap((x, 1.55, -.7), (x, 1.2 - h, -.72), .1, 'ff6a5a', rb=.13, k=.08) for x, h in ((-.75, .0), (.85, .12))]
    with em(S, 'Chapeu'):
        R = rotm(rz=-.16, rx=.06); c = V(.25, 3.62, 0); S.add(lambda P: d_ell(P, c, V(1.55, .11, 1.35), R) - .02 * np.sin(np.linalg.norm((P - c)[:, [0, 2]], axis=1) * 30), 'e8c060', 0); S.add(lambda P: smax(d_ell(P, c + V(.02, .1, 0), V(.82, .82, .78), R) - .015 * np.sin(P[:, 1] * 34), -((P - c) @ R[:, 1]), .04), 'e8c060', .05); S.paint(lambda P: np.abs((P - c) @ R[:, 1] - .22) - .11 + np.where(np.linalg.norm((P - c)[:, [0, 2]], axis=1) > .95, 9, 0), 'e8302a')
        [S.cap(tuple(c + R @ V(np.cos(a) * 1.45, 0, np.sin(a) * 1.25)), tuple(c + R @ V(np.cos(a) * 1.75, (-.1, .12)[i % 2], np.sin(a) * 1.52)), .05, 'f4d88a', rb=.02, k=.0) for i, a in enumerate(np.linspace(.2, TAU, 9))]
    for l, sx in LR():
        with em(S, 'Braco' + l): seg(S, curva([(sx * 1.85, 2.45, 0), (sx * 2.5, 2.1, -.25), (sx * (2.75 if sx > 0 else 2.3), 2.75 if sx > 0 else 1.75, -.6)], 5), .2, .16, '2a8a3a', k=.08); (mao(S, (2.78, 2.92, -.65), (.1, 1, -.2), '4ab04a', r=.26, pol=-1, fecha=.05, up=V(0, 0, 1)) if sx > 0 else punho(S, (-2.18, 1.7, -.75), (.6, .1, -.6), '4ab04a', r=.27, pol=1))
        with em(S, 'Perna' + l): seg(S, [(sx * .62, 1.25, 0), (sx * .66, .5, 0)], .2, .18, '2a8a3a', k=.08); sapato(S, sx * .66, -.1, 'fff4e0', '2a6ac8', r=.38, L=.52); S.rbox((sx * .66, .5, -.28), (.3, .07, .1), .05, '2a6ac8', k=.02)
    rosto(S, 2.78, .62, .86, '3ab04a'); bochecha(S, 2.32, 1.05, .42, 'ffd0b8'); labio(S, 2.1, 1.3)
    return S

@reg
def chinelo():  # Chinelo Voador: tira de borracha, asas de verdade e a marca do pé de quem jogou
    S = novo('chinelo'); a = '2a78e0'; b = 'fff2dc'; S.mats = [('2a78e0', 'liso'), ('ffd23a', 'liso'), ('ffffff', 'pena'), ('dff0ff', 'pena'), ('fff2dc', 'liso')]
    def forma(P, e): x, y = P[:, 0], P[:, 1]; t = np.clip((y - .35) / 4.3, 0, 1); w = .93 + .13 * np.sin((t - .52) * 5.2) - .06 * np.cos(t * 9.); q = np.stack([x + .1 * np.sin(t * 3), y - 2.7], 1); return (smin(np.linalg.norm(q - V(.0, 1.02), axis=1) - 1.16, smin(np.linalg.norm(q + V(0, 1.35), axis=1) - .92, d_box2(q, .72, 1.2), .5), .5) - e) * .9
    cur = lambda P: P[:, 2] - .16 * np.sin((P[:, 1] - .3) * 1.15)
    with em(S, ''):
        S.add(lambda P: smax(forma(P, .05), np.abs(cur(P) - .16) - .16, .07), a, 0); S.add(lambda P: smax(forma(P, .03), np.abs(cur(P) + .06) - .07, .04), 'ffd23a', .01); S.add(lambda P: smax(forma(P, -.02), np.abs(cur(P) + .2) - .1, .05), b, .01)
        [S.paint(lambda P, y=y: np.maximum(np.abs(np.abs(P[:, 0]) * .5 + P[:, 1] - y) - .05, .24 - cur(P)), '0f4aa0') for y in np.arange(.6, 5, .28)]
        S.paint(lambda P: np.minimum(d_ell(P, V(.05, 1.0, -.25), V(.5, .42, .5)), np.minimum.reduce([d_ell(P, V(x, y, -.2), V(r, r * 1.15, .5)) for x, y, r in ((-.5, 4.5, .13), (-.22, 4.66, .14), (.1, 4.7, .15), (.48, 4.62, .21))])), 'e0c49a', soft=.12)
    with em(S, 'Tira'):  # tira em V grossa, com a florzinha
        for sx in (1, -1): seg(S, curva([(0, 4.2, -.35), (sx * .32, 3.95, -.72), (sx * .86, 3.5, -.66), (sx * 1.12, 3.12, -.1)], 5), .16, .2, 'ff5a3a', k=.05)
        S.cap((0, 4.22, -.1), (0, 4.2, -.42), .12, 'ff5a3a', k=.04); [S.ell((np.cos(t) * .19, 4.25 + np.sin(t) * .19, -.58), (.15, .15, .08), 'ffffff', k=.02) for t in np.arange(5) * TAU / 5 + .3]; S.ell((0, 4.25, -.66), (.11, .11, .07), 'ffd23a', k=.0)
    for l, sx in LR():
        with em(S, 'Asa' + l):
            o = V(sx * .95, 2.75, .25)
            for r_, (n, L, y0, c) in enumerate(((6, 1.55, 0, 'ffffff'), (5, 1.0, .06, 'dff0ff'))):
                for i in range(n): t = i / (n - 1); an = 1.05 - t * 1.75; d = V(sx * np.cos(an), np.sin(an), .22 * np.sin(t * 3)); e = o + V(sx * .3, .25 - t * .3, -r_ * .12); S.cap(tuple(e), tuple(e + d * L * (1 - .3 * t)), .13, c, rb=.19 - .05 * t, k=.03)
            seg(S, curva([tuple(o), tuple(o + V(sx * .5, .55, -.1)), tuple(o + V(sx * 1.0, 1.15, -.05))], 4), .2, .15, 'ffffff', k=.06)
    rosto(S, 2.42, .52, .82, '2f8ae8', brow=.55, browUp=-.1); bochecha(S, 1.92, .72, .34, 'ff8a7a'); labio(S, 1.62, 1.15)
    return S

@reg
def nuvem():  # Nuvem Chorona: cachos de algodão, lenço de bolinha, capa de chuva nenhuma, poça embaixo
    S = novo('nuvem'); b = 'eef4ff'; c = 'b4c4ea'; S.mat = 'liso'; S.mats = [('ffe06a', 'pano'), ('ff6a8a', 'pano')]
    B = [((0, 3.0, 0), 1.35, b), ((1.15, 2.85, .1), .95, b), ((-1.2, 2.8, .1), 1.0, b), ((.6, 3.85, .1), .92, 'ffffff'), ((-.55, 4.0, .05), .98, 'ffffff'), ((1.75, 2.55, .15), .62, 'dfe8fa'), ((-1.85, 2.5, .1), .66, 'dfe8fa'), ((.1, 2.25, .1), 1.05, c), ((.95, 2.15, .15), .72, c), ((-.95, 2.12, .1), .76, c), ((0, 3.2, .95), .95, 'dfe8fa'), ((1.35, 3.45, .35), .6, b), ((-1.45, 3.5, .35), .6, b)]
    for p, r, q in B: S.ell(p, (r, r * .94, r * .95), q, k=.12)
    q = np.random.default_rng(4)  # cachinhos em espiral
    for x, y in ((-.55, 4.45), (.75, 4.2), (-1.45, 3.05), (1.5, 2.95), (-1.0, 3.75), (1.2, 3.65)):
        p, n = Fz(S, x, y); R = frame(n); w = [p + R[:, 0] * np.cos(t) * (.08 + t * .045) + R[:, 1] * np.sin(t) * (.08 + t * .045) - n * .02 for t in np.linspace(0, 7.5, 16)]; seg(S, w, .05, .085, 'ffffff' if y > 3.5 else b, k=.05)
    for x, z in ((-.95, -.3), (0, -.5), (.95, -.25), (-.45, .4), (.5, .45)):
        with em(S, ''): S.cap((x, 1.5, z), (x, 1.15, z), .13, c, rb=.05, k=.1)
    for i, (x, z, y) in enumerate(((-.95, -.35, .85), (0, -.6, .55), (.95, -.3, .95), (-.45, .4, .6), (.5, .5, .8))):
        with em(S, 'Gota%d' % (i + 1)): S.cap((x, y + .28, z), (x, y, z), .03, '5ab8ff', rb=.15, k=.0); S.ell((x - .05, y + .04, z - .12), (.04, .06, .03), 'ffffff', k=.0)
    with em(S, 'Poca'):
        S.add(lambda P: smax(d_ell(P, V(0, .08, 0), V(1.7, .17, 1.15)) - .06 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 6), .01 - P[:, 1], .02), '5ab8ff', 0); [S.torus((x, .22, z), r, .035, 'd8f4ff', k=.02) for x, z, r in ((0, -.55, .36), (-.85, -.1, .26), (.85, -.15, .28))]
    with em(S, 'Arco'):  # pedacinho de arco-íris que ela esconde atrás
        for i, h in enumerate(('ff5a5a', 'ffa03a', 'ffe04a', '5ac86a', '4a9aff', '9a6aff')): r = 1.75 - i * .14; S.add(lambda P, r=r: smax(np.hypot(np.hypot(P[:, 0] - .95, P[:, 1] - 3.35) - r, P[:, 2] - .85) - .09, 3.0 - P[:, 1], .02), h, .0)
    for l, sx in LR():
        with em(S, 'Braco' + l): seg(S, curva([(sx * 1.85, 2.5, -.1), (sx * 2.2, 2.0, -.7), (sx * 1.35, 2.1 if sx > 0 else 1.7, -1.35)], 5), .25, .2, 'dfe8fa', k=.12); mao(S, (sx * 1.22, 2.22 if sx > 0 else 1.7, -1.42), (-sx * .5, .7 if sx > 0 else -.1, -.4), b, r=.25, pol=sx, fecha=.6)
    with em(S, 'BracoL'):  # lenço encharcado
        o = V(1.12, 2.45, -1.75); [S.add(lambda P, a=a: d_ell(P, o + V(np.sin(a) * .3, .16 * np.cos(a * 1.3) , .05 * a), V(.2, .46, .11), rotm(rz=-a)), 'ff6a8a', .06) for a in (-1.1, -.5, 0, .5, 1.1)]; S.ell(tuple(o + V(0, -.2, 0)), (.24, .18, .16), 'ff6a8a', k=.08); [S.paint(lambda P, e=o + V(x, y, 0): np.linalg.norm((P - e)[:, :2], axis=1) - .075 + np.where(P[:, 2] > -1.55, 9, 0), 'ffffff') for x, y in ((0, .3), (.3, .25), (-.3, .25), (.55, .08), (-.55, .08), (0, .02))]
    rosto(S, 3.05, .66, .98, '5ab8f8', brow=-.5); bochecha(S, 2.5, 1.12, .46, 'ff9ac0'); labio(S, 2.35, 1.3)
    for sx in (1, -1): p = pele(S, (sx * .8, 2.5, -1.3)); seg(S, [tuple(p + V(-sx * .02, .22, 0)), tuple(p), tuple(p + V(sx * .04, -.32, .06))], .05, .12, '7accff', k=.03)
    return S

def chama(S, pts, r, cor, k=.12, m=5):  # língua de fogo: gorda embaixo, ponta fina e torta
    q = curva(pts, m); n = len(q) - 1
    for i in range(n): f = lambda t: r * (1 - t) ** .8 + .035; S.cap(tuple(q[i]), tuple(q[i + 1]), f(i / n), cor, rb=f((i + 1) / n), k=k)
def fogo(S, o, R0, h, n, cores, seed=1, abre=.35, rr=.3, k=.12, a0=0., vai=TAU):  # coroa de línguas em volta de um eixo
    g = np.random.default_rng(seed); o = V(*o)
    for i in range(n):
        a = a0 + vai * i / n + g.uniform(-.12, .12); d = V(np.cos(a), 0, np.sin(a)); H = h * g.uniform(.72, 1.15); s = g.choice((-1, 1)) * .22 * H; t = V(-d[2], 0, d[0])
        chama(S, [tuple(o + d * R0), tuple(o + d * (R0 + abre * H * .45) + V(0, H * .35, 0) + t * s), tuple(o + d * (R0 + abre * H * .3) + V(0, H * .7, 0) - t * s * .6), tuple(o + d * (R0 * .8) + V(0, H, 0) + t * s * .9)], rr * g.uniform(.8, 1.15), cores[i % len(cores)], k=k)

@reg
def caixadagua():  # Caixa-d'Água: um mar inteiro na cabeça, com barquinho, peixe pulando e torneira no lugar da mão
    S = novo('caixadagua'); a = '2a7ae0'; e = '1a4a9a'; S.mat = 'liso'; S.mats = [('b8c4d0', 'metal'), ('8a5a34', 'madeira')]
    S.cyl((0, 2.15, 0), 1.75, 2.5, a, rad=.3, k=0)
    for y in (1.35, 1.85, 2.95): S.torus((0, y, 0), 1.74, .075, '4a9af4', k=.06)
    for i in range(18): t = i / 18 * TAU; S.cap((np.sin(t) * 1.74, 1.2, np.cos(t) * 1.74), (np.sin(t) * 1.74, .98, np.cos(t) * 1.74), .07, e, k=.05) if np.cos(t) > -.7 else None
    S.torus((0, 3.38, 0), 1.78, .15, '4a9af4', k=.04)
    with em(S, 'Mar'):  # crista de onda no topo
        S.add(lambda P: smax(d_ell(P, V(0, 3.4, 0), V(1.66, .42, 1.66)) - .09 * np.sin(P[:, 0] * 3.2 + 1) * np.cos(P[:, 2] * 2.6), 3.3 - P[:, 1], .05), '5ad0ff', 0)
        w = curva([(-1.25, 3.5, .5), (-1.1, 4.5, .55), (-.35, 5.1, .5), (.4, 4.85, .4), (.5, 4.35, .3), (.15, 4.25, .25)], 6); n = len(w); [S.cap(tuple(w[i] + V(0, 0, z)), tuple(w[i + 1] + V(0, 0, z)), .42 - .27 * i / n, '3ab0f4', rb=.42 - .27 * (i + 1) / n, k=.16) for z in (-.35, 0, .35) for i in range(n - 1)]
        for i in range(9): p = w[int(n * (.45 + .055 * i))]; S.ell(tuple(p + V(.02, -.02, -.42 + (i % 3) * .4)), (.17, .14, .17), 'f4fdff', k=.08)
        S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 1] * 4.6 + P[:, 0] * 2.2)) - .16, 3.75 - P[:, 1]), 'a8ecff', soft=.12)
        for x, z, r in ((-1.2, -.7, .2), (-.8, -1.05, .16), (1.25, .3, .18), (.2, -1.35, .14)): S.ell((x, 3.62, z), (r, r * .7, r), 'f4fdff', k=.06)
    with em(S, 'Barco'):  # barquinho de papel com bandeira
        o = V(.72, 3.95, -.75); S.add(lambda P: smax(smax(d_ell(P, o + V(0, .1, 0), V(.62, .36, .3)), (P - o)[:, 1] - .12, .02), -d_ell(P, o + V(0, .28, 0), V(.5, .26, .2)), .02), 'fffaf0', .0); S.add(lambda P: smax(np.abs((P - o)[:, 0]) * .8 + (P - o)[:, 1] * .62 - .36, np.maximum(np.abs((P - o)[:, 2]) - .07, .05 - (P - o)[:, 1]), .02), 'fffaf0', .02); S.paint(lambda P: np.maximum(np.abs((P - o)[:, 1] + .02) - .035, 0 * P[:, 0] - 1), 'e8483a'); S.cap(tuple(o + V(0, .5, 0)), tuple(o + V(0, 1.0, 0)), .03, '8a5a34', k=.0); S.rbox(tuple(o + V(-.2, .86, 0)), (.2, .13, .025), .02, 'ffd23a', k=.0)
    for l, sx in LR():
        with em(S, 'Braco' + l):  # cano com joelho e torneira de verdade
            S.cap((sx * 1.6, 2.3, -.2), (sx * 2.2, 2.3, -.4), .19, 'b8c4d0', k=.02); S.torus((sx * 1.82, 2.3, -.28), .22, .07, '8a98a8', k=.02, R=rotm(rz=np.pi / 2)); y = 3.1 if sx > 0 else 1.65; S.ell((sx * 2.25, 2.3, -.42), (.26, .26, .26), 'b8c4d0', k=.03); S.cap((sx * 2.25, 2.3, -.42), (sx * 2.28, y, -.75), .18, 'b8c4d0', k=.03)
            c_ = V(sx * 2.28, y, -.8); S.ell(tuple(c_), (.25, .25, .25), 'b8c4d0', k=.03); S.cap(tuple(c_), tuple(c_ + V(-sx * .1, .05, -.5)), .15, 'b8c4d0', k=.03); S.cap(tuple(c_ + V(-sx * .1, .05, -.5)), tuple(c_ + V(-sx * .1, -.22, -.6)), .14, 'b8c4d0', rb=.17, k=.03); S.cap(tuple(c_), tuple(c_ + V(0, .42, 0)), .07, '8a98a8', k=.02)
            [S.cap(tuple(c_ + V(0, .45, 0)), tuple(c_ + V(np.cos(q) * .28, .47, np.sin(q) * .28)), .08, 'e8483a', rb=.11, k=.03) for q in np.arange(4) * np.pi / 2 + .4]
        with em(S, 'Pe' + l): S.rbox((sx * .85, .5, 0), (.34, .4, .42), .08, '8a5a34', k=.0); S.rbox((sx * .85, .16, -.12), (.5, .15, .62), .07, '6a4224', k=.01); [S.ell((sx * .85 + x, .32, -.62), (.06, .06, .05), 'd8dce4', k=.0) for x in (-.28, .28)]
    for i, (d, x) in enumerate(((0, 0), (.5, 0))):
        with em(S, 'Pinga%d' % (i + 1)): S.cap((-2.18, 1.12 - i * .42, -1.4), (-2.18, .88 - i * .42, -1.4), .03, '5ad0ff', rb=.14, k=.0)
    rosto(S, 2.45, .68, .96, '2aa0ff', brow=.3, browUp=-.05); bochecha(S, 1.86, 1.2, .46, 'ff8ab0'); labio(S, 1.66, 1.45)
    return S

@reg
def mandacaru():  # Mandacaru Abraçador: braços escancarados, chapéu de couro, coração na barriga e curativo de quem tentou
    S = novo('mandacaru'); v = '3a9a4a'; S.mat = 'fruta'; S.mats = [('a8642e', 'madeira'), ('ff6aa8', 'liso'), ('fff0dc', 'pano')]
    def tronco(S, q, r, n=8, col=v, k=.1):  # cacto de gomos: vários cordões paralelos
        q = [V(*p) for p in q]; seg(S, q, r * .82, r * .82, col, k=k)
        for j in range(n):
            t = j / n * TAU; L = []
            for i, p in enumerate(q): d = q[min(i + 1, len(q) - 1)] - q[max(i - 1, 0)]; d /= np.linalg.norm(d); u = np.cross(d, V(0, 0, 1)); u /= np.linalg.norm(u) + 1e-9; w = np.cross(d, u); f = .5 if i in (0, len(q) - 1) else .74; L.append(p + (u * np.cos(t) + w * np.sin(t)) * r * f)
            seg(S, L, r * .36, r * .36, '4ab05a' if j % 2 else v, k=.03)
    tronco(S, curva([(0, .7, .05), (.03, 2.4, 0), (0, 4.4, .05), (0, 4.9, .05)], 3), 1.12, 11)
    for l, sx in LR():
        with em(S, 'Braco' + l):
            q = curva([(sx * .75, 2.35, 0), (sx * 1.7, 2.3, -.3), (sx * 2.35, 2.75, -.75), (sx * 2.5, 3.65, -1.05)], 4); tronco(S, q, .42, 6); o = q[-1]
            for d_, L in ((V(-.35 * sx, .5, -.45), .4), (V(.12 * sx, .75, -.25), .46), (V(.45 * sx, .5, -.1), .36)): S.cap(tuple(o + V(0, .1, 0)), tuple(o + d_ * L / .55), .16, '4ab05a', rb=.13, k=.06)
            [S.ell(tuple(o + V(np.cos(t) * .16 + sx * .2, .78, np.sin(t) * .16 - .3)), (.12, .08, .12), 'ff6aa8', k=.02) for t in np.arange(5) * TAU / 5]; S.ell(tuple(o + V(sx * .2, .84, -.3)), (.08, .07, .08), 'ffe06a', k=.0)
        with em(S, 'Pe' + l): S.ell((sx * .52, .3, -.15), (.48, .32, .66), '2a7a3a', k=.12); [S.cap((sx * .52 + x, .22, -.6), (sx * .52 + x * 1.7, .12, -.88), .11, '2a7a3a', rb=.05, k=.05) for x in (-.2, 0, .2)]
    q = np.random.default_rng(6)  # espinhos em tufo, em relevo
    for i in range(46):
        t = q.uniform(0, TAU); y = q.uniform(.9, 4.6); d = V(np.sin(t), 0, np.cos(t))
        if d[2] < -.45 and 1.5 < y < 4.2: continue
        p = pele(S, tuple(V(0, y, 0) + d * 1.3)); n = S.normal(p[None])[0]
        for a_ in (-1, 0, 1): S.cap(tuple(p), tuple(p + n * .24 + V(-d[2], .5, d[0]) * a_ * .13), .055, 'fff6d8', rb=.012, k=.0)
    with em(S, 'Chapeu'):  # chapéu de couro de vaqueiro com estrelas
        c_ = V(0, 5.42, .05); S.add(lambda P: (np.maximum(np.hypot(P[:, 0] / 1.75, (P[:, 2] - .05) / 1.3) * 1.45 - 1.45, np.abs(P[:, 1] - 5.42 - .3 * np.clip(np.abs(P[:, 0]) - .8, 0, 2) ** 1.4) - .07) - .03) * .85, 'a8642e', 0); S.add(lambda P: smax(d_ell(P, c_ + V(0, .05, 0), V(.92, .82, .85)), 5.42 - P[:, 1], .05), 'b8743a', .05); S.add(lambda P: smax(np.abs(np.hypot((P - c_)[:, 0] / 1.25, (P - c_)[:, 1] / 1.0) - .78) * 1.0 - .1, np.abs((P - c_)[:, 2] + .72) - .1, .04) + np.where(P[:, 1] < 5.42, .2, 0), 'a8642e', .04)
        for x in (-.55, 0, .55): [S.cap((x, 5.86 - abs(x) * .3, -.86), (x + np.cos(t) * .16, 5.86 - abs(x) * .3 + np.sin(t) * .16, -.86), .05, 'ffe0a0', rb=.02, k=.02) for t in np.arange(5) * TAU / 5 + np.pi / 2]
        S.paint(lambda P: np.abs(P[:, 1] - 5.58) - .05 + np.where(np.hypot(P[:, 0], P[:, 2]) > 1.0, 9, 0), '6a3a1a')
    rosto(S, 3.3, .52, .84, 'ff6aa8', brow=-.4); bochecha(S, 2.82, .78, .38, 'ff8ab0'); labio(S, 2.62, 1.15)
    p = pele(S, (-.05, 1.72, -1.2)); [S.cap(tuple(p + V(sx * .2, .16, .02)), tuple(p + V(0, -.26, .02)), .23, 'ff5a8a', rb=.06, k=.03) for sx in (1, -1)]; S.paint(lambda P: np.linalg.norm(P - p - V(.24, .24, -.2), axis=1) - .08, 'ffe0ec')
    return S

@reg
def mula():  # Mula de Fogo: corpo de carvão com brasa nas rachaduras, sela de prata, e no lugar da cabeça um incêndio que te encara
    S = novo('mula'); b = '3a2230'; h = '5a3444'; F = ('ff5a1a', 'ff8a1e', 'ffb82a', 'e83a14'); S.mat = 'pelo'; S.mats = [(x, 'liso') for x in F + ('ffe06a', 'fff2a8')] + [('c8d0dc', 'metal'), ('8a1a2a', 'pano'), ('1e1218', 'liso')]
    S.ell((0, 2.75, .7), (1.0, 1.0, 1.55), b, k=0); S.ell((0, 2.85, -.35), (.98, 1.12, .92), b, k=.3); S.ell((0, 2.9, 1.75), (1.05, 1.05, .95), b, k=.3); S.cap((0, 3.2, -.75), (0, 4.2, -1.35), .78, b, rb=.55, k=.35)
    for l, sx in LR():
        for q, z in (('PernaF', -.6), ('PernaT', 1.95)):
            with em(S, q + l):
                j = -.12 if q == 'PernaF' else .32; seg(S, curva([(sx * .62, 2.6, z), (sx * .74, 1.75, z + j * .3), (sx * .72, 1.05, z + j), (sx * .74, .45, z - .02)], 4), .46, .2, b, k=.16); S.ell((sx * .73, 1.08, z + j), (.25, .25, .25), h, k=.08); S.cap((sx * .74, .4, z - .03), (sx * .75, .16, z - .1), .26, '1e1218', rb=.36, k=.04); S.torus((sx * .75, .1, z - .1), .36, .07, 'ff8a1e', k=.0)
                for t in range(5): a_ = t / 5 * TAU; o = V(sx * .74, .5, z); d = V(np.cos(a_), 0, np.sin(a_)); chama(S, [tuple(o + d * .2), tuple(o + d * .42 + V(0, .25, 0)), tuple(o + d * .36 + V(0, .6, .1))], .15, F[t % 4], k=.05, m=3)
    # rachaduras em brasa
    S.paint(lambda P: np.maximum(np.abs(pintura.ruido(P + 3, 1.25) - .5) - .016, np.abs(P[:, 1] - 2.7) - 1.3), 'ff7a1e', soft=.035); S.paint(lambda P: np.maximum(np.abs(pintura.ruido(P + 3, 1.25) - .5) - .005, np.abs(P[:, 1] - 2.7) - 1.3), 'ffe06a', soft=.01)
    # sela, manta com franja e peitoral de prata
    S.add(lambda P: smax(smax(d_ell(P, V(0, 2.8, .7), V(1.09, 1.08, 1.62)), np.abs(P[:, 2] - .75) - .72, .04), 2.35 - P[:, 1], .04), '8a1a2a', .0); S.paint(lambda P: np.maximum(np.abs(np.abs(P[:, 2] - .75) - .58) - .05, 2.3 - P[:, 1]), 'ffc84a'); S.ell((0, 3.82, .7), (.62, .22, .62), 'c8d0dc', k=.03); S.cap((0, 3.85, .15), (0, 4.2, .02), .14, 'c8d0dc', rb=.17, k=.05); S.ell((0, 3.95, 1.25), (.5, .28, .14), 'c8d0dc', k=.06)
    for sx in (1, -1): [S.cap((sx * 1.06, 2.36, .15 + i * .24), (sx * 1.12, 2.05, .15 + i * .24), .06, 'ffc84a', rb=.09, k=.02) for i in range(6)]
    for i in range(9): t = (i - 4) * .27; p = pele(S, (np.sin(t) * 1.1, 2.95 - .35 * np.cos(t), -np.cos(t) * 1.5)); S.ell(tuple(p), (.12, .12, .1), 'c8d0dc' if i % 2 else 'ffc84a', k=.02)
    S.torus((0, 4.12, -1.3), .6, .13, 'c8d0dc', k=.03, R=rotm(rx=-.55)); [S.ell(tuple(V(0, 4.12, -1.3) + rotm(rx=-.55) @ V(np.cos(t) * .68, 0, np.sin(t) * .68)), (.1, .1, .1), 'ff5a1a', k=.0) for t in np.arange(8) * TAU / 8]
    with em(S, 'Head'):  # miolo do fogo, onde mora o rosto
        S.ell((0, 5.3, -1.55), (1.02, 1.18, .95), 'ffb82a', k=0); S.cap((0, 4.3, -1.35), (0, 5.0, -1.5), .55, 'ff8a1e', rb=.85, k=.3); S.paint(lambda P: d_ell(P, V(0, 5.05, -2.4), V(.75, .7, .8)), 'ffe06a', soft=.5)
        fogo(S, (0, 4.9, -1.35), .55, 2.7, 7, F, seed=3, abre=.62, rr=.5, k=.07, a0=.0, vai=np.pi * 1.1)
        for sx in (1, -1): chama(S, [(sx * .75, 4.9, -1.7), (sx * 1.35, 5.1, -1.8), (sx * 1.5, 5.7, -1.6), (sx * 1.85, 6.15, -1.7)], .34, F[0], k=.14); chama(S, [(sx * .5, 4.6, -1.75), (sx * 1.05, 4.5, -2.0), (sx * 1.4, 4.85, -2.0)], .24, F[3], k=.12)
        for sx in (1, -1): p, n = Fz(S, -sx * .56, 5.42); olho(S, p, n, .84, sx=sx, iris='ff7a1a', brow=.5, browUp=-.1)
        labio(S, 4.72, 1.5)
    for l, sx in LR():
        with em(S, 'Chama' + l): chama(S, [(sx * .4, 5.6, -1.35), (sx * .95, 6.5, -1.3), (sx * .8, 7.2, -1.2), (sx * 1.35, 8.0, -1.0)], .62, F[1 if sx > 0 else 0], k=.12)
    with em(S, 'ChamaC'): chama(S, [(0, 5.6, -1.35), (-.25, 6.8, -1.3), (.2, 7.7, -1.15), (-.25, 8.9, -.9)], .8, 'ffb82a', k=.12); chama(S, [(0, 6.0, -1.8), (.18, 6.8, -1.9), (-.05, 7.6, -1.65)], .42, 'fff2a8', k=.1)
    for i, (z, y) in enumerate(((-.75, 4.3), (-.35, 3.95), (.0, 3.8))): chama(S, [(0, y - .3, z), (.15 * (-1) ** i, y + .25, z + .25), (-.1 * (-1) ** i, y + .65, z + .6)], .3, F[i], k=.12)
    with em(S, 'Tail'):
        for j, (dx, c_, r) in enumerate(((0, 'ff8a1e', .42), (.35, 'e83a14', .3), (-.35, 'ff5a1a', .3), (0, 'ffe06a', .2))): chama(S, [(0, 3.35, 2.55), (dx * .8, 3.75, 3.2), (dx * 1.4, 3.1, 3.75 - j * .1), (dx * 2.0, 3.6, 4.35), (dx * 1.6, 4.4, 4.6 - j * .15)], r, c_, k=.1)
    return S

@reg
def calhambeque():  # Calhambeque Valente: farol é olho, grade é dente, mala amarrada no teto e pneu que já rodou o Brasil
    S = novo('calhambeque'); c_ = '2a8a7a'; cr = 'f4e8c8'; m = 'd8dee8'; pr = '2a2630'; S.mat = 'liso'; S.mats = [(m, 'metal'), ('a8703a', 'madeira'), (pr, 'liso'), ('d84a3a', 'pano'), ('8a5a34', 'couro')]
    S.rbox((0, 1.75, -1.15), (.92, .72, 1.25), .3, c_, k=0); S.rbox((0, 1.75, .95), (1.38, .72, 1.15), .3, c_, k=.1); S.paint(lambda P: np.abs(P[:, 1] - 1.95) - .07, cr)
    [S.rbox((sx * .93, 1.75, -1.5 + i * .3), (.05, .32, .07), .03, '1f6a5e', k=.02) for sx in (1, -1) for i in range(5)]; S.cap((0, 2.45, -2.3), (0, 2.45, .1), .09, m, k=.03)
    # grade cromada = boca
    S.rbox((0, 1.55, -2.42), (.78, .78, .14), .26, m, k=.02); colar(S, OLHOS_D + 'calhambeque_boca.png', V(0, 1.58, -2.56), V(0, 0, -1), 1.9)
    S.cap((0, 2.38, -2.42), (0, 2.6, -2.42), .1, m, k=.03); S.ell((0, 2.72, -2.42), (.17, .14, .17), 'd84a3a', k=.02)
    S.cap((-1.55, .82, -2.75), (1.55, .82, -2.75), .15, m, k=.0); [S.cap((sx * .7, .82, -2.7), (sx * .7, 1.0, -2.2), .1, m, k=.03) for sx in (1, -1)]; S.rbox((0, .86, -2.92), (.42, .17, .03), .02, cr, k=.0); [S.paint(lambda P, x=x: np.maximum(np.abs(P[:, 0] - x) - .045, np.maximum(np.abs(P[:, 1] - .86) - .08, P[:, 2] + 2.92)), pr) for x in (-.28, -.14, .04, .18, .3)]
    # para-lamas e estribo
    for sx in (1, -1):
        for z in (-1.6, 1.55): S.add(lambda P, sx=sx, z=z: smax(smax(np.abs(np.hypot(P[:, 1] - .8, P[:, 2] - z) - 1.02) - .1, np.abs(P[:, 0] - sx * 1.45) - .42, .1), .82 - P[:, 1], .06), cr, .06)
        S.rbox((sx * 1.5, .78, 0), (.34, .08, .95), .05, cr, k=.06); [S.cap((sx * 1.3, .87, z), (sx * 1.72, .87, z), .03, pr, k=.0) for z in np.linspace(-.6, .6, 6)]
    for l, sx in LR():
        for q, z in (('RodaF', -1.6), ('RodaT', 1.55)):
            with em(S, q + l):
                X = rotm(rz=np.pi / 2); S.cyl((sx * 1.55, .8, z), .8, .42, pr, rad=.16, k=.0, R=X); S.cyl((sx * 1.72, .8, z), .56, .16, 'fffaf0', rad=.05, k=.0, R=X); S.cyl((sx * 1.8, .8, z), .42, .12, 'd84a3a', rad=.04, k=.0, R=X); S.ell((sx * 1.88, .8, z), (.1, .19, .19), m, k=.02)
                [S.cap((sx * 1.88, .8, z), (sx * 1.86, .8 + np.sin(t) * .4, z + np.cos(t) * .4), .045, cr, k=.01) for t in np.arange(8) * TAU / 8]; [S.cap((sx * 1.36, .8 + np.sin(t) * .8, z + np.cos(t) * .8), (sx * 1.74, .8 + np.sin(t + .12) * .8, z + np.cos(t + .12) * .8), .055, '3e3946', k=.02) for t in np.arange(16) * TAU / 16]
    with em(S, 'Cabine'):
        for sx in (1, -1):
            for z in (-.12, 1.9): S.cap((sx * 1.18, 2.3, z), (sx * 1.1, 3.55, z + (.12 if z < 0 else -.05)), .1, c_, k=.05)
        S.rbox((0, 3.65, .92), (1.3, .15, 1.22), .13, cr, k=.04); S.rbox((0, 2.55, 1.0), (1.22, .3, .95), .1, c_, k=.05); S.rbox((0, 2.98, -.1), (1.0, .42, .03), .02, 'c8f0ff', k=.0); S.rbox((0, 2.98, 1.9), (1.0, .36, .03), .02, 'c8f0ff', k=.0); S.paint(lambda P: np.maximum(np.abs(P[:, 0] + P[:, 1] * .6 - 2.0) - .1, P[:, 2]), 'ffffff')
        S.torus((-.45, 2.85, .25), .28, .05, pr, k=.0, R=rotm(rx=1.0)); S.ell((-.45, 2.85, .25), (.08, .08, .08), m, k=0)
        # bagagem: mala, colchonete, galinha não, vassoura
        S.rbox((-.42, 4.12, .8), (.62, .34, .44), .1, '8a5a34', k=.0); [S.rbox((-.42 + x, 4.12, .8), (.07, .36, .46), .05, 'd8a85a', k=.01) for x in (-.35, .35)]; S.cap((-.58, 4.5, .8), (-.26, 4.5, .8), .05, '5a3a20', k=.02); S.cap((.32, 4.05, 1.3), (1.1, 4.05, 1.3), .24, 'd84a3a', k=.0); [S.torus((x, 4.05, 1.3), .25, .04, cr, k=.0, R=rotm(rz=np.pi / 2)) for x in (.45, .97)]; S.rbox((.62, 4.0, .45), (.38, .2, .3), .08, 'f0b83a', k=.0)
        S.cap((-1.2, 3.86, .8), (1.2, 3.86, .8), .035, cr, k=.0); S.cap((-1.0, 3.95, 1.75), (1.35, 4.1, 1.55), .05, 'a8703a', k=.0); cone(S, (1.3, 4.1, 1.55), (1.8, 4.14, 1.5), .1, 'f0d080', rb=.24)
    with em(S, 'Sirene'): S.cap((-1.25, 2.75, -.3), (-1.25, 3.0, -.55), .06, m, k=.02); S.add(lambda P: d_cone(P, V(-1.25, 3.0, -.5), V(-1.25, 3.05, -1.0), .07, .25), 'ffc83a', .02); S.ell((-1.25, 3.0, -.3), (.2, .2, .22), 'd84a3a', k=.02)
    S.torus((0, 1.95, 2.28), .55, .22, pr, k=.02, R=rotm(rx=np.pi / 2)); S.ell((0, 1.95, 2.3), (.32, .32, .12), cr, k=.02)
    for sx in (1, -1):  # farolões
        S.cap((sx * .92, 2.05, -1.9), (sx * 1.0, 2.6, -2.05), .1, m, k=.03); S.ell((sx * .98, 2.72, -2.05), (.64, .64, .52), m, k=.02); S.torus((sx * .98, 2.72, -2.3), .56, .09, 'ffc83a', k=.02, R=rotm(rx=np.pi / 2))
    for sx in (1, -1): p, n = Fz(S, -sx * .98, 2.72); n = V(-sx * .08, .02, -1) / np.linalg.norm(V(-sx * .08, .02, -1)); olho(S, p, n, .84, sx=sx, iris='4a90e0')
    for sx in (1, -1): S.cap((sx * .55, 3.42 - .1, -2.2), (sx * 1.4, 3.42 + .08, -2.15), .09, pr, rb=.06, k=.0)
    return S

@reg
def ventilador():  # Ventilador de Teto Tonto: pá de palhinha, tulipas de vidro acesas, cordinha e a cabeça rodando
    S = novo('ventilador'); a = '7ad0c0'; d_ = 'e8b84a'; S.mat = 'liso'; S.mats = [('b87a3e', 'madeira'), ('f0d8a0', 'pano'), (d_, 'metal')]
    S.add(lambda P: d_ell(P, V(0, 2.55, 0), V(1.35, 1.2, 1.28)), a, 0); S.torus((0, 1.72, 0), 1.05, .15, d_, k=.05); S.torus((0, 3.42, 0), .92, .13, d_, k=.05)
    for i in range(12): t = i / 12 * TAU; S.cap((np.cos(t) * .98, 3.42, np.sin(t) * .98), (np.cos(t) * 1.16, 3.2, np.sin(t) * 1.16), .06, d_, rb=.09, k=.04)
    S.cyl((0, 3.8, 0), .3, .6, d_, rad=.08, k=.04); S.cap((0, 3.9, 0), (0, 5.35, 0), .11, d_, k=.03); S.add(lambda P: smax(d_ell(P, V(0, 5.3, 0), V(.62, .42, .62)), 5.3 - P[:, 1], .05), d_, .04); S.cap((0, 5.68, 0), (.1, 5.95, 0), .05, '3a3a48', k=.02); S.cap((.1, 5.95, 0), (-.12, 6.15, 0), .05, 'e8483a', k=.0)
    for i in range(3):  # tulipas de vidro
        t = i / 3 * TAU + np.pi / 6; d = V(np.cos(t), 0, np.sin(t)); o = V(0, 1.55, 0) + d * .55; S.cap(tuple(o), tuple(o + d * .5 + V(0, -.12, 0)), .1, d_, k=.03); q = o + d * .62 + V(0, -.45, 0); S.add(lambda P, q=q: smax(d_cone(P, q + V(0, .28, 0), q + V(0, -.22, 0), .2, .4) + .035 * np.cos(np.arctan2(P[:, 2] - q[2], P[:, 0] - q[0]) * 8), q[1] - .32 - P[:, 1], .03), 'fff0c0', .02); S.ell(tuple(q + V(0, -.34, 0)), (.22, .2, .22), 'ffe06a', k=.02)
    with em(S, 'Blades'):
        S.cyl((0, 4.12, 0), .42, .2, d_, rad=.07, k=.0)
        for i in range(4):
            t = i / 4 * TAU + .5; R = rotm(ry=t) @ rotm(rx=.2); o = V(0, 4.14, 0); S.cap(tuple(o + R @ V(.3, 0, 0)), tuple(o + R @ V(.95, 0, 0)), .09, d_, k=.03)
            S.add(lambda P, R=R, o=V(0, 4.14, 0): d_rbox(P, o + R @ V(1.95, 0, 0), V(1.1, .05, .4), .045, R) , 'b87a3e', .0); S.add(lambda P, R=R, o=V(0, 4.14, 0): d_rbox(P, o + R @ V(1.98, 0, 0), V(.86, .068, .25), .05, R), 'f0d8a0', .0)
            S.paint(lambda P, R=R, o=V(0, 4.14, 0): np.maximum(np.maximum(np.abs(((P - o) @ R)[:, 0] - 1.98) - .84, np.abs(((P - o) @ R)[:, 2]) - .23), np.minimum(np.abs((((P - o) @ R)[:, 0] * 6 + ((P - o) @ R)[:, 2] * 6) % 1 - .5), np.abs((((P - o) @ R)[:, 0] * 6 - ((P - o) @ R)[:, 2] * 6) % 1 - .5)) * .3 - .035) + np.where(np.abs(((P - o) @ R)[:, 1]) > .2, 9, 0), 'c89a5a')
    with em(S, 'Tontas'):  # estrelas e passarinho da tontura
        for i in range(5):
            t = i / 5 * TAU; o = V(np.cos(t) * 1.75, 3.3 + .16 * np.sin(t * 2), np.sin(t) * 1.75); c_ = ('ffe04a', 'ff8ab0')[i % 2]; [S.cap(tuple(o), tuple(o + V(np.cos(u) * .27, np.sin(u) * .27, 0)), .12, c_, rb=.03, k=.03) for u in np.arange(5) * TAU / 5 + np.pi / 2]
    with em(S, 'Corda'): [S.ell((.1, 1.1 - i * .13, -.25), (.05, .05, .05), d_, k=.0) for i in range(6)]; S.cap((.1, .32, -.25), (.1, .08, -.25), .09, 'b87a3e', rb=.15, k=.02)
    for l, sx in LR():
        with em(S, 'Braco' + l): seg(S, curva([(sx * 1.25, 2.3, -.1), (sx * 1.95, 2.0, -.3), (sx * 1.8, 2.85, -.75)], 5), .12, .11, d_, k=.05); mao(S, (sx * 1.62, 3.02, -.85), (-sx * .75, .45, -.1), 'fffaf0', r=.24, pol=-sx, fecha=.45)
    rosto(S, 2.72, .58, .92, '2ac0a8', brow=-.35 ); bochecha(S, 2.18, .95, .42, 'ff8a9a'); labio(S, 2.02, 1.25)
    return S

@reg
def curupira():  # Curupira Bebê: cabelo que é fogueira, tanga de folhas, colar de sementes, cajado que brota e o pé virado
    S = novo('curupira'); g = '7ac85a'; e = '4a9a3e'; F = ('ff5a1a', 'ff8a1e', 'ffb82a', 'e83a14'); S.mat = 'liso'; S.mats = [('8a5a34', 'madeira'), ('3a9a3a', 'fruta')]
    S.ell((0, 1.85, .05), (.86, .95, .74), g, k=0); S.ell((0, 1.7, -.32), (.6, .62, .48), 'c8f08a', k=.12)
    with em(S, 'Head'):
        S.ell((0, 3.85, -.05), (1.42, 1.22, 1.18), g, k=.15); S.ell((0, 3.4, -.45), (1.05, .72, .8), g, k=.2); S.ell((0, 3.52, -1.2), (.16, .13, .14), '9ae07a', k=.05)
        for sx in (1, -1):
            S.add(lambda P, sx=sx: d_cone(P, V(sx * 1.25, 3.75, .05), V(sx * 2.15, 4.25, .3), .36, .05) , g, .12); S.carve(lambda P, sx=sx: d_cone(P, V(sx * 1.45, 3.82, -.22), V(sx * 1.95, 4.12, .0), .16, .04), 'e8a08a', k=.05); S.torus((sx * 1.55, 3.42, -.05), .16, .045, 'ffd23a', k=.0)
            [S.paint(lambda P, p=pele(S, (sx * x, y, -1.1)): np.linalg.norm(P - p, axis=1) - .055, e) for x, y in ((.92, 3.42), (1.08, 3.55), (1.02, 3.28))]
        for sx in (1, -1): p, n = Fz(S, -sx * .62, 3.92); olho(S, p, n, 1.02, sx=sx, iris='3ab04a', brow=.25, browUp=-.02)
        bochecha(S, 3.32, 1.02, .42, 'ff9a6a'); labio(S, 3.12, 1.25)
        S.add(lambda P: smax(d_ell(P, V(0, 4.0, .12), V(1.5, 1.28, 1.22)), 4.42 - .62 * P[:, 2] - P[:, 1], .1), 'ff8a1e', .06)
        S.paint(lambda P: d_ell(P, V(0, 5.0, -.6), V(1.0, .5, .8)), 'ffb82a', soft=.4)
        for x in (-.8, -.35, .15, .6): chama(S, [(x, 4.75, -.75), (x * 1.15 - .1, 4.72, -1.2), (x * 1.1 + .12, 4.42, -1.25)], .22, F[1 + int(x > 0)], k=.08, m=3)
    with em(S, 'Hair'):
        fogo(S, (0, 4.7, .2), .75, 1.7, 10, F, seed=5, abre=.42, rr=.4, k=.16); fogo(S, (0, 5.0, .1), .28, 2.2, 4, ('ffb82a', 'ffe06a', 'ff8a1e'), seed=9, abre=.15, rr=.44, k=.16); S.ell((0, 4.85, .15), (1.1, .55, .95), 'ff8a1e', k=.2)
        S.add(lambda P: d_ell(P, V(1.05, 5.15, -.5), V(.42, .06, .2), rotm(rz=.7, ry=.4)), '3a9a3a', .02)
    for i in range(11): t = (i / 10 - .5) * 2.7; p = V(np.sin(t) * .8, 2.6 - .22 * np.cos(t), .02 - np.cos(t) * .72); S.ell(tuple(p), (.12, .12, .12), ('c8322a', 'f4e8c8', '5a3a24')[i % 3], k=.0) if i != 5 else S.cap(tuple(p), tuple(p + V(0, -.34, -.05)), .13, 'fff6dc', rb=.03, k=.0)
    with em(S, 'Saia'):  # folhas em duas camadas, com nervura
        for r_, (n, L, y, c_) in enumerate(((11, .82, 1.42, '2a7a2e'), (9, .62, 1.52, '3a9a3a'))):
            for i in range(n): t = i / n * TAU + r_ * .3; d = V(np.sin(t), 0, -np.cos(t)); o = V(0, y, .05) + d * V(.84, 0, .74); R = frame((d + V(0, .28, 0)) / np.linalg.norm(d + V(0, .28, 0))); S.add(lambda P, o=o, d=d, R=R, L=L: d_ell(P, o + d * .14 - V(0, L * .42, 0), V(.27, L * .56, .06), R), c_, .02); S.paint(lambda P, o=o, d=d, L=L: d_cap(P, o + d * .22, o + d * .3 - V(0, L * .9, 0), .03), '8ad85a')
        S.torus((0, 1.5, .05), .8, .08, '8a5a34', k=.03)
    for l, sx in LR():
        with em(S, 'Braco' + l):
            if sx > 0: seg(S, curva([(.75, 2.3, 0), (1.45, 2.05, -.3), (1.7, 2.45, -.75)], 5), .24, .19, g, k=.1); punho(S, (1.72, 2.58, -.82), (-.6, .2, -.6), g, r=.28, pol=-1)
            else: seg(S, curva([(-.75, 2.3, 0), (-1.45, 2.35, -.2), (-1.75, 3.0, -.55)], 5), .24, .19, g, k=.1); mao(S, (-1.78, 3.15, -.6), (-.15, 1, -.15), g, r=.27, pol=1, fecha=.05, up=V(0, 0, 1))
            q = V(sx * 1.35, 2.12 if sx > 0 else 2.38, -.22); S.torus(tuple(q), .24, .07, 'c8322a', k=.0, R=rotm(rz=np.pi / 2 - .2))
        with em(S, 'Perna' + l):  # calcanhar na frente, dedos atrás
            seg(S, curva([(sx * .42, 1.25, .05), (sx * .52, .75, -.05), (sx * .5, .3, .0)], 4), .32, .24, g, k=.12); S.ell((sx * .5, .22, -.22), (.27, .24, .27), g, k=.1); S.ell((sx * .52, .2, .4), (.34, .2, .55), g, k=.12); [S.ell((sx * .52 + x, .2, .95 - abs(x) * .25), (.12, .13, .14), '9ae07a', k=.05) for x in (-.26, -.09, .09, .26)]
    with em(S, 'BracoL'):  # cajado vivo
        q = curva([(1.7, .15, -1.15), (1.62, 1.6, -1.05), (1.75, 3.2, -1.0), (1.55, 4.3, -1.0), (1.95, 4.75, -1.0), (2.2, 4.35, -1.0), (1.98, 4.1, -1.0)], 5); seg(S, q, .12, .09, '8a5a34', k=.03); [S.ell(tuple(q[i]), (.17, .13, .17), '6a4224', k=.04) for i in (4, 9)]
        for i, (d, r) in enumerate((((.45, .25, -.1), .3), ((-.4, .35, -.05), .28), ((.1, .5, -.2), .24))): o = V(1.62, 4.35, -1.0); S.add(lambda P, o=o, d=V(*d), r=r: d_ell(P, o + d, V(r, .055, .14), rotm(rz=np.arctan2(d[1], d[0]))), '3a9a3a', .03)
        S.ell((2.0, 4.42, -1.02), (.17, .17, .17), 'ffe06a', k=.02)
    return S

@reg
def feijoada():  # Caldeirão Ranzinza: ferro velho, feijão borbulhando, paio, couve e laranja de topete, fogueira embaixo
    S = novo('feijoada'); f = '3a3844'; b = '5a1e16'; S.mats = [(b, 'liso'), ('b8743a', 'madeira'), ('ff8a1e', 'liso'), ('ffd23a', 'liso'), ('3a9a3a', 'fruta'), ('d85a4a', 'fruta')]
    S.add(lambda P: d_ell(P, V(0, 2.05, 0), V(1.95, 1.42, 1.85)), f, 0); S.add(lambda P: smax(np.abs(np.hypot(P[:, 0], P[:, 2] * 1.04) - 1.62) - .16, np.abs(P[:, 1] - 3.08) - .16, .1), '55525f', .08); S.carve(lambda P: d_cyl(P, V(0, 3.6, 0), 1.5, .62, .05), '2a1010', k=.03)
    [S.ell(tuple(pele(S, (np.sin(t) * 2, 2.82, np.cos(t) * 2))), (.1, .1, .1), '77747f', k=.03) for t in np.arange(10) * TAU / 10 + .3]
    S.add(lambda P: smax(d_ell(P, V(0, 2.95, 0), V(1.52, .42, 1.48)) - .05 * np.sin(P[:, 0] * 4) * np.cos(P[:, 2] * 4), 2.7 - P[:, 1], .03), b, .0)
    with em(S, 'Feijao'):
        q = np.random.default_rng(11)
        for i in range(34): r = 1.3 * np.sqrt((i + .5) / 34); a = i * 2.4; S.ell((np.cos(a) * r, 3.38 - .09 * r * r + q.uniform(-.02, .08), np.sin(a) * r), (.2, .14, .14), ('3a100c', '6a2418', '4a1610')[i % 3], k=.02, R=rotm(ry=q.uniform(0, 6), rz=q.uniform(-.4, .4))); 
        for x, z, r in ((-.95, -.75, .2), (.3, -1.15, .16), (1.05, -.5, .14), (-.2, -.9, .13)): S.ell((x, 3.42, z), (r, r, r), '9a4a3a', k=.03); S.ell((x - r * .35, 3.42 + r * .55, z - r * .55), (r * .25, r * .2, r * .2), 'ffe0d0', k=.0)
        S.cap((-.75, 3.35, .25), (-.35, 4.25, .55), .3, 'd85a4a', k=.03); S.ell((-.33, 4.3, .57), (.3, .3, .3), 'e87a60', k=.02); [S.paint(lambda P, t=t: np.maximum(np.abs((P - V(-.75, 3.35, .25)) @ (V(.4, .9, .3) / 1.03) - t) - .035, np.linalg.norm(P - V(-.5, 3.85, .42), axis=1) - .85), '9a2a20') for t in (.35, .6, .85)]
        for x, z, rz, L in ((.35, .75, -.25, 1.2), (.85, .6, -.6, 1.0), (.0, 1.0, .15, 1.15)): R = rotm(rz=rz, rx=.25); o = V(x, 3.3, z); S.add(lambda P, o=o, R=R, L=L: (d_ell(P, o + R @ V(0, L * .6, 0), V(.42, L * .62, .07), R) - .05 * np.sin(((P - o) @ R)[:, 1] * 9) * np.clip(np.abs(((P - o) @ R)[:, 0]) * 2, 0, 1)) * .7, '3a9a3a', .02); S.paint(lambda P, o=o, R=R, L=L: d_cap(P, o, o + R @ V(0, L * 1.1, 0), .05), 'c8f08a')
        o = V(.55, 3.72, -.72); R = frame(V(.12, .25, -1) / np.linalg.norm(V(.12, .25, -1))); S.cyl(tuple(o), .46, .16, 'ff8a1e', rad=.05, k=.0, R=R @ rotm(rx=np.pi / 2)); S.paint(lambda P: np.where(np.linalg.norm(P - o, axis=1) < .5, np.maximum(np.hypot((P - o) @ R[:, 0], (P - o) @ R[:, 1]) - .37, -9), 9), 'fff0c8'); S.paint(lambda P: np.where(np.linalg.norm(P - o, axis=1) < .5, np.maximum(np.hypot((P - o) @ R[:, 0], (P - o) @ R[:, 1]) - .34, .035 - np.abs(np.sin(np.arctan2((P - o) @ R[:, 1], (P - o) @ R[:, 0]) * 4)) * .3 * np.hypot((P - o) @ R[:, 0], (P - o) @ R[:, 1])), 9), 'ffa83a')
    with em(S, 'Colher'): S.cap((-.95, 3.2, .1), (-2.0, 5.1, .75), .11, 'b8743a', rb=.13, k=.0); S.ell((-2.12, 5.32, .82), (.32, .42, .15), 'b8743a', k=.06, R=rotm(rz=.5)); S.carve(lambda P: d_ell(P, V(-2.14, 5.34, .64), V(.2, .28, .12), rotm(rz=.5)), '8a4a20', k=.04)
    for l, sx in LR():
        with em(S, 'Braco' + l):  # alça de ferro que virou braço cruzado
            seg(S, curva([(sx * 1.75, 2.65, -.1), (sx * 2.45, 2.6, -.4), (sx * 2.3, 1.65, -1.2), (sx * 1.35, 1.25 + (.12 if sx > 0 else 0), -1.95)], 5), .17, .15, '55525f', k=.05); punho(S, (sx * 1.15, 1.25 + (.12 if sx > 0 else 0), -2.02), (-sx, .1, -.35), '77747f', r=.29, pol=sx)
        with em(S, 'Pe' + l): S.cap((sx * 1.05, .95, -.45), (sx * 1.35, .22, -.7), .27, f, rb=.17, k=.06); S.ell((sx * 1.38, .16, -.8), (.26, .16, .32), '55525f', k=.05)
    S.cap((0, .95, 1.0), (0, .2, 1.45), .27, f, rb=.17, k=.06)
    with em(S, 'Fogo'):
        for i, (x, z) in enumerate(((-.8, -.35), (-.45, -.75), (0, -.95), (.45, -.75), (.8, -.35), (.4, .3), (-.4, .3))): chama(S, [(x, .02, z), (x * 1.2 + .1, .35, z - .05), (x * .9 - .08, .72, z), (x + .1, 1.15, z)], .26, ('ff5a1a', 'ff8a1e', 'ffb82a')[i % 3], k=.05)
        [S.cap((np.cos(a) * .95, .12, np.sin(a) * .8), (-np.cos(a) * .7, .14, -np.sin(a) * .6), .13, '6a4224', k=.02) for a in (.4, 1.6, 2.7)]
    rosto(S, 2.15, .66, .92, 'ff8a1e', brow=.7, browUp=-.16); bochecha(S, 1.62, 1.2, .46, 'd8502a'); labio(S, 1.45, 1.4, id='panela')
    return S

@reg
def joaninha():  # Joaninha Dominó: o casco é um dominó dobrado, e ela já está com a próxima pedra na mão
    S = novo('joaninha'); r = 'e8302a'; k_ = '2a2032'; S.mat = 'liso'; S.mats = [('fff6e4', 'pano')]
    S.ell((0, 1.7, .75), (1.5, .95, 1.6), k_, k=0); S.ell((0, 1.45, .4), (1.2, .7, 1.2), 'ffb08a', k=.1)
    casco = lambda P: smax(d_ell(P, V(0, 1.85, .85), V(1.72, 1.5, 1.72)), 1.62 - P[:, 1] - .12 * P[:, 2], .08)
    S.add(lambda P: smax(casco(P), .035 - np.abs(P[:, 0]) - .12 * np.clip(P[:, 2] - 1.2, 0, 2), .04), r, .0); S.add(lambda P: smax(np.abs(casco(P)) - .07, np.abs(1.72 - P[:, 1] - .12 * P[:, 2]) - .09, .05), 'b81e22', .03)
    pip = [(.75, .1, .2), (.75, .1, 1.35), (.45, 0, .78), (1.2, .1, .1), (1.2, .1, 1.45)]
    for sx, P_ in ((1, ((.62, .0), (1.05, .8), (.62, 1.6))), (-1, ((.55, -.15), (1.15, .2), (.85, .8), (.55, 1.45), (1.15, 1.6)))):
        for x, z in P_: p = pele(S, (sx * x, 3.4, z)); n = S.normal(p[None])[0]; S.ell(tuple(p), (.23, .23, .1), 'fff6e4', k=.02, R=frame(n))
    p = pele(S, (0, 3.6, .8)); S.torus((0, 1.85, .8), 1.6, .05, 'fff6e4', k=.0, R=rotm(rx=np.pi / 2) @ rotm(0)) if 0 else S.paint(lambda P: np.maximum(np.abs(P[:, 2] - .78) - .05, 1.9 - P[:, 1]), 'fff6e4')
    with em(S, 'Head'):
        S.ell((0, 2.15, -1.15), (1.32, 1.18, 1.0), k_, k=.0); S.ell((0, 2.0, -1.45), (1.12, .92, .8), 'ffd8b8', k=.06); 
        for sx in (1, -1): S.ell((sx * .88, 2.95, -1.05), (.3, .22, .2), 'fff6e4', k=.04)
        for sx in (1, -1): p, n = Fz(S, -sx * .52, 2.32); olho(S, p, n, .96, sx=sx, iris='3ab04a')
        bochecha(S, 1.72, .85, .4, 'ff7a7a'); labio(S, 1.6, 1.25)
    for l, sx in LR():
        with em(S, 'Antena' + l): seg(S, curva([(sx * .45, 3.1, -1.1), (sx * .8, 3.75, -1.3), (sx * 1.25, 3.95, -1.7)], 4), .07, .05, k_, k=.05); S.ell((sx * 1.32, 3.98, -1.78), (.2, .2, .2), 'ffd23a', k=.03)
        with em(S, 'Pe' + l):
            for z, a in ((.55, -.05), (1.55, .35)): seg(S, curva([(sx * 1.15, 1.35, z), (sx * 1.75, 1.15, z), (sx * 1.8, .35, z + a)], 4), .15, .12, k_, k=.05); sapato(S, sx * 1.8, z + a - .05, 'ffd23a', 'fff6e4', r=.25, L=.36)
        with em(S, 'Braco' + l): seg(S, curva([(sx * .95, 1.45, -1.0), (sx * 1.6, 1.0, -1.35), (sx * (1.35 if sx > 0 else 1.5), 1.35 if sx > 0 else .55, -1.95)], 4), .15, .13, k_, k=.05); mao(S, (sx * (1.3 if sx > 0 else 1.5), 1.42 if sx > 0 else .45, -2.05), (-sx * .2, .5 if sx > 0 else -.6, -.5), 'fff6e4', r=.21, pol=-sx, fecha=.6)
    with em(S, 'BracoL'):
        o = V(1.2, 1.95, -2.25); R = rotm(rz=.25, ry=-.12); S.rbox(tuple(o), (.34, .66, .11), .08, 'fff6e4', k=.0, R=R); [S.paint(lambda P, x=x, y=y: np.where(np.linalg.norm(P - o, axis=1) < .85, np.maximum(np.hypot((P - o) @ R[:, 0] - x, (P - o) @ R[:, 1] - y) - .075, (P - o) @ R[:, 2] + .02), 9), k_) for x, y in ((-.16, .46), (.16, .2), (-.16, -.2), (.16, -.2), (0, -.33), (-.16, -.46), (.16, -.46))]; S.paint(lambda P: np.where(np.linalg.norm(P - o, axis=1) < .85, np.maximum(np.abs((P - o) @ R[:, 1]) - .03, np.abs((P - o) @ R[:, 0]) - .27), 9), k_)
    return S

@reg
def pastel():  # Pastel de Vento: estufado, bolha de fritura, borda no garfo, mordida que só tem vento e bisnaga de mostarda
    S = novo('pastel'); m = 'f0b850'; S.mat = 'massa'; S.mats = [('fffaf0', 'pano'), ('ffd21e', 'liso'), ('e8483a', 'liso'), ('d8f4ff', 'liso')]
    o = V(0, 1.15, 0); meia = lambda P, r: smax(np.linalg.norm((P - o)[:, :2] / V(1.1, 1.12), axis=1) - r, .28 - P[:, 1] - .12 * np.sin(P[:, 0] * 1.4), .2)
    S.add(rugoso(lambda P: smax(meia(P, 2.35), np.abs(P[:, 2]) - 1.05 * np.sqrt(np.clip(1 - (np.linalg.norm((P - V(0, 1.85, 0))[:, :2] / V(1.0, .82), axis=1) / 2.25) ** 2, 0.004, 1)) - .04, .25) * .8, .07, 3.2, pintura.fbm), m, 0)
    S.add(lambda P: smax(smax(meia(P, 2.68), -meia(P, 2.12), .08), np.abs(P[:, 2] - .05 * np.sin(np.arctan2(P[:, 1] - 1.15, P[:, 0]) * 26)) - .13, .05), 'd8963a', .1)
    for i in range(23): a = np.pi * (i + .5) / 23 * 1.08 - .12; d = V(np.cos(a) * 1.1, np.sin(a) * 1.12, 0); [S.carve(lambda P, u=o + d * 2.24, v=o + d * 2.62, z=z: d_cap(P, u + V(0, 0, z), v + V(0, 0, z), .06), 'a8642a', k=.03) for z in (-.2, .2)]
    q = np.random.default_rng(9)
    for x, y, r in ((-1.35, 2.35, .24), (1.45, 1.35, .2), (-1.5, 1.25, .17), (.95, 3.0, .2), (.25, 3.15, .15), (-.55, 2.95, .18), (1.5, 2.1, .13), (-1.75, 1.75, .11)): p, n = Fz(S, x, y); S.ell(tuple(p - n * .05), (r, r * .9, r * .7), 'ffd88a', k=.07, R=frame(n))
    for c_, r in ((V(1.75, 3.05, 0), .55), (V(2.15, 2.6, 0), .45), (V(1.3, 3.4, 0), .42)): S.carve(lambda P, c_=c_, r=r: np.hypot(P[:, 0] - c_[0], P[:, 1] - c_[1]) - r, 'fff0cc', k=.04)
    with em(S, 'Vento'):  # o famoso recheio
        w = [V(2.45 + np.cos(u) * (.12 + u * .075), 3.75 + np.sin(u) * (.12 + u * .075), -.15) for u in np.linspace(0, 9.6, 40)] + [V(2.3, 3.0, -.15), V(1.9, 2.75, -.12)]; [S.cap(tuple(w[i]), tuple(w[i + 1]), .075 + .05 * np.sin(np.pi * i / 41), 'd8f4ff', rb=.075 + .05 * np.sin(np.pi * (i + 1) / 41), k=.02) for i in range(41)]
    for l, sx in LR():
        with em(S, 'Braco' + l): seg(S, curva([(sx * 1.95, 1.65, 0), (sx * 2.55, 1.3, -.45), (sx * 2.1, 1.65 if sx > 0 else 1.0, -1.1)], 5), .19, .16, 'd8963a', k=.08); mao(S, (sx * 2.02, 1.78 if sx > 0 else .95, -1.18), (-sx * .4, .6 if sx > 0 else -.3, -.6), 'fffaf0', r=.25, pol=-sx, fecha=.75)
        with em(S, 'Pe' + l): S.cap((sx * .7, .7, 0), (sx * .72, .35, 0), .2, 'd8963a', k=.08); sapato(S, sx * .74, -.12, 'e8483a', 'fffaf0', r=.38, L=.52)
    with em(S, 'BracoL'): c_ = V(1.75, 2.35, -1.5); R = rotm(rz=.2, rx=-.15); S.cap(tuple(c_ + R @ V(0, -.45, 0)), tuple(c_ + R @ V(0, .3, 0)), .3, 'ffd21e', rb=.27, k=.0); S.cap(tuple(c_ + R @ V(0, .5, 0)), tuple(c_ + R @ V(0, 1.0, 0)), .2, 'ffd21e', rb=.05, k=.04); S.torus(tuple(c_ + R @ V(0, .52, 0)), .22, .06, 'e8b80a', k=.02, R=R)
    with em(S, 'Borda'):  # gravatinha de guardanapo
        S.ell((0, .72, -1.02), (.15, .14, .13), 'fffaf0', k=.02); [S.add(lambda P, sx=sx: d_cone(P, V(sx * .1, .72, -1.02), V(sx * .55, .72 , -.98), .08, .22) + np.clip(np.abs(P[:, 2] + 1.0) - .09, 0, 1) * 1.0, 'fffaf0', .02) for sx in (1, -1)]; [S.paint(lambda P, x=x: np.linalg.norm(P - V(x, .74, -1.12), axis=1) - .07, 'e8483a') for x in (-.45, -.3, .3, .45)]
    rosto(S, 2.12, .62, .9, 'c8641a', brow=-.25); bochecha(S, 1.62, 1.15, .44, 'ff8a5a'); labio(S, 1.38, 1.3)
    return S

@reg
def potefeijao():  # Pote de Sorvete (É Feijão): três sabores por fora, dois feijões te olhando por dentro, gelo na borda
    S = novo('potefeijao'); b = 'fff8ea'; ro = 'ff9ac0'; ch = '7a4224'; v = 'e8384a'; fe = '6a2a1a'; S.mat = 'liso'; S.mats = [('dff4ff', 'gelo')]
    corpo = lambda P: d_rbox(P / np.stack([1 + .07 * (P[:, 1] - 1.7)] * 1 + [np.ones(len(P))] + [1 + .07 * (P[:, 1] - 1.7)], 1), V(0, 1.72, 0), V(1.85, 1.3, 1.3), .42)
    S.add(corpo, b, 0); on = lambda P: .13 * np.sin(np.arctan2(P[:, 0], P[:, 2]) * 7); S.paint(lambda P: P[:, 1] - 1.62 - on(P), ro); S.paint(lambda P: P[:, 1] - .98 - on(P + V(.4, 0, 0)), ch)
    S.add(lambda P: smax(np.abs(d_rbox(P, V(0, 2.95, 0), V(2.03, .5, 1.48), .46)) - .1, np.abs(P[:, 1] - 2.95) - .13, .06), v, .02); S.carve(lambda P: d_rbox(P, V(0, 3.3, 0), V(1.8, .75, 1.25), .4), fe, k=.03)
    S.add(lambda P: smax(d_rbox(P, V(0, 2.72, 0), V(1.85, .3, 1.3), .3), P[:, 1] - 2.93, .02), '4a1a10', .0)
    # sorvete desenhado no rótulo: casquinha
    p, n = Fz(S, -1.32, 2.12)
    with em(S, 'Feijoes'):
        q = np.random.default_rng(21)
        for i in range(30): r = np.sqrt((i + .5) / 30); a = i * 2.4; S.ell((np.cos(a) * r * 1.6, 2.98 + q.uniform(0, .1), np.sin(a) * r * 1.05), (.24, .17, .17), (fe, '8a3a24', '4a1a10')[i % 3], k=.02, R=rotm(ry=q.uniform(0, 6)))
        for sx in (1, -1): S.ell((sx * .68, 3.45, -.75), (.62, .66, .56), '7a3220', k=.05, R=rotm(rz=-sx * .12)); S.carve(lambda P, sx=sx: d_ell(P, V(sx * .68, 4.12, -.7), V(.2, .1, .2)), '5a2214', k=.12)
        for sx in (1, -1): p, n = Fz(S, -sx * .68, 3.46); olho(S, p, n, .88, sx=sx, iris='8a4a2a', brow=-.3)
    with em(S, 'Tampa'):
        R = rotm(rx=-1.12); o = V(0, 3.2, 1.45); S.add(lambda P: d_rbox(P, o + R @ V(0, .1, -1.35), V(2.02, .14, 1.42), .12, R), v, 0); S.add(lambda P: d_rbox(P, o + R @ V(0, .22, -1.35), V(1.55, .08, 1.0), .07, R), 'ff6a78', .02)
        S.add(lambda P: d_rbox(P, o + R @ V(0, -.04, -1.35), V(1.8, .05, 1.2), .05, R), 'dff4ff', .02); [S.cap(tuple(o + R @ V(x, -.05, z)), tuple(o + R @ V(x, -.3 - h, z)), .11, 'dff4ff', rb=.03, k=.05) for x, z, h in ((-1.4, -2.3, .1), (-.7, -2.4, .25), (.1, -2.35, .05), (.8, -2.4, .3), (1.4, -2.2, .1))]
    for x, h in ((-1.75, .35), (-1.2, .6), (-.35, .3), (.45, .5), (1.25, .38), (1.7, .6)): S.cap((x, 2.86, -1.46 + abs(x) * .06), (x, 2.8 - h, -1.44 + abs(x) * .06), .1, 'dff4ff', rb=.035, k=.05)
    for l, sx in LR():
        with em(S, 'Braco' + l): seg(S, curva([(sx * 1.85, 2.1, -.2), (sx * 2.55, 1.6, -.4), (sx * (2.3 if sx > 0 else 2.55), 2.15 if sx > 0 else .95, -1.0)], 5), .19, .16, v, k=.06); (punho(S, (2.28, 2.3, -1.1), (-.5, .3, -.6), b, r=.28, pol=-1) if sx > 0 else mao(S, (-2.55, .82, -1.08), (.1, -.7, -.4), b, r=.26, pol=1, fecha=.2))
        with em(S, 'Pe' + l): sapato(S, sx * .95, -.4, v, b, r=.44, L=.58)
    with em(S, 'BracoL'): S.cap((2.3, 1.5, -1.25), (2.2, 3.35, -1.3), .07, 'c8d0dc', k=.0); S.ell((2.17, 3.7, -1.32), (.27, .42, .1), 'c8d0dc', k=.05)
    bochecha(S, 2.05, 1.2, .46, 'ff7a9a'); labio(S, 2.1, 1.35)
    return S

@reg
def lua():  # Lua de Queijo Coalho: assada na brasa, touca de dormir, melaço escorrendo e um rato que fincou bandeira
    S = novo('lua'); q_ = 'ffe9a8'; S.mat = 'pedra'; S.mats = [('5a6ae0', 'pano'), ('b87a3e', 'madeira'), ('8a3a10', 'liso'), ('e8e4f0', 'liso')]
    cres = lambda P: smax(np.linalg.norm((P - V(.15, 3.0, 0))[:, :2], axis=1) - 2.35, 1.95 - np.linalg.norm((P - V(-1.75, 4.15, 0))[:, :2], axis=1), .25)
    S.add(lambda P: smax(cres(P), np.abs(P[:, 2]) - .72, .34), q_, 0); S.cap((.35, .95, 0), (.35, -.0, 0), .11, 'b87a3e', k=.0)
    for x, y, r in ((1.75, 3.7, .28), (1.55, 2.0, .24), (-1.25, 1.55, .2), (1.95, 2.75, .17), (.1, 1.0, .16), (1.1, 4.55, .2)): S.carve(lambda P, x=x, y=y, r=r: np.linalg.norm(P - V(x, y, -.82), axis=1) - r, 'e8b85a', k=.06)
    S.carve(lambda P: np.linalg.norm(P - V(2.5, 3.1, -.1), axis=1) - .34, 'e8b85a', k=.06)
    for k_ in (-1.35, -.35, .65, 1.65): S.paint(lambda P, k_=k_: np.maximum(np.abs((P[:, 0] - .15) * .7 + (P[:, 1] - 3) * .7 - k_) - .11, .45 - np.abs(P[:, 2]) - 9 * (np.abs(P[:, 0]) > 9)) + np.where((np.hypot(P[:, 0] - .1, P[:, 1] - 2.3) < 1.15) & (P[:, 2] < 0), 9, 0), 'a8642a', soft=.09)
    g = np.random.default_rng(7)
    for i in range(46): x, y = g.uniform(-1.8, 2.4), g.uniform(.8, 5.2); (S.paint(lambda P, c_=V(x, y, 0), a=g.uniform(0, 3): np.maximum(np.maximum(np.abs((P - c_)[:, 0] * np.cos(a) + (P - c_)[:, 1] * np.sin(a)) - .07, np.abs(-(P - c_)[:, 0] * np.sin(a) + (P - c_)[:, 1] * np.cos(a)) - .03), .3 - np.abs(P[:, 2])), '4a8a3a') if np.hypot(x - .1, y - 2.3) > 1.15 else 0)
    with em(S, ''):  # melaço
        [S.cap((x, y, -.62), (x + .02, y - h, -.78), .15, '8a3a10', rb=.12, k=.08) for x, y, h in ((1.05, 4.95, .7), (.7, 5.05, .35), (1.4, 4.7, .3))]; S.ell((1.05, 4.98, -.35), (.55, .22, .5), '8a3a10', k=.1)
    with em(S, 'Touca'):  # touca de dormir com estrela
        t = curva([(-.05, 5.0, 0), (.35, 5.75, .1), (1.2, 6.0, .3), (1.95, 5.5, .5), (2.15, 4.75, .55)], 5); n = len(t); seg(S, t, .82, .14, '5a6ae0', k=.1); S.torus((.0, 5.0, 0), .78, .19, 'fffaf0', k=.03, R=rotm(rz=-.45)); [S.cap((2.15, 4.6, .55), (2.15 + np.cos(u) * .34, 4.6 + np.sin(u) * .34, .5), .14, 'ffd23a', rb=.04, k=.04) for u in np.arange(5) * TAU / 5 + np.pi / 2]
        [S.paint(lambda P, c_=V(*c_): np.linalg.norm(P - c_, axis=1) - .14, 'ffe9a8') for c_ in ((.0, 5.5, -.75), (.6, 5.85, -.65), (1.2, 5.75, -.35), (.55, 5.3, -.7), (1.6, 5.75, -.1))]
    with em(S, 'Rato'):  # ratinho de capacete com bandeira no palito
        o = V(-1.35, 2.75, -.05); S.ell(tuple(o), (.34, .4, .32), 'e8e4f0', k=0); S.ell(tuple(o + V(0, .55, -.05)), (.32, .28, .3), '9a92a8', k=.02); S.cap(tuple(o + V(0, .5, -.28)), tuple(o + V(0, .46, -.5)), .13, 'b8b0c4', rb=.06, k=.03); S.ell(tuple(o + V(0, .47, -.56)), (.07, .06, .06), 'ff8ab0', k=.0); [S.ell(tuple(o + V(sx * .28, .82, .0)), (.2, .2, .07), '9a92a8', k=.02) for sx in (1, -1)]; [S.ell(tuple(o + V(sx * .28, .82, -.05)), (.12, .12, .05), 'ffb0c8', k=.0) for sx in (1, -1)]; [S.ell(tuple(o + V(sx * .13, .6, -.29)), (.06, .08, .05), '14101c', k=.0) for sx in (1, -1)]
        S.cap(tuple(o + V(-.38, -.35, -.1)), tuple(o + V(-.5, 1.55, -.1)), .04, 'b87a3e', k=.0); S.add(lambda P: d_rbox(P, o + V(-.12, 1.35 , -.1), V(.36, .22, .03), .02) + .0 * P[:, 0], 'ffd23a', .0); S.cap(tuple(o + V(-.25, .1, -.1)), tuple(o + V(-.45, .25, -.15)), .1, 'e8e4f0', k=.03); S.paint(lambda P: np.linalg.norm((P - o - V(-.12, 1.35, 0))[:, :2], axis=1) - .11 + np.where(np.abs(P[:, 2] + .15) > .2, 9, 0), 'e8483a')
    for l, sx in LR():
        with em(S, 'Braco' + l): a = V(2.2, 2.0, -.2) if sx > 0 else V(-1.55, 1.9, -.2); e = V(2.55, 1.2, -.75) if sx > 0 else V(-2.1, 1.25, -.75); seg(S, curva([tuple(a), tuple((a + e) / 2 + V(sx * .3, .05, 0)), tuple(e)], 5), .17, .14, q_, k=.08); mao(S, tuple(e), (-sx * .2, -.6, -.4), 'fff4cc', r=.24, pol=-sx, fecha=.3)
    for sx, x, y in ((1, -.62, 2.35), (-1, .55, 2.35)): p, n = Fz(S, x + .1, y); olho(S, p, n, .88, sx=sx, iris='7a6ae0')
    for x in (-1.0, 1.15): p, n = Fz(S, x, 1.78); blush(S, p, n, .44, 'ff9a5a')
    labio(S, 1.6, 1.3, x=.08)
    return S

@reg
def piranha():  # Piranha de Aparelho: barriga vermelha, escama de verdade, elástico colorido e arco ortodôntico na cabeça
    S = novo('piranha'); a = '2a5ac0'; r = 'f0483a'; S.mats = [('ffd23a', 'liso'), ('b8c4d4', 'metal'), ('ff7a4a', 'liso')]
    S.ell((0, 2.4, .15), (1.55, 1.72, 1.6), a, k=0); S.ell((0, 1.9, -.35), (1.5, 1.2, 1.35), r, k=.18); S.ell((0, 1.72, -.95), (1.32, .82, .95), 'ff6a50', k=.2); S.cap((0, 2.4, 1.2), (0, 2.5, 2.1), .85, a, rb=.32, k=.25)
    g = np.random.default_rng(3)
    for i in range(20): t = g.uniform(.6, 2.6) * (-1) ** i; y = g.uniform(2.3, 3.6); p = pele(S, (np.sin(t) * 1.7, y, .2 - np.cos(t) * 1.7)); S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .1, '7ac8ff', soft=.03)
    with em(S, 'Crista'):  # barbatana de raio, com membrana
        q = curva([(0, 3.9, -.55), (0, 4.85, -.1), (0, 5.0, .65), (0, 4.4, 1.2), (0, 3.6, 1.5)], 4); [S.cap((0, 3.6, .15 + i * .22), tuple(q[int(i * (len(q) - 1) / 5)]), .11, '1a3a8a', rb=.06, k=.04) for i in range(6)]; S.add(lambda P: smax(np.maximum(np.hypot(P[:, 1] - 3.6, (P[:, 2] - .4) * .85) - 1.12, np.abs(P[:, 0]) - .05), 3.4 - P[:, 1], .02), '4a8af0', .04)
    with em(S, 'Tail'):
        for s in (1, -1):
            for i in range(4): d = V(0, s * (.35 + i * .28), 1.0 - i * .12); S.cap((0, 2.5, 2.05), tuple(V(0, 2.5, 2.05) + d * 1.25), .17, ('4a8af0', '1a3a8a')[i % 2], rb=.09, k=.06)
    for l, sx in LR():
        with em(S, 'Nadadeira' + l):
            for i in range(4): e = V(sx * (2.45 - i * .1), 2.45 - i * .42, .15 + i * .18); S.cap((sx * 1.4, 2.0, .1), tuple(e), .2, ('ff7a4a', 'ffa06a')[i % 2], rb=.12, k=.08)
        with em(S, 'Perna' + l): S.cap((sx * .7, .95, 0), (sx * .75, .35, -.05), .24, r, k=.12); [S.add(lambda P, x=x, sx=sx: d_cone(P, V(sx * .75, .18, -.1), V(sx * .75 + x * .5, .1, -.85 + abs(x) * .2), .2, .13), 'ff7a4a', .06) for x in (-.8, 0, .8)]; S.add(lambda P, sx=sx: d_ell(P, V(sx * .75, .12, -.42), V(.42, .09, .42)), 'ffa06a', .05)
        for i in range(3): S.carve(lambda P, i=i, sx=sx: np.maximum(np.abs(np.hypot(P[:, 1] - 2.45, P[:, 2] + .25 - i * .22) - .62) - .035, np.maximum(1.0 - P[:, 0] * sx, .1 - P[:, 2] - .3 + 0 * i)), '1a3a8a', k=.04)
        S.ell((sx * 1.42, 1.75, -.62), (.13, .22, .22), 'b8c4d4', k=.02)
    seg(S, curva([(1.45, 1.75, -.7), (1.2, 1.62, -1.65), (.5, 1.55, -2.15), (0, 1.55, -2.25), (-.5, 1.55, -2.15), (-1.2, 1.62, -1.65), (-1.45, 1.75, -.7)], 5), .055, .055, 'b8c4d4', k=.0)
    [seg(S, curva([(sx * 1.45, 1.8, -.6), (sx * 1.6, 2.7, .2), (sx * 1.15, 3.75, .55), (0, 4.12, .6)], 5), .1, .1, 'ffd23a', k=.01) for sx in (1, -1)]
    rosto(S, 3.02, .66, .94, '4ab0ff', brow=.35, browUp=-.06); bochecha(S, 2.35, 1.22, .42, 'ffa0a0'); labio(S, 1.98, 2.1)
    return S

@reg
def vagalume():  # Vaga-Lume de Lampião: a barriga é um lampião de querosene, e quando dá vergonha ele se apaga
    S = novo('vagalume'); b = '5a3a8a'; m = 'd8923a'; k_ = '2e1f48'; S.mat = 'liso'; S.mats = [(m, 'metal'), ('ffe48a', 'liso'), ('fff0a0', 'liso'), ('cdeef6', 'liso')]
    # lampião: tanque, queimador, vidro abaulado com chama dentro, arame e chapeuzinho
    S.cyl((0, .62, .2), .98, .5, m, rad=.2, k=0); S.torus((0, .62, .2), .97, .07, 'f4c06a', k=.03); S.ell((-.82, .72, -.35), (.17, .17, .17), 'f4c06a', k=.03); S.cyl((0, .98, .2), .52, .3, 'b8702a', rad=.08, k=.04)
    S.add(lambda P: d_ell(P, V(0, 1.7, .2), V(.84, .82, .84)), 'fff0a0', .02); S.paint(lambda P: np.maximum(d_cone(P, V(0, 1.5, -.62), V(0, 2.2, -.62), .36, .05), P[:, 2]), 'ff9a2e', soft=.06); S.paint(lambda P: np.maximum(d_cone(P, V(0, 1.45, -.62), V(0, 1.8, -.62), .19, .04), P[:, 2]), 'fffbe0', soft=.04)
    S.cyl((0, 2.5, .2), .72, .24, m, rad=.09, k=.03); 
    for i in range(5): a = i / 5 * TAU + np.pi / 2; seg(S, curva([(np.cos(a) * .72, .95, .2 + np.sin(a) * .72), (np.cos(a) * .94, 1.7, .2 + np.sin(a) * .94), (np.cos(a) * .7, 2.45, .2 + np.sin(a) * .7)], 4), .085, .085, 'b8702a', k=.02)
    with em(S, 'Head'):
        S.ell((0, 3.6, -.2), (1.36, 1.2, 1.15), b, k=0); S.ell((0, 3.25, -.55), (1.05, .72, .82), '8a62c4', k=.15)
        for sx in (1, -1): S.add(lambda P, sx=sx: smax(d_ell(P, V(sx * .12, 4.1, .35), V(1.32, .86, 1.16)), .03 - sx * P[:, 0], .03), k_, .03); [S.ell(tuple(pele(S, (sx * x, 5.4, z))), (r, .08, r), 'ff9a5a', k=.02) for x, z, r in ((.5, .15, .2), (.9, .55, .15), (.42, .85, .13))]
        pelo(S, (0, 2.9, -.1), (.95, .3, .85), 26, .34, 'ffe9b8', seed=2, cai=.35, base=.16, k=.05)
        for sx in (1, -1): p, n = Fz(S, -sx * .6, 3.72); olho(S, p, n, 1.0, sx=sx, iris='ffcf4a')
        bochecha(S, 3.12, 1.0, .46, 'ff6aa0'); labio(S, 2.98, 1.35)
    for l, sx in LR():
        with em(S, 'Antena' + l): seg(S, curva([(sx * .42, 4.65, -.55), (sx * .75, 5.4, -.7), (sx * 1.25, 5.55, -1.0), (sx * 1.5, 5.25, -1.2)], 4), .085, .05, k_, k=.05); S.ell((sx * 1.52, 5.14, -1.22), (.23, .25, .23), 'ffe48a', k=.02); S.torus((sx * 1.51, 5.32, -1.2), .13, .04, m, k=.0)
        with em(S, 'Braco' + l): seg(S, curva([(sx * .95, 2.95, -.45), (sx * 1.6, 2.45, -.75), (sx * (1.0 if sx > 0 else 1.75), 2.3 if sx > 0 else 3.0, -1.35)], 5), .15, .13, k_, k=.05); mao(S, (sx * (.88 if sx > 0 else 1.78), 2.35 if sx > 0 else 3.15, -1.42), (-.8, .35, -.2) if sx > 0 else (0, 1, -.2), '8a62c4', r=.23, pol=-sx, fecha=.3, up=V(0, 1, 0) if sx > 0 else V(0, 0, 1))
        with em(S, 'Perna' + l): seg(S, [(sx * .62, .5, .1), (sx * .78, .1, -.05), (sx * .74, -.3, -.02)], .14, .12, k_, k=.05); sapato(S, sx * .74, -.12, 'e8483a', 'fff4e0', r=.27, L=.4) if 0 else S.ell((sx * .74, -.42, -.16), (.25, .18, .36), 'e8483a', k=.03)
        with em(S, 'Wing' + l):  # asa transparente com nervura em relevo
            for (x, y, z), (rx, ry), a, c_ in (((1.95, 4.55, .7), (1.35, .55), .38, 'cdeef6'), ((1.65, 3.75, .8), (1.0, .4), -.12, 'a8e0f4')):
                R = rotm(rz=sx * a, ry=-sx * .25); o = V(sx * x, y, z); S.add(lambda P, o=o, R=R, rx=rx, ry=ry: d_ell(P, o, V(rx, ry, .13), R), c_, .04)
                for t in (-.35, 0, .35): S.cap(tuple(o - R @ V(sx * rx * .8, 0, .06)), tuple(o + R @ V(sx * rx * .7, ry * t * 1.6, 0))  , .1, '5aa0c8', rb=.06, k=.03)
    return S

@reg
def saci():  # Saci de Pijama: pijama listrado com bolso, pantufa de coelho, travesseiro debaixo do braço e um redemoinho de folhas
    S = novo('saci'); pele_ = '8f5a38'; clara = 'b87a4e'; pj = '4a7ae8'; ver = 'e8302e'; S.mat = 'liso'; S.mats = [(pj, 'pano'), (ver, 'pano'), ('fff6e8', 'pano'), ('ffa8cc', 'pano')]
    S.ell((0, 2.05, 0), (.92, 1.0, .74), pj, k=0); S.ell((0, 1.45, 0), (.82, .55, .7), pj, k=.2); S.paint(lambda P: np.abs(np.sin(P[:, 0] * 7.5)) - .28, 'fff6e8', soft=.05)
    S.rbox((-.38, 1.95, -.68), (.24, .24, .08), .05, 'fff6e8', k=.02, R=rotm(ry=.35)); [S.ell((.05, y, -.76), (.08, .08, .05), 'ffd23a', k=.0) for y in (2.35, 1.95, 1.55)]
    [S.add(lambda P, sx=sx: d_cap(P, V(sx * .08, 2.75, -.62), V(sx * .55, 2.55, -.62), .13, .07), 'fff6e8', .03) for sx in (1, -1)]
    with em(S, 'Perna'):
        seg(S, [(.0, 1.2, 0), (.02, .8, -.02), (0, .5, 0)], .42, .36, pj, k=.1); S.paint(lambda P: np.abs(np.sin(P[:, 0] * 7.5)) - .28, 'fff6e8', soft=.05); S.torus((0, .55, 0), .34, .1, 'fff6e8', k=.03)
        S.ell((0, .3, -.18), (.5, .32, .72), 'ffc82e', k=.03); S.ell((0, .45, -.62), (.36, .3, .34), 'ffc82e', k=.06); [S.cap((sx * .16, .7, -.55), (sx * .3, 1.15, -.42), .11, 'ffc82e', rb=.1, k=.04) for sx in (1, -1)]; [S.ell((sx * .15, .55, -.92), (.055, .065, .04), '2a1820', k=.0) for sx in (1, -1)]; S.ell((0, .42, -.97), (.07, .05, .05), 'e8502a', k=.01); S.rbox((0, .06, -.2), (.42, .06, .66), .05, 'fff6e8', k=.02)
    with em(S, 'Head'):
        S.ell((0, 3.95, 0), (1.38, 1.22, 1.18), pele_, k=0); S.ell((0, 3.55, -.35), (1.12, .72, .85), pele_, k=.2); S.ell((0, 3.68, -1.18), (.17, .13, .12), clara, k=.06)
        for sx in (1, -1): S.ell((sx * 1.36, 3.8, .0), (.26, .32, .18), pele_, k=.06); S.carve(lambda P, sx=sx: d_ell(P, V(sx * 1.4, 3.8, -.16), V(.13, .18, .1)), clara, k=.04)
        for sx in (1, -1): p, n = Fz(S, -sx * .6, 3.98); olho(S, p, n, .98, sx=sx, iris='be783c', brow=.25 if sx > 0 else -.1, browUp=.02)
        bochecha(S, 3.42, .98, .42, 'e87a5a'); labio(S, 3.22, 1.3)
    with em(S, 'Gorro'):
        t = curva([(0, 4.75, .1), (.25, 5.5, .2), (1.0, 5.95, .35), (1.75, 5.6, .5), (2.0, 4.95, .5)], 5); S.add(lambda P: smax(d_ell(P, V(0, 4.35, .08), V(1.46, 1.05, 1.27)), 4.52 - .22 * P[:, 2] - P[:, 1], .06), ver, 0); seg(S, t, 1.0, .2, ver, k=.2)
        S.add(lambda P: smax(np.abs(d_ell(P, V(0, 4.35, .08), V(1.5, 1.08, 1.31))) - .13, np.abs(P[:, 1] - 4.58 + .22 * P[:, 2]) - .17, .08), 'fff6e8', .03); S.add(rugoso(lambda P: np.linalg.norm(P - V(2.02, 4.72, .5), axis=1) - .32, .2, 7.), 'fff6e8', 0)
        [S.cap(tuple(a), tuple(b_), .05, 'b81e24', k=.03) for a, b_ in (((-.95, 5.0, -.5), (.1, 5.45, -.62)), ((-.4, 5.5, -.35), (.7, 5.8, -.3)))]
    for l, sx in LR():
        with em(S, 'Braco' + l):
            if sx > 0: seg(S, curva([(.8, 2.65, 0), (1.45, 2.3, -.2), (1.35, 1.75, -.6)], 5), .3, .25, pj, k=.1); S.paint(lambda P: np.abs(np.sin(P[:, 1] * 7.5)) - .28, 'fff6e8', soft=.05); mao(S, (1.25, 1.62, -.75), (-.6, -.1, -.5), pele_, r=.24, pol=-1, fecha=.7)
            else: seg(S, curva([(-.8, 2.65, 0), (-1.5, 2.8, -.1), (-1.85, 3.55, -.3)], 5), .3, .25, pj, k=.1); S.paint(lambda P: np.abs(np.sin(P[:, 0] * 7.5 + P[:, 1] * 3)) - .28, 'fff6e8', soft=.05); mao(S, (-1.92, 3.8, -.35), (-.15, 1, -.1), pele_, r=.26, pol=1, fecha=.05, up=V(0, 0, 1))
    with em(S, 'BracoL'): R = rotm(rz=-.35, ry=.3); o = V(1.55, 1.75, -.2); S.add(lambda P: d_ell(P, o, V(.72, .5, .32), R) * .5 + d_rbox(P, o, V(.66, .46, .22), .2, R) * .5, 'fff6e8', .0); [S.cap(tuple(o + R @ V(x * .62, y * .42, 0)), tuple(o + R @ V(x * .8, y * .58, 0)), .09, 'fff6e8', rb=.05, k=.04) for x in (-1, 1) for y in (-1, 1)]; S.paint(lambda P: np.where(np.linalg.norm(P - o, axis=1) < .95, np.maximum(np.abs(np.abs((P - o) @ R[:, 0]) - .3) - .05, np.abs((P - o) @ R[:, 2]) - .6), 9), '8ab0ff')
    with em(S, 'Swirl'):  # redemoinho em fita, com folhas presas
        for f_, r0 in ((0, 0), (np.pi, .1)):
            w = [V(np.cos(t + f_) * (.72 + r0 + t * .115), .12 + t * .115, np.sin(t + f_) * (.66 + r0 + t * .1)) for t in np.linspace(0, 8.6, 44)]; [S.cap(tuple(w[i]), tuple(w[i + 1]), .03 + .11 * np.sin(np.pi * i / 43), ('f4efe4', 'd8cbb4')[int(f_ > 0)], k=.02) for i in range(43)]
        for t, c_ in ((1.2, '6ab04a'), (3.4, 'e8a03a'), (5.2, '6ab04a'), (7.0, 'c8642a')): o = V(np.cos(t) * (.95 + t * .115), .2 + t * .115, np.sin(t) * (.9 + t * .1)); S.add(lambda P, o=o, t=t: d_ell(P, o, V(.28, .05, .13), rotm(ry=t, rz=.6)), c_, .02)
    return S

@reg
def sanfona():  # Sanfona Bocejona: fole de verdade dobrando no meio, teclado de um lado, botões do outro, chapéu de couro e um bocejo musical
    S = novo('sanfona'); r = 'd8263c'; o_ = 'f2c23e'; cr = 'fff2d8'; k_ = '2b2230'; S.mat = 'liso'; S.mats = [('a8642e', 'madeira'), (o_, 'metal'), ('6a4224', 'madeira')]
    def dobra(S, sx, n=5):
        for i in range(n):
            t = (i + .5) / n; x = sx * t * 1.25; a = -sx * t * .3; y = 2.35 - t * .12; S.rbox((x, y, 0), (.13, 1.28, .92), .09, cr if i % 2 else k_, k=.02, R=rotm(rz=a)); S.rbox((x + sx * .12, y, 0), (.05, 1.1, .76), .04, r, k=.02, R=rotm(rz=a))
    S.rbox((0, 2.36, 0), (.12, 1.34, .97), .1, k_, k=0); S.rbox((0, 2.36, 0), (.05, 1.4, 1.02), .05, o_, k=.02)
    for l, sx in LR():
        with em(S, 'Fole' + l):
            dobra(S, sx); R = rotm(rz=-sx * .34); c_ = V(sx * 1.75, 2.18, 0); S.rbox(tuple(c_), (.46, 1.45, 1.05), .2, r, k=.0, R=R); 
            for y in (-1.22, 1.22): S.rbox(tuple(c_ + R @ V(0, y, 0)), (.5, .12, 1.09), .06, o_, k=.02, R=R)
            o = c_ + R @ V(0, 0, -1.06); S.torus(tuple(o), .3, .07, o_, k=.02, R=R @ rotm(rx=np.pi / 2)); S.ell(tuple(o), (.13, .13, .07), o_, k=.0); [S.ell(tuple(o + R @ V(np.cos(u) * .46, np.sin(u) * .46, 0)), (.1, .1, .06), o_, k=.0) for u in np.arange(6) * TAU / 6 + .52]; [S.rbox(tuple(c_ + R @ V(0, y, -1.06)), (.3, .035, .04), .02, o_, k=.0, R=R) for y in (-.9, -.74, .74, .9)]
            if sx > 0: [S.rbox(tuple(c_ + R @ V(.6, -1.05 + i * .24, -.32)), (.14, .1, .52), .04, 'fffaf0', k=.0, R=R) for i in range(9)]; [S.rbox(tuple(c_ + R @ V(.68, -.93 + i * .24, -.1)), (.13, .055, .32), .03, k_, k=.0, R=R) for i in (0, 1, 3, 4, 5, 7)]
            else: [S.ell(tuple(c_ + R @ V(-.48, -.9 + i * .3, -.6 + j * .4)), (.1, .1, .1), ('fffaf0', o_)[(i + j) % 2], k=.0) for i in range(7) for j in range(4)]
            S.cap(tuple(c_ + R @ V(0, -1.4, -.1)), (sx * 1.95, .35, -.1), .17, '6a4224', k=.05); S.ell((sx * 2.0, .26, -.32), (.38, .27, .62), '6a4224', k=.05); S.rbox((sx * 2.0, .1, -.32), (.36, .1, .58), .1, k_, k=.01)
    with em(S, 'Head'):  # cabeça brota do fole, com fole no pescoço
        for i in range(4): S.torus((0, 3.55 + i * .16, -.1), .5 - i * .03, .11, (cr, k_)[i % 2], k=.02)
        S.ell((0, 4.85, -.15), (1.32, 1.12, 1.1), r, k=.04); S.ell((0, 4.5, -.45), (1.1, .72, .85), 'f0584a', k=.15); [S.torus((sx * 1.3, 4.8, -.1), .24, .09, o_, k=.02, R=rotm(rz=np.pi / 2)) for sx in (1, -1)]
        for sx in (1, -1): p, n = Fz(S, -sx * .55, 5.08); olho(S, p, n, .9, sx=sx, iris='f2c23e', brow=-.3)
        bochecha(S, 4.62, 1.0, .4, 'ffa07a'); labio(S, 4.3, 1.45); p = pele(S, (1.12, 4.75, -.85)); S.cap(tuple(p), tuple(p + V(.05, -.24, -.05)), .04, 'a8e4ff', rb=.1, k=.02)
    with em(S, 'Chapeu'):  # chapéu de couro
        c_ = V(0, 5.62, -.1); S.add(lambda P: (np.maximum(np.hypot(P[:, 0] / 1.7, (P[:, 2] + .1) / 1.25) * 1.4 - 1.4, np.abs(P[:, 1] - 5.62 - .34 * np.clip(np.abs(P[:, 0]) - .75, 0, 2) ** 1.4) - .07) - .03) * .85, 'a8642e', 0); S.add(lambda P: smax(d_ell(P, c_, V(.98, .85, .9)), 5.62 - P[:, 1], .05), 'b8743a', .05); [S.cap((x + 0, 6.02, -.93 + abs(x) * .15), (x + np.cos(t) * .17, 6.02 + np.sin(t) * .17, -.95 + abs(x) * .15), .06, 'ffe0a0', rb=.02, k=.02) for x in (-.45, 0, .45) for t in np.arange(5) * TAU / 5 + np.pi / 2]; S.paint(lambda P: np.abs(P[:, 1] - 5.76) - .05 + np.where(np.hypot(P[:, 0], P[:, 2]) > 1.05, 9, 0), '6a3a1a')
    with em(S, 'Nota'):  # notas saindo do bocejo
        for x, y, z, c_ in ((1.55, 5.7, -.9, o_), (2.15, 6.4, -.6, cr)): S.ell((x, y, z), (.21, .15, .1), c_, k=.0, R=rotm(rz=.4)); S.cap((x + .17, y + .05, z), (x + .2, y + .62, z), .045, c_, k=.02); S.cap((x + .2, y + .62, z), (x + .45, y + .42, z), .075, c_, rb=.03, k=.02)
    return S

@reg
def frevo():  # Sombrinha de Frevo: chute lá no alto, gola de babado, fitas nos braços e a sombrinha que não para
    S = novo('frevo'); la = 'ffb04a'; ve = 'e8303e'; am = 'ffd23a'; az = '2f86e0'; vd = '3fb45a'; COR = (ve, am, vd, az); S.mat = 'liso'; S.mats = [('fff4e0', 'pano')]
    S.ell((0, 1.75, 0), (.82, .85, .68), az, k=0); S.paint(lambda P: np.abs(np.sin(np.arctan2(P[:, 0], -P[:, 2]) * 4)) - .3, am, soft=.03); S.torus((0, 1.3, 0), .74, .13, ve, k=.04)
    with em(S, 'Saia'):  # tirinhas de cetim
        for i in range(14): t = i / 14 * TAU; d = V(np.sin(t), 0, np.cos(t)); S.cap(tuple(V(0, 1.28, 0) + d * V(.72, 0, .62)), tuple(V(0, .78, 0) + d * V(1.12, 0, 1.0)), .17, COR[i % 4], rb=.13, k=.02)
    with em(S, 'Head'):
        S.ell((0, 3.35, 0), (1.3, 1.15, 1.1), la, k=0); S.ell((0, 3.0, -.4), (1.05, .7, .82), 'ffc878', k=.15); S.ell((0, 3.12, -1.2), (.15, .13, .12), 'ff8a4a', k=.04)
        for i in range(16): t = i / 16 * TAU; d = V(np.sin(t), 0, np.cos(t)); S.ell(tuple(V(0, 2.42 + .07 * (-1) ** i, 0) + d * V(1.0, 0, .85)), (.27, .13, .27), COR[i % 4], k=.03)
        S.add(lambda P: smax(d_ell(P, V(0, 3.5, .05), V(1.38, 1.2, 1.17)), 4.05 - .1 * P[:, 2] - P[:, 1], .06), vd, .02); S.paint(lambda P: np.maximum(np.abs(((np.arctan2(P[:, 0], P[:, 2]) / TAU * 10) % 1) - .5) - .25, 4.12 - P[:, 1]), am); S.torus((0, 4.08, .05), 1.12, .13, ve, k=.03)
        for sx in (1, -1): p, n = Fz(S, -sx * .55, 3.38); olho(S, p, n, .94, sx=sx, iris='3fae5a')
        bochecha(S, 2.85, .95, .44, 'ff6a5a'); labio(S, 2.68, 1.35); S.cap((0, 4.6, .05), (0, 5.3, .05), .1, 'a8642e', k=.03)
    with em(S, 'Blades'):  # sombrinha: oito gomos, varetas, bolinhas na ponta
        def copa(P): x, z = P[:, 0], P[:, 2] - .05; a = np.arctan2(z, x); rr = np.hypot(x, z); u = (a / TAU * 8) % 1; R0 = 2.55 * (1 - .4 * u * (1 - u)); y = 6.3 - 1.05 * (rr / 2.5) ** 2 - .12 * np.sin(np.pi * u) * (rr / 2.5); return np.maximum(np.abs(P[:, 1] - y) * .72 - .075, rr - R0)
        S.add(copa, ve, 0); [S.paint(lambda P, i=i: np.where((np.floor(np.arctan2(P[:, 2] - .05, P[:, 0]) / TAU * 8) % 4) == i, -1, 1), COR[i]) for i in range(1, 4)]
        S.paint(lambda P: np.abs(np.hypot(P[:, 0], P[:, 2] - .05) - 1.75) - .07, 'fff4e0')
        for i in range(8): t = i / 8 * TAU; e = V(np.cos(t) * 2.52, 5.24, .05 + np.sin(t) * 2.52); S.ell(tuple(e), (.13, .13, .13), 'fff4e0', k=.02); S.cap((np.cos(t) * .2, 5.9, .05 + np.sin(t) * .2), tuple(e + V(0, -.02, 0)), .035, 'c8d0dc', k=.0)
        S.cap((0, 5.2, .05), (0, 6.75, .05), .08, 'a8642e', rb=.06, k=.02); S.ell((0, 6.85, .05), (.17, .22, .17), am, k=.02)
    for l, sx in LR():
        with em(S, 'Braco' + l):
            q = curva([(sx * .75, 2.05, 0), (sx * 1.5, 1.95 + sx * .35, -.15), (sx * 1.95, 2.35 + sx * .75, -.45)], 5); seg(S, q, .27, .2, am if sx > 0 else ve, k=.08); mao(S, tuple(q[-1] + V(sx * .05, .18, -.08)), (sx * .3, 1, -.2), 'ffc878', r=.25, pol=-sx, fecha=.05, up=V(0, 0, 1))
            for i, c_ in enumerate((az, vd, ve if sx > 0 else am)): o = q[6] + V(0, -.12, 0); seg(S, curva([tuple(o), tuple(o + V(sx * (.05 + i * .16), -.4, .1)), tuple(o + V(sx * (.2 + i * .12), -.75 - i * .08, -.05)), tuple(o + V(sx * (.05 + i * .25), -1.1, .1))], 4), .09, .05, c_, k=.02)
        with em(S, 'Perna' + l):  # uma perna no chão, outra no chute
            q = curva([(.42, 1.15, 0), (1.05, .85, -.5), (1.5, 1.15, -1.3)], 5) if sx > 0 else curva([(-.4, 1.15, 0), (-.62, .75, -.15), (-.52, .4, .1)], 5); seg(S, q, .29, .2, az if sx < 0 else vd, k=.08); e = q[-1]
            if sx > 0: S.ell(tuple(e + V(.08, .16, -.12)), (.27, .42, .28), ve, k=.05, R=rotm(rx=-.35)); S.ell(tuple(e + V(.08, .16, -.3)), (.29, .44, .1), 'fff4e0', k=.02, R=rotm(rx=-.35))
            else: sapato(S, -.52, -.02, ve, 'fff4e0', r=.3, L=.46)
            S.torus(tuple(q[-3]), .24, .08, am, k=.02, R=rotm(rx=1.2 if sx > 0 else 0))
    return S

@reg
def tucano():  # Tucano DJ: bico em degradê do tamanho da ideia, fone de estúdio, mesa pendurada no peito e o vinil rodando
    S = novo('tucano'); k_ = '23233a'; am = 'ffc22a'; S.mats = [(am, 'liso'), ('ff8a1e', 'liso'), ('e8303e', 'liso'), ('3a3a4c', 'liso'), ('c8d0dc', 'metal'), ('5ad0ff', 'liso')]
    S.ell((0, 1.9, .2), (1.25, 1.3, 1.15), k_, k=0); S.ell((0, 2.0, -.35), (.9, 1.0, .78), 'fff8ec', k=.12); S.ell((0, 2.65, -.55), (.82, .5, .55), am, k=.12); S.ell((0, .85, .95), (.45, .3, .45), 'e8303e', k=.15)
    with em(S, 'Cauda'): [S.cap((x * .3, 1.3, 1.1), (x * .75, .75, 2.15), .24, k_ if x else '3a3a5c', rb=.16, k=.06) for x in (-1, 0, 1)]
    with em(S, 'Head'):
        S.ell((0, 3.75, -.05), (1.25, 1.12, 1.1), k_, k=.0); S.ell((0, 3.2, -.35), (.95, .6, .72), 'fff8ec', k=.15); [cone(S, (x, 4.7, .0), (x * 1.6, 5.35 - abs(x) * .4, .45), .19, k_, rb=.05, k=.08) for x in (-.25, 0, .25)]
        for sx in (1, -1): p, n = Fz(S, -sx * .72, 4.12); S.paint(lambda P, p=p: d_ell(P, p, V(.62, .64, .7)), '5ad0ff', soft=.02); olho(S, p, n, .84, sx=sx, iris='2a9ae0')
    with em(S, 'Bico'):
        q = curva([(0, 3.38, -.85), (0, 3.42, -1.6), (0, 3.2, -2.4), (0, 2.62, -2.95)], 6); n_ = len(q); [S.add(lambda P, a=q[i], b=q[i + 1], u=i / n_, w=(i + 1) / n_: d_cap(P * V(1.25, 1, 1), a * V(1.25, 1, 1), b * V(1.25, 1, 1), .5 * (1 - u) ** .6 + .07, .5 * (1 - w) ** .6 + .07) * .85, am, .06) for i in range(n_ - 1)]
        q2 = curva([(0, 3.0, -.85), (0, 2.92, -1.6), (0, 2.72, -2.2)], 5); seg(S, q2, .34, .1, 'ff8a1e', k=.04)
        S.paint(lambda P: 2.05 + P[:, 2] + .25 * np.sin(P[:, 1] * 5), 'ff8a1e', soft=.35); S.paint(lambda P: 2.5 + P[:, 2], '23233a', soft=.06); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 3.72 + .1 * P[:, 2] * 0) - .1 - .03 * P[:, 2], 1.2 + P[:, 2] + 0), '7ae06a', soft=.18)
        [S.paint(lambda P, z=z: np.maximum(d_cone(P * V(0, 1, 1), V(0, 3.08, z), V(0, 3.36, z + .05), .1, .02), -9), '23233a') for z in (-1.25, -1.55, -1.85, -2.15)]; [S.ell((sx * .24, 3.72, -.98), (.05, .05, .09), '7a4a0a', k=.02) for sx in (1, -1)]
    with em(S, 'Fone'):
        q = curva([(1.3, 3.75, .05), (1.2, 4.85, .1), (0, 5.25, .12), (-1.2, 4.85, .1), (-1.3, 3.75, .05)], 6); seg(S, q, .13, .13, 'e8303e', k=.03); seg(S, [p * V(.93, .985, 1) for p in q[5:-5]], .12, .12, '3a3a4c', k=.02)
        for sx in (1, -1): S.cyl((sx * 1.38, 3.68, .05), .52, .34, 'e8303e', rad=.12, k=.02, R=rotm(rz=np.pi / 2)); S.torus((sx * 1.24, 3.68, .05), .42, .14, '3a3a4c', k=.02, R=rotm(rz=np.pi / 2)); S.cyl((sx * 1.58, 3.68, .05), .3, .12, 'ffd23a', rad=.04, k=.0, R=rotm(rz=np.pi / 2))
    S.rbox((0, 1.5, -1.5), (1.35, .15, .62), .09, '3a3a4c', k=.0, R=rotm(rx=-.55)); [seg(S, curva([(sx * 1.1, 1.6, -1.35), (sx * 1.25, 2.4, -.5), (sx * .85, 2.95, .4)], 4), .08, .08, 'e8303e', k=.0) for sx in (1, -1)]
    Rm = rotm(rx=-.55); m0 = V(0, 1.5, -1.5); [S.rbox(tuple(m0 + Rm @ V(x, .17, -.3 + (i % 2) * .3)), (.07, .06, .1), .03, c_, k=.0, R=Rm) for i, (x, c_) in enumerate(((-.2, 'ffd23a'), (-.07, '5ad0ff'), (.07, 'e8303e'), (.2, '7ae06a')))]; [S.ell(tuple(m0 + Rm @ V(x, 0, -.63)), (.085, .085, .06), c_, k=.0) for x, c_ in ((-1.1, '7ae06a'), (-.85, '7ae06a'), (-.6, 'ffd23a'), (.6, 'e8303e'), (.85, 'ffd23a'), (1.1, '7ae06a'))]
    with em(S, 'Blades'): R = rotm(rx=-.55); o = V(.78, 1.64, -1.58); S.cyl(tuple(o), .5, .07, '14101c', rad=.02, k=.0, R=R); S.torus(tuple(o + R @ V(0, .04, 0)), .34, .018, '5a5a70', k=.0, R=R); S.cyl(tuple(o + R @ V(0, .03, 0)), .19, .07, 'e8303e', rad=.02, k=.0, R=R); S.ell(tuple(o + R @ V(.1, .08, .02)), (.05, .03, .05), 'fff8ec', k=.0)
    R = rotm(rx=-.55); o = V(-.78, 1.64, -1.58); S.cyl(tuple(o), .5, .07, '14101c', rad=.02, k=.0, R=R); S.cyl(tuple(o + R @ V(0, .03, 0)), .19, .07, '5ad0ff', rad=.02, k=.0, R=R)
    for l, sx in LR():
        with em(S, 'Asa' + l):
            q = curva([(sx * 1.1, 2.55, .1), (sx * 1.75, 2.1, -.3), (sx * (1.35 if sx > 0 else 2.0), 1.95 if sx > 0 else 3.0, -1.3 if sx > 0 else -.8)], 5); seg(S, q, .36, .24, k_, k=.08); e = q[-1]; u = q[-1] - q[-3]; u /= np.linalg.norm(u); [S.cap(tuple(e), tuple(e + u * .48 + V(0, a * .5, 0) + V(a * .5, 0, 0)), .16, '3a3a5c' if a else k_, rb=.09, k=.05) for a in (-.6, 0, .6)]
        with em(S, 'Pe' + l): S.cap((sx * .5, .75, .1), (sx * .52, .25, .05), .12, 'ff8a1e', k=.04); [S.cap((sx * .52, .14, .0), (sx * .52 + a * .3, .1, -.55 + abs(a) * .1), .13, 'ff8a1e', rb=.09, k=.05) for a in (-1, 0, 1)]
    return S

@reg
def maritaca():  # Maritaca Fofoqueira: bobes no cabelo, robe florido, leque aberto e a asa em concha para ouvir melhor
    S = novo('maritaca'); v = '4ac04a'; vc = '9ae85a'; S.mat = 'pena'; S.mats = [('ff7ab8', 'pano'), ('fff4ec', 'liso'), ('ffd27a', 'liso'), ('ffb0d0', 'liso'), ('a8e0ff', 'liso'), ('ffe38a', 'liso'), ('e8303e', 'pano'), ('d8a870', 'liso')]
    S.ell((0, 2.0, .15), (1.12, 1.3, 1.0), v, k=0); n0 = len(S.shapes); S.ell((0, 2.1, -.4), (.72, 1.0, .62), vc, k=.12)
    casca(S, lambda P: np.maximum(P[:, 1] - 2.85, np.where(P[:, 2] < 0, .3 + .12 * (P[:, 1] - 1.0) - np.abs(P[:, 0] - .05), -9.)), .1, 'ff7ab8', n=n0); g = np.random.default_rng(2)  # robe
    for i in range(26): t = g.uniform(.45, 5.8); y = g.uniform(1.0, 2.7); p = pele(S, (np.sin(t) * 1.4, y, .15 - np.cos(t) * 1.3)); [S.paint(lambda P, c_=p + V(np.cos(t) * np.cos(u), np.sin(u), np.sin(t) * np.cos(u)) * .1: np.linalg.norm(P - c_, axis=1) - .07, 'fff4ec') for u in np.arange(5) * TAU / 5]; S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .05, 'ffd23a')
    seg(S, curva([(-1.0, 1.75, -.45), (0, 1.62, -1.12), (1.0, 1.75, -.45), (1.15, 1.8, .4)], 5), .1, .1, 'e8303e', k=.02); [S.ell((sx * .2, 1.62, -1.18), (.2, .13, .1), 'e8303e', k=.02, R=rotm(rz=sx * .4)) for sx in (1, -1)]; [S.cap((sx * .06, 1.55, -1.16), (sx * .18, 1.05, -1.2), .07, 'e8303e', rb=.09, k=.02) for sx in (1, -1)]
    for i in range(15): t = (i / 14 - .5) * 4.6; S.ell((np.sin(t) * .98, 2.92 + .05 * (i % 2), .05 - np.cos(t) * .9), (.2, .15, .18), 'fff4ec', k=.04)
    with em(S, 'Cauda'): [S.cap((x * .2, 1.0, .9), (x * .42, .15 + abs(x) * .1, 2.1), .2, ('2a8a3a', '3a7ae0', '2a8a3a')[x + 1], rb=.12, k=.05) for x in (-1, 0, 1)]
    with em(S, 'Head'):
        S.ell((0, 3.95, -.1), (1.22, 1.15, 1.08), v, k=0); S.ell((0, 3.6, -.45), (1.0, .72, .8), vc, k=.18); S.ell((0, 4.6, -.75), (.6, .3, .35), 'ff8a4a', k=.18)
        for sx in (1, -1): p, n = Fz(S, -sx * .58, 4.12); S.paint(lambda P, p=p: d_ell(P, p, V(.58, .6, .7)), 'fff4ec', soft=.03); olho(S, p, n, .88, sx=sx, iris='ff8a1e', brow=.3, browUp=.02)
        bochecha(S, 3.55, .92, .4, 'ff6a8a')
        q = curva([(0, 3.95, -1.05), (0, 3.95, -1.6), (0, 3.6, -1.95), (0, 3.2, -1.85)], 5); seg(S, q, .36, .07, 'ffd27a', k=.04); S.ell((0, 3.4, -1.35), (.24, .2, .3), 'e8a84a', k=.03); S.ell((0, 3.52, -1.42), (.15, .08, .26), 'e8506a', k=.0)
    with em(S, 'Bobes'):
        for x, y, z, c_, rz in ((0, 5.15, -.35, 'ffb0d0', 0), (-.68, 4.95, -.25, 'a8e0ff', .5), (.68, 4.95, -.25, 'ffe38a', -.5), (-.35, 5.2, .35, 'ffe38a', .2), (.38, 5.2, .35, 'a8e0ff', -.2), (0, 4.95, .9, 'ffb0d0', 0)):
            R = rotm(rz=rz + np.pi / 2); S.cyl((x, y, z), .25, .62, c_, rad=.06, k=.0, R=R); [S.torus((x + np.cos(rz) * a * .22, y + np.sin(rz) * a * .22, z), .25, .035, 'fff4ec', k=.0, R=R) for a in (-1, 0, 1)]
    for l, sx in LR():
        with em(S, 'Asa' + l):
            q = curva([(1.0, 2.6, .05), (1.75, 2.2, -.35), (1.5, 2.6, -1.15)], 5) if sx > 0 else curva([(-1.0, 2.6, .05), (-1.8, 2.75, -.1), (-1.75, 3.65, -.45)], 5); seg(S, q, .36, .28, 'ff7ab8', k=.08); e = q[-1]; S.torus(tuple(q[-2]), .3, .1, 'fff4ec', k=.03, R=rotm(rx=1.2) if sx > 0 else rotm())
            if sx > 0: mao(S, tuple(e + V(-.05, .1, -.15)), (-.3, .6, -.6), v, r=.25, pol=-1, fecha=.8)
            else: mao(S, tuple(e + V(.05, .25, -.05)), (.45, 1, -.15), v, r=.28, pol=1, fecha=.35, up=V(0, 0, 1))
        with em(S, 'Pe' + l): S.ell((sx * .5, .3, -.2), (.4, .3, .55), '22b8ac', k=.05); S.ell((sx * .5, .5, -.42), (.2, .17, .17), 'ffd23a', k=.03); S.rbox((sx * .5, .1, -.18), (.36, .1, .52), .1, 'fff4ec', k=.01)
    with em(S, 'AsaL'):  # leque
        o = V(1.42, 2.75, -1.38)
        for i in range(9): a = (i - 4) * .24; d = V(np.sin(a), np.cos(a), -.05); S.cap(tuple(o), tuple(o + d * 1.15), .035, 'd8a870', k=.0); S.add(lambda P, d=d, a=a, i=i: d_ell(P, o + d * .82, V(.17, .42, .035), rotm(rz=-a)), ('e8303e', 'ffd23a')[i % 2], .01)
    return S


if __name__ == '__main__':
    for nm in sys.argv[1:]: salva(nm)

# ---- leva 6: os que ainda tinham cara de primeira versão
@reg
def boitata():  # Boitatá: cobra de fogo que engoliu os olhos da mata; azul na brasa do rabo, ouro na barriga, juba acesa
    S = novo('boitata'); CO = ('2a6ae8', '3ac8f0', 'ffe88a', 'ffb02e', 'ff7a1e', 'f4481a'); S.mat = 'couro'; S.mats = [('ffe88a', 'liso'), ('fff0b0', 'liso'), ('2b1a22', 'pedra'), ('fff6c8', 'liso')]
    pts = []
    for i in range(40): t = i / 39; a = 2.4 + t * TAU * 1.62; r = 2.05 - .75 * t; pts.append(V(np.cos(a) * r, .5 + 1.35 * t ** 1.3, np.sin(a) * r + .35))
    nk = curva([pts[-3], pts[-1], (.25, 2.75, 1.0), (-.12, 3.5, .55), (0, 4.25, -.3)], 5)[5:]; tudo = pts[:-1] + nk; n = len(tudo) - 1
    def cor(t): f = min(t * 1.02, .999) * (len(CO) - 1); j = int(f); return hexc(CO[j]) * (1 - f + j) + hexc(CO[j + 1]) * (f - j)
    pc = lambda i: 'Cauda' if i < 8 else '' if i < 40 else 'Pescoco1' if i < 47 else 'Pescoco2'
    for i in range(n):
        t = i / n; ra = lambda t: .1 + .5 * min(1, t * 3.2) - .06 * max(0, t - .75) * 4
        with em(S, pc(i)): S.cap(tuple(tudo[i]), tuple(tudo[i + 1]), ra(t), cor(t), rb=ra((i + 1) / n), k=.03)
    for i in range(41, n - 1):  # placas da barriga
        a, b = tudo[i], tudo[i + 1]; d = (b - a) / np.linalg.norm(b - a); f = np.cross(np.cross(d, V(0, 0, -1)), d); f /= np.linalg.norm(f) + 1e-9
        with em(S, pc(i)): S.ell(tuple((a + b) / 2 + f * .36), (.36, .13, .22), 'ffe88a', k=.03, R=frame(f) if 0 else None)
    for i in range(3, n - 5, 3):  # crista de labareda no lombo
        a = tudo[i]; o = a - V(0, a[1], .35); o = o / (np.linalg.norm(o) + 1e-6); u = V(0, 1, 0) * (.75 if i < 40 else .15) + (o * .5 if i < 40 else V(0, 0, 1.1)); rr = .5 * min(1, i / n * 3.2); c0 = a + u * rr * .75; h = .42 + .3 * (i % 2)
        with em(S, pc(i)): chama(S, [tuple(c0), tuple(c0 + u * h * .5 + V(.07, .05, 0)), tuple(c0 + u * h + V(-.09, .16, .05))], .2, ('7ae8ff', 'fff0b0', 'ffd23a', 'ff9a2a')[min(3, int(i / n * 4.4))], k=.07, m=3)
    for i, q in ((13, .33), (19, .4), (25, .36), (31, .42), (36, .34)):  # os olhos que ele engoliu, piscando por dentro
        a = tudo[i]; o = a - V(0, a[1] - .12, .35); o[1] = .25; o = o / np.linalg.norm(o); p, nn = surface_point(S, tuple(a + o * 2), tuple(-o)); R = frame(nn)
        if p[2] > 1.4: continue
        S.paint(lambda P: d_ell(P, p, V(q, q * .78, .4), R), '7a1a08'); S.paint(lambda P: d_ell(P, p, V(q * .82, q * .6, .4), R), ('ffd23a', '8af0c8', 'ffb0e0')[i % 3]); S.paint(lambda P: d_ell(P, p, V(q * .16, q * .52, .4), R), '4a1008'); S.paint(lambda P: np.linalg.norm(P - p - R[:, 0] * q * .3 - R[:, 1] * q * .25, axis=1) - q * .13, 'ffffff')
    with em(S, 'Head'):
        S.ell((0, 4.75, -.95), (1.32, 1.0, 1.2), 'f4481a', k=0); S.ell((0, 4.28, -1.55), (1.12, .62, .92), 'ff7a2a', k=.22); S.ell((0, 3.95, -1.35), (.95, .3, .85), 'ffe88a', k=.12); S.ell((0, 5.2, -1.35), (.5, .4, .5), 'ffb02e', k=.3)
        for sx in (1, -1):
            seg(S, curva([(sx * .62, 5.5, -.75), (sx * 1.05, 6.05, -.7), (sx * 1.02, 6.6, -1.1)], 5), .22, .05, '2b1a22', k=.05); S.torus((sx * .78, 5.72, -.72), .2, .055, 'ffd23a', k=.01, R=rotm(rz=-sx * .7)); S.ell((sx * .3, 4.6, -2.36), (.09, .06, .08), '7a1a08', k=.02)
            seg(S, curva([(sx * .75, 4.12, -2.1), (sx * 1.35, 3.85, -2.35), (sx * 1.6, 4.25, -2.5), (sx * 1.95, 4.15, -2.35)], 4), .1, .03, 'ffd23a', k=.04)  # bigode de fogo
        rosto(S, 4.92, .68, 1.0, 'ffb01e', brow=.35); labio(S, 4.1, 1.85)
        for x, z in ((-.35, -.7), (0, -.75), (.35, -.7)): S.ell((x, 5.62 + .06 * (x == 0), z), (.13, .17, .1), 'fff0b0', k=.02)
    with em(S, 'Hair'):  # juba em três camadas
        for j, (n_, R0, h, cr) in enumerate(((9, 1.15, 1.75, 'f4481a'), (7, .85, 1.5, 'ff9a2a'), (5, .5, 1.25, 'ffe05a'))):
            for i in range(n_):
                u = (i / (n_ - 1) - .5) * 3.5; d = V(np.sin(u), np.cos(u), 0); o = V(0, 4.72, -.35 + j * -.08 + .25 * (2 - j)) + d * R0 * V(1, .82, 1); s = (-1) ** i * .2
                chama(S, [tuple(o), tuple(o + d * h * .4 + V(s, .1, .22)), tuple(o + d * h * .72 + V(-s, .28, .42)), tuple(o + d * h * .85 + V(s * .4, .62, .4))], .36 - j * .05, cr, k=.1)
    return S

@reg
def gatochoque():  # Gato Choque: roeu a extensão e adorou; lâmpada acesa na cabeça, fita isolante na orelha, rabo de tomada
    S = novo('gatochoque'); f = '34488a'; b = 'dce8ff'; am = 'ffe45a'; lj = 'ff8a2e'; S.mat = 'pelo'; S.mats = [(lj, 'liso'), ('f4f0e4', 'liso'), ('fff6b0', 'liso'), ('c8ccd8', 'metal'), ('201826', 'liso'), ('e0b84a', 'metal'), ('ffd23a', 'liso')]
    S.ell((0, 1.6, .3), (1.05, 1.1, 1.0), f, k=0); S.ell((0, 1.5, -.42), (.7, .82, .5), b, k=.1); pelo(S, (0, 1.65, .35), (1.0, 1.05, .95), 26, .42, f, seed=4, filtro=lambda d: d[2] > -.2, cai=-.25, base=.22, ponta=am)
    for l, sx in LR():
        with em(S, 'Pata' + l): seg(S, [(sx * .55, 1.15, -.35), (sx * .6, .55, -.55), (sx * .62, .28, -.6)], .3, .27, f, k=.1); S.ell((sx * .62, .24, -.78), (.36, .25, .44), b, k=.07); [S.ell((sx * .62 + q * .2, .2, -1.14), (.12, .14, .1), b, k=.03) for q in (-1, 0, 1)]
        S.ell((sx * .82, .5, .55), (.42, .48, .58), f, k=.1); S.ell((sx * .92, .2, .15), (.28, .2, .4), b, k=.06)
    R = rotm(rz=-.15)
    with em(S, 'Head'):
        c = V(0, 3.2, -.1); S.ell(tuple(c), (1.55, 1.22, 1.15), f, k=0); S.ell((0, 2.78, -.75), (.85, .55, .55), b, k=.12)
        pelo(S, tuple(c), (1.45, 1.12, 1.05), 44, .62, f, seed=9, filtro=lambda d: d[2] > -.35 and d[1] > -.55, cai=-.3, base=.27, ponta=am)
        for sx in (1, -1): S.add(lambda P, sx=sx: d_cone(P, V(sx * .85, 3.9, -.2), V(sx * 1.35, 5.15, -.15), .52, .08), f, .1); S.carve(lambda P, sx=sx: d_cone(P, V(sx * .92, 4.05, -.62), V(sx * 1.27, 4.85, -.45), .28, .05), 'ff9ab8', k=.05)
        for i in range(3): S.torus((1.03 + i * .09, 4.4 + i * .2, -.18), .33 - i * .08, .1, ('ffd23a', '201826')[i % 2], k=.01, R=rotm(rz=-.38))  # fita isolante
        for sx in (1, -1): p = pele(S, (sx * .75, 3.95, -.95)); seg(S, [tuple(p + V(-.12, .22, .1)), tuple(p + V(.05, .02, 0)), tuple(p + V(-.06, -.02, 0)), tuple(p + V(.1, -.2, -.03))], .06, .04, am, k=.01)
        rosto(S, 3.32, .7, 1.05, '3ac0f0', brow=.35, browUp=.04); bochecha(S, 2.78, 1.12, .42, 'ff8ab0'); p, n_ = Fz(S, 0, 2.98); S.ell(tuple(p), (.15, .1, .1), 'ff8ab0', k=.02); labio(S, 2.55, 1.35)
        # a lâmpada
        S.cyl((0, 4.5, -.1), .3, .34, 'c8ccd8', rad=.05, k=.02); [S.torus((0, 4.4 + i * .13, -.1), .3, .05, 'c8ccd8', k=.02) for i in range(3)]; S.ell((0, 5.2, -.1), (.55, .56, .55), 'fff6b0', k=0); S.cap((0, 4.68, -.1), (0, 4.95, -.1), .3, 'fff6b0', rb=.42, k=.08); S.paint(lambda P: np.maximum(np.minimum(np.abs(P[:, 0] - .16 * np.sin(P[:, 1] * 16)) - .045, 9), np.maximum(np.maximum(P[:, 2] + .25, 4.8 - P[:, 1]), P[:, 1] - 5.42)), 'ff8a1e')
    for l, sx in LR():
        with em(S, 'Bigode' + l): [seg(S, [(sx * 1.0, 2.72 + .13 * q, -1.0), (sx * 1.5, 2.72 + .28 * q, -1.2), (sx * 1.62, 2.86 + .28 * q, -1.2), (sx * 2.05, 2.7 + .42 * q, -1.15)], .045, .025, am, k=.01) for q in (-1, 0, 1)]
    q = curva([(-.85, 2.1, -.1), (-.45, 2.05, -.8), (0, 1.98, -.98), (.45, 2.05, -.8), (.85, 2.1, -.1), (.5, 2.15, .75), (-.5, 2.15, .75), (-.85, 2.1, -.1)], 4); seg(S, q, .14, .14, lj, k=.02)
    with em(S, 'Guizo'): S.rbox((0, 1.62, -1.05), (.4, .3, .13), .1, 'f4f0e4', k=.02); S.rbox((0, 1.62, -1.17), (.3, .2, .04), .05, 'dce0ea', k=.01); [S.cyl((x, 1.62 - .05 * (x == 0), -1.2), .055, .05, '201826', rad=.01, k=0, R=rotm(rx=np.pi / 2)) for x in (-.15, 0, .15)]
    with em(S, 'Tail'):  # fio em mola
        q = [V(0, 1.1, 1.05)] + [V(np.cos(a) * .42, 1.2 + a * .115, 1.95 + np.sin(a) * .42) for a in np.arange(0, 22, .55)]; seg(S, q, .15, .12, lj, k=.0); e = q[-1]; S.rbox(tuple(e + V(0, .35, 0)), (.34, .36, .24), .13, 'f4f0e4', k=.03); S.rbox(tuple(e + V(0, .3, -.24)), (.2, .16, .03), .04, 'dce0ea', k=0); [S.cap(tuple(e + V(x, .65, 0)), tuple(e + V(x, 1.12, 0)), .07, 'e0b84a', k=.0) for x in (-.18, 0, .18)]
    return S

@reg
def galocha():  # Galocha de Enxurrada: a bota pula na poça e o sapinho comanda lá de cima com folha de taioba
    S = novo('galocha'); y = 'ffc628'; v = 'e8482e'; g = '6acb4a'; ag = '6ac8f8'; S.mat = 'liso'; S.mats = [('fffdf4', 'pano'), ('3a9a3e', 'fruta'), ('c8ccd8', 'metal')]
    S.cyl((0, 2.35, .45), 1.2, 2.6, y, rad=.3, k=0); S.ell((0, 1.12, -.6), (1.28, 1.0, 1.55), y, k=.4)
    S.add(lambda P: smax(np.maximum(d_ell(P, V(0, .5, -.45), V(1.42, 1.5, 1.95)), P[:, 1] - .62), .16 - P[:, 1], .05), v, .03); S.paint(lambda P: np.maximum(np.maximum(np.abs(((np.arctan2(P[:, 0], -P[:, 2] - .45) * 4) % 1) - .5) - .22, P[:, 1] - .42), .2 - P[:, 1]), 'a82c1c')
    S.torus((0, 3.66, .45), 1.18, .23, v, k=.05); S.carve(lambda P: d_cyl(P, V(0, 3.9, .45), .95, 1.2, .1), '8a5a10', k=.04)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 3.18) - .1, -9.), 'fff0b0'); S.paint(lambda P: np.abs(np.hypot(P[:, 0], (P[:, 1] - .8) * 1.15) - 1.05) - .05 + 9 * (P[:, 2] > -1.2), 'f0a01e')
    p, n_ = Fz(S, .78, 1.25); S.ell(tuple(p), (.3, .3, .1), 'fffdf4', k=.02, R=frame(n_)); [S.paint(lambda P, a=a: d_ell(P, p + frame(n_) @ V(np.cos(a) * .11, np.sin(a) * .11, 0), V(.12, .06, .3), frame(n_) @ rotm(rz=a)), 'ff6a8a') for a in np.arange(5) * TAU / 5 + .3]  # remendo de flor
    S.rbox((-1.22, 2.95, .1), (.1, .2, .3), .05, 'c8ccd8', k=.02); S.rbox((-1.28, 2.95, .1), (.08, .1, .18), .03, v, k=.0)
    rosto(S, 2.45, .62, 1.02, '4aa0e0', brow=-.1); bochecha(S, 1.92, 1.0, .42, 'ff8a5a'); labio(S, 1.72, 1.25)
    for l, sx in LR():
        with em(S, 'Braco' + l): q = curva([(sx * 1.15, 2.25, .3), (sx * 1.8, 2.05, -.1), (sx * 2.1, 2.75, -.45)], 5); seg(S, q, .23, .19, y, k=.08); S.torus(tuple(q[-2]), .2, .08, v, k=.02, R=rotm(rz=sx * .3)); mao(S, tuple(q[-1] + V(sx * .05, .22, -.05)), (sx * .35, 1, -.15), 'fffdf4', r=.28, pol=-sx, fecha=.05, abre=.62, up=V(0, 0, 1))
    with em(S, 'Sapo'):
        S.ell((0, 4.15, .35), (.86, .62, .74), g, k=.0); S.ell((0, 3.95, -.12), (.66, .36, .36), 'e8f8b0', k=.06); S.ell((0, 3.55, .45), (.7, .5, .6), g, k=.1)
        for sx in (1, -1): S.ell((sx * .44, 4.72, .15), (.33, .33, .3), g, k=.06); p, n_ = Fz(S, sx * .44, 4.74); eye(S, p, n_, .56, sx=-sx, iris='ffb52e')
        seg(S, [(.75, 3.9, .0), (.85, 3.75, -.55), (.62, 3.82, -.82)], .15, .12, g, k=.05); [S.ell((.6 + q, 3.76, -.95), (.085, .12, .08), 'a8f07a', k=.02) for q in (-.15, 0, .15)]
        p, n_ = Fz(S, 0, 4.12); smile(S, p, n_, .8, .16, .05); [S.paint(lambda P, c=Fz(S, x, 4.22)[0]: d_ell(P, c, V(.13, .08, .3)), 'ff9a8a', soft=.05) for x in (.55, -.55)]
        q = curva([(-.7, 3.95, .0), (-1.1, 4.1, -.45), (-1.02, 4.55, -.6)], 4); seg(S, q, .14, .12, g, k=.05); S.ell(tuple(q[-1]), (.18, .18, .18), 'a8f07a', k=.03)
    with em(S, 'Folha'):  # taioba de guarda-chuva
        h = curva([(-1.02, 4.2, -.62), (-1.0, 5.3, -.4), (-.6, 6.3, .15), (-.1, 6.5, .5)], 5); seg(S, h, .07, .06, '7ab83a', k=.02); c = V(.1, 6.42, .45); R = rotm(rx=-.2, rz=-.12)
        def fo(P): q = (P - c) @ R; a = np.arctan2(q[:, 0], -q[:, 2]); r = np.hypot(q[:, 0], q[:, 2]); L = 1.45 + .42 * np.cos(a) - .55 * np.exp(-((np.abs(a) - np.pi) / .32) ** 2); return smax(np.abs(q[:, 1] + .2 * r * r - .12 * np.cos(a * 7) * r * .4) - .07, r - L, .06) * .62
        S.add(fo, '3a9a3e', .03); S.paint(lambda P: (lambda q: np.minimum(np.abs(np.sin(np.arctan2(q[:, 0], -q[:, 2]) * 3.5)) * np.hypot(q[:, 0], q[:, 2]) - .05, 9))((P - c) @ R), 'b8f07a')
    with em(S, 'Poca'):
        S.ell((0, .06, -.3), (2.1, .13, 2.5), ag, k=0)
        for i in range(11): a = i / 11 * TAU + .2; o = V(np.cos(a) * 1.75, .1, -.3 + np.sin(a) * 2.1); d = V(np.cos(a), 0, np.sin(a)); h = .55 + .35 * (i % 3 == 0) + .15 * (i % 2); chama(S, [tuple(o), tuple(o + d * .25 + V(0, h * .6, 0)), tuple(o + d * .55 + V(0, h, 0))], .24, ('6ac8f8', 'a8e8ff')[i % 2], k=.1, m=4); S.ell(tuple(o + d * .75 + V(0, h + .22, 0)), (.1, .13, .1), 'd8f8ff', k=0)
    return S

@reg
def queroquero():  # Quero-quero Juiz: camisa de árbitro, apito no bico, cartão vermelho lá em cima
    S = novo('queroquero'); f = 'b0a090'; p0 = '282430'; v = 'e8262e'; am = 'ffe03a'; S.mat = 'pena'; S.mats = [(p0, 'pano'), (am, 'pano'), ('ffffff', 'pano'), (v, 'liso'), ('ffd23a', 'metal'), ('d84a5a', 'liso')]
    S.ell((0, 2.2, .2), (1.2, 1.2, 1.15), f, k=0); n0 = len(S.shapes); S.ell((0, 1.55, -.1), (1.0, .65, .95), 'ffffff', k=.15)
    casca(S, lambda P: np.maximum(1.62 - P[:, 1], P[:, 1] - 3.2), .1, am, n=n0); S.paint(lambda P: np.maximum(np.maximum(1.55 - P[:, 1], P[:, 1] - 1.98), np.hypot(P[:, 0], P[:, 2] - .2) - 1.6), p0); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 2.02) - .045, np.hypot(P[:, 0], P[:, 2] - .2) - 1.6), 'ffffff')
    S.rbox((.38, 2.45, -1.02), (.24, .26, .06), .04, p0, k=.02, R=rotm(rx=.12, ry=.3)); S.rbox((.4, 2.72, -1.0), (.1, .16, .03), .02, am, k=.0, R=rotm(rx=.12, ry=.3)); [S.ell((-.0, y, z), (.06, .06, .05), 'ffffff', k=.0) for y, z in ((2.75, -.98), (2.4, -1.08), (2.05, -1.05))]
    for sx in (1, -1): S.add(lambda P, sx=sx: d_ell(P, V(sx * .36, 3.08, -.78), V(.4, .16, .12), rotm(rz=sx * .5, ry=sx * .35)), p0, .03)
    with em(S, 'Head'):
        S.ell((0, 4.15, -.15), (1.2, 1.08, 1.06), f, k=0); S.ell((0, 3.62, -.4), (.85, .5, .72), 'ffffff', k=.12); S.paint(lambda P: np.maximum(np.hypot(P[:, 0], (P[:, 1] - 3.85) * 1.25) - .5, np.maximum(P[:, 2] + .4, -1.12 - P[:, 2])), p0); S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .2 - .1 * (P[:, 1] - 4.4), np.maximum(P[:, 2] - .3, 4.0 - P[:, 1])), p0)
        rosto(S, 4.3, .64, .98, 'ff3a3a', brow=.55, browUp=-.04); bochecha(S, 3.7, .92, .36, 'ff7a7a')
        cone(S, (0, 3.98, -1.05), (0, 3.86, -1.9), .3, 'e8586a', rb=.08, k=.05); S.ell((0, 3.68, -1.3), (.2, .13, .36), 'c83a50', k=.04); S.paint(lambda P: np.maximum(np.maximum(P[:, 2] + 1.68, np.abs(P[:, 0]) - .4), 3.8 - P[:, 1]), p0, soft=.05)
        S.cyl((0, 3.62, -1.98), .26, .26, 'ffd23a', rad=.06, k=.0, R=rotm(rz=np.pi / 2)); S.rbox((0, 3.8, -1.72), (.1, .08, .26), .03, 'ffd23a', k=.03); S.carve(lambda P: d_rbox(P, V(0, 3.92, -1.98), V(.07, .1, .07), .01), '7a5a10', k=.01)
    with em(S, 'Topete'):
        for r0, q in ((.17, [(0, 5.05, .05), (0, 5.5, .6), (0, 5.95, .95), (0, 6.5, .85)]), (.14, [(.08, 5.0, .2), (.12, 5.25, .85), (.14, 5.55, 1.3), (.12, 5.95, 1.45)]), (.12, [(-.08, 4.9, .3), (-.12, 5.0, .95), (-.14, 5.2, 1.45), (-.12, 5.5, 1.7)])): seg(S, curva(q, 5), r0, .04, p0, k=.05)
    for l, sx in LR():
        with em(S, 'Pe' + l):
            seg(S, [(sx * .48, 1.15, .1), (sx * .5, .4, .0)], .15, .14, 'd84a5a', k=.05); S.cyl((sx * .5, .62, .03), .21, .5, p0, rad=.05, k=.02); [S.torus((sx * .5, y, .03), .2, .045, 'ffffff', k=.01) for y in (.72, .84)]; S.ell((sx * .5, .26, -.2), (.33, .26, .5), p0, k=.05); S.paint(lambda P: np.maximum(np.abs(((P[:, 2] + .3) / .22) % 1 - .5) * .22 - .035, np.maximum(np.abs(P[:, 2] + .15) - .3, .22 - P[:, 1])) + 9 * (P[:, 1] > .5), 'ffffff'); [S.cap((sx * .5 + x, .1, z), (sx * .5 + x, .0, z), .07, 'ffffff', k=.01) for x in (-.15, .15) for z in (-.5, .05)]
        with em(S, 'Asa' + l):
            q = curva([(1.0, 2.85, .1), (1.75, 2.35, -.05), (1.35, 1.85, -.75)], 5) if sx > 0 else curva([(-1.0, 2.85, .1), (-1.75, 3.0, -.2), (-1.95, 3.95, -.45)], 5); seg(S, q[:6], .36, .32, am, k=.06); S.torus(tuple(q[5]), .3, .07, p0, k=.02, R=rotm(rz=sx * 1.1)); seg(S, q[5:], .3, .24, '7a6a78', k=.05); e = q[-1]
            for i in range(4): t = (i - 1.5) * .42; d = V(np.sin(t), np.cos(t) * .2, -1) if sx > 0 else V(np.sin(t), np.cos(t), -.1); d = d / np.linalg.norm(d); S.cap(tuple(e + d * .1), tuple(e + d * .52), .16, ('7a6a78', p0)[i % 2], rb=.11, k=.04)
            if sx < 0: S.rbox(tuple(e + V(.05, .95, -.2)), (.36, .52, .045), .06, v, k=.0, R=rotm(rz=-.12)); S.cap(tuple(e + V(.3, .2, -.2)), tuple(e + V(.15, .55, -.32)), .12, '7a6a78', rb=.1, k=.03)
            else: S.torus(tuple(q[7]), .29, .06, v, k=.01, R=rotm(rx=1.0)); S.cyl(tuple(q[7] + V(.2, .22, -.12)), .19, .1, 'ffffff', rad=.03, k=.01, R=rotm(rz=-.8))
    with em(S, 'Cauda'): [S.cap((x * .25, 1.9, 1.1), (x * .42, 1.75, 2.0), .2, (p0, 'ffffff', p0)[x + 1], rb=.14, k=.05) for x in (-1, 0, 1)]
    return S

@reg
def calango():  # Calango de Varal: tomava sol no varal, prenderam o rabo; bermuda florida, óculos na testa e uma meia de carona
    S = novo('calango'); f = '5ec23a'; b = 'f8efa0'; e = '1e9a8a'; S.mat = 'couro'; S.mats = [('ff7a3a', 'pano'), ('fff4e0', 'pano'), ('ffffff', 'pano'), ('2b2230', 'liso'), ('e8b26a', 'madeira'), ('e83a5a', 'pano')]
    S.ell((0, 2.0, .1), (.92, 1.15, .85), f, k=0); S.ell((0, 1.35, .15), (1.02, .72, .92), f, k=.2); n0 = len(S.shapes); S.ell((0, 2.05, -.3), (.66, .95, .62), b, k=.1); [S.paint(lambda P, y=y: np.maximum(np.abs(P[:, 1] - y - .05 * np.cos(P[:, 0] * 4)) - .025, np.maximum(np.abs(P[:, 0]) - .5, P[:, 2] + .4)), 'd8c860') for y in (1.95, 2.25, 2.55)]
    casca(S, lambda P: np.maximum(P[:, 1] - 1.62, .6 - P[:, 1]), .1, 'ff7a3a', n=n0 + 1); g = np.random.default_rng(5)
    for i in range(12): t = i * 2.4; p = pele(S, (np.sin(t) * 1.2, g.uniform(.9, 1.45), .15 - np.cos(t) * 1.1)); [S.paint(lambda P, c_=p + V(np.cos(t) * np.cos(u), np.sin(u), np.sin(t) * np.cos(u)) * .11: np.linalg.norm(P - c_, axis=1) - .075, 'fff4e0') for u in np.arange(5) * TAU / 5]; S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .05, 'ffd23a')
    S.torus((0, 1.62, .1), .93, .07, 'fff4e0', k=.02); [S.cap((0, 1.6, -.95), (sx * .16, 1.28, -1.05), .045, 'fff4e0', k=.01) for sx in (1, -1)]
    with em(S, 'Head'):
        S.ell((0, 3.75, -.15), (1.3, 1.0, 1.1), f, k=0); S.ell((0, 3.42, -.85), (1.12, .6, .85), f, k=.22); S.ell((0, 3.16, -.7), (1.0, .36, .82), b, k=.1)
        for sx in (1, -1): S.ell((sx * .74, 4.2, -.42), (.55, .55, .5), f, k=.1); S.ell((sx * .2, 3.72, -1.62), (.06, .05, .06), '2a6a1e', k=.01)
        for x, y, z, q in ((.95, 3.75, .45, .2), (-.95, 3.8, .4, .22), (.55, 4.35, .55, .18), (-.5, 4.4, .55, .16), (1.15, 3.4, .1, .13), (-1.18, 3.45, .05, .14), (0, 4.0, .95, .2)): c = pele(S, (x, y, z)); S.paint(lambda P: np.linalg.norm(P - c, axis=1) - q, e); S.paint(lambda P: np.linalg.norm(P - c, axis=1) - q * .5, 'a8f0c0')
        rosto(S, 4.18, .74, 1.0, 'ff9a1e'); bochecha(S, 3.42, 1.0, .38, 'ff9a5a'); labio(S, 3.2, 1.5)
    with em(S, 'Oculos'):  # óculos de sol na testa
        for sx in (1, -1): S.rbox((sx * .42, 4.88, -.36), (.36, .24, .07), .12, 'e83a5a', k=.02, R=rotm(rx=-.55, rz=-sx * .1)); S.rbox((sx * .42, 4.91, -.43), (.27, .16, .03), .09, '2b2230', k=.0, R=rotm(rx=-.55, rz=-sx * .1)); S.cap((sx * .76, 4.86, -.29), (sx * 1.15, 4.35, .35), .06, 'e83a5a', k=.02); S.paint(lambda P, sx=sx: np.maximum(np.abs(P[:, 0] - sx * .42 + (P[:, 1] - 4.91) * .8 + .08) - .04, P[:, 2] + .4), 'ffffff')
        S.cap((-.1, 4.9, -.39), (.1, 4.9, -.39), .06, 'e83a5a', k=.02)
    with em(S, 'Crista'):
        for i in range(8): t = i / 7; o = V(0, 4.55 - t * 2.9 + .25 * np.sin(t * 3), .55 + .5 * np.sin(t * 2.2)); cone(S, tuple(o), tuple(o + V(0, .22, .5 - .1 * t)), .2 - .05 * t, ('ffb52e', 'ff7a3a')[i % 2], k=.05)
    for l, sx in LR():
        with em(S, 'Braco' + l): q = curva([(sx * .75, 2.65, 0), (sx * 1.5, 2.2, -.3), (sx * 1.65, 2.95, -.75)], 5) if sx < 0 else curva([(.75, 2.65, 0), (1.5, 2.2, -.1), (1.05, 1.75, -.65)], 5); seg(S, q, .25, .19, f, k=.08); [S.paint(lambda P, o=o: np.linalg.norm(P - o, axis=1) - .13, e) for o in (q[4] + V(sx * .2, .05, 0), q[6] + V(sx * .18, 0, 0))]; mao(S, tuple(q[-1] + (V(0, .15, -.1) if sx < 0 else V(-.05, 0, -.1))), (sx * .3, 1, -.1) if sx < 0 else (-1, .1, -.35), b, r=.24, pol=-sx if sx < 0 else sx, fecha=.05 if sx < 0 else .6, abre=.6, up=V(0, 0, 1) if sx < 0 else V(0, 1, 0))
        with em(S, 'Pe' + l): S.cyl((sx * .56, .78, .1), .46, .5, 'ff7a3a', rad=.08, k=.06); S.torus((sx * .56, .56, .1), .42, .06, 'fff4e0', k=.02); seg(S, [(sx * .56, .55, .1), (sx * .6, .2, .0)], .26, .23, f, k=.05); [S.cap((sx * .6, .17, -.05), (sx * .6 + q * .3, .13, -.72 + abs(q) * .12), .16, b, rb=.13, k=.05) for q in (-1, 0, 1)]
    with em(S, 'Tail'):
        pts = curva([(0, 1.05, .85), (.1, .55, 1.7), (.35, .75, 2.6), (.5, 1.9, 2.95), (.42, 3.0, 2.6), (.4, 3.75, 2.35)], 6); seg(S, pts, .48, .1, f, k=.03); [S.paint(lambda P, q=pts[i], d=pts[i + 1] - pts[i]: np.maximum(np.linalg.norm(P - q, axis=1) - .55, np.abs((P - q) @ (d / np.linalg.norm(d))) - .1), e) for i in range(5, len(pts) - 5, 4)]
        o = pts[-4]; [S.rbox(tuple(o + V(0, .28, s * .16)), (.15, .58, .09), .05, 'e8b26a', k=.0, R=rotm(rx=s * .12)) for s in (1, -1)]; S.torus(tuple(o + V(0, .3, 0)), .17, .05, 'b8bcc6', k=.0, R=rotm(rz=np.pi / 2))
        q = curva([o + V(0, .05, -.3), o + V(.05, -.55, -.42), o + V(.05, -1.0, -.45), o + V(.05, -1.12, -.85)], 5); seg(S, q, .2, .23, 'ffffff', k=.02); [S.paint(lambda P, y=y: np.maximum(np.abs(P[:, 1] - o[1] + y) - .06, np.maximum(P[:, 2] - o[2] + .2, np.linalg.norm(P - o - V(.05, -.5, -.42), axis=1) - .7)), 'e83a5a') for y in (.12, .34, .56)]
    return S

@reg
def sapo():  # Sapo Seresteiro: cururu de papo cheio cantando embaixo da janela, viola de cocho na mão
    S = novo('sapo'); f = '9a8a3a'; b = 'f4e8a8'; e = '5e7a2a'; S.mat = 'couro'; S.mats = [('e8c878', 'pano'), ('d88a3a', 'madeira'), ('6a3c1e', 'madeira'), ('c8283a', 'pano'), (b, 'liso')]
    S.ell((0, 1.5, .35), (1.65, 1.3, 1.35), f, k=0); S.ell((0, 1.35, -.6), (1.25, 1.0, .85), b, k=.15); g = np.random.default_rng(4)
    for l, sx in LR(): S.ell((sx * 1.35, .85, .7), (.72, .82, .95), f, k=.15); [S.cap((sx * 1.35, .22, .0), (sx * 1.35 + q * .42, .12, -.85 + abs(q) * .15), .18, e, rb=.15, k=.05) for q in (-1, 0, 1)]
    with em(S, 'Head'):
        S.ell((0, 3.05, -.2), (1.85, 1.08, 1.2), f, k=0); S.ell((0, 2.62, -.45), (1.65, .55, 1.0), b, k=.12)
        for sx in (1, -1): S.ell((sx * .95, 3.85, -.3), (.68, .64, .62), f, k=.1); S.ell((sx * .18, 3.32, -1.36), (.06, .05, .05), '4a4a1a', k=.01)
        for i in range(16): t = g.uniform(0, TAU); c = V(np.sin(t) * 1.7, g.uniform(3.0, 3.9), .1 + abs(np.cos(t)) * .9); c = c - S.normal(c[None])[0] * S.sdf(c[None])[0]; q = g.uniform(.1, .2); S.ell(tuple(c), (q, q * .8, q), e, k=.07)
        rosto(S, 3.85, .95, 1.08, 'f0b01e', brow=-.3); bochecha(S, 2.95, 1.4, .42, 'ff8a5a'); labio(S, 2.9, 2.0)
    with em(S, 'Papo'): S.ell((0, 2.0, -1.05), (1.12, .8, .78), b, k=0); S.paint(lambda P: np.linalg.norm((P - V(0, 2.1, -1.5)) / V(.8, .5, .8), axis=1) - .6, 'fffbe0', soft=.35); [S.paint(lambda P, x=x: np.maximum(np.abs(np.hypot(P[:, 0] - x, P[:, 1] - 2.0) - .9) - .02, P[:, 2] + 1.0), 'd8c870') for x in (.9, -.9)]
    for sx in (1, -1): S.add(lambda P, sx=sx: d_ell(P, V(sx * .3, 1.28, -1.42), V(.34, .2, .13), rotm(rz=sx * .3)), 'c8283a', .02)
    S.ell((0, 1.28, -1.5), (.13, .14, .12), 'c8283a', k=.02)
    for i in range(14): c = V(g.uniform(-1.5, 1.5), g.uniform(1.0, 2.4), g.uniform(.6, 1.6)); c = c - S.normal(c[None])[0] * S.sdf(c[None])[0]; q = g.uniform(.12, .24); S.ell(tuple(c), (q, q * .8, q), e, k=.08)
    with em(S, 'Chapeu'):  # chapéu de palha de lado, com raminho
        R = rotm(rz=.22, rx=-.1); c = V(-.12, 4.28, .15); S.add(lambda P: (lambda q: smax(np.abs(q[:, 1] - .1 * np.cos(np.arctan2(q[:, 0], q[:, 2]) * 2) * np.hypot(q[:, 0], q[:, 2]) * .5) - .06, np.hypot(q[:, 0], q[:, 2]) - .98, .05) * .85)((P - c) @ R), 'e8c878', 0); S.add(lambda P: smax(d_ell(P, c, V(.58, .72, .56), R), -((P - c) @ R)[:, 1], .05), 'e8c878', .05); S.torus(tuple(c + R @ V(0, .12, 0)), .57, .09, 'c8283a', k=.01, R=R)
        S.paint(lambda P: np.maximum(np.abs(np.sin(np.hypot(P[:, 0] - c[0], P[:, 2] - c[2]) * 22)) - .16, np.hypot(P[:, 0], P[:, 2]) - 3), 'c8a050', soft=.1); [cone(S, tuple(c + R @ V(.52, .3, -.2)), tuple(c + R @ V(.75 + i * .12, .95 - i * .2, -.25)), .12, '4aa83a', k=.02) for i in range(3)]
    with em(S, 'Viola'):  # viola de cocho atravessada no peito
        c = V(.55, 1.05, -1.75); R = rotm(rz=1.12); S.add(lambda P: smin(d_ell(P, c, V(.72, .66, .26), R), d_ell(P, c + R @ V(0, .72, 0), V(.5, .5, .24), R), .12), 'd88a3a', .0); S.carve(lambda P: d_ell(P, c + R @ V(0, .28, -.28), V(.2, .2, .1), R), '3a1a10', k=.02); S.rbox(tuple(c + R @ V(0, 1.8, -.05)), (.13, .8, .09), .04, '6a3c1e', k=.02, R=R); S.rbox(tuple(c + R @ V(0, 2.65, -.02)), (.21, .24, .08), .05, 'd88a3a', k=.02, R=R); S.rbox(tuple(c + R @ V(0, -.35, -.27)), (.28, .06, .05), .02, '6a3c1e', k=.0, R=R)
        [S.ell(tuple(c + R @ V(s * .27, 2.58 + j * .2, 0)), (.07, .06, .06), 'fff0d0', k=.0) for s in (1, -1) for j in (0, 1)]; S.paint(lambda P: (lambda q: np.maximum(np.abs(np.abs(q[:, 0]) % .1 - .05) - .012, np.maximum(np.abs(q[:, 0]) - .12, np.maximum(np.abs(q[:, 1] - 1.1) - 1.45, q[:, 2] + .08))))((P - c) @ R), 'fff6e0')
        S.paint(lambda P: (lambda q: np.maximum(np.abs(np.hypot(q[:, 0], q[:, 1] - .28) - .32) - .035, q[:, 2] + .1))((P - c) @ R), 'c8283a')
    for l, sx in LR():
        with em(S, 'Braco' + l):
            if sx > 0: q = curva([(1.35, 2.2, -.3), (1.95, 1.5, -.85), (1.05, 1.05, -2.05)], 5); seg(S, q, .32, .22, f, k=.08); mao(S, tuple(q[-1] + V(-.08, .02, -.05)), (-1, -.15, -.1), e, r=.25, pol=1, fecha=.7)
            else: q = curva([(-1.35, 2.2, -.3), (-2.0, 1.5, -.8), (-1.35, 1.75, -1.85)], 5); seg(S, q, .32, .22, f, k=.08); mao(S, tuple(q[-1] + V(.05, .08, -.08)), (.5, .85, -.1), e, r=.25, pol=-1, fecha=.75)
    return S

@reg
def loboguara():  # Lobo-Guará Pernalta: polaina de tricô, crina arrepiada, embornal cheio de lobeira e um uivo tímido
    S = novo('loboguara'); f = 'e8692a'; p0 = '2a2028'; b = 'fff2de'; lb = 'b8d84a'; S.mat = 'pelo'; S.mats = [('e8303e', 'pano'), ('fffdf4', 'pano'), ('d8a860', 'pano'), (lb, 'fruta'), ('ffd23a', 'liso')]
    S.ell((0, 3.2, .75), (.98, .92, 1.4), f, k=0); S.ell((0, 3.55, -.35), (.86, .95, .8), f, k=.3); pelo(S, (0, 3.45, -.6), (.62, .75, .55), 16, .5, b, 2, filtro=lambda d: d[2] < .1, cai=.7, base=.24, k=.1)
    for i in range(9):  # crina no lombo
        t = i / 8; q = V(0, 4.25 - .28 * np.sin(t * 2.6) - .1 * t, .05 + 1.5 * t); [cone(S, tuple(q), tuple(q + V(s * .2, .85 - .5 * t, .3)), .26 - .06 * t, p0, k=.05) for s in (1, -1)]
    # embornal a tiracolo
    q = curva([(-.75, 4.15, -.1), (0, 4.42, .3), (.82, 3.95, .55), (1.02, 3.3, .75)], 5); seg(S, q, .08, .08, 'd8a860', k=.02); q = curva([(-.75, 4.15, -.1), (-.8, 3.2, -.75), (.1, 2.55, -.55), (.95, 2.75, .4)], 5); seg(S, q, .08, .08, 'd8a860', k=.02)
    S.rbox((1.15, 2.85, .75), (.24, .46, .52), .16, 'd8a860', k=.03); S.rbox((1.33, 3.08, .75), (.09, .24, .5), .06, 'e8303e', k=.02); S.ell((1.44, 2.92, .75), (.06, .08, .08), 'ffd23a', k=0)
    for x, y, z, r in ((1.12, 3.42, .5, .25), (1.18, 3.45, .98, .24), (1.08, 3.62, .75, .22)): S.ell((x, y, z), (r, r, r), lb, k=.01); S.ell((x, y + r * .9, z), (.09, .05, .09), '5a7a2a', k=.01)
    with em(S, 'Head'):
        S.ell((0, 5.15, -.75), (1.42, 1.15, 1.08), f, k=0); S.ell((0, 4.72, -1.35), (.78, .56, .75), b, k=.14); S.ell((0, 4.85, -1.75), (.4, .33, .42), p0, k=.12); S.ell((0, 5.0, -2.12), (.24, .17, .15), '140c12', k=.03); S.ell((-.08, 5.07, -2.24), (.07, .04, .03), 'ffffff', k=0)
        for sx in (1, -1):  # bochecha peluda
            for i, (y, L) in enumerate(((5.1, .55), (4.75, .75), (4.42, .6))): S.cap((sx * 1.05, y, -.75), (sx * (1.25 + L), y - .3 - .1 * i, -.55), .36, (f, f, b)[i], rb=.04, k=.12)
        [cone(S, (x, 6.1 - abs(x) * .3, -.75), (x * 1.9 + .06, 6.85 - abs(x) * .6, -.45), .25, p0, k=.06) for x in (-.36, 0, .36)]
        rosto(S, 5.32, .66, 1.02, 'ffb01e', brow=-.2); bochecha(S, 4.78, 1.1, .42, 'ff8a7a'); labio(S, 4.42, .95)
        S.ell((.0, 4.0, -.6), (.8, .26, .62), 'e8303e', k=.05)  # lenço
    S.torus((0, 4.22, -.45), .72, .17, 'e8303e', k=.03, R=rotm(rx=.2)); S.paint(lambda P: np.maximum(np.maximum(np.abs(((np.arctan2(P[:, 0], P[:, 2] + .45) * 3.5) % 1) - .5) - .12, np.abs(P[:, 1] - 4.2) - .07), np.hypot(P[:, 0], P[:, 2] + .45) - 1.1), 'fffdf4')
    for l, sx in LR():
        with em(S, 'Orelha' + l): S.add(lambda P: d_ell(P, V(sx * .98, 6.45, -.55), V(.52, 1.05, .24), rotm(rz=-sx * .3)), f, .06); S.carve(lambda P: d_ell(P, V(sx * .98, 6.42, -.8), V(.34, .8, .17), rotm(rz=-sx * .3)), b, k=.05); S.paint(lambda P: np.linalg.norm(P - V(sx * 1.32, 7.35, -.5), axis=1) - .48, p0, soft=.12); [S.cap((sx * (.78 + i * .13), 5.85, -.72), (sx * (.8 + i * .16), 6.35 + .1 * i, -.85), .09, b, rb=.02, k=.03) for i in range(3)]
        for q_, z, x in (('F', -.35, .52), ('T', 1.7, .58)):
            with em(S, 'Perna' + q_ + l): seg(S, [(sx * x, 3.0, z), (sx * (x + .06), 2.1, z + .1), (sx * (x + .06), 1.55, z + .12)], .42, .23, f, k=.12)
            with em(S, 'Canela' + q_ + l):
                seg(S, [(sx * (x + .06), 1.6, z + .12), (sx * (x + .06), .4, z)], .21, .18, p0, k=.05); S.ell((sx * (x + .06), .2, z - .18), (.3, .2, .44), p0, k=.07); [S.ell((sx * (x + .06) + t * .16, .16, z - .55), (.11, .12, .12), p0, k=.03) for t in (-1, 0, 1)]
                S.cap((sx * (x + .06), 1.22, z + .09), (sx * (x + .06), .62, z + .03), .29, 'e8303e', rb=.31, k=.02); [S.torus((sx * (x + .06), y, z + .06), .28, .08, 'fffdf4', k=.02) for y in (1.24, .6)]; S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .92 - .06 * np.sin(np.arctan2(P[:, 0] - sx * (x + .06), P[:, 2] - z) * 6)) - .06, np.hypot(P[:, 0] - sx * (x + .06), P[:, 2] - z - .06) - .5), 'fffdf4')
    with em(S, 'Tail'): seg(S, curva([(0, 3.4, 1.95), (.1, 3.35, 2.7), (.15, 3.9, 3.35)], 5), .28, .42, f, k=.08); S.ell((.15, 4.25, 3.5), (.45, .6, .42), b, k=.12); pelo(S, (.15, 4.0, 3.4), (.42, .65, .42), 22, .42, b, 2, cai=-.5, base=.2)
    return S

@reg
def boiuna():  # Boiuna: a mesma cobra-canoa, com o olho por cima das escamas (antes o desenho da escama riscava o olho)
    from sculpt_big import adesivo
    S = importlib.import_module('chars4').boiuna()
    for sx in (1, -1): p, n = Fz(S, -sx * .72, 6.12); S.ell(tuple(p + V(0, 0, .1)), (.5, .5, .32), '123238', k=.06); p, n = Fz(S, -sx * .72, 6.12); adesivo(S, p, n, .92, sx, 'boiuna')
    S.olhos = []; return S

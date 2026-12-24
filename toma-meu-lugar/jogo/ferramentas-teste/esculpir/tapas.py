# Tapa-vistas: peças altas e largas (uns 9 x 9) que fecham o horizonte, duas por reino, cada uma com a cara do lugar.
# Uso: python3 tapas.py nome...
from arvore import *
T = {}
def repinta(S, i0, folga=.02):  # peças a partir de i0 recuperam a cor delas depois das tintas gerais
    for fn, c, k, sub in S.shapes[i0:]:
        if not sub: S.paint(lambda P, fn=fn: fn(P) - folga, c)
def so(S, a, b=None, n=1, folga=.02):  # a(s) última(s) tinta(s) só valem em cima das peças a..b
    L = [q[0] for q in S.shapes[a:b] if not q[3]]
    for j in range(-n, 0):
        fn, c, m = S.paints[j]; S.paints[j] = (lambda P, fn=fn: np.maximum(fn(P), np.min([q(P) for q in L], 0) - folga), c, m)
def tp(f): T[f.__name__] = f; return f
def rg(s): return np.random.default_rng(s)
def pontos(S, cx, cy, cz, r, n, cor, m=.03, s=1):  # pintinhas
    g = rg(s); q = g.normal(size=(n, 3)); q /= np.linalg.norm(q, axis=1)[:, None]; q = q * r + V(cx, cy, cz); S.paint(lambda P: np.min([np.linalg.norm(P - k, axis=1) for k in q], 0) - m, cor)

# ---------------------------------------------------------------- FEIRA
@tp
def tapacaixote():  # muralha de caixote de fruta, com lona amarrada e gato dormindo em cima
    S = Sculpt('tapacaixote'); g = rg(4); FR = ['ff9d2e', 'e23b3b', '7cc242', 'f2d13a', '8a4aa8', 'ff7a50']; W = ['c08a4c', 'b27a40', 'cf9a5a', 'a86f38']
    pilha = [(-3.3, 0, 1.25), (-.75, 0, 1.3), (1.9, 0, 1.2), (3.9, 0, .95), (-2.2, 2.05, 1.25), (.45, 2.1, 1.25), (2.9, 1.95, 1.1), (-1.0, 4.1, 1.2), (1.7, 4.1, 1.1), (-2.9, 4.1, .8), (.3, 6.1, 1.1)]
    for i, (x, y, h) in enumerate(pilha):
        a = g.uniform(-.13, .13); R = rotm(ry=a); c = V(x, y + .92, 0); w = W[i % 4]; hh = .88
        for k in range(3):
            yy = -hh + .28 + k * .6
            for z in (-1.15, 1.15): S.rbox(tuple(c + R @ V(0, yy, z)), (h, .235, .09), .05, W[(i + k) % 4], k=0, R=R)
            for sx in (-1, 1): S.rbox(tuple(c + R @ V(sx * h, yy, 0)), (.09, .235, 1.12), .05, W[(i + k + 1) % 4], k=0, R=R)
        for sx in (-1, 1): S.rbox(tuple(c + R @ V(sx * (h - .1), 0, -1.26)), (.14, hh + .05, .06), .03, '8a5a2c', k=0, R=R)
        S.rbox(tuple(c), (h - .06, hh - .12, 1.05), .1, '5a3a1e', k=0, R=R); f = FR[i % 6]
        for a_ in range(int(h * 2.6)):
            for z in (-.75, 0, .7): S.ell(tuple(c + R @ V(-h + .3 + a_ * .4, hh + .02 + g.uniform(-.05, .12), z + g.uniform(-.1, .1))), (.27, .26, .27), f, k=.02)
    S.ell((-2.9, 6.25, -.1), (.8, .42, .5), 'e89a4a', k=.1); S.ell((-3.6, 6.3, -.45), (.38, .34, .34), 'e89a4a', k=.1); [S.cap((-3.6 + s * .2, 6.5, -.45), (-3.6 + s * .28, 6.78, -.45), .1, 'c8702c', rb=.03, k=.04) for s in (-1, 1)]; rope(S, bend([(-2.2, 6.1, 0), (-1.9, 5.7, -1.2), (-2.05, 5.1, -1.42), (-2.3, 4.8, -1.45)]), .11, .08, 'c8702c'); S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 9) % .32) - .16) - .055, np.maximum(6.35 - P[:, 1], np.abs(P[:, 0] + 2.7) - .6)), 'b8602a')
    S.rbox((.45, 3.05, -1.36), (.62, .26, .04), .03, 'fbf3df', k=0, R=rotm(rz=.07)); escreve(S, 'XEPA', (.45, 3.05, -1.4), .28, 'c8362a'); return S
@tp
def tapabalaio():  # torres de balaio trançado, chapéu de palha e rolo de chita
    S = Sculpt('tapabalaio'); g = rg(9); C_ = ['d9a85a', 'c48a3e', 'e6c07a', 'b87a38']
    def balaio(x, y, r, h, cor, faixa):
        S.add(lambda P: smax(d_cap(P, V(x, y + h * .5, 0), V(x, y + h * .52, 0), r) * 1., np.abs(P[:, 1] - y - h / 2) - h / 2, .12) + .025 * np.sin(np.arctan2(P[:, 2], P[:, 0] - x) * 22) * np.sin(P[:, 1] * 15), cor, 0); S.torus((x, y + h, 0), r * .93, .13, 'a86c30', k=.02)
        S.paint(lambda P: np.maximum(np.hypot(P[:, 0] - x, P[:, 2]) - r - .3, np.maximum(np.abs(P[:, 1] - y - h * .5) - h * .5, -np.sin(np.arctan2(P[:, 2], P[:, 0] - x) * 11) * np.sin((P[:, 1] - y) * 9) + .35)), 'a87034', soft=.05)
        S.paint(lambda P: np.maximum(np.hypot(P[:, 0] - x, P[:, 2]) - r - .2, np.abs(P[:, 1] - y - h * .55 - .1 * (np.abs(((np.arctan2(P[:, 2], P[:, 0] - x) * 2.55) % 1) - .5) * 4 - 1)) - .1), faixa)
    for (x, col) in ((-3.1, [(1.75, 1.7), (1.55, 1.5), (1.35, 1.4), (1.05, 1.2)]), (.2, [(1.7, 1.9), (1.6, 1.8), (1.4, 1.6), (1.2, 1.4), (.9, 1.1)]), (3.3, [(1.6, 1.6), (1.35, 1.5), (1.1, 1.3)])):
        y = 0
        for i, (r, h) in enumerate(col): balaio(x + g.uniform(-.13, .13), y, r, h, C_[(i + int(x + 4)) % 4], ['c8362a', '2f7f6a', '8a3a78', 'e8a020'][i % 4]); y += h * .93
        S.ell((x, y + .12, 0), (1.45 if x < 1 else 1.25, .13, 1.4), 'ecd08a', k=.03); S.ell((x, y + .42, 0), (.68, .5, .68), 'e6c678', k=.05); S.torus((x, y + .3, 0), .68, .09, ['c8362a', '2a8a9a', 'e84a78'][int((x + 4) // 3) % 3], k=0)
    for i, (x, c, d) in enumerate(((-1.5, 'e2425a', 'ffe08a'), (1.75, '2a9aa0', 'ffffff'), (4.7, 'f0a020', 'c8362a'))):
        S.cap((x, 0, -1.4), (x + .2, 4.1 - i * .5, -.9), .42, c, k=0); pontos(S, x + .1, 2, -1.2, 0, 1, d); q = [(x + .2 * t / 4 + .42 * np.sin(a), t, -1.4 + .5 * t / 4.1 - .42 * np.cos(a)) for t in np.arange(.3, 3.6, .55) for a in (-1.1, 0, 1.1)]; q = np.array(q); S.paint(lambda P, q=q: np.min([np.abs(np.linalg.norm(P - k, axis=1) - .11) - .05 for k in q], 0), d); S.paint(lambda P, q=q: np.min([np.linalg.norm(P - k, axis=1) for k in q], 0) - .06, 'fff6da')
    return S
# ---------------------------------------------------------------- MATA
@tp
def bambuzal():  # touceira de bambu gigante, curvando no alto
    A = Arvore('bambuzal'); g = A.g; A.t[0] = pfolha('2f6a2c', '4a8a38', '86b85a', 14, seed=1, largura=.07); A.t[1] = pfolha('4a9038', '7ab848', 'c0dc7a', 14, seed=2, largura=.07); A.t[2] = pfolha('86bc48', 'c8dc62', 'f0f4a8', 14, seed=3, largura=.07); A.t[3] = pfolha('c8a850', 'e0c878', 'f4e8b0', 14, seed=4, largura=.07); V_ = ['7aa83c', '94b848', '5f9438', 'a8b850']
    for i in range(17):
        x = -4 + 8 * (i + .5) / 17 + g.uniform(-.25, .25); z = g.uniform(-1.1, 1.1); h = g.uniform(7, 10) - abs(x) * .35; dx = x * .16 + g.uniform(-.5, .5); dz = g.uniform(-.6, .6); c = V_[i % 4]; pt = lambda t: V(x + dx * t * t, h * t - .2, z + dz * t * t); r = g.uniform(.17, .27)
        n = 6
        for j in range(n): S0, S1 = pt(j / n), pt((j + 1) / n); A.S.cap(tuple(S0), tuple(S1), r * (1 - .6 * j / n), c, rb=r * (1 - .6 * (j + 1) / n), k=0); A.S.ell(tuple(S0 + V(0, .02, 0)), (r * (1.35 - .6 * j / n), .075, r * (1.35 - .6 * j / n)), 'd8d49a', k=.02)
        for j in range(15):
            t = g.uniform(.28 if abs(x) > 2.4 else .42, 1.02); p = pt(min(t, 1)); a = g.uniform(0, TAU); N = U3((np.cos(a), .15, np.sin(a) * .9)); q = p + N * g.uniform(.25, .95) + V(0, .15, 0); A.ramo(q, N, 5, 1.15, .13, [0, 1] if t < .6 else [1, 1, 2] if j % 9 else [3], solta=.35, cai=.45, peso=.9, fina=True)
    for i in range(6): x = g.uniform(-4, 4); A.S.cap((x, -.2, -1.5), (x + g.uniform(-.2, .2), g.uniform(.6, 1.3), -1.5), .2, 'a8784a', rb=.03, k=.05)
    A.S.ell((0, -.15, 0), (4.7, .5, 1.9), '6a4a2c', k=.2); return A
@tp
def raizama():  # muralha de raiz de sumaúma, com cipó, orelha-de-pau e vaga-lume escondido
    A = Arvore('raizama'); g = A.g; S = A.S; A.t[0] = pfolha('24602c', '3f8a38', '8ac060', 8, seed=1); A.t[1] = pfolha('3f8a38', '6cb448', 'c0e08a', 8, seed=2); A.t[2] = pfolha('6cb448', 'a8d45a', 'e8f4a8', 8, seed=3); A.t[3] = pfolha('d83a5a', 'ff7a8a', 'ffd0c8', 6, seed=4)
    for i, (x, h, w, lean) in enumerate(((-3.6, 5.2, .5, -.5), (-2.0, 7.6, .62, .3), (-.2, 8.8, .8, -.1), (1.7, 7.2, .62, .4), (3.4, 5.6, .5, .5))):
        c = ['7a5a40', '8a684a', '73543c'][i % 3]; galho(S, [(x + lean * 1.4, -.3, -1.2 + .3 * i % 1), (x + lean * .4, h * .35, -.3), (x * .8, h * .7, .1), (x * .62, h, 0)], w * 1.25, w * .55, c, k=.35)
        galho(S, [(x + lean * 2.6, -.3, .8), (x, h * .3, .3), (x * .7, h * .8, .1)], w * .9, w * .4, c, k=.35)
    galho(S, [(-4.4, 2.6, 0), (-1.5, 4.4, -.4), (1.6, 3.6, -.3), (4.4, 4.2, .2)], .4, .34, '7a5a40', k=.3); galho(S, [(-3, 6, 0), (0, 5.6, -.5), (2.8, 6.4, 0)], .34, .26, '8a684a', k=.3); S.ell((0, 8.6, 0), (2.9, .75, 1.3), '7a5a40', k=.5)
    S.paint(lambda P: np.sin(P[:, 1] * 1.6 + 4 * P[:, 0]) * .5 + np.sin(P[:, 0] * 13 + np.sin(P[:, 1] * 1.3) * 2) - 1.02, '5a4030', soft=.3); S.paint(lambda P: 1.15 - A_n(P) - P[:, 1] * .0, '6f9a3c', soft=.2)
    for i in range(11): t = g.uniform(-1, 1); x = t * 3.4; y = g.uniform(1.2, 6.4); z = -1.0 + .1 * abs(x); S.ell((x, y, z), (g.uniform(.4, .7), .12, .5), ['e88a4a', 'f4c878', 'd86a4a'][i % 3], k=.03); S.ell((x, y - .08, z), (.35, .08, .42), 'fff0d0', k=.02)
    for i in range(46):
        x = g.uniform(-3.4, 3.4); y = 8.9 - abs(x) * .5 + g.uniform(-.2, .7); N = U3((x * .25, .7, g.uniform(-1, 1))); A.ramo(V(x, y, N[2] * 1.1), N, 7, 1.35, .42, [0, 1, 1, 2])
    for i in range(9):
        x = -3.6 + i * .9; y0 = 8.4 - abs(x) * .5; n = int(g.integers(5, 10)); z = -1.25 - g.uniform(0, .3); S.cap((x, y0, z), (x + g.uniform(-.2, .2), y0 - n * .6, z), .055, '5f8a3a', k=0)
        for j in range(n): [A.folha((x, y0 - j * .6, z), (s, -.5, -.3), (0, .4, -1), .62, .24, 1 + (j % 2), cai=.3, fora=(0, .3, -1)) for s in (-1, 1)]
        if i % 3 == 1: A.tufo((x, y0 - n * .6, z), V(0, -.4, -1), 6, .5, .2, [3], abre=1.1)
    return A
def A_n(P): return .55 + .75 * np.sin(P[:, 0] * 2.1 + 1) * np.sin(P[:, 1] * 1.3) + .5 * np.sin(P[:, 2] * 3 + P[:, 1] * 2)
# ---------------------------------------------------------------- IGARAPÉ
@tp
def aningal():  # aninga gigante: folha em flecha mais alta que casa, flor de copo e sapinho
    A = Arvore('aningal'); g = A.g; S = A.S
    def pf(a, b, c, s):
        f0 = pfolha(a, b, c, 7, seed=s, largura=.06); return f0
    A.t[0] = pf('1f6a44', '2f8a50', '8acc80', 1); A.t[1] = pf('2f8a4a', '5ab058', 'b8e494', 2); A.t[2] = pf('62b44c', 'a4d860', 'e8f8b0', 3); A.t[3] = tira(lambda u, v: mix(hx('fffbe8'), hx('b8d880'), (1 - v) * .8)); A.t[5] = pfruta('f8d040', 'e8a020', pinta='c87818'); S.ell((0, -.2, 0), (4.6, .55, 1.8), '4a4030', k=.1)
    def flecha(p, d, up, L, w, c, fora):
        d = U3(d); s = U3(np.cross(d, up)); A.folha(p, d, up, L, w, c, cai=.32, dobra=.22, fora=fora, larga=.3, dupla=True); [A.folha(np.asarray(p) + d * L * .1, -d * .75 + s * e * .8, up, L * .5, w * .42, c, cai=.1, dobra=.2, fora=fora, larga=.4, dupla=True) for e in (-1, 1)]
    for i in range(30):
        x = -4 + 8 * (i + .5) / 30 + g.uniform(-.2, .2); z = g.uniform(-1.3, 1.3); h = g.uniform(3.2, 9.2) * (1 - abs(x) * .055); dx = x * .12 + g.uniform(-.5, .5); lado = -1 if i % 3 else 1; dz = lado * g.uniform(.4, 1.1); a, b, c = V(x, -.2, z), V(x + dx * .3, h * .55, z + dz * .15), V(x + dx, h, z + dz); S.cap(tuple(a), tuple(b), .2, '4f8a48', rb=.14, k=0); S.cap(tuple(b), tuple(c), .14, '6aa850', rb=.08, k=0)
        F = U3((dx * .4, .75, lado * .9)); flecha(c, (dx * .5 + g.uniform(-.4, .4), -.35, lado * .8), F, g.uniform(2.2, 3.1), g.uniform(.8, 1.1), 0 if h < 4.6 else 1 if h < 7.4 else 2, F)
    for i in range(6):
        x = -3.4 + i * 1.35 + g.uniform(-.2, .2); y = g.uniform(3, 6.4); z = -1.6; S.cap((x, 0, z + .5), (x, y, z), .09, '7ab858', k=0); A.fruta((x, y + 1.0, z), [(0, .02), (.12, .1), (.8, .12), (.95, .04)], 5, 6); [A.folha((x, y, z), (np.cos(a) * .5, 1, np.sin(a) * .5), (np.cos(a), .2, np.sin(a)), 1.5, .5, 3, cai=-.1, fora=(np.cos(a), .3, np.sin(a)), dupla=True) for a in (.4, 1.7, 2.8, 3.9)]
    return A
@tp
def canoasempe():  # canoas pintadas secando de pé, encostadas umas nas outras, com remo e rede
    S = Sculpt('canoasempe'); g = rg(5); N = [('2a7fa8', 'f4c83a', 'fff6da'), ('c8402e', 'fff0d0', '2f7f6a'), ('3a9a68', 'ffe08a', 'c8362a'), ('f0a828', '8a2f5a', 'fff6da'), ('7a4a9a', '9adce0', 'ffd060'), ('e86a8a', '2a6a88', 'fff0d0')]
    for i, (a, b, c) in enumerate(N):
        x = -4.2 + i * 1.68; h = 9.4 - abs(i - 2.4) * .75 + g.uniform(-.3, .3); z = .25 * (-1) ** i; R = rotm(rz=.05 * (2.5 - i) + g.uniform(-.03, .03), rx=.06 * (-1) ** i); o = V(x, h / 2 - .15, z)
        casco = lambda P, o=o, R=R, h=h: smax(d_ell(P, o, (.98, h / 2 + .25, .9), R), -.42 - ((P - o) @ R)[:, 2], .05); L = lambda P, o=o, R=R: (P - o) @ R
        S.add(lambda P, k=casco, o=o, R=R, h=h: smax(k(P), -d_ell(P, o + R @ V(0, 0, -.62), (.76, h / 2 - .75, .95), R), .06), a, 0)
        S.paint(lambda P, L=L, h=h: np.maximum(L(P)[:, 2] + .3, .84 - np.linalg.norm(L(P) / np.array([.98, h / 2 + .25, 1e3]), axis=1)), b); S.paint(lambda P, L=L, h=h: np.maximum(.32 - np.linalg.norm((L(P) - V(0, 0, -.62)) / V(.76, h / 2 - .75, .95), axis=1) * .0 - .35, np.linalg.norm((L(P) - V(0, 0, -.62)) / V(.8, h / 2 - .7, 1.0), axis=1) - 1), 'a8743f')
        S.paint(lambda P, L=L: np.maximum(L(P)[:, 2] + .12, np.maximum(np.abs(L(P)[:, 0]) - .62, np.abs(((L(P)[:, 1] + 20) % 1.5) - .75) - .04)), '6a4426'); [S.rbox(tuple(o + R @ V(0, y * h * .22, -.12)), (.74, .16, .1), .05, c, k=0, R=R) for y in (-1, 0, 1)]
        S.paint(lambda P, L=L, h=h: np.maximum(-L(P)[:, 2] + .1, np.abs(L(P)[:, 1] - h * .22 - .16 * (np.abs(((L(P)[:, 0] * 2.2) % 1) - .5) * 4 - 1)) - .13), c)
    for x, c in ((-2.4, 'e8b060'), (2.6, 'd89a4a')): S.cap((x, 0, -1.35), (x + .35, 5.4, -.95), .1, c, k=0); S.ell((x + .4, 6.1, -.9), (.36, .85, .09), 'c8362a', k=.03, R=rotm(rz=-.06)); S.paint(lambda P, x=x: np.maximum(np.abs(P[:, 0] - x - .4) - .5, np.maximum(np.abs(P[:, 1] - 6.1) - .12, P[:, 2] + .7)), 'fff6da')
    S.cap((-5.2, 2.9, -.95), (4.9, 2.5, -.95), .1, 'd8c090', k=0); [S.ell((-4.4 + j * 1.3, 2.62 + .06 * (j % 2), -1.05), (.2, .3, .2), ['f07a3a', 'fff0d0'][j % 2], k=0) for j in range(8)]; S.ell((0, -.2, 0), (5.2, .4, 1.6), '7a6a4a', k=.1); return S
# ---------------------------------------------------------------- SERRA
@tp
def pedraria():  # pedras empilhadas pelo vento, com faixa de cor, musgo e bromélia
    A = Arvore('pedraria'); S = A.S; g = A.g; A.t[0] = pfolha('c83a4a', 'ff7a5a', 'ffc890', 6, seed=1); A.t[1] = pfolha('5a9a4a', 'a0cc5a', 'e8f4a8', 8, seed=2)
    P_ = [(-3.1, 1.4, 0, 2.3, 1.85, 1.8), (.4, 1.4, .1, 2.5, 1.85, 1.9), (3.5, 1.3, 0, 2.0, 1.75, 1.7), (-1.9, 3.7, 0, 2.2, 1.5, 1.6), (1.8, 3.7, .1, 2.35, 1.5, 1.6), (-2.7, 5.7, 0, 1.6, 1.2, 1.3), (.2, 5.8, 0, 1.9, 1.35, 1.4), (.5, 7.8, .1, 1.45, 1.15, 1.15), (.1, 9.2, 0, .95, .75, .85), (2.8, 5.6, 0, 1.25, .95, 1.1)]
    [S.ell((x, y, .1), (r, r * .8, 1.0), '5a4c48', k=.05) for x, y, r in ((-1.4, 2.4, 1.2), (2.0, 2.4, 1.2), (0, 4.8, 1.3), (-1.2, 5.6, .9), (1.6, 5.4, .9), (.4, 6.9, .8))]
    for i, (x, y, z, a, b, c) in enumerate(P_):
        R = rotm(rz=g.uniform(-.14, .14), ry=g.uniform(-.4, .4)); S.add(lambda P, q=V(x, y, z), r=V(a, b, c), R=R, i=i: smax(d_ell(P, q, r, R), d_rbox(P, q, r * .88, .25, R), .3) + .07 * np.sin(P[:, 0] * 2.3 + i) * np.sin(P[:, 1] * 3.1) * np.sin(P[:, 2] * 2.7), ['867468', '74665e', '94806e'][i % 3], .06)
    S.paint(lambda P: np.sin(P[:, 1] * 5 + .8 * np.sin(P[:, 0] * 1.1 + P[:, 2])) - .72, 'a8583c', soft=.3); S.paint(lambda P: np.sin(P[:, 1] * 5 + 2.4 + .8 * np.sin(P[:, 0] * 1.1 + P[:, 2])) - .86, 'c8a888', soft=.2); S.paint(lambda P: np.abs(np.sin(P[:, 0] * 1.7 + np.sin(P[:, 1] * 2.2)) + .4 * np.sin(P[:, 1] * 5)) - .03, '4a3e3a', soft=.02)
    g2 = rg(3); L = np.array([(g2.uniform(-4.4, 4.4), g2.uniform(.6, 8.2)) for _ in range(26)]); lr = g2.uniform(.12, .38, 26); S.paint(lambda P: np.min([np.hypot(P[:, 0] - x, P[:, 1] - y) - r - .06 * np.sin(np.arctan2(P[:, 1] - y, P[:, 0] - x) * 5) for (x, y), r in zip(L, lr)], 0), 'a8a868', soft=.12); topo = lambda P: np.max([1 - 1.0 * np.maximum(0, np.abs((P[:, 1] - y - b * .86)) / .2 + np.maximum(np.hypot(P[:, 0] - x, P[:, 2] - z) / a - .8, 0) * 5) for x, y, z, a, b, c in P_], 0); S.paint(lambda P: .25 - topo(P), '6f9a4a', soft=.3)
    for i, (x, y, z) in enumerate(((-4.0, 3.0, -.6), (3.9, 2.7, -.6), (-1.1, 4.9, -.8), (2.9, 6.05, -.1), (-3.2, 6.5, -.1), (1.4, 6.6, -.6), (.1, 9.6, 0), (-2.0, 2.5, -1.3))): A.tufo((x, y, z), U3((.1 * (-1) ** i, 1, -.55)), 13, 1.15, .14, [0, 0, 1] if i % 2 else [1, 1, 0], abre=1.05, cai=.5, dupla=True)
    return A
@tp
def orgaos():  # colunas de pedra em tubo de órgão, com cachoeirinha de musgo e cristal
    S = Sculpt('orgaos'); g = rg(12)
    for i in range(17):
        fila = i % 2; x = -4.25 + 8.5 * i / 16 + g.uniform(-.06, .06); z = -.6 if fila else .5; h = 5.0 + 3.7 * np.exp(-((x + .6) / 2.4) ** 2) + g.uniform(-.9, .8) - fila * 1.9; r = .56; a0 = 0; c = ['6a6078', '7c7088', '5c546c', '887a90'][i % 4]; R = rotm(rx=g.uniform(-.03, .03), rz=x * -.012); tx, tz = g.uniform(-.25, .25, 2)
        S.add(lambda P, x=x, z=z, h=h, r=r, R=R, tx=tx, tz=tz: (lambda q: np.maximum(np.max([q[:, 0] * np.cos(k * TAU / 6) + q[:, 2] * np.sin(k * TAU / 6) for k in range(6)], 0) - r, np.maximum(q[:, 1] - h - tx * q[:, 0] - tz * q[:, 2], -.4 - q[:, 1])))(_l(P, V(x, 0, z), R)), c, 0)
        ys = np.arange(1.1 + g.uniform(0, .5), h, 1.35); S.paint(lambda P, x=x, z=z, ys=ys: np.maximum(np.hypot(P[:, 0] - x, P[:, 2] - z) - .7, np.min([np.abs(P[:, 1] - y - .05 * np.sin(P[:, 0] * 6)) for y in ys], 0) - .03), '3e384c'); S.paint(lambda P, x=x, z=z, h=h: np.maximum(np.hypot(P[:, 0] - x, P[:, 2] - z) - .72, h - .22 - .16 * np.sin(P[:, 0] * 9 + i) - P[:, 1]), '7fae52', soft=.12)
    S.paint(lambda P: np.maximum(np.abs(P[:, 0] - 1.2 - .25 * np.sin(P[:, 1] * 1.4)) - .34 - .1 * np.sin(P[:, 1] * 3), np.maximum(P[:, 2] + .5, P[:, 1] - 6)), '6aa04c', soft=.15)
    for i in range(12): x = g.uniform(-4.2, 4.2); h = g.uniform(.5, 1.6); dx = g.uniform(-.35, .35); S.add(lambda P, x=x, h=h, dx=dx: np.maximum(d_cap(P, V(x, -.1, -1.35), V(x + dx, h, -1.6), .3, .05), 0 * P[:, 0] - 9), ['b88ae8', '8ad0f0', 'f0a0d8'][i % 3], 0)
    S.ell((0, -.1, 0), (4.9, .55, 1.9), '6f8a4a', k=.15); return S
_l = lambda P, c, R: (P - c) @ R
# ---------------------------------------------------------------- FREEZER
@tp
def formaspilha():  # forminhas de gelo empilhadas, com cubo colorido e pinguim de geladeira na ponta
    S = Sculpt('formaspilha'); g = rg(8); y = 0; CG = ['bfeaff', 'ffc0d8', 'd8f4b8', 'ffe8a0', 'e0ccff']
    for i, (w, c) in enumerate(((4.5, '3aa0d0'), (4.1, 'f06a8a'), (4.2, '58c0a8'), (3.5, 'f4b83a'), (3.0, '8a78d8'))):
        a = g.uniform(-.1, .1); dx = g.uniform(-.35, .35); R = rotm(ry=a); o = V(dx, y + .62, 0); S.rbox(tuple(o), (w, .6, 1.5), .22, c, k=0, R=R); S.rbox(tuple(o + V(0, .55, 0)), (w + .16, .1, 1.66), .08, 'f4fbff', k=.02, R=R); n = int(w * 1.05)
        S.paint(lambda P, o=o, R=R, w=w: np.maximum(np.maximum(np.abs(((_l(P, o, R)[:, 0] + 20) % .95) - .475) - .07, np.abs(_l(P, o, R)[:, 1]) - .5), np.abs(_l(P, o, R)[:, 0]) - w + .1), 'ffffff', soft=.05)
        for j in range(2 * n):
            for z in (-.72, .72):
                if (j + i * 2 + (z > 0)) % 4 != 1: S.rbox(tuple(o + R @ V(-w + .5 + j * .93, .92 + g.uniform(-.04, .1), z)), (.38, .36, .5), .12, CG[(j + i) % 5], k=0, R=rotm(ry=a + g.uniform(-.2, .2), rz=g.uniform(-.12, .12)))
        y += 1.72
    for i in range(24): x = g.uniform(-4.2, 4.2); yy = 1.12 + 1.72 * (i % 4); L = g.uniform(.4, 1.0); S.cap((x * (1 - .06 * (i % 4)), yy, -1.62), (x * (1 - .06 * (i % 4)), yy - L, -1.6), .13, 'e4f8ff', rb=.02, k=.05)
    p = V(-.3, y - .2, 0); S.ell(tuple(p + V(0, .75, 0)), (.55, .8, .5), '2a3048', k=.05); S.ell(tuple(p + V(0, .68, -.2)), (.38, .62, .38), 'ffffff', k=.03); S.ell(tuple(p + V(0, 1.62, 0)), (.42, .4, .4), '2a3048', k=.05); [S.ell(tuple(p + V(s * .16, 1.68, -.34)), (.09, .11, .06), 'ffffff', k=0) for s in (-1, 1)]; [S.ell(tuple(p + V(s * .15, 1.67, -.4)), (.04, .05, .03), '101018', k=0) for s in (-1, 1)]; S.cap(tuple(p + V(0, 1.55, -.36)), tuple(p + V(0, 1.5, -.62)), .1, 'ffa030', rb=.04, k=.02); S.torus(tuple(p + V(0, 1.25, 0)), .4, .11, 'e84a5a', k=.02); S.ell((0, -.15, 0), (5.2, .5, 2.0), 'f2fbff', k=.15); return S
@tp
def potesorvete():  # muralha de pote de sorvete (e um que na verdade é feijão), tudo com neve por cima
    S = Sculpt('potesorvete'); g = rg(6); K = [('fff0d8', 'e8506a'), ('ffd8e4', '3a90c8'), ('d8f0d0', '7a4aa0'), ('ffe8a8', 'c8562a'), ('e0d8ff', '2a9a88')]; L = [(-3.1, 0, 1.55, 2.3), (.15, 0, 1.65, 2.4), (3.3, 0, 1.45, 2.2), (-1.6, 2.65, 1.5, 2.2), (1.75, 2.7, 1.5, 2.2), (0, 5.15, 1.45, 2.1), (3.3, 2.5, .0, 0), (0, 7.5, 1.1, 1.5)]
    for i, (x, y, r, h) in enumerate(L):
        if r == 0: continue
        a, b = K[i % 5]; S.add(lambda P, x=x, y=y, r=r, h=h: np.maximum(np.hypot(P[:, 0] - x, P[:, 2]) - r * (.86 + .14 * np.clip((P[:, 1] - y) / h, 0, 1)), np.abs(P[:, 1] - y - h / 2) - h / 2), a, 0); S.cyl((x, y + h + .02, 0), r + .12, .34, b, rad=.12, k=.02)
        S.paint(lambda P, x=x, y=y, r=r, h=h: np.maximum(np.hypot(P[:, 0] - x, P[:, 2]) - r - .05, np.abs(P[:, 1] - y - h * .42 - .12 * np.sin(np.arctan2(P[:, 2], P[:, 0] - x) * 8)) - h * .27), b)
        for q in range(5):
            t = -np.pi / 2 + (q - 2) * 1.25; px, pz = x + np.cos(t) * r * .93, np.sin(t) * r * .93; yy = y + h * .42
            if i == 5: S.paint(lambda P, px=px, pz=pz, yy=yy: np.min([np.linalg.norm((P - V(px + e, yy + f, pz)) / V(.2, .13, .3), axis=1) - 1 for e, f in ((-.2, .1), (.2, .16), (0, -.12), (.3, -.18), (-.32, -.2))], 0) * .13, '5a2418')
            else: S.paint(lambda P, px=px, pz=pz, yy=yy: np.linalg.norm(P - V(px, yy + .16, pz), axis=1) - .36, 'fff6e8'); S.paint(lambda P, px=px, pz=pz, yy=yy: np.linalg.norm(P - V(px, yy + .16, pz), axis=1) - .3, ['ff9ab8', '8a5230', 'ffd850', 'b8e078', 'c89aff'][(i + q) % 5]); S.paint(lambda P, px=px, pz=pz, yy=yy: np.maximum(np.maximum(np.hypot(P[:, 0] - px, P[:, 2] - pz) - .22 * np.clip((P[:, 1] - yy + .5) / .55, 0, 1), P[:, 1] - yy - .02), yy - .5 - P[:, 1]), 'e8a850')
        S.add(lambda P, x=x, y=y, r=r, h=h, i=i: smax(d_ell(P, V(x, y + h + .16, 0), V(r * .98, .42, r * .98)), y + h + .1 - P[:, 1], .05), 'f4fcff', .12)
        for q in range(7): t = q * .9 + i; S.cap((x + np.cos(t) * (r + .06), y + h + .1, np.sin(t) * (r + .06)), (x + np.cos(t) * (r + .06), y + h - g.uniform(.4, .9), np.sin(t) * (r + .06)), .13, 'e8f8ff', rb=.03, k=.06)
    q = V(0, 9.2, 0); S.cap(tuple(q), tuple(q + V(.5, 1.5, 0)), .1, 'd8dce4', k=0); S.ell(tuple(q + V(-.05, .05, 0)), (.3, .5, .1), 'd8dce4', k=.02); S.rbox((3.7, 2.95, 0), (.9, .5, .8), .18, 'bfeaff', k=0, R=rotm(ry=.4)); S.ell((0, -.15, 0), (5.2, .55, 2.1), 'f2fbff', k=.2); return S
# ---------------------------------------------------------------- PANELÃO
@tp
def torrepanela():  # torre de panela areada, frigideira e tampa, equilibradas
    S = Sculpt('torrepanela'); g = rg(2)
    def panela(x, y, r, h, c, b, al=0):
        S.add(lambda P: smax(np.hypot(P[:, 0] - x, P[:, 2]) - r, np.abs(P[:, 1] - y - h / 2) - h / 2, .22), c, 0); S.torus((x, y + h, 0), r, .1, b, k=.02); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] - x, P[:, 2]) - r - .05, np.abs(P[:, 1] - y - h * .72) - .05), b)
        S.paint(lambda P: np.maximum(np.hypot(P[:, 0] - x, P[:, 2]) - r - .05, np.maximum(np.abs(np.arctan2(P[:, 2], P[:, 0] - x) + 2.1) - .13, np.abs(P[:, 1] - y - h * .5) - h * .36)), 'ffffff', soft=.12)
        for s in (-1, 1): S.add(lambda P, s=s: d_torus(P, V(x + s * np.cos(al) * (r + .1), y + h * .7, np.sin(al) * s * (r + .1)), .34, .1, rotm(rx=0)), b, .02)
    def tampa(x, y, r, c, b): S.add(lambda P: smax(d_ell(P, V(x, y, 0), V(r, r * .34, r)), y - P[:, 1], .05), c, .02); S.torus((x, y, 0), r, .08, b, k=.02); S.ell((x, y + r * .34 + .16, 0), (.2, .18, .2), '3a3038', k=.03)
    A_, V_, E_, B_ = 'c4c8d0', 'c83c30', '2f6f9a', 'd88a4a'
    panela(-2.7, 0, 1.95, 2.0, A_, '9aa0ac'); panela(-2.6, 2.05, 1.65, 1.6, B_, 'a8602c', .5); panela(-2.8, 3.7, 1.35, 1.35, V_, 'f4ead8'); tampa(-2.8, 5.1, 1.35, V_, 'f4ead8')
    panela(1.0, 0, 1.75, 1.7, E_, 'f4ead8', .3); panela(.9, 1.75, 1.9, 1.5, '4a4448', '2e2a2e'); panela(1.1, 3.3, 1.5, 1.7, A_, '9aa0ac', .4); panela(.95, 5.05, 1.2, 1.2, 'f0b838', 'a8602c'); panela(1.05, 6.3, .95, 1.0, '58a888', 'f4ead8', .2); tampa(1.05, 7.35, .95, '58a888', 'f4ead8')
    panela(4.0, 0, 1.3, 1.5, 'e87a9a', 'fff0f0', 1.57); panela(4.0, 1.55, 1.05, 1.2, A_, '9aa0ac', 1.57)
    S.cyl((4.0, 2.95, 0), 1.35, .28, '3a363c', rad=.1, k=0); S.cap((4.0, 3.0, -1.2), (4.3, 3.35, -2.6), .14, '7a4a2a', k=.02); S.ell((4.0, 3.12, 0), (.85, .1, .85), 'fffaf0', k=0); S.ell((4.0, 3.25, 0), (.34, .22, .34), 'ffb82a', k=.02)
    S.cap((-.75, 0, -1.7), (-.95, 6.6, -.9), .13, 'c88a4a', k=0); S.ell((-.98, 7.4, -.82), (.5, .95, .2), 'd89a58', k=.05); S.cap((2.6, 0, -1.6), (2.7, 4.4, -1.1), .09, 'aab0ba', k=0); S.add(lambda P: smax(d_ell(P, V(2.7, 4.8, -1.05), V(.55, .55, .5)), -(d_ell(P, V(2.7, 4.95, -1.3), V(.45, .45, .42))), .03), 'aab0ba', .02)
    [S.paint(lambda P, x=x, y=y, r=r: np.maximum(np.hypot(P[:, 0] - x, P[:, 2]) - r - .05, np.min([np.hypot(np.arctan2(P[:, 2], P[:, 0] - x) * r - q * r, P[:, 1] - y) for q in np.arange(-3, 3, .62)], 0) - .16), c) for x, y, r, c in ((1.0, .7, 1.75, 'fff6da'), (-2.8, 4.25, 1.35, 'ffd060'), (1.05, 6.6, .95, 'e8506a'))]; S.ell((0, -.2, 0), (5.1, .4, 1.9), '9a6a48', k=.1); return S
@tp
def lenheira():  # pilha de lenha com telhadinho, réstia de alho e linguiça pendurada
    S = Sculpt('lenheira'); g = rg(7); M_ = ['8a5a34', '9c6a3e', '7a4c2c', 'a8764a']; pts = []
    for j in range(9):
        n = 9 - (j % 2)
        for i in range(n):
            x = -4 + 8 * (i + (.5 if j % 2 else 0)) / 8.4; y = .5 + j * .8; r = g.uniform(.4, .52); z = g.uniform(-.12, .12); R = rotm(rx=1.5708); S.cyl((x, y, z), r, 2.7, M_[(i * 3 + j) % 4], rad=.05, k=0, R=R); pts.append((x, y, r))
    q = np.array(pts)
    def anel(P): d = np.hypot(P[:, None, 0] - q[None, :, 0], P[:, None, 1] - q[None, :, 1]); k = d.argmin(1); return d[np.arange(len(P)), k] / q[k, 2], k
    face = lambda P: 1.18 - np.abs(P[:, 2]); S.paint(lambda P: np.maximum(face(P), (anel(P)[0] - .84) * .4), 'e8c48a'); S.paint(lambda P: np.maximum(face(P), .045 - np.abs(((anel(P)[0] * 3.4) % 1) - .5) * .4 + .11), 'c08a50'); S.paint(lambda P: np.maximum(face(P), (anel(P)[0] - .16) * .4), '8a5230')
    for x in (-4.6, 4.6): S.cap((x, -.2, -.9), (x, 8.2, -.9), .2, '6a4426', k=0); S.cap((x, -.2, .9), (x, 8.2, .9), .2, '6a4426', k=0)
    for s in (-1, 1):
        R = rotm(rx=s * .42); S.add(lambda P, s=s, R=R: d_rbox(P - np.stack([0 * P[:, 0], .11 * np.abs(np.sin(P[:, 0] * 4.2)), 0 * P[:, 0]], 1), V(0, 8.75, -s * 1.0), V(5.3, .13, 1.25), .06, R), 'c8623c', .03)
    S.paint(lambda P: np.maximum(8 - P[:, 1], np.abs(((P[:, 2] + 9) % .7) - .35) - .05), '9a4428'); S.cap((-5.2, 9.25, 0), (5.2, 9.25, 0), .2, 'a84c2c', k=.05)
    for x in (-3.2, 1.4):
        for i in range(7): S.ell((x + .13 * (-1) ** i, 7.6 - i * .42, -1.6), (.25, .24, .23), 'fbf3e4', k=.02); S.cap((x + .13 * (-1) ** i, 7.75 - i * .42, -1.6), (x, 7.95 - i * .42, -1.6), .05, 'd8c890', k=.02)
        S.cap((x, 7.6, -1.6), (x, 8.5, -1.5), .06, 'd8c890', k=0)
    for i in range(6): a, b = V(-1.7 + i * .42, 7.7 - .75 * np.sin((i) / 6 * np.pi), -1.62), V(-1.7 + (i + 1) * .42, 7.7 - .75 * np.sin((i + 1) / 6 * np.pi), -1.62); S.cap(tuple(a * .85 + b * .15), tuple(a * .15 + b * .85), .16, 'c8402e', k=.02)
    S.cap((3.4, 3.2, -1.75), (4.1, 5.6, -1.6), .1, 'c89058', k=0); S.rbox((3.35, 3.0, -1.75), (.5, .28, .09), .05, 'aab0ba', k=0, R=rotm(rz=-.3)); S.ell((0, -.2, 0), (5.2, .4, 1.9), '7a5236', k=.1); return S
# ---------------------------------------------------------------- SERTÃO
@tp
def mandacaruzal():  # mandacaru de vários braços, com flor branca, fruto vermelho e ninho de casaca-de-couro
    S = Sculpt('mandacaruzal'); g = rg(11); eixo = []
    def braco(pts, r, c):
        from base4 import curva
        p = curva(pts, 5); [S.add(lambda P, a=p[i], b=p[i + 1], r=r: d_cap(P, a, b, r) , c, .06) for i in range(len(p) - 1)]; eixo.append((p, r))
    T_ = [(-3.4, 6.4, .5, '4f8a4e'), (-1.1, 8.9, .62, '5a9858'), (1.5, 7.6, .56, '4a8448'), (3.7, 5.6, .48, '62a05c')]
    for i, (x, h, r, c) in enumerate(T_):
        braco([(x, -.3, 0), (x + .1, h * .5, .05), (x - .05, h, 0)], r, c)
        for s, y, u, t in ((-1, .32, .72, 1.15), (1, .45, .86, 1.25), (-1, .58, .95, .85)):
            z = g.uniform(-.7, .5); braco([(x, h * y, 0), (x + s * t * .8, h * y + .1, z * .6), (x + s * t * 1.05, h * y + .9, z), (x + s * t, h * u + g.uniform(-.2, .3), z)], r * .68, c)
    seg = [(p[i], p[i + 1], r) for p, r in eixo for i in range(len(p) - 1)]
    def lado(P):
        D = np.stack([d_cap(P, a, b, r) for a, b, r in seg]); k = D.argmin(0); o = np.zeros(len(P))
        for j, (a, b, r) in enumerate(seg):
            m = k == j
            if not m.any(): continue
            d = U3(b - a); u = U3(np.cross(d, (.3, .1, 1))); w = np.cross(d, u); q = P[m] - a; o[m] = np.arctan2(q @ w, q @ u)
        return o
    S.paint(lambda P: .72 - np.cos(lado(P) * 7), 'a8cc7a', soft=.3); S.paint(lambda P: np.maximum(.93 - np.cos(lado(P) * 7), np.abs(((P[:, 1] + 9) % .42) - .21) * 4 - .3), 'fff6d0'); S.paint(lambda P: .8 + np.cos(lado(P) * 7), '2f5c3a', soft=.25)
    i0 = len(S.shapes)
    for i, (p, r) in enumerate(eixo):
        t = p[-1] + V(0, r * .9, 0)
        if i % 3 == 1: S.ell(tuple(t + V(0, .12, 0)), (.3, .34, .3), 'd8304a', k=.03); pontos(S, *(t + V(0, .15, 0)), .31, 14, 'ffe08a', .035, i)
        elif i % 3 == 2: [S.ell(tuple(t + V(np.cos(a) * .3, .2, np.sin(a) * .3)), (.24, .1, .15), 'fffaf0', k=.03, R=rotm(ry=-a, rz=.5)) for a in np.arange(0, 6.2, .9)]; S.ell(tuple(t + V(0, .22, 0)), (.14, .16, .14), 'f8d040', k=.02)
    S.ell((-2.2, 5.0, -.35), (.75, .5, .6), 'a07848', k=.05)
    for i in range(9): x = g.uniform(-4.6, 4.6); r = g.uniform(.35, .8); S.ell((x, r * .3, g.uniform(-1.5, -.9)), (r, r * .7, r * .8), ['c89868', 'b88458', 'd8ac7c'][i % 3], k=.05)
    S.ell((0, -.25, 0), (5.1, .45, 1.8), 'c8945a', k=.15); repinta(S, i0); [pontos(S, *(p[-1] + V(0, r * .9 + .15, 0)), .31, 14, 'ffe08a', .035, i) for i, (p, r) in enumerate(eixo) if i % 3 == 1]
    S.paint(lambda P: np.linalg.norm((P - V(-2.2, 5.05, -.95)) / V(1, .8, 1), axis=1) - .24, '3a2818'); S.paint(lambda P: np.maximum(np.linalg.norm((P - V(-2.2, 5, -.35)) / V(.8, .55, .65), axis=1) - 1, np.sin(P[:, 0] * 23 + P[:, 1] * 31) - .1) , '7a5630'); return S
@tp
def lajedo():  # matacão rachado com desenho pintado na pedra por gente muito antiga
    S = Sculpt('lajedo'); g = rg(21); B = [(-2.7, 2.1, 0, 2.6, 2.6, 1.8), (1.6, 2.6, .1, 3.0, 3.1, 1.9), (4.1, 1.1, -.3, 1.4, 1.4, 1.3), (-.6, 5.9, 0, 2.7, 1.7, 1.6), (.2, 8.2, 0, 1.6, 1.0, 1.2), (-4.4, .9, -.5, 1.1, 1.1, 1.1), (3.0, 6.0, .1, 1.0, .8, .9)]
    for i, (x, y, z, a, b, c) in enumerate(B): S.add(lambda P, q=V(x, y, z), r=V(a, b, c), i=i: smax(d_ell(P, q, r), d_rbox(P, q, r * .93, .5), .4) + .09 * np.sin(P[:, 0] * 1.3 + i) * np.sin(P[:, 1] * 1.9 + 1), ['d89464', 'c88050', 'e0a474'][i % 3], .05)
    S.paint(lambda P: np.sin(P[:, 1] * 3.2 + .6 * np.sin(P[:, 0] * .9)) - .6, 'b86a42', soft=.5); S.paint(lambda P: np.sin(P[:, 1] * 3.2 + 2.6 + .6 * np.sin(P[:, 0] * .9)) - .85, 'f0c498', soft=.3); S.paint(lambda P: np.abs(P[:, 0] - 1.3 - .5 * np.sin(P[:, 1] * 1.5) - .15 * np.sin(P[:, 1] * 5)) - .06 * (P[:, 1] < 5.2), '6a3a26', soft=.02)
    VR = '8a2a1c'; F = lambda P: P[:, 2] + .1
    def risco(l, w=.075, c=VR): S.paint(lambda P: np.maximum(F(P), np.min([np.linalg.norm(P[:, :2] - np.array(a) - np.clip(((P[:, :2] - np.array(a)) @ (np.array(b) - np.array(a))) / max(((np.array(b) - np.array(a)) ** 2).sum(), 1e-9), 0, 1)[:, None] * (np.array(b) - np.array(a)), axis=1) for a, b in l], 0) - w), c)
    def bicho(x, y, e, s=1, n=4): risco([((x - .6 * e, y), (x + .6 * e, y))], .17 * e); risco([((x + s * .6 * e, y), (x + s * .95 * e, y + .5 * e)), ((x + s * .95 * e, y + .5 * e), (x + s * 1.2 * e, y + .45 * e)), ((x + s * .95 * e, y + .5 * e), (x + s * .9 * e, y + .85 * e)), ((x + s * 1.0 * e, y + .55 * e), (x + s * 1.15 * e, y + .85 * e))] + [((x + (j / (n - 1) - .5) * 1.1 * e, y), (x + (j / (n - 1) - .5) * 1.35 * e, y - .62 * e)) for j in range(n)], .06 * e)
    def gente(x, y, e, b=1): risco([((x, y), (x, y + .6 * e)), ((x, y), (x - .22 * e, y - .5 * e)), ((x, y), (x + .22 * e, y - .5 * e)), ((x, y + .5 * e), (x - .4 * e, y + (.5 + .35 * b) * e)), ((x, y + .5 * e), (x + .4 * e, y + (.5 - .2 * b) * e))], .055 * e); S.paint(lambda P: np.maximum(F(P), np.hypot(P[:, 0] - x, P[:, 1] - y - .82 * e) - .15 * e), VR)
    bicho(2.7, 3.4, 1.1, 1); bicho(-2.9, 2.9, 1.0, -1); bicho(-2.2, 1.4, .7, 1); bicho(-.9, 6.0, .9, 1); gente(3.0, 1.6, 1.0); gente(3.8, 1.5, .8, -1); gente(-3.9, 1.6, .8, -1); gente(.9, 6.1, .9)
    S.paint(lambda P: np.maximum(F(P), np.abs(np.hypot(P[:, 0] + .1, P[:, 1] - 8.3) - .34) - .06), 'e8b030'); risco([((-.1 + np.cos(a) * .48, 8.3 + np.sin(a) * .48), (-.1 + np.cos(a) * .68, 8.3 + np.sin(a) * .68)) for a in np.arange(0, 6.2, .7)], .045, 'e8b030'); [S.paint(lambda P, x=x, y=y: np.maximum(F(P), np.hypot(P[:, 0] - x, P[:, 1] - y) - .09), 'fff0d8') for x, y in [(1.9 + .3 * j, 4.75 + .12 * (j % 2)) for j in range(6)] + [(-3.8 + .3 * j, 4.0 + .1 * j) for j in range(5)]]
    i0 = len(S.shapes)
    for x, y, z, h in ((-4.9, .2, -.9, 2.0), (3.2, 6.6, 0, 1.6), (-2.4, 7.0, 0, 1.3), (4.9, .5, -.7, 1.7)):
        for j in range(4): a = j * 1.6 + x; S.cap((x, y, z), (x + np.cos(a) * h * .45, y + h * (.7 + .1 * j), z + np.sin(a) * h * .3), .17, ['5f9a5a', '7ab46a'][j % 2], k=.04)
        S.ell((x, y + h * .75, z), (.13, .13, .13), 'f05a6a', k=.02)
    repinta(S, i0); S.ell((0, -.25, 0), (5.3, .45, 1.9), 'd09a62', k=.15); return S
# ---------------------------------------------------------------- MILHARAL
@tp
def medapalha():  # medas de palha pontudas, com escada, abóbora e galinha chocando
    S = Sculpt('medapalha'); g = rg(14)
    for i, (x, r, h, z) in enumerate(((-2.9, 2.1, 7.2, .1), (.6, 2.5, 9.4, .2), (3.6, 1.8, 6.0, -.1))):
        S.add(lambda P, x=x, r=r, h=h, z=z, i=i: (lambda t, q: np.maximum(q - r * np.sqrt(np.clip(1 - t, 0, 1)) * (1 + .18 * np.sin(np.clip(t, 0, 1) * 3.1)), np.maximum(P[:, 1] - h, -.2 - P[:, 1])) * .8 + .05 * np.sin(np.arctan2(P[:, 2] - z, P[:, 0] - x) * 26 + P[:, 1] * 2) + .05 * np.sin(P[:, 1] * 7 + np.sin(P[:, 0] * 3)))(P[:, 1] / h, np.hypot(P[:, 0] - x, P[:, 2] - z)), ['e0b04a', 'ecc060', 'd4a040'][i], .1)
        S.cap((x, h - .4, z), (x + .1, h + .75, z), .12, '8a5a30', k=.03); S.torus((x, h * .56, z), r * .82, .13, 'b8803a', k=.05); S.torus((x, h * .8, z), r * .56, .11, 'b8803a', k=.05)
    S.paint(lambda P: .5 - np.sin(np.arctan2(P[:, 2], ((P[:, 0] + 20) % 3.3) - 1.65) * 30 + P[:, 1] * 3.5) * np.sin(P[:, 1] * 1.7 + P[:, 0]), 'f8dc90', soft=.5); S.paint(lambda P: .78 - np.sin(P[:, 0] * 17 + P[:, 1] * 5) * np.sin(P[:, 1] * 2.3 - P[:, 0] * 2), 'b88430', soft=.3)
    i0 = len(S.shapes); a, b = V(-1.4, -.1, -2.5), V(-.1, 6.4, -1.35); w = V(.42, 0, 0); [S.cap(tuple(a + s * w), tuple(b + s * w), .1, '9a6a3c', k=0) for s in (-1, 1)]; [S.cap(tuple(a + (b - a) * t - w), tuple(a + (b - a) * t + w), .08, 'b8844c', k=0) for t in np.arange(.1, .98, .125)]
    for x, z, r in ((2.0, -2.2, .72), (3.1, -2.0, .55), (-3.7, -2.2, .65)): S.add(lambda P, x=x, z=z, r=r: d_ell(P, V(x, r * .72, z), V(r, r * .76, r)) + .05 * r * np.cos(np.arctan2(P[:, 2] - z, P[:, 0] - x) * 9), 'f08a24', .02); S.cap((x, r * 1.35, z), (x + .12, r * 1.75, z), .1, '5f8a3a', k=.02)
    p = V(-2.9, 4.6, -1.65); S.ell(tuple(p), (.62, .46, .5), 'c8562a', k=.06); S.ell(tuple(p + V(.5, .5, -.1)), (.26, .3, .25), 'd86a34', k=.12); S.ell(tuple(p + V(.55, .85, -.1)), (.08, .13, .13), 'e02a3a', k=.02); S.cap(tuple(p + V(.68, .5, -.15)), tuple(p + V(.9, .46, -.2)), .07, 'ffb030', rb=.02, k=.02); S.cap(tuple(p + V(-.45, .1, 0)), tuple(p + V(-.85, .55, 0)), .24, 'a8441e', rb=.12, k=.1); S.ell(tuple(p + V(.64, .58, -.3)), (.045, .055, .03), '181014', k=0); S.ell(tuple(p + V(0, -.42, .05)), (.95, .22, .75), 'f4d480', k=.05)
    repinta(S, i0); S.ell((0, -.25, 0), (5.2, .45, 2.2), 'b8944c', k=.15); return S
@tp
def tulhamilho():  # tulha ripada transbordando de espiga, com telhado de sapé e corvo no alto
    S = Sculpt('tulhamilho'); g = rg(18)
    for j in range(8):
        for i in range(10):
            x = -3.9 + i * .87 + (.42 if j % 2 else 0); y = 1.35 + j * .72
            if x > 4.1: continue
            for s in (-1, 1): S.ell((x, y, s * 1.12), (.47, .33, .36), ['f8cc3a', 'ffdc5a', 'f0b028', 'e8883a', 'f8f0c8'][(i * 7 + j * 3 + (s > 0)) % 5], k=0, R=rotm(rz=g.uniform(-.25, .25)))
    S.rbox((0, 3.9, 0), (4.25, 3.05, 1.05), .1, '6a4424', k=0); S.paint(lambda P: np.maximum(np.abs(P[:, 2]) * -1 + 1.12, .1 - np.abs(np.sin(P[:, 0] * 17) * np.sin(P[:, 1] * 19))), 'c88a20', soft=.05)
    for x in np.linspace(-4.3, 4.3, 7): [S.cap((x, -.3 if i_ % 3 == 0 else .7, z), (x, 7.2, z), .17, '8a5c34', k=0) for i_, z in ((int(round((x + 4.3) / 1.433)), -1.52), (int(round((x + 4.3) / 1.433)), 1.52))]
    for y in (.75, 2.7, 4.8, 7.1): [S.rbox((0, y, z), (4.65, .15, .11), .05, '9c6c40', k=0) for z in (-1.62, 1.62)]; [S.rbox((x, y, 0), (.11, .15, 1.7), .05, '9c6c40', k=0) for x in (-4.5, 4.5)]
    for s in (-1, 1): S.add(lambda P, s=s: d_rbox(P, V(0, 8.05, s * 1.15), V(5.2, .24, 1.75), .16, rotm(rx=s * .72)) + .05 * np.sin(P[:, 0] * 13 + np.sin(P[:, 1] * 4)) + .05 * np.sin(P[:, 1] * 6), 'c8a45a', .06)
    S.cap((-5.1, 9.1, 0), (5.1, 9.1, 0), .28, 'a8803c', k=.08); S.paint(lambda P: np.maximum(7.0 - P[:, 1], .55 - np.sin(P[:, 0] * 16 + P[:, 1] * 3)), 'e8cc88', soft=.3); S.paint(lambda P: np.maximum(7.0 - P[:, 1], .8 - np.sin(P[:, 0] * 11 - P[:, 1] * 2)), '9a7434', soft=.2)
    for i in range(14): x = g.uniform(-4, 4); S.ell((x, .1, g.uniform(-2.5, -1.7)), (.5, .19, .2), ['f8cc3a', 'e8883a', 'f0e0a0'][i % 3], k=0, R=rotm(ry=g.uniform(0, 3))); S.cap((x + .3, .1, -2.1), (x + .75, .16, -2.2), .12, 'a8c060', rb=.03, k=.02)
    p = V(3.1, 9.45, 0); S.ell(tuple(p + V(0, .35, 0)), (.55, .42, .36), '2a2634', k=.05, R=rotm(rz=.35)); S.ell(tuple(p + V(-.45, .75, 0)), (.27, .26, .25), '2a2634', k=.1); S.cap(tuple(p + V(-.65, .75, 0)), tuple(p + V(-1.05, .66, 0)), .1, '4a4650', rb=.02, k=.02); S.cap(tuple(p + V(.4, .3, 0)), tuple(p + V(1.0, .0, 0)), .18, '1e1a28', rb=.1, k=.08); [S.ell(tuple(p + V(-.52, .82, s * .22)), (.07, .07, .04), 'ffe070', k=0) for s in (-1, 1)]
    for x in (-3.4, 0, 3.4): S.rbox((x, 6.45, -1.78), (.32, .5, .05), .03, ['c8362a', '2f7f9a', '7a9a3a'][int(x / 3) % 3], k=0)
    S.ell((0, -.3, 0), (5.0, .42, 1.9), '9a7a40', k=.1); return S
if __name__ == '__main__':
    for n in sys.argv[1:]:
        o = T[n]()
        if isinstance(o, Arvore): o.salva(faces=int(os.environ.get('FACES', 3600)), step=.08)
        else: i = {'ilha_' + n: o.build('out/ilha_' + n, step=float(os.environ.get('STEP', .07)), faces=int(os.environ.get('FACES', 9000)), tex=1024)}; json.dump(i, open('out/info_ilha_%s.json' % n, 'w')); print(n, i, flush=True)

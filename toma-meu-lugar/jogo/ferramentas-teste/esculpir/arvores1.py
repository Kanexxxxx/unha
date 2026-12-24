# Pomar da Feira e das roças: python3 arvores1.py mangueira ...
from arvore import *
A = {}
def rad(P): return np.hypot(P[:, 0], P[:, 2])
def arv(fn): A[fn.__name__] = fn; return fn
def casca(S, cor, f=7, y=2.4, l=.16, ate=6, soft=.08): S.paint(lambda P: np.maximum(np.abs(np.sin(np.arctan2(P[:, 2], P[:, 0]) * f + np.sin(P[:, 1] * y))) - l, P[:, 1] - ate), cor, soft=soft)
def verdes(T, a, b, c, novo, nerv, n=9, miolo=None):
    T.t[0] = pfolha(a, b, nerv, n, seed=1); T.t[1] = pfolha(b, c, nerv, n, seed=2); T.t[2] = pfolha(c, novo, nerv, n, seed=3); T.t[4] = pmiolo(*(miolo or (a, b)))
@arv
def mangueira():  # velha e larga: copa em guarda-sol, folha comprida que pende, ponteira nova cor de vinho
    T = Arvore('mangueira'); S = T.S; b = '7d5a40'; S.cap((0, -.3, 0), (.15, 2.9, 0), .66, b, rb=.5, k=0); raizes(S, 7, .36, .8, b, seed=2)
    for t in ((2.2, 4.9, .9), (-1.9, 4.9, 1.1), (.6, 5.2, -1.9), (-1.1, 5.6, -.8), (.7, 5.9, .9)): galho(S, [(.12, 2.5, 0), (t[0] * .45, 3.5, t[2] * .5), t], .4, .14, b)
    galho(S, [(.5, 3.0, -.3), (1.7, 3.55, -.8), (2.9, 3.75, -1.5)], .22, .13, b); casca(S, '5a3d2b', 8, 2.6, .14, 3.6); S.paint(lambda P: -.0 + .45 - np.sin(P[:, 0] * 5) * np.sin(P[:, 1] * 4) * np.sin(P[:, 2] * 5), '9db07a', soft=.2)
    for sx in (-.1, .1): S.torus((2.6 + sx * .8, 3.72, -1.38), .2, .05, 'e6d3a0', k=0, R=rotm(rz=np.pi / 2))
    p, n = surface_point(S, (0, 1.5, -9), (0, 0, 1)); [S.paint(lambda P, sx=sx: np.abs(d_ell(P, p + V(sx * .13, .06, 0), V(.17, .22, .3), rotm(rz=sx * .5))) - .03, 'f0cf9a') for sx in (1, -1)]
    verdes(T, '1c4a26', '2f7a34', '4f9c3c', '86c04e', 'b9d67a', 12); T.t[3] = pfolha('8c3a2c', 'd8643c', 'ffc08a', 12, seed=5); T.t[5] = pfruta('f2543a', 'a8c84a', 'ffc23c', 'ffe08a')
    B = [((0, 6.5, 0), (2.7, 1.9, 2.7)), ((2.4, 5.5, .9), (1.75, 1.35, 1.75)), ((-2.2, 5.6, 1.2), (1.8, 1.35, 1.75)), ((.7, 5.7, -2.3), (1.9, 1.35, 1.7)), ((-1.7, 5.8, -1.5), (1.6, 1.3, 1.6)), ((.9, 5.6, 2.3), (1.6, 1.25, 1.5))]
    for c, r in B: T.bola(c, np.array(r) * .74)
    for i, (p, N, j) in enumerate(T.pontos(B, 330)):
        if i % 14 == 5: T.tufo(p, N, 7, .8, .13, [3], abre=.8, cai=.3)
        else: T.ramo(p - N * .15, N, 5, 1.05, .19, T.cor_altura(p, N, 4.5, 8.2), cai=.35, larga=.5)
    for i, (p, N, j) in enumerate(T.pontos(B, 34, -.95)):
        if N[1] < .15: T.fruta(p + N * .18 + V(0, -.12, 0), [(0, .03), (.3, .035), (.36, .15), (.6, .23), (.85, .2), (1.02, .02)], 5, 6)
    return T
@arv
def jaqueira():  # jaca nasce no tronco: a árvore anda carregada feito pai de família
    T = Arvore('jaqueira'); S = T.S; b = '8c6c52'; galho(S, [(0, -.3, 0), (.18, 2.0, .05), (-.05, 4.2, 0), (.1, 6.4, 0)], .56, .24, b, k=.1); raizes(S, 6, .32, .7, b, seed=4)
    for t in ((1.7, 5.9, .7), (-1.6, 5.6, .9), (.3, 6.6, -1.6), (-.9, 7.4, -.5), (1.0, 7.7, .5)): galho(S, [(0, t[1] - 2.2, 0), (t[0] * .5, t[1] - 1.0, t[2] * .5), t], .26, .1, b)
    S.paint(lambda P: np.abs(((P[:, 1] * 1.4 + .3 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 3)) % 1) - .5) - .05, '6d513c', soft=.05); S.paint(lambda P: .7 - np.sin(P[:, 0] * 4 + 1) * np.sin(P[:, 1] * 3), 'c8c2a6', soft=.2)
    verdes(T, '17402a', '246a38', '3c8f44', '74b84c', 'cfe08a', 7); T.t[5] = pfruta('8f9e34', '6f8a34', 'c8a83c', '5d6a20', gomo=0); T.t[6] = pfruta('b4a63a', '7f9438', 'd9b848', '6a5a1c', seed=6)
    B = [((0, 8.0, 0), (1.9, 1.7, 1.9)), ((1.6, 6.7, .7), (1.5, 1.3, 1.5)), ((-1.5, 6.5, .9), (1.5, 1.3, 1.5)), ((.3, 6.8, -1.6), (1.5, 1.3, 1.4)), ((-.7, 9.2, -.2), (1.2, 1.1, 1.2)), ((.4, 6.3, 1.7), (1.3, 1.1, 1.2))]
    for c, r in B: T.bola(c, np.array(r) * .74)
    for p, N, j in T.pontos(B, 300): T.ramo(p - N * .12, N, 5, .78, .27, T.cor_altura(p, N, 5.2, 9.6), cai=.18, larga=.55)
    J = [(0, .06), (.1, .2), (.35, .36), (.7, .42), (1.05, .36), (1.28, .16), (1.32, .01)]
    for i, (a, y, q) in enumerate(((-1.5, 3.3, 1.0), (.5, 2.4, .85), (2.3, 3.9, .8), (-2.7, 1.9, .7), (3.6, 4.6, .72))):
        p, n = surface_point(S, (np.cos(a) * 4, y, np.sin(a) * 4), (-np.cos(a), 0, -np.sin(a))); S.cap(p, p + n * .3 + V(0, -.1, 0), .07, '5a7a34', k=.03); T.fruta(p + n * .34 * q + V(0, -.05, 0), [(h * q, r * q) for h, r in J], 5 + i % 2, 9)
    return T
@arv
def cajueiro():  # torto, esparramado, encosta o galho no chão e sai andando
    T = Arvore('cajueiro'); S = T.S; b = '9a8470'; galho(S, [(0, -.3, 0), (.5, 1.0, .1), (.2, 2.0, 0), (.6, 3.0, 0)], .5, .34, b); raizes(S, 5, .28, .6, b, seed=7)
    for q in ([(.2, 1.8, 0), (2.0, 2.5, .6), (3.4, 1.7, 1.0), (4.2, 2.6, 1.3)], [(.3, 2.2, 0), (-1.5, 3.0, .8), (-2.9, 3.4, 1.2)], [(.5, 2.8, 0), (.8, 3.9, -1.2), (1.2, 4.4, -2.2)], [(.6, 2.9, 0), (0, 4.0, .4), (-.6, 4.9, -.4)], [(.5, 2.4, 0), (1.2, 3.6, 1.6), (1.4, 4.0, 2.4)]): galho(S, q, .3, .12, b)
    S.paint(lambda P: .4 - np.sin(P[:, 0] * 6) * np.sin(P[:, 1] * 5) * np.sin(P[:, 2] * 6), 'c9bfa6', soft=.25); casca(S, '6f5c4b', 6, 3, .1, 5)
    verdes(T, '2a5a2c', '468a36', '74ae40', 'b2cf58', 'f0e49a', 8); T.t[3] = pfolha('b4603a', 'e6a04e', 'ffe0a0', 8, seed=5); T.t[5] = pfruta('ff4a2a', 'ffb02c', 'ff8a3a', gomo=0); T.t[6] = tira(lambda u, v: mix(hx('6a6a52'), hx('8f8a62'), v)); T.t[7] = pfruta('ffc62e', 'ffe37a', 'fff0a0', seed=4)
    B = [((3.7, 3.2, 1.2), (1.6, 1.0, 1.5)), ((-2.7, 4.0, 1.2), (1.7, 1.05, 1.5)), ((1.2, 4.9, -2.1), (1.7, 1.05, 1.5)), ((-.5, 5.5, -.3), (1.7, 1.1, 1.6)), ((1.4, 4.6, 2.3), (1.5, 1.0, 1.3)), ((1.3, 5.3, .3), (1.5, 1.0, 1.4)), ((-1.4, 4.7, -1.6), (1.3, .95, 1.2))]
    for c, r in B: T.bola(c, np.array(r) * .74)
    for i, (p, N, j) in enumerate(T.pontos(B, 330)): T.ramo(p - N * .1, N, 5, .66, .27, [3] if i % 19 == 3 else T.cor_altura(p, N, 2.6, 6.4), solta=.75, cai=.08, larga=.6)
    for i, (p, N, j) in enumerate(T.pontos(B, 40, -.95)):
        if N[1] < .2: q = p + N * .2 + V(0, -.1, 0); T.fruta(q, [(0, .02), (.2, .025), (.24, .13), (.45, .19), (.68, .15), (.72, .02)], 5 if i % 3 else 7, 6); T.fruta(q + V(.03, -.7, 0), [(0, .03), (.09, .09), (.2, .08), (.26, .01)], 6, 5, d=(.35, -1, 0))
    return T
@arv
def laranjeira():  # redondinha, copa fechada, lotada: laranja, flor branca
    T = Arvore('laranjeira'); S = T.S; b = '7a604a'; galho(S, [(0, -.25, 0), (.08, 1.2, 0), (0, 2.6, 0)], .3, .24, b); raizes(S, 5, .2, .4, b, .5, .8, 3)
    for t in ((1.2, 3.9, .4), (-1.1, 4.0, .6), (.2, 4.1, -1.2), (0, 4.6, .3)): galho(S, [(0, 2.3, 0), (t[0] * .4, 3.1, t[2] * .4), t], .18, .07, b)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .75) - .55 + .05 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 6), 0 * P[:, 0] - 1), 'f4efe2'); casca(S, '5a4636', 7, 4, .12, 4)
    verdes(T, '1a4c28', '2c7a34', '48a23c', '94cc4c', 'cfe88a', 6); T.t[5] = pfruta('ff8c1a', 'ffa82c', 'ffd05a', 'f07a10'); T.t[3] = tira(lambda u, v: mix(hx('ffffff'), hx('fff3c0'), 1 - v))
    B = [((0, 4.9, 0), (2.0, 1.85, 2.0)), ((1.1, 4.2, .6), (1.3, 1.2, 1.3)), ((-1.1, 4.3, .5), (1.3, 1.2, 1.3)), ((0, 4.2, -1.1), (1.35, 1.2, 1.25))]
    for c, r in B: T.bola(c, np.array(r) * .74)
    for i, (p, N, j) in enumerate(T.pontos(B, 330)):
        T.ramo(p - N * .1, N, 5, .58, .2, T.cor_altura(p, N, 3.0, 6.7), solta=.7, cai=.12, larga=.5)
        if i % 9 == 0: T.tufo(p + N * .3, N, 5, .17, .06, [3], abre=1.2, cai=0, fina=True)
    for i, (p, N, j) in enumerate(T.pontos(B, 54, -.9)): T.fruta(p + N * .16 + V(0, .1, 0), [(0, .03), (.03, .13), (.13, .22), (.25, .24), (.37, .19), (.46, .05), (.47, .01)], 5, 8)
    return T
@arv
def coqueiro():  # torto de tanto vento, cacho de coco no pescoço
    T = Arvore('coqueiro'); S = T.S; b = 'a08a6c'; pts = [(-.9, -.3, 0), (-.5, 1.6, .05), (.25, 4.0, .1), (.55, 6.6, 0), (.45, 9.2, 0)]; galho(S, pts, .36, .2, b, k=.05, m=5); S.ell((-.95, -.05, 0), (.62, .4, .6), b, k=.25)
    S.paint(lambda P: np.abs(((P[:, 1] * 2.3 + .16 * np.sin(np.arctan2(P[:, 2], P[:, 0] - P[:, 1] * .15) * 2)) % 1) - .5) - .07, '75603f', soft=.05)
    topo = V(.45, 9.25, 0); S.ell(topo, (.32, .4, .32), '7d8a3c', k=.1); g = T.g
    verdes(T, '2a6a34', '4c9a3a', '86bc42', 'c8d85a', 'f2ec9a', 3); T.t[3] = pfolha('a8823c', 'd9b45a', 'f2e0a0', 3, seed=5); T.t[5] = pfruta('6fae3a', '9cc84e', 'c8e06a'); T.t[6] = pfruta('b07a34', 'd6a04a', 'e8c070')
    for i in range(17):
        a = i * 2.39996; e = [.95, .55, .1, -.45][i % 4] + g.uniform(-.1, .1); L = 3.7 * g.uniform(.9, 1.08); h = V(np.cos(a), 0, np.sin(a)); seca = i % 4 == 3 and i > 8
        def R(t): return topo + h * L * (t * (1 - .12 * t)) * np.cos(e * .8) + V(0, L * (np.sin(e) * t - .62 * t * t * (1.1 if not seca else 1.35)), 0)
        n = 15
        for q in range(n):
            t = (q + .8) / n; p = R(t); d = U3(R(min(t + .05, 1.05)) - R(t - .03)); s = U3(np.cross(d, (0, 1, 0))); up = U3(np.cross(s, d)); l = L * .3 * np.sin(np.pi * (.12 + .84 * t)) ** .7
            for sx in (1, -1): T.folha(p, d * .62 + s * sx * .9 + up * -.12, up, l, .075, 3 if seca else (0 if e < 0 else 1 if q % 3 else 2), cai=.38, fora=up, dupla=True, fina=True, larga=.3)
        for q in range(6): t0, t1 = q / 6, (q + 1) / 6; p = R(t0); T.folha(p, R(t1) - p, (0, 1, 0), np.linalg.norm(R(t1) - p) * 1.06, .07 * (1 - t0 * .7), 3, cai=0, dupla=True, fina=True, larga=.5)
    for i in range(9): a = i * 2.4; p = topo + V(np.cos(a) * .38, -.12 - .16 * (i % 3), np.sin(a) * .38); T.fruta(p, [(0, .06), (.06, .2), (.24, .3), (.46, .27), (.62, .1), (.64, .01)], 5 if i % 4 else 6, 8, d=(np.cos(a) * .35, -1, np.sin(a) * .35))
    return T
@arv
def jabuticabeira():  # fruta preta grudada no tronco inteiro, da raiz ao galho fino
    T = Arvore('jabuticabeira'); S = T.S; b = 'b08a6c'; R = [[(0, -.2, 0), (.5, 1.2, .2), (1.0, 2.6, .4), (1.4, 4.2, .6)], [(0, -.2, 0), (-.4, 1.4, .3), (-1.0, 2.8, .5), (-1.3, 4.3, .8)], [(0, -.2, 0), (.1, 1.5, -.5), (.2, 2.9, -1.0), (.1, 4.4, -1.4)], [(0, .4, 0), (0, 2.4, 0), (-.2, 4.0, .1), (0, 5.0, 0)]]
    for q in R: galho(S, q, .24, .09, b, k=.14)
    raizes(S, 6, .16, .4, b, .4, .8, 5); S.paint(lambda P: .25 - np.sin(P[:, 0] * 7 + 1) * np.sin(P[:, 1] * 5) * np.sin(P[:, 2] * 7), 'e2c4a4', soft=.12); S.paint(lambda P: .75 - np.sin(P[:, 0] * 6 + 3) * np.sin(P[:, 1] * 6 + 1), '8c6448', soft=.1)
    verdes(T, '1f5230', '347e3c', '5aa846', 'e08a5a', 'd2ea9a', 5); T.t[5] = pfruta('1c0f2a', '3a2050', '8a78c0', seed=3); T.t[3] = tira(lambda u, v: mix(hx('ffffff'), hx('fff0d0'), 1 - v))
    from base4 import curva; g = T.g
    for q in R:
        c = curva(q, 6)
        for i in range(44):
            t = g.uniform(.05, .92) * (len(c) - 2); k = int(t); p = c[k] + (c[k + 1] - c[k]) * (t - k); a = g.uniform(0, 6.28); d = V(np.cos(a), g.uniform(-.3, .2), np.sin(a)); s, n = surface_point(S, p + d * 1.2, -d); r = g.uniform(.075, .115)
            if g.uniform() < .12: T.tufo(s, n, 5, .13, .035, [3], abre=.9, cai=0, fina=True); continue
            T.fruta(s - n * r * .25, [(0, r * .3), (r * .5, r * .9), (r * 1.1, r), (r * 1.8, r * .5), (r * 2, .004)], 5, 6, d=n)
    B = [((1.4, 4.8, .6), (1.35, 1.0, 1.3)), ((-1.3, 4.9, .8), (1.35, 1.0, 1.3)), ((.1, 5.0, -1.4), (1.35, 1.0, 1.25)), ((0, 5.8, 0), (1.5, 1.1, 1.5))]
    for c, r in B: T.bola(c, np.array(r) * .74)
    for p, N, j in T.pontos(B, 300): T.ramo(p - N * .08, N, 6, .5, .13, T.cor_altura(p, N, 3.8, 6.8), cai=.2, larga=.46)
    return T
if __name__ == '__main__':
    for nm in sys.argv[1:]: A[nm]().salva()

# Mata, igarapé, serra, freezer, panelão, sertão e milharal: python3 arvores2.py jatobao ...
from arvores1 import *
import props
def tronco(nome, *mudos):  # aproveita o tronco esculpido (com cara, raiz, preguiça) e tira a copa antiga
    velho = {m: getattr(props, m) for m in mudos}
    for m in mudos: setattr(props, m, lambda *a, **k: None)
    T = Arvore(nome); T.S = props.C[nome]()
    for m, f in velho.items(): setattr(props, m, f)
    return T
def miolo(T, B, q=.74): [T.bola(c, np.array(r) * q) for c, r in B]
def nuvem(T, B, n, L, w, m=5, lo=None, hi=None, sel=None, **k):
    lo = lo if lo is not None else min(c[1] - r[1] for c, r in B); hi = hi if hi is not None else max(c[1] + r[1] for c, r in B)
    for i, (p, N, j) in enumerate(T.pontos(B, n)): T.ramo(p - N * L * .15, N, m, L, w, (sel and sel(i, p, N)) or T.cor_altura(p, N, lo, hi), **k)
def pende(T, B, n, perfil, cel=5, lados=7, alt=.15, baixo=-.95, fora=.16, d=None):
    for i, (p, N, j) in enumerate(T.pontos(B, n, baixo)):
        if N[1] < alt: T.fruta(p + N * fora + V(0, -.1, 0), perfil, cel if np.isscalar(cel) else cel[i % len(cel)], lados, **({'d': d} if d else {}))
@arv
def jatobao():
    T = tronco('jatobao', 'copa'); verdes(T, '16402a', '256b38', '3f9244', '7fbe4c', 'c4e080', 5); T.t[5] = pfruta('6b3a22', '8a5230', 'b0744a', '4a2616'); T.t[6] = pfolha('5a8a34', 'a8c850', 'e6f0a0', 2, seed=8); T.t[7] = tira(lambda u, v: mix(hx('e23a5a'), hx('ffb03a'), v))
    B = [((np.cos(a) * L * 1.3, 8.5 + .3 * np.sin(a * 3), np.sin(a) * L * 1.3), (2.5, 1.55, 2.5)) for a, L in ((.4, 2.6), (2.3, 2.9), (4.1, 2.5), (5.4, 2.2), (3.2, 2.7), (1.3, 2.3))] + [((0, 9.9, 0), (3.0, 1.7, 3.0))]
    miolo(T, B, .76); nuvem(T, B, 420, 1.15, .36, cai=.22, larga=.5)
    pende(T, B, 46, [(0, .02), (.3, .03), (.36, .13), (.7, .19), (1.05, .13), (1.12, .01)], 5, 6)
    for a, y, r in ((.6, 5.9, 1.1), (2.5, 6.0, 1.15), (4.2, 5.8, 1.1)):  # bromélia morando no galho
        p = V(np.cos(a) * r, y, np.sin(a) * r)
        for i in range(9): b = i * 2.4; T.folha(p, V(np.cos(b), .9, np.sin(b)), (0, 1, 0), .8, .1, 6, cai=.4, dupla=True, fina=True)
        T.tufo(p + V(0, .15, 0), V(0, 1, 0), 5, .4, .1, [7], abre=.5, cai=0, dupla=True, fina=True)
    return T
@arv
def embauba():  # a preguiça continua lá em cima
    T = tronco('embauba', 'leafblade'); T.t[0] = pfolha('3c7a4a', '5fa05c', 'cfe0a8', 8, seed=1); T.t[1] = pfolha('5c9a58', '8cc070', 'eaf0c0', 8, seed=2); T.t[2] = pfolha('a8bcae', 'd4e2d4', 'f4faf0', 8, seed=3); T.t[5] = pfruta('d8483a', 'f08a4a')
    for i in range(7):  # raiz escora: a embaúba se apoia em pernas finas, como na beira do rio de verdade
        a = i / 7 * TAU + .3 * (i % 2); y = .75 + .3 * (i % 3); T.S.cap((np.cos(a) * .22, y, np.sin(a) * .22), (np.cos(a) * .72, y * .45, np.sin(a) * .72), .1, 'b9b4a4', rb=.085, k=.08); T.S.cap((np.cos(a) * .72, y * .45, np.sin(a) * .72), (np.cos(a) * 1.0, -.22, np.sin(a) * 1.0), .085, '9a907c', rb=.07, k=.06)
    tops = [(0, 6.6, .1)] + [(np.cos(a) * 1.5, y + 1.75, np.sin(a) * 1.5) for a, y in ((.5, 5.2), (2.6, 5.7), (4.5, 5.4))]
    for t, c in enumerate(tops):
        for i in range(7):
            a = i / 7 * TAU + t; q = .95 if i % 2 else .6; h = V(*c) + V(np.cos(a) * q, .2 + .4 * (i % 2), np.sin(a) * q); T.folha(c, h - V(*c), (0, 1, 0), np.linalg.norm(h - V(*c)), .035, 2, cai=0, dupla=True, fina=True)
            for j in range(9): b = j / 9 * TAU + a; T.folha(h, V(np.cos(b), .1, np.sin(b)), (0, 1, 0), .88 if j else .6, .19, i % 2, cai=.34, larga=.62, dobra=.2); T.folha(h - V(0, .02, 0), V(np.cos(b), .1, np.sin(b)), (0, -1, 0), .86 if j else .6, .19, 2, cai=.34, larga=.62, fina=True, fora=(np.cos(b), .5, np.sin(b)))
        for i in range(4): b = i * 1.57; T.fruta(V(*c) + V(np.cos(b) * .15, .1, np.sin(b) * .15), [(0, .04), (.1, .07), (.5, .06), (.58, .01)], 5, 5, d=(np.cos(b) * .6, -1, np.sin(b) * .6))
    return T
@arv
def cacaueiro():  # cacau amarelo, roxo e laranja nascendo do tronco; folha nova pendurada cor de cobre
    T = Arvore('cacaueiro'); S = T.S; b = '6e5644'; R = [[(0, -.25, 0), (.1, 1.4, 0), (.7, 2.8, .3), (1.4, 4.0, .6)], [(0, .6, 0), (-.3, 2.2, .1), (-1.1, 3.4, .5), (-1.6, 4.2, .4)], [(0, 1, 0), (.1, 2.6, -.4), (.1, 4.2, -1.3)]]
    for q in R: galho(S, q, .34, .13, b, k=.16)
    raizes(S, 5, .22, .4, b, .5, .9, 6); S.paint(lambda P: .35 - np.sin(P[:, 0] * 6) * np.sin(P[:, 1] * 4 + 1) * np.sin(P[:, 2] * 6), 'a4a88a', soft=.2); casca(S, '4e3a2c', 7, 3, .12, 5)
    verdes(T, '1d4a2c', '2f7436', '52a040', '8cc850', 'cfe890', 8); T.t[3] = pfolha('9c4a30', 'd88a5a', 'ffd0a0', 8, seed=5); T.t[5] = pfruta('ffb42a', 'ffd75a', 'fff09a', gomo=5); T.t[6] = pfruta('8c2f4c', 'b4505a', 'e08a7a', gomo=5); T.t[7] = pfruta('e8662a', 'f29a3a', 'ffd07a', gomo=5)
    from base4 import curva; J = [(0, .05), (.06, .12), (.22, .23), (.48, .27), (.76, .2), (.96, .08), (1.04, .01)]; n = 0
    for q in R:
        c = curva(q, 6)
        for t in (.22, .36, .5, .64, .78):
            i = int(t * (len(c) - 1)); a = n * 2.1; d = V(np.cos(a), 0, np.sin(a)); s, m = surface_point(S, c[i] + d * 1.3, -d); T.fruta(s + m * .16, J, 5 + n % 3, 8, d=m * .35 + V(0, -1, 0)); n += 1
    B = [((1.5, 4.6, .7), (1.6, 1.1, 1.5)), ((-1.7, 4.8, .5), (1.55, 1.1, 1.5)), ((.1, 4.8, -1.4), (1.6, 1.1, 1.4)), ((0, 5.5, .1), (1.7, 1.05, 1.6))]
    miolo(T, B); nuvem(T, B, 270, .95, .25, cai=.45, larga=.55, sel=lambda i, p, N: [3] if i % 9 == 4 else None); return T
def palma_leque(T, topo, d, L, cel):  # folha de buriti: leque redondo
    d = U3(d); h = topo + d * L; T.folha(topo, d, (0, 1, 0), L, .05, 3, cai=.05, dupla=True, fina=True); s = U3(np.cross(d, (0, 1, 0))); u = U3(np.cross(s, d))
    for i in range(15): a = (i - 7) / 7 * 2.35; T.folha(h, d * np.cos(a) + s * np.sin(a) + u * .12, u, 1.75 * (1 - .12 * abs(i - 7) / 7), .15, cel, cai=.35 + .2 * abs(np.sin(a)), dupla=True, fina=True, larga=.55, fora=u)
@arv
def buriti():  # palmeira de leque com o pé na água e cacho de escama vermelha
    T = Arvore('buriti'); S = T.S; b = '9c917e'; galho(S, [(0, -.3, 0), (.1, 3, 0), (0, 6, .05), (.05, 8.6, 0)], .42, .33, b, k=.05); raizes(S, 9, .1, .3, b, .3, .75, 1)
    S.paint(lambda P: np.abs(((P[:, 1] * 1.6) % 1) - .5) - .06, '71674f', soft=.05); topo = V(.05, 8.7, 0); S.ell(topo, (.4, .5, .4), '7a8a3c', k=.1)
    verdes(T, '2a6a3a', '3f8f40', '6cb448', 'b4d85a', 'eef0a0', 2); T.t[3] = pfolha('7a9a40', 'a8c060', 'd8e8a0', 1); T.t[4] = pfolha('8c6a3a', 'c49a56', 'e8cf90', 2); T.t[5] = pfruta('b4342a', 'd8603a', 'f09a5a', '6a1a1a')
    for i in range(26):
        a = i * 2.39996; e = [1.25, .8, .4, .05, -.4][i % 5]; palma_leque(T, topo, V(np.cos(a) * np.cos(e), np.sin(e), np.sin(a) * np.cos(e)), 1.9, [2, 1, 1, 0, 4 if i % 2 else 0][i % 5])
    for c in range(3):
        a = c * 2.1 + .5; d = V(np.cos(a), 0, np.sin(a)); p = topo + d * .4 + V(0, -.2, 0); T.folha(p, d * .7 + V(0, -.8, 0), d, 2.0, .05, 3, cai=.1, dupla=True, fina=True)
        for i in range(17): t = .25 + .75 * i / 16; q = p + (d * .7 + V(0, -.8, 0)) / 1.063 * 2.0 * t + V(np.cos(i * 2.4), 0, np.sin(i * 2.4)) * .17; T.fruta(q, [(0, .05), (.08, .14), (.2, .15), (.32, .07), (.34, .01)], 5, 5)
    return T
@arv
def acaizeiro():  # touceira de três, coroa fina e vassoura de açaí
    T = Arvore('acaizeiro'); S = T.S; g = T.g; verdes(T, '1f5e36', '2f8440', '56aa48', '9cd05c', 'e0f0a0', 2); T.t[3] = pfolha('6a8a3a', '9ab85a', 'd0e090', 1); T.t[5] = pfruta('2a1238', '4a2060', '8a6ab0'); T.t[6] = tira(lambda u, v: mix(hx('c04a3a'), hx('e08a4a'), v))
    for i in range(22):  # saia de raizinha vermelha que segura a touceira no barro
        a = i * 2.39996; r = .28 + .16 * (i % 3); c = V(.12 if i % 2 else -.05, 0, .2); S.cap(c + V(np.cos(a) * r * .75, .5 - .1 * (i % 3), np.sin(a) * r * .75), c + V(np.cos(a) * (r + .5), -.22, np.sin(a) * (r + .5)), .07, ['a8604a', '8c4c3c', 'b87a5c'][i % 3], rb=.045, k=.05)
    for x, z, h, b in ((0, 0, 8.2, .5), (.7, .3, 6.4, 1.0), (-.5, .5, 5.2, -.9)):
        topo = V(x + b, h, z); galho(S, [(x * .5, -.25, z * .5), (x * .8 + b * .2, h * .5, z), topo - V(0, .7, 0), topo], .2, .13, 'b9ab8f', k=.05); S.cap(topo - V(0, .8, 0), topo, .19, '7fae4a', rb=.15, k=.05)
        for i in range(11):
            a = i * 2.39996 + h; e = [1.0, .6, .15][i % 3]; H = V(np.cos(a), 0, np.sin(a)); L = 2.6
            def R(t): return topo + H * L * t * np.cos(e * .8) + V(0, L * (np.sin(e) * t - .62 * t * t), 0)
            for q in range(11):
                t = (q + 1) / 11; p = R(t); d = U3(R(t + .04) - R(t - .04)); s = U3(np.cross(d, (0, 1, 0))); up = U3(np.cross(s, d))
                for sx in (1, -1): T.folha(p, d * .5 + s * sx + V(0, -.35, 0), up, .85 * np.sin(np.pi * (.15 + .8 * t)) ** .7, .06, [2, 1, 0][i % 3], cai=.45, fora=up, dupla=True, fina=True, larga=.35)
            for q in range(4): T.folha(R(q / 4), R(q / 4 + .25) - R(q / 4), (0, 1, 0), np.linalg.norm(R(q / 4 + .25) - R(q / 4)) * 1.05, .05, 3, cai=0, dupla=True, fina=True)
        for c in range(2):
            a = c * 3.1 + h; p = topo + V(np.cos(a) * .15, -.75, np.sin(a) * .15)
            for i in range(7): d = U3(V(np.cos(a + (i - 3) * .22), -.75 - .1 * (i % 2), np.sin(a + (i - 3) * .22))); T.folha(p, d, (0, 1, 0), 1.0, .025, 6, cai=.2, dupla=True, fina=True); [T.fruta(p + d * (.3 + .14 * j) + V(g.uniform(-.04, .04), -.2 * (.3 + .14 * j) ** 2, 0), [(0, .03), (.07, .085), (.15, .005)], 5, 4) for j in range(6)]
    return T
@arv
def araucaria():  # candelabro de grimpa: folha dura em espiral, pinha do tamanho de uma cabeça
    T = Arvore('araucaria'); S = T.S; b = '7c6654'; galho(S, [(0, -.3, 0), (.08, 4, 0), (0, 7, 0), (0, 9.4, 0)], .52, .2, b, k=.05); raizes(S, 6, .2, .4, b, .5, 1.0, 2)
    S.paint(lambda P: np.maximum(np.abs((P[:, 1] + .1 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 5)) % .5 - .25) - .05, rad(P) - .75), '5c4838', soft=.05); S.paint(lambda P: .55 - np.sin(P[:, 0] * 5 + 1) * np.sin(P[:, 1] * 3) * np.sin(P[:, 2] * 5 + 1), 'a8b494', soft=.2)
    verdes(T, '1c4a34', '2c6a40', '478a4a', '84b45c', 'c4dc90', 1); T.t[5] = pfruta('8a5230', 'b87a40', 'd8a060', '5a3018', gomo=0)
    for t, (y, L, n) in enumerate(((5.7, 3.0, 7), (6.8, 3.2, 8), (7.9, 2.7, 7), (8.8, 1.9, 6), (9.4, .7, 4))):
        for i in range(n):
            a = i / n * TAU + t * .5; H = V(np.cos(a), 0, np.sin(a)); pts = [V(0, y, 0), H * L * .55 + V(0, y - .05, 0), H * L + V(0, y + .85, 0)]; galho(S, pts, .14, .07, '6a5444', k=.06, m=3); e = pts[2]
            for j in range(26):  # tufo na ponta, virado para cima feito taça
                b2 = j * 2.39996; r = np.sqrt((j + .5) / 26); d = U3(H * np.cos(b2) * r * 1.5 + np.cross(H, (0, 1, 0)) * np.sin(b2) * r * 1.5 + V(0, 1.15 - r, 0)); T.folha(e - V(0, .12, 0), d, U3(d + V(0, .6, 0)), .95 * (1.05 - .15 * r), .13, 0 if r > .8 else 1 if r > .45 else 2, cai=-.12, dupla=True, fina=True, larga=.4, fora=U3(d + V(0, 1, 0)))
            for j in range(9): p = pts[1] + (e - pts[1]) * (j / 9); s = U3(np.cross(H, (0, 1, 0))) * (1 if j % 2 else -1); T.folha(p, s + V(0, .4, 0) + H * .5, (0, 1, 0), .5, .09, j % 2, cai=0, dupla=True, fina=True)
            if (i + t) % 3 == 0 and t < 4: T.fruta(e + V(0, -.16, 0), [(0, .08), (.08, .24), (.26, .33), (.46, .26), (.58, .06), (.6, .01)], 5, 8)
    return T
@arv
def pessegueiro():  # metade flor, metade fruta: rosa por cima do verde
    T = Arvore('pessegueiro'); S = T.S; b = '6a4438'; galho(S, [(0, -.25, 0), (.3, 1.0, .1), (0, 2.2, 0)], .36, .28, b); raizes(S, 5, .2, .4, b, .4, .8, 9)
    E = [(2.0, 4.0, .6), (-1.9, 3.8, .9), (.4, 4.3, -1.9), (-.6, 5.0, -.2), (.9, 4.8, 1.6)]
    for t in E: galho(S, [(0, 2.0, 0), (t[0] * .55, 2.9, t[2] * .4), t], .22, .07, b)
    casca(S, '47291f', 5, 5, .12, 6); S.paint(lambda P: np.abs(((P[:, 1] * 3) % 1) - .5) - .05, 'a07a64', soft=.04)
    verdes(T, '2f6a34', '58a044', '8cc858', 'ffc4d8', 'fff0c0', 7); T.t[3] = tira(lambda u, v: mix(hx('ff7fae'), hx('ffe0ec'), v)); T.t[6] = tira(lambda u, v: mix(hx('f05a94'), hx('ffb8d4'), v)); T.t[4] = pmiolo('b04a78', 'f090b8'); T.t[5] = pfruta('ffa05a', 'ffc27a', 'ff5a5a')
    B = [((x * 1.02, y + .35, z * 1.02), (1.35, .95, 1.3)) for x, y, z in E]; miolo(T, B, .68)
    for i, (p, N, j) in enumerate(T.pontos(B, 300)):
        if i % 3 == 0: T.ramo(p - N * .08, N, 4, .62, .12, T.cor_altura(p, N, 3, 6), cai=.3, larga=.45)
        else: [T.tufo(p + T.g.normal(size=3) * .16, U3(N + T.g.normal(size=3) * .3), 5, .27, .11, [3, 6][(i + q) % 2:][:1], abre=1.1, cai=-.1, fina=True, larga=.6) for q in range(3)]
    pende(T, B, 40, [(0, .03), (.04, .12), (.14, .21), (.27, .22), (.38, .13), (.44, .01)], 5, 8, alt=.3); return T
@arv
def geladinheira():  # Freezer: árvore congelada que dá geladinho (sacolé) de todo sabor
    T = Arvore('geladinheira'); S = T.S; b = '9cc4e0'; galho(S, [(0, -.3, 0), (.2, 1.5, .1), (-.1, 3.0, 0)], .52, .36, b); raizes(S, 6, .26, .6, b, .6, 1.2, 4)
    E = [(2.5, 5.2, .8), (-2.4, 5.0, 1.2), (.6, 5.6, -2.3), (-1.2, 6.2, -.9), (1.2, 6.3, 1.4), (-.3, 6.9, .2)]
    for t in E: galho(S, [(0, 2.8, 0), (t[0] * .5, t[1] - 1.1, t[2] * .4), t], .28, .1, b)
    S.paint(lambda P: np.abs(np.sin(np.arctan2(P[:, 2], P[:, 0]) * 6 + P[:, 1] * 3)) - .16, '6a9cc8', soft=.1); S.paint(lambda P: .25 - S.normal(P)[:, 1], 'ffffff', soft=.3)
    T.t[0] = pfolha('7ab4dc', 'b4dcf4', 'ffffff', 5, borda='ffffff'); T.t[1] = pfolha('a0d0f0', 'd8f0fc', 'ffffff', 5, borda='ffffff', seed=2); T.t[2] = pfolha('d0ecfa', 'ffffff', 'e0f4ff', 5, seed=3); T.t[4] = pmiolo('e6f4fc', 'ffffff')
    def saco(c1, c2):  # saquinho cheio: cor viva, brilho e pontinha torcida
        f = lambda u, v: mix(mix(hx(c1), hx(c2), v), hx('ffffff'), np.clip((np.abs(u + .4) < .1) * .8 + (v > .88) * .9 + (v < .06) * .7, 0, 1)); return tira(f)
    T.t[5] = saco('ff3f7a', 'ff8fb8'); T.t[6] = saco('ffc21a', 'ffe678'); T.t[7] = saco('6cd04a', 'c0f08a'); T.t[3] = saco('8a4ae0', 'c89cff')
    B = [((x, y + .3, z), (1.45, .85, 1.4)) for x, y, z in E]; miolo(T, B, .72); nuvem(T, B, 270, .72, .2, cai=.1, larga=.5, solta=.8)
    for i, (p, N, j) in enumerate(T.pontos(B, 74, -.95)):
        if N[1] < .1:
            q = p + N * .1 + V(0, -.1, 0)
            if i % 3: T.fruta(q, [(0, .03), (.12, .025), (.2, .12), (.3, .15), (.95, .15), (1.08, .08), (1.12, .01)], [5, 6, 7, 3][i % 4], 7)
            else: T.fruta(q, [(0, .09), (.3, .055), (.8, .005)], 2, 5)
    return T
@arv
def loureiro():  # louro de verdade: coluna alta de folha escura, frutinha preta
    T = Arvore('loureiro'); S = T.S; b = '6a4a34'; galho(S, [(0, -.25, 0), (.2, 1.5, .1), (0, 3.4, 0), (.1, 6.4, 0)], .42, .14, b); raizes(S, 5, .22, .4, b, .5, .9, 3); casca(S, '4a3222', 7, 3, .14, 6)
    verdes(T, '24502c', '447a34', '6c9c40', 'b0c860', 'e6eca0', 7); T.t[5] = pfruta('241c30', '40324e', '8a7ca0'); T.t[3] = tira(lambda u, v: mix(hx('fff6c0'), hx('ffe48a'), v))
    B = [((0, 3.4, 0), (1.5, 1.2, 1.5)), ((.1, 4.7, 0), (1.45, 1.3, 1.45)), ((0, 6.0, 0), (1.15, 1.2, 1.15)), ((.05, 7.2, 0), (.7, 1.0, .7))]
    miolo(T, B); nuvem(T, B, 290, .8, .21, cai=.12, larga=.5, solta=.95)
    for i, (p, N, j) in enumerate(T.pontos(B, 60)): T.fruta(p + N * .3, [(0, .04), (.05, .1), (.14, .09), (.2, .01)], 5, 5) if i % 2 else T.tufo(p + N * .35, N, 5, .16, .06, [3], fina=True)
    return T
@arv
def coxinheira():  # Panelão: pé de coxinha. Tronco de massa trançada, folha de alface, coxinha no ponto
    T = Arvore('coxinheira'); S = T.S; b = 'e0a85a'
    for s in range(3): galho(S, [(np.cos(s * 2.1 + y * 1.9) * .3 * (1.3 - y * .16), y - .25, np.sin(s * 2.1 + y * 1.9) * .3 * (1.3 - y * .16)) for y in np.arange(0, 3.8, .5)], .32, .22, b, k=.04, m=3)
    raizes(S, 6, .24, .4, b, .4, .9, 8); E = [(1.9, 4.6, .6), (-1.8, 4.5, .9), (.3, 4.8, -1.8), (0, 5.6, .2)]
    for t in E: galho(S, [(0, 2.9, 0), (t[0] * .5, 3.6, t[2] * .5), t], .24, .1, b)
    S.paint(lambda P: .3 - np.sin(P[:, 0] * 9) * np.sin(P[:, 1] * 8) * np.sin(P[:, 2] * 9), 'c07a30', soft=.25); S.paint(lambda P: .6 - np.sin(P[:, 0] * 23) * np.sin(P[:, 1] * 21) * np.sin(P[:, 2] * 22), 'f6d494', soft=.1)
    verdes(T, '3f8a30', '6cb83c', 'a0d84c', 'd4f07a', 'f4ffd0', 6); T.t[5] = pfruta('d88a2c', 'f0b050', 'ffd890', 'a85e18', seed=9); T.t[6] = pfruta('c87424', 'e8a040', 'ffcf80', '8c4c14', seed=11)
    B = [((x, y + .45, z), (1.45, 1.05, 1.4)) for x, y, z in E]; miolo(T, B, .72); nuvem(T, B, 270, .7, .34, cai=-.12, larga=.62, solta=.95, dobra=.7)
    pende(T, B, 58, [(0, .02), (.14, .025), (.22, .07), (.42, .16), (.62, .28), (.78, .3), (.9, .2), (.95, .01)], [5, 6], 8, alt=.2, fora=.22); return T
@arv
def umbuzeiro():  # guarda-chuva do sertão: baixo, largo, raiz de batata que guarda água
    T = Arvore('umbuzeiro'); S = T.S; b = '8c7c6c'; S.cap((0, -.3, 0), (0, 1.5, 0), .75, b, rb=.6, k=0); raizes(S, 6, .4, .8, b, .5, 1.7, 3); [S.ell((np.cos(a) * 1.55, .05, np.sin(a) * 1.55), (.5, .36, .42), 'a08c74', k=.2) for a in (.4, 2.4, 4.6)]
    E = [(np.cos(a) * r, y, np.sin(a) * r) for a, r, y in ((.2, 3.4, 3.7), (1.2, 3.0, 4.0), (2.2, 3.5, 3.6), (3.3, 3.2, 3.9), (4.3, 3.4, 3.6), (5.3, 3.2, 4.0), (0, 0, 4.7))]
    for t in E: galho(S, [(t[0] * .06, 1.3, t[2] * .06), (t[0] * .5, 2.3 + .2 * np.sin(t[0] * 3), t[2] * .4), (t[0] * .75, 3.3, t[2] * .85), t], .34, .1, b)
    S.paint(lambda P: .3 - np.sin(P[:, 0] * 4 + 2) * np.sin(P[:, 1] * 5) * np.sin(P[:, 2] * 4), 'c4b8a4', soft=.25); casca(S, '64564a', 9, 3, .12, 5)
    verdes(T, '4a7a30', '74a83c', 'a4cc4c', 'd8e878', 'f6f6b8', 4); T.t[5] = pfruta('b8cc4a', 'dce878', 'f8f8b0'); T.t[6] = pfruta('e0c040', 'f0dc70', 'fff4b0'); T.t[3] = tira(lambda u, v: mix(hx('ffffff'), hx('f4ffd8'), v))
    B = [((x * 1.0, y + .35, z * 1.0), (1.75, .75, 1.75)) for x, y, z in E]; miolo(T, B, .7); nuvem(T, B, 420, .6, .16, m=6, cai=.15, larga=.5)
    pende(T, B, 80, [(0, .02), (.12, .025), (.16, .1), (.28, .16), (.42, .13), (.5, .01)], [5, 5, 6], 6, alt=.1); return T
@arv
def abacateiro():
    T = Arvore('abacateiro'); S = T.S; b = '75604c'; galho(S, [(0, -.3, 0), (-.2, 1.8, .1), (.15, 3.6, 0), (0, 5.8, 0)], .5, .24, b); raizes(S, 6, .28, .6, b, seed=11)
    E = [(1.9, 5.2, .7), (-1.9, 5.4, .8), (.3, 5.6, -1.9), (.5, 7.0, .8), (-.8, 7.2, -.5)]
    for t in E: galho(S, [(0, t[1] - 2.4, 0), (t[0] * .5, t[1] - 1.2, t[2] * .5), t], .27, .1, b)
    casca(S, '54402f', 8, 2.2, .14, 6); S.paint(lambda P: .5 - np.sin(P[:, 0] * 4) * np.sin(P[:, 1] * 3 + 2) * np.sin(P[:, 2] * 4), 'a4b88a', soft=.2)
    verdes(T, '1c5230', '30803a', '5aa846', 'a0d058', 'd8ee98', 8); T.t[3] = pfolha('b86a3a', 'e0a868', 'ffe0b0', 8); T.t[5] = pfruta('3c7a2c', '6cac3c', 'a4d060', '2a5a1c', seed=12); T.t[6] = pfruta('4a2c3c', '6a4a4c', '9a7a70', '2c1a24', seed=13)
    B = [((x, y + .4, z), (1.65, 1.2, 1.6)) for x, y, z in E]; miolo(T, B); nuvem(T, B, 300, .92, .25, cai=.28, larga=.52, sel=lambda i, p, N: [3] if i % 21 == 7 else None)
    pende(T, B, 44, [(0, .03), (.24, .035), (.3, .1), (.52, .17), (.8, .29), (1.0, .28), (1.16, .15), (1.2, .01)], [5, 5, 6], 8, alt=.2); return T
@arv
def pipoqueira():  # Milharal: no calor o milho estourou no pé e virou copa
    T = Arvore('pipoqueira'); S = T.S; b = '8a9a4c'; galho(S, [(0, -.3, 0), (.15, 1.6, 0), (-.1, 3.4, .1), (0, 5.0, 0)], .4, .2, b, k=.05); raizes(S, 9, .12, .3, 'a08a54', .6, 1.0, 5)
    S.paint(lambda P: np.maximum(np.abs(((P[:, 1] * .9) % 1) - .5) - .06, rad(P) - .7), 'd8c878', soft=.05); E = [(1.7, 5.0, .6), (-1.7, 4.8, .8), (.3, 5.2, -1.7), (0, 6.3, .1)]
    for t in E: galho(S, [(0, 3.2, 0), (t[0] * .5, 4.0, t[2] * .5), t], .2, .09, b)
    T.t[0] = pfolha('3f7a34', '6cb044', 'c8e890', 1); T.t[1] = pfolha('5a9a3c', '94cc54', 'e8f8b0', 1); g = np.random.default_rng(3); bl = g.uniform([-1, 0], [1, 1], (26, 2))
    def pip(u, v): d = np.min([np.hypot((u - x) * .7, (v - y) * 1.6) for x, y in bl], 0); return mix(mix(hx('fff8e4'), hx('ffe08a'), np.clip(1.2 - d * 7, 0, 1) * .7), hx('f2c65a'), np.clip((d - .17) / .1, 0, 1) * .8)
    T.t[4] = tira(pip); T.t[5] = tira(lambda u, v: mix(hx('fffaec'), hx('f0b840'), np.clip(np.abs(1 - v * 1.6) * 1.1 - .35, 0, 1))); T.t[6] = pfruta('ffc62a', 'ffe06a', 'fff4b0', 'd8921a'); T.t[3] = tira(lambda u, v: mix(hx('fffdf6'), hx('f8d468'), np.clip(v * 1.4 - .7, 0, 1)))
    B = [((x, y + .4, z), (1.35, 1.05, 1.3)) for x, y, z in E]; miolo(T, B, .86)
    for i, (p, N, j) in enumerate(T.pontos(B, 160, -.95)):
        r = T.g.uniform(.24, .4); t = U3(np.cross(N, (.3, 1, .2))); q = np.cross(N, t); p = p - N * .05
        for a in range(3): c = p + (t * np.cos(a * 2.1 + i) + q * np.sin(a * 2.1 + i)) * r * .62; T.fruta(c - N * r * .5, [(0, r * .55), (r * .45, r * .9), (r * 1.0, r * .74), (r * 1.38, .01)], 5 if a else 3, 5, d=N + (c - p) * 1.6)
    for i in range(13):
        y = .9 + i * .28; a = i * 2.4; H = V(np.cos(a), 0, np.sin(a)); L = 1.7
        for q in range(4): f = lambda t: V(0, y, 0) + H * L * t * .8 + V(0, L * (.75 * t - .95 * t * t), 0); T.folha(f(q / 4), f(q / 4 + .25) - f(q / 4), (0, 1, 0), np.linalg.norm(f(q / 4 + .25) - f(q / 4)) * 1.25, .2 * (1 - q * .2), i % 2, cai=0, dupla=True, larga=.5)
        if i % 4 == 1: T.fruta(V(0, y, 0) + H * .25, [(0, .1), (.15, .19), (.6, .17), (.85, .06), (.88, .01)], 6, 7, d=H + V(0, 1.4, 0))
    return T
def _ipeflor(nome, cs, seed):  # floresce pelado: só flor, nenhuma folha, e tapete no chão
    T = Arvore(nome); S = T.S; b = '7d6350'; galho(S, [(0, -.25, 0), (.25, 1.5, .1), (-.1, 3.0, -.1), (.1, 4.2, 0)], .4, .24, b); raizes(S, 5, .22, .4, b, .5, .9, seed)
    E = [(1.9, 5.6, .7), (-1.8, 5.7, .8), (.5, 6.1, -1.8), (-.8, 7.0, -.4), (1.1, 6.8, 1.1), (-.2, 6.0, 1.9)]
    for t in E: galho(S, [(0, 3.8, 0), (t[0] * .45, 4.7, t[2] * .4), t], .22, .07, b)
    S.paint(lambda P: np.abs(np.sin(P[:, 1] * 5 + P[:, 0] * 2)) - .1, '5f4838', soft=.06)
    T.t[0] = pfolha(cs[0], cs[1], cs[3], 3); T.t[1] = pfolha(cs[1], cs[2], cs[3], 3, seed=2); T.t[2] = pfolha(cs[2], cs[3], 'ffffff', 3, seed=3); T.t[4] = pmiolo(cs[0], cs[1])
    B = [((x, y + .25, z), (1.4, 1.0, 1.35)) for x, y, z in E]; miolo(T, B, .7)
    for i, (p, N, j) in enumerate(T.pontos(B, 330)): T.tufo(p + T.g.normal(size=3) * .08, U3(N + T.g.normal(size=3) * .25), 5, .44, .19, T.cor_altura(p, N, 4.6, 8), abre=1.0, cai=-.15, fina=True, larga=.62); T.tufo(p + U3(T.g.normal(size=3)) * .3, N, 5, .34, .15, T.cor_altura(p, N, 4.6, 8), abre=1.0, cai=-.1, fina=True, larga=.62)
    for i in range(80): a, q = T.g.uniform(0, 6.283), 3.3 * np.sqrt(T.g.uniform(.04, 1)); T.folha((np.cos(a) * q, .16, np.sin(a) * q), (np.cos(i), .12, np.sin(i)), (0, 1, 0), .34, .13, 1 + i % 2, cai=0, fina=True, larga=.6)
    return T
@arv
def ipeamarelo(): return _ipeflor('ipeamarelo', ('d8920a', 'f8bc18', 'ffdc4a', 'fff2a0'), 2)
@arv
def iperoxo(): return _ipeflor('iperoxo', ('8a3a9c', 'b95cc8', 'dc92e6', 'f8d4fa'), 6)
def folhao(T, p, H, L, w, e, cel, n=6, cai=.75, rasga=True):  # folha de bananeira: talo e lâmina em gomos rasgados pelo vento
    s = U3(np.cross(H, (0, 1, 0)))
    f = lambda t: p + H * L * t * np.cos(e) + V(0, L * (np.sin(e) * t - cai * t * t), 0)
    for q in range(n):
        t0, t1 = .1 + .9 * q / n, .1 + .9 * (q + 1) / n; W = lambda t: w * np.sin(np.pi * min(1, .1 + .86 * t)) ** .6; a, b = f(t0), f(t1); d = U3(b - a); up = U3(np.cross(s, d))
        for sx in (1, -1):
            c = T.g.uniform(.0, .16) if rasga else 0; o = lambda P, t, k: P + s * sx * W(t) + up * W(t) * (.32 - k) + d * L * .05
            vs = [a, b, o(b, t1 - .06, c), o(a, t0, c * .6)]; uv = [T._uv(cel, .5, t0), T._uv(cel, .5, t1), T._uv(cel, .5 + sx * .5, t1), T._uv(cel, .5 + sx * .5, t0)]; N = np.array([U3(up + s * sx * -.2)] * 4)
            F = np.array([[0, 1, 2], [0, 2, 3]]); nf = np.cross(np.array(vs[1]) - vs[0], np.array(vs[2]) - vs[0]); F = F if np.dot(nf, up) > 0 else F[:, ::-1]; T._add(vs, F, N, uv); T._add(vs, F[:, ::-1], N * np.array([1, .2, 1]), uv)
@arv
def bananeira():
    T = Arvore('bananeira'); S = T.S; b = '9ab464'; galho(S, [(0, -.25, 0), (.12, 1.8, 0), (0, 3.6, .1), (.15, 5.2, .1)], .52, .3, b, k=.03); S.cap((.95, -.2, .7), (1.1, 1.9, .8), .27, 'a4c06a', rb=.15, k=.1); S.cap((-.8, -.2, .8), (-.95, 1.0, 1.0), .2, 'b0cc74', rb=.1, k=.1)
    S.paint(lambda P: np.abs(np.sin(np.arctan2(P[:, 2], P[:, 0]) * 2.5 + P[:, 1] * 1.3)) - .1, '748a44', soft=.12); S.paint(lambda P: .3 - np.sin(P[:, 0] * 5) * np.sin(P[:, 1] * 2.4) * np.sin(P[:, 2] * 6), '8c6a44', soft=.25)
    verdes(T, '2f7a34', '4ca43c', '7cc44a', 'c0e464', 'f0f8b0', 14); T.t[0] = pfolha('2f7a34', '4ca43c', 'c8e484', 16, borda='b08a3c', largura=.09); T.t[1] = pfolha('48983a', '78c24a', 'e0f0a0', 16, largura=.09, seed=2); T.t[3] = pfolha('9c7a3c', 'c8a458', 'e8d494', 14, largura=.09); T.t[5] = pfruta('ffcf2e', 'c8d84a', 'fff08a', gomo=3); T.t[6] = pfruta('8c2f54', 'b85070', 'e08a98', gomo=2)
    top = V(.15, 5.2, .1)
    for i in range(10): a = i * 2.39996; e = [1.15, .8, .45][i % 3]; folhao(T, top, V(np.cos(a), 0, np.sin(a)), 3.9 if i % 3 else 3.4, .62, e, i % 2, cai=.78)
    for i in range(3): a = i * 2.1 + .4; folhao(T, top - V(0, .2, 0), V(np.cos(a), 0, np.sin(a)), 2.4, .4, -.5, 3, cai=.7)
    for i in range(4): a = i * 1.6; folhao(T, V(1.1, 1.85, .8), V(np.cos(a), 0, np.sin(a)), 1.7, .3, .95, 1, n=4)
    S.cap((.3, 5.0, -.2), (.75, 4.3, -1.0), .11, '8aa450', k=.05); S.cap((.75, 4.3, -1.0), (.78, 2.1, -1.1), .08, '8aa450', k=.03)
    for k in range(4):
        for i in range(8): a = i / 8 * TAU + k * .4; T.fruta((.76 + np.cos(a) * .14, 3.95 - k * .4, -1.05 + np.sin(a) * .14), [(0, .03), (.1, .075), (.34, .095), (.52, .06), (.58, .015)], 5, 5, d=(np.cos(a), .85, np.sin(a)))
    T.fruta((.78, 2.15, -1.1), [(0, .08), (.14, .19), (.4, .2), (.66, .08), (.74, .01)], 6, 8); return T
@arv
def samambaiacu():
    T = tronco('samambaiacu'); T.S = Sculpt('samambaiacu'); S = T.S; b = '5a4030'; galho(S, [(0, -.25, 0), (.18, 1.4, .05), (0, 2.9, 0)], .44, .3, b); raizes(S, 7, .14, .3, b, .3, .7, 3); S.paint(lambda P: np.abs(np.sin(np.arctan2(P[:, 2], P[:, 0]) * 6 + P[:, 1] * 9)) - .25, '7c5a40', soft=.1)
    verdes(T, '2a6a34', '44943c', '74bc4a', 'b4e064', 'e8f8a8', 6); T.t[3] = pfolha('8a5a34', 'b0804a', 'd8b070', 5); top = V(0, 2.9, 0)
    for i in range(15):
        a = i * 2.39996; e = [1.1, .7, .35][i % 3]; H = V(np.cos(a), 0, np.sin(a)); L = 3.0; seca = i > 12
        R = lambda t: top + H * L * t * np.cos(e * .7) + V(0, L * ((np.sin(e) if not seca else -.35) * t - .68 * t * t), 0)
        for q in range(13):
            t = (q + .7) / 13; p = R(t); d = U3(R(t + .04) - R(t - .04)); s = U3(np.cross(d, (0, 1, 0))); up = U3(np.cross(s, d))
            for sx in (1, -1): T.folha(p, d * .35 + s * sx, up, .78 * np.sin(np.pi * min(1, .16 + .8 * t)) ** .8, .115, 3 if seca else [2, 1, 0][i % 3], cai=.3, fora=up, dupla=True, fina=True, larga=.35)
    for i in range(5): a = i * 1.3; S.cap((np.cos(a) * .15, 2.8, np.sin(a) * .15), (np.cos(a) * .32, 3.5, np.sin(a) * .32), .07, 'a4cc5c', rb=.05, k=.03); S.torus((np.cos(a) * .42, 3.62, np.sin(a) * .42), .15, .06, 'b4dc68', k=.03, R=rotm(rx=1.57, ry=-a))
    return T
if __name__ == '__main__':
    for nm in sys.argv[1:]: A[nm]().salva()

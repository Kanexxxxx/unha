# Leva 6 — bichos das regiões que tinham pouca gente própria: feira, milharal, freezer, sertão, panelão, igarapé, serra. Uso: python3 chars6.py nomes...
from base4 import *
from chars5 import rosto, bochecha
def pele(S, c):  # puxa um ponto para a superfície
    c = V(*c)
    for _ in range(4): c = c - S.normal(c[None])[0] * S.sdf(c[None])[0]
    return c
def pe3(S, x, z, cor, r=.17, y=.14, L=.5):  # pé de três dedos
    for q in (-1, 0, 1): S.cap((x, y, z), (x + q * .26, y - .02, z - L + abs(q) * .1), r, cor, rb=r * .7, k=.06)

@reg
def pintolixo():  # feliz que nem pinto no lixo
    S = Sculpt('pintolixo'); a = 'ffd23a'; m = '8fa3a8'; e = '5d7278'
    S.cyl((0, 1.55, 0), 1.42, 2.3, m, rad=.1, k=0); S.carve(lambda P: d_cyl(P, V(0, 2.4, 0), 1.24, 1.2, .1), '3a474c', k=.03)
    for y in (.95, 1.65, 2.2): S.torus((0, y, 0), 1.42, .07, 'a9bcc0', k=.05)
    S.torus((0, 2.7, 0), 1.4, .13, 'b9cacd', k=.04)
    S.carve(lambda P: d_ell(P, V(1.25, 1.3, -1.05), V(.5, .45, .4)), e, k=.3)  # amassado
    for sx in (1, -1): S.torus((sx * 1.55, 1.95, 0), .3, .08, e, k=.03, R=rotm(rx=np.pi / 2)); seg(S, [(sx * .55, .45, -.1), (sx * .58, .2, -.2)], .13, .13, 'f08a24', k=.03); pe3(S, sx * .58, -.35, 'f08a24')
    S.ell((0, 3.0, .05), (1.12, .95, 1.05), a, k=.0); S.ell((0, 3.75, -.12), (1.22, 1.1, 1.08), a, k=.25)
    [cone(S, (x, 4.45, -1.0), (x * 2.4, 4.3 - abs(x) * .3, -1.62), .13, a, rb=.05, k=.06) for x in (-.22, 0, .22)]  # franja que escapa por baixo da tampa
    for sx in (1, -1): S.ell((sx * 1.25, 2.95, -.35), (.55, .3, .42), 'ffc21e', k=.08, R=rotm(rz=-sx * .5)); [S.cap((sx * 1.4, 2.95, -.6 + q * .22), (sx * 1.78, 2.72, -.72 + q * .26), .13, 'ffc21e', rb=.07, k=.05) for q in (0, 1)]
    rosto(S, 3.95, .48, .92, '3a78d8', browUp=.06); bochecha(S, 3.42, .82, .36, 'ff9a3a')
    S.add(lambda P: d_cone(P, V(0, 3.58, -1.1), V(0, 3.5, -1.62), .3, .07), 'f08a24', .03); S.carve(lambda P: d_ell(P, V(0, 3.3, -1.5), V(.24, .07, .42)), '8a3a1a', k=.03); S.add(lambda P: d_cone(P, V(0, 3.28, -1.08), V(0, 3.12, -1.46), .2, .06), 'e07818', .03)
    # casca de banana pendurada na borda e espinha de peixe saindo da lata
    for i, (x, z, y) in enumerate(((-1.05, -1.2, 1.6), (-.62, -1.55, 1.75), (-1.45, -.85, 1.95))): seg(S, curva([(-.92, 2.85, -.98), ((x - .92) / 2 - .06, 2.75, (z - .98) / 2 - .2), (x, y, z - .05)], 4), .2, .1, 'ffe04a' if i != 1 else 'fff0b0', k=.05)
    S.cap((-.92, 2.85, -.98), (-.86, 3.12, -.9), .12, '7a5a1e', k=.03)
    q = curva([(1.0, 2.5, .35), (1.45, 3.3, .3), (1.6, 4.1, .1)], 5); seg(S, q, .07, .06, 'f4f0e4', k=.02)
    for i in range(3, 9, 2): c = q[i]; S.cap(c + V(-.32, .1, 0), c + V(.32, -.02, 0), .055, 'f4f0e4', k=.02)
    S.add(lambda P: d_cone(P, V(1.62, 4.2, .08), V(1.7, 4.62, .02), .28, .1), 'f4f0e4', .04); S.paint(lambda P: np.linalg.norm(P - V(1.6, 4.35, -.2), axis=1) - .1, INK)
    S.cap((1.42, 2.55, .4), (1.05, 2.35, .4), .08, 'f4f0e4', k=.02)
    T = Sculpt('pintolixo__Tampa')  # a tampa da lata virou chapéu
    R = rotm(rz=-.22, rx=.12); T.cyl((.12, 4.74, .05), 1.32, .14, 'a9bcc0', rad=.06, k=0, R=R); T.ell((.14, 4.78, .05), (1.0, .3, 1.0), m, k=.06, R=R); T.torus((.12, 4.72, .05), 1.3, .08, 'c9d8da', k=.03, R=R); T.torus((.2, 5.08, .05), .24, .07, e, k=.02, R=R @ rotm(rx=np.pi / 2))
    return {'body': S, 'Tampa': T}

@reg
def barata():  # a barata de capacete: tem trauma de chinelo
    S = Sculpt('barata'); f = '8a4520'; b = 'd99a58'
    S.ell((0, 1.95, .15), (1.02, 1.55, .78), f, k=0); S.ell((0, 1.95, -.2), (.76, 1.3, .58), b, k=.1); S.ell((0, 3.7, -.1), (1.22, 1.0, 1.05), 'a85c2c', k=.22); S.ell((0, 3.4, -.55), (.98, .62, .68), 'c98048', k=.12)
    for i in range(5): S.paint(lambda P, y=2.75 - i * .42: np.maximum(np.abs(P[:, 1] - y - .12 * P[:, 0] ** 2) - .035, P[:, 2] + .1), 'a8622e')
    # capacete coquinho, com faixa e fivela
    S.add(lambda P: np.maximum(d_ell(P, V(0, 4.0, .02), V(1.42, 1.18, 1.3)), 4.3 - P[:, 1] + .2 * P[:, 2]), 'd8322e', .02); S.torus((0, 4.3, .02), 1.36, .12, 'b0221e', k=.03, R=rotm(rx=-.2)); S.ell((0, 4.06, -1.42), (.92, .11, .5), 'b0221e', k=.09, R=rotm(rx=-.1))
    S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .2, 4.4 - P[:, 1] + .2 * P[:, 2]), 'ffd84a'); S.paint(lambda P: np.maximum(np.abs(np.abs(P[:, 0]) - .3) - .035, 4.4 - P[:, 1] + .2 * P[:, 2]), 'fff4d8')
    p = pele(S, (.95, 4.6, -.75)); [S.paint(lambda P, a=a, p=p: d_cap(P, p + V(np.cos(a), np.sin(a), 0) * .06, p + V(np.cos(a), np.sin(a), .25) * .26, .045), '5a1410') for a in (.3, 1.6, 2.7, 3.9, 5.2)]  # marca de chinelada
    for sx in (1, -1): seg(S, [(sx * 1.24, 4.2, -.1), (sx * 1.02, 3.0, -.42), (sx * .3, 2.72, -.72)], .07, .07, '2a2028', k=.02)
    S.rbox((0, 2.72, -.78), (.2, .13, .08), .04, 'e8c24a', k=.02)
    rosto(S, 3.62, .47, .92, 'e08a1e', browUp=.02); p, n = Fz(S, 0, 3.1); mouth_open(S, p, n, .5, .3)
    for sx in (1, -1):
        seg(S, curva([(sx * .45, 4.95, -.5), (sx * .75, 5.7, -.9), (sx * 1.35, 6.05, -.8), (sx * 1.9, 5.75, -.5)], 5), .1, .05, '6a3216', k=.03)
        seg(S, curva([(sx * .85, 2.75, -.1), (sx * 1.6, 2.55, -.3), (sx * 1.7, 3.2, -.65)], 4), .15, .11, '6a3216', k=.05); S.ell((sx * 1.7, 3.28, -.68), (.17, .19, .17), '6a3216', k=.04)
        seg(S, curva([(sx * .9, 1.95, -.1), (sx * 1.5, 1.6, -.35), (sx * .95, 1.45, -.85)], 4), .15, .11, '6a3216', k=.05); S.ell((sx * .88, 1.45, -.88), (.16, .16, .16), '6a3216', k=.04)
        seg(S, [(sx * .5, .75, .05), (sx * .62, .25, -.05)], .2, .17, '6a3216', k=.08); S.ell((sx * .64, .17, -.3), (.27, .17, .42), '4a2010', k=.05)
        for z in (.15, .0): cone(S, (sx * 1.35, 2.62 - z, -.2), (sx * 1.5, 2.95 - z * .5, -.05), .05, '6a3216', k=.02)
    D = {'body': S}
    for sx, L in ((1, 'L'), (-1, 'R')):
        W = Sculpt('barata__Wing' + L); W.ell((sx * .62, 1.75, .98), (.72, 1.5, .13), 'e0913a', k=0, R=rotm(rz=sx * .13, rx=-.1)); W.ell((sx * .45, 2.7, .95), (.5, .45, .16), 'a85c2c', k=.15)
        for a in (-.32, -.12, .1, .32): W.paint(lambda P, a=a, sx=sx: np.abs((P[:, 0] - sx * .5) - (P[:, 1] - 3.0) * -np.tan(a) * .9) - .028, 'a85c1e')
        W.paint(lambda P, sx=sx: -d_ell(P, V(sx * .62, 1.75, .98), V(.62, 1.38, .5), rotm(rz=sx * .13, rx=-.1)), 'f7c070', soft=.08); D['Wing' + L] = W
    return D

@reg
def ursoisopor():  # urso-polar que é a própria caixa de isopor da praia; a cabeça é a tampa
    S = Sculpt('ursoisopor'); w = 'f4f7f8'; g = 'cfdfe8'
    S.rbox((0, 1.75, .1), (1.62, 1.2, 1.25), .16, w, k=0); S.carve(lambda P: d_rbox(P, V(0, 2.5, .1), V(1.38, .75, 1.0), .1), 'a8ccdc', k=.02); S.rbox((0, 2.72, .1), (1.7, .14, 1.33), .06, g, k=.03); S.carve(lambda P: d_rbox(P, V(0, 2.72, .1), V(1.38, .3, 1.0), .1), 'a8ccdc', k=.02)
    r = np.random.default_rng(5)  # grão do isopor
    for i in range(150): c = V(r.uniform(-1.6, 1.6), r.uniform(.7, 2.55), r.choice([-1.15, 1.35])) if i % 2 else V(r.choice([-1.62, 1.62]), r.uniform(.7, 2.55), r.uniform(-1.1, 1.3)); a = r.uniform(0, 3); S.paint(lambda P, c=c, R=rotm(rx=a, ry=a * 2), s=r.uniform(.05, .11): d_rbox(P, c, V(s, s * .6, s * .8), .02, R), g if i % 3 else 'dfe9ee')
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.75 + .1 * P[:, 0]) - .2, 1.05 - np.abs(P[:, 0])), 'ff7a2e')  # fita remendando
    for s in (1, -1): S.paint(lambda P, s=s: np.maximum(d_cap(P, V(s * 1.0 - .34, 1.25, -1.15), V(s * 1.0 + .34, 2.2, -1.15), .1), 0 * P[:, 0] + P[:, 2]), 'ffb04a')
    S.rbox((0, 1.62, -1.2), (.62, .5, .06), .05, '2f8fd0', k=.02); qf = V(0, 1.62, -1.26)
    for k in range(3): a = k * np.pi / 3; d = V(np.cos(a), np.sin(a), 0); S.paint(lambda P, d=d: d_cap(P, qf - d * .36, qf + d * .36, .045), 'ffffff'); [S.paint(lambda P, d=d, s=s, t=t: d_cap(P, qf + d * s * .22, qf + d * s * .3 + V(-d[1], d[0], 0) * t * .13, .035), 'ffffff') for s in (1, -1) for t in (1, -1)]
    # gelo e bebida até a boca
    for i in range(16): c = V(r.uniform(-1.1, 1.1), r.uniform(2.35, 2.7), r.uniform(-.6, .9)); S.rbox(tuple(c), (.24, .22, .24), .05, 'c4ecfa' if i % 2 else 'a6def4', k=.02, R=rotm(*r.uniform(0, 3, 3)))
    for x, z, c, t in ((-.85, -.45, 'e2362e', .15), (.0, -.6, '2fae5a', -.1), (.85, -.4, 'f0b01e', .2), (.4, .3, '7a3fc0', -.2)): R = rotm(rz=t, rx=-.15); S.cyl((x, 2.85, z), .27, 1.0, c, rad=.06, k=.0, R=R); S.cyl(tuple(V(x, 2.85, z) + R[:, 1] * .5), .22, .06, 'dfe6ea', rad=.02, k=.0, R=R); S.paint(lambda P, x=x, z=z, R=R: np.maximum(np.abs((P - V(x, 2.85, z)) @ R[:, 1]) - .12, d_cyl(P, V(x, 2.85, z), .29, 1.0, .02, R)), 'ffffff')
    for sx in (1, -1):
        seg(S, curva([(sx * 1.55, 2.2, -.1), (sx * 2.2, 1.7, -.35), (sx * 1.95, 1.05, -.8)], 4), .42, .38, w, k=.12); S.ell((sx * 1.93, .98, -.88), (.42, .38, .4), w, k=.1); garras(S, (sx * 1.93, .9, -1.2), 3, .22, .07, '4a5a68', abre=.2)
        S.ell((sx * .85, .5, -.1), (.55, .55, .62), w, k=.12); S.ell((sx * .87, .24, -.6), (.46, .26, .42), w, k=.1); [S.paint(lambda P, c=V(sx * .87 + q * .2, .3, -1.02): np.linalg.norm(P - c, axis=1) - .08, '4a5a68') for q in (-1, 0, 1)]
    q = curva([(-1.68, 2.5, .3), (-1.95, 3.6, .5), (0, 5.9, .9), (1.95, 3.6, .5), (1.68, 2.5, .3)], 6)
    T = Sculpt('ursoisopor__Head'); T.rbox((0, 3.42, .12), (1.68, .2, 1.32), .1, w, k=0, R=rotm(rx=.14)); T.rbox((0, 3.24, .1), (1.34, .1, .96), .05, g, k=.02, R=rotm(rx=.14))
    T.ell((0, 4.5, -.05), (1.38, 1.12, 1.15), w, k=.18); T.ell((0, 4.16, -.98), (.66, .48, .52), g, k=.12); T.ell((0, 4.42, -1.46), (.25, .18, .16), '26303c', k=.04)
    for sx in (1, -1): T.ell((sx * 1.05, 5.4, .1), (.42, .42, .26), w, k=.1); T.carve(lambda P, sx=sx: d_ell(P, V(sx * 1.05, 5.42, -.12), V(.24, .24, .14)), '9fc4d8', k=.05)
    for sx in (1, -1): p, n = Fz(T, -sx * .56, 4.72); eye(T, p, n, .82, sx=sx, iris='2f8fd0', browUp=.05); T.__dict__.setdefault('olhos', []).append((p, n, .82, 1.))
    p, n = Fz(T, 0, 3.96); smile(T, p, n, .5, .1, .045)
    for sx in (1, -1): p, n = Fz(T, sx * .98, 4.2); blush(T, p, n, .36, '9fd0ec')
    S.olhos = T.olhos
    return {'body': S, 'Head': T}

@reg
def porcoespiga():  # porco-espinho de milho: focinho de porco, espinho de grão, capa de palha
    S = Sculpt('porcoespiga'); p0 = 'f7eab0'; m = 'ffcf2e'; v = '6fa83a'
    S.ell((0, 2.0, .55), (1.62, 1.55, 1.95), 'eaa818', k=0); S.ell((0, 1.75, -1.15), (1.28, 1.15, .95), p0, k=.25); S.ell((0, 1.05, .4), (1.3, .6, 1.6), p0, k=.15)
    for j in range(15):  # grãos em fileira, do cangote ao rabo: a fileira segue o corpo, como na espiga
        z = -.62 + j * .235; R0 = np.sqrt(max(0, 1 - ((z - .55) / 2.0) ** 2))
        nk = max(1, int(round(7 * R0))); passo = 1.715 / nk
        for i in range(-nk, nk + 1):
            a = i * passo; c = V(np.sin(a) * 1.62 * R0, 2.0 + np.cos(a) * 1.55 * R0, z); d = (c - V(0, 2.0, .55)) / V(1.62, 1.55, 1.95) ** 2; d /= np.linalg.norm(d); cc = m if (i * 3 + j * 7) % 6 else ('ffe98a' if (i + j) % 2 else 'f5a524'); S.ell(tuple(c + d * .05), (.21 * (.55 + .45 * R0), .2, .135), cc, k=.015)
    r = np.random.default_rng(8)
    for x, y, z in ((-.5, 3.72, .1), (.55, 3.6, .9), (-.35, 3.45, 1.7)): [S.ell((x + r.uniform(-.2, .2), y + r.uniform(-.1, .22), z + r.uniform(-.2, .2)), (.22, .2, .22), 'fffbe8', k=.05) for _ in range(6)]; S.ell((x, y - .05, z), (.12, .1, .12), 'e0902a', k=.03)  # uns já estouraram
    for sx in (1, -1):
        S.add(lambda P, sx=sx: d_cone(P, V(sx * .78, 2.65, -1.1), V(sx * 1.18, 3.4, -1.25), .36, .12), p0, .1); S.carve(lambda P, sx=sx: d_cone(P, V(sx * .84, 2.75, -1.42), V(sx * 1.14, 3.25, -1.45), .2, .05), 'd8922e', k=.05)
        for z in (-.75, 1.4): seg(S, [(sx * .82, .9, z), (sx * .85, .3, z - .05)], .36, .3, p0, k=.1); S.ell((sx * .85, .2, z - .12), (.34, .2, .38), '7a4a3a', k=.04); S.paint(lambda P, c=V(sx * .85, .15, z - .5): np.maximum(np.abs(P[:, 0] - c[0]) - .035, np.maximum(P[:, 1] - .36, P[:, 2] - c[2] - .22)), '3a2018')
        # palha aberta dos lados: folha larga, dobrada no meio, com nervura
        for z0, z1, y1, w0, cv in ((-.2, 1.5, 1.5, .62, '8fc04a'), (.7, 2.7, 1.75, .74, v), (1.5, 3.7, 1.15, .6, 'a8cf5e')):
            q = curva([(sx * .9, .85, z0), (sx * 1.75, 1.0, (z0 + z1) / 2 - .1), (sx * 2.15, y1, z1), (sx * 2.6, y1 + .75, z1 + .55)], 5); n = len(q)
            for i in range(n - 1):
                u = q[i + 1] - q[i]; u /= np.linalg.norm(u); N = np.cross(u, V(0, 1, 0)) * sx; N[1] += .25; N /= np.linalg.norm(N); W_ = lambda t: w0 * np.sin(np.pi * min(1, .16 + .84 * t)) ** .7 + .03
                S.add(lambda P, a=q[i], b=q[i + 1], N=N, w=W_(i / n), w2=W_((i + 1) / n): np.maximum(d_cap(P, a, b, w, w2), np.abs((P - a) @ N) - .07), cv, .04)
            for i in range(n - 1): S.paint(lambda P, a=q[i], b=q[i + 1]: d_cap(P, a, b, .1), 'd8ecA0'.lower())
    # focinho de porco
    S.cyl((0, 1.62, -2.1), .5, .5, 'e0892e', rad=.14, k=.1, R=rotm(rx=np.pi / 2)); [S.carve(lambda P, x=x: d_ell(P, V(x, 1.66, -2.38), V(.1, .16, .16)), '5a3014', k=.02) for x in (.18, -.18)]
    rosto(S, 2.22, .62, .86, '3f9a3a', browUp=.05); bochecha(S, 1.58, .9, .34); p, n = Fz(S, 0, 1.0); smile(S, p, n, .6, .14, .045)
    for i in range(11): a = (i - 5) * .16; seg(S, curva([(a * .5, 3.0, -1.35), (a * 1.0, 3.75, -1.25), (a * 1.7, 3.95 - abs(a) * .3, -.55), (a * 2.1, 3.75 - abs(a) * .3, .1)], 4), .1, .045, ['b8622a', 'd88a3a', 'e8a850'][i % 3], k=.04)  # cabelo de milho penteado para trás
    T = Sculpt('porcoespiga__Tail'); seg(T, curva([(0, 1.7, 2.4), (.1, 1.9, 2.75), (.35, 2.15, 2.75), (.25, 2.35, 2.5), (0, 2.2, 2.6), (.05, 2.0, 2.95), (.2, 2.1, 3.15)], 4), .13, .08, 'e0892e', k=.02)
    return {'body': S, 'Tail': T}

@reg
def polvo():  # polvo feirante: oito braços, oito mercadorias
    S = Sculpt('polvo'); f = '7a4fc8'; b = 'ffe08a'; e = '4f2f96'
    S.ell((0, 4.05, .2), (1.55, 1.62, 1.5), f, k=0); S.ell((0, 2.6, .05), (1.2, .9, 1.1), f, k=.35)
    r = np.random.default_rng(4)
    for i in range(16): c = pele(S, (r.uniform(-1.4, 1.4), r.uniform(4.2, 5.5), r.uniform(.2, 1.6))); S.paint(lambda P, c=c, R=rotm(rz=r.uniform(0, 3)), s=r.uniform(.12, .26): d_ell(P, c, V(s, s * .55, .3), R), e, soft=.03)
    def braco(pts, r0=.44, r1=.13, m=5):
        q = curva(pts, m); seg(S, q, r0, r1, f, k=.09); n = len(q)
        for i in range(2, n - 1):  # ventosa: anel claro, do lado de dentro
            t = i / n; rr = r0 + (r1 - r0) * t; u = q[min(i + 1, n - 1)] - q[i - 1]; u /= np.linalg.norm(u); lado = np.cross(u, V(0, 0, 1)); d = V(0, 0, -1) * .75 + V(0, -.65, 0) - u * ((V(0, -.65, -.75)) @ u); d /= np.linalg.norm(d); S.ell(tuple(q[i] + d * rr * .92), (rr * .42, rr * .42, rr * .42), b, k=.02)
        return q
    for sx in (1, -1):
        braco([(sx * .7, 2.0, -.45), (sx * 1.15, 1.0, -.95), (sx * 1.0, .38, -1.75), (sx * 1.5, .32, -2.25), (sx * 1.85, .55, -2.0)], .46, .14)
        braco([(sx * .75, 2.0, .5), (sx * 1.6, 1.0, 1.0), (sx * 2.1, .34, 1.7), (sx * 2.75, .3, 1.75), (sx * 3.0, .6, 1.5)], .46, .14)
    A = braco([(1.0, 2.7, -.1), (2.1, 2.3, -.4), (2.75, 3.1, -.7), (2.55, 4.1, -.85)], .42, .17); B = braco([(-1.0, 2.7, -.1), (-2.0, 2.2, -.5), (-2.6, 2.9, -.9), (-2.35, 3.7, -1.05)], .42, .17)
    D = braco([(.75, 2.35, -.7), (1.05, 1.75, -1.4), (.55, 2.0, -1.95), (.15, 2.35, -1.85)], .36, .15); E = braco([(-.95, 2.6, .5), (-2.0, 3.2, 1.0), (-2.4, 4.3, .8), (-2.1, 5.0, .5)], .4, .16)
    # viseira de feirante
    S.add(lambda P: np.maximum(d_ell(P, V(0, 4.12, .2), V(1.64, 1.7, 1.6)), np.abs(P[:, 1] - 4.98 - .1 * P[:, 2]) - .17), '1f8a5a', .02); S.ell((0, 4.9, -1.55), (1.15, .09, .72), '1f8a5a', k=.04, R=rotm(rx=.16)); S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - 2, np.maximum(np.abs(P[:, 1] - 5.0 - .1 * P[:, 2]) - .04, -d_ell(P, V(0, 4.12, .2), V(1.6, 1.66, 1.56)))), 'ffe04a')
    rosto(S, 3.95, .55, .98, 'ffb01e', browUp=-.02); p, n = Fz(S, 0, 3.22); mouth_open(S, p, n, .75, .46, '6a1424'); bochecha(S, 3.42, .98, .36, 'e07ad0')
    # mercadoria: óculos escuros, meia listrada, guarda-chuvinha, tabuleiro de bala
    c = V(-2.35, 3.95, -1.15); [S.ell(tuple(c + V(s * .36, 0, 0)), (.32, .25, .07), '1a1a2a', k=.01) for s in (1, -1)]; S.cap(c + V(-.1, .08, 0), c + V(.1, .08, 0), .05, 'ffd23a', k=.01); [S.cap(c + V(s * .66, .08, 0), c + V(s * .7, .02, .55), .045, 'ffd23a', k=.01) for s in (1, -1)]; [S.paint(lambda P, s=s, c=c: d_cap(P, c + V(s * .36 - .14, -.08, -.1), c + V(s * .36 + .06, .12, -.1), .04), '7ad0ff') for s in (1, -1)]
    c = V(-2.05, 5.2, .45); S.cap(c, c + V(0, .95, 0), .27, 'ffffff', k=.02); S.cap(c + V(0, .95, 0), c + V(-.55, 1.25, -.05), .27, 'ffffff', k=.05); [S.paint(lambda P, y=y: np.maximum(np.abs(P[:, 1] - y) - .09, np.abs(P[:, 0] + 2.2) - .75 + 0 * y), 'e23b7a' if i % 2 else '2f8fd0') for i, y in enumerate((5.35, 5.68, 6.0, 6.32))]
    S.rbox((.0, 2.42, -1.98), (.78, .09, .42), .04, 'c98a4a', k=.02); [S.rbox((x, 2.45, -1.98 + z), (.05 if z == 0 else .8, .16, .42 if z == 0 else .05), .03, 'a86a34', k=.01) for x, z in ((.78, 0), (-.78, 0), (0, .4), (0, -.4))]
    for i in range(12): S.ell((-.6 + (i % 6) * .24, 2.6, -2.12 + (i // 6) * .26), (.12, .11, .1), ['ffd23a', '3fc06a', 'ff6ab0', '4aa8f0', 'ff8a2e', 'a05ae0'][(i * 5 + i // 6) % 6], k=.01)
    S.cap(A[-1] + V(0, -.3, -.02), A[-1] + V(.05, 1.55, -.05), .06, 'f4e8d0', k=.01)
    T = Sculpt('polvo__Blades'); c0 = A[-1] + V(.05, 1.5, -.2)  # cata-vento
    for k in range(4):
        a = k * np.pi / 2; d = V(np.cos(a), np.sin(a), 0); t = V(-np.sin(a), np.cos(a), 0); col = ['ffd23a', '2fae8a', 'e23b7a', '4aa8f0'][k]
        for j in range(5): q = j / 4; T.cap(c0 + d * .12 + t * .0, c0 + d * (.95 - .12 * q) + t * (.5 * q), .06, col, rb=.05, k=.03)
    T.ell(tuple(c0 + V(0, 0, -.08)), (.13, .13, .1), 'fff4d0', k=.02)
    return {'body': S, 'Blades': T}

@reg
def jegue():  # jegue paredão: as caixas de som vão na cangalha
    S = Sculpt('jegue'); f = '8d8078'; b = 'e6dccb'; e = '4a3f40'
    S.ell((0, 2.35, 1.0), (1.18, 1.1, 1.75), f, k=0); S.ell((0, 1.85, 1.0), (.95, .75, 1.45), b, k=.12); seg(S, curva([(0, 2.8, -.3), (0, 3.6, -.85), (0, 4.35, -1.05)], 4), .85, .8, f, k=.2)
    S.ell((0, 4.55, -1.25), (1.0, .95, 1.0), f, k=.2); S.ell((0, 3.95, -2.1), (.78, .68, .82), b, k=.2)
    for sx in (1, -1):
        seg(S, curva([(sx * .58, 5.2, -.95), (sx * 1.05, 6.1, -.75), (sx * 1.25, 7.0, -.85)], 5), .36, .17, f, k=.1); S.carve(lambda P, sx=sx: d_cone(P, V(sx * .82, 5.55, -1.2), V(sx * 1.2, 6.75, -1.08), .2, .07), 'bfae88', k=.05)
        S.carve(lambda P, sx=sx: d_ell(P, V(sx * .3, 4.15, -2.85), V(.12, .16, .16)), e, k=.05)
        for z in (-.2, 2.1): seg(S, [(sx * .68, 1.9, z), (sx * .7, 1.0, z + .05), (sx * .7, .4, z)], .4, .3, f, k=.12); S.ell((sx * .7, .24, z - .05), (.36, .25, .4), e, k=.04)
    p = [(.62, 4.78), (-.62, 4.78)]
    for sx in (1, -1): q, n = Fz(S, -sx * .56, 4.75); olho(S, q, n, .95, sx=sx, iris='c87a1e', browUp=.0)
    # sorrisão com dente
    S.carve(lambda P: d_ell(P, V(0, 3.62, -2.72), V(.55, .24, .5)), '6a2030', k=.05); [S.rbox((x, 3.72, -2.72), (.14, .19, .1), .05, 'fff8e4', k=.01) for x in (-.29, 0, .29)]
    for i in range(9): t = i / 8; c = V(0, 5.45 - 1.9 * t, -.75 + 1.05 * t); cone(S, c, c + V(.12 * (-1) ** i, .5, .3), .22, '3a3032', k=.05)
    # chapéu de palha com furo para as orelhas
    S.ell((0, 5.42, -1.2), (1.18, .1, 1.05), 'f0cf78', k=.02, R=rotm(rx=-.12)); S.ell((0, 5.62, -1.18), (.62, .5, .6), 'f0cf78', k=.05); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 5.6 + .1 * (P[:, 2] + 1.2)) - .09, np.hypot(P[:, 0], P[:, 2] + 1.18) - .72), 'd8343c')
    # manta de chita e as duas caixas
    S.add(lambda P: np.maximum(d_ell(P, V(0, 2.35, 1.0), V(1.27, 1.19, 1.84)), np.maximum(np.abs(P[:, 2] - 1.05) - .85, 2.1 - P[:, 1])), 'd62a6a', .02)
    r = np.random.default_rng(6)
    for i in range(14): c = pele(S, (r.uniform(-1.1, 1.1), 3.6, r.uniform(.35, 1.75))); [S.paint(lambda P, c=c + V(np.cos(a) * .15, 0, np.sin(a) * .15): np.linalg.norm(P - c, axis=1) - .085, ['ffe04a', '3fc0a0', 'ffffff'][i % 3]) for a in np.arange(5) * TAU / 5]; S.paint(lambda P, c=c: np.linalg.norm(P - c, axis=1) - .07, '7a1440')
    S.cap((-1.3, 3.55, 1.05), (1.3, 3.55, 1.05), .16, '8a5a30', k=.05)
    for sx in (1, -1):
        c = V(sx * 1.72, 2.75, 1.05); S.rbox(tuple(c), (.5, 1.05, .95), .1, '23202e', k=.02); S.rbox(tuple(c + V(0, 1.02, 0)), (.53, .08, .98), .04, 'ffb01e', k=.01); S.rbox(tuple(c - V(0, 1.02, 0)), (.53, .08, .98), .04, 'ffb01e', k=.01)
        for y, R0 in ((-.35, .62), (.55, .34)):
            o = c + V(sx * .5, y, 0); S.carve(lambda P, o=o, R0=R0: d_ell(P, o, V(.24, R0 * .92, R0 * .92)), '3a3548', k=.02); S.torus(tuple(o), R0, .075, '18e0c8' if R0 > .5 else 'ff3a9a', k=.01, R=rotm(rz=np.pi / 2))
            for a in range(5): S.paint(lambda P, o=o, a=a * TAU / 5, R0=R0: d_cap(P, o, o + V(0, np.cos(a), np.sin(a)) * R0 * .5, R0 * .1), 'ffe04a')
        o = c + V(0, 0, -.95); [S.rbox(tuple(o + V(0, -.7 + i * .28, 0)), (.3, .09, .05), .03, ['3fe07a', '3fe07a', '3fe07a', 'ffe04a', 'ffe04a', 'ff4a3a'][i], k=.01) for i in range(6)]  # luzinha do volume
    T = Sculpt('jegue__Tail'); seg(T, curva([(0, 2.9, 2.6), (.1, 2.7, 3.15), (.15, 2.0, 3.35), (.15, 1.5, 3.3)]), .16, .12, f, k=.05); T.ell((.15, 1.3, 3.3), (.26, .45, .26), '3a3032', k=.08)
    return {'body': S, 'Tail': T}

@reg
def morsa():  # morsa do sacolé: as presas são dois geladinhos
    S = Sculpt('morsa'); f = '6c7ea6'; g = '56668c'; b = 'f1e2cf'
    S.ell((0, 1.85, .85), (1.72, 1.7, 2.0), f, k=0); S.ell((0, 1.05, 2.5), (1.0, .8, 1.3), f, k=.4); S.ell((0, 3.35, -.55), (1.5, 1.35, 1.3), f, k=.35); S.ell((0, 1.5, -.35), (1.25, 1.2, .95), 'a9b6d2', k=.2)
    for i in range(4): S.paint(lambda P, y=2.35 - i * .42: np.maximum(np.abs(P[:, 1] - y - .1 * np.sin(P[:, 0] * 2)) - .035, np.maximum(P[:, 2] + .35, np.abs(P[:, 0]) - 1.0)), '8d9cc0')
    for sx in (1, -1):
        S.ell((sx * .46, 2.95, -1.68), (.62, .5, .52), b, k=.12)
        for i in range(9): a = r_ = (i % 3 - 1) * .24; c = V(sx * .5 + a, 3.08 - (i // 3) * .19, 0); q, n = Fz(S, c[0], c[1]); S.paint(lambda P, q=q: np.linalg.norm(P - q, axis=1) - .045, 'a88a72')
        for i in range(3): seg(S, curva([(sx * .85, 3.0 - i * .16, -1.95), (sx * 1.45, 3.02 - i * .24, -2.15), (sx * 1.95, 2.7 - i * .3, -2.0)], 4), .05, .025, 'fffaf0', k=.01)
        seg(S, curva([(sx * 1.35, 1.9, -.2), (sx * 2.05, 1.0, -.55), (sx * 2.2, .28, -1.15)], 4), .5, .3, f, k=.15); S.ell((sx * 2.2, .2, -1.4), (.5, .17, .6), g, k=.12, R=rotm(ry=-sx * .3)); [S.paint(lambda P, a=V(sx * (2.05 + q * .2), .3, -1.55), b=V(sx * (2.08 + q * .28), .22, -1.98): d_cap(P, a, b, .035), '3f4c6c') for q in (-1, 0, 1)]
        S.ell((sx * .55, .75, 3.65), (.6, .16, .62), g, k=.12, R=rotm(ry=sx * .6, rx=-.3))
    S.ell((0, 3.32, -2.05), (.26, .19, .18), '2a2438', k=.04); S.carve(lambda P: d_ell(P, V(0, 2.62, -1.9), V(.36, .16, .4)), '6a2438', k=.05)
    # presas = geladinho: saco transparente com nó em cima e suco dentro
    for sx, c, c2 in ((1, 'e8304a', 'ff8a94'), (-1, '8a3fc8', 'c99af0')):
        x = sx * .52; a, bb = V(x, 2.55, -2.02), V(x * 1.12, .75, -2.3); S.cap(a, bb, .24, c, rb=.23, k=.0); S.paint(lambda P, a=a: np.maximum(d_cap(P, a, a - V(0, .25, 0), .36), 2.28 - P[:, 1]), 'eef6fa'); S.paint(lambda P, a=a, bb=bb, x=x: np.maximum(d_cap(P, a + V(.1, 0, -.2), bb + V(.1, .2, -.2), .055), P[:, 1] - 2.2), c2, soft=.02)
        S.ell(tuple(bb - V(0, .2, 0)), (.13, .1, .13), 'eef6fa', k=.03); [S.add(lambda P, e=V(x * 1.12 + q * .2, .3, -2.32): d_cone(P, bb - V(0, .22, 0), e, .07, .1), 'dcebf2', .03) for q in (-1, 1)] if False else None
        for q in (-1, 1): S.cap(bb - V(0, .24, 0), bb + V(q * .17, -.48, 0), .06, 'dcebf2', rb=.1, k=.03)
        for y in (1.9, 1.35): S.paint(lambda P, y=y, x=x: np.maximum(np.linalg.norm((P - V(x * 1.05 - .08, y, -2.4)) * V(1, .7, .4), axis=1) - .07, 0 * P[:, 0] - 1), c2)
    rosto(S, 3.72, .62, .88, '2a9ad0', browUp=.02); bochecha(S, 3.2, 1.12, .34, 'e08aa8')
    # touca de crochê com pompom
    for i, cc in enumerate(('ffb52e', 'fff2d8', '1fa08a', 'fff2d8', 'ffb52e')): y = 4.28 + i * .2; S.add(lambda P, y=y: np.maximum(d_ell(P, V(0, 3.75, -.45), V(1.42, 1.62, 1.32)), np.abs(P[:, 1] - y) - .11), cc, .02)
    S.torus((0, 4.2, -.45), 1.3, .17, '1fa08a', k=.03); [S.paint(lambda P, a=a: np.maximum(np.abs(np.sin((np.arctan2(P[:, 2] + .45, P[:, 0]) - a) * .5)) * 1.4 - .035, np.abs(P[:, 1] - 4.2) - .2), '137a68') for a in np.arange(22) * TAU / 22]
    r = np.random.default_rng(2); [cone(S, (0, 5.5, -.45), tuple(V(0, 5.5, -.45) + d / np.linalg.norm(d) * .42), .2, 'fff2d8', rb=.07, k=.05) for d in r.normal(size=(26, 3))]
    return S

@reg
def tanajura():  # tanajura na farofa: o bumbum é uma cumbuca de barro cheia
    S = Sculpt('tanajura'); f = '8e2f1c'; e = '5a1a14'; ba = 'c9683a'
    S.ell((0, 2.05, .1), (.85, .82, .95), f, k=0); S.ell((0, 2.75, -1.25), (1.3, 1.15, 1.08), f, k=.12); S.ell((0, 2.0, 1.05), (.36, .38, .4), e, k=.1)
    c = V(0, 2.25, 2.35); S.add(lambda P: np.maximum(d_ell(P, c, V(1.75, 1.6, 1.7)), P[:, 1] - 2.75), ba, .05); S.torus((0, 2.75, 2.35), 1.66, .15, 'a84f28', k=.03)
    S.add(lambda P: np.maximum(d_ell(P, V(0, 2.62, 2.35), V(1.52, .98, 1.5)) + .03 * np.sin(P[:, 0] * 9) * np.sin(P[:, 2] * 8.3) * np.sin(P[:, 1] * 7), 2.6 - P[:, 1]), 'f2c860', .02)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 2.12 - .14 * np.abs(((np.arctan2(P[:, 2] - 2.35, P[:, 0]) * 11 / TAU) % 1) * 2 - 1) * 1.6) - .05, d_ell(P, c, V(1.85, 1.7, 1.8))), 'fff0d0'); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.72) - .05, d_ell(P, c, V(1.85, 1.7, 1.8))), '5a1a14')
    r = np.random.default_rng(9)
    for i in range(26):  # couve, bacon, azeitona, ovo
        a = r.uniform(0, TAU); q = r.uniform(.2, 1.15); y = 2.62 + .98 * np.sqrt(max(0, 1 - (q / 1.5) ** 2)); o = V(np.cos(a) * q, y, 2.35 + np.sin(a) * q); R = rotm(r.uniform(-.5, .5), r.uniform(0, 3), r.uniform(-.5, .5)); k = i % 4
        if k == 0: S.rbox(tuple(o), (.2, .04, .07), .03, '4f9a3a', k=.01, R=R)
        elif k == 1: S.rbox(tuple(o), (.14, .08, .1), .04, 'c2402e', k=.01, R=R); S.paint(lambda P, o=o, R=R: d_rbox(P, o + R[:, 1] * .0, V(.15, .03, .12), .02, R), 'ffc8a8')
        elif k == 2: S.ell(tuple(o), (.13, .11, .13), '6f8a2a', k=.01)
        else: cone(S, o, o + V(.05, .12, 0), .07, 'ffe08a', k=.02)
    for x, z, s in ((-.5, 1.75, .3), (.62, 2.6, -.4)): o = V(x, 3.5, z); R = rotm(rx=-.35 + s * .3, rz=s); S.ell(tuple(o), (.42, .08, .32), 'ffffff', k=.01, R=R); S.ell(tuple(o + R[:, 1] * .06), (.22, .07, .17), 'ffb01e', k=.01, R=R)
    for sx in (1, -1):
        for i, (z, zz) in enumerate(((-.45, -1.5), (.15, .1), (.7, 1.5))): seg(S, curva([(sx * .6, 1.85, z), (sx * 1.65, 2.35, (z + zz) / 2), (sx * 2.1, 1.1, zz), (sx * 2.45, .14, zz * 1.08)], 4), .19, .11, e, k=.05); S.ell((sx * 2.47, .13, zz * 1.08 - .1), (.17, .13, .26), e, k=.04)
        seg(S, curva([(sx * .42, 3.7, -1.5), (sx * .7, 4.6, -1.7), (sx * 1.3, 4.75, -2.25)], 5), .11, .08, e, k=.04); S.ell((sx * 1.36, 4.72, -2.32), (.17, .17, .17), 'ffb52e', k=.03)
        seg(S, curva([(sx * .5, 2.12, -2.1), (sx * .62, 1.85, -2.6), (sx * .16, 1.72, -2.85)], 4), .17, .06, e, k=.05)
    rosto(S, 2.95, .54, 1.0, 'ffb01e', browUp=.03); bochecha(S, 2.42, .86, .34, 'ff8a5a'); p, n = Fz(S, 0, 2.3); smile(S, p, n, .55, .12, .05, '3a0a0a')
    # lenço de cozinheira na cabeça
    S.add(lambda P: np.maximum(d_ell(P, V(0, 2.8, -1.22), V(1.38, 1.24, 1.17)), 3.42 - P[:, 1] - .28 * (P[:, 2] + 1.2)), 'fff4dc', .02); [S.paint(lambda P, x=x: np.maximum(np.abs(((P[:, 0] if x else P[:, 2]) * 2.6) % 1 - .5) - .2, np.maximum(3.42 - P[:, 1] - .28 * (P[:, 2] + 1.2), d_ell(P, V(0, 2.8, -1.22), V(1.45, 1.31, 1.24)))), 'e2362e') for x in (0, 1)]
    for s in (1, -1): S.ell((s * .3, 3.35, -.02), (.3, .16, .13), 'e2362e', k=.04, R=rotm(rz=s * .5))
    D = {'body': S}
    for sx, L in ((1, 'L'), (-1, 'R')):
        W = Sculpt('tanajura__Wing' + L); R = rotm(ry=sx * .5, rx=-.25, rz=sx * .5); a = V(sx * .35, 2.75, .3); d = V(sx * .75, .62, .75); d /= np.linalg.norm(d); N = np.cross(d, V(0, 1, 0)) ; N /= np.linalg.norm(N); N2 = np.cross(N, d)
        RR = np.stack([d, N2 / np.linalg.norm(N2), N], 1); W.ell(tuple(a + d * 1.25), (1.35, .55, .06), 'ffdf9a', k=0, R=RR); W.ell(tuple(a + d * .85 - RR[:, 1] * .45), (.85, .34, .06), 'ffe9b8', k=.03, R=RR)
        for t in (-.3, 0, .3): W.paint(lambda P, t=t, a=a, d=d, U=RR[:, 1]: d_cap(P, a, a + d * 2.4 + U * t, .035), 'c98a3a')
        D['Wing' + L] = W
    return D

@reg
def tartaruga():  # tartaruga palafita: carrega a casa de beira de rio nas costas
    S = Sculpt('tartaruga'); f = '7fa84a'; b = 'ecd9a0'; c1 = '4a6a34'
    S.add(lambda P: np.maximum(d_ell(P, V(0, 1.35, .5), V(1.95, 1.35, 2.1)), 1.0 - P[:, 1]), c1, 0); S.ell((0, 1.05, .5), (1.85, .45, 2.0), b, k=.05); S.torus((0, 1.12, .5), 1.86, .16, '6a8a3e', k=.05); S.shapes  # casco
    for x, z in ((0, .5), (0, -.75), (0, 1.75), (1.1, -.1), (-1.1, -.1), (1.1, 1.15), (-1.1, 1.15)): S.paint(lambda P, x=x, z=z: np.maximum(np.maximum(np.abs(P[:, 0] - x), np.abs(P[:, 0] - x) * .5 + np.abs(P[:, 2] - z) * .87) - .5, np.maximum(1.25 - P[:, 1], P[:, 1] - 2.76)), '6b8f3a'); S.paint(lambda P, x=x, z=z: np.maximum(np.maximum(np.abs(P[:, 0] - x), np.abs(P[:, 0] - x) * .5 + np.abs(P[:, 2] - z) * .87) - .3, np.maximum(1.25 - P[:, 1], P[:, 1] - 2.76)), '8fb04c')
    seg(S, curva([(0, 1.25, -1.2), (0, 1.7, -1.9), (0, 2.5, -2.2)], 4), .55, .6, f, k=.15); S.ell((0, 2.95, -2.35), (1.05, .92, .95), f, k=.2); S.ell((0, 2.62, -2.85), (.82, .5, .55), 'a3c468', k=.15)
    for sx in (1, -1):
        for z, zz in ((-.7, -1.35), (1.75, 2.35)): seg(S, [(sx * 1.35, 1.0, z), (sx * 2.0, .45, zz)], .46, .38, f, k=.12); S.ell((sx * 2.05, .25, zz - .1), (.48, .25, .52), f, k=.1); [S.ell((sx * 2.05 + q * .26, .17, zz - .56 + abs(q) * .08), (.11, .12, .15), b, k=.02) for q in (-1, 0, 1)]
        for i in range(4): c = pele(S, (sx * 1.0, 3.2 - i * .28, -2.0 + (i % 2) * .3)); S.paint(lambda P, c=c, s=.13 + .04 * (i % 2): np.linalg.norm(P - c, axis=1) - s, '5f8a34')
    rosto(S, 3.08, .5, .82, '7a4a1e', browUp=.0)
    for sx in (1, -1): p, n = Fz(S, -sx * .5, 3.36); S.paint(lambda P, p=p, n=n: d_ell(P, p, V(.46, .2, .3), frame(n)), '6b963c')  # pálpebra de quem não tem pressa
    p, n = Fz(S, 0, 2.52); smile(S, p, n, .95, .2, .05); bochecha(S, 2.7, .78, .32, 'ff9a7a'); [S.paint(lambda P, c=Fz(S, x, 2.86)[0]: np.linalg.norm(P - c, axis=1) - .045, '4a6a2a') for x in (.12, -.12)]
    # a palafita: estacas, varanda, casinha azul, telhado de palha, roupa no varal
    w = '8a5a34'
    for x in (-.95, .95):
        for z in (-.35, 1.65): S.cap((x, 1.3, z), (x, 3.0, z), .1, w, k=.02)
        S.cap((x, 2.0, -.35), (x, 2.75, 1.65), .055, 'a87448', k=.01)
    S.rbox((0, 3.0, .62), (1.35, .09, 1.45), .04, 'a87448', k=.01); [S.paint(lambda P, x=x: np.maximum(np.maximum(np.abs(P[:, 0] - x) - .025, np.abs(P[:, 2] - .62) - 1.5), np.maximum(P[:, 1] - 3.12, 2.88 - P[:, 1])), '6a4224') for x in np.arange(-1.2, 1.3, .27)]
    S.rbox((0, 3.75, .95), (1.02, .72, .92), .04, '3fa0c8', k=.01); [S.paint(lambda P, y=y: np.maximum(np.abs(P[:, 1] - y) - .02, d_rbox(P, V(0, 3.75, .95), V(1.08, .76, .98), .02)), '2a7a9e') for y in np.arange(3.25, 4.5, .2)]
    S.paint(lambda P: np.maximum(d_rbox(P, V(-.42, 3.55, .03), V(.28, .52, .12), .03), 0 * P[:, 0] - 1), 'ffe08a'); S.paint(lambda P: d_rbox(P, V(-.42, 3.55, .03), V(.2, .45, .13), .03), '6a3a1e'); S.paint(lambda P: d_rbox(P, V(.45, 3.8, .03), V(.32, .3, .12), .03), 'fff4dc'); S.paint(lambda P: np.maximum(d_rbox(P, V(.45, 3.8, .03), V(.24, .22, .13), .03), .03 - np.minimum(np.abs(P[:, 0] - .45), np.abs(P[:, 1] - 3.8))), 'ffc24a')
    for s in (1, -1):
        for k in range(5): t = k / 4; S.rbox((s * (.22 + 1.12 * t), 5.15 - .92 * t, .82), (.28, .1, 1.32), .06, ['d8b25a', 'c79a44', 'e2c272', 'c79a44', 'd8b25a'][k], k=.05, R=rotm(rz=-s * .68))
        for i in range(12): z = -.42 + i * .225; cone(S, (s * 1.35, 4.24, z), (s * 1.66, 3.86 - .05 * (i % 3), z), .1, 'c79a44' if i % 2 else 'e2c272', k=.03)
    S.cap((0, 5.24, -.5), (0, 5.24, 2.15), .13, 'b0843a', k=.04)
    S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) * .8 + P[:, 1] - 5.05, 4.44 - P[:, 1]), np.abs(P[:, 2] - .95) - .95), 'd8b25a') if False else S.add(lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) * .82 + P[:, 1] - 5.15, 4.42 - P[:, 1]), np.abs(P[:, 2] - .95) - .9), '3fa0c8', .01)
    for x in (-1.3, 1.3): S.cap((x, 3.0, -.75), (x, 3.62, -.75), .06, w, k=.02)
    S.cap((-1.3, 3.6, -.75), (1.3, 3.6, -.75), .035, 'fff4dc', k=.0)
    for x, cc, L in ((-.85, 'e23b5a', .3), (-.3, 'ffd23a', .36), (.35, '2fae7a', .28), (.9, 'ffffff', .34)): S.rbox((x, 3.6 - L, -.77), (.19, L, .05), .03, cc, k=.0)
    T = Sculpt('tartaruga__Tail'); cone(T, (0, 1.0, 2.4), (.05, .85, 3.15), .28, f, rb=.06); return {'body': S, 'Tail': T}

@reg
def quati():  # quati garimpeiro: nariz na frente, cristal na mochila
    S = Sculpt('quati'); f = 'a8602e'; e = '4a2a1e'; b = 'f0d8b0'
    S.ell((0, 1.7, .25), (1.0, 1.25, .95), f, k=0); S.ell((0, 1.6, -.25), (.7, .98, .62), b, k=.12); S.ell((0, 3.45, -.2), (1.2, 1.02, 1.05), f, k=.25)
    seg(S, curva([(0, 3.2, -1.0), (0, 3.12, -1.65), (0, 3.3, -2.25), (0, 3.55, -2.5)], 4), .56, .24, b, k=.14); S.ell((0, 3.62, -2.6), (.26, .22, .2), '1e1418', k=.05)
    for sx in (1, -1):
        p, n = Fz(S, -sx * .56, 3.55); S.paint(lambda P, p=p: d_ell(P, p, V(.56, .6, .5)), e, soft=.05); S.paint(lambda P, p=pele(S, (sx * .5, 4.12, -.95)): d_ell(P, p, V(.3, .13, .3)), 'fff4e0', soft=.03)
        S.ell((sx * .98, 4.25, .05), (.34, .36, .2), e, k=.08); S.ell((sx * .98, 4.24, -.1), (.2, .22, .12), 'e8c868', k=.03)
        S.ell((sx * .55, .6, .05), (.42, .55, .5), f, k=.1); S.ell((sx * .58, .2, -.35), (.32, .2, .52), e, k=.06); garras(S, (sx * .58, .16, -.78), 3, .2, .06, 'f0e0c0', abre=.18)
    for sx in (1, -1): p, n = Fz(S, -sx * .55, 3.55); olho(S, p, n, .86, sx=sx, iris='e08a1e', browUp=.0)
    p = V(0, 2.93, -1.5); [S.paint(lambda P, sx=sx: d_cap(P, V(sx * .12, 2.78, -1.95), V(sx * .55, 2.98, -1.25), .045), INK) for sx in (1, -1)]
    # capacete de garimpo com lâmpada
    S.add(lambda P: np.maximum(d_ell(P, V(0, 3.75, -.12), V(1.18, 1.05, 1.1)), 4.18 - P[:, 1] + .1 * P[:, 2]), 'ffc21e', .02); S.ell((0, 4.2, -.18), (1.4, .09, 1.35), 'f0a814', k=.03, R=rotm(rx=-.08)); S.cap((0, 4.45, -.95), (0, 4.85, .55), .12, 'f0a814', k=.05)
    S.cyl((0, 4.5, -1.12), .3, .28, '4a4a58', rad=.06, k=.02, R=rotm(rx=np.pi / 2 - .15)); S.ell((0, 4.52, -1.26), (.23, .23, .08), 'fff6b0', k=.0); [S.paint(lambda P, a=a: d_cap(P, V(0, 4.52, -1.35), V(np.cos(a) * .2, 4.52 + np.sin(a) * .2, -1.35), .025), 'ffd23a') for a in np.arange(3) * TAU / 3 + .5]
    # mochila de lona, ametista saindo, corda e picareta
    S.rbox((0, 2.0, 1.35), (.82, .85, .5), .2, '4f8a7a', k=.02); S.rbox((0, 1.7, 1.86), (.55, .4, .12), .1, '3f6f62', k=.03); S.torus((0, 2.82, 1.35), .56, .09, 'e8d0a0', k=.03)
    for x, z, h, t in ((0, 1.35, 1.15, 0), (.32, 1.2, .8, -.35), (-.34, 1.25, .85, .4), (.1, 1.62, .7, -.1), (-.15, 1.05, .65, .12)):
        d = V(-np.sin(t), np.cos(t), .08); d /= np.linalg.norm(d); a = V(x, 2.7, z); R = frame(d, V(0, 0, 1)); cc = 'a86af0' if h > .8 else 'c79aff'
        S.add(lambda P, a=a, d=d, h=h, R=R: np.maximum.reduce([*[(P - a) @ (R[:, 0] * np.cos(w) + R[:, 1] * np.sin(w)) + np.maximum((P - a) @ d - h * .7, 0) * .55 - .2 for w in np.arange(6) * TAU / 6], (P - a) @ d - h * 1.08, -((P - a) @ d) - .3]), cc, .0); S.paint(lambda P, a=a, d=d, h=h, R=R: np.maximum(np.abs((P - a) @ R[:, 0] - .1) - .05, np.maximum(np.maximum(-(P - a) @ d + .1, (P - a) @ d - h), np.linalg.norm((P - a) - ((P - a) @ d)[:, None] * d, axis=1) - .3)), 'eedcff')
    for sx in (1, -1): seg(S, curva([(sx * .62, 2.75, .95), (sx * .78, 2.75, -.1), (sx * .72, 2.0, -.62), (sx * .92, 1.3, -.1), (sx * .85, 1.2, .9)], 4), .1, .1, '3f6f62', k=.02)
    seg(S, curva([(.85, 2.25, -.1), (1.65, 1.95, -.2), (1.95, 2.35, -.7)], 4), .2, .17, f, k=.08); S.ell((1.95, 2.4, -.75), (.21, .2, .21), e, k=.05); seg(S, curva([(-.85, 2.25, -.1), (-1.35, 1.75, -.3), (-1.0, 1.6, -.95)], 4), .2, .17, f, k=.08); S.ell((-.98, 1.6, -1.0), (.2, .19, .2), e, k=.05)
    S.cap((1.95, 1.2, -.75), (1.95, 4.05, -.75), .09, '9a6234', k=.01); q = curva([(1.95, 3.5, -1.7), (1.95, 3.95, -1.2), (1.95, 4.1, -.75), (1.95, 3.95, -.3), (1.95, 3.5, .2)], 4); n = len(q); [S.cap(q[i], q[i + 1], .05 + .13 * np.sin(np.pi * i / (n - 1)), 'aab4c0', rb=.05 + .13 * np.sin(np.pi * (i + 1) / (n - 1)), k=.02) for i in range(n - 1)]
    T = Sculpt('quati__Tail'); q = curva([(0, 1.0, 1.0), (0, .75, 1.95), (0, 1.6, 2.75), (0, 3.2, 2.85), (.15, 4.7, 2.6), (.5, 5.4, 2.55)], 5); seg(T, q, .3, .22, f, k=.05); n = len(q)
    for i in range(2, n, 4): u = q[min(i + 1, n - 1)] - q[i - 1]; u /= np.linalg.norm(u); T.paint(lambda P, c=q[i], u=u: np.maximum(np.abs((P - c) @ u) - .2, np.linalg.norm(P - c, axis=1) - .55), e)
    return {'body': S, 'Tail': T}

@reg
def cabriola():  # cabra cabriola: bate na porta fingindo que é a sua mãe
    S = Sculpt('cabriola'); f = '2c2433'; g = '46394e'; fogo = 'ff7a1e'
    S.ell((0, 1.95, .5), (1.2, 1.5, 1.05), f, k=0); S.ell((0, 3.0, .15), (1.0, .95, .9), f, k=.3); S.ell((0, 4.35, -.45), (1.02, 1.0, .98), f, k=.25); S.ell((0, 3.85, -1.35), (.66, .55, .85), g, k=.22); S.ell((0, 4.02, -2.1), (.34, .22, .2), '14101a', k=.06)
    pelo(S, (0, 1.75, .5), (1.2, 1.4, 1.05), 70, .75, f, 3, filtro=lambda d: d[2] > -.45 or abs(d[0]) > .6, cai=.75, base=.24, ponta='5a4868')
    # boca acesa: brasa por dentro, dente torto por fora
    S.carve(lambda P: d_ell(P, V(0, 3.56, -1.75), V(.62, .2, .75), rotm(rx=-.12)), fogo, k=.04); S.paint(lambda P: d_ell(P, V(0, 3.56, -1.25), V(.5, .22, .5)), 'ffe06a', soft=.12); S.ell((0, 3.28, -1.45), (.5, .17, .62), g, k=.05)
    for sx in (1, -1): dentes(S, [(sx * .16, 3.74, -2.05), (sx * .38, 3.74, -1.9), (sx * .52, 3.72, -1.6)], .24, .075, 'f2e2b8'); dentes(S, [(sx * .26, 3.38, -1.92), (sx * .44, 3.38, -1.68)], .2, .065, 'f2e2b8', dy=1)
    cone(S, (0, 3.2, -1.7), (.05, 2.3, -1.85), .2, g, rb=.03, k=.08); cone(S, (.1, 3.2, -1.6), (.2, 2.55, -1.7), .14, f, rb=.03, k=.06)
    for sx in (1, -1):
        p, n = Fz(S, -sx * .5, 4.42); brasa(S, p, n, .95, 'ffb01e', sx, .34)
        q = curva([(sx * .5, 5.1, -.35), (sx * .95, 6.0, .1), (sx * 1.6, 6.35, .5), (sx * 2.1, 5.9, .55), (sx * 2.05, 5.35, .15), (sx * 1.7, 5.35, -.2)], 5); seg(S, q, .33, .07, '8a7a68', k=.02); [S.paint(lambda P, c=q[i], u=(q[i + 1] - q[i - 1]) / np.linalg.norm(q[i + 1] - q[i - 1]): np.maximum(np.abs((P - c) @ u) - .04, np.linalg.norm(P - c, axis=1) - .45), '4a4038') for i in range(2, len(q) - 2, 2)]
        S.ell((sx * 1.3, 4.35, -.25), (.52, .17, .26), g, k=.08, R=rotm(rz=-sx * .45))
        seg(S, curva([(sx * .75, 1.2, .3), (sx * .85, .75, .75), (sx * .8, .3, .35)], 4), .42, .24, f, k=.12); S.ell((sx * .8, .2, .15), (.3, .22, .4), '8a7a68', k=.04); S.paint(lambda P, x=sx * .8: np.maximum(np.abs(P[:, 0] - x) - .03, np.maximum(P[:, 1] - .4, P[:, 2] - .15)), '2a2220')
        seg(S, curva([(sx * .9, 3.0, -.1), (sx * 1.55, 2.5, -.55), (sx * (.95 if sx > 0 else 1.15), 2.65 if sx > 0 else 2.2, -1.35)], 4), .3, .2, f, k=.1); S.ell((sx * (.93 if sx > 0 else 1.13), 2.68 if sx > 0 else 2.2, -1.45), (.24, .27, .24), '8a7a68', k=.03)
    # disfarce de mãe: lenço de flor na cabeça, avental e chinelinha na mão
    S.add(lambda P: np.maximum(np.maximum(d_ell(P, V(0, 4.4, -.3), V(1.22, 1.2, 1.12)), -.3 - P[:, 2]), 3.4 - P[:, 1]), 'c22a4a', .03); S.torus((0, 4.42, -.34), 1.16, .1, 'f2d0a0', k=.03, R=rotm(rx=np.pi / 2 - .06)); S.add(lambda P: np.maximum(d_cone(P, V(0, 4.0, .35), V(0, 2.2, 1.45), 1.02, .25), -d_cone(P, V(0, 4.0, .2), V(0, 2.2, 1.3), .98, .2)), 'c22a4a', .05); [S.ell((s * .2, 3.22, -.98), (.26, .13, .1), 'c22a4a', k=.03, R=rotm(rz=s * .6)) for s in (1, -1)]
    r = np.random.default_rng(12)
    chif = lambda P: np.minimum(d_cap(P, V(.5, 5.0, -.4), V(.95, 6.0, .1), .44), d_cap(P, V(-.5, 5.0, -.4), V(-.95, 6.0, .1), .44))  # a flor é do lenço, não do chifre
    for y0, x0 in ((3.75, -.55), (3.7, .5), (3.3, 0), (2.95, -.45), (2.9, .42), (2.5, .02), (3.95, .02)): c = surface_point(S, (x0, y0, 9), (0, 0, -1))[0]; [S.paint(lambda P, c=c + V(np.cos(t) * .13, np.sin(t) * .13, 0): np.linalg.norm(P - c, axis=1) - .085, 'fff0d0' if y0 > 3.4 else 'ffc23a') for t in np.arange(5) * TAU / 5]; S.paint(lambda P, c=c: np.linalg.norm(P - c, axis=1) - .06, 'e0688a')
    for i in range(13): a = r.uniform(.2, np.pi - .2); b_ = r.uniform(-.15, 1.0); c = pele(S, (np.cos(a) * 1.15, 4.4 + np.sin(a) * 1.1, b_ - .4)); [S.paint(lambda P, c=c + V(np.cos(t) * .11, np.sin(t) * .11, 0): np.maximum(np.linalg.norm(P - c, axis=1) - .07, -chif(P)), 'fff0d0' if i % 2 else 'ffc23a') for t in np.arange(5) * TAU / 5]
    S.add(lambda P: np.maximum(d_ell(P, V(0, 1.95, .5), V(1.28, 1.58, 1.15)), np.maximum(np.abs(P[:, 0]) - .82 + .12 * (P[:, 1] - 2), np.maximum(P[:, 2] + .15, .85 - P[:, 1]))), 'f0e2c8', .02); S.torus((0, 2.55, .4), 1.13, .08, 'e0688a', k=.03); [S.paint(lambda P, k=k: np.linalg.norm(P - pele(S, (-.72 + k * .24, .95, -.6)), axis=1) - .13, 'e0688a') for k in range(7)]
    p = pele(S, (.0, 1.65, -.7)); [S.paint(lambda P, a=a, p=p: d_cap(P, p + V(a[0], a[1], 0), p + V(a[2], a[3], 0), .045), '8a5a68') for a in ((-.35, .28, .35, .28), (-.35, .28, -.3, -.2), (.35, .28, .3, -.2), (-.3, -.2, .3, -.2))]
    h = V(.93, 2.7, -1.5); S.cap(h + V(0, -.2, -.05), h + V(.1, 1.25, -.15), .08, 'b8824a', k=.01); S.ell(tuple(h + V(.12, 1.55, -.17)), (.27, .4, .13), 'c8925a', k=.03)  # colher de pau
    T = Sculpt('cabriola__Tail'); seg(T, curva([(0, 2.1, 1.45), (0, 2.6, 1.9), (.1, 3.1, 1.8)]), .2, .1, f, k=.05); pelo(T, (.03, 2.65, 1.85), (.22, .45, .22), 12, .4, f, 2, cai=.1, base=.12, ponta=fogo); return {'body': S, 'Tail': T}

@reg
def teju():  # Teju Jaguá: lagarto de sete cabeças de cachorro, guardião das cavernas e das frutas
    S = Sculpt('teju'); f = '2f7a52'; e = '1d4a3a'; b = 'e8c878'; o = 'ffc23a'
    S.ell((0, 2.1, 1.1), (1.65, 1.45, 2.2), f, k=0); S.ell((0, 1.65, .7), (1.35, 1.15, 1.9), b, k=.12); S.ell((0, 3.0, -.45), (1.45, 1.35, 1.1), f, k=.35)
    for i in range(6): S.paint(lambda P, y=2.75 - i * .33: np.maximum(np.abs(P[:, 1] - y - .15 * P[:, 0] ** 2) - .03, np.maximum(P[:, 2] + .15, np.abs(P[:, 0]) - 1.05)), 'b8924a')
    for sx in (1, -1):
        for z, zz in ((-.35, -1.0), (2.05, 1.7)): seg(S, curva([(sx * 1.25, 1.8, z), (sx * 1.95, 1.35, (z + zz) / 2 + .15), (sx * 1.9, .4, zz)], 4), .55, .42, f, k=.15); S.ell((sx * 1.92, .27, zz - .2), (.5, .28, .58), f, k=.1); garras(S, (sx * 1.92, .22, zz - .62), 3, .42, .12, o, abre=.29)
        for i in range(18): r = np.random.default_rng(i * 7 + (sx > 0)); c = pele(S, (sx * r.uniform(1.0, 1.7), r.uniform(1.6, 3.3), r.uniform(.2, 2.6))); S.paint(lambda P, c=c, s=r.uniform(.1, .2): np.maximum(np.linalg.norm((P - c) * V(1, 1, .75), axis=1) - s, .55 * s - np.linalg.norm((P - c) * V(1, 1, .75), axis=1)), o if i % 3 else '7ae0a0')
    # cristas de cristal no lombo
    for i in range(6):
        t = i / 5; a = V(0, 3.62 - .9 * t ** 2, .55 + 2.2 * t); h = .95 - .5 * t; d = V(0, .9, .45); d /= np.linalg.norm(d); R = frame(d, V(0, 0, 1)); S.add(lambda P, a=a, d=d, h=h, R=R: np.maximum.reduce([*[(P - a) @ (R[:, 0] * np.cos(w) + R[:, 1] * np.sin(w)) + np.maximum((P - a) @ d - h * .55, 0) * .5 - .24 for w in np.arange(6) * TAU / 6], (P - a) @ d - h * 1.1, -((P - a) @ d) - .4]), '5ae0d0', .0); S.paint(lambda P, a=a, h=h, d=d: np.maximum(np.abs(P[:, 0] - .08) - .045, np.maximum(np.maximum(-(P - a) @ d + .05, (P - a) @ d - h), np.linalg.norm((P - a) - ((P - a) @ d)[:, None] * d, axis=1) - .34)), 'd8fff4')
    # sete cabeças: seis pequenas em leque atrás, cada uma com um gênio, e a grande no meio
    def cao(c, s, jeito, sx, big=False):
        c = V(*c); D = lambda x, y, z: tuple(c + V(x, y, z) * s); a = lambda v: v * s; rr = lambda *v: tuple(np.array(v) * s)
        S.ell(tuple(c), rr(1.0, .92, .9), f, k=a(.15)); S.ell(D(0, -.3, -.85), rr(.58, .42, .62), b, k=a(.15)); S.ell(D(0, -.08, -1.42), rr(.24, .17, .16), '1a1418', k=a(.04))
        if jeito in ('riso', 'bravo', 'lingua'): S.carve(lambda P: d_ell(P, V(*D(0, -.55, -1.05)), V(*rr(.42, .13, .5))), '6a1a2a', k=a(.05))
        if jeito == 'lingua': S.ell(D(.12, -.78, -1.32), rr(.17, .32, .1), 'ff7e90', k=a(.04))
        if jeito == 'bravo': dentes(S, [D(x, -.46, -1.38 + abs(x) * .3) for x in (-.26, .26, -.09, .09)], a(.24), a(.08))
        for q in (1, -1):
            if (jeito in ('sono', 'triste')) or (jeito == 'bobo' and q > 0): seg(S, curva([D(q * .75, .55, 0), D(q * 1.25, .55, -.1), D(q * 1.35, -.2, -.2)], 4), a(.3), a(.2), e, k=a(.08))
            else: S.add(lambda P, q=q: d_cone(P, V(*D(q * .62, .6, .05)), V(*D(q * .98, 1.55, .12)), a(.36), a(.08)), e, a(.08)); S.carve(lambda P, q=q: d_cone(P, V(*D(q * .66, .72, -.28)), V(*D(q * .94, 1.35, -.14)), a(.18), a(.05)), o, k=a(.04))
            p, n = Fz(S, c[0] - q * .42 * s, c[1] + .22 * s)
            if jeito == 'sono': smile(S, p, n, a(.5), -a(.14), a(.06), '14201a')
            elif big: brasa(S, p, n, a(.82), 'ffd23a', q, .2, miolo='fffbd0')
            else: eye(S, p, n, a(.72), sx=q, iris=o, browUp=0, brow={'bravo': .9, 'triste': -.9}.get(jeito))
    P7 = [(1.55, 4.35, .05, .58, 'lingua'), (-1.55, 4.35, .05, .58, 'sono'), (2.15, 3.25, -.25, .52, 'bravo'), (-2.15, 3.25, -.25, .52, 'bobo'), (.85, 5.35, .45, .56, 'triste'), (-.85, 5.35, .45, .56, 'riso')]
    for x, y, z, s, j in P7: seg(S, curva([(x * .3, 3.0, .15), (x * .72, (y + 3.1) / 2 + .1, z + .35), (x, y, z + .1)], 5), .5, .4, f, k=.12); cao((x, y, z - .15), s, j, 1)
    seg(S, curva([(0, 3.0, -.7), (0, 3.6, -1.25), (0, 4.1, -1.35)], 4), .85, .75, f, k=.2); cao((0, 4.35, -1.5), 1.05, 'bravo', 1, True)
    # a pedra acesa na testa (carbúnculo)
    p, n = Fz(S, 0, 5.02); S.ell(tuple(p + n * .02), (.24, .32, .2), 'ff3a4a', k=.0); S.torus(tuple(p + n * .0), .28, .06, o, k=.01, R=frame(n) @ rotm(rx=np.pi / 2)); S.paint(lambda P, p=p, n=n: np.linalg.norm(P - p - n * .2 - V(.08, .1, 0), axis=1) - .09, 'ffd8d0')
    # coleira de favo e fruta
    T = Sculpt('teju__Tail'); q = curva([(0, 1.9, 2.8), (.2, 1.3, 4.0), (.9, .7, 4.9), (1.9, .8, 5.1), (2.5, 1.5, 4.7), (2.3, 2.2, 4.4)], 5); seg(T, q, .85, .16, f, k=.06); n = len(q)
    for i in range(2, n - 2, 3): T.paint(lambda P, c=q[i], u=(q[i + 1] - q[i - 1]) / np.linalg.norm(q[i + 1] - q[i - 1]): np.maximum(np.abs((P - c) @ u) - .13, np.linalg.norm(P - c, axis=1) - 1.0), o)
    for i in range(1, n - 3, 3): r0 = .85 - .69 * i / n; cone(T, q[i] + V(0, r0 * .8, 0), q[i] + V(0, r0 * .8 + .5 - .02 * i, .15), .2, '5ae0d0', k=.02)
    return {'body': S, 'Tail': T}

if __name__ == '__main__':
    for nm in sys.argv[1:]: salva(nm)

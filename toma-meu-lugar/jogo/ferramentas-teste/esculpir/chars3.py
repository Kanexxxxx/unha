# Trecos de evento: só de noite, só na chuva, só onde o raio cai.
from chars2 import *
import os
TAU = 2 * np.pi
def ang(P): return np.arctan2(P[:, 2], P[:, 0])
def rad(P): return np.hypot(P[:, 0], P[:, 2])
def seg(S, pts, r0, r1, col, k=.05):
    pts = [V(*p) for p in pts]; n = len(pts) - 1
    for i in range(n): S.cap(pts[i], pts[i + 1], r0 + (r1 - r0) * i / n, col, rb=r0 + (r1 - r0) * (i + 1) / n, k=k)
def raio(S, pts, w, col, col2=None):  # raio chato: losangos em zigue-zague, afinando
    pts = [V(*p) for p in pts]; n = len(pts) - 1
    for i in range(n): S.cap(pts[i], pts[i + 1], w * (1 - .75 * i / n), col, rb=w * (1 - .75 * (i + 1) / n), k=.0)
    if col2:
        for i in range(n): S.paint(lambda P, a=pts[i], b=pts[i + 1], i=i: d_cap(P, a + V(0, w * .55, -w * .5), b + V(0, w * .55, -w * .5), w * .5 * (1 - .7 * i / n)), col2, soft=.04)
def mirror(fn, name):  # asa direita = asa esquerda no espelho
    S = Sculpt(name); fn(S, 1); T = Sculpt(name[:-1] + 'R'); fn(T, -1); return S, T

@reg
def vagalume():  # besourinho de abdome-lampião
    S = Sculpt('vagalume'); b = '6b4a8e'; m = 'c8783a'
    S.ell((0, 3.35, -.25), (1.35, 1.2, 1.15), b, k=0); S.ell((0, 3.95, .25), (1.2, .72, 1.05), '4d3470', k=.2); S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .05, 3.9 - P[:, 1]), '2e1f48')
    for x, y, z in ((.55, 4.42, .1), (-.6, 4.35, .4), (.35, 4.2, .95), (-.3, 4.5, -.25)): S.paint(lambda P, c=V(x, y, z): np.linalg.norm(P - c, axis=1) - .2, 'ff9a5a')
    # lampião: tampa, vidro aceso, pé
    S.cyl((0, 2.35, .25), .92, .26, m, rad=.1, k=.04); S.cyl((0, 1.55, .25), .8, 1.5, 'ffe48a', rad=.4, k=.0); S.cyl((0, .75, .25), .92, .3, m, rad=.12, k=.03); S.cyl((0, .5, .25), 1.05, .2, '9a5628', rad=.09, k=.03)
    S.paint(lambda P: d_ell(P, V(0, 1.45, -.55), V(.42, .62, .4)), 'fffbe0', soft=.12); S.paint(lambda P: np.maximum(d_ell(P, V(0, 1.3, -.55), V(.2, .36, .4)), 0 * P[:, 0] - 1), 'ff9a2e', soft=.05)
    for i in range(6): a = i / 6 * TAU + .26; S.cap((np.cos(a) * .86, .8, .25 + np.sin(a) * .86), (np.cos(a) * .86, 2.3, .25 + np.sin(a) * .86), .055, m, k=.02)
    for sx in (1, -1):
        seg(S, [(sx * .4, 4.35, -.6), (sx * .75, 5.0, -.8), (sx * 1.15, 5.25, -1.1)], .09, .07, '2e1f48'); S.ell((sx * 1.2, 5.28, -1.15), (.2, .2, .2), 'ffe48a', k=.03)
        p, n = Fz(S, -sx * .55, 3.45); eye(S, p, n, .95, sx=sx, iris='ffcf4a'); seg(S, [(sx * 1.1, 2.9, -.6), (sx * 1.35, 2.5, -1.0)], .14, .11, '2e1f48'); seg(S, [(sx * .75, .9, .0), (sx * .8, .3, -.2), (sx * .78, .12, -.55)], .13, .13, '2e1f48')
    p, n = Fz(S, 0, 2.87); smile(S, p, n, .5, .1, .05); cheeks(S, 3.05, .95, .4)
    def asa(W, s):
        for (x, y, z), r, a, c in (((s * 1.75, 4.35, .55), (1.3, .5, .1), .3, 'cdeef6'), ((s * 1.5, 3.7, .65), (1.0, .38, .1), -.15, 'aedcf0')): W.ell((x, y, z), r, c, k=.08, R=rotm(rz=s * a))
        for q in (.05, .3, .55): W.paint(lambda P, q=q: np.maximum(np.abs((P[:, 1] - 4.0) - q * (s * P[:, 0] - .5) + .05) - .025, np.abs(P[:, 2] - .6) - .3), '7fb8d8')
    L, R = mirror(asa, 'vagalume__WingL'); return {'body': S, 'WingL': L, 'WingR': R}

@reg
def morcego():  # morcego cujas asas são um guarda-chuva velho
    S = Sculpt('morcego'); f = '5a3d5c'; g = '7d5a7a'
    S.ell((0, 2.5, 0), (1.45, 1.45, 1.25), f, k=0); r = np.random.default_rng(4)
    S.ell((0, 1.95, -.75), (.95, .95, .68), g, k=.12)
    for i in range(9): x = -.7 + (i % 3) * .7 + (.35 if i // 3 % 2 else 0); y = 2.3 - (i // 3) * .36; p, n = Fz(S, x * .7, y); S.paint(lambda P, p=p: np.maximum(np.abs(np.hypot(P[:, 0] - p[0], P[:, 1] - p[1] - .1) - .16) - .03, np.maximum(P[:, 1] - p[1] - .08, P[:, 2])), f)
    for sx in (1, -1):
        S.add(lambda P, sx=sx: d_cone(P, V(sx * .75, 3.4, 0), V(sx * 1.3, 5.0, .1), .62, .1), f, .15); S.carve(lambda P, sx=sx: d_cone(P, V(sx * .8, 3.6, -.5), V(sx * 1.24, 4.7, -.3), .36, .05), 'e88aa0', k=.06)
        p, n = Fz(S, -sx * .56, 2.95); eye(S, p, n, 1.0, sx=sx, iris='ff7a4a'); S.ell((sx * .5, 1.0, -.2), (.34, .26, .5), '3a2840', k=.1)
        S.add(lambda P, sx=sx: d_cone(P, V(sx * .2, 2.32, -1.42), V(sx * .2, 1.98, -1.5), .11, .02), 'ffffff', .01)
    p, n = Fz(S, 0, 2.66); S.ell(tuple(p), (.17, .13, .12), 'e88aa0', k=.03); p, n = Fz(S, 0, 2.36); smile(S, p, n, .8, .08, .05); cheeks(S, 2.45, .98, .38)
    S.cap((0, 3.8, .1), (0, 4.5, .1), .09, 'c8ccd4', rb=.05, k=.03)  # ponta do guarda-chuva
    seg(S, [(0, 1.5, .9), (0, .9, 1.5), (0, .35, 1.65)], .12, .12, 'b0703c'); seg(S, [(0, .35, 1.65), (0, .08, 1.9), (0, .15, 2.25), (0, .5, 2.35)], .14, .12, 'b0703c')  # cabo em J no lugar do rabo
    def asa(W, s):
        c = V(s * 1.15, 3.0, .3); tips = [V(s * (1.15 + np.cos(a) * L), 3.0 + np.sin(a) * L, .3 + .25 * np.cos(a)) for a, L in ((1.0, 2.0), (.45, 2.7), (-.1, 2.85), (-.65, 2.4), (-1.15, 1.7))]
        def pano(P):
            d = P - c; x, y = s * d[:, 0], d[:, 1]; a = np.arctan2(y, x); rr = np.hypot(x, y); A = np.array([-1.15, -.65, -.1, .45, 1.0]); L = np.interp(a, A, [1.7, 2.4, 2.85, 2.7, 2.0]); i = np.clip(np.searchsorted(A, a) - 1, 0, 3); u = np.clip((a - A[i]) / (A[i + 1] - A[i]), 0, 1); L = L * (1 - .85 * u * (1 - u))
            return np.maximum(np.maximum((rr - L) * .7, np.maximum(a - 1.0, -1.15 - a) * np.minimum(rr, 1) * .8), np.abs(d[:, 2] - .11 * rr * np.cos(a)) - .085)
        W.add(pano, 'd6333f', 0)
        W.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0] - c[0], P[:, 1] - c[1]) - 1.25) - .13, -P[:, 0] * 0 - 1), 'ffd9c0')
        for t in tips: W.cap(c, t, .07, '2e2a34', rb=.05, k=.02); W.ell(t, (.11, .11, .11), 'c8ccd4', k=.02)
        W.rbox(tuple(c + V(s * 1.55, .75, -.08)), (.24, .22, .05), .03, '3f7fc4', k=.0, R=rotm(rz=s * .4))  # remendo
    L, R = mirror(asa, 'morcego__WingL'); return {'body': S, 'WingL': L, 'WingR': R}

@reg
def lua():  # lua de queijo coalho, no espetinho
    S = Sculpt('lua'); q = 'f6dc8c'
    S.ell((0, 3.1, 0), (2.0, 2.0, .95), q, k=0); S.carve(lambda P: d_ell(P, V(1.55, 3.95, 0), V(1.55, 1.6, 2.2)), 'fbecb8', k=.12)
    for x, y, z, r in ((-1.45, 3.9, -.65, .33), (-.55, 1.45, -.75, .3), (-1.75, 2.6, -.4, .24), (.7, 1.75, -.7, .24), (-1.0, 4.5, .5, .3), (-.9, 2.2, .85, .4), (-1.5, 3.4, .7, .28), (.3, 1.5, .6, .3)): S.carve(lambda P, c=V(x, y, z), r=r: np.linalg.norm(P - c, axis=1) - r, 'dba84a', k=.05)
    S.paint(lambda P: np.maximum(np.abs(((P[:, 0] * .8 + P[:, 1] * .6) % .62) - .31) - .085, np.maximum(np.hypot(P[:, 0] + .1, P[:, 1] - 2.9) * -1 + 1.52, .1 - np.sin(P[:, 0] * 1.7 + P[:, 1]) - .6)), '9a5a22', soft=.05)  # marca da grelha na beirada
    S.paint(lambda P: P[:, 1] - 1.42 + .12 * np.sin(P[:, 0] * 6), 'e8b04e', soft=.3)
    for sx, x in ((1, -.98), (-1, .12)): p, n = Fz(S, x, 2.92); eye(S, p, n, .92, sx=sx, iris='5a8ad8', squash=.72); S.paint(lambda P, p=p: np.maximum(d_ell(P, p + V(0, .2, 0), V(.5, .34, .35)), p[1] + .13 - .55 * (P[:, 0] - p[0]) ** 2 - P[:, 1]), 'e8bc5c'); S.paint(lambda P, p=p: np.maximum(np.abs(P[:, 1] - p[1] - .13 + .55 * (P[:, 0] - p[0]) ** 2) - .035, np.maximum(np.abs(P[:, 0] - p[0]) - .46, P[:, 2])), INK)
    p, n = Fz(S, -.43, 2.28); mouth_open(S, p, n, .34, .3); [S.paint(lambda P, c=Fz(S, x, 2.45)[0]: d_ell(P, c, V(.26, .15, .4)), 'f2a05c', soft=.08) for x in (-1.45, .6)]
    S.cap((.15, -.0, 0), (.02, 1.4, 0), .13, 'c8955a', k=.02); S.add(lambda P: d_cone(P, V(.02, 4.2, 0), V(-.35, 5.75, 0), .13, .03), 'c8955a', .02); S.paint(lambda P: np.maximum(.55 - P[:, 1], P[:, 1] - 1.0), 'a87440', soft=.1)
    # orégano e uma formiguinha astronauta
    r = np.random.default_rng(6)
    for i in range(16): a = r.uniform(1.8, 5.4); d = r.uniform(1.2, 1.8); p, n = Fz(S, np.cos(a) * d, 3.0 + np.sin(a) * d) ; S.paint(lambda P, p=p, a=a: d_ell(P, p, V(.1, .04, .2), rotm(rz=a * 3)), '5f7f3a')
    S.ell((-1.05, 5.02, 0), (.2, .16, .16), 'b8432e', k=.02); S.ell((-1.3, 5.08, -.02), (.14, .13, .13), 'b8432e', k=.03); S.ell((-.75, 5.0, 0), (.24, .2, .2), 'b8432e', k=.03); S.ell((-1.36, 5.14, -.02), (.24, .24, .24), 'd8f0fa', k=.02); S.paint(lambda P: d_ell(P, V(-1.46, 5.16, -.22), V(.13, .1, .1)), INK); seg(S, [(-.8, 5.1, 0), (-.72, 5.75, 0)], .055, .055, 'c8ccd4'); S.rbox((-.5, 5.62, 0), (.22, .15, .06), .03, 'f0c02e', k=.01)
    return S

@reg
def galocha():  # galocha amarela com um sapinho de carona
    S = Sculpt('galocha'); y = 'ffc628'
    S.cyl((0, 2.35, .45), 1.12, 2.6, y, rad=.3, k=0); S.ell((0, 1.05, -.55), (1.2, .95, 1.55), y, k=.35); S.rbox((0, .3, -.3), (1.12, .22, 1.72), .2, 'e8482e', k=.06)
    for i in range(8): S.carve(lambda P, z=-1.8 + i * .48: np.maximum(np.abs(P[:, 2] - z) - .09, P[:, 1] - .2), 'a82c1c', k=.02)
    S.torus((0, 3.62, .45), 1.1, .2, 'e8482e', k=.06); S.carve(lambda P: d_cyl(P, V(0, 3.8, .45), .9, 1.2, .1), '9a6a10', k=.04)
    for sx in (1, -1): p, n = Fz(S, -sx * .52, 2.35); eye(S, p, n, .92, sx=sx, iris='4aa0e0'); S.ell((sx * 1.22, 2.7, .5), (.16, .5, .32), 'e8482e', k=.05)
    p, n = Fz(S, 0, 1.78); mouth_open(S, p, n, .62, .36); cheeks(S, 1.98, .9, .4, zfrom=0) if False else [S.paint(lambda P, c=Fz(S, x, 1.95)[0]: d_ell(P, c, V(.22, .14, .4)), 'ff8a5a', soft=.06) for x in (.86, -.86)]
    S.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0] - .5, P[:, 1] - .95) - .28) - .05, P[:, 2] + 1.4), 'fff0b0'); S.paint(lambda P: d_ell(P, V(-.45, 1.45, -1.75), V(.3, .13, .4), rotm(rz=.5)), 'fff3c0', soft=.05)
    g = '62c04c'; S.ell((0, 4.0, .4), (.82, .6, .7), g, k=.02); S.ell((0, 3.85, -.12), (.6, .34, .3), 'fff0b0', k=.05)
    for sx in (1, -1): S.ell((sx * .42, 4.55, .2), (.27, .27, .25), g, k=.06); p, n = Fz(S, sx * .42, 4.57); eye(S, p, n, .42, sx=-sx, iris='ffb52e'); S.cap((sx * .75, 3.85, -.1), (sx * .7, 3.6, -.72), .13, g, k=.05); [S.ell((sx * .7 + q, 3.5, -.82), (.075, .11, .07), '8fe06a', k=.02) for q in (-.13, 0, .13)]
    p, n = Fz(S, 0, 4.0); smile(S, p, n, .7, .12, .04)
    for a in (.4, 2.2, 3.9, 5.3): S.ell((np.cos(a) * 1.5, .12, -.2 + np.sin(a) * 1.95), (.28, .16, .28), '7cc4f0', k=.25)
    S.ell((0, .03, -.2), (1.65, .1, 2.1), '7cc4f0', k=.1); return S

@reg
def frevo():  # sombrinha de frevo dançarina; a copa gira
    S = Sculpt('frevo'); sk = 'f2a03c'
    S.ell((0, 2.35, 0), (1.18, 1.15, 1.02), 'ffe0b0', k=0); S.ell((0, 3.05, .08), (1.12, .6, 1.0), '3fae5a', k=.06); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 2.8 - .1 * np.cos(ang(P) * 8)) - .07, -P[:, 1]), 'ffd23a')
    S.ell((0, 1.35, 0), (.82, .5, .72), 'e0383e', k=.12)
    for i in range(10): a = i / 10 * TAU; S.ell((np.cos(a) * .78, 1.12, np.sin(a) * .7), (.25, .2, .25), ['ffd23a', '3f86d8', '3fae5a', 'e0383e'][i % 4], k=.03)
    for sx, foot, knee in ((1, (1.25, .3, -.5), (.95, .85, -.15)), (-1, (-.72, .3, .35), (-.65, .8, .1))):
        seg(S, [(sx * .4, 1.15, 0), knee, (foot[0], .5, foot[2] + .1)], .22, .19, '3f86d8'); S.ell((foot[0], .24, foot[2] - .12), (.3, .24, .5), 'ffffff', k=.06); S.paint(lambda P, foot=foot: np.maximum(np.abs(P[:, 1] - .08) - .09, np.hypot(P[:, 0] - foot[0], P[:, 2] - foot[2]) - .8), 'e0383e')
    seg(S, [(1.0, 2.0, 0), (1.6, 2.3, -.2), (1.75, 3.0, -.35)], .17, .15, 'ffd23a'); S.ell((1.78, 3.12, -.38), (.22, .22, .2), 'ffe0b0', k=.04); seg(S, [(-1.0, 1.95, 0), (-1.65, 1.6, -.1), (-1.95, 2.05, -.3)], .17, .15, 'ffd23a'); S.ell((-2.0, 2.18, -.34), (.22, .22, .2), 'ffe0b0', k=.04)
    for sx in (1, -1): p, n = Fz(S, -sx * .45, 2.4); eye(S, p, n, .84, sx=sx, iris='3fae5a', brow=-.2)
    p, n = Fz(S, 0, 1.93); mouth_open(S, p, n, .58, .36); [S.paint(lambda P, c=Fz(S, x, 2.08)[0]: d_ell(P, c, V(.2, .13, .4)), 'ff8a8a', soft=.06) for x in (.8, -.8)]
    S.cap((0, 3.4, 0), (0, 4.55, 0), .11, 'b0703c', k=.05)
    T = Sculpt('frevo__Blades'); cor = ['e0383e', 'ffd23a', '3fae5a', '3f86d8']
    def copa(P):
        a = ang(P); r = rad(P); u = ((a / TAU * 8) % 1); R0 = 2.3 * (1 - .09 * 4 * u * (1 - u)); y = 5.35 - .5 * (r / 2.3) ** 2 * 1.25 - .16 * (r / 2.3) ** 4; return np.maximum(np.abs(P[:, 1] - y) * .85 - .065, r - R0)
    T.add(copa, cor[0], 0)
    for i in range(1, 4): T.paint(lambda P, i=i: np.where((np.floor(ang(P) / TAU * 8) % 4) == i, -1, 1), cor[i])
    T.paint(lambda P: np.where(P[:, 1] < 5.32 - .5 * (rad(P) / 2.3) ** 2 * 1.25 - .16 * (rad(P) / 2.3) ** 4, -1, 1) * 1.0 + (rad(P) > 2.2) * 2, 'fff0d0') if False else None
    for i in range(8): a = i / 8 * TAU; T.cap((0, 5.26, 0), (np.cos(a) * 2.28, 4.6, np.sin(a) * 2.28), .045, 'fff0d0', k=.01); T.ell((np.cos(a) * 2.3, 4.55, np.sin(a) * 2.3), (.12, .12, .12), 'ffd23a', k=.02)
    T.paint(lambda P: np.maximum(np.abs(rad(P) - 1.98) - .07, 4 - P[:, 1]), 'fff0d0'); T.cap((0, 5.2, 0), (0, 5.85, 0), .1, 'b0703c', rb=.05, k=.03); T.ell((0, 5.9, 0), (.14, .14, .14), 'ffd23a', k=.02)
    return {'body': S, 'Blades': T}

@reg
def nuvem():  # nuvem chorona com lenço de chita e arco-íris de rabo
    S = Sculpt('nuvem'); c = '9fb4cc'; r = np.random.default_rng(5)
    for x, y, z, q in ((0, 3.0, 0, 1.55), (-1.4, 2.7, .1, 1.05), (1.4, 2.75, .1, 1.1), (-.75, 3.95, .15, 1.0), (.7, 4.1, .2, 1.1), (0, 2.6, .8, 1.2), (-2.1, 2.45, .2, .62), (2.15, 2.4, .2, .68), (0, 4.55, .3, .7)): S.ell((x, y, z), (q, q * .92, q), c, k=.12)
    B = [(0, 3.0, 0, 1.55), (-1.4, 2.7, .1, 1.05), (1.4, 2.75, .1, 1.1), (-.75, 3.95, .15, 1.0), (.7, 4.1, .2, 1.1), (0, 2.6, .8, 1.2), (-2.1, 2.45, .2, .62), (2.15, 2.4, .2, .68), (0, 4.55, .3, .7)]
    so = lambda P: np.minimum.reduce([np.linalg.norm(P - V(x, y, z), axis=1) - q for x, y, z, q in B]) - .09
    S.paint(lambda P: np.maximum(3.7 - P[:, 1] + .35 * np.sin(P[:, 0] * 2), so(P) * 9), 'dfe8f2', soft=1.0); S.paint(lambda P: np.maximum(P[:, 1] - 2.15 + .2 * np.sin(P[:, 0] * 3), so(P) * 9), '6f86a6', soft=.6)
    for sx in (1, -1):
        p, n = Fz(S, -sx * .62, 3.12); eye(S, p, n, 1.12, sx=sx, iris='5ab4f0', brow=-.55, browUp=.05); S.ell((sx * .72, 2.45, p[2] + .1), (.19, .24, .16), '6cc4ff', k=.03); S.add(lambda P, sx=sx, z=p[2]: d_cone(P, V(sx * .72, 2.5, z + .1), V(sx * .72, 2.95, z + .16), .15, .03), '6cc4ff', .04)
    p, n = Fz(S, 0, 2.5); smile(S, p, n, .55, -.13, .06)
    # pingos presos em fio d'água
    for x, z, L in ((-1.5, .1, 1.0), (-.8, .5, 1.45), (-.1, -.2, 1.15), (.6, .5, 1.5), (1.3, 0, 1.05), (1.9, .4, .75)):
        y = 1.75 - (.35 if abs(x) > 1.7 else 0) * -1; S.cap((x, y + .3, z), (x, y - L, z), .055, '8fd4ff', k=.05); S.ell((x, y - L - .05, z), (.2, .24, .2), '6cc4ff', k=.03); S.add(lambda P, x=x, z=z, y=y, L=L: d_cone(P, V(x, y - L, z), V(x, y - L + .5, z), .17, .04), '6cc4ff', .03)
    # lenço de chita na mão de nuvem
    S.ell((1.75, 2.2, -.95), (.38, .33, .33), c, k=.1); S.rbox((1.72, 1.72, -1.2), (.5, .45, .05), .04, 'e8385c', k=.03, R=rotm(rz=.25, rx=.15))
    for i in range(7): a = i * 2.4; q = .13 * np.sqrt(i) * 1.1; S.paint(lambda P, x=1.72 + np.cos(a) * q * 1.4, y=1.7 + np.sin(a) * q * 1.3: np.maximum(np.minimum(np.hypot(P[:, 0] - x, P[:, 1] - y) - .085, 9), P[:, 2] + 1.05), 'ffd23a' if i % 2 else 'ffffff')
    for i, k in enumerate(('e8483c', 'ff9a2e', 'ffd83a', '5cc05a', '4a90e0')):
        R0 = 1.75 - i * .19; pts = [(0 + (i - 2) * .0, 2.6 + np.sin(a) * R0, 1.5 + 1.1 - np.cos(a) * R0 + .3) for a in np.linspace(.35, np.pi * .92, 9)]
        for a, b in zip(pts, pts[1:]): S.cap(a, b, .16, k, k=.0)
    return S

@reg
def gatochoque():  # gato da gambiarra: levou choque e gostou
    S = Sculpt('gatochoque'); f = '3b4a7a'; r = np.random.default_rng(11)
    S.ell((0, 1.6, .25), (1.05, 1.05, 1.0), f, k=0); S.ell((0, 3.15, -.05), (1.5, 1.2, 1.15), f, k=.15); S.ell((0, 1.45, -.45), (.68, .75, .5), 'c8d8f8', k=.1)
    for i in range(46):  # pelo em pé
        y = 1 - 2 * (i + .5) / 46; q = np.sqrt(1 - y * y); a = i * 2.39996; d = V(q * np.cos(a), y, q * np.sin(a))
        if d[2] < -.42 and abs(d[1]) < .75: continue
        c = V(0, 3.15, -.05) + d * V(1.4, 1.1, 1.05); S.add(lambda P, c=c, d=d: d_cone(P, c, c + (d + V(0, .25, 0)) * .62, .24, .03), f, .08)
    S.paint(lambda P: np.linalg.norm((P - V(0, 3.15, -.05)) / V(1.95, 1.6, 1.5), axis=1) * -1 + 1.03 + 5 * np.clip(2.35 - P[:, 1], 0, 1), 'ffe45a', soft=.12)
    for sx in (1, -1):
        S.add(lambda P, sx=sx: d_cone(P, V(sx * .85, 3.95, -.1), V(sx * 1.3, 5.1, -.05), .5, .07), f, .1); S.carve(lambda P, sx=sx: d_cone(P, V(sx * .9, 4.05, -.5), V(sx * 1.24, 4.8, -.32), .27, .04), 'ff9ab0', k=.05)
        p, n = Fz(S, -sx * .6, 3.2); S.paint(lambda P, p=p: d_ell(P, p, V(.5, .55, .4)), 'ffffff'); S.paint(lambda P, p=p: np.maximum(np.abs(np.linalg.norm(P - p, axis=1) - .3 - 0) - .05, P[:, 2]), '3fc8f0'); S.paint(lambda P, p=p: d_ell(P, p, V(.18, .34, .4)), INK); S.paint(lambda P, p=p: np.linalg.norm(P - p - V(.1, .16, 0), axis=1) - .09, 'ffffff'); S.paint(lambda P, p=p: np.maximum(np.abs(np.hypot((P[:, 0] - p[0]) / .5, (P[:, 1] - p[1]) / .55) - 1) - .07, P[:, 2]), INK)
        seg(S, [(sx * .55, 1.0, -.45), (sx * .6, .3, -.6)], .26, .25, f); S.ell((sx * .6, .22, -.72), (.31, .22, .4), 'c8d8f8', k=.06); S.ell((sx * .75, .45, .55), (.4, .45, .55), f, k=.1); [S.cap((sx * .85, 2.72 + .13 * q, -1.05), (sx * 1.85, 2.72 + .33 * q, -1.15), .03, 'fff6c8', k=.01) for q in (-1, 0, 1)]
    p, n = Fz(S, 0, 2.86); S.ell(tuple(p), (.13, .09, .08), 'ff9ab0', k=.02); p, n = Fz(S, 0, 2.52); mouth_open(S, p, n, .75, .34); S.paint(lambda P, p=p: np.maximum(np.maximum(np.abs(np.sin((P[:, 0]) * 12)) * .09 - (P[:, 1] - p[1] - .02) , np.abs(P[:, 0]) - .3), np.maximum(P[:, 1] - p[1] - .15, P[:, 2] + .6)), 'ffffff')
    S.torus((0, 2.18, .05), .88, .13, 'ff8a2e', k=.02); S.rbox((0, 1.95, -.95), (.36, .22, .14), .07, 'f4f0e4', k=.02); [S.paint(lambda P, x=x, y=y: np.maximum(np.hypot(P[:, 0] - x, P[:, 1] - y) - .05, P[:, 2] + .9), INK) for x, y in ((-.15, 1.95), (0, 1.89), (.15, 1.95))]  # coleira de extensão
    T = Sculpt('gatochoque__Tail'); seg(T, [(0, 1.12, .85), (.1, .9, 1.9), (.2, 1.6, 2.5), (.1, 2.7, 2.4), (.0, 3.3, 2.75)], .16, .12, 'ff8a2e'); T.rbox((0, 3.7, 2.85), (.3, .34, .26), .12, 'f4f0e4', k=.04); [T.cap((x, 3.95, 2.85), (x, 4.45, 2.85), .065, 'e0b84a', k=.0) for x in (-.17, 0, .17)]
    raio(S, [(-1.6, 1.2, .3), (-2.0, 1.75, .2), (-1.75, 1.85, .2), (-2.3, 2.5, .1)], .13, 'ffe45a') if False else None
    return {'body': S, 'Tail': T}

@reg
def galotempo():  # galinho do tempo: muda de cor quando fecha o tempo; rabo de raio
    S = Sculpt('galotempo'); b = '3a56c8'
    S.ell((0, 2.0, .2), (1.45, 1.4, 1.6), b, k=0); S.cap((0, 2.6, -.35), (0, 3.9, -.6), .95, b, rb=.82, k=.3); S.ell((0, 4.15, -.62), (.98, .9, .92), b, k=.15)
    so = lambda P: np.minimum(np.minimum(d_ell(P, V(0, 2.0, .2), V(1.45, 1.4, 1.6)), d_ell(P, V(0, 4.15, -.62), V(.98, .9, .92))), d_cone(P, V(0, 2.6, -.35), V(0, 3.9, -.6), .95, .82)) - .07
    S.paint(lambda P: np.maximum(2.55 - P[:, 1] + .45 * np.sin(ang(P) * 3) + .15 * np.sin(ang(P) * 9), so(P) * 9), 'f080b8', soft=.9)  # do azul para o rosa, como o galinho de louça
    r = np.random.default_rng(8)
    for i in range(24): a = i / 12 * TAU + (i // 12) * .26; y = 3.05 - (i // 12) * .45; q = .98 + (i // 12) * .3; S.add(lambda P, a=a, y=y, q=q: d_cone(P, V(np.cos(a) * q * .8, y + .3, -.42 + .15 * (i // 12) + np.sin(a) * q * .8), V(np.cos(a) * (q + .3), y - .32, -.42 + np.sin(a) * (q + .3)), .24, .04), ['ffd23a', 'ff9a2e'][i % 2], .05)  # gola de faísca
    for i, (y, z, h) in enumerate(((4.95, -1.15, .75), (5.1, -.75, 1.1), (5.0, -.3, .95), (4.75, .1, .7))): S.add(lambda P, y=y, z=z, h=h: d_cone(P, V(0, y - .2, z), V(0, y + h * .75, z + h * .3), .3, .05), 'ff3f4a', .12)
    for sx in (1, -1):
        p, n = Fz(S, -sx * .48, 4.25); eye(S, p, n, .86, sx=sx, iris='ffe14a', brow=.6); S.ell((sx * .2, 3.42, -1.42), (.19, .36, .15), 'ff3f4a', k=.06)
        seg(S, [(sx * .6, .9, .1), (sx * .65, .3, .1)], .19, .16, 'ffb52e'); [S.cap((sx * .65, .16, .1), (sx * .65 + q, .13, .1 + z), .13, 'ffb52e', rb=.08, k=.04) for q, z in ((-.3, -.62), (0, -.75), (.3, -.62), (0, .45))]; S.add(lambda P, sx=sx: d_cone(P, V(sx * .65, .55, .22), V(sx * .65, .8, .75), .11, .02), 'ffe14a', .02)
    p, n = Fz(S, 0, 3.98); S.add(lambda P, p=p: d_cone(P, p + V(0, 0, .15), p + V(0, -.12, -.72), .32, .05), 'ffb52e', .04); S.paint(lambda P, p=p: np.maximum(np.abs(P[:, 1] - p[1] + .1 + .16 * (p[2] - P[:, 2])) - .03, np.maximum(P[:, 2] - p[2] + .02, np.abs(P[:, 0]) - .4)), '9a5a10')
    S.paint(lambda P: np.maximum(np.minimum(np.linalg.norm(P - V(-.28, 1.95, -1.4), axis=1) - .28, np.minimum(np.linalg.norm(P - V(.05, 2.08, -1.42), axis=1) - .36, np.linalg.norm(P - V(.38, 1.95, -1.38), axis=1) - .27)), 1.78 - P[:, 1]), 'ffffff'); [S.paint(lambda P, a=a, b_=b_: np.maximum(np.where(True, d_cap(P[:, [0, 1, 1]] * [1, 1, 0], V(*a, 0), V(*b_, 0), .055), 0), P[:, 2] + .6), 'ffe14a') for a, b_ in (((.1, 1.76), (-.08, 1.48)), ((-.08, 1.48), (.12, 1.48)), ((.12, 1.48), (-.05, 1.16)))]
    H = Sculpt('galotempo__Hair')
    for i, (sx, up, L, c) in enumerate(((0, 1.0, 1.25, 'ffe14a'), (.55, .85, 1.1, 'ffc02e'), (-.55, .85, 1.1, 'ffc02e'), (1.0, .55, .95, '8fd8ff'), (-1.0, .55, .95, '8fd8ff'))):
        o = V(sx * .3, 2.4, 1.45); d = V(sx * .6, up * 1.6, .75) * L; e = V(sx * .25 + .35, -.1, .35) if sx >= 0 else V(sx * .25 - .35, -.1, .35)
        raio(H, [o, o + d * .4 + e * .3, o + d * .36 + e * 1.35, o + d * .82 + e * 1.0, o + d * .78 + e * 2.0, o + d * 1.4 + e * 2.0], .3, c)
    def asa(W, s):
        for i in range(5): t = i / 4; e = V(s * (2.0 + .35 * np.sin(t * 3)), 2.75 - t * 1.25, .2 + t * .95); W.cap((s * 1.3, 2.45 - t * .35, .05 + t * .35), e, .24, ['5a78e8', '4a66d8', '6a88f0'][i % 3], rb=.16, k=.06); W.paint(lambda P, e=e: np.linalg.norm(P - e, axis=1) - .3, 'ffd23a', soft=.05)
        W.ell((s * 1.35, 2.35, .3), (.28, .55, .65), '3a56c8', k=.12)
    L, R = mirror(asa, 'galotempo__WingL'); return {'body': S, 'Hair': H, 'WingL': L, 'WingR': R}

if __name__ == '__main__':
    for nm in sys.argv[1:]:
        r = C[nm](); parts = r if isinstance(r, dict) else {'body': r}; out = {}
        for pn, S in parts.items():
            key = nm if pn == 'body' else nm + '__' + pn; out[key] = S.build('out/' + key, step=float(os.environ.get('STEP', .045)), faces=int(os.environ.get('FACES', 9000)) if pn == 'body' else 3000, tex=int(os.environ.get('TEX', 1024)) if pn == 'body' else 512)
        json.dump(out, open('out/info_%s.json' % nm, 'w')); print(nm, flush=True)

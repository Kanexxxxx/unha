# Achados: o que o mundo solta quando você mexe nele. Uso: SAI=out/ STEP=.035 FACES=1500 TEX=256 python3 achados.py nome...
from base4 import *
from base4 import C
def folhinha(S, a, b, r, col='4f9a3c', fino=.35):
    a, b = V(*a), V(*b); m = (a + b) / 2; d = (b - a); L = np.linalg.norm(d); d = d / L; s = np.cross(d, V(0, 0, 1)); s = s / (np.linalg.norm(s) + 1e-9)
    S.ell(m, (r, L / 2, r * fino), col, k=.04, R=np.stack([s, d, np.cross(s, d)], 1)); S.paint(lambda P: np.maximum(d_cap(P, a, b, .02, .02), -1), '2f6b2a')
@reg
# Frutas de pegar: cada árvore solta a sua. Presas pelo cabinho em (0, 0, 0)? não: em pé no chão, como os achados.
def cabo(S, p, h=.35, c='7a5a34', t=.0): S.cap(p, (p[0] + t, p[1] + h, p[2]), .06, c, rb=.08, k=.03)
@reg
def ach_jaca():  # rachada: dá para ver os gomos
    S = Sculpt('b'); S.ell((0, 1.25, 0), (.86, 1.2, .82), '8f9e34', k=0); S.ell((.05, .55, 0), (.62, .55, .6), '8f9e34', k=.3)
    n = 230
    for i in range(n):
        y = 1 - 2 * (i + .5) / n; q = np.sqrt(1 - y * y); a = i * 2.39996; d = V(np.cos(a) * q, y, np.sin(a) * q)
        if d[2] < -.62 and abs(d[0]) < .5 and abs(d[1]) < .72: continue
        p = V(0, 1.25, 0) + d * V(.86, 1.2, .82); S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .065, 'c8c052', soft=.06); S.paint(lambda P, p=p: .09 - np.linalg.norm(P - p, axis=1) if False else np.linalg.norm(P - p, axis=1) - .02, '4a5418', soft=.03)
    S.carve(lambda P: d_ell(P, V(0, 1.25, -.95), V(.42, .85, .42)), 'fbf0c4', k=.03)
    for x, y, r in ((-.14, 1.75, .19), (.15, 1.6, .2), (-.12, 1.3, .22), (.16, 1.12, .21), (-.1, .86, .19), (.12, .72, .15)): S.ell((x, y, -.66), (r * .8, r, r * .8), 'ffc21f', k=.02, R=rotm(rz=x)); S.paint(lambda P, x=x, y=y, r=r: d_ell(P, V(x, y + r * .7, -.8), V(.05, .05, .1)), 'c07a18')
    cabo(S, (0, 2.35, 0), .4, '6d513c', .1); folhinha(S, (.05, 2.5, 0), (.75, 2.7, .1), .2, '3c8f44'); return S
@reg
def ach_caju():  # carne macia embaixo da castanha: aqui de ponta-cabeça, como cai
    S = Sculpt('b'); S.ell((0, 1.0, 0), (.58, .72, .56), 'ff5a2a', k=0); S.ell((0, 1.5, 0), (.42, .4, .42), 'ff7a2a', k=.25); S.paint(lambda P: np.maximum(.9 - P[:, 1] + .12 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 5), (P[:, 1] - 1.8) * 6), 'ffa42c', soft=.5) ; S.paint(lambda P: np.maximum(1.55 - P[:, 1], (P[:, 1] - 1.84) * 6), 'e8361e', soft=.5)
    S.paint(lambda P: np.maximum(np.hypot(P[:, 0] + .24, P[:, 1] - 1.3) - .1, P[:, 2]), 'ffd0a8', soft=.12)
    p = curva([(-.3, .3, 0), (-.05, .1, 0), (.28, .16, 0), (.36, .42, 0)]); [S.cap(a, b, .17, '7f7a5c', k=.05) for a, b in zip(p, p[1:])]; S.paint(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 1] - .2) - .07, P[:, 2]), 'b8b088', soft=.05)
    cabo(S, (0, 1.82, 0), .4, '7a8a3a', -.1); folhinha(S, (-.05, 2.0, 0), (.7, 2.25, .1), .24, '74ae40'); folhinha(S, (-.05, 2.0, 0), (-.7, 2.1, -.1), .22, 'b2cf58'); return S
@reg
def ach_laranja():  # com a tampa cortada de chupar
    S = Sculpt('b'); S.ell((0, .85, 0), (.86, .84, .86), 'ff8c1a', k=0); g = np.random.default_rng(1)
    for i in range(70): a, y = g.uniform(0, 6.28), g.uniform(-.9, .75); q = np.sqrt(1 - y * y) * .86; p = V(np.cos(a) * q, .85 + y * .84, np.sin(a) * q); S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .03, 'e87008', soft=.03)
    R = rotm(rx=-.5, rz=.25); L = lambda P: (P - V(0, .85, 0)) @ R; S.carve(lambda P: .58 - L(P)[:, 1], 'fff2d0', k=.01); S.paint(lambda P: np.maximum(rad(L(P)) - .52, .5 - L(P)[:, 1]), 'ffb03a'); S.paint(lambda P: np.maximum(np.maximum(rad(L(P)) - .52, .5 - L(P)[:, 1]), np.abs(np.sin(np.arctan2(L(P)[:, 2], L(P)[:, 0]) * 4.5)) * rad(L(P)) - .035), 'fff2d0'); S.paint(lambda P: np.maximum(rad(L(P)) - .07, .5 - L(P)[:, 1]), 'fff2d0')
    folhinha(S, (.6, 1.3, .3), (1.25, 1.75, .3), .22, '48a23c'); return S
@reg
def ach_coco():  # coco verde aberto com canudo e guarda-sol de papel
    S = Sculpt('b'); S.ell((0, .8, 0), (.82, .85, .82), '6fae3a', k=0); S.paint(lambda P: np.abs(np.sin(np.arctan2(P[:, 2], P[:, 0]) * 3)) - .1, '5a9430', soft=.2); S.carve(lambda P: 1.42 - P[:, 1], 'f6f0dc', k=.01); S.paint(lambda P: np.maximum(1.3 - P[:, 1], .4 - rad(P)), '8a9c4a'); S.paint(lambda P: np.maximum(rad(P) - .4, 1.3 - P[:, 1]), 'ffffff'); S.carve(lambda P: d_ell(P, V(0, 1.45, 0), V(.28, .25, .28)), 'cfeaf0', k=.02)
    S.cap((-.08, 1.2, 0), (-.35, 2.3, -.05), .055, 'ff5a8a', k=0); S.paint(lambda P: np.maximum(np.abs(((P[:, 1] * 4) % 1) - .5) - .2, np.maximum(1.45 - P[:, 1], P[:, 0] + .04)), 'ffffff', soft=.02); S.cap((.12, 1.2, .05), (.5, 2.2, .1), .03, 'd8b070', k=0)
    c, u = V(.5, 2.15, .1), rotm(rz=-.36); S.add(lambda P: (lambda Q: np.maximum(np.abs(Q[:, 1] + rad(Q) * .5 - .12) - .035, rad(Q) - .62))((P - c) @ u), 'ffce3a', 0); S.paint(lambda P: (lambda Q: np.maximum(np.sin(np.arctan2(Q[:, 2], Q[:, 0]) * 4), np.maximum(rad(Q) - .7, np.abs(Q[:, 1]) - .3)))((P - c) @ u), '2f9ad0', soft=.03); return S
@reg
def ach_jabuticaba():  # punhado de bolinha preta, uma mordida
    S = Sculpt('b')
    for i, (x, y, z, r) in enumerate(((-.5, .42, 0, .42), (.42, .4, -.12, .4), (0, .42, .5, .4), (-.02, 1.05, .05, .44), (.55, .95, .3, .3))): S.ell((x, y, z), (r, r, r), ['1f1130', '2a1640', '241236'][i % 3], k=.01); S.paint(lambda P, x=x, y=y, z=z, r=r: np.linalg.norm(P - V(x - r * .42, y + r * .5, z - r * .75), axis=1) - r * .24, 'b0a0e8', soft=.1)
    S.carve(lambda P: d_ell(P, V(-.02, 1.22, -.42), V(.26, .24, .24)), 'fdf4fa', k=.01); S.ell((-.02, 1.16, -.24), (.09, .12, .07), 'c8a878', k=0); [S.torus((x, y, z), .07, .025, '8a6a4a', k=0) for x, y, z in ((-.5, .85, 0), (.55, 1.25, .3))]; folhinha(S, (.1, 1.4, .1), (.75, 1.85, .1), .16, '5aa846'); return S
@reg
def ach_jatoba():  # vagem dura quebrada: farinha verde de comer
    S = Sculpt('b'); ax = rotm(rz=.5); S.ell((-.1, .85, 0), (.52, 1.05, .42), '5e3320', k=0, R=ax); S.paint(lambda P: .2 - np.sin(P[:, 0] * 12) * np.sin(P[:, 1] * 9) * np.sin(P[:, 2] * 10), '8a5432', soft=.2); S.carve(lambda P: d_ell(P, V(-.02, 1.05, -.42), V(.34, .62, .3), ax), 'c8cc88', k=.03)
    for x, y in ((-.14, 1.28), (.06, .95), (.2, .66)): S.ell((x, y, -.24), (.14, .17, .12), '6b2c1a', k=.02, R=ax); S.paint(lambda P, x=x, y=y: np.linalg.norm(P - V(x - .04, y + .05, -.37), axis=1) - .04, 'd89070', soft=.03)
    cabo(S, (-.52, 1.72, 0), .3, '4a2a1a', -.1); return S
@reg
def ach_cacau():
    S = Sculpt('b'); S.add(lambda P: d_ell(P, V(0, 1.15, 0), V(.6, 1.12, .6)) + .05 * np.cos(np.arctan2(P[:, 2], P[:, 0]) * 5) * (np.abs(P[:, 1] - 1.15) < 1.1), 'f5a524', 0); S.paint(lambda P: .72 + np.cos(np.arctan2(P[:, 2], P[:, 0]) * 5), 'd8701c', soft=.4); S.paint(lambda P: 1.85 - P[:, 1], '9c3a2c', soft=.8)
    S.carve(lambda P: d_ell(P, V(.02, 1.15, -.66), V(.33, .72, .36)), 'fbeedd', k=.03); S.paint(lambda P: d_ell(P, V(.02, 1.15, -.58), V(.33, .72, .42)), 'fff4e8', soft=.05); [S.ell((.02 + (.11 if i % 2 else -.1), 1.62 - i * .19, -.44), (.13, .11, .12), 'fffaf4', k=.02) for i in range(6)]; [S.paint(lambda P, i=i: np.linalg.norm(P - V(.02 + (.11 if i % 2 else -.1), 1.62 - i * .19, -.56), axis=1) - .05, 'c49a8a', soft=.06) for i in range(6)]
    cabo(S, (0, 2.2, 0), .3, '6e5644', .08); return S
@reg
def ach_buriti():  # casca de escama, feito bola de cobra boazinha
    S = Sculpt('b')
    for j, (c, r) in enumerate((((-.42, .5, 0), .5), ((.45, .47, -.1), .47), ((.02, 1.1, .1), .52))):
        c = V(*c); S.ell(c, (r * .92, r, r * .92), 'a83224', k=.0)
        for i in range(60): y = 1 - 2 * (i + .5) / 60; q = np.sqrt(1 - y * y); a = i * 2.39996; p = c + V(np.cos(a) * q * .92, y, np.sin(a) * q * .92) * r; S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .06, 'dc6a3c', soft=.05); S.paint(lambda P, p=p: np.linalg.norm(P - p - V(0, -.045, 0), axis=1) - .025, '6a1812', soft=.03)
    S.carve(lambda P: d_ell(P, V(.02, 1.18, -.42), V(.27, .27, .2)), 'ffb02c', k=.02); [cabo(S, p, .28, '9a7a40', .06) for p in ((-.42, .98, 0), (.02, 1.6, .1))]; return S
@reg
def ach_pessego():
    S = Sculpt('b'); S.ell((-.16, .85, 0), (.7, .84, .78), 'ffa862', k=0); S.ell((.2, .85, 0), (.66, .82, .76), 'ffa862', k=.06); S.paint(lambda P: np.linalg.norm(P - V(-.6, 1.1, -.4), axis=1) - .75, 'f2553e', soft=.8); S.paint(lambda P: np.linalg.norm(P - V(.55, .5, -.6), axis=1) - .3, 'ffd48a', soft=.5); S.paint(lambda P: np.maximum(np.abs(P[:, 0] - .04) - .02, .2 - P[:, 1]), 'c8482e', soft=.06)
    cabo(S, (.03, 1.58, 0), .32, '6a4438', .08); folhinha(S, (.08, 1.75, 0), (.85, 1.95, .05), .2, '58a044'); folhinha(S, (.08, 1.75, 0), (-.6, 2.1, .1), .17, '8cc858'); return S
@reg
def ach_geladinho():  # três sacolés no gelo: morango, manga e uva
    S = Sculpt('b')
    for x, rz, c, c2 in ((-.55, .28, 'ff3f7a', 'ffa0c0'), (0, 0, 'ffc21a', 'ffe88a'), (.55, -.28, '8a4ae0', 'c8a0ff')):
        R = rotm(rz=rz); o = V(x, .25, .1 * (x == 0) - .05); q = lambda y, o=o, R=R: o + R @ V(0, y, 0); S.cap(q(.2), q(1.35), .27, c, k=0); S.cap(q(1.55), q(1.75), .07, 'f4f8ff', rb=.16, k=.06)
        S.paint(lambda P, o=o, R=R: (lambda Q: np.maximum(np.abs(Q[:, 0] + .11) - .045, np.maximum(np.abs(Q[:, 1] - .8) - .5, Q[:, 2])))((P - o) @ R), 'ffffff', soft=.05); S.paint(lambda P, o=o, R=R, x=x: (lambda Q: np.maximum(np.hypot(Q[:, 0], Q[:, 2]) - .4, np.abs(Q[:, 1] - .15) - .22))((P - o) @ R), c2, soft=.25)
    for x, y, z, r in ((-.75, .2, -.3, .24), (.1, .18, -.45, .26), (.72, .2, -.25, .22), (0, .2, .45, .26), (-.45, .16, .4, .2)): S.rbox((x, y, z), (r, r * .85, r), .07, 'd4eefa', k=.02, R=rotm(ry=x * 3, rx=.2)); S.paint(lambda P, x=x, y=y, z=z, r=r: np.linalg.norm(P - V(x - r * .4, y + r * .5, z - r * .8), axis=1) - r * .3, 'ffffff', soft=.08)
    return S
@reg
def ach_coxinha():  # dourada, mordida, com o frango aparecendo, no guardanapo
    S = Sculpt('b'); S.add(lambda P: np.maximum(np.abs(P[:, 1] - .07 - .05 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 8)) - .05, np.maximum(np.abs(P[:, 0]), np.abs(P[:, 2])) - .95), 'fff6ec', 0); S.paint(lambda P: np.maximum(np.abs((np.maximum(np.abs(P[:, 0]), np.abs(P[:, 2])) - .82)) - .04, P[:, 1] - .2), 'e8403a')
    S.ell((0, .8, 0), (.76, .7, .76), 'e0963a', k=0); S.add(lambda P: d_cone(P, V(0, 1.1, 0), V(.04, 2.15, 0), .5, .09), 'e0963a', .25); S.paint(lambda P: .32 - np.sin(P[:, 0] * 17) * np.sin(P[:, 1] * 15 + 1) * np.sin(P[:, 2] * 16) + 9 * (P[:, 1] < .2), 'b8661c', soft=.2); S.paint(lambda P: .55 - np.sin(P[:, 0] * 29 + 1) * np.sin(P[:, 1] * 27) * np.sin(P[:, 2] * 28 + 2) + 9 * (P[:, 1] < .2), 'ffd890', soft=.15)
    S.carve(lambda P: np.minimum(np.minimum(d_ell(P, V(.32, 1.0, -.72), V(.34, .3, .36)), d_ell(P, V(.02, .84, -.8), V(.28, .28, .34))), d_ell(P, V(.44, .7, -.66), V(.28, .28, .34))), 'fff0c8', k=.02); M = lambda P, q: np.minimum(np.minimum(d_ell(P, V(.32, 1.0, -.72), V(.34, .3, .36) + q), d_ell(P, V(.02, .84, -.8), V(.28, .28, .34) + q)), d_ell(P, V(.44, .7, -.66), V(.28, .28, .34) + q)); S.paint(lambda P: M(P, .015), 'e8b864', soft=.03); S.paint(lambda P: M(P, -.03), 'fff0c8', soft=.05); S.paint(lambda P: d_ell(P, V(.24, .85, -.42), V(.34, .28, .26)), 'fbe6bc', soft=.06)
    g = np.random.default_rng(4); [S.cap((.22 + a, .85 + b, -.42), (.22 + a + c, .85 + b + d, -.5), .05, k_, k=.01) for a, b, c, d, k_ in ((-.15, .05, .12, .08, 'fbe8c4'), (.05, .1, .1, -.08, 'f0c890'), (-.05, -.12, .14, .02, 'fbe8c4'), (.12, -.04, -.1, .06, '6cb83c'), (-.12, -.04, .05, -.1, 'e8622a'))]; return S
@reg
def ach_umbu():
    S = Sculpt('b'); [S.ell((x, y, z), (r, r * .95, r), c, k=.0) for x, y, z, r, c in ((-.5, .46, 0, .46, 'b8cc4a'), (.45, .45, -.1, .45, 'dce070'), (0, .45, .52, .42, 'a4bc40'), (0, 1.12, .05, .47, 'c8d858'))]; S.paint(lambda P: .3 - np.sin(P[:, 0] * 9) * np.sin(P[:, 1] * 8) * np.sin(P[:, 2] * 9), 'eef0a0', soft=.35)
    [S.paint(lambda P, p=p: np.linalg.norm(P - V(*p), axis=1) - .1, 'fdfde0', soft=.12) for p in ((-.65, .7, -.36), (.3, .7, -.46), (-.16, 1.38, -.32))]; cabo(S, (0, 1.55, .05), .3, '7a6a54', .08); folhinha(S, (.05, 1.72, .05), (.7, 1.95, .05), .17, '74a83c'); folhinha(S, (.05, 1.72, .05), (-.55, 2.0, .1), .15, 'a4cc4c'); return S
@reg
def ach_abacate():  # metade com caroço na frente da inteira
    S = Sculpt('b'); S.ell((.32, .8, .45), (.66, .74, .6), '2f6a26', k=0); S.ell((.4, 1.5, .45), (.36, .5, .34), '2f6a26', k=.3); S.paint(lambda P: np.maximum(.35 - np.sin(P[:, 0] * 14) * np.sin(P[:, 1] * 13) * np.sin(P[:, 2] * 14), .1 - P[:, 2]), '5a9a3a', soft=.2)
    half = lambda P, g_: np.minimum(d_ell(P, V(-.3, .78, -.35), V(.7 - g_, .76 - g_, .5)), d_ell(P, V(-.4, 1.45, -.35), V(.42 - g_, .55 - g_, .36))); S.add(lambda P: np.maximum(half(P, 0), -.5 - P[:, 2]), '35702a', .0); S.paint(lambda P: np.maximum(half(P, .07), P[:, 2] + .42), 'a8d052', soft=.05); S.paint(lambda P: np.maximum(half(P, .15), P[:, 2] + .42), 'f0f098', soft=.12)
    S.ell((-.28, .74, -.5), (.31, .32, .26), '8a4e26', k=.0); S.paint(lambda P: np.maximum(d_ell(P, V(-.28, .74, -.5), V(.315, .325, .27)), P[:, 2] + .46), '8a4e26'); S.paint(lambda P: np.linalg.norm(P - V(-.38, .86, -.74), axis=1) - .08, 'd8a070', soft=.08); return S
if __name__ == '__main__':
    from multiprocessing import Pool
    with Pool(4) as p: p.map(salva, sys.argv[1:] or [k for k in C if k.startswith('ach_')], chunksize=1)

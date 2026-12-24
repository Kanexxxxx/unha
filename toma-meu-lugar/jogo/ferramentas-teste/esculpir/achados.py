# Achados: o que o mundo solta quando você mexe nele. Uso: SAI=out/ STEP=.035 FACES=1500 TEX=256 python3 achados.py nome...
from base4 import *
from base4 import C
def folhinha(S, a, b, r, col='4f9a3c', fino=.35):
    a, b = V(*a), V(*b); m = (a + b) / 2; d = (b - a); L = np.linalg.norm(d); d = d / L; s = np.cross(d, V(0, 0, 1)); s = s / (np.linalg.norm(s) + 1e-9)
    S.ell(m, (r, L / 2, r * fino), col, k=.04, R=np.stack([s, d, np.cross(s, d)], 1)); S.paint(lambda P: np.maximum(d_cap(P, a, b, .02, .02), -1), '2f6b2a')
@reg
def ach_banana():
    S = Sculpt('b')
    for i, x in enumerate((-.62, -.2, .22, .62)):
        p = curva([(x * .3, 2.0, .1), (x * .8, 1.55, -.28), (x * 1.15, .95, -.42), (x * 1.3, .42, -.2)]); n = len(p)
        for j in range(n - 1): t = j / (n - 1); S.cap(p[j], p[j + 1], .1 + .17 * np.sin(np.pi * min(1, t * 1.05 + .12)), 'ffd23c', k=.05)
        S.paint(lambda P, e=p[-1]: np.linalg.norm(P - e, axis=1) - .16, '5a3a1e', soft=.05); S.paint(lambda P, x=x: np.maximum(np.abs(P[:, 0] - x * 1.05) - .03, P[:, 2] + .3), 'e8ac1e', soft=.03)
    S.cyl((0, 2.12, .1), .26, .2, '7a5a2a', rad=.08, k=.08); S.paint(lambda P: 1.88 - P[:, 1], '9fae3a', soft=.12); S.paint(lambda P: 2.2 - P[:, 1], '5a3a1e'); return S
@reg
def ach_acai():
    S = Sculpt('b'); g = np.random.default_rng(4); S.cap((0, .5, 0), (.1, 2.3, 0), .09, 'c98f4a', k=.05)
    for i in range(30):
        y = .45 + 1.5 * i / 30; a = i * 2.4; r = .34 + .22 * np.sin(np.pi * i / 30); S.ell((np.cos(a) * r, y, np.sin(a) * r), (.25,) * 3, ['3a1546', '4a1c58', '5c2470'][i % 3], k=.015)
        S.paint(lambda P, q=V(np.cos(a) * r - .07, y + .13, np.sin(a) * r - .14): np.linalg.norm(P - q, axis=1) - .055, 'b88ad0')
    folhinha(S, (.1, 2.1, 0), (.9, 2.5, 0), .2); folhinha(S, (.05, 2.1, 0), (-.75, 2.55, 0), .18); return S
@reg
def ach_cogumelo():
    S = Sculpt('b'); S.cap((0, .15, 0), (0, 1.1, 0), .32, 'f6e6c6', rb=.26, k=.05)
    S.add(lambda P: np.maximum(d_ell(P, V(0, 1.15, 0), V(.98, .85, .98)), .98 - P[:, 1]) - .05, 'e2402f', .05); S.paint(lambda P: np.maximum(P[:, 1] - 1.02, .3 - rad(P)), 'f3d9ae')
    for i in range(9): a = i * 2.4; h = .25 + .75 * (i / 9); q = V(np.cos(a) * np.sqrt(1 - h * h) * .98, 1.15 + h * .85, np.sin(a) * np.sqrt(1 - h * h) * .98); S.ell(q, (.16,) * 3, 'fff4dc', k=.02)
    olho(S, V(-.14, .72, -.27), V(-.2, 0, -1), .17); olho(S, V(.14, .72, -.27), V(.2, 0, -1), .17); return S
@reg
def ach_pinhao():
    S = Sculpt('b'); S.add(lambda P: d_cone(P, V(0, .5, 0), V(0, 2.0, 0), .5, .1), '9c4a22', .02); S.paint(lambda P: P[:, 1] - .62, 'e9c48c', soft=.06); S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 5)) * rad(P) - .035, .7 - P[:, 1]), '6f2f14', soft=.02)
    S.paint(lambda P: 1.85 - P[:, 1], '4a2210', soft=.08); S.cap((0, 2.0, 0), (.1, 2.25, 0), .05, '4a2210', k=.03); S.paint(lambda P: d_ell(P, V(-.2, 1.1, -.42), V(.07, .28, .1)), 'd98a55', soft=.04); return S
@reg
def ach_lasca():
    S = Sculpt('b')
    for (x, z, h, r, c, i) in ((0, 0, 2.2, .4, '7fe3ff', 0), (-.5, .1, 1.35, .28, 'b79bff', .3), (.48, -.08, 1.5, .3, 'ff9be0', -.25), (.1, -.42, .95, .22, 'c8fff2', .05)):
        R = rotm(rz=i); a = lambda P, x=x, z=z, h=h, r=r, R=R: (lambda q: np.maximum.reduce([np.abs(q[:, 0] * np.cos(t) + q[:, 2] * np.sin(t)) - r for t in (0, 1.047, 2.094)] + [(np.maximum.reduce([np.abs(q[:, 0] * np.cos(t) + q[:, 2] * np.sin(t)) for t in (0, 1.047, 2.094)]) + (q[:, 1] - h) * .62) * .85, -q[:, 1]]))((P - V(x, .1, z)) @ R) - .02
        S.add(a, c, .01); S.paint(lambda P, x=x, z=z, r=r, R=R: np.maximum(np.abs(((P - V(x, .1, z)) @ R)[:, 0] + r * .35) - r * .16, P[:, 2] - z), 'ffffff', soft=.05)
    S.cyl((0, .12, 0), .72, .12, '6b6478', rad=.1, k=.05); return S
@reg
def ach_palito():
    S = Sculpt('b'); R = rotm(rz=.18); S.rbox((0, 1.2, 0), (.27, 1.15, .07), .07, 'e9c48c', k=0, R=R); S.paint(lambda P: np.abs(np.sin(P[:, 0] * 22 + np.sin(P[:, 1] * 3))) * .04 - .006, 'd3a467', soft=.02)
    S.paint(lambda P: ((P - V(0, 1.2, 0)) @ R)[:, 1] * -1 + .72 + .06 * np.sin(P[:, 0] * 14), 'ff6fa8', soft=.04)  # manchado de picolé
    q = lambda P: (P - V(0, 1.2, 0)) @ R
    for i in range(5):  # estrela carimbada
        a = np.pi / 2 + i * TAU / 5; S.paint(lambda P, a=a: np.maximum(np.minimum(np.abs(np.hypot(q(P)[:, 0], q(P)[:, 1] - .1) - .0) - .1, d_cap(np.stack([q(P)[:, 0], q(P)[:, 1] - .1, 0 * P[:, 0]], 1), V(0, 0, 0), V(np.cos(a) * .19, np.sin(a) * .19, 0), .075, .012)), P[:, 2]), 'c8202c')
    [S.paint(lambda P, y=y: np.maximum(np.maximum(np.abs(q(P)[:, 0]) - .15, np.abs(q(P)[:, 1] - y) - .035), P[:, 2]), 'c8202c') for y in (-.25, -.42, -.59)]; return S
@reg
def ach_ervilha():
    S = Sculpt('b'); p = curva([(-1.05, 1.3, 0), (-.5, .72, 0), (.5, .72, 0), (1.05, 1.3, 0)])
    seg(S, p, .3, .3, '5fb53c', k=.08); S.carve(lambda P: np.minimum.reduce([d_cap(P, p[i] + V(0, .12, -.22), p[i + 1] + V(0, .12, -.22), .24, .24) for i in range(len(p) - 1)]), '9fe070')
    for t in (-.72, -.3, .12, .54): S.ell((t + .09, .78 + .45 * (t + .09) ** 2, -.12), (.23,) * 3, '86d84a', k=.01); S.paint(lambda P, t=t: np.linalg.norm(P - V(t + .02, .92 + .45 * (t + .09) ** 2, -.3), axis=1) - .06, 'e4ffc0')
    S.cap((1.05, 1.3, 0), (1.25, 1.62, 0), .07, '3d7a26', k=.05); return S
@reg
def ach_dente():
    S = Sculpt('b'); S.add(lambda P: d_cone(P, V(-.05, .55, 0), V(.22, 1.95, 0), .52, .08), 'fbf3e4', .02); S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 4 + .4)) * rad(P) - .03, .4 - P[:, 1]), 'c99bc4', soft=.05); S.paint(lambda P: P[:, 1] - .2, 'c9a878', soft=.08); S.paint(lambda P: 1.75 - P[:, 1], 'd9c49a', soft=.12)
    olho(S, V(-.2, .85, -.46), V(-.2, .1, -1), .2); olho(S, V(.18, .85, -.46), V(.2, .1, -1), .2); smile(S, V(0, .58, -.5), V(0, 0, -1), .3, .1, .03); return S
@reg
def ach_cebola():
    S = Sculpt('b'); S.ell((0, .85, 0), (.85, .78, .85), 'b04a86', k=.05); S.cap((0, 1.45, 0), (.08, 2.05, 0), .2, 'b04a86', rb=.05, k=.25); S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 6)) * rad(P) - .035, -1), 'd58ab4', soft=.04)
    S.carve(lambda P: d_ell(P, V(.55, 1.05, -.75), V(.5, .5, .5)), 'f8e6f2'); [S.paint(lambda P, r=r: np.maximum(np.abs(np.linalg.norm(P - V(0, .85, 0), axis=1) - r), d_ell(P, V(.55, 1.05, -.75), V(.54, .54, .54))) - .03, 'c86aa4') for r in (.42, .56, .7)]
    [S.cap((np.cos(a) * .1, .12, np.sin(a) * .1), (np.cos(a) * .3, -.02, np.sin(a) * .3), .03, 'e6d3a8', k=.02) for a in np.arange(0, 6, .9)]; S.paint(lambda P: 1.85 - P[:, 1], '7a9a3c', soft=.12); return S
@reg
def ach_feijao():
    S = Sculpt('b'); seg(S, curva([(-.55, .75, 0), (-.25, 1.15, 0), (.25, 1.15, 0), (.55, .75, 0)]), .46, .46, '7a2f22', k=.1); S.paint(lambda P: d_ell(P, V(0, .68, -.1), V(.24, .15, .6)), 'f4e4c4', soft=.03); S.paint(lambda P: d_ell(P, V(0, .68, -.1), V(.12, .06, .6)), '3a1612', soft=.02); S.paint(lambda P: d_ell(P, V(-.38, 1.32, -.35), V(.2, .1, .2)), 'd98a78', soft=.06)
    S.cap((.1, 1.55, 0), (.25, 2.0, 0), .05, '6fb545', k=.03); folhinha(S, (.25, 1.95, 0), (.75, 2.2, 0), .17, '7fcf4a'); folhinha(S, (.25, 1.95, 0), (-.15, 2.35, 0), .15, '7fcf4a'); return S
@reg
def ach_pimenta():
    S = Sculpt('b'); p = curva([(0, 1.85, 0), (-.18, 1.3, 0), (-.02, .7, 0), (.48, .3, 0)]); seg(S, p, .4, .05, 'e8261e', k=.08); S.paint(lambda P: d_cap(P, V(-.3, 1.65, -.3), V(-.28, 1.05, -.27), .06, .03), 'ffb0a0', soft=.04)
    S.cyl((0, 2.02, 0), .32, .1, '3f8f35', rad=.09, k=.06); seg(S, curva([(0, 2.05, 0), (.05, 2.35, 0), (.28, 2.55, 0)]), .09, .06, '3f8f35', k=.04)
    olho(S, V(-.27, 1.4, -.3), V(-.15, 0, -1), .2); olho(S, V(.02, 1.4, -.33), V(.15, 0, -1), .2); return S
@reg
def ach_figo():  # figo-da-índia (fruta da palma)
    S = Sculpt('b'); S.ell((0, .95, 0), (.62, .85, .62), 'e2476a', k=.05); S.paint(lambda P: 1.0 - P[:, 1], 'f2883c', soft=.4); S.carve(lambda P: d_ell(P, V(0, 1.86, 0), V(.4, .16, .4)), 'a8324a')
    for i in range(16): y = .4 + i * .075; a = i * 2.4; r = .62 * np.sqrt(max(0, 1 - ((y - .95) / .85) ** 2)); q = V(np.cos(a) * r, y, np.sin(a) * r); S.ell(q, (.07,) * 3, 'ffe9a0', k=.02); S.cap(q, q * V(1.28, 1, 1.28), .018, 'fff6d8', rb=.012, k=0)
    [S.ell((np.cos(a) * .36, 1.86, np.sin(a) * .36), (.13, .18, .1), 'ffd23c', k=.03) for a in np.arange(0, 6.2, 1.04)]; return S
@reg
def ach_caco():
    S = Sculpt('b'); g = lambda P: np.abs(np.linalg.norm((P - V(0, 1.0, .75)) * V(1, .85, 1), axis=1) - 1.1) - .1; S.add(lambda P: np.maximum.reduce([g(P), P[:, 2] - .1, P[:, 1] - 1.75 + .5 * np.abs(P[:, 0] + .2), .22 - P[:, 1] + .25 * np.abs(np.sin(P[:, 0] * 3)), np.abs(P[:, 0]) - .85]) * .8, 'c9693c', 0)
    S.paint(lambda P: np.abs(P[:, 1] - 1.2 - .07 * np.sign(np.sin(P[:, 0] * 11))) - .05, 'fff0d0'); S.paint(lambda P: np.abs(P[:, 1] - .78) - .07, '7a2f1c'); S.paint(lambda P: np.maximum(np.hypot(((P[:, 0] + 9) % .4) - .2, P[:, 1] - .78) - .045, -1), 'ffd23c'); return S
@reg
def ach_semente():
    S = Sculpt('b')
    for x, z, a, y in ((-.42, .05, .35, .95), (.42, .1, -.35, .95), (0, -.2, 0, 1.15)):
        R = rotm(rz=a); f = lambda P, s=1., x=x, z=z, y=y, R=R: (lambda q: d_ell(q, V(0, 0, 0), V((.36 * s), .72 * s, .13 * s)) + .16 * np.clip(q[:, 1] / .72, 0, 1) * np.abs(q[:, 0]))((P - V(x, y, z)) @ R)
        S.add(f, 'fbeecb', .01); S.paint(lambda P, f=f: np.abs(f(P, .82)) - .02, 'd9a94f', soft=.02)
    return S
@reg
def ach_pipoca():
    S = Sculpt('b'); g = np.random.default_rng(9)
    for i in range(13): y = 1 - 2 * (i + .5) / 13; q = np.sqrt(1 - y * y); a = i * 2.4; d = V(q * np.cos(a), y, q * np.sin(a)); S.ell(V(0, .95, 0) + d * g.uniform(.42, .62), V(1, 1, 1) * g.uniform(.3, .44), ['fffdf2', 'fff3cf'][i % 2], k=.06)
    S.ell((0, .3, -.1), (.2, .18, .2), 'c9812c', k=.04); S.paint(lambda P: np.linalg.norm(P - V(0, .95, 0), axis=1) - .62, 'f2c65a', soft=.1); return S
@reg
def ach_agulha():
    S = Sculpt('b'); a, b = V(-.75, .3, 0), V(.55, 2.05, 0); S.cap(a, b, .035, 'dfe8f2', rb=.11, k=.02); d = (b - a) / np.linalg.norm(b - a); e = b + d * .2; S.torus(e, .17, .075, 'dfe8f2', k=.05, R=rotm(rz=-.64) @ rotm(rx=1.5708)); S.paint(lambda P: d_cap(P - V(-.04, .03, -.07), a, b, .02, .03), 'ffffff')
    seg(S, curva([e + V(0, 0, -.25), e + V(0, 0, .2), (1.15, 1.6, .15), (.7, 1.0, -.1), (1.1, .5, -.05), (.5, .2, 0)]), .05, .05, 'e23b52', k=.02)
    [S.cap((np.cos(i * 1.7) * .3 - .5, .12 + .04 * i, np.sin(i * 1.7) * .3), (np.cos(i * 1.7 + 2.6) * .55 - .4, .1 + .05 * i, np.sin(i * 1.7 + 2.6) * .4), .04, ['f0ca72', 'd8a94c'][i % 2], k=.0) for i in range(7)]; return S
@reg
def ach_ipe():
    S = Sculpt('b'); S.cap((0, .15, .25), (0, 1.1, .1), .12, '6f9a3a', rb=.22, k=.08)
    for i in range(5): a = np.pi / 2 + i * TAU / 5; c = V(np.cos(a) * .62, 1.25 + np.sin(a) * .62, -.12); S.ell(c, (.42, .42, .13), 'ffcf26', k=.06); S.paint(lambda P, a=a: d_cap(P, V(0, 1.25, -.3), V(np.cos(a) * .7, 1.25 + np.sin(a) * .7, -.25), .03, .01), 'e8961a', soft=.03)
    S.ell((0, 1.25, -.02), (.4, .4, .2), 'ffcf26', k=.08); S.ell((0, 1.25, -.26), (.2, .2, .1), 'd9701c', k=.05); [S.cap((0, 1.25, 0), (np.cos(t) * .12, 1.25 + np.sin(t) * .12, -.4), .03, 'fff3c0', k=0) for t in (.5, 2.4, 4.4)]; return S
@reg
def ach_abacaxi():
    S = Sculpt('b'); S.ell((0, .8, 0), (.6, .78, .6), 'f2a92c', k=.05); q = lambda P: np.minimum(np.abs(np.sin(ang(P) * 5 + P[:, 1] * 5)), np.abs(np.sin(ang(P) * 5 - P[:, 1] * 5))); S.paint(lambda P: np.maximum(q(P) * .1 - .018, P[:, 1] - 1.52), 'a8621a', soft=.02)
    for i in range(14): a = i * 2.4; t = i / 14; o = V(np.cos(a) * .24 * (1 - t), 1.45 + t * .3, np.sin(a) * .24 * (1 - t)); cone(S, o, o + V(np.cos(a) * .6 * (1 - t), .55 + t * .45, np.sin(a) * .6 * (1 - t)), .12, ['4f9a3c', '6fbf4a'][i % 2], rb=.02, k=.02)
    olho(S, V(-.2, .95, -.55), V(-.25, .05, -1), .24); olho(S, V(.2, .95, -.55), V(.25, .05, -1), .24); return S
@reg
def ach_garapa():
    S = Sculpt('b'); S.add(lambda P: np.maximum(rad(P) - .42 - .13 * P[:, 1] / 1.5, np.abs(P[:, 1] - .85) - .75) - .03, 'cfe8c8', 0); S.paint(lambda P: P[:, 1] - 1.32, 'a9c23c'); S.paint(lambda P: np.maximum(P[:, 1] - 1.42, 1.28 - P[:, 1]), 'e8f0b0'); S.carve(lambda P: np.maximum(rad(P) - .46, 1.45 - P[:, 1]), 'a9c23c')
    S.cap((.12, .9, 0), (.42, 2.35, 0), .07, 'e23b52', k=0); S.paint(lambda P: np.maximum(np.abs(((P[:, 1] + 9) % .3) - .15) - .06, 1.66 - P[:, 1]), 'ffffff'); S.torus((-.5, 1.6, 0), .24, .07, '8fd04a', k=.01, R=rotm(rx=1.5708)); S.ell((-.5, 1.6, 0), (.23, .23, .05), 'e8ffb0', k=0)
    [S.paint(lambda P, x=x, y=y: np.maximum(np.hypot(P[:, 0] - x, P[:, 1] - y) - .05, P[:, 2]), 'f4ffd0') for x, y in ((-.2, .5), (.1, .8), (-.05, 1.1), (.25, .45))]; return S
@reg
def ach_sempreviva():  # broche de sempre-viva: a flor que não murcha, presente da Serra
    S = Sculpt('b'); S.cap((0, .05, .1), (0, 1.1, .1), .06, '7a8a4a', k=.03)
    for k_, (n, r, c) in enumerate(((13, .72, 'fff6e0'), (11, .52, 'ffe3c0'), (8, .34, 'f7c98c'))):
        for i in range(n): a = i * TAU / n + k_ * .2; S.ell((np.cos(a) * r, 1.4 + np.sin(a) * r, -.05 - k_ * .1), (.26, .1, .06), c, k=.01, R=rotm(rz=a))
    S.ell((0, 1.4, -.28), (.2, .2, .1), 'd9822c', k=.02); folhinha(S, (0, .5, .1), (.5, .85, .1), .13, '8a9a55'); return S
if __name__ == '__main__':
    from multiprocessing import Pool
    with Pool(4) as p: p.map(salva, sys.argv[1:] or list(C), chunksize=1)

# Peças de quem usa um achado: casca de banana, pé de feijão, abóbora de se esconder. SAI=out/ STEP=.05 FACES=3000 python3 usos.py nome...
from achados import *
from achados import folhinha
from base4 import C
@reg
def uso_casca():
    S = Sculpt('b'); S.ell((0, .42, 0), (.3, .3, .3), 'ffd23c', k=.05); S.cap((0, .5, 0), (.05, 1.05, .02), .13, 'e8b82a', rb=.09, k=.06); S.paint(lambda P: .95 - P[:, 1], '5a3a1e', soft=.05)
    for i in range(4):
        a = i * TAU / 4 + .35; d = V(np.cos(a), 0, np.sin(a)); s = V(-d[2], 0, d[0]); p = curva([tuple(d * .1 + V(0, .55, 0)), tuple(d * .62 + V(0, .5, 0)), tuple(d * 1.15 + V(0, .16, 0)), tuple(d * 1.75 + V(0, .1 + .12 * (i % 2), 0))]); n = len(p)
        for j in range(n - 1):
            t = j / (n - 1); m = (p[j] + p[j + 1]) / 2; e = p[j + 1] - p[j]; L = np.linalg.norm(e); e = e / L; u = np.cross(s, e); S.ell(m, (.36 * (1 - .72 * t ** 2), L * .8, .085), 'ffd23c', k=.05, R=np.stack([s, e, u], 1))
        S.paint(lambda P, q=p[-1]: np.linalg.norm(P - q, axis=1) - .17, '5a3a1e', soft=.05); S.paint(lambda P, d=d, s=s: np.maximum(np.abs(P @ s) - .03, .5 - P @ d), 'e0a018', soft=.03)
    S.paint(lambda P: np.maximum(rad(P) - .3, .62 - P[:, 1]), 'fff2b8', soft=.08); return S
@reg
def uso_pe():
    S = Sculpt('b'); p = curva([(0, 0, 0), (.45, 1.6, .3), (-.35, 3.4, -.25), (.35, 5.4, .2), (-.1, 7.6, 0)]); n = len(p)
    for j in range(n - 1): t = j / (n - 1); S.cap(p[j], p[j + 1], .42 - .24 * t, '5fae3a', k=.06)
    q = [p[int(k * (n - 1) / 40)] for k in range(41)]
    for k in range(40): a = k * .85; b = a + .85; r1 = .5 - .2 * k / 40; S.cap(q[k] + V(np.cos(a) * r1, 0, np.sin(a) * r1), q[k + 1] + V(np.cos(b) * r1, 0, np.sin(b) * r1), .11, '8fd04a', k=.03)
    for k, (h, a) in enumerate(((.22, .4), (.36, 2.7), (.5, 4.9), (.64, 1.2), (.78, 3.4), (.9, 5.6))):
        b = p[int(h * (n - 1))]; d = V(np.cos(a), .35, np.sin(a)); folhinha(S, tuple(b), tuple(b + d * (1.9 - .7 * h)), .55 - .16 * h, '4f9a3c', .22)
    for k, (h, a) in enumerate(((.3, 1.6), (.56, 6.0), (.7, 2.4))): b = p[int(h * (n - 1))] + V(np.cos(a) * .6, -.2, np.sin(a) * .6); S.cap(b, b + V(.05, -.75, 0), .15, 'b8e06a', k=.04); [S.ell(b + V(.03 * j, -.2 * j - .1, 0), (.18,) * 3, 'c8ec7a', k=.03) for j in range(4)]
    for a in (0, 2.1, 4.2): S.ell((np.cos(a) * .7, .08, np.sin(a) * .7), (.5, .16, .34), '7a5230', k=.08)
    return S
@reg
def uso_abobora():
    S = Sculpt('b')
    for i in range(10): a = i * TAU / 10; S.ell((np.cos(a) * 1.35, 1.85, np.sin(a) * 1.35), (1.02, 1.75, 1.02), ['f08a24', 'e87c1a'][i % 2], k=.05)
    S.ell((0, 1.85, 0), (1.7, 1.6, 1.7), 'e87c1a', k=.05); S.paint(lambda P: np.minimum(np.abs(np.sin(ang(P) * 5 + 1.5708)) * rad(P) - .1, 9), 'c4600e', soft=.08)
    # janelinha dos olhos: escuro lá dentro e dois olhos espiando
    S.carve(lambda P: np.maximum(d_ell(P, V(0, 2.3, -2.25), V(1.1, .42, .62)), P[:, 2] + 1.0), '2a1206'); S.paint(lambda P: np.maximum(d_ell(P, V(0, 2.3, -2.2), V(1.12, .46, .8)), -(P[:, 2] + 2.28)), '2a1206', soft=.04)
    for x in (-.45, .45): S.ell((x, 2.28, -1.52), (.34, .36, .3), 'fffaf0', k=0); olho(S, V(x * .93, 2.28, -1.84), V(0, 0, -1), .4)
    S.torus((0, 3.32, 0), .85, .1, '8a4a10', k=.03); p = curva([(0, 3.3, 0), (.1, 3.9, .05), (.5, 4.25, .1)]); [S.cap(p[j], p[j + 1], .3 - .1 * j / len(p), '5f8f3a', k=.05) for j in range(len(p) - 1)]
    folhinha(S, (.1, 3.5, 0), (1.3, 3.75, -.3), .42, '6fae4a', .2); S.torus((-.75, 3.55, .1), .28, .06, '8fc46a', k=.02, R=rotm(rx=1.3)); return S
if __name__ == '__main__':
    from multiprocessing import Pool
    with Pool(3) as p: p.map(salva, sys.argv[1:], chunksize=1)

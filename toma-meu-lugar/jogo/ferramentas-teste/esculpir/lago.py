# Lago do quintal: lambari de rabo vermelho e pedras de beira com limo na linha da água. python3 lago.py nomes
import sys, os, json
src=open('miudezas.py').read(); exec(src[:src.index("if __name__")])
@reg
def mi_lambari():  # peixinho prateado, rabo vermelho, faixa verde-água
    S = Sculpt('mi_lambari'); S.ell((0, .42, 0), (.2, .36, .78), 'cfe0dc', k=0); S.ell((0, .5, -.45), (.17, .27, .36), 'bcd4cc', k=.12)
    S.paint(lambda P: np.maximum(.56 + .03 * np.sin(P[:, 2] * 9) - P[:, 1], P[:, 2] - .62), '5f8f7c', soft=.06); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .47) - .035, np.abs(P[:, 2] - .15) - .45), '3fb8a8', soft=.03)
    S.paint(lambda P: np.maximum(P[:, 1] - .24, np.abs(P[:, 2]) - .55), 'f4f2e4', soft=.08)
    for s in (.32, -.32): S.ell((0, .42 + s * .72, .95), (.035, .13, .3), 'e0482e', k=.05, R=rotm(rx=-s * 1.5))
    S.ell((0, .82, .05), (.03, .17, .2), 'e87a3c', k=.04, R=rotm(rx=-.5)); S.ell((0, .1, .3), (.03, .12, .14), 'e0482e', k=.04)
    for s in (1, -1): S.ell((s * .2, .36, -.2), (.03, .07, .16), 'e87a3c', k=.03, R=rotm(ry=s * .5)); S.ell((s * .15, .53, -.52), (.06, .1, .1), 'fff6da', k=0); S.paint(lambda P, s=s: np.linalg.norm(P - V(s * .21, .53, -.53), axis=1) - .06, '1c1a22')
    S.cap((0, .4, -.82), (0, .38, -.78), .05, 'a8c0b8', k=.03); return S
def beira(n, sd, L):
    S = Sculpt(n); r = rnd(sd)
    for x, z, q in L:
        c = V(x, q * .42, z); cor = ['8f8a86', 'a39c92', '7f7c80'][int(r.integers(3))]; S.ell(tuple(c), (q, q * .66, q * .82), cor, k=.02, R=rotm(ry=r.uniform(0, 3)))
        for _ in range(5): d = r.normal(size=3); d /= np.linalg.norm(d); S.ell(tuple(c + d * V(q, q * .6, q * .8) * .55), (q * .5, q * .36, q * .46), cor, k=q * .22)
        for i in range(3): a = i * 2.1 + x; S.ell(tuple(c + V(np.cos(a) * q * .5, q * .3, np.sin(a) * q * .42)), (q * .42, q * .24, q * .36), cor, k=q * .06)
    S.paint(lambda P: .3 + .08 * np.sin(P[:, 0] * 5 + P[:, 2] * 3) - P[:, 1] + .0 if False else P[:, 1] - .3 - .08 * np.sin(P[:, 0] * 5 + P[:, 2] * 3), '4c6a3c', soft=.1)
    S.paint(lambda P: 1.02 + .1 * np.sin(P[:, 0] * 4.1) * np.sin(P[:, 2] * 5.3) - P[:, 1], '86a04c', soft=.08); return S
@reg
def pedralago1(): return beira('pedralago1', 3, ((0, 0, 1.3), (1.6, .35, .75), (-1.35, .5, .6)))
@reg
def pedralago2(): return beira('pedralago2', 8, ((0, 0, 1.05), (-1.2, -.2, .8), (.95, .7, .5), (1.4, -.3, .38)))
if __name__ == '__main__':
    for nm in sys.argv[1:]: S = C[nm](); g = nm.startswith('pedra'); json.dump({'ilha_' + nm: S.build('out/ilha_' + nm, step=.05 if g else .026, faces=900 if g else 520, tex=512 if g else 256)}, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, flush=True)

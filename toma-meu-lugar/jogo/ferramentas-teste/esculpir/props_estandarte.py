# Mastro do estandarte de quem manda no lugar. Uso: python3 props_estandarte.py mastro
from props import *
C.clear()
@reg
def mastro():  # bambu de verdade numa lata de tinta velha, travessa amarrada com corda, tampinhas penduradas, fitas e um galo de cata-vento em cima
    S = Sculpt('mastro')
    S.cyl((0, .62, 0), .86, .6, 'dfe3e6', rad=.08, k=0)
    for y in (.16, .62, 1.12): S.torus((0, y, 0), .86, .055, 'b9c0c6', k=.03)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .62) - .36, .7 - rad(P)), 'e2583e'); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .62) - .27 - .06 * np.sin(ang(P) * 7), .7 - rad(P)), 'fff3d6')
    S.paint(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 1] - .62) - .2, P[:, 2] + .5), '2f8fd0')
    S.paint(lambda P: np.minimum.reduce([np.maximum(np.abs(ang(P) - a) - .06, l - P[:, 1]) for a, l in ((-2.1, .35), (-.9, .66), (.4, .2), (1.6, .5), (2.7, .3))]) * .8 + np.where(rad(P) < .7, 9, 0) , 'f4b52c')
    S.torus((0, 1.2, 0), .5, .3, '6b4327', k=.06); S.ell((0, 1.2, 0), (.7, .2, .7), '7a4e2e', k=.1)
    r = np.random.default_rng(4)
    for i in range(9):
        a = i * 2.4; c = V(np.cos(a) * .6, 1.42 + .12 * (i % 3), np.sin(a) * .6); leafblade(S, (np.cos(a) * .4, 1.2, np.sin(a) * .4), (np.cos(a), 1.1, np.sin(a)), .62, .13, '4f9a3e', col2='7cc256')
        if i % 2 == 0: [S.ell(c + V(np.cos(b) * .12, .16, np.sin(b) * .12), (.1, .06, .1), ['ff6f8e', 'ffd23f', 'ffffff'][i // 2 % 3], k=.02) for b in np.arange(0, 6.2, 1.25)]; S.ell(c + V(0, .2, 0), (.07, .07, .07), 'e8902a', k=.01)
    ys = [1.1, 2.7, 4.3, 5.9, 7.5, 9.1, 10.1]
    for a, b in zip(ys, ys[1:]): S.cap((0, a, 0), (0, b, 0), .22, 'd9b45c', rb=.19, k=.02); S.torus((0, b, 0), .2, .06, '9c7a2e', k=.03)
    S.paint(lambda P: np.maximum(np.sin(ang(P) * 5 + P[:, 1]) * .1 + .06, np.maximum(rad(P) - .3, 1.6 - P[:, 1])), 'c39a42', soft=.05)
    S.cap((-2.95, 9.0, -.3), (2.95, 9.0, -.3), .15, 'cfa850', k=0); [S.torus((x, 9.0, -.3), .15, .05, '9c7a2e', k=.02, R=rotm(rz=1.5708)) for x in (-2.2, -1.1, 1.1, 2.2)]
    for j in range(4): S.torus((0, 8.78 + j * .14, -.12), .3, .06, 'e9d3a0', k=.02, R=rotm(rz=.5 * (1 if j % 2 else -1)))
    for sx in (-1, 1):  # ponta: cabaça, fitas e tampinhas
        S.ell((sx * 3.1, 9.0, -.3), (.26, .24, .24), 'e2583e', k=.02); S.ell((sx * 3.36, 9.0, -.3), (.13, .13, .13), 'ffd23f', k=.02)
        for j, (c, L, dx) in enumerate((('2f8fd0', 3.0, .1), ('ffd23f', 2.4, .3), ('e8437a', 2.7, -.1), ('3fae5a', 2.0, .45))):
            p = [(sx * (2.98 + dx * t + .14 * np.sin(t * 4 + j)), 8.95 - L * t, -.3 + .16 * np.sin(t * 5 + j * 2)) for t in np.linspace(0, 1, 7)]
            for a, b in zip(p, p[1:]): m = (V(*a) + V(*b)) / 2; S.rbox(m, (.1, np.linalg.norm(V(*b) - V(*a)) / 2 + .03, .035), .03, c, k=.02, R=rotm(rz=float(np.arctan2(b[0] - a[0], a[1] - b[1]))))
    # galinho de cata-vento
    S.cap((0, 10.0, 0), (0, 10.5, 0), .06, '8c98a4', k=.02); S.ell((0, 10.95, 0), (.62, .4, .2), 'fff6e4', k=0); S.cap((-.42, 11.05, 0), (-.56, 11.62, 0), .2, 'fff6e4', rb=.17, k=.12); S.ell((-.6, 11.72, 0), (.2, .19, .17), 'fff6e4', k=.06)
    cone(S, (-.76, 11.7, 0), (-1.06, 11.62, 0), .09, 'f2a02c') if 'cone' in globals() else S.cap((-.76, 11.7, 0), (-1.04, 11.62, 0), .08, 'f2a02c', rb=.03, k=.01)
    for i, x in enumerate((-.7, -.58, -.44)): S.ell((x, 11.93 + .05 * (i == 1), 0), (.09, .13, .06), 'd8302c', k=.03)
    S.ell((-.74, 11.5, 0), (.07, .12, .06), 'd8302c', k=.02)
    for i, (c, h) in enumerate((('d8302c', 1.0), ('2f8fd0', .86), ('ffd23f', .7), ('3fae5a', .5))): p = [(.45 + .55 * t + .1 * i * t, 11.05 + h * np.sin(t * 2.4) * (1 - .12 * i), .02 * i) for t in np.linspace(0, 1, 5)]; [S.cap(a, b, .13 - .02 * k, c, rb=.12 - .02 * k, k=.03) for k, (a, b) in enumerate(zip(p, p[1:]))]
    S.paint(lambda P: np.hypot(P[:, 0] + .66, P[:, 1] - 11.76) - .045, '201018'); return S
if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); out = {'ilha_' + nm: S.build('out/ilha_' + nm, step=float(os.environ.get('STEP', .06)), faces=int(os.environ.get('FACES', 9000)), tex=int(os.environ.get('TEX', 1024)))}
        json.dump(out, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, out, flush=True)

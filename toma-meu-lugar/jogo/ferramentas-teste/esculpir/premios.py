# Prêmios que saem das rodas: saquinho de chita estourando de moeda, ficha de tampinha, luva remendada
import sys, os, json
src=open('rodas.py').read(); exec(src[:src.index('@reg')])
def reg(f): C[f.__name__] = f; return f
@reg
def presaco():
    S = Sculpt('presaco'); S.ell((0, .82, 0), (.98, .8, .9), 'c8322a', k=0); S.ell((0, .3, 0), (1.02, .32, .95), 'c8322a', k=.25); S.cap((0, 1.3, 0), (0, 1.62, 0), .5, 'c8322a', rb=.44, k=.25)
    r = np.random.default_rng(4)
    for j in range(26):  # flor de chita pintada em volta
        a = j * 2.399; y = .12 + 1.2 * (j / 26); c = V(np.sin(a) * .98, y, -np.cos(a) * .9); cor = ['fff3e0', 'ffd23f', '7fd0c4'][j % 3]
        for k in range(5): q = k * TAU / 5 + j; d = V(np.cos(q) * np.cos(a), np.sin(q), np.cos(q) * np.sin(a)) * .12; S.paint(lambda P, c=c + d: np.linalg.norm(P - c, axis=1) - .1, cor)
        S.paint(lambda P, c=c: np.linalg.norm(P - c, axis=1) - .07, '3f7a3a' if j % 2 else 'f29a1f')
    S.torus((0, 1.62, 0), .47, .085, 'e8c98a', k=.02); S.torus((0, 1.72, 0), .46, .06, 'd0a85c', k=.02)
    for s in (1, -1): S.cap((.1 * s, 1.66, -.5), (.42 * s, 1.36, -.78), .055, 'e8c98a', k=.02); S.cap((.1 * s, 1.66, -.5), (.34 * s, 1.86, -.72), .05, 'e8c98a', k=.02); S.ell((.42 * s, 1.32, -.8), (.09, .11, .09), 'c8322a', k=.02)
    for j in range(22): a = j * TAU / 22; S.cap((np.cos(a) * .42, 1.74, np.sin(a) * .42), (np.cos(a) * .74, 2.12 + .08 * (j % 2), np.sin(a) * .74), .1, 'd84338' if j % 2 else 'b02a24', rb=.1, k=.1)
    for j, (x, y, z, rx, rz) in enumerate([(0, 2.1, 0, .3, .2), (.32, 2.22, -.2, 1.0, .5), (-.34, 2.2, -.12, .9, -.6), (.06, 2.42, -.24, 1.25, .15), (-.1, 2.3, .28, -.7, .2), (1.2, .12, -.62, .12, 0), (.86, .13, -1.02, -.1, .1), (-1.12, .12, -.7, .1, -.1)]):
        R = rotm(rx=rx, rz=rz); S.cyl((x, y, z), .34, .06, 'f2b42c', rad=.03, k=0, R=R); S.torus((x, y, z), .27, .05, 'ffd76a', k=.0, R=R); S.torus((x, y, z), .345, .035, 'b97a14', k=0, R=R)
    return S
@reg
def preficha():  # tampinha de garrafa: aba dentada, pé de galinha no meio
    S = Sculpt('preficha'); Rz = rotm(rx=1.5708); S.cyl((0, 1, 0), .92, .2, '1f8a86', rad=.08, k=0, R=Rz)
    for i in range(21): a = i * TAU / 21; S.cap((np.sin(a) * .93, 1 + np.cos(a) * .93, -.12), (np.sin(a) * 1.06, 1 + np.cos(a) * 1.06, .2), .1, '1f8a86' if i % 2 else '2aa39c', rb=.12, k=.04)
    for z in (-.21, .21): S.cyl((0, 1, z * .8), .72, .05, 'fff3dc', rad=.03, k=0, R=Rz); S.torus((0, 1, z), .72, .05, 'f2b42c', k=0, R=Rz)
    for z in (-.24, .24):
        for b in ((0, 1.46), (.38, 1.3), (-.38, 1.3)): S.cap((0, .92, z), (b[0], b[1], z), .07, 'e8821e', rb=.05, k=.03)
        S.cap((0, .92, z), (0, .5, z), .075, 'e8821e', rb=.055, k=.03)
    return S
@reg
def preluva():  # luva de boxe de couro velho, com remendo de chita e cadarço
    S = Sculpt('preluva'); S.ell((0, 1.5, -.1), (.78, .72, .74), 'c8322a', k=0); S.ell((0, 1.2, -.42), (.7, .5, .52), 'd23c32', k=.2); S.cap((0, 1.1, .1), (0, .6, .12), .56, 'c8322a', rb=.46, k=.2)
    S.cap((.62, .95, -.1), (.72, 1.42, -.42), .24, 'b82a24', rb=.25, k=.06); S.cyl((0, .34, .12), .56, .3, 'f6ecd6', rad=.08, k=.03); S.torus((0, .12, .12), .56, .07, 'c8322a', k=.02); S.torus((0, .58, .12), .55, .05, '8a1c18', k=.02)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .34) - .06, np.hypot(P[:, 0], P[:, 2] - .12) - .7), '2f69b2'); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 0] + .22) - .26, np.abs(P[:, 1] - 1.62) - .24), P[:, 2] + .3), 'ffd23f')
    for x, y in ((-.36, 1.72), (-.1, 1.72), (-.23, 1.56), (-.36, 1.45), (-.1, 1.45)): S.paint(lambda P, x=x, y=y: np.maximum(np.hypot(P[:, 0] - x, P[:, 1] - y) - .06, P[:, 2] + .3), 'd8342e')
    for j in range(5): t = -.44 + j * .11; S.cap((t, 1.38, -.93 + abs(t) * .1), (t, 1.34, -.95), .02, '2a1c18', k=0)
    for j in range(4): y = .3 + j * .16; S.cap((-.16, y, .72 - .02 * j), (.16, y + .08, .72 - .02 * j), .04, 'fff6e2', k=.01); S.cap((.16, y, .72 - .02 * j), (-.16, y + .08, .72 - .02 * j), .04, 'fff6e2', k=.01)
    return S
if __name__ == '__main__':
    nm = sys.argv[1]; S = C[nm](); out = {'ilha_' + nm: S.build('out/ilha_' + nm, step=float(os.environ.get('STEP', .032)), faces=int(os.environ.get('FACES', 5000)), tex=512)}; json.dump(out, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, out)

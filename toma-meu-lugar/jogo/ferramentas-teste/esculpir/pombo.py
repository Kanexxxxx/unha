# Pombo-correio da Dona Chica: quepe azul, sacola de cartas e pescoço que muda de cor. Frente = -Z. python3 pombo.py nomes
import sys, os, json
src=open('miudezas.py').read(); exec(src[:src.index("if __name__")])
@reg
def pombocorpo():
    S = Sculpt('pombocorpo')
    S.ell((0, 0, .1), (.52, .5, .78), '7f95c4', k=0); S.ell((0, -.12, -.12), (.46, .4, .55), '94a8d2', k=.15)   # corpo e peito
    S.cap((0, .15, -.42), (0, .5, -.6), .27, '5f78b0', k=.18); S.ell((0, .8, -.72), (.36, .35, .36), '6d86bc', k=.1)   # pescoço e cabeça
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .42 - .06 * np.sin(P[:, 0] * 14)) - .13, P[:, 2] + .15), '2fa088', soft=.07)   # gola que brilha
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .22 - .05 * np.sin(P[:, 0] * 14 + 2)) - .08, P[:, 2] + .25), '8a5cc0', soft=.06)
    for i in range(-2, 3):   # leque do rabo
        S.ell((i * .15, .04 - abs(i) * .02, 1.06), (.11, .05, .42), '7088bc', k=.03, R=rotm(ry=-i * .22)); S.paint(lambda P, i=i: np.linalg.norm((P - V(i * .21, .03, 1.34)) * V(1, .5, 1.4), axis=1) - .12, '2e3f74', soft=.03)
    S.cap((0, .72, -1.02), (0, .64, -1.24), .1, '3a3f52', k=.03, r2=.04) if 'r2' in Sculpt.cap.__code__.co_varnames else S.cap((0, .72, -1.02), (0, .65, -1.22), .085, '3a3f52', k=.03)
    S.ell((0, .76, -1.05), (.1, .06, .08), 'f6f8ff', k=.02)   # a cera branca em cima do bico
    for s in (1, -1):
        S.ell((s * .2, .84, -.95), (.115, .15, .1), 'ffffff', k=0); S.paint(lambda P, s=s: np.linalg.norm((P - V(s * .2, .83, -1.05)) * V(1, .8, 1), axis=1) - .078, '1c1a2a'); S.paint(lambda P, s=s: np.linalg.norm(P - V(s * .17, .88, -1.07), axis=1) - .032, 'ffffff')
        S.cap((s * .2, -.4, .1), (s * .2, -.62, .02), .05, 'e8553c', k=.03)
        for t in (-.09, 0, .09): S.cap((s * .2, -.62, .02), (s * .2 + t, -.66, -.16), .035, 'e8553c', k=.02)
    # quepe
    S.ell((0, 1.1, -.7), (.35, .16, .34), '2447a8', k=0, R=rotm(rx=-.12)); S.ell((0, 1.2, -.68), (.39, .1, .38), '2f58c8', k=.03, R=rotm(rx=-.12)); S.ell((0, 1.06, -1.0), (.26, .035, .17), '18244c', k=.02, R=rotm(rx=.25))
    S.paint(lambda P: np.linalg.norm((P - V(0, 1.14, -1.02)) * V(1, 1, .6), axis=1) - .075, 'ffcf3a')
    # sacola de couro com carta saindo, alça cruzada no peito
    S.ell((.44, -.2, .12), (.17, .25, .3), 'e0a52c', k=0); S.ell((.49, -.08, .12), (.15, .14, .31), 'c98a1c', k=.02); S.ell((.62, -.17, .12), (.035, .05, .05), 'fff0b0', k=0)
    S.ell((.42, .1, .16), (.03, .17, .2), 'fdfcf4', k=0, R=rotm(rx=.25))
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .02 - P[:, 0] * -.62 + .0) - .055, np.maximum(P[:, 1] - .5, P[:, 2] - .45)), 'c23a2c', soft=.015)
    return S
def asa(n, s):
    S = Sculpt(n)
    S.ell((s * .42, 0, 0), (.48, .07, .34), '7f95c4', k=0); S.ell((s * .95, .02, .1), (.42, .055, .3), '8fa3d0', k=.1)
    for i in range(6):   # penas da ponta, cada uma aparece
        a = .1 + i * .2; S.ell((s * (1.42 - i * .2), 0, .32 + i * .055), (.1, .035, .36), ['2e3f74', '3a4d86', '4c62a0'][i % 3], k=.02, R=rotm(ry=s * (.75 - i * .14)))
    for z in (.02, .2): S.paint(lambda P, z=z: np.maximum(np.abs(P[:, 2] - z - .05) - .035, np.abs(P[:, 0] * s - .6) - .42), '2e3f74', soft=.02)
    return S
@reg
def pomboasa1(): return asa('pomboasa1', 1)
@reg
def pomboasa2(): return asa('pomboasa2', -1)
if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); c = nm == 'pombocorpo'; json.dump({'ilha_' + nm: S.build('out/ilha_' + nm, step=.022 if c else .028, faces=2200 if c else 520, tex=768 if c else 256)}, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, flush=True)

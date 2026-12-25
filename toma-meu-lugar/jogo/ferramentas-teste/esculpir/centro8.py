# O verso da geladeira-galinha: a grade quente onde a casa inteira seca meia, o motorzinho e o gato que mora nele
from centro4 import *
from base4 import curva
C_ = {}
FACES = {}
def ce(faces, step=.045, tex=1024):
    def d(f): C_[f.__name__] = f; FACES[f.__name__] = (faces, step, tex); return f
    return d
def fio(S, pts, r, cor, n=5):
    q = curva(pts, n); [S.cap(tuple(q[i]), tuple(q[i + 1]), r, cor, k=0) for i in range(len(q) - 1)]
def pregador(S, x, y, z, cor): [S.rbox((x + s * .035, y, z), (.03, .15, .05), .015, cor, k=0, R=rotm(rz=s * .1)) for s in (-1, 1)]

@ce(15000, .042)
def costaschoca():  # mesma origem e escala da geladeira (1 un = 2,5 studs); tudo pendurado atrás, z > 2.2
    S = Sculpt('costaschoca'); PR, P2, Z = '2e3038', '4a4e5a', 2.62
    # grade: quadro, arames em pé e a serpentina que vai e volta
    for s in (-1, 1): S.cap((s * 2.3, 2.1, Z), (s * 2.3, 6.35, Z), .075, PR, k=0); [S.cap((s * 2.3, y, Z), (s * 2.3, y, 2.2), .085, P2, k=0) for y in (2.5, 5.95)]
    for x in np.linspace(-1.95, 1.95, 9): S.cap((x, 2.2, Z - .1), (x, 6.25, Z - .1), .038, P2, k=0)
    ys = np.linspace(2.2, 6.25, 9)
    for i, y in enumerate(ys):
        S.cap((-2.2, y, Z), (2.2, y, Z), .07, PR, k=0)
        if i < 8: s = 1 if i % 2 == 0 else -1; fio(S, [(s * 2.2, y, Z), (s * 2.5, y + .12, Z), (s * 2.5, ys[i + 1] - .12, Z), (s * 2.2, ys[i + 1], Z)], .07, PR, 3)
    # motor num caixote de feira, com o cano de cobre subindo para a grade
    for y in (.16, .42): S.rbox((1.15, y, 3.35), (1.2, .1, .82), .03, 'c89458', k=0)
    for sx in (-1, 1):
        for sz in (-1, 1): S.rbox((1.15 + sx * 1.08, .3, 3.35 + sz * .7), (.1, .3, .1), .03, '9a6838', k=0)
    S.rbox((1.15, .56, 3.35), (1.22, .05, .84), .03, 'e0b070', k=0); S.paint(lambda P: np.maximum(np.abs((P[:, 0] % .4) - .2) * -1 + .185, np.maximum(np.abs(P[:, 1] - .56) - .1, 2.3 - P[:, 2])), '8a5a30')
    [S.cyl((1.15 + sx * .62, .68, 3.35 + sz * .42), .12, .16, '22242c', rad=.03, k=0) for sx in (-1, 1) for sz in (-1, 1)]; S.cyl((1.15, .98, 3.35), .84, .5, '3a3e48', rad=.16, k=0); S.ell((1.15, 1.2, 3.35), (.84, .3, .84), '3a3e48', k=.04); S.cyl((1.15, 1.02, 3.35), .93, .1, '6a7080', rad=.04, k=0); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - .86) - .1, np.abs(P[:, 0] - .95) - .3), 3.9 - P[:, 2]), 'f4ead0'); [S.paint(lambda P, y=y, w=w: np.maximum(np.maximum(np.abs(P[:, 1] - y) - .013, np.abs(P[:, 0] - .95) - w), 3.9 - P[:, 2]), '8a2a20') for y, w in ((.91, .22), (.86, .16), (.81, .2))]; S.rbox((2.05, 1.0, 3.35), (.22, .2, .24), .06, '22242c', k=.02); S.ell((2.28, 1.02, 3.35), (.06, .07, .07), 'e2432f', k=0)
    fio(S, [(.35, 1.1, 3.1), (-.1, 1.5, 3.0), (-.6, 1.6, 2.9), (-1.6, 1.75, 2.75), (-2.2, 2.2, Z)], .07, 'd8803a', 6)
    # o que a casa pôs para secar no quentinho
    def meia(x, y, cor, faixa, s=1):
        S.cap((x, y - .1, Z + .16), (x, y - 1.0, Z + .2), .2, cor, k=.03); S.cap((x, y - 1.0, Z + .2), (x + s * .36, y - 1.22, Z + .24), .2, cor, k=.06)
        S.paint(lambda P: np.maximum(np.maximum(np.sin((P[:, 1] - y) * 15) * .05, np.hypot(P[:, 0] - x, P[:, 2] - Z - .18) - .3), np.maximum(P[:, 1] - y - .02, y - .92 - P[:, 1])), faixa); S.ell((x + s * .44, y - 1.25, Z + .25), (.18, .18, .2), faixa, k=0); S.torus((x, y - .03, Z + .16), .19, .06, faixa, k=.02); pregador(S, x, y + .1, Z + .12, 'e8b45a')
    meia(-1.85, 5.75, 'fff4e0', 'e2432f'); meia(-1.2, 5.75, 'fff4e0', 'e2432f'); meia(1.95, 3.75, '3a8ac8', 'ffd23a', -1)
    # a meia que perdeu o par ficou com cara de quem espera
    for s in (-1, 1): S.ell((1.95 + s * .105, 3.2, Z + .37), (.1, .12, .06), 'ffffff', k=0); S.paint(lambda P, s=s: np.maximum(np.hypot(P[:, 0] - 1.95 - s * .085, P[:, 1] - 3.17) - .05, Z + .37 - P[:, 2]), '20242c')
    # camisetinha amarela com um pintinho
    yy = 5.72; cz = Z + .2; A = 'ffc72e'
    S.rbox((.55, yy - .85, cz), (.66, .82, .1), .09, A, k=0)
    for s in (-1, 1): S.rbox((.55 + s * .86, yy - .42, cz), (.36, .27, .1), .08, A, k=.05, R=rotm(rz=-s * .5)); S.paint(lambda P, s=s: np.maximum(np.maximum(np.abs((P[:, 0] - .55) * s - 1.14 + (yy - .55 - P[:, 1]) * .3) - .05, np.abs(P[:, 1] - yy + .5) - .5), 2.6 - P[:, 2]), '2f8a4a'); pregador(S, .55 + s * .42, yy + .08, cz - .02, 'c8583a')
    S.ell((.55, yy, cz + .02), (.27, .15, .14), '2f8a4a', k=.02); S.ell((.55, yy + .02, cz + .08), (.2, .1, .14), '8a5a10', k=0)
    fr = lambda P: 2.75 - P[:, 2]; el = lambda P, x, y, rx, ry: (np.hypot((P[:, 0] - x) / rx, (P[:, 1] - y) / ry) - 1) * min(rx, ry)
    pi = lambda x, y, rx, ry, c: S.paint(lambda P: np.maximum(el(P, x, y, rx, ry), fr(P)), c)
    pi(.55, yy - .9, .36, .36, 'e2432f'); pi(.55, yy - .92, .3, .29, 'fff8e8'); [pi(.55 + j * .09, yy - .6 + .02 * (j == 0), .045, .09, 'fff8e8') for j in (-1, 0, 1)]; [pi(.55 + s_ * .11, yy - .88, .05, .07, '20242c') for s_ in (-1, 1)]; pi(.55, yy - .99, .075, .05, 'f4802a')
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - yy + 1.5) - .05, np.maximum(np.abs(P[:, 0] - .55) - .8, 2.7 - P[:, 2])), '2f8a4a')
    # tênis lavado, pendurado pelo cadarço
    tx, ty = -1.35, 3.55; fio(S, [(tx - .12, ty - .62, Z + .3), (tx - .2, ty - .1, Z + .14), (tx, ty + .1, Z + .1), (tx + .2, ty - .1, Z + .14), (tx + .1, ty - .62, Z + .3)], .035, 'fff8ee', 4)
    R = rotm(rz=-.5); b = V(tx, ty - .85, Z + .3); at = lambda *q: tuple(b + R @ V(*q))
    S.ell(at(-.05, 0, 0), (.5, .22, .2), 'e2432f', k=0, R=R); S.ell(at(-.28, .15, 0), (.25, .22, .19), 'e2432f', k=.08, R=R); S.rbox(at(0, -.2, 0), (.55, .075, .22), .06, 'fff8ee', k=0, R=R); S.ell(at(.38, -.06, 0), (.18, .16, .2), 'fff8ee', k=.02, R=R); S.ell(at(-.28, .33, 0), (.16, .06, .13), '4a2028', k=0, R=R); q_ = lambda P: (P - b) @ R; na = lambda P: np.maximum(np.max(np.abs(q_(P)) - V(.62, .5, .32), axis=1), Z + .085 - P[:, 2])
    S.paint(lambda P: np.maximum(na(P), q_(P)[:, 1] + .13), 'fff8ee'); S.paint(lambda P: np.maximum(np.maximum(na(P), -.13 - q_(P)[:, 1]), q_(P)[:, 1] - .3), 'e2432f'); S.paint(lambda P: np.maximum(np.maximum(na(P), -.13 - q_(P)[:, 1]), .3 - q_(P)[:, 0]), 'fff8ee')
    S.paint(lambda P: np.maximum(np.maximum(na(P), np.abs(q_(P)[:, 1] + .2) - .02), -9), '3a8ac8'); [S.paint(lambda P, j=j: np.maximum(np.maximum(na(P), np.abs(q_(P)[:, 0] + .04 - j * .1 - .3 * q_(P)[:, 1]) - .022), np.maximum(-.02 - q_(P)[:, 1], q_(P)[:, 1] - .22)), 'fff8ee') for j in range(3)]
    # pano de prato xadrez dobrado na barra de baixo
    S.rbox((.35, 2.72, Z + .16), (.62, .52, .07), .05, 'fff8ee', k=0, R=rotm(rz=.03)); [S.paint(lambda P, a=a, c0=c0, h=h: np.maximum(np.maximum(np.abs(((P[:, a] - c0 + 9) % .31) - .155) - .045, np.abs(P[:, 0] - .35) - .66), np.maximum(np.abs(P[:, 1] - 2.72) - .57, 2.68 - P[:, 2])), c) for a, c0, h, c in ((0, .35, 0, '3a8ac8'), (1, 2.7, 0, '3a8ac8'))]; [pregador(S, .35 + s * .45, 3.24, Z + .14, 'e8b45a') for s in (-1, 1)]
    return S

@ce(7000, .02)
def gatomotor():  # gato rajado enrolado em cima do motor: 1 un = 1 stud antes da escala; frente -Z, base em y=0
    S = Sculpt('gatomotor'); L, E, C = 'f0963a', 'b8581c', 'ffe8c4'
    S.ell((.12, .5, .08), (1.12, .52, .74), L, k=0); S.ell((.62, .58, .1), (.6, .5, .62), L, k=.12); S.ell((.1, .3, -.42), (.8, .28, .32), C, k=.12)
    # rajado nas costas: tigrado em arcos, nunca reto
    S.paint(lambda P: np.maximum(np.maximum(.34 - np.abs(np.sin(P[:, 0] * 5.4 + .7 * np.sin(P[:, 2] * 4))) * -1 * -1, .52 - P[:, 1]) * 1.0, -.6 - P[:, 0]) if False else np.maximum(np.maximum(np.abs(((P[:, 0] + .12 * np.sin(P[:, 2] * 5) + 9) % .42) - .21) - .075 * (P[:, 1] - .38), .55 - P[:, 1]), -.55 - P[:, 0]), E)
    # cabeça deitada na pata, de lado
    h = V(-.78, .5, -.38); R = rotm(rz=.16) @ rotm(ry=.22); at = lambda *q: tuple(h + R @ V(*q))
    S.ell(tuple(h), (.52, .43, .44), L, k=.05, R=R); [S.ell(at(s * .16, -.12, -.36), (.2, .15, .14), C, k=.05, R=R) for s in (-1, 1)]; S.ell(at(0, -.2, -.3), (.18, .12, .14), C, k=.05)
    for s in (-1, 1):
        [S.cap(at(s * (.14 + .1 * i), .26 - .035 * i, .03), at(s * (.34 + .012 * i), .56 - .02 * i, .05), .1, L, rb=.035, k=.05) for i in range(4)]; S.paint(lambda P, s=s: (lambda q: np.maximum(np.maximum(np.abs(q[:, 0] * s - .31) + (q[:, 1] - .36) * .55 - .085, .36 - q[:, 1]), q[:, 2] + .015))((P - h) @ R), 'ff9a9a')
        S.paint(lambda P, s=s: (lambda q: np.maximum(np.maximum(np.abs(q[:, 1] - .03 + 1.6 * (q[:, 0] - s * .2) ** 2 - .02) - .03, np.abs(q[:, 0] - s * .2) - .13), q[:, 2] + .2))((P - h) @ R), '4a2010')   # olho fechado, sorrindo
        [S.cap(at(s * .28, -.1 + j * .05, -.4), at(s * .66, -.16 + j * .13, -.44), .02, 'fff8ee', k=0) for j in range(3)]
    S.ell(at(0, -.03, -.49), (.06, .045, .04), 'f06a7a', k=0); [S.paint(lambda P, s=s: (lambda q: np.maximum(np.maximum(np.abs(np.hypot(q[:, 0] - s * .075, q[:, 1] + .1) - .075) - .018, q[:, 1] + .1), q[:, 2] + .3))((P - h) @ R), '6a3018') for s in (-1, 1)]
    S.paint(lambda P: (lambda q: np.maximum(np.maximum(np.abs(np.abs(q[:, 0]) - .1 * (q[:, 1] > -9)) - .025, np.abs(q[:, 1] - .3) - .1), q[:, 2] + .05))((P - h) @ R), E); S.paint(lambda P: (lambda q: np.maximum(np.maximum(np.abs(q[:, 0]) - .028, np.abs(q[:, 1] - .3) - .13), q[:, 2] + .05))((P - h) @ R), E)
    S.cap((-.45, .14, -.62), (-1.15, .13, -.66), .13, C, k=.04); S.cap((-.2, .16, -.6), (-.5, .15, -.78), .13, C, k=.04)
    # rabo dando a volta no corpo, pendurado para fora do motor
    q = curva([(1.1, .4, .1), (1.42, .28, -.3), (1.15, .2, -.68), (.6, .16, -.86), (.2, .0, -.96), (.05, -.42, -1.0), (.12, -.78, -.98)], 5); n = len(q) - 1
    [S.cap(tuple(q[i]), tuple(q[i + 1]), .15 - .03 * i / n, C if i > n - 5 else (E if i % 5 in (0, 1) else L), k=.03) for i in range(n)]
    return S
@ce(12000, .035)
def rabochoca():  # rabo de espanador: nove espanadores de pena de verdade; pivô no pé do leque (1 un = 2,5 studs)
    S = Sculpt('rabochoca'); g = rg(8); CS = (('e8485a', 'ff8a90'), ('f4b82a', 'ffe07a'), ('3a8ac8', '7cc4f0'), ('4aa85a', '9ada80'), ('fff0dc', 'ffffff'))
    S.ell((0, .35, -.05), (.75, .5, .22), '86bca8', k=0)
    for i, a in enumerate(np.linspace(-1.2, 1.2, 9)):
        d = U3((np.sin(a), np.cos(a) * .95 + .1, .5)); b = V(np.sin(a) * .55, .15 + .1 * np.cos(a), .02); u = U3(np.cross(d, V(0, 0, 1))); w = np.cross(d, u); c, c2 = CS[i % 5]; L = 1.45 + .25 * (i % 2)
        S.cap(tuple(b), tuple(b + d * L), .075, 'c08a4c', k=0); S.cap(tuple(b + d * (L - .12)), tuple(b + d * (L + .12)), .15, 'e8b45a', k=0); o = b + d * L
        for r, n, l, ab, cor in ((0, 7, .95, .62, c), (.28, 6, 1.1, .4, c), (.6, 4, 1.15, .2, c2)):
            for j in range(n):
                t = j * TAU / n + r * 2 + i; f = u * np.cos(t) + w * np.sin(t); p0 = o + d * (.05 + r) + f * .06; m = p0 + (d + f * ab) * l * .55; p1 = p0 + (d * (1 - ab * .25) + f * ab * .8) * l; S.cap(tuple(p0), tuple(m), .07, cor, rb=.17, k=.0); S.cap(tuple(m), tuple(p1), .17, cor, rb=.05, k=.0)
    return S
centro.C_.update(C_); centro.FACES = FACES

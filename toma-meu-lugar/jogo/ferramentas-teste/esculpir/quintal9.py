# Cada vão do quintal tem um dono, e cada luva de lançar sai de uma coisa da região para onde ela joga
from centro8 import *
C_ = {}
FACES = {}
def ce(faces, step=.045, tex=1024):
    def d(f): C_[f.__name__] = f; FACES[f.__name__] = (faces, step, tex); return f
    return d
def Sc(n): S = Sculpt(n); S.camadas = True; return S  # tinta nunca pega em peça posta depois dela
def rev(S, zs, rs, cor, k=0): S.add(lambda P: .8 * np.maximum(np.hypot(P[:, 0], P[:, 1]) - np.interp(P[:, 2], zs, rs), np.maximum(zs[0] - P[:, 2], P[:, 2] - zs[-1])), cor, k)
def boca(S, r, z1=.7, cor='241c26', z0=-.6):
    S.carve(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 1]) - r, P[:, 2] - z1), cor, .05); S.paint(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 1]) - r * 1.0, z0 - P[:, 2]), cor)
def anel(S, r, z, t, cor, k=.02): S.torus((0, 0, z), r, t, cor, k=k, R=RX)
def galinha(S, c, e=1, giro=0, cor='fff6ea', dorme=False, asa='f0dcc4'):
    R = rotm(ry=giro); c = V(*c); at = lambda *q: tuple(c + R @ V(*q) * e)
    S.ell(at(0, .3, .05), (.3 * e, .28 * e, .38 * e), cor, k=0, R=R); S.cap(at(0, .4, -.2), at(0, .72, -.28), .17 * e, cor, rb=.15 * e, k=.08 * e); [S.cap(at(j * .08, .42, .32), at(j * .16, .72 + .04 * (j == 0), .52), .1 * e, asa, rb=.05 * e, k=.03 * e) for j in (-1, 0, 1)]
    [S.ell(at(s * .28, .3, .08), (.07 * e, .17 * e, .24 * e), asa, k=.02 * e, R=R) for s in (-1, 1)]; [S.ell(at(0, .9 - j * .01, -.33 + j * .1), (.045 * e, .085 * e, .06 * e), 'e2382c', k=.01) for j in range(3)]
    S.cap(at(0, .72, -.4), at(0, .69, -.54), .055 * e, 'ffae2a', rb=.02 * e, k=0); S.ell(at(0, .6, -.44), (.04 * e, .07 * e, .04 * e), 'e2382c', k=0)
    for s in (-1, 1): (S.cap(at(s * .1, .76, -.42), at(s * .15, .755, -.36), .022 * e, '3a2018', k=0) if dorme else S.ell(at(s * .115, .77, -.39), (.042 * e, .052 * e, .035 * e), '20181c', k=0))
def telhinha(S, a, b, n, r, cor, c2, dz, y0, y1):  # chapa ondulada caindo em z
    pass

# ---------------------------------------------------------------- os vãos do quintal (1 un = 2,4 studs)
@ce(14000, .04)
def galinheiro():  # guarda-roupa velho que virou prédio de galinha: porta aberta, gaveta-berçário, rampa e telhado de zinco
    S = Sc('galinheiro'); W, W2, CL, IN = 'd9688a', 'b44a6c', 'fff0dc', '6a3448'
    [S.cap((sx * 1.55, 0, sz * .6), (sx * 1.5, 1.0, sz * .55), .11, '8a5a34', rb=.14, k=0) for sx in (-1, 1) for sz in (-1, 1)]
    S.rbox((0, 2.65, 0), (1.75, 1.75, .8), .1, W, k=0); S.rbox((0, 4.42, 0), (1.9, .12, .94), .06, W2, k=0); S.rbox((0, .95, 0), (1.88, .12, .92), .06, W2, k=0)
    S.carve(lambda P: d_rbox(P, V(0, 3.2, -.7), V(1.55, 1.05, 1.2), .08), IN, .02); S.rbox((0, 3.12, .05), (1.55, .06, .6), .02, 'e8b06a', k=0); S.rbox((0, 2.16, .05), (1.55, .06, .6), .02, 'e8b06a', k=0)
    for x in np.arange(-1.5, 1.6, .3): S.cap((x, 2.24, -.3 + .1 * np.sin(x * 9)), (x + .28, 2.27, -.52), .035, 'ffe08a', k=0); S.cap((x, 3.2, -.36), (x + .26, 3.24, -.54), .035, 'f0bc48', k=0)
    galinha(S, (-.85, 2.24, -.05), 1.0, .2); galinha(S, (.85, 2.24, -.05), 1.0, -.3, 'c8703a', True, 'a0502a'); galinha(S, (0, 3.18, -.05), .95, 0, '4a4250', False, '6a6070'); [S.ell((x, 3.3, -.25), (.12, .15, .12), c, k=0) for x, c in ((-1.05, 'fff0dc'), (-.8, 'e8b890'), (1.0, 'fff0dc'))]
    # portas abertas com coração vazado
    for s in (-1, 1):
        R = rotm(ry=-s * .5); o = V(s * 1.72, 3.2, -.85); m = o + R @ V(s * .55, 0, -.0); m = o + V(s * .5, 0, -.42); R = rotm(ry=s * .7)
        S.rbox(tuple(m), (.68, 1.08, .06), .05, W, k=0, R=R); q = lambda P, m=m, R=R: (P - m) @ R
        S.paint(lambda P, q=q: np.maximum(np.abs(np.max(np.abs(q(P)[:, :2]) - V(.52, .9), axis=1)) - .035, np.abs(q(P)[:, 2]) - .2), CL)
        S.paint(lambda P, q=q: (lambda u: np.maximum(np.sqrt(u[:, 0] ** 2 + (u[:, 1] * 1.15 - .75 * np.sqrt(np.abs(u[:, 0]) * .3)) ** 2) - .24, np.abs(u[:, 2]) - .2))(q(P)), CL)
        S.ell(tuple(m + R @ V(-s * .52, -.1, -.1)), (.07, .07, .07), 'f4c83a', k=0)
    # gavetas: uma entreaberta com pintinhos
    S.rbox((-.87, 1.55, -.84), (.76, .38, .08), .05, W2, k=0); S.rbox((.87, 1.5, -1.15), (.76, .38, .36), .05, W2, k=0); S.carve(lambda P: d_rbox(P, V(.87, 1.75, -1.15), V(.64, .32, .25), .04), IN, .02); [S.ell((x, y, -1.51 if x > 0 else -.94), (.08, .08, .06), 'f4c83a', k=0) for x, y in ((-.87, 1.55), (.87, 1.5))]
    for x, y in ((.5, 1.9), (.88, 1.98), (1.24, 1.9)): S.ell((x, y, -1.15), (.19, .2, .18), 'ffd83a', k=0); S.cap((x, y + .02, -1.31), (x, y, -1.42), .045, 'ff8a2a', rb=.015, k=0); [S.ell((x + s * .075, y + .07, -1.3), (.03, .04, .025), '20181c', k=0) for s in (-1, 1)]
    # rampa, telhado de zinco e catavento de galo
    R = rotm(rx=.72); S.rbox((-.6, 1.05, -1.75), (.36, .05, 1.42), .03, 'c08a4c', k=0, R=rotm(rx=-.72)); [S.rbox((-.6, 2.0 - j * .29, -.72 - j * .33), (.36, .05, .06), .02, '8a5a30', k=0, R=rotm(rx=-.72)) for j in range(1, 7)]
    S.add(lambda P: .7 * np.maximum(np.abs(P[:, 1] - 4.78 - .24 * P[:, 2] - .07 * np.sin(P[:, 0] * 13)) - .045, np.maximum(np.abs(P[:, 0]) - 2.15, np.abs(P[:, 2] + .05) - 1.25)), 'b8c4cc', 0); S.paint(lambda P: np.maximum(np.sin(P[:, 0] * 3 + 1) * np.sin(P[:, 2] * 4 + P[:, 0]) * -1 + .72, np.maximum(4.4 - P[:, 1], np.abs(P[:, 1] - 4.78 - .24 * P[:, 2]) - .16)), 'c87848', soft=.1)
    [S.rbox((x, 4.62, .5), (.07, .22, .07), .02, '8a5a34', k=0) for x in (-1.5, 1.5)]
    S.cap((1.2, 4.9, .1), (1.2, 5.8, .1), .045, '4a4450', k=0); S.cap((.75, 5.5, .1), (1.7, 5.5, .1), .035, '4a4450', k=0); S.ell((1.22, 5.95, .1), (.3, .2, .06), 'e2382c', k=0); S.cap((1.0, 6.02, .1), (.88, 6.25, .1), .1, 'e2382c', rb=.07, k=.04); S.cap((1.45, 6.0, .1), (1.72, 6.32, .1), .12, '2f8a4a', rb=.05, k=.02); S.cap((.82, 6.24, .1), (.68, 6.2, .1), .04, 'f4c83a', rb=.01, k=0)
    # mala em cima do armário
    S.rbox((-1.05, 5.02, .05), (.6, .32, .32), .08, 'c8843a', k=0); [S.rbox((-1.05 + s * .36, 5.02, .05), (.05, .34, .34), .02, '7a4a20', k=0) for s in (-1, 1)]; S.torus((-1.05, 5.36, .05), .14, .035, '7a4a20', k=0, R=RX)
    return S

@ce(12000, .04)
def fornobarro():  # forno de barro da Dona Chica: brasa acesa, pão na pá, lenha empilhada e bule de café
    S = Sc('fornobarro'); B, B2 = 'cf7a48', 'a85630'; g = rg(4)
    S.rbox((0, .62, 0), (1.9, .62, 1.5), .06, 'c05a3a', k=0); tijolo(S, lambda P: np.maximum(np.abs(P[:, 1] - .6) - .6, 0 * P[:, 0] - 1), L=.62, H=.3, cor='e8b490'); S.rbox((0, 1.28, -.05), (2.05, .1, 1.66), .05, 'e4d4bc', k=0)
    S.carve(lambda P: np.maximum(np.hypot(P[:, 0] + .0, np.maximum(P[:, 1] - .5, 0)) - .62, np.maximum(P[:, 2] + .3, -P[:, 1] + .08)), '3a2018', .03); [S.cap((x, y, -1.42), (x, y, -.4), r, ['a06a3a', '8a5428', 'b87c48'][i % 3], k=0) for i, (x, y, r) in enumerate(((-.36, .2, .15), (0, .2, .16), (.36, .2, .15), (-.18, .47, .15), (.18, .47, .15), (0, .74, .14)))]
    S.ell((0, 1.35, .15), (1.5, 1.45, 1.35), B, k=0); S.paint(lambda P: np.maximum(np.maximum(np.abs(((P[:, 1] + .08 * np.sin(P[:, 0] * 4)) % .42) - .21) - .02, 1.4 - P[:, 1]), -1), B2, soft=.05); S.rbox((0, 1.75, -1.05), (.72, .55, .32), .3, B2, k=.08)
    S.carve(lambda P: np.maximum(np.maximum(np.hypot(P[:, 0], np.maximum(P[:, 1] - 1.72, 0)) - .5, 1.4 - P[:, 1]), P[:, 2] - .1), '3a1410', .04); [S.ell((x, 1.5, z), (.16, .1, .14), c, k=.02) for x, z, c in ((-.3, -.6, 'ff7a1a'), (0, -.5, 'ffc030'), (.28, -.62, 'ff5a14'), (.1, -.8, 'ff9a20'), (-.12, -.78, 'e83a10'))]; [S.cap((x, 1.5, -.35), (x + .05, 1.5 + h, -.35), .14, c, rb=.02, k=.03) for x, h, c in ((-.22, .4, 'ff8a1a'), (.05, .55, 'ffd040'), (.25, .36, 'ff6a14'))]
    S.cyl((.55, 2.9, .5), .27, .9, B2, rad=.06, k=.05); S.torus((.55, 3.35, .5), .28, .08, B, k=.02)
    [S.paint(lambda P, a=a: np.maximum(np.abs(np.hypot((P[:, 0] - 1.5 * np.sin(a)) * .8, P[:, 1] - 2.0) - .13) - .03, P[:, 2] - .4), 'fff0dc') for a in (-.75, .75)]
    # pá com pão, tabuleiro de pãezinhos, bule e canecas
    S.cap((1.2, 1.55, -1.3), (2.35, 1.95, -3.0), .055, 'b88448', k=0); S.rbox((.98, 1.47, -.98), (.36, .035, .42), .03, 'd8a868', k=0, R=rotm(ry=-.6)); S.ell((.98, 1.62, -.98), (.3, .17, .22), 'e0963c', k=0, R=rotm(ry=.5)); [S.paint(lambda P, j=j: np.maximum(np.abs((P[:, 0] - .98) * .85 + (P[:, 2] + .98) * .5 - j * .14) - .025, np.maximum(1.68 - P[:, 1], np.hypot(P[:, 0] - .98, P[:, 2] + .98) - .3)), 'fbdc9c') for j in (-1, 0, 1)]
    S.rbox((-1.35, 1.44, -1.05), (.55, .05, .4), .03, '5a5e68', k=0); [S.ell((-1.62 + i * .27, 1.56, -1.22 + j * .3), (.125, .1, .125), ['e8a848', 'f0b858'][(i + j) % 2], k=0) for i in range(3) for j in range(2)]
    S.cyl((1.55, 1.6, .75), .24, .42, '3a78c8', rad=.08, k=0); S.cap((1.55, 1.82, .75), (1.55, 1.95, .75), .13, '3a78c8', rb=.05, k=.02); S.cap((1.72, 1.55, .6), (1.95, 1.85, .42), .07, '3a78c8', rb=.04, k=.02); S.torus((1.36, 1.62, .9), .15, .035, '2a5a9a', k=0, R=rotm(ry=.8) @ RX); [S.paint(lambda P, a=a, y=y: np.linalg.norm(P - V(1.55 + .24 * np.sin(a), y, .75 - .24 * np.cos(a)), axis=1) - .035, 'ffffff') for a, y in ((0, 1.6), (.8, 1.7), (-.8, 1.52), (1.4, 1.55))]
    S.paint(lambda P: P[:, 1] - .03, '7a8068')
    # pano na beirada e gato de olho no pão? não: um pintinho paquerando a fornada
    S.ell((-1.95, 1.58, -.35), (.18, .2, .18), 'ffd83a', k=0); S.ell((-1.9, 1.84, -.42), (.15, .14, .14), 'ffd83a', k=.03); S.cap((-1.84, 1.83, -.55), (-1.8, 1.8, -.66), .045, 'ff8a2a', rb=.012, k=0); [S.ell((-1.9 + s * .08 + .03, 1.88, -.54), (.028, .036, .025), '20181c', k=0) for s in (-1, 1)]
    return S

@ce(12000, .04)
def pocosapo():  # poço de pedra com telhadinho, manivela e um sapo tomando banho no balde
    S = Sc('pocosapo'); g = rg(11)
    for j in range(4):
        n = 13
        for i in range(n):
            a = (i + .5 * (j % 2)) * TAU / n; c = ['b8ada0', 'a09488', 'cabfae', '948a84'][(i * 3 + j) % 4]; R = rotm(ry=-a); S.rbox((np.cos(a) * 1.28, .2 + j * .36, np.sin(a) * 1.28), (.2, .17, .31 + g.uniform(-.03, .03)), .1, c, k=.02, R=R)
    S.cyl((0, .05, 0), 1.6, .12, '8a7a5a', rad=.05, k=.02); S.cyl((0, .9, 0), 1.18, .3, '2a6a8a', rad=.03, k=0); S.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0] - .2, P[:, 2]) - .55) - .03, np.maximum(P[:, 1] - 1.1, .95 - P[:, 1])), '9adcf0')
    for s in (-1, 1): S.cap((s * 1.3, 1.2, 0), (s * 1.3, 3.5, 0), .13, '8a5a30', k=0); S.cap((s * 1.3, 2.6, 0), (s * .8, 3.3, 0), .07, '7a4a24', k=.02)
    S.cap((-1.55, 2.45, 0), (1.55, 2.45, 0), .12, 'a87040', k=0); [S.torus((x, 2.45, 0), .16, .045, 'e8d0a0', k=0, R=rotm(rz=1.5708)) for x in np.arange(-.3, .35, .09)]; S.cap((1.5, 2.45, 0), (1.75, 2.45, 0), .05, '4a4450', k=0); S.cap((1.75, 2.45, 0), (1.75, 1.95, -.2), .05, '4a4450', k=0); S.cap((1.75, 1.95, -.2), (2.05, 1.95, -.2), .08, 'c8583a', k=0)
    # telhado de telha
    for s in (-1, 1):
        R = rotm(rx=s * .72); S.rbox((0, 3.72, s * .55), (1.75, .07, .85), .03, '9a4628', k=0, R=R)
        for r in range(4):
            for i in range(9): x = -1.55 + i * .388; t = .12 + r * .38; S.cap((x, 4.2 - t * .62, s * (t * .72 + .02)), (x, 4.2 - (t + .42) * .62, s * ((t + .42) * .72 + .06)), .15, ['d8683a', 'c85a30', 'e07a48'][(i + r * 2) % 3], rb=.17, k=0)
    S.cap((-1.8, 4.28, 0), (1.8, 4.28, 0), .13, 'c85a30', k=0); galinha(S, (-.9, 4.36, 0), .72, 1.2, 'fff6ea')
    # balde com sapo
    S.add(lambda P: .8 * np.maximum(np.hypot(P[:, 0], P[:, 2] + .15) - .5 - .2 * (P[:, 1] - .95), np.abs(P[:, 1] - 1.2) - .36), 'b87c48', 0); S.paint(lambda P: np.maximum(np.abs(((np.arctan2(P[:, 0], P[:, 2] + .15) + 9) % .6) - .3) - .04, np.maximum(np.hypot(P[:, 0], P[:, 2] + .15) - .75, np.abs(P[:, 1] - 1.2) - .33)), '8a5a30'); [S.torus((0, y, -.15), .5 + .2 * (y - .95), .045, '5a5560', k=0) for y in (.98, 1.42)]
    S.torus((0, 1.55, -.15), .56, .035, '4a4450', k=0, R=RX); S.cap((0, 2.42, -.12), (0, 2.1, -.15), .035, 'e8d0a0', k=0)
    S.ell((0, 1.62, -.18), (.46, .33, .4), '7ac04a', k=0); [S.ell((s * .24, 1.94, -.3), (.16, .16, .15), '7ac04a', k=.05) for s in (-1, 1)]; f = lambda P: np.maximum(P[:, 2] + .3, -.72 - P[:, 2])
    S.paint(lambda P: np.maximum(np.maximum(np.hypot(P[:, 0] / .34, (P[:, 1] - 1.45) / .19) - 1, d_ell(P, V(0, 1.62, -.18), V(.46, .33, .4)) - .015), f(P)), 'eef4b8'); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - 1.62 - .35 * P[:, 0] ** 2) - .022, np.abs(P[:, 0]) - .3), f(P)), '2f5a24')
    for s_ in (-1, 1): S.paint(lambda P, s_=s_: np.maximum(np.hypot(P[:, 0] - s_ * .24, P[:, 1] - 1.95) - .115, P[:, 2] + .33), 'ffffff'); S.paint(lambda P, s_=s_: np.maximum(np.hypot(P[:, 0] - s_ * .23, P[:, 1] - 1.94) - .068, P[:, 2] + .33), '20181c'); S.paint(lambda P, s_=s_: np.maximum(np.hypot(P[:, 0] - s_ * .23 + .03, P[:, 1] - 1.97) - .024, P[:, 2] + .33), 'ffffff'); S.paint(lambda P, s_=s_: np.maximum(np.hypot(P[:, 0] - s_ * .33, P[:, 1] - 1.6) - .055, f(P)), 'ff9a8a'); S.cap((s_ * .42, 1.5, -.5), (s_ * .4, 1.42, -.72), .08, '7ac04a', rb=.1, k=.02)
    S.ell((0, 2.02, .02), (.25, .1, .2), 'f8f0ff', k=0); [S.ell((x, y, z), (r, r, r), 'eaf6ff', k=0) for x, y, z, r in ((.36, 1.66, -.42, .1), (-.4, 1.7, -.3, .12), (.44, 1.82, -.15, .08), (.1, 2.12, .05, .1), (-.12, 2.1, -.02, .09))]
    [S.cap((np.cos(a) * 1.5, .1, np.sin(a) * 1.5), (np.cos(a) * (1.75 + .1 * (i % 2)), .5 + .18 * (i % 3), np.sin(a) * (1.75 + .1 * (i % 2))), .05, ['5fa83e', '7fc04a'][i % 2], rb=.012, k=.01) for i, a in enumerate(np.arange(0, 6.2, .33))]
    return S

@ce(12000, .035)
def campinho():  # trave de bambu com rede de pesca remendada; o outro lado do gol é um par de chinelos
    S = Sc('campinho'); BB, B2 = 'd8c060', 'a08a34'
    S.cyl((0, .03, -.6), 3.3, .1, 'c89058', rad=.04, k=0); S.paint(lambda P: np.maximum(np.sin(P[:, 0] * 2.1 + 1) * np.cos(P[:, 2] * 2.6) * -1 + .5, .02 - P[:, 1]), 'b87c46', soft=.15); S.paint(lambda P: np.maximum(np.abs(np.maximum(np.abs(P[:, 0]) - 1.9, np.abs(P[:, 2] + .7) - .95)) - .04, .05 - P[:, 1]), 'fff8ee'); S.paint(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 2] + 2.2) - .1, .05 - P[:, 1]), 'fff8ee')
    def bambu(a, b, r=.12):
        a, b = V(*a), V(*b); n = max(2, int(np.linalg.norm(b - a) / .55)); S.cap(tuple(a), tuple(b), r, BB, k=0); d = U3(b - a); [S.ell(tuple(a + (b - a) * i / n), tuple(np.where(np.abs(d) > .7, .045, r * 1.22)), B2, k=.01) for i in range(1, n)]
    for s in (-1, 1): bambu((s * 2.3, 0, 0), (s * 2.3, 2.9, 0)); bambu((s * 2.3, 2.75, .05), (s * 2.3, .05, 1.5), .08); S.torus((s * 2.3, 2.72, 0), .17, .06, 'e8d8b0', k=0, R=rotm(rz=.7))
    bambu((-2.62, 2.78, 0), (2.62, 2.78, 0)); bambu((-2.4, .08, 1.45), (2.4, .08, 1.45), .07)
    pz = lambda t: .1 + 1.35 * (1 - t); py = lambda t: .1 + 2.62 * t
    for i in range(13):  # rede em losango
        for dr in (-1, 1):
            x0 = -2.3 + i * .383; 
            for t0, t1 in ((0, .5), (.5, 1)):
                xa, xb = x0 + dr * t0 * 1.55, x0 + dr * t1 * 1.55
                if max(abs(xa), abs(xb)) < 2.32: S.cap((xa, py(t0), pz(t0) - .1 * 0), (xb, py(t1), pz(t1)), .028, 'f4f0e4', k=0)
    S.rbox((.8, 1.5, .78), (.34, .3, .03), .02, 'e2432f', k=0, R=rotm(rx=-.48)); S.rbox((-1.1, .85, 1.1), (.28, .3, .03), .02, '3a8ac8', k=0, R=rotm(rx=-.48) @ rotm(rz=.2))
    S.paint(lambda P: P[:, 1] + .0, '7a8068')
    # placar de tampa de caixa e a camisa pendurada
    S.cap((3.0, 0, .3), (3.0, 1.75, .3), .07, '8a5a30', k=0); S.rbox((3.0, 1.85, .22), (.62, .42, .05), .04, '2c5a48', k=0); S.paint(lambda P: np.maximum(np.abs(np.max(np.abs(P[:, :2] - V(3.0, 1.85)) - V(.54, .34), axis=1)) - .025, P[:, 2] - .3), 'fff0dc'); [S.paint(lambda P, x=x: np.maximum(np.abs(np.hypot((P[:, 0] - x) * 1.5, P[:, 1] - 1.85) - .17) - .03, P[:, 2] - .3), 'fff0dc') for x in (2.75, 3.25)]; [S.paint(lambda P, s=s: np.maximum(np.abs((P[:, 0] - 3.0) * s + (P[:, 1] - 1.85)) - .025, np.maximum(np.hypot(P[:, 0] - 3, P[:, 1] - 1.85) - .1, P[:, 2] - .3)), 'fff0dc') for s in (-1, 1)]
    for s, c in ((-1, 'f4b82a'), (1, 'f4b82a')):  # chinelos marcando o gol pequeno
        x = -2.5 + s * .2; S.rbox((x, .14, -2.1), (.14, .05, .32), .05, c, k=0, R=rotm(ry=s * .2)); [S.cap((x, .2, -2.3), (x + q * .12, .19, -2.02), .03, '2f8a4a', k=0) for q in (-1, 1)]
    return S

@ce(3500, .02, 512)
def bolameia():  # bola de meia: três meias enroladas e amarradas
    S = Sc('bolameia'); S.ell((0, 1, 0), (1, .97, 1), 'fff4e0', k=0); a = lambda P: np.arctan2(P[:, 2], P[:, 0])
    S.paint(lambda P: np.abs(P[:, 1] - 1 + .25 * np.sin(a(P) * 2)) - .2, 'e2432f'); S.paint(lambda P: np.abs(P[:, 0] + .3 * np.sin(P[:, 1] * 3)) - .16, '3a8ac8'); S.paint(lambda P: np.abs(np.abs(P[:, 0] + .3 * np.sin(P[:, 1] * 3)) - .1) - .025, 'ffd23a')
    S.torus((0, 1, 0), 1.0, .05, 'c8a878', k=.02, R=rotm(rx=.9, rz=.4)); S.torus((0, 1, 0), 1.0, .05, 'c8a878', k=.02, R=rotm(rx=-.8, rz=-.6)); S.cap((.1, 1.9, -.1), (.42, 2.12, -.2), .13, '3a8ac8', rb=.09, k=.05); S.ell((.48, 2.12, -.22), (.12, .1, .12), 'ffd23a', k=.02); return S

@ce(12000, .035)
def pneugalinha():  # bicho de pneu: galinha, tucano e joaninha viraram vaso de cheiro-verde
    S = Sc('pneugalinha'); g = rg(21)
    def pneu(c, r, t, cor, faixa):
        c = V(*c); S.torus((c[0], c[1] + t, c[2]), r, t, cor, k=0); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - c[1] - t) - .06, np.abs(np.hypot(P[:, 0] - c[0], P[:, 2] - c[2]) - r - t) - .1), faixa); S.cyl((c[0], c[1] + t, c[2]), r - t * .4, t * 1.0, '6a4628', rad=.05, k=0); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] - c[0], P[:, 2] - c[2]) - r, P[:, 1] - c[1] - t * .5), cor)
        [S.paint(lambda P, a=a: np.maximum(np.abs((P[:, 0] - c[0]) * np.sin(a) - (P[:, 2] - c[2]) * np.cos(a)) - .03, np.maximum(np.maximum(np.maximum(r + t * .55 - np.hypot(P[:, 0] - c[0], P[:, 2] - c[2]), np.hypot(P[:, 0] - c[0], P[:, 2] - c[2]) - r - t - .05), np.abs(P[:, 1] - c[1] - t) - t - .03), -((P[:, 0] - c[0]) * np.cos(a) + (P[:, 2] - c[2]) * np.sin(a)))), faixa) for a in np.arange(0, 6.2, .42)]
    def mato(c, r, n, h, cs, seed):
        q = rg(seed)
        for i in range(n): a = q.uniform(0, TAU); d = r * np.sqrt(q.uniform(0, 1)); x, z = c[0] + np.cos(a) * d, c[2] + np.sin(a) * d; o = q.uniform(.1, .3); y1 = c[1] + h * q.uniform(.7, 1.1); S.cap((x, c[1], z), (x + np.cos(a) * o, y1, z + np.sin(a) * o), .035, cs[0], rb=.025, k=0); [S.ell((x + np.cos(a) * o + dx, y1 + dy, z + np.sin(a) * o + dz), (.12, .09, .12), cs[1 + (i + j) % (len(cs) - 1)], k=.02) for j, (dx, dy, dz) in enumerate(((0, .06, 0), (.1, 0, .06), (-.09, -.01, -.05)))]
    pneu((-1.7, 0, 0), .8, .34, '8ac83a', 'fff0dc'); mato((-1.7, .4, .1), .45, 12, .55, ('4a8a34', '6fbf4a', '8ad05a'), 3); c = (-1.7, .3, -1.0)
    S.cap((-1.7, .5, -1.05), (-1.7, 1.25, -1.3), .3, '8ac83a', rb=.26, k=.1); [S.ell((-1.7, 1.62 - .02 * j, -1.45 + j * .2), (.08, .17, .12), 'ffb82a', k=.02) for j in range(3)]; S.cap((-1.7, 1.25, -1.55), (-1.7, 1.18, -1.82), .11, 'ffb82a', rb=.03, k=0); [olho(S, (-1.7 + s * .17, 1.36, -1.47), .1, (s * .2, 0, -1)) for s in (-1, 1)]; [S.cap((-1.7 + j * .2, .6, 1.0), (-1.7 + j * .38, 1.35 - .1 * abs(j), 1.45), .15, ['8ac83a', 'ffb82a', 'fff0dc'][abs(j)], rb=.07, k=.03) for j in (-2, -1, 0, 1, 2)]
    pneu((1.7, 0, -.1), .8, .34, '2c3040', 'ffd23a'); mato((1.7, .4, 0), .45, 9, .7, ('3f7a34', 'c8402a', 'e2583a'), 5)
    S.cap((1.7, .5, -1.15), (1.7, 1.3, -1.35), .3, '2c3040', rb=.27, k=.1); S.ell((1.7, 1.12, -1.52), (.22, .26, .14), 'fff0dc', k=.04); q = curva([(1.7, 1.36, -1.55), (1.7, 1.46, -1.9), (1.7, 1.34, -2.25), (1.7, 1.12, -2.42)], 5); [S.cap(tuple(q[i]), tuple(q[i + 1]), .19 - .11 * i / len(q), 'ff9a1e' if i < len(q) - 4 else 'e2432f', k=.03) for i in range(len(q) - 1)]; [olho(S, (1.7 + s * .2, 1.44, -1.47), .095, (s * .4, 0, -1)) for s in (-1, 1)]; [S.cap((1.7 + j * .16, .6, .95), (1.7 + j * .2, .95, 1.6), .14, ['2c3040', 'e2432f', '2c3040'][j + 1], rb=.09, k=.03) for j in (-1, 0, 1)]
    pneu((0, 0, 1.55), .95, .38, 'ffd23a', '3a8ac8'); pneu((0, .74, 1.55), .68, .3, '4aa8d8', 'fff0dc')
    for i, (x, z, h) in enumerate(((0, 1.5, 1.9), (-.35, 1.7, 1.45), (.36, 1.75, 1.55))):  # girassóis
        y = 1.2 + h; S.cap((x, 1.1, z), (x * 1.5, y, z - .05), .06, '4a8a34', k=0); f = V(x * 1.5, y, z - .14); [S.ell(tuple(f + V(np.cos(a) * .3, np.sin(a) * .3, .02)), (.17, .075, .04), 'ffc81e', k=0, R=rotm(rz=a)) for a in np.arange(0, 6.2, TAU / 12)]; S.ell(tuple(f + V(0, 0, -.02)), (.21, .21, .08), '7a4420', k=0); [S.ell((x * 1.25 + s * .22, 1.2 + h * .5, z), (.22, .05, .11), '5fa83e', k=.02, R=rotm(rz=s * .5)) for s in (-1, 1)]
    return S

@ce(12000, .035)
def banheiraflor():  # banheira de pé de garra virou canteiro; o chuveiro rega
    S = Sc('banheiraflor'); L = 'f4f0ea'
    S.add(lambda P: .75 * smax(np.sqrt((P[:, 0] / (2.0 + .14 * (P[:, 1] - 1))) ** 2 + (P[:, 2] / (1.0 + .14 * (P[:, 1] - 1))) ** 2) - 1, np.abs(P[:, 1] - 1.05) - .62, .25), L, 0); S.add(lambda P: .75 * np.maximum(np.sqrt((P[:, 0] / 1.85) ** 2 + (P[:, 2] / .86) ** 2) - 1, 1.42 - P[:, 1]), '6a4628', .02, sub=True)
    S.paint(lambda P: np.maximum(np.sqrt((P[:, 0] / 1.8) ** 2 + (P[:, 2] / .84) ** 2) - 1, np.abs(P[:, 1] - 1.45) - .12), '6a4628'); a = np.arange(0, 6.3, .16); [S.cap((2.12 * np.cos(t), 1.66, 1.1 * np.sin(t)), (2.12 * np.cos(t + .16), 1.66, 1.1 * np.sin(t + .16)), .1, L, k=.02) for t in a]
    # faixa de azulejo pintada na lateral
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.05) - .17, .5 - np.hypot(P[:, 0] / 2, P[:, 2])), '3a78c8'); S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 9) % .4) - .2) + np.abs(P[:, 1] - 1.05) - .13, .5 - np.hypot(P[:, 0] / 2, P[:, 2])), 'fff6e0')
    for sx in (-1, 1):
        for sz in (-1, 1): S.cap((sx * 1.35, .55, sz * .6), (sx * 1.55, .16, sz * .78), .17, 'd8a030', rb=.12, k=.03); [S.ell((sx * 1.58 + j * .1, .08, sz * .86), (.07, .08, .13), 'd8a030', k=.02) for j in (-1, 0, 1)]
    g = rg(9); FL = ('ff6a9a', 'ffc82a', '9a5ad8', 'ff7a3a', 'ffffff', '4ab0e8')
    for i in range(26):
        t = g.uniform(0, TAU); d = np.sqrt(g.uniform(0, 1)); x, z = 1.65 * d * np.cos(t), .7 * d * np.sin(t); h = .5 + .55 * (1 - d) + g.uniform(0, .25); px, pz = x * 1.12, z * 1.25
        S.cap((x, 1.4, z), (px, 1.45 + h, pz), .04, '4a8a34', k=0)
        if i % 3 == 0: S.ell((px, 1.4 + h * .6, pz), (.26, .06, .13), '6fbf4a', k=0, R=rotm(ry=t) @ rotm(rz=.4))
        c = FL[i % 6]; f = V(px, 1.5 + h, pz); [S.ell(tuple(f + V(np.cos(b) * .13, .0, np.sin(b) * .13)), (.105, .06, .105), c, k=.01) for b in np.arange(0, 6.2, TAU / 5)]; S.ell(tuple(f + V(0, .05, 0)), (.07, .06, .07), 'ffe060' if c != 'ffc82a' else 'c8582a', k=0)
    for x, d in ((-1.15, .2), (-.45, -.15), (.75, .2), (1.35, -.1)):
        z = lambda q: -1.17 * np.sqrt(max(0, 1 - (q / 2.2) ** 2)); fio(S, [(x, 1.7, z(x) + .1), (x + d * .4, 1.62, z(x) - .1), (x + d, 1.3, z(x) - .12), (x + d * .6, .85, z(x) - .1)], .04, '4a8a34', 4); [S.ell((x + d * u + .11 * (-1) ** j, 1.62 - .2 * j, z(x) - .16), (.13, .09, .04), ['7fc84a', '5fae3e'][j % 2], k=0, R=rotm(rz=.5 * (-1) ** j)) for j, u in enumerate((.4, .8, .95, .8, .6))]
    for i in range(30): t_ = g.uniform(0, TAU); d = np.sqrt(g.uniform(.1, 1)); S.ell((1.72 * d * np.cos(t_), 1.55 + .1 * g.uniform(), .76 * d * np.sin(t_)), (.3, .07, .15), ['4f9a38', '6fbf4a', '3f8a34'][i % 3], k=0, R=rotm(ry=t_) @ rotm(rz=.35))
    # cano, chuveiro e pato
    fio(S, [(2.2, 0, .3), (2.22, 1.6, .3), (2.2, 3.2, .3), (1.9, 3.65, .25), (1.35, 3.6, .1)], .075, 'c8a050', 6); S.cap((1.35, 3.62, .1), (1.3, 3.42, .1), .1, 'c8a050', rb=.36, k=.02); S.cyl((1.3, 3.36, .1), .37, .1, 'e8c870', rad=.03, k=0); [S.ell((1.3 + .24 * np.cos(b), 3.0 - .22 * (i % 3), .1 + .24 * np.sin(b)), (.045, .1, .045), '8ad4f4', k=0) for i, b in enumerate(np.arange(0, 6.2, .8))]; S.torus((2.24, 1.9, .16), .14, .045, 'e2432f', k=0, R=RX)
    S.ell((-1.75, 1.95, -.45), (.3, .22, .24), 'ffd83a', k=0); S.ell((-1.88, 2.24, -.56), (.19, .18, .18), 'ffd83a', k=.03); S.cap((-1.95, 2.22, -.7), (-2.0, 2.2, -.86), .07, 'ff8a2a', rb=.05, k=0); [S.ell((-1.92 + s * .1, 2.29, -.71), (.032, .042, .03), '20181c', k=0) for s in (-1, 1)]
    return S

@ce(13000, .035)
def rocamelancia():  # roça de melancia; o espantalho desistiu e tirou um cochilo, o corvo ficou de vigia
    S = Sc('rocamelancia'); g = rg(14)
    for z, r in ((-1.1, .3), (0, .32), (1.1, .3)): S.ell((0, -.04, z), (3.0, r + .06, .6), '7a4e2c', k=.12)
    S.paint(lambda P: np.maximum(np.sin(P[:, 0] * 5 + np.sin(P[:, 2] * 3)) * -1 + .7, P[:, 1] - .5), '6a4024', soft=.15)
    def mel(c, e, giro=0):
        R = rotm(ry=giro); c = V(*c); S.ell(tuple(c), (1.0 * e, .72 * e, .75 * e), '3f9a3a', k=0, R=R); S.paint(lambda P: (lambda q: np.maximum(np.linalg.norm(q / V(1.0, .72, .75), axis=1) - e * 1.06, np.abs(np.sin(np.arctan2(q[:, 2] / .75, q[:, 1] / .72) * 4 + .5 * np.sin(q[:, 0] * 9 / e))) * -1 + .78))((P - c) @ R), '1f5a28'); S.cap(tuple(c + R @ V(.95 * e, .08 * e, 0)), tuple(c + R @ V(1.2 * e, .3 * e, .06)), .05, '6a8a34', k=.01)
    mel((.9, .85, .15), 1.15, .15); mel((-1.75, .55, -1.0), .62, .6); mel((-2.0, .6, .9), .7, -.5); mel((2.15, .45, -1.15), .5, 1.0); mel((-.3, .5, 1.35), .55, .2)
    [fio(S, p, .05, '5a8a30', 5) for p in ([(2.2, .9, .1), (2.6, .5, -.4), (2.3, .3, -1.0), (1.4, .25, -1.5), (.4, .3, -1.4)], [(-2.7, .4, .8), (-2.6, .3, 0), (-2.2, .25, -.6), (-1.1, .4, -1.2)], [(-.9, .4, 1.5), (.2, .2, 1.7), (1.4, .35, 1.5)])]
    for x, z, a in ((2.6, -.3, .3), (1.7, -1.45, 1), (.7, -1.55, 2), (-2.65, .1, 3), (-1.0, 1.7, .6), (1.6, 1.55, 1.6), (-1.0, -1.5, 2.4)): [S.ell((x + .2 * np.cos(a + j * 1.25), .42 + .05 * (j % 2), z + .2 * np.sin(a + j * 1.25)), (.2, .04, .12), ['5fae3e', '78c450'][j % 2], k=.02, R=rotm(ry=-(a + j * 1.25))) for j in range(4)]
    # fatia comida
    S.add(lambda P: np.maximum(np.maximum(np.hypot(P[:, 0] + .1, P[:, 1] - .72) - .5, np.abs(P[:, 2] + 1.75) - .09), P[:, 1] - .72), '2f8a3a', 0); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] + .1, P[:, 1] - .72) - .44, np.abs(P[:, 2] + 1.75) - .2), 'fff0dc'); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] + .1, P[:, 1] - .72) - .39, np.abs(P[:, 2] + 1.75) - .2), 'f0485a'); [S.paint(lambda P, x=x, y=y: np.maximum(np.hypot((P[:, 0] - x) * 1.5, P[:, 1] - y) - .04, np.abs(P[:, 2] + 1.75) - .2), '2a1c20') for x, y in ((-.3, .6), (-.1, .52), (.1, .6), (-.1, .38))]
    # espantalho encostado na melancia grande
    PL, CM, CA = 'f4c860', '3a78c8', '7a5230'; b = V(.35, .62, -.75); S.cap((.35, .5, -.85), (.5, 1.25, -.55), .36, CM, rb=.33, k=0); S.paint(lambda P: np.maximum(np.minimum(np.abs(((P[:, 0] + 9) % .3) - .15), np.abs(((P[:, 1] + 9) % .3) - .15)) - .035, np.maximum(np.hypot(P[:, 0] - .43, P[:, 2] + .72) - .48, np.abs(P[:, 1] - .9) - .5)), 'fff0dc')
    for s in (-1, 1): S.cap((.35 + s * .2, .42, -.95), (.2 + s * .42, .3, -1.75), .17, CA, rb=.15, k=.03); S.cap((.2 + s * .42, .3, -1.75), (.2 + s * .5, .5, -1.95), .14, '4a3a34', rb=.13, k=.03); [S.cap((.2 + s * .42 + j * .06, .32, -1.6), (.2 + s * .42 + j * .14, .4, -1.72), .03, PL, k=0) for j in (-1, 0, 1)]
    S.cap((.2, 1.2, -.7), (-.1, .72, -1.05), .13, CM, k=.03); S.cap((-.1, .72, -1.05), (.35, .8, -1.2), .12, CM, k=.03); S.cap((.78, 1.2, -.6), (1.05, .75, -1.0), .13, CM, k=.03); S.cap((1.05, .75, -1.0), (.5, .84, -1.22), .12, CM, k=.03); [S.cap((.42 + j * .05, .84, -1.22), (.42 + j * .12, .84 + .03 * j, -1.4), .03, PL, k=0) for j in (-2, -1, 0, 1, 2)]
    S.ell((.56, 1.72, -.5), (.44, .41, .4), 'f0d8a8', k=0); fr = lambda P: P[:, 2] + .55; S.torus((.56, 1.36, -.52), .26, .06, 'c8a060', k=0)
    for s in (-1, 1): S.paint(lambda P, s=s: np.maximum(np.maximum(np.abs(np.hypot(P[:, 0] - .56 - s * .18, P[:, 1] - 1.82) - .085) - .021, P[:, 1] - 1.82), fr(P)), '3a2018'); S.paint(lambda P, s=s: np.maximum(np.hypot(P[:, 0] - .56 - s * .27, (P[:, 1] - 1.64) * 1.3) - .075, fr(P)), 'f0927a')
    S.paint(lambda P: np.maximum(np.maximum(np.abs(np.hypot(P[:, 0] - .56, P[:, 1] - 1.66) - .13) - .02, P[:, 1] - 1.62), fr(P)), 'a83a2a'); S.cap((.56, 1.72, -.86), (.56, 1.69, -1.04), .055, 'f4802a', rb=.02, k=0); S.rbox((.86, 1.9, -.72), (.09, .09, .03), .02, '3a78c8', k=0, R=rotm(ry=-.7) @ rotm(rz=.3))
    S.cyl((.58, 2.0, -.46), .72, .07, 'e8b850', rad=.03, k=0, R=rotm(rx=.34)); S.ell((.58, 2.14, -.4), (.38, .32, .38), 'e8b850', k=.03); S.torus((.58, 2.06, -.46), .4, .06, 'e2432f', k=0, R=rotm(rx=.34))
    # corvo
    S.ell((1.35, 1.95, .25), (.2, .22, .32), '2c2836', k=0); S.ell((1.32, 2.24, .0), (.17, .17, .17), '2c2836', k=.04); S.cap((1.3, 2.22, -.14), (1.28, 2.17, -.36), .06, 'ffae2a', rb=.015, k=0); [olho(S, (1.32 + s * .1, 2.3, -.11), .055, (s * .3, 0, -1)) for s in (-1, 1)]; S.cap((1.36, 1.95, .5), (1.38, 1.85, .85), .12, '2c2836', rb=.07, k=.03); [S.cap((1.35 + s * .08, 1.78, .2), (1.35 + s * .08, 1.62, .18), .03, 'ffae2a', k=0) for s in (-1, 1)]
    return S

# ---------------------------------------------------------------- luvas de lançar (1 un = 2 studs; boca para -Z, subindo 26 graus)
RL = rotm(rx=np.radians(26)); CL_ = V(0, 1.35, 0); L_ = lambda P: (P - CL_) @ RL; G_ = lambda *v: tuple(CL_ + RL @ V(*v))
def bocal(S, r, fora, dentro='241820', z1=.3, aro=.13):
    S.add(lambda P: (lambda q: np.maximum(np.hypot(q[:, 0], q[:, 1]) - r, np.maximum(-3 - q[:, 2], q[:, 2] - z1)))(L_(P)), dentro, .04, sub=True)
    S.paint(lambda P: (lambda q: np.maximum(np.hypot(q[:, 0], q[:, 1]) - r - .015, np.maximum(-1.12 - q[:, 2], q[:, 2] - z1 - .02)))(L_(P)), dentro)
    if fora: S.torus(G_(0, 0, -1.25), r + .06, aro, fora, k=.02, R=RL @ RX)

@ce(13000, .04)
def lfeira():  # barraca de feira: a luva sai do meio das frutas
    S = Sc('lfeira'); g = rg(8); W, W2 = 'c08a4c', 'a8743a'
    S.rbox((0, 1.2, .25), (1.62, 1.2, 1.35), .06, '7a4e28', k=0); [S.rbox((0, .22 + j * .39, .25), (1.7, .165, 1.43), .05, [W, W2, 'cf9a5a'][j % 3], k=0) for j in range(6)]; [S.rbox((sx * 1.62, 1.2, .25 + sz * 1.36), (.15, 1.24, .15), .05, '8a5a30', k=0) for sx in (-1, 1) for sz in (-1, 1)]
    S.add(lambda P: .8 * (np.hypot(np.abs(np.hypot(P[:, 0] / 1.3, (P[:, 1] - 1.93) / 1.42) - 1) * 1.3, (P[:, 2] + 1.17) * .8) - .16), 'fff0dc', 0); S.rbox((0, 2.55, -.5), (1.3, .72, .66), .12, W2, k=0); bocal(S, 1.2, None)
    for z, y, n in ((1.62, 2.5, 7), (1.2, 2.72, 6)):  # frutas na beirada de trás
        for i in range(n): c = ['ff9a2a', 'e2382c', '8ac83a', 'ffd23a', '9a4ab0'][(i * 2 + int(z * 3)) % 5]; x = -1.35 + 2.7 * i / (n - 1); S.ell((x, y, z), (.27, .25, .27), c, k=0); S.cap((x, y + .2, z), (x + .03, y + .32, z), .03, '4a7a2a', k=0)
    S.cap((-.95, 2.02, 1.72), (-.95, 1.8, 1.8), .06, '6a4a20', k=0); [fio(S, [(-.95 + d * .1, 1.8, 1.82), (-.95 + d * .3, 1.45, 1.95 - .04 * abs(d)), (-.95 + d * .3, 1.08, 1.92), (-.95 + d * .2, .82, 1.84)], .1, 'ffd83a' if d in (-1.5, .5) else 'f4c020', 5) for d in (-1.5, -.5, .5, 1.5)]
    S.rbox((.55, 1.25, 1.74), (.62, .42, .05), .05, '2c5a48', k=0); S.paint(lambda P: np.maximum(np.abs(np.max(np.abs(P[:, :2] - V(.55, 1.25)) - V(.53, .33), axis=1)) - .025, 1.7 - P[:, 2]), 'fff0dc'); S.paint(lambda P: np.maximum(np.minimum(np.maximum(np.abs(P[:, 1] - 1.25) - .05, np.abs(P[:, 0] - .5) - .3), np.maximum(np.abs(np.abs(P[:, 1] - 1.25) - .02 - .8 * np.maximum(P[:, 0] - .55, 0) * 0 - np.clip(.86 - P[:, 0], 0, .3) * .7) - .05, np.abs(P[:, 0] - .72) - .15)), 1.7 - P[:, 2]), 'ffd23a')
    [S.cap((sx * 1.62, 2.3, .25 + sz * 1.36), (sx * 1.62, 4.05 - .35 * (sz < 0) * 0, .25 + sz * 1.36), .08, 'e8d8b0', k=0) for sx in (-1, 1) for sz in (-1, 1)]
    ond = lambda P: 4.2 - .28 * ((P[:, 2] - .25) / 1.6) ** 2; S.add(lambda P: .7 * np.maximum(np.abs(P[:, 1] - ond(P)) - .06, np.maximum(np.abs(P[:, 0]) - 2.0, np.abs(P[:, 2] - .25) - 1.72)), 'fff4e4', 0)
    for s in (-1, 1): [S.ell((x, 3.78, .25 + s * 1.72), (.2, .3, .07), 'fff4e4', k=.01) for x in np.arange(-1.8, 1.9, .4)]
    S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 20.2) % .8) - .4) - .2, 3.45 - P[:, 1]), 'f0662a')
    return S

@ce(13000, .04)
def ligarape():  # tambaqui bocudo em cima do tronco: engoliu a luva e devolve com força
    S = Sc('ligarape'); G, B = '2f8f74', 'f4e8b0'
    S.add(lambda P: (lambda q: .8 * np.maximum(np.sqrt((q[:, 0] / 1.4) ** 2 + (q[:, 1] / 1.6) ** 2 + (np.maximum(q[:, 2] - .1, 0) / 2.1) ** 2) - 1, -1.15 - q[:, 2]) * 1.35)(L_(P)), G, .05); S.torus(G_(0, 0, -1.12), 1.3, .24, 'f4b83a', k=.06, R=RL @ RX)
    esc = lambda P: (lambda q: (lambda u, v: np.hypot(((u + (np.floor(v) % 2) * .5) % 1) - .5, (v % 1) - .15) - .62)(np.arctan2(q[:, 0], q[:, 1]) * 4.5, q[:, 2] * 2.6))(L_(P)); S.paint(lambda P: np.maximum(np.maximum(np.abs(esc(P)) - .05, -.1 - L_(P)[:, 2]), -.35 - L_(P)[:, 1]), '1f6a58'); S.paint(lambda P: np.maximum(L_(P)[:, 1] + .62, -1.0 - L_(P)[:, 2]), B, soft=.08)
    S.paint(lambda P: np.maximum(np.abs(L_(P)[:, 2] + .2 + .3 * L_(P)[:, 1] ** 2 * .6) - .05, np.abs(L_(P)[:, 1]) - .9), '1f6a58')
    bocal(S, 1.16, None, '1c3a4a', z1=.15)
    [S.ell(G_(s * 1.05, 1.02, -.45), (.34, .34, .34), G, k=.08) for s in (-1, 1)]; [olho(S, G_(s * 1.2, 1.14, -.58), .29, (s * .75, .35, -.6)) for s in (-1, 1)]
    for s in (-1, 1): [S.cap(G_(s * 1.25, -.2, .5 + j * .14), G_(s * (1.95 - .1 * j), -.35 - .12 * j, 1.15 + j * .24), .13, 'f08a3a', rb=.08, k=.04) for j in range(4)]
    for j in range(7): u = j / 6; S.cap(G_(0, 1.5 - .1 * u, .1 + 1.5 * u), G_(0, 2.25 - .75 * u, .55 + 1.6 * u), .11, 'f08a3a', rb=.07, k=.05)
    S.cap(G_(0, .1, 1.7), (0, 1.15, 2.75), .55, G, rb=.26, k=.15)
    [S.cap((0, 1.15, 2.7), (0, 1.35 + dy, 3.5 - abs(dy - .35) * .25), .17, 'f08a3a', rb=.08, k=.05) for dy in (-.75, -.4, -.05, .35, .75, 1.1)]
    for x, r, l in ((-1.0, .42, 2.3), (.05, .46, 2.5), (1.05, .4, 2.2)): S.cap((x, .36, -l * .55 if abs(x) > .5 else .75), (x, .36, l * .75), r, '7a5230', k=0); S.ell((x, .36, l * .75 + r * .9), (r * .75, r * .75, .06), 'e0b47a', k=0); S.paint(lambda P, x=x, r=r: np.maximum(np.abs(np.hypot(P[:, 0] - x, P[:, 1] - .36) - r * .42) - .03, l * .75 - P[:, 2]), 'a87848')
    for x, z, h in ((-1.75, .5, 1.3), (-1.9, .85, 1.0), (1.85, 1.2, 1.4), (1.65, 1.5, 1.05)): S.cap((x, 0, z), (x * 1.05, h, z), .05, '4a8a34', k=0); S.cap((x * 1.05, h, z), (x * 1.06, h + .38, z), .11, '7a4a26', k=0)
    S.ell((-1.35, .86, 1.55), (.42, .05, .42), '5fb048', k=0); [S.ell((-1.35 + .13 * np.cos(a), .97, 1.55 + .13 * np.sin(a)), (.13, .09, .08), 'ff9ac0', k=.01, R=rotm(ry=-a)) for a in np.arange(0, 6.2, 1.05)]; S.ell((-1.35, 1.02, 1.55), (.08, .08, .08), 'ffd83a', k=0)
    return S

@ce(13000, .04)
def lfreezer():  # pote de sorvete tombado na neve: três bolas em cima, colher e canudo de biscoito
    S = Sc('lfreezer'); AZ, AZ2 = '3a9ad8', '2470b0'; g = rg(6)
    S.add(lambda P: (lambda q: .85 * np.maximum(np.hypot(q[:, 0], q[:, 1]) - 1.42 + .17 * (q[:, 2] + 1) / 2.6, np.maximum(-1.15 - q[:, 2], q[:, 2] - 1.6)))(L_(P)), 'fff6ea', 0)
    q3 = lambda P: L_(P)[:, 2]; S.paint(lambda P: np.maximum(np.abs(q3(P) - .3) - .68, 1.0 - np.hypot(L_(P)[:, 0], L_(P)[:, 1])), AZ); S.paint(lambda P: np.maximum(np.maximum(np.abs(np.abs(q3(P) - .3) - .55) - .05, np.abs(q3(P) - .3) - .68), 1.0 - np.hypot(L_(P)[:, 0], L_(P)[:, 1])), 'ffd23a')
    fl = lambda P, u, v, r: np.min([np.maximum(np.abs((u) * np.sin(a) - (v) * np.cos(a)) - .035, np.hypot(u, v) - r) for a in (0, TAU / 6, TAU / 3)], 0)
    for a0 in np.arange(0, 6.2, TAU / 7): S.paint(lambda P, a0=a0: (lambda q: np.maximum(fl(P, ((np.arctan2(q[:, 0], q[:, 1]) - a0 + 9.4248) % TAU - 3.14159) * 1.35, q[:, 2] - .3, .3), 1.0 - np.hypot(q[:, 0], q[:, 1])))(L_(P)), 'ffffff')
    S.paint(lambda P: np.maximum(np.abs(np.hypot(L_(P)[:, 0], L_(P)[:, 1]) - .95) - .05, 1.5 - q3(P)), AZ); S.paint(lambda P: (lambda q: np.maximum(fl(P, q[:, 0], q[:, 1], .72), 1.5 - q[:, 2]))(L_(P)), AZ)
    S.ell((0, .0, .3), (2.2, .42, 1.9), 'd6eefc', k=0); [S.ell((x, .15, z), (r, r * .7, r), 'dff0fc', k=.1) for x, z, r in ((-1.6, -.5, .45), (1.7, .2, .5), (.9, 1.8, .45), (-1.2, 1.6, .5))]
    S.paint(lambda P: P[:, 1] - .05, '2f86c4'); [S.paint(lambda P, x=x, z=z: np.maximum(fl(P, P[:, 0] - x, P[:, 2] - z, .24), np.maximum(np.maximum(.1 - P[:, 1], P[:, 1] - .6), np.minimum(1.5 - np.hypot(L_(P)[:, 0], L_(P)[:, 1]), 1.63 - q3(P)))), '5ab4e8') for x, z in ((-1.75, .3), (1.6, -.6), (.2, 2.0), (-.9, 1.75), (1.9, .9), (-1.5, -.9))]
    S.torus(G_(0, 0, -1.12), 1.42, .2, 'a4ead4', k=.03, R=RL @ RX); bocal(S, 1.17, None, '3a2450')
    for i, a in enumerate(np.arange(0, 6.2, TAU / 11)): l = .16 + .3 * (i * 7 % 5) / 5; S.cap(G_(1.5 * np.cos(a), 1.5 * np.sin(a), -1.05), G_(1.44 * np.cos(a), 1.44 * np.sin(a), -1.0 + l), .16, 'a4ead4', rb=.12, k=.06)
    for c, x, y, z, r in (('8a5230', -.62, 1.75, .45, .72), ('fff0c0', .62, 1.72, .55, .72), ('a8dc7a', .02, 2.52, .5, .66)): S.ell(G_(x, y, z), (r, r * .92, r), c, k=0); [S.ell(G_(x + r * .85 * np.cos(b), y - r * .55, z + r * .85 * np.sin(b)), (.2, .13, .2), c, k=.05) for b in np.arange(0, 6.2, .7)]
    pg = g.normal(size=(34, 3)); pg[:, 1] = np.abs(pg[:, 1]); pg /= np.linalg.norm(pg, axis=1)[:, None]
    for i, d in enumerate(pg): o, r = ((V(.02, 2.52, .5), .66), (V(-.62, 1.75, .45), .72))[i % 2]; p = o + d * r * V(1, .92, 1); u = np.cross(d, V(.3, .2, .9)); u /= np.linalg.norm(u); S.cap(G_(*(p - u * .07)), G_(*(p + u * .07)), .035, ['ffe04a', '4ad0ff', 'ffffff', 'ff6a4a'][i % 4], k=0)
    S.ell(G_(0, 3.25, .5), (.24, .23, .24), 'e2243a', k=0); fio(S, [G_(0, 3.4, .5), G_(.06, 3.7, .55), G_(.25, 3.9, .6)], .035, '4a8a34', 4)
    S.cap(G_(-.95, 2.1, .75), G_(-1.75, 3.5, 1.35), .44, 'e8b060', rb=.05, k=0); S.paint(lambda P: np.maximum(np.minimum(np.abs(((P[:, 0] + P[:, 1] + 9) % .3) - .15), np.abs(((P[:, 0] - P[:, 1] * .4 + P[:, 2] + 9) % .3) - .15)) - .025, d_cap(P, V(*G_(-.95, 2.1, .75)), V(*G_(-1.75, 3.5, 1.35)), .46, .07)), 'b87a34')
    S.cap(G_(1.0, 1.9, .8), G_(1.6, 3.2, 1.2), .07, 'd8e0ea', k=0); S.ell(G_(1.72, 3.5, 1.3), (.24, .36, .1), 'd8e0ea', k=.05, R=rotm(rz=-.45))
    [S.cap(G_(x, -1.25 + .0, 1.3), G_(x, -1.6, 1.3), .09, 'bfe6fa', rb=.02, k=.02) for x in (-.5, 0, .45)]
    return S

@ce(13000, .04)
def lsertao():  # zabumba de cordel: a luva rasgou o couro da frente; o de trás tem o sol da xilogravura
    S = Sc('lsertao'); PR, CR, LR = '2a1c18', 'f6e6c4', 'd8602a'
    r_ = lambda P: np.hypot(L_(P)[:, 0], L_(P)[:, 1]); z_ = lambda P: L_(P)[:, 2]; an = lambda P: np.arctan2(L_(P)[:, 0], L_(P)[:, 1])
    S.add(lambda P: .9 * np.maximum(r_(P) - 1.62, np.abs(z_(P) - .15) - 1.12), LR, 0); [S.torus(G_(0, 0, z), 1.62, .15, PR, k=0, R=RL @ RX) for z in (-.95, 1.25)]
    S.paint(lambda P: np.maximum(np.abs(np.abs(((an(P) / TAU * 11 + 5.5) % 1) - .5) * 4 - 1 - (z_(P) - .15) * 1.0) - .12, np.maximum(1.5 - r_(P), np.abs(z_(P) - .15) - .96)), CR)
    S.paint(lambda P: np.maximum(r_(P) - 1.5, 1.2 - z_(P)), CR); sol = lambda P: L_(P); S.paint(lambda P: np.maximum(r_(P) - .55, 1.2 - z_(P)), LR); S.paint(lambda P: np.maximum(np.maximum(np.maximum(np.abs(((an(P) / TAU * 14 + 7) % 1) - .5) - .3 * (1.3 - r_(P)) / .65, .68 - r_(P)), r_(P) - 1.3), 1.2 - z_(P)), PR)
    for s in (-1, 1): S.paint(lambda P, s=s: np.maximum(np.hypot(sol(P)[:, 0] - s * .2, sol(P)[:, 1] - .1) - .075, 1.2 - z_(P)), PR)
    S.paint(lambda P: np.maximum(np.maximum(np.abs(np.hypot(sol(P)[:, 0], sol(P)[:, 1] + .05) - .26) - .035, sol(P)[:, 1] + .12), 1.2 - z_(P)), PR); S.paint(lambda P: np.maximum(np.abs(r_(P) - .55) - .035, 1.2 - z_(P)), PR)
    bocal(S, 1.2, None, '1c1210'); S.paint(lambda P: np.maximum(np.maximum(r_(P) - 1.5, z_(P) + .85), 1.18 - r_(P)), CR)
    for i, a in enumerate(np.arange(.2, 6.4, TAU / 7)):
        R = RL @ rotm(rz=a); o = CL_ + RL @ V(1.27 * np.cos(a), 1.27 * np.sin(a), -1.0); l = .36 + .1 * (i % 3); Q = R @ rotm(ry=.75); S.add(lambda P, o=o, Q=Q, l=l: (lambda u: .8 * np.maximum(np.abs(u[:, 0]) - .055, np.maximum(np.abs(u[:, 1]) - .5 * (1 + u[:, 2] / (l * 2)), np.maximum(u[:, 2] - .1, -l * 2 - u[:, 2]))))((P - o) @ Q), CR, .02)
    for s in (-1, 1): S.cap((s * 1.85, -.02, -.7), (s * 1.42, 1.0, -.35), .14, '6a4426', k=0); S.cap((s * 1.8, -.02, 1.3), (s * 1.4, .8, .75), .14, '6a4426', k=0)
    S.cap((-1.0, .3, 1.75), (-1.55, 3.3, 1.0), .07, 'c89a5a', k=0); S.ell((-1.58, 3.45, .96), (.24, .24, .24), 'f6e6c4', k=0)
    # mandacaru e chapéu de couro
    S.cap((1.95, 0, 1.0), (1.95, 2.5, 1.0), .3, '3f8a44', k=.02); S.cap((1.95, 1.0, 1.0), (2.5, 1.2, 1.0), .19, '3f8a44', k=.08); S.cap((2.5, 1.2, 1.0), (2.5, 1.95, 1.0), .19, '3f8a44', k=.06); S.paint(lambda P: np.maximum(np.abs(((np.arctan2(P[:, 2] - 1.0, P[:, 0] - 1.95) / TAU * 9 + 9) % 1) - .5) - .07, np.hypot(P[:, 0] - 1.95, P[:, 2] - 1.0) - .36), '9ad068'); [S.ell((1.95 + .13 * np.cos(a), 2.86, 1.0 + .13 * np.sin(a)), (.14, .09, .08), 'e2476a', k=.01, R=rotm(ry=-a)) for a in np.arange(0, 6.2, 1.05)]; S.ell((1.95, 2.92, 1.0), (.08, .08, .08), 'ffd83a', k=0)
    c = V(*G_(-.15, 1.72, .15)); S.ell(tuple(c + V(0, .12, 0)), (.55, .42, .55), '8a5228', k=0, R=RL); S.add(lambda P: .7 * np.maximum(np.abs((P - c)[:, 1] + .44 * (P - c)[:, 2] * -1 - .02 - .55 * np.maximum(np.abs((P - c)[:, 0]) - .45, 0) ** 1.0) - .06, np.hypot((P - c)[:, 0], (P - c)[:, 2] * 1.7) - 1.0), '8a5228', .04); [S.ell(tuple(c + RL @ V(.0 + x, .28, .5)), (.09, .09, .05), 'ffd23a', k=0) for x in (-.25, 0, .25)]
    return S

@ce(13000, .04)
def lpanelao():  # panela de pressão tombada na trempe: tampa aberta, feijão escorrendo, fogo embaixo
    S = Sc('lpanelao'); M, M2, PT = 'c8d0da', '8e98a8', '2a2830'
    S.add(lambda P: (lambda q: .85 * smax(np.hypot(q[:, 0], q[:, 1]) - 1.5, np.abs(q[:, 2] - .3) - 1.42, .28))(L_(P)), M, 0); z_ = lambda P: L_(P)[:, 2]; r_ = lambda P: np.hypot(L_(P)[:, 0], L_(P)[:, 1])
    S.paint(lambda P: np.maximum(np.abs(z_(P) - .3) - .3, 1.3 - r_(P)), 'd83a2a'); S.paint(lambda P: np.maximum(np.maximum(np.hypot(((np.arctan2(L_(P)[:, 0], L_(P)[:, 1]) * 1.5 + 9.45) % .63) - .315, z_(P) - .3) - .13, np.abs(z_(P) - .3) - .3), 1.3 - r_(P)), 'fff0dc'); S.paint(lambda P: np.maximum(np.minimum(np.abs(((L_(P)[:, 0] + 9.1) % .36) - .18), np.abs(((L_(P)[:, 1] + 9.1) % .36) - .18)) - .022, np.maximum(r_(P) - 1.15, 1.6 - z_(P))), M2)
    S.torus(G_(0, 0, -1.08), 1.46, .15, M2, k=.02, R=RL @ RX); bocal(S, 1.2, None, '2a1210')
    for s in (-1, 1): S.cap(G_(s * 1.45, 0, -.2), G_(s * 2.05, .0, -.2), .16, PT, k=0); S.rbox(G_(s * 2.1, 0, -.05), (.13, .2, .5), .1, PT, k=.03, R=RL)
    for i, a in enumerate(np.arange(.3, 6.4, TAU / 8)): S.ell((1.55 * np.cos(a), .24, .35 + 1.45 * np.sin(a)), (.42, .32, .4), ['8a8078', 'a0968c', '766c66'][i % 3], k=.03)
    S.cap((-1.1, .16, .9), (1.0, .3, -.2), .2, '6a4022', k=0); S.cap((1.1, .16, 1.0), (-1.0, .3, -.1), .2, '7a4a28', k=0)
    for i, (x, z, h) in enumerate(((-1.5, -.1, .8), (1.5, 0, .85), (-1.55, .55, 1.15), (1.55, .65, 1.1), (-1.3, 1.25, 1.0), (1.25, 1.35, 1.2), (-.6, 1.75, .95), (.05, 1.9, 1.25), (.65, 1.75, .9), (-.7, -.75, .5), (.7, -.8, .5))): c = ['ff6a1a', 'ff8a1e'][i % 2]; S.cap((x, .22, z), (x * 1.12, .25 + h * .45, z * 1.06), .2, c, rb=.17, k=.04); S.cap((x * 1.12, .25 + h * .45, z * 1.06), (x * 1.06 + .07 * (-1) ** i, .25 + h, z * 1.03), .17, c, rb=.015, k=.03); S.cap((x * 1.16, .2, z * 1.12), (x * 1.18, .2 + h * .5, z * 1.13), .13, 'ffd23a', rb=.02, k=0)
    # tampa aberta para cima, com válvula e pino de vapor
    T = RL @ rotm(rx=-1.15); o = CL_ + RL @ V(0, 1.55, -.75); tp_ = lambda *v: tuple(o + T @ V(*v)); S.cyl(tp_(0, 1.4, 0), 1.45, .13, M, rad=.1, k=0, R=T @ RX); S.ell(tp_(0, 1.4, .1), (1.1, 1.1, .32), M, k=.05, R=T); S.paint(lambda P: (lambda u: np.maximum(np.maximum(-np.sin(np.arctan2(u[:, 0], u[:, 1] - 1.4) * 6) * .3, np.hypot(u[:, 0], u[:, 1] - 1.4) - 1.12), .1 - u[:, 2]))((P - o) @ T), 'd83a2a'); S.torus(tp_(0, 1.4, -.12), 1.2, .08, 'd83a2a', k=0, R=T @ RX); S.cap(tp_(0, 1.4, .35), tp_(0, 1.4, .8), .13, PT, k=0); S.ell(tp_(0, 1.4, .85), (.26, .26, .16), 'ffc83a', k=0, R=T); S.rbox(tp_(0, 2.75, .05), (.2, .55, .13), .1, PT, k=0, R=T); [S.ell(tp_(x, 1.4 + y, 1.15 + d), (r, r, r), 'f4f6fa', k=.06) for x, y, d, r in ((0, 0, .1, .22), (.15, .2, .35, .28), (-.1, .42, .62, .34), (.2, .55, .85, .24))]
    # feijão escorrendo
    [S.cap(G_(x, -1.22, -1.2), G_(x * 1.1, -1.4 - l, -1.35), .17, '5a2820', rb=.13, k=.08) for x, l in ((-.45, .2), (0, .35), (.4, .12))]; g = rg(3); [S.ell((g.uniform(-1, 1), .1, -1.6 + g.uniform(-.35, .3)), (.13, .09, .09), ['3a1c18', '6a3024'][i % 2], k=0, R=rotm(ry=g.uniform(0, 3))) for i in range(12)]
    return S

@ce(13000, .04)
def lvolta():  # casinha do caramelo: o caminho de casa. Telha, osso na placa, tigela e o rabo aparecendo atrás
    S = Sc('lvolta'); Y, Y2 = 'f4c23a', 'd89a24'
    S.rbox((0, 1.55, .25), (1.65, 1.5, 1.4), .06, Y, k=0); S.paint(lambda P: np.maximum(np.abs(((P[:, 1]) % .42) - .21) * -1 + .19, 3.0 * 0 + np.abs(P[:, 1] - 1.5) - 1.6), Y2); [S.rbox((sx * 1.63, 1.55, .25 + sz * 1.38), (.13, 1.52, .13), .05, 'fff4e0', k=0) for sx in (-1, 1) for sz in (-1, 1)]; S.add(lambda P: .7 * np.maximum(np.abs(P[:, 0]) * .8 + (P[:, 1] - 3.0) - 1.3, np.maximum(3.0 - P[:, 1], np.abs(P[:, 2] - .25) - 1.35)), Y, 0)
    S.add(lambda P: .8 * (np.hypot(np.abs(np.hypot(P[:, 0] / 1.3, (P[:, 1] - 1.93) / 1.42) - 1) * 1.3, (P[:, 2] + 1.17) * .9) - .15), 'fff4e0', 0); bocal(S, 1.2, None, '3a2430')
    for s in (-1, 1):
        for r in range(4):
            for i in range(9): z = -1.45 + i * .425; u = .05 + r * .5; f = lambda u: (s * u * 1.02, 4.45 - u * .82, z); a, b = f(u), f(u + .56); S.cap((a[0], a[1], a[2]), (b[0], b[1] + .05, b[2]), .19, ['d8583a', 'c84a2e', 'e46a48'][(i * 2 + r) % 3], rb=.22, k=0)
    S.cap((0, 4.52, -1.6), (0, 4.52, 2.1), .2, 'c84a2e', k=0)
    # atrás: janelinha com cortina, vaso e o rabo do dono da casa
    S.rbox((.5, 1.95, 1.64), (.62, .58, .07), .04, 'fff4e0', k=0); S.paint(lambda P: np.maximum(np.max(np.abs(P[:, :2] - V(.5, 1.95)) - V(.48, .44), axis=1), 1.6 - P[:, 2]), '4a88c0'); [S.paint(lambda P, s=s: np.maximum(np.maximum(np.abs(P[:, 0] - .5 - s * .48) - .14 - .3 * np.clip(P[:, 1] - 1.85, 0, 1), np.max(np.abs(P[:, :2] - V(.5, 1.95)) - V(.48, .44), axis=1)), 1.6 - P[:, 2]), 'e2432f') for s in (-1, 1)]; S.rbox((.5, 1.3, 1.76), (.7, .09, .2), .04, '8a5a30', k=0); [S.ell((.5 + x, 1.5, 1.78), (.15, .14, .13), c, k=0) for x, c in ((-.5, '5fae3e'), (-.25, 'ffc82a'), (.25, 'ffc82a'), (.5, '5fae3e'))]
    S.ell((.5, 1.86, 1.68), (.34, .34, .2), 'd8954a', k=0); S.ell((.5, 1.74, 1.86), (.17, .13, .12), 'fff0d8', k=.02); S.ell((.5, 1.8, 1.97), (.07, .05, .04), '2a1a18', k=0)
    for s in (-1, 1): S.cap((.5 + s * .26, 2.1, 1.7), (.5 + s * .43, 1.82, 1.8), .11, 'a8642a', rb=.1, k=.02); S.ell((.5 + s * .14, 1.94, 1.85), (.05, .07, .035), '20181c', k=0); S.ell((.5 + s * .14 + .015, 1.965, 1.882), (.02, .024, .014), 'ffffff', k=0)
    for x, y in ((-1.0, .75), (-.72, 1.15), (-1.02, 1.55)): [S.paint(lambda P, a=a, b=b, r=r, x=x, y=y: np.maximum(np.hypot(P[:, 0] - x - a, P[:, 1] - y - b) - r, 1.6 - P[:, 2]), '8a5a20') for a, b, r in ((0, 0, .1), (-.12, .13, .05), (-.04, .18, .05), (.05, .18, .05), (.13, .12, .05))]
    # placa de osso na frente e tigela
    S.cap((-.42, 3.74, -1.26), (.42, 3.74, -1.26), .15, 'fffaf0', k=0); [S.ell((sx * .5, 3.74 + sy * .13, -1.26), (.17, .16, .15), 'fffaf0', k=.03) for sx in (-1, 1) for sy in (-1, 1)]
    S.cyl((2.2, .2, -.6), .42, .2, 'd83a2a', rad=.06, k=0); S.cyl((2.2, .38, -.6), .33, .06, '8a5230', rad=.03, k=0); [S.ell((2.2 + x, .46, -.6 + z), (.11, .08, .11), 'a86a38', k=0) for x, z in ((0, 0), (.16, .1), (-.15, .08), (.05, -.17))]; S.ell((-2.1, .2, -.3), (.24, .24, .24), 'a8e04a', k=0); S.paint(lambda P: np.maximum(np.abs(P[:, 0] + 2.1 + .12 * np.sin(P[:, 1] * 12)) - .025, np.linalg.norm(P - V(-2.1, .2, -.3), axis=1) - .3), 'ffffff')
    return S

@ce(5000, .035, 1024)
def alvochao():  # alvo de tábua com corda, pintado à mão e gasto de tanto pé
    S = Sc('alvochao'); r = lambda P: np.hypot(P[:, 0], P[:, 2]); S.add(lambda P: .9 * np.maximum(r(P) - 3.15, np.abs(P[:, 1] - .1) - .12), 'd8a468', 0); S.torus((0, .16, 0), 3.15, .16, 'e8d8b0', k=0); S.paint(lambda P: np.maximum(np.maximum(np.sin(np.arctan2(P[:, 2], P[:, 0]) * 58 + P[:, 1] * 9) * -1 + .55, 2.98 - r(P)), -9), 'b89a68', soft=.4)
    topo = lambda P: .12 - P[:, 1]; gasto = lambda P: .035 * np.sin(P[:, 0] * 7) * np.sin(P[:, 2] * 6 + 1)
    for R0, c in ((2.75, 'fff4e0'), (2.2, 'e2432f'), (1.6, 'fff4e0'), (1.0, 'ffc82a')): S.paint(lambda P, R0=R0: np.maximum(r(P) - R0 + gasto(P), np.maximum(topo(P), r(P) - 2.95)), c)
    S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 9.3) % .62) - .31) * -1 + .287, np.maximum(r(P) - 2.97, 0 * r(P) - 1)), '8a5a30')
    for s in (-1, 1):  # marca de tênis
        a = lambda P, s=s: (P[:, 0] - s * .3) * 1.0; S.paint(lambda P, s=s: np.maximum(np.minimum(np.hypot((P[:, 0] - s * .38) / .29, (P[:, 2] + .3) / .46) - 1, np.hypot((P[:, 0] - s * .35) / .22, (P[:, 2] - .5) / .25) - 1) * .2, topo(P)), '7a4a24'); [S.paint(lambda P, s=s, z=z: np.maximum(np.maximum(np.abs(P[:, 2] - z) - .025, np.abs(P[:, 0] - s * .38) - .24), topo(P)), 'ffc82a') for z in (-.5, -.3, -.1)]
    [S.paint(lambda P, z=z: np.maximum(np.maximum(np.abs(P[:, 2] - z + -.0 - np.abs(P[:, 0]) * .8) - .09, np.abs(P[:, 0]) - .42), topo(P)), 'e2432f') for z in (-2.05,)]
    return S
@ce(9000, .04)
def quadroluva():  # moldura da placa da luva: poste torto, lâmpada de parque e a luvinha em cima (o texto é do jogo)
    S = Sc('quadroluva'); W, W2 = '8a5a30', 'a87040'
    for s in (-1, 1): S.cap((s * 3.7, -.1, .1), (s * 3.62, 7.9, .1), .2, W, rb=.17, k=0); S.ell((s * 3.62, 7.98, .1), (.27, .2, .27), 'ffc82a', k=0); [S.torus((s * 3.66, y, .1), .22, .06, 'e8d8b0', k=0, R=np.eye(3)) for y in (3.1, 3.22, 7.55, 7.67)]; S.cap((s * 3.7, 1.0, .1), (s * 3.0, -.05, .75), .1, W, k=.02)
    for y in (3.25, 7.75): S.rbox((0, y, 0), (4.15, .2, .2), .08, W2, k=0, R=rotm(rz=.012 * (1 if y > 5 else -1)))
    for s in (-1, 1): S.rbox((s * 4.02, 5.5, 0), (.2, 2.35, .19), .08, W2, k=0)
    S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + P[:, 1] * .15 + 20) % 1.6) - .8) - .4, np.minimum(np.abs(P[:, 1] - 3.25), np.abs(P[:, 1] - 7.75)) - .26), 'e2432f')
    for f in (-1, 1):
        for i, x in enumerate(np.arange(-3.6, 3.7, .8)): [S.ell((x, y, f * .24), (.12, .12, .1), ['fff2a8', 'ffc82a'][i % 2], k=0) for y in (3.25, 7.75)]
        for i, y in enumerate(np.arange(4.05, 7.1, .8)): [S.ell((s * 4.02, y, f * .23), (.12, .12, .1), ['ffc82a', 'fff2a8'][i % 2], k=0) for s in (-1, 1)]
    L = 'e2382c'; S.cyl((0, 8.12, 0), .34, .3, 'fff4e0', rad=.06, k=0); S.ell((0, 8.68, 0), (.52, .5, .4), L, k=.08); S.ell((0, 9.0, -.06), (.46, .34, .42), L, k=.1); S.cap((-.42, 8.55, -.1), (-.5, 8.95, -.2), .19, L, rb=.17, k=.03); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 8.16) - .05, np.hypot(P[:, 0], P[:, 2]) - .5), '3a78c8')
    for s in (-1, 1): [S.cap((s * .36, 8.45 + .22 * j, 0), (s * (1.15 + .12 * j), 8.45 + .5 * j, 0), .07, 'ffc82a', rb=.03, k=0) for j in range(3)]
    return S
centro.C_.update(C_); centro.FACES = FACES

# A praça e o quintal da Dona Chica: a geladeira-galinha, a cabeça que cospe ovo, quadro de recordes, varal, caixa d'água, horta, muro
from centro3 import *
import centro
C_ = {}
RX = rotm(rx=1.5708)
FACES = {}
def ce(faces, step=.045, tex=1024):
    def d(f): C_[f.__name__] = f; FACES[f.__name__] = (faces, step, tex); return f
    return d
def tijolo(S, cond, L=.42, H=.2, cor='8a3a22'):  # rejunte
    S.paint(lambda P: np.maximum(np.minimum(np.abs((P[:, 1] % H) - H / 2) - H / 2 + .018, np.abs(((P[:, 0] + P[:, 2] + np.floor(P[:, 1] / H) % 2 * L / 2 + 40) % L) - L / 2) - L / 2 + .018) * -1 * -1, cond(P)) if False else np.maximum(np.minimum(H / 2 - .02 - np.abs((P[:, 1] % H) - H / 2), L / 2 - .02 - np.abs(((P[:, 0] + P[:, 2] + np.floor(P[:, 1] / H) % 2 * L / 2 + 40) % L) - L / 2)), cond(P)), cor)
def sorriso(S, x, y, z, w, cor='3a1a10', gr=.04, curva=.9):
    S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - y - curva / w * .35 * (P[:, 0] - x) ** 2) - gr, np.abs(P[:, 0] - x) - w), P[:, 2] - z), cor)
def caixa(P, c, h): return np.max(np.abs(P - V(*c)) - V(*h), axis=1)

@ce(16000, .05)
def geladeira():  # 1 unidade = 2,5 studs (antes da escala da Chocadeira). Geladeira de vó virada galinha choca, sentada em palha
    S = Sculpt('geladeira'); EN, E2, CR = 'a4d8c4', '86bca8', 'dfe4e8'; g = rg(5)
    for x in (-2.2, 2.2):
        for z in (-1.5, 1.5): S.rbox((x, .34, z), (.72, .34, .46), .04, 'c8583a', k=0); S.rbox((x + .06, 1.0, z), (.72, .32, .46), .04, 'b84c30', k=0)
    [S.paint(lambda P, x=x, y=y, z=z: np.maximum(np.maximum(np.abs(P[:, 0] - x) - .13, np.abs(P[:, 1] - y) - .09), np.abs(P[:, 2] - z) - .06), '5a2214') for x in np.arange(-2.75, 2.9, .37) for y in (.22, .46, .88, 1.12) for z in (-1.96,)]
    S.rbox((0, 5.7, 0), (3.0, 4.4, 2.25), .95, EN, k=0); S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - 9, np.maximum(P[:, 1] - 1.95, 1.3 - P[:, 1])), E2); so(S, -1); S.rbox((0, 5.95, -2.28), (2.72, 3.85, .22), .5, 'b0e2d0', k=.02); i1 = len(S.shapes); S.paint(lambda P: np.maximum(np.abs(d_rbox(P * V(1, 1, 0), V(0, 5.95, 0), V(2.8, 3.93, 1), .5)) - .07, P[:, 2] + 1.55), '4a6a60'); so(S, i1 - 2)
    # visor: a barriga que choca (a lâmpada e o vidro são do jogo)
    S.carve(lambda P: d_rbox(P, V(0, 6.6, -2.7), V(1.75, 1.35, .9), .4), '5a3218', .03)
    # saia de crochê em volta do visor e palha saindo por baixo
    for i in range(44): x = g.uniform(-3.1, 3.1); z = g.choice([-2.5, 2.2]) + g.uniform(-.3, .3); y = g.uniform(1.25, 1.75); S.cap((x, y, z), (x + g.uniform(-.7, .7), y - g.uniform(.1, .7), z + np.sign(z) * g.uniform(.05, .5)), .055, ['ffdc74', 'f0bc48', 'ffeaa0'][i % 3], k=.01)
    for i in range(24): s = g.choice([-1, 1]); z = g.uniform(-2.2, 2.2); y = g.uniform(1.25, 1.75); S.cap((s * 2.95, y, z), (s * (3.1 + g.uniform(.1, .5)), y - g.uniform(.1, .7), z + g.uniform(-.6, .6)), .055, ['ffdc74', 'f0bc48', 'ffeaa0'][i % 3], k=.01)
    # asas: panos de prato dobrados em camadas de pena
    for s in (-1, 1):
        for j, (y, L, c) in enumerate(((7.9, 1.0, 'fff8ee'), (7.1, 1.35, 'f4c83a'), (6.2, 1.6, 'e8485a'), (5.2, 1.7, '3a8ac8'))):
            for i in range(4 - j // 2): z = -1.1 + i * .82 + j * .14; S.ell((s * (3.12 + .1 * (3 - j)), y - .35, z), (.17, L * .62, .5), c, k=.02, R=rotm(rx=-.28) @ rotm(rz=s * .13)); S.paint(lambda P, s=s, y=y, z=z, j=j: np.maximum(np.maximum(np.minimum(np.abs(((P[:, 1] + .3 * P[:, 2]) % .3) - .15), np.abs(((P[:, 2] - .3 * P[:, 1] + 9) % .3) - .15)) - .03, 3.12 - np.abs(P[:, 0])), np.maximum(np.abs(P[:, 1] - y + .35) - .7, np.abs(P[:, 2] - z) - .5) + (0 if j == 0 else 9)), 'e8485a')
        S.ell((s * 2.98, 8.4, -.3), (.36, .55, 1.0), EN, k=.15)
    # rabo: leque de espanadores
    for i, a in enumerate(np.linspace(-1.15, 1.15, 9)):
        d = V(np.sin(a), np.cos(a) * .95 + .1, .55); d /= np.linalg.norm(d); b = V(np.sin(a) * .6, 6.6, 2.2); S.cap(tuple(b), tuple(b + d * 1.7), .1, 'c08a4c', k=.03); c = ['e8485a', 'f4b82a', '3a8ac8', '4aa85a', 'fff6e4'][i % 5]; [S.ell(tuple(b + d * (1.9 + j * .5)), (.42 - .05 * j, .42 - .05 * j, .3), c, k=.08) for j in range(4)]
    # pescoço sanfonado
    [S.torus((0, 10.12 + j * .2, 0), 1.0 - .03 * j, .16, ['c8ccd2', 'e4e8ec'][j % 2], k=.03) for j in range(3)]; S.cyl((0, 10.3, 0), .95, .5, 'a8acb4', rad=.05, k=.02)
    # botijão com touca, e o recado da Dona Chica
    S.cyl((4.25, 1.05, .9), .82, 1.9, '3a78b8', rad=.4, k=0); S.cyl((4.25, .1, .9), .62, .3, '2a5a90', rad=.05, k=.02); S.torus((4.25, 2.35, .9), .4, .09, '3a78b8', k=.02); S.cyl((4.25, 2.2, .9), .2, .5, 'f4c23a', rad=.04, k=.01); [olho(S, (4.25 + s * .28, 1.35, .13), .17, (s * .1, 0, -1)) for s in (-1, 1)]; S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - .82 - .6 * (P[:, 0] - 4.25) ** 2) - .03, np.abs(P[:, 0] - 4.25) - .25), np.abs(P[:, 2] - .1) - .5), '14304e')
    p = [(4.25, 2.4, .9), (4.3, 3.0, .95), (3.95, 3.45, .8), (3.5, 3.15, .6), (3.35, 2.6, .5), (3.2, 2.35, .4), (2.8, 2.35, .3)]; from base4 import curva
    q = curva(p, 9); [S.cap(q[i], q[i + 1], .1, 'f4802a', k=0) for i in range(len(q) - 1)]
    return S
@ce(17000, .04)
def visorchoca():  # tudo o que fica na porta: visor com os ovos na luz, crochê, termômetro, calendário e ímãs
    S = Sculpt('visorchoca'); CR = 'dfe4e8'; S.rbox((0, 6.6, -1.98), (1.8, 1.4, .06), .05, '6a3a1a', k=0)
    S.add(lambda P: np.maximum(np.abs(d_rbox(P * V(1, 1, 0), V(0, 6.6, 0), V(1.78, 1.38, 9), .42)) - .13, np.abs(P[:, 2] + 2.55) - .16), CR, 0)
    for r in (0, 1): S.rbox((0, 5.32 + r * 1.3, -2.32), (1.7, .05, .28), .03, CR, k=0); [S.ell((-1.25 + i * .625, 5.72 + r * 1.3, -2.33), (.27, .35, .22), ['fff0d4', 'e8b88a', 'fff8ea', 'd89a68', '9ad0e0'][(i + r * 2) % 5], k=0) for i in range(5)]
    for i in range(26): a = i * TAU / 26; S.ell((np.cos(a) * 2.12, 6.6 + np.sin(a) * 1.72, -2.5), (.235, .235, .09), ['fff6e4', 'e8485a'][i % 2], k=0)
    # puxador, termômetro (o ponteiro é do jogo), emblema de ovo e ímãs
    S.cap((2.36, 5.0, -2.72), (2.36, 7.6, -2.72), .17, CR, k=0); [S.cap((2.36, y, -2.4), (2.36, y, -2.72), .14, CR, k=.03) for y in (5.1, 7.5)]
    S.cyl((-1.2, 3.75, -2.52), .86, .26, CR, rad=.08, k=0, R=RX); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] + 1.2, P[:, 1] - 3.75) - .72, P[:, 2] + 2.5), 'fff6e0'); [S.paint(lambda P, a=a, c=c: np.maximum(np.hypot(P[:, 0] + 1.2 - .56 * np.sin(a), P[:, 1] - 3.75 - .56 * np.cos(a)) - .075, P[:, 2] + 2.5), c) for a, c in zip(np.radians(np.arange(-120, 121, 40)), ('3a8ac8', '3a8ac8', '4aa85a', '4aa85a', 'f4b82a', 'e8702a', 'd8242a'))]
    S.rbox((1.15, 3.75, -2.54), (.62, .82, .05), .04, 'fffaf0', k=0, R=rotm(rz=.05)); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 0] - 1.15) - .56, np.abs(P[:, 1] - 4.3) - .2), P[:, 2] + 2.54), 'd8342e'); [S.paint(lambda P, x=x, y=y: np.maximum(np.hypot(P[:, 0] - x, P[:, 1] - y) - .05, P[:, 2] + 2.54), '3a4a6a') for x in np.arange(.72, 1.6, .17) for y in (3.95, 3.76, 3.57, 3.38, 3.2)]; S.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0] - 1.4, P[:, 1] - 3.57) - .11) - .02, P[:, 2] + 2.54), 'd8342e')
    S.ell((1.15, 4.62, -2.6), (.17, .13, .1), 'e8485a', k=0); S.ell((.15, 4.75, -2.55), (.2, .16, .1), 'ffd23a', k=0); [S.ell((-2.1, 8.2 - j * .25, -2.54), (.28 - j * .07, .16, .09), c, k=.01) for j, c in enumerate(('4aa85a', 'fff6e4', 'e8485a'))]; S.ell((-2.15, 5.0, -2.55), (.14, .3, .1), 'ffd23a', k=0, R=rotm(rz=.6)); S.ell((2.1, 8.7, -2.54), (.22, .26, .1), 'e84a78', k=0); [S.ell((2.1 + s * .1, 9.0, -2.55), (.1, .07, .06), '4aa85a', k=.01, R=rotm(rz=s * .5)) for s in (-1, 1)]
    return S
@ce(12000, .045)
def cabecachoca():  # 1 unidade = 2 studs. Cabeça da geladeira-galinha: gira, mira e cospe o ovo pelo bico. Pivô em y=0
    S = Sculpt('cabecachoca'); EN = 'a4d8c4'; S.torus((0, .15, 0), 1.2, .2, 'dfe4e8', k=0); S.ell((0, 1.95, 0), (2.05, 1.95, 1.95), EN, k=.1); S.ell((0, .9, 0), (1.45, .8, 1.4), EN, k=.3); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .72) - .07, P[:, 1] - 2), 'fff6e4')
    d = U3((0, .55, -1)); a = V(0, 1.85, -1.4); b = a + d * 2.1; up = U3(np.cross(d, V(1, 0, 0)))  # bico: tubo que abre
    ax = lambda P: (P - a) @ d; ra = lambda P: np.linalg.norm((P - a) - ax(P)[:, None] * d, axis=1)
    S.add(lambda P: smax(ra(P) - (1.0 - .2 * np.clip(ax(P) / 2.1, 0, 1)), np.abs(ax(P) - 1.0) - 1.1, .12), 'ff9a2a', .08); S.add(lambda P: smax(ra(P) - .56, .35 - ax(P), .08), '7a1e14', .06, sub=True); S.torus(tuple(b + d * -.02), .72, .17, 'ffb84a', k=.03, R=np.stack([V(1, 0, 0), d, np.cross(V(1, 0, 0), d)], 1)); [S.ell(tuple(a + d * .75 + up * .95 * -np.sign(up[1]) * -1 + V(s * .28, 0, 0)), (.09, .06, .14), 'a84a10', k=0) for s in (-1, 1)]
    for s in (-1, 1):
        S.ell((s * .82, 2.95, -1.35), (.72, .78, .5), 'dfe4e8', k=.02); olho(S, (s * .82, 2.97, -1.5), .58, (s * .05, -.05, -1), iris='2a4a8a'); S.paint(lambda P, s=s: np.linalg.norm(P - V(s * .84, 2.93, -2.05), axis=1) - .2, '10141c'); S.paint(lambda P, s=s: np.linalg.norm(P - V(s * .84 - .13, 3.12, -2.05), axis=1) - .1, 'ffffff')
        [S.cap((s * (.5 + j * .3), 3.52 + .1 * (j == 1), -1.75), (s * (.42 + j * .42), 3.82 + .12 * (j == 1), -1.95), .055, '2a2430', rb=.02, k=0) for j in range(3)]; S.ell((s * 1.62, 1.7, -1.05), (.34, .28, .26), 'ff8a9a', k=.04); S.ell((s * .34, .75, -1.55), (.3, .55, .26), 'e8283a', k=.06)
        S.cyl((s * 2.02, 2.1, .1), .42, .22, 'fff6e4', rad=.08, k=.02, R=rotm(rz=1.5708)); S.ell((s * 2.2, 2.1, .1), (.18, .3, .3), 'e8485a', k=.02)
    # crista: duas luvas de borracha de lavar louça
    for z, r in ((-.35, 0), (.55, .12)):
        S.ell((0, 3.95, z), (.95, .5, .3), 'e8283a', k=.12)
        for i, x in enumerate((-.85, -.42, .0, .42, .85)): h = [.75, 1.15, 1.3, 1.15, .8][i]; S.cap((x * .8, 4.1, z), (x * 1.35 + r, 4.1 + h, z + .1), .25, 'f03a4a' if i % 2 else 'e8283a', rb=.22, k=.08)
    S.torus((0, 3.62, .1), .98, .09, 'ff7a84', k=.02, R=rotm(rx=.0))
    # lenço de chita amarrado atrás
    S.paint(lambda P: np.maximum(.62 + .18 * np.abs(P[:, 0]) - P[:, 2], .9 - P[:, 1]), 'f4b82a'); g = rg(7); q = g.normal(size=(26, 3)); q[:, 2] = np.abs(q[:, 2]) + .4; q = q / np.linalg.norm(q, axis=1)[:, None] * V(2.05, 1.95, 1.95) + V(0, 1.95, 0); S.paint(lambda P: np.maximum(np.min([np.linalg.norm(P - k, axis=1) for k in q], 0) - .17, .8 + .18 * np.abs(P[:, 0]) - P[:, 2]), 'e8485a'); S.paint(lambda P: np.maximum(np.min([np.linalg.norm(P - k, axis=1) for k in q], 0) - .07, .8 + .18 * np.abs(P[:, 0]) - P[:, 2]), 'fff6e4'); S.ell((0, 1.3, 2.0), (.3, .26, .24), 'f4b82a', k=.05); [S.ell((s * .5, 1.05, 2.2), (.55, .22, .12), 'f4b82a', k=.04, R=rotm(rz=s * .5)) for s in (-1, 1)]; return S
@ce(9000, .05)
def quadrorec():  # 1 un = 2 studs. A lousa (15 x 8,5 em y 7,6) é do jogo; aqui a moldura com dois galos, troféu e telhadinho
    S = Sculpt('quadrorec'); MD, M2 = 'b8713a', '8a4e24'
    for s in (-1, 1):
        S.cap((s * 4.15, -.1, 0), (s * 4.15, 6.7, 0), .27, MD, k=0); S.paint(lambda P, s=s: np.maximum(np.abs(P[:, 0] - s * 4.15) - .3, np.maximum(np.sin(P[:, 1] * 4.5 + np.arctan2(P[:, 2], P[:, 0] - s * 4.15)) - .1, P[:, 1] - 6.4)), ['d8344a', '2f7fc0'][(s + 1) // 2]); so(S, -1); S.rbox((s * 4.15, .2, 0), (.4, .22, .9), .08, M2, k=.02)
        # galo de barro que segura a moldura
        x = s * 5.0; S.ell((x, 2.7, -.1), (.62, .78, .55), 'e8702a', k=.05); S.cap((x, 3.1, -.1), (x - s * .12, 4.1, -.2), .4, 'f4b82a', rb=.3, k=.12); S.ell((x - s * .12, 4.35, -.25), (.36, .38, .34), 'f4b82a', k=.05); S.cap((x - s * .12, 4.32, -.55), (x - s * .12, 4.24, -.85), .1, 'f08020', rb=.02, k=0); [S.ell((x - s * .12, 4.78 - .03 * abs(j), -.25 + j * .17), (.1, .17, .1), 'd8242a', k=.03) for j in (-1, 0, 1)]; S.ell((x - s * .12, 4.05, -.58), (.09, .16, .07), 'd8242a', k=.02); [olho(S, (x - s * .12 + e * .19, 4.44, -.5), .1, (e * .4, 0, -1)) for e in (-1, 1)]; [S.cap((x + s * .3, 2.8, .1), (x + s * (.9 + .12 * j), 3.0 + .42 * j, .15), .17, c, rb=.08, k=.03) for j, c in enumerate(('2f7fc0', '3aa860', 'd8344a', '8a4ac0'))]; [S.cap((x + e * .2, 2.1, -.1), (x + e * .2, 1.6, -.1), .06, 'f0a030', k=0) for e in (-1, 1)]; S.rbox((x, 1.5, -.1), (.7, .12, .45), .06, MD, k=0); S.ell((x - s * .5, 2.8, -.3), (.42, .3, .22), 'd8582a', k=.04, R=rotm(rz=s * .3))
    for y, h in ((6.12, .26), (1.5, .22)): S.rbox((0, y, 0), (4.2, h, .3), .08, MD, k=.02)
    S.rbox((0, 1.2, -.5), (3.9, .08, .3), .05, M2, k=0); [S.cap((-2.6 + i * .5, 1.36, -.55), (-2.3 + i * .5, 1.36, -.5), .07, c, k=0) for i, c in enumerate(('ffffff', 'ffd0d8', 'fff0a0', 'b8e0ff'))]; S.rbox((2.4, 1.42, -.52), (.42, .13, .17), .05, '4a3a30', k=0)
    for s in (-1, 1): S.add(lambda P, s=s: d_rbox(P - np.stack([0 * P[:, 0], .06 * np.cos(P[:, 0] * 9), 0 * P[:, 0]], 1), V(0, 6.92, s * .5), V(4.9, .1, .75), .08, rotm(rx=s * .5)), 'd86a3a', 0)
    S.cap((-4.9, 7.32, 0), (4.9, 7.32, 0), .15, 'b84e28', k=.02)
    S.cyl((0, 7.55, -.1), .45, .3, M2, rad=.05, k=.02); S.cap((0, 7.6, -.1), (0, 8.1, -.1), .12, 'f4c23e', k=.03); S.add(lambda P: smax(np.hypot(P[:, 0], P[:, 2] + .1) - .32 - .42 * np.clip((P[:, 1] - 8.0) / .9, 0, 1) ** .6, np.abs(P[:, 1] - 8.45) - .45, .06), 'f4c23e', .03); [S.torus((s * .75, 8.5, -.1), .24, .07, 'f4c23e', k=.02, R=RX) for s in (-1, 1)]; S.ell((0, 9.05, -.1), (.42, .52, .42), 'fff2d8', k=0); estrelinha(S, 0, 8.5, -.78, .24, 'fff6c8', .3)
    [S.cap((x, 6.0, -.32), (x + .02, 5.72, -.36), .035, 'fff6e4', k=0) or S.cyl((x, 5.6, -.38), .15, .07, c, rad=.02, k=0, R=RX) for x, c in ()]; return S
@ce(12000, .055)
def varalzao():  # 1 un = 2 studs: 24 de comprimento. Bambu, colcha de retalho, ceroula, camisa 10 e o gato que furou o lençol
    S = Sculpt('varalzao'); BB = 'c8b45a'
    for s in (-1, 1): S.cap((s * 6, -.1, 0), (s * 5.85, 5.0, 0), .2, BB, rb=.16, k=0); S.cap((s * 5.85, 4.9, 0), (s * 5.5, 5.5, 0), .13, BB, rb=.09, k=.04); S.cap((s * 5.85, 4.9, 0), (s * 6.25, 5.5, 0), .13, BB, rb=.09, k=.04); [S.torus((s * (6 - .15 * y / 5), y, 0), .19, .045, '9a8638', k=.02) for y in (.9, 1.9, 2.9, 3.9)]
    fio = lambda x: 4.95 - .55 * (1 - (x / 5.85) ** 2); xs = np.linspace(-5.85, 5.85, 22); [S.cap((xs[i], fio(xs[i]), 0), (xs[i + 1], fio(xs[i + 1]), 0), .045, 'f4f0e4', k=0) for i in range(21)]
    def pano(x0, x1, h, cor, f=.05, fr=5, extra=None):
        c = (x0 + x1) / 2; w = (x1 - x0) / 2
        def d(P): t = np.clip((fio(P[:, 0]) - P[:, 1]) / h, 0, 1); z = P[:, 2] - (.05 + f * 3 * t) * np.sin(P[:, 0] * fr) * t - .28 * t * t; o = np.maximum(np.maximum(np.abs(P[:, 0] - c) - w, np.maximum(P[:, 1] - fio(P[:, 0]) - .06, fio(P[:, 0]) - h - P[:, 1])), np.abs(z) - .055); return (o if extra is None else np.maximum(o, -extra(P))) * .75
        S.add(d, cor, 0); return lambda P: np.maximum(np.maximum(np.abs(P[:, 0] - c) - w - .03, np.abs(P[:, 1] - fio(P[:, 0]) + h / 2) - h / 2 - .1), np.abs(P[:, 2] - .15) - .8)
    a = pano(-5.4, -3.0, 2.9, 'fff6e4', .06, 4); CR = ['e8485a', 'f4b82a', '3a8ac8', '4aa85a', 'f08ab0', '8a5ac0']
    for i in range(5):
        for j in range(6): S.paint(lambda P, i=i, j=j: np.maximum(a(P), np.maximum(np.abs(P[:, 0] + 5.16 - i * .48) - .22, np.abs(fio(P[:, 0]) - P[:, 1] - .25 - j * .48) - .22)), CR[(i * 2 + j * 5 + i * j) % 6])
    [S.paint(lambda P, i=i, j=j: np.maximum(a(P), np.hypot(P[:, 0] + 5.16 - i * .48, fio(P[:, 0]) - P[:, 1] - .25 - j * .48) - .08), 'fff6e4') for i in range(5) for j in range(6) if (i + j) % 2]
    ceroula = lambda P: np.maximum(np.abs(P[:, 0] + 2.05) - .06 - .16 * (fio(P[:, 0]) - P[:, 1] - .8), .8 + P[:, 1] - fio(P[:, 0])); b = pano(-2.75, -1.35, 1.75, 'f8f4ff', .04, 5, ceroula); [S.paint(lambda P, x=x, y=y: np.maximum(b(P), np.minimum(np.minimum(np.hypot(P[:, 0] - x + .07, fio(x) - P[:, 1] - y) - .085, np.hypot(P[:, 0] - x - .07, fio(x) - P[:, 1] - y) - .085), np.abs(P[:, 0] - x) + np.abs(fio(x) - P[:, 1] - y - .07) - .15)), 'e8485a') for x, y in ((-2.45, .45), (-1.7, .4), (-2.05, .62), (-2.5, 1.15), (-1.6, 1.1), (-2.4, 1.55))]
    m = pano(-.95, .75, 2.0, 'ffd23a', .04, 4); [S.rbox((-.1 + s * 1.05, fio(0) - .4, .05), (.36, .26, .07), .05, 'ffd23a', k=.03, R=rotm(rz=s * .6)) for s in (-1, 1)]; S.paint(lambda P: np.maximum(m(P), np.abs(fio(P[:, 0]) - P[:, 1] - 1.86) - .08), '3aa85a'); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] + .1, fio(0) - P[:, 1] - .02) - .3, np.abs(P[:, 2]) - .4), '3aa85a'); escreve(S, '10', (-.1, fio(0) - 1.05, 0), .75, '2a6a3a', .9)
    furo = lambda P: np.hypot((P[:, 0] - 2.9), (P[:, 1] - 3.05)) - .5; l = pano(1.3, 4.5, 3.3, 'e4f2ff', .07, 3.4, furo); [S.paint(lambda P, i=i: np.maximum(l(P), np.abs(fio(P[:, 0]) - P[:, 1] - 2.7 - i * .2) - .05), '8abce8') for i in range(2)]
    gz = .22; S.ell((2.9, 3.05, gz - .28), (.52, .46, .42), 'f09a3a', k=0); [S.cap((2.9 + s * .3, 3.35, gz - .28), (2.9 + s * .42, 3.72, gz - .3), .15, 'f09a3a', rb=.03, k=.04) for s in (-1, 1)]; [olho(S, (2.9 + s * .2, 3.14, gz - .64), .13, (s * .1, 0, -1), iris='2a5a30', branco='f4ffb0') for s in (-1, 1)]; S.ell((2.9, 2.98, gz - .7), (.07, .05, .05), 'e8607a', k=0); [S.ell((2.9 + s * .34, 2.58, gz - .4), (.15, .13, .2), 'fff6e4', k=.02) for s in (-1, 1)]; [S.paint(lambda P, k=k: np.maximum(np.maximum(np.abs(P[:, 0] - 2.9 - k * .15) - .035, 3.3 - P[:, 1]), np.abs(P[:, 2] - gz + .4) - .4), 'b8601c') for k in (-1, 0, 1)]; from base4 import curva; q = curva([(2.7, 2.6, .5), (2.4, 1.9, .75), (2.6, 1.3, .8), (2.95, 1.2, .8)], 5); [S.cap(q[i], q[i + 1], .1, 'f09a3a', k=.01) for i in range(len(q) - 1)]
    for x, c in ((4.85, 'e8485a'), (5.3, '3a8ac8')): S.cap((x, fio(x), 0), (x, fio(x) - 1.0, .05), .14, c, k=0); S.cap((x, fio(x) - 1.0, .05), (x - .25, fio(x) - 1.15, -.15), .15, c, k=.05); [S.torus((x, fio(x) - .3 - j * .3, .02), .14, .035, 'fff6e4', k=.01) for j in range(2)]
    for i, x in enumerate((-5.2, -4.2, -3.2, -2.6, -1.5, -.8, .6, 1.5, 2.9, 4.3, 4.85, 5.3)): S.rbox((x, fio(x) + .05, 0), (.07, .2, .1), .03, ['f4b82a', 'e84a78', '4ac0b0'][i % 3], k=0)
    S.add(lambda P: smax(np.hypot(P[:, 0] + .4, P[:, 2] + 1.2) - .75 - .2 * P[:, 1], np.abs(P[:, 1] - .35) - .35, .06), '3a9ad8', 0); S.ell((-.4, .72, -1.2), (.72, .3, .72), 'ffffff', k=.02); [S.ell((-.4 + np.cos(t) * .45, .9 + .08 * (i % 3), -1.2 + np.sin(t) * .45), (.2, .2, .2), ['ffffff', 'd8f0ff'][i % 2], k=.02) for i, t in enumerate(np.arange(0, 6.2, .8))]; S.rbox((.2, .95, -1.5), (.22, .1, .14), .05, 'f8a0c0', k=0); return S
@ce(14000, .055)
def torrecaixa():  # 1 un = 2,6 studs. Caixa d'água pintada de aquário, torre de tijolo com maracujazeiro e gato de óculos escuros
    S = Sculpt('torrecaixa'); TJ = 'c8603c'; g = rg(8)
    for x in (-1.4, 1.4):
        for z in (-1.4, 1.4): S.rbox((x, 2.9, z), (.36, 3.0, .36), .05, TJ, k=0)
    for y in (1.6, 3.6): S.rbox((0, y, 0), (1.5, .16, 1.5), .05, TJ, k=0); S.carve(lambda P, y=y: caixa(P, (0, y, 0), (1.15, .5, 1.15)), TJ, .02)
    tijolo(S, lambda P: P[:, 1] - 5.85); S.rbox((0, 6.05, 0), (2.25, .2, 2.25), .06, 'd8d2c4', k=0); i0 = len(S.shapes)
    cor = lambda P: np.hypot(P[:, 0], P[:, 2]); S.add(lambda P: smax(cor(P) - 1.85 - .09 * (P[:, 1] - 6.2), np.abs(P[:, 1] - 7.55) - 1.3, .12), '2f8ad0', 0); S.add(lambda P: smax(cor(P) - 2.15, np.abs(P[:, 1] - 8.92) - .13, .06), '4aa4e4', .02); S.ell((0, 8.95, 0), (1.95, .55, 1.95), '4aa4e4', k=.05); S.cyl((0, 9.48, 0), .5, .16, '2f8ad0', rad=.05, k=.02)
    ag = lambda P: np.maximum(1.6 - cor(P), np.maximum(6.3 - P[:, 1], P[:, 1] - 8.8)); th = lambda P: np.arctan2(P[:, 0], -P[:, 2]) * 2.0
    S.paint(lambda P: np.maximum(ag(P), P[:, 1] - 6.75 - .13 * np.sin(th(P) * 3)), 'f0d890'); S.paint(lambda P: np.maximum(ag(P), 8.35 + .1 * np.sin(th(P) * 4) - P[:, 1]), 'c8ecff')
    for t, y, c, c2, q in ((0, 7.6, 'ff8a2a', 'fff6e4', 1), (2.1, 7.9, 'f4d03a', '3a3a5a', -1), (-2.2, 7.35, 'e84a8a', 'ffd0e4', 1), (4.2, 7.5, '4ad0a0', 'fff6e4', -1), (-4.3, 7.9, 'ff8a2a', 'fff6e4', 1), (6.0, 7.3, 'f4d03a', '3a3a5a', 1)):
        S.paint(lambda P, t=t, y=y, q=q: np.maximum(ag(P), np.minimum((((th(P) - t) / .62) ** 2 + ((P[:, 1] - y) / .34) ** 2 - 1) * .3, np.maximum(np.abs(P[:, 1] - y) - .55 * (-(th(P) - t) * q - .45), np.maximum(.45 + (th(P) - t) * q, -(th(P) - t) * q - .95)))), c); S.paint(lambda P, t=t, y=y, q=q: np.maximum(ag(P), np.maximum(np.abs((th(P) - t) * q - .05) - .08, np.abs(P[:, 1] - y) - .3)), c2); S.paint(lambda P, t=t, y=y, q=q: np.maximum(ag(P), np.hypot((th(P) - t) * q - .36, P[:, 1] - y - .08) - .07), '101020')
    [S.paint(lambda P, t=t, h=h: np.maximum(ag(P), np.maximum(np.abs(th(P) - t - .12 * np.sin(P[:, 1] * 7)) - .07, P[:, 1] - h)), '3aa860') for t, h in ((1.1, 7.6), (1.35, 7.2), (-1.1, 7.4), (3.2, 7.7), (-3.2, 7.3), (5.1, 7.5))]
    # gato tomando sol
    c = V(.75, 9.75, -.5); S.ell(tuple(c), (.85, .34, .5), 'f09a3a', k=.05); S.ell(tuple(c + V(-.9, .2, -.1)), (.42, .38, .38), 'f09a3a', k=.05); [S.cap(tuple(c + V(-.9 + s * .22, .45, -.1)), tuple(c + V(-.9 + s * .3, .8, -.1)), .12, 'f09a3a', rb=.03, k=.03) for s in (-1, 1)]; [S.rbox(tuple(c + V(-.9 + s * .19, .27, -.45)), (.17, .11, .05), .05, '18181e', k=0) for s in (-1, 1)]; S.rbox(tuple(c + V(-.9, .31, -.45)), (.1, .025, .04), .01, '18181e', k=0); S.ell(tuple(c + V(-.9, .1, -.48)), (.06, .045, .04), 'e8607a', k=0); rope(S, bend([c + V(.8, 0, 0), c + V(1.2, -.3, -.3), c + V(1.3, -.9, -.6), c + V(1.1, -1.4, -.75)]), .13, .09, 'f09a3a', .03)
    # cano com goteira, escada e antena com ninho
    S.cap((-1.95, 6.9, .6), (-2.3, 6.9, .6), .13, 'e8e4d8', k=0); S.cap((-2.3, 6.9, .6), (-2.3, .1, .6), .13, 'e8e4d8', k=.02); S.torus((-2.3, 3.2, .6), .13, .06, 'd83a3a', k=.01); S.torus((-2.3, 3.32, .6), .13, .05, 'd83a3a', k=.01)
    for s in (-1, 1): S.cap((s * .38, -.1, -2.45), (s * .38, 6.4, -2.2), .07, 'f4c23a', k=0)
    [S.cap((-.38, .5 + j * .55, -2.43 + j * .021), (.38, .5 + j * .55, -2.43 + j * .021), .055, 'f4c23a', k=0) for j in range(11)]
    S.cap((-1.5, 6.2, 1.7), (-1.6, 9.6, 1.9), .07, 'c0c6ce', k=0); [S.cap((-2.1 + .06 * j, 9.5 - j * .28, 1.6), (-1.1 - .06 * j, 9.5 - j * .28, 2.2), .04, 'c0c6ce', k=0) for j in range(4)]; S.ell((-1.6, 9.72, 1.9), (.4, .2, .4), 'a87a3a', k=.02); S.ell((-1.6, 9.98, 1.85), (.2, .19, .22), 'c8502a', k=0); S.cap((-1.6, 10.02, 1.65), (-1.6, 10.0, 1.5), .05, 'f0b030', rb=.01, k=0)
    # maracujazeiro
    for x0, z0, s in ((1.4, -1.4, 1), (-1.4, -1.4, -1)):
        pts = [V(x0 + .42 * np.cos(t * 1.4 * s), .1 + t * .62, z0 + .42 * np.sin(t * 1.4 * s)) for t in np.arange(0, 9.2, .4)]; rope(S, pts, .07, .05, '4a8a34', .02)
        for i, p in enumerate(pts[::1]):
            o = U3((p - V(x0, p[1], z0)) + 1e-6); S.ell(tuple(p + o * .12 + V(0, .05, 0)), (.24, .2, .24), ['5aa83c', '7ac850', '468e30'][i % 3], k=.01)
            if i % 6 == 3: S.ell(tuple(p + o * .28 + V(0, -.25, 0)), (.2, .23, .2), 'ffc83a', k=0)
            if i % 7 == 5: S.ell(tuple(p + o * .3), (.22, .1, .22), 'c890f0', k=0); S.ell(tuple(p + o * .38 + V(0, .04, 0)), (.1, .1, .1), '6a2a9a', k=0)
    repinta(S, i0) if False else None; return S
@ce(9000, .05)
def hortaboa():  # 1 un = 2 studs. Canteiros com verdura que tem cara: repolho roncando, cenoura espiando, tomate corado
    S = Sculpt('hortaboa'); g = rg(6)
    for r, x in enumerate((-2.2, 0, 2.2)): S.rbox((x, .25, 0), (.95, .3, 3.1), .08, 'a8703c', k=0); S.rbox((x, .5, 0), (.8, .14, 2.95), .1, '5a3a24', k=0); [S.paint(lambda P, x=x, z=z: np.maximum(np.abs(P[:, 2] - z) - .02, np.maximum(np.abs(P[:, 0] - x) - 1, P[:, 1] - .42)), '6a4220') for z in (-2, -1, 0, 1, 2)]
    for i, z in enumerate((-2.2, -.75, .75, 2.2)):  # repolhos
        c = V(0, 1.0, z); S.ell(tuple(c), (.5, .46, .5), 'c8ec90', k=0)
        for k in range(9): a = k * TAU / 9 + i; q = c + V(np.cos(a) * .52, -.08 + .1 * (k % 2), np.sin(a) * .52); S.ell(tuple(q), (.3, .38, .09), ['7cc050', '94d468'][k % 2], k=.02, R=rotm(ry=-a + 1.5708) @ rotm(rx=-.45))
        [S.paint(lambda P, s=s, c=c: np.maximum(np.maximum(np.abs(P[:, 1] - c[1] - .16 - 1.2 * (P[:, 0] - s * .19) ** 2) - .03, np.abs(P[:, 0] - s * .19) - .11), np.maximum(P[:, 2] - c[2] + .2, c[2] - .75 - P[:, 2])), '2a4a1c') for s in (-1, 1)]; S.ell(tuple(c + V(0, .02, -.5)), (.09, .1, .06), '3a5a24', k=0)
    for i, z in enumerate((-2.4, -1.45, -.5, .5, 1.45, 2.4)):  # cenouras
        h = [.35, .6, .25, .5, .3, .55][i]; c = V(-2.2 + .2 * (-1) ** i, .55 + h, z); S.cap(tuple(c), (c[0], .3, z), .34, 'ff8a2a', rb=.26, k=0); [S.torus((c[0], c[1] - .18 - .2 * j, z), .33, .02, 'e06a14', k=.02) for j in range(2) if c[1] - .18 - .2 * j > .7]; [leafblade(S, tuple(c + V(0, .28, 0)), (np.cos(a) * .4, 1, np.sin(a) * .4), .85, .12, ['4aa03a', '6cc850'][k % 2], .35) for k, a in enumerate(np.arange(0, 6.2, TAU / 6))]; [olho(S, tuple(c + V(s * .13, .08, -.29)), .1, (s * .1, 0, -1)) for s in (-1, 1)]
    for i, z in enumerate((-2.1, 0, 2.1)):  # tomateiros
        S.cap((2.2, .5, z), (2.2, 3.1, z), .07, 'c8b45a', k=0); rope(S, [V(2.2 + .14 * np.cos(t * 2), .5 + t * .4, z + .14 * np.sin(t * 2)) for t in np.arange(0, 6, .5)], .06, .04, '4a8a34', .02)
        for k in range(16): a = g.uniform(0, 6.28); y = g.uniform(1.0, 3.1); L = g.uniform(.3, .62); S.ell((2.2 + np.cos(a) * L, y, z + np.sin(a) * L), (.3, .07, .2), ['4a9a38', '6cb84a', '3a8030'][k % 3], k=.01, R=rotm(ry=-a) @ rotm(rz=-.4))
        for k in range(6): a = k * 1.05 + i; y = 1.05 + k * .32; q = V(2.2 + np.cos(a) * .48, y, z + np.sin(a) * .48); S.ell(tuple(q), (.27, .25, .27), ['e8342a', 'f06a2a', 'e8342a', 'a8c840'][k % 4], k=0); S.ell(tuple(q + V(0, .24, 0)), (.13, .04, .13), '3a7a2a', k=0)
        q = V(1.78, 1.35, z - .25); S.ell(tuple(q), (.38, .35, .38), 'f0402e', k=0); S.ell(tuple(q + V(0, .34, 0)), (.18, .05, .18), '3a7a2a', k=0); [olho(S, tuple(q + V(s * .14, .06, -.33)), .1, (s * .1, 0, -1)) for s in (-1, 1)]; sorriso(S, q[0], q[1] - .14, q[2], .13, '6a100c', .022)
    c = V(3.9, .5, 1.6); S.cyl(tuple(c), .48, .95, 'b8c4d0', rad=.08, k=0); S.cap(tuple(c + V(.35, -.1, -.2)), tuple(c + V(1.05, .65, -.6)), .1, 'b8c4d0', k=.03); S.cyl(tuple(c + V(1.1, .72, -.64)), .22, .12, 'b8c4d0', rad=.03, k=.02, R=rotm(rz=-.8)); S.torus(tuple(c + V(0, .55, 0)), .42, .07, 'e8485a', k=.02, R=rotm(rz=1.5708, ry=.0)); return S
@ce(8000, .045)
def espantalhao():  # 1 un = 2 studs. O espantalho que ficou amigo dos corvos (não espanta ninguém)
    S = Sculpt('espantalhao'); PL = 'ffd870'; S.cap((0, -.1, 0), (0, 3.4, 0), .13, '8a6440', k=0); S.cap((-2.2, 2.9, 0), (2.2, 2.9, 0), .11, '8a6440', k=0); S.rbox((0, 2.25, 0), (.75, .8, .48), .25, 'c8403a', k=.05); S.cap((-1.7, 2.92, 0), (1.7, 2.92, 0), .33, 'c8403a', k=.12)
    S.paint(lambda P: np.maximum(np.minimum(np.abs((P[:, 0] % .44) - .22), np.abs((P[:, 1] % .44) - .22)) - .05, np.maximum(1.5 - P[:, 1], P[:, 1] - 3.35)), '7a1c1c'); S.paint(lambda P: np.maximum(np.minimum(np.abs(((P[:, 0] + .22) % .44) - .22), np.abs(((P[:, 1] + .22) % .44) - .22)) - .018, np.maximum(1.5 - P[:, 1], P[:, 1] - 3.35)), 'ffd23a'); S.rbox((.32, 2.2, -.47), (.2, .22, .05), .03, '3a8ac8', k=0, R=rotm(rz=.2)); S.rbox((-.3, 1.75, -.47), (.18, .16, .05), .03, 'f4b82a', k=0, R=rotm(rz=-.2)); i0 = len(S.shapes)
    [S.cap((s * .4, 1.6, 0), (s * .5, .5, 0), .36, '4a6aa0', rb=.3, k=.08) for s in (-1, 1)]; [S.cap((s * .5 + np.cos(a) * .2, .5, np.sin(a) * .2), (s * .5 + np.cos(a) * .45, .05, np.sin(a) * .45), .05, PL, rb=.02, k=.01) for s in (-1, 1) for a in np.arange(0, 6.2, .7)]; [S.cap((s * 1.9, 2.92 + np.cos(a) * .15, np.sin(a) * .15), (s * 2.55, 2.85 + np.cos(a) * .4, np.sin(a) * .4), .05, PL, rb=.02, k=.01) for s in (-1, 1) for a in np.arange(0, 6.2, .8)]
    S.ell((0, 4.1, 0), (.85, .88, .8), 'e4c48a', k=0); S.torus((0, 3.32, 0), .38, .1, 'a87a3a', k=.02); [S.cyl((s * .33, 4.25, -.72), .19, .1, ['3a8ac8', 'e8485a'][(s + 1) // 2], rad=.03, k=0, R=RX) for s in (-1, 1)]; [S.paint(lambda P, s=s, x=x, y=y: np.maximum(np.hypot(P[:, 0] - s * .33 - x, P[:, 1] - 4.25 - y) - .035, P[:, 2] + .7), '201820') for s in (-1, 1) for x in (-.06, .06) for y in (-.06, .06)]; sorriso(S, 0, 3.78, 0, .42, '6a2c1c', .035); [S.paint(lambda P, x=x: np.maximum(np.maximum(np.abs(P[:, 0] - x) - .025, np.abs(P[:, 1] - 3.78 - .75 * x * x) - .1), P[:, 2]), '6a2c1c') for x in np.arange(-.36, .4, .144)]; [S.ell((s * .58, 3.95, -.55), (.17, .14, .1), 'f09070', k=.02) for s in (-1, 1)]; S.cap((0, 4.05, -.78), (0, 3.98, -1.25), .11, 'ff8a2a', rb=.03, k=.02)
    S.cyl((.05, 4.78, 0), 1.45, .13, 'f0c860', rad=.05, k=0, R=rotm(rz=-.14)); S.cap((.08, 4.85, 0), (.2, 5.5, 0), .68, 'f0c860', rb=.5, k=.05); S.torus((.1, 4.98, 0), .68, .1, 'd8344a', k=.02, R=rotm(rz=-.14)); S.ell((.65, 5.15, -.45), (.2, .2, .1), 'ffffff', k=0); S.ell((.65, 5.15, -.53), (.09, .09, .06), 'f4b82a', k=0)
    for x, y, s in ((-1.7, 3.55, 1), (.25, 6.25, -1)):  # corvos
        S.ell((x, y, 0), (.34, .42, .42), '2a2a3a', k=0); S.ell((x, y + .48, -.12), (.29, .28, .28), '2a2a3a', k=.06); S.cap((x, y + .45, -.35), (x, y + .4, -.68), .09, 'f4b82a', rb=.02, k=0); S.cap((x, y - .1, .35), (x, y - .2, .8), .14, '2a2a3a', rb=.06, k=.05); [olho(S, (x + e * .13, y + .56, -.35), .1, (e * .2, 0, -1)) for e in (-1, 1)]; [S.ell((x + e * .32, y, .05), (.09, .3, .32), '3e3e58', k=.02) for e in (-1, 1)]
    return S
# muro: trechos de 5 x 2,6 un (k = 2,05). Cada um conta uma coisa.
def _muro(n, cor, topo='d8cfc0'):
    S = Sculpt(n); S.rbox((0, 1.15, 0), (2.55, 1.35, .27), .04, cor, k=0); S.rbox((0, 2.55, 0), (2.6, .12, .38), .05, topo, k=.01); S.rbox((2.5, 1.25, 0), (.22, 1.5, .4), .05, topo, k=.01); S.paint(lambda P: np.maximum(P[:, 1] - .38 - .08 * np.sin(P[:, 0] * 5), np.abs(P[:, 0]) - 2.25), '9ab088', soft=.12); return S
@ce(1500, .045, 512)
def muroovo():  # mural de galinha e pintinhos
    S = _muro('muroovo', 'ffe0a0'); f = lambda P: P[:, 2]; D = lambda x, y, a, b, c, r=0.: S.paint(lambda P: np.maximum(((((P[:, 0] - x) * np.cos(r) + (P[:, 1] - y) * np.sin(r)) / a) ** 2 + ((-(P[:, 0] - x) * np.sin(r) + (P[:, 1] - y) * np.cos(r)) / b) ** 2 - 1) * min(a, b) * .5, f(P)), c)
    D(-.8, 1.25, .75, .6, 'fff6ea'); D(-1.45, 1.75, .3, .32, 'fff6ea'); D(.0, 1.6, .4, .22, 'd8582a', .7); D(-.7, 1.25, .4, .28, 'e8a050', .2); D(-1.45, 2.12, .16, .12, 'e8283a'); D(-1.83, 1.7, .14, .07, 'f4a020'); D(-1.52, 1.82, .05, .06, '181010'); [D(x, .82, .2, .2, 'ffc82a') or D(x - .15, 1.02, .14, .14, 'ffc82a') or D(x - .3, 1.0, .06, .04, 'f08020') or D(x - .18, 1.05, .03, .035, '181010') for x in (.75, 1.3, 1.85)]; [D(x, 2.0, .16, .16, c) or D(x, 2.0, .07, .07, 'fff6c8') for x, c in ((.8, 'e84a8a'), (1.3, '3a8ac8'), (1.8, 'e84a8a'))]; return S
@ce(3200, .045, 512)
def murocobogo():  # vão de cobogó com vaso de renda-portuguesa em cima
    S = _muro('murocobogo', 'e88a70'); cel = lambda P: (((P[:, 0] + 40) % .72) - .36, ((P[:, 1] - .62) % .72) - .36); S.carve(lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) - 1.8, np.abs(P[:, 1] - 1.34) - .72), .4 - np.maximum(np.abs(cel(P)[0]), np.abs(cel(P)[1])) * 0 + (np.minimum(np.hypot(*cel(P)) - .3, 9) - .4)), 'c86a54', .02); S.paint(lambda P: np.maximum(np.abs(np.abs(P[:, 0]) - 1.92) - .06, np.abs(P[:, 1] - 1.34) - .82), 'fff0dc')
    for x in (-1.3, .9):
        S.cyl((x, 2.85, 0), .32, .42, 'c8583a', rad=.06, k=0); [leafblade(S, (x, 3.0, 0), (np.cos(a), .75, np.sin(a)), .85, .13, ['5ab040', '7ccc58'][i % 2], .7, seg=4) for i, a in enumerate(np.arange(0, 6.2, .9))]
    return S
@ce(2600, .045, 512)
def murocaco():  # mosaico de caco de prato e um lagarto tomando sol
    S = _muro('murocaco', 'f0ead8'); g = rg(12); p = g.uniform([-2.2, .35], [2.2, 2.35], (90, 2)); C = ['2f7fc0', 'e8485a', 'f4b82a', '3aa88a', 'fff', '8a5ac0']; cs = np.array([hexc(c if len(c) == 6 else 'ffffff') for c in C])
    for j, c in enumerate(C):
        q = p[j::6]; S.paint(lambda P, q=q: (lambda d, e: np.maximum(np.maximum(d - e + .05, P[:, 2]), np.maximum(np.abs(P[:, 0]) - 2.2, np.abs(P[:, 1] - 1.35) - 1.0)))(np.min(np.hypot(P[:, 0][:, None] - q[:, 0], P[:, 1][:, None] - q[:, 1]), 1), np.sort(np.hypot(P[:, 0][:, None] - p[:, 0], P[:, 1][:, None] - p[:, 1]), 1)[:, 1]), c if len(c) == 6 else 'ffffff')
    rope(S, bend([(1.6, 2.72, .0), (.9, 2.76, -.05), (.3, 2.72, .1), (-.4, 2.7, -.1)]), .17, .04, '5aa84a', .04); S.ell((1.85, 2.8, 0), (.25, .15, .17), '5aa84a', k=.06); [olho(S, (1.92, 2.92, s * .12), .07, (.3, .3, s)) for s in (-1, 1)]; [S.cap((x, 2.72, 0), (x + .1, 2.7, s * .34), .05, '5aa84a', k=.03) for x in (1.35, .75) for s in (-1, 1)]; return S
@ce(3600, .045, 512)
def muroflor():  # primavera cor-de-rosa derramada por cima do muro
    S = _muro('muroflor', '7cc0d8'); g = rg(3)
    for i in range(46): x = g.uniform(-2.3, 2.3); d = g.uniform(0, 1) ** 1.6; y = 2.75 - d * 1.5 * (.55 + .45 * np.cos(x * 1.8)); S.ell((x, y, -.3 - .12 * d + g.uniform(-.06, .06)), (.3, .22, .15), ['e84a9a', 'f470b4', 'd8308a', '4a9a3c', 'f890c8'][i % 5], k=.02, R=rotm(rz=g.uniform(-1, 1)))
    [S.ell((x, 2.78 + .08 * np.sin(x * 5), .05), (.36, .24, .34), ['f470b4', '4a9a3c', 'e84a9a'][i % 3], k=.03) for i, x in enumerate(np.linspace(-2.2, 2.2, 11))]; return S
@ce(900, .04, 512)
def pegada():  # pedra do caminho: laje de barro com a pegada da galinha gigante (diz a lenda)
    S = Sculpt('pegada'); S.add(lambda P: smax(np.hypot(P[:, 0], P[:, 2]) - .95 - .06 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 5) - .03 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 11), np.abs(P[:, 1]) - .13, .06), 'd8a878', 0); ds = [(0, -1, .62), (-.72, -.72, .55), (.72, -.72, .55), (0, 1, .32)]; [S.carve(lambda P, d=d: d_cap(P, V(0, .15, .1), V(d[0] * d[2], .15, .1 + d[1] * d[2]), .1, .06), 'a8683c', .03) for d in ds]; S.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0], P[:, 2]) - .82) - .025, .08 - P[:, 1]), 'f4e0b8'); return S
@ce(6500, .022)
def tomadao():  # 1 un = 1 stud antes da escala da Chocadeira. A tomada de três furos leva um susto a cada ovo; a frente é -Z
    S = Sculpt('tomadao'); AM, A2, CZ, ESC = 'f2b92e', 'cf8f1c', 'f4efe2', '2a2430'
    S.rbox((0, .16, 0), (.95, .16, .72), .1, '8a8078', k=0); S.rbox((0, .36, 0), (.74, .1, .56), .08, 'a69c92', k=.03)
    S.rbox((0, 1.62, 0), (.86, 1.2, .5), .26, AM, k=.06); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .62) - .07, np.abs(P[:, 0]) - 1.1), A2)
    S.rbox((0, 1.86, -.5), (.62, .74, .07), .2, CZ, k=0)
    S.add(lambda P: np.maximum(np.max(np.stack([np.abs((P[:, 0]) * np.cos(a) + (P[:, 1] - 1.9) * np.sin(a)) for a in (0, 1.0472, 2.0944)]), 0) - .55, np.abs(P[:, 2] + .6) - .06) - .03, 'ddd6c6', 0)
    for x, y, r in ((-.22, 2.04, .13), (.22, 2.04, .13), (0, 1.68, .17)): S.carve(lambda P, x=x, y=y, r=r: np.maximum(np.hypot(P[:, 0] - x, (P[:, 1] - y) * (.72 if y < 1.8 else .9)) - r, np.abs(P[:, 2] + .72) - .5), ESC, .015)
    for s in (-1, 1): S.cap((s * .13, 2.37, -.68), (s * .38, 2.28, -.67), .045, ESC, k=0)   # sobrancelha
    S.cap((0, 2.78, 0), (0, 3.08, 0), .05, '6a6460', k=0); S.ell((0, 3.18, 0), (.14, .14, .14), 'e2432f', k=0)   # luzinha de ligada
    S.cyl((.96, 1.35, 0), .27, .3, 'f4802a', rad=.06, k=0, R=rotm(rz=1.5708)); S.cap((1.05, 1.35, 0), (1.34, 1.22, 0), .15, 'f4802a', rb=.12, k=.04)
    from base4 import curva; q = curva([(1.3, 1.24, 0), (1.62, .95, .0), (1.72, .5, .1), (1.72, .18, .45), (1.72, .16, 1.0)], 6); [S.cap(q[i], q[i + 1], .12, 'f4802a', k=0) for i in range(len(q) - 1)]
    [S.cap((x, .3, z), (x * 1.25 + .05, .3 + h, z * 1.3), .05, c, rb=.015, k=.01) for x, z, h, c in ((-.9, -.4, .5, '5fa83e'), (-.8, -.55, .35, '7fc04a'), (.7, -.6, .42, '5fa83e'), (-.95, .2, .4, '7fc04a'))]
    return S
centro.C_.update(C_); centro.FACES = FACES

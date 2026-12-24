# O que se veste: seis luvas e cinco calçados, cada um com o seu formato (não é a mesma peça de outra cor).
# Luva: punho em y=0, dedos para cima, dedão em +X, desenho nos dois lados (a esquerda é a mesma peça virada).
# Calçado: sola em y=0, bico para -Z, igual dos dois lados.
import sys, os, json
src=open('rodas.py').read(); exec(src[:src.index('@reg')])
def reg(f): C[f.__name__] = f; return f
def faixa(P, y, h): return np.abs(P[:, 1] - y) - h
def cad(S, y0, y1, z, n, cor, w=.18):  # cadarço cruzado
    for j in range(n): y = y0 + (y1 - y0) * j / n; d = (y1 - y0) / n; S.cap((-w, y, z), (w, y + d, z), .045, cor, k=.01); S.cap((w, y, z), (-w, y + d, z), .045, cor, k=.01)
def estrela(P, c, r, n=5):
    a = np.arctan2(P[:, 0] - c[0], P[:, 1] - c[1]); q = np.hypot(P[:, 0] - c[0], P[:, 1] - c[1]); m = (a + TAU) % (TAU / n); m = np.abs(m - TAU / (2 * n)) / (TAU / (2 * n)); return q - r * (.42 + .58 * m ** 1.6)
def raio(P, cx, cy, h, w):  # relâmpago pintado
    x, y = P[:, 0] - cx, (P[:, 1] - cy) / h; eixo = np.where(y > 0, w * (.5 - y) * .9 + w * .1, w * (-.5 - y) * .9 + w * .35) ; return np.maximum(np.abs(x - eixo) - w * (.42 - .3 * np.abs(y)), np.abs(y) - .5)
@reg
def lula():  # LÃ: mitene de tricô com pompom, de gola dobrada
    S = Sculpt('lula'); R1, R2, CR = 'e8584e', 'c93c38', 'fff0dc'
    S.ell((0, 1.5, 0), (.76, .92, .5), R1, k=0); S.cap((0, .7, 0), (0, 1.2, 0), .52, R1, rb=.62, k=.2); S.cap((.5, .95, 0), (.98, 1.5, -.02), .27, R1, rb=.25, k=.14)
    S.paint(lambda P: np.maximum(np.sin(P[:, 1] * 17 + np.abs(np.sin(P[:, 0] * 11)) * 2.6) - .53, .37 - np.minimum(np.linalg.norm(P - V(-.34, .26, -.67), axis=1), np.linalg.norm(P - V(-.34, .26, .67), axis=1))), R2, soft=.05)  # pontos em V
    S.paint(lambda P: np.maximum(np.maximum(faixa(P, 1.5, .2), -.0 * P[:, 0]), P[:, 0] - .74), CR)
    S.paint(lambda P: np.maximum(np.maximum(np.abs(((P[:, 0] * 2.7) % 1) - .5) * .36 + np.abs(P[:, 1] - 1.5) - .15, faixa(P, 1.5, .2)), P[:, 0] - .7), '2f7fb0')
    for i in range(20): a = i * TAU / 20; S.cap((np.cos(a) * .6, .1, np.sin(a) * .52), (np.cos(a) * .6, .62, np.sin(a) * .52), .1, CR if i % 2 else 'f3dcc0', k=.05)
    S.cyl((0, .36, 0), .54, .58, CR, rad=.1, k=.05)
    r = np.random.default_rng(5)
    for s, z in ((1, -.66), (-1, .66)):
        S.cap((-.2, .58, z * .8), (-.32, .3, z * 1.0), .06, CR, k=.02); c = V(-.34, .26, z * 1.02); S.ell(tuple(c), (.2, .2, .2), 'f2c12e', k=.02)
        for j in range(16): d = r.normal(size=3); d /= np.linalg.norm(d); S.cap(tuple(c), tuple(c + d * .29), .06, 'f2c12e' if j % 3 else 'ffe07a', rb=.035, k=.02)
    return S
@reg
def lupano():  # PANO DE PRATO: xadrez enrolado na mão, nó no punho com duas pontas soltas
    S = Sculpt('lupano'); B, V1 = 'fbf3e4', 'd8342e'
    S.ell((0, 1.46, 0), (.82, .74, .56), B, k=0); S.cap((0, .6, 0), (0, 1.1, 0), .46, B, rb=.62, k=.2); S.cap((.56, .98, 0), (.92, 1.34, 0), .24, B, rb=.26, k=.1)
    for j, (y, t) in enumerate(((1.86, .2), (1.55, -.16), (1.2, .22), (.9, -.14))): S.torus((0, y, 0), .6 + .1 * (1 - abs(j - 1.3) / 2), .075, B, k=.12, R=rotm(rz=t))
    xad = lambda P, k: np.minimum(np.abs(((P[:, 0] * .8 + P[:, 1] * .34) * 3.1) % 1 - .5) - .2, np.abs(((P[:, 1] * .9 - P[:, 0] * .3) * 3.1) % 1 - .5) - .2)
    S.paint(lambda P: xad(P, 0), 'f0877c'); S.paint(lambda P: np.maximum(np.abs(((P[:, 0] * .8 + P[:, 1] * .34) * 3.1) % 1 - .5) - .2, np.abs(((P[:, 1] * .9 - P[:, 0] * .3) * 3.1) % 1 - .5) - .2), V1)
    S.torus((0, .5, 0), .47, .13, V1, k=.04); S.torus((0, .32, 0), .5, .1, B, k=.04)
    for z in (-1, 1):
        S.ell((0, .48, z * .56), (.19, .2, .16), V1, k=.03)
        for s in (1, -1): S.cap((s * .1, .46, z * .6), (s * .46, .06, z * .74), .12, B, rb=.17, k=.04); S.ell((s * .5, -.02, z * .75), (.19, .1, .05), V1, k=.03)
    return S
@reg
def luremenda():  # REMENDADA: boxe de couro gasto, retalho de chita, pontos grandes, esparadrapo no dedão, cadarço
    S = Sculpt('luremenda'); C1, C2 = 'b52a26', '7e1b1a'
    S.ell((-.04, 1.52, 0), (.86, .8, .72), C1, k=0); S.cap((0, .7, 0), (0, 1.1, 0), .5, C1, rb=.62, k=.2); S.cap((.6, .92, -.06), (.86, 1.5, -.1), .27, C1, rb=.3, k=.05)
    S.paint(lambda P: np.maximum(np.abs(P[:, 0] - .34 - .08 * np.sin(P[:, 1] * 3)) - .022, .8 - P[:, 1]), C2); S.paint(lambda P: .95 - np.sin(P[:, 0] * 9 + P[:, 2] * 7) * np.sin(P[:, 1] * 8 + P[:, 0] * 3), 'cf4a3c', soft=.2)
    for z in (1, -1):
        q = lambda P, z=z: z * P[:, 2] * -1 + .1
        S.paint(lambda P, q=q: np.maximum(np.maximum(np.abs(P[:, 0] + .26) - .33, np.abs(P[:, 1] - 1.66) - .3), q(P)), 'f2c12e')
        for fx, fy in ((-.42, 1.8), (-.1, 1.76), (-.3, 1.52), (-.08, 1.46), (-.5, 1.5)):
            for k in range(5): a = k * TAU / 5 + fx * 9; S.paint(lambda P, a=a, fx=fx, fy=fy, q=q: np.maximum(np.hypot(P[:, 0] - fx - np.cos(a) * .065, P[:, 1] - fy - np.sin(a) * .065) - .05, q(P)), 'e2387a')
            S.paint(lambda P, fx=fx, fy=fy, q=q: np.maximum(np.hypot(P[:, 0] - fx, P[:, 1] - fy) - .035, q(P)), 'fff3e0')
        for x, y, dx, dy in [(-.59, y, .09, 0) for y in (1.46, 1.66, 1.86)] + [(.07, y, .09, 0) for y in (1.46, 1.66, 1.86)] + [(x, 1.36, 0, .09) for x in (-.44, -.26, -.08)] + [(x, 1.96, 0, .09) for x in (-.44, -.26, -.08)]:
            zz = -z * .72 * np.sqrt(max(.05, 1 - ((x + .04) / .86) ** 2 - ((y - 1.52) / .8) ** 2)); S.cap((x - dx, y - dy, zz), (x + dx, y + dy, zz), .03, '2a1c18', k=0)
        cad(S, .74, 1.12, -z * .6, 2, 'fff3dc')
    S.paint(lambda P: np.maximum(faixa(P, 1.22, .1), .72 - P[:, 0]), 'f3e6cc'); S.cyl((0, .34, 0), .56, .56, 'efe2c6', rad=.1, k=.03); S.torus((0, .08, 0), .53, .06, C2, k=.02); S.torus((0, .6, 0), .53, .055, C2, k=.02)
    S.paint(lambda P: np.maximum(faixa(P, .34, .07), np.hypot(P[:, 0], P[:, 2]) - .8), '2f69b2')
    return S
@reg
def lupanela():  # PANELA: manopla de tampa amassada, com o pegador de baquelite no meio e escamas de lata nos dedos
    S = Sculpt('lupanela'); M, MD, ML, BQ = 'aeb4be', '7c828e', 'd6dae0', '2a2428'
    S.ell((0, 1.4, 0), (.72, .7, .56), MD, k=0); S.cap((0, .5, 0), (0, 1.1, 0), .5, MD, rb=.56, k=.15)
    for j in range(4):  # dedos em escama
        x = -.51 + j * .34
        for i in range(3): S.ell((x, 1.78 + i * .22, 0), (.2 - i * .015, .19, .34 - i * .03), M if i % 2 else ML, k=.02)
    for i, (x, y) in enumerate(((.66, 1.06), (.84, 1.3), (.95, 1.55))): S.ell((x, y, 0), (.24 - i * .025, .2, .27), M if i % 2 else ML, k=.02, R=rotm(rz=-.5))
    Rz = rotm(rx=1.5708)
    for z in (-1, 1):
        S.cyl((-.02, 1.32, z * .52), .74, .1, ML, rad=.045, k=.02, R=Rz); S.torus((-.02, 1.32, z * .57), .7, .055, MD, k=.01, R=Rz); S.torus((-.02, 1.32, z * .59), .42, .03, M, k=.01, R=Rz)
        S.cyl((-.02, 1.32, z * .68), .1, .2, MD, rad=.03, k=.02, R=Rz); S.ell((-.02, 1.32, z * .82), (.22, .22, .13), BQ, k=.01)
        S.paint(lambda P, z=z: np.maximum(np.abs(np.hypot(P[:, 0] - .24, P[:, 1] - 1.62) - .1) - .03, .5 - z * P[:, 2]), MD, soft=.05)
    for y, rr in ((.14, .72), (.4, .64), (.64, .57)): S.cyl((0, y, 0), rr, .26, ML if y < .5 else M, rad=.05, k=.02)
    for i in range(10): a = i * TAU / 10; S.ell((np.cos(a) * .72, .14, np.sin(a) * .72), (.05, .05, .05), 'c98b3a', k=0)
    S.paint(lambda P: .95 - np.sin(P[:, 0] * 5 + P[:, 1] * 3) * np.sin(P[:, 1] * 6 - P[:, 2] * 4), 'b08464', soft=.1)
    return S
@reg
def lufeira():  # OURO DE FEIRA: folheada a ouro, dedos de arame de pão, tampinha de garrafa, etiqueta esquecida e moedinhas penduradas
    S = Sculpt('lufeira'); O, OD, OL = 'f2b42c', 'c47f12', 'ffdf7a'
    S.ell((0, 1.34, 0), (.8, .7, .62), O, k=0); S.cap((0, .6, 0), (0, 1.0, 0), .5, O, rb=.6, k=.2)
    for j in range(4): x = -.57 + j * .38; S.cap((x, 1.62, 0), (x * 1.12, 2.16 - .07 * abs(j - 1.4), -.04), .2, O, rb=.185, k=.02)
    S.cap((.6, .98, 0), (.98, 1.42, 0), .24, O, rb=.22, k=.06); S.paint(lambda P: np.maximum(.8 - np.sin(P[:, 1] * 7 + np.sin(P[:, 0] * 6) * 1.4 + P[:, 2] * 2), np.maximum(P[:, 1] - 1.6, np.maximum(.66 - P[:, 1], P[:, 0] - .78))), OL, soft=.06)
    for j in range(4):  # nada de pedra: arame de fechar pão em volta de cada dedo e tampinha de garrafa amassada em dois deles
        x = -.57 + j * .38
        for h in (1.86, 1.97): S.torus((x * 1.07, h, -.02), .215, .05, '9aa3b2', k=.0)
        if j in (0, 2):
            for z in (-1, 1):
                zz = z * (.6 if j else .4); S.cyl((x, 1.6, zz), .2, .1, '2f69b2' if j else '2f8f86', rad=.03, k=0, R=rotm(rx=1.5708))
                for q in range(12): a = q * TAU / 12; S.ell((x + np.cos(a) * .205, 1.6 + np.sin(a) * .205, zz - z * .03), (.036, .036, .05), 'e8ebf0', k=.005)
                for g in (1, -1): S.paint(lambda P, x=x, z=z, g=g: np.maximum(np.maximum(np.abs((P[:, 0] - x) - g * (P[:, 1] - 1.6)) - .035, np.abs(P[:, 0] - x) - .09), .3 - z * P[:, 2]), 'fff6e2')
    # etiqueta de preço que ninguém tirou, presa por barbante no dedão
    S.cap((.84, 1.2, -.2), (.98, .92, -.34), .022, 'fff6e2', k=0)
    S.rbox((1.0, .72, -.36), (.2, .24, .03), .03, 'fff6e2', k=0, R=rotm(rz=.18)); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - .74 - (P[:, 0] - 1.0) * .18) - .035, np.abs(P[:, 0] - 1.0) - .14), .3 + P[:, 2]), 'd8342e'); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - .62 - (P[:, 0] - 1.0) * .18) - .02, np.abs(P[:, 0] - 1.0) - .11), .3 + P[:, 2]), '2b2f4a')
    for z in (-1, 1):  # cifrão de feira: um ovo coroado
        S.ell((0, 1.18, z * .6), (.25, .31, .13), OD, k=.02); S.ell((0, 1.16, z * .67), (.18, .23, .12), 'fff0b8', k=.0)
        for d in (-.15, 0, .15): S.cap((d, 1.44, z * .64), (d * 1.35, 1.6, z * .62), .05, OL, rb=.03, k=.01)
    S.cyl((0, .32, 0), .6, .44, 'a81f3a', rad=.12, k=.03); S.torus((0, .56, 0), .55, .07, OL, k=.01); S.torus((0, .1, 0), .57, .07, OL, k=.01)
    for i in range(12): a = i * TAU / 12; x, z = np.cos(a) * .66, np.sin(a) * .66; S.cap((x, .1, z), (x, -.02, z), .035, OD, k=.01); S.ell((x * 1.02, -.09, z * 1.02), (.11, .13, .11), O if i % 2 else OL, k=0)
    return S
@reg
def lutrovao():  # TROVÃO: punho de nuvem carregada, raio saindo dos dedos, chuva pendurada no pulso
    S = Sculpt('lutrovao'); N1, N2, N3, Y = '3f5f9e', '6f9ad6', 'b9dcf6', 'ffe14a'
    r = np.random.default_rng(8)
    S.ell((0, 1.4, 0), (.72, .62, .56), N1, k=0)
    for i in range(20): a = i * 2.399; h = -.75 + 1.7 * i / 20; q = np.sqrt(max(.1, 1 - (h * .8) ** 2)); S.ell((np.cos(a) * .62 * q, 1.42 + h * .62, np.sin(a) * .5 * q), (.3 + .07 * r.random(),) * 3, N3 if h > .35 else (N2 if h > -.15 else N1), k=.1)
    S.ell((.82, 1.22, 0), (.27, .3, .27), N2, k=.08); S.ell((.96, 1.5, 0), (.21, .23, .21), N3, k=.08)
    for z in (-1, 1):  # raio em relevo, de quina
        pts = [(.2, 2.0), (-.22, 1.38), (.12, 1.36), (-.16, .72)]; w = (.11, .13, .13, .02)
        for i in range(3): S.cap((*pts[i], z * (.86 if i else .66)), (*pts[i + 1], z * (.86 if i < 2 else .7)), w[i], Y, rb=w[i + 1] if i == 2 else w[i], k=.01)
    for x, h in ((-.42, .3), (.02, .42), (.42, .28)): S.cap((x, 2.0, 0), (x - .1, 2.02 + h * .5, 0), .09, Y, k=.02); S.cap((x - .1, 2.02 + h * .5, 0), (x + .06, 2.0 + h, 0), .08, Y, rb=.015, k=.01)
    S.cyl((0, .5, 0), .5, .4, '2c3f74', rad=.1, k=.06); S.torus((0, .32, 0), .52, .06, Y, k=.01); S.torus((0, .68, 0), .5, .06, Y, k=.01)
    for i in range(9): a = i * TAU / 9; x, z = np.cos(a) * .5, np.sin(a) * .5; y = .02 - .1 * (i % 2); S.ell((x, y, z), (.075, .1, .075), '8fd6ff', k=0); S.cap((x, y, z), (x, y + .24, z), .055, '8fd6ff', rb=.015, k=.02)
    return S
def sola(P, m, y, h): return np.maximum(np.minimum(np.hypot(P[:, 0], P[:, 2] + .5) - .53 + m, np.minimum(np.hypot(P[:, 0], P[:, 2] - .56) - .53 + m, np.maximum(np.abs(P[:, 0]) - .52 + m, np.abs(P[:, 2] - .03) - .55))), np.abs(P[:, 1] - y) - h) - .02
@reg
def tededo():  # CHINELO: sola em camadas, tira em Y com a marca do prego que segura
    S = Sculpt('tededo'); A, B = '2f6fd8', 'fff6e6'
    pe = lambda P, h, m: np.maximum(np.minimum(np.hypot(P[:, 0], (P[:, 2] + .52) * .86) - .6 + m, np.minimum(np.hypot(P[:, 0], P[:, 2] - .66) - .46 + m, np.maximum(np.abs(P[:, 0]) - .47 + m - .04 * np.cos(P[:, 2] * 3), np.abs(P[:, 2]) - .66))), np.abs(P[:, 1] - h[0]) - h[1]) - .03
    S.add(lambda P: pe(P, (.1, .07), .03), A, 0); S.add(lambda P: pe(P, (.22, .04), .05), B, 0); S.add(lambda P: pe(P, (.3, .015), .09), 'f2c12e', 0)
    S.paint(lambda P: np.maximum(np.maximum(.5 - np.sin(P[:, 0] * 26) * np.sin(P[:, 2] * 26), .3 - P[:, 1]), P[:, 1] - .37), 'd99a1c'); S.paint(lambda P: np.maximum(.5 - np.sin(P[:, 2] * 20), P[:, 1] - .15), '1d4a9c')
    for s in (1, -1):
        p = [V(0, .42, -.72), V(s * .3, .64, -.38), V(s * .5, .6, .0), V(s * .53, .34, .36)]
        for i in range(3): S.cap(tuple(p[i]), tuple(p[i + 1]), .085 + .02 * i, A, rb=.1 + .02 * i, k=.04)
        S.ell((s * .56, .16, .36), (.06, .09, .09), B, k=0)
    S.cap((0, .3, -.74), (0, .5, -.7), .07, A, k=.03); S.ell((0, .54, -.66), (.12, .06, .12), 'f2c12e', k=.02)
    return S
@reg
def teescola():  # ESCOLA: cano alto de lona encardida, biqueira de borracha, cadarço solto arrastando, desenho de caneta
    S = Sculpt('teescola'); L, T = 'f4f0e6', '2b2f4a'
    S.cap((0, .42, .5), (0, 1.35, .56), .46, L, rb=.44, k=0); S.cap((0, .4, .3), (0, .34, -.55), .46, L, rb=.4, k=.3); S.carve(lambda P: d_cyl(P, V(0, 1.6, .56), .33, .7, .05), '9aa0ae', k=.02)
    S.add(lambda P: sola(P, 0, .15, .13), 'ffffff', 0); S.paint(lambda P: np.maximum(np.maximum(faixa(P, .2, .05), .55 - np.sin(np.arctan2(P[:, 0], P[:, 2]) * 22)), P[:, 1] - .3), '2f8f86'); S.paint(lambda P: np.maximum(.3 - np.sin(P[:, 0] * 30 + P[:, 2] * 24), P[:, 1] - .07), T)
    S.torus((0, 1.62, .56), .39, .07, '2f8f86', k=.02); S.ell((0, .36, -.78), (.4, .24, .32), 'fffdf6', k=.02); S.rbox((0, .68, -.12), (.17, .05, .5), .05, 'dfe3ea', k=.04, R=rotm(rx=.5))
    for i in range(5): z, y = -.46 + i * .17, .62 + i * .13; S.cap((-.24, y, z), (.24, y + .03, z + .04), .042, 'ffffff', k=.01); [S.torus((s * .27, y, z), .05, .022, '8a90a0', k=0, R=rotm(rz=s * .9)) for s in (1, -1)]
    for s in (1, -1): S.cap((s * .2, 1.2, .1), (s * .5, .95, -.12), .04, 'ffffff', k=.01); S.cap((s * .5, .95, -.12), (s * .62, .4, -.3), .04, 'ffffff', k=.01); S.cap((s * .62, .4, -.3), (s * .72, .06, -.62), .04, 'ffffff', k=.01); S.ell((s * .72, .06, -.66), (.05, .05, .08), 'd8342e', k=0)
    for s in (1, -1):
        def ovo(P): return np.hypot((P[:, 2] - .54) / .78, (P[:, 1] - 1.02) / (1 + .16 * np.sign(P[:, 1] - 1.02) )) - .25  # ovo sorridente, de caneta azul
        S.paint(lambda P, s=s: np.maximum(np.abs(ovo(P)) - .024, .3 - s * P[:, 0]), '2f69b2')
        for e in (-.07, .07): S.paint(lambda P, s=s, e=e: np.maximum(np.hypot(P[:, 2] - .54 - e, (P[:, 1] - 1.08) * .6) - .026, .3 - s * P[:, 0]), '2f69b2')
        S.paint(lambda P, s=s: np.maximum(np.maximum(np.abs(np.hypot(P[:, 2] - .54, P[:, 1] - 1.02) - .11) - .02, P[:, 1] - .98), .3 - s * P[:, 0]), '2f69b2')
        for w in (-.1, 0, .1): S.paint(lambda P, s=s, w=w: np.maximum(np.maximum(np.abs(P[:, 2] - .54 - w * (1 + (P[:, 1] - 1.3) * 3)) - .016, np.abs(P[:, 1] - 1.35) - .05), .3 - s * P[:, 0]), 'd8342e')
        pass
    S.paint(lambda P: .95 - np.sin(P[:, 0] * 7 + P[:, 2] * 5) * np.sin(P[:, 1] * 9 + P[:, 2] * 6), 'd8cdb4', soft=.1); S.rbox((0, .95, 1.0), (.1, .28, .04), .03, 'd8342e', k=.02)
    return S
@reg
def temola():  # MOLA: tênis rosa em cima de duas molas de colchão
    S = Sculpt('temola'); R1, R2, M = 'f0559c', 'b02a6e', 'c2c8d4'
    y0 = .95; S.ell((0, y0 + .34, .42), (.44, .42, .52), R1, k=0); S.ell((0, y0 + .24, -.42), (.46, .3, .6), R1, k=.2); S.carve(lambda P: d_ell(P, V(0, y0 + .8, .5), V(.3, .35, .34)), '6a1c48', k=.03); [S.cap((np.cos(a) * .33, y0 + .7 + .04 * np.sin(a), .46 + np.sin(a) * .36), (np.cos(a + .4) * .33, y0 + .7 + .04 * np.sin(a + .4), .46 + np.sin(a + .4) * .36), .06, 'fff6e6', k=.01) for a in np.arange(0, TAU, .4)]
    S.add(lambda P: sola(P, 0, y0 + .02, .09), 'fff6e6', .02); S.paint(lambda P: np.maximum(faixa(P, y0 + .02, .035), P[:, 1] - y0 - .1), '39c0b0')
    for s in (1, -1):
        for k in range(3): S.cap((s * .4, y0 + .16, -.4 + k * .3), (s * .4, y0 + .52, -.1 + k * .3), .05, 'ffe14a', k=.01)
    for i in range(3): S.cap((-.2, y0 + .52 + i * .06, -.42 + i * .2), (.2, y0 + .52 + i * .06, -.42 + i * .2), .045, 'ffffff', k=.01)
    for z0, v, rr in ((.48, 3.2, .34), (-.5, 3.2, .34)):
        n = 54; pts = [V(np.cos(t * v * TAU) * rr, .1 + t * (y0 - .16), z0 + np.sin(t * v * TAU) * rr) for t in np.linspace(0, 1, n)]
        for i in range(n - 1): S.cap(tuple(pts[i]), tuple(pts[i + 1]), .062, M, k=.0)
        S.cyl((0, .05, z0), .42, .1, R2, rad=.04, k=.0); S.cyl((0, y0 - .09, z0), .4, .07, '8b91a0', rad=.03, k=0)
    return S
@reg
def tefoguete():  # FOGUETE: bico cromado, aletas, turbina com chama atrás e escotilha do lado
    S = Sculpt('tefoguete'); R1, O, M = 'd8342e', 'f2c12e', '9aa2b2'
    S.cap((0, .5, .45), (0, .46, -.4), .5, R1, rb=.44, k=0); S.cap((0, .7, .4), (0, 1.12, .44), .42, R1, rb=.4, k=.12); S.carve(lambda P: d_cyl(P, V(0, 1.36, .44), .29, .6, .05), '3a1414', k=.02); S.torus((0, 1.36, .44), .35, .075, 'fff3dc', k=.02); S.torus((0, 1.12, .44), .4, .06, O, k=.01)
    S.cap((0, .46, -.5), (0, .4, -1.18), .44, 'dfe4ea', rb=.12, k=.02); S.torus((0, .46, -.5), .43, .05, O, k=.01, R=rotm(rx=1.5)); S.add(lambda P: sola(P, .02, .1, .08), '2b2f3e', .03)
    for s in (1, -1):
        S.add(lambda P, s=s: np.maximum(np.abs(s * P[:, 0] - .52 - (P[:, 1] - .4) * -.12) - .05, np.maximum(np.abs(P[:, 1] - .42) - .36 * np.clip((P[:, 2] - .1) / .8, 0, 1) - .06, np.abs(P[:, 2] - .58) - .44)) - .02, O, .02)
        S.torus((s * .47, .56, -.1), .19, .05, 'dfe4ea', k=.01, R=rotm(rz=1.5708)); S.ell((s * .46, .56, -.1), (.05, .17, .17), '7fd0f0', k=0); S.paint(lambda P, s=s: np.maximum(np.hypot(P[:, 2] + .15, P[:, 1] - .62) - .05, .3 - s * P[:, 0]), 'ffffff')
    S.add(lambda P: np.maximum(np.abs(P[:, 0]) - .05, np.maximum(np.abs(P[:, 2] - .86) - .22, np.abs(P[:, 1] - .95) - .3 * np.clip((P[:, 2] - .6) / .4, 0, 1))) - .02, O, .02)
    Rz = rotm(rx=1.5708)
    S.cyl((0, .44, .98), .3, .3, M, rad=.05, k=.02, R=Rz); S.cyl((0, .44, 1.14), .37, .12, '5a6070', rad=.04, k=.01, R=Rz); S.cap((0, .44, 1.16), (0, .44, 1.34), .25, 'f2822c', rb=.2, k=.0); S.cap((0, .44, 1.3), (0, .46, 1.74), .19, 'ffb83a', rb=.03, k=.05); S.cap((0, .44, 1.3), (0, .44, 1.5), .13, 'fff2b0', rb=.03, k=.02)
    for s in (1, -1): S.cap((s * .14, .42, 1.24), (s * .22, .5, 1.55), .1, 'f2822c', rb=.02, k=.04)
    return S
@reg
def tenuvem():  # NUVEM: bota de algodão com asinha de pássaro e um arco-íris na sola
    S = Sculpt('tenuvem'); B, A = 'ffffff', 'cfe4fa'; r = np.random.default_rng(2)
    S.cap((0, .56, .35), (0, .5, -.42), .4, B, k=0); S.cap((0, .7, .36), (0, 1.1, .38), .38, B, rb=.36, k=.1); S.carve(lambda P: d_cyl(P, V(0, 1.42, .38), .27, .6, .05), '8fb4e0', k=.02)
    for i in range(26): a = i * 2.399; t = i / 26; z = -.85 + 1.7 * t; S.ell((np.cos(a) * .42, .42 + .16 * np.sin(a * 1.7) + .08 * r.random(), z * .98), (.25 + .06 * r.random(),) * 3, B if i % 3 else A, k=.09)
    for i in range(9): a = i * TAU / 9; S.ell((np.cos(a) * .36, 1.1, .38 + np.sin(a) * .36), (.17, .15, .17), B, k=.06)
    for j, c in enumerate(('8a5ad0', '3f86e0', '45b06a', 'f2c12e', 'e8502e')): S.add(lambda P, j=j: sola(P, .012 * j, .04 + j * .055, .015), c, 0)
    for s in (1, -1):
        for j in range(4): S.cap((s * .44, .86 - j * .1, .42), (s * (.62 + .03 * j), 1.22 - j * .2, .92 - j * .06), .13, 'f2f7ff' if j % 2 else 'dcebfc', rb=.05, k=.03)
        S.ell((s * .47, .8, .4), (.1, .16, .16), 'ffd23f', k=.02)
    return S
@reg
def sacola1():  # sacola de feira de lona listrada, com couve e pão aparecendo
    S = Sculpt('sacola1'); L = ('d8342e', 'fff3dc', '2f8f86', 'fff3dc')
    S.rbox((0, .82, 0), (1.0, .82, .5), .22, 'fff3dc', k=0)
    for i, c in ((0, 'd8342e'), (1, '2f8f86'), (2, 'f2c12e')): S.paint(lambda P, i=i: np.maximum(np.abs(((P[:, 0] + .05 * np.sin(P[:, 1] * 3)) * 1.25 + i / 3) % 1 - .5) - .1, np.maximum(P[:, 1] - 1.45, np.abs(P[:, 2]) - .54)), c)
    S.carve(lambda P: d_rbox(P, V(0, 1.72, 0), V(.84, .34, .36), .1), '7a5030', k=.03); S.paint(lambda P: np.maximum(faixa(P, 1.54, .1), .33 - np.maximum(np.abs(P[:, 2]), np.abs(P[:, 0]) - .5)), '8a3a24')
    for z in (-1, 1):
        q = [V(-.46, 1.45, z * .5), V(-.4, 2.0, z * .44), V(-.16, 2.34, z * .36), V(.16, 2.34, z * .36), V(.4, 2.0, z * .44), V(.46, 1.45, z * .5)]
        for i in range(5): S.cap(tuple(q[i]), tuple(q[i + 1]), .075, '8a3a24', k=.03)
        for x in (-.46, .46): S.ell((x, 1.4, z * .53), (.12, .12, .06), 'f2b42c', k=0)
    S.ell((.3, 1.72, .02), (.27, .36, .27), 'f3dcc0', k=0); S.cap((-.5, 1.45, 0), (-.2, 2.1, .1), .16, 'd99a4e', rb=.14, k=0)
    for j in range(5): S.ell((-.62 + j * .1, 1.72 + .1 * (j % 2), -.18 + .09 * j), (.18, .28, .06), '4f9e48' if j % 2 else '6fbb5a', k=.02, R=rotm(ry=j * .8, rz=.3 - j * .15))
    return S
@reg
def sacola2():  # saco de estopa carimbado, boca dobrada, corda e ovos no topo
    S = Sculpt('sacola2'); E1, E2 = 'cfa468', 'a87a42'
    S.ell((0, .82, 0), (1.05, .86, .9), E1, k=0); S.ell((0, .3, 0), (1.08, .32, .95), E1, k=.25); S.cap((0, 1.1, 0), (0, 1.4, 0), .7, E1, rb=.56, k=.2); S.cyl((0, 1.6, 0), .64, .5, E1, rad=.1, k=.1)
    S.paint(lambda P: np.maximum(.55 - np.abs(np.sin(P[:, 0] * 30 + P[:, 2] * 22)), .55 - np.abs(np.sin(P[:, 1] * 30))) + 9 * np.clip(P[:, 1] - 1.93, 0, 1), E2, soft=.2)
    S.torus((0, 1.86, 0), .62, .14, 'e2bd84', k=.05); S.torus((0, 1.52, 0), .62, .07, 'f0e2c0', k=.01); S.cap((.3, 1.5, -.56), (.5, 1.1, -.84), .06, 'f0e2c0', k=.01); S.cap((.2, 1.5, -.6), (.16, 1.06, -.86), .06, 'f0e2c0', k=.01)
    S.carve(lambda P: d_ell(P, V(0, 2.05, 0), V(.5, .3, .5)), '6a4a26', k=.03)
    S.paint(lambda P: np.maximum(np.abs(d_ell(P, V(-.1, .82, -.9), V(.36, .45, .5))) - .035, P[:, 2] + .4), '7e1b1a'); S.paint(lambda P: np.maximum(estrela(P, (-.1, .8), .22), P[:, 2] + .4), '7e1b1a')
    for x, z, c in ((-.2, -.08, 'fff3dc'), (.22, .05, 'bfe3f2'), (0, .28, 'f7c9d8'), (.04, -.3, 'ffe39a')): S.ell((x, 2.05, z), (.23, .3, .23), c, k=0)
    S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 0] - .56) - .22, np.abs(P[:, 1] - .62) - .22), P[:, 2] + .3), 'e2387a'); return S
@reg
def sacola3():  # jacá: balaio de cipó trançado, com alças de couro, cheio
    S = Sculpt('sacola3'); T1, T2 = 'b9793a', '7d4a20'
    S.cap((0, .5, 0), (0, 1.35, 0), .84, T1, rb=1.0, k=0); S.cyl((0, .12, 0), .9, .24, T2, rad=.08, k=.05); S.carve(lambda P: d_cyl(P, V(0, 2.05, 0), .92, 1.0, .1), '5a3416', k=.03)
    for j in range(7): S.torus((0, .24 + j * .2, 0), .86 + .025 * j, .085, T1 if j % 2 else 'd39a56', k=.02)
    for i in range(18): a = i * TAU / 18; S.cap((np.cos(a) * .93, .1, np.sin(a) * .93), (np.cos(a) * 1.08, 1.5, np.sin(a) * 1.08), .055, T2, k=.01)
    S.torus((0, 1.56, 0), 1.02, .13, 'd39a56', k=.02)
    for i in range(24): a = i * TAU / 24; S.cap((np.cos(a) * .93, 1.68, np.sin(a) * .93), (np.cos(a + .16) * 1.14, 1.44, np.sin(a + .16) * 1.14), .04, T2, k=.005)
    for s in (1, -1):
        for i in range(5): a0, a1 = i * np.pi / 5, (i + 1) * np.pi / 5; S.cap((s * (1.06 + .12 * np.sin(a0)), 1.5 + .5 * np.sin(a0), .4 * np.cos(a0)), (s * (1.06 + .12 * np.sin(a1)), 1.5 + .5 * np.sin(a1), .4 * np.cos(a1)), .085, '8a3a24', k=.02)
    r = np.random.default_rng(3); cs = ('fff3dc', 'e2387a', '7fd0c4', 'ffe39a', 'b58ae0', 'f2a24c', 'fffdf6')
    for i, (x, z, y) in enumerate(((0, 0, 1.82), (.5, .1, 1.62), (-.48, .16, 1.64), (.2, .52, 1.6), (-.16, -.52, 1.64), (.36, -.44, 1.62), (-.3, .5, 1.58))): S.ell((x, y, z), (.29, .37, .29), cs[i], k=0, R=rotm(rx=z * .5, rz=-x * .5))
    for i in range(9): a = i * .7; S.paint(lambda P, a=a: np.maximum(np.linalg.norm(P - V(.5 + .27 * np.cos(a * 3), 1.62 + .3 * np.sin(a * 2), .1 + .27 * np.sin(a * 3)), axis=1) - .07, 0), 'fff3dc')
    return S
@reg
def pombo():  # pombo-correio: quepe, bolsa de couro com um ovo dentro, peito estufado
    S = Sculpt('pombo'); G, GD, GL = '8f9cb4', '5d6a86', 'c3cddd'
    S.ell((0, 1.0, .1), (.66, .62, .86), G, k=0); S.ell((0, 1.12, -.42), (.56, .56, .46), GL, k=.2); S.cap((0, 1.4, -.42), (0, 1.86, -.5), .36, '3f8f7c', rb=.3, k=.15); S.ell((0, 2.06, -.54), (.36, .34, .36), GD, k=.12)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.52 - .1 * np.sin(np.arctan2(P[:, 0], -P[:, 2]) * 3)) - .1, P[:, 2] - .1), '9a4fb0')
    for s in (1, -1):
        for k in range(4): S.ell((s * (.62 + .03 * k), 1.16 - k * .14, .1 + k * .24), (.14, .22, .55 - k * .07), [G, GD, GL, GD][k], k=.03, R=rotm(rx=.3))
        S.ell((s * .27, 2.1, -.74), (.14, .16, .12), 'fffdf6', k=0); S.paint(lambda P, s=s: d_ell(P, V(s * .29, 2.08, -.84), V(.075, .09, .08)), '1c1a22'); S.paint(lambda P, s=s: d_ell(P, V(s * .27, 2.12, -.86), V(.028, .03, .06)), 'ffffff')
        S.cap((s * .22, .5, .05), (s * .22, .1, -.02), .07, 'e8772e', k=.02)
        for d in (-.13, 0, .13): S.cap((s * .22, .07, .0), (s * .22 + d, .05, -.26), .05, 'e8772e', rb=.035, k=.02)
    for d in (-.3, 0, .3): S.cap((d * .4, .92, .8), (d, .82, 1.5), .14, GD if d else G, rb=.12, k=.04)
    S.cap((0, 1.98, -.84), (0, 1.88, -1.12), .11, '4a4652', rb=.05, k=.02); S.ell((0, 2.03, -.88), (.12, .06, .07), 'fffdf6', k=.01)
    S.cyl((0, 2.42, -.5), .32, .22, '1f4f9c', rad=.06, k=.02); S.cyl((0, 2.55, -.48), .4, .1, '1f4f9c', rad=.05, k=.03); S.ell((0, 2.34, -.84), (.27, .04, .2), '1c1a22', k=.01); S.ell((0, 2.45, -.84), (.09, .09, .04), 'f2b42c', k=0); S.torus((0, 2.34, -.5), .33, .035, 'f2b42c', k=0)
    c = V(.02, .62, -.86); S.rbox(tuple(c), (.42, .3, .2), .09, '9a5a2c', k=.0); S.rbox((.02, .78, -.98), (.4, .13, .13), .06, 'b9743c', k=.01); S.ell((.02, .7, -1.13), (.06, .07, .04), 'f2b42c', k=0); S.ell((.06, .98, -.86), (.2, .27, .17), 'fff3dc', k=0)
    for s in (1, -1): S.cap((s * .38, .78, -.8), (s * .5, 1.5, -.3), .05, '7a4420', k=.01); S.cap((s * .5, 1.5, -.3), (0, 1.66, .1), .05, '7a4420', k=.01)
    return S
@reg
def patins():  # patins da Chica: bota azul, quatro rodinhas laranja, freio e fita de chita
    S = Sculpt('patins'); A, AD, W = '3f8fe0', '1f4f9c', 'fff6e2'
    S.cap((0, .95, .45), (0, 1.75, .5), .46, A, rb=.44, k=0); S.ell((0, .86, -.1), (.46, .42, .8), A, k=.25); S.ell((0, .8, -.62), (.45, .36, .42), 'fff6e2', k=.05)
    S.carve(lambda P: d_ell(P, V(0, 2.2, .5), V(.36, .5, .36)), '16305c', k=.03); S.torus((0, 1.98, .5), .4, .1, W, k=.02); S.paint(lambda P: faixa(P, 1.55, .06), 'f2b42c')
    S.rbox((0, .5, 0), (.36, .09, 1.0), .06, AD, k=.02); S.rbox((0, .38, 0), (.16, .1, .8), .05, 'b9c2cc', k=.02)
    for z in (-.62, .56):
        S.cap((-.4, .24, z), (.4, .24, z), .06, 'b9c2cc', k=.01)
        for x in (-.32, .32): S.cyl((x, .24, z), .25, .2, 'f27a24', rad=.07, k=0, R=rotm(rz=1.5708)); S.cyl((x * 1.32, .24, z), .1, .04, 'ffe39a', rad=.02, k=0, R=rotm(rz=1.5708))
    S.cap((0, .4, -.98), (0, .22, -1.12), .13, 'd8342e', k=.02)
    for i in range(4): y = 1.0 + i * .2; S.cap((-.24, y, -.16 + i * .06), (.24, y + .1, -.14 + i * .06), .045, W, k=.01); S.cap((.24, y, -.16 + i * .06), (-.24, y + .1, -.14 + i * .06), .045, W, k=.01)
    for s in (1, -1): S.ell((s * .22, 1.92, -.0), (.22, .15, .08), 'e2387a', k=.01, R=rotm(rz=s * .5))
    S.ell((0, 1.9, -.03), (.09, .1, .08), 'ffd23f', k=0); return S
@reg
def mochilao():  # mochilão de acampar: rolo de dormir, caneca pendurada, remendo e bolso estufado
    S = Sculpt('mochilao'); G, GD, O = '4f8f4a', '2f5f34', 'f2a24c'
    S.rbox((0, 1.05, 0), (.8, .95, .5), .3, G, k=0); S.ell((0, .75, -.48), (.6, .5, .32), GD, k=.08); S.rbox((0, 1.75, -.12), (.84, .3, .54), .2, GD, k=.06)
    for x in (-.4, .4): S.cap((x, 1.7, -.64), (x, 1.05, -.74), .07, O, k=.01); S.rbox((x, 1.32, -.76), (.12, .1, .05), .03, 'e8e2d0', k=0)
    S.cap((-.95, 2.25, 0), (.95, 2.25, 0), .3, 'e2387a', k=.0); S.paint(lambda P: np.maximum(np.maximum(np.abs(np.sin(P[:, 0] * 9)) - .35, 2.0 - P[:, 1]), np.abs(P[:, 2]) - 2), 'ffd23f')
    for x in (-.55, .55): S.torus((x, 2.25, 0), .31, .06, O, k=.01, R=rotm(rz=1.5708))
    for s in (1, -1): S.ell((s * .86, .8, .0), (.24, .42, .34), GD, k=.05)
    S.cyl((-1.02, .62, -.32), .2, .34, 'c9d4e2', rad=.05, k=0); S.torus((-1.2, .62, -.38), .12, .04, 'c9d4e2', k=.01, R=rotm(rx=1.5708)); S.cap((-.9, 1.3, -.25), (-1.0, .82, -.3), .035, O, k=.005)
    for x in (-.3, .3): S.cap((x, 1.9, .5), (x * 1.3, 1.1, .68), .1, O, k=.02); S.cap((x * 1.3, 1.1, .68), (x * 1.2, .35, .5), .1, O, k=.02)
    S.paint(lambda P: np.maximum(np.linalg.norm(P[:, :2] - V(.0, .74, 0)[:2], axis=1) - .25, P[:, 2] + .5), 'fff3dc'); S.paint(lambda P: np.maximum(estrela(P, (0, .74), .19), P[:, 2] + .5), 'd8342e'); return S
@reg
def carteirinha():  # carteirinha do Clube do Quintal: medalha de ovo com fita
    S = Sculpt('carteirinha'); D, DD = 'f2b42c', 'b97a14'
    for s in (1, -1): S.rbox((s * .34, 1.95, .05), (.26, .62, .06), .05, 'd8342e' if s > 0 else '2f8f86', k=0, R=rotm(rz=s * .3)); S.paint(lambda P, s=s: np.maximum(np.abs(P[:, 0] - s * (.34 - (P[:, 1] - 1.95) * -.3)) - .06, 1.42 - P[:, 1]), 'fff3dc')
    S.cyl((0, .85, 0), .84, .2, D, rad=.08, k=0, R=rotm(rx=1.5708)); S.torus((0, .85, -.08), .74, .06, DD, k=.02, R=rotm(rx=1.5708))
    for i in range(16): a = i * TAU / 16; S.ell((np.cos(a) * .86, .85 + np.sin(a) * .86, 0), (.13, .13, .12), D, k=.03)
    S.ell((0, .83, -.1), (.36, .47, .16), 'fff6e2', k=.0); S.paint(lambda P: np.maximum(estrela(P, (0, .82), .22), P[:, 2] + .12), 'd8342e'); S.ell((0, 2.52, .05), (.5, .12, .12), DD, k=.02); return S
if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); out = {'ilha_' + nm: S.build('out/ilha_' + nm, step=float(os.environ.get('STEP', .032)), faces=int(os.environ.get('FACES', 3600)), tex=512)}; json.dump(out, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, out, flush=True)

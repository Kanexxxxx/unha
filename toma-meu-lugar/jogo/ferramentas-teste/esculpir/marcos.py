# MARCOS: coisas grandes e únicas que dão vontade de atravessar o mapa. Frente em -Z, base em y=0.
import sys, os, json
src=open('vestir.py').read(); exec(src[:src.index('\n@reg\n')])
def anel(P, y, h): return np.abs(P[:, 1] - y) - h
@reg
def mcorelhao():  # orelhão com corpo de galinha choca: a concha é a asa aberta, o telefone fica debaixo dela
    S = Sculpt('mcorelhao'); PEN, PEN2, CR, AZ, FE = 'e8662e', 'c24a1f', 'fff0d2', '2f6f8f', '59616e'
    S.cyl((0, .1, .35), .62, .1, '6f9aa6', rad=.06, k=0); S.cap((0, .1, .35), (0, 2.3, .35), .13, FE, k=0)
    S.ell((0, 2.75, .1), (1.18, 1.08, 1.12), PEN, k=.0)
    S.carve(lambda P: np.maximum(d_ell(P, V(0, 2.45, -.42), V(.92, .98, 1.1)), P[:, 1] - 3.42), CR, k=.05)
    for j in range(5):  # escamas de pena em volta da concha
        for i in range(13): a = -2.55 + i * .425 + (.21 if j % 2 else 0); y = 1.98 + j * .34; r = np.sqrt(max(.02, 1 - ((y - 2.75) / 1.08) ** 2)); S.paint(lambda P, a=a, y=y, r=r: np.maximum(np.maximum(np.abs(np.hypot(P[:, 0] - np.sin(a) * 1.18 * r, P[:, 1] - y - .1) - .2) - .028, P[:, 1] - y - .06), np.maximum(np.maximum(-(P[:, 0] * np.sin(a) + (P[:, 2] - .1) * np.cos(a)) + .55 * r, .0 - P[:, 2] - .35), .97 - np.sqrt((P[:, 0] / 1.18) ** 2 + ((P[:, 1] - 2.75) / 1.08) ** 2 + ((P[:, 2] - .1) / 1.12) ** 2))), PEN2)
    S.ell((0, 3.98, -.12), (.5, .48, .5), PEN, k=.22)
    for s in (1, -1): S.ell((s * .22, 4.06, -.52), (.13, .16, .08), 'fffdf6', k=0); S.paint(lambda P, s=s: d_ell(P, V(s * .2, 4.03, -.6), V(.07, .1, .06)), '201a20'); S.paint(lambda P, s=s: np.maximum(d_ell(P, V(s * .22, 4.06, -.52), V(.15, .18, .12)), 4.1 - P[:, 1]), PEN2)
    S.cap((0, 3.94, -.55), (0, 3.86, -.86), .13, 'ffc22e', rb=.04, k=.02)
    for i, (z, h) in enumerate(((-.34, .2), (-.08, .28), (.2, .2))): S.ell((0, 4.44 + h * .4, z), (.09, h, .17), 'd8342e', k=.03)
    S.ell((0, 3.66, -.6), (.08, .16, .07), 'd8342e', k=.02)
    for i in range(3): S.cap((0, 2.95 + i * .1, 1.0), ((i - 1) * .3, 3.7 + (i % 2) * .18, 1.62), .2, [PEN2, CR, PEN][i], rb=.1, k=.06)
    S.rbox((0, 2.35, .52), (.44, .56, .17), .07, AZ, k=0); S.rbox((0, 2.62, .33), (.3, .13, .03), .02, 'bfe0d8', k=0)
    for i in range(12): x = -.18 + (i % 3) * .18; y = 2.33 - (i // 3) * .125; S.rbox((x, y, .34), (.055, .042, .03), .015, CR, k=0)
    S.rbox((-.34, 2.5, .33), (.035, .2, .06), .02, FE, k=0); return S
@reg
def mcfone():  # o fone, com a origem no gancho de cima
    S = Sculpt('mcfone'); S.cap((0, -.12, 0), (0, -.62, 0), .075, '23252c', k=0); S.ell((0, -.08, -.08), (.13, .11, .11), '23252c', k=.05); S.ell((0, -.66, -.08), (.13, .11, .11), '23252c', k=.05); S.paint(lambda P: np.abs(P[:, 1] + .37) - .05, 'e8662e'); return S
@reg
def mcpinguim():  # pinguim de geladeira gigante. De frente: fofo demais. De costas: um ímã preso
    S = Sculpt('mcpinguim'); K, K2, B, L = '1f2940', '31405f', 'fffaf0', 'ffa325'
    S.ell((0, 2.5, 0), (1.72, 2.3, 1.5), K, k=0); S.ell((0, 5.05, 0), (1.22, 1.12, 1.14), K, k=.4)
    S.paint(lambda P: np.maximum(np.maximum(d_ell(P, V(0, 2.35, -1.1), V(1.28, 1.95, 1.0)), P[:, 2] + .1), .03 - np.minimum(d_torus(P, V(0, 3.95, 0), 1.18, .2), d_cap(P, V(.72, 3.85, -1.05), V(.98, 2.75, -1.42), .2, .24))), B, soft=.0); S.paint(lambda P: np.minimum(d_ell(P, V(.44, 5.0, -1.0), V(.55, .64, .6)), d_ell(P, V(-.44, 5.0, -1.0), V(.55, .64, .6))) + np.maximum(.03 - d_torus(P, V(0, 3.95, 0), 1.18, .2), 0) * 99, B, soft=.0)
    for s in (1, -1):
        p, n = surface_point(S, (s * .42, 5.12, -9), (0, 0, 1)); eye(S, p, n, .52, sx=s); S.ell((s * 1.72, 2.9, 0), (.24, 1.35, .62), K2, k=.12, R=rotm(rz=s * .32)); S.ell((s * .72, .2, -.72), (.6, .22, .86), L, k=.05)
        for i in (-1, 0, 1): S.ell((s * .72 + i * .3, .2, -1.42), (.15, .15, .24), L, k=.08)
    S.ell((0, 4.66, -1.3), (.36, .2, .52), L, k=.05); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 4.63) - .02, np.maximum(P[:, 2] + 1.25, np.abs(P[:, 0]) - .4)), 'c26a12')
    S.torus((0, 3.95, 0), 1.18, .2, 'd8342e', k=.05); S.paint(lambda P: np.maximum(np.maximum(np.abs(np.sin(np.arctan2(P[:, 0], P[:, 2]) * 9)) - .4, d_torus(P, V(0, 3.95, 0), 1.18, .23)), -9 + P[:, 0] * 0), 'fff0d2'); S.cap((.72, 3.85, -1.05), (.98, 2.75, -1.42), .2, 'd8342e', rb=.24, k=.04)
    S.ell((0, 5.98, .08), (.86, .62, .84), 'f2b42c', k=.02); S.torus((0, 5.86, .04), .86, .15, 'd98a1a', k=.02); S.ell((0, 6.72, .1), (.28, .26, .28), 'd8342e', k=.0); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - 6.2 - .07 * np.sign(np.sin(np.arctan2(P[:, 0], P[:, 2]) * 12))) - .05, 5.98 - P[:, 1]), P[:, 1] - 6.42), '2f8f83')
    # costas: ímã ferradura e bilhete
    S.add(lambda P: np.maximum(np.abs(np.hypot(P[:, 0], P[:, 1] - 2.75) - .6) - .2, np.maximum(np.abs(P[:, 2] - 1.52) - .16, 2.75 - P[:, 1])), 'd8342e', k=0)
    for s in (1, -1): S.rbox((s * .6, 2.4, 1.52), (.2, .38, .16), .02, 'd8342e', k=0); S.rbox((s * .6, 2.0, 1.52), (.2, .16, .16), .02, 'd9dde2', k=0)
    return S
@reg
def mctoalha():  # toalhinha de crochê: onde todo pinguim de geladeira mora
    S = Sculpt('mctoalha'); W, G = 'fff6e2', 'cfe3ea'; ang = lambda P: np.arctan2(P[:, 0], P[:, 2]); rad = lambda P: np.hypot(P[:, 0], P[:, 2])
    S.add(lambda P: np.maximum(np.abs(P[:, 1] - .06) - .055, (rad(P) - 2.62 - .2 * np.abs(np.sin(ang(P) * 8))) * .8), W, k=0)
    for i in range(16): a = (i + .5) * TAU / 16; S.torus((np.sin(a) * 2.6, .09, np.cos(a) * 2.6), .2, .05, W, k=.02)
    S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 8)) * .35 + np.abs(rad(P) - 1.75) - .3, .08 - P[:, 1]), G); S.paint(lambda P: np.maximum(np.abs(rad(P) - 1.2) - .035, .08 - P[:, 1]), G); S.paint(lambda P: np.maximum(np.abs(rad(P) - 2.28) - .04, .08 - P[:, 1]), 'e59aa8'); S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 24)) * .3 + np.abs(rad(P) - 2.42) - .1, .08 - P[:, 1]), G); return S
OS, OS2, OS3 = 'e4ecd8', 'afc2a4', '748a6a'
def osso(S): S.paint(lambda P: .8 - np.sin(P[:, 0] * 5 + P[:, 1] * 2) * np.sin(P[:, 1] * 4.3 + P[:, 2] * 3) , OS2, soft=.18); S.paint(lambda P: np.abs(np.sin(P[:, 1] * 3.1 + P[:, 0] * 2.7 + np.sin(P[:, 2] * 5))) - .012, OS3)
@reg
def mccranio():  # galinhossauro: crânio de bico com dentes e uma crista de osso
    S = Sculpt('mccranio'); S.ell((0, 1.5, .3), (.95, .92, 1.1), OS, k=0); S.cap((0, 1.25, -.5), (0, .85, -2.0), .62, OS, rb=.16, k=.2); S.cap((0, .5, -.1), (0, .32, -1.7), .36, OS, rb=.14, k=.08)
    for s in (1, -1): S.carve(lambda P, s=s: d_ell(P, V(s * .82, 1.62, -.1), V(.42, .42, .42)), '2c3a34', k=.04); S.carve(lambda P, s=s: d_ell(P, V(s * .3, 1.12, -1.35), V(.14, .1, .2)), '2c3a34', k=.03); S.cap((s * .8, .9, .5), (s * .5, .4, .2), .16, OS, k=.08)
    for i in range(7):
        for s in (1, -1): z = -.35 - i * .22; S.cap((s * (.5 - i * .055), .78 - i * .02, z), (s * (.46 - i * .055), .5, z), .07, 'fffaf0', rb=.015, k=.0)
    for i, h in enumerate((.42, .62, .7, .5)): S.cap((0, 2.2, -.4 + i * .4), (0, 2.3 + h, -.3 + i * .46), .17, OS, rb=.07, k=.08)
    osso(S); return S
@reg
def mccostela():  # um par de costelas com a vértebra: arco alto o bastante para passar por baixo. Origem na vértebra
    S = Sculpt('mccostela'); S.rbox((0, 0, 0), (.24, .2, .26), .1, OS, k=0); S.cap((0, .1, 0), (0, .62, .12), .12, OS, rb=.05, k=.06)
    for s in (1, -1):
        pts = [(s * 1.42 * np.sin(t) ** .85, -1.15 + 1.12 * np.cos(t), 0) for t in np.linspace(.12, 2.75, 12)]
        for a, b, r in zip(pts[:-1], pts[1:], np.linspace(.15, .085, 11)): S.cap(a, b, r, OS, k=.03)
    osso(S); return S
@reg
def mccauda():  # cauda: seis vértebras que diminuem e um leque de penas de osso
    S = Sculpt('mccauda')
    for i in range(6): r = .34 - i * .035; S.rbox((0, 1.05 + i * .1 + i * i * .035, i * .55), (r, r * .75, .2), .1, OS, k=0); S.cap((0, 1.1 + i * .1 + i * i * .035, i * .55), (0, 1.55 + i * .1 + i * i * .035 - i * .04, i * .55 + .1), .1, OS, rb=.04, k=.04); S.cap((0, 1.05 + i * .1 + i * i * .035, i * .55), (0, 1.15 + i * .1 + i * i * .035 + .05 * i, i * .55 + .5), .11, OS2, k=.02)
    for i in range(5): a = (i - 2) * .42; S.cap((0, 2.5, 3.0), (np.sin(a) * 1.3, 2.7 + np.cos(a) * 1.35, 3.4), .13, OS, rb=.05, k=.05)
    osso(S); return S
@reg
def mcchaleira():  # chaleira esmaltada de fogão a lenha, meio enterrada, com o bico soltando vapor. A tampa é outra peça
    S = Sculpt('mcchaleira'); A, A2, CR, FE = '2f74b5', '1f4f86', 'fff0d2', '2b2a33'
    S.ell((0, 1.15, 0), (1.75, 1.35, 1.75), A, k=0); S.cyl((0, .22, 0), 1.45, .3, A2, rad=.12, k=.15); S.carve(lambda P: d_cyl(P, V(0, 2.55, 0), 1.0, .5, .05), FE, k=.03); S.torus((0, 2.27, 0), 1.03, .1, FE, k=.02)
    S.cap((0, 1.0, -1.4), (0, 1.9, -2.35), .42, A, rb=.24, k=.18); S.cap((0, 1.9, -2.35), (0, 2.2, -2.72), .24, A, rb=.19, k=.05); S.carve(lambda P: d_ell(P, V(0, 2.32, -2.84), V(.15, .15, .15)), FE, k=.03); S.torus((0, 2.22, -2.74), .19, .05, FE, k=.01, R=rotm(rx=-.9))
    pts = [(0, 1.75 + 1.75 * np.sin(t), 1.55 * np.cos(t)) for t in np.linspace(.12, np.pi - .12, 14)]
    for a, b in zip(pts[:-1], pts[1:]): S.cap(a, b, .085, FE, k=.02)
    S.cap((0, 3.47, -.5), (0, 3.47, .5), .17, '3f9c6b', k=.02)
    for i in range(9):  # florzinha de decalque em volta da barriga
        a = i * TAU / 9 + .35; c = V(np.sin(a) * 1.72, 1.2, np.cos(a) * 1.72)
        for q in range(5): b = q * TAU / 5; S.paint(lambda P, c=c, a=a, b=b: d_ell(P, c + V(np.cos(a) * np.cos(b) * .16, np.sin(b) * .16, -np.sin(a) * np.cos(b) * .16), V(.1, .1, .1)), CR)
        S.paint(lambda P, c=c: d_ell(P, c, V(.075, .075, .075)), 'f2b42c')
    S.paint(lambda P: np.maximum(anel(P, .62, .03), -9), CR); S.paint(lambda P: np.maximum(anel(P, 1.82, .03), np.hypot(P[:, 0], P[:, 2]) - 1.8 + np.maximum(-P[:, 2] - 1.4, 0) * 9), CR)
    S.paint(lambda P: d_ell(P, V(1.25, .75, .95), V(.24, .3, .2)), FE, soft=.05); return S
@reg
def mctampa():
    S = Sculpt('mctampa'); S.ell((0, 0, 0), (1.0, .26, 1.0), '2f74b5', k=0); S.cyl((0, -.06, 0), 1.0, .09, '2b2a33', rad=.04, k=.02); S.ell((0, .36, 0), (.2, .18, .2), '3f9c6b', k=.03); S.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0], P[:, 2]) - .62) - .03, -P[:, 1]), 'fff0d2'); return S
@reg
def mcdisco():  # "disco voador" caído na roça: tampa de panela, escorredor de macarrão e lampadinha de Natal
    S = Sculpt('mcdisco'); M, M2, M3 = 'b9c4cf', '8d9aa8', 'e3eaf0'
    S.add(lambda P: np.maximum(d_ell(P, V(0, -.55, 0), V(3.1, 1.45, 3.1)), -.02 - P[:, 1]), M, k=0); S.add(lambda P: np.maximum(d_ell(P, V(0, .75, 0), V(2.9, 1.3, 2.9)), P[:, 1]), M2, k=.03); S.torus((0, 0, 0), 2.86, .13, M3, k=.02)
    S.add(lambda P: np.maximum(d_ell(P, V(0, .72, 0), V(1.35, 1.2, 1.35)), .72 - P[:, 1]), 'e9b13a', k=.02); S.torus((0, .78, 0), 1.36, .09, 'c78c1f', k=.01)
    for j, (y, r, n) in enumerate(((1.12, 1.27, 14), (1.45, 1.07, 11), (1.72, .74, 8))):
        for i in range(n): a = (i + j * .5) * TAU / n; S.paint(lambda P, a=a, y=y, r=r: d_ell(P, V(np.sin(a) * r, y, np.cos(a) * r), V(.085, .085, .085)), '5c3c10')
    for s in (1, -1): S.torus((s * 1.45, 1.05, 0), .24, .06, 'c78c1f', k=.01, R=rotm(rx=1.5708))
    S.cap((0, 1.9, 0), (0, 2.5, 0), .05, M2, k=.02); S.ell((0, 2.62, 0), (.16, .16, .16), 'e2483a', k=0)
    for i in range(12): a = i * TAU / 12; S.ell((np.sin(a) * 2.94, -.02, np.cos(a) * 2.94), (.15, .2, .15), ['e2483a', 'f2b42c', '3fa36b', '3f7fc4'][i % 4], k=0)
    S.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0], P[:, 2]) - 2.1) - .03, .02 - P[:, 1]), M3); S.paint(lambda P: np.maximum(np.maximum(np.abs(np.sin(np.arctan2(P[:, 0], P[:, 2]) * 6)) - .06, np.hypot(P[:, 0], P[:, 2]) - 2.7), P[:, 1] + .1), M3)
    S.cyl((0, -.5, 0), .85, .12, 'fff0a8', rad=.04, k=.01); return S
@reg
def mcjacare():  # jacaré de madeira pintada, de boca aberta: sobe pela cauda, escorrega pela língua. Costas ocas em cima
    S = Sculpt('mcjacare'); G, G2, B, MA = '4f8f4a', '35683a', 'f2dc9a', '2f5a34'
    S.cap((0, 1.5, 1.6), (0, 1.75, -1.0), 1.12, G, rb=1.0, k=0); S.add(lambda P: d_rbox(P, V(0, 2.55, -2.35), V(.8, .26, 1.35), .22, rotm(rx=.5)), G, k=.2); S.add(lambda P: d_rbox(P, V(0, .92, -2.7), V(.92, .18, 1.75), .16, rotm(rx=-.42)), G, k=.15)
    S.add(lambda P: d_rbox(P, V(0, 1.12, -2.62), V(.6, .07, 1.72), .06, rotm(rx=-.42)), 'e2584a', k=0); S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .05, d_rbox(P, V(0, 1.12, -2.62), V(.6, .1, 1.72), .06, rotm(rx=-.42))), 'b83a34')
    S.paint(lambda P: np.maximum(.72 - P[:, 1] + .0 * P[:, 0], np.abs(P[:, 2] - .4) - 9) * -1 - .0, G); S.paint(lambda P: np.maximum(P[:, 1] - .82, P[:, 2] * 0 - 9), B, soft=.04)
    pts = [(0, 1.45, 2.2), (.1, 1.2, 3.1), (.35, .85, 3.95), (.85, .5, 4.7), (1.55, .3, 5.2)]
    for i, (a, b) in enumerate(zip(pts[:-1], pts[1:])): S.cap(a, b, [.92, .7, .48, .3][i], G, rb=[.7, .48, .3, .14][i], k=.08)
    for i in range(9):
        t = i / 8; z = -.7 + t * 4.2; y = 2.72 - max(0, t - .45) * 2.3
        for s in (1, -1): S.cap((s * .52 * (1 - t * .45), y - .12, z), (s * .58 * (1 - t * .45), y + .22, z + .06), .15, G2, rb=.05, k=.04)
    for s in (1, -1):
        S.ell((s * .5, 2.98, -1.35), (.34, .34, .34), G, k=.08); S.ell((s * .56, 3.06, -1.56), (.2, .22, .16), 'fff6da', k=0); S.paint(lambda P, s=s: d_ell(P, V(s * .57, 3.04, -1.72), V(.07, .15, .08)), '201a20'); S.ell((s * .3, 3.42, -3.3), (.15, .12, .17), G2, k=.05)
        for z in (.9, -.9): S.cap((s * .8, 1.0, z), (s * 1.42, .55, z - .1), .32, G, rb=.24, k=.1); S.cap((s * 1.42, .55, z - .1), (s * 1.5, .14, z - .4), .22, G, rb=.2, k=.06)
        for i in range(6): z = -1.75 - i * .36; S.cap((s * .72, 2.16 - (z + 2.35) * -.0 + (-z - 2.35) * .52 + .02, z), (s * .72, 1.86 + (-z - 2.35) * .52, z), .1, 'fff6da', rb=.02, k=0); S.cap((s * .8, 1.1 - (-z - 2.7) * .44, z - .1), (s * .8, 1.42 - (-z - 2.7) * .44, z - .1), .1, 'fff6da', rb=.02, k=0)
    for i in range(7): S.paint(lambda P, i=i: np.maximum(np.abs(P[:, 2] - 1.9 + i * .52 + .22 * np.abs(P[:, 0])) - .07, 1.5 - P[:, 1]), G2)  # listra de tinta
    S.paint(lambda P: np.abs(np.sin(P[:, 1] * 9 + np.sin(P[:, 2] * 1.7) * .8)) - .018, MA); return S
@reg
def mcsino():  # sino de cozinha pendurado num rolo de macarrão. Origem no eixo
    S = Sculpt('mcsino'); O, O2 = '3f9c8c', '26695f'; pr = [(-.25, .2), (-.5, .42), (-.95, .56), (-1.3, .78), (-1.42, .86)]
    for (y0, r0), (y1, r1) in zip(pr[:-1], pr[1:]): S.cap((0, y0, 0), (0, y1, 0), r0, O, rb=r1, k=.12)
    S.carve(lambda P: d_ell(P, V(0, -2.1, 0), V(.92, .78, .92)), O2, k=.04); S.torus((0, -1.42, 0), .84, .1, O, k=.03); S.torus((0, -.72, 0), .5, .05, O2, k=.01); S.cap((0, -1.2, 0), (0, -1.72, 0), .06, O2, k=0); S.ell((0, -1.8, 0), (.2, .2, .2), O2, k=.02); S.cap((0, 0, 0), (0, -.25, 0), .1, O2, k=.04)
    S.cap((-1.0, 0, 0), (1.0, 0, 0), .17, 'c98a4b', k=0)
    for s in (1, -1): S.cap((s * 1.0, 0, 0), (s * 1.45, 0, 0), .08, 'a8683a', k=.02); S.ell((s * 1.5, 0, 0), (.13, .12, .12), 'a8683a', k=.02)
    return S
@reg
def mcpau():  # pau de sebo de festa junina: mastro lambuzado, roda de carroça cheia de prenda e dois braços para o sino
    S = Sculpt('mcpau'); MA, MA2, SE = 'b98350', '7f5330', 'f6efcf'
    S.cap((0, 0, 0), (0, 10, 0), .3, MA, rb=.24, k=0); S.ell((0, 0, 0), (.95, .3, .95), '9a7a4e', k=.12)
    for i in range(9): a = i * TAU / 9; S.ell((np.sin(a) * .85, .08, np.cos(a) * .85), (.24, .2, .22), ['8d8f94', 'a7a59c', '767a82'][i % 3], k=.02)
    S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 1] * 1.5 + np.arctan2(P[:, 0], P[:, 2]) * .5)) - .2, np.maximum(.5 - P[:, 1], np.hypot(P[:, 0], P[:, 2]) - .4)), 'd6453a')
    r = np.random.default_rng(4)
    for i in range(26): a, y, h = r.uniform(0, TAU), r.uniform(2.2, 9.4), r.uniform(.15, .5); S.cap((np.sin(a) * .27, y, np.cos(a) * .27), (np.sin(a) * .29, y - h, np.cos(a) * .29), .06, SE, rb=.1, k=.03)
    S.torus((0, 9.75, 0), 1.55, .13, MA2, k=0); S.torus((0, 9.75, 0), .5, .12, MA2, k=.02)
    for i in range(8): a = i * TAU / 8; S.cap((np.sin(a) * .4, 9.75, np.cos(a) * .4), (np.sin(a) * 1.5, 9.75, np.cos(a) * 1.5), .07, MA, k=.02)
    prenda = [('d6453a', 'fff0d2'), ('2f74b5', 'f2b42c'), ('3fa36b', 'fff0d2'), ('f2b42c', '7a4fae')]
    for i in range(8):
        a = (i + .5) * TAU / 8; x, z = np.sin(a) * 1.55, np.cos(a) * 1.55; S.cap((x, 9.7, z), (x, 9.2, z), .025, 'e9dcc0', k=0); c, f = prenda[i % 4]
        if i % 2: S.rbox((x, 8.92, z), (.24, .24, .24), .05, c, k=0, R=rotm(ry=a)); S.add(lambda P, x=x, z=z, a=a: d_rbox(P, V(x, 8.92, z), V(.05, .255, .255), .02, rotm(ry=a)), f, k=0); S.ell((x, 9.2, z), (.13, .07, .07), f, k=.01)
        else: S.cap((x, 9.1, z), (x, 8.7, z), .2, c, rb=.26, k=0); S.paint(lambda P, x=x, z=z: np.maximum(np.abs(P[:, 1] - 8.88) - .07, np.hypot(P[:, 0] - x, P[:, 2] - z) - .4), f)
    for s in (1, -1): S.cap((s * 1.5, 9.75, 0), (s * 1.5, 11.6, 0), .1, MA2, k=.02)
    return S
if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); out = {'ilha_' + nm: S.build('out/ilha_' + nm, step=float(os.environ.get('STEP', .036)), faces=int(os.environ.get('FACES', 4200)), tex=int(os.environ.get('TEX', 512)))}; json.dump(out, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, out, flush=True)

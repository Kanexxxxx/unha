# Quem mora pendurado nas árvores: dois inquilinos por região. A corda sobe até sumir na folhagem (y = 5).
import centro
from casario2 import Sc, quadro, disco, arg, placa_, RZ, oval, letras, pintinho, rato
from centro8 import *
from base4 import curva
C_ = {}; FACES = {}
def ce(faces=9000, step=.026, tex=1024):
    def d(f): C_[f.__name__] = f; FACES[f.__name__] = (faces, step, tex); return f
    return d
Y1 = 5.0; CORDA, PR = 'a8a048', '20181c'
def fio(S, a, b, r=.045, cor=CORDA): S.cap(a, b, r, cor, k=0)
def no(S, p, cor=CORDA): S.ell(p, (.1, .09, .1), cor, k=0)
def olhos(S, c, dx, r, z=-.02, fecha=False, branco=None):  # dois olhinhos olhando para -Z
    for s in (-1, 1):
        p = V(*c) + V(s * dx, 0, z)
        if fecha: q = [p + V(u * r * 1.3, -np.sqrt(max(0, 1 - u * u)) * r * .7, -abs(u) * -.02) for u in np.linspace(-1, 1, 6)]; [S.cap(tuple(q[i]), tuple(q[i + 1]), r * .3, PR, k=0) for i in range(5)]
        else:  # olho pintado na pele: sai nítido de perto
            rr = r * (1.15 if branco else 1.1)
            if branco: S.ell(tuple(p + V(0, 0, .02)), (r * 1.75, r * 1.95, r * 1.0), branco, k=0)
            q = p + V(0, 0, -r * .5); S.paint(lambda P, q=q: (np.linalg.norm((P - q) / V(rr, rr * 1.22, max(.2, r * 3)), axis=1) - 1) * rr, PR); g = q + V(-rr * .34, rr * .5, 0); S.paint(lambda P, g=g: (np.linalg.norm((P - g) / V(1, 1, 4), axis=1) - rr * .4), 'ffffff'); g2 = q + V(rr * .36, -rr * .5, 0); S.paint(lambda P, g2=g2: (np.linalg.norm((P - g2) / V(1, 1, 4), axis=1) - rr * .2), 'b8d4f0')
def balanco(S, w=.8, y=.3, cor='b8804c', d=.26):  # tábua com duas cordas
    S.rbox((0, y, 0), (w, .07, d), .04, cor, k=0)
    for s in (-1, 1): fio(S, (s * (w - .12), y, 0), (s * (w - .2), Y1, 0)); no(S, (s * (w - .12), y - .1, 0)); no(S, (s * (w - .12), y + .1, 0))
def passaro(S, p, e, corpo, barriga, asa, bico, cauda=None, tam=(.3, .36, .32), lado=0.):  # ave empoleirada: corpo, cabeça, asa, cauda e pés
    p = V(*p); at = lambda x, y, z: tuple(p + rotm(ry=lado) @ V(x, y, z) * e); R = rotm(ry=lado)
    S.ell(at(0, .42, .04), tuple(np.array(tam) * e), corpo, k=0, R=R); S.ell(at(0, .4, -.1), (tam[0] * .78 * e, tam[1] * .82 * e, tam[2] * .72 * e), barriga, k=0, R=R); S.ell(at(0, .92, -.06), (.27 * e, .26 * e, .27 * e), corpo, k=.05 * e, R=R)
    for s in (-1, 1): S.ell(at(s * .29, .43, .1), (.08 * e, .28 * e, .24 * e), asa, k=0, R=R @ rotm(rx=.35)); [S.cap(at(s * .1 + j * .05, .06, -.05), at(s * .1 + j * .07, .03, -.18), .03 * e, 'f09a30', k=0) for j in (-1, 0, 1)]
    [S.cap(at(j * .06, .2, .3), at(j * .12, -.12, .62), .08 * e, cauda or asa, rb=.05 * e, k=.02) for j in (-1, 0, 1)]
    return at

@ce()
def inqpipa():  # FEIRA. A pipa que enroscou: rabiola amarrada em tudo e cara de quem jura que foi o vento
    S = Sc('inqpipa'); R = RZ(.32); c = V(0, 1.75, 0); at = lambda x, y, z=0: tuple(c + R @ V(x, y, z))
    los = lambda P, h=1.: (lambda u: np.maximum(np.abs(u[:, 0]) / .95 + np.where(u[:, 1] > 0, u[:, 1] / .8, -u[:, 1] / 1.25) - h, 0 * u[:, 0] - 9) * .55)((P - c) @ R)
    S.add(lambda P: np.maximum(los(P), np.abs(((P - c) @ R)[:, 2]) - .05), '2f86d8', 0); u = lambda P: (P - c) @ R
    S.paint(lambda P: np.maximum(los(P, 9), u(P)[:, 0]) if False else np.maximum(-u(P)[:, 0], -u(P)[:, 1]), 'ffd23a'); S.paint(lambda P: np.maximum(u(P)[:, 0], u(P)[:, 1]), 'ff5a4a'); S.paint(lambda P: -los(P, .86), 'fff6e4')
    S.cap(at(0, .8, .07), at(0, -1.25, .07), .035, 'b88448', k=0); S.cap(at(-.95, 0, .07), at(.95, 0, .07), .035, 'b88448', k=0)
    olhos(S, at(0, .12, -.07), .26, .1, 0, branco='ffffff'); q = [at(x, -.32 - .1 * np.cos(x * 9), -.08) for x in np.linspace(-.22, .22, 7)]; [S.cap(q[i], q[i + 1], .035, PR, k=0) for i in range(6)]; [S.cap(at(s * .15, .42, -.07), at(s * .4, .36, -.07), .03, PR, k=0) for s in (-1, 1)]
    r = curva([at(0, -1.25), (.15, .3, -.1), (.75, .15, -.2), (.95, .7, -.05), (.5, 1.0, .25), (-.6, .6, .2), (-1.0, .95, 0), (-.85, 1.9, .1), (-.4, 2.7, .1), (0, 3.2, 0)], 5); [S.cap(r[i], r[i + 1], .03, 'fff6e4', k=0) for i in range(len(r) - 1)]
    for i in range(3, len(r) - 4, 4):
        p = V(*r[i]); [S.ell(tuple(p + V(s * .13, .02, 0)), (.14, .09, .05), ['ff5a4a', 'ffd23a', '2f86d8', '46b85a'][(i // 4) % 4], k=0, R=RZ(s * .35)) for s in (-1, 1)]
    fio(S, at(0, .7), (0, 3.2, 0), .03, 'fff6e4'); fio(S, (0, 3.2, 0), (.1, Y1, 0), .03, 'fff6e4'); return S

@ce()
def inqsacola():  # FEIRA. Sacola de feira esquecida no galho: couve, tomate, abacaxi e um gato que não estava na lista
    S = Sc('inqsacola'); LI = ['e8483a', 'fff2dc', '2a9a8a', 'ffd23a']
    f = lambda P: smax(np.hypot(P[:, 0] / 1.0, P[:, 2] / .68) * .8 - .68 + .1 * (1.2 - P[:, 1]) ** 2, np.abs(P[:, 1] - .72) - .68, .12); S.add(f, LI[0], 0)
    for i, x in enumerate(np.linspace(-.75, .75, 7)): S.paint(lambda P, x=x: np.abs(P[:, 0] - x) - .055, LI[1 + i % 3])
    S.paint(lambda P: np.abs(P[:, 1] - 1.22) - .1, '2a4a8a'); S.carve(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 2] / .68) - .7, 1.0 - P[:, 1]), '7a2a24', .03)
    [S.cap(p, r, .055, '2a4a8a', k=0) for z in (-.42, .42) for p, r in (((-.5, 1.3, z), (0, 2.7, 0)), ((.5, 1.3, z), (0, 2.7, 0)))]; no(S, (0, 2.72, 0)); fio(S, (0, 2.7, 0), (0, Y1, 0), .055)
    # gato de olho na rua
    G, G2 = 'f0a040', 'd87a24'; S.ell((.12, 1.5, -.22), (.36, .32, .32), G, k=0); [S.cap((.12 + s * .2, 1.7, -.2), (.12 + s * .29, 1.96, -.18), .11, G, rb=.025, k=.02) for s in (-1, 1)]; S.ell((.12, 1.4, -.48), (.17, .12, .09), 'fff2dc', k=.01); olhos(S, (.12, 1.55, -.52), .14, .062); S.ell((.12, 1.45, -.58), (.04, .03, .03), 'c84a4a', k=0)
    [S.cap((.12 + j * .1, 1.78, -.28), (.12 + j * .08, 1.68, -.44), .025, G2, k=0) for j in (-1, 0, 1)]; [S.ell((.12 + s * .3, 1.3, -.66), (.12, .1, .1), G, k=0) for s in (-1, 1)]
    S.ell((-.48, 1.36, -.16), (.2, .19, .2), 'e83a2a', k=0); [S.cap((-.48, 1.54, -.16), (-.48 + .11 * np.cos(a), 1.56, -.16 + .11 * np.sin(a)), .025, '3a8a3a', k=0) for a in np.arange(0, 6.2, 1.26)]
    [leafblade(S, (-.35 + .1 * i, 1.2, .2), (np.cos(a) * .5, 1, np.sin(a) * .4), 1.0, .22, ['3a9a44', '6cc050'][i % 2], .3) for i, a in enumerate((2.4, 1.6, 3.4, .6))]
    [S.cap((.55, 1.2, .12), (.62, 2.0, .2), .1, 'e8c070', rb=.06, k=0)]; [S.paint(lambda P, y=y: np.linalg.norm((P - V(.6, y, .1)) * V(1, 2, 1), axis=1) - .09, 'b87a30') for y in (1.55, 1.75, 1.95)]; return S

@ce()
def inqonca():  # MATA. Oncinha que caiu no sono no galho: quatro patas penduradas e o rabo de despertador
    S = Sc('inqonca'); O, CL, P_ = 'f4b03c', 'fff0d0', '3a2418'
    S.cap((-1.35, 1.35, .05), (1.4, 1.5, .05), .19, '7a5230', rb=.15, k=0); [leafblade(S, (1.35, 1.5, 0), d, .6, .16, c, .4) for d, c in (((1, .5, -.3), '4aa04a'), ((.8, -.4, .4), '6cc050'))]; [fio(S, (x, 1.4, .05), (x * .8, Y1, 0), .055, '6a9a44') for x in (-1.15, 1.2)]
    S.ell((.1, 1.72, 0), (.78, .33, .37), O, k=0); S.ell((.62, 1.66, 0), (.36, .34, .38), O, k=.08); [S.cap((x, 1.62, z), (x + dx, .85, z * 1.35), .14, O, rb=.12, k=.05) for x, z, dx in ((-.3, -.27, -.03), (-.18, .27, .05), (.66, -.3, .05), (.72, .3, .0))]; [S.ell((x, .8, z), (.16, .13, .18), CL, k=0) for x, z in ((-.33, -.42), (-.13, .36), (.71, -.46), (.72, .4))]
    r = curva([(.92, 1.72, 0), (1.2, 1.55, -.2), (1.22, .95, -.3), (1.05, .45, -.3), (1.25, .15, -.3)], 5); [S.cap(r[i], r[i + 1], .075, [O, P_][(i // 2) % 2 if i > 8 else 0], k=0) for i in range(len(r) - 1)]
    [S.paint(lambda P, c=c: np.abs(np.linalg.norm((P - V(*c)) * V(1, 1.15, 1), axis=1) - .085) - .036, P_) for c in ((-.12, 1.9, -.26), (.2, 1.78, -.36), (.5, 1.9, -.28), (.72, 1.68, -.36), (.1, 2.04, 0), (.45, 2.03, .05), (.05, 1.62, -.35), (.4, 1.6, -.37), (.0, 1.85, .33), (.35, 1.85, .34), (.68, 1.75, .35))]
    h = V(-.72, 1.68, -.16); S.ell(tuple(h), (.42, .37, .38), O, k=0); S.ell(tuple(h + V(-.02, -.13, -.3)), (.24, .17, .14), CL, k=.02); S.ell(tuple(h + V(-.02, -.05, -.44)), (.08, .055, .05), '4a2a24', k=0); [(S.ell(tuple(h + V(s * .3, .3, .05)), (.14, .14, .08), O, k=.02), S.ell(tuple(h + V(s * .3, .3, -.02)), (.08, .08, .05), P_, k=0)) for s in (-1, 1)]; olhos(S, tuple(h + V(-.01, .06, -.37)), .17, .085, 0, True)
    [S.ell(tuple(h + V(x, .27, -.24)), (.035, .06, .03), P_, k=0) for x in (-.1, 0, .1)]; S.ell(tuple(h + V(.16, -.18, -.44)), (.07, .1, .05), '9ad8f4', k=0); return S

@ce()
def inqjatai():  # MATA. Condomínio de abelha jataí: três andares, varanda, porteira e fila de entrega
    S = Sc('inqjatai'); A, A2 = 'f4b83a', 'd08a24'
    for j, (y, r) in enumerate(((.45, .62), (.95, .82), (1.5, .86), (2.0, .7), (2.4, .42))): S.ell((0, y, 0), (r, .36, r * .9), [A, 'ffd060'][j % 2], k=.03)
    S.torus((0, 1.22, 0), .8, .07, A2, k=0); S.torus((0, 1.78, 0), .8, .06, A2, k=0); S.cap((0, 2.6, 0), (0, 3.0, 0), .12, A2, k=0); fio(S, (0, 2.9, 0), (0, Y1, 0), .07, '8a6a3a')
    S.add(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 1] - .82) - .16 - .32 * np.clip(-P[:, 2] - .6, 0, .4), np.abs(P[:, 2] + .78) - .24) * .8, '2a8ad0', 0); S.cyl((0, .82, -1.0), .2, .07, '4a2a14', rad=.02, k=0, R=RX); S.rbox((0, .5, -.98), (.3, .04, .16), .03, 'e8483a', k=0)  # canudo da jataí é a portaria
    for x, y, a in ((-.42, 1.5, .5), (.42, 1.5, -.5), (0, 2.03, 0)): R, q = quadro((x, y, -.68 if x else -.6), a); S.cyl(q(0, 0, 0), .23, .14, 'fff2dc', rad=.03, k=0, R=R @ RX); S.cyl(q(0, 0, -.06), .17, .08, '4ab8e8', rad=.02, k=0, R=R @ RX); S.cap(q(-.17, 0, -.1), q(.17, 0, -.1), .03, 'fff2dc', k=0); S.cap(q(0, -.17, -.1), q(0, .17, -.1), .03, 'fff2dc', k=0); S.rbox(q(0, -.27, -.08), (.2, .04, .08), .02, A2, k=0, R=R)
    S.ell((0, .16, 0), (.12, .2, .12), 'ffb020', k=.05); S.ell((.02, -.05, 0), (.05, .08, .05), 'ffc848', k=0)
    for p, s, g in (((-.55, .55, -1.0), 1, .3), ((.62, .95, -.95), .85, -.4), ((.75, 2.2, -.55), .8, -.6)):
        p = V(*p); fio(S, tuple(p), tuple(V(p[0] * .4, p[1] + .1, -.5)), .018, A2); S.ell(tuple(p), (.2 * s, .16 * s, .16 * s), 'ffd040', k=0, R=RZ(g)); S.paint(lambda P, p=p, g=g: np.maximum(np.abs(np.abs(((P - p) @ RZ(g))[:, 0] - .04) - .07) - .026, np.linalg.norm(P - p, axis=1) - .3), PR); [S.ell(tuple(p + V(.0, .17 * s, z * .1)), (.08 * s, .13 * s, .035), 'e8f8ff', k=0, R=RZ(-.4 * z)) for z in (-1, 1)]; S.ell(tuple(p + V(-.1 * s, .03, -.14 * s)), (.03, .04, .025), PR, k=0)
    return S

@ce()
def inqmartim():  # IGARAPÉ. Martim-pescador de férias: vara armada, balde cheio e chapéu de palha
    S = Sc('inqmartim'); balanco(S, .95, .3); at = passaro(S, (-.2, .37, 0), 1.05, '1f8a94', 'f08a4a', '15606e', '2a2a34', lado=.12)
    S.cap(at(0, .92, -.28), at(0, .84, -.78), .075, '2a2a34', rb=.025, k=0); S.ell(at(0, .72, -.16), (.22, .08, .2), 'fff6e4', k=0); olhos(S, at(0, 1.0, -.29), .14, .055, branco='ffffff')
    S.cyl(at(0, 1.13, -.03), .42, .05, 'f0cc70', rad=.02, k=0); S.ell(at(0, 1.2, -.03), (.23, .16, .23), 'f0cc70', k=.02); S.torus(at(0, 1.17, -.03), .22, .035, 'e8483a', k=0)
    v = curva([(.12, .75, -.25), (.6, 1.4, -.5), (1.05, 1.85, -.8), (1.35, 1.95, -1.0)], 4); [S.cap(v[i], v[i + 1], .035, 'a8743c', k=0) for i in range(len(v) - 1)]; fio(S, v[-1], (1.35, .5, -1.0), .03, 'ffffff'); S.ell((1.35, .45, -1.0), (.09, .11, .09), 'e8483a', k=0); S.ell((1.35, .39, -1.0), (.085, .07, .085), 'ffffff', k=0); S.cap((1.35, .3, -1.0), (1.35, .1, -1.0), .035, 'b0b8c0', k=0); S.cap((1.35, .1, -1.0), (1.22, .16, -1.0), .035, 'b0b8c0', k=0)
    S.add(lambda P: np.maximum(np.hypot(P[:, 0] - .55, P[:, 2]) - .2 - .12 * (P[:, 1] - .37), np.abs(P[:, 1] - .58) - .21), '7aa8c8', 0); S.torus((.55, .78, 0), .245, .03, 'd8e4ec', k=0); [(S.ell((.55 + x, .92, z), (.09, .2, .05), c, k=0, R=RZ(g)), S.cap((.55 + x - g * .18, 1.1, z), (.55 + x - g * .26, 1.24, z), .02, c, rb=.09, k=0)) for x, z, c, g in ((-.09, -.05, '9ad84a', .3), (.1, .04, 'ffb040', -.3))]; return S

@ce()
def inqjabuti():  # IGARAPÉ. Rede armada com um jabuti dentro: a rede balança, o jabuti não tem pressa
    S = Sc('inqjabuti'); LI = ['e8483a', 'fff2dc', '2a8ad0', 'ffd23a', '46b06a']; g = lambda x: .55 + .75 * (np.abs(x) / 1.35) ** 2.2
    S.add(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - g(P[:, 0]) - .9 * np.maximum(np.abs(P[:, 2]) - .12, 0) ** 1.4 * (1 - .5 * np.abs(P[:, 0]) / 1.35)) - .045, np.abs(P[:, 0]) - 1.35), np.abs(P[:, 2]) - .55 + .3 * (np.abs(P[:, 0]) / 1.35) ** 2) * .6, LI[0], 0)
    for i, x in enumerate(np.linspace(-1.2, 1.2, 9)): S.paint(lambda P, x=x: np.abs(P[:, 0] - x) - .07, LI[1 + i % 4])
    for s in (-1, 1): [fio(S, (s * 1.33, 1.3, z), (s * 1.7, 2.3, 0), .025, 'fff2dc') for z in (-.22, -.07, .07, .22)]; no(S, (s * 1.7, 2.32, 0)); fio(S, (s * 1.7, 2.3, 0), (s * 1.55, Y1, 0), .05)
    [S.cap((x, g(x) + .28, -.56), (x, g(x) + .02, -.6), .03, 'fff2dc', rb=.015, k=0) for x in np.arange(-1.0, 1.01, .16)]
    CA, C2, PE = '7a5a30', 'f0c040', '8a7a50'; S.ell((.08, 1.02, .02), (.62, .46, .45), CA, k=0)
    for a in ((0, 1, -.15), (-.75, .75, -.35), (.75, .75, -.35), (0, .55, -.85), (-.8, .25, -.75), (.8, .25, -.75), (0, .7, .75), (.95, .4, .3), (-.8, .6, .5)): n = U3(a); p = V(.08 + n[0] * .62, 1.02 + n[1] * .46, .02 + n[2] * .45); S.paint(lambda P, p=p: np.max(np.abs((P - p) @ rotm(ry=.4) @ RZ(.5)), axis=1) - .125, C2)
    S.cap((-.5, .98, -.08), (-.86, 1.12, -.12), .14, PE, k=.02); S.ell((-.94, 1.2, -.15), (.21, .19, .2), PE, k=.03); olhos(S, (-.96, 1.22, -.34), .1, .055, 0, True); [S.cap((x, .8, -.3), (x + d, .72, -.62), .11, PE, rb=.09, k=0) for x, d in ((-.3, -.08), (.42, .08))]; [S.ell((x, y, -.6), (.035, .035, .03), 'e8483a', k=0) for x, y in ((-.38, .8), (.5, .8))]
    R = RZ(.5); S.cyl((-1.0, 1.4, -.12), .36, .045, 'f0cc70', rad=.02, k=0, R=R); S.ell((-1.03, 1.47, -.12), (.2, .15, .2), 'f0cc70', k=.02, R=R); S.torus((-1.02, 1.43, -.12), .19, .03, '2a8ad0', k=0, R=R)
    S.cyl((.95, 1.25, -.1), .11, .3, '46b06a', rad=.03, k=0); S.ell((.95, 1.4, -.1), (.12, .05, .12), 'fff2dc', k=0); S.cap((.95, 1.35, -.1), (1.05, 1.72, -.1), .022, 'ff7ab0', k=0); return S

@ce()
def inqgralha():  # SERRA. Gralha-azul no balanço com um pinhão maior do que ela: diz que vai plantar, só esqueceu onde
    S = Sc('inqgralha'); balanco(S, .95, .3, 'a8683c'); at = passaro(S, (-.25, .37, .02), 1.12, '2f5ad0', '3f74e8', '1c3a9a', '181828', lado=.1, tam=(.31, .38, .34)); PT = '16141f'
    S.ell(at(0, .93, -.08), (.29, .27, .29), PT, k=0); S.ell(at(0, .72, -.12), (.25, .16, .25), PT, k=.03); S.cap(at(0, .9, -.3), at(0, .86, -.58), .085, '2c2838', rb=.03, k=0); [S.cap(at(j * .05, 1.12, -.12 + .06 * j), at(j * .09, 1.32, -.02 + .08 * j), .06, PT, rb=.02, k=.02) for j in (-1, 0, 1)]; olhos(S, at(0, .98, -.31), .13, .06, branco='ffe27a')
    # pinhão gigante com laço
    c = V(.42, .95, -.05); S.add(lambda P: (lambda u: (np.hypot(np.hypot(u[:, 0], u[:, 2]), 0) - .33 * np.sin(np.clip((u[:, 1] + .6) / 1.25, 0, 1) ** .62 * np.pi)) * .6)((P - c) @ RZ(-.12)), 'a84a1c', 0) if False else S.ell(tuple(c), (.32, .56, .3), 'b0521e', k=0, R=RZ(-.12)); S.cap(tuple(c + V(.06, .5, 0)), tuple(c + V(.1, .72, 0)), .09, 'f0c888', rb=.05, k=.03); S.paint(lambda P: np.maximum(np.abs(np.sin((P[:, 0] - c[0]) * 16)) * -1 + .9, np.linalg.norm((P - c) * V(1, .5, 1), axis=1) - .36), '7a3010', soft=.05)
    S.cap(at(.24, .5, -.12), tuple(c + V(-.22, .1, -.2)), .1, '1c3a9a', rb=.07, k=0); S.torus(tuple(c - V(0, .05, 0)), .31, .05, 'ffd23a', k=0, R=RZ(-.12)); [S.ell(tuple(c + V(s * .13, -.02, -.33)), (.13, .08, .05), 'ffd23a', k=0, R=RZ(s * .4)) for s in (-1, 1)]; S.ell(tuple(c + V(0, -.04, -.36)), (.05, .05, .04), 'e8483a', k=0); return S

@ce()
def inqmorcego():  # SERRA. Morcego de pijama listrado: dorme de ponta-cabeça, touca e ursinho... quer dizer, queijinho
    S = Sc('inqmorcego'); M, M2, PJ, PL = '6a5a8a', '4a3c68', '8ad0f0', 'ffffff'
    S.cap((-.75, 2.7, 0), (.8, 2.78, 0), .1, '7a5230', k=0); [fio(S, (x, 2.75, 0), (x * .85, Y1, 0)) for x in (-.62, .66)]
    for s in (-1, 1): S.cap((s * .16, 2.2, 0), (s * .18, 2.6, 0), .09, PJ, k=.03); [S.cap((s * .18 + j * .06, 2.62, -.02), (s * .18 + j * .06, 2.76, -.12), .035, M2, k=0) for j in (-1, 0, 1)]
    i0 = len(S.shapes); S.ell((0, 1.72, 0), (.42, .62, .36), PJ, k=.04); S.paint(lambda P: np.maximum(np.maximum(np.abs(((P[:, 1]) % .24) - .12) - .045, 1.15 - P[:, 1]), np.maximum(np.hypot(P[:, 0], P[:, 2]) - .46, P[:, 1] - 2.55)), PL); [S.ell((0, y, -.36 + .06 * abs(y - 1.7)), (.045, .045, .03), 'ffd23a', k=0) for y in (1.45, 1.75, 2.05)]
    for s in (-1, 1):  # asas cruzadas como cobertor
        S.add(lambda P, s=s: (lambda u: np.maximum(np.linalg.norm((P - V(s * .42, 1.62, -.06)) / V(.34, .72, .4), axis=1) - 1, -9) * .3)(0), M2, 0); S.cap((s * .3, 1.95, -.32), (s * .1, 1.35, -.42), .1, M2, rb=.06, k=.05); [S.cap((s * .5, 2.2, -.2), (s * x, 1.05, -.3), .03, M, k=0) for x in (.25, .45, .62)]
    h = V(0, .82, -.05); S.ell(tuple(h), (.42, .38, .38), M, k=0); [(S.cap(tuple(h + V(s * .26, -.22, 0)), tuple(h + V(s * .44, -.66, .02)), .16, M, rb=.05, k=.03), S.ell(tuple(h + V(s * .34, -.42, -.1)), (.075, .16, .05), 'f09ab8', k=0, R=RZ(s * .35))) for s in (-1, 1)]
    S.ell(tuple(h + V(0, .08, -.33)), (.19, .13, .11), 'a898c8', k=.02); S.ell(tuple(h + V(0, .05, -.45)), (.06, .05, .035), '3a2a4a', k=0)
    for s in (-1, 1): q = [h + V(s * .19 + u * .1, -.08 + np.sqrt(max(0, 1 - u * u)) * .06, -.365 + abs(u) * .02) for u in np.linspace(-1, 1, 6)]; [S.cap(tuple(q[i]), tuple(q[i + 1]), .026, PR, k=0) for i in range(5)]
    S.torus(tuple(h + V(0, -.25, .02)), .3, .075, 'fff2dc', k=0); S.cap(tuple(h + V(0, -.28, .04)), tuple(h + V(.05, -.62, .12)), .26, 'e8483a', rb=.1, k=0); S.ell(tuple(h + V(.06, -.76, .14)), (.12, .12, .12), 'fff2dc', k=0)
    S.rbox((.0, 1.5, -.52), (.2, .15, .1), .05, 'ffd84a', k=0, R=RZ(.2)); [S.ell((x, y, -.63), (.035, .03, .02), 'd89a20', k=0) for x, y in ((-.08, 1.54), (.07, 1.46))]; return S

@ce()
def inqmeia():  # FREEZER. Meia de lã esticada no varal da geladeira com um pinguinzinho de inquilino
    S = Sc('inqmeia'); V1, B = 'e0443c', 'fff4e4'; i0 = len(S.shapes)
    S.cap((.05, 1.75, 0), (.05, .75, 0), .5, V1, rb=.44, k=0); S.cap((.05, .62, 0), (-.62, .48, -.05), .43, V1, rb=.36, k=.12); S.ell((-.78, .47, -.06), (.3, .34, .33), '2a9a8a', k=.02); S.ell((.24, .5, .02), (.33, .32, .34), '2a9a8a', k=.02)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.4 - .09 * (np.abs(((P[:, 0] + P[:, 2]) * 3.2) % 2 - 1) * 2 - 1)) - .055, 1.0 - P[:, 1]), B); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.02) - .05, P[:, 0] * 0 - 1), B)
    S.torus((.05, 1.98, 0), .5, .15, B, k=0); [S.ell((.05 + .6 * np.cos(a), 1.98, .6 * np.sin(a)), (.07, .16, .07), 'f0dcc0', k=0) for a in np.arange(0, 6.2, TAU / 14)]
    S.ell((.05, 2.3, -.02), (.4, .42, .38), '2a3650', k=0); S.ell((.05, 2.24, -.17), (.31, .31, .27), 'ffffff', k=0); olhos(S, (.05, 2.36, -.4), .13, .06); S.cap((.05, 2.24, -.42), (.05, 2.2, -.58), .075, 'ffa030', rb=.02, k=0); [S.cap((.05 + s * .34, 2.12, -.2), (.05 + s * .4, 2.02, -.56), .1, '2a3650', rb=.07, k=0) for s in (-1, 1)]; [S.ell((.05 + s * .24, 2.22, -.38), (.05, .035, .03), 'ffa8b8', k=0) for s in (-1, 1)]
    S.torus((.05, 2.6, .0), .29, .07, '3aa0e0', k=0); S.ell((.05, 2.72, 0), (.28, .22, .28), '3aa0e0', k=.02); S.ell((.05, 2.98, 0), (.11, .11, .11), 'ffffff', k=0)
    for s in (-1, 1): fio(S, (.05 + s * .52, 2.0, .1), (.05 + s * .5, 3.9, .1), .035, 'fff4e4'); S.rbox((.05 + s * .52, 2.12, .02), (.07, .2, .1), .03, 'ffd23a', k=0)
    S.cap((-.8, 3.9, .1), (.9, 3.9, .1), .05, 'c0d8e8', k=0); [fio(S, (x, 3.9, .1), (x, Y1, .1), .045, 'c0d8e8') for x in (-.7, .8)]; [S.cap((x, .2 + d, z), (x, .02, z), .05, 'c8f0ff', rb=.012, k=0) for x, z, d in ((-.7, -.1, .0), (-.35, .05, .05), (.15, -.05, .05))]; return S

@ce()
def inqsino():  # FREEZER. Mensageiro do vento de gelo: floco em cima, pingentes de cor e uma colherinha de sorvete batendo
    S = Sc('inqsino'); G = ['a8ecff', 'ffc8e4', 'c8f4c8', 'fff0a8', 'd4c8ff']
    c = V(0, 2.75, 0); [(S.cap(tuple(c), tuple(c + V(np.cos(a), np.sin(a), 0) * .82), .075, 'ffffff', k=0), [S.cap(tuple(c + V(np.cos(a), np.sin(a), 0) * .5), tuple(c + V(np.cos(a) * .5 + np.cos(a + s * .9) * .28, np.sin(a) * .5 + np.sin(a + s * .9) * .28, 0)), .05, 'ffffff', k=0) for s in (-1, 1)], S.ell(tuple(c + V(np.cos(a), np.sin(a), 0) * .84), (.1, .1, .08), '6ad0f8', k=0)) for a in np.arange(6) * TAU / 6 + TAU / 12]
    S.ell(tuple(c), (.27, .27, .13), '3aa0e0', k=0); olhos(S, tuple(c + V(0, .05, -.13)), .1, .045); q = [tuple(c + V(x, -.07 - .04 * np.cos(x * 16), -.13)) for x in np.linspace(-.08, .08, 5)]; [S.cap(q[i], q[i + 1], .018, PR, k=0) for i in range(4)]
    S.cyl((0, 1.86, 0), .82, .09, '3a86c8', rad=.03, k=0); S.torus((0, 1.86, 0), .82, .05, 'fff4e4', k=0); [fio(S, (x * .6, 1.88, 0), (x * .3, 2.45, 0), .03, 'fff4e4') for x in (-1, 1)]; fio(S, (0, 3.6, 0), (0, Y1, 0), .045, 'fff4e4')
    for i in range(7):
        a = i * TAU / 7 + .2; x, z, y = np.cos(a) * .62, np.sin(a) * .62, [.75, .45, .9, .35, .7, .5, .85][i]; fio(S, (x, 1.8, z), (x, y + .55, z), .02, 'fff4e4'); S.cap((x, y + .5, z), (x, y - .2, z), .14, G[i % 5], rb=.03, k=0); S.ell((x, y + .58, z), (.06, .06, .06), 'ffd23a', k=0)
    fio(S, (0, 1.8, 0), (0, .5, 0), .02, 'fff4e4'); S.ell((0, .95, 0), (.14, .14, .14), 'e8483a', k=0); S.cap((0, .5, 0), (0, .25, 0), .05, 'f0c070', k=0); S.ell((0, .1, 0), (.15, .2, .06), 'f0c070', k=0); return S

@ce()
def inqtalher():  # PANELÃO. Banda dos talheres: garfo, faca de pão, concha e escumadeira penduradas na tampa, a colher é a vocalista
    S = Sc('inqtalher'); AC, AC2 = 'c8d4e0', '98a8b8'; S.add(lambda P: np.maximum(np.linalg.norm((P - V(0, 2.3, 0)) / V(1.15, .5, 1.15), axis=1) - 1, 2.3 - P[:, 1] ) * .4, 'e8483a', 0); S.torus((0, 2.3, 0), 1.13, .07, 'fff2dc', k=0); [S.paint(lambda P, a=a, r=r: np.linalg.norm(P - V(np.cos(a) * r, 2.3 + .5 * np.sqrt(1 - (r / 1.15) ** 2), np.sin(a) * r), axis=1) - .1, 'fff2dc') for i, a in enumerate(np.arange(12) * TAU / 12) for r in ((.9, .6)[i % 2],)]
    S.ell((0, 2.95, 0), (.17, .15, .17), '2a2a34', k=0); fio(S, (0, 3.0, 0), (0, Y1, 0), .05)
    fio(S, (0, 2.35, -.62), (0, 1.72, -.66), .02, 'fff2dc'); c = V(0, 1.3, -.68); S.ell(tuple(c), (.36, .46, .12), AC, k=0); S.cap(tuple(c + V(0, -.42, 0)), tuple(c + V(0, -1.25, 0)), .07, AC, rb=.1, k=.03); olhos(S, tuple(c + V(0, .12, -.11)), .14, .06, branco='ffffff'); S.ell(tuple(c + V(0, -.14, -.11)), (.13, .1, .05), '8a2a34', k=0); S.ell(tuple(c + V(0, -.19, -.145)), (.07, .04, .03), 'ff7a8a', k=0)
    x, z = -.8, -.15; fio(S, (x, 2.35, z), (x, 1.75, z), .02, 'fff2dc'); S.cap((x, 1.7, z), (x, .95, z), .07, AC, k=0); S.rbox((x, .85, z), (.2, .1, .05), .04, AC, k=.03); [S.cap((x + j * .12, .85, z), (x + j * .12, .4, z), .04, AC, rb=.02, k=0) for j in (-1.4, -.47, .47, 1.4)]
    x = .8; fio(S, (x, 2.35, z), (x, 1.65, z), .02, 'fff2dc'); S.cap((x, 1.6, z), (x, .85, z), .06, AC2, k=0); S.cyl((x, .55, z), .3, .07, AC, rad=.03, k=0, R=RX); [S.cyl((x + u * .13, .55 + v * .13, z - .04), .045, .05, '3a4450', rad=.01, k=0, R=RX) for u in (-1, 0, 1) for v in (-1, 0, 1)]
    x, z = -.35, .65; fio(S, (x, 2.35, z), (x, 1.8, z), .02, 'fff2dc'); S.cap((x, 1.75, z), (x, .8, z), .065, 'c08a50', k=0); S.ell((x, .58, z), (.24, .3, .1), 'c08a50', k=.02)
    x, z = .42, .6; fio(S, (x, 2.35, z), (x, 1.7, z), .02, 'fff2dc'); S.cap((x, 1.65, z), (x, .9, z), .06, AC, k=0); S.ell((x, .65, z), (.27, .22, .27), AC2, k=.02); return S

@ce()
def inqescorredor():  # PANELÃO. Escorredor de macarrão que virou cestinho de balão: um camundongo mora no meio do espaguete
    S = Sc('inqescorredor'); f = lambda P: np.maximum(np.linalg.norm((P - V(0, 1.55, 0)) / V(.95, .9, .95), axis=1) - 1, (P[:, 1] - 1.5) * 1.3) * .75; S.add(f, '3ab0a8', 0)
    S.paint(lambda P: (lambda a, y: np.maximum(np.hypot((((a * 14 / TAU + (np.floor(y / .2) % 2) * .5) % 1) - .5) * .42 * np.sqrt(np.clip(1 - ((1.55 - P[:, 1]) / .9) ** 2, .05, 1)), (y % .2) - .1) - .042, np.maximum(P[:, 1] - 1.4, .85 - P[:, 1])))(np.arctan2(P[:, 2], P[:, 0]), P[:, 1] - .8), '1c5a58')
    S.torus((0, 1.5, 0), .95, .07, '8ae0d8', k=0); S.torus((0, .68, 0), .36, .07, '8ae0d8', k=0); [S.torus((s * 1.05, 1.45, 0), .17, .05, '8ae0d8', k=0, R=RX) for s in (-1, 1)]; [fio(S, (np.cos(a) * .9, 1.5, np.sin(a) * .9), (0, 3.4, 0), .035) for a in (.4, 2.75, 1.57)]; no(S, (0, 3.4, 0)); fio(S, (0, 3.4, 0), (0, Y1, 0), .055)
    g = rg(5); S.ell((0, 1.48, 0), (.8, .2, .8), 'ffdc70', k=0)
    for i in range(20): a, r = g.uniform(0, 6.28), g.uniform(.2, .62); m = V(np.cos(a) * r, 1.62 + g.uniform(0, .1), np.sin(a) * r); t = a + g.uniform(1, 2); d = V(np.cos(t), 0, np.sin(t)) * .35; w = curva([tuple(m - d), tuple(m + V(0, .1, 0)), tuple(m + d)], 4); [S.cap(w[j], w[j + 1], .05, ['ffe890', 'f8cc50'][i % 2], k=0) for j in range(len(w) - 1)]
    for a, L in ((-2.35, .75), (-.75, 1.05), (-.35, .6), (.6, .8), (2.6, .9)): w = curva([(np.cos(a) * .7, 1.65, np.sin(a) * .7), (np.cos(a) * 1.02, 1.62, np.sin(a) * 1.02), (np.cos(a) * 1.05, 1.5 - L * .5, np.sin(a) * 1.05), (np.cos(a + .1) * 1.0, 1.5 - L, np.sin(a + .1) * 1.0)], 4); [S.cap(w[j], w[j + 1], .05, 'ffe890', k=0) for j in range(len(w) - 1)]
    R, q = quadro((0, 0, 0), 0); rato(S, q, -.05, 1.32, -.2, 1.15, 'b0a4c4'); [S.ell((x, y, z), (.17, .16, .17), 'c8502c', k=0) for x, y, z in ((.5, 1.72, -.3), (-.55, 1.72, .1), (.25, 1.74, .4))]; S.cap((.35, 1.7, -.45), (.75, 2.5, -.6), .035, 'c8d4e0', k=0); [S.cap((.75 + j * .05, 2.5, -.6), (.79 + j * .05, 2.75, -.63), .02, 'c8d4e0', k=0) for j in (-1, 0, 1)]; return S

@ce()
def inqjoao():  # SERTÃO. Sobrado do joão-de-barro: dois andares, puxadinho e o dono reclamando na porta
    S = Sc('inqjoao'); B, B2, D = 'a8482a', '7a2e1c', '2a1410'; balanco(S, 1.05, .3, '8a5a34', .5)
    S.ell((.0, .95, .02), (.82, .66, .62), B, k=0); S.ell((.22, 1.78, .04), (.58, .48, .48), 'bc5c34', k=0)
    for (x, y, r, z) in ((-.22, .9, .3, -.62), (.3, 1.76, .19, -.45)): S.carve(lambda P, x=x, y=y, r=r: np.maximum(np.hypot(P[:, 0] - x, np.maximum(P[:, 1] - y, 0) + np.minimum(P[:, 1] - y + r, 0)) - r, P[:, 2] - .1), D, .03); S.paint(lambda P, x=x, y=y, r=r: np.maximum(np.hypot(P[:, 0] - x, np.maximum(P[:, 1] - y, 0) + np.minimum(P[:, 1] - y + r, 0)) - r - .1, np.maximum(P[:, 2] + .15, .5 - P[:, 1])), 'fff6e4'); S.paint(lambda P, x=x, y=y, r=r: np.maximum(np.hypot(P[:, 0] - x, np.maximum(P[:, 1] - y, 0) + np.minimum(P[:, 1] - y + r, 0)) - r * 1.02, P[:, 2] + .1), D)
    g = rg(3)
    for i in range(26): a, y = g.uniform(0, 6.28), g.uniform(-.7, .85); n = V(np.cos(a) * np.sqrt(1 - y * y), y, np.sin(a) * np.sqrt(1 - y * y)); p = V(.0, .95, .02) + n * V(.82, .66, .62); S.cap(tuple(p), tuple(p + V(-n[2], .2, n[0]) * .16), .022, 'e8c070', k=0)
    S.rbox((-.2, .4, -.72), (.42, .04, .2), .02, '2a8ad0', k=0); S.rbox((.3 + .27, 1.72, -.5), (.1, .2, .03), .02, '2a8ad0', k=0, R=rotm(ry=-.3)); P0 = (.32, .4, -.72); at = passaro(S, P0, .72, 'b86a34', 'f0d0a0', '8a4620', '5a3a28', lado=.1); S.cap(at(0, .9, -.3), at(0, .86, -.56), .06, '5a4438', rb=.02, k=0); olhos(S, at(0, .97, -.3), .12, .045); [S.cap(at(s * .06, 1.08, -.31), at(s * .2, 1.12, -.29), .022, '4a2a18', k=0) for s in (-1, 1)]
    S.rbox((.86, .55, -.4), (.1, .16, .05), .02, 'e8483a', k=0); S.cap((.86, .37, -.4), (.86, .5, -.4), .03, '5a3018', k=0); S.cap((.8, .6, -.46), (.92, .6, -.46), .02, 'fff2dc', k=0); S.cyl((.22, 2.32, .04), .13, .3, B2, rad=.03, k=.02); [S.ell((.22 + .06 * j, 2.6 + j * .17, .04), (.1 + .03 * j, .09 + .02 * j, .1), 'fff8f0', k=.03) for j in range(3)]
    S.cap((-.72, 1.15, -.42), (-.72, 1.5, -.42), .02, '5a3018', k=0); S.ell((-.72, 1.55, -.42), (.09, .09, .06), 'ffd23a', k=0); return S

@ce()
def inqcalango():  # SERTÃO. Calango tomando sol no arreio velho: óculos escuros, barriga para cima e água de coco
    S = Sc('inqcalango'); L, L2, CO, C2 = '4ab05a', 'd8f08a', 'a05a2c', '6a3418'
    S.add(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - .5 - .32 * (np.abs(P[:, 0]) / 1.1) ** 2) - .13, np.abs(P[:, 0]) - 1.1), np.abs(P[:, 2]) - .5 + .12 * np.cos(P[:, 0] * 2)) * .8, CO, 0); [S.cap((s * .95, .78, -.5 + i * .11), (s * .95, .78, -.45 + i * .11), .03, 'f0c888', k=0) for s in (-1, 1) for i in range(9)]; S.torus((0, .3, 0), .3, .07, C2, k=0, R=rotm(ry=1.57) @ RX)
    for s in (-1, 1): [fio(S, (s * 1.08, .82, z), (s * .95, 2.4, 0), .045, C2) for z in (-.32, .32)]; fio(S, (s * .95, 2.4, 0), (s * .8, Y1, 0), .055, C2); S.torus((s * .95, 2.42, 0), .1, .035, 'f0c040', k=0, R=RX)
    S.cap((-.35, .92, -.02), (.42, .84, -.02), .23, L, rb=.2, k=0); S.cap((-.3, .98, -.13), (.4, .9, -.13), .15, L2, k=0); r = curva([(.5, .84, 0), (.95, .95, -.2), (1.2, .7, -.55), (1.05, .25, -.7), (1.2, -.1, -.7)], 5); [S.cap(r[i], r[i + 1], .15 - .0062 * i, [L, '2a8a44'][(i // 2) % 2], k=.0) for i in range(len(r) - 1)]
    h = V(-.68, 1.14, -.08); S.ell(tuple(h), (.34, .25, .27), L, k=.06); S.ell(tuple(h + V(-.1, -.06, -.17)), (.22, .13, .14), L2, k=.02); [S.rbox(tuple(h + V(s * .15 - .02, .08, -.26)), (.12, .085, .04), .035, '1a1a24', k=0) for s in (-1, 1)]; S.cap(tuple(h + V(-.1, .11, -.28)), tuple(h + V(.08, .11, -.28)), .025, '1a1a24', k=0); [S.cap(tuple(h + V(s * .15 - .06, .1, -.305)), tuple(h + V(s * .15, .13, -.305)), .014, 'ffffff', k=0) for s in (-1, 1)]
    q = [tuple(h + V(x - .03, -.09 - .05 * np.cos(x * 9), -.31)) for x in np.linspace(-.14, .14, 6)]; [S.cap(q[i], q[i + 1], .02, PR, k=0) for i in range(5)]
    S.cap((-.35, 1.0, -.2), (-.78, .82, -.42), .075, L, k=.02); S.cap((-.2, 1.05, .1), (-.5, 1.4, .15), .075, L, k=.02); S.cap((-.5, 1.4, .15), (-.75, 1.38, .1), .07, L, k=.02); S.cap((.35, .9, -.18), (.55, 1.22, -.32), .09, L, k=.02); S.cap((.55, 1.22, -.32), (.3, 1.05, -.5), .075, L, k=.02); S.cap((.4, .85, .15), (.72, .98, .3), .085, L, k=.02)
    c = V(-.12, .98, -.6); S.ell(tuple(c), (.21, .2, .21), '6a9a3a', k=0); S.cyl(tuple(c + V(0, .17, 0)), .12, .05, 'fff6e4', rad=.02, k=0); S.cap(tuple(c + V(0, .15, 0)), tuple(c + V(-.18, .48, .1)), .024, 'ff7ab0', k=0); S.ell(tuple(c + V(.12, .28, 0)), (.14, .03, .14), 'ffd23a', k=0, R=RZ(.4)); return S

@ce()
def inqcorvo():  # MILHARAL. O corvo espião: binóculo, caderninho e gravata, vigiando quem vigia o milho
    S = Sc('inqcorvo'); balanco(S, .95, .3, 'd8a44c'); at = passaro(S, (-.15, .37, .02), 1.2, '3a3a54', '50507a', '24243a', '2a2a3a', lado=-.12, tam=(.32, .4, .34)); S.cap(at(0, .84, -.26), at(0, .76, -.62), .09, 'f0b03a', rb=.03, k=0); [S.cap(at(j * .06, 1.13, 0), at(j * .13, 1.34, .08), .055, '3a3a54', rb=.02, k=.02) for j in (-1, 0, 1)]
    for s in (-1, 1): S.cap(at(s * .13, .99, -.26), at(s * .15, 1.0, -.56), .105, '6a4a2a', rb=.13, k=0); S.cap(at(s * .15, 1.0, -.55), at(s * .15, 1.0, -.6), .1, '9ae4ff', k=0); S.cap(at(s * .3, .55, -.08), at(s * .24, .92, -.42), .085, '24243a', rb=.06, k=.02)
    S.cap(at(-.08, 1.0, -.38), at(.08, 1.0, -.38), .05, '4a3018', k=0); [S.ell(at(s * .09, .67, -.34), (.1, .075, .05), 'e8483a', k=0, R=RZ(s * .4)) for s in (-1, 1)]; S.ell(at(0, .67, -.37), (.045, .05, .04), 'ffd23a', k=0)
    S.rbox((.58, .56, -.02), (.22, .2, .1), .03, '2a8ad0', k=0, R=RZ(-.12)); S.rbox((.58, .56, -.13), (.18, .16, .02), .01, 'fff6e4', k=0, R=RZ(-.12)); [S.cap((.46, y, -.16), (.68 - i * .05, y - .02, -.16), .014, '6a6a7a', k=0) for i, y in enumerate((.64, .57, .5))]; S.cap((.78, .5, -.12), (.86, .95, -.12), .03, 'ffd23a', rb=.03, k=0); S.cap((-.72, .42, 0), (-.68, .78, 0), .12, 'ffcc3a', rb=.06, k=0); [S.cap((-.72, .4, 0), (-.72 + s * .16, .72, -.02), .05, '6ab04a', rb=.02, k=0) for s in (-1, 1)]; return S

@ce()
def inqbalao():  # MILHARAL. Balão de enfeite de São João: não sobe, não pega fogo, só fica se achando
    S = Sc('inqbalao'); CO = ['e8483a', 'ffd23a', '2a8ad0', '46b06a', 'f07ab0', 'ff9a30']; ang = lambda P: np.arctan2(P[:, 2], P[:, 0]) + TAU / 12
    perf = lambda y: np.interp(y, [.55, 1.45, 2.3, 2.95], [.38, 1.0, .85, .2]); oct_ = lambda P: np.hypot(P[:, 0], P[:, 2]) * np.cos(((ang(P) + TAU + TAU / 12) % (TAU / 6)) - TAU / 12)
    S.add(lambda P: np.maximum((oct_(P) - perf(P[:, 1])) * .7, np.abs(P[:, 1] - 1.75) - 1.2), CO[0], 0)
    for i in range(1, 6): S.paint(lambda P, i=i: np.abs(((ang(P) - i * TAU / 6 + np.pi) % TAU) - np.pi) - TAU / 12, CO[i])
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.45) - .07, -9), 'fff6e4'); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 2.32) - .05, -9), 'fff6e4'); [S.paint(lambda P, a=a: np.max(np.abs((P - V(np.cos(a) * .92, 1.88, np.sin(a) * .92)) @ rotm(ry=-a) @ rotm(rx=.785)), axis=1) - .13, 'fff6e4') for a in np.arange(6) * TAU / 6 + TAU / 12 if abs(a + TAU / 4 - TAU) > .1]
    a = -TAU / 6; olhos(S, (0, 2.0, -.89), .22, .1, 0, branco='ffffff'); q = [(x, 1.78 - .12 * np.cos(x * 6), -.94) for x in np.linspace(-.22, .22, 7)]; [S.cap(q[i], q[i + 1], .04, PR, k=0) for i in range(6)]
    S.torus((0, .55, 0), .38, .06, 'fff6e4', k=0)
    for i in range(12): a = i * TAU / 12; [S.cap((np.cos(a) * .38, .52, np.sin(a) * .38), (np.cos(a) * (.42 + .1 * (i % 2)), -.12 - .16 * (i % 3), np.sin(a) * (.42 + .1 * (i % 2))), .055, CO[i % 6], rb=.045, k=0)]
    S.torus((0, 3.02, 0), .13, .045, 'fff6e4', k=0, R=RX); fio(S, (0, 3.1, 0), (0, Y1, 0), .04, 'fff6e4'); return S
centro.C_.update(C_); centro.FACES.update(FACES)

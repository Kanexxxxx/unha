# Leva 5 — bichos do quintal, da rua e da mata. Uso: python3 chars5.py nomes...
from base4 import *
def rosto(S, y, s, d, iris, **o):
    for sx in (1, -1): p, n = Fz(S, -sx * s, y); olho(S, p, n, d, sx=sx, iris=iris, **o)
def bochecha(S, y, s, w, c='ff8fa6'):
    for sx in (1, -1): p, n = Fz(S, sx * s, y); blush(S, p, n, w, c)
def S_y(S, x, z): return surface_point(S, (x, 9, z), (0, -1, 0))[0][1]

@reg
def caramelo():  # vira-lata caramelo, dono da rua
    S = Sculpt('caramelo'); f = 'd99a4a'; b = 'f6dcae'
    S.ell((0, 1.55, .6), (1.05, 1.05, 1.3), f, k=0); S.ell((0, 3.1, -.35), (1.45, 1.22, 1.15), f, k=.25); S.ell((0, 1.5, -.25), (.72, .8, .6), b, k=.15); S.ell((0, 2.65, -1.35), (.68, .5, .55), b, k=.15); S.ell((0, 2.92, -1.82), (.27, .2, .18), INK, k=.03)
    for sx in (1, -1):
        seg(S, [(sx * .6, 1.3, -.2), (sx * .66, .35, -.4)], .34, .3, f, k=.12); S.ell((sx * .66, .22, -.55), (.36, .22, .44), b, k=.08); S.ell((sx * .85, .85, 1.0), (.5, .75, .75), f, k=.15); S.ell((sx * .88, .22, .65), (.36, .22, .55), b, k=.08)
        S.ell((sx * .42, 2.5, -1.55), (.36, .26, .3), b, k=.1)
    S.add(lambda P: d_cone(P, V(.95, 3.85, -.2), V(1.45, 5.0, -.1), .48, .1), 'b87a34', .1); S.carve(lambda P: d_cone(P, V(1.0, 3.95, -.58), V(1.38, 4.7, -.38), .25, .05), 'e8a090', k=.05)
    seg(S, curva([(-.95, 3.95, -.2), (-1.45, 4.55, -.2), (-1.85, 4.2, -.5), (-1.95, 3.7, -.7)], 4), .42, .16, 'b87a34', k=.08)  # orelha caída
    p, n = Fz(S, -.5, 3.3); S.paint(lambda P, p=p: d_ell(P, p, V(.62, .66, .5)), 'b87a34', soft=.05); rosto(S, 3.28, .55, .98, '7a4a1e', browUp=.05); bochecha(S, 2.72, 1.0, .4)
    S.carve(lambda P: d_ell(P, V(0, 2.32, -1.75), V(.42, .16, .4)), '7a2434', k=.04); S.ell((.08, 2.12, -1.78), (.2, .32, .12), 'ff7e90', k=.04); S.paint(lambda P: np.maximum(np.abs(P[:, 0] - .08) - .02, np.linalg.norm(P - V(.08, 2.1, -1.88), axis=1) - .3), 'd84a66')
    S.torus((0, 2.12, .0), .98, .16, 'd8343c', k=.04, R=rotm(rx=.25)); cone(S, (0, 2.1, -.95), (.1, 1.35, -1.12), .42, 'd8343c', rb=.06, k=.04)
    for x, y in ((-.2, 1.95), (.15, 1.8), (.02, 1.6), (.35, 2.02), (-.5, 2.1), (.7, 2.15)): S.paint(lambda P, x=x, y=y: np.maximum(np.hypot(P[:, 0] - x, P[:, 1] - y) - .06, P[:, 2] + .7), 'ffffff')
    seg(S, [(.75, 4.05, -.75), (.95, 3.9, -.95)], .05, .05, 'f0e0c0', k=.0) if False else None
    T = Sculpt('caramelo__Tail'); seg(T, curva([(0, 1.9, 1.7), (.05, 2.7, 2.2), (.1, 3.35, 1.9), (.1, 3.3, 1.45)]), .25, .2, f, k=.05); T.ell((.1, 3.25, 1.4), (.23, .23, .23), b, k=.06); return {'body': S, 'Tail': T}

@reg
def calango():  # calango de varal: rabo preso no pregador
    S = Sculpt('calango'); f = '6fb03a'; b = 'f2e48a'; e = '2f7a5a'
    S.ell((0, 1.7, .2), (.95, 1.25, .95), f, k=0); S.ell((0, 1.6, -.25), (.7, 1.05, .7), b, k=.12); S.ell((0, 3.35, -.3), (1.25, .95, 1.1), f, k=.25); S.ell((0, 3.1, -1.05), (.95, .6, .75), f, k=.2); S.paint(lambda P: np.maximum(3.0 + .12 * np.sin(P[:, 0] * 3) * -1 - P[:, 1], np.maximum(P[:, 2] + .3, 2.6 - P[:, 1])) * -1 - 9, b) if False else None
    for sx in (1, -1):
        S.ell((sx * .78, 3.85, -.5), (.52, .5, .5), f, k=.1); p, n = Fz(S, -sx * .8, 3.88); olho(S, p, n, .82, sx=sx, iris='ff9a1e')
        seg(S, curva([(sx * .8, 2.2, 0), (sx * 1.45, 1.9, -.35), (sx * 1.35, 2.45, -.85)], 4), .22, .17, f, k=.08); [seg(S, [(sx * 1.35, 2.45, -.85), (sx * 1.35 + q * .2, 2.72 - abs(q) * .06, -1.0)], .09, .1, b, k=.02) for q in (-1, 0, 1)]
        S.ell((sx * .85, .7, .35), (.42, .6, .55), f, k=.12); [seg(S, [(sx * .85, .2, .0), (sx * .85 + q * .28, .12, -.6 + abs(q) * .1)], .15, .11, b, k=.04) for q in (-1, 0, 1)]
    p, n = Fz(S, 0, 2.98); smile(S, p, n, 1.1, .16, .05); [S.paint(lambda P, c=Fz(S, x, 3.32)[0]: np.linalg.norm(P - c, axis=1) - .05, '3a5a1e') for x in (.16, -.16)]
    for i in range(7): z = -.2 + i * .0; y = 4.32 - i * .42; cone(S, (0, y - .1, -.15 + .13 * i + (.35 if i > 1 else 0)), (0, y + .28, .25 + .14 * i + (.35 if i > 1 else 0)), .19, 'ffb52e', k=.05)
    r = np.random.default_rng(3)
    for i in range(26): c = V(r.uniform(-1, 1), r.uniform(.8, 4.2), r.uniform(.1, 1.2)); c = c - S.normal(c[None])[0] * S.sdf(c[None])[0]; S.paint(lambda P, c=c, q=r.uniform(.07, .15): np.linalg.norm(P - c, axis=1) - q, e)
    T = Sculpt('calango__Tail'); pts = curva([(0, .95, .9), (0, .5, 1.8), (.3, .6, 2.7), (.5, 1.5, 3.2), (.35, 2.5, 3.1)]); seg(T, pts, .5, .1, f, k=.03); [T.paint(lambda P, q=q: np.maximum(np.linalg.norm(P - q, axis=1) - .5, np.abs((P - q) @ (V(0, .4, .9))) - .1), e) for q in pts[3:-2:3]]
    for s in (1, -1): T.rbox((.36, 2.45, 3.1 + s * .15), (.14, .55, .1), .05, 'e8b26a', k=.0, R=rotm(rx=s * .1))
    T.torus((.36, 2.45, 3.1), .16, .045, 'b8bcc6', k=.0, R=rotm(rz=np.pi / 2)); return {'body': S, 'Tail': T}

@reg
def sagui():  # sagui gatuno com a banana debaixo do braço
    S = Sculpt('sagui'); f = '8a7a6a'; e = '4a3e3a'
    S.ell((0, 1.5, .15), (.92, 1.05, .85), f, k=0); S.ell((0, 1.45, -.35), (.6, .75, .5), 'c8b8a0', k=.12); S.ell((0, 3.15, -.1), (1.3, 1.15, 1.05), e, k=.2); S.ell((0, 3.0, -.7), (.95, .82, .55), 'd8b89a', k=.12); S.ell((0, 2.7, -1.12), (.42, .32, .25), 'e8d0b4', k=.1)
    p, n = Fz(S, 0, 3.92); S.paint(lambda P, p=p: d_ell(P, p, V(.3, .22, .4)), 'ffffff', soft=.04)
    for sx in (1, -1):
        for i in range(13): a = -1.0 + i * .19; L = 1.05 + .25 * np.sin(i * 2.3); c = V(sx * 1.15, 3.35, -.05); cone(S, c, c + V(sx * np.cos(a) * L, np.sin(a) * L + .12, .12 * np.sin(i * 1.7)), .2, 'fffdf6', k=.05)
        S.ell((sx * .66, .55, .1), (.4, .5, .5), f, k=.1); S.ell((sx * .68, .18, -.35), (.28, .18, .45), e, k=.06)
    rosto(S, 3.12, .46, .9, 'c87a1e', browUp=.0); p, n = Fz(S, 0, 2.82); S.ell(tuple(p), (.12, .08, .08), '3a2420', k=.02); p, n = Fz(S, .06, 2.58); smile(S, p, n, .5, .1, .045); bochecha(S, 2.72, .72, .3)
    seg(S, curva([(-.75, 2.1, 0), (-1.3, 1.7, -.4), (-.85, 1.55, -.95)], 4), .2, .17, f, k=.08); S.ell((-.75, 1.55, -1.0), (.2, .19, .18), e, k=.05); seg(S, curva([(.75, 2.1, 0), (1.35, 2.3, -.4), (1.0, 2.9, -.95)], 4), .2, .17, f, k=.08); S.ell((.92, 3.0, -1.0), (.17, .3, .14), e, k=.05, R=rotm(rz=.5))
    b = curva([(-1.75, 1.3, -.75), (-1.25, .95, -1.2), (-.4, 1.0, -1.35), (.2, 1.5, -1.25)], 5); [S.cap(b[i], b[i + 1], .13 + .24 * np.sin(np.pi * (i + .3) / len(b)), 'ffd22e', rb=.13 + .24 * np.sin(np.pi * (i + 1.3) / len(b)), k=.03) for i in range(len(b) - 1)]
    S.cap(b[-1], b[-1] + V(.12, .22, 0), .1, '7a5a1e', k=.03); S.ell(tuple(b[0]), (.12, .12, .12), '5a3a1a', k=.02); S.paint(lambda P: d_ell(P, V(-.95, 1.02, -1.62), V(.2, .15, .2)), '3f7fd8'); S.paint(lambda P: d_ell(P, V(-.95, 1.02, -1.62), V(.12, .08, .2)), 'ffffff')
    T = Sculpt('sagui__Tail'); pts = curva([(0, .9, .85), (.1, .7, 1.7), (.1, 1.7, 2.35), (0, 3.0, 2.2), (0, 3.7, 1.7), (0, 3.4, 1.35)]); seg(T, pts, .24, .26, 'e8e0d0', k=.05)
    for i in range(1, len(pts), 2): T.paint(lambda P, q=pts[i], d=(lambda v: v / np.linalg.norm(v))(pts[min(i + 1, len(pts) - 1)] - pts[i - 1]): np.maximum(np.abs((P - q) @ d) - .13, np.linalg.norm(P - q, axis=1) - .5), e)
    return {'body': S, 'Tail': T}

@reg
def joaninha():  # as pintas são uma peça de dominó
    S = Sculpt('joaninha'); r_ = 'e23b34'
    S.ell((0, 1.95, .35), (1.85, 1.65, 1.8), r_, k=0); S.carve(lambda P: P[:, 1] - .55, '2a2028', k=.15); S.ell((0, .75, .35), (1.55, .45, 1.5), '2a2028', k=.08); S.ell((0, 2.0, -1.35), (1.3, 1.15, .85), '2a2430', k=.1)
    S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .05, np.maximum(-P[:, 2] - .75, 1.0 - P[:, 1])), '2a2028'); S.paint(lambda P: np.maximum(np.abs(P[:, 2] - .55) - .05, np.maximum(P[:, 1] * -1 + 1.0, 0 * P[:, 0] - 1)), '2a2028')
    D5 = [(-.42, -.42), (.42, -.42), (0, 0), (-.42, .42), (.42, .42)]; D3 = [(-.42, -.42), (0, 0), (.42, .42)]; D2 = [(-.35, .35), (.35, -.35)]; D6 = [(x, z) for x in (-.36, .36) for z in (-.48, 0, .48)]
    for cx, cz, D in ((-.88, -.1, D5), (.88, -.1, D3), (-.88, 1.3, D2), (.88, 1.3, D6)):
        for x, z in D: X = cx + x * .78; Z = cz + z * .78; y = S_y(S, X, Z); S.paint(lambda P, c=V(X, y, Z): np.linalg.norm(P - c, axis=1) - .165, 'fff8ec')
    for sx in (1, -1):
        p, n = Fz(S, -sx * .52, 2.2); S.paint(lambda P, p=p: d_ell(P, p, V(.5, .56, .4)), 'fff8ec'); olho(S, p, n, .82, sx=sx, iris='3a8a4a'); seg(S, curva([(sx * .4, 2.95, -1.5), (sx * .7, 3.6, -1.75), (sx * 1.1, 3.75, -1.95)], 4), .07, .06, '2a2028', k=.02); S.ell((sx * 1.15, 3.76, -1.98), (.17, .17, .17), 'ffd23a', k=.02)
        for z in (-.5, .45, 1.35): seg(S, curva([(sx * 1.35, .75, z), (sx * 1.85, .65, z - .1), (sx * 1.95, .12, z - .15)], 3), .15, .13, '2a2028', k=.04)
    p, n = Fz(S, 0, 1.62); mouth_open(S, p, n, .5, .26); bochecha(S, 1.75, .92, .34, 'ff6a78'); return S

@reg
def sapo():  # sapo-cururu seresteiro de papo cheio
    S = Sculpt('sapo'); f = '8a7a3a'; b = 'efe0a0'; e = '5a6a2a'
    S.ell((0, 1.6, .25), (1.7, 1.35, 1.45), f, k=0); S.ell((0, 2.45, -.55), (1.75, .95, 1.1), f, k=.25); S.ell((0, 1.4, -.95), (1.2, 1.0, .85), b, k=.12); S.paint(lambda P: np.linalg.norm((P - V(0, 1.4, -1.0)) / V(1, .8, 1), axis=1) - .7, 'fff6d0', soft=.4)
    for sx in (1, -1):
        S.ell((sx * .9, 3.2, -.55), (.62, .58, .58), f, k=.1); p, n = Fz(S, -sx * .92, 3.25); olho(S, p, n, .98, sx=sx, iris='f0b01e', squash=.86); S.paint(lambda P, p=p: np.maximum(d_ell(P, p + V(0, .3, 0), V(.55, .32, .5)), p[1] + .17 - P[:, 1]), e)
        S.ell((sx * 1.35, .85, .75), (.72, .85, .95), f, k=.15); [seg(S, [(sx * 1.35, .22, .2), (sx * 1.35 + q * .42, .12, -.75 + abs(q) * .15)], .17, .15, e, k=.04) for q in (-1, 0, 1)]; seg(S, curva([(sx * 1.25, 1.7, -.8), (sx * 1.65, .95, -1.15), (sx * 1.2, .5, -1.45)], 4), .26, .2, f, k=.08); [seg(S, [(sx * 1.2, .4, -1.45), (sx * 1.2 + q * .26, .12, -1.75 + abs(q) * .1)], .11, .11, e, k=.03) for q in (-1, 0, 1)]
    p, n = Fz(S, 0, 2.5); smile(S, p, n, 2.0, .24, .06); bochecha(S, 2.32, 1.2, .4, 'f09a6a')
    r = np.random.default_rng(4)
    for i in range(30): c = V(r.uniform(-1.6, 1.6), r.uniform(1.4, 3.2), r.uniform(-.2, 1.6)); c = c - S.normal(c[None])[0] * S.sdf(c[None])[0]; q = r.uniform(.1, .22); S.ell(tuple(c), (q, q * .8, q), e, k=.08)
    # viola de cocho nas costas
    c = V(.35, 2.35, 1.75); R = rotm(rz=-.6, rx=-.25); S.add(lambda P: smin(d_ell(P, c, V(.72, .72, .22), R), d_ell(P, c + R @ V(0, .72, 0), V(.52, .52, .2), R), .1), 'c87a34', .0); S.rbox(tuple(c + R @ V(0, 1.75, 0)), (.13, .75, .09), .04, '6a3c1e', k=.02, R=R); S.rbox(tuple(c + R @ V(0, 2.55, 0)), (.2, .22, .08), .04, 'a05a28', k=.02, R=R); [S.ell(tuple(c + R @ V(sx * .24, 2.5, 0)), (.07, .07, .07), 'fff0d0', k=.0) for sx in (1, -1)]
    seg(S, curva([c + R @ V(0, 1.2, -.1), (1.35, 3.0, .3), (1.55, 2.1, -.6), (.6, 1.3, -1.72), (-.8, 1.1, -1.55), (-1.6, 1.4, .1), c + R @ V(-.3, -.6, 0)], 6), .06, .06, 'd8343c', k=.0) if False else None
    return S

@reg
def tatubola():  # a casca é uma bola de meia
    S = Sculpt('tatubola'); f = 'c89a78'; e = '8a5a48'
    S.ell((0, 2.0, .45), (1.65, 1.65, 1.75), 'f2ead8', k=0); S.ell((0, 1.45, -.75), (1.05, 1.0, .8), f, k=.1); S.ell((0, 2.35, -1.35), (.95, .82, .9), f, k=.2); S.cap((0, 2.15, -2.0), (0, 1.95, -2.75), .4, f, rb=.24, k=.15); S.ell((0, 2.0, -2.95), (.2, .17, .15), '3a2420', k=.03)
    # gomos de bola (pentágonos) com costura de meia
    g = (1 + 5 ** .5) / 2; I = np.array([(0, s1, s2 * g) for s1 in (1, -1) for s2 in (1, -1)] + [(s1, s2 * g, 0) for s1 in (1, -1) for s2 in (1, -1)] + [(s2 * g, 0, s1) for s1 in (1, -1) for s2 in (1, -1)], float); I /= np.linalg.norm(I, axis=1)[:, None]; I = I @ rotm(rx=.35, rz=.2).T; c = V(0, 2.0, .45); casc = lambda P: np.abs(d_ell(P, c, V(1.65, 1.65, 1.75))) - .09
    D = lambda P: np.sort(((P - c) / np.linalg.norm(P - c, axis=1)[:, None].clip(.01)) @ I.T, axis=1)[:, ::-1]
    S.paint(lambda P: np.maximum(casc(P), np.abs(D(P)[:, 0] - D(P)[:, 1]) - .022), 'b8a890'); S.paint(lambda P: np.maximum(casc(P), .925 - D(P)[:, 0]), '3a5aa8', soft=.012); S.paint(lambda P: np.maximum(np.maximum(casc(P), np.abs(D(P)[:, 0] - .955) - .008), np.sin(ang(P - c) * 40) * .1), 'ffffff')
    S.paint(lambda P: np.maximum(casc(P), np.linalg.norm(P - V(.95, 3.05, 1.2), axis=1) - .42), 'e8483c'); [S.paint(lambda P, a=a: d_cap(P, V(.95 + np.cos(a) * .4, 3.05 + np.sin(a) * .3, 1.2 - np.cos(a) * .2) , V(.95 + np.cos(a) * .56, 3.05 + np.sin(a) * .42, 1.2 - np.cos(a) * .28), .035), '2a2028') for a in np.arange(8) * TAU / 8]
    for sx in (1, -1):
        S.add(lambda P, sx=sx: d_ell(P, V(sx * .62, 3.35, -.95), V(.3, .62, .2), rotm(rz=-sx * .25)), e, .06); S.carve(lambda P, sx=sx: d_ell(P, V(sx * .62, 3.38, -1.13), V(.17, .42, .12), rotm(rz=-sx * .25)), '8a5238', k=.03); seg(S, [(sx * .75, .85, -.7), (sx * .8, .3, -.95)], .28, .25, f, k=.1); garras(S, (sx * .8, .18, -1.15), 3, .3, .08, 'f6ead0', abre=.17); S.ell((sx * .95, .3, .75), (.36, .3, .55), e, k=.08)
    rosto(S, 2.55, .5, .84, '4a7ad0'); p, n = Fz(S, 0, 1.72); smile(S, p, n, .34, .06, .04); bochecha(S, 2.1, .74, .3)
    T = Sculpt('tatubola__Tail'); seg(T, curva([(0, 1.1, 2.0), (0, .7, 2.7), (.15, .7, 3.3)]), .3, .08, e, k=.03); return {'body': S, 'Tail': T}

@reg
def preguica():  # preguiça que não larga o travesseiro
    S = Sculpt('preguica'); f = '9a8468'; m = 'e8d6b4'; e = '5a4636'
    S.ell((0, 1.65, .3), (1.35, 1.45, 1.2), f, k=0); S.ell((0, 3.6, 0), (1.35, 1.2, 1.1), f, k=.25); pelo(S, (0, 1.9, .4), (1.35, 1.4, 1.2), 46, .6, f, 3, lambda d: d[2] > -.2, cai=1.0, base=.26, ponta='c0a880'); pelo(S, (0, 3.75, .1), (1.3, 1.1, 1.05), 26, .5, f, 5, lambda d: d[1] > .15 and d[2] > -.55, cai=.5, base=.24, ponta='c0a880')
    S.ell((0, 3.5, -.72), (1.08, .88, .5), m, k=.1)
    for sx in (1, -1):
        p, n = Fz(S, -sx * .5, 3.62); S.paint(lambda P, p=p, sx=sx: d_ell(P, p + V(-sx * .16, -.12, 0), V(.55, .3, .5), rotm(rz=sx * .38)), e, soft=.04); olho(S, p, n, .74, sx=sx, iris='6a8a3a', squash=.8); S.paint(lambda P, p=p: np.maximum(d_ell(P, p + V(0, .16, 0), V(.36, .26, .5)), p[1] + .03 - P[:, 1]), 'b89a78')
    p, n = Fz(S, 0, 3.4); S.ell(tuple(p), (.22, .15, .12), '2a1c18', k=.03); p, n = Fz(S, 0, 3.02); smile(S, p, n, .85, .14, .05); bochecha(S, 3.08, .8, .3)
    # travesseiro de retalho abraçado
    c = V(0, 1.6, -1.25); R = rotm(rz=.16, rx=-.1)
    def trav(P): q = np.abs((P - c) @ R); return (((q[:, 0] / 1.25) ** 3.2 + (q[:, 1] / .85) ** 3.2) ** (1 / 3.2) - 1) * .7 * .5 + np.maximum(q[:, 2] - .42 * np.sqrt(np.clip(1 - (q[:, 0] / 1.3) ** 4, 0, 1) * np.clip(1 - (q[:, 1] / .9) ** 4, 0, 1)), 0)
    S.add(trav, 'f4efe2', .03); cs = ['7ab8e0', 'f2a8b8', 'ffe08a', 'a8d890']
    for i in range(-3, 4):
        for j in range(-2, 3): S.paint(lambda P, i=i, j=j: np.maximum(np.maximum(np.abs(((P - c) @ R)[:, 0] - i * .42) - .19, np.abs(((P - c) @ R)[:, 1] - j * .42) - .19), trav(P) - .04), cs[(i * 2 + j) % 4])
    for sx in (1, -1): seg(S, curva([(sx * 1.15, 2.6, -.1), (sx * 1.75, 1.8, -.8), (sx * .75, 1.55 - sx * .2, -1.75)], 5), .36, .28, f, k=.08); garras(S, (sx * .62, 1.5 - sx * .2, -1.85), 3, .42, .09, 'f0e4c4', d=(-sx * .85, -.3, -.12), abre=.0) if False else [seg(S, curva([(sx * .75, 1.55 - sx * .2 + q * .16, -1.85), (sx * .4, 1.52 - sx * .2 + q * .16, -1.98), (sx * .15, 1.45 - sx * .2 + q * .16, -1.85)], 3), .1, .04, 'f0e4c4', k=.02) for q in (-1, 0, 1)]; S.ell((sx * .9, .45, -.3), (.5, .45, .75), f, k=.12); [seg(S, [(sx * .9 + q * .17, .32, -.95), (sx * .9 + q * .19, .1, -1.35)], .1, .04, 'f0e4c4', k=.02) for q in (-1, 0, 1)]
    for x, y, z in ((.6, 4.72, .1), (.35, 4.85, .3), (.75, 4.6, .35)): S.ell((x, y, z), (.24, .12, .2), '8ab84a', k=.04)
    return S

@reg
def queroquero():  # quero-quero juiz de pelada
    S = Sculpt('queroquero'); f = 'a89a8a'; p0 = '26222c'
    S.ell((0, 2.35, .3), (1.25, 1.25, 1.45), f, k=0); S.ell((0, 1.9, -.3), (1.0, .85, .95), 'ffffff', k=.15); S.ell((0, 2.85, -.65), (.95, .75, .75), p0, k=.2); S.ell((0, 4.05, -.55), (1.05, .98, .98), f, k=.2)
    p, n = Fz(S, 0, 3.6); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] * .8, (P[:, 1] - 3.85) * 1.0) - .62, P[:, 2] + .7), p0); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) - .2, P[:, 2]), 3.6 - P[:, 1]), p0); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) - .28, P[:, 1] - 3.7), P[:, 2] + .1), p0)
    for sx in (1, -1):
        p, n = Fz(S, -sx * .52, 4.15); S.paint(lambda P, p=p: d_ell(P, p, V(.46, .5, .4)), 'e23b4a'); olho(S, p, n, .8, sx=sx, iris='ffd23a', brow=.6, browUp=-.1)
        seg(S, [(sx * .45, 1.3, .3), (sx * .5, .75, .45), (sx * .5, .25, .2)], .13, .11, 'd84a5a', k=.03); [seg(S, [(sx * .5, .15, .2), (sx * .5 + q * .32, .1, -.35 + abs(q) * .12)], .11, .09, 'd84a5a', k=.03) for q in (-1, 0, 1)]
        S.cap((sx * 1.15, 2.95, -.45), (sx * 1.5, 3.2, -.85), .12, 'ff8a4a', rb=.03, k=.03)  # esporão
    seg(S, curva([(0, 4.55, .3), (0, 5.0, .95), (0, 5.45, 1.35), (0, 5.95, 1.35)], 4), .13, .04, p0, k=.05); seg(S, curva([(0, 4.5, .35), (0, 4.8, 1.05), (0, 5.05, 1.6)], 4), .12, .04, p0, k=.05)
    cone(S, (0, 3.92, -1.35), (0, 3.78, -2.2), .26, 'e8586a', rb=.05, k=.04); S.paint(lambda P: np.maximum(P[:, 2] + 1.95, np.abs(P[:, 0]) - .4), '2a2028', soft=.1)
    # apito no cordão e o cartão vermelho na asa
    S.torus((0, 3.15, -.42), .98, .06, 'ffd23a', k=.0, R=rotm(rx=.35)); S.cyl((0, 2.62, -1.6), .25, .26, 'ffd23a', rad=.06, k=.0, R=rotm(rz=np.pi / 2)); S.rbox((0, 2.8, -1.85), (.11, .09, .28), .03, 'ffd23a', k=.03); S.carve(lambda P: d_rbox(P, V(0, 2.88, -1.62), V(.08, .1, .07), .01), '7a5a10', k=.01)
    def asa(W, s):
        for i in range(5): t = i / 4; W.cap((s * 1.1, 2.95 - t * .3, -.1 + t * .5), (s * (1.55 - t * .25), 1.75 + t * .1, .9 + t * .75), .3, ['8a7a88', 'ffffff', p0, 'ffffff', p0][i], rb=.16, k=.05)
        W.ell((s * 1.25, 2.85, .1), (.28, .5, .6), '7a6a78', k=.1)
        if s < 0: W.ell((s * 1.55, 2.2, -.35), (.2, .2, .45), '8a7a88', k=.1); W.rbox((s * 1.6, 2.75, -.85), (.05, .45, .33), .04, 'e8262e', k=.0)
    L, R = mirror(asa, 'queroquero__WingL'); return {'body': S, 'WingL': L, 'WingR': R}

@reg
def maritaca():  # maritaca fofoqueira de bobes no cabelo
    S = Sculpt('maritaca'); f = '4fae4a'; e = '2f7f4a'
    S.ell((0, 2.0, .15), (1.2, 1.5, 1.1), f, k=0); S.ell((0, 1.8, -.4), (.88, 1.1, .75), 'a8d860', k=.12); S.ell((0, 3.75, -.15), (1.32, 1.15, 1.12), f, k=.25); S.paint(lambda P: d_ell(P, V(0, 3.55, -1.1), V(1.1, .72, .5)), 'ffe27a', soft=.25)
    rosto(S, 3.85, .58, .98, 'e0641e', browUp=.12); seg(S, curva([(0, 3.72, -1.15), (0, 3.62, -1.72), (0, 3.2, -1.85), (0, 2.95, -1.62)], 4), .4, .07, 'f0e0c0', k=.05); S.ell((0, 3.08, -1.35), (.26, .2, .28), '4a3a40', k=.04); S.ell((0, 3.3, -1.42), (.18, .09, .26), 'ff7e90', k=.02); bochecha(S, 3.42, .98, .42, 'ff7a6a')
    for x, y, z, c in ((0, 4.95, -.35, 'ff7eb0'), (-.68, 4.72, -.3, '7ac8f0'), (.68, 4.72, -.3, '7ac8f0'), (0, 4.95, .35, 'ffd23a'), (-.68, 4.68, .38, 'ff7eb0'), (.68, 4.68, .38, 'ffd23a')):
        S.cyl((x, y, z), .27, .62, c, rad=.06, k=.0, R=rotm(rz=np.pi / 2 + x * -.35)); S.paint(lambda P, x=x, y=y, z=z: np.maximum(np.linalg.norm(P - V(x, y, z), axis=1) - .45, np.maximum(np.sin(P[:, 0] * 22), np.sin(np.arctan2(P[:, 1] - y, P[:, 2] - z) * 7)) * .1 - .06), 'ffffff', soft=.0) if False else None; S.torus((x - .2, y - .2 * np.sign(x) * abs(x) * .0, z), .28, .04, 'ffffff', k=.0, R=rotm(rz=np.pi / 2)); S.torus((x + .2, y, z), .28, .04, 'ffffff', k=.0, R=rotm(rz=np.pi / 2)); S.ell((x, y - .3, z), (.3, .2, .3), e, k=.05)
    for sx in (1, -1): seg(S, [(sx * .45, .75, -.1), (sx * .5, .3, -.15)], .22, .18, 'b0a098', k=.06); [seg(S, [(sx * .5, .18, -.2), (sx * .5 + q * .2, .1, -.65)], .13, .1, 'b0a098', k=.03) for q in (-.8, .8)]
    seg(S, curva([(0, 1.1, .8), (0, .55, 1.5), (0, .3, 2.2)], 4), .4, .16, e, k=.06); S.paint(lambda P: np.maximum(1.7 - P[:, 2], 0 * P[:, 0] - 1), 'e8483c', soft=.2)
    S.torus((0, 2.7, -.1), .98, .11, 'ffffff', k=.02); [S.ell((np.cos(a) * 1.0, 2.68, -.1 + np.sin(a) * .98), (.14, .14, .14), 'fff6ea', k=.01) for a in np.arange(18) * TAU / 18]
    def asa(W, s):
        for i in range(5): t = i / 4; W.cap((s * 1.05, 2.75 - t * .25, -.05 + t * .3), (s * (1.75 - t * .3), 1.35 + t * .15, .35 + t * .65), .3, [f, e, '3a8ad0', 'e8483c', '3a8ad0'][i], rb=.15, k=.05)
        W.ell((s * 1.2, 2.6, .05), (.3, .5, .5), f, k=.1)
    L, R = mirror(asa, 'maritaca__WingL'); return {'body': S, 'WingL': L, 'WingR': R}

@reg
def tamandua():  # tamanduá-bandeira de cachecol comprido
    S = Sculpt('tamandua'); f = '8a7a74'; p0 = '2a242a'; b = 'f0e6d6'
    S.ell((0, 2.0, .55), (1.25, 1.3, 1.65), f, k=0); S.ell((0, 2.85, -.95), (1.0, .92, .95), f, k=.3); seg(S, curva([(0, 2.8, -1.5), (0, 2.75, -2.5), (0, 2.35, -3.4), (0, 1.75, -3.9)], 5), .62, .2, f, k=.12); S.ell((0, 1.7, -3.98), (.17, .14, .12), p0, k=.03); seg(S, curva([(0, 1.6, -4.0), (0, 1.15, -4.2), (.1, .85, -4.0), (.05, .8, -3.7)], 4), .06, .05, 'ff6a80', k=.01)
    fa = lambda P, o=0., w=.3: np.maximum(np.abs((P[:, 1] - 2.55) - (P[:, 2] - .1) * .62 - o) - w, P[:, 2] - 1.35); S.paint(lambda P: np.maximum(fa(P, 0, .46), P[:, 2] * -1 - 1.0), b); S.paint(lambda P: np.maximum(fa(P, 0, .28), P[:, 2] * -1 - .85), p0)
    for sx in (1, -1):
        S.ell((sx * .78, 3.55, -.65), (.26, .3, .16), f, k=.06); seg(S, curva([(sx * .85, 1.6, -.35), (sx * .95, .9, -.45), (sx * .9, .35, -.7)], 4), .44, .4, b, k=.1); S.paint(lambda P, sx=sx: np.maximum(d_cap(P, V(sx * .9, .62, -.6), V(sx * .9, .5, -.6), .55), np.abs(P[:, 1] - .72) - .12), p0); garras(S, (sx * .9, .25, -1.05), 3, .5, .12, '3a3034', abre=.24); S.ell((sx * .95, .85, 1.35), (.55, .85, .75), p0, k=.15); S.ell((sx * .98, .25, 1.0), (.42, .25, .62), p0, k=.08)
        p, n = Fz(S, -sx * .62, 3.05); olho(S, p, n, .72, sx=sx, iris='7a4a2a')
    for sx in (1, -1): S.paint(lambda P, sx=sx: d_ell(P, V(sx * .45, 2.55, -1.95), V(.3, .16, .35)), 'ff9aa0', soft=.06)
    S.torus((0, 2.3, -.6), .98, .27, 'd8343c', k=.05, R=rotm(rx=.95)); c0 = curva([(.55, 2.1, -1.35), (.8, 1.5, -1.7), (.7, .85, -1.75)], 4); [S.add(lambda P, a=a, b_=b_: d_cap(P * [1, 1, 1.0], a, b_, .24), 'd8343c', .03) for a, b_ in zip(c0, c0[1:])]
    S.paint(lambda P: np.maximum(np.abs(((ang(P - V(0, 0, -.6)) * 2.2) % 1) - .5) - .18, np.abs(d_torus(P, V(0, 2.3, -.6), .98, .27, rotm(rx=.95))) - .06), 'ffe9c0'); [S.paint(lambda P, y=y: np.maximum(np.abs(P[:, 1] - y) - .07, np.minimum(np.hypot(P[:, 0] - .75, P[:, 2] + 1.7) - .34, 9)), 'ffe9c0') for y in (1.65, 1.35, 1.05)]
    T = Sculpt('tamandua__Tail'); seg(T, curva([(0, 2.0, 2.0), (0, 2.6, 2.7), (0, 2.8, 3.5)]), .5, .35, p0, k=.08)
    for i in range(34): t = i / 33; q = V(.0, 2.1 + .85 * np.sin(t * 1.5), 2.2 + 1.6 * t); s = (-1) ** i; cone(T, q, q + V(s * (.55 + .2 * np.sin(i)), -.9 - .35 * np.sin(i * 1.7), .65 + .2 * np.cos(i * 2.1)), .3, ['4a3e40', '3a3034', '6a5a58'][i % 3], k=.05); cone(T, q, q + V(s * .35, .45, .8), .26, '3a3034', k=.05)
    return {'body': S, 'Tail': T}

@reg
def arara():  # arara-azul rainha de bateria, costeiro de pluma
    S = Sculpt('arara'); f = '2a4fc0'; g = 'f0b83a'; e = '1c3590'
    S.ell((0, 2.3, .1), (1.15, 1.6, 1.05), f, k=0); S.ell((0, 4.15, -.2), (1.25, 1.15, 1.1), f, k=.3)
    for sx in (1, -1):
        p, n = Fz(S, -sx * .58, 4.25); S.paint(lambda P, p=p: d_ell(P, p, V(.54, .58, .5)), 'ffd23a'); S.olhos = getattr(S, 'olhos', []) + [(p, n, .84, .85)]; eye(S, p, n, .84, sx=sx, iris='3a7af0', squash=.85, brow=.35, browUp=.0); S.paint(lambda P, p=p: np.maximum(d_ell(P, p + V(0, .24, 0), V(.5, .3, .5)), p[1] + .16 - P[:, 1]), 'e23b8a')
        seg(S, [(sx * .5, 1.0, -.1), (sx * .55, .35, -.2)], .24, .2, '4a4a58', k=.06); [seg(S, [(sx * .55, .2, -.25), (sx * .55 + q * .22, .1, -.8)], .14, .1, '4a4a58', k=.03) for q in (-.9, .9)]
    seg(S, curva([(0, 4.2, -1.15), (0, 4.15, -1.85), (0, 3.65, -2.1), (0, 3.2, -1.82)], 5), .5, .07, '26222c', k=.05); S.ell((0, 3.42, -1.4), (.32, .24, .32), '26222c', k=.05); S.paint(lambda P: np.maximum(np.hypot(np.abs(P[:, 0]) - .5, P[:, 1] - 3.62) - .22, P[:, 2] + .75), 'ffd23a')
    # coroa e costeiro
    S.torus((0, 4.95, -.3), .82, .16, g, k=.03, R=rotm(rx=-.2))
    for i in range(7): a = (i - 3) / 3 * .95; b0 = V(np.sin(a) * .85, 5.05, -.3 - np.cos(a) * .35 + .3); h = 1.35 - .12 * abs(i - 3); S.add(lambda P, b0=b0, a=a, h=h: d_ell(P, b0 + V(np.sin(a) * h * .5, h * .5 * np.cos(a) + .1, .1), V(.2, h * .55, .11), rotm(rz=-a)), ['e23b8a', 'ff9a2e', '2ec4b0'][i % 3], .03); S.ell(tuple(b0 + V(np.sin(a) * h * .92, h * .92 * np.cos(a) + .1, .02)), (.13, .13, .1), 'fff6c0', k=.02)
    p, n = Fz(S, 0, 4.98); S.ell(tuple(p), (.19, .24, .12), 'ff4a6a', k=.02)
    for i in range(15):
        a = (i - 7) / 7 * 1.75; L = 3.2 - .28 * abs(i - 7) * .6; b0 = V(np.sin(a) * .5, 3.0, .75); d = V(np.sin(a), np.cos(a), .22); d /= np.linalg.norm(d); R = np.stack([np.cross(d, V(0, 0, 1)) / np.linalg.norm(np.cross(d, V(0, 0, 1))), d, np.cross(np.cross(d, V(0, 0, 1)), d)], 1); c = b0 + d * (L * .58 + .5); cc = ['e23b8a', 'ff9a2e', 'ffd23a', '2ec4b0', '7a4ae0'][i % 5]
        S.add(lambda P, c=c, R=R, L=L: d_ell(P, c, V(.34, L * .52, .1), R), cc, .02); o = c + d * L * .36; S.paint(lambda P, o=o: np.linalg.norm(P - o, axis=1) - .22, 'fff6d0'); S.paint(lambda P, o=o: np.linalg.norm(P - o, axis=1) - .13, '2a2a6a'); S.cap(b0, b0 + d * .8, .06, g, k=.02)
    S.torus((0, 3.1, 0), .98, .15, g, k=.03); [S.ell((np.sin(a) * 1.02, 3.02 - .1 * np.cos(a), -np.cos(a) * .98), (.14, .17, .12), ['ff4a6a', '2ec4b0'][i % 2], k=.01) for i, a in enumerate(np.linspace(-1.3, 1.3, 9))]
    S.torus((0, 1.45, .05), .98, .15, g, k=.03); [cone(S, (np.sin(a) * 1.0, 1.38, .05 - np.cos(a) * .95), (np.sin(a) * 1.12, .85, .05 - np.cos(a) * 1.05), .16, ['e23b8a', 'ffd23a'][i % 2], k=.02) for i, a in enumerate(np.linspace(-1.6, 1.6, 11))]
    seg(S, curva([(0, 1.0, .8), (0, .5, 1.5), (0, .35, 2.6)], 4), .36, .1, e, k=.06)
    def asa(W, s):
        for i in range(6): t = i / 5; W.cap((s * 1.0, 3.0 - t * .3, -.05 + t * .3), (s * (2.1 - t * .5), 1.35 + t * .1 + .5 * (1 - t), .25 + t * .7), .28, [f, '3a6ae0', e][i % 3], rb=.13, k=.05); W.paint(lambda P, t=t: np.linalg.norm(P - V(s * (2.1 - t * .5), 1.35 + t * .1 + .5 * (1 - t), .25 + t * .7), axis=1) - .24, g, soft=.06)
        W.ell((s * 1.12, 2.85, .0), (.3, .5, .48), f, k=.1); W.torus((s * 1.35, 2.5, .05), .34, .1, g, k=.02, R=rotm(rz=s * .9))
    L, R = mirror(asa, 'arara__WingL'); return {'body': S, 'WingL': L, 'WingR': R}

@reg
def loboguara():  # lobo-guará: perna de pau e a noite na meia
    S = Sculpt('loboguara'); f = 'd8602a'; p0 = '241c24'; b = 'fff0dc'
    S.ell((0, 3.35, .75), (.95, .95, 1.55), f, k=0); S.ell((0, 3.85, -.45), (.75, .9, .75), f, k=.3); S.ell((0, 5.05, -.95), (1.15, .98, .98), f, k=.3); S.cap((0, 4.8, -1.55), (0, 4.6, -2.45), .5, f, rb=.27, k=.18); S.ell((0, 4.72, -2.72), (.2, .16, .15), '1a1016', k=.03)
    S.paint(lambda P: np.maximum(d_ell(P, V(0, 4.42, -1.6), V(.75, .42, 1.3)), P[:, 1] - 4.72), b, soft=.05); S.paint(lambda P: np.maximum(d_ell(P, V(0, 3.75, -1.1), V(.55, .75, .5)), 0 * P[:, 0] - 1), b, soft=.06); S.paint(lambda P: np.maximum(d_ell(P, V(0, 4.62, -2.55), V(.34, .4, .42)), -9), p0, soft=.08)
    for sx in (1, -1):
        S.add(lambda P, sx=sx: d_ell(P, V(sx * .92, 6.35, -.7), V(.46, 1.0, .22), rotm(rz=-sx * .32)), f, .12); S.carve(lambda P, sx=sx: d_ell(P, V(sx * .94, 6.35, -.92), V(.28, .74, .16), rotm(rz=-sx * .32)), b, k=.05); S.paint(lambda P, sx=sx: np.linalg.norm(P - V(sx * 1.25, 7.2, -.6), axis=1) - .4, p0, soft=.15)
        for z, x in ((-.35, .48), (1.75, .55)): pts = curva([(sx * x, 3.0, z), (sx * (x + .06), 1.7, z + (.12 if z < 0 else .3)), (sx * (x + .06), .4, z)], 5); seg(S, pts, .38, .17, f, k=.1); S.paint(lambda P, z=z, x=x, sx=sx: np.maximum(np.hypot(P[:, 0] - sx * (x + .05), P[:, 2] - z - .1) - .75, P[:, 1] - 2.25), p0, soft=.12); S.ell((sx * (x + .06), .18, z - .14), (.27, .18, .4), p0, k=.06)
        p, n = Fz(S, -sx * .52, 5.2); brasa(S, p, n, .82, 'ffb01e', sx, .22, fundo='4a1c14', corte=.16, miolo='fff0b0')
    # crina preta arrepiada
    for i in range(16): t = i / 15; q = V(0, 5.75 - 1.65 * t, -.35 + 1.5 * t); [cone(S, q, q + V(s * .16, .75 - .25 * t, .28), .24, p0, k=.04) for s in (1, -1)]
    for i, (y, z) in enumerate(((2.0, -.35), (1.45, -.32), (.95, -.36), (1.9, 1.95), (1.3, 1.98), (.85, 1.85))): [S.paint(lambda P, c=surface_point(S, (sx * (.54 + (.07 if z > 1 else 0)) + .02 * i, y, z - 2 if z < 1 else z - 1.2), (0, 0, 1))[0]: np.linalg.norm(P - c, axis=1) - .07, 'cfe0ff') for sx in (1, -1)]
    S.ell((.0, 4.18, -2.45), (.34, .32, .32), 'a8c84a', k=.02); S.cap((0, 4.45, -2.45), (.05, 4.6, -2.4), .05, '5a7a2a', k=.02); [S.ell((np.cos(a) * .15, 4.48, -2.45 + np.sin(a) * .15), (.13, .05, .07), '5a7a2a', k=.02) for a in np.arange(5) * TAU / 5]  # lobeira na boca
    T = Sculpt('loboguara__Tail'); seg(T, curva([(0, 3.5, 2.1), (.1, 3.0, 2.8), (.2, 2.4, 3.2)]), .3, .42, f, k=.08); T.ell((.22, 2.1, 3.3), (.38, .5, .38), b, k=.12); pelo(T, (.2, 2.4, 3.15), (.38, .6, .38), 16, .4, b, 2, cai=.9, base=.18); return {'body': S, 'Tail': T}

if __name__ == '__main__':
    for nm in sys.argv[1:]: salva(nm)

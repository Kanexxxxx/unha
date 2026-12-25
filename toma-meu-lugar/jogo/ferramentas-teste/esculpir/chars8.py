# Leva 7 — coisas de casa que viraram bicho. Uso: python3 chars8.py nomes...
from base4 import *
from chars5 import rosto, bochecha
from chars6 import pele
from chars7 import novo as novo_, em, labio  # tinta nítida: cada peça marcada só recebe a própria tinta
C = {}  # registro só desta leva: o do base4 traz as versões velhas de sapo, calango, boiuna…
def reg(f): C[f.__name__] = f; return f
MAT = dict(  # de que é feito cada pedaço: capa é vinil, caixa é madeira, corneta é latão; só pele é pele
    ourico=('pelo', 'e8c48a:madeira 7a4726:madeira f6deb0:madeira d8a462:madeira 7fae3a:fruta d8362e:pano ffffff:pano f2c84a:massa 3a2024:liso'),
    anta=('couro', 'f2b63a:metal 2a7f7c:liso 6a4028:pedra 4fa83a:fruta 66c04a:fruta ff6f91:pano ffd23f:pano ff8a3a:pano c79aff:pano fff6e4:pano fff0b0:pano e0702a:pano'),
    jabuti=('couro', '8a4526:madeira 6a2f1c:madeira 5a2a18:madeira c9a24a:pano e8b43a:liso ff7a2e:liso ffc23a:liso e8b84a:metal d8362e:metal 1b1a22:liso e6e0d0:metal f6ecd0:liso'),
    arraia=('liso', ''), siri=('liso', 'c4d0d4:metal 6a7a84:metal e4ecee:metal 93a4ac:metal'),
    coruja=('pena', '1f1d2c:liso f0a02e:liso ffffff:liso f8f4ea:liso'),
    peixeboi=('couro', 'ffc92e:liso e09a12:liso d8362e:liso 58b0e0:liso fbf8ee:pano'),
    boifitas=('pelo', 'ef3f4a:pano ffc92e:pano 28b48a:pano ff7ab8:pano 3a8af0:pano ff8a2e:pano ffcf4a:pano f4b8a0:liso f8f0dc:liso fff4d0:pano dff4ff:liso'))
def novo(id):
    S = novo_(id); m, t = MAT[id.split('__')[0]]; S.mat = m; S.mats = [tuple(q.split(':')) for q in t.split()]; return S
Sc = novo
def lr(sx): return 'L' if sx > 0 else 'R'
def tronco(P, a, b, ra, rb, rad=.03):  # tronco de cone de ponta chata (crivo, balde, copo)
    h = np.linalg.norm(b - a); u = (b - a) / h; z = (P - a) @ u; w = np.linalg.norm(P - a - z[:, None] * u, axis=1); g = ra + (rb - ra) * np.clip(z / h, 0, 1)
    return np.maximum((w - g) * .85, np.maximum(-z, z - h)) - rad

@reg
def ourico():  # ouriço paliteiro: mora no potinho de palito da lanchonete, os espinhos servem azeitona e queijo
    S = Sc('ourico'); f = 'c98a52'; b = 'fbe6c0'; g = '9a5f34'
    S.ell((0, 1.75, .1), (1.35, 1.3, 1.2), g, k=0); S.ell((0, 1.62, -.42), (1.08, 1.06, .86), b, k=.1); S.ell((0, 2.75, -.35), (1.3, 1.12, 1.05), b, k=.22)
    S.ell((0, 3.15, .3), (1.42, 1.12, 1.1), g, k=.14)
    # focinho arrebitado
    S.ell((0, 2.5, -1.35), (.42, .32, .42), 'fff2da', k=.18); S.ell((0, 2.7, -1.72), (.19, .15, .14), '3a2024', k=.03); S.paint(lambda P: np.linalg.norm(P - V(-.06, 2.78, -1.84), axis=1) - .05, 'ffffff')
    rosto(S, 3.08, .55, .92, '2f8a5a', brow=.1, browUp=.02); bochecha(S, 2.5, .86, .3, 'ff9a86')
    labio(S, 2.3, .95)
    for sx in (1, -1):
        S.peca = 'Orelha' + lr(sx)
        S.ell((sx * 1.12, 3.42, -.42), (.24, .25, .13), g, k=.05, R=rotm(rz=-sx * .7)); S.ell((sx * 1.13, 3.4, -.52), (.14, .15, .08), 'f6dc9a', k=.02, R=rotm(rz=-sx * .7))
        S.peca = 'Pe' + lr(sx)
        S.ell((sx * .62, .42, -.25), (.42, .34, .55), f, k=.1); garras(S, (sx * .62, .3, -.72), 3, .14, .07, b, abre=.2)
        S.peca = 'Braco' + lr(sx)
        seg(S, curva([(sx * 1.0, 2.0, -.45), (sx * 1.25, 1.62, -.85), (sx * .72, 1.5, -1.2)], 4), .22, .18, f, k=.08)
    # azeitona preferida entre as mãos
    S.peca = 'Azeitona'
    S.ell((0, 1.5, -1.38), (.36, .32, .32), '7fae3a', k=.0); S.ell((0, 1.5, -1.68), (.13, .13, .08), 'd8362e', k=.02); S.paint(lambda P: np.linalg.norm(P - V(-.2, 1.66, -1.6), axis=1) - .07, 'd8f0a0')
    # palitos: ponta fina de madeira, fincados em leque nas costas e no topo
    S.peca = 'Espinho'
    r = np.random.default_rng(4); tira = ['e8c48a', 'f6deb0', 'd8a462']; pet = []; N = 128; S.tris = {'Espinho': 4200, 'Petisco1': 700, 'Petisco2': 700, 'Petisco3': 700}
    for i in range(N):
        u = (i + .5) / N; th = i * 2.39996; y = 1 - 1.72 * u; rr = np.sqrt(max(0, 1 - y * y)); d = V(rr * np.cos(th), y, rr * np.sin(th))
        if d[2] < -.42 or (d[2] < -.02 and y < .55) or (d[2] < .25 and y < -.2): continue
        baixo = y < -.15; o = V(0, 2.75, .3) if not baixo else V(0, 2.1, .2); a = o + d * (V(1.3, 1.42, 1.02) if not baixo else V(1.28, 1.2, 1.1)); dd = d + V(0, .1, .42); dd /= np.linalg.norm(dd); L = (.62 + .34 * r.uniform()) * (1.15 if y > .5 else 1)
        cone(S, a - dd * .1, a + dd * L, .2, '7a4726' if i % 3 == 0 else tira[i % 3 if i % 2 else 0], rb=.065, k=.02); pet.append((a + dd * (L - .02), dd))
    for q in range(-2, 3): cone(S, (q * .24, 3.9, -.45), (q * .4, 4.72 - abs(q) * .12, -.7), .17, tira[(q + 2) % 3], rb=.06, k=.02)  # topete
    pet.sort(key=lambda q: -q[0][1]); E = [pet[1], pet[6], pet[11], pet[17], pet[23], pet[29], pet[36]]
    for j, (p, d) in enumerate(E):
        R = frame(d, V(0, 0, 1)); S.peca = 'Petisco%d' % (j % 3 + 1)
        if j % 3 == 0: S.ell(tuple(p), (.3, .3, .3), '7fae3a', k=.0); S.ell(tuple(p + d * .27), (.12, .12, .1), 'd8362e', k=.0, R=R)
        elif j % 3 == 1: S.rbox(tuple(p), (.26, .26, .26), .06, 'ffd45a', k=.0, R=R); [S.carve(lambda P, c=p + R @ V(*q): np.linalg.norm(P - c, axis=1) - .08, 'f0b83a', k=.02) for q in ((.24, .08, .05), (-.05, .1, .24), (-.24, -.08, -.08))]
        else: S.ell(tuple(p), (.29, .33, .29), 'ef5a3a', k=.0); [cone(S, p + d * .3, p + d * .36 + R[:, 0] * np.cos(w) * .24 + R[:, 1] * np.sin(w) * .24, .06, '4f9a34', rb=.02, k=.02) for w in np.arange(5) * TAU / 5]
    # guardanapo xadrez amarrado
    S.peca = 'Lenco'
    S.add(lambda P: np.maximum(d_ell(P, V(0, 1.98, -.2), V(1.3, .24, 1.14)), -d_ell(P, V(0, 2.08, -.2), V(1.0, .4, .92))), 'f4f4ee', .03)
    S.paint(lambda P: np.maximum(np.maximum(np.sin(ang(P) * 14), np.abs(P[:, 1] - 1.98) - .3), np.abs(np.hypot(P[:, 0], P[:, 2] + .2) - 1.12) - .22), 'e0453a')
    return S

@reg
def anta():  # anta regador: a tromba é o bico, o lombo é de lata pintada e nasce flor onde ela passa
    S = Sc('anta'); t = '3fa39a'; e = '2a7f7c'; b = 'e8f0dc'; o = 'f2b63a'
    S.ell((0, 2.15, .55), (1.35, 1.25, 1.75), t, k=0); S.ell((0, 1.85, .4), (1.16, 1.02, 1.5), b, k=.08)
    # corpo de regador: aro, faixa esmaltada, tampa aberta com a terra
    S.torus((0, 2.35, .7), 1.42, .1, o, k=.03, R=rotm(rx=np.pi / 2 - .02)); S.torus((0, 2.35, 1.55), 1.18, .09, o, k=.03, R=rotm(rx=np.pi / 2 - .02))
    S.cyl((0, 3.35, .95), .72, .3, e, rad=.06, k=.05); S.torus((0, 3.52, .95), .7, .09, o, k=.02); S.ell((0, 3.5, .95), (.6, .14, .6), '6a4028', k=.0)
    for nf, (x, z, h, c) in enumerate(((0, 1.0, 1.35, 'ff6f91'), (-.36, 1.2, .95, 'ffd23f'), (.38, .8, .85, 'ff8a3a'), (.3, 1.3, .6, 'c79aff'), (-.3, .72, .55, 'fff6e4'))):
        S.peca = 'Flor%d' % (nf + 1)
        q = curva([(x, 3.5, z), (x * 1.3, 3.5 + h * .55, z), (x * 1.6, 3.5 + h, z - .05)], 4); seg(S, q, .07, .06, '4fa83a', k=.02); p = q[-1]
        for a in np.arange(6) * TAU / 6: S.ell(tuple(p + V(np.cos(a) * .27, np.sin(a) * .27, 0)), (.2, .2, .13), c, k=.02)
        S.ell(tuple(p + V(0, 0, -.06)), (.17, .17, .16), 'fff0b0' if c != 'ffd23f' else 'e0702a', k=.01); S.ell((x * 1.15 + .16, 3.5 + h * .4, z), (.2, .07, .1), '66c04a', k=.02, R=rotm(rz=.5))
    S.peca = ''
    seg(S, curva([(0, 2.5, 2.2), (0, 3.5, 2.85), (0, 4.35, 2.55), (0, 4.3, 1.95), (0, 3.6, 1.62)], 5), .15, .15, o, k=.04)  # alça
    S.peca = 'Head'
    S.ell((0, 3.05, -1.05), (1.12, 1.02, 1.02), t, k=.28); S.ell((0, 2.72, -1.45), (.82, .66, .78), b, k=.14)
    S.peca = 'Tromba'
    q = curva([(0, 2.95, -1.55), (0, 2.95, -1.7), (0, 2.9, -2.2), (0, 2.72, -2.6), (0, 2.5, -2.8)], 5); seg(S, q, .58, .34, t, k=.2)
    n = len(q); [S.paint(lambda P, c=q[i], u=(q[i + 1] - q[i - 1]) / np.linalg.norm(q[i + 1] - q[i - 1]): np.maximum(np.abs((P - c) @ u) - .035, np.linalg.norm(P - c, axis=1) - .6), e) for i in range(6, n - 2, 4)]
    d = V(0, -.5, -.866); R = frame(d, V(1, 0, 0)); p = V(0, 2.42, -2.92); S.add(lambda P, p=p, d=d: tronco(P, p - d * .12, p + d * .42, .24, .56), o, .02); S.torus(tuple(p + d * .42), .56, .07, 'ffd87a', k=.02, R=R @ rotm(rx=np.pi / 2))  # crivo
    for r0, m in ((0, 1), (.2, 6), (.36, 10)):
        for a in np.arange(m) * TAU / m: c = p + d * .46 + (R[:, 0] * np.cos(a) + R[:, 1] * np.sin(a)) * r0; S.paint(lambda P, c=c: np.linalg.norm(P - c, axis=1) - .065, '7a4a1a')
    S.peca = 'Head'
    for i in range(9): z = -1.75 + i * .27; y = 3.98 + .16 * np.sin(np.pi * i / 8) - max(0, i - 5) * .2; cone(S, (0, y - .1, z), (0, y + .52 - abs(i - 3.5) * .03, z + .24), .2, '1f5a62' if i % 2 else e, rb=.07, k=.05)  # crina em pé, marca da anta
    rosto(S, 3.4, .6, .88, 'c4622a', brow=.1, browUp=.05)
    S.peca = 'Tromba'
    for sx in (1, -1): S.paint(lambda P, sx=sx, q_=pele(S, (sx * .3, 2.72, -2.95)): np.linalg.norm((P - q_) * V(1, .7, 1), axis=1) - .07, '1f5a62')
    for sx in (1, -1):
        S.peca = 'Orelha' + lr(sx)
        S.ell((sx * .84, 4.08, -.75), (.3, .46, .17), t, k=.07, R=rotm(rz=-sx * .42)); S.ell((sx * .85, 4.08, -.88), (.18, .32, .1), 'a8e8d8', k=.03, R=rotm(rz=-sx * .42)); S.paint(lambda P, sx=sx: np.linalg.norm(P - V(sx * 1.0, 4.5, -.75), axis=1) - .2, 'ffffff', soft=.03)
        for z, y in ((-.55, .95), (1.6, .95)):
            S.peca = ('PernaF' if z < 0 else 'PernaT') + lr(sx)
            seg(S, [(sx * .78, 1.5, z), (sx * .82, .5, z)], .43, .36, t, k=.14); S.ell((sx * .82, .27, z - .06), (.42, .27, .46), e, k=.05)
            for w in (-.22, 0, .22): S.ell((sx * .82 + w, .19, z - .46), (.12, .15, .1), 'f4ead0', k=.02)
        S.peca = 'Head'; S.paint(lambda P, q_=pele(S, (sx * .85, 2.88, -1.75)): np.linalg.norm((P - q_) * V(1, 1.2, 1), axis=1) - .2, 'ffa890', soft=.08)
    # flor pintada à mão na lata, como louça esmaltada
    S.peca = ''
    for sx in (1, -1):
        c = pele(S, (sx * 1.4, 2.6, 1.1)); [S.paint(lambda P, c=c, a=a: np.linalg.norm(P - c - V(0, np.cos(a), np.sin(a)) * .24, axis=1) - .15, 'fff6e4') for a in np.arange(5) * TAU / 5]; S.paint(lambda P, c=c: np.linalg.norm(P - c, axis=1) - .13, o)
    T = novo('anta__Tail'); seg(T, curva([(0, 2.0, 2.2), (0, 1.9, 2.55), (.1, 2.1, 2.8)], 3), .16, .1, e, k=.04); T.ell((.12, 2.22, 2.82), (.17, .2, .17), o, k=.03)
    return {'body': S, 'Tail': T}

@reg
def jabuti():  # jabuti vitrola: o casco é a caixa, o disco gira nas costas e a corneta canta
    S = Sc('jabuti'); w = '8a4526'; w2 = '6a2f1c'; p_ = 'c9a24a'; f = '9ab04a'; b = 'e6dc98'
    S.rbox((0, 1.75, .35), (1.5, .72, 1.45), .28, w, k=0); S.rbox((0, 2.38, .35), (1.62, .12, 1.57), .1, w2, k=.02); S.rbox((0, 1.12, .35), (1.62, .12, 1.57), .1, w2, k=.02)
    for sx in (1, -1): S.rbox((sx * 1.5, 1.75, .35), (.05, .38, .95), .05, p_, k=.01); [S.paint(lambda P, sx=sx, z=z: np.maximum(np.abs((P[:, 2] - z) + (P[:, 1] - 1.75) * .5) - .05, np.maximum(1.4 - np.abs(P[:, 0]), np.abs(P[:, 1] - 1.75) - .33)), w2) for z in np.arange(-.45, 1.3, .22)]
    # gomos do casco no móvel
    for x in (-.8, 0, .8): S.paint(lambda P, x=x: np.maximum(np.abs(np.abs(P[:, 0] - x) + np.abs(P[:, 1] - 1.75) * .8 - .34) - .04, 1.6 - P[:, 2]), p_)
    S.ell((0, 1.35, .35), (1.2, .5, 1.2), b, k=.05)
    for i in range(20):  # saia de escudos: a borda do casco
        w = (i + .5) * TAU / 20; c, s_ = np.cos(w), np.sin(w); q = max(abs(c), abs(s_)) ** .55; x, z = 1.62 * c / q, .35 + 1.6 * s_ / q; R = frame(V(c, -.55, s_))
        S.ell((x + c * .12, 1.02, z + s_ * .12), (.31, .4, .15), '5a2a18', k=.0, R=R); S.ell((x + c * .22, .99, z + s_ * .22), (.19, .26, .11), 'e8b43a', k=.0, R=R)
    # pescoço, cabeça
    S.peca = 'Head'
    seg(S, curva([(0, 1.85, -.9), (0, 2.2, -1.5), (0, 2.75, -1.75)], 4), .5, .46, f, k=.08); S.ell((0, 3.1, -1.85), (1.12, .98, .98), f, k=.2); S.ell((0, 2.8, -2.2), (.86, .5, .7), b, k=.14); cone(S, (0, 3.08, -2.72), (0, 2.96, -2.92), .17, '6a7a2c', rb=.07, k=.1)
    rosto(S, 3.36, .56, .92, '7a4ac0', brow=.12, browUp=.05); labio(S, 2.62, 1.25); bochecha(S, 2.85, .84, .34, 'ff8a70')
    [S.paint(lambda P, y=y: np.maximum(np.abs(P[:, 1] - y + .25 * (P[:, 2] + 1.6)) - .03, np.hypot(P[:, 0], P[:, 2] + 1.6) - .75), '6a7a2c') for y in (2.02, 2.2)]
    for x, y, z, rr, cc in ((.42, 4.0, -2.0, .2, 'ff7a2e'), (-.42, 4.0, -2.0, .2, 'ff7a2e'), (0, 4.12, -2.25, .24, 'ffc23a'), (.75, 3.85, -1.5, .17, 'ffc23a'), (-.75, 3.85, -1.5, .17, 'ffc23a'), (0, 4.1, -1.6, .2, 'ff7a2e'), (1.08, 3.1, -1.6, .19, 'ff7a2e'), (-1.08, 3.1, -1.6, .19, 'ff7a2e'), (.95, 2.72, -1.9, .13, 'ffc23a'), (-.95, 2.72, -1.9, .13, 'ffc23a')): S.ell(tuple(pele(S, (x, y, z))), (rr, rr * .8, rr), cc, k=.02)
    for sx in (1, -1):
        for z, q in ((-.75, -.2), (1.4, .1)):
            S.peca = ('PernaF' if z < 0 else 'PernaT') + lr(sx)
            seg(S, [(sx * 1.25, 1.15, z), (sx * 1.5, .45, z + q)], .4, .37, f, k=.0); S.ell((sx * 1.52, .24, z + q - .08), (.42, .24, .46), f, k=.08); [S.ell((sx * 1.52 + v, .16, z + q - .5), (.1, .12, .1), 'f6ecd0', k=.02) for v in (-.22, 0, .22)]
            for y in (.95, .65): c = pele(S, (sx * 1.85, y, z + q * .5)); S.paint(lambda P, c=c: np.abs(P - c).sum(1) - .2, 'ffc23a')
    S.peca = 'Rabo'
    cone(S, (0, 1.4, 1.75), (0, 1.15, 2.35), .24, f, rb=.07, k=.06)
    # manivela do lado
    S.peca = 'Manivela'
    seg(S, [(1.6, 1.6, .9), (2.0, 1.6, .9), (2.0, 1.05, .9), (2.32, 1.05, .9)], .075, .075, p_, k=.02); S.ell((2.4, 1.05, .9), (.17, .14, .14), 'd8362e', k=.02)
    D = {'body': S}
    K = novo('jabuti__Disco')  # disco de forró com o selo da lua
    K.cyl((-.15, 2.62, .4), 1.18, .1, '26202c', rad=.04, k=0); [K.paint(lambda P, r=r: np.maximum(np.abs(np.hypot(P[:, 0] + .15, P[:, 2] - .4) - r) - .018, 2.62 - P[:, 1]), '584a68') for r in (.62, .76, .9, 1.04)]
    K.paint(lambda P: np.maximum(np.hypot(P[:, 0] + .15, P[:, 2] - .4) - .46, 2.6 - P[:, 1]), 'ef5a3a'); K.paint(lambda P: np.maximum(np.maximum(np.hypot(P[:, 0] + .15, P[:, 2] - .4) - .3, .24 - np.hypot(P[:, 0] + .02, P[:, 2] - .34)), 2.6 - P[:, 1]), 'ffe08a'); K.ell((-.15, 2.72, .4), (.08, .1, .08), p_, k=.01)
    D['Disco'] = K
    H = novo('jabuti__Corneta')  # corneta em flor de oito pétalas
    H.cyl((.95, 2.62, 1.25), .22, .3, p_, rad=.05, k=0); q = curva([(.95, 2.7, 1.25), (1.0, 3.5, 1.65), (.75, 4.35, 1.5), (.45, 4.75, .9)], 6); seg(H, q, .13, .3, p_, k=.03); c = V(.4, 4.85, .7); d = V(-.22, .32, -.92); d /= np.linalg.norm(d); R = frame(d, V(0, 1, 0))
    def boca(P):
        l = (P - c); z = l @ d; a = np.arctan2(l @ R[:, 1], l @ R[:, 0]); r = np.linalg.norm(l - z[:, None] * d, axis=1); g = .28 + 1.05 * np.clip(z / 1.0, 0, 1) ** 1.7 * (1 + .1 * np.cos(8 * a)); return np.maximum(np.abs(r - g) - .1, np.maximum(-z, z - 1.0 - .08 * np.cos(8 * a))) * .72
    H.add(boca, 'e8b84a', .02); H.paint(lambda P: np.maximum(-np.cos(8 * np.arctan2((P - c) @ R[:, 1], (P - c) @ R[:, 0])) - .1, .32 - (P - c) @ d), 'd8362e', soft=.03)
    D['Corneta'] = H
    A = novo('jabuti__Agulha'); A.cyl((1.15, 2.6, -.55), .17, .3, p_, rad=.05, k=0); seg(A, curva([(1.15, 2.85, -.55), (.9, 2.95, -.3), (.45, 2.86, -.05)], 4), .075, .065, 'e6e0d0', k=.02); A.rbox((.38, 2.78, 0), (.13, .09, .16), .04, 'd8362e', k=.01); D['Agulha'] = A
    return D

@reg
def arraia():  # arraia do céu de São João: nada no ar, e as costas são a noite da fogueira, com balão, bandeirinha e estrela
    S = Sc('arraia'); n0 = '2b2f86'; n1 = '4a48b8'; b = 'cfe0ff'; o = 'ffd45a'
    def manta(P):
        x = np.abs(P[:, 0]); z = P[:, 2]; y = P[:, 1] - 2.9 - .16 * x ** 1.45; L = 1.85 * np.clip(1 - (x / 3.75) ** 1.55, 0, 1); esp = .82 * np.clip(1 - (x / 3.7) ** 1.1, .06, 1) * np.sqrt(np.clip(1 - ((z - .12 - .28 * x) / np.maximum(L, .05)) ** 2, 0, 1)) + .03
        return np.maximum(np.maximum(np.abs(y) - esp, (np.abs(z - .12 - .28 * x) - L)), x - 3.62) * .5
    S.add(manta, n0, 0); S.ell((0, 3.02, -.45), (1.4, .98, 1.35), n0, k=.4)
    S.paint(lambda P: P[:, 1] - 2.68 - .16 * np.abs(P[:, 0]) ** 1.45, b, soft=.05)
    S.paint(lambda P: np.maximum(np.abs(np.abs(P[:, 2] - .12 - .28 * np.abs(P[:, 0])) - 1.85 * np.clip(1 - (np.abs(P[:, 0]) / 3.75) ** 1.55, 0, 1)) - .1, 2.62 + .16 * np.abs(P[:, 0]) ** 1.45 - P[:, 1]), n1, soft=.06)
    for sx in (1, -1): S.peca = 'Aba' + lr(sx); seg(S, curva([(sx * 1.2, 2.72, -1.2), (sx * 1.62, 2.55, -1.75), (sx * 1.42, 2.5, -2.3), (sx * 1.05, 2.62, -2.45)], 5), .26, .11, n1, k=.1)  # abanador de boca
    S.peca = ''
    S.paint(lambda P: np.maximum(d_ell(P, V(0, 2.98, -1.75), V(1.32, .62, .9)), P[:, 2] + .6), b, soft=.06)  # máscara clara: o olho não some no azul
    for sx in (1, -1): S.paint(lambda P, c=pele(S, (sx * .68, 3.3, -1.7)): d_ell(P, c, V(.62, .6, .6)), b, soft=.05)
    rosto(S, 3.25, .7, .8, 'ff8a2a', brow=.1, browUp=.04); labio(S, 2.72, 1.05)
    for sx in (1, -1): S.paint(lambda P, c=pele(S, (sx * .98, 2.95, -1.45)): np.linalg.norm(P - c, axis=1) - .2, 'ff9ab0', soft=.07)
    top = lambda P: 2.75 + .16 * np.abs(P[:, 0]) ** 1.45 - P[:, 1]
    # o céu: Via Láctea, estrelas de cinco pontas, lua de queijo, varal de bandeirinhas e um balão aceso
    S.paint(lambda P: np.maximum(np.abs(P[:, 2] - .55 - .22 * np.sin(P[:, 0] * 1.6)) - .3, top(P)), '6a62d8', soft=.25)
    def est(x, z, r, c):  # estrela de cinco pontas retas
        R_ = r * 1.45; ri = R_ * .45; t = np.pi / 5; dx, dy = ri * np.cos(t) - R_, ri * np.sin(t); L = np.hypot(dx, dy)
        def f(P):
            u, v = P[:, 0] - x, P[:, 2] - z; h = np.hypot(u, v); g = np.abs((np.arctan2(u, v) + t) % (2 * t) - t); return np.maximum((dy * (h * np.cos(g) - R_) - dx * h * np.sin(g)) / L, top(P))
        S.paint(f, c)
    for x, z, r in ((.62, 1.15, .15), (-.7, 1.0, .14), (1.0, .75, .15), (-1.35, .35, .19), (1.75, .35, .12), (-2.1, .75, .13), (2.35, .75, .17), (-.95, 1.45, .1), (.75, 1.45, .1), (-2.65, .85, .09), (1.35, 1.35, .09)): est(x, z, r, 'fff6c8')
    q = [(-2.35, .15), (-1.5, -.35), (-.75, .1)]; q2 = [(.75, .1), (1.5, -.35), (2.35, .15)]
    for Q in (q, q2):
        C_ = curva([(x, 0, z) for x, z in Q], 6); [S.paint(lambda P, a=C_[i], c=C_[i + 1]: np.maximum(d_cap(P * V(1, 0, 1), a * V(1, 0, 1), c * V(1, 0, 1), .025), top(P)), 'fff0d0') for i in range(len(C_) - 1)]
        for i, k in enumerate(range(1, len(C_) - 1, 2)): x, z = C_[k][0], C_[k][2]; S.paint(lambda P, x=x, z=z: np.maximum.reduce([np.abs(P[:, 0] - x) - .12, np.abs(P[:, 2] - z - .17) - .15, -(P[:, 2] - z - .2) + -.0 * P[:, 0] - .3, (P[:, 2] - z - .22) - np.abs(P[:, 0] - x) * .9, top(P)]), ('ef4a3a', 'ffd23f', '3ac0a0', 'ff8ac0')[i % 4])
    S.paint(lambda P: np.maximum(np.maximum(np.hypot(P[:, 0], P[:, 2] - 1.0) - .42, .36 - np.hypot(P[:, 0] - .2, P[:, 2] - .9)), top(P)), 'ffe08a')  # lua
    # brasa na ponta das asas
    S.paint(lambda P: 3.0 - np.abs(P[:, 0]), 'ff8a3a', soft=.25); S.paint(lambda P: 3.32 - np.abs(P[:, 0]), o, soft=.12)
    D = {'body': S}
    T = Sc('arraia__Tail'); q = curva([(0, 2.95, 1.5), (0, 2.95, 2.6), (.1, 3.3, 3.6), (.0, 4.1, 4.3), (-.1, 4.9, 4.4)], 6); seg(T, q, .3, .07, n0, k=.04)
    for i, k in enumerate(range(3, len(q) - 3, 3)): c = q[k]; T.add(lambda P, c=c: np.maximum.reduce([np.abs(P[:, 0] - c[0]) - .04, np.abs(P[:, 2] - c[2]) - .17, np.abs(P[:, 1] - c[1] + .3) - .22, -(P[:, 1] - c[1] + .42) - np.abs(P[:, 2] - c[2]) * .8 + -.0]), ('ef4a3a', 'ffd23f', '3ac0a0', 'ff8ac0')[i % 4], .01)
    # balão de papel na ponta da cauda
    c = V(-.1, 5.55, 4.4); T.add(lambda P: (np.abs(P[:, 0] - c[0]) + np.abs(P[:, 1] - c[1]) + np.abs(P[:, 2] - c[2]) - .85) / 1.732 - .06, 'ef4a3a', .02); T.paint(lambda P: np.maximum(np.abs(P[:, 1] - c[1]) - .2, np.linalg.norm(P - c, axis=1) - 1.2), o); T.paint(lambda P: np.maximum(P[:, 1] - c[1] + .52, np.linalg.norm(P - c, axis=1) - 1.2), '3ac0a0'); T.paint(lambda P: np.maximum(c[1] + .5 - P[:, 1], np.linalg.norm(P - c, axis=1) - 1.2), 'ff8ac0')
    D['Tail'] = T
    return D

@reg
def siri():  # siri na lata: o ditado virou bicho; a lata de conserva é a casa e ele não quer visita
    S = Sc('siri'); c = 'e8502e'; e = 'b8321e'; b = 'ffd2a0'; l = 'c4d0d4'; lz = '93a4ac'
    S.rbox((0, 1.25, .25), (1.75, .72, 1.2), .42, l, k=0); S.carve(lambda P: d_ell(P, V(0, 2.15, .2), V(1.55, .62, 1.05)), '6a7a84', k=.03)
    for y in (.72, 1.8): S.torus((0, y, .25), 1, .001, l) if False else None
    S.peca = 'Beira'
    S.add(lambda P: np.maximum(np.abs(np.maximum(np.maximum(np.abs(P[:, 0]) - 1.36, 0) ** 2 + np.maximum(np.abs(P[:, 2] - .25) - .8, 0) ** 2, 1e-9) ** .5 - .42) - .07, np.abs(P[:, 1] - 1.92) - .09) - .03, 'e4ecee', .02)  # beirada
    S.peca = ''
    # rótulo: faixa vermelha, onda e peixe desenhado
    face = lambda P: np.maximum(P[:, 2] + .85, np.abs(P[:, 1] - 1.22) - .46)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.22) - .46, -(np.abs(P[:, 0]) + np.abs(P[:, 2] - .25) - 1.0)), '1f7a9a'); S.paint(lambda P: np.maximum(np.abs(np.abs(P[:, 1] - 1.22) - .42) - .05, 0 * P[:, 0] - .1), 'ffd84a')
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.0 - .07 * np.sin(P[:, 0] * 9)) - .04, np.maximum(P[:, 2] + .85, np.abs(P[:, 0]) - 1.3)), 'bdeaf4')
    for sx in (1, -1):
        S.paint(lambda P, sx=sx: np.maximum(np.minimum(((P[:, 0] - sx * .85) / .34) ** 2 + ((P[:, 1] - 1.32) / .15) ** 2 - 1, np.maximum(np.abs(P[:, 0] - sx * 1.26) - .12, np.abs(P[:, 1] - 1.32) - np.abs(P[:, 0] - sx * 1.14))) * .15, P[:, 2] + .85), 'fff4dc'); S.paint(lambda P, sx=sx: np.maximum(np.hypot(P[:, 0] - sx * .66, P[:, 1] - 1.36) - .035, P[:, 2] + .85), INK)
    # carapaça larga e cara enfezada
    S.peca = 'Head'
    S.ell((0, 2.72, .1), (1.72, 1.12, 1.08), c, k=.0); S.ell((0, 2.42, -.4), (1.3, .72, .74), b, k=.12)
    for sx in (1, -1):
        for i, (x, y) in enumerate(((1.62, 2.95), (1.42, 3.35), (1.05, 3.64))): cone(S, (sx * x * .9, y - .1, .1), (sx * (x + .2 - i * .06), y + .12 + i * .06, .08), .17, 'ffb03a', rb=.04, k=.03)
        seg(S, [(sx * .56, 3.45, -.35), (sx * .62, 3.95, -.48)], .3, .3, c, k=.08); S.ell((sx * .62, 4.12, -.5), (.6, .62, .5), c, k=.06)
    for x, y, r in ((-.3, 3.7, .13), (.25, 3.78, .17), (0, 3.5, .1)): S.paint(lambda P, q=pele(S, (x, y, .5)), r=r: np.linalg.norm(P - q, axis=1) - r, 'ffb03a')
    for sx in (1, -1): p, n = Fz(S, -sx * .6, 4.1); olho(S, p, n, .92, sx=sx, iris='2a9ad0')
    bochecha(S, 2.95, 1.0, .34, 'ff8a5a'); labio(S, 2.7, 1.2)
    # patas por baixo da lata
    for sx in (1, -1):
        for i, z in enumerate((-.45, .25, .95)): S.peca = 'Pata' + 'FMT'[i] + lr(sx); q = curva([(sx * 1.35, .75, z), (sx * 2.1, .95 - .05 * i, z + (i - 1) * .2), (sx * 2.45, .12, z + (i - 1) * .4)], 4); seg(S, q, .2, .08, c, k=.05); S.ell(tuple(q[4]), (.21, .2, .21), 'ffb03a', k=.04)
        S.peca = ''; S.ell((sx * .8, .42, .2), (.4, .28, .6), lz, k=.05)
    D = {'body': S}
    for sx, L in ((1, 'L'), (-1, 'R')):  # pinças: a grande e a pequena, como siri de verdade
        g = 1.15 if sx > 0 else .82; A = Sc('siri__Pinca' + L); q = curva([(sx * 1.35, 2.5, -.15), (sx * 2.1, 2.55, -.4), (sx * 2.25, 3.25, -.6)], 5); seg(A, q, .26, .24, c, k=.04); o = V(sx * 2.3, 3.55, -.65)
        A.ell(tuple(o + V(0, .3 * g, 0)), (.62 * g, .66 * g, .44 * g), c, k=.08, R=rotm(rz=-sx * .2))
        for s2, x2 in ((1, .36), (-1, -.3)): seg(A, curva([tuple(o + V(sx * x2 * g, .7 * g, 0)), tuple(o + V(sx * x2 * 1.9 * g, 1.3 * g, -.05)), tuple(o + V(sx * x2 * .55 * g, 1.85 * g, -.1))], 5), .32 * g, .09, c if s2 > 0 else e, k=.05); [A.ell(tuple(o + V(sx * x2 * (1.12 - .13 * j) * g, (.98 + .22 * j) * g, -.16)), (.12, .1, .14), 'fff0d8', k=.01) for j in range(3)]
        A.paint(lambda P, o=o, g=g, sx=sx: np.linalg.norm(P - o - V(sx * .2, .42 * g, -.42 * g), axis=1) - .15, 'ffb03a'); D['Pinca' + L] = A
    T = Sc('siri__Tampa')  # tampa enrolada na chavinha
    q = []; [q.append((0, 2.0 + .0 * t + 1.15 * np.sin(min(t, 1) * 1.25), 1.55 + .35 * np.sin(t * 2))) for t in np.linspace(0, 1, 6)]
    for i in range(len(q) - 1): a_, b_ = V(*q[i]), V(*q[i + 1]); T.add(lambda P, a_=a_, b_=b_: np.maximum(d_cap(P * V(0, 1, 1), a_ * V(0, 1, 1), b_ * V(0, 1, 1), .07), np.abs(P[:, 0]) - 1.35), 'dfe8ea', .02)
    o = V(0, q[-1][1] + .22, q[-1][2] + .12); T.add(lambda P: np.maximum(np.abs(np.hypot(P[:, 1] - o[1], P[:, 2] - o[2]) - .24) - .06, np.abs(P[:, 0]) - 1.35), 'dfe8ea', .02); T.cap((-1.75, o[1], o[2]), (1.45, o[1], o[2]), .08, 'e8b43a', k=.0); T.torus((-1.95, o[1], o[2]), .24, .07, 'e8b43a', k=.02, R=rotm(rx=np.pi / 2)); D['Tampa'] = T
    return D

@reg
def coruja():  # coruja bule: o corpo é o bule de ágata do café, o bico é o bico do bule
    S = Sc('coruja'); az = '2f5fb8'; es = '1e3f86'; b = 'f6f2e6'; pr = '1f1d2c'
    prof = lambda y: 1.55 - .16 * np.clip(y - .5, 0, 9) - .03 * np.clip(y - 2.4, 0, 9) ** 2
    S.add(lambda P: (np.maximum(np.hypot(P[:, 0], P[:, 2]) - prof(P[:, 1]), np.abs(P[:, 1] - 2.25) - 1.85)) * .85 - .06, az, 0)
    r = np.random.default_rng(7)  # pintinhas da ágata
    for i in range(70): w = r.uniform(0, TAU); y = r.uniform(.5, 4.0); R0 = prof(y) + .04; q = V(R0 * np.cos(w), y, R0 * np.sin(w)); S.paint(lambda P, q=q, rr=r.uniform(.03, .085): np.linalg.norm(P - q, axis=1) - rr, 'e8f0ff')
    # rosto em coração e barriga de pena
    S.torus((0, .42, 0), 1.52, .11, pr, k=.02); S.torus((0, 4.12, 0), .98, .1, pr, k=.02)
    for sx in (1, -1): S.ell((sx * .5, 3.2, -.72), (.78, .82, .42), b, k=.1)
    S.ell((0, 1.75, -.98), (.98, 1.05, .55), b, k=.1)
    for j, y in enumerate((2.3, 1.95, 1.6, 1.25)):
        for i in range(-2 + j % 2, 3): x = i * .36 - (.18 if j % 2 else 0); S.paint(lambda P, x=x, y=y: np.maximum(np.abs(np.hypot(P[:, 0] - x, P[:, 1] - y - .12) - .15) - .035, np.maximum(P[:, 1] - y - .12, P[:, 2] + .9)), 'c98a4a')
    for sx in (1, -1): S.peca = 'Orelha' + lr(sx); cone(S, (sx * .72, 3.85, -.3), (sx * 1.22, 4.75, -.35), .4, az, rb=.09, k=.08); cone(S, (sx * .74, 3.95, -.52), (sx * 1.12, 4.5, -.5), .2, 'ffb84a', rb=.05, k=.03)
    S.peca = ''
    for sx in (1, -1): p, n = Fz(S, -sx * .54, 3.3); S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .56, 'ffd9a0', soft=.05); olho(S, p, n, .98, sx=sx, iris='e8961e', brow=.18, browUp=.02)
    bochecha(S, 2.72, .82, .34, 'ff9a86')
    # olheira de quem não dormiu
    for sx in (1, -1): S.paint(lambda P, sx=sx: np.maximum(np.maximum(np.abs(np.hypot((P[:, 0] - sx * .54) * .9, P[:, 1] - 3.3) - .6) - .03, P[:, 1] - 2.95), np.maximum(P[:, 2] + .6, np.abs(P[:, 0] - sx * .54) - .34)), '9a7ab8')
    S.peca = 'Bico'
    cone(S, (0, 3.02, -1.08), (0, 2.66, -1.42), .22, 'f0a02e', rb=.06, k=.04); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 2.86 - .5 * np.abs(P[:, 0])) - .02, P[:, 2] + 1.15), 'a8641a')
    S.peca = 'Bule'
    q = curva([(-1.25, 1.35, -.15), (-1.95, 1.45, -.3), (-2.15, 2.35, -.4), (-2.45, 3.15, -.5), (-2.75, 3.3, -.55)], 5); seg(S, q, .42, .19, az, k=.06); d = q[-1] - q[-3]; d /= np.linalg.norm(d); S.torus(tuple(q[-1] + d * .12), .2, .06, pr, k=.01, R=frame(d) @ rotm(rx=np.pi / 2)); S.paint(lambda P, q=q, d=d: np.linalg.norm(P - q[-1] - d * .2, axis=1) - .15, '6fa0ff')  # bico do bule no lugar da outra asa
    S.peca = 'Alca'
    seg(S, curva([(0, 3.5, 1.05), (0, 3.7, 1.95), (0, 2.6, 2.25), (0, 1.5, 1.95), (0, 1.35, 1.35)], 5), .16, .16, pr, k=.03)  # alça
    for sx in (1, -1): S.peca = 'Pe' + lr(sx); [S.cap((sx * .62, .3, -.95), (sx * .62 + v * .26, .16, -1.55 + abs(v) * .1), .16, 'f0a02e', rb=.1, k=.05) for v in (-1, 0, 1)]
    D = {'body': S}
    for sx, L in ((1, 'L'),):
        W = Sc('coruja__Asa' + L); W.ell((sx * 1.52, 2.35, -.1), (.3, 1.05, .78), es, k=0, R=rotm(rz=sx * .22)); [W.ell((sx * (1.66 + .05 * j), 1.72 - .22 * j, -.42 + .34 * j), (.2, .42, .24), az if j % 2 else '4a80d8', k=.04, R=rotm(rz=sx * .3)) for j in range(3)]
        if sx > 0:  # canequinha de ágata no dedo da asa
            W.add(lambda P: np.maximum(np.maximum(np.hypot(P[:, 0] - 1.95, P[:, 2] + .95) - .36, np.abs(P[:, 1] - 1.85) - .34), .28 - np.hypot(P[:, 0] - 1.95, P[:, 2] + .95) - 9 * np.clip(1.62 - P[:, 1], 0, 9)) - .03, 'f4f4ee', .02); W.torus((1.95, 2.2, -.95), .35, .045, 'd8362e', k=.01); W.cyl((1.95, 2.0, -.95), .27, .08, '4a2614', rad=.02, k=.0); W.torus((2.38, 1.85, -.95), .19, .06, 'f4f4ee', k=.02, R=rotm(rx=np.pi / 2)); W.cap((1.7, 1.75, -.5), (1.85, 1.75, -.7), .14, es, k=.05)
            W.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0] - 1.95, P[:, 1] - 1.82 - .06 * np.sign(.1 - np.abs(P[:, 0] - 1.95))) - .1) - .04, P[:, 2] + 1.1), 'd8362e')
        D['Asa' + L] = W
    T = Sc('coruja__Tampa'); T.ell((0, 4.22, 0), (.98, .34, .98), az, k=0); T.torus((0, 4.2, 0), .96, .07, pr, k=.02); T.ell((0, 4.62, 0), (.17, .16, .17), pr, k=.05); D['Tampa'] = T
    return D

@reg
def peixeboi():  # peixe-boi de capa: capa amarela de chuva, barquinho de papel na cabeça e poça particular
    S = Sc('peixeboi'); f = '8f9ab8'; b = 'dfe2ee'; y = 'ffc92e'; o = 'e09a12'
    S.ell((0, 1.95, .2), (1.45, 1.7, 1.25), f, k=0)
    # capa: casca por cima do corpo, aberta na frente, com barra e botão
    S.add(lambda P: np.maximum(d_ell(P, V(0, 2.05, .22), V(1.68, 1.75, 1.45)), np.maximum(.75 - P[:, 1], -(P[:, 2] + 1.02 + .0 * P[:, 0]) - .0 + 0 * P[:, 1] - np.abs(P[:, 0]) * .75)), y, .04)
    S.torus((0, .85, .22), 1.3, .13, o, k=.04)
    S.peca = 'Head'; S.ell((0, 3.6, -.05), (1.32, 1.15, 1.12), f, k=.25)
    S.add(lambda P: np.maximum(d_ell(P, V(0, 3.7, .12), V(1.56, 1.4, 1.3)), -d_ell(P, V(0, 3.52, -1.1), V(1.16, 1.02, 1.0))), y, .05)  # capuz
    S.add(lambda P: np.abs(np.hypot((P[:, 0]) / 1.16, (P[:, 1] - 3.52) / 1.02) - 1.05) * 1.0 + np.maximum(np.abs(P[:, 2] + .72 - .12 * np.abs(P[:, 0])) - .1, 0) - .09, o, .03)
    g = np.random.default_rng(3)
    for i in range(46):  # estampa de gota
        u = (i + .5) / 46; w = i * 2.39996; yy = .95 + 3.7 * u; q = pele(S, (1.6 * np.cos(w) * np.sqrt(max(.1, 1 - ((yy - 2.8) / 2.6) ** 2)), yy, .2 + 1.5 * np.sin(w) * np.sqrt(max(.1, 1 - ((yy - 2.8) / 2.6) ** 2))))
        if q[2] < -.55: continue
        S.peca = 'Head' if q[1] > 2.95 else ''
        S.paint(lambda P, q=q: np.minimum(np.linalg.norm(P - q, axis=1) - .12, np.maximum(np.linalg.norm((P - q - V(0, .1, 0)) * V(1, .55, 1), axis=1) - .1, q[1] - P[:, 1])), 'ffffff' if i % 3 else '58b0e0')
    # focinho fofo de peixe-boi com bigode
    S.peca = 'Head'
    S.ell((0, 3.1, -1.2), (.82, .56, .6), b, k=.14)
    for sx in (1, -1): S.ell((sx * .36, 3.02, -1.52), (.44, .38, .34), b, k=.08); S.ell((sx * .2, 3.34, -1.78), (.1, .07, .06), '4a4a68', k=.02); [S.paint(lambda P, x=sx * (.3 + .14 * i), yy=2.98 + .1 * (i % 2): np.maximum(np.hypot(P[:, 0] - x, P[:, 1] - yy) - .035, P[:, 2] + 1.4), '6a6a8a') for i in range(3)]
    rosto(S, 3.74, .5, .82, '3a8ad8'); bochecha(S, 3.35, .86, .3, 'ff9ab4')
    labio(S, 2.84, 1.05); S.peca = 'Botao'
    for i, yy in enumerate((2.15, 1.6, 1.1)): S.ell(tuple(pele(S, (.32, yy, -1.6))), (.13, .13, .07), 'd8362e', k=.0)
    S.rbox(tuple(pele(S, (-.72, 1.45, -1.25))), (.34, .3, .08), .06, o, k=.02, R=rotm(ry=.45)); S.peca = 'Peixe'; q = pele(S, (-.72, 1.8, -1.3)); S.ell(tuple(q + V(0, .12, -.02)), (.26, .13, .09), '58b0e0', k=.0); [cone(S, q + V(.0, .2, -.02), q + V(v * .2, .46, -.02), .1, '58b0e0', rb=.05, k=.03) for v in (-1, 1)]  # rabo de peixe saindo do bolso
    # barquinho de jornal
    S.peca = 'Barco'
    def barco(P):
        x, yy, z = P[:, 0], P[:, 1] - 5.0, P[:, 2] - .05; casco = np.maximum(np.maximum(np.abs(z) - .34 - .18 * yy + .28 * np.abs(x) ** 2, -yy), np.maximum(yy - .3 - .42 * np.abs(x), np.abs(x) - .75 - .55 * yy)); vela = np.maximum(np.abs(z) - .1 + .1 * yy, np.maximum(-yy, yy - 1.05 + 1.25 * np.abs(x))); return np.minimum(casco, vela) * .6 - .03
    S.add(barco, 'fbf8ee', .0); [S.paint(lambda P, h=h: np.maximum(np.maximum(np.abs(P[:, 1] - h) - .022, 5.02 - P[:, 1]), np.abs(np.sin(P[:, 0] * 11 + h * 7)) - .85), '9a9aa8') for h in (5.14, 5.26, 5.5, 5.62, 5.74)]
    D = {'body': S}
    for sx, L in ((1, 'L'), (-1, 'R')):
        A = Sc('peixeboi__Nad' + L); A.ell((sx * 1.45, 2.3, -.45), (.48, .52, .46), y, k=0); A.torus((sx * 1.72, 1.98, -.65), .36, .1, o, k=.02, R=frame(V(sx * .7, -.65, -.4) / np.linalg.norm(V(sx * .7, -.65, -.4))) @ rotm(rx=np.pi / 2)); A.ell((sx * 2.0, 1.6, -.82), (.38, .68, .2), f, k=.05, R=rotm(rz=sx * .75)); [A.ell((sx * (2.24 + .09 * j), 1.2 + .13 * j, -.93), (.07, .09, .06), b, k=.01) for j in range(3)]; D['Nad' + L] = A
    T = Sc('peixeboi__Tail'); seg(T, curva([(0, 1.0, .9), (0, .55, 1.6), (0, .45, 2.3)], 4), .85, .5, f, k=.05); T.ell((0, .42, 2.95), (1.15, .2, .85), f, k=.15); [T.paint(lambda P, x=x: np.maximum(np.abs(P[:, 0] - x * (.4 + .35 * (P[:, 2] - 2.2))) - .03, np.maximum(2.75 - P[:, 2], .5 - P[:, 1])), '6f7a9a') for x in (-1.4, -.7, 0, .7, 1.4)]; D['Tail'] = T
    return D

@reg
def boifitas():  # boi de fitas do bumba meu boi: veludo preto bordado, saia de fita e estrela na testa
    S = Sc('boifitas'); v = '231a3a'; br = '3a2c5e'; ou = 'ffcf4a'; cores = ('ef3f4a', 'ffc92e', '28b48a', 'ff7ab8', '3a8af0', 'ff8a2e')
    S.ell((0, 2.75, .75), (1.5, 1.28, 1.95), v, k=0); S.ell((0, 3.75, .1), (.9, .7, .8), v, k=.3)  # cupim
    # barra bordada e fitas até o chão
    N = 30
    for i in range(N):
        S.peca = 'Barra' + 'LR'[i % 2]
        w = (i + .5) * TAU / N; c, s_ = np.cos(w), np.sin(w); x, z = 1.5 * c, .75 + 1.95 * s_; n = V(c / 1.5, 0, s_ / 1.95); n /= np.linalg.norm(n); t = V(-n[2], 0, n[0]); a = V(x, 2.25, z) + n * .02; e_ = V(x, .3 + .12 * (i % 3), z) + n * (.38 + .1 * (i % 2))
        u = (e_ - a) / np.linalg.norm(e_ - a); m = np.cross(t, u); L = np.linalg.norm(e_ - a)
        S.add(lambda P, a=a, t=t, u=u, m=m, L=L, i=i: np.maximum.reduce([np.abs((P - a) @ t) - .17, np.abs((P - a) @ m - .07 * np.sin(((P - a) @ u) * 3.4 + i)) - .055, np.abs((P - a) @ u - L / 2) - L / 2]) * .8 - .015, cores[i % 6], .0)
    S.peca = 'Cinto'
    S.add(lambda P: (np.abs(np.hypot(P[:, 0] / 1.5, (P[:, 2] - .75) / 1.95) - 1.02) - .055) * 1.4 + np.maximum(np.abs(P[:, 1] - 2.32) - .17, 0), ou, .03)
    for i in range(24): w = i * TAU / 24; q = V(1.62 * np.cos(w), 2.32, .75 + 2.08 * np.sin(w)); S.ell(tuple(q), (.1, .1, .1), 'ffffff' if i % 2 else 'ef3f4a', k=.0)
    S.peca = ''
    # bordado do lombo: flor grande, folhas, estrelas e espelhinhos
    def flor(c, r, c1, c2, n=6):
        c = pele(S, c); nn = S.normal(c[None])[0]; R = frame(nn)
        for a in np.arange(n) * TAU / n: q = c + (R[:, 0] * np.cos(a) + R[:, 1] * np.sin(a)) * r * .62; S.paint(lambda P, q=q: np.linalg.norm(P - q, axis=1) - r * .42, c1)
        S.paint(lambda P: np.linalg.norm(P - c, axis=1) - r * .36, c2); return c, R
    for sx in (1, -1):
        flor((sx * 1.4, 3.0, .7), .52, 'ef3f4a', ou); flor((sx * 1.25, 3.1, 1.75), .34, 'ff7ab8', 'ffffff'); flor((sx * 1.15, 3.35, -.1), .32, '3a8af0', ou)
        for x, y, z in ((1.42, 2.72, 1.3), (1.4, 2.75, .1), (1.2, 3.5, 1.15), (1.1, 3.55, .4)): q = pele(S, (sx * x, y, z)); S.paint(lambda P, q=q, k=z: d_ell(P, q, V(.4, .09, .2), rotm(rx=.6 if k > .7 else -.6)), '28b48a')
        for x, y, z in ((.75, 3.85, 1.3), (.7, 3.95, .75), (.85, 3.55, 2.1), (1.0, 2.75, 2.35)): q = pele(S, (sx * x, y, z)); S.ell(tuple(q), (.12, .12, .12), ou, k=.0); S.ell(tuple(q + S.normal(q[None])[0] * .05), (.08, .08, .08), 'dff4ff', k=.0)
    flor((0, 4.05, 1.3), .5, 'ffc92e', 'ef3f4a', 8)
    # cabeça
    S.peca = 'Head'
    S.ell((0, 3.55, -1.45), (1.18, 1.05, 1.0), v, k=.25); S.ell((0, 2.98, -2.1), (.82, .6, .6), 'f4b8a0', k=.12)
    for sx in (1, -1): S.ell((sx * .32, 3.1, -2.66), (.14, .11, .07), '6a2a34', k=.02)
    S.torus((0, 2.94, -2.74), .2, .06, ou, k=.02, R=rotm(rx=np.pi / 2 - .2)); labio(S, 2.72, 1.1)
    for sx in (1, -1): p, n = Fz(S, -sx * .6, 3.68); S.paint(lambda P, p=p: d_ell(P, p, V(.46, .52, .5)), '4a3a78', soft=.06); olho(S, p, n, .9, sx=sx, iris='c4742a', brow=.1, browUp=.02)
    c = pele(S, (0, 4.2, -2.2)); R = frame(S.normal(c[None])[0])
    def est(P):
        l = P - c; u_, w_ = l @ R[:, 0], l @ R[:, 1]; h = np.hypot(u_, w_); T_ = np.pi / 5; g = np.abs((np.arctan2(u_, w_) + T_) % (2 * T_) - T_); Ro, ri = .42, .19; dx, dy = ri * np.cos(T_) - Ro, ri * np.sin(T_); return np.maximum((dy * (h * np.cos(g) - Ro) - dx * h * np.sin(g)) / np.hypot(dx, dy), np.abs(l @ R[:, 2] - .03) - .09) * .8 - .02
    S.add(est, 'fff4d0', .0); S.ell(tuple(c + R[:, 2] * .12), (.11, .11, .11), 'ef3f4a', k=.0)
    for sx in (1, -1):
        S.peca = 'Orelha' + lr(sx); S.ell((sx * 1.35, 3.72, -1.25), (.46, .22, .16), v, k=.06, R=rotm(rz=sx * -.25)); S.ell((sx * 1.4, 3.71, -1.36), (.3, .12, .08), '8a5ae0', k=.02, R=rotm(rz=sx * -.25))
        S.peca = 'Head'; q = curva([(sx * .75, 4.3, -1.3), (sx * 1.35, 4.65, -1.35), (sx * 1.65, 5.2, -1.45), (sx * 1.45, 5.75, -1.5)], 5); seg(S, q, .27, .1, 'f8f0dc', k=.03); S.ell(tuple(q[-1]), (.15, .15, .15), ou, k=.02); m = len(q); [S.paint(lambda P, q=q, j=j: np.maximum(np.abs((P - q[j]) @ ((q[j + 1] - q[j - 1]) / np.linalg.norm(q[j + 1] - q[j - 1]))) - .06, np.linalg.norm(P - q[j], axis=1) - .45), cores[(j // 3) % 6]) for j in range(4, m - 2, 4)]
        S.ell((sx * .72, 4.32, -1.55), (.2, .2, .2), 'ff7ab8' if sx > 0 else '3a8af0', k=.0); S.ell((sx * .72, 4.32, -1.72), (.1, .1, .08), ou, k=.0)
        for z in (-.35, 1.9): S.peca = ('PernaF' if z < 0 else 'PernaT') + lr(sx); seg(S, [(sx * .72, 1.8, z), (sx * .74, .5, z)], .36, .3, v, k=.05); S.ell((sx * .74, .26, z - .06), (.36, .26, .42), ou, k=.03)
    D = {'body': S}
    for sx, L in ((1, 'L'), (-1, 'R')):  # fitas do chifre
        A = Sc('boifitas__Fita' + L)
        for i in range(3): q = curva([(sx * 1.45, 5.65, -1.48), (sx * (1.95 + .1 * i), 5.2 - .1 * i, -1.35 + .2 * i), (sx * (1.8 + .18 * i), 4.3 - .15 * i, -1.2 + .25 * i), (sx * (2.05 + .15 * i), 3.4 + .1 * i, -1.1 + .3 * i)], 5); seg(A, q, .1, .08, cores[(i * 2 + (sx > 0)) % 6], k=.01)
        A.ell((sx * 1.45, 5.62, -1.48), (.19, .16, .19), 'ef3f4a', k=.02); D['Fita' + L] = A
    T = Sc('boifitas__Tail'); q = curva([(0, 3.2, 2.6), (0, 3.3, 3.15), (.1, 2.5, 3.5), (.1, 1.8, 3.45)], 5); seg(T, q, .15, .11, v, k=.03); [cone(T, q[-1], q[-1] + V((i - 2) * .16, -.75 - .1 * (i % 2), .05 * i), .16, cores[i], rb=.07, k=.02) for i in range(5)]; T.ell(tuple(q[-1]), (.2, .2, .2), ou, k=.02); D['Tail'] = T
    return D

if __name__ == '__main__':
    for nm in sys.argv[1:]: salva(nm)

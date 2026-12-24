# Moradores do quintal e das regiões. Cada um sai em pedaços que o jogo mexe: corpo, Head, ArmL, ArmR e Extra.
# Uso: SAI=out/ STEP=.045 python3 gente.py npc_chica npc_dirce ...   (rosto para -Z, pé no zero, direita = +X)
from base4 import *
RX = rotm(rx=np.pi / 2)
def perna(S, sx, x, calca, sapato, y0=1.35, r=.3, bota=False, z=0.):
    S.cap((sx * x, y0, z), (sx * x * 1.06, .42, z), r, calca, rb=r * .86, k=.12)
    if bota: S.cyl((sx * x * 1.06, .5, z), r * 1.15, .7, sapato, rad=.1, k=.03); S.torus((sx * x * 1.06, .86, z), r * 1.1, .07, sapato, k=.02)
    S.ell((sx * x * 1.08, .2, z - .16), (.33, .22, .5), sapato, k=.06)
def mao(S, p, sx, pele, d=(0, -.8, -.6), fecha=False, r=.27, garra=None, unha=None):
    p = V(*p); d = V(*d); d = d / np.linalg.norm(d); lado = np.cross(d, V(0, 0, 1) if abs(d[2]) < .8 else V(0, 1, 0)); lado /= np.linalg.norm(lado); costa = np.cross(lado, d)
    if costa[2] < 0: costa = -costa
    S.ell(tuple(p), (r, r * 1.02, r * .92), pele, k=.06)
    for i in range(4):
        t = i - 1.5; L = r * (.62, .78, .74, .56)[i]; o = p + lado * t * r * .5 + d * r * .6; m = o + d * L * .75 + costa * r * (.0 if fecha else .06); q = m + (d * -.1 - costa * .95) * L if fecha else m + (d * .8 - costa * .3) * L
        S.cap(tuple(o), tuple(m), r * .27, pele, rb=r * .25, k=.018); S.cap(tuple(m), tuple(q), r * .25, pele, rb=r * .2, k=.012)
        if garra: cone(S, q, q + (d * .7 - costa * .4) * r * .7, r * .17, garra, k=.01)
        elif unha and not fecha: S.paint(lambda P, q=q: np.linalg.norm(P - q - (d * .3 + costa * .7) * r * .18, axis=1) - r * .15, unha)
    b_ = p - lado * np.sign(lado[0] * sx + 1e-6) * r * .75 + d * r * .05; S.cap(tuple(b_), tuple(b_ + d * r * .75 - lado * np.sign(lado[0] * sx + 1e-6) * r * .18), r * .29, pele, rb=r * .23, k=.03)
def braco(nm, lado, ombro, cot, pulso, manga, pele, r=.25, ate=1., d=(0, -.8, -.6), fecha=False, punho=None, **mk):
    S = Sculpt(nm + '__Arm' + lado); sx = 1 if lado == 'R' else -1; o, c, p = [V(sx * a[0], a[1], a[2]) for a in (ombro, cot, pulso)]
    S.ell(tuple(o), (r * 1.12, r * 1.15, r * 1.12), manga, k=0); S.cap(tuple(o), tuple(c), r, manga, rb=r * .88, k=.08)
    f = c + (p - c) * ate
    if ate > .02: S.cap(tuple(c), tuple(f), r * .88, manga, rb=r * .84, k=.08)
    if ate < .98: S.cap(tuple(f), tuple(p), r * .7, pele, rb=r * .62, k=.03)
    if punho: S.add(lambda P: d_torus(P, f, r * .8, .07, frame((p - c) / np.linalg.norm(p - c)) @ RX), punho, .02)
    mao(S, p, sx, pele, d, fecha, **mk); return S, p
def cabeca(nm, pele, c=(0, 3.85, 0), r=(1.02, 1.0, .95), queixo=.2):
    H = Sculpt(nm + '__Head'); c = V(*c); r = V(*r); H.ell(tuple(c), tuple(r), pele, k=0); H.ell(tuple(c + V(0, -r[1] * .45, -r[2] * .12)), (r[0] * .86, r[1] * .55, r[2] * .84), pele, k=.25)
    H.cap(tuple(c + V(0, -r[1] * .8, 0)), tuple(c + V(0, -r[1] * 1.15, 0)), .34, pele, k=.12)
    for sx in (1, -1): H.ell(tuple(c + V(sx * r[0] * .99, -.08, .08)), (.16, .25, .2), pele, k=.06); q = c + V(sx * (r[0] * .99 + .12), -.08, .0); H.paint(lambda P, q=q: d_ell(P, q, V(.12, .14, .12)), 'c05a48', soft=.12)
    return H, c, r
def nariz(H, c, r, y=-.12, t=(.2, .17, .2), cor=None): H.ell(tuple(c + V(0, y, -r[2] * 1.02)), t, cor, k=.07)
def olhos(H, c, r, dx=.4, y=.08, d=.62, iris='5a3220', brow=None, browUp=.05, incl=.0, **o):
    L = [Fz(H, -sx * dx, c[1] + y) for sx in (1, -1)]
    for sx, (p, n) in zip((1, -1), L): olho(H, p, n, d, iris=iris, sx=sx, **o)
    if brow:  # sobrancelha de verdade, em relevo
        for sx in (1, -1):
            e = [Fz(H, sx * (dx + t * d * .42), c[1] + y + d * (.76 + browUp) + (.05 - .13 * t * t + .03 * t) * d - incl * t * d)[0] for t in (-1, 0, 1)]; seg(H, curva(e, 3), d * .075, d * .055, brow, k=.02)
def boca(H, c, y=-.48, w=.5, abre=0, curva_=.16, cor='6a2030', dente=True):
    p, n = Fz(H, 0, c[1] + y); R = frame(n); q = lambda P: (P - p) @ R
    if not abre: return smile(H, p, n, w, curva_, .035, cor)
    # sorriso aberto: em cima acompanha o lábio, embaixo é uma barriga; dente em cima, língua no fundo
    f = lambda P, e=0.: np.maximum.reduce([np.hypot(q(P)[:, 0] / (w * .5 + e), (q(P)[:, 1] - abre * .3) / (abre * .95 + e)) * w * .4 - w * .4, q(P)[:, 1] - abre * .3 - e - .9 * q(P)[:, 0] ** 2, np.abs(q(P)[:, 2]) - .4])
    H.paint(lambda P: f(P, .035), '4a1622'); H.paint(f, '7a1f30'); H.paint(lambda P: np.maximum(f(P), np.hypot(q(P)[:, 0], (q(P)[:, 1] + abre * .62) * 1.2) - w * .27), 'ff7f88', soft=.02)
    if dente: H.paint(lambda P: np.maximum(f(P), abre * .02 - q(P)[:, 1] + .9 * q(P)[:, 0] ** 2), 'fffaf0', soft=.01)
def corado(H, c, r, y=-.24, x=.62, cor='ff8fa6', w=.2):
    for sx in (1, -1): p, n = Fz(H, sx * x, c[1] + y); blush(H, p, n, w, cor)
def flor(S, p, R0, cor, miolo='ffd23a', n=5, k=.02):
    p = V(*p); [S.ell(tuple(p + V(np.cos(a) * R0 * .75, np.sin(a) * R0 * .75, 0)), (R0 * .52, R0 * .52, R0 * .3), cor, k=k) for a in np.arange(n) / n * TAU]; S.ell(tuple(p + V(0, 0, -R0 * .22)), (R0 * .36,) * 3, miolo, k=k)
def xadrez(S, faixa, c1, passo=.3, soft=.02):  # pano xadrez: duas direções de listra só onde `faixa` manda
    S.paint(lambda P: np.maximum(np.abs((ang(P) * 1.1 / passo) % 1 - .5) - .22, faixa(P)), c1, soft=soft); S.paint(lambda P: np.maximum(np.abs((P[:, 1] / passo) % 1 - .5) - .2, faixa(P)), c1, soft=soft)

def olhinho(E, x, y, d, iris=None):
    for q in (1, -1): p, n = Fz(E, x + q * d * .62, y); eye(E, p, n, d, sx=-q, iris=iris)
def pet_mico(E, o):  # mico-leão no ombro, rabo comprido, roendo banana
    x, y, z = o; f = 'e8802a'; q = lambda a, b, c: (x + a, y + b, z + c)
    E.ell(q(0, .3, 0), (.24, .3, .22), f, k=0); E.ell(q(0, .75, -.04), (.34, .32, .28), f, k=.05); [cone(E, q(np.cos(a) * .24, .75 + np.sin(a) * .24, .02), q(np.cos(a) * .5, .75 + np.sin(a) * .46, .06), .13, ['f29a3a', 'c8601a'][i % 2], .03, k=.05) for i, a in enumerate(np.arange(12) / 12 * TAU)]
    E.ell(q(0, .7, -.22), (.2, .18, .12), 'f4d0a8', k=.04); E.paint(lambda P: np.linalg.norm((P - V(*q(0, .69, -.35))) * V(1, 1.4, 1), axis=1) - .04, '3a1a10'); olhinho(E, x, y + .8, .17, '5a2a10')
    seg(E, curva([q(-.05, .1, .15), q(.1, -.25, .4), q(.3, -.7, .3), q(.12, -1.05, .2), q(-.05, -.9, .3)], 4), .085, .06, f, k=.03); seg(E, curva([q(.16, .42, -.14), q(.2, .5, -.38), q(.06, .5, -.44)], 3), .07, .06, f, k=.03); seg(E, curva([q(-.12, .3, -.42), q(.05, .48, -.5), q(.24, .74, -.46)], 3), .07, .05, 'ffd83a', k=.01)
def pet_calango(E, o):  # calango agarrado na perna do menino
    q = lambda a, b, c: (o[0] + a, o[1] + b, o[2] + c); f = '4ac08a'; seg(E, curva([q(0, 0, 0), q(.05, .35, -.06), q(-.02, .72, -.05)], 4), .13, .15, f, k=.03); E.ell(q(-.02, .9, -.1), (.19, .22, .17), f, k=.05); seg(E, curva([q(0, 0, 0), q(-.12, -.3, .05), q(.1, -.5, .2), q(.3, -.42, .1)], 4), .11, .03, '2f9a6a', k=.03)
    for s_ in (1, -1): [seg(E, [q(s_ * .1, y, -.04), q(s_ * .27, y + .08, .02), q(s_ * .24, y + .2, .14)], .055, .045, f, k=.02) for y in (.12, .56)]
    for i in range(5): E.paint(lambda P, i=i: np.linalg.norm(P - V(*q(.03 - .02 * i, .05 + .17 * i, -.2)), axis=1) - .06, 'f2e04a')
    olhinho(E, o[0] - .02, o[1] + .97, .15, 'f2a02c')
def pet_pato(E, o):  # patinho de verdade tomando banho na tina
    q = lambda a, b, c: (o[0] + a, o[1] + b, o[2] + c); E.ell(q(0, .16, 0), (.3, .22, .36), 'ffd83a', k=0); E.ell(q(0, .52, -.18), (.23, .23, .22), 'ffd83a', k=.06); cone(E, q(0, .18, .28), q(0, .4, .5), .12, 'f2c02c', k=.05); E.rbox(q(0, .47, -.43), (.12, .045, .1), .04, 'f2862c', k=.01)
    [E.ell(q(s_ * .27, .2, .03), (.08, .13, .22), 'f2c02c', k=.03) for s_ in (1, -1)]; [E.cap(q(0, .72, -.14), q(a, .9, -.06), .03, 'ffd83a', k=.02) for a in (-.08, .02, .1)]; olhinho(E, o[0], o[1] + .58, .14); E.ell(q(.06, .75, -.2), (.12, .07, .1), 'ffffff', k=.02)
def pet_siri(E, o):  # siri que acha que o chapéu é dele
    q = lambda a, b, c: (o[0] + a, o[1] + b, o[2] + c); f = 'e2572e'; E.ell(q(0, .18, 0), (.4, .2, .28), f, k=0)
    for s_ in (1, -1): seg(E, [q(s_ * .3, .22, -.05), q(s_ * .56, .4, -.12), q(s_ * .5, .62, -.18)], .07, .06, f, k=.02); E.ell(q(s_ * .5, .74, -.2), (.16, .19, .1), f, k=.02); E.carve(lambda P, s_=s_: d_cone(P, V(*q(s_ * .47, .8, -.2)), V(*q(s_ * .44, 1.05, -.2)), .02, .1), 'a83a1a', k=.01); [seg(E, [q(s_ * .3, .14, z), q(s_ * .5, .22, z), q(s_ * .58, .0, z)], .045, .03, 'c8451f', k=.02) for z in (0, .12, .22)]; E.cap(q(s_ * .13, .3, -.18), q(s_ * .15, .5, -.2), .04, f, k=.02); E.ell(q(s_ * .15, .55, -.21), (.1, .1, .1), 'ffffff', k=.01); E.paint(lambda P, s_=s_: np.linalg.norm(P - V(*q(s_ * .15, .55, -.31)), axis=1) - .055, '181018')
    E.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0] - o[0], P[:, 1] - o[1] - .26) - .12) - .02, P[:, 1] - o[1] - .2), '6a1a10')
def pet_gato(E, o):  # gato arrepiado de estática
    q = lambda a, b, c: (o[0] + a, o[1] + b, o[2] + c); f = '4a4660'; E.ell(q(0, .5, .05), (.3, .32, .4), f, k=0); E.ell(q(0, .98, -.2), (.34, .3, .28), f, k=.06); g = np.random.default_rng(3)
    for i in range(26): a = i * 2.4; t = (i + .5) / 26; d = V(np.cos(a) * np.sqrt(1 - t * t), t, np.sin(a) * np.sqrt(1 - t * t)); z0 = V(*q(0, .5, .1)); cone(E, z0 + d * .26, z0 + d * g.uniform(.46, .58), .07, ['5c5878', 'f2e04a'][i % 5 == 0], .01, k=.03)
    for s_ in (1, -1): [E.cap(q(s_ * .2, .35, z), q(s_ * .23, .06, z - .03), .085, f, k=.04) for z in (-.2, .28)]; cone(E, q(s_ * .2, 1.14, -.18), q(s_ * .3, 1.48, -.16), .13, f, .02, k=.03); [E.cap(q(s_ * .15, .93 + .05 * j, -.46), q(s_ * .52, .95 + .12 * j, -.44), .014, 'f4f0ff', k=.0) for j in (0, 1)]
    seg(E, curva([q(0, .55, .4), q(.05, .9, .62), q(-.1, 1.2, .5), q(.1, 1.5, .62)], 4), .09, .13, f, k=.03); E.ell(q(0, .9, -.47), (.05, .035, .04), 'ff9aa8', k=.01); olhinho(E, o[0], o[1] + 1.03, .24, 'f2e04a')
def pet_pinguim(E, o):  # pinguim filhote de cachecol, motorista do carrinho
    q = lambda a, b, c: (o[0] + a, o[1] + b, o[2] + c); f = '6a7a98'; E.ell(q(0, .42, 0), (.34, .42, .3), f, k=0); E.ell(q(0, .36, -.1), (.26, .34, .24), 'f4f6fa', k=.02); E.ell(q(0, .9, -.02), (.33, .3, .29), '2c3448', k=.05)
    for s_ in (1, -1): E.paint(lambda P, s_=s_: d_ell(P, V(*q(s_ * .13, .9, -.3)), V(.15, .17, .2)), 'f4f6fa'); E.ell(q(s_ * .35, .42, 0), (.07, .26, .14), '55647f', k=.03, R=rotm(rz=s_ * .35)); E.ell(q(s_ * .14, .03, -.12), (.13, .06, .18), 'f2862c', k=.02)
    cone(E, q(0, .84, -.27), q(0, .8, -.46), .07, 'f2862c', .02, k=.01); E.torus(q(0, .68, 0), .25, .075, 'e2453a', k=.01); E.cap(q(.18, .66, -.2), q(.24, .38, -.3), .06, 'e2453a', k=.02); olhinho(E, o[0], o[1] + .93, .17)
def pet_rato(E, o):  # ratinho de chapéu de cozinheiro
    q = lambda a, b, c: (o[0] + a, o[1] + b, o[2] + c); f = 'a89a94'; E.ell(q(0, .26, 0), (.23, .27, .22), f, k=0); E.ell(q(0, .62, -.08), (.24, .22, .25), f, k=.05); E.ell(q(0, .58, -.32), (.09, .08, .1), 'c8bab2', k=.04); E.ell(q(0, .6, -.42), (.045, .04, .04), 'ff8a9a', k=.01)
    for s_ in (1, -1): E.ell(q(s_ * .24, .8, 0), (.16, .17, .05), f, k=.02); E.paint(lambda P, s_=s_: np.maximum(np.linalg.norm(P - V(*q(s_ * .24, .8, -.05)), axis=1) - .11, P[:, 2] - o[2]), 'ffb0b8'); seg(E, [q(s_ * .18, .36, -.1), q(s_ * .12, .34, -.28)], .05, .05, f, k=.02); E.ell(q(s_ * .12, .02, -.1), (.08, .05, .13), 'ff9aa8', k=.02)
    seg(E, curva([q(0, .1, .18), q(.15, -.05, .4), q(.4, -.02, .45), q(.5, .2, .4)], 4), .045, .025, 'ff9aa8', k=.02); E.cyl(q(0, .86, -.04), .13, .14, 'fffaf0', rad=.03, k=.0); [E.ell(q(np.cos(a) * .1, .98, -.04 + np.sin(a) * .1), (.1, .09, .1), 'fffaf0', k=.02) for a in np.arange(5) / 5 * TAU]; olhinho(E, o[0], o[1] + .68, .15); E.cap(q(-.14, .33, -.32), q(.16, .62, -.44), .025, 'c8ccd4', k=.0); E.ell(q(.18, .66, -.45), (.06, .08, .03), 'c8ccd4', k=.01)
def pet_tatu(E, o):  # tatu de xilogravura tocando triângulo
    q = lambda a, b, c: (o[0] + a, o[1] + b, o[2] + c); w = 'f6efdc'; k = '1e1a1c'; E.ell(q(0, .5, .1), (.42, .46, .42), k, k=0); [E.paint(lambda P, y=y: np.abs(P[:, 1] - o[1] - y - .12 * (P[:, 2] - o[2])) - .03, w) for y in (.2, .36, .52, .68, .84)]; E.ell(q(0, .42, -.2), (.26, .32, .2), w, k=.02); E.ell(q(0, 1.02, -.16), (.23, .22, .23), w, k=.03); cone(E, q(0, .98, -.3), q(0, .9, -.62), .13, w, .06, k=.04); E.ell(q(0, .9, -.66), (.06, .05, .05), k, k=.01)
    for s_ in (1, -1): cone(E, q(s_ * .13, 1.16, -.1), q(s_ * .2, 1.5, -.04), .1, k, .03, k=.02); E.ell(q(s_ * .2, .04, -.12), (.13, .07, .2), w, k=.02); E.paint(lambda P, s_=s_: np.linalg.norm(P - V(*q(s_ * .11, 1.08, -.36)), axis=1) - .065, k); E.paint(lambda P, s_=s_: np.linalg.norm(P - V(*q(s_ * .1, 1.1, -.4)), axis=1) - .022, w); seg(E, curva([q(s_ * .3, .62, -.1), q(s_ * .42, .55, -.35), q(s_ * .24, .66, -.52)], 3), .06, .05, w, k=.02)
    T = [q(-.24, .56, -.56), q(-.42, .24, -.56), q(-.06, .24, -.56)]; [E.cap(T[i], T[(i + 1) % 3], .03, 'e8a824', k=.0) for i in range(3)]; E.cap(q(.24, .66, -.54), q(.02, .4, -.58), .022, 'e8a824', k=.0)
def pet_vagalume(E, o):  # vaga-lume gordo de estimação
    q = lambda a, b, c: (o[0] + a, o[1] + b, o[2] + c); E.ell(q(0, .3, .1), (.24, .22, .26), '3a2a3a', k=0); E.ell(q(0, .22, .4), (.26, .24, .3), 'f2ff5a', k=.03); [E.paint(lambda P, z=z: np.abs(P[:, 2] - o[2] - z) - .025, 'b8d02a') for z in (.36, .5)]; E.ell(q(0, .42, -.18), (.25, .24, .22), 'd2453a', k=.03)
    for s_ in (1, -1): E.ell(q(s_ * .36, .56, .16), (.3, .04, .2), 'd8f4ff', k=.01, R=rotm(rz=s_ * .5)); seg(E, curva([q(s_ * .1, .6, -.22), q(s_ * .18, .84, -.3), q(s_ * .32, .86, -.4)], 3), .025, .03, '3a2a3a', k=.01); E.ell(q(s_ * .33, .87, -.41), (.05,) * 3, 'f2ff5a', k=.0)
    olhinho(E, o[0], o[1] + .46, .22)

@reg
def npc_chica():  # Dona Chica: baixinha e larga, coque com lápis espetado, avental de bolso cheio e a vassoura
    n = 'npc_chica'; pele = 'b9784e'; v = '2f6f86'; S = Sculpt(n)
    S.add(lambda P: d_cone(P, V(0, 2.55, 0), V(0, .95, 0), .72, 1.02), v, 0); S.ell((0, 2.15, -.1), (.98, .8, .86), v, k=.2); S.add(lambda P: np.maximum(d_cone(P, V(0, 1.5, 0), V(0, .7, 0), 1.02, 1.2), .62 - P[:, 1]), v, .1)
    for sx in (1, -1): perna(S, sx, .42, pele, 'e8e0d0', y0=1.0, r=.27); S.cap((sx * .28, .22, -.38), (sx * .62, .22, -.38), .09, 'd2453a', k=.02)
    av = lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) - .78 - .12 * (2 - P[:, 1]), P[:, 2] + .1), np.maximum(P[:, 1] - 2.75, .8 - P[:, 1]))
    r = np.random.default_rng(4)
    for i in range(70): a = r.uniform(0, TAU); y = r.uniform(.7, 2.6); q = V(np.cos(a) * 1.15, y, np.sin(a) * 1.1); S.paint(lambda P, q=q: np.maximum(np.linalg.norm(P - q, axis=1) - .19, -av(P)), 'f3d9a0', soft=.03)
    S.paint(av, 'f7efdc'); S.paint(lambda P: np.maximum(np.abs(av(P) + .1) - .035, av(P)), 'd2453a')
    S.rbox((0, 1.72, -1.02), (.46, .3, .1), .08, 'f7efdc', k=.03, R=rotm(rx=-.12)); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - 1.97) - .05, np.abs(P[:, 0]) - .5), P[:, 2] + .9), 'd2453a')
    S.ell((-.2, 2.1, -1.0), (.16, .22, .13), 'f0dfc0', k=.02); S.ell((.16, 2.08, -1.02), (.17, .23, .13), 'a8d0c0', k=.02); S.cap((0, 1.95, -1.05), (.02, 2.36, -1.04), .05, '8a5a30', k=.01)
    S.torus((0, 2.86, 0), .5, .13, 'f7efdc', k=.05, R=rotm(rx=.1))
    H, c, rr = cabeca(n, pele, (0, 3.72, 0), (1.04, .96, .94)); cab = 'd9d4cf'
    H.add(lambda P: np.maximum(d_ell(P, c + V(0, .12, .12), rr * 1.1), -(P[:, 2] + .42 + (P[:, 1] - c[1]) * -.5)), cab, .04)
    for sx in (1, -1): H.ell((sx * .5, 4.52, -.42), (.56, .28, .4), cab, k=.12, R=rotm(rz=-sx * .35))
    H.ell((0, 4.86, .28), (.5, .42, .5), cab, k=.08); [H.torus((0, 4.72 + i * .14, .28), .42 - i * .1, .06, 'bdb6b0', k=.03) for i in range(3)]
    H.cap((-.72, 4.68, .2), (.78, 5.06, .3), .06, 'f2b32e', k=.01); cone(H, (.78, 5.06, .3), (.98, 5.13, .32), .06, 'e8c9a0', k=.01); H.ell((-.76, 4.67, .2), (.08,) * 3, 'e2708a', k=.01)
    olhos(H, c, rr, .4, .1, .56, '4a2a18', brow='c8c0b8', browUp=.06); nariz(H, c, rr, -.14, (.22, .18, .2), pele); boca(H, c, -.46, .56, .2); corado(H, c, rr, cor='e0604a')
    for sx in (1, -1): p, q = Fz(H, sx * .4, c[1] + .1); H.torus(tuple(p + q * .1 + V(0, .01, 0)), .37, .055, 'e8a824', k=.0, R=frame(q) @ RX)
    H.cap((-.07, 3.86, -1.08), (.07, 3.86, -1.08), .05, 'e8a824', k=.01)
    for sx in (1, -1): p, q = Fz(H, sx * .3, c[1] - .3); stroke(H, [p, p + V(sx * .12, -.1, .02)], .018, '8f5636')
    for sx in (1, -1): H.ell((sx * 1.1, 3.4, .06), (.09, .12, .09), 'f2b32e', k=.01)
    L, _ = braco(n, 'L', (.86, 2.62, 0), (1.15, 1.95, -.3), (.55, 1.75, -1.0), v, pele, .27, .1, d=(1, .1, -.3), fecha=True, punho='f7efdc')
    R, p = braco(n, 'R', (.86, 2.62, 0), (1.2, 2.2, -.45), (.75, 2.35, -1.15), v, pele, .27, .1, d=(-1, 0, -.2), fecha=True, punho='f7efdc')
    R.cap((.95, 3.6, -1.0), (.42, .95, -1.42), .07, 'b5763c', k=.01); R.cyl((.4, .84, -1.44), .2, .3, 'd2453a', rad=.05, k=.03, R=rotm(rz=.2))
    g = np.random.default_rng(1)
    for i in range(20): a = i * 2.4; q = .34 * np.sqrt((i + .5) / 20); R.cap((.4 + np.cos(a) * q * .55, .78, -1.44 + np.sin(a) * q * .4), (.3 + np.cos(a) * q * 1.8, .06 + g.uniform(0, .08), -1.46 + np.sin(a) * q * 1.1), .07, ['e8c25a', 'd6a83e'][i % 2], rb=.05, k=.02)
    E = Sculpt(n + '__Pet'); f = 'c8743a'  # a galinha que mora no ombro
    E.ell((-1.12, 3.12, .12), (.34, .3, .42), f, k=0); E.ell((-1.12, 3.5, -.14), (.22, .24, .22), f, k=.12); cone(E, (-1.12, 3.2, .4), (-1.12, 3.62, .72), .2, '8a4522', .06, k=.08); cone(E, (-1.12, 3.48, -.32), (-1.12, 3.44, -.52), .08, 'f2a02c', k=.01)
    [E.ell((-1.12, 3.74 - abs(i) * .03, -.14 + i * .1), (.05, .1, .07), 'd2453a', k=.02) for i in (-1, 0, 1)]; [E.ell((-1.12 + s * .3, 3.12, .16), (.1, .2, .28), 'a85a2c', k=.03) for s in (1, -1)]
    for s in (1, -1): p, q = Fz(E, -1.12 + s * .1, 3.54); E.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .05, '181018')
    return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Pet': E}

@reg
def npc_dirce():  # Dirce da Xepa: turbante de fruta, brinco de argola, braço forte, avental de lona
    n = 'npc_dirce'; pele = '6f4028'; S = Sculpt(n); b = 'f2c230'
    S.ell((0, 2.35, 0), (.92, .85, .68), b, k=0); S.ell((0, 1.5, .05), (1.08, .78, .85), 'c23a6a', k=.12); S.add(lambda P: np.maximum(d_cone(P, V(0, 1.7, 0), V(0, .5, 0), .92, 1.05), .55 - P[:, 1]), 'c23a6a', .1)
    for sx in (1, -1): perna(S, sx, .42, pele, '3a7a5a', y0=1.0, r=.29)
    for i in range(16): a = i / 16 * TAU; S.ell((np.cos(a) * 1.12, .62 + .06 * np.sin(a * 5), np.sin(a) * 1.06), (.26, .16, .22), 'f08ab0', k=.06)
    S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 7 + P[:, 1] * 1.4)) - .22, P[:, 1] - 1.75), 'e86a9a', soft=.05)
    av = lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) - .7, P[:, 2] + .15), np.maximum(P[:, 1] - 2.55, .95 - P[:, 1])); S.paint(av, '2f8a5a'); S.paint(lambda P: np.maximum(av(P), np.abs((P[:, 0] / .28) % 1 - .5) - .2), '3aa36c', soft=.02)
    S.rbox((0, 1.45, -.92), (.42, .26, .08), .07, '24704a', k=.02); [S.cyl((x, 1.75, -.95), .13, .05, '58c2e0', rad=.02, k=.0, R=RX) for x in (-.2, .08)]; S.torus((0, 2.86, -.04), .46, .1, pele, k=.05)
    for i in range(11): a = -np.pi / 2 + (i - 5) * .24; S.ell((np.cos(a) * .55, 2.72 - .12 * np.cos((i - 5) * .3), np.sin(a) * .62), (.09,) * 3, ['e2453a', 'f7efdc'][i % 2], k=.01)
    H, c, r = cabeca(n, pele, (0, 3.8, 0), (.98, 1.0, .92)); H.add(lambda P: np.maximum(d_ell(P, c + V(0, .3, .08), r * V(1.12, .92, 1.12)), -(P[:, 1] - 4.12 - .3 * P[:, 2])), 'e2572e', .04)
    for i in range(5): H.paint(lambda P, i=i: np.maximum(np.abs(P[:, 1] - 4.2 - i * .2 - .22 * np.sin(P[:, 0] * 2 + i)) - .045, 4.05 - P[:, 1]), 'f7c440', soft=.03)
    H.ell((0, 4.8, -.42), (.42, .32, .3), 'e2572e', k=.08); H.ell((.0, 5.05, .1), (.55, .3, .5), 'e2572e', k=.1)
    for q, rr, col in (((-.42, 5.28, -.12), (.32, .3, .3), 'e23a3a'), ((.44, 5.26, -.05), (.33, .31, .31), 'ff9a2a'), ((.05, 5.22, -.42), (.27, .24, .25), '9ad04a'), ((0, 5.36, .32), (.34, .3, .32), '7a3a9a')): H.ell(q, rr, col, k=.01)
    for i in range(4): a = -.5 + i * .33; seg(H, curva([(.0 + a * .5, 5.5, .02), (a * 1.0, 5.8 - abs(a) * .1, -.06), (a * 1.7, 5.85 - abs(a) * .3, -.2)], 3), .13, .08, 'ffd83a', k=.02)
    for sx in (1, -1): cone(H, (sx * .1, 5.55, .2), (sx * .75, 6.05, .35), .12, '4fae4a', k=.02)
    olhos(H, c, r, .38, .06, .62, '3a2014', brow='2a1610', browUp=.1); nariz(H, c, r, -.16, (.23, .16, .18), '7a4830'); boca(H, c, -.5, .62, .3); corado(H, c, r, cor='d2453a')
    for sx in (1, -1): H.torus((sx * 1.12, 3.3, .05), .27, .06, 'ffc83a', k=.01, R=rotm(rz=np.pi / 2))
    L, _ = braco(n, 'L', (.92, 2.68, 0), (1.42, 2.2, -.35), (1.05, 2.45, -1.05), b, pele, .3, 0, d=(0, .4, -.8)); R, _ = braco(n, 'R', (.92, 2.68, 0), (1.42, 2.2, -.35), (1.05, 2.45, -1.05), b, pele, .3, 0, d=(0, .4, -.8))
    for A, s in ((L, -1), (R, 1)): [A.torus((s * (1.08 + .06 * i), 2.42 - .04 * i, -.95 + .12 * i), .22, .045, ['58c2e0', 'ffc83a', 'e2453a'][i], k=.01, R=frame(V(s * -.37, .25, -.7) / .83) @ RX) for i in range(3)]
    E = Sculpt(n + '__Pet'); pet_mico(E, (-1.05, 2.92, .1)); return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Pet': E}

@reg
def npc_toninho():  # Toninho Pipa: menino de boné para trás, joelho ralado, carretel na mão
    n = 'npc_toninho'; pele = 'c98a5c'; S = Sculpt(n)
    S.ell((0, 2.0, 0), (.62, .72, .5), 'f6f1e4', k=0); S.ell((0, 1.5, 0), (.62, .42, .52), '3a6ab0', k=.08)
    S.paint(lambda P: np.maximum(np.abs((P[:, 1] / .34) % 1 - .5) - .2, 1.62 - P[:, 1]), 'e2572e', soft=.02)
    for sx in (1, -1):
        S.cap((sx * .32, 1.4, 0), (sx * .38, .98, -.02), .3, '3a6ab0', rb=.32, k=.08); S.cap((sx * .38, 1.0, 0), (sx * .4, .35, 0), .18, pele, k=.02); S.ell((sx * .42, .16, -.16), (.25, .13, .42), '58b04a', k=.03)
        S.ell((sx * .42, .3, -.12), (.2, .13, .34), pele, k=.03); S.cap((sx * .42, .34, -.38), (sx * .3, .3, -.1), .05, 'f2c230', k=.01); S.cap((sx * .42, .34, -.38), (sx * .56, .3, -.1), .05, 'f2c230', k=.01)
    S.rbox((.36, .78, -.17), (.14, .05, .05), .03, 'f4cfa8', k=.0, R=rotm(rz=.6)); S.rbox((.36, .78, -.18), (.14, .05, .05), .03, 'f4cfa8', k=.0, R=rotm(rz=-.6))
    H, c, r = cabeca(n, pele, (0, 3.42, 0), (1.0, .98, .93)); H.add(lambda P: np.maximum(d_ell(P, c + V(0, .14, .08), r * 1.1), -(P[:, 1] - 3.6 - .15 * P[:, 2])), '2f9a8a', .02)
    H.paint(lambda P: np.maximum(np.abs(np.sin(np.arctan2(P[:, 0], P[:, 2]) * 3)) - .06, 3.75 - P[:, 1]), '1f7a6c', soft=.03); H.ell((0, 4.52, .08), (.12, .08, .12), 'f2c230', k=.02); H.rbox((0, 3.78, 1.28), (.56, .06, .42), .06, 'f2c230', k=.05, R=rotm(rx=.25))
    for i, x in enumerate((-.55, -.25, .05, .35, .62)): cone(H, (x, 4.02, -.78), (x + .12, 3.72, -.98), .19, '2a1a12', k=.05)
    olhos(H, c, r, .4, -.02, .7, '3a6a2a', brow='2a1a12', browUp=.12); nariz(H, c, r, -.24, (.13, .11, .12), pele); boca(H, c, -.52, .54, .26); corado(H, c, r, -.34)
    p, q = Fz(H, .1, c[1] - .46); H.paint(lambda P: d_rbox(P, p, V(.07, .05, .3), .01), '4a1a20')  # janelinha no dente
    for x, y in ((-.62, -.2), (-.52, -.3), (-.72, -.32), (.62, -.2), (.52, -.3), (.72, -.32)): p, q = Fz(H, x, c[1] + y); H.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .032, '9a5a34')
    L, _ = braco(n, 'L', (.58, 2.42, 0), (.92, 2.1, -.45), (.62, 2.35, -1.0), 'f6f1e4', pele, .19, 0, d=(1, .3, -.4), fecha=True); R, _ = braco(n, 'R', (.58, 2.42, 0), (1.0, 2.75, -.35), (.85, 3.4, -.75), 'f6f1e4', pele, .19, 0, d=(-.2, .9, -.3), fecha=True)
    L.cyl((-.5, 2.38, -1.15), .2, .5, 'b5763c', rad=.04, k=.0, R=rotm(rz=np.pi / 2)); L.cyl((-.5, 2.38, -1.15), .27, .34, 'f6f1e4', rad=.08, k=.0, R=rotm(rz=np.pi / 2)); L.paint(lambda P: np.maximum(np.abs((P[:, 0] / .07) % 1 - .5) - .16, np.hypot(P[:, 1] - 2.38, P[:, 2] + 1.15) - .3) if True else 0, 'd8d0c0', soft=.02)
    E = Sculpt(n + '__Extra')  # a pipa: papel de seda em quatro cores, varinha, rabiola de laço
    lo = lambda P: np.abs(P[:, 0]) * .8 + np.abs(P[:, 1] - 3.0) - 1.5; E.add(lambda P: np.maximum(lo(P) * .75, np.abs(P[:, 2] + .16 * np.cos(P[:, 0] * 1.2)) - .05), 'e2453a', 0)
    E.paint(lambda P: np.maximum(P[:, 0], 3 - P[:, 1]), 'ffd23a'); E.paint(lambda P: np.maximum(P[:, 0], P[:, 1] - 3), '2f8ad0'); E.paint(lambda P: np.maximum(-P[:, 0], P[:, 1] - 3), '4fae4a'); E.paint(lambda P: np.abs(lo(P) + .12) - .04, 'fff6e0')
    E.cap((0, 4.45, -.12), (0, 1.55, -.12), .045, 'c89a5a', k=.01); seg(E, curva([(-1.8, 3, .02), (0, 3, -.16), (1.8, 3, .02)], 4), .045, .045, 'c89a5a', k=.01); p, q = Fz(E, 0, 3.0)
    for sx in (1, -1): E.paint(lambda P, sx=sx: np.linalg.norm(P - V(sx * .35, 3.3, -.16), axis=1) - .16, '241a2c'); E.paint(lambda P, sx=sx: np.linalg.norm(P - V(sx * .4, 3.36, -.2), axis=1) - .055, 'ffffff')
    E.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0], P[:, 1] - 2.95) - .42) - .04, P[:, 1] - 2.8), '241a2c')
    Q = Sculpt(n + '__Pet'); pet_calango(Q, (.74, .42, -.12)); return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Extra': E, 'Pet': Q}

@reg
def npc_assobio():  # Seu Assobio: mateiro comprido, barba de musgo com passarinho, chapéu de folha
    n = 'npc_assobio'; pele = '8a5a3c'; S = Sculpt(n); k1 = '5a6a3a'
    S.ell((0, 2.75, .1), (.72, 1.05, .55), k1, k=0); S.add(lambda P: np.maximum(d_cone(P, V(0, 2.6, .1), V(0, 1.2, .05), .68, .9), 1.05 - P[:, 1] - .16 * np.abs(((ang(P) * 2.2) % 1) * 2 - 1)), '6b4a2c', .08)
    for sx in (1, -1): perna(S, sx, .34, '4a3a2a', '7a4a2a', y0=1.6, r=.24, bota=True)
    r0 = np.random.default_rng(7)
    for i in range(60): a = r0.uniform(0, TAU); y = r0.uniform(1.25, 3.4); S.paint(lambda P, q=V(np.cos(a) * .8, y, np.sin(a) * .7): d_ell(P, q, V(.11, .2, .25), rotm(rz=.5)), ['7a8a4a', '46562c'][i % 2], soft=.02)
    S.cap((-.62, 3.5, -.42), (.7, 1.75, -.72), .1, '8a5a30', k=.02); S.rbox((.72, 1.62, -.3), (.32, .36, .26), .12, '8a5a30', k=.02); S.rbox((.72, 1.82, -.45), (.33, .14, .16), .08, 'a8733c', k=.02)
    H, c, r = cabeca(n, pele, (0, 4.45, -.1), (.86, 1.02, .84)); m = '6f9a4a'
    for i in range(26): a = -np.pi / 2 + (i % 9 - 4) * .3; y = 4.02 - (i // 9) * .32; g = r0.uniform(.85, 1.15); seg(H, curva([(np.cos(a) * .78, y, np.sin(a) * .74 - .1), (np.cos(a) * .84, y - .4 * g, np.sin(a) * .9 - .1), (np.cos(a) * .55, y - .85 * g, np.sin(a) * .85 - .15)], 3), .2, .06, [m, '5a8238', '8ab05a'][i % 3], k=.06)
    for sx in (1, -1): seg(H, curva([(0, 4.12, -.98), (sx * .35, 4.1, -.98), (sx * .72, 3.86, -.72)], 3), .15, .05, '8ab05a', k=.05)
    H.ell((.3, 3.38, -.98), (.3, .16, .2), '7a5230', k=.05); Q = Sculpt(n + '__Pet'); Q.ell((.3, 3.52, -1.05), (.24, .22, .26), 'e2572e', k=0); Q.ell((.3, 3.46, -1.15), (.17, .16, .18), 'ffd8a0', k=.03); Q.ell((.3, 3.78, -1.14), (.19, .18, .18), 'e2572e', k=.04); cone(Q, (.3, 3.76, -1.3), (.3, 3.73, -1.5), .06, 'f2c230', .015, k=.01); cone(Q, (.3, 3.55, -.85), (.3, 3.75, -.55), .1, '8a2a1a', .06, k=.04); [cone(Q, (.3 + a, 3.92, -1.1), (.3 + a * 1.6, 4.1, -1.0), .05, 'e2572e', .01, k=.03) for a in (-.06, 0, .06)]; [Q.ell((.3 + a * .24, 3.53, -1.0), (.06, .13, .2), 'a83a1f', k=.02) for a in (1, -1)]; olhinho(Q, .3, 3.82, .13)
    f = '4f9a3c'; H.add(lambda P: np.maximum(np.abs(P[:, 1] - 5.25 + .16 * np.hypot(P[:, 0], P[:, 2]) ** 1.6 - .12 * P[:, 0]) - .07, np.hypot(P[:, 0] / 1.5, (P[:, 2]) / 1.7) - 1 + .08 * np.cos(ang(P) * 7)) * .6, f, .02)
    H.paint(lambda P: np.maximum(np.minimum(np.abs(P[:, 0]) - .05, np.abs((P[:, 2] - np.abs(P[:, 0]) * .7) / .42 % 1 - .5) * .42 - .025), 4.9 - P[:, 1]) + 0 * P[:, 0], '86c85a', soft=.02); seg(H, curva([(0, 5.1, .8), (.05, 5.22, 1.35), (.22, 5.6, 1.7), (.5, 5.8, 1.6)], 4), .13, .06, '3f7a2e', k=.05); H.ell((0, 5.38, 0), (.62, .38, .62), f, k=.2)
    olhos(H, c, r, .34, .1, .5, '6a8a2a', brow='7a9a4a', browUp=.02); nariz(H, c, r, -.12, (.2, .28, .24), '9a6644'); p, q = Fz(H, 0, 4.0); H.ell(tuple(p + V(0, 0, -.02)), (.14, .14, .1), 'c06a58', k=.02); H.paint(lambda P: np.linalg.norm(P - p - V(0, 0, -.12), axis=1) - .07, '3a1218')
    L, _ = braco(n, 'L', (.68, 3.35, .05), (1.1, 2.75, -.35), (.45, 3.15, -1.0), k1, pele, .21, .75, d=(.7, .7, 0), punho='6b4a2c'); R, _ = braco(n, 'R', (.68, 3.35, .05), (1.25, 2.7, -.25), (1.25, 2.55, -1.0), k1, pele, .21, .75, d=(-.6, 0, -.6), fecha=True, punho='6b4a2c')
    seg(R, curva([(1.2, .05, -1.05), (1.3, 1.5, -1.1), (1.15, 2.6, -1.12), (1.3, 4.0, -1.05), (1.0, 4.9, -1.05), (.6, 4.75, -1.05), (.75, 4.4, -1.05)], 4), .11, .08, '7a5230', k=.03); [cone(R, (1.28, y, -1.08), (1.28 + s * .32, y + .22, -1.1), .08, '6faa4a', k=.02) for y, s in ((3.6, 1), (3.2, -1), (1.9, 1))]
    return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Pet': Q}

@reg
def npc_zefa():  # Dona Zefa: lenço de bolinha, saia arregaçada, tina com espuma
    n = 'npc_zefa'; pele = '9a5f3c'; S = Sculpt(n); b = 'e8735a'
    S.ell((0, 2.3, 0), (.84, .8, .64), b, k=0); S.ell((0, 1.5, .1), (1.0, .72, .88), '4a78b8', k=.1); S.ell((0, 1.05, .05), (1.05, .42, .92), '4a78b8', k=.12)
    for sx in (1, -1): perna(S, sx, .4, pele, pele, y0=1.0, r=.26); S.ell((sx * .8, .98, -.25), (.32, .3, .35), '3a64a0', k=.08)
    S.paint(lambda P: np.maximum(np.abs((P[:, 1] / .22) % 1 - .5) - .14, np.maximum(P[:, 1] - 1.8, .5 - P[:, 1])), '86aee0', soft=.02); S.torus((0, 1.83, 0), .76, .1, 'f7efdc', k=.04)
    for i in range(12): a = i / 12 * TAU; S.ell((np.cos(a) * .55, 2.88, np.sin(a) * .46), (.2, .12, .18), 'f7efdc', k=.05)
    H, c, r = cabeca(n, pele, (0, 3.72, -.05), (.98, .96, .9)); l = 'f2c230'
    H.add(lambda P: np.maximum(d_ell(P, c + V(0, .1, .1), r * 1.12), -(P[:, 2] + .3 + (P[:, 1] - c[1]) * -.62)), l, .03); H.ell((0, 4.72, -.35), (.34, .22, .2), l, k=.04)
    for sx in (1, -1): cone(H, (sx * .1, 4.72, -.42), (sx * .72, 4.98, -.5), .1, l, .2, k=.04); H.ell((sx * .36, 4.33, -.66), (.3, .12, .14), '3a241a', k=.08, R=rotm(rz=-sx * .3))
    r0 = np.random.default_rng(3)
    for i in range(34): a = r0.uniform(0, TAU); t = r0.uniform(-.6, 1.4); q = c + V(np.cos(a) * np.cos(t), np.sin(t), abs(np.sin(a)) * np.cos(t)) * r * 1.12 + V(0, .1, .1); H.paint(lambda P, q=q: np.maximum(np.linalg.norm(P - q, axis=1) - .12, -(P[:, 2] + .25 + (P[:, 1] - c[1]) * -.62)), 'd2453a')
    olhos(H, c, r, .38, .02, .6, '4a2a14', brow='2a1a14', browUp=.06, happy=False); nariz(H, c, r, -.18, (.2, .16, .18), 'a86a44'); boca(H, c, -.5, .5, 0, .2); corado(H, c, r)
    L, _ = braco(n, 'L', (.82, 2.6, 0), (1.15, 2.05, -.55), (.55, 1.65, -1.35), b, pele, .25, .05, d=(.1, -.8, -.4)); R, _ = braco(n, 'R', (.82, 2.6, 0), (1.15, 2.05, -.55), (.55, 1.65, -1.35), b, pele, .25, .05, d=(-.1, -.8, -.4))
    E = Sculpt(n + '__Extra'); z = -1.75  # tina de madeira com aro, tábua de esfregar, espuma e uma meia
    E.add(lambda P: d_cone(P - V(0, 0, z), V(0, .35, 0), V(0, .75, 0), .82, 1.0), 'b5763c', 0); E.cyl((0, .62, z), 1.12, .95, 'b5763c', rad=.08, k=.02); E.paint(lambda P: np.maximum(np.abs((np.arctan2(P[:, 2] - z, P[:, 0]) * 3.2) % 1 - .5) - .46, 0 * P[:, 0] - 1) * -1 - .0 if False else np.abs(np.abs((np.arctan2(P[:, 2] - z, P[:, 0]) * 3.2) % 1 - .5) - .5) - .06, '8a5426')
    for y in (.4, .9): E.torus((0, y, z), 1.12, .07, '8a94a0', k=.01)
    E.carve(lambda P: d_cyl(P, V(0, 1.15, z), .96, .5, .05), '4aa0d0', k=.02); g = np.random.default_rng(5)
    for i in range(30): a = i * 2.4; q = .74 * np.sqrt((i + .5) / 30); s = g.uniform(.16, .28); E.ell((np.cos(a) * q, .98 + g.uniform(0, .16), z + np.sin(a) * q), (s, s * .9, s), ['ffffff', 'e4f4ff', 'fbeaff'][i % 3], k=.05)
    E.rbox((.1, 1.25, z - .3), (.42, .62, .07), .05, 'd8a060', k=.01, R=rotm(rx=-.45)); [E.cap((-.25, 1.05 + i * .16, z - .48 + -.075 * i + .1), (.45, 1.05 + i * .16, z - .48 - .075 * i + .1), .045, 'b07a3c', k=.01) for i in range(5)]
    seg(E, curva([(-1.0, 1.35, z + .1), (-1.22, .9, z), (-1.25, .5, z - .1), (-1.32, .34, z - .42)], 4), .17, .15, 'e2708a', k=.05); E.paint(lambda P: np.maximum(np.abs((P[:, 1] / .22) % 1 - .5) - .2, np.maximum(P[:, 0] + 1.02, P[:, 1] - 1.3)), 'fff0f4', soft=.02)
    Q = Sculpt(n + '__Pet'); pet_pato(Q, (.55, 1.12, -1.75)); return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Extra': E, 'Pet': Q}

@reg
def npc_tiao():  # Tião: pescador de boca larga, colete de mil bolsos, chapéu com anzol e um peixe que não desiste
    n = 'npc_tiao'; pele = '4aa08c'; S = Sculpt(n); v = 'c8b078'
    S.ell((0, 2.15, 0), (.82, .85, .66), '3a9ab0', k=0); S.add(lambda P: np.maximum(d_ell(P, V(0, 2.15, .02), V(.95, .9, .78)), .34 - np.abs(P[:, 0]) - 2 * np.maximum(P[:, 2], 0)), v, .03); S.ell((0, 1.45, 0), (.78, .4, .62), '6a7a8a', k=.08)
    for sx in (1, -1):
        perna(S, sx, .4, '6a7a8a', 'e2b03a', r=.29, bota=True)
        for y in (2.35, 1.8): S.rbox((sx * .58, y, -.68), (.2, .17, .08), .05, 'b89c60', k=.02, R=rotm(ry=-sx * .5)); S.ell((sx * .6, y + .08, -.8), (.045,) * 3, '6a5030', k=.0)
    H, c, r = cabeca(n, pele, (0, 3.7, 0), (1.02, .94, .92)); ch = 'e8dcb8'
    H.cyl((0, 4.4, .02), .8, .62, ch, rad=.22, k=.02, R=rotm(rx=.06)); H.add(lambda P: np.maximum(np.abs(P[:, 1] - 4.2 + .12 * np.cos(ang(P) * 2)) - .06, rad(P) - 1.45), ch, .06); H.torus((0, 4.28, .02), .82, .09, '3a9ab0', k=.01)
    for x, col in ((-.4, 'e2453a'), (.05, 'f2c230'), (.45, '58c24a')): H.ell((x, 4.34, -.86 + abs(x) * .28), (.09, .14, .07), col, k=.01); seg(H, [(x, 4.22, -.92 + abs(x) * .28), (x + .06, 4.1, -.98 + abs(x) * .28), (x + .14, 4.18, -.96 + abs(x) * .28)], .025, .02, 'b8c0c8', k=.0)
    olhos(H, c, r, .4, .08, .58, 'f2a02c', brow='2a6a5c', browUp=.08); nariz(H, c, r, -.14, (.26, .17, .2), '5fb8a0'); boca(H, c, -.48, .74, .24); corado(H, c, r, cor='f08a6a')
    H.add(lambda P: np.maximum(d_ell(P, c + V(0, -.46, -.03), V(1.0, .6, .9)), np.maximum(P[:, 1] - c[1] + .52 - np.abs(P[:, 0]) * .45, P[:, 2] - .3)), 'a8dcc8', .03); H.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 1] * 13 + 1.57 * np.sign(np.sin(ang(P) * 9))) ) - .16, 4.0 - P[:, 1] - .3 * P[:, 2]), '3a8a78', soft=.03)
    for sx in (1, -1): [cone(H, (sx * .95, 3.7, .1), (sx * (1.62 - abs(q) * .1), 3.72 + q * .42, .3), .12, ['f2a03a', 'e2782a'][abs(q)], .02, k=.05) for q in (-1, 0, 1)]; [H.paint(lambda P, x=x: np.maximum(np.abs(P[:, 2] - x + .1 * np.cos(P[:, 1] * 5)) - .03, np.maximum(np.abs(P[:, 1] - 3.3) - .16, .3 - np.abs(P[:, 0]))), '2a6a5c') for x in (-.35, -.2, -.05)]
    L, _ = braco(n, 'L', (.82, 2.62, 0), (1.1, 2.0, -.35), (.5, 2.15, -.98), '3a9ab0', pele, .25, .45, d=(.9, .1, -.3), fecha=True, punho='f7efdc', garra=None); R, _ = braco(n, 'R', (.82, 2.62, 0), (1.12, 2.0, -.35), (.62, 2.3, -1.0), '3a9ab0', pele, .25, .45, d=(-.9, .1, -.3), fecha=True, punho='f7efdc', garra=None)
    seg(R, curva([(.6, 1.6, -.6), (.66, 2.4, -1.12), (1.15, 3.7, -2.4), (1.5, 4.6, -3.8)], 5), .09, .035, 'a8d04a', k=.01); [R.torus(tuple(q), .1, .035, '4a3a2a', k=.0, R=frame(V(.25, .7, -.65) / .99) @ RX) for q in (V(.82, 2.9, -1.6), V(1.0, 3.35, -2.05))]; R.cyl((.78, 2.2, -1.12), .16, .2, '8a94a0', rad=.04, k=.0, R=rotm(rz=np.pi / 2))
    E = Sculpt(n + '__Extra'); f = 'f08a3c'  # o peixe da ponta da linha, com cara de quem vai reclamar
    E.ell((0, 0.9, 0), (.32, .52, .26), f, k=0); E.ell((0, .72, -.1), (.24, .32, .2), 'ffe0b0', k=.06); [cone(E, (0, .45, 0), (s * .34, .02, .02), .14, 'e2572e', .1, k=.05) for s in (1, -1)]; [cone(E, (s * .28, .85, 0), (s * .62, .7, .1), .12, 'e2572e', .06, k=.04) for s in (1, -1)]; E.torus((0, 1.32, -.1), .1, .05, 'ff9aa0', k=.02, R=rotm(rx=.6))
    for s in (1, -1): p, q = Fz(E, s * .14, 1.08); eye(E, p, q, .24, sx=-s)
    E.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 1] * 16) * np.cos(P[:, 0] * 14)) - .12, np.maximum(-P[:, 2] - .06, P[:, 1] - 1.1)), 'd2682a', soft=.03)
    Q = Sculpt(n + '__Pet'); pet_siri(Q, (.05, 4.7, .02)); return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Extra': E, 'Pet': Q}

@reg
def npc_astro():  # Astrogildo Para-Raio: magrelo, capa de chuva amarela, cabelo em pé do último trovão, cata-vento na cabeça
    n = 'npc_astro'; pele = 'e8b48c'; S = Sculpt(n); k = 'f2c02c'
    S.add(lambda P: np.maximum(d_cone(P, V(0, 3.1, 0), V(0, 1.1, 0), .58, 1.0), .95 - P[:, 1]), k, 0); S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .05, P[:, 2]), 'c8961a'); S.paint(lambda P: np.abs(P[:, 1] - 1.12) - .06, 'c8961a')
    for y in (2.9, 2.4, 1.9): S.cyl((.16, y, -.66 - (2.9 - y) * .2), .09, .06, '3a4a6a', rad=.02, k=.0, R=RX)
    for sx in (1, -1): perna(S, sx, .34, '4a5a7a', 'd2453a', y0=1.4, r=.23, bota=True); S.rbox((sx * .5, 1.65, -.66), (.2, .16, .07), .05, 'ffd85a', k=.02, R=rotm(ry=-sx * .5))
    S.torus((0, 3.3, 0), .46, .15, 'ffd85a', k=.06)
    H, c, r = cabeca(n, pele, (0, 4.3, 0), (.84, 1.04, .84)); g = np.random.default_rng(8)
    for i in range(30):
        y = 1 - .95 * (i + .5) / 30; q = np.sqrt(1 - y * y); a = i * 2.39996; d = V(q * np.cos(a), y, q * np.sin(a))
        if d[2] < -.45 and y < .75: continue
        o = c + d * r * .9; m = o + d * .42 + V(g.uniform(-.1, .1), .16, 0); seg(H, [o, m, m + V(d[0] * .3, .42, d[2] * .3)], .17, .04, ['f4f0ff', 'd8d0f0'][i % 2], k=.05)
    H.cap((0, 5.2, 0), (0, 6.3, 0), .06, '8a94a0', k=.02); H.ell((0, 5.35, 0), (.3, .1, .3), '3a4a6a', k=.03)
    olhos(H, c, r, .35, .06, .66, '3a6ad0', brow='d8d0f0', browUp=.18); nariz(H, c, r, -.2, (.13, .24, .26), 'f0a088'); boca(H, c, -.58, .46, .24); corado(H, c, r, -.34, .5)
    for sx in (1, -1): seg(H, curva([(sx * .1, 3.98, -.9), (sx * .42, 4.0, -.88), (sx * .72, 4.2, -.82)], 3), .09, .03, 'f4f0ff', k=.03)
    H.paint(lambda P: d_ell(P, V(.6, 4.75, -.5), V(.22, .18, .3)), '6a5a5a', soft=.12)  # fuligem na testa
    L, _ = braco(n, 'L', (.62, 2.98, 0), (1.0, 2.4, -.25), (.75, 2.9, -.85), k, pele, .2, .8, d=(-.2, .9, -.2), punho='c8961a'); R, _ = braco(n, 'R', (.62, 2.98, 0), (1.05, 2.4, -.2), (1.0, 2.2, -1.0), k, pele, .2, .8, d=(-.7, 0, -.4), fecha=True, punho='c8961a')
    R.cap((1.0, .1, -1.05), (1.0, 3.6, -1.05), .055, '8a5a30', k=.01); [R.torus((1.0, 3.72 + i * .16, -1.05), .13 - .012 * i, .04, 'd87a3a', k=.01) for i in range(5)]; cone(R, (1.0, 4.4, -1.05), (1.0, 5.05, -1.05), .07, 'e8a04a', k=.01); R.ell((1.0, 5.08, -1.05), (.1,) * 3, 'ffe9a0', k=.0)
    E = Sculpt(n + '__Extra')  # galo do cata-vento
    E.cap((-.8, 6.32, 0), (.8, 6.32, 0), .05, '8a94a0', k=0); cone(E, (.78, 6.32, 0), (1.12, 6.32, 0), .16, 'd2453a', k=.01); E.rbox((-.85, 6.32, 0), (.16, .2, .04), .03, 'd2453a', k=.01)
    E.ell((0, 6.72, 0), (.34, .26, .09), '2f3a52', k=.02); cone(E, (.2, 6.8, 0), (.38, 7.12, 0), .14, '2f3a52', .1, k=.05); E.ell((.4, 7.16, 0), (.14, .14, .08), '2f3a52', k=.04); cone(E, (.5, 7.14, 0), (.66, 7.1, 0), .05, 'f2b32e', k=.01); E.ell((.38, 7.32, 0), (.12, .08, .05), 'd2453a', k=.02)
    for i in range(3): seg(E, curva([(-.22, 6.74, 0), (-.5 - i * .04, 6.95 + i * .05, 0), (-.62 + i * .12, 6.75 + i * .26, 0)], 3), .1, .05, ['2f3a52', '4a6a9a', '2f3a52'][i], k=.03)
    E.cap((0, 6.3, 0), (0, 6.5, 0), .05, '8a94a0', k=.01); Q = Sculpt(n + '__Pet'); pet_gato(Q, (-1.25, 0, -.35)); return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Extra': E, 'Pet': Q}

@reg
def npc_nevinha():  # Nevinha: casaco redondo de bala, gorro de pompom, e o carrinho de picolé
    n = 'npc_nevinha'; pele = '8ac8e8'; S = Sculpt(n); k = 'f07ab0'
    for y, q in ((2.5, .78), (2.05, .96), (1.55, 1.04), (1.1, .95)): S.ell((0, y, 0), (q, .36, q * .9), k, k=.05)
    S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .06, P[:, 2]), 'ffe0f0'); [S.ell((.0, y, -z), (.12, .12, .1), '58c2e0', k=.01) for y, z in ((2.5, .72), (2.05, .88), (1.55, .96))]
    for sx in (1, -1): S.cap((sx * .4, 1.0, 0), (sx * .42, .5, 0), .28, '5a4a9a', k=.06); S.cyl((sx * .42, .42, 0), .36, .5, 'fff4e6', rad=.12, k=.03); S.ell((sx * .43, .2, -.18), (.36, .22, .5), '8a5ad0', k=.05)
    for i in range(14): a = i / 14 * TAU; S.ell((np.cos(a) * .6, 2.9 + .04 * np.sin(a * 4), np.sin(a) * .54), (.2, .17, .19), '6ad0c8' if i % 4 < 2 else 'fff4e6', k=.05)
    S.cap((.42, 2.8, -.5), (.55, 2.0, -.95), .17, '6ad0c8', rb=.2, k=.05); S.paint(lambda P: np.maximum(np.abs((P[:, 1] / .3) % 1 - .5) - .24, d_cap(P, V(.42, 2.75, -.55), V(.55, 2.0, -.98), .24)), 'fff4e6', soft=.02)
    H, c, r = cabeca(n, pele, (0, 3.78, 0), (1.04, .96, .95)); H.add(lambda P: np.maximum(d_ell(P, c + V(0, .16, .1), r * 1.13), -(P[:, 2] + .34 + (P[:, 1] - c[1]) * -.5)), 'f4fbff', .02)
    H.add(lambda P: np.maximum(d_ell(P, c + V(0, .22, .06), r * V(1.18, 1.14, 1.2)), 4.18 - P[:, 1] - .1 * P[:, 2]), '8a5ad0', .02)
    H.paint(lambda P: np.maximum(np.abs(((ang(P) * 2.6) % 1) - .5) + np.abs((P[:, 1] - 4.62) * 1.8) - .3, 4.3 - P[:, 1]), 'fff4e6'); H.torus((0, 4.24, .02), 1.13, .17, 'fff4e6', k=.02)
    H.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 16)) - .25, np.abs(P[:, 1] - 4.24) - .2), 'd8cce8', soft=.05); g = np.random.default_rng(2); [H.ell(tuple(V(0, 5.12, .06) + (lambda v: v / np.linalg.norm(v) * .2)(g.normal(size=3))), (.2,) * 3, ['fff4e6', 'ffd0e8'][i % 2], k=.03) for i in range(12)]
    for sx in (1, -1): [H.ell((sx * (1.08 + .06 * (i % 2)), 3.45 - i * .3, -.1), (.21 - .015 * i, .2, .2), 'f4fbff', k=.03) for i in range(4)]; H.ell((sx * 1.1, 2.4, -.1), (.12, .1, .12), '58c2e0', k=.02); cone(H, (sx * 1.1, 2.35, -.1), (sx * 1.14, 2.05, -.12), .14, 'e0f0fa', k=.02); cone(H, (sx * .2, 3.34, -.96), (sx * .22, 3.52, -1.04), .07, 'fffdf4', .02, k=.0); [cone(H, V(sx * (.62 + .1 * i), 3.72 - .16 * i, -.72 + .12 * i), V(sx * (.98 + .08 * i), 3.5 - .2 * i, -.72 + .14 * i), .16, 'f4fbff', .03, k=.05) for i in range(4)]
    olhos(H, c, r, .4, -.04, .68, 'e2508a', brow='f4fbff', browUp=.0); nariz(H, c, r, -.26, (.14, .11, .14), '5a9ac8'); boca(H, c, -.5, .5, .24); corado(H, c, r, -.3, .62, w=.3)
    L, _ = braco(n, 'L', (.74, 2.55, 0), (1.2, 2.1, -.45), (.85, 1.85, -1.15), k, '6ad0c8', .29, .8, d=(0, -.2, -1), fecha=True, punho='fff4e6'); R, _ = braco(n, 'R', (.74, 2.55, 0), (1.2, 2.1, -.45), (.85, 1.85, -1.15), k, '6ad0c8', .29, .8, d=(0, -.2, -1), fecha=True, punho='fff4e6')
    E = Sculpt(n + '__Extra'); z = -2.45  # carrinho: caixa, tampa, roda, guarda-sol, picolés espetados
    E.rbox((0, 1.35, z), (1.05, .62, .72), .14, 'fff4e6', k=0); E.rbox((0, 2.02, z), (1.12, .1, .8), .07, '58c2e0', k=.02); E.paint(lambda P: np.maximum(np.abs((P[:, 0] / .42) % 1 - .5) - .24, np.abs(P[:, 1] - 1.0) - .22), 'f07ab0')
    for sx in (1, -1): E.torus((sx * 1.12, .55, z), .46, .1, '3a3a52', k=.0, R=rotm(rz=np.pi / 2)); [E.cap((sx * 1.12, .55 - .4 * np.sin(a), z - .4 * np.cos(a)), (sx * 1.12, .55 + .4 * np.sin(a), z + .4 * np.cos(a)), .045, 'e8a824', k=.01) for a in (0, 1.05, 2.1)]; seg(E, [(sx * .8, 1.7, z + .6), (sx * .85, 1.85, z + 1.15)], .06, .06, '8a94a0', k=.01)
    E.cap((-.86, 1.85, z + 1.2), (.86, 1.85, z + 1.2), .08, 'e2453a', k=.01); E.cap((1.0, 1.9, z + .35), (1.72, 4.75, z + .35), .07, '8a94a0', k=.01)
    W = rotm(rz=-.25); G = V(1.62, 4.3, z + .35); lo = lambda P: (P - G) @ W; gm = lambda q: np.arctan2(q[:, 2], q[:, 0])  # sombrinha tombada para o lado: não tampa o rosto
    E.add(lambda P: (lambda q: np.maximum(np.maximum(d_ell(q, V(0, 0, 0), V(1.32, .72, 1.32)), -d_ell(q, V(0, -.12, 0), V(1.27, .7, 1.27))), .06 + .06 * np.cos(gm(q) * 8) - q[:, 1]))(lo(P)), 'fff4e6', .0); E.paint(lambda P: (lambda q: np.maximum(np.sin(gm(q) * 4) * .3, -.05 - q[:, 1]))(lo(P)), 'f07ab0'); E.ell(tuple(G + W @ V(0, .76, 0)), (.13,) * 3, 'ffd23a', k=.01)
    for x, col in ((-.7, 'e2453a'), (-.3, '7ac04a'), (.1, 'ffb02a')): E.cap((x, 2.0, z), (x, 2.35, z), .05, 'e0b878', k=.01); E.rbox((x, 2.62, z), (.16, .3, .11), .1, col, k=.01); E.ell((x + .13, 2.88, z), (.09, .1, .15), col, k=.0) if False else None
    p = V(-.05, 1.42, z - .72); E.ell(tuple(p), (.34, .34, .05), 'ffd23a', k=.01); [E.paint(lambda P, s=s: np.linalg.norm(P - p - V(s * .12, .08, -.03), axis=1) - .06, '3a2a4a') for s in (1, -1)]; E.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0] - p[0], P[:, 1] - p[1]) - .19) - .03, P[:, 1] - p[1] + .04) + np.maximum(P[:, 2] - z + .6, 0) * 9, '3a2a4a')
    Q = Sculpt(n + '__Pet'); pet_pinguim(Q, (-.62, 2.12, -2.45)); return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Extra': E, 'Pet': Q}

@reg
def npc_caldo():  # Mestre Caldo: barriga de tacho, bigode de concha, chapéu que é uma panela emborcada
    n = 'npc_caldo'; pele = '8a6ab0'; S = Sculpt(n); k = 'fbf6ea'
    S.ell((0, 2.0, -.12), (1.22, 1.15, 1.1), k, k=0); S.ell((0, 2.75, 0), (.9, .5, .7), k, k=.15)
    for sx in (1, -1): perna(S, sx, .52, '3a3a4a', 'c23a2a', y0=1.1, r=.32); [S.ell((sx * .24, y, -1.18 + abs(y - 2.1) * .42), (.09, .09, .06), 'd2453a', k=.01) for y in (2.75, 2.4, 2.05)]
    S.paint(lambda P: np.maximum(np.abs((P[:, 0] / .26 + P[:, 1] / .26) % 1 - .5) - .3, P[:, 1] - 1.02), '6a6a7a', soft=.02); av = lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) - .95, P[:, 2] + .2), np.maximum(P[:, 1] - 1.75, .9 - P[:, 1])); S.paint(av, 'd2453a'); S.torus((0, 1.72, -.1), 1.2, .07, 'd2453a', k=.01)
    S.paint(lambda P: d_ell(P, V(.35, 1.4, -1.1), V(.2, .15, .4)), '6a2a1a', soft=.03); S.paint(lambda P: d_ell(P, V(.1, 1.22, -1.1), V(.09, .12, .4)), '6a2a1a', soft=.03)
    S.torus((0, 3.02, 0), .52, .15, 'e8a824', k=.04); S.ell((-.1, 2.9, -.62), (.18, .15, .12), 'e8a824', k=.03)
    H, c, r = cabeca(n, pele, (0, 3.85, 0), (1.08, .92, .96)); H.add(lambda P: np.maximum(d_ell(P, c + V(0, .02, .16), r * 1.07), np.maximum(-(P[:, 2] - .02), P[:, 1] - 4.4)), '4a3260', .03)
    H.cyl((0, 4.85, .02), .92, .85, '9aa4b0', rad=.12, k=.02); H.torus((0, 4.42, .02), .95, .09, '7a8490', k=.01); H.ell((0, 5.3, .02), (.86, .16, .86), 'b4bec8', k=.05); H.paint(lambda P: np.maximum(np.abs(P[:, 0] + .5) - .1, np.maximum(P[:, 2], np.abs(P[:, 1] - 4.88) - .28)), 'e8f0f8', soft=.05)
    for sx in (1, -1): seg(H, curva([(sx * .85, 5.05, .3), (sx * 1.3, 5.1, .32), (sx * 1.3, 4.8, .32), (sx * .88, 4.75, .3)], 3), .08, .08, '3a3a4a', k=.02); seg(H, curva([(0, 3.62, -1.04), (sx * .4, 3.6, -1.04), (sx * .82, 3.72, -.86), (sx * 1.02, 4.02, -.82)], 4), .19, .05, '4a3260', k=.05); cone(H, (sx * .95, 4.45, .0), (sx * 1.35, 5.0, -.1), .24, 'f0dcb0', .05, k=.04); cone(H, (sx * .32, 3.3, -.95), (sx * .38, 3.78, -1.24), .12, 'fff4dc', .03, k=.02); cone(H, (sx * 1.0, 3.85, .1), (sx * 1.6, 4.0, .25), .26, pele, .06, k=.06); H.paint(lambda P, sx=sx: d_ell(P, V(sx * .8, 4.22, -.62), V(.13, .1, .3)), '6a4a92', soft=.03)
    olhos(H, c, r, .4, .14, .54, 'f2b32e', brow='4a3260', browUp=.02); nariz(H, c, r, -.08, (.28, .22, .26), 'a888d0'); boca(H, c, -.46, .5, .2); corado(H, c, r, -.12, .72, 'e2705a', .26)
    L, _ = braco(n, 'L', (.98, 2.65, 0), (1.5, 2.1, -.3), (1.15, 1.75, -1.0), k, pele, .29, .5, d=(-.7, .1, -.4), punho='d2453a', garra='f0dcb0'); R, _ = braco(n, 'R', (.98, 2.65, 0), (1.45, 2.4, -.5), (.95, 2.75, -1.35), k, pele, .29, .5, d=(-.7, 0, -.2), fecha=True, punho='d2453a')
    R.cap((1.0, 3.7, -1.2), (.75, 1.2, -1.75), .08, 'a8703a', k=.01); R.ell((.73, 1.05, -1.78), (.24, .3, .12), 'a8703a', k=.05)
    E = Sculpt(n + '__Extra'); z = -2.15  # o tacho borbulhando em cima da lenha
    E.add(lambda P: np.maximum(d_ell(P, V(0, 1.25, z), V(1.15, .95, 1.15)), P[:, 1] - 1.62), '3a3a4a', 0); E.torus((0, 1.62, z), 1.1, .1, '5a5a6e', k=.02); E.carve(lambda P: d_cyl(P, V(0, 1.75, z), .98, .5, .05), '2a1410', k=.02); E.cyl((0, 1.45, z), 1.0, .14, '4a2018', rad=.03, k=.0)
    g = np.random.default_rng(4)
    for i in range(22): a = i * 2.4; q = .86 * np.sqrt((i + .5) / 22); w = (np.cos(a) * q, 1.54, z + np.sin(a) * q); E.ell(w, (.15, .09, .11), '2a0f10', k=.02) if i % 4 else E.cyl(w, .16, .14, ['c8583a', 'e8a05a', '5a9a3a'][i // 4 % 3], rad=.05, k=.01)
    [E.cap((np.cos(a) * 1.0, .14, z + np.sin(a) * 1.0), (np.cos(a) * .12, .3, z + np.sin(a) * .12), .15, ['8a5430', '6e4022'][i % 2], k=.02) for i, a in enumerate(np.arange(6) / 6 * TAU + .3)]
    for i in range(7): a = i / 7 * TAU; cone(E, (np.cos(a) * .55, .22, z + np.sin(a) * .55), (np.cos(a) * .62, .78, z + np.sin(a) * .62), .16, ['ff8a1e', 'ffd23a'][i % 2], k=.03)
    for sx in (1, -1): E.torus((sx * 1.2, 1.4, z), .2, .06, '5a5a6e', k=.01, R=RX)
    Q = Sculpt(n + '__Pet'); pet_rato(Q, (-1.0, 2.92, -.05)); return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Extra': E, 'Pet': Q}

@reg
def npc_severino():  # Severino: saiu de uma xilogravura. Preto e branco com risco de goiva, só a viola tem cor
    n = 'npc_severino'; w = 'f6efdc'; k = '1e1a1c'; S = Sculpt(n)
    S.ell((0, 2.3, 0), (.74, .95, .52), w, k=0); S.add(lambda P: np.maximum(d_ell(P, V(0, 2.3, 0), V(.86, 1.0, .64)), .3 - np.abs(P[:, 0]) - 2 * np.maximum(P[:, 2], 0)), k, .02); S.ell((0, 1.45, 0), (.7, .36, .52), k, k=.06)
    for sx in (1, -1): perna(S, sx, .36, k, 'f6efdc', y0=1.4, r=.25); S.cap((sx * .4, .24, -.55), (sx * .4, .4, -.1), .06, k, k=.01)
    risca = lambda P, f: np.maximum(np.abs((f / .17) % 1 - .5) * .17 - .032, 0 * f - 1)
    S.paint(lambda P: np.maximum(risca(P, P[:, 1] + .5 * np.abs(P[:, 0])), np.maximum(.4 - np.abs(P[:, 0]), 1.75 - P[:, 1])), w, soft=.01); S.paint(lambda P: np.maximum(risca(P, P[:, 1] * .9 + .2 * P[:, 2]), np.maximum(P[:, 1] - 1.25, .4 - P[:, 1])), w, soft=.01)
    H, c, r = cabeca(n, w, (0, 4.0, 0), (.9, 1.0, .86)); H.add(lambda P: np.maximum(d_ell(P, c + V(0, .05, .12), r * 1.06), np.maximum(-(P[:, 2] + .12), P[:, 1] - 4.6)), k, .02); H.paint(lambda P: np.maximum(risca(P, P[:, 1] + .3 * P[:, 0]), .1 - P[:, 2]), w, soft=.01)
    # chapéu de couro com aba virada e estrela
    H.ell((0, 4.8, .05), (.82, .5, .78), k, k=.0); H.add(lambda P: np.maximum(np.abs(P[:, 2] + .42 - .1 * P[:, 0] ** 2) - .08, np.maximum(np.hypot(P[:, 0] / 1.35, (P[:, 1] - 4.72) / .72) - 1, 4.5 - P[:, 1])) * .8, k, .04); H.torus((0, 4.55, .02), .84, .1, k, k=.02)
    def estr(P, p, R0): a = np.arctan2(P[:, 1] - p[1], P[:, 0] - p[0]) + np.pi / 2; q = np.hypot(P[:, 0] - p[0], P[:, 1] - p[1]); m = np.abs(((a / TAU * 5) % 1) - .5) * 2; return np.maximum(q - R0 * (.45 + .55 * m), P[:, 2] + .3)
    for x, R0 in ((0, .26), (-.62, .15), (.62, .15)): H.paint(lambda P, x=x, R0=R0: estr(P, (x, 4.88 - abs(x) * .12), R0), w)
    H.paint(lambda P: np.maximum(np.abs(np.hypot(P[:, 0] / 1.35, (P[:, 1] - 4.72) / .72) - .88) - .035, P[:, 2] + .3), w)
    for sx in (1, -1): p, q = Fz(H, -sx * .36, 4.02); H.__dict__.setdefault('olhos', []).append((p, q, .6, .8)); R = frame(q); H.paint(lambda P, p=p, R=R: d_ell(P, p, V(.3, .2, .4), R), k); H.paint(lambda P, p=p, R=R: d_ell(P, p, V(.23, .13, .4), R), w); H.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .11, k); H.paint(lambda P, p=p, R=R: np.linalg.norm(P - p - R[:, 1] * .04 + R[:, 0] * .04, axis=1) - .035, w)
    for sx in (1, -1): e = [Fz(H, sx * x, y)[0] for x, y in ((.14, 4.3), (.42, 4.4), (.68, 4.28))]; seg(H, e, .07, .05, k, k=.01); seg(H, curva([(0, 3.62, -.96), (sx * .3, 3.66, -.92), (sx * .56, 3.52, -.76)], 3), .1, .03, k, k=.02); [stroke(H, [Fz(H, sx * (.58 + .1 * i), 3.86)[0], Fz(H, sx * (.5 + .1 * i), 3.6)[0]], .02, k) for i in range(3)]
    nariz(H, c, r, -.2, (.17, .24, .26), w); p, q = Fz(H, 0, 3.82); boca(H, c, -.6, .42, 0, .1, k)
    S.torus((0, 3.02, 0), .42, .13, 'd2452e', k=.04); cone(S, (0, 2.95, -.42), (.16, 2.5, -.66), .15, 'd2452e', .06, k=.04)
    L, _ = braco(n, 'L', (.74, 2.85, 0), (1.3, 2.5, -.4), (1.35, 3.0, -.95), k, w, .22, .85, d=(.3, .7, -.5), fecha=True, punho=w); R, _ = braco(n, 'R', (.74, 2.85, 0), (1.2, 2.2, -.35), (.5, 2.0, -1.05), k, w, .22, .85, d=(-.9, -.1, -.2), punho=w)
    for A in (L, R): A.paint(lambda P: np.maximum(risca(P, P[:, 1] * .8 + P[:, 2]), np.abs(P[:, 0]) - 1.6) + np.where(np.abs(P[:, 0]) > 0, 0, 0), k, soft=.0) if False else None
    E = Sculpt(n + '__Extra'); m = 'd8862e'; D = rotm(rz=.42); o = V(.28, 1.95, -.82); at = lambda u, v, t=0.: tuple(o + D @ V(-u, v * 1., t) if False else o + V(-u * np.cos(.42) - v * np.sin(.42) * 0, u * np.sin(.42) + v, t))
    E.ell(at(.0, 0), (.66, .58, .2), m, k=0, R=rotm(rz=-.42)); E.ell(at(.72, 0), (.5, .46, .19), m, k=.12, R=rotm(rz=-.42)); E.paint(lambda P: np.linalg.norm(P - V(*at(.42, 0, -.2)), axis=1) - .2, '4a200c'); E.paint(lambda P: np.abs(np.linalg.norm(P - V(*at(.42, 0, -.2)), axis=1) - .25) - .025, 'f6efdc')
    E.rbox(at(1.75, 0, -.08), (.72, .1, .06), .04, '6a3214', k=.02, R=rotm(rz=-.42)); E.rbox(at(2.55, 0, -.06), (.22, .16, .06), .05, 'd2452e', k=.02, R=rotm(rz=-.42)); [E.ell(at(2.42 + .13 * i, s * .22, -.06), (.06, .06, .06), 'f2c230', k=.01) for i in range(3) for s in (1, -1)]
    E.rbox(at(-.28, 0, -.22), (.06, .24, .05), .03, '6a3214', k=.01, R=rotm(rz=-.42)); [E.cap(at(-.28, y, -.27), at(2.4, y * .6, -.17), .018, 'fff6e0', k=.0) for y in (-.12, -.04, .04, .12)]
    Q = Sculpt(n + '__Pet'); pet_tatu(Q, (-1.3, 0, -.45)); return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Extra': E, 'Pet': Q}

@reg
def npc_genaro():  # Genaro: espantalho aposentado, saco de juta remendado, e o corvo que devia ter medo dele
    n = 'npc_genaro'; j = 'd8b478'; S = Sculpt(n)
    S.ell((0, 2.3, 0), (.8, .98, .6), 'b8432e', k=0); xadrez(S, lambda P: 1.5 - P[:, 1], 'e8a05a', .34); S.ell((0, 1.42, 0), (.74, .4, .58), '4a6a9a', k=.06)
    for sx in (1, -1): S.cap((sx * .36, 1.35, 0), (sx * .42, .55, -.05), .3, '4a6a9a', rb=.27, k=.08); [cone(S, (sx * .42, .55, -.05), (sx * .42 + np.cos(a) * .24, .06, -.05 + np.sin(a) * .24), .08, 'f0cc62', k=.02) for a in np.arange(9) / 9 * TAU]; S.cap((sx * .5, 3.05, -.3), (sx * .42, 1.5, -.62), .1, '4a6a9a', k=.02); S.cyl((sx * .44, 1.72, -.72), .11, .06, 'f2c230', rad=.02, k=.0, R=RX)
    S.rbox((0, 1.75, -.58), (.42, .32, .08), .06, '4a6a9a', k=.03); S.rbox((.38, 1.12, -.34), (.17, .17, .05), .04, 'e8c04a', k=.01, R=rotm(rz=.2)); S.paint(lambda P: np.maximum(np.abs(np.abs(P[:, 0] - .38) - .14) - .02, np.maximum(np.abs(P[:, 1] - 1.12) - .2, P[:, 2])) + np.where((P[:, 1] * 14) % 2 < 1, 0, 1), '7a4a2a')
    [cone(S, (np.cos(a) * .3, 3.02, np.sin(a) * .26), (np.cos(a) * .72, 2.86 + .1 * np.sin(a * 5), np.sin(a) * .62), .09, ['f0cc62', 'd8a83e'][i % 2], k=.02) for i, a in enumerate(np.arange(18) / 18 * TAU)]
    H, c, r = cabeca(n, j, (0, 3.92, 0), (.98, .96, .92)); H.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 1] * 22) * np.sin((P[:, 0] + P[:, 2]) * 22)) - .16, 0 * P[:, 0] - 1), 'c49c5c', soft=.12)
    ch = '7a5230'; H.add(lambda P: np.maximum(np.abs(P[:, 1] - 4.5 + .09 * np.sin(ang(P) * 3 + .6) + .1 * (rad(P) - .8)) - .065, rad(P) - 1.62), ch, .03); H.add(lambda P: d_cone(P, V(0, 4.6, 0), V(.28, 5.55, .22), .82, .34), ch, .06); H.ell((.42, 5.7, .3), (.34, .22, .3), ch, k=.14); H.torus((0, 4.68, .0), .86, .09, 'd2453a', k=.01); H.rbox((-.42, 5.02, -.62), (.2, .19, .06), .04, '4a8a5a', k=.01, R=rotm(ry=.6, rz=.15)); [cone(H, (np.cos(a) * .85, 4.42, np.sin(a) * .8), (np.cos(a) * 1.12, 4.05 + .08 * np.sin(i * 2.), np.sin(a) * 1.05), .08, 'f0cc62', k=.02) for i, a in enumerate(np.linspace(-.35, np.pi + .35, 12))]
    p, q = Fz(H, -.4, 3.98); olho(H, p, q, .72, iris='4a8a3a'); p2, q2 = Fz(H, .4, 3.98); H.cyl(tuple(p2 + q2 * .03), .27, .1, 'd2453a', rad=.04, k=.0, R=frame(q2) @ RX); [H.paint(lambda P, a=a, b=b: np.linalg.norm(P - p2 - V(a * .08, b * .08, -.05), axis=1) - .035, '3a1218') for a in (1, -1) for b in (1, -1)]; H.olhos.append((p2, q2, .01, 1.0))
    seg(H, curva([Fz(H, -.62, 4.46)[0], Fz(H, -.36, 4.52)[0], Fz(H, -.14, 4.36)[0]], 3), .06, .05, '8a5a30', k=.02)
    cone(H, (0, 3.8, -.88), (0, 3.7, -1.42), .15, 'f08a2c', .05, k=.02); L_ = [Fz(H, x, 3.42 - .1 * np.cos(x * 7) * 1.)[0] for x in np.linspace(-.52, .52, 11)]; stroke(H, L_, .035, '5a3018'); [stroke(H, [a + V(0, .1, 0), a - V(0, .1, 0)], .024, '5a3018') for a in L_[1::2]]; corado(H, c, r, -.2, .68, 'e8805a', .26)
    for ld, s in (('L', -1), ('R', 1)):
        A = Sculpt(n + '__Arm' + ld); A.cap((s * .78, 2.8, 0), (s * 1.55, 2.85, -.1), .27, 'b8432e', rb=.3, k=0); A.paint(lambda P: np.abs((P[:, 0] / .34) % 1 - .5) - .2, 'e8a05a', soft=.02); A.paint(lambda P: np.abs((P[:, 1] / .34) % 1 - .5) - .16, 'e8a05a', soft=.02)
        A.cap((s * 1.5, 2.85, -.1), (s * 1.95, 2.88, -.14), .08, '8a5a30', k=.02); A.torus((s * 1.58, 2.86, -.1), .24, .06, 'c89a5a', k=.02, R=rotm(rz=np.pi / 2)); [cone(A, (s * 1.62, 2.86, -.1), (s * 2.12, 2.86 + np.sin(a) * .3, -.1 + np.cos(a) * .3), .09, ['f0cc62', 'd8a83e'][i % 2], k=.02) for i, a in enumerate(np.arange(10) / 10 * TAU)]
        if s > 0: R = A
        else: L = A
    E = Sculpt(n + '__Pet'); f = '2c2a3e'; E.ell((-1.35, 3.6, -.06), (.28, .28, .44), f, k=0, R=rotm(rx=.35)); E.ell((-1.35, 3.95, -.38), (.23, .23, .23), f, k=.1); cone(E, (-1.35, 3.92, -.56), (-1.35, 3.84, -.96), .11, 'f2a02c', .03, k=.02); cone(E, (-1.35, 3.55, .28), (-1.35, 3.5, .82), .2, '1e1c2c', .12, k=.06); [E.ell((-1.35 + s * .24, 3.62, .04), (.1, .2, .38), '44415c', k=.04, R=rotm(rx=.35)) for s in (1, -1)]; [E.cap((-1.35 + s * .12, 3.4, -.08), (-1.35 + s * .12, 3.12, -.12), .035, 'f2a02c', k=.01) for s in (1, -1)]; [cone(E, (-1.35, 4.12, -.36), (-1.35 + s * .1, 4.38, -.24), .06, f, k=.03) for s in (-1, 0, 1)]
    for s in (1, -1): p, q = Fz(E, -1.35 + s * .11, 4.0); eye(E, p, q, .24, sx=-s, iris='f2c230')
    return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Pet': E}

@reg
def npc_lume():  # Lume: menina da capa de noite, coque duplo, lampião de vaga-lume e o vidro na outra mão
    n = 'npc_lume'; pele = 'a8683e'; S = Sculpt(n); k = '2c3468'
    S.add(lambda P: np.maximum(d_cone(P, V(0, 2.6, .05), V(0, 1.0, .08), .52, 1.05), .82 + .07 * np.sin(ang(P) * 8) - P[:, 1]), k, 0); g = np.random.default_rng(6)
    for i in range(26): a = g.uniform(0, TAU); y = g.uniform(1.0, 2.6); q = V(np.cos(a) * (1.35 - .3 * y + .15), y, np.sin(a) * (1.35 - .3 * y + .15)); q = q - S.normal(q[None])[0] * S.sdf(q[None])[0]; s = g.uniform(.04, .085); S.paint(lambda P, q=q, s=s: np.minimum(d_ell(P, q, V(s * 2.2, s * .5, s * 2.2)), d_ell(P, q, V(s * .5, s * 2.2, s * .5))), 'ffe88a')
    S.paint(lambda P: np.abs(P[:, 1] - 1.04 - .07 * np.sin(ang(P) * 8)) - .06, 'ffd23a'); S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .16 - .1 * (2.6 - P[:, 1]), P[:, 2] + .1), 'f6e8d0')
    for sx in (1, -1): perna(S, sx, .3, pele, '7a4a9a', y0=.95, r=.19); S.torus((sx * .32, .5, 0), .2, .07, 'f6e8d0', k=.02)
    S.torus((0, 2.72, 0), .42, .14, '4a58a0', k=.05); S.ell((0, 2.62, -.46), (.13, .13, .08), 'ffd23a', k=.01)
    H, c, r = cabeca(n, pele, (0, 3.62, 0), (1.02, .98, .94)); cb = '241628'
    H.add(lambda P: np.maximum(d_ell(P, c + V(0, .1, .1), r * 1.12), -(P[:, 2] + .4 + (P[:, 1] - c[1]) * -.6)), cb, .03)
    for sx in (1, -1): [H.ell((sx * .72 + np.cos(a) * .2, 4.62 + np.sin(a) * .2, .12), (.28, .28, .3), cb, k=.04) for a in np.arange(5) / 5 * TAU]; H.torus((sx * .6, 4.36, .1), .27, .07, 'ffd23a', k=.01, R=rotm(rz=-sx * .5)); [H.ell((sx * (.2 + .22 * i), 4.4 - .13 * i, -.72 + .06 * i), (.2, .19, .15), cb, k=.05) for i in range(3)]
    olhos(H, c, r, .4, -.02, .74, 'e8a01e', brow=cb, browUp=-.04); nariz(H, c, r, -.27, (.13, .1, .12), pele); boca(H, c, -.52, .42, .2); corado(H, c, r, -.32, .62, 'e2606a')
    p, q = Fz(H, -.62, 3.42); H.rbox(tuple(p), (.15, .06, .05), .03, 'f6d8b0', k=.0, R=frame(q) @ rotm(rz=.5))
    L, _ = braco(n, 'L', (.5, 2.38, 0), (.88, 1.95, -.4), (.55, 2.05, -1.0), '4a58a0', pele, .18, .55, d=(.4, .5, -.4), punho='ffd23a'); R, _ = braco(n, 'R', (.5, 2.38, 0), (.95, 2.3, -.45), (1.15, 2.75, -.95), '4a58a0', pele, .18, .55, d=(0, .3, -.8), fecha=True, punho='ffd23a')
    # vidro com tampa furada
    L.cyl((-.52, 2.42, -1.12), .25, .56, 'bfe8e0', rad=.1, k=.0); L.cyl((-.52, 2.76, -1.12), .2, .12, 'd2453a', rad=.03, k=.0); [L.paint(lambda P, a=a: np.linalg.norm(P - V(-.52 + np.cos(a) * .22, 2.38 + .13 * np.sin(a * 2.3), -1.12 + np.sin(a) * .22), axis=1) - .09, 'f2ff6a', soft=.06) for a in np.arange(7) / 7 * TAU]
    R.torus((1.15, 2.5, -1.08), .2, .035, '8a6a2a', k=.0, R=RX); R.cyl((1.15, 2.26, -1.08), .24, .12, 'b8862e', rad=.04, k=.02); R.cyl((1.15, 1.92, -1.08), .23, .52, 'fff3a0', rad=.08, k=.0); R.cyl((1.15, 1.62, -1.08), .27, .12, 'b8862e', rad=.04, k=.0); [R.cap((1.15 + np.cos(a) * .25, 2.22, -1.08 + np.sin(a) * .25), (1.15 + np.cos(a) * .25, 1.64, -1.08 + np.sin(a) * .25), .035, 'b8862e', k=.0) for a in np.arange(4) / 4 * TAU + .78]
    for sx in (1, -1):
        cone(H, (sx * .95, 3.55, .05), (sx * 1.55, 3.95, .2), .2, pele, .03, k=.05); seg(H, curva([(sx * .2, 4.62, -.2), (sx * .3, 5.2, -.3), (sx * .62, 5.45, -.5)], 4), .045, .035, cb, k=.02); H.ell((sx * .64, 5.47, -.52), (.14,) * 3, 'f2ff6a', k=.0)
    E = Sculpt(n + '__Extra')  # asas: duas de cada lado, nervura dourada
    for sx in (1, -1):
        for (y, L1, an, W) in ((2.35, 1.15, .75, .5), (1.95, .85, -.1, .4)):
            D = rotm(rz=sx * an); o = V(sx * .2, y, .55); c0 = o + D @ V(sx * L1, 0, .12); E.ell(tuple(c0), (L1, W, .045), 'c8f0ff', k=.02, R=D)
            E.paint(lambda P, c0=c0, D=D, L1=L1, W=W: np.abs(np.hypot(((P - c0) @ D)[:, 0] / L1, ((P - c0) @ D)[:, 1] / W) - .93) * W - .035, 'ffd23a')
            for t in (-.5, 0, .5): E.paint(lambda P, a=o, b=c0 + D @ V(sx * L1 * .75, t * W, 0): d_cap(P, a, b, .028), '7ac0f0')
            E.paint(lambda P, c0=c0, D=D, L1=L1, sx=sx: d_ell(P, c0 + D @ V(sx * L1 * .5, 0, 0), V(L1 * .24, .15, .3), D), 'f8d0ff', soft=.08)
    E.ell((0, 2.15, .5), (.2, .4, .14), 'ffd23a', k=.03); Q = Sculpt(n + '__Pet'); pet_vagalume(Q, (-1.3, 3.0, -.4)); return {'body': S, 'Head': H, 'ArmL': L, 'ArmR': R, 'Extra': E, 'Pet': Q}

if __name__ == '__main__':
    for nm in sys.argv[1:]: salva(nm)

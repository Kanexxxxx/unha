# Leva 4 — bichos e assombrações do Brasil, os sombrios. Uso: python3 chars4.py nomes...
from base4 import *

@reg
def oncapreta():  # onça preta: as rosetas são constelações
    S = Sculpt('oncapreta'); f = '232038'; g = '37325a'
    S.ell((0, 2.0, 1.0), (1.3, 1.2, 1.85), f, k=0); S.ell((0, 3.35, -1.25), (1.5, 1.22, 1.2), f, k=.3); S.ell((0, 2.55, -.2), (1.15, 1.1, 1.0), f, k=.35)
    for sx in (1, -1):
        S.ell((sx * .85, 2.55, .05), (.62, .85, .75), f, k=.2); S.ell((sx * .95, 1.6, 1.95), (.6, .95, .85), f, k=.18)
        seg(S, curva([(sx * .95, 1.9, -.1), (sx * 1.05, 1.05, .05), (sx * 1.0, .4, -.35)]), .48, .38, f, k=.12); seg(S, curva([(sx * 1.05, 1.3, 2.2), (sx * 1.1, .8, 2.55), (sx * 1.1, .35, 2.1)]), .42, .36, f, k=.12)
        for z in (-.55, 1.9): S.ell((sx * 1.03, .27, z), (.5, .3, .6), g, k=.1); garras(S, (sx * 1.03, .2, z - .48), 3, .3, .085, 'f2e6c0', abre=.27)
        S.ell((sx * 1.05, 4.4, -.95), (.48, .52, .26), f, k=.12, R=rotm(rz=-sx * .35)); S.carve(lambda P, sx=sx: d_ell(P, V(sx * 1.05, 4.42, -1.2), V(.28, .32, .18)), '6a4a8a', k=.05)
        S.cap((sx * .28, 3.72, -2.28), (sx * 1.05, 4.02, -2.02), .2, f, rb=.15, k=.12)
        S.ell((sx * .34, 2.86, -2.4), (.42, .33, .36), g, k=.1)
        for q in (-1, 0, 1): seg(S, curva([(sx * .55, 2.86 + q * .08, -2.6), (sx * 1.25, 2.95 + q * .2, -2.65), (sx * 1.85, 2.8 + q * .36, -2.4)], 4), .034, .016, 'cfd8ff', k=.01)
    S.ell((0, 2.62, -2.2), (.52, .3, .4), g, k=.1); S.ell((0, 3.12, -2.62), (.24, .17, .16), '120c18', k=.04)
    S.carve(lambda P: d_ell(P, V(0, 2.6, -2.62), V(.44, .14, .5)), '4a1024', k=.04); dentes(S, [(.28, 2.68, -2.62), (-.28, 2.68, -2.62)], .42, .1); dentes(S, [(.1, 2.66, -2.68), (-.1, 2.66, -2.68)], .13, .05)
    for sx in (1, -1): p, n = Fz(S, -sx * .62, 3.42); brasa(S, p, n, 1.0, '2ee88a', sx, .28)
    r = np.random.default_rng(3)  # rosetas falhadas, violeta apagado
    for i in range(46):
        a = r.uniform(0, TAU); z = r.uniform(-.5, 2.8); y = r.uniform(.9, 3.2); c = V(np.sign(np.cos(a)) * 1.2, y, z) if i % 3 else V(r.uniform(-.8, .8), 3.1, z); c = c - S.normal(c[None])[0] * S.sdf(c[None])[0]; R0 = r.uniform(.17, .27); f0 = r.uniform(0, TAU); dentro = abs(c[0]) > .85 and 1.45 < c[1] < 3.1 and z > -.4
        if dentro: continue
        S.paint(lambda P, c=c, R0=R0, f0=f0: np.maximum(np.abs(np.linalg.norm(P - c, axis=1) - R0) - .055, .35 - np.abs(np.sin(np.arctan2(P[:, 1] - c[1], P[:, 2] - c[2] + P[:, 0] - c[0]) * 1.5 + f0))), '5b4f96')
    for sx in (1, -1):  # constelação: estrelas ligadas por fio de luz
        T = [(2.95, -.1), (2.5, .45), (2.75, 1.05), (2.2, 1.5), (2.45, 2.1), (1.65, 2.3)]; Q = []
        for y, z in T: c = V(sx * 1.6, y, z); [c := c - S.normal(c[None])[0] * S.sdf(c[None])[0] for _ in range(3)]; Q.append(c)
        for a, b in zip(Q, Q[1:]): S.paint(lambda P, a=a, b=b: d_cap(P, a, b, .035), '8fd0ff')
        for i, c in enumerate(Q): S.paint(lambda P, c=c: np.linalg.norm(P - c, axis=1) - .15, '7a8cf0', soft=.12); S.paint(lambda P, c=c, s=.13 + .04 * (i % 2): np.linalg.norm(P - c, axis=1) - s, 'fff4c4')
    p, n = Fz(S, 0, 4.12); S.paint(lambda P, p=p: np.maximum(np.linalg.norm(P - p, axis=1) - .3, .27 - np.linalg.norm(P - p - V(.14, .1, 0), axis=1)), 'fff0b0')  # lua na testa
    T = Sculpt('oncapreta__Tail'); seg(T, curva([(0, 2.1, 2.7), (.2, 1.9, 3.5), (.35, 2.6, 4.2), (.1, 3.6, 4.15), (-.25, 4.2, 4.5)]), .26, .2, f, k=.05); T.ell((-.3, 4.35, 4.6), (.3, .34, .3), g, k=.1)
    for y in (2.9, 3.35, 3.8): T.paint(lambda P, y=y: np.maximum(np.abs(P[:, 1] - y) - .08, 3.6 - P[:, 2]), '5b4f96')
    T.paint(lambda P: np.linalg.norm(P - V(-.3, 4.45, 4.6), axis=1) - .36, 'fff0b0', soft=.2); return {'body': S, 'Tail': T}

@reg
def rasgamortalha():  # coruja agourenta: capa rasgada e tesoura enferrujada
    S = Sculpt('rasgamortalha'); f = '3a3444'; b = 'efe6d4'
    S.ell((0, 2.5, 0), (1.55, 2.0, 1.35), f, k=0); S.ell((0, 4.75, -.1), (1.62, 1.35, 1.25), '4c4356', k=.25); S.ell((0, 2.2, -.55), (1.15, 1.5, .95), 'b9ab98', k=.1)
    r = np.random.default_rng(2)
    for i in range(34): x = r.uniform(-1, 1); y = r.uniform(.95, 3.3); p, n = Fz(S, x, y); S.paint(lambda P, p=p: d_ell(P, p, V(.06, .13, .4)), '5a4c5c')
    # disco do rosto em coração, fundo
    def cor(P, e=0.): x = np.abs(P[:, 0]); y = P[:, 1] - 4.72; return np.maximum(np.minimum(np.hypot(x - .66, y - .12) - .78 - e, np.maximum(np.abs(x * .8 + (y + .35) * .62) - .72 - e, y - .3)), np.maximum(P[:, 2] + .55, 4.0 - e - P[:, 1] + .35 * np.abs(P[:, 0])))
    S.carve(lambda P: np.maximum(cor(P), -(P[:, 2] + 1.1) - 9), b, k=.12) if False else None
    S.paint(lambda P: cor(P, .13), '1a1220'); S.paint(cor, b); S.paint(lambda P: np.maximum(cor(P), .55 - np.hypot(np.abs(P[:, 0]) - .62, P[:, 1] - 4.78)), 'd8c8b0', soft=.35)
    for sx in (1, -1):
        p, n = Fz(S, -sx * .6, 4.8); S.paint(lambda P, p=p: d_ell(P, p, V(.56, .64, .5), rotm(rz=.3 if p[0] > 0 else -.3)), '6a4a58', soft=.14); S.olhos = getattr(S, 'olhos', []) + [(p, n, 1.05, 1.0)]
        S.paint(lambda P, p=p: d_ell(P, p, V(.43, .5, .5)), '0a060c'); S.paint(lambda P, p=p: np.linalg.norm(P - p - V(0, -.03, 0), axis=1) - .19, 'ff3a2e', soft=.12); S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .085, 'ffe9a0')
        S.add(lambda P, sx=sx: d_cone(P, V(sx * .85, 5.7, -.1), V(sx * 1.55, 6.75, .25), .42, .04), '4c4356', .12); S.cap((sx * .15, 5.32, -1.28), (sx * 1.15, 5.7, -.95), .15, '4c4356', rb=.07, k=.08)
        for q in (-1, 0, 1): seg(S, curva([(sx * .6 + q * .2, .55, -.35), (sx * .6 + q * .32, .4, -.85), (sx * .6 + q * .34, .06, -1.05)], 3), .14, .04, 'd8a03c', k=.04)
        S.cap((sx * .6, 1.1, -.1), (sx * .6, .5, -.3), .22, 'd8a03c', k=.08)
    seg(S, curva([(0, 4.75, -1.15), (0, 4.45, -1.55), (0, 4.02, -1.5)], 4), .24, .05, 'c89a48', k=.04)
    # capa: pano grosso com barra rasgada e gola alta
    def capa(P):
        a = np.arctan2(P[:, 0], P[:, 2]); u = np.abs(a); y = P[:, 1]; t = np.clip((3.9 - y) / 3.6, 0, 1.2); R0 = 1.35 + .75 * t + .1 * np.cos(a * 9) * t; barra = .35 + .38 * np.abs(((a * 3.1) % 1) * 2 - 1) + .22 * np.sin(a * 5.3)
        return np.maximum(np.maximum(np.abs(np.hypot(P[:, 0] / 1.05, P[:, 2]) - R0) - .075, np.maximum(u - 2.25, barra - y)), y - 3.95) * .75
    S.add(capa, '1d1826', .03); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] / 1.05, P[:, 2]) - (1.33 + .75 * np.clip((3.9 - P[:, 1]) / 3.6, 0, 1.2)), np.maximum(P[:, 1] - 3.8, np.where(np.hypot(P[:, 0], P[:, 2]) > 1.62, -1, 1))), '7a1f36')
    seg(S, [(np.sin(a) * 1.42, 3.92 + .25 * np.cos(a) * -1, np.cos(a) * 1.3) for a in np.linspace(-2.45, 2.45, 13)], .2, .2, '2a2236', k=.06)
    for i in range(26): a = r.uniform(-2.1, 2.1); y = r.uniform(.9, 3.5); t = (3.9 - y) / 3.6; q = V(np.sin(a) * (1.45 + .75 * t), y, np.cos(a) * (1.4 + .75 * t)); S.paint(lambda P, q=q: np.maximum(np.minimum(d_cap(P, q - V(.09, .09, 0), q + V(.09, .09, 0), .022), d_cap(P, q - V(-.09, .09, 0), q + V(-.09, .09, 0), .022)), 0), '8a7a9a')
    # tesoura de costura no pescoço
    S.ell((0, 3.55, -1.32), (.2, .2, .16), 'd8a03c', k=.02)
    for sx in (1, -1): S.torus((sx * .33, 3.12, -1.5), .25, .075, '9a4a2c', k=.02, R=rotm(rx=np.pi / 2)); S.add(lambda P, sx=sx: np.maximum(d_cone(P, V(sx * .2, 2.95, -1.5), V(-sx * .26, 1.45, -1.62), .16, .03), np.abs(P[:, 2] + 1.55 + sx * .035) - .07), 'a8a4b0', .01)
    S.ell((0, 2.52, -1.62), (.1, .1, .08), 'd8a03c', k=.01); S.paint(lambda P: np.maximum(d_cap(P, V(0, 2.75, -1.6), V(0, 1.5, -1.66), .3), np.maximum(np.sin(P[:, 1] * 9 + P[:, 0] * 6) + .55, P[:, 2] + 1.45)), '9a5a3c', soft=.3)
    return S

@reg
def lobisomem():  # curvado, camisa xadrez em trapos, corrente arrebentada
    S = Sculpt('lobisomem'); f = '4a4654'; e = '6b6474'; x = 'a83236'
    S.ell((0, 2.65, .55), (1.45, 1.35, 1.2), x, k=0); S.ell((0, 1.7, .5), (1.05, .8, .9), f, k=.15); S.ell((0, 3.75, .55), (1.2, .85, .95), f, k=.2)
    xad = lambda P: np.maximum(np.maximum(np.where((P[:, 1] > 1.95 + .22 * np.abs(((ang(P) * 2.2) % 1) * 2 - 1)) & (P[:, 1] < 3.62), -1, 1), 1.02 - np.hypot(P[:, 0], P[:, 2] - .55) - 9), -9)
    S.paint(lambda P: np.maximum(xad(P), np.abs(((P[:, 0] + 9) % .62) - .31) - .1), '4a1220'); S.paint(lambda P: np.maximum(xad(P), np.abs(((P[:, 1] + 9) % .62) - .31) - .1), '4a1220'); S.paint(lambda P: np.maximum(xad(P), np.minimum(np.abs(((P[:, 0] + 9) % .62)) - .02, np.abs(((P[:, 1] + 9) % .62)) - .02)), 'f0c8a0')
    pelo(S, (0, 3.75, .6), (1.15, .8, .9), 34, .75, f, 5, lambda d: d[1] > -.3 and d[2] > -.6, cai=.2, ponta='8d8698'); S.paint(lambda P: np.maximum(d_ell(P, V(0, 2.75, -.7), V(.62, .8, .5)), 0 * P[:, 0] - 1), '8d8698', soft=.12)
    # cabeça comprida, projetada para a frente
    S.ell((0, 4.25, -.85), (1.3, 1.05, 1.1), f, k=.2); S.cap((0, 4.05, -1.4), (0, 3.85, -2.55), .72, f, rb=.5, k=.2); S.ell((0, 4.15, -2.95), (.25, .2, .2), '120c16', k=.05)
    S.carve(lambda P: np.maximum(d_ell(P, V(0, 3.55, -2.35), V(.95, .24, .95)), P[:, 2] + 1.45), '5a1424', k=.05); S.cap((0, 3.38, -1.4), (0, 3.12, -2.45), .46, e, rb=.33, k=.08)
    for sx in (1, -1):
        dentes(S, [(sx * .44, 3.72, -1.75), (sx * .42, 3.7, -2.08), (sx * .38, 3.7, -2.72)], .3, .085); dentes(S, [(sx * .3, 3.36, -2.6), (sx * .38, 3.4, -1.9)], .27, .075, dy=1); dentes(S, [(sx * .4, 3.74, -2.45)], .5, .12)
        S.add(lambda P, sx=sx: d_cone(P, V(sx * .75, 4.95, -.6), V(sx * 1.45, 6.2, -.15), .5, .05), f, .12); S.carve(lambda P, sx=sx: d_cone(P, V(sx * .8, 5.05, -.98), V(sx * 1.35, 5.95, -.5), .28, .04), '9a5a68', k=.05)
        S.cap((sx * .22, 4.62, -1.88), (sx * .98, 4.95, -1.5), .2, f, rb=.13, k=.08)
        # braço comprido e mão de garra
        seg(S, curva([(sx * 1.25, 3.3, .3), (sx * 1.95, 2.5, .1), (sx * 1.85, 1.3, -.5)]), .5, .36, f, k=.1); S.ell((sx * 1.8, .95, -.75), (.46, .42, .5), e, k=.12); garras(S, (sx * 1.8, .8, -1.05), 4, .62, .13, '2a2230', d=(0, -.75, -.7), abre=.25)
        S.ell((sx * 1.42, 3.1, .3), (.62, .6, .6), x, k=.08); S.paint(lambda P, sx=sx: np.maximum(d_ell(P, V(sx * 1.45, 3.1, .3), V(.72, .7, .7)), np.abs(((P[:, 1] + 9) % .62) - .31) - .1), '4a1220')
        S.ell((sx * .75, 1.2, .55), (.58, .75, .7), f, k=.15); seg(S, [(sx * .8, .8, .75), (sx * .85, .35, .6)], .34, .28, f, k=.08); S.ell((sx * .85, .25, .1), (.4, .26, .75), e, k=.1); garras(S, (sx * .85, .2, -.5), 3, .32, .09, '2a2230', abre=.24)
        pelo(S, (sx * 1.9, 1.9, -.15), (.42, .5, .42), 9, .42, f, 7 + sx, cai=.9, base=.17, ponta='8d8698')
    for i in range(4): S.torus((1.9 + (i % 2) * .06, 1.42 - i * .0 - .0, -.42), .47, .1, '9aa0ac', k=.01, R=rotm(rx=.35)) if i == 0 else S.torus((2.3 + .05 * i, 1.45 - i * .27, -.45), .15, .05, '9aa0ac', k=.0, R=rotm(rx=np.pi / 2 * (i % 2), rz=.3))
    pelo(S, (0, 4.3, -.75), (1.3, 1.0, 1.0), 40, .5, f, 9, lambda d: d[2] > -.35 and d[1] > -.85, cai=.5, base=.22, ponta='8d8698')
    for sx in (1, -1): p, n = Fz(S, -sx * .56, 4.5); brasa(S, p, n, .92, 'ffc21e', sx, .42)
    T = Sculpt('lobisomem__Tail'); seg(T, curva([(0, 1.7, 1.3), (.1, 1.5, 2.1), (.25, 2.2, 2.8)]), .3, .4, f, k=.1); pelo(T, (.2, 2.0, 2.6), (.4, .6, .5), 20, .6, f, 4, cai=-.3, ponta='8d8698'); return {'body': S, 'Tail': T}

@reg
def mapinguari():  # um olho só, a boca é na barriga
    S = Sculpt('mapinguari'); f = '5a2f26'; e = '7a4532'
    S.ell((0, 3.0, .2), (2.0, 2.35, 1.6), f, k=0); S.ell((0, 5.5, -.25), (1.25, 1.1, 1.05), f, k=.4)
    pelo(S, (0, 3.2, .25), (2.0, 2.3, 1.6), 90, 1.0, f, 3, lambda d: d[2] > -.35, cai=1.1, base=.3, ponta='9a5c3a'); pelo(S, (0, 5.55, -.15), (1.25, 1.1, 1.0), 34, .8, f, 8, lambda d: d[2] > -.45 and d[1] > -.6, cai=.2, base=.26, ponta='9a5c3a')
    # boca vertical da barriga
    c = V(0, 2.85, 0); boca = lambda P, e=0.: np.hypot((P[:, 0]) / (1.02 + e), (P[:, 1] - 2.75) / (1.55 + e)) - 1
    S.carve(lambda P: d_ell(P, V(0, 2.75, -1.55), V(.98, 1.5, 1.05)), '4a0f1e', k=.14); S.paint(lambda P: np.maximum(d_ell(P, V(0, 2.75, -1.55), V(1.16, 1.68, 1.3)), .02 + boca(P, 0) * -1), 'b04a4a', soft=.06)
    S.ell((0, 1.95, -.85), (.5, .62, .42), 'd85a70', k=.08); S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .035, np.linalg.norm(P - V(0, 1.95, -.95), axis=1) - .7), '9a2c48', soft=.04)
    for i in range(16):
        a = i / 16 * TAU + .2; o = V(np.cos(a) * .98, 2.75 + np.sin(a) * 1.5, -1.28 - .12 * np.cos(a * 2)); cone(S, o + V(np.cos(a) * .06, np.sin(a) * .06, .12), o - V(np.cos(a) * (.42 if i % 2 else .3), np.sin(a) * (.5 if i % 2 else .34), .12), .17 if i % 2 else .13, 'efe0b8', k=.02)
    # o olho
    S.ell((0, 5.55, -1.0), (.82, .74, .42), e, k=.15); p, n = Fz(S, 0, 5.55); S.olhos = [(p, n, 1.4, .9)]
    S.paint(lambda P: d_ell(P, p, V(.74, .62, .5)), '160a10', soft=.08); S.paint(lambda P: d_ell(P, p, V(.62, .5, .5)), 'f6e8b0'); S.paint(lambda P: np.linalg.norm(P - p, axis=1) - .4, 'e0641c', soft=.05); S.paint(lambda P: np.maximum(np.linalg.norm(P - p, axis=1) - .4, np.abs(np.sin(np.arctan2(P[:, 1] - p[1], P[:, 0]) * 11)) - .35), 'ffb43c', soft=.1); S.paint(lambda P: d_ell(P, p, V(.13, .33, .5)), '120608'); S.paint(lambda P: np.linalg.norm(P - p - V(.2, .2, 0), axis=1) - .1, 'ffffff')
    for i in range(7): a = i * 1.7; S.paint(lambda P, a=a: np.maximum(np.maximum(np.abs(np.arctan2(P[:, 1] - p[1], P[:, 0]) - (a % TAU - np.pi)) - .045, .42 - np.linalg.norm(P - p, axis=1)), d_ell(P, p, V(.62, .5, .5))), 'c8483c')
    S.cap((-.75, 6.02, -1.12), (.75, 6.02, -1.12), .26, f, k=.12); S.cap((-.72, 5.02, -1.1), (.72, 5.02, -1.1), .13, e, k=.1)
    for sx in (1, -1):
        seg(S, curva([(sx * 1.6, 4.4, .1), (sx * 2.7, 3.7, 0), (sx * 2.95, 2.2, -.5), (sx * 2.6, 1.05, -.95)]), .68, .5, f, k=.15); pelo(S, (sx * 2.8, 2.9, -.2), (.6, 1.1, .6), 22, .75, f, 11 + sx, cai=1.2, base=.22, ponta='9a5c3a')
        S.ell((sx * 2.55, .85, -1.05), (.62, .5, .6), e, k=.12); garras(S, (sx * 2.5, .75, -1.5), 3, 1.05, .2, 'e4d6b0', d=(-sx * .12, -.45, -.85), abre=.36)
        S.ell((sx * 1.0, .75, .25), (.75, .8, .85), f, k=.2); S.ell((sx * 1.05, .3, .55), (.6, .32, .95), e, k=.1); garras(S, (sx * 1.05, .25, 1.35), 3, .5, .15, 'e4d6b0', d=(0, -.3, 1), abre=.32)  # pés virados para trás
    r = np.random.default_rng(6)  # musgo, orelha-de-pau e samambaia nas costas
    for i in range(12): a = r.uniform(.15, np.pi - .15); y = r.uniform(4.3, 5.2); q = V(np.cos(a) * 1.85, y, .25 + np.sin(a) * 1.4); S.ell(q, (.42, .22, .4), ['5f8a3a', '4a7230', '7aa24a'][i % 3], k=.12)
    for x, y in ((1.5, 5.0), (1.78, 4.62), (-1.6, 4.85)): S.ell((x, y, -.35), (.42, .1, .34), 'e89a3c', k=.03); S.paint(lambda P, x=x, y=y: np.maximum(d_ell(P, V(x, y, -.35), V(.5, .18, .42)), -(np.hypot(P[:, 0] - x, P[:, 2] + .35) - .28)), 'ffe0a0')
    return S

@reg
def boiuna():  # cobra-grande: afunda canoa e leva o lampião
    S = Sculpt('boiuna'); f = '17242c'; b = '3a5a58'
    P3 = []
    for i in range(64):  # duas voltas e meia que sobem até o pescoço
        t = i / 63; a = -.6 + t * TAU * 2.05; R0 = 2.35 - 1.0 * t; P3.append((np.cos(a) * R0, .75 + 2.0 * t ** 1.15, .3 + np.sin(a) * R0))
    rr = lambda t: .42 + .42 * np.sin(np.pi * min(1, t * 1.25 + .12)) if t < .72 else .72
    for i in range(63): S.cap(P3[i], P3[i + 1], rr(i / 63), f, rb=rr((i + 1) / 63), k=.05)
    q = P3[-1]; pesc = curva([q, (q[0] * .55, 3.4, .75), (0, 4.6, .55), (0, 5.55, -.2)], 6); seg(S, pesc, .72, .66, f, k=.08)
    S.ell((0, 5.9, -.75), (1.2, .85, 1.2), f, k=.2); S.ell((0, 5.75, -1.75), (.82, .5, .8), f, k=.2)
    S.carve(lambda P: np.maximum(d_ell(P, V(0, 5.35, -1.75), V(1.1, .2, 1.3)), P[:, 2] + .55), '7a1c34', k=.05); S.ell((0, 5.02, -1.45), (.72, .26, .95), b, k=.08)
    for sx in (1, -1):
        seg(S, curva([(sx * .42, 5.5, -2.25), (sx * .44, 5.1, -2.35), (sx * .4, 4.72, -2.15)], 3), .13, .03, 'f4ecd0', k=.01); dentes(S, [(sx * .62, 5.45, -1.75), (sx * .7, 5.45, -1.4)], .22, .07); dentes(S, [(sx * .36, 5.18, -2.1)], .28, .07, dy=1)
        S.cap((sx * .35, 6.42, -1.55), (sx * 1.1, 6.6, -.75), .24, f, rb=.14, k=.1); S.add(lambda P, sx=sx: d_cone(P, V(sx * .75, 6.5, -.35), V(sx * 1.15, 7.35, .55), .28, .04), b, .08); S.ell((sx * .22, 5.98, -2.42), (.09, .07, .1), '05080a', k=.02)
        p, n = surface_point(S, (-sx * .72, 6.12, -9), (0, 0, 1)); S.ell(tuple(p + V(0, 0, .12)), (.36, .36, .3), 'ffd23a', k=.03)
        p, n = Fz(S, -sx * .72, 6.12); S.olhos = getattr(S, 'olhos', []) + [(p, n, .8, 1.0)]; S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .52, '05080a', soft=.08); S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .36, 'ffb01e', soft=.04); S.paint(lambda P, p=p: np.linalg.norm(P - p, axis=1) - .25, 'fff3a0', soft=.1); S.paint(lambda P, p=p: d_ell(P, p, V(.05, .29, .5)), '1c0a04')
    seg(S, curva([(0, 5.15, -2.2), (0, 5.05, -2.75), (.02, 5.2, -3.05)], 4), .07, .05, 'e8385c', k=.01); [seg(S, [(.02, 5.2, -3.05), (s * .2, 5.32, -3.35)], .05, .02, 'e8385c', k=.01) for s in (1, -1)]
    # escamas com brilho de óleo e barriga de anéis
    def esc(P): u = ang(P - V(0, 0, .3)) * 3.2; w = P[:, 1] * 3.6; k = np.floor(w); fu = (u + .5 * (k % 2)) % 1 - .5; fw = w - k; return np.maximum(np.hypot(fu * 1.6, fw - .95) - .85, .7 - np.hypot(fu * 1.6, fw - .95)) * .2
    S.paint(esc, '2f6a68', soft=.03)
    for i in range(6, 60, 6): p = V(*P3[i]); S.paint(lambda P, p=p, i=i: np.linalg.norm(P - p - V(0, rr(i / 63) * .92, 0), axis=1) - .34, ['3ad0b0', '7a5ae0', 'e0b03a'][i // 6 % 3], soft=.14); S.paint(lambda P, p=p, i=i: np.linalg.norm(P - p - V(0, rr(i / 63) * .92, 0), axis=1) - .16, '0a1216')
    for q in pesc[4:]: S.paint(lambda P, q=q: np.maximum(d_ell(P, q + V(0, 0, -.62), V(.46, .1, .34)), -9), 'c8b878', soft=.03)
    # canoa partida presa na volta de baixo, com lampião aceso
    c = V(-1.75, 2.15, -2.25); R = rotm(ry=.42, rz=.3, rx=-.12)
    def canoa(P): q = (P - c) @ R; L = 1 - np.clip(np.abs(q[:, 0]) / 1.75, 0, 1) ** 2.2; w = .52 * L + .02; d = np.hypot(q[:, 2] / np.maximum(w, .05), np.minimum(q[:, 1] - .1 - .25 * (np.abs(q[:, 0]) / 1.7) ** 3, 0) / .55) - 1; return np.maximum(np.maximum(d * .3, q[:, 1] - .1 - .4 * (np.abs(q[:, 0]) / 1.7) ** 3), np.abs(q[:, 0]) - 1.72)
    S.add(canoa, 'a86a38', .0); S.carve(lambda P: canoa(P - R[:, 1] * .14) + .07, '6a3c1e', k=.02); S.paint(lambda P: canoa(P) - .05, 'a86a38'); S.paint(lambda P: canoa(P - R[:, 1] * .14) + .03, '5a321a'); S.paint(lambda P: np.maximum(np.abs((((P - c) @ R)[:, 1] + .22)) - .06, canoa(P) - .05), 'e8e0c8')
    l = c + R @ V(1.35, .55, 0); seg(S, [l + V(0, .45, 0), l], .04, .04, '2a2018', k=.0); S.cyl(l + V(0, -.15, 0), .2, .34, 'ffd860', rad=.08, k=.0); S.cyl(l + V(0, .06, 0), .24, .1, '2a2018', rad=.03, k=.0); S.cyl(l + V(0, -.35, 0), .24, .1, '2a2018', rad=.03, k=.0)
    return S

@reg
def mariposa():  # mariposa-bruxa: a asa tem olhos
    S = Sculpt('mariposa'); f = '4a3852'; e = '8a6a86'
    S.ell((0, 2.0, .15), (.85, 1.35, .8), f, k=0); S.ell((0, 3.35, 0), (1.05, .95, .95), f, k=.2); pelo(S, (0, 3.05, .05), (1.05, .7, .95), 40, .55, e, 2, lambda d: d[1] < .45 and d[1] > -.8, cai=.7, base=.24, ponta='d8b8c8')
    S.ell((0, 4.15, -.25), (1.15, .95, .95), f, k=.12)
    for i in range(4): S.paint(lambda P, y=1.0 + i * .38: np.maximum(np.abs(P[:, 1] - y + .1 * np.abs(P[:, 0])) - .07, P[:, 1] - 2.4), 'c88a3c')
    for sx in (1, -1):
        p, n = Fz(S, -sx * .52, 4.2); brasa(S, p, n, 1.02, 'd86aff', sx, .22, miolo='ffe0ff', fenda=False, corte=.2); pts = curva([(sx * .4, 4.85, -.4), (sx * .85, 5.6, -.6), (sx * 1.65, 6.05, -.65), (sx * 2.1, 5.85, -.6)], 4); seg(S, pts, .075, .04, 'c88a3c', k=.02)
        for i in range(2, len(pts) - 1): L = .42 * np.sin(np.pi * i / len(pts)) + .1; [seg(S, [pts[i], pts[i] + V(0, s * L, 0) + V(sx * .14, 0, 0)], .035, .015, 'e8b870', k=.01) for s in (1, -1)]
        for y, z in ((2.35, -.6), (1.75, -.5)): seg(S, curva([(sx * .6, y, z), (sx * 1.0, y - .35, z - .5), (sx * .8, y - .85, z - .6)], 3), .1, .05, '2a1e30', k=.03)
    p, n = Fz(S, 0, 3.72); smile(S, p, n, .42, -.07, .045); S.cap((-.5, 4.72, -1.0), (.5, 4.72, -1.0), .0, f, k=.0) if False else None
    p, n = Fz(S, 0, 4.72); S.paint(lambda P: np.maximum(np.linalg.norm(P - p, axis=1) - .24, .2 - np.linalg.norm(P - p - V(0, .13, 0), axis=1)), 'e8b870')
    def asa(W, s):
        def forma(P):
            x = s * P[:, 0] - .5; y = P[:, 1]; a = np.arctan2(y - 3.0, np.maximum(x, .001)); r_ = np.hypot(x, y - 3.0); A = np.array([-1.57, -1.2, -.85, -.55, -.35, -.05, .3, .62, .9, 1.25, 1.57]); L = np.interp(a, A, [.4, 2.0, 2.75, 2.15, 1.55, 2.5, 3.15, 3.55, 3.0, 1.5, .4]) + .09 * np.sin(a * 21)
            return np.maximum(np.maximum((r_ - L) * .6, .0 - x), np.abs(P[:, 2] - .45 - .2 * np.sin(np.clip(r_, 0, 4) * .8)) - .075)
        W.add(forma, '5c4268', 0); K = lambda P: (s * P[:, 0] - .5, P[:, 1])
        W.paint(lambda P: -forma(P - V(0, 0, 0)) * 0 + np.where(np.hypot(K(P)[0], K(P)[1] - 3) > 9, -1, 1), f) if False else None
        for q in range(-6, 7): t = q * .235 + .08; W.paint(lambda P, t=t: np.maximum(np.abs((K(P)[1] - 3.0) * np.cos(t) - K(P)[0] * np.sin(t)) - .022, -(K(P)[0] * np.cos(t) + (K(P)[1] - 3) * np.sin(t)) + .4), '3a2844')
        for (x, y), R0 in (((2.0, 4.1), .78), ((1.5, 1.75), .55)):
            d = lambda P, x=x, y=y: np.hypot(K(P)[0] - x, (K(P)[1] - y) * 1.12)
            for m, c_ in ((1.28, '2a1a34'), (1.1, 'e8b870'), (.94, '2a1a34'), (.8, 'b04ae0'), (.56, 'f0b8ff'), (.36, '0c0612')): W.paint(lambda P, d=d, m=m, R0=R0: d(P) - R0 * m, c_)
            W.paint(lambda P, d=d, x=x, y=y, R0=R0: np.hypot(K(P)[0] - x - R0 * .25, K(P)[1] - y - R0 * .3) - R0 * .15, 'ffffff')
        W.paint(lambda P: np.abs((np.hypot(K(P)[0], K(P)[1] - 3) - np.interp(np.arctan2(K(P)[1] - 3, np.maximum(K(P)[0], .001)), [-1.57, -1.2, -.85, -.55, -.35, -.05, .3, .62, .9, 1.25, 1.57], [.4, 2.0, 2.75, 2.15, 1.55, 2.5, 3.15, 3.55, 3.0, 1.5, .4])) + .22) - .07, 'c88a3c')
    L, R = mirror(asa, 'mariposa__WingL'); return {'body': S, 'WingL': L, 'WingR': R}

@reg
def urubu():  # urubu-rei de fraque, relógio parado na hora que ele escolheu
    S = Sculpt('urubu'); f = '1f1b26'; k0 = '2f2a3a'
    S.ell((0, 2.2, .3), (1.35, 1.65, 1.35), f, k=0); S.ell((0, 3.2, .55), (1.2, .95, 1.0), k0, k=.3)
    for sx in (1, -1):  # asas fechadas como aba de fraque
        for i in range(6): t = i / 5; seg(S, curva([(sx * (1.15 - .1 * t), 3.35 - .15 * t, .25 + .3 * t), (sx * (1.62 - .32 * t), 2.0, .55 + .45 * t), (sx * (1.25 - .55 * t), .85 - .4 * t, 1.1 + .75 * t)], 4), .34, .12, [f, '2a2534'][i % 2], k=.05)
        seg(S, [(sx * .55, 1.0, .1), (sx * .6, .3, -.05)], .2, .17, '6a5a5c', k=.06); [seg(S, curva([(sx * .6 + q * .1, .2, -.1), (sx * .6 + q * .3, .22, -.5), (sx * .6 + q * .36, .06, -.8)], 3), .12, .04, '6a5a5c', k=.03) for q in (-1, 0, 1)]
        S.add(lambda P, sx=sx: np.maximum(d_cap(P, V(sx * .12, 2.25, -.98), V(sx * .72, 3.25, -.55), .3, .2), np.abs((P - V(sx * .4, 2.75, -.85)) @ V(sx * .35, -.2, 1) / 1.08) - .1), '4a4258', .02)
    S.ell((0, 2.1, -.62), (.6, 1.1, .5), 'efe8da', k=.05); [S.ell((0, 1.6 + i * .38, -1.14), (.075, .075, .06), 'd8b048', k=.01) for i in range(3)]
    for sx in (1, -1): S.ell((sx * .27, 3.02, -1.0), (.27, .19, .13), 'b82a3c', k=.03, R=rotm(rz=sx * .25))
    S.ell((0, 3.02, -1.08), (.12, .13, .12), '8a1a2c', k=.02)
    for i in range(16): a = i / 16 * TAU; S.ell((np.cos(a) * .82, 3.62 + .1 * np.sin(a * 5), .1 + np.sin(a) * .72), (.36, .25, .34), ['f2ece0', 'ddd2c4'][i % 2], k=.08)  # colarinho de pluma
    seg(S, curva([(0, 3.5, .15), (0, 4.2, .15), (0, 4.85, -.3)]), .52, .56, 'd87a4a', k=.1); S.ell((0, 5.1, -.6), (.95, .82, .95), 'c84a44', k=.15)
    for y in (3.95, 4.15, 4.35, 4.55): S.paint(lambda P, y=y: np.maximum(np.abs(P[:, 1] - y - .1 * np.sin(P[:, 0] * 4)) - .035, P[:, 1] - 4.7), '9a4a34', soft=.03)
    S.paint(lambda P: np.maximum(5.32 - P[:, 1] + .12 * np.sin(P[:, 0] * 9), -9), '4a2438', soft=.2); S.paint(lambda P: d_ell(P, V(0, 5.05, .3), V(.9, .6, .5)), 'e8a040', soft=.2)
    seg(S, curva([(0, 5.02, -1.35), (0, 4.95, -1.95), (0, 4.62, -2.3), (0, 4.22, -2.22)], 4), .37, .06, 'f0a02c', k=.05); S.paint(lambda P: np.maximum(P[:, 2] + 2.05 + (P[:, 1] - 4.6) * .3, -9), '3a2a2a', soft=.15); S.ell((0, 5.32, -1.5), (.26, .34, .3), 'ff9a2e', k=.06); S.ell((.12, 5.62, -1.6), (.16, .2, .16), 'ff7a2e', k=.05); S.cap((0, 4.68, -1.4), (0, 4.5, -1.9), .2, 'd88a24', rb=.08, k=.03)
    for sx in (1, -1): p, n = Fz(S, -sx * .5, 5.18); brasa(S, p, n, .78, 'f4f0e0', sx, .12, miolo='ffffff', corte=.06, fundo='2a0c18'); S.cap((sx * .2, 5.5, -1.38), (sx * .86, 5.56, -1.1), .13, '7a2a38', rb=.09, k=.06)
    p, n = Fz(S, .5, 5.18); S.torus(tuple(p + V(0, 0, -.05)), .4, .05, 'e8c04a', k=.0, R=rotm(rx=np.pi / 2)); seg(S, curva([p + V(.38, -.12, 0), (1.1, 4.3, -.75), (.75, 3.4, -.95)], 4), .025, .025, 'e8c04a', k=.0)  # monóculo na correntinha
    seg(S, curva([(-.62, 2.35, -1.0), (-.75, 1.95, -1.2), (-.62, 1.6, -1.28)], 4), .03, .03, 'e8c04a', k=.0); S.cyl((-.62, 1.32, -1.3), .3, .12, 'e8c04a', rad=.05, k=.0, R=rotm(rx=np.pi / 2)); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] + .62, P[:, 1] - 1.32) - .23, P[:, 2] + 1.33), 'fffbea'); [S.paint(lambda P, b=b: np.maximum(d_cap(P, V(-.62, 1.32, -1.36), V(-.62 + b[0], 1.32 + b[1], -1.36), .028), P[:, 2] + 1.33), INK) for b in ((0, .17), (0, .1))]
    return S

@reg
def jacare():  # jacaré do breu: boca que não fecha e uma vitória-régia esquecida
    S = Sculpt('jacare'); f = '2c3d2c'; b = '8a8a58'; e = '435a34'
    S.ell((0, 1.65, .8), (1.75, 1.2, 2.1), f, k=0); S.ell((0, 1.2, .7), (1.5, .85, 1.9), b, k=.15); S.ell((0, 2.35, -1.2), (1.45, 1.05, 1.15), f, k=.3)
    S.rbox((0, 2.5, -2.75), (.95, .34, 1.35), .3, f, k=.25, R=rotm(rx=-.12)); S.ell((0, 2.85, -3.85), (.62, .34, .4), f, k=.15); S.rbox((0, 1.36, -2.55), (.9, .34, 1.35), .24, b, k=.12, R=rotm(rx=.16))
    S.carve(lambda P: d_rbox(P, V(0, 1.98, -3.1), V(.82, .3, 1.45), .2), '7a1c2c', k=.06); S.ell((0, 1.72, -2.6), (.52, .16, 1.0), 'd8566a', k=.05)
    r = np.random.default_rng(9)
    for i in range(7):
        z = -3.95 + i * .38; q = 1 if i % 2 else .7
        for sx in (1, -1): dentes(S, [(sx * (.72 + .02 * i), 2.3 - .02 * i, z)], .42 * q, .12 * q, dz=0); dentes(S, [(sx * (.68 + .02 * i), 1.52 + .02 * i, z + .15)], .38 * q, .11 * q, dy=1, dz=0)
    dentes(S, [(.25, 2.38, -4.05), (-.25, 2.38, -4.05)], .36, .1, dz=0)
    for sx in (1, -1):
        S.ell((sx * .72, 3.25, -1.7), (.5, .46, .5), f, k=.1); S.ell((sx * .26, 3.12, -3.95), (.17, .14, .17), e, k=.05); S.cap((sx * .35, 3.52, -2.12), (sx * 1.1, 3.72, -1.6), .17, f, rb=.12, k=.08)
        for z, y in ((-.35, 1.2), (2.1, 1.1)): seg(S, curva([(sx * 1.4, y + .2, z), (sx * 2.15, y - .2, z - .1), (sx * 2.1, .35, z - .35)], 4), .48, .36, f, k=.12); S.ell((sx * 2.12, .24, z - .55), (.48, .24, .52), e, k=.08); garras(S, (sx * 2.12, .2, z - .95), 4, .34, .09, 'e8dcb0', abre=.22)
        for i in range(9): z = -.75 + i * .42; h = .62 - .05 * abs(i - 4); y = S_y(S, sx * .5, z); cone(S, (sx * .5, y - .15, z), (sx * .62, y + h, z + .22), .24, e, k=.05)
        for i in range(7): z = -.4 + i * .5; y = S_y(S, sx * 1.12, z); cone(S, (sx * 1.12, y - .1, z), (sx * 1.35, y + .3, z + .12), .17, e, k=.05)
    for i in range(70): x = r.uniform(-1.7, 1.7); z = r.uniform(-2.2, 2.7); y = S_y(S, x, z); S.paint(lambda P, x=x, y=y, z=z: d_rbox(P, V(x, y, z), V(.13, .3, .1), .04), '1f2e22' if i % 2 else e, soft=.02)
    for sx in (1, -1): p, n = Fz(S, -sx * .74, 3.24); brasa(S, p, n, .92, 'ff8a1e', sx, .25)
    # vitória-régia e um pingo de lodo
    y = S_y(S, .15, .6) + .62; S.cyl((.1, y, .7), 1.05, .14, '7ac04a', rad=.05, k=.0); S.torus((.1, y + .08, .7), 1.03, .09, '4f9a3a', k=.02); S.cap((.1, y - .6, .7), (.1, y, .7), .12, '4f7a2e', k=.05); [S.paint(lambda P, a=a: np.maximum(np.maximum(np.abs((P[:, 0] - .1) * np.sin(a) - (P[:, 2] - .7) * np.cos(a)) - .02, np.hypot(P[:, 0] - .1, P[:, 2] - .7) - .95), y - P[:, 1]), '4f9a3a') for a in np.arange(6) * np.pi / 6]
    for i in range(9): a = i / 9 * TAU; cone(S, (.35 + np.cos(a) * .1, y + .08, .8 + np.sin(a) * .1), (.35 + np.cos(a) * .4, y + .42, .8 + np.sin(a) * .4), .13, ['ffd0e4', 'ff9ac4'][i % 2], k=.02)
    S.ell((.35, y + .22, .8), (.14, .14, .14), 'ffd23a', k=.02)
    T = Sculpt('jacare__Tail'); pts = curva([(0, 1.5, 2.5), (.15, 1.3, 3.5), (.6, .95, 4.4), (.5, .85, 5.2)]); seg(T, pts, 1.05, .16, f, k=.05)
    for i in range(1, len(pts) - 1, 2): p = pts[i]; q = 1.05 - .89 * i / len(pts); cone(T, p + V(0, q * .75, 0), p + V(0, q + .5, .25), .26, e, k=.05); T.paint(lambda P, p=p: np.maximum(np.abs(P[:, 2] - p[2]) - .06, 0 * P[:, 0] - 1), '1f2e22')
    return {'body': S, 'Tail': T}
def S_y(S, x, z): return surface_point(S, (x, 9, z), (0, -1, 0))[0][1]

if __name__ == '__main__':
    for nm in sys.argv[1:]: salva(nm)

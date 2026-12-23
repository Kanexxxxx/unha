# Peças da quermesse. Uso igual ao props.py: python3 props_quermesse.py carroca tacho tachobase moringa1 moringa2 moringa3 fogueira
from props import *
C.clear()
WD, WL, WR = '7c4f2e', 'b9834c', '94612f'
@reg
def carroca():  # carroça de ovo: roda de raio, três ninhos no tampo, lona de chita e placa OVO
    S = Sculpt('carroca')
    S.rbox((0, 1.75, 0), (3.1, .16, 1.35), .07, WL, k=0); S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 9) % .62) - .31) - .025, np.abs(P[:, 1] - 1.75) - .3), WD)
    for z in (-1.3, 1.3): S.rbox((0, 1.4, z), (3.1, .26, .1), .05, 'c8402f', k=0)
    S.paint(lambda P: np.maximum(np.hypot(((P[:, 0] + 9) % .7) - .35, P[:, 1] - 1.4) - .13, 1.15 - np.abs(P[:, 2])), 'f6d24a')
    for sz in (-1.62, 1.62):  # rodas
        S.torus((1.35, 1.12, sz), 1.0, .13, WD, k=0, R=rotm(rx=1.5708)); S.ell((1.35, 1.12, sz), (.26, .26, .2), 'c8402f', k=0)
        for i in range(8): a = i * TAU / 8 + .2; S.cap((1.35, 1.12, sz), (1.35 + np.cos(a), 1.12 + np.sin(a), sz), .075, WL, k=.02)
        S.cap((-2.5, 0, sz * .7), (-2.4, 1.6, sz * .7), .13, WD, k=0)
    S.cap((1.35, 1.12, -1.6), (1.35, 1.12, 1.6), .12, WD, k=0)
    for z in (-.8, .8): S.cap((-3.0, 1.6, z), (-4.9, 1.05, z), .11, WR, k=.02); S.ell((-4.95, 1.04, z), (.18, .16, .16), 'c8402f', k=.03)
    for x in (-2.75, 2.75):
        S.cap((x, 1.7, -1.15), (x, 5.0, -1.15), .11, WR, k=0); S.cap((x, 1.7, 1.15), (x, 5.45, 1.15), .11, WR, k=0)
    lona = lambda P: P - np.stack([0 * P[:, 0], .13 * np.cos(P[:, 0] * TAU / 1.24) - .02 * P[:, 0] ** 2, 0 * P[:, 0]], 1); R = rotm(rx=np.radians(-10))
    S.add(lambda P: d_rbox(lona(P), V(0, 5.3, 0), V(3.3, .1, 1.95), .08, R), 'e23b52', 0)
    S.add(lambda P: smax(d_rbox(lona(P), V(0, 4.68, -1.9), V(3.3, .42, .07), .05), -(P[:, 1] - 4.55 + .22 * np.abs(np.sin(P[:, 0] * TAU / 1.24))), .03), 'e23b52', .03)
    r = np.random.default_rng(5)
    fl = [(r.uniform(-3.2, 3.2), r.uniform(-1.9, 1.9), r.uniform(1.25, 1.75), c) for c in ('ffd23f', 'fff3e0', 'ff8fb0', '4fb06a') for _ in range(6)]
    for x, z, q, c in fl:  # chita: flor de cinco pétalas espalhada
        S.paint(lambda P, x=x, z=z, q=q: np.maximum(np.hypot(P[:, 0] - x, P[:, 2] - z) - q * (.17 + .08 * np.cos(5 * np.arctan2(P[:, 2] - z, P[:, 0] - x))), np.maximum(4.95 - P[:, 1], P[:, 1] - 5.72)), c)
        S.paint(lambda P, x=x, z=z, q=q: np.maximum(np.hypot(P[:, 0] - x, P[:, 2] - z) - .06 * q, np.maximum(4.95 - P[:, 1], P[:, 1] - 5.72)), 'b8402e')
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 4.72) - .06, np.maximum(P[:, 2] + 1.8, 4.4 - P[:, 1])), 'ffd23f')
    for i, x in enumerate((-1.95, 0, 1.95)):  # ninhos de palha
        for j in range(3): S.torus((x, 2.05 + j * .16, -.25), .62 + j * .1, .13, ['c9973f', 'e2b657', 'f0ca72'][j], k=.05)
        S.ell((x, 1.98, -.25), (.62, .1, .62), 'b8842f', k=.05)
        for j in range(16):
            a = j * 2.4; S.cap((x + np.cos(a) * .72, 2.1 + .3 * ((j * .37) % 1), -.25 + np.sin(a) * .72), (x + np.cos(a + .5) * (.95 + .12 * (j % 3)), 2.12 + .35 * ((j * .61) % 1), -.25 + np.sin(a + .5) * (.95 + .12 * (j % 3))), .035, ['f0ca72', 'd8a94c'][j % 2], k=.0)
    S.rbox((0, 6.15, -.4), (1.35, .55, .1), .09, 'fbf3df', k=0, R=rotm(rz=.05)); [S.cap((x, 5.2, -.3), (x, 5.9, -.3), .08, WD, k=0) for x in (-.8, .8)]
    escreve(S, 'OVO', (0, 6.15, -.5), .72, 'c8402f'); S.ell((2.4, 2.35, .7), (.42, .5, .42), 'd8763f', k=0); S.cyl((2.4, 2.86, .7), .26, .14, 'b5562c', rad=.05, k=.03)
    [S.ell((2.4 + np.cos(a) * .13, 2.98 + .05 * (j % 2), .7 + np.sin(a) * .13), (.13, .16, .13), ['fff4dc', 'e8b98a'][j % 2], k=.0) for j, a in enumerate(np.arange(0, 6.2, 1.25))]
    return S
@reg
def tacho():  # disco que gira (face em -Z, centro no meio do eixo): tacho de cobre com dez pinos de ovo
    S = Sculpt('tacho'); c = V(0, 4, 0)
    Rz = rotm(rx=1.5708); S.add(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 1] - 4) - 3.3, np.abs(P[:, 2]) - .16) - .05, 'c9703a', 0)
    S.torus((0, 4, -.12), 3.3, .2, 'e08a4a', k=.03, R=Rz); S.torus((0, 4, -.2), 3.02, .06, '8c4524', k=.01, R=Rz)
    S.paint(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 1] - 4) - 3.0, P[:, 2] + .1), 'fff6e2')
    S.paint(lambda P: np.sin(P[:, 0] * 9 + 2 * np.sin(P[:, 1] * 3)) * np.sin(P[:, 1] * 9) - .75 + np.where(P[:, 2] > .05, 0, 9), 'f0a868', soft=.1)
    for i in range(10): a = (i + .5) * TAU / 10; S.ell((np.sin(a) * 3.28, 4 + np.cos(a) * 3.28, -.34), (.16, .16, .24), 'fff4dc', k=.0); S.torus((np.sin(a) * 3.28, 4 + np.cos(a) * 3.28, -.24), .15, .05, 'f2b42c', k=.0, R=Rz)
    S.ell((0, 4, .2), (.5, .5, .35), '6c4a34', k=.05); return S
@reg
def tachobase():  # cavalete com a galinha-ponteiro no alto; o bico aponta para baixo
    S = Sculpt('tachobase')
    for sx in (1, -1): S.cap((sx * 2.9, -.2, 1.5), (sx * .35, 8.6, .75), .24, WR, rb=.19, k=0); S.cap((sx * 2.5, 0, -1.2), (sx * 2.0, 2.6, .95), .15, WD, k=.05); S.rbox((sx * 2.7, .05, .2), (.4, .16, 1.9), .07, WD, k=.02); S.torus((sx * 1.05, 6.2, .97), .3, .06, 'e0cc9c', k=.01)
    S.cap((-1.95, 3.2, 1.2), (1.95, 3.2, 1.2), .17, WL, k=.03); S.cap((0, 5.0, 1.1), (0, 5.0, .35), .22, '5a4334', k=.05); S.cap((-1.2, 5.0, 1.1), (1.2, 5.0, 1.1), .17, WL, k=.03)
    S.rbox((0, 8.75, .3), (1.15, .13, .75), .06, WL, k=.02)
    for j in range(2): S.torus((0, 8.98 + j * .14, .3), .72 + j * .05, .12, ['c9973f', 'f0ca72'][j], k=.04)
    # galinha carijó debruçada
    S.ell((0, 9.75, .4), (.82, .74, .98), 'f7f1e4', k=0); S.cap((0, 10.0, -.25), (0, 10.05, -.85), .42, 'f7f1e4', rb=.36, k=.2); S.ell((0, 10.02, -1.0), (.44, .44, .44), 'f7f1e4', k=.12)
    S.paint(lambda P: np.maximum(np.sin(P[:, 1] * 15 + np.abs(P[:, 0]) * 4) - .35, np.maximum(9.2 - P[:, 1], P[:, 2] * -1 - .75)), '3a3640', soft=.12)
    S.cap((0, 9.85, -1.28), (0, 9.05, -1.42), .2, 'f29a1f', rb=.04, k=.02); S.ell((0, 9.62, -1.18), (.13, .26, .12), 'd83a34', k=.02)
    for z, h in ((-.7, .3), (-.98, .36), (-1.24, .26)): S.ell((0, 10.45, z), (.12, h, .17), 'd83a34', k=.05)
    for sx in (1, -1): S.ell((sx * .36, 10.12, -1.2), (.15, .17, .13), 'fffdf6', k=0); S.ell((sx * .4, 10.08, -1.3), (.075, .09, .07), '1c1a22', k=0); S.ell((sx * .78, 9.75, .5), (.2, .5, .7), 'e8dfcc', k=.06, R=rotm(rx=.3))
    for i, a in enumerate((-.5, -.17, .17, .5)): S.cap((0, 10.0, 1.15), (np.sin(a) * .9, 10.95 - abs(a) * .4, 1.75), .17, ['3a3640', 'f7f1e4'][i % 2], rb=.12, k=.05)
    return S
def moringa(nm, barro, claro, tinta):
    S = Sculpt(nm); S.ell((0, 1.35, 0), (1.3, 1.25, 1.25), barro, k=0); S.cyl((0, .2, 0), .75, .2, barro, rad=.08, k=.15); S.cyl((0, 2.75, 0), .42, .4, barro, rad=.08, k=.2); S.torus((0, 3.1, 0), .46, .11, claro, k=.03)
    S.carve(lambda P: d_cyl(P, V(0, 3.2, 0), .33, .5, .03), '2a1512', k=.02)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .62 - .08 * np.sin(ang(P) * 9)) - .07, 1.0 - rad(P) * 1.2), claro); S.paint(lambda P: np.abs(P[:, 1] - 2.45) - .06, claro); S.paint(lambda P: np.maximum(np.hypot(((ang(P) * 14 / TAU) % 1) - .5, (P[:, 1] - 2.68) * 2.2) - .22, np.abs(P[:, 1] - 2.68) - .1), tinta); S.paint(lambda P: np.maximum(np.hypot(((ang(P) * 12 / TAU) % 1 - .5) * .6, P[:, 1] - .4) - .07, np.abs(P[:, 1] - .4) - .08), claro)
    return S
def olho(S, sx, x, y, r, pal=0.0, barro=None, dx=0, dy=0):
    S.ell((sx * x, y, -1.12), (r, r, .2), 'fff6e4', k=.02); S.paint(lambda P: d_ell(P, V(sx * x + dx, y + dy, -1.33), V(r * .48, r * .52, .22)), '1c1620'); S.paint(lambda P: d_ell(P, V(sx * x + dx - .07, y + dy + .1, -1.38), V(.06, .06, .2)), 'ffffff')
    if pal: S.add(lambda P: smax(d_ell(P, V(sx * x, y, -1.12), V(r * 1.14, r * 1.14, .27)), (y + r * (1 - 2 * pal)) - P[:, 1], .02), barro, .02)
@reg
def moringa1():  # Soneca: olho fechando, bochecha, bocejo
    b = 'c8683c'; S = moringa('moringa1', b, 'f6e3bf', '7a2f1c'); [olho(S, sx, .45, 1.62, .3, .72, 'a94f2a', 0, -.13) for sx in (1, -1)]
    S.ell((0, 1.32, -1.28), (.15, .13, .14), 'a94f2a', k=.05); S.carve(lambda P: d_ell(P, V(0, .92, -1.25), V(.2, .24, .24)), '4a1a14', k=.03); S.paint(lambda P: d_ell(P, V(0, .8, -1.0), V(.14, .1, .3)), 'e86a5a')
    [S.paint(lambda P, sx=sx: d_ell(P, V(sx * .78, 1.2, -.98), V(.2, .15, .3)), 'e88a6a', soft=.06) for sx in (1, -1)]
    for sx in (1, -1): S.torus((sx * 1.3, 1.6, 0), .3, .1, b, k=.05, R=rotm(rx=1.5708))
    S.ell((.05, 3.32, 0), (.46, .2, .46), '4a7ab8', k=.0); S.cap((.1, 3.4, 0), (.95, 3.55, .1), .22, '4a7ab8', rb=.1, k=.1); S.ell((1.05, 3.42, .1), (.17, .17, .17), 'fff4dc', k=.02); S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 5) % .34) - .17) - .06, 3.2 - P[:, 1]), 'f6e3bf'); return S
@reg
def moringa2():  # Sabida: sobrancelha erguida, lábio pintado, flor
    b = 'e0a45c'; S = moringa('moringa2', b, 'fff3dc', 'b8402e'); [olho(S, sx, .44, 1.68, .29, .3, 'c4803a', .09, 0) for sx in (1, -1)]
    S.cap((.72, 2.16, -1.02), (.22, 2.1, -1.2), .06, '3a2018', k=.02); S.cap((-.74, 2.32, -.98), (-.24, 2.2, -1.18), .06, '3a2018', k=.02); S.cap((0, 1.5, -1.26), (0, 1.28, -1.36), .09, 'c4803a', k=.06)
    S.ell((.1, .98, -1.27), (.33, .1, .12), 'c8283a', k=.02, R=rotm(rz=.16)); S.ell((.1, .87, -1.25), (.24, .09, .12), 'd8384a', k=.02, R=rotm(rz=.16)); [S.paint(lambda P, sx=sx: d_ell(P, V(sx * .8, 1.22, -.95), V(.2, .17, .3)), 'f0785a', soft=.06) for sx in (1, -1)]
    for sx in (1, -1): S.torus((sx * 1.36, 1.1, -.1), .19, .055, 'f2c23a', k=.0); S.ell((sx * 1.28, 1.42, -.1), (.12, .16, .12), b, k=.05)
    for i in range(6): a = i * TAU / 6; S.ell((-.58 + np.cos(a) * .24, 2.86 + np.sin(a) * .24, -.5), (.17, .17, .1), 'e2387a', k=.01)
    S.ell((-.58, 2.86, -.58), (.14, .14, .1), 'ffd23f', k=.01); leafblade(S, (-.7, 2.7, -.4), (-1, .3, 0), .6, .14, '4fa04a', .5, seg=3); return S
@reg
def moringa3():  # Banguela: olhão arregalado, bocarra com dois dentes, chifrinho de barro
    b = '8c3a34'; S = moringa('moringa3', b, 'f2c86a', 'f6e3bf'); olho(S, 1, .48, 1.78, .38, 0, None, -.05, 0); olho(S, -1, .48, 1.74, .28, 0, None, .06, .03)
    S.carve(lambda P: d_rbox(P, V(0, .98, -1.2), V(.62, .26, .3), .2), '3a0f14', k=.03); S.paint(lambda P: d_ell(P, V(.05, .82, -.95), V(.36, .13, .3)), 'e2605a'); S.torus((0, .98, -1.12), .01, .01, b, k=0)
    S.rbox((-.24, 1.14, -1.16), (.11, .13, .07), .04, 'fff6e4', k=.0); S.rbox((.3, .84, -1.14), (.12, .12, .07), .04, 'fff0cc', k=.0)
    for sx in (1, -1): S.cap((sx * .85, 2.2, -.2), (sx * 1.25, 3.0, -.3), .2, 'f2c86a', rb=.05, k=.06); S.cap((sx * .72, 2.28, -1.0), (sx * .2, 2.18 - .0, -1.22), .08, '2a1512', k=.02)
    S.ell((0, 1.42, -1.27), (.18, .13, .15), 'b8524a', k=.05); return S
@reg
def fogueira():  # fogueira de São João: toras cruzadas em quadrado, pedra em volta e brasa no meio
    S = Sculpt('fogueira')
    for j in range(5):
        q = 1.25 - j * .1; y = .28 + j * .42
        for s in (1, -1):
            a, b = ((-q - .35, y, s * q * .8), (q + .35, y, s * q * .8)) if j % 2 == 0 else ((s * q * .8, y, -q - .35), (s * q * .8, y, q + .35)); S.cap(a, b, .2, ['7c4f2e', '6a4226', '8c5c38'][j % 3], k=0)
    S.paint(lambda P: np.maximum(1.42 + .0 * P[:, 0] - np.maximum(np.abs(P[:, 0]), np.abs(P[:, 2])), .0 * P[:, 0] - .1), 'e0b67c'); S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 0]), np.abs(P[:, 2])) - .85, 0 * P[:, 0] - 1), '2c1a16', soft=.2)
    S.ell((0, .2, 0), (.95, .3, .95), 'ff7a1f', k=.0); S.paint(lambda P: np.maximum(np.sin(P[:, 0] * 11) * np.sin(P[:, 2] * 11) - .1, np.hypot(rad(P), P[:, 1]) - .98), '5a1c12', soft=.1)
    for i in range(13): a = i * TAU / 13; S.ell((np.cos(a) * 2.05, .16, np.sin(a) * 2.05), (.42, .3 + .06 * (i % 3), .58), ['9a958c', '8c8880', 'aaa498'][i % 3], k=.0, R=rotm(ry=-a))
    return S
@reg
def canastra():  # canastra de palha trançada do porão, com correia de couro (aberta em cima)
    S = Sculpt('canastra'); S.rbox((0, .72, 0), (1.3, .72, .82), .16, 'd9a955', k=0); S.carve(lambda P: d_rbox(P, V(0, 1.0, 0), V(1.12, .85, .64), .1), '5a3420', k=.03)
    S.paint(lambda P: np.where(P[:, 1] < 1.38, np.sin((P[:, 0] + P[:, 2]) * 17) * np.sin(P[:, 1] * 17) - .05, 9), 'b9803a', soft=.25)
    for x in (-.75, .75): S.rbox((x, .72, 0), (.13, .75, .87), .06, '7c3f24', k=.0); S.rbox((x, 1.12, -.88), (.18, .15, .05), .04, 'f2c14a', k=0)
    S.torus((0, 1.4, 0), .01, .001, 'd9a955', k=0); [S.torus((s * 1.34, .85, 0), .24, .07, '7c3f24', k=.02, R=rotm(rz=1.57)) for s in (1, -1)]
    [S.ell((x, 1.05 + .16 * (i % 2), z), (.24, .2, .24), q, k=0) for i, (x, z, q) in enumerate(((-.7, -.2, 'f2c14a'), (-.2, .15, 'ffd86a'), (.3, -.15, 'f2c14a'), (.75, .2, 'ffd86a'), (.05, -.3, 'fff4dc')))]; return S
@reg
def canastratampa():  # tampa abaulada; dobradiça atrás (z = +.82, y = 0)
    S = Sculpt('canastratampa'); S.add(lambda P: np.maximum(np.maximum(np.hypot(P[:, 1] * 1.25, P[:, 2]) - .9, np.abs(P[:, 0]) - 1.32), -P[:, 1]) - .04, 'e2b560', 0); S.paint(lambda P: np.sin((P[:, 0] + np.arctan2(P[:, 1], P[:, 2]) * .9) * 17) * np.sin((P[:, 0] - np.arctan2(P[:, 1], P[:, 2]) * .9) * 17) - .05, 'c08a40', soft=.25)
    for x in (-.75, .75): S.add(lambda P, x=x: np.maximum(np.maximum(np.hypot(P[:, 1] * 1.25, P[:, 2]) - .97, np.abs(P[:, 0] - x) - .12), -P[:, 1]) - .02, '7c3f24', 0)
    S.rbox((0, .02, -.94), (.22, .24, .07), .05, 'f2c14a', k=0); S.ell((0, -.02, -1.0), (.07, .1, .05), '3a2a20', k=0); return S
if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); out = {'ilha_' + nm: S.build('out/ilha_' + nm, step=float(os.environ.get('STEP', .06)), faces=int(os.environ.get('FACES', 9000)), tex=int(os.environ.get('TEX', 1024)))}
        json.dump(out, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, out, flush=True)

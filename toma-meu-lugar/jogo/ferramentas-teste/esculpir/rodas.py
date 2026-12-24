# As duas rodas da quermesse: tacho (galinha que bica os pinos) e carro de boi (Boi Estrela que lambe os pinos)
from props import *
C.clear()
WD, WL, WR = '7c4f2e', 'b9834c', '94612f'
FATIAS = (24, 16, 14, 7, 9, 18, 10, 2)  # mesma ordem de shared/Quermesse
PRETO, OURO = '1d1822', 'f2b42c'
FITA = ('e2387a', 'f2c12e', '2f8f86', 'd8342e', '3a62b8', 'f27a24', '4f9e48', 'fff3e0')
def veio(S, y1): S.paint(lambda P: np.maximum(np.sin(P[:, 1] * 2.1 + np.sin(P[:, 0] * 7 + P[:, 2] * 5) * 1.6 + P[:, 0] * 17) - .82, P[:, 1] - y1), '6a4226', soft=.12)
def estrela5(P, c, r, z): 
    a = np.arctan2(P[:, 0] - c[0], P[:, 1] - c[1]); q = np.hypot(P[:, 0] - c[0], P[:, 1] - c[1]); m = (a + TAU) % (TAU / 5); m = np.abs(m - TAU / 10) / (TAU / 10); return np.maximum(q - r * (.42 + .58 * m ** 1.6), P[:, 2] - z)
@reg
def tachope():
    S = Sculpt('tachope')
    for sx in (1, -1): S.cap((sx * 2.9, -.2, 1.5), (sx * .35, 8.6, .75), .24, WR, rb=.19, k=0); S.cap((sx * 2.5, 0, -1.2), (sx * 2.0, 2.6, .95), .15, WD, k=.05); S.rbox((sx * 2.7, .05, .2), (.4, .16, 1.9), .07, WD, k=.02); S.torus((sx * 1.05, 6.2, .97), .3, .06, 'e0cc9c', k=.01)
    S.cap((-1.95, 3.2, 1.2), (1.95, 3.2, 1.2), .17, WL, k=.03); S.cap((0, 5.0, 1.1), (0, 5.0, .35), .22, '5a4334', k=.05); S.cap((-1.2, 5.0, 1.1), (1.2, 5.0, 1.1), .17, WL, k=.03); veio(S, 8.6)
    S.rbox((0, 8.75, .3), (1.15, .13, .75), .06, WL, k=.02)
    for j in range(3): S.torus((0, 8.94 + j * .13, .35), .74 + j * .06, .11, ['b8842f', 'dcae52', 'f0ca72'][j], k=.04)
    r = np.random.default_rng(3)
    for j in range(26): a = j * 2.4; q = .8 + .12 * r.random(); p = V(np.cos(a) * q, 9.0 + .3 * r.random(), .35 + np.sin(a) * q); S.cap(tuple(p), tuple(p + V(np.cos(a + .9) * .4, r.uniform(-.12, .22), np.sin(a + .9) * .4)), .03, ['f0ca72', 'd8a94c'][j % 2], k=0)
    S.ell((0, 9.72, .55), (.84, .76, 1.0), 'f7f1e4', k=0); S.cap((0, 9.95, .1), (0, 10.3, -.12), .44, 'f7f1e4', rb=.3, k=.2)
    for sx in (1, -1):
        for k in range(3): S.ell((sx * (.74 + .04 * k), 9.82 - k * .16, .55 + k * .22), (.16, .2, .55 - k * .08), ['e8dfcc', 'd8ccb4', '3a3640'][k], k=.05, R=rotm(rx=.35))
    S.paint(lambda P: np.maximum(np.sin(P[:, 1] * 15 + np.abs(P[:, 0]) * 4) - .45, np.maximum(9.25 - P[:, 1], .1 - P[:, 2])), '3a3640', soft=.12)
    for i, a in enumerate((-.62, -.36, -.12, .12, .36, .62)): S.cap((0, 9.95, 1.3), (np.sin(a) * 1.1, 11.2 - abs(a) * .7, 1.95), .17, ['3a3640', 'f7f1e4', '20505a'][i % 3], rb=.09, k=.05)
    for sx in (1, -1): [S.cap((sx * .32, 9.0, -.42), (sx * .32 + d, 8.84, -.72), .055, 'f29a1f', k=.03) for d in (-.13, 0, .13)]
    return S
@reg
def tachobico():  # cabeça da galinha; gira no pescoço (0, 10.05, 0)
    S = Sculpt('tachobico'); S.cap((0, 10.0, .05), (0, 10.25, -.6), .37, 'f7f1e4', rb=.33, k=0); S.ell((0, 10.2, -.86), (.45, .46, .46), 'f7f1e4', k=.12)
    for i in range(11): a = i * TAU / 11; S.cap((np.cos(a) * .3, 10.12 + np.sin(a) * .3, -.3), (np.cos(a) * .45, 10.1 + np.sin(a) * .45, .02), .1, ['3a3640', 'f7f1e4'][i % 2], rb=.04, k=.04)
    S.cap((0, 9.98, -1.12), (0, 9.12, -1.36), .2, 'f29a1f', rb=.045, k=.02); S.cap((0, 9.86, -1.06), (0, 9.34, -1.17), .12, 'd87a10', rb=.03, k=.01); [S.ell((s * .07, 9.86, -1.3), (.025, .05, .03), '6a3408', k=0) for s in (1, -1)]
    [S.ell((s * .1, 9.72, -.98), (.1, .24, .1), 'd83a34', k=.03) for s in (1, -1)]
    for z, h, y in ((-.52, .22, 10.6), (-.76, .32, 10.66), (-1.0, .27, 10.6), (-1.18, .17, 10.5)): S.ell((0, y, z), (.1, h, .15), 'd83a34', k=.05)
    for s in (1, -1): S.ell((s * .35, 10.26, -1.08), (.16, .18, .13), 'fffdf6', k=0); S.paint(lambda P, s=s: d_ell(P, V(s * .38, 10.2, -1.2), V(.09, .11, .12)), '1c1a22'); S.paint(lambda P, s=s: d_ell(P, V(s * .35, 10.25, -1.24), V(.032, .036, .1)), 'ffffff'); S.cap((s * .5, 10.5, -1.08), (s * .2, 10.4, -1.2), .055, '3a3640', k=.01); S.ell((s * .4, 10.02, -.98), (.09, .08, .08), 'f08a80', k=.03)
    return S
@reg
def boidisco():  # roda maciça de carro de boi: três pranchas, aro de ferro com cravo, chifre como pino em cada divisa
    S = Sculpt('boidisco'); c = V(0, 4, 0); Rz = rotm(rx=1.5708)
    S.add(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 1] - 4) - 3.3, np.abs(P[:, 2]) - .2) - .05, 'c08a52', 0); S.paint(lambda P: np.abs(np.abs(P[:, 0]) - 1.12) - .035, '4a2c18')
    S.paint(lambda P: np.sin(P[:, 0] * 13 + np.sin(P[:, 1] * 1.1 + np.floor((P[:, 0] + 1.12) / 2.24) * 2) * 3.4 + np.sin(P[:, 1] * .43) * 5) - .86, 'a4703e', soft=.2)
    S.torus((0, 4, 0), 3.34, .2, '4a4a54', k=.03, R=Rz); S.torus((0, 4, -.2), 3.06, .055, 'e8c88a', k=.01, R=Rz)
    for i in range(24): a = (i + .5) * TAU / 24; S.ell((np.sin(a) * 3.36, 4 + np.cos(a) * 3.36, -.19), (.075, .075, .06), 'c8c4bc', k=0)
    a = -FATIAS[0] / 200 * TAU
    for w in FATIAS: s, k = -np.sin(a), np.cos(a); S.cap((s * 3.16, 4 + k * 3.16, -.18), (s * 3.3, 4 + k * 3.3, -.68), .13, 'f4ead2', rb=.045, k=0); S.torus((s * 3.17, 4 + k * 3.17, -.24), .14, .045, OURO, k=0, R=Rz); a += w / 100 * TAU
    S.cyl((0, 4, .3), .5, .5, '5a3420', rad=.08, k=.03, R=Rz) if False else S.ell((0, 4, .25), (.55, .55, .4), '5a3420', k=.05); return S
@reg
def boipe():  # dois moirões de fita, travessa com babado de chita e o couro bordado do Boi Estrela debruçado em cima
    S = Sculpt('boipe')
    for s in (1, -1):
        S.cap((s * 4.15, -.25, .75), (s * 4.0, 9.35, .75), .33, WR, rb=.28, k=0); S.rbox((s * 4.15, .1, .5), (.5, .22, 1.7), .08, WD, k=.03); S.cap((s * 4.15, .2, -.95), (s * 4.08, 2.5, .55), .16, WD, k=.05)
        S.paint(lambda P, s=s: np.maximum(np.abs(((P[:, 1] + np.arctan2(P[:, 2] - .75, P[:, 0] - s * 4.08) * .14) % .9) - .45) - .17, np.maximum(np.hypot(P[:, 0] - s * 4.08, P[:, 2] - .75) - .45, np.maximum(2.6 - P[:, 1], P[:, 1] - 9))), 'f6ecd2'); S.paint(lambda P, s=s: np.maximum(np.abs(((P[:, 1] + .45 + np.arctan2(P[:, 2] - .75, P[:, 0] - s * 4.08) * .14) % 1.8) - .9) - .2, np.maximum(np.hypot(P[:, 0] - s * 4.08, P[:, 2] - .75) - .45, np.maximum(2.6 - P[:, 1], P[:, 1] - 9))), 'd8342e')
        S.ell((s * 4.0, 9.8, .75), (.34, .36, .34), OURO, k=.03)
        for j in range(5):  # molho de fitas balançando do alto do moirão
            x = s * (4.42 + .07 * j); q = FITA[(j + (s > 0) * 3) % 8]; z = .3 + j * .22; L = 2.3 + .5 * ((j * 3) % 4); pts = [V(x + s * .13 * np.sin(k * 1.3 + j), 9.3 - L * k / 5, z + .1 * np.cos(k * 1.7 + j)) for k in range(6)]
            [S.cap(tuple(pts[k]), tuple(pts[k + 1]), .065, q, k=.02) for k in range(5)]
    S.cap((-4.1, 9.2, .75), (4.1, 9.2, .75), .3, WL, k=.03); S.cap((-4.05, 5, 1.1), (4.05, 5, 1.1), .19, WL, k=.03); S.cap((0, 5, 1.1), (0, 5, .45), .24, '4a4a54', k=.05); veio(S, 8.5)
    S.add(lambda P: np.maximum(np.maximum(np.abs(P[:, 2] - .38 - .06 * np.sin(P[:, 0] * 8)) - .05, np.abs(P[:, 0]) - 3.85), np.maximum(P[:, 1] - 9.3, 8.62 + .16 * np.abs(np.sin(P[:, 0] * 2.45)) - P[:, 1])) - .02, 'e2387a', 0)
    r = np.random.default_rng(8)
    for j in range(17): x = -3.6 + j * .45; y = 9.0 + .12 * (-1) ** j; S.paint(lambda P, x=x, y=y, j=j: np.maximum(np.hypot(P[:, 0] - x, P[:, 1] - y) - (.1 + .045 * np.cos(5 * np.arctan2(P[:, 1] - y, P[:, 0] - x))), P[:, 2] - .42), ['fff3e0', 'ffd23f', '7fd0c4'][j % 3])
    # corpo do boi: veludo preto bordado, saia de fita
    S.ell((0, 10.55, .95), (1.55, 1.05, 1.5), PRETO, k=0); S.ell((0, 11.2, .75), (.72, .45, .7), PRETO, k=.2); S.cap((0, 10.75, .1), (0, 11.0, -.45), .66, PRETO, rb=.5, k=.2)
    fl = [(np.sin(a) * 1.0, 10.7 + np.cos(a) * .55, a) for a in np.arange(-1.9, 1.95, .62)]
    for j, (x, y, a) in enumerate(fl):
        for s in (1, -1): S.paint(lambda P, x=x, y=y, s=s: np.maximum(np.hypot(P[:, 2] - .95 - x, P[:, 1] - y) - (.15 + .07 * np.cos(6 * np.arctan2(P[:, 1] - y, P[:, 2] - .95 - x))), .55 - s * P[:, 0]), FITA[j % 7]); S.paint(lambda P, x=x, y=y, s=s: np.maximum(np.hypot(P[:, 2] - .95 - x, P[:, 1] - y) - .06, .55 - s * P[:, 0]), 'fff3e0')
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 10.22 - .1 * np.sin(np.arctan2(P[:, 2] - .95, P[:, 0]) * 14)) - .045, np.hypot(P[:, 0], P[:, 2] - .95) * -1 + .8), OURO)
    for j in range(30): a = j * TAU / 30; x, z = np.cos(a) * 1.5, .95 + np.sin(a) * 1.42; S.cap((x, 10.1, z), (x * 1.09, 9.5 + .1 * (j % 2), .95 + (z - .95) * 1.09), .115, FITA[j % 8], rb=.09, k=.0)
    S.cap((.1, 10.9, 2.35), (.75, 10.2, 2.85), .09, PRETO, k=.05); S.ell((.85, 10.02, 2.9), (.17, .25, .17), 'd8342e', k=.02); return S
@reg
def boicabeca():  # cabeça do Boi Estrela com a língua de ponteiro; gira no pescoço (0, 10.9, -.3)
    S = Sculpt('boicabeca'); S.ell((0, 10.95, -.95), (.68, .72, .66), PRETO, k=0); S.cap((0, 10.75, -1.15), (0, 10.0, -1.5), .47, PRETO, rb=.42, k=.18); S.ell((0, 9.86, -1.58), (.52, .37, .38), 'c88f7c', k=.08)
    for s in (1, -1):
        S.ell((s * .21, 9.94, -1.93), (.09, .075, .06), '4a2620', k=.02); S.cap((s * .5, 11.35, -.85), (s * 1.12, 11.5, -.88), .19, 'efe4c8', rb=.16, k=.03); S.cap((s * 1.12, 11.5, -.88), (s * 1.42, 12.15, -.98), .16, 'efe4c8', rb=.07, k=.03); S.cap((s * 1.4, 12.08, -.97), (s * 1.44, 12.3, -1.0), .095, OURO, rb=.05, k=0); S.torus((s * .76, 11.42, -.86), .2, .06, OURO, k=0, R=rotm(rz=1.57))
        S.ell((s * .9, 11.0, -.8), (.36, .17, .12), PRETO, k=.05, R=rotm(rz=-s * .35)); S.ell((s * .92, 10.98, -.9), (.23, .09, .06), 'e2387a', k=.02, R=rotm(rz=-s * .35))
        S.ell((s * .4, 10.86, -1.45), (.2, .22, .14), 'fffdf6', k=0); S.paint(lambda P, s=s: d_ell(P, V(s * .38, 10.8, -1.6), V(.115, .14, .13)), '1c1a22'); S.paint(lambda P, s=s: d_ell(P, V(s * .345, 10.87, -1.64), V(.04, .045, .1)), 'ffffff'); S.cap((s * .62, 11.1, -1.4), (s * .2, 11.06, -1.56), .06, OURO, k=.01)
        for j in range(4): S.cap((s * (1.42), 12.0, -.97), (s * (1.5 + .16 * j), 11.2 - .1 * j, -1.0 + .06 * j), .07, FITA[j + (s > 0) * 4], rb=.06, k=0)
        S.paint(lambda P, s=s: np.maximum(np.abs(np.hypot(P[:, 0] - s * .33, P[:, 1] - 10.32) - .15) - .03, P[:, 2] + 1.2), FITA[1]); S.paint(lambda P, s=s: np.maximum(np.hypot(P[:, 0] - s * .33, P[:, 1] - 10.32) - .075, P[:, 2] + 1.2), 'd8342e')
    S.paint(lambda P: estrela5(P, (0, 11.24), .4, -1.1), OURO); S.paint(lambda P: estrela5(P, (0, 11.24), .29, -1.1), 'fff6e2'); S.torus((0, 9.66, -1.95), .2, .055, OURO, k=0, R=rotm(rx=1.5708))
    S.cap((0, 9.62, -1.6), (0, 9.2, -1.66), .2, 'e0567a', rb=.16, k=.03); S.cap((0, 9.2, -1.66), (0, 8.92, -1.6), .15, 'e8688a', rb=.09, k=.03); S.paint(lambda P: np.maximum(np.abs(P[:, 0]) - .02, np.maximum(P[:, 1] - 9.55, P[:, 2] + 1.7)), 'b83a5c')
    for i in range(9): a = np.pi * (.12 + i / 8 * .76); S.cap((np.cos(a) * .3, 11.4 + np.sin(a) * .2, -.9), (np.cos(a) * .55, 11.65 + np.sin(a) * .35, -1.05), .07, FITA[i % 8], k=0)
    return S
if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); out = {'ilha_' + nm: S.build('out/ilha_' + nm, step=float(os.environ.get('STEP', dict(tachobico=.03, boicabeca=.035, boidisco=.045).get(nm, .055))), faces=int(os.environ.get('FACES', dict(tachobico=6000, boicabeca=9000, boidisco=8000).get(nm, 12000))), tex=1024)}
        json.dump(out, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, out, flush=True)

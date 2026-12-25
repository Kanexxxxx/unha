# O centro do mapa: oito ninhos, cada um um lugar diferente (portão, cerca, berço do ovo e cofre), saco de pancada e cadeado.
# Uso: python3 centro.py nome...      (base em y=0, frente para -Z)
from tapas import *
from tapas import _l
C_ = {}
def ce(f): C_[f.__name__] = f; return f
def olho(S, c, r, d=(0, 0, -1), iris='2a1c20', branco='ffffff', pisca=False):
    c = np.array(c, float); d = U3(d); S.ell(tuple(c), (r, r * 1.1, r), branco, k=.01); S.paint(lambda P: np.linalg.norm((P - c) / V(1, 1.1, 1), axis=1) - r * 1.03, branco); S.paint(lambda P: np.linalg.norm(P - c - d * r * .8, axis=1) - r * .62, iris); S.paint(lambda P: np.linalg.norm(P - c - d * r * .95 - V(-r * .22, r * .3, 0), axis=1) - r * .2, 'ffffff')
def placa(S, cor, borda, y=4.0, z=-.42, w=2.6, h=.68):  # onde entra o nome do dono (o texto é do jogo)
    S.rbox((0, y, z), (w + .13, h + .13, .09), .12, borda, k=.02); S.rbox((0, y, z - .07), (w, h, .07), .08, cor, k=0)
def listra(S, n, cor, cx=0, cz=0, off=0, lim=None): S.paint(lambda P: np.maximum(np.sin(np.arctan2(P[:, 2] - cz, P[:, 0] - cx) * n + off), lim(P) if lim else -9), cor)
def estrelinha(S, x, y, z, r, cor, tol=.12): S.paint(lambda P: np.maximum(np.hypot(P[:, 0] - x, P[:, 1] - y) - r * (.62 + .38 * np.cos(np.arctan2(P[:, 0] - x, P[:, 1] - y) * 5)), np.abs(P[:, 2] - z) - tol), cor)
def tigela(S, r0, r1, h, cor, dentro, fundo=.3, y=0, k=0, par=.14):  # berço: côncavo, com chão em `fundo`
    f = lambda P: smax(np.hypot(P[:, 0], P[:, 2]) - (r0 + (r1 - r0) * np.clip((P[:, 1] - y) / h, 0, 1)), np.abs(P[:, 1] - y - h / 2) - h / 2, .06)
    S.add(f, cor, k); S.add(lambda P: smax(np.hypot(P[:, 0], P[:, 2]) - (r0 + (r1 - r0) * np.clip((P[:, 1] - y) / h, 0, 1)) + par, fundo - P[:, 1], .1), dentro, .04, sub=True)
def palha(S, r, y, n, cs, seed=1, L=.45):
    g = rg(seed)
    for i in range(n): a = g.uniform(0, TAU); q = r * np.sqrt(g.uniform(.1, 1)); t = g.uniform(0, TAU); S.cap((np.cos(a) * q, y + g.uniform(0, .08), np.sin(a) * q), (np.cos(a) * q + np.cos(t) * L, y + g.uniform(0, .14), np.sin(a) * q + np.sin(t) * L), .035, cs[i % len(cs)], k=.01)

# ================================================================ 1. CIRCO
@ce
def n1portao():
    S = Sculpt('n1portao')
    for s in (-1, 1):
        S.cyl((s * 2.95, .25, 0), .72, .5, 'f4c83a', rad=.08, k=0); estrelas = [(np.cos(a) * .72 + s * 2.95, np.sin(a) * .72) for a in np.arange(0, 6.2, .9)]; S.paint(lambda P, e=estrelas: np.min([np.linalg.norm(P - V(x, .25, z), axis=1) for x, z in e], 0) - .13, 'd8342e')
        S.cap((s * 2.95, .4, 0), (s * 2.95, 5.4, 0), .34, 'fff6e4', rb=.3, k=.02); S.paint(lambda P, s=s: np.maximum(np.hypot(P[:, 0] - s * 2.95, P[:, 2]) - .42, np.maximum(np.sin(np.arctan2(P[:, 2], P[:, 0] - s * 2.95) * 2 + P[:, 1] * 3.2), .55 - P[:, 1])), 'd8342e')
        S.ell((s * 2.95, 5.62, 0), (.44, .44, .44), 'f4c83a', k=.03); S.cap((s * 2.95, 5.9, 0), (s * 2.95, 7.1, 0), .05, 'e8e4d8', k=0); S.add(lambda P, s=s: d_rbox(P - np.stack([0 * P[:, 0], .08 * np.sin(P[:, 0] * 6), 0 * P[:, 0]], 1), V(s * 3.4, 6.85, 0), V(.44, .24, .04), .03), ['2f7fc0', '3fa860'][(s + 1) // 2], 0)
    S.add(lambda P: (lambda t: np.maximum(np.maximum(np.abs(P[:, 2]) - .85 + .5 * np.clip((P[:, 1] - 5.0) / 1.6, 0, 1), P[:, 1] - 5.0 - 1.75 * np.exp(-(P[:, 0] / 1.3) ** 2)), np.maximum(4.75 + .16 * np.abs(np.sin(P[:, 0] * 2.7)) - P[:, 1], np.abs(P[:, 0]) - 2.5)) * .7)(0), 'fff6e4', 0); S.add(lambda P: 0 * P[:, 0] + 9, 'fff6e4', 0)
    S.paint(lambda P: np.maximum(4.7 - P[:, 1], np.maximum(np.abs(P[:, 0]) - 2.6, np.sin(P[:, 0] * 5.4 * (1 + .0 * P[:, 1])))), 'd8342e'); S.ell((0, 6.95, 0), (.34, .34, .34), 'f4c83a', k=.03)
    placa(S, 'a82822', 'f4c83a'); [S.ell((x, y, -.56), (.09, .09, .09), 'fff0a8', k=0) for x in np.arange(-2.6, 2.7, .52) for y in (3.28, 4.72)]
    return S
@ce
def n1cerca():
    S = Sculpt('n1cerca')
    S.rbox((0, 1.1, 0), (2.14, 1.05, .16), .1, '2f6fb8', k=0); S.rbox((0, 2.2, 0), (2.16, .16, .27), .1, 'f4c83a', k=.02); S.rbox((0, .12, 0), (2.16, .16, .27), .08, 'd8342e', k=.02)
    S.paint(lambda P: np.maximum(np.abs(P[:, 2]) * -1 + .13, np.maximum(np.abs(np.abs(((P[:, 0] + 2.15) % 1.433) - .7165) + np.abs(P[:, 1] - 1.15) * .8 - .56) - .06, np.abs(P[:, 1] - 1.1) - .85)), 'fff6e4'); [estrelinha(S, x, 1.15, z, .34, 'f4c83a') for x in (-1.433, 0, 1.433) for z in (-.16, .16)]
    [S.ell((x, 2.55, 0), (.24, .24, .24), c, k=.02) for x, c in ((-1.433, 'd8342e'), (0, 'fff6e4'), (1.433, 'd8342e'))]; [S.ell((x, .14, z), (.08, .08, .06), 'fff0a8', k=0) for x in np.arange(-1.9, 2, .54) for z in (-.28, .28)]; return S
@ce
def n1berco():  # banco de leão: tambor listrado com almofada
    S = Sculpt('n1berco'); tigela(S, 1.28, 1.42, .78, 'd8342e', 'f4d060'); listra(S, 7, 'fff6e4', lim=lambda P: 1.12 - np.hypot(P[:, 0], P[:, 2]) * 1.0); S.torus((0, .76, 0), 1.36, .11, 'f4c83a', k=.02); S.torus((0, .06, 0), 1.3, .12, '2f6fb8', k=.02); [S.ell((np.cos(a) * 1.45, .74, np.sin(a) * 1.45), (.1, .1, .1), 'fff6e4', k=0) for a in np.arange(0, 6.2, TAU / 12)]; palha(S, .9, .32, 26, ['f4d060', 'e8b83a', 'fff0b0']); return S
@ce
def n1cofre():  # leão de circo com a boca aberta: a moeda entra pela boca
    S = Sculpt('n1cofre'); S.cyl((0, .35, 0), 1.45, .7, '2f6fb8', rad=.1, k=0); listra(S, 8, 'fff6e4', lim=lambda P: np.maximum(P[:, 1] - .62, 1.25 - np.hypot(P[:, 0], P[:, 2]))); S.torus((0, .7, 0), 1.42, .1, 'f4c83a', k=.02)
    S.ell((0, 1.35, .15), (.95, .85, .95), 'f0a840', k=.05); [S.cap((s * .55, .75, -.55), (s * .55, 1.3, -.4), .24, 'f0a840', k=.12) for s in (-1, 1)]; [S.ell((s * .55, .82, -.8), (.28, .17, .3), 'f8c060', k=.05) for s in (-1, 1)]
    for r, n, c, z, o in ((1.28, 15, 'b8501e', .12, 0), (1.08, 13, 'd8702a', -.12, .2)): [S.ell((np.cos(a + o) * r * .85, 2.45 + np.sin(a + o) * r * .85, z), (.42, .24, .26), c, k=.08, R=rotm(rz=a + o)) for a in np.arange(0, 6.2, TAU / n)]
    S.ell((0, 2.45, -.15), (.9, .85, .75), 'f0a840', k=.1); [S.ell((s * .72, 3.1, -.1), (.26, .27, .16), 'f0a840', k=.05) for s in (-1, 1)]; [S.ell((s * .33, 2.2, -.8), (.38, .3, .28), 'fff0d0', k=.08) for s in (-1, 1)]; S.ell((0, 2.42, -.98), (.17, .12, .12), '6a2c20', k=.02)
    S.carve(lambda P: d_ell(P, V(0, 1.92, -.85), V(.42, .3, .5)), '7a2028', .05); S.ell((0, 1.72, -.85), (.26, .1, .24), 'ff7a80', k=.02); [S.cap((s * .24, 2.12, -1.0), (s * .24, 1.95, -1.02), .06, 'ffffff', rb=.02, k=0) for s in (-1, 1)]; [olho(S, (s * .34, 2.74, -.76), .16, (s * .1, 0, -1)) for s in (-1, 1)]
    S.cyl((0, 3.45, .05), .55, .12, 'a82822', rad=.04, k=0); S.cyl((0, 3.78, .05), .38, .65, 'd8342e', rad=.05, k=.0); S.torus((0, 3.58, .05), .39, .06, 'f4c83a', k=0); rope(S, bend([(.6, .95, .9), (1.25, 1.1, 1.1), (1.5, 1.7, .9), (1.35, 2.2, .8)]), .1, .08, 'e89a38'); S.ell((1.33, 2.4, .78), (.2, .28, .2), 'b8501e', k=.05); return S
# ================================================================ 2. COLMEIA
HEX = lambda x, y, r: np.maximum(np.abs(x) * .8660 + np.abs(y) * .5, np.abs(y)) - r
def favo(P0, P1, s):  # distância até a parede dos hexágonos
    q = np.stack([P0 / (s * 1.7320), P1 / s], 1); o = np.full(len(P0), 9.0)
    for dx, dy in ((0, 0), (.5, .5)): u = q - np.array([dx, dy]); u = (u - np.round(u)) * np.array([s * 1.7320, s]); o = np.minimum(o, np.maximum(np.abs(u[:, 0]) * .8660 + np.abs(u[:, 1]) * .5, np.abs(u[:, 1])))
    return o - s / 2
def abelha(S, c, e=1, giro=0):
    R = rotm(ry=giro); c = np.array(c, float); at = lambda *q: tuple(c + R @ V(*q) * e); S.ell(at(0, 0, .1), (.3 * e, .28 * e, .42 * e), 'ffc820', k=.0, R=R); S.paint(lambda P: np.maximum(np.linalg.norm(P - c, axis=1) - .62 * e, .07 * e - np.abs((((P - c) @ R)[:, 2] / e + 5.03) % .26 - .13) * e * 1.0), 'ffc820'); S.paint(lambda P: np.maximum(np.linalg.norm(P - c, axis=1) - .6 * e, np.abs(np.abs(((P - c) @ R)[:, 2] / e - .12) - .13) * e - .06 * e), '3a2418'); S.ell(at(0, .06, -.36), (.23 * e, .22 * e, .2 * e), '3a2418', k=0)
    [S.ell(at(s * .11, .1, -.52), (.075 * e, .09 * e, .05 * e), 'ffffff', k=0) for s in (-1, 1)]; [S.ell(at(s * .11, .1, -.565), (.035 * e, .045 * e, .03 * e), '101010', k=0) for s in (-1, 1)]; [S.ell(at(s * .36, .3, .1), (.34 * e, .05 * e, .2 * e), 'e8f8ff', k=.02, R=R @ rotm(rz=s * .5, ry=s * .3)) for s in (-1, 1)]
@ce
def n2portao():
    S = Sculpt('n2portao'); MEL, CE, ES = 'f8a81c', 'ffd060', 'b8701c'
    S.add(lambda P: np.maximum(np.abs(np.maximum(np.abs(P[:, 0]) * .8660 + np.maximum(P[:, 1] - 2.4, 0) * .5, np.maximum(P[:, 1] - 2.4, 0)) - 3.05) - .5, np.abs(P[:, 2]) - .5), CE, 0); S.shapes.append((lambda P: P[:, 1], hexc(CE), .02, True))
    S.add(lambda P: smax(favo(P[:, 0], P[:, 1], .62) + .12, .32 - np.abs(P[:, 2]), .04), ES, .04, sub=True); S.paint(lambda P: np.maximum(favo(P[:, 0], P[:, 1], .62) + .1, np.abs(P[:, 2]) - .4), 'd8881c'); S.paint(lambda P: np.maximum(np.maximum(favo(P[:, 0], P[:, 1], .62) + .1, np.abs(P[:, 2]) - .4), np.sin(np.floor(P[:, 0] / .54) * 3.7 + np.floor(P[:, 1] / .62) * 5.1)), MEL)
    for x, L in ((-1.9, .7), (-1.2, 1.3), (-.5, .5), (.6, .9), (1.5, 1.5), (2.2, .6)): S.cap((x, 5.35, -.5), (x, 5.2 - L * .35, -.56), .17, MEL, rb=.21, k=.08)
    S.ell((0, 5.9, -.2), (2.6, .3, .55), MEL, k=.12); placa(S, 'e08a10', 'fff0b8'); abelha(S, (-2.95, 5.6, -.55), 1.25, .5); abelha(S, (2.75, 6.25, -.3), 1.05, -.6); abelha(S, (3.2, 2.5, -.75), .85, -.3); return S
@ce
def n2cerca():
    S = Sculpt('n2cerca')
    for i in range(5):
        x = -1.72 + i * .86; y = .85 + (i % 2) * .5
        S.add(lambda P, x=x, y=y: np.maximum(np.abs(HEX(P[:, 1] - y, P[:, 0] - x, .5)) - .085 , np.abs(P[:, 2]) - .2), 'ffd060', .02)
        S.add(lambda P, x=x, y=y: np.maximum(HEX(P[:, 1] - y, P[:, 0] - x, .45), np.abs(P[:, 2]) - .09), ['f8a81c', 'd8781c', 'ffbc3a'][i % 3], 0)
        S.add(lambda P, x=x, y=y: np.maximum(np.abs(HEX(P[:, 1] - y - 1.0, P[:, 0] - x, .5)) - .085, np.abs(P[:, 2]) - .2), 'f4c04a', .02)
        if i % 2 == 0: S.add(lambda P, x=x, y=y: np.maximum(HEX(P[:, 1] - y - 1.0, P[:, 0] - x, .45), np.abs(P[:, 2]) - .09), 'ffbc3a', 0)
    S.rbox((0, .14, 0), (2.15, .2, .3), .08, 'a8641c', k=.04); S.cap((-.86, 1.3, -.22), (-.86, .72, -.27), .11, 'f8a81c', rb=.15, k=.04); S.cap((.95, 2.0, -.22), (.95, 1.5, -.27), .1, 'f8a81c', rb=.14, k=.04); abelha(S, (.1, 2.62, 0), .75, .8); return S
@ce
def n2berco():
    S = Sculpt('n2berco'); S.add(lambda P: smax(np.maximum(np.abs(P[:, 0]) * .8660 + np.abs(P[:, 2]) * .5, np.abs(P[:, 2])) - 1.18 - .22 * np.clip(P[:, 1] / .8, 0, 1), np.abs(P[:, 1] - .4) - .4, .06), 'ffd060', 0); S.add(lambda P: smax(np.maximum(np.abs(P[:, 0]) * .8660 + np.abs(P[:, 2]) * .5, np.abs(P[:, 2])) - 1.02 - .2 * np.clip(P[:, 1] / .8, 0, 1), .3 - P[:, 1], .08), 'f8a81c', .05, sub=True)
    S.paint(lambda P: np.maximum(np.maximum(favo(np.arctan2(P[:, 2], P[:, 0]) * 1.3, P[:, 1] + .1, .36) + .07, P[:, 1] - .68), 1.1 - np.hypot(P[:, 0], P[:, 2])), 'e0921c'); [S.cap((np.cos(a) * 1.3, .8, np.sin(a) * 1.3), (np.cos(a) * 1.36, .8 - L, np.sin(a) * 1.36), .12, 'f8a81c', rb=.15, k=.06) for a, L in ((.3, .4), (1.2, .6), (2.4, .35), (3.5, .55), (4.3, .4), (5.4, .62))]; palha(S, .8, .32, 22, ['fff0b0', 'ffd860', 'f0b030']); return S
@ce
def n2cofre():  # pote de mel com urso-abelha de olho na moeda
    S = Sculpt('n2cofre'); S.add(lambda P: smax(d_ell(P, V(0, 1.45, 0), V(1.55, 1.5, 1.55)), np.maximum(P[:, 1] - 2.55, -P[:, 1]), .15), 'c86a34', 0); S.torus((0, 2.55, 0), 1.12, .2, 'd87c40', k=.05); S.carve(lambda P: d_cap(P, V(0, 2.4, 0), V(0, 3.2, 0), .95), 'f8a81c', .05); S.cyl((0, 2.3, 0), 1.0, .3, 'f8a81c', k=.02)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.4) - .62, np.hypot(P[:, 0], P[:, 1] - 1.4) - 1.02 + 9 * (P[:, 2] > 0)), 'fff0c8'); S.paint(lambda P: np.maximum(np.maximum(favo(P[:, 0], P[:, 1] - 1.4, .5) + .06, np.hypot(P[:, 0], P[:, 1] - 1.4) - .78), P[:, 2]), 'f8a81c'); [S.cap((np.cos(a) * 1.16, 2.62, np.sin(a) * 1.16), (np.cos(a) * 1.5, 2.45 - L, np.sin(a) * 1.5), .16, 'f8a81c', rb=.2, k=.08) for a, L in ((-2.5, .7), (-.75, 1.0), (.2, .5), (1.2, .9), (2.3, .6), (3.4, .4))]
    S.ell((0, 3.0, .1), (.62, .6, .55), '8a5230', k=.05); [S.ell((s * .45, 3.52, .15), (.19, .19, .12), '8a5230', k=.04) for s in (-1, 1)]; S.ell((0, 2.85, -.4), (.3, .22, .2), 'e8c090', k=.04); S.ell((0, 2.95, -.58), (.1, .07, .06), '2a1810', k=0); [olho(S, (s * .25, 3.15, -.38), .11) for s in (-1, 1)]; [S.ell((s * .85, 2.72, -.42), (.24, .17, .28), '8a5230', k=.03) for s in (-1, 1)]; S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 3.42) - .05, np.linalg.norm(P - V(0, 3, .1), axis=1) - .7), 'ffc820'); abelha(S, (1.05, 3.55, -.5), .7, .6); abelha(S, (-1.3, 2.9, -.8), .6, -.5); return S
# ================================================================ 3. PORTO DO POLVO
def tentaculo(S, pts, r0, r1, cor, vent='ffd0d8', n=8, lado=(0, 0, -1)):
    from base4 import curva
    p = curva([tuple(q) for q in pts], 5); m = len(p) - 1; d = U3(lado)
    for i in range(m): S.cap(p[i], p[i + 1], r0 + (r1 - r0) * i / m, cor, rb=r0 + (r1 - r0) * (i + 1) / m, k=.05)
    for i in range(1, m, max(1, m // n)): r = r0 + (r1 - r0) * i / m; S.ell(tuple(np.asarray(p[i]) + d * r * .86), (r * .42, r * .42, r * .3), vent, k=.01)
@ce
def n3portao():  # dois mastros de cais, boia salva-vidas e um polvo abraçando a placa
    S = Sculpt('n3portao'); g = rg(3)
    for s in (-1, 1):
        S.cap((s * 2.95, -.1, 0), (s * 2.95, 5.3, 0), .4, '7a5a40', rb=.34, k=0); S.paint(lambda P, s=s: np.maximum(np.hypot(P[:, 0] - s * 2.95, P[:, 2]) - .5, np.sin(np.arctan2(P[:, 2], P[:, 0] - s * 2.95) * 9 + np.sin(P[:, 1] * 2)) - .4 + .0), '6a4c34', soft=.3); [S.torus((s * 2.95, y, 0), .4, .09, 'e8d8a8', k=.02) for y in (1.0, 1.16, 1.32, 4.6, 4.76)]; S.cyl((s * 2.95, 5.4, 0), .46, .24, '5a4030', rad=.06, k=.02)
        for i in range(9): a = g.uniform(0, 6.28); S.ell((s * 2.95 + np.cos(a) * .42, g.uniform(.1, .75), np.sin(a) * .42), (.12, .13, .12), ['d8d8c8', 'b8b0a0'][i % 2], k=.02)
    S.cap((-3.3, 5.0, 0), (3.3, 5.0, 0), .24, '8a6a4c', k=.02); placa(S, '2a6aa0', 'f4ead2'); i0 = len(S.shapes); CP = 'd84a5a'
    S.ell((0, 6.2, 0), (1.05, 1.15, .9), CP, k=.05); S.ell((0, 5.4, -.1), (.8, .5, .7), CP, k=.15); [olho(S, (s * .42, 5.75, -.72), .24, (s * .15, -.1, -1)) for s in (-1, 1)]; S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 5.3 - .55 * P[:, 0] ** 2) - .045, np.maximum(np.abs(P[:, 0]) - .28, P[:, 2])), '6a1826'); pontos(S, 0, 6.3, 0, 1.0, 16, 'f07a80', .13, 2)
    tentaculo(S, [(-.5, 5.3, -.3), (-1.4, 5.5, -.75), (-2.2, 4.9, -.7), (-2.3, 4.2, -.68), (-1.9, 3.5, -.66), (-1.5, 3.2, -.62)], .32, .1, CP); tentaculo(S, [(.5, 5.3, -.3), (1.4, 5.55, -.75), (2.25, 5.0, -.7), (2.35, 4.1, -.68), (2.0, 3.4, -.66), (1.5, 3.25, -.62)], .32, .1, CP); tentaculo(S, [(-.7, 5.5, .2), (-1.9, 6.1, .1), (-2.7, 6.0, 0), (-3.1, 6.5, 0), (-2.8, 6.95, 0), (-2.5, 6.7, 0)], .28, .09, CP); tentaculo(S, [(.7, 5.5, .2), (1.8, 6.0, .1), (2.9, 5.95, .1), (3.5, 5.0, -.2), (3.4, 3.8, -.45), (2.9, 3.2, -.55), (2.45, 2.8, -.3)], .3, .09, CP); repinta(S, i0); [olho(S, (s * .42, 5.75, -.72), .24, (s * .15, -.1, -1)) for s in (-1, 1)]; S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 5.3 - .55 * P[:, 0] ** 2) - .045, np.maximum(np.abs(P[:, 0]) - .28, P[:, 2])), '6a1826'); pontos(S, 0, 6.3, 0, 1.0, 16, 'f07a80', .13, 2)
    S.torus((-2.95, 2.5, -.55), .55, .2, 'fff6e8', k=0, R=rotm(rx=1.5708)); S.paint(lambda P: np.maximum(np.abs(P[:, 2] + .55) - .24, np.maximum(np.hypot(P[:, 0] + 2.95, P[:, 1] - 2.5) - .8, .25 - np.abs(np.sin(np.arctan2(P[:, 1] - 2.5, P[:, 0] + 2.95) * 2 + .8)) * -1 - .9 + .35)), 'e8502e'); return S
@ce
def n3cerca():
    S = Sculpt('n3cerca'); g = rg(5)
    for i in range(5): x = -1.75 + i * .875; h = 2.1 + g.uniform(-.25, .3); S.cap((x, 0, 0), (x + g.uniform(-.05, .05), h, 0), .24, ['7a5a40', '8a6a4c', '6c4e38'][i % 3], rb=.21, k=0); S.ell((x, h + .08, 0), (.25, .1, .25), 'b89468', k=.02); [S.torus((x, y, 0), .23, .06, 'e8d8a8', k=.01) for y in (1.55, 1.66)]
    for i in range(4): x = -1.75 + i * .875; [S.cap((x + .875 * t / 4, 1.6 - .28 * np.sin(np.pi * t / 4), -.2), (x + .875 * (t + 1) / 4, 1.6 - .28 * np.sin(np.pi * (t + 1) / 4), -.2), .08, 'e8d8a8', k=.02) for t in range(4)]
    S.ell((-1.3, .85, -.42), (.36, .4, .36), 'f07028', k=0); S.paint(lambda P: np.maximum(np.linalg.norm(P - V(-1.3, .85, -.42), axis=1) - .46, np.abs(P[:, 1] - .85) - .1), 'fff6e8'); S.cap((-1.3, 1.2, -.42), (-1.3, 1.45, -.3), .06, 'd8c890', k=0); S.ell((.5, .35, -.3), (.34, .3, .16), '3a8ab8', k=.02); S.ell((1.35, .2, -.35), (.4, .12, .4), 'ff9a50', k=0); [S.cap((1.35, .22, -.35), (1.35 + np.cos(a) * .42, .16, -.35 + np.sin(a) * .42), .13, 'ff9a50', rb=.06, k=.05) for a in np.arange(.3, 6.4, TAU / 5)]; S.cap((-2.15, .5, .12), (2.15, .5, .12), .12, '6c4e38', k=0); return S
@ce
def n3berco():  # concha de vieira aberta
    S = Sculpt('n3berco'); f = lambda P: .07 * np.cos(np.arctan2(P[:, 2], P[:, 0]) * 14); S.add(lambda P: smax(np.hypot(P[:, 0], P[:, 2]) - (1.1 + .4 * np.clip(P[:, 1] / .8, 0, 1)) + f(P), np.abs(P[:, 1] - .4) - .4 - .05 * np.cos(np.arctan2(P[:, 2], P[:, 0]) * 14), .06), 'ffb0a0', 0); S.add(lambda P: smax(np.hypot(P[:, 0], P[:, 2]) - (.92 + .4 * np.clip(P[:, 1] / .8, 0, 1)) + f(P) * .7, .3 - P[:, 1], .1), 'fff0e8', .05, sub=True)
    S.paint(lambda P: np.maximum(np.cos(np.arctan2(P[:, 2], P[:, 0]) * 14) - .1, 1.0 - np.hypot(P[:, 0], P[:, 2])), 'ff8a88', soft=.3); S.add(lambda P: smax(np.maximum(np.abs(np.hypot(P[:, 0], P[:, 1] - .3) - 0) - 1.75 + .1 * np.cos(np.arctan2(P[:, 1] - .3, P[:, 0]) * 16), np.abs(P[:, 2] - 1.15 - .12 * (P[:, 1] - .3) - .05 * np.cos(np.arctan2(P[:, 1] - .3, P[:, 0]) * 16)) - .1), .3 - P[:, 1], .05), 'ffc0b0', .05); S.paint(lambda P: np.maximum(np.cos(np.arctan2(P[:, 1] - .3, P[:, 0]) * 16) + .2, np.maximum(.95 - P[:, 2], .85 - P[:, 1])), 'ff8a88', soft=.3)
    [S.ell((x, .42, z), (r, r, r), 'fffaf4', k=0) for x, z, r in ((-.85, .35, .13), (.8, -.5, .1), (.75, .5, .15), (-.5, -.8, .1))]; palha(S, .8, .3, 16, ['7ac0a0', 'a8dcb8', '4a9a80']); return S
@ce
def n3cofre():  # baú de pirata com o polvo dentro segurando a tampa
    S = Sculpt('n3cofre'); W_ = '8a5a34'; S.rbox((0, .75, 0), (1.6, .72, 1.05), .1, W_, k=0); S.paint(lambda P: np.maximum(np.abs(((P[:, 1] + .02) % .36) - .18) * -1 + .15, P[:, 1] - 1.42), '6a4226'); [S.rbox((x, .75, 0), (.12, .76, 1.1), .05, 'e0a83a', k=0) for x in (-1.2, 0, 1.2)]; S.rbox((0, 1.45, 0), (1.66, .1, 1.1), .05, 'e0a83a', k=.01)
    R = rotm(rx=.62); S.add(lambda P: (lambda q: np.maximum(np.maximum(np.hypot(q[:, 1], q[:, 2]) - 1.05, np.abs(q[:, 0]) - 1.6), -q[:, 1]))(_l(P, V(0, 2.25, .75), R)), W_, 0); S.add(lambda P: (lambda q: np.maximum(np.maximum(np.hypot(q[:, 1], q[:, 2]) - .9, np.abs(q[:, 0]) - 1.45), -q[:, 1] - .3))(_l(P, V(0, 2.2, .72), R)), '4a2c1a', .02, sub=True); [S.add(lambda P, x=x: (lambda q: np.maximum(np.maximum(np.abs(np.hypot(q[:, 1], q[:, 2]) - 1.05) - .07, np.abs(q[:, 0] - x) - .12), -q[:, 1]))(_l(P, V(0, 2.25, .75), R)), 'e0a83a', 0) for x in (-1.2, 0, 1.2)]
    g = rg(6); [S.cyl((g.uniform(-1.3, 1.3), 1.5 + g.uniform(0, .16), g.uniform(-.8, .4)), .24, .08, 'ffd040', rad=.03, k=0, R=rotm(rx=g.uniform(-.5, .5), rz=g.uniform(-.5, .5))) for _ in range(20)]
    i0 = len(S.shapes); CP = '8a4ac0'; S.ell((0, 2.35, -.05), (.72, .78, .65), CP, k=.05); [olho(S, (s * .3, 2.3, -.6), .19, (s * .1, .1, -1)) for s in (-1, 1)]; S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.9 - .5 * P[:, 0] ** 2) - .03, np.maximum(np.abs(P[:, 0]) - .22, P[:, 2])), '3a1658'); tentaculo(S, [(-.5, 1.75, -.4), (-1.2, 1.9, -.9), (-1.75, 1.4, -1.1), (-1.6, .7, -1.25), (-1.1, .5, -1.25), (-1.0, .85, -1.25)], .24, .07, CP, 'e8c8ff'); tentaculo(S, [(.5, 1.75, -.4), (1.2, 2.0, -.9), (1.9, 1.7, -1.0), (2.1, 1.0, -1.1), (1.7, .5, -1.25), (1.35, .7, -1.25)], .24, .07, CP, 'e8c8ff'); tentaculo(S, [(-.5, 2.0, .2), (-1.4, 2.7, .3), (-1.7, 3.3, .6), (-1.3, 3.5, .9)], .2, .08, CP, 'e8c8ff'); tentaculo(S, [(.5, 2.0, .2), (1.3, 2.7, .1), (1.7, 3.3, -.1), (1.5, 3.75, -.2), (1.2, 3.5, -.2)], .2, .06, CP, 'e8c8ff'); S.cyl((1.45, 3.45, -.32), .3, .09, 'ffd040', rad=.03, k=0, R=rotm(rx=1.5708)); repinta(S, i0); pontos(S, 0, 2.45, 0, .7, 14, 'b080e0', .09, 3); [olho(S, (s * .3, 2.3, -.6), .19, (s * .1, .1, -1)) for s in (-1, 1)]; S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.9 - .5 * P[:, 0] ** 2) - .03, np.maximum(np.abs(P[:, 0]) - .22, P[:, 2])), '3a1658'); return S
# ================================================================ 4. IGARAPÉ (vitória-régia, jacaré e sucuri)
@ce
def n4portao():  # sucuri enrolada em dois troncos; a placa pende dela
    S = Sculpt('n4portao'); from base4 import curva
    for s in (-1, 1):
        galho(S, [(s * 3.2, -.2, .1), (s * 2.95, 1.6, 0), (s * 3.05, 3.4, 0), (s * 2.85, 5.6, 0)], .5, .34, '6a5038', k=.1); [S.cap((s * 3.05, .5, 0), (s * 3.05 + np.cos(a) * .85, -.15, np.sin(a) * .8), .22, '6a5038', rb=.08, k=.15) for a in (.4, 1.7, 2.9, 4.2, 5.4)]; S.paint(lambda P, s=s: np.maximum(np.hypot(P[:, 0] - s * 3.0, P[:, 2]) - .9, .75 - np.sin(P[:, 1] * 2.2 + s) * np.sin(np.arctan2(P[:, 2], P[:, 0] - s * 3) * 3)), '6fa84a', soft=.2)
        for i in range(5): leafblade(S, (s * 2.85, 5.5, 0), (s * (.4 + i * .1), .75 - .25 * i, np.sin(i * 1.9) * .9), 1.5, .28, ['3f9a4a', '6cc05a'][i % 2], .6)
    h = [(-3.0 + np.cos(t) * .58, .5 + t * .42, np.sin(t) * .58) for t in np.arange(0, 9.6, .5)]; h2 = [(-2.2, 5.0, -.5), (-1.2, 5.35, -.25), (0, 5.0, -.1), (1.2, 5.3, -.2), (2.2, 5.15, -.45), (2.9, 4.6, -.6), (3.55, 4.0, -.2), (3.3, 3.6, .5), (2.6, 3.2, .3), (2.45, 2.75, -.45), (2.9, 2.5, -.95)]
    p = [np.array(q) for q in h] + [np.array(q) for q in curva(h2, 4)]; n = len(p) - 1; rr = lambda i: .13 + .2 * min(1, i / 10) - .06 * max(0, (i - n + 6) / 6); [S.cap(p[i], p[i + 1], rr(i), '8a9a2c', rb=rr(i + 1), k=.03) for i in range(n)]
    PM = np.array(p); S.paint(lambda P: np.maximum(np.min([np.linalg.norm(P - q, axis=1) for q in PM[::2]], 0) - .3 + .0, .0 * P[:, 0] - .02), '9aac38'); S.paint(lambda P: np.min([np.linalg.norm((P - q - V(0, .1, -.12)), axis=1) for q in PM[1::3]], 0) - .2, '3a3a1c'); S.paint(lambda P: np.min([np.linalg.norm((P - q - V(0, .1, -.12)), axis=1) for q in PM[1::3]], 0) - .1, 'f0c840')
    S.ell((2.95, 2.42, -1.2), (.42, .28, .5), '8a9a2c', k=.08); [olho(S, (2.95 + s * .27, 2.62, -1.35), .11, (s * .4, .2, -1), iris='181818', branco='ffd838') for s in (-1, 1)]; S.cap((2.95, 2.35, -1.65), (2.95, 2.3, -2.0), .035, 'e8304a', k=0); [S.cap((2.95, 2.3, -2.0), (2.95 + s * .12, 2.27, -2.15), .025, 'e8304a', k=0) for s in (-1, 1)]; placa(S, '1f8a86', 'e8f4d8'); [S.cap((x, 4.7, -.42), (x, 5.1, -.2), .06, 'd8c890', k=0) for x in (-1.9, 1.9)]; return S
@ce
def n4cerca():
    A = Arvore('n4cerca'); g = A.g; S = A.S; A.t[0] = pfolha('2f8a50', '5cb860', 'b8e8a0', 7, seed=1); A.t[1] = pfolha('5cb050', 'a8dc68', 'ecf8b8', 7, seed=2); S.rbox((0, .1, 0), (2.15, .22, .42), .15, '5a4a34', k=0)
    for i in range(9): x = -1.95 + i * .487; h = 1.9 + .35 * np.sin(i * 2.1) + g.uniform(-.1, .1); c = ['8fae4c', 'a8c060', '7a9a40'][i % 3]; S.cap((x, 0, 0), (x, h, 0), .2, c, k=0); [S.torus((x, y, 0), .2, .045, 'd8dca0', k=.01) for y in np.arange(.55 + .1 * (i % 2), h, .62)]; S.cyl((x, h + .1, 0), .17, .1, 'e8e4b0', rad=.03, k=.02)
    for y in (.75, 1.55): S.cap((-2.15, y, -.22), (2.15, y, -.22), .07, 'c8a868', k=0)
    for x, y in ((-1.5, .5), (0.2, .45), (1.6, .6)): [A.folha((x, y, -.35), (np.cos(a), .35, -.55), (0, 1, -.6), .85, .3, i % 2, cai=.4, fora=(0, .6, -1)) for i, a in enumerate(np.arange(-.3, 3.6, .75))]
    for x, y in ((-.8, 1.1), (1.05, 1.0)): [S.ell((x + np.cos(a) * .17, y + np.sin(a) * .17, -.36), (.14, .11, .06), 'f07ab0', k=.02, R=rotm(rz=a)) for a in np.arange(0, 6.2, TAU / 6)]; S.ell((x, y, -.4), (.09, .09, .06), 'ffe060', k=0)
    return A
@ce
def n4berco():  # vitória-régia com flor aberta em volta do ovo
    S = Sculpt('n4berco'); a_ = lambda P: np.arctan2(P[:, 2], P[:, 0]); S.add(lambda P: smax(np.hypot(P[:, 0], P[:, 2]) - 1.45 - .12 * np.clip((P[:, 1]) / .5, 0, 1), np.abs(P[:, 1] - .2) - .22, .05), '3f9a4a', 0); S.add(lambda P: smax(np.hypot(P[:, 0], P[:, 2]) - 1.32 - .12 * np.clip((P[:, 1]) / .5, 0, 1), .2 - P[:, 1], .05), '5cb858', .04, sub=True); S.paint(lambda P: np.maximum(np.abs(np.sin(a_(P) * 9)) * np.hypot(P[:, 0], P[:, 2]) - .13, np.hypot(P[:, 0], P[:, 2]) - 1.32), 'a8dc88'); S.paint(lambda P: np.maximum(1.42 - np.hypot(P[:, 0], P[:, 2]), P[:, 1] - .36), 'b84a6a', soft=.1)
    for n, r, y, c, t in ((11, 1.08, .42, 'ffb8d8', .75), (9, .92, .5, 'ffe0ee', 1.0)): [S.ell((np.cos(a) * r, y, np.sin(a) * r), (.34, .09, .22), c, k=.02, R=rotm(ry=-a) @ rotm(rz=t)) for a in np.arange(0, 6.2, TAU / n)]
    S.cyl((0, .24, 0), .85, .14, 'ffe88a', rad=.05, k=.02); palha(S, .7, .3, 14, ['ffd040', 'ffe88a']); return S
@ce
def n4cofre():  # jacaré gordo de boca aberta, com passarinho palitando o dente
    S = Sculpt('n4cofre'); V1, V2 = '5a9a48', '86c05a'; S.ell((0, 1.0, .45), (1.35, 1.0, 1.35), V1, k=.05); S.ell((0, .85, -.1), (1.05, .8, 1.0), 'e8e8a0', k=.08); [S.ell((s * 1.05, .3, -.6), (.42, .3, .55), V1, k=.08) for s in (-1, 1)]; [S.cap((s * 1.05 + (j - 1) * .2, .16, -1.0), (s * 1.05 + (j - 1) * .24, .1, -1.28), .09, 'fff6d8', rb=.03, k=.02) for s in (-1, 1) for j in range(3)]; [S.cap((s * 1.0, 1.3, -.4), (s * .85, .95, -1.05), .22, V1, rb=.18, k=.1) for s in (-1, 1)]
    S.rbox((0, 1.75, -1.0), (.72, .2, 1.05), .18, V2, k=.12); S.rbox((0, 1.88, -1.0), (.55, .1, .9), .08, 'e8707a', k=.02); R = rotm(rx=.58); S.rbox((0, 2.75, -.72), (.74, .24, 1.1), .2, V1, k=.12, R=R); S.rbox((0, 2.52, -.78), (.56, .1, .92), .08, 'c84a5a', k=.02, R=R); S.ell((0, 2.2, .3), (.88, .75, .75), V1, k=.2)
    for s in (-1, 1): S.ell((s * .42, 3.0, .15), (.32, .34, .32), V1, k=.06); olho(S, (s * .42, 3.08, -.06), .21, (s * .1, 0, -1), iris='2a3a18', branco='fff4b0'); [S.cap((s * .6, 1.9, -1.85 + j * .36), (s * .6, 2.14, -1.85 + j * .36), .09, 'ffffff', rb=.02, k=0) for j in range(5)]; q = [V(s * .6, 0, 0) + V(0, 2.75, -.72) + R @ V(0, -.2, -.95 + j * .4) for j in range(4)]; [S.cap(tuple(o), tuple(o + V(0, -.24, 0)), .09, 'ffffff', rb=.02, k=0) for o in q]; S.ell(tuple(V(s * .26, 2.75, -.72) + R @ V(0, .26, -.95)), (.14, .12, .14), V1, k=.04)
    for j in range(6): y, z = 2.5 - .05 * j ** 1.6, .75 + j * .22; S.cap((0, y - .1, z), (0, y + .28 - j * .02, z + .08), .16, '3f7a3a', rb=.03, k=.03)
    tentaculo(S, [(0, .7, 1.4), (.6, .4, 1.9), (1.4, .3, 1.7), (1.8, .5, 1.1), (1.75, .9, .7)], .5, .1, V1, '3f7a3a', 6, (0, 1, 0)); S.paint(lambda P: np.maximum(np.sin(P[:, 0] * 6) * np.sin(P[:, 1] * 6 + P[:, 2] * 3) * -1 + .55, -.1 - P[:, 2]), '4a8640', soft=.2); p = V(.3, 2.18, -1.55); S.ell(tuple(p), (.17, .16, .22), '3ab0e0', k=.02); S.ell(tuple(p + V(0, .18, -.12)), (.13, .13, .13), '3ab0e0', k=.03); S.cap(tuple(p + V(0, .18, -.24)), tuple(p + V(.02, .16, -.42)), .04, 'ffb030', rb=.01, k=0); [S.ell(tuple(p + V(s * .08, .22, -.21)), (.03, .035, .03), '101010', k=0) for s in (-1, 1)]; return S
if __name__ == '__main__':
    import importlib
    FC = {}
    for m in ('centro2', 'centro3', 'centro4', 'centro8', 'quintal9', 'casario', 'casario2','inquilinos'):
        if os.path.exists(m + '.py'): q = importlib.import_module(m); C_.update(q.C_); FC.update(getattr(q, 'FACES', {}))
    for n in sys.argv[1:]:
        o = C_[n]()
        if isinstance(o, Arvore): o.salva(faces=int(os.environ.get('FACES', 1500)), tex=1024, step=.05)
        else:
            f, st, tx = FC.get(n) or (9000 if 'portao' in n else 7000 if 'cofre' in n else 2600 if 'cerca' in n else 2200 if 'berco' in n else 6000, .055 if 'portao' in n else .04, 512 if 'berco' in n or 'cerca' in n else 1024)
            i = {'ilha_' + n: o.build('out/ilha_' + n, step=float(os.environ.get('STEP', st)), faces=f, tex=tx)}; json.dump(i, open('out/info_ilha_%s.json' % n, 'w')); print(n, i, flush=True)

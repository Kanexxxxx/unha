# Objetos gigantes das ilhas. Uso: python3 props.py nomes...   (base em y=0, frente para -Z)
import sys as _s, sculpt_big; _s.modules['sculpt'] = sculpt_big
from chars import *
import chars, os
C.clear()
TAU = 2 * np.pi
def fold(P, n, off=0.0):  # repete a mesma forma n vezes em volta do eixo Y (barato)
    a = np.arctan2(P[:, 2], P[:, 0]) + off; w = TAU / n; a = (a + w / 2) % w - w / 2; r = np.hypot(P[:, 0], P[:, 2])
    return np.stack([r * np.cos(a), P[:, 1], r * np.sin(a)], 1)
def mirx(P): return np.stack([np.abs(P[:, 0]), P[:, 1], P[:, 2]], 1)
def ang(P): return np.arctan2(P[:, 2], P[:, 0])
def rad(P): return np.hypot(P[:, 0], P[:, 2])
def disc(S, x, y, r, col, z=-9, d=None):
    p, n = surface_point(S, (x, y, z), (0, 0, 1)); disc_paint(S, p, n, r, col)
def bend(pts): return [V(*p) for p in pts]
def rope(S, pts, r0, r1, col, k=0.1):
    n = len(pts) - 1
    for i in range(n): S.cap(pts[i], pts[i + 1], r0 + (r1 - r0) * i / n, col, rb=r0 + (r1 - r0) * (i + 1) / n, k=k)
def leafblade(S, base, d, L, w, col, droop=0.5, col2=None, k=0.05, seg=6):
    d = np.array(d, float); d /= np.linalg.norm(d); side = np.cross(d, V(0, 1, 0)); side /= np.linalg.norm(side) + 1e-9; prev = None
    for i in range(seg):
        t = (i + .5) / seg; c = V(*base) + d * L * t - V(0, 1, 0) * droop * L * t * t; dd = d - V(0, 1, 0) * 2 * droop * t; dd /= np.linalg.norm(dd); up = np.cross(side, dd); R = np.stack([side, up, dd], 1)
        S.ell(tuple(c), (w * np.sin(np.pi * min(t + .12, .97)) ** .8, .09, L / seg * .95), col if (i % 2 == 0 or not col2) else col2, k=k, R=R)

# ---------------------------------------------------------------- FEIRA
LET = {'4': [(.7, 0, .7, 1), (.7, 1, 0, .35), (0, .35, 1, .35)], '7': [(0, 1, 1, 1), (1, 1, .35, 0)], 'S': [(1, 1, 0, 1), (0, 1, 0, .5), (0, .5, 1, .5), (1, .5, 1, 0), (1, 0, 0, 0)], 'O': [(0, 0, 0, 1), (0, 1, 1, 1), (1, 1, 1, 0), (1, 0, 0, 0)], 'V': [(0, 1, .5, 0), (.5, 0, 1, 1)], 'T': [(0, 1, 1, 1), (.5, 1, .5, 0)], 'L': [(0, 1, 0, 0), (0, 0, 1, 0)], 'G': [(1, 1, 0, 1), (0, 1, 0, 0), (0, 0, 1, 0), (1, 0, 1, .45), (1, .45, .55, .45)], 'X': [(0, 0, 1, 1), (0, 1, 1, 0)], 'E': [(0, 0, 0, 1), (0, 1, 1, 1), (0, .5, .8, .5), (0, 0, 1, 0)], 'P': [(0, 0, 0, 1), (0, 1, 1, 1), (1, 1, 1, .5), (1, .5, 0, .5)], 'A': [(0, 0, .5, 1), (.5, 1, 1, 0), (.25, .4, .75, .4)], '0': [(0, 0, 0, 1), (0, 1, 1, 1), (1, 1, 1, 0), (1, 0, 0, 0)], 'R': [(0, 0, 0, 1), (0, 1, 1, 1), (1, 1, 1, .5), (1, .5, 0, .5), (.4, .5, 1, 0)], '$': [(1, .9, 0, .9), (0, .9, 0, .5), (0, .5, 1, .5), (1, .5, 1, .1), (1, .1, 0, .1), (.5, -.15, .5, 1.15)], '1': [(.5, 0, .5, 1), (.5, 1, .15, .75)]}
def escreve(S, txt, c, h, cor, tol=.06):  # letra pintada, lida por quem olha de -Z (a tinta não espelha)
    w = h * .62; gap = h * .34; W = len(txt) * w + (len(txt) - 1) * gap; seg = []
    for i, ch in enumerate(txt):
        x0 = c[0] + W / 2 - i * (w + gap)
        for a, b, d, e in LET[ch]: seg.append(((x0 - a * w, c[1] - h / 2 + b * h), (x0 - d * w, c[1] - h / 2 + e * h)))
    def f(P):
        o = np.full(len(P), 9.0)
        for (ax, ay), (bx, by) in seg:
            dx, dy = bx - ax, by - ay; t = np.clip(((P[:, 0] - ax) * dx + (P[:, 1] - ay) * dy) / (dx * dx + dy * dy), 0, 1); o = np.minimum(o, np.hypot(P[:, 0] - ax - t * dx, P[:, 1] - ay - t * dy))
        return np.maximum(o - h * .085, np.abs(P[:, 2] - c[2]) - tol)
    S.paint(f, cor)

@reg
def barraca():
    S = Sculpt('barraca')
    for x in (-2.6, 2.6):
        for z, h in ((-1.6, 4.3), (1.6, 5.2)): S.cap((x, 0, z), (x, h, z), .14, 'a8713c', k=0)
    S.rbox((0, 1.55, -.6), (2.7, .12, 1.3), .08, 'c98a4a', k=.02); S.rbox((0, .8, -1.75), (2.7, .72, .08), .06, 'e9dcc0', k=.02)
    S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 9) % .9) - .45) - .22, np.maximum(P[:, 2] + 1.6, P[:, 1] - 1.45)), 'd8432f')
    R = rotm(rx=np.radians(-17))
    S.add(lambda P: d_rbox(P - np.stack([0 * P[:, 0], .06 * np.cos(P[:, 0] * TAU / 1.1), 0 * P[:, 0]], 1), V(0, 4.85, -.1), V(3.2, .1, 2.35), .08, R), 'fbf3df', 0)
    S.add(lambda P: smax(d_rbox(P, V(0, 3.95, -2.3), V(3.2, .42, .07), .05), .0 + -(np.hypot(((P[:, 0] + 11) % 1.1) - .55, np.minimum(P[:, 1] - 3.95, 0) * 1.0) - .56) * -1, .03), 'fbf3df', .03)
    S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 11) % 2.2) - .55) - .55, 3.45 - P[:, 1] + .0 * P[:, 0]), 'e2452f')
    r = np.random.default_rng(3)
    for i, (x, c, rr) in enumerate(((-1.9, 'ff9d2e', .3), (-.65, 'f2d13a', .27), (.65, 'e23b3b', .27), (1.9, '6fbf3a', .32))):
        S.rbox((x, 1.8, -.8), (.58, .2, .85), .05, 'b77b40', k=.01)
        for a in range(3):
            for b in range(4): S.ell((x - .36 + a * .36 + r.uniform(-.04, .04), 2.05 + (.16 if (a + b) % 2 else 0), -1.4 + b * .4), (rr * .72, rr * .72, rr * .72), c, k=.01)
    S.rbox((0, 3.05, -1.75), (.85, .32, .05), .04, '2f7d4a', k=0, R=rotm(rz=.05)); S.cap((-.6, 3.3, -1.75), (-.6, 4.4, -1.75), .06, 'd8c8a0', k=0); S.cap((.6, 3.35, -1.75), (.6, 4.4, -1.75), .06, 'd8c8a0', k=0)
    escreve(S, 'XEPA', (0, 3.05, -1.8), .34, 'fff6da')
    return S
@reg
def abacaxizao():
    S = Sculpt('abacaxizao')
    def body(P):
        a = ang(P); y = P[:, 1]; u = (a / TAU * 14 + y * 1.0) % 1 - .5; v = (a / TAU * 14 - y * 1.0) % 1 - .5
        return d_ell(P, V(0, 3.6, 0), V(2.6, 3.9, 2.6)) - .17 * (1 - np.maximum(np.abs(u), np.abs(v)) * 2)
    S.add(body, 'f0b02c', 0)
    def eyesp(P):
        a = ang(P); y = P[:, 1]; u = (a / TAU * 14 + y) % 1 - .5; v = (a / TAU * 14 - y) % 1 - .5; return np.hypot(u, v) - .13
    S.paint(lambda P: np.maximum(eyesp(P), P[:, 1] - 7.2), '8a4f14', soft=.12)
    for ring, (n, L, up, y) in enumerate(((9, 3.0, .8, 7.0), (8, 3.3, 1.6, 7.3), (6, 3.5, 3.4, 7.5))):
        def leaf(P, n=n, L=L, up=up, y=y, o=ring * .35):
            Q = fold(P, n, o); d = V(1, up, 0) / np.hypot(1, up); q = Q - V(.25, y, 0); t = np.clip(q @ d / L, 0, 1); c = np.outer(t * L, d) + np.stack([.5 * t * t, -.45 * t * t * L / (1 + up), 0 * t], 1); e = q - c
            return np.linalg.norm(e * V(1, 1, .7), axis=1) - .36 * (1 - t) ** .7 - .03
        S.add(leaf, ['3f8f3c', '57ab46', '7cc858'][ring], .06)
    for sx in (1, -1): S.rbox((sx * 1.02, 4.9, -2.45), (.92, .62, .16), .3, '17181f', k=.03, R=rotm(ry=sx * -.32)); S.cap((sx * 1.9, 5.0, -2.15), (sx * 2.7, 5.1, -.2), .13, '17181f', k=.03); S.paint(lambda P, sx=sx: d_ell(P, V(sx * 1.02 - .35, 5.2, -2.7), V(.4, .1, .4), rotm(rz=.5)), 'cfe6ff', soft=.05)
    S.cap((-.2, 5.05, -2.75), (.2, 5.05, -2.75), .13, '17181f', k=.03)
    p, n = surface_point(S, (0, 3.2, -9), (0, 0, 1)); smile(S, p, n, 2.0, .35, .13, '5a2c10')
    return S
@reg
def melancionaca():  # pórtico: melancia gigante partida, atravessada pela rua
    S = Sculpt('melancionaca')
    e = lambda P, s: d_ell(P, V(0, 3.6, 0), V(5.2 * s, 4.4 * s, 3.4 * s))
    S.add(lambda P: smax(e(P, 1), P[:, 2] * -1 - 1.0, .1), '2d8a40', 0)
    S.paint(lambda P: np.maximum(np.abs(np.sin(np.arctan2(P[:, 1] - 3.6, P[:, 0]) * 6 + .5 * np.sin(P[:, 2] * 3))) - .42, -P[:, 2] - .92), '14552a', soft=.05)
    S.paint(lambda P: np.maximum(P[:, 2] + .93, e(P, .985) * 1), 'eef7c6'); S.paint(lambda P: np.maximum(P[:, 2] + .92, np.hypot(P[:, 0] / 5.2, (P[:, 1] - 3.6) / 4.4) * 4.4 - 3.65), 'ff4a55', soft=.12)
    for i in range(26):
        a = i * 2.4; q = 1.9 + 1.4 * ((i * .618) % 1); x, y = np.cos(a) * q * 1.18, 3.7 + np.sin(a) * q
        if abs(x) < 1.9 and y < 4.0: continue
        S.paint(lambda P, x=x, y=y, a=a: np.maximum(d_ell(P, V(x, y, -1), V(.13, .24, .3), rotm(rz=a - np.pi / 2)), P[:, 2] + .9), '24120e')
    S.carve(lambda P: smin(np.maximum(np.abs(P[:, 0]) - 1.65, P[:, 1] - 2.2), np.hypot(P[:, 0], P[:, 1] - 2.2) - 1.65, .02), 'ff7480', k=.12)
    S.carve(lambda P: smin(smin(d_ell(P, V(4.4, 6.6, -1), V(1.3, 1.2, 1.4)), d_ell(P, V(3.0, 7.4, -1), V(1.1, 1.0, 1.4)), .05), d_ell(P, V(4.9, 5.2, -1), V(.9, .9, 1.2)), .05), 'ff7480', k=.1)
    rope(S, bend([(-1, 7.7, 1), (-1.3, 8.6, 1.3), (-.6, 9.2, 1.6), (.2, 8.9, 1.9)]), .22, .1, '5f8f36')
    return S
@reg
def caixote():
    S = Sculpt('caixote')
    for y in (.45, 1.2, 1.95):
        S.add(lambda P, y=y: smax(d_rbox(P, V(0, y, 0), V(1.7, .3, 1.7), .04), -d_rbox(P, V(0, y, 0), V(1.55, .6, 1.55), .02), .02), 'c08a4c', .0)
    for x in (-1.5, 1.5):
        for z in (-1.5, 1.5): S.rbox((x, 1.2, z), (.18, 1.2, .18), .04, '99652f', k=.01)
    S.rbox((0, 1.0, 0), (1.5, .8, 1.5), .05, '7a4f26', k=0); r = np.random.default_rng(1)
    for i in range(20): S.ell((-1.05 + (i % 5) * .52 + r.uniform(-.06, .06), 2.1 + r.uniform(0, .35), -1.1 + (i // 5) * .72 + r.uniform(-.06, .06)), (.42, .4, .42), ['ff9421', 'ffa93a'][i % 2], k=.015)
    for i in range(5): S.ell((-1 + i * .5, 2.62, -.9 + (i * .77) % 1.8), (.16, .04, .28), '4da23c', k=.01, R=rotm(ry=i))
    S.paint(lambda P: np.maximum(d_rbox(P, V(0, 1.2, -1.7), V(.75, .2, .1), .1), -9), 'e2452f')
    return S
@reg
def bananeira():
    S = Sculpt('bananeira'); rope(S, bend([(0, 0, 0), (.1, 1.6, 0), (.0, 3.4, .1), (.15, 5.0, .1)]), .55, .34, '8fae5a')
    for i in range(6): S.paint(lambda P, i=i: np.maximum(np.abs(P[:, 1] - .6 - i * .75 - .3 * np.sin(ang(P))) - .07, P[:, 1] - 5), '6d7f3c', soft=.1)
    for i in range(8): a = i / 8 * TAU + .2; leafblade(S, (.15, 5.0, .1), (np.cos(a), .95 if i % 2 else .55, np.sin(a)), 4.0 if i % 2 else 3.6, .8, '4fae46', .5, '5dbf50')
    S.cap((.3, 4.9, -.3), (.7, 3.6, -.9), .1, '7a9a48', k=.03)
    for k in range(3):
        for i in range(6): a = i / 6 * TAU; S.cap((.7 + np.cos(a) * .22, 3.4 - k * .38, -.9 + np.sin(a) * .22), (.7 + np.cos(a) * .42, 3.75 - k * .38, -.9 + np.sin(a) * .42), .11, 'ffd23a', k=.02)
    S.ell((.72, 2.35, -.9), (.2, .36, .2), '8c2f4c', k=.04)
    return S
@reg
def balanca():
    S = Sculpt('balanca'); S.cyl((0, .2, 0), 1.3, .4, '5a5f6b', rad=.1, k=0); S.cap((0, .3, 0), (0, 5.4, 0), .16, '6a7080', k=.1); S.cap((0, 5.4, 0), (0, 5.4, -1.3), .13, '6a7080', k=.05)
    S.cyl((0, 4.3, -1.3), .95, .45, 'f3efe4', rad=.08, k=0, R=rotm(rx=np.pi / 2)); S.torus((0, 4.3, -1.52), .92, .09, 'd8402e', k=.01, R=rotm(rx=np.pi / 2)); S.cap((0, 5.4, -1.3), (0, 5.1, -1.3), .06, '333844', k=0)
    for i in range(12): a = i / 12 * TAU; S.paint(lambda P, a=a: d_ell(P, V(np.cos(a) * .7, 4.3 + np.sin(a) * .7, -1.52), V(.05, .05, .2)), '222222')
    S.cap((0, 4.3, -1.58), (.42, 4.72, -1.58), .05, 'd8402e', k=0); S.cap((0, 3.4, -1.3), (0, 3.0, -1.3), .05, '333844', k=0)
    for x in (-.8, .8): S.cap((0, 3.0, -1.3), (x, 1.75, -1.3), .035, '888d98', k=0)
    S.add(lambda P: smax(d_ell(P, V(0, 1.9, -1.3), V(1.15, .55, 1.15)), -d_ell(P, V(0, 2.15, -1.3), V(1.05, .55, 1.05)), .03), 'b9c0cc', 0); S.ell((-.2, 1.85, -1.2), (.42, .35, .42), 'e23b3b', k=0); S.ell((.4, 1.85, -1.5), (.36, .33, .36), 'ff9d2e', k=0)
    return S

@reg
def luvona():  # luva de boxe gigante apontando para -Z
    S = Sculpt('luvona'); red = 'd8352c'
    S.ell((0, 0, -1.2), (1.9, 1.75, 1.75), red, k=0); S.ell((0, .25, .3), (1.6, 1.5, 1.6), red, k=.5); S.cap((-1.35, .5, .3), (-1.5, .35, -1.6), .62, red, rb=.7, k=.18)
    S.cyl((0, .2, 1.9), 1.35, 1.3, 'fbf3df', rad=.25, k=.12, R=rotm(rx=np.pi / 2)); S.torus((0, .2, 1.35), 1.38, .14, 'f2b705', k=.03, R=rotm(rx=np.pi / 2))
    for i in range(4): S.cap((-.5, 1.72, .9 - i * .45), (.5, 1.76, .6 - i * .45), .07, 'fbf3df', k=.02); S.cap((.5, 1.72, .9 - i * .45), (-.5, 1.76, .6 - i * .45), .07, 'fbf3df', k=.02)
    S.paint(lambda P: np.maximum(np.abs(P[:, 1] + .15 + .2 * np.sin(P[:, 0] * 2)) - .035, P[:, 2] + 1.6), '9c1f1c'); S.paint(lambda P: d_ell(P, V(.75, 1.2, -1.9), V(.55, .28, .4), rotm(rz=-.4)), 'ff8a7a', soft=.35)
    return S

@reg
def perigomelancia():  # melancia inteira, brava, que rola
    S = Sculpt('perigomelancia'); S.ell((0, 2, 0), (2.25, 2, 2), '2f8f3e', k=0)
    S.paint(lambda P: np.abs(np.sin(np.arctan2(P[:, 1] - 2, P[:, 2]) * 4 + .35 * np.sin(P[:, 0] * 5))) - .38, '14521f', soft=.08); S.cap((2.2, 2, 0), (2.7, 2.2, .1), .13, '7a5a2c', k=.06)
    for a in (0, np.pi):  # cara dos dois lados: rolando, sempre aparece uma
        for sx in (1, -1): S.paint(lambda P, a=a, sx=sx: d_ell(P, V(sx * .7, 2 + .45, -1.75 * np.cos(a)), V(.42, .46, .6)), 'ffffff'); S.paint(lambda P, a=a, sx=sx: d_ell(P, V(sx * .6, 2 + .38, -1.75 * np.cos(a)), V(.19, .24, .6)), '15110f'); S.paint(lambda P, a=a, sx=sx: d_cap(P, V(sx * .3, 2.75, -1.75 * np.cos(a)), V(sx * 1.2, 3.1, -1.55 * np.cos(a)), .16), '15110f')
        S.paint(lambda P, a=a: d_ell(P, V(0, 1.35, -1.8 * np.cos(a)), V(.75, .28, .6)), '6e0f16'); S.paint(lambda P, a=a: np.maximum(d_ell(P, V(0, 1.35, -1.8 * np.cos(a)), V(.7, .24, .6)), .08 - np.abs(((P[:, 0] + 9) % .3) - .15)), 'fff6e0')
    return S

def copa(S, C, R, n, cores, seed, k=.35, sq=.7):
    # copa em nuvens: bolas grandes embaixo, claras em cima, com folhinhas marcadas
    r = np.random.default_rng(seed)
    for i in range(n):
        y = 1 - (i / (n - 1)) * 1.25; q = np.sqrt(max(0, 1 - y * y)); th = i * 2.39996; rr = r.uniform(.42, .56) * R
        S.ell((C[0] + np.cos(th) * q * R * .72, C[1] + y * R * sq * .72, C[2] + np.sin(th) * q * R * .72), (rr, rr * .74, rr), cores[1] if y > .1 else cores[0], k=k)
    S.ell(C, (R * .8, R * .55, R * .8), cores[0], k=k)
    # luz de cima e folhas em V
    S.paint(lambda P: np.maximum(C[1] + R * .25 - P[:, 1] + .25 * np.sin(P[:, 0] * 3) * np.sin(P[:, 2] * 3), C[1] - R - P[:, 1]), cores[2], soft=.5)
    # folhinhas em V: uma conta só para todas (vizinho mais próximo na direção), em vez de centenas de pincéis
    from scipy.spatial import cKDTree
    m = int(26 * R * R); D = r.normal(size=(m, 3)); D /= np.linalg.norm(D, axis=1)[:, None]; T = cKDTree(D)
    U = np.cross(D, r.normal(size=(m, 3))); U /= np.linalg.norm(U, axis=1)[:, None]; W = np.cross(D, U); L = r.uniform(.16, .27, m); C0 = V(*C)
    def leaf(P, par):
        Q = P - C0; d = np.linalg.norm(Q, axis=1) + 1e-6; _, i = T.query(Q / d[:, None]); E = Q - D[i] * d[:, None]
        x, y = (E * U[i]).sum(1), np.abs((E * W[i]).sum(1)); l = L[i]; t = np.clip((x + .7 * y) / (1.49 * l), 0, 1)
        g = np.hypot(x - t * l, y - t * .7 * l) - .22 * l * (1.1 - .6 * t)
        return np.maximum(np.maximum(g, C0[1] - R * .75 - P[:, 1]), np.where((i % 3 == 0) == par, -9, 9))
    S.paint(lambda P: leaf(P, False), cores[3]); S.paint(lambda P: leaf(P, True), cores[2])
@reg
def mangueira():  # mangueira velha (manga e balanço são peças soltas, para balançar)
    S = Sculpt('mangueira'); b = '8a5f40'; S.cap((0, -.3, 0), (.15, 2.9, 0), .62, b, rb=.5, k=0)
    for i in range(6): a = i * 1.05 + .3; S.cap((0, .7, 0), (np.cos(a) * 1.35, -.25, np.sin(a) * 1.35), .34, b, rb=.12, k=.25)
    for t in ((2.0, 4.6, .8), (-1.7, 4.7, 1.0), (.5, 4.9, -1.7), (-.8, 5.2, -.6)): S.cap((.15, 2.6, 0), t, .42, b, rb=.2, k=.2)
    S.cap((.6, 3.1, -.3), (2.9, 3.75, -1.5), .2, b, rb=.13, k=.15)
    S.paint(lambda P: np.maximum(np.abs(np.sin(np.arctan2(P[:, 2], P[:, 0]) * 7 + np.sin(P[:, 1] * 2.4))) - .16, P[:, 1] - 3.4), '6a4630', soft=.08)
    copa(S, (0, 6.0, 0), 3.5, 26, ('2f7a34', '3f9a3c', '6fc04a', '256629'), 5)
    for sx in (-.1, .1): S.torus((2.6 + sx * .8, 3.72, -1.38), .2, .05, 'e6d3a0', k=0, R=rotm(rz=np.pi / 2))  # nó da corda; o pneu é outra peça
    p, n = surface_point(S, (0, 1.5, -9), (0, 0, 1))  # coração entalhado com D + C
    for sx in (1, -1): S.paint(lambda P, sx=sx: np.abs(d_ell(P, p + V(sx * .13, .06, 0), V(.17, .22, .3), rotm(rz=sx * .5))) - .03, 'f0cf9a')
    return S
@reg
def manga():  # pendurada: o alto do cabinho fica em y=0
    S = Sculpt('manga'); S.cap((0, 0, 0), (.02, -.75, 0), .055, '4a3a20', rb=.045, k=0)
    S.ell((.03, -1.22, 0), (.36, .5, .32), 'ffb43c', k=.02); S.ell((.14, -1.52, 0), (.2, .22, .2), 'ffb43c', k=.14); S.ell((-.08, -.86, 0), (.2, .16, .2), 'f2c94a', k=.1)
    S.paint(lambda P: d_ell(P, V(-.22, -1.02, -.1), V(.34, .42, .4)), 'f2543a', soft=.22); S.paint(lambda P: d_ell(P, V(.2, -1.5, .1), V(.2, .2, .3)), 'a8c84a', soft=.18)
    r = np.random.default_rng(2); [S.paint(lambda P, c=V(*(np.array([.03, -1.2, 0]) + r.normal(size=3) * [.2, .28, .2])): np.linalg.norm(P - c, axis=1) - .032, 'ffe08a', soft=.02) for _ in range(26)]
    leafblade(S, (0, -.45, 0), (.8, .1, .3), .75, .15, '3f9a3c', .5, '56b048', k=.02, seg=5); leafblade(S, (0, -.38, 0), (-.6, .2, -.5), .6, .13, '2f7a34', .5, k=.02, seg=5); return S
@reg
def pneu():  # balanço: corda trançada, nó, pneu careca com remendo. Dobradiça em y=0
    S = Sculpt('pneu')
    for sx in (-1, 1):
        n = 9
        for i in range(n):
            t0, t1 = i / n, (i + 1) / n; a, b = V(sx * (.1 + .32 * t0), -2.35 * t0, 0), V(sx * (.1 + .32 * t1), -2.35 * t1, 0); S.cap(a, b, .062, 'e6d3a0' if i % 2 else 'cdb684', k=0)
        S.ell((sx * .42, -2.36, 0), (.13, .16, .13), 'cdb684', k=.03); S.cap((sx * .42, -2.4, .06), (sx * .5, -2.72, .16), .035, 'e6d3a0', k=.02)
    S.torus((0, -2.95, 0), .62, .235, '2b2b31', k=.02, R=rotm(rx=np.pi / 2)); A = lambda P: np.arctan2(P[:, 1] + 2.95, P[:, 0]); Q = lambda P: np.hypot(P[:, 0], P[:, 1] + 2.95)
    S.paint(lambda P: np.maximum(np.abs(((A(P) * 9 / np.pi + np.sign(P[:, 2]) * .25) % 1) - .5) - .12, np.maximum(.76 - Q(P), 0 * P[:, 0] - 1)), '17171b'); S.paint(lambda P: np.maximum(np.abs(Q(P) - .6) - .035, .12 - np.abs(P[:, 2])), 'f4f0e4')
    S.paint(lambda P: np.maximum(np.maximum(np.abs(P[:, 0] + .45) - .13, np.abs(P[:, 1] + 3.38) - .1), .05 - np.abs(P[:, 2])), 'd23b2e'); return S
@reg
def cipo():  # cipó da mata: trança torta com folha e flor. Preso em y=0
    S = Sculpt('cipo'); f = lambda t, o: (.16 * np.sin(t * 7 + o), -3.9 * t, .16 * np.cos(t * 7 + o)); n = 22
    for o, c in ((0, '7a6238'), (3.14, '5f7a34')): [S.cap(f(i / n, o), f((i + 1) / n, o), .085 - .03 * i / n, c, k=.02) for i in range(n)]
    for i in range(9): a = i * 2.4; leafblade(S, f(.08 + i * .1, 0), (np.cos(a), .15, np.sin(a)), .62, .2, ['4f9a3c', '6fb84a', '3a7a34'][i % 3], .7, k=.02, seg=4)
    for j in range(5): a = j * TAU / 5; S.ell((.13 * np.cos(a), -3.98, .13 * np.sin(a)), (.13, .06, .13), 'e85a9a', k=.02)
    S.ell((0, -4.02, 0), (.08, .06, .08), 'ffd23a', k=0); return S
def _ipe(nome, cores, chao):
    S = Sculpt(nome); b = '7d6350'; pts = [(0, -.2, 0), (.25, 1.4, .1), (-.1, 2.8, -.1), (.2, 4.0, 0)]
    for i, (a, c) in enumerate(zip(pts, pts[1:])): S.cap(a, c, .36 - i * .07, b, rb=.3 - i * .07, k=.12)
    for t in ((1.7, 5.4, .6), (-1.6, 5.6, .7), (.5, 5.9, -1.5), (-.7, 6.4, -.4), (1.0, 6.3, .9)): S.cap((.1, 3.7, 0), t, .2, b, rb=.09, k=.12)
    S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 1] * 5 + P[:, 0] * 2)) - .1, P[:, 1] - 4), '5f4838', soft=.06)
    for i, t in enumerate(((1.8, 5.7, .7), (-1.75, 5.9, .8), (.5, 6.2, -1.65), (-.75, 6.9, -.4), (1.0, 6.8, .9), (0, 5.9, .2))):
        copa(S, t, 1.35 - .1 * (i % 2), 9, cores, 20 + i, k=.16, sq=.85)
    r = np.random.default_rng(8)
    for i in range(34):  # tapete de flor caída
        a, q = r.uniform(0, 6.283), 2.9 * np.sqrt(r.uniform(.03, 1)); S.ell((np.cos(a) * q, .02, np.sin(a) * q), (.2, .07, .16), cores[1 + i % 2], k=0, R=rotm(ry=a))
    return S
@reg
def ipeamarelo(): return _ipe('ipeamarelo', ('f2b20c', 'ffcb1f', 'ffe25a', 'd99205'), 0)
@reg
def iperoxo(): return _ipe('iperoxo', ('b04fc0', 'c96fd6', 'e6a3ee', '8d389e'), 0)

# ---------------------------------------------------------------- IGARAPÉ
@reg
def vitoriaregia():
    S = Sculpt('vitoriaregia'); S.add(lambda P: smax(d_cyl(P, V(0, .22, 0), 4, .22, .08), -(np.abs(ang(P) - 1.2) * rad(P) - .28 - .0 * rad(P)), .05), '5fae4a', 0)
    S.add(lambda P: smax(d_torus(P, V(0, .42, 0), 3.95, .2), .34 - np.abs(ang(P) - 1.2) * rad(P), .05), 'b8436a', .12)
    S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 12)) * rad(P) * .08 - .025, np.maximum(P[:, 1] * -1 + .25, rad(P) - 3.6)), '8fd46c', soft=.05); S.paint(lambda P: np.maximum(np.abs((rad(P) % .95) - .47) - .03, np.maximum(-P[:, 1] + .25, rad(P) - 3.6)), '84ca62', soft=.05); S.paint(lambda P: P[:, 1] - .16, '9c3a58')
    return S
@reg
def florregia():
    S = Sculpt('florregia'); S.cap((0, -1, 0), (0, .5, 0), .22, '6f9a45', k=0)
    for ring, (n, L, up, c) in enumerate(((12, 2.4, .35, 'ff9fc4'), (10, 2.1, .85, 'ffc3da'), (8, 1.7, 1.8, 'fff0f5'))):
        def pet(P, n=n, L=L, up=up, o=ring * .3):
            Q = fold(P, n, o); d = V(1, up, 0) / np.hypot(1, up); q = Q - V(.2, .5, 0); t = np.clip(q @ d / L, 0, 1); c = np.outer(t * L, d); e = q - c; return np.linalg.norm(e * V(1, 1, .62), axis=1) - .4 * np.sin(np.pi * np.clip(t * .85 + .12, 0, 1)) ** .7
        S.add(pet, c, .05)
    S.ell((0, .95, 0), (.55, .4, .55), 'ffcf3a', k=.05)
    return S
@reg
def palafita():
    S = Sculpt('palafita')
    for x in (-2.4, 0, 2.4):
        for z in (-1.9, 1.9): S.cap((x, -3, z), (x, 2.2, z), .17, '7d5a3a', k=0)
    S.cap((-2.4, -.6, -1.9), (0, 1.6, -1.9), .08, '7d5a3a', k=0); S.cap((2.4, -.6, -1.9), (0, 1.6, -1.9), .08, '7d5a3a', k=0)
    S.rbox((0, 2.2, -.5), (3.2, .13, 3.1), .05, 'a77c50', k=0); S.paint(lambda P: np.maximum(np.abs((P[:, 0] + 9) % .55 - .27) * -1 + .245, np.abs(P[:, 1] - 2.2) - .2), '7a5531')
    S.rbox((0, 3.85, .5), (2.4, 1.6, 1.7), .04, '3fa7a0', k=0); S.paint(lambda P: np.maximum(np.abs((P[:, 1] + 9) % .4 - .2) * -1 + .175, np.maximum(np.abs(P[:, 1] - 3.9) - 1.5, .2 - np.abs(np.abs(P[:, 0]) - 2.55) * 0)), '2b7f7a', soft=.03)
    S.paint(lambda P: np.maximum(d_rbox(P, V(-.8, 3.45, -1.2), V(.55, 1.1, .12), .02), -9), '7a3b22'); S.paint(lambda P: d_rbox(P, V(1.15, 4.0, -1.2), V(.62, .55, .12), .02), 'fff3cf'); S.paint(lambda P: np.maximum(d_rbox(P, V(1.15, 4.0, -1.2), V(.62, .55, .13), .02), .035 - np.minimum(np.abs(P[:, 0] - 1.15), np.abs(P[:, 1] - 4.0)) * 1.0) * -1 * -1 + 0 if False else np.maximum(d_rbox(P, V(1.15, 4.0, -1.2), V(.62, .55, .13), .02), np.minimum(np.abs(P[:, 0] - 1.15), np.abs(P[:, 1] - 4.0)) - .04), 'e8663a')
    for sx in (1, -1):  # telhado de palha em camadas
        for i in range(4): S.rbox((sx * (.55 + i * .72), 6.75 - i * .52, .2), (.62, .2, 2.75), .12, ['d9b35c', 'c79f48'][i % 2], k=.05, R=rotm(rz=-sx * .62))
    S.add(lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) - 2.36, np.abs(P[:, 2] - .5) - 1.66), np.maximum(5.3 - P[:, 1], P[:, 1] - 6.95 + np.abs(P[:, 0]) * .72)), '3fa7a0', 0)  # empena até o telhado
    for y in (5.75, 6.15): S.rbox((0, y, -1.22), (.95 - (y - 5.75) * 1.2, .07, .06), .03, 'fff3cf', k=0)  # respiro da empena
    S.rbox((1.15, 3.35, -1.32), (.72, .1, .2), .04, '7d5a3a', k=0)
    for q, c in ((.75, 'e94f64'), (1.1, 'ffcf4a'), (1.5, 'e94f64')): S.cap((q, 3.45, -1.34), (q, 3.6, -1.36), .05, '3f8f3a', k=0); S.ell((q, 3.68, -1.37), (.14, .12, .14), c, k=.02)
    S.rbox((-1.6, 2.45, -2.9), (.5, .2, .35), .06, 'a05a2c', k=0); S.cap((-2.9, 2.3, .6), (-2.9, 4.6, .4), .06, '7d5a3a', k=0); S.rbox((-2.9, 4.7, .4), (.1, .55, .28), .08, '5b3a22', k=.02)  # caixote e remo
    S.cap((0, 7.1, -2.6), (0, 7.1, 3.0), .22, 'b58c3c', k=.08)
    for x in (-3, -1.5, 1.5, 3): S.cap((x, 2.3, -3.45), (x, 3.2, -3.45), .08, '7d5a3a', k=0)
    for a, b in ((-3, -1.5), (1.5, 3)): S.cap((a, 3.15, -3.45), (b, 3.15, -3.45), .08, '7d5a3a', k=.01)
    S.cap((2.2, 5.05, -1.1), (2.2, 5.05, -1.62), .06, '7d5a3a', k=0); S.cap((2.2, 5.05, -1.6), (2.2, 4.5, -1.6), .05, '333333', k=0); S.ell((2.2, 4.35, -1.6), (.2, .26, .2), 'ffcf4a', k=0)
    return S
@reg
def samauma():
    S = Sculpt('samauma'); bark = 'a5937a'
    def butt(P):
        Q = fold(P, 7, .2); r = Q[:, 0]; w = .16 + .1 * np.sin(P[:, 1]); h = np.maximum(0, 3.6 - r * .92) ** 1.35 * 1.1; return smax(np.abs(Q[:, 2] + .15 * np.sin(r * 1.7)) - w - .1, smax(P[:, 1] - h, r - 4.2, .1), .15)
    S.add(lambda P: d_cap(P, V(0, -.5, 0), V(0, 9.6, 0), 1.15, .75), bark, 0); S.add(butt, bark, .35)
    S.paint(lambda P: np.maximum(np.sin(ang(P) * 9 + P[:, 1] * .6) * -1 + .82, P[:, 1] - 9), '857258', soft=.3); S.paint(lambda P: P[:, 1] - .5 - .3 * np.sin(ang(P) * 5), '6f8a4a', soft=.8)
    for i in range(6): a = i / 6 * TAU + .3; S.cap((0, 8.6, 0), (np.cos(a) * 3.6, 10.6 + (i % 2) * .7, np.sin(a) * 3.6), .45, bark, rb=.2, k=.3)
    r = np.random.default_rng(8)
    for i in range(17):
        a = i * 2.4; q = 4.6 * np.sqrt(i / 17); S.ell((np.cos(a) * q, 12.1 - q * .22 + r.uniform(-.3, .4), np.sin(a) * q), (1.9, 1.05, 1.9), ['3f8f46', '55a84f', '6cbd58'][i % 3], k=.28)
    S.paint(lambda P: np.maximum(np.maximum(np.sin(P[:, 0] * 5 + np.sin(P[:, 2] * 4)), np.sin(P[:, 2] * 5.3 + np.sin(P[:, 1] * 6))) * -1 + .93, 10.8 - P[:, 1]), '8fd86c', soft=.25)
    for i in range(5): a = i * 1.3 + .4; S.cap((np.cos(a) * 2.9, 10.8, np.sin(a) * 2.9), (np.cos(a) * 3.0, 5.4 + i * .5, np.sin(a) * 3.0), .06, '5c8a3e', k=.02)
    S.carve(lambda P: d_ell(P, V(0, 5.2, -1.15), V(.42, .62, .6)), '3a2a1c', k=.12)
    for sx in (1, -1): S.ell((sx * .16, 5.22, -.78), (.13, .16, .08), 'ffe27a', k=0); S.ell((sx * .16, 5.22, -.86), (.06, .08, .05), '1a1420', k=0)
    return S
@reg
def acaizeiro():
    S = Sculpt('acaizeiro')
    for (x, z, h, b) in ((0, 0, 7.2, .5), (.7, .3, 5.6, .9), (-.5, .5, 4.6, -.8)):
        top = (x + b, h, z); rope(S, bend([(x * .5, 0, z * .5), (x * .8 + b * .2, h * .5, z), top]), .2, .13, 'b7a88c', k=.05)
        S.ell((top[0], h - .1, z), (.22, .5, .22), '6fae4a', k=.1); n = 8 if h > 6 else 6
        for i in range(n): a = i / n * TAU + h; leafblade(S, (top[0], h + .2, z), (np.cos(a), .75, np.sin(a)), 2.4, .3, '3f9a48', .62, '55b052', seg=5)
        for i in range(5): S.cap((top[0], h - .4, z - .15), (top[0] - .3 + i * .15, h - 1.2, z - .55), .09, '3b1f4a', k=.03)
    return S
@reg
def carranca():
    S = Sculpt('carranca'); w = 'b5452f'
    S.cyl((0, .5, .2), 1.7, 1.0, '5c4632', rad=.12, k=0); S.cap((0, 1, .3), (0, 4.0, .1), 1.05, '2e6f8e', rb=1.2, k=.1); S.ell((0, 5.0, -.2), (1.55, 1.6, 1.5), w, k=.35)
    S.ell((0, 4.35, -1.35), (1.15, .75, .75), w, k=.3); S.ell((0, 5.0, -1.75), (.5, .4, .45), 'd05a3c', k=.15)
    S.carve(lambda P: d_rbox(P, V(0, 4.2, -2.0), V(.95, .3, .7), .2), '3a0d12', k=.06)
    for i in range(7): x = -.75 + i * .25; S.add(lambda P, x=x: d_cone(P, V(x, 4.55, -1.72 + x * x * .35), V(x, 4.18 if i % 6 else 3.95, -1.8 + x * x * .35), .13, .04), 'fff6df', .0); S.add(lambda P, x=x: d_cone(P, V(x, 3.88, -1.72 + x * x * .35), V(x, 4.12, -1.76 + x * x * .35), .12, .04), 'fff6df', .0)
    for sx in (1, -1):
        S.ell((sx * .68, 5.55, -1.25), (.5, .5, .35), 'fff6df', k=.03); disc(S, sx * .68, 5.5, .22, INK); S.cap((sx * .2, 5.95, -1.55), (sx * 1.25, 6.35, -1.05), .2, '1c1418', k=.05)
        S.ell((sx * 1.55, 5.3, .2), (.3, .65, .45), 'd05a3c', k=.12)
    for i in range(7): a = -.2 + i / 6 * (np.pi + .4); S.ell((np.cos(a) * 1.45, 5.6 + np.sin(a) * 1.15, .35), (.42, .75, .5), ['f2c23a', 'e8842a'][i % 2], k=.1, R=rotm(rz=a - np.pi / 2))
    S.paint(lambda P: np.maximum(np.abs(((P[:, 1] + ang(P) * .4) % .8) - .4) - .13, np.maximum(P[:, 1] - 3.5, 1.1 - P[:, 1])), 'f2c23a')
    return S
@reg
def canoa():
    S = Sculpt('canoa'); f = lambda P, s: d_ell(np.stack([P[:, 0], P[:, 1] - .035 * P[:, 2] ** 2, P[:, 2]], 1), V(0, .9, 0), V(1.0 * s, .9 * s, 4.4 * s))
    S.add(lambda P: smax(smax(f(P, 1), -f(P, .86), .04), P[:, 1] - 1.0 - .035 * P[:, 2] ** 2, .05), '2f8f8a', 0); S.paint(lambda P: np.abs(P[:, 1] - .8 - .035 * P[:, 2] ** 2) - .12, 'f2c23a'); S.paint(lambda P: f(P, .93), '9a6a3e')
    for z in (-1.6, 1.4): S.rbox((0, .85, z), (.88, .07, .28), .04, 'b98149', k=.01)
    S.cap((.2, 1.05, -2.2), (.9, 1.35, 2.0), .06, 'c99a5e', k=0); S.ell((.98, 1.38, 2.5), (.08, .26, .6), 'c99a5e', k=.03, R=rotm(ry=.16))
    return S

# ---------------------------------------------------------------- FREEZER
@reg
def freezerzao():  # freezer horizontal de tampa aberta: dá para entrar pela porta de gelo
    S = Sculpt('freezerzao'); w = 'eef4f7'
    S.rbox((0, 2.9, 0), (5.2, 2.7, 2.8), .45, w, k=0); S.carve(lambda P: d_rbox(P, V(0, 4.6, 0), V(4.7, 1.9, 2.3), .3), 'bfe6f7', k=.06)
    S.rbox((0, 3.6, 0), (4.6, .5, 2.2), .3, 'dff4ff', k=.05); r = np.random.default_rng(5)
    for i in range(16): S.ell((r.uniform(-4.2, 4.2), 4.1, r.uniform(-1.8, 1.8)), (.8, .45, .7), 'ffffff', k=.35)
    S.rbox((0, 7.4, 3.2), (5.2, 2.6, .35), .3, w, k=.0, R=rotm(rx=.28)); S.rbox((0, 7.4, 2.85), (4.7, 2.15, .12), .1, 'cfe3ec', k=.02, R=rotm(rx=.28)); S.cap((-3, 5.4, 2.8), (3, 5.4, 2.8), .22, '8fa3ae', k=.02)
    S.rbox((0, .22, 0), (5.0, .3, 2.6), .1, '596873', k=0); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 4.6) - .14, -P[:, 2] * -1 - -2.5), '3a7fd0')
    S.rbox((3.2, 1.5, -2.8), (1.1, .5, .08), .05, '596873', k=0); [S.paint(lambda P, i=i: d_rbox(P, V(2.4 + i * .32, 1.5, -2.88), V(.07, .36, .12), .03), '2c353c') for i in range(6)]
    S.rbox((-3.4, 3.7, -2.82), (.9, .3, .08), .06, 'd8402e', k=0, R=rotm(rz=.05)); escreve(S, 'GELO', (-3.4, 3.72, -2.9), .4, 'ffffff', .1)
    for i in range(18): x = -4.9 + i * .575; L = .5 + 1.1 * ((i * .618) % 1); S.add(lambda P, x=x, L=L: d_cone(P, V(x, 5.45, -2.75), V(x, 5.3 - L, -2.85), .24, .03), 'c8efff', .12)
    S.carve(lambda P: smin(d_rbox(P, V(0, 1.0, -2.6), V(1.1, 1.3, 1.0), .2), np.hypot(P[:, 0], P[:, 1] - 2.2) + np.maximum(np.abs(P[:, 2] + 2.6) - 1.0, 0) - 1.1, .05), '7fc9ea', k=.1)
    for i in range(9): a = i / 8 * np.pi; S.ell((np.cos(a) * 1.35, 2.2 + np.sin(a) * 1.35, -2.8), (.36, .34, .3), 'ffffff', k=.1)
    for sx in (1, -1): S.ell((sx * 1.35, 1.2, -2.8), (.38, .8, .3), 'ffffff', k=.1)
    return S
@reg
def pinguim():  # pinguim de geladeira, de louça
    S = Sculpt('pinguim'); k0 = '1d2430'
    S.ell((0, 2.9, 0), (1.75, 2.6, 1.6), k0, k=0); S.ell((0, 5.6, -.05), (1.25, 1.2, 1.2), k0, k=.35); S.paint(lambda P: d_ell(P, V(0, 2.7, -1.2), V(1.3, 2.15, 1.0)), 'fffaf0', soft=.03)
    S.paint(lambda P: np.minimum(d_ell(P, V(.45, 5.55, -1.1), V(.55, .62, .6)), d_ell(P, V(-.45, 5.55, -1.1), V(.55, .62, .6))), 'fffaf0', soft=.02)
    for sx in (1, -1): p, n = surface_point(S, (sx * .42, 5.65, -9), (0, 0, 1)); eye(S, p, n, .5, sx=sx); S.ell((sx * 1.75, 3.2, 0), (.26, 1.5, .65), k0, k=.15, R=rotm(rz=sx * .28)); S.ell((sx * .7, .22, -.75), (.62, .24, .9), 'ffa325', k=.05)
    S.ell((0, 5.2, -1.4), (.34, .2, .55), 'ffa325', k=.05); S.ell((0, 4.35, -1.15), (.22, .2, .16), 'd8402e', k=.02)
    for sx in (1, -1): S.ell((sx * .5, 4.38, -1.15), (.42, .3, .14), 'd8402e', k=.05, R=rotm(rz=sx * .25))
    S.paint(lambda P: np.minimum(d_ell(P, V(-1.0, 4.4, -1.3), V(.12, .5, .4)), d_ell(P, V(-.75, 6.3, -.8), V(.28, .16, .4))), 'ffffff', soft=.15)
    return S
@reg
def potao():
    S = Sculpt('potao'); tr = lambda P: 1 + .05 * (P[:, 1] - 1.5)
    S.add(lambda P: d_rbox(np.stack([P[:, 0] / tr(P), P[:, 1], P[:, 2] / tr(P)], 1), V(0, 1.6, 0), V(3, 1.6, 2), .5), 'f8efe0', 0)
    for y0, c in ((.75, '7b4427'), (1.55, 'ff8fb4'), (2.35, 'fff0cf')): S.paint(lambda P, y0=y0: np.maximum(np.abs(P[:, 1] - y0) - .4 - .08 * np.sin(P[:, 0] * 3 + P[:, 2] * 3), -9), c, soft=.03)
    S.rbox((0, 3.35, 0), (3.4, .24, 2.35), .2, 'e4374c', k=0); S.rbox((0, 3.6, 0), (2.7, .12, 1.7), .1, 'f0596b', k=.03)
    for i in range(8): x = -2.6 + i * .75; S.ell((x, 3.55 + .15 * (i % 2), -.8 + .4 * (i % 3)), (.75, .32, .9), 'ffffff', k=.25)
    escreve(S, 'SORVETE', (0, 1.62, -2.0), .85, '2f4fa8', .3)
    return S
@reg
def picolezao():
    S = Sculpt('picolezao'); S.rbox((0, 1.1, 0), (.42, 1.4, .18), .15, 'dfb680', k=0); S.rbox((0, 5.0, 0), (1.45, 2.8, .8), .75, 'ffe14d', k=.03); S.paint(lambda P: 1.0 * (5.4 + .25 * np.sin(P[:, 0] * 3)) - P[:, 1], '58c84f' if False else 'ff5a8c', soft=.05); S.paint(lambda P: np.maximum(3.9 + .2 * np.sin(P[:, 0] * 3.3 + 1) - P[:, 1], 2.2 - P[:, 1]) * -1, 'ffa24a', soft=.05); S.paint(lambda P: P[:, 1] - 2.22, 'dfb680')
    for x in (-.7, .7): S.carve(lambda P, x=x: d_rbox(P, V(x, 5.2, -.95), V(.17, 1.8, .3), .16), 'ff9fbb', k=.12)
    for i in range(6): S.ell((-1.1 + i * .45, 7.65 - .12 * abs(i - 2.5), 0), (.45, .3, .65), 'ffffff', k=.2)
    S.ell((0, .05, 0), (1.3, .4, 1.1), 'ffffff', k=.2)
    return S
@reg
def cubogelo():
    S = Sculpt('cubogelo'); S.rbox((0, 1.6, 0), (1.6, 1.6, 1.6), .32, 'a9e2fa', k=0); S.carve(lambda P: d_ell(P, V(0, 3.3, 0), V(1.1, .4, 1.1)), 'd6f4ff', k=.25)
    for a, b in (((-1.6, .6, -1.6), (.2, 2.6, -1.6)), ((-.4, 1.9, -1.6), (1.0, 1.4, -1.6)), ((1.6, .7, -1.2), (1.6, 2.4, .6)), ((-1.6, .8, 1.0), (-1.6, 2.5, -.4))): S.paint(lambda P, a=V(*a), b=V(*b): d_cap(P, a, b, .05), 'ffffff', soft=.08)
    S.paint(lambda P: np.maximum(np.minimum(np.minimum(np.abs(np.abs(P[:, 0]) - 1.5), np.abs(np.abs(P[:, 2]) - 1.5)), np.abs(np.abs(P[:, 1] - 1.6) - 1.5)) - .1, -9), 'e6f9ff', soft=.12)
    for sx in (1, -1): p, n = surface_point(S, (sx * .5, 1.8, -9), (0, 0, 1)); eye(S, p, n, .62, sx=sx, iris='3a8fd0', brow=.6)
    p, n = surface_point(S, (0, 1.05, -9), (0, 0, 1)); smile(S, p, n, .7, -.12, .06)
    return S

# ---------------------------------------------------------------- SERTÃO DE CORDEL (xilogravura: preto e papel)
K, PAP, VM = '1f1814', 'f4e6c4', 'cf4428'
def cuts(S, fn, freq=9, w=.3, col=PAP, axis='ang', ymin=-9, ymax=99):  # riscos de goiva
    if axis == 'ang': S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * freq / 2 + .4 * np.sin(P[:, 1] * 2.1))) - w * (.6 + .4 * np.sin(P[:, 1] * 3.3 + np.round(ang(P) * freq / TAU * 2) * 2.1)), np.maximum(ymin - P[:, 1], P[:, 1] - ymax)), col, soft=.03)
@reg
def cactao():
    S = Sculpt('cactao'); c = [(V(0, 0, 0), V(0, 9.2, 0), 1.05)]
    S.add(lambda P: d_cap(P, V(0, .5, 0), V(0, 8.8, 0), 1.15, 1.0) - .1 * np.cos(ang(P) * 10), K, 0)
    for sx, y, L in ((1, 3.4, 3.6), (-1, 4.8, 3.0)):
        S.cap((0, y, 0), (sx * 2.3, y + .3, 0), .62, K, k=.3); S.add(lambda P, sx=sx, y=y, L=L: d_cap(P, V(sx * 2.4, y + .4, 0), V(sx * 2.45, y + L, 0), .68, .58) - .06 * np.cos(np.arctan2(P[:, 2], P[:, 0] - sx * 2.4) * 8), K, .2)
    S.paint(lambda P: np.maximum(np.cos(np.where(np.abs(P[:, 0]) < 1.4, ang(P) * 10, np.arctan2(P[:, 2], np.abs(P[:, 0]) - 2.42) * 8)) * -1 + .55 + .35 * np.sin(P[:, 1] * 7), -9), PAP, soft=.12)
    for x, y in ((0, 9.95), (2.45, 7.7), (-2.45, 8.45)):
        for i in range(6): a = i / 6 * TAU; S.ell((x + np.cos(a) * .4, y, np.sin(a) * .4), (.4, .14, .26), VM, k=.03, R=rotm(ry=-a, rz=.6))
        S.ell((x, y + .08, 0), (.22, .2, .22), 'f2b632', k=.03)
    return S
@reg
def solcordel():  # sol de xilogravura em pé, no alto do tabuleiro
    S = Sculpt('solcordel'); c = V(0, 6.2, 0)
    def sun(P):
        x, y = P[:, 0], P[:, 1] - 6.2; r = np.hypot(x, y); a = np.arctan2(y, x); ray = 3.1 + 2.2 * np.abs(((a / TAU * 16) % 1) - .5) * 2 * (.75 + .25 * np.cos(a * 8)); return smax((r - ray) * .55, np.abs(P[:, 2]) - .4, .1)
    S.add(sun, 'f2a92c', 0); S.ell((0, 6.2, 0), (2.9, 2.9, .95), 'f7c04a', k=.1); S.paint(lambda P: np.abs(np.hypot(P[:, 0], P[:, 1] - 6.2) - 2.95) - .1, K)
    S.paint(lambda P: np.maximum(np.abs(np.sin(np.arctan2(P[:, 1] - 6.2, P[:, 0]) * 16)) - .22, 3.3 - np.hypot(P[:, 0], P[:, 1] - 6.2)), K, soft=.03)
    for sx in (1, -1):
        p, n = surface_point(S, (sx * 1.0, 6.7, -9), (0, 0, 1)); R = frame(n); S.paint(lambda P, p=p, R=R: d_ell(P, p, V(.62, .34, .4), R), K); S.paint(lambda P, p=p, R=R: d_ell(P, p, V(.48, .22, .4), R), PAP); S.paint(lambda P, p=p, R=R: d_ell(P, p, V(.18, .2, .4), R), K)
        S.paint(lambda P, p=p, R=R, sx=sx: d_cap(P, p + R[:, 1] * .55 - R[:, 0] * .6, p + R[:, 1] * .62 + R[:, 0] * .6, .09), K); disc(S, sx * 1.55, 5.7, .4, VM)
    S.ell((0, 6.1, -.9), (.3, .55, .3), 'f7c04a', k=.12); p, n = surface_point(S, (0, 5.0, -9), (0, 0, 1)); smile(S, p, n, 1.7, .3, .1, K)
    S.cap((-1.2, 0, 0), (-1.0, 3.6, 0), .28, K, k=.05); S.cap((1.2, 0, 0), (1.0, 3.6, 0), .28, K, k=.05); S.rbox((0, .2, 0), (2, .3, 1), .1, K, k=.05)
    return S
@reg
def casataipa():
    S = Sculpt('casataipa'); S.rbox((0, 2.0, 0), (2.9, 2.0, 2.3), .08, PAP, k=0)
    for sx in (1, -1): S.rbox((0, 4.75, sx * 1.35), (3.35, .14, 1.75), .06, VM, k=0, R=rotm(rx=sx * .52))
    S.add(lambda P: smax(np.abs(P[:, 0]) - 2.85, np.maximum(P[:, 1] - 5.35 + np.abs(P[:, 2]) * .57, 3.9 - P[:, 1]), .02), PAP, 0)
    S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 9) % .5) - .25) - .05, 3.95 - P[:, 1]), K, soft=.02)
    S.paint(lambda P: np.maximum(np.maximum(np.abs(np.sin(P[:, 0] * 2.1 + np.sin(P[:, 1] * 3))) - .09, P[:, 1] - 3.9), .0 * P[:, 0]), K, soft=.03); S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 1] * 3.4 + np.sin(P[:, 0] * 2 + P[:, 2] * 2) * .5)) - .1, P[:, 1] - 3.9), K, soft=.03)
    S.paint(lambda P: d_rbox(P, V(-.9, 1.4, -2.3), V(.72, 1.5, .2), .03), K); S.paint(lambda P: d_rbox(P, V(-.9, 1.3, -2.3), V(.6, 1.45, .22), .03), '2e7f86'); S.paint(lambda P: d_rbox(P, V(1.35, 2.2, -2.3), V(.72, .68, .2), .03), K); S.paint(lambda P: np.maximum(d_rbox(P, V(1.35, 2.2, -2.3), V(.6, .56, .22), .03), .05 - np.abs(P[:, 0] - 1.35)), '2e7f86')
    S.rbox((0, .12, -3.0), (2.4, .14, .7), .05, '8c5a34', k=0)
    for i in range(6): S.rbox((-2.2 + i * .85, 3.55, -2.75), (.28, .38, .04), .02, [VM, 'f2b632', '2e7f86'][i % 3], k=0, R=rotm(rz=.06 * (-1) ** i))
    S.cap((-2.6, 3.95, -2.75), (2.6, 3.95, -2.75), .05, K, k=0)
    for sx in (1, -1): S.cap((sx * 2.6, 3.95, -2.78), (sx * 2.6, 3.95, -2.2), .06, K, k=0)
    return S
@reg
def boicaveira():  # portal de caveira de boi
    S = Sculpt('boicaveira'); S.ell((0, 4.6, 0), (1.5, 1.25, 1.0), PAP, k=0); S.ell((0, 3.0, -.5), (.95, 1.6, .75), PAP, k=.4); S.ell((0, 1.65, -.7), (.75, .5, .6), PAP, k=.2)
    for sx in (1, -1):
        S.carve(lambda P, sx=sx: d_ell(P, V(sx * .85, 4.1, -.95), V(.5, .42, .7), rotm(rz=sx * .4)), K, k=.06); S.carve(lambda P, sx=sx: d_ell(P, V(sx * .3, 1.95, -1.25), V(.17, .42, .5), rotm(rz=sx * .2)), K, k=.04)
        pts = [V(sx * (1.1 + 2.6 * np.sin(t * 1.7)), 5.1 + 3.4 * t * t + .3 * t, -.2 * np.sin(t * 3)) for t in np.linspace(0, 1, 9)]; rope(S, pts, .52, .1, PAP, k=.08)
        for i in range(2, 9): S.paint(lambda P, q=pts[i - 1] * .5 + pts[i] * .5: np.linalg.norm((P - q) * V(1, 2.6, 1), axis=1) - .5, K, soft=.03) if i % 2 else None
    for i in range(5): S.paint(lambda P, i=i: d_cap(P, V(-.12 + .06 * i, 5.5 - i * .62, -1.4), V(.12 - .05 * i, 5.0 - i * .62, -1.5), .05), K)
    S.cap((0, 0, .4), (0, 4.2, .35), .4, K, k=0); S.ell((0, .1, .4), (1.6, .5, 1.3), 'a8502c', k=.2)
    return S
@reg
def sanfonona():  # escadaria-sanfona gigante deitada
    S = Sculpt('sanfonona'); n = 10
    for i in range(n): S.rbox((0, .35 + i * .36, -4.2 + i * .85), (2.5, .4 + i * .36, .5), .1, [PAP, K][i % 2], k=.0)
    S.rbox((0, 1.4, -5.2), (2.8, 1.5, .6), .2, VM, k=0); S.carve(lambda P: d_rbox(P, V(0, 2.0, -5.2), V(1.9, 1.6, 1.2), .1), K, k=.02); S.rbox((0, 2.2, 5.0), (2.9, 2.6, .9), .3, VM, k=0)
    for i in range(6): S.rbox((-2.95, .9 + i * .62, 5.0), (.14, .22, .7), .05, PAP, k=0); S.rbox((2.95, .9 + i * .62, 5.0), (.14, .22, .7), .05, PAP, k=0)
    for x in (-1.6, -.55, .55, 1.6):
        for y in (1.2, 2.2, 3.2, 4.2): disc(S, x, y, .2, 'f2b632', z=9) if False else S.paint(lambda P, x=x, y=y: np.maximum(np.hypot(P[:, 0] - x, P[:, 1] - y) - .22, 5.7 - P[:, 2]), 'f2b632')
    return S

# ---------------------------------------------------------------- PANELÃO
@reg
def panelona():
    S = Sculpt('panelona'); st = 'c3c9d2'
    S.cyl((0, 3.1, 0), 4.2, 5.4, st, rad=.7, k=0); S.torus((0, 5.7, 0), 4.2, .28, 'dfe4ea', k=.05); S.ell((0, 5.8, 0), (4.05, 1.5, 4.05), 'd4d9e0', k=.05); S.cyl((0, 7.35, 0), .55, .6, '8d95a2', rad=.1, k=.05); S.cyl((0, 7.9, 0), .8, .55, '3b3f4a', rad=.15, k=.03)
    S.cap((2.0, 6.8, 0), (2.0, 7.6, 0), .3, 'd8402e', k=.05)
    for sx in (1, -1): S.rbox((sx * 5.1, 5.0, 0), (1.2, .38, .6), .28, '26282f', k=.05); S.cyl((sx * 4.3, 5.0, 0), .3, 1.4, '8d95a2', k=.03, R=rotm(rx=np.pi / 2))
    S.rbox((0, 6.3, -4.3), (.5, .28, 1.3), .2, '26282f', k=.04)
    S.paint(lambda P: np.maximum(1.8 + .7 * np.sin(ang(P) * 5) * np.sin(ang(P) * 3 + 1) - P[:, 1] * 1.0, -9) * -1, '6b625e', soft=.8); S.paint(lambda P: np.maximum(P[:, 1] - .9 - .5 * np.abs(np.sin(ang(P) * 6)), -9), 'ff7a24', soft=.5)
    for i in range(6): a = .4 + i; S.add(lambda P, a=a, i=i: d_cap(P, V(np.cos(a) * 4.25, 5.6, np.sin(a) * 4.25), V(np.cos(a) * 4.3, 4.4 - i % 3 * .7, np.sin(a) * 4.3), .22, .3), '5a2214', .08)
    S.carve(lambda P: np.hypot(P[:, 0], P[:, 1] - 3.2) + np.maximum(np.abs(P[:, 2] + 4.2) - .6, 0) - 1.35, 'ffb347', k=.05); S.torus((0, 3.2, -4.1), 1.4, .2, 'dfe4ea', k=.03, R=rotm(rx=np.pi / 2))
    return S
@reg
def feijaozao():
    S = Sculpt('feijaozao'); b = lambda P: d_ell(np.stack([P[:, 0], P[:, 1] + .09 * P[:, 0] ** 2, P[:, 2]], 1), V(0, 1.9, 0), V(3.1, 1.45, 1.6)); S.add(b, '3a1712', 0); 0
    S.paint(lambda P: d_ell(P, V(-.9, 3.0, -.6), V(.9, .3, .4), rotm(rz=.15)), '8a4a3a', soft=.35)
    for sx in (1, -1): q, n = surface_point(S, (sx * .85, 2.0, -9), (0, 0, 1)); eye(S, q, n, .95, sx=sx, iris='ff9d2e', look=(0, .1), brow=-.3)
    q, n = surface_point(S, (0, 1.15, -9), (0, 0, 1)); smile(S, q, n, .7, .16, .07, '1d0a07')
    return S
@reg
def linguica():  # arco de linguiça
    S = Sculpt('linguica'); pts = [V(np.cos(a) * 4.4, np.sin(a) * 5.6 - .3, .3 * np.sin(a * 5)) for a in np.linspace(0, np.pi, 25)]
    for i in range(24):
        t = (i % 6) / 5; S.cap(pts[i], pts[i + 1], .95 if i % 6 not in (0, 5) else .6, ['c0412c', 'b23a28'][i // 6 % 2], k=.12)
    for i in (6, 12, 18): S.ell(tuple(pts[i]), (.42, .42, .42), 'f0dcb8', k=.02)
    S.paint(lambda P: np.maximum(np.sin(P[:, 0] * 7) * np.sin(P[:, 1] * 7 + 1) * np.sin(P[:, 2] * 7) * -1 + .55, -9), 'e8907a', soft=.2)
    return S
@reg
def loureiro():  # árvore de folha de louro
    S = Sculpt('loureiro'); rope(S, bend([(0, 0, 0), (.3, 1.8, .1), (0, 3.6, 0), (.2, 5.4, 0)]), .45, .2, '6a4a34')
    r = np.random.default_rng(6)
    for i in range(16): a = i * 2.4; y = 2.6 + i * .24; up = .3 + i * .08; leafblade(S, (.1, y, 0), (np.cos(a), up, np.sin(a)), 2.7 - i * .06, .62, ['5b8f3e', '79a84e', '4b7c38'][i % 3], .18, seg=3, k=.04)
    return S
@reg
def laranja():  # rodela de laranja gigante (degrau)
    S = Sculpt('laranja'); S.cyl((0, .4, 0), 3, .7, 'ff9320', rad=.18, k=0); S.paint(lambda P: np.maximum(rad(P) - 2.72, .55 - P[:, 1]), 'fff3d6'); S.paint(lambda P: np.maximum(np.maximum(rad(P) - 2.5, .55 - P[:, 1]), np.maximum(.07 - np.abs(np.sin(ang(P) * 5)) * rad(P) * .2, .25 - rad(P))), 'ffab2e', soft=.04)
    S.paint(lambda P: np.maximum(np.maximum(rad(P) - 2.3, .6 - P[:, 1]), np.abs(np.sin(ang(P) * 25 + rad(P) * 2)) - .16 - .3 * (rad(P) < .5)), 'ffc765', soft=.08)
    return S
@reg
def fogaozinho():  # boca de fogão: chama azul e laranja
    S = Sculpt('fogaozinho'); S.cyl((0, .35, 0), 2.6, .7, '2b2d35', rad=.15, k=0); S.cyl((0, .8, 0), 1.5, .5, '5a606c', rad=.1, k=.05)
    S.add(lambda P: d_cap(fold(P, 14), V(1.5, .9, 0), V(2.0, 2.1, 0), .3, .03), '3b9cff', .05); S.add(lambda P: d_cap(fold(P, 14), V(1.55, .9, 0), V(1.75, 1.4, 0), .18, .03), 'd8f2ff', .05); S.add(lambda P: d_cap(fold(P, 7, .3), V(1.2, .9, 0), V(1.35, 2.7, 0), .34, .03), 'ff8a24', .06)
    S.add(lambda P: d_rbox(fold(P, 4, .4), V(2.0, 1.2, 0), V(1.0, .12, .12), .05), '17181d', 0)
    return S


# ================================================================ MIÚDOS: o que enche o chão de cada ilha
FRU = ('ff9d2e', 'e23b3b', 'f2d13a', '6fbf3a', '9a4fb0')
@reg
def frutas():  # xepa: o que rolou da banca
    S = Sculpt('frutas'); r = np.random.default_rng(2)
    leafblade(S, (-.5, .06, .3), (-1, .1, .5), 1.1, .35, '5fae3c', .1, k=.02); leafblade(S, (.4, .06, .5), (.6, .1, 1), 1.0, .32, '77c04a', .1, k=.02)
    for i, (x, z, q) in enumerate(((-.7, -.4, .42), (.15, -.65, .36), (.85, -.1, .45), (.2, .25, .4), (-.55, .55, .3), (.9, .75, .28))): S.ell((x, q * .92, z), (q, q * .95, q), FRU[i % 5], k=0); S.cap((x, q * 1.8, z), (x + .05, q * 1.8 + .16, z), .04, '5a4020', k=.02)
    S.rbox((-1.15, .05, -.2), (.34, .03, .5), .02, 'fbf3df', k=0, R=rotm(ry=.5, rz=.06)); return S
@reg
def sacofeijao():
    S = Sculpt('sacofeijao'); j = 'cfae7a'
    S.ell((0, .95, 0), (1.15, 1.15, 1.05), j, k=0); S.cyl((0, 1.7, 0), .95, .5, j, rad=.15, k=.3); S.torus((0, 2.0, 0), .93, .16, 'dcc090', k=.08); S.carve(lambda P: d_cyl(P, V(0, 2.2, 0), .8, .5, .05), '5a3a20', k=.03)
    r = np.random.default_rng(1)
    for i in range(26): a, q = r.uniform(0, 6.28), .74 * np.sqrt(r.uniform(0, 1)); S.ell((np.cos(a) * q, 2.02 + .2 * (1 - q), np.sin(a) * q), (.17, .11, .12), ['6e2d1a', '8a3a22', '4a1c12'][i % 3], k=0, R=rotm(ry=a * 2))
    S.paint(lambda P: np.maximum(np.minimum(np.abs(np.sin(P[:, 1] * 14)), np.abs(np.sin(ang(P) * 16))) - .12, P[:, 1] - 2), 'b8945e', soft=.1); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.0) - .1, P[:, 1] - 2), 'c8402e')
    S.cap((.25, 2.2, -.2), (.75, 2.85, -.7), .07, 'b9c2cc', k=.02); S.ell((.1, 2.18, -.05), (.3, .1, .24), 'b9c2cc', k=.05); return S
@reg
def mesabar():  # mesa de plástico com guarda-sol e dois banquinhos
    S = Sculpt('mesabar'); y = 'f7c321'; S.cyl((0, 1.75, 0), 1.35, .14, y, rad=.06, k=0)
    for a in (.78, 2.36, 3.93, 5.5): S.cap((np.cos(a) * .85, 1.7, np.sin(a) * .85), (np.cos(a) * 1.15, 0, np.sin(a) * 1.15), .1, y, k=.05)
    S.cap((0, 0, 0), (0, 5.2, 0), .08, 'f4f0e4', k=0)
    S.add(lambda P: np.maximum(np.abs(P[:, 1] - (5.2 - .11 * rad(P) ** 2 - .05 * np.cos(ang(P) * 8))) - .09, rad(P) - 2.75 - .1 * np.cos(ang(P) * 8)) * .8, 'fbf3df', 0); S.paint(lambda P: np.maximum(np.sin(ang(P) * 4) * -1, 3.9 - P[:, 1]), 'e2452f'); S.ell((0, 5.3, 0), (.14, .18, .14), 'e2452f', k=0)
    for x, z in ((-2.0, -.7), (1.9, .9)):
        S.cyl((x, 1.05, z), .52, .12, 'e2452f', rad=.05, k=0)
        for a in (.5, 2.1, 3.7, 5.2): S.cap((x + np.cos(a) * .34, 1, z + np.sin(a) * .34), (x + np.cos(a) * .46, 0, z + np.sin(a) * .46), .08, 'e2452f', k=.04)
    S.cyl((.45, 2.12, -.3), .17, .6, '8fdc58', rad=.04, k=0); S.cyl((-.4, 2.0, .3), .2, .36, 'ff9d2e', rad=.04, k=0); S.ell((-.4, 2.2, .3), (.2, .1, .2), 'fff6e0', k=0); return S
@reg
def garapa():  # moenda de caldo de cana
    S = Sculpt('garapa'); g = '2f8f5a'; S.rbox((0, 1.1, 0), (1.5, .9, .8), .12, g, k=0); S.rbox((0, 2.1, 0), (1.65, .1, .95), .06, 'f4f0e4', k=.02)
    for sx in (-1.0, 1.0): S.cyl((sx, .4, -.95), .42, .2, '2b2a30', rad=.06, k=0, R=rotm(rx=np.pi / 2)); S.cyl((sx, .4, -1.02), .2, .16, 'd9d2c4', rad=.04, k=0, R=rotm(rx=np.pi / 2)); S.cyl((sx, .4, .95), .42, .2, '2b2a30', rad=.06, k=0, R=rotm(rx=np.pi / 2))
    S.rbox((-.5, 2.9, 0), (.75, .75, .5), .12, 'c9d0d8', k=.03)
    for y in (2.7, 3.15): S.cyl((-.5, y, -.5), .24, .3, 'f2c23a', rad=.05, k=0, R=rotm(rx=np.pi / 2))
    S.torus((-1.35, 2.95, 0), .55, .08, 'e2452f', k=0, R=rotm(rz=np.pi / 2)); S.cap((-1.35, 2.4, 0), (-1.35, 3.5, 0), .06, 'e2452f', k=0)
    for i in range(7): S.cap((.55 + (i % 4) * .27, 2.1, -.35 + (i // 4) * .55), (.62 + (i % 4) * .36, 4.2 + (i % 3) * .45, -.45 + (i // 4) * .8), .13, ['8fbf4a', 'a9cf5e', '76a83c'][i % 3], k=0)
    S.paint(lambda P: np.maximum(np.maximum(np.abs(np.sin(P[:, 1] * 6)) - .12, 2.3 - P[:, 1]), .3 - P[:, 0]), '5f8a30'); S.cyl((.3, 2.5, -.5), .2, .6, 'd6e88a', rad=.04, k=0); escreve(S, 'GARAPA', (0, 1.25, -.8), .5, 'fff6da'); return S
@reg
def postelampada():
    S = Sculpt('postelampada'); S.cap((0, -.3, 0), (.1, 5.6, 0), .16, '8a5a34', rb=.12, k=0); S.cap((.1, 5.3, 0), (0, 5.55, -1.15), .11, '8a5a34', k=.05); S.cap((0, 5.45, -1.05), (0, 4.9, -1.05), .075, '2b2a30', k=0)
    S.add(lambda P: np.maximum(np.abs(np.hypot(P[:, 0], P[:, 2] + 1.05) - (4.98 - P[:, 1]) * 1.1) - .05, np.abs(P[:, 1] - 4.78) - .2) * .7, '2f7d4a', 0); S.ell((0, 4.55, -1.05), (.19, .24, .19), 'fff0a8', k=0); S.cyl((0, .12, 0), .42, .3, '9a9088', rad=.1, k=.05)
    for y in (1.3, 1.55): S.torus((.02, y, 0), .16, .04, 'e2452f', k=0)
    return S
# -- igarapé
@reg
def taboa():
    S = Sculpt('taboa'); r = np.random.default_rng(5)
    for i in range(15):
        a = i * 2.4; q = .12 + .5 * np.sqrt(i / 15); h = r.uniform(2.2, 3.9); b = V(np.cos(a) * q, -.2, np.sin(a) * q); t = b + V(np.cos(a) * .5, h, np.sin(a) * .5)
        if i % 3: leafblade(S, tuple(b), tuple((t - b) / np.linalg.norm(t - b)), h, .15, ['4f9a4a', '6cb556', '3c8244'][i % 3], .12, k=.02, seg=4)
        else: S.cap(b, t, .055, '6f9a48', k=.02); S.cap(t - V(0, .75, 0), t - V(0, .12, 0), .16, '7a4a2a', k=0); S.cap(t, t + V(0, .3, 0), .03, 'd8c08a', k=0)
    return S
@reg
def sapo():  # sapo cantor em cima do toco
    S = Sculpt('sapo'); S.cyl((0, .6, 0), 1.15, 1.3, '7a5a3c', rad=.12, k=0); S.paint(lambda P: np.maximum(np.abs(np.sin(rad(P) * 14)) - .3, np.maximum(1.15 - P[:, 1], (P[:, 1] - 1.27) * 4)), 'c9a06a'); g = '5fbf4a'
    S.ell((0, 1.95, .1), (1.0, .8, .95), g, k=0); S.ell((0, 2.65, -.25), (.95, .55, .75), g, k=.25); S.ell((0, 1.95, -.75), (.75, .62, .42), 'ffe9a8', k=.12)
    for sx in (1, -1):
        S.ell((sx * .5, 3.15, -.3), (.34, .34, .32), g, k=.1); p, n = surface_point(S, (sx * .5, 3.18, -4), (0, 0, 1)); eye(S, p, n, .5, sx=-sx, iris='ffb52e')
        S.ell((sx * .95, 1.5, .1), (.42, .38, .62), '4aa53c', k=.12); S.cap((sx * .6, 1.7, -.75), (sx * .62, 1.3, -.95), .16, g, k=.1)
        for q in (-.14, 0, .14): S.cap((sx * .62, 1.3, -.95), (sx * .62 + q, 1.27, -1.18), .07, '8fe06a', k=.03)
    p, n = surface_point(S, (0, 2.55, -4), (0, 0, 1)); mouth_open(S, p, n, .8, .3)
    for x, y, z, q in ((.45, 2.55, .45, .2), (-.5, 2.3, .6, .24), (0, 2.75, .35, .16), (.7, 1.95, .7, .2), (-.8, 1.8, .4, .17), (.1, 2.0, 1.05, .22)): S.paint(lambda P, c=V(x, y, z), q=q: np.linalg.norm(P - c, axis=1) - q, '3c8a34')
    return S
@reg
def troncocogumelo():
    S = Sculpt('troncocogumelo'); S.cap((-2.4, .65, 0), (2.4, .75, .3), .72, '7d5f45', rb=.6, k=0); S.cap((.6, 1, .1), (1.3, 2.0, -.2), .24, '7d5f45', rb=.14, k=.2)
    S.paint(lambda P: np.abs(np.sin(np.arctan2(P[:, 1] - .7, P[:, 2] - .1) * 6 + np.sin(P[:, 0] * 2))) - .14, '5c4431', soft=.1); S.paint(lambda P: np.maximum(.95 - P[:, 1] + .25 * np.sin(P[:, 0] * 3) * np.cos(P[:, 2] * 4), (P[:, 1] - 1.42) * 3), '6fae4a', soft=.12)
    S.paint(lambda P: np.maximum(np.abs(np.sin(np.hypot(P[:, 1] - .66, P[:, 2]) * 16)) - .4, P[:, 0] + 2.85), 'd9b27c')
    for x, z, h, w in ((-1.6, -.1, .55, .42), (-1.15, .25, .8, .55), (-.75, -.35, .45, .34), (1.7, 0, .6, .45)): S.cap((x, 1.1, z), (x, 1.3 + h, z), .12, 'fff0dc', k=.03); S.add(lambda P, x=x, z=z, h=h, w=w: np.maximum(d_ell(P, V(x, 1.3 + h, z), V(w, w * .8, w)), 1.26 + h - P[:, 1]), 'e8503a', .02); S.paint(lambda P, x=x, z=z, h=h, w=w: np.maximum(np.maximum(np.sin(P[:, 0] * 13), np.sin(P[:, 2] * 13 + 1)) * -1 + .1, np.maximum(1.4 + h - P[:, 1], np.hypot(P[:, 0] - x, P[:, 2] - z) - w)), 'fff6e4')
    return S
@reg
def heliconia():
    S = Sculpt('heliconia'); r = np.random.default_rng(3)
    for i in range(9): a = i * 2.4; leafblade(S, (np.cos(a) * .15, 0, np.sin(a) * .15), (np.cos(a) * .6, 1, np.sin(a) * .6), 2.6 + (i % 3) * .3, .45, ['3f9a4a', '57b556', '2f7f40'][i % 3], .45, k=.03, seg=5)
    for a, h in ((.4, 3.2), (2.6, 2.8), (4.6, 3.5)):
        b = V(np.cos(a) * .25, 0, np.sin(a) * .25); S.cap(b, b + V(0, h, 0), .07, '4d8f3e', k=.02)
        for q in range(5): sx = 1 if q % 2 else -1; y = h - .15 - q * .27; S.add(lambda P, b=b, y=y, sx=sx, q=q: d_cone(P, b + V(0, y, 0), b + V(sx * (.42 + q * .05), y + .28, 0), .14, .03), 'f0452e', .03); S.ell(b + V(sx * (.45 + q * .05), y + .3, 0), (.07, .06, .06), 'ffd23a', k=.02)
    return S
@reg
def rede():  # rede de dormir entre dois paus
    S = Sculpt('rede'); w = '7a5a3c'
    for sx in (-1, 1): S.cap((sx * 3, -.3, 0), (sx * 3.15, 3.6, 0), .2, w, rb=.15, k=0); S.torus((sx * 3.1, 3.0, 0), .2, .06, 'e8dcc0', k=0); [S.cap((sx * 3.05, 3.0, 0), (sx * 2.05, 2.22, z), .07, 'e8dcc0', k=0) for z in (-.6, -.2, .2, .6)]
    f = lambda P: 1.05 + .27 * P[:, 0] ** 2 + .55 * P[:, 2] ** 2
    S.add(lambda P: np.maximum(np.maximum(np.abs(P[:, 1] - f(P)) - .1, np.abs(P[:, 0]) - 2.1), np.abs(P[:, 2]) - .95) * .6, 'f4ead0', 0); S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 9) % .7) - .35) - .1, np.abs(P[:, 0]) - 2.15), 'e2452f'); S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 8.8) % .7) - .35) - .05, np.abs(P[:, 0]) - 2.15), '2f8fc0')
    for i in range(11): x = -1.8 + i * .36; [S.cap((x, 1.1 + .27 * x * x + .5, z), (x, .75 + .27 * x * x + .5, z * 1.05), .06, 'fff6df', k=0) for z in (-.95, .95)]
    return S
# -- freezer
@reg
def cristais():
    S = Sculpt('cristais'); r = np.random.default_rng(7)
    for i in range(8):
        a = i * 2.4; q = .75 * np.sqrt(i / 8); h = 2.6 - i * .24; R = rotm(rx=np.sin(a) * .45 * q, rz=-np.cos(a) * .5 * q) @ rotm(ry=a)
        def f(P, c=V(np.cos(a) * q, 0, np.sin(a) * q), R=R, h=h, w=.42 - i * .025):
            Q = (P - c) @ R; A = np.abs(Q); hx = np.maximum(A[:, 0] * .866 + A[:, 2] * .5, A[:, 2]); return np.maximum(np.maximum(hx - w, hx + (Q[:, 1] - h) * .55 - w * .1), -.6 - Q[:, 1]) - .02
        S.add(f, ['9fe0fa', '7ccdf2', 'c6f0ff'][i % 3], .01)
    S.paint(lambda P: 1.7 - P[:, 1] + .3 * np.sin(P[:, 0] * 5), 'e4f9ff', soft=.5); S.ell((0, 0, 0), (1.35, .3, 1.2), 'f6fcff', k=.12); return S
@reg
def ervilhas():  # saco de ervilha congelada estourado
    S = Sculpt('ervilhas'); r = np.random.default_rng(4); R = rotm(rx=-.35, rz=.12)
    S.rbox((0, 1.0, .5), (1.1, 1.25, .42), .3, '2f9a4a', k=0, R=R); S.rbox(tuple(V(0, 1.0, .5) + R @ V(0, 1.27, 0)), (1.12, .16, .2), .06, 'e8f4e0', k=.05, R=R); S.paint(lambda P: d_ell(P, V(0, 1.15, 0), V(.8, .6, .9), R), 'fbf6da'); S.paint(lambda P: d_ell(P, V(0, 1.15, 0), V(.55, .36, .9), R), '7fd04a')
    for i in range(34): a, q = r.uniform(3.0, 6.4), 1.75 * np.sqrt(r.uniform(.05, 1)); S.ell((np.cos(a) * q, .16 + .3 * max(0, 1 - q), np.sin(a) * q * .8 - .1), (.2, .2, .2), ['8fdc58', '74c844', 'a8e878'][i % 3], k=0)
    S.ell((0, .02, -.4), (1.9, .12, 1.3), 'eef9ff', k=.06); return S
@reg
def formagelo():  # forma de gelo com cubos
    S = Sculpt('formagelo'); S.rbox((0, .5, 0), (2.4, .42, 1.15), .18, '3f7fd8', k=0)
    for i in range(5):
        for j in range(2): S.carve(lambda P, x=-1.8 + i * .9, z=-.48 + j * .96: d_rbox(P, V(x, .95, z), V(.36, .5, .38), .08), '2f66b8', k=.02)
    for i, j in ((0, 0), (1, 1), (2, 0), (3, 1), (4, 0), (4, 1)): S.rbox((-1.8 + i * .9, .85, -.48 + j * .96), (.3, .34, .32), .08, 'c4ecff', k=0, R=rotm(ry=i * .1))
    S.rbox((2.6, .35, -1.6), (.35, .35, .35), .08, 'c4ecff', k=0, R=rotm(ry=.6, rz=.2)); S.ell((2.4, .02, -1.4), (.8, .1, .6), 'dff5ff', k=.05); return S
@reg
def bonecodeneve():  # de chapéu de palha e cachecol de São João
    S = Sculpt('bonecodeneve'); w = 'f6fbff'; S.ell((0, 1.1, 0), (1.35, 1.2, 1.3), w, k=0); S.ell((0, 2.75, 0), (1.0, .95, .98), w, k=.12); S.ell((0, 4.05, 0), (.78, .75, .75), w, k=.1)
    S.cyl((0, 4.6, 0), 1.2, .12, 'e8c069', rad=.05, k=.02); S.ell((0, 4.75, 0), (.68, .55, .68), 'e8c069', k=.05); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 4.8) - .1, rad(P) - .8), 'd8402e'); S.paint(lambda P: np.maximum(np.abs(np.sin(rad(P) * 22)) - .2, np.maximum(4.5 - P[:, 1], .7 - rad(P))), 'c89a48', soft=.1)
    S.torus((0, 3.4, 0), .74, .2, 'd8402e', k=.02); S.cap((.5, 3.4, -.6), (.65, 2.4, -.95), .17, 'd8402e', k=.05); S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 7 + P[:, 1] * 3)) - .3, np.maximum(3.62 - P[:, 1], P[:, 1] - 3.6) if False else np.maximum(np.abs(P[:, 1] - 3.4) - .24, np.abs(rad(P) - .8) - .28)), 'f7c93a')
    for sx in (1, -1): p, n = surface_point(S, (sx * .3, 4.15, -4), (0, 0, 1)); eye(S, p, n, .32, sx=-sx, iris='3a2a20'); S.cap((sx * .9, 2.95, 0), (sx * 2.0, 3.55, -.2), .08, '6a4a30', k=.03); [S.cap((sx * 1.85, 3.47, -.18), (sx * 2.15 + q * .12, 3.75 + q * .1, -.2 + q * .15), .05, '6a4a30', k=.02) for q in (-1, 1)]
    S.add(lambda P: d_cone(P, V(0, 3.98, -.65), V(.05, 3.9, -1.4), .15, .03), 'ff8c2e', 0); p, n = surface_point(S, (0, 3.75, -4), (0, 0, 1)); smile(S, p, n, .5, .1, .05)
    for y in (2.3, 2.75): p, n = surface_point(S, (0, y - .15, -4), (0, 0, 1)); disc_paint(S, p, n, .17, '5a2416')
    return S
# -- sertão (xilogravura: preto, papel e uma cor)
@reg
def palma():
    S = Sculpt('palma'); g = '2f6a45'; L = [((0, .8, 0), .75, 0), ((-.65, 1.9, .05), .6, .45), ((.65, 2.0, -.05), .62, -.4), ((-1.15, 2.85, .1), .45, .6), ((-.35, 2.95, 0), .48, -.1), ((.55, 3.1, 0), .46, .1), ((1.25, 2.85, -.1), .42, -.6)]
    for c, w, a in L: S.ell(c, (w * .8, w, .2), g, k=.03, R=rotm(rz=a))
    for c, w, a in L: S.paint(lambda P, c=V(*c), w=w, R=rotm(rz=a): np.maximum(np.maximum(np.abs(np.sin((P - c)[:, 0] * 9)), np.abs(np.sin((P - c)[:, 1] * 9))) * -1 + .965, d_ell(P, c, V(w * .75, w * .95, .4), R)), PAP)
    for c, w, a in L[3:]: t = V(*c) + rotm(rz=a) @ V(0, w, 0); S.ell(t, (.15, .19, .15), 'e2452f', k=.02)
    return S
@reg
def potebarro():
    S = Sculpt('potebarro')
    for (x, z, s), c in zip(((-.75, .1, 1.0), (.85, .3, .75), (.25, -.75, .55)), ('c65f34', 'd9763f', 'b5502c')):
        S.ell((x, .9 * s, z), (1.0 * s, .9 * s, 1.0 * s), c, k=0); S.cyl((x, 1.85 * s, z), .5 * s, .35 * s, c, rad=.06, k=.12); S.torus((x, 2.02 * s, z), .52 * s, .1 * s, c, k=.03); S.carve(lambda P, x=x, z=z, s=s: d_cyl(P, V(x, 2.1 * s, z), .4 * s, .6 * s, .03), '2a1512', k=.02)
        S.paint(lambda P, x=x, z=z, s=s: np.maximum(np.maximum(np.abs(P[:, 1] - 1.0 * s) - .2 * s, np.abs(((np.arctan2(P[:, 2] - z, P[:, 0] - x) * 6 / np.pi) % 2) - 1) * .4 * s - .2 * s + np.abs(P[:, 1] - 1.0 * s)), np.hypot(P[:, 0] - x, P[:, 2] - z) - 1.1 * s), PAP)
        S.paint(lambda P, x=x, z=z, s=s: np.maximum(np.minimum(np.abs(P[:, 1] - 1.28 * s), np.abs(P[:, 1] - .72 * s)) - .035, np.hypot(P[:, 0] - x, P[:, 2] - z) - 1.1 * s), INK)
    return S
@reg
def cercapau():
    S = Sculpt('cercapau'); r = np.random.default_rng(9)
    for i in range(9): x = -3 + i * .75; h = r.uniform(1.7, 2.3); S.cap((x, -.3, 0), (x + r.uniform(-.15, .15), h, r.uniform(-.1, .1)), .15, ['5a4334', '6f5442', '4a372c'][i % 3], rb=.1, k=0)
    for y in (.7, 1.45): S.cap((-3.2, y, -.17), (3.2, y + .1, -.17), .08, '6f5442', k=0)
    S.paint(lambda P: np.abs(np.sin(P[:, 1] * 9 + P[:, 0] * 3)) - .12, PAP, soft=.03); S.ell((-3.0, 2.3, -.05), (.3, .26, .26), PAP, k=.02); S.paint(lambda P: np.minimum(d_ell(P, V(-3.1, 2.32, -.3), V(.07, .08, .2)), d_ell(P, V(-2.9, 2.32, -.3), V(.07, .08, .2))), INK); return S
@reg
def varalcordel():  # folhetos de cordel pendurados no barbante
    S = Sculpt('varalcordel')
    for sx in (-1, 1): S.cap((sx * 2.6, -.3, 0), (sx * 2.7, 3.4, 0), .13, '5a4334', rb=.09, k=0); S.cap((sx * 2.6, 0, 0), (sx * 2.9, 0, .5), .1, '5a4334', k=.05)
    f = lambda x: 2.75 + .07 * x * x; [S.cap((a, f(a), 0), (a + .45, f(a + .45), 0), .075, 'e8dcc0', k=0) for a in np.arange(-2.7, 2.6, .45)]
    for i, c in enumerate(('e2452f', 'f2c23a', '2f8fc0', '6fae4a', 'e88fb0')):
        x = -1.9 + i * .95; y = f(x) - .72; R = rotm(rx=.12 * (-1) ** i, rz=.05 * (-1) ** i); S.rbox((x, y, 0), (.36, .55, .045), .03, c, k=0, R=R); S.rbox((x, y + .6, -.05), (.05, .14, .06), .02, 'b98a54', k=0)
        S.paint(lambda P, x=x, y=y: np.maximum(d_rbox(P, V(x, y - .05, 0), V(.27, .36, .3), .02), -P[:, 2] * -1 - .0), PAP)
        S.paint([lambda P, x=x, y=y: np.minimum(d_ell(P, V(x, y, 0), V(.15, .15, .3)), np.abs(np.hypot(P[:, 0] - x, P[:, 1] - y) - .21) - .02), lambda P, x=x, y=y: np.minimum(d_rbox(P, V(x, y - .05, 0), V(.06, .27, .3), .03), np.minimum(d_rbox(P, V(x - .13, y + .02, 0), V(.035, .12, .3), .02), d_rbox(P, V(x + .13, y - .06, 0), V(.035, .12, .3), .02)))][i % 2], INK)
    return S
@reg
def bode():  # bode de xilogravura, invocado
    S = Sculpt('bode'); b = '2a2224'; S.ell((0, 1.9, .3), (.72, .75, 1.35), b, k=0); S.cap((0, 2.2, -.7), (0, 3.2, -1.2), .42, b, k=.2); S.ell((0, 3.35, -1.5), (.42, .45, .7), b, k=.15); S.ell((0, 3.15, -2.05), (.3, .28, .3), PAP, k=.08)
    for sx in (1, -1):
        for z in (-.6, 1.2): S.cap((sx * .42, 1.5, z), (sx * .45, .15, z), .17, b, rb=.13, k=.1); S.ell((sx * .45, .12, z - .05), (.18, .15, .22), PAP, k=.02)
        pts = [V(sx * .2, 3.7, -1.3), V(sx * .4, 4.3, -1.05), V(sx * .75, 4.55, -.6), V(sx * 1.05, 4.4, -.2)]; [S.cap(p, q, .17 - i * .035, PAP, rb=.14 - i * .035, k=.04) for i, (p, q) in enumerate(zip(pts, pts[1:]))]
        S.ell((sx * .62, 3.45, -1.2), (.34, .11, .17), b, k=.05, R=rotm(rz=-sx * .35)); p, n = surface_point(S, (sx * .22, 3.52, -5), (0, 0, 1)); eye(S, p, n, .34, sx=-sx, iris='e2452f', squash=.8)
    S.add(lambda P: d_cone(P, V(0, 2.95, -2.0), V(0, 2.3, -1.95), .17, .04), PAP, .03); S.cap((0, 2.35, 1.6), (0, 2.8, 1.95), .13, b, k=.08); S.torus((0, 2.75, -.95), .44, .09, 'e2452f', k=0, R=rotm(rx=.9)); S.ell((0, 2.35, -1.35), (.17, .2, .17), 'f2c23a', k=.01)
    S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 2] * 7 + np.sin(P[:, 1] * 4))) - .2, np.maximum(np.maximum(1.25 - P[:, 1], P[:, 1] - 2.6), np.maximum(-.6 - P[:, 2], P[:, 2] - 1.6))), PAP); return S
# -- panelão
@reg
def alho():
    S = Sculpt('alho'); w = 'f8efe2'
    for i in range(8): a = i / 8 * TAU; S.ell((np.cos(a) * .72, 1.0, np.sin(a) * .72), (.62, 1.0, .5), w, k=.06, R=rotm(ry=-a))
    S.add(lambda P: d_cone(P, V(0, 1.7, 0), V(.12, 3.0, 0), .5, .16), w, .3); S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 8 + P[:, 1])) - .1, .3 - P[:, 1]), 'c9a0c0', soft=.15); S.paint(lambda P: 2.7 - P[:, 1], 'd8c39a', soft=.2)
    S.ell((1.75, .36, -.7), (.7, .36, .38), 'fbf4e8', k=0, R=rotm(ry=.5)); S.paint(lambda P: 2.2 - P[:, 0], 'e0c8a0', soft=.2); return S
@reg
def pimenta():  # pé de pimenta
    S = Sculpt('pimenta'); S.cap((0, -.2, 0), (0, 2.6, 0), .13, '5f7a38', rb=.08, k=0); r = np.random.default_rng(2)
    for i in range(16): a = i * 2.4; y = .7 + i * .13; leafblade(S, (0, y, 0), (np.cos(a), .45, np.sin(a)), 1.25, .28, ['3f8a3a', '58a848', '2f7034'][i % 3], .3, k=.03, seg=3)
    for i in range(10): a = i * 2.1 + .6; y = 1.1 + (i % 5) * .42; q = .75; p = V(np.cos(a) * q, y + .3, np.sin(a) * q); S.cap(p + V(0, .16, 0), p, .05, '5f9a3e', k=.02); S.add(lambda P, p=p, a=a: d_cone(P, p, p + V(np.cos(a) * .16, -.62, np.sin(a) * .16), .15, .03), ['f0301e', 'ff5a26', 'ffb02a'][i % 3], .02)
    return S
@reg
def colherpau():  # colher de pau fincada no chão
    S = Sculpt('colherpau'); w = 'b9793f'; S.cap((0, -.4, .6), (0, 5.4, -.5), .26, w, rb=.32, k=0); R = rotm(rx=-.18); S.ell((0, 6.6, -.7), (1.05, 1.5, .42), w, k=.25, R=R); S.carve(lambda P: d_ell(P, V(0, 6.7, -1.15), V(.75, 1.1, .5), R), '8a5228', k=.08)
    S.paint(lambda P: np.abs(np.sin(P[:, 0] * 11 + np.sin(P[:, 1] * 1.3) * 1.5)) - .1, '9a6030', soft=.12); S.paint(lambda P: 6.9 - P[:, 1] + .2 * np.sin(P[:, 0] * 6), '4a2416', soft=.05); S.add(lambda P: d_cone(P, V(.4, 6.6, -1.05), V(.42, 5.7, -.95), .16, .1), '4a2416', .05); S.ell((0, .02, .5), (.8, .22, .7), '5a3a30', k=.1); return S
@reg
def couve():
    S = Sculpt('couve'); S.cap((0, -.2, 0), (0, .7, 0), .3, 'a8c088', k=0)
    for i in range(13): a = i * 2.4; up = .35 + i * .09; leafblade(S, (0, .4 + i * .05, 0), (np.cos(a), up, np.sin(a)), 2.0 - i * .07, .62 - i * .02, ['3f7f45', '56995a', '2f6a3a'][i % 3], .4, 'b8d8a0' , k=.03, seg=5)
    return S
@reg
def cebola():  # cebola cortada ao meio: anéis roxos
    S = Sculpt('cebola'); R = rotm(rx=.5); o = lambda P: (P - V(0, 1.1, 0)) @ R
    S.add(lambda P: np.maximum(d_ell(P, V(0, 1.1, 0), V(1.35, 1.3, 1.35)), -.1 - o(P)[:, 2]), '8f3a78', 0); S.paint(lambda P: np.maximum(np.abs(o(P)[:, 2] + .1) - .06, np.hypot(o(P)[:, 0], o(P)[:, 1]) - 1.24), 'fbeef6'); S.paint(lambda P: np.maximum(np.maximum(np.abs(o(P)[:, 2] + .1) - .06, np.hypot(o(P)[:, 0], o(P)[:, 1]) - 1.24), np.abs(np.sin(np.hypot(o(P)[:, 0], o(P)[:, 1] * .95) * 13)) - .3), 'c77ab4', soft=.06)
    S.cap((0, 2.2, .35), (.1, 2.75, .6), .16, 'c9a05a', rb=.06, k=.15); S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 9)) - .08, .05 - o(P)[:, 2]), '6a2458', soft=.05); return S

# ---------------------------------------------------------------- Mata do Assobio
def musgo(S, y0=.2, seed=0, cor='6f9a3c', cor2='8fb850'):  # musgo só no que olha para cima
    S.paint(lambda P: np.maximum(y0 - P[:, 1] + .35 * np.sin(P[:, 0] * 2.3 + seed) * np.sin(P[:, 2] * 2.1 + seed), .55 - S.normal(P)[:, 1] + .1 * np.sin(P[:, 0] * 5 + 1.7 * np.sin(P[:, 2] * 2.1)) * np.sin(P[:, 2] * 4.3 + P[:, 0])), cor, soft=.12)
def bromelia_em(S, c, q=1.0, cor='e2483a'):
    for i in range(9): a = i * 2.4; leafblade(S, c, (np.cos(a), .9 - i * .02, np.sin(a)), .95 * q, .17 * q, ['5a9a48', '74b04e'][i % 2], .55, k=.03, seg=3)
    for i in range(5): a = i * 1.26; leafblade(S, V(*c) + V(0, .06, 0), (np.cos(a), 1.5, np.sin(a)), .55 * q, .14 * q, cor, .4, k=.03, seg=2)
@reg
def jatobao():  # árvore velha: boca oca que assobia, raiz em arco, cipó e bromélia
    S = Sculpt('jatobao'); b = '7d5c44'; r = np.random.default_rng(3)
    rope(S, bend([(0, 0, 0), (.1, 2.2, .1), (-.1, 4.6, 0), (.15, 6.6, .1)]), 1.35, .95, b, k=.3)
    for i in range(8):
        a = i / 8 * TAU + .39; L = r.uniform(2.2, 3.1); c, z = np.cos(a), np.sin(a); rope(S, bend([(c * .7, 2.3, z * .7), (c * 1.6, 1.0, z * 1.6), (c * L, .12, z * L), (c * (L + .7), -.4, z * (L + .7))]), .5, .22, b, k=.35)
    for a, L, y in ((.4, 2.6, 5.6), (2.3, 2.9, 5.9), (4.1, 2.5, 5.4), (5.4, 2.2, 6.2)): rope(S, bend([(0, y, 0), (np.cos(a) * L * .6, y + 1.0, np.sin(a) * L * .6), (np.cos(a) * L, y + 1.9, np.sin(a) * L)]), .5, .3, b, k=.3)
    S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 13 + .9 * np.sin(P[:, 1] * 1.7))) - .2, np.maximum(-.1 - P[:, 1], P[:, 1] - 7.5)), '5e4331', soft=.12)
    # a cara: dois nós de olho e a boca em O por onde o vento assobia
    S.ell((0, 3.05, -1.22), (.52, .6, .3), b, k=.2); S.carve(lambda P: d_ell(P, V(0, 3.05, -1.6), V(.33, .42, .75)), '2a1a14', k=.1)
    for sx in (1, -1): S.ell((sx * .55, 4.05, -.98), (.36, .3, .2), b, k=.15); S.carve(lambda P, sx=sx: d_ell(P, V(sx * .55, 4.03, -1.3), V(.2, .15, .4)), '2a1a14', k=.06); S.add(lambda P, sx=sx: d_ell(P, V(sx * .55, 4.0, -1.0), V(.09, .09, .09)), 'ffd84a', 0); S.cap((sx * .25, 4.42, -1.12), (sx * .92, 4.58, -.85), .13, '5e4331', k=.1)
    for y, a, q in ((1.6, 5.4, .5), (2.1, 5.7, .4), (2.5, 5.45, .3), (1.8, 2.6, .5), (2.4, 2.9, .38)): c, z = np.cos(a), np.sin(a); S.add(lambda P, y=y, c=c, z=z, q=q: np.maximum(d_ell(P, V(c * 1.35, y, z * 1.35), V(q, .16, q)), -1), 'e8964a', .03); S.paint(lambda P, y=y, c=c, z=z, q=q: np.maximum(np.abs(np.hypot(P[:, 0] - c * 1.35, P[:, 2] - z * 1.35) - q * .82) - .06, np.abs(P[:, 1] - y) - .2), 'fff0c8')
    for a, L in ((.4, 2.6), (2.3, 2.9), (4.1, 2.5), (5.4, 2.2)): copa(S, (np.cos(a) * L * 1.25, 8.3 + .3 * np.sin(a * 3), np.sin(a) * L * 1.25), 2.1, 7, ('2f6b34', '3f8440', '6cae4e', '255628'), int(a * 10), k=.3)
    copa(S, (0, 9.6, 0), 2.4, 8, ('2f6b34', '3f8440', '78ba56', '255628'), 5, k=.3)
    for i in range(9): a = i * .7 + .2; R = 2.2 + (i % 3) * .5; x, z = np.cos(a) * R, np.sin(a) * R; L = 2.2 + (i * 1.3) % 2.4; rope(S, bend([(x, 7.4, z), (x + .12, 7.4 - L * .5, z), (x, 7.4 - L, z + .1)]), .09, .07, '6f8f3a', k=.03); [S.ell((x + .12 * (-1) ** j, 7.2 - j * .5, z), (.17, .1, .13), '86b84c', k=.02) for j in range(int(L / .5))]
    bromelia_em(S, (.95, 5.5, -.85)); bromelia_em(S, (-1.1, 4.9, .7), .9, 'e86aa0'); S.paint(lambda P: np.maximum(np.maximum(P[:, 1] - 1.3 - .5 * np.sin(ang(P) * 5), -P[:, 1] - 1), .1 - np.sin(ang(P) * 3 + P[:, 1])), '6f9a3c', soft=.2)
    return S
@reg
def embauba():  # tronco branco de anel, folha prateada em mão aberta e um bicho-preguiça
    S = Sculpt('embauba'); rope(S, bend([(0, -.2, 0), (.15, 3, 0), (-.05, 6.4, .1)]), .34, .24, 'd8d4c4')
    S.paint(lambda P: np.maximum(np.abs((P[:, 1] % .62) - .31) - .045, rad(P) - 1), '8f8a78', soft=.03)
    for a, y in ((.5, 5.2), (2.6, 5.7), (4.5, 5.4)): rope(S, bend([(0, y, 0), (np.cos(a) * 1.1, y + .8, np.sin(a) * 1.1), (np.cos(a) * 1.5, y + 1.7, np.sin(a) * 1.5)]), .2, .16, 'd8d4c4')
    tops = [(0, 6.6, .1)] + [(np.cos(a) * 1.5, y + 1.75, np.sin(a) * 1.5) for a, y in ((.5, 5.2), (2.6, 5.7), (4.5, 5.4))]
    for t, c in enumerate(tops):
        for i in range(5):
            a = i / 5 * TAU + t; h = V(*c) + V(np.cos(a) * .9, .35 + .2 * (i % 2), np.sin(a) * .9); S.cap(c, h, .06, 'a8a060', k=.03)
            for j in range(7): b = j / 7 * TAU; leafblade(S, h, (np.cos(b), .12, np.sin(b)), .82, .2, ['5f9c58', '7cb46c'][j % 2], .5, 'd4e2c4', k=.03, seg=3)
        S.ell(c, (.18, .3, .18), 'c8483c', k=.05)
    f = 'a08a6c'; S.ell((.02, 3.6, -.52), (.42, .62, .38), f, k=.05); S.ell((.02, 4.32, -.62), (.36, .32, .32), f, k=.1); S.ell((.02, 4.28, -.86), (.27, .22, .14), 'eadcc0', k=.04)
    for sx in (1, -1):
        S.paint(lambda P, sx=sx: d_ell(P, V(.02 + sx * .15, 4.29, -.98), V(.12, .07, .14)), '4a3628'); S.add(lambda P, sx=sx: d_ell(P, V(.02 + sx * .13, 4.3, -.99), V(.045, .05, .04)), INK, 0); S.cap((.02 + sx * .32, 3.95, -.5), (.02 + sx * .22, 4.75, .0), .13, f, k=.08); S.cap((.02 + sx * .3, 3.2, -.5), (.02 + sx * .26, 3.05, .02), .15, f, k=.08)
        for q in (-.07, 0, .07): S.cap((.02 + sx * .2 + q, 4.78, .0), (.02 + sx * .1 + q, 4.72, .24), .03, 'f0e8d8', k=.01)
    S.ell((.02, 4.24, -1.01), (.06, .045, .04), '3a2a20', k=.01); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 4.15 - .5 * (P[:, 0] - .02) ** 2) - .018, np.maximum(np.abs(P[:, 0] - .02) - .13, P[:, 2] + .8)), INK)
    S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 0] * 16 + P[:, 1] * 3)) - .25, np.maximum(3.0 - P[:, 1], np.maximum(P[:, 1] - 4.0, P[:, 2] + .25))), '84704f', soft=.08)
    return S
@reg
def samambaiacu():  # samambaia-árvore
    S = Sculpt('samambaiacu'); rope(S, bend([(0, -.2, 0), (.15, 1.3, .05), (0, 2.7, 0)]), .42, .3, '5a4030'); S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 6 + P[:, 1] * 9)) - .25, P[:, 1] - 2.6), '7c5a40', soft=.1)
    for i in range(11):
        a = i * 2.4; up = .75 if i % 3 else 1.3; L = 2.5; base = V(0, 2.65, 0); d = V(np.cos(a), up, np.sin(a)); d /= np.linalg.norm(d); sd = V(-np.sin(a), 0, np.cos(a)); prev = base
        for j in range(1, 10):
            t = j / 9; p = base + d * L * t + V(0, -1.75 * t * t, 0); S.cap(prev, p, .055, '4c7a34', k=.02); w = .62 * np.sin(np.pi * min(1, t * .85 + .12)) + .05
            for sg in (1, -1): S.cap(p, p + sd * sg * w + (p - prev) * .8 + V(0, -.08, 0), .085, ['5fa044', '74b852'][j % 2], rb=.035, k=.02)
            prev = p
    for i in range(3): a = i * 2.1 + .5; S.torus((np.cos(a) * .35, 3.25, np.sin(a) * .35), .17, .07, '9ac85a', k=.03, R=rotm(rx=1.57, ry=a)); S.cap((np.cos(a) * .2, 2.6, np.sin(a) * .2), (np.cos(a) * .3, 3.1, np.sin(a) * .3), .06, '9ac85a', k=.03)
    return S
@reg
def toraoca():  # tronco caído e oco: dá para passar por dentro (eixo Z)
    S = Sculpt('toraoca'); b = '7a5840'; ax = lambda P: np.hypot(P[:, 0], P[:, 1] - 1.55); S.add(lambda P: np.maximum(ax(P) - 1.75 - .09 * np.sin(np.arctan2(P[:, 1] - 1.55, P[:, 0]) * 7), np.abs(P[:, 2]) - 3.7 - .25 * np.sin(np.arctan2(P[:, 1] - 1.55, P[:, 0]) * 9)), b, 0)
    S.carve(lambda P: np.maximum(ax(P) - 1.36, -np.inf), '3c281c', k=.05); S.paint(lambda P: np.maximum(np.abs(np.sin(np.arctan2(P[:, 1] - 1.55, P[:, 0]) * 15 + .5 * np.sin(P[:, 2] * 2))) - .22, 1.62 - ax(P)), '5c4030', soft=.1)
    S.paint(lambda P: np.maximum(np.abs(np.sin(ax(P) * 30)) - .4, np.maximum(3.35 - np.abs(P[:, 2]), 1.4 - ax(P))), 'c89c6c', soft=.1); musgo(S, 2.2)
    S.cap((1.3, 2.4, 1.2), (2.3, 3.6, 1.6), .32, b, rb=.2, k=.2); leafblade(S, (2.3, 3.6, 1.6), (.5, 1, -.2), .9, .24, '7cb84c', .3); leafblade(S, (2.3, 3.6, 1.6), (-.4, 1, .5), .8, .22, '5fa044', .3)
    for x, z, h, q in ((-.6, -2.2, .55, .42), (-.1, -2.6, .4, .3), (-1.0, -1.7, .35, .28), (.5, 2.3, .6, .46), (.95, 2.7, .4, .3), (-.3, .6, .4, .3)):
        y = 1.55 + np.sqrt(max(0, 1.75 ** 2 - x * x)) - .1; S.cap((x, y, z), (x, y + h, z), .11, 'f4ead0', k=.03); S.add(lambda P, x=x, y=y, z=z, h=h, q=q: np.maximum(d_ell(P, V(x, y + h, z), V(q, q * .75, q)), y + h - .04 - P[:, 1]), 'e0503c', .02); [disc(S, x + np.cos(k * 2.1) * q * .55, y + h + q * .45, .075, 'fff6e4', -9, None) if False else S.paint(lambda P, c=V(x + np.cos(k * 2.1) * q * .6, y + h + q * .42, z + np.sin(k * 2.1) * q * .6): np.linalg.norm(P - c, axis=1) - q * .24, 'fff6e4') for k in range(3)]
    return S
@reg
def pedracara():  # pedra coberta de musgo com desenho antigo riscado
    S = Sculpt('pedracara'); g = '8c8880'; S.ell((0, 1.3, 0), (1.7, 1.75, 1.35), g, k=0); S.ell((1.2, .6, .3), (1.0, .8, .9), g, k=.25); S.ell((-1.25, .5, -.2), (.85, .7, .8), g, k=.2); S.paint(lambda P: np.sin(P[:, 0] * 3.1 + 2 * np.sin(P[:, 1] * 2)) * np.sin(P[:, 1] * 3.7) - .55, '787268', soft=.3)
    F = lambda P: np.where(P[:, 2] < -.2, 0, 9); w = .055; R = lambda P, x, y: np.hypot(P[:, 0] - x, P[:, 1] - y)
    def risco(P):
        a = np.arctan2(P[:, 1] - 1.75, P[:, 0]); q = R(P, 0, 1.75); sp = np.abs(((q - a * .075) % .47) - .235) - w; sp = np.maximum(sp, q - .72); d = np.minimum(np.abs(R(P, 0, 1.75) - .82) - w, sp)
        for i in range(9): b = i / 9 * TAU; c, z = np.cos(b), np.sin(b); u = P[:, 0] * c + (P[:, 1] - 1.75) * z; v = np.abs(-P[:, 0] * z + (P[:, 1] - 1.75) * c); d = np.minimum(d, np.maximum(v - w, np.abs(u - 1.02) - .11))
        return np.maximum(d, F(P))
    S.carve(lambda P: np.maximum(risco(P), -S_front(P)), 'f0e2c0', k=.0) if False else S.paint(risco, 'f2dcae'); musgo(S, 1.2, 2); [leafblade(S, (x, .1, z), (np.cos(a), 1.1, np.sin(a)), .95, .15, '6fae4a', .5, k=.02, seg=3) for x, z, a in ((1.7, -.7, 5), (1.8, -.6, 5.8), (1.6, -.8, 4.3), (-1.7, -.7, 4), (-1.8, -.5, 3.4))]; return S
@reg
def bromelia():
    S = Sculpt('bromelia'); S.ell((0, .1, 0), (.35, .3, .35), '6a4a34', k=0)
    for i in range(14): a = i * 2.4; leafblade(S, (0, .2 + i * .02, 0), (np.cos(a), .55 + i * .05, np.sin(a)), 1.5 - i * .035, .2, ['4f9446', '68ac50', '3d7c3c'][i % 3], .5, 'c8d878', k=.03, seg=4)
    for i in range(9): a = i * 2.4; leafblade(S, (0, .55 + i * .07, 0), (np.cos(a), .9 + i * .08, np.sin(a)), .7, .17, ['f04a3c', 'ff7848'][i % 2], .4, 'ffd24a', k=.03, seg=3)
    for i in range(5): a = i * 1.26; S.ell((np.cos(a) * .1, 1.5 + i * .06, np.sin(a) * .1), (.09, .14, .09), '7a4ad0', k=.02)
    return S
@reg
def potevagalume():  # vidro de palmito cheio de vaga-lume, pendurado num galho
    S = Sculpt('potevagalume'); S.cap((0, -.3, .5), (.1, 4.2, .5), .17, '6a4c38', rb=.12, k=0); S.cap((.1, 4.0, .5), (0, 4.1, -.75), .11, '6a4c38', k=.1); S.cap((0, 4.05, -.7), (0, 3.55, -.7), .035, 'c8b890', k=.02)
    S.cyl((0, 2.93, -.7), .48, 1.12, 'ffe27a', rad=.16, k=0); S.cyl((0, 3.5, -.7), .4, .12, 'd8482e', rad=.04, k=.02); r = np.random.default_rng(1)
    for i in range(16): a = r.uniform(0, TAU); y = r.uniform(2.5, 3.35); S.paint(lambda P, c=V(np.cos(a) * .47, y, -.7 + np.sin(a) * .47): np.linalg.norm(P - c, axis=1) - .1, 'fffce0'); S.paint(lambda P, c=V(np.cos(a) * .47, y + .1, -.7 + np.sin(a) * .47): np.linalg.norm(P - c, axis=1) - .045, '4a3a20')
    leafblade(S, (.1, 4.2, .5), (.6, .7, .3), .8, .22, '6fae4a', .4); leafblade(S, (.1, 4.2, .5), (-.6, .6, .4), .7, .2, '58984a', .4); return S
# ---------------------------------------------------------------- Serra do Trovão
@reg
def araucaria():  # pinheiro-do-paraná: candelabro
    S = Sculpt('araucaria'); rope(S, bend([(0, -.3, 0), (.08, 4, 0), (0, 8.2, 0)]), .5, .22, '7c6654'); S.paint(lambda P: np.maximum(np.abs((P[:, 1] + .1 * np.sin(ang(P) * 5)) % .5 - .25) - .05, np.maximum(P[:, 1] - 8, rad(P) - .7)), '5c4838', soft=.05)
    for t, (y, L, n) in enumerate(((5.6, 2.5, 6), (6.6, 2.9, 7), (7.5, 2.5, 6), (8.2, 1.7, 5))):
        for i in range(n):
            a = i / n * TAU + t * .5; c, z = np.cos(a), np.sin(a); e = (c * L, y + .95, z * L); rope(S, bend([(0, y, 0), (c * L * .6, y + .05, z * L * .6), e]), .14, .1, '6a5444')
            S.ell((e[0], e[1] + .22, e[2]), (.72, .42, .72), '2f5a3a', k=.1)
            for j in range(9): b = j / 9 * TAU; S.add(lambda P, p=V(*e), b=b: d_cone(P, p + V(np.cos(b) * .4, .1, np.sin(b) * .4), p + V(np.cos(b) * 1.0, .62, np.sin(b) * 1.0), .17, .03), ['3f7348', '568c54'][j % 2], .05)
            S.add(lambda P, p=V(*e): d_cone(P, p + V(0, .3, 0), p + V(0, 1.0, 0), .2, .03), '6ca060', .08)
    for i in range(4): a = i * 1.7; S.ell((np.cos(a) * 1.6, 6.05 + .25 * i, np.sin(a) * 1.6), (.26, .26, .26), 'a86a38', k=.03)
    for i in range(6): a = i / 6 * TAU; S.cap((np.cos(a) * .3, .5, np.sin(a) * .3), (np.cos(a) * 1.0, -.25, np.sin(a) * 1.0), .2, '7c6654', rb=.1, k=.2)
    return S
@reg
def cristalraio():  # quartzo que guardou um raio dentro
    S = Sculpt('cristalraio'); r = np.random.default_rng(6); T = [((0, 0, 0), (.15, 4.6, 0), .8), ((.7, 0, .2), (1.6, 3.0, .3), .52), ((-.7, 0, .1), (-1.7, 2.5, -.2), .5), ((.2, 0, -.7), (.5, 1.9, -1.6), .4), ((-.3, 0, .8), (-.5, 2.2, 1.6), .42), ((-.6, 0, -.6), (-1.3, 1.2, -1.3), .3)]
    for a, b, q in T:
        a, b = V(*a), V(*b); d = (b - a) / np.linalg.norm(b - a); L = np.linalg.norm(b - a); u = np.cross(d, V(0, 0, 1)); u /= np.linalg.norm(u); v = np.cross(d, u)
        def f(P, a=a, d=d, u=u, v=v, L=L, q=q):
            Q = P - a; t = Q @ d; x, y = Q @ u, Q @ v; h = np.max([np.abs(x * np.cos(k * TAU / 6) + y * np.sin(k * TAU / 6)) for k in range(3)], 0); return np.maximum(h - q * np.clip((L - t) / (q * 1.7), 0, 1), -t - .4) * .85
        S.add(f, ['8f86c8', 'a89ede', '7c74b8'][int(q * 100) % 3], .0)
        def z(P, a=a, d=d, u=u, L=L, q=q):
            Q = P - a; t = Q @ d; x = Q @ u; zz = np.abs(((t * 1.6) % 1) - .5) * .7 - .175; return np.maximum(np.abs(x - zz * q * 1.6) - .07 * (1 - t / L * .5), np.maximum(.2 - t, t - L * .92))
        S.paint(z, 'fff2a0'); S.paint(lambda P, z=z: z(P) - .06, 'ffcf3a', soft=.02) if False else None
    S.paint(lambda P: P[:, 1] - .5 - .3 * np.sin(ang(P) * 5), '5a5470', soft=.3); S.ell((0, -.05, 0), (1.5, .4, 1.4), '6c6478', k=.15); return S
@reg
def pararraio():  # para-raios de quintal: panela, garfo, guarda-chuva e o galo do tempo
    S = Sculpt('pararraio'); m = 'b8bcc4'
    for i in range(3): a = i / 3 * TAU + .5; S.cap((np.cos(a) * 1.7, -.3, np.sin(a) * 1.7), (0, 4.4, 0), .15, '8a6242', rb=.11, k=.05)
    for y, q in ((1.2, 1.17), (2.5, .74)):
        for i in range(3): a, b = i / 3 * TAU + .5, (i + 1) / 3 * TAU + .5; S.cap((np.cos(a) * q, y, np.sin(a) * q), (np.cos(b) * q, y, np.sin(b) * q), .08, 'a87a52', k=.02)
    S.cap((0, 4.0, 0), (0, 8.6, 0), .1, m, rb=.05, k=.04); S.add(lambda P: np.maximum(np.abs(d_cyl(P, V(0, 4.9, 0), .8, .84, .1)) - .07, P[:, 1] - 5.25), 'd84434', .02); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 4.9) - .1, .75 - rad(P)), 'fff0d0')
    for sx in (1, -1): S.cap((sx * .8, 5.05, 0), (sx * 1.25, 5.05, 0), .09, '2c2a2e', k=.02)
    S.add(lambda P: np.maximum(np.abs(d_ell(P, V(0, 6.0, 0), V(1.5, .8, 1.5))) - .05, 6.0 - P[:, 1]), '3f7fc4', .02); S.paint(lambda P: np.maximum(np.sin(ang(P) * 4), np.maximum(5.95 - P[:, 1], .2 - rad(P))), 'ffd23a')
    for i in range(6): a = i * 1.05; c, z = np.cos(a), np.sin(a); S.cap((0, 7.0, 0), (c * .8, 7.55, z * .8), .05, m, k=.02); [S.cap((c * .8 + q * -z, 7.5, z * .8 + q * c), (c * 1.05 + q * -z, 8.1, z * 1.05 + q * c), .035, m, k=.01) for q in (-.13, 0, .13)]
    g = 'e8b23a'; S.ell((0, 8.85, .1), (.16, .34, .5), g, k=0); S.ell((0, 9.25, -.35), (.15, .28, .2), g, k=.1); S.add(lambda P: d_cone(P, V(0, 9.32, -.5), V(0, 9.25, -.8), .09, .02), 'f0682c', .02); [S.ell((0, 9.52 + .05 * (k == 1), -.45 + k * .13), (.07, .13, .08), 'd8342c', k=.02) for k in range(3)]; [leafblade(S, (0, 8.95, .5), (0, .9 + .4 * k, .8 - k * .2), .75, .13, ['c84a2c', '2f7a5a', '3f6fb0'][k], .5, k=.02, seg=3) for k in range(3)]; [S.paint(lambda P, sx=sx: np.linalg.norm(P - V(sx * .14, 9.32, -.42), axis=1) - .05, INK) for sx in (1, -1)]
    return S
@reg
def pedraequilibrio():  # três pedras empilhadas por alguém com muita paciência
    S = Sculpt('pedraequilibrio')
    for c, rr, col, sd in (((0, .9, 0), (1.7, 1.05, 1.4), '7f7890', 1), ((.25, 2.5, .05), (1.2, .75, 1.05), '968ea4', 2), ((-.15, 3.75, 0), (.85, .62, .8), '857d94', 3), ((.05, 4.7, 0), (.42, .4, .42), 'a49cb0', 4)): S.ell(c, rr, col, k=.0); S.paint(lambda P, c=V(*c), rr=V(*rr), sd=sd: np.maximum(np.abs(np.sin((P[:, 1] - c[1]) * 6 + .8 * np.sin(P[:, 0] * 2 + sd))) - .16, d_ell(P, c, rr) - .1), '665f76', soft=.08)
    for i in range(12): a = i * 2.4; y = .5 + (i * .37) % 3.4; q = [1.6, 1.2, .85][min(2, int(y / 1.7))]; S.paint(lambda P, c=V(np.cos(a) * q, y, np.sin(a) * q * .85), i=i: np.linalg.norm(P - c, axis=1) - .2 - .1 * (i % 3) - .04 * np.sin(ang(P - c) * 5), ['e6a23c', 'd8dcae', 'c4d89c', 'e88a40'][i % 4])
    [S.paint(lambda P, sx=sx: np.maximum(d_ell(P, V(.25 + sx * .4, 2.6, -1.0), V(.11, .15, .3)), P[:, 2]), INK) for sx in (1, -1)]; S.paint(lambda P: np.maximum(np.maximum(np.abs(np.hypot(P[:, 0] - .25, P[:, 1] - 2.52) - .3) - .04, P[:, 1] - 2.38), P[:, 2]), INK); return S
@reg
def canelaema():  # planta do campo rupestre: braço escamado e flor roxa
    S = Sculpt('canelaema'); b = '5a4a44'
    for a, L, h in ((.3, .9, 1.9), (2.4, 1.0, 1.6), (4.3, .8, 2.2)):
        e = V(np.cos(a) * L, h, np.sin(a) * L); rope(S, bend([(0, -.2, 0), (e[0] * .5, h * .55, e[2] * .5), tuple(e)]), .24, .17, b)
        for i in range(12): q = i * 2.4; leafblade(S, e, (np.cos(q), .9, np.sin(q)), .95, .09, ['7a9a4a', '94b05a'][i % 2], .45, k=.02, seg=3)
        for i in range(6): q = i / 6 * TAU; leafblade(S, e + V(0, .3, 0), (np.cos(q), .9, np.sin(q)), .5, .15, ['9a5ad0', 'b67ae4'][i % 2], .3, k=.02, seg=2)
        S.ell(e + V(0, .55, 0), (.12, .14, .12), 'ffd84a', k=.02)
    S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 1] * 16)) - .3, P[:, 1] - 2.2), '7a685c', soft=.15); return S
@reg
def sempreviva():
    S = Sculpt('sempreviva'); r = np.random.default_rng(8)
    for i in range(16): a = i * 2.4; leafblade(S, (0, 0, 0), (np.cos(a), .5, np.sin(a)), .7, .07, '8a9c50', .4, k=.02, seg=2)
    for i in range(13): a = i * 2.4; q = .12 + i * .05; h = r.uniform(1.0, 1.7); e = (np.cos(a) * q, h, np.sin(a) * q); S.cap((0, 0, 0), e, .035, 'a8a060', k=.01); S.ell(e, (.17, .13, .17), ['fff8e8', 'fff0c0', 'f8d8e0'][i % 3], k=.01); S.paint(lambda P, e=V(*e): np.linalg.norm(P - e - V(0, .13, 0), axis=1) - .08, 'e8a83a')
    return S
# ---------------------------------------------------------------- Milharal do Espanto
@reg
def milho():  # touceira de três pés, espiga com cabelo
    S = Sculpt('milho')
    for t, (x, z, h) in enumerate(((0, 0, 4.4), (.75, .5, 3.9), (-.65, .55, 4.1))):
        S.cap((x, -.2, z), (x, h, z), .11, '8aa848', rb=.06, k=0); [S.torus((x, y, z), .11, .03, '6f8c38', k=.01) for y in np.arange(.6, h - .4, .7)]
        for i in range(8): a = i * 3.14 + t * 1.1 + i * .25; leafblade(S, (x, .6 + i * .42, z), (np.cos(a), 1.0, np.sin(a)), 1.65 - .05 * i, .17, ['5f9a3c', '76b048', '4d8636'][i % 3], .75, 'a8cc6c', k=.02, seg=5)
        for i in range(7): a = i * .9; S.cap((x, h - .1, z), (x + np.cos(a) * .4, h + .65, z + np.sin(a) * .4), .045, 'e0bc5c', rb=.03, k=.02)
        for k in range(2): a = k * 2.7 + t * 1.6 + 3.9; c, s_ = np.cos(a), np.sin(a); p = V(x + c * .2, 1.7 + k * .7, z + s_ * .2); q = p + V(c * .3, .75, s_ * .3); S.cap(p, q, .19, 'ffcb2c', rb=.12, k=.02); S.paint(lambda P, p=p, q=q: np.maximum(np.maximum(np.minimum(np.abs(np.sin(P[:, 1] * 24)), np.abs(np.sin(np.arctan2(P[:, 2] - p[2], P[:, 0] - p[0]) * 5))) - .22, np.linalg.norm(P - (p + q) / 2, axis=1) - .62), -np.where(S.normal(P)[:, 1] > -2, 1, 1)) if False else np.where(np.linalg.norm(P - (p + q) / 2, axis=1) < .5, np.abs(np.sin(P[:, 1] * 22)) - .22, 9), 'e89a18', soft=.05); [leafblade(S, p, (c * .5 + np.cos(a + g) * .5, 1.5, s_ * .5 + np.sin(a + g) * .5), .8, .17, '9cc45c', .1, k=.03, seg=3) for g in (1.6, -1.6, 3.1)]; [S.cap(q, q + V(np.cos(a + g) * .14, .22 - .06 * abs(g), np.sin(a + g) * .14), .03, 'b8482c', k=.01) for g in (-1, 0, 1)]
    return S
@reg
def espantalhao():  # o espantalho que muda de lugar
    S = Sculpt('espantalhao'); w = '7a5a40'; S.cap((0, -.4, .15), (0, 5.4, .15), .17, w, k=0); S.cap((-2.5, 4.1, .1), (2.5, 4.3, .1), .13, w, k=.03)
    S.add(lambda P: d_cone(P, V(0, 2.5, 0), V(0, 4.3, 0), .85, .55), 'c8402e', .05); S.paint(lambda P: np.where((P[:, 1] > 2) & (P[:, 1] < 4.7), np.minimum(np.abs(np.sin(P[:, 0] * 5)), np.abs(np.sin(P[:, 1] * 5))) - .16, 9), '2f3a6a')
    for sx in (1, -1):
        S.cap((sx * .4, 4.05, 0), (sx * 1.9, 4.15, 0), .36, 'c8402e', rb=.3, k=.1); [S.cap((sx * 1.9, 4.15, 0), (sx * (2.45 + .1 * (i % 2)), 4.15 + .3 * np.sin(i * 1.26), .3 * np.cos(i * 1.26)), .05, 'e8c868', k=.01) for i in range(6)]
        S.cap((sx * .38, 2.6, 0), (sx * .5, .7, 0), .36, '4a5f8a', rb=.3, k=.1); [S.cap((sx * .5, .7, 0), (sx * .5 + .25 * np.cos(i), .2, .25 * np.sin(i)), .05, 'e8c868', k=.01) for i in range(6)]
    S.paint(lambda P: np.maximum(np.abs(P[:, 0] - .5) - .22, np.maximum(np.abs(P[:, 1] - 1.7) - .22, P[:, 2])), 'e8b84a'); S.cyl((0, 2.55, 0), .84, .1, 'd8b878', rad=.08, k=.02)
    S.ell((0, 5.35, -.05), (.78, .74, .7), 'e2c48c', k=.03); S.paint(lambda P: np.where(P[:, 1] > 4.75, np.minimum(np.abs(np.sin(P[:, 0] * 13)), np.abs(np.sin(P[:, 1] * 13))) - .1, 9), 'c8a468', soft=.05)
    S.cyl((.3, 5.5, -.66), .19, .05, '2f3440', rad=.03, k=.01, R=rotm(rx=1.57)); S.paint(lambda P: np.maximum(np.minimum(np.abs((P[:, 0] + .3) - (P[:, 1] - 5.5)), np.abs((P[:, 0] + .3) + (P[:, 1] - 5.5))) - .05, np.maximum(np.maximum(np.abs(P[:, 0] + .3), np.abs(P[:, 1] - 5.5)) - .17, P[:, 2])), '2f3440'); S.add(lambda P: d_cone(P, V(0, 5.3, -.7), V(0, 5.2, -1.25), .13, .03), 'f0782c', .02)
    S.paint(lambda P: np.maximum(np.maximum(np.minimum(np.abs(P[:, 1] - 5.0 - .28 * P[:, 0] ** 2 * 1.4) - .03, np.maximum(np.abs((P[:, 0] % .17) - .085) - .02, np.abs(P[:, 1] - 5.0 - .4 * P[:, 0] ** 2) - .09)), np.abs(P[:, 0]) - .5), P[:, 2]), '3a2a22')
    S.cyl((0, 5.85, 0), 1.35, .05, 'd8a848', rad=.05, k=.02); S.add(lambda P: d_cone(P, V(0, 5.9, 0), V(.12, 6.75, .1), .7, .4), 'd8a848', .1); S.paint(lambda P: np.maximum(np.abs(np.sin(ang(P) * 15 + rad(P) * 6)) - .25, 5.76 - P[:, 1]), 'b88630', soft=.1); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 6.05) - .11, .5 - rad(P)), 'c8402e')
    c = V(1.75, 4.95, 0); S.ell(c, (.26, .32, .42), '26262e', k=0); S.ell(c + V(0, .38, -.3), (.22, .22, .23), '26262e', k=.08); S.add(lambda P: d_cone(P, c + V(0, .36, -.48), c + V(0, .3, -.85), .09, .02), 'f0b42c', .01); leafblade(S, c + V(0, 0, .3), (0, .1, 1), .55, .15, '1c1c22', .2); [S.add(lambda P, sx=sx: np.linalg.norm(P - c - V(sx * .17, .44, -.38), axis=1) - .06, 'fff6d8', 0) for sx in (1, -1)]; [S.paint(lambda P, sx=sx: np.linalg.norm(P - c - V(sx * .22, .44, -.42), axis=1) - .035, INK) for sx in (1, -1)]; [S.cap(c + V(sx * .1, -.25, 0), c + V(sx * .1, -.5, 0), .035, 'f0b42c', k=.01) for sx in (1, -1)]
    return S
@reg
def carrodeboi():  # carro de boi carregado de milho
    S = Sculpt('carrodeboi'); w = '9a6c44'; S.rbox((0, 1.45, 0), (1.15, .13, 2.0), .05, w, k=0); S.cap((0, 1.45, -1.8), (0, 1.0, -4.1), .15, w, k=.05); S.cap((-1.5, 1.05, 0), (1.5, 1.05, 0), .14, '5c4030', k=.03)
    for sx in (1, -1):
        S.cyl((sx * 1.45, 1.05, 0), 1.15, .26, 'b0804e', rad=.05, k=0, R=rotm(rz=1.5708)); S.paint(lambda P, sx=sx: np.maximum(np.abs(np.hypot(P[:, 1] - 1.05, P[:, 2]) - 1.08) - .09, 1.2 - np.abs(P[:, 0])), '4a4448'); S.paint(lambda P, sx=sx: np.maximum(np.minimum(np.abs(P[:, 2] - .4), np.abs(P[:, 2] + .4)) - .035, np.maximum(1.2 - np.abs(P[:, 0]), np.hypot(P[:, 1] - 1.05, P[:, 2]) - 1)), '6a4a30'); S.carve(lambda P, sx=sx: np.minimum(d_ell(P, V(sx * 1.45, 1.55, 0), V(.5, .2, .26)), d_ell(P, V(sx * 1.45, .55, 0), V(.5, .2, .26))), '4a3222', k=.02); S.cyl((sx * 1.62, 1.05, 0), .24, .26, '5c4030', rad=.05, k=.02, R=rotm(rz=1.5708))
        [S.cap((sx * 1.05, 1.5, z), (sx * 1.18, 2.7, z), .08, 'b48858', k=.01) for z in (-1.7, -.85, 0, .85, 1.7)]; [S.cap((sx * 1.1, y, -1.8), (sx * 1.1, y, 1.8), .05, '7c5636', k=.01) for y in (1.95, 2.4)]
    S.ell((0, 1.85, 0), (1.0, .75, 1.75), 'd8b04c', k=.05); r = np.random.default_rng(5)
    for i in range(34): x, z = r.uniform(-.8, .8), r.uniform(-1.5, 1.5); y = 1.85 + .72 * np.sqrt(max(0, 1 - x * x - (z / 1.75) ** 2)); a = r.uniform(0, TAU); d = V(np.cos(a), r.uniform(-.1, .35), np.sin(a)) * .34; p = V(x, y, z); S.cap(p - d, p + d, .15, ['ffcb2c', 'ffb81c', 'ffd84e'][i % 3], rb=.08, k=.01); leafblade(S, p - d, tuple(-d + V(0, .15, 0)), .4, .13, 'b8cc70', .2, k=.02, seg=2)
    S.paint(lambda P: np.where((P[:, 1] > 1.95), np.abs(np.sin(P[:, 0] * 26 + P[:, 2] * 9)) - .16, 9), 'dc9414', soft=.1); S.cap((-1.1, 1.05, -4.1), (1.1, 1.05, -4.1), .16, '7c5636', k=.05); return S
@reg
def cataventotorre():  # torre do cata-vento; a hélice é outra peça e gira
    S = Sculpt('cataventotorre'); m = 'a8b0b4'
    L = [(np.cos(i / 4 * TAU + .785) * 1.5, np.sin(i / 4 * TAU + .785) * 1.5) for i in range(4)]
    for x, z in L: S.cap((x, -.4, z), (x * .16, 8.6, z * .16), .12, m, rb=.08, k=.02)
    for y in (1.2, 3.0, 4.8, 6.6):
        q = 1 - .84 * (y + .4) / 9; q2 = 1 - .84 * (y + 2.2) / 9
        for i in range(4): a, b = L[i], L[(i + 1) % 4]; S.cap((a[0] * q, y, a[1] * q), (b[0] * q, y, b[1] * q), .06, m, k=.01); S.cap((a[0] * q, y, a[1] * q), (b[0] * q2, y + 1.8, b[1] * q2), .045, 'c8684a', k=.01) if y < 6 else None
    S.cyl((0, 8.6, 0), .3, .2, '7c8488', rad=.05, k=.03); S.cap((0, 8.95, -.75), (0, 8.95, 2.1), .11, m, k=.03); S.rbox((0, 9.0, 0), (.25, .22, .5), .08, 'd8442e', k=.02); S.rbox((0, 9.05, 2.5), (.05, .62, .75), .04, 'e8dcc0', k=.01); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 9.05 - .0) - .16, 1.9 - P[:, 2]), 'd8442e'); S.cyl((0, .55, 0), .6, 1.2, '8a6a4c', rad=.08, k=0); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - .45) - .05, rad(P) - .62), '5c5a60'); return S
@reg
def cataventoroda():  # hélice (gira em Z)
    S = Sculpt('cataventoroda'); S.cyl((0, 0, 0), .32, .16, 'd8442e', rad=.06, k=0, R=rotm(rx=1.5708))
    for i in range(14):
        a = i / 14 * TAU; c, s_ = np.cos(a), np.sin(a); R = rotm(rz=a) @ rotm(rx=.42); S.rbox((c * 1.5, s_ * 1.5, 0), (.78, .24, .035), .03, ['e8e0cc', 'd8442e'][i % 7 == 0], k=0, R=R)
    for i in range(7): a = i / 7 * TAU + .22; S.cap((0, 0, .06), (np.cos(a) * 1.95, np.sin(a) * 1.95, .06), .05, '8c9498', k=.0)
    S.torus((0, 0, .05), 1.15, .05, '8c9498', k=.0, R=rotm(rx=1.5708)); S.torus((0, 0, .05), 1.95, .05, '8c9498', k=.0, R=rotm(rx=1.5708)); return S
@reg
def abobora():
    S = Sculpt('abobora')
    for x, z, q, col in ((0, 0, 1.0, 'e8862c'), (1.25, .35, .62, 'f0a43c'), (-.95, .55, .5, '7c9a48')):
        S.add(lambda P, x=x, z=z, q=q: d_ell(P, V(x, q * .72, z), V(q, q * .75, q)) - .09 * q * np.abs(np.cos(np.arctan2(P[:, 2] - z, P[:, 0] - x) * 5)) + .05, col, .0); S.paint(lambda P, x=x, z=z, q=q: np.maximum(np.abs(np.cos(np.arctan2(P[:, 2] - z, P[:, 0] - x) * 5)) - .12, np.hypot(P[:, 0] - x, P[:, 2] - z) - q * 1.1), 'b85a1c' if q > .55 else '58783a', soft=.1); S.cap((x, q * 1.35, z), (x + .15 * q, q * 1.85, z - .1), .13 * q, '6f7c3a', rb=.09 * q, k=.05)
    rope(S, bend([(.1, 1.5, -.1), (-.6, 1.5, -.9), (-1.3, .3, -1.1), (-1.9, .1, -.6)]), .05, .04, '6f9a3c'); [leafblade(S, p, d, .85, .4, '5f9a44', .3, '9cc86c', k=.03, seg=3) for p, d in (((-1.3, .3, -1.1), (-.5, .6, -.8)), ((-1.8, .1, -.6), (-.8, .5, .3)), ((-.6, 1.45, -.8), (.1, .6, -1)))]; return S
@reg
def fardofeno():
    S = Sculpt('fardofeno'); R = rotm(rz=1.5708); S.cyl((0, 1.3, 0), 1.32, 1.9, 'd8b45c', rad=.16, k=0, R=R); q = lambda P: np.hypot(P[:, 1] - 1.3, P[:, 2]); A = lambda P: np.arctan2(P[:, 2], P[:, 1] - 1.3)
    S.paint(lambda P: np.maximum(np.abs(((q(P) - A(P) * .035) % .22) - .11) - .035, .85 - np.abs(P[:, 0])), 'a8842e', soft=.03); S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 0] * 17 + 2 * np.sin(A(P) * 7))) - .22, 1.2 - q(P)), 'b8923c', soft=.1); S.paint(lambda P: np.maximum(np.minimum(np.abs(P[:, 0] - .45), np.abs(P[:, 0] + .45)) - .05, 1.2 - q(P)), 'c8482e'); r = np.random.default_rng(2)
    for i in range(26): a = r.uniform(-2.2, 2.2); x = r.uniform(-.8, .8); p = V(x, 1.3 + np.cos(a) * 1.3, np.sin(a) * 1.3); S.cap(p, p + V(r.uniform(-.3, .3), np.cos(a) * .22 + .1, np.sin(a) * .22), .035, 'f0d484', k=.01)
    return S
@reg
def paiol():  # paiol de tábua cheio de milho, com porta aberta (entra)
    S = Sculpt('paiol'); w = 'b0603c'
    S.add(lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) - 2.6, np.abs(P[:, 2]) - 2.2), np.maximum(-.3 - P[:, 1], P[:, 1] - 2.9 - (1.75 - np.abs(P[:, 0]) * .66))), w, 0); S.carve(lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) - 2.38, np.abs(P[:, 2]) - 1.98), np.maximum(.1 - P[:, 1], P[:, 1] - 2.7 - (1.75 - np.abs(P[:, 0]) * .66))), '6a3a28', k=0)
    S.carve(lambda P: np.maximum(np.maximum(np.abs(P[:, 0]) - .85, P[:, 2] + 1.4), np.maximum(.1 - P[:, 1], P[:, 1] - 2.75)), '6a3a28', k=0); S.paint(lambda P: np.maximum(np.where(np.abs(P[:, 2]) > 2.1, np.abs(((P[:, 0] + 9) % .52) - .26), np.abs(((P[:, 2] + 9) % .52) - .26)) - .035, .1 - P[:, 1]), '7c3e28')
    for sg in (1, -1): S.add(lambda P, sg=sg: d_rbox(P, V(sg * 1.5, 3.82, 0), V(1.95, .1, 2.6), .05, rotm(rz=-sg * .585)), '8c9498', .0)
    S.paint(lambda P: np.maximum(np.abs(((P[:, 2] + 9) % .34) - .17) - .06, 2.75 - P[:, 1] + .0 * P[:, 0] - (0)), '6c7478', soft=.02) if False else S.paint(lambda P: np.where(P[:, 1] > 3.0 + (1.75 - np.abs(P[:, 0]) * .66), np.abs(((P[:, 2] + 9) % .4) - .2) - .06, 9), '70787c', soft=.03); S.paint(lambda P: np.where(P[:, 1] > 3.0 + (1.75 - np.abs(P[:, 0]) * .66), np.sin(P[:, 0] * 2.3) * np.sin(P[:, 2] * 1.9) - .62, 9), 'b86a40', soft=.15)
    for a, b in (((-.95, .1), (-.95, 2.85)), ((.95, .1), (.95, 2.85)), ((-.95, 2.85), (.95, 2.85))): S.cap((a[0], a[1], -2.25), (b[0], b[1], -2.25), .11, 'f0e4c8', k=.0)
    S.rbox((-1.72, 1.45, -2.42), (.75, 1.3, .07), .03, 'c87048', k=0); [S.cap((-2.4, y0, -2.52), (-1.05, y1, -2.52), .07, 'f0e4c8', k=0) for y0, y1 in ((.3, 2.6), (2.6, 2.6), (.3, .3))]; S.cyl((0, 3.55, -2.22), .42, .06, '3a2018', rad=.02, k=0, R=rotm(rx=1.5708)); S.torus((0, 3.55, -2.25), .45, .08, 'f0e4c8', k=0, R=rotm(rx=1.5708)); r = np.random.default_rng(4)
    S.ell((1.2, .3, .9), (1.1, 1.3, .95), 'e0a828', k=.02); [S.cap((x, y, z), (x + r.uniform(-.3, .3), y + .1, z + r.uniform(-.3, .3)), .13, ['ffcb2c', 'ffb81c'][i % 2], rb=.07, k=.01) for i, (x, y, z) in enumerate([(r.uniform(.3, 2), r.uniform(.2, 1.5), r.uniform(-.1, .4)) for _ in range(18)])]; [S.cap((x, .15, z), (x + .3, .18, z + .1), .13, 'ffcb2c', rb=.07, k=.01) for x, z in ((.4, -2.7), (1.2, -2.6), (-.3, -3.0))]
    return S
# ---------------------------------------------------------------- caminho
@reg
def ponte():  # ponte de tábua em arco (eixo Z), com corda
    S = Sculpt('ponte'); H = lambda z: 1.0 * (1 - (z / 4.4) ** 2); r = np.random.default_rng(7)
    for sx in (1, -1): rope(S, bend([(sx * 1.05, H(z) - .22, z) for z in np.linspace(-4.4, 4.4, 12)]), .14, .14, '6c4a34', k=.02)
    for i in range(26): z = -4.3 + i * .344; t = np.arctan(-2 * z / 4.4 ** 2); S.rbox((r.uniform(-.05, .05), H(z), z), (1.3, .06, .155), .03, ['a87a50', 'bc8c5e', '94683f', 'b08258'][i % 4], k=0, R=rotm(rx=-t))
    for sx in (1, -1):
        zz = np.linspace(-4.2, 4.2, 6)
        for j, z in enumerate(zz): S.cap((sx * 1.2, H(z) - .5, z), (sx * 1.2, H(z) + 1.0, z), .1, '7c563a', k=0); S.torus((sx * 1.2, H(z) + .82, z), .11, .045, 'e0cc9c', k=.01)
        for a, b in zip(zz[:-1], zz[1:]):
            for q in (.82, .42): rope(S, bend([(sx * 1.2, H(a) + q, a), (sx * 1.2, (H(a) + H(b)) / 2 + q - .16, (a + b) / 2), (sx * 1.2, H(b) + q, b)]), .045, .045, 'd8c08c', k=.01)
    S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 0] * 2 + np.sin(P[:, 2] * 5))) - .04, np.abs(P[:, 1] - H(P[:, 2])) - .1), '7c5636', soft=.03); return S
@reg
def porteira():  # entrada de cada região: dois troncos, travessa e lampião
    S = Sculpt('porteira'); w = '7c5a42'
    for sx in (1, -1):
        rope(S, bend([(sx * 3.1, -.5, 0), (sx * 3.0, 2.4, .05), (sx * 3.1, 5.3, 0)]), .42, .34, w, k=.1); S.ell((sx * 3.1, .1, 0), (.75, .42, .7), '8c8880', k=.1); S.ell((sx * 3.6, .0, -.3), (.45, .32, .4), '9a958c', k=.05); S.ell((sx * 2.65, 0, -.35), (.36, .26, .33), '7a766e', k=.05)
        S.cap((sx * 3.1, 3.5, 0), (sx * 2.0, 4.75, 0), .14, w, k=.05); S.torus((sx * 3.02, 3.1, 0), .42, .07, 'd8c08c', k=.02); S.torus((sx * 3.02, 3.26, 0), .42, .07, 'd8c08c', k=.02)
        S.cap((sx * 2.4, 4.8, -.1), (sx * 2.4, 4.3, -.1), .03, '3a3438', k=.0); S.cyl((sx * 2.4, 3.95, -.1), .24, .74, 'ffd878', rad=.08, k=0); S.cyl((sx * 2.4, 4.32, -.1), .3, .06, 'b8402e', rad=.03, k=.01); S.cyl((sx * 2.4, 3.6, -.1), .28, .07, 'b8402e', rad=.03, k=.01); S.paint(lambda P, sx=sx: np.maximum(np.abs(np.sin(np.arctan2(P[:, 2] + .1, P[:, 0] - sx * 2.4) * 2)) - .14, np.linalg.norm(P - V(sx * 2.4, 3.95, -.1), axis=1) - .42), '3a3438')
    S.cap((-3.9, 5.05, 0), (3.9, 5.15, 0), .34, w, k=.08); S.paint(lambda P: np.maximum(np.abs(np.sin(np.where(P[:, 1] > 4.7, P[:, 0] * .8 + P[:, 1] * 9, np.arctan2(P[:, 2], np.abs(P[:, 0]) - 3) * 4))) - .16, .0 * P[:, 0] - np.where(np.abs(P[:, 1] - 3.18) < .25, 0, 1)), '5c4030', soft=.08); S.paint(lambda P: np.maximum(3.84 - np.abs(P[:, 0]), np.abs(np.sin(np.hypot(P[:, 1] - 5.1, P[:, 2]) * 28)) - .4), 'd0a878')
    [leafblade(S, (x, 5.35, 0), (np.cos(a) * .6, .8, np.sin(a)), .6, .17, '6fae4a', .5, k=.02, seg=2) for x, a in ((-3.3, 0), (-3.2, 2), (-3.4, 4), (2.9, 1), (3.1, 3), (3.0, 5))]; return S
@reg
def portal():  # batente de azulejo com ovo rachado em cima: porta no meio do nada
    S = Sculpt('portal'); az = 'f4f0e4'
    A = lambda P: np.where(P[:, 1] > 3.6, np.hypot(P[:, 0], P[:, 1] - 3.6), np.abs(P[:, 0])); S.add(lambda P: np.maximum(np.maximum(A(P) - 2.15, 1.5 - A(P)), np.maximum(np.abs(P[:, 2]) - .38, -.4 - P[:, 1])) - .05, az, 0)
    def tile(P):
        u = np.where(P[:, 1] > 3.6, 3.6 + np.arctan2(P[:, 1] - 3.6, np.abs(P[:, 0])) * 1.83, P[:, 1]); v = A(P) - 1.5; return u, v
    def flor(P): u, v = tile(P); x, y = ((u + .1) % .65) - .325, v - .325; q = np.hypot(x, y); a = np.arctan2(y, x); return np.minimum(q - .13 - .11 * np.abs(np.cos(2 * a)), np.abs(np.maximum(np.abs(x), np.abs(y)) - .29) - .02)
    S.paint(lambda P: np.maximum(flor(P), .33 - np.abs(P[:, 2])), '2f5fae'); S.paint(lambda P: np.maximum(np.hypot(((tile(P)[0] + .1) % .65) - .325, tile(P)[1] - .325) - .075, .33 - np.abs(P[:, 2])), 'f2b42c'); S.paint(lambda P: np.maximum(np.abs(((tile(P)[0] + .1) % .65)) - .018, .3 - np.abs(P[:, 2])), '9aa4b0')
    S.paint(lambda P: np.maximum(np.abs(P[:, 2]) - .3, -.3 - P[:, 1]), 'c8684a'); S.rbox((0, -.05, 0), (2.7, .2, .85), .06, 'b0a898', k=0); S.rbox((0, .2, 0), (2.4, .12, .65), .05, 'c8c0b0', k=0)
    S.ell((0, 6.35, 0), (.62, .8, .62), 'fff4dc', k=.03); S.paint(lambda P: np.where(P[:, 1] > 5.75, np.abs(P[:, 1] - 6.4 - .13 * (np.abs(((ang(P) * 2.2) % 1) - .5) * 4 - 1)) - .035, 9), '4a3a30'); S.paint(lambda P: np.where(P[:, 1] > 6.5, np.sin(P[:, 0] * 7) * np.sin(P[:, 2] * 7 + 1) - .5, 9), 'e8843c'); S.ell((0, 5.75, 0), (.85, .2, .5), 'c89858', k=.05); [S.cap((np.cos(a) * .7, 5.72, np.sin(a) * .42), (np.cos(a + .7) * .95, 5.86, np.sin(a + .7) * .55), .05, 'e8c070', k=.01) for a in np.arange(0, 6.2, .5)]
    for sx in (1, -1): leafblade(S, (sx * 2.2, .2, -.5), (sx * .4, 1.4, -.2), 1.3, .2, '5f9f48', .4); leafblade(S, (sx * 2.3, .2, -.4), (sx * .8, 1.1, .1), 1.1, .2, '78b454', .5); rope(S, bend([(sx * 2.25, .2, .2), (sx * 2.35, 2.0, .3), (sx * 2.2, 3.6, .1), (sx * 1.6, 5.1, .3)]), .07, .05, '5a7a38'); [S.ell((sx * (2.32 + .1 * (-1) ** j), .8 + j * .52, .05), (.17, .11, .15), ['6fae4a', '86c058'][j % 2], k=.02) for j in range(6)]; [S.ell((sx * 2.4, y, -.1), (.13, .13, .1), 'e84a78', k=.02) for y in (1.3, 2.7, 3.7)]
    return S
@reg
def portafolha():  # folha da porta: madeira pintada, com janelinha de ovo (dobradiça em x = -1.45)
    S = Sculpt('portafolha'); A = lambda P: np.where(P[:, 1] > 3.6, np.hypot(P[:, 0], P[:, 1] - 3.6), np.abs(P[:, 0])); S.add(lambda P: np.maximum(np.maximum(A(P) - 1.42, np.abs(P[:, 2]) - .11), .35 - P[:, 1]), '2f8f86', 0)
    S.paint(lambda P: np.abs(((P[:, 0] + 3) % .47) - .235) - .03, '1f6a64'); S.paint(lambda P: np.sin(P[:, 0] * 5 + 1) * np.sin(P[:, 1] * 2.3) - .72, '6cb8a8', soft=.15); [S.rbox((0, y, 0), (1.32, .13, .17), .04, '27756e', k=0) for y in (.9, 2.6)]; S.torus((0, 3.7, 0), .52, .1, 'e8b23a', k=0, R=rotm(rx=1.5708)); S.paint(lambda P: np.hypot(P[:, 0], P[:, 1] - 3.7) - .5, 'ffe9a0'); S.paint(lambda P: np.maximum(np.minimum(np.abs(P[:, 0]), np.abs(P[:, 1] - 3.7)) - .04, np.hypot(P[:, 0], P[:, 1] - 3.7) - .5), 'b8842a')
    S.ell((1.05, 2.05, -.25), (.15, .15, .15), 'e8b23a', k=.0); S.ell((1.05, 2.05, .25), (.15, .15, .15), 'e8b23a', k=.0); [S.rbox((-1.0, y, -.14), (.4, .07, .03), .02, '3a3438', k=0) for y in (.9, 2.6)]; escreve(S, '47', (-.45, 1.75, -.12), .5, 'fff0c8') if '4' in LET else None; return S

if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); out = {'ilha_' + nm: S.build('out/ilha_' + nm, step=float(os.environ.get('STEP', .06)), faces=int(os.environ.get('FACES', 9000)), tex=int(os.environ.get('TEX', 1024)))}
        json.dump(out, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, out, flush=True)

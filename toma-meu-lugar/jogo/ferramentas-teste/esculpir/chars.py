import sys, json, time, numpy as np
from sculpt import *

INK = '201826'
C = {}

def F(S, x, y, zfrom=0.0):
    # raio vindo de dentro do corpo (z = zfrom) para a frente
    # raio vindo de fora (frente, −Z) até bater no corpo
    return surface_point(S, (x, y, zfrom - 8.0), (0, 0, 1))

def eyes(S, y, spread, d, zfrom=0.0, **o):
    for sx in (1, -1):
        p, n = F(S, -sx * spread, y, zfrom)
        eye(S, p, n, d, sx=sx, **o)

def cheeks(S, y, spread, w, zfrom=0.0):
    for sx in (1, -1):
        p, n = F(S, -sx * spread, y, zfrom); blush(S, p, n, w)

def feet(S, spread, z, d, color, y=0.3):
    for sx in (1, -1):
        S.ell((sx * spread, y, z), (d * 0.5, d * 0.32, d * 0.62), color, k=0.12)

def reg(fn): C[fn.__name__] = fn; return fn

@reg
def coxinha():
    S = Sculpt('coxinha'); g = 'f0a046'
    S.ell((0, 1.75, 0), (1.85, 1.6, 1.8), g, k=0)
    S.ell((0, 3.0, 0.1), (1.3, 1.45, 1.3), g, k=0.8)
    S.cap((0, 3.6, 0.12), (0.35, 4.95, 0.12), 0.55, g, rb=0.18, k=0.6)
    S.ell((0.45, 5.0, 0.12), (0.26, 0.26, 0.26), g, k=0.25)
    # mordida com recheio
    S.carve(lambda P: d_ell(P, V(1.75, 2.9, 0.5), V(0.75, 0.8, 0.75)), 'fff0d2', k=0.1)
    S.paint(lambda P: d_ell(P, V(1.75, 2.9, 0.5), V(0.86, 0.9, 0.86)), 'fff0d2', soft=0.02)
    for c in ((1.25, 3.1, 0.3), (1.2, 2.65, 0.6), (1.3, 2.9, 0.9)):
        S.paint(lambda P, c=V(*c): np.linalg.norm(P - c, axis=1) - 0.17, 'f6be7c')
    feet(S, 0.8, -0.4, 1.0, 'd28434')
    eyes(S, 2.15, 0.66, 1.0, iris='b45a24', brow=0.45)
    p, n = F(S, 0, 1.25); mouth_open(S, p, n, 0.55, 0.32)
    cheeks(S, 1.55, 1.15, 0.55)
    return S

@reg
def panela():
    S = Sculpt('panela'); alu = 'd6dee8'
    S.cyl((0, 1.5, 0), 1.75, 2.5, alu, rad=0.35, k=0)
    S.ell((0, 2.85, 0), (1.8, 0.55, 1.8), 'eef2f7', k=0.3)
    S.ell((0, 3.3, 0), (0.45, 0.3, 0.45), '3a3a4a', k=0.15)
    S.torus((0, 2.72, 0), 1.76, 0.09, 'e84a4a', k=0.03)
    S.cap((-1.6, 2.5, 0), (-3.0, 2.6, 0), 0.26, '3a3a4a', k=0.15)
    S.cap((1.6, 2.5, 0), (2.4, 2.55, 0), 0.24, '3a3a4a', k=0.15)
    eyes(S, 1.65, 0.66, 0.95, iris='5078c8', brow=0.55)
    p, n = F(S, 0, 0.85); mouth_open(S, p, n, 0.62, 0.38)
    cheeks(S, 1.15, 1.2, 0.5)
    return S


def disc_paint(S, p, n, r, color, soft=0.0, depth=0.3):
    R = frame(n); S.paint(lambda P, p=p, R=R: d_ell(P, p, V(r, r, depth), R), color, soft)

def spiral_eye(S, p, n, d, sx):
    R = frame(n); x, y = R[:, 0], R[:, 1]
    disc_paint(S, p, n, d * 0.5, 'ffffff')
    pts = []
    for i in range(40):
        t = i / 39; a = t * np.pi * 4 * sx; rr = 0.03 + t * 0.38 * d
        pts.append(p + x * np.cos(a) * rr + y * np.sin(a) * rr)
    stroke(S, pts, d * 0.05, INK)

def star(S, c, r, color):
    c = V(*c)
    for i in range(5):
        a = i / 5 * np.pi * 2 + np.pi / 2
        S.cap(c, c + V(np.cos(a) * r, np.sin(a) * r, 0), r * 0.32, color, rb=r * 0.08, k=0.06)

@reg
def chinelo():
    out = {}
    S = Sculpt('chinelo'); sole = '2e80ec'; bed = 'fcfaf4'; strap = 'ffc828'
    Rx = rotm(rx=np.radians(8)); O = V(0, 3.0, 0)
    def L(x, y, z): return O + Rx @ V(x, y, z)
    Rz = Rx @ rotm(rx=np.pi / 2)  # cilindro deitado: eixo local Y vira Z
    S.cyl(L(0, 1.0, 0), 1.55, 0.8, sole, rad=0.3, k=0, R=Rz)
    S.cyl(L(0, -1.25, 0), 1.25, 0.8, sole, rad=0.3, k=0.7, R=Rz)
    S.ell(L(0, -0.1, 0), (1.15, 1.3, 0.4), sole, k=0.6, R=Rx)
    # palmilha branca: a mesma pegada, encolhida, só na face da frente
    def bedf(P):
        q = (P - O) @ Rx
        d2 = smin(smin(np.hypot(q[:, 0], q[:, 1] - 1.0) - 1.32, np.hypot(q[:, 0], q[:, 1] + 1.25) - 1.02, 0.7),
                  np.hypot(q[:, 0] / 0.95, (q[:, 1] + 0.1) / 1.1) - 1.0, 0.6)
        return np.maximum(d2, q[:, 2] + 0.25)
    S.paint(bedf, bed, soft=0.015)
    for sx in (1, -1):
        mid = L(sx * 0.7, 1.95, -0.9); bend = L(sx * 1.2, 1.55, -0.85); foot = L(sx * 1.5, 1.1, -0.55)
        S.cap(L(0, 2.2, -0.7), mid, 0.21, strap, k=0.06); S.cap(mid, bend, 0.21, strap, k=0.06); S.cap(bend, foot, 0.21, strap, rb=0.24, k=0.06)
    S.ell(L(0, 2.2, -0.72), (0.28, 0.28, 0.28), strap, k=0.06)
    for sx in (1, -1):
        p, n = surface_point(S, L(-sx * 0.6, 0.45, -3), Rx @ V(0, 0, 1)); eye(S, p, n, 0.95, sx=sx, iris='468cff', brow=0.3)
    p, n = surface_point(S, L(0, -0.45, -3), Rx @ V(0, 0, 1)); mouth_open(S, p, n, 0.55, 0.38)
    for sx in (1, -1):
        p, n = surface_point(S, L(-sx * 1.0, -0.1, -3), Rx @ V(0, 0, 1)); blush(S, p, n, 0.5)
    out['body'] = S
    W = Sculpt('chinelo__Hair')
    for sx in (1, -1):
        W.ell(L(sx * 1.7, 0.9, 0.45), (0.95, 0.5, 0.15), 'ffffff', k=0.3, R=Rx @ rotm(rz=sx * 0.45))
        W.ell(L(sx * 2.15, 1.4, 0.45), (0.62, 0.34, 0.14), 'ffffff', k=0.3, R=Rx @ rotm(rz=sx * 0.8))
        W.ell(L(sx * 2.35, 0.75, 0.45), (0.55, 0.28, 0.13), 'ffffff', k=0.3, R=Rx @ rotm(rz=sx * 0.15))
    W.paint(lambda P: -(np.abs(P[:, 0]) - 2.35), 'cfe6ff', soft=0.25)
    out['Hair'] = W
    return out

@reg
def paodequeijo():
    S = Sculpt('paodequeijo'); b = 'fad67a'
    S.ell((0, 1.55, 0), (2.1, 1.5, 1.95), b, k=0)
    for c in ((-0.85, 2.55, 0.35), (0.8, 2.65, 0.25), (0, 2.8, 0.75)):
        S.ell(c, (0.9, 0.85, 0.9), b, k=0.45)
    for c in ((-0.3, 3.5, 0.3), (0.9, 3.25, 0.9), (-1.1, 3.2, 0.9)):
        S.paint(lambda P, c=V(*c): d_ell(P, c, V(0.32, 0.12, 0.26)), 'e6a650', soft=0.04)
    ch = 'ffe046'
    S.ell((0.2, 3.45, 0.1), (0.95, 0.22, 0.8), ch, k=0.12)
    S.cap((0.85, 3.25, -0.4), (0.95, 2.55, -0.85), 0.2, ch, rb=0.26, k=0.18)
    eyes(S, 1.7, 0.78, 0.95, iris='c87828')
    p, n = F(S, 0, 1.0); mouth_open(S, p, n, 0.8, 0.55)
    cheeks(S, 1.25, 1.35, 0.6)
    feet(S, 0.9, -0.5, 0.9, 'e0b45a')
    return S

@reg
def brigadeiro():
    S = Sculpt('brigadeiro'); ch = '84502f'; gold = 'f6c440'
    S.ell((0, 2.35, 0), (1.65, 1.6, 1.6), ch, k=0)
    S.cyl((0, 0.85, 0), 1.55, 1.1, gold, rad=0.15, k=0.1)
    for i in range(14):
        a = i / 14 * np.pi * 2
        S.ell((np.cos(a) * 1.55, 1.45, np.sin(a) * 1.55), (0.33, 0.3, 0.33), 'f8d468', k=0.12)
    rng = np.random.default_rng(7); cols = ['ff6ea0', 'ffdc3c', '5abeff', '78dc78', 'ffffff']; k = 0
    c0 = V(0, 2.35, 0); r0 = V(1.65, 1.6, 1.6)
    while k < 22:
        d = rng.uniform(-1, 1, 3); d[1] = rng.uniform(-0.1, 1)
        if np.linalg.norm(d) < 0.2: continue
        d /= np.linalg.norm(d)
        if d[2] < -0.15 and d[1] < 0.8: continue
        p = c0 + d * r0; t = np.cross(d, rng.normal(size=3)); t /= np.linalg.norm(t)
        S.paint(lambda P, a=p - t * 0.14, b=p + t * 0.14: d_cap(P, a, b, 0.075), cols[k % 5]); k += 1
    eyes(S, 2.45, 0.62, 0.95, iris='a05a3c')
    p, n = F(S, 0, 1.85)
    R = frame(n); x = R[:, 0]
    smile(S, p + x * 0.15, n, 0.3, 0.09, 0.05); smile(S, p - x * 0.15, n, 0.3, 0.09, 0.05)
    cheeks(S, 2.0, 1.1, 0.5)
    Rh = rotm(rz=-0.3); base = V(0.45, 3.7, 0.25); tip = base + Rh @ V(0, 1.75, 0)
    S.cap(base, tip, 0.72, 'ff6096', rb=0.05, k=0.1)
    for t in (0.25, 0.55, 0.8):
        c = base + Rh @ V(0, 1.75 * t, 0)
        S.paint(lambda P, c=c: np.abs((P - c) @ (Rh @ V(0, 1, 0))) - 0.1 + 0 * P[:, 0] + np.maximum(0, np.linalg.norm(P - c, axis=1) - 1.0), 'ffdc3c')
    S.ell(tuple(tip + Rh @ V(0, 0.15, 0)), (0.3, 0.3, 0.3), '5abeff', k=0.05)
    return S

@reg
def ventilador():
    out = {}; S = Sculpt('ventilador'); body = '96e0ce'; gold = 'f6c440'
    S.ell((0, 1.9, 0), (1.65, 1.55, 1.6), body, k=0)
    S.ell((0, 0.85, 0), (1.75, 0.32, 1.75), gold, k=0.12)
    S.cyl((0, 3.7, 0), 0.24, 0.9, gold, rad=0.08, k=0.15)
    for sx in (1, -1):
        p, n = F(S, -sx * 0.62, 2.1); spiral_eye(S, p, n, 1.0, sx)
    p, n = F(S, 0, 1.25); R = frame(n)
    stroke(S, [p + R[:, 0] * (t * 0.35) + R[:, 1] * (0.06 * np.sin(t * 6)) for t in np.linspace(-1, 1, 12)], 0.055, INK)
    cheeks(S, 1.45, 1.15, 0.5)
    for i in range(3):
        a = i / 3 * np.pi * 2 + 0.4
        star(S, (np.cos(a) * 2.0, 3.35, np.sin(a) * 2.0), 0.32, 'ffe246')
    out['body'] = S
    Bl = Sculpt('ventilador__Blades'); wood = 'e6b67a'
    Bl.cyl((0, 4.2, 0), 0.5, 0.35, gold, rad=0.12, k=0)
    for i in range(4):
        a = i / 4 * np.pi * 2
        Bl.ell((np.cos(a) * 1.75, 4.2, np.sin(a) * 1.75), (1.5, 0.1, 0.55), wood, k=0.25, R=rotm(ry=-a))
    out['Blades'] = Bl
    return out

@reg
def panela():
    out = {}; S = Sculpt('panela'); alu = 'd6dee8'
    S.cyl((0, 1.5, 0), 1.75, 2.5, alu, rad=0.35, k=0)
    S.ell((0, 2.85, 0), (1.8, 0.55, 1.8), 'eef2f7', k=0.3)
    S.torus((0, 2.72, 0), 1.76, 0.09, 'e84a4a', k=0.03)
    S.cap((-1.6, 2.5, 0), (-3.0, 2.6, 0), 0.26, '3a3a4a', k=0.15)
    S.cap((1.6, 2.5, 0), (2.4, 2.55, 0), 0.24, '3a3a4a', k=0.15)
    eyes(S, 1.65, 0.66, 0.95, iris='5078c8', brow=0.55)
    p, n = F(S, 0, 0.85); mouth_open(S, p, n, 0.62, 0.38)
    cheeks(S, 1.15, 1.2, 0.5)
    out['body'] = S
    Vv = Sculpt('panela__Valve')
    Vv.cyl((0, 3.5, 0), 0.26, 0.5, '3a3a4a', rad=0.08, k=0)
    Vv.ell((0, 3.88, 0), (0.3, 0.3, 0.3), 'e84a4a', k=0.08)
    out['Valve'] = Vv
    return out

@reg
def orelhao():
    S = Sculpt('orelhao'); sh = 'ff842a'
    S.ell((0, 2.45, 0), (1.75, 2.1, 1.55), sh, k=0)
    pb, nb = F(S, 0, 1.7)
    S.carve(lambda P, c=pb - nb * 0.15: d_ell(P, c, V(0.95, 0.85, 0.5)), 'b45a1e', k=0.12)
    S.paint(lambda P, c=pb + nb * 0.05: d_ell(P, c, V(1.08, 0.98, 0.75)), 'c8641e', soft=0.04)
    ph = pb + nb * 0.32
    S.rbox(tuple(ph + V(0, 0, 0.12)), (0.42, 0.55, 0.16), 0.12, '969cab', k=0.05, R=frame(nb))
    S.paint(lambda P, c=ph + V(0, 0, 0.12), R=frame(nb): d_rbox(P, c, V(0.42, 0.55, 0.16), 0.12, R) - 0.03, '969cab')
    for ix in (-1, 0, 1):
        for iy in (-1, 0, 1):
            c = ph + V(ix * 0.24, iy * 0.24 - 0.08, -0.06)
            S.paint(lambda P, c=c: np.linalg.norm(P - c, axis=1) - 0.075, 'ffffff')
    eyes(S, 3.3, 0.6, 0.9, iris='c85a1e', look=(1, 0))
    p, n = F(S, 0.2, 2.65); smile(S, p, n, 0.5, 0.1, 0.06)
    cheeks(S, 2.8, 1.05, 0.45)
    fone = '3c3c4c'; hc = V(1.95, 1.65, -0.4); Rh = rotm(rz=0.2)
    S.rbox(tuple(hc), (0.26, 0.8, 0.26), 0.24, fone, k=0.05, R=Rh)
    S.ell(tuple(hc + Rh @ V(0, 0.72, -0.1)), (0.34, 0.26, 0.34), fone, k=0.1)
    S.ell(tuple(hc + Rh @ V(0, -0.72, -0.1)), (0.34, 0.26, 0.34), fone, k=0.1)
    pts = [V(1.55 + np.sin(i * 1.3) * 0.12, 1.0 + i * 0.12, -0.55 + np.cos(i * 1.3) * 0.12) for i in range(10)]
    for a, b in zip(pts[:-1], pts[1:]): S.cap(a, b, 0.07, fone, k=0.02)
    feet(S, 0.8, -0.3, 0.95, 'c8661e')
    return S

@reg
def galinha():
    S = Sculpt('galinha'); w = 'fcfaf4'
    S.ell((0, 2.15, 0), (1.75, 1.7, 1.65), w, k=0)
    for sx in (1, -1):
        S.ell((sx * 1.72, 2.1, 0.25), (0.26, 0.68, 0.82), w, k=0.25, R=rotm(rz=sx * 0.25))
    for i in (-1, 0, 1):
        S.ell((i * 0.42, 3.25, 1.5), (0.22, 0.72, 0.26), '46424f', k=0.2, R=rotm(rx=-0.6, rz=i * 0.3))
    for c, r in (((-0.4, 3.8, -0.3), 0.38), ((0, 4.0, -0.1), 0.48), ((0.4, 3.8, 0.15), 0.38)):
        S.ell(c, (r, r, r), 'f03c3c', k=0.15)
    rng = np.random.default_rng(3); c0 = V(0, 2.15, 0); r0 = V(1.75, 1.7, 1.65)
    for _ in range(11):
        d = rng.uniform(-1, 1, 3); d[2] = rng.uniform(-0.2, 1); d[1] = rng.uniform(-0.6, 0.85); d /= np.linalg.norm(d)
        S.paint(lambda P, c=c0 + d * r0: np.linalg.norm(P - c, axis=1) - 0.2, '46424f')
    eyes(S, 2.55, 0.62, 0.9, iris='ff8c28', brow=0.35)
    p, n = F(S, 0, 2.0)
    S.cap(p - n * 0.1, p + n * 0.55, 0.3, 'ffbe28', rb=0.1, k=0.08)
    S.ell(tuple(p + n * 0.05 + V(0, -0.45, 0)), (0.2, 0.26, 0.18), 'f03c3c', k=0.08)
    cheeks(S, 1.95, 1.15, 0.45)
    for sx in (1, -1):
        S.ell((sx * 0.7, 0.5, -0.1), (0.5, 0.45, 0.65), '965c38', k=0.15)
        S.paint(lambda P, c=V(sx * 0.7, 0.05, -0.1): d_ell(P, c, V(0.6, 0.12, 0.75)), 'f0e2c8')
    return S

@reg
def calhambeque():
    S = Sculpt('calhambeque'); cream = 'fceab8'
    S.rbox((0, 1.55, 0), (1.9, 0.85, 2.4), 0.6, cream, k=0)
    S.rbox((0, 3.05, 0.55), (1.6, 0.9, 1.3), 0.55, '5a4664', k=0.2)
    S.paint(lambda P: d_rbox(P, V(0, 3.05, -0.8), V(1.35, 0.62, 0.2), 0.25), 'b6e4ff')
    eyes(S, 3.05, 0.62, 0.85, iris='508ce6', brow=0.2)
    for sx in (1, -1):
        S.ell((sx * 1.35, 1.95, -2.3), (0.42, 0.42, 0.3), 'ffe25a', k=0.08)
    p, n = F(S, 0, 1.3); smile(S, p, n, 1.4, 0.3, 0.1)
    cheeks(S, 1.4, 1.1, 0.6)
    S.cap((-1.9, 0.75, -2.42), (1.9, 0.75, -2.42), 0.18, 'c8ced8', k=0.08)
    Rw = rotm(rz=np.pi / 2)
    for sx in (1, -1):
        for sz in (-1.55, 1.55):
            S.cyl((sx * 1.85, 0.75, sz), 0.75, 0.8, '38363f', rad=0.25, k=0.05, R=Rw)
            S.paint(lambda P, c=V(sx * 2.25, 0.75, sz): d_ell(P, c, V(0.2, 0.3, 0.3)), 'e6e8f0')
    S.cap((1.75, 2.2, -1.4), (2.05, 2.5, -1.4), 0.08, '38363f', k=0.04)
    S.ell((2.1, 2.55, -1.4), (0.3, 0.3, 0.3), 'f04646', k=0.05)
    S.cyl((0, 1.9, 2.6), 0.7, 0.5, '38363f', rad=0.2, k=0.08, R=rotm(rx=np.pi / 2))
    for sx in (1, -1):  # suportes do para-choque e as ponteiras
        S.cap((sx * 1.05, .75, -2.42), (sx * 1.0, 1.0, -1.9), .13, 'c8ced8', k=.05); S.ell((sx * 1.05, .75, -2.55), (.16, .3, .14), 'e8ecf2', k=.04)
    S.rbox((0, .78, -2.6), (.55, .2, .05), .05, 'f6f2e2', k=0); S.paint(lambda P: np.maximum(np.abs(np.abs(P[:, 0]) - .2) - .12, np.maximum(np.abs(P[:, 1] - .78) - .07, P[:, 2] + 2.6)), '38363f')
    return S

@reg
def capivara():
    S = Sculpt('capivara'); fur = 'c68a58'
    S.ell((0, 1.6, 0.5), (1.85, 1.55, 2.0), fur, k=0)
    S.ell((0, 3.0, -0.7), (1.5, 1.3, 1.35), fur, k=0.5)
    S.rbox((0, 2.55, -1.85), (1.05, 0.68, 0.65), 0.55, 'd29e70', k=0.35)
    for sx in (1, -1):
        S.paint(lambda P, c=V(sx * 0.35, 2.85, -2.5): d_ell(P, c, V(0.11, 0.15, 0.2)), '5a3a24')
        S.ell((sx * 1.0, 4.05, -0.5), (0.24, 0.27, 0.16), 'a66e44', k=0.12)
    p, n = F(S, 0, 2.25); smile(S, p, n, 0.55, 0.08, 0.05, '5a3a24')
    S.cap(p + V(0.15, -0.02, 0), V(1.1, 2.05, -2.8), 0.05, '78c850', k=0.01)
    gold = 'f0be3c'
    for sx in (1, -1):
        p, n = F(S, -sx * 0.6, 3.45, -0.7); eye(S, p, n, 0.78, sx=sx, iris='965a28', squash=0.85)
        R = frame(n); Rt = np.stack([R[:, 0], R[:, 2], R[:, 1]], 1)
        S.torus(tuple(p + n * 0.12), 0.48, 0.06, gold, k=0.02, R=Rt)
    S.cap(tuple(F(S, 0.12, 3.5, -0.7)[0] + V(0, 0, -0.15)), tuple(F(S, -0.12, 3.5, -0.7)[0] + V(0, 0, -0.15)), 0.05, gold, k=0.02)
    for sx in (1, -1):
        p, n = F(S, -sx * 1.0, 3.0, -0.7); blush(S, p, n, 0.45)
    S.ell((0, 4.45, -0.6), (0.5, 0.5, 0.5), 'ff9628', k=0.1)
    S.ell((0.25, 4.98, -0.6), (0.28, 0.07, 0.16), '5abe50', k=0.03, R=rotm(rz=0.4))
    for sx in (1, -1):
        S.ell((sx * 0.9, 0.3, -0.85), (0.45, 0.3, 0.55), 'a66e44', k=0.12)
        S.ell((sx * 1.2, 0.3, 1.6), (0.45, 0.3, 0.55), 'a66e44', k=0.12)
    return S

@reg
def tucano():
    out = {}; S = Sculpt('tucano'); nav = '2e324c'
    S.ell((0, 2.2, 0), (1.6, 1.85, 1.5), nav, k=0)
    for sx in (1, -1):
        S.ell((sx * 1.6, 1.9, 0.3), (0.25, 0.7, 0.65), '262a40', k=0.2, R=rotm(rz=sx * 0.2))
    S.paint(lambda P: d_ell(P, V(0, 1.55, -1.25), V(1.1, 1.05, 0.6)), 'fff0c8', soft=0.02)
    for sx in (1, -1):
        p, n = F(S, -sx * 0.58, 2.9); disc_paint(S, p, n, 0.6, '5abeff')
        eye(S, p, n, 0.78, sx=sx, iris='50aaff', squash=0.8)
    p, n = F(S, 0, 2.3); R = frame(n)
    S.ell(tuple(p + n * 0.95), (0.65, 0.55, 1.3), 'ff8c1e', k=0.2, R=R)
    S.paint(lambda P, c=p + n * 1.0 + R[:, 1] * 0.32: d_ell(P, c, V(0.45, 0.3, 1.0), R), 'ffd23c', soft=0.03)
    S.paint(lambda P, c=p + n * 2.25: d_ell(P, c, V(0.45, 0.5, 0.28), R), '201826', soft=0.02)
    red = 'f04650'; c0 = V(0, 2.2, 0)
    pts = [c0 + V(-np.cos(a) * 1.72, 0.4 + np.sin(a) * 1.9, 0.1) for a in np.linspace(0, np.pi, 10)]
    for a, b in zip(pts[:-1], pts[1:]): S.cap(a, b, 0.14, red, k=0.05)
    for sx in (1, -1):
        S.cyl((sx * 1.62, 2.6, 0.1), 0.5, 0.45, red, rad=0.15, k=0.08, R=rotm(rz=np.pi / 2))
    feet(S, 0.6, -0.3, 0.8, 'ff9628')
    S.rbox((2.3, 0.2, -0.9), (0.8, 0.2, 0.8), 0.15, '966446', k=0)
    out['body'] = S
    D = Sculpt('tucano__Blades')
    D.cyl((2.3, 0.46, -0.9), 0.65, 0.08, '201826', rad=0.03, k=0)
    D.paint(lambda P: np.hypot(P[:, 0] - 2.3, P[:, 2] + 0.9) - 0.22, 'f04650')
    out['Blades'] = D
    return out

@reg
def saci():
    out = {}; S = Sculpt('saci'); skin = '805036'; pj = '5082ec'
    S.cap((0, 1.3, 0), (0, 0.5, 0), 0.28, pj, k=0)
    S.ell((0, 0.35, -0.15), (0.5, 0.35, 0.7), 'ffa0c8', k=0.1)
    S.ell((0, 0.7, -0.72), (0.2, 0.2, 0.2), 'ffffff', k=0.05)
    S.ell((0, 1.85, 0), (0.9, 0.95, 0.75), pj, k=0.2)
    for y in (1.55, 2.05):
        S.paint(lambda P, y=y: np.maximum(np.abs(P[:, 1] - y) - 0.1, np.hypot(P[:, 0], P[:, 2]) - 1.2), 'ffffff')
    S.cap((-0.75, 2.3, 0), (-1.4, 3.0, -0.1), 0.21, pj, k=0.12)
    S.ell((-1.45, 3.1, -0.1), (0.25, 0.25, 0.25), skin, k=0.08)
    S.cap((0.75, 2.2, 0), (1.25, 1.7, -0.2), 0.21, pj, k=0.12)
    S.rbox((1.45, 1.6, -0.25), (0.5, 0.35, 0.25), 0.22, 'ffffff', k=0.05, R=rotm(rz=0.3))
    S.ell((0, 3.55, 0), (1.35, 1.3, 1.25), skin, k=0.25)
    eyes(S, 3.6, 0.52, 0.95, iris='be783c')
    p, n = F(S, 0, 2.95); mouth_open(S, p, n, 0.6, 0.38)
    cheeks(S, 3.25, 0.9, 0.42)
    red = 'ec3838'
    S.ell((0, 4.5, 0.1), (1.32, 0.7, 1.27), red, k=0.1)
    S.ell((0.35, 5.2, 0.35), (0.72, 0.82, 0.66), red, k=0.35, R=rotm(rz=-0.5))
    S.ell((1.05, 5.5, 0.55), (0.46, 0.62, 0.46), red, k=0.3, R=rotm(rz=-1.1))
    S.ell((1.6, 5.38, 0.6), (0.3, 0.3, 0.3), 'ffffff', k=0.08)
    S.torus((0, 4.12, 0.08), 1.22, 0.14, 'ffffff', k=0.08)
    out['body'] = S
    Sw = Sculpt('saci__Swirl')
    pts = [V(np.cos(t) * (1.3 + 0.25 * np.sin(t * 2)), 0.25 + t * 0.12, np.sin(t) * (1.3 + 0.25 * np.sin(t * 2))) for t in np.linspace(0, np.pi * 3.2, 30)]
    for i, (a, b) in enumerate(zip(pts[:-1], pts[1:])): Sw.cap(a, b, 0.09 + 0.05 * np.sin(i / 29 * np.pi), 'ffffff', k=0.05)
    out['Swirl'] = Sw
    return out

@reg
def boto():
    S = Sculpt('boto'); pink = 'fa9cbe'
    S.ell((0, 2.15, 0), (1.55, 1.95, 1.5), pink, k=0)
    S.paint(lambda P: d_ell(P, V(0, 1.45, -1.15), V(1.05, 1.2, 0.6)), 'ffd6e4', soft=0.03)
    eyes(S, 3.1, 0.58, 0.8, iris='e664a0', brow=-0.15)
    p, n = F(S, 0, 2.35); R = frame(n)
    S.ell(tuple(p + n * 0.6), (0.48, 0.4, 0.9), 'f590b4', k=0.25, R=R)
    tipp, tipn = surface_point(S, p + n * 1.8 + V(0, -0.25, 0) - n * 0.0 + V(0, 0, 0), -n)
    smile(S, tipp + V(0, -0.02, 0), tipn, 0.45, 0.1, 0.05)
    cheeks(S, 2.6, 1.05, 0.45)
    for sx in (1, -1):
        S.ell((sx * 1.5, 1.6, -0.2), (0.2, 0.7, 0.45), 'f590b4', k=0.15, R=rotm(rz=sx * 0.7))
    S.ell((0.55, 0.2, -1.05), (0.75, 0.14, 0.32), 'f590b4', k=0.25, R=rotm(ry=0.5))
    cap = 'ec3c3c'
    S.ell((0, 3.85, 0.05), (1.17, 0.57, 1.12), cap, k=0.08)
    S.rbox((0, 3.6, 1.25), (0.72, 0.08, 0.5), 0.07, cap, k=0.05, R=rotm(rx=np.radians(-12)))
    S.ell((0, 4.4, 0.05), (0.16, 0.16, 0.16), 'ffffff', k=0.05)
    return S

@reg
def caixadagua():
    S = Sculpt('caixadagua'); blue = '3892ec'
    S.cyl((0, 1.95, 0), 1.85, 2.7, blue, rad=0.45, k=0)
    S.ell((0, 3.25, 0), (2.0, 0.75, 2.0), '64aaf2', k=0.2)
    S.ell((0, 4.0, 0), (0.35, 0.35, 0.35), '8cc0f6', k=0.1)
    for sx, o in ((1, dict(brow=0.25)), (-1, dict(brow=-0.25, browUp=0.2))):
        p, n = F(S, -sx * 0.7, 2.1); eye(S, p, n, 1.0, sx=sx, iris='78c8ff', squash=0.85, **o)
    p, n = F(S, -0.25, 1.15); R = frame(n)
    stroke(S, [p + R[:, 0] * (t * 0.38) + R[:, 1] * (0.12 * t * t + 0.06 * t) for t in np.linspace(-1, 1, 10)], 0.06, INK)
    cheeks(S, 1.45, 1.25, 0.5)
    pw = 'f5f5fa'
    S.cap((1.6, 2.9, -0.5), (2.5, 2.9, -0.5), 0.18, pw, k=0.08); S.cap((2.5, 2.9, -0.5), (2.5, 2.3, -0.5), 0.18, pw, k=0.08)
    S.ell((2.5, 1.85, -0.5), (0.15, 0.19, 0.15), '96dcff', k=0); S.ell((2.5, 1.35, -0.5), (0.11, 0.14, 0.11), '96dcff', k=0)
    feet(S, 0.95, -0.4, 1.0, '2a6eb4')
    return S

@reg
def mula():
    S = Sculpt('mula'); coat = 'ac7046'
    S.ell((0, 2.1, 0.4), (1.35, 1.2, 1.95), coat, k=0)
    for sx in (1, -1):
        for sz in (-0.9, 1.6):
            S.cap((sx * 0.75, 1.5, sz), (sx * 0.75, 0.45, sz), 0.42, coat, k=0.25)
            S.ell((sx * 0.75, 0.25, sz), (0.45, 0.25, 0.48), '503c46', k=0.08)
    S.ell((0, 3.15, -1.3), (0.72, 1.05, 0.72), coat, k=0.4, R=rotm(rx=np.radians(-25)))
    S.paint(lambda P: d_rbox(P, V(0, 3.3, 0.5), V(1.5, 0.6, 1.05), 0.3), 'e83c46', soft=0.02)
    for x, z in ((-0.7, 0.1), (0.6, 0.9), (0.0, 0.35), (-0.5, 1.15), (0.8, -0.1), (0.3, 1.3), (-0.9, 0.7)):
        p, n = surface_point(S, (x, 6, z), (0, -1, 0)); disc_paint(S, p, n, 0.16, 'ffffff')
    fire = 'ff922e'
    S.ell((0, 4.7, -1.85), (1.1, 1.3, 1.05), fire, k=0.3)
    for i, (x, y, z) in enumerate(((-0.5, 5.9, -1.8), (0.1, 6.3, -1.9), (0.6, 5.9, -1.7))):
        S.ell((x, y, z), (0.3, 0.55, 0.3), fire, k=0.35, R=rotm(rz=(i - 1) * -0.3))
    S.paint(lambda P: d_ell(P, V(0, 4.5, -2.6), V(0.85, 1.0, 0.7)), 'ffd250', soft=0.25)
    S.ell((0, 2.95, 2.45), (0.3, 0.65, 0.3), fire, k=0.25, R=rotm(rx=0.7))
    for sx in (1, -1):
        p, n = F(S, -sx * 0.45, 4.85, -1.85); eye(S, p, n, 0.8, sx=sx, iris='ff7828')
    p, n = F(S, 0, 4.35, -1.85); smile(S, p, n, 0.45, 0.12, 0.055)
    return S

@reg
def curupira():
    out = {}; S = Sculpt('curupira'); skin = '90ce70'; leaf = '38a054'
    for sx in (1, -1):
        S.ell((sx * 0.45, 0.28, 0.45), (0.38, 0.28, 0.65), '82be64', k=0)
        for t in (-1, 0, 1):
            S.ell((sx * 0.45 + t * 0.2, 0.3, 1.05), (0.13, 0.13, 0.13), '82be64', k=0.08)
        S.cap((sx * 0.45, 0.5, 0), (sx * 0.4, 1.25, 0), 0.25, skin, k=0.15)
    S.ell((0, 1.9, 0), (0.85, 0.8, 0.75), skin, k=0.2)
    for i in range(8):
        a = i / 8 * np.pi * 2
        S.ell((np.cos(a) * 0.85, 1.35, np.sin(a) * 0.8), (0.3, 0.5, 0.13), leaf if i % 2 == 0 else '5abe6e', k=0.05, R=rotm(ry=-a + np.pi / 2, rz=0.15))
    S.cap((0.75, 2.2, 0), (1.3, 1.9, -0.4), 0.2, skin, k=0.1)
    S.cyl((1.4, 1.75, -0.45), 0.32, 0.55, 'c86e46', rad=0.08, k=0.05)
    S.ell((1.4, 2.3, -0.45), (0.22, 0.3, 0.08), leaf, k=0.05, R=rotm(rz=0.4))
    S.cap((-0.75, 2.2, 0), (-1.3, 2.9, -0.2), 0.2, skin, k=0.1)
    S.ell((-1.35, 3.0, -0.2), (0.24, 0.24, 0.24), skin, k=0.08)
    S.ell((0, 3.55, 0), (1.4, 1.3, 1.25), skin, k=0.25)
    eyes(S, 3.6, 0.52, 0.85, iris='3caa5a')
    p, n = F(S, 0, 2.95); mouth_open(S, p, n, 0.5, 0.32)
    cheeks(S, 3.25, 0.95, 0.45)
    out['body'] = S
    H = Sculpt('curupira__Hair'); fl = ['ff5a28', 'ff9628', 'ffc83c']
    for i in range(7):
        a = i / 7 * np.pi * 2
        H.ell((np.cos(a) * 0.8, 4.55, np.sin(a) * 0.7 + 0.15), (0.4, 0.75, 0.4), fl[i % 3], k=0.25, R=rotm(rx=np.sin(a) * 0.4, rz=-np.cos(a) * 0.4))
    H.ell((0, 5.0, 0.2), (0.45, 0.95, 0.45), fl[0], k=0.3)
    out['Hair'] = H
    return out


@reg
def gamba_head():
    # cabeça do gambá ladrão, no espaço da cabeça (centro da Head do R15 = origem, cara para −Z)
    S = Sculpt('gamba_head'); fur = 'c6c0d0'; face = 'fcf8f4'; plum = '564860'; pink = 'ff92a6'
    S.ell((0, 0.45, 0), (1.45, 1.25, 1.3), fur, k=0)
    S.ell((0, 0.15, -0.75), (1.1, 0.9, 0.7), face, k=0.35)
    S.ell((0, -0.2, -1.4), (0.62, 0.45, 0.62), face, k=0.3)
    S.ell((0, -0.02, -2.0), (0.26, 0.21, 0.2), pink, k=0.08)
    for sx in (1, -1):
        S.ell((sx * 1.05, 1.5, 0.15), (0.5, 0.5, 0.2), plum, k=0.15, R=rotm(ry=sx * 0.25, rz=sx * -0.3))
        S.paint(lambda P, c=V(sx * 1.03, 1.47, -0.05), R=rotm(ry=sx * 0.25, rz=sx * -0.3): d_ell(P, c, V(0.3, 0.3, 0.15), R), pink)
    # máscara de ladrão: faixa ameixa atravessando os olhos
    S.paint(lambda P: np.maximum(smin(d_ell(P, V(-0.55, 0.5, -1.3), V(0.62, 0.42, 0.7)), d_ell(P, V(0.55, 0.5, -1.3), V(0.62, 0.42, 0.7)), 0.25), P[:, 2] + 0.5), plum, soft=0.02)
    for sx in (1, -1):
        p, n = surface_point(S, (-sx * 0.55, 0.5, -6), (0, 0, 1)); eye(S, p, n, 0.8, sx=sx, iris='aa82e6', brow=0.4)
    p, n = surface_point(S, (0.05, -0.5, -6), (0, 0, 1)); R = frame(n)
    stroke(S, [p + R[:, 0] * (t * 0.25) + R[:, 1] * (0.05 * t * t + 0.04 * t) for t in np.linspace(-1, 1, 8)], 0.05, INK)
    for sx in (1, -1):
        p, n = surface_point(S, (-sx * 0.85, -0.05, -6), (0, 0, 1)); blush(S, p, n, 0.45)
    red = 'ea404a'; cream = 'ffecd6'
    S.ell((0, 1.75, 0.25), (1.2, 0.72, 1.2), red, k=0.1, R=rotm(rx=np.radians(-14)))
    S.torus((0, 1.42, 0.18), 1.2, 0.18, cream, k=0.08, R=rotm(rx=np.radians(-14)))
    S.ell((0, 2.48, 0.45), (0.33, 0.33, 0.33), cream, k=0.12)
    return S

if __name__ == '__main__':
    names = sys.argv[1:] or list(C)
    out = {}
    for nm in names:
        t = time.time(); r = C[nm]()
        parts = r if isinstance(r, dict) else {'body': r}
        for pn, S in parts.items():
            key = nm if pn == 'body' else nm + '__' + pn
            info = S.build('out/' + key)
            info['secs'] = round(time.time() - t, 1); out[key] = info; print(key, info, flush=True)
    json.dump(out, open('out/info_%s.json' % '_'.join(names)[:40], 'w'))

# Trecos das ilhas (segunda leva). Uso: python3 chars2.py nomes...
import sys as _s, sculpt_big; _s.modules["sculpt"] = sculpt_big
from chars import *
import chars
C.clear()
def Fz(S, x, y): return surface_point(S, (x, y, -7), (0, 0, 1))
def teeth(S, pts, w, h, n, color='ffffff'):
    pass

@reg
def melancia():
    S = Sculpt('melancia'); red = 'ff4757'
    c = V(0, 3.35, 0)
    half = lambda r, t: (lambda P: smax(smax(np.hypot(P[:, 0] - c[0], P[:, 1] - c[1]) - r, np.abs(P[:, 2]) - t, 0.22), P[:, 1] - 3.6 - 0.06 * np.sin(P[:, 0] * 2), 0.2))
    S.add(half(2.55, 0.8), red, 0)
    S.paint(lambda P: 2.12 - np.hypot(P[:, 0], P[:, 1] - 3.35), 'e9f7c4', soft=0.03)
    S.paint(lambda P: 2.3 - np.hypot(P[:, 0], P[:, 1] - 3.35), '2f9e4f')
    for a in np.linspace(-2.9, -0.25, 9):
        q = V(np.cos(a) * 2.5, 3.35 + np.sin(a) * 2.5, 0); S.paint(lambda P, q=q: np.maximum(np.hypot(P[:, 0] - q[0], P[:, 1] - q[1]) - 0.17, 2.34 - np.hypot(P[:, 0], P[:, 1] - 3.35)), '14602f')
    S.carve(lambda P: smin(d_ell(P, V(2.15, 3.75, 0), V(0.62, 0.6, 1.5)), d_ell(P, V(1.6, 3.95, 0), V(0.5, 0.5, 1.5)), 0.05), 'ff8a94', k=0.08)
    for x, y in ((-1.75, 3.15), (-1.35, 2.2), (1.55, 2.6), (0.95, 1.6), (-0.7, 1.55), (-1.1, 3.3), (0.15, 3.4)):
        for z in (-7, 7):
            p, n = surface_point(S, (x, y, z), (0, 0, -np.sign(z))); S.paint(lambda P, p=p, R=frame(n) @ rotm(rz=x * 0.4): d_ell(P, p, V(0.09, 0.17, 0.2), R), '2a1512')
    for sx, o in ((1, dict(brow=-0.2, browUp=0.05)), (-1, dict(brow=0.1, browUp=0.2))):
        p, n = Fz(S, -sx * 0.62, 2.85); eye(S, p, n, 0.92, sx=sx, iris='1f8a4c', **o)
    p, n = Fz(S, 0, 1.98); R = frame(n)
    S.paint(lambda P: d_rbox(P, p, V(0.62, 0.3, 0.5), 0.28, R), '5c1220'); S.paint(lambda P: d_rbox(P, p + R[:, 1] * 0.2 + R[:, 0] * 0.12, V(0.17, 0.17, 0.5), 0.05, R), 'ffffff')
    S.paint(lambda P: np.maximum(d_ell(P, p - R[:, 1] * 0.24, V(0.4, 0.18, 0.5), R), d_rbox(P, p, V(0.62, 0.3, 0.5), 0.28, R)), 'ff8f9c')
    for sx in (1, -1): S.cap((sx * 2.1, 2.1, 0), (sx * 2.75, 1.45, -0.35), 0.2, '2f9e4f', k=0.15); S.ell((sx * 2.8, 1.35, -0.4), (0.3, 0.3, 0.3), '2f9e4f', k=0.1)
    feet(S, 0.75, -0.25, 1.05, '1c6b38'); S.cap((0.75, 0.4, 0), (0.6, 1.1, 0), 0.25, '2f9e4f', k=0.15); S.cap((-0.75, 0.4, 0), (-0.6, 1.1, 0), 0.25, '2f9e4f', k=0.15)
    return S

@reg
def pastel():
    S = Sculpt('pastel'); g = 'f2bd5a'
    out2 = lambda P: smax(np.hypot(P[:, 0] / 2.35, (P[:, 1] - 1.2) / 3.0) * 2.3 - 2.3, 0.75 - P[:, 1], 0.3)
    S.add(lambda P: smax(out2(P), np.abs(P[:, 2]) - 0.16, 0.12), 'e09a35', 0)
    S.ell((0, 2.1, 0), (1.75, 1.75, 1.2), g, k=0.35)
    for x, y, z, r in ((-1.0, 3.0, -0.5, 0.28), (1.15, 1.5, -0.55, 0.3), (0.9, 3.0, -0.45, 0.2), (-1.3, 1.6, -0.5, 0.2), (0.4, 3.5, 0.3, 0.25), (-0.8, 2.2, 0.8, 0.35), (0.9, 2.5, 0.7, 0.3)): S.ell((x, y, z), (r, r, r), 'f7cf78', k=0.18)
    for i in range(30):  # marca do garfo
        a = -0.12 + i / 29 * (np.pi + 0.24); q = V(np.cos(a) * 2.12, 1.2 + np.sin(a) * 2.72, 0)
        S.paint(lambda P, q=q, a=a: d_rbox(P, q, V(0.2, 0.045, 0.6), 0.03, rotm(rz=a)), 'a8641c')
    for sx in (1, -1):
        p, n = Fz(S, -sx * 0.6, 2.75); eye(S, p, n, 0.85, sx=sx, iris='b5541c', brow=-0.25, look=(sx * 0.0, 0.3))
    p, n = Fz(S, 0, 1.95); R = frame(n)
    S.torus(tuple(p + n * 0.1), 0.26, 0.13, 'e29a3a', k=0.12, R=np.stack([R[:, 0], R[:, 2], R[:, 1]], 1)); S.paint(lambda P: d_ell(P, p, V(0.2, 0.2, 0.6), R), '4a1f12')
    cheeks(S, 2.2, 1.1, 0.5)
    S.cap((-1.0, 3.95, 0), (-1.2, 4.55, 0.0), 0.09, '58b04a', k=0.05); S.ell((-1.35, 4.65, 0), (0.32, 0.14, 0.2), '6fce5c', k=0.05, R=rotm(rz=0.4))
    feet(S, 0.75, -0.3, 0.95, 'c07a2a')
    return S

@reg
def piranha():
    S = Sculpt('piranha'); b = '3a6ea8'
    S.ell((0, 2.3, 0.1), (1.45, 1.75, 1.75), b, k=0)
    S.paint(lambda P: d_ell(P, V(0, 0.9, -0.9), V(1.6, 1.35, 1.7)), 'e8432f', soft=0.12)
    S.ell((0, 1.65, -1.35), (1.22, 0.72, 0.85), 'e8432f', k=0.3)  # queixo pra frente
    S.carve(lambda P: d_rbox(P, V(0, 2.18, -2.0), V(1.0, 0.1, 0.85), 0.09), '4a0f1c', k=0.05)
    for i in range(6):
        x = -0.8 + i * 0.32; z = -1.98 + 0.42 * x * x
        S.add(lambda P, a=V(x, 2.02, z), b=V(x, 2.62, z + 0.12): d_cone(P, a, b, 0.17, 0.02), 'ffffff', 0.02)
    for i in range(7):
        x = -0.9 + i * 0.3; z = -2.13 + 0.4 * x * x
        S.ell((x, 2.06, z), (0.09, 0.09, 0.08), 'c8d4e2', k=0.0)
    pts = [V(x, 2.06, -2.2 + 0.4 * x * x) for x in np.linspace(-1, 1, 11)]
    for a, c in zip(pts, pts[1:]): S.cap(a, c, 0.035, '9fb2c8', k=0)
    for sx in (1, -1):
        p, n = surface_point(S, (-sx * 0.68, 3.0, -7), (0, 0, 1)); eye(S, p, n, 0.88, sx=sx, iris='ffb52e', brow=0.6)
        S.ell((sx * 1.6, 2.0, 0.35), (0.16, 0.75, 0.55), '2c5688', k=0.15, R=rotm(rz=sx * 0.75))
        S.ell((sx * 0.6, 0.28, -0.35), (0.42, 0.24, 0.72), 'e8432f', k=0.15); S.cap((sx * 0.6, 0.4, 0), (sx * 0.55, 1.0, 0), 0.2, 'e8432f', k=0.15)
    for i, (y, z, r) in enumerate(((4.1, -0.4, 0.32), (4.35, 0.2, 0.42), (4.2, 0.85, 0.36), (3.75, 1.35, 0.28))): S.ell((0, y, z), (0.13, r * 1.35, r), '2c5688', k=0.2, R=rotm(rx=0.5))
    S.ell((0, 3.0, 2.35), (0.16, 0.95, 0.5), 'e8432f', k=0.2, R=rotm(rx=0.55)); S.ell((0, 1.75, 2.35), (0.16, 0.85, 0.5), 'e8432f', k=0.2, R=rotm(rx=-0.55))
    for x, y, z in ((1.3, 3.2, 0.4), (1.25, 2.7, 0.9), (1.35, 2.5, 0.2), (1.1, 3.5, 0.9)):
        for sx in (1, -1): p, n = surface_point(S, (sx * 6, y, z), (-sx, 0, 0)); disc_paint(S, p, n, 0.13, '7fb2e0')
    return S

@reg
def picole():
    S = Sculpt('picole')
    S.rbox((0, 0.75, 0), (0.42, 0.8, 0.16), 0.14, 'e2b983', k=0)
    S.rbox((0, 3.15, 0), (1.35, 1.95, 0.75), 0.7, 'ff4f7b', k=0.05)
    S.paint(lambda P: P[:, 1] - 4.15 - 0.14 * np.sin(P[:, 0] * 3.1 + 1), 'ffb53d', soft=0.05); S.paint(lambda P: P[:, 1] - 2.5 - 0.13 * np.sin(P[:, 0] * 3.4), '45b8ff', soft=0.05); S.paint(lambda P: P[:, 1] - 1.12, 'e2b983')
    for x in (-0.65, 0.65):
        S.carve(lambda P, x=x: smax(d_rbox(P, V(x, 4.2, -0.95), V(0.16, 0.75, 0.3), 0.15), -(P[:, 1] - 4.0), 0.05), 'ff86a4', k=0.12)
    S.carve(lambda P: smin(d_ell(P, V(1.35, 5.05, 0), V(0.65, 0.6, 1.4)), d_ell(P, V(0.75, 5.3, 0), V(0.45, 0.4, 1.4)), 0.05), 'ffd6e2', k=0.06)
    sc = '7a3fd0'; S.torus((0, 2.05, 0), 1.12, 0.32, sc, k=0.08, R=rotm(rz=0.06))
    for k in range(12): a = k / 12 * 2 * np.pi; S.paint(lambda P, q=V(np.cos(a) * 1.3, 2.05, np.sin(a) * 1.0): np.maximum(np.linalg.norm((P - q) * V(1, 0.6, 1), axis=1) - 0.17, np.abs(P[:, 1] - 2.05) - 0.4), 'ffd23f')
    S.cap((0.75, 1.9, -0.95), (0.95, 0.95, -1.05), 0.27, sc, k=0.1); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.2) - 0.09, np.linalg.norm(P - V(0.9, 1.2, -1.05), axis=1) - 0.5), 'ffd23f')
    for sx in (1, -1):
        p, n = Fz(S, -sx * 0.5, 3.6); eye(S, p, n, 0.8, sx=sx, iris='3a8fe0', brow=-0.5)
        S.cap((sx * 1.3, 2.7, -0.1), (sx * 0.95, 2.55, -1.0), 0.2, 'ffa63d', k=0.1)
    p, n = Fz(S, 0, 2.98); R = frame(n)
    S.paint(lambda P: d_rbox(P, p, V(0.36, 0.14, 0.4), 0.1, R), 'ffffff'); stroke(S, [p + R[:, 0] * (-0.33 + 0.082 * i) + R[:, 1] * (0.06 if i % 2 else -0.06) for i in range(9)], 0.028, INK)
    S.add(lambda P: d_cone(P, V(-0.02, 3.25, -0.82), V(-0.02, 2.95, -0.9), 0.1, 0.03), 'c9f0ff', 0.03)
    for sx in (1, -1): p, n = Fz(S, -sx * 0.95, 3.2); blush(S, p, n, 0.4, '8fd0ff')
    return S

@reg
def potefeijao():
    S = Sculpt('potefeijao')
    tub = lambda P: d_rbox(np.stack([P[:, 0] / (0.9 + 0.045 * P[:, 1]), P[:, 1], P[:, 2] / (0.9 + 0.045 * P[:, 1])], 1), V(0, 1.75, 0), V(2.15, 1.5, 1.5), 0.45)
    S.add(tub, 'fdf6ea', 0)
    S.paint(lambda P: np.abs(P[:, 1] - 0.75) - 0.42, '7a4326'); S.paint(lambda P: np.abs(P[:, 1] - 1.45) - 0.3, 'ff8fb0'); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.13) - 0.05 - 0.05 * np.sin(P[:, 0] * 5), -9), 'fdf6ea')
    S.carve(lambda P: d_rbox(P, V(0, 3.3, 0), V(1.8, 0.75, 1.2), 0.3), '2a1512', k=0.05)
    r = np.random.default_rng(4)
    for i in range(46):
        x, z = r.uniform(-1.6, 1.6), r.uniform(-1.05, 1.05); y = 2.95 + 0.25 * (1 - (x / 2) ** 2) + r.uniform(-0.05, 0.1); S.ell((x, y, z), (0.3, 0.19, 0.2), ['5a2416', '6e2d1a', '4a1c12'][i % 3], k=0.02, R=rotm(ry=r.uniform(0, 3), rz=r.uniform(-0.4, 0.4)))
    R = rotm(rx=np.radians(-34), rz=0.07)
    S.rbox((0, 4.45, 0.65), (2.2, 0.17, 1.6), 0.16, 'e8364a', k=0, R=R); S.rbox((0, 4.6, 0.6), (1.5, 0.12, 1.0), 0.1, 'ff6a78', k=0.05, R=R)
    for sx in (1, -1): S.ell((sx * 0.66, 3.42, -1.2), (0.56, 0.54, 0.5), '6e2d1a', k=0.1)
    for sx in (1, -1):  # os dois grãos primeiro, os olhos depois (senão um grão cobre o olho do outro)
        p, n = surface_point(S, V(-sx * 0.66, 3.36, -2.6), (0, 0, 1)); eye(S, p, n, 0.9, sx=sx, iris='ffb52e', look=(0, 0.2), brow=None)
    p, n = Fz(S, 0, 2.25); R2 = frame(n); smile(S, p, n, 0.8, 0.14, 0.06)
    for sx in (1, -1): p, n = Fz(S, -sx * 1.25, 2.4); blush(S, p, n, 0.5)
    S.ell((1.15, 3.55, -0.5), (0.45, 0.16, 0.45), 'e0533a', k=0.03, R=rotm(rz=0.5, rx=0.3)); S.ell((-1.2, 3.6, -0.3), (0.3, 0.1, 0.22), '58b04a', k=0.02, R=rotm(rz=-0.5))
    feet(S, 0.95, -0.5, 0.95, 'e8364a')
    return S

@reg
def mandacaru():
    S = Sculpt('mandacaru'); g = '3fa65a'
    ribs = lambda P, c, r: 0.09 * np.cos(np.arctan2(P[:, 2] - c[1], P[:, 0] - c[0]) * 9)
    S.add(lambda P: d_cap(P, V(0, 1.3, 0), V(0, 4.2, 0), 1.2, 1.12) - ribs(P, (0, 0), 1), g, 0)
    for sx, y0, y1 in ((1, 2.1, 4.3), (-1, 2.7, 4.9)):
        S.cap((sx * 0.9, y0, 0), (sx * 2.1, y0 + 0.15, -0.15), 0.46, g, k=0.25); S.add(lambda P, sx=sx, y0=y0, y1=y1: d_cap(P, V(sx * 2.15, y0 + 0.2, -0.15), V(sx * 2.3, y1, -0.35), 0.5, 0.46) - 0.05 * np.cos(np.arctan2(P[:, 2] + 0.2, P[:, 0] - sx * 2.2) * 7), g, 0.2)
    S.paint(lambda P: np.maximum(np.cos(np.arctan2(P[:, 2], P[:, 0]) * 9) * -1 + 0.72, np.hypot(P[:, 0], P[:, 2]) - 1.45), '74d07a', soft=0.25)
    for k in range(9):
        a = k / 9 * 2 * np.pi
        for y in np.arange(0.7, 5.0, 0.55):
            if np.sin(a) < -0.55 and 2.0 < y < 4.2: continue
            p, n = surface_point(S, (np.cos(a) * 6, y + (k % 2) * 0.25, np.sin(a) * 6), (-np.cos(a), 0, -np.sin(a)))
            if np.hypot(p[0], p[2]) < 1.5:
                RR = frame(n)
                for q in range(3): S.paint(lambda P, p=p, RR=RR @ rotm(rz=q * 1.05): d_rbox(P, p, V(0.14, 0.022, 0.2), 0.01, RR), 'fff8dc')
    for sx in (1, -1): p, n = Fz(S, -sx * 0.52, 3.45); eye(S, p, n, 0.9, sx=sx, iris='ff7aa8', brow=-0.15)
    p, n = Fz(S, 0, 2.72); mouth_open(S, p, n, 0.8, 0.46)
    for sx in (1, -1): p, n = Fz(S, -sx * 0.88, 3.0); blush(S, p, n, 0.42)
    for k in range(7): a = k / 7 * 2 * np.pi; S.ell((np.cos(a) * 0.42, 5.45, np.sin(a) * 0.42), (0.36, 0.13, 0.24), ['ff5fa2', 'ff8fc0'][k % 2], k=0.03, R=rotm(ry=-a, rz=0.5))
    S.ell((0, 5.55, 0), (0.24, 0.2, 0.24), 'ffe14a', k=0.05); S.ell((2.32, 4.85, -0.35), (0.25, 0.18, 0.25), 'ff5fa2', k=0.05)
    p, n = surface_point(S, (1.0, 1.75, -7), (0, 0, 1)); RR = frame(n) @ rotm(rz=0.6); S.paint(lambda P: d_rbox(P, p, V(0.4, 0.13, 0.3), 0.1, RR), 'f3c89a'); S.paint(lambda P: d_rbox(P, p, V(0.13, 0.13, 0.3), 0.02, RR), 'e0a870')
    feet(S, 0.6, -0.55, 1.0, '2c7a42')
    return S

@reg
def sanfona():
    S = Sculpt('sanfona'); red = 'd8263c'; N = 11
    pos = lambda t: V(np.sin((t - 0.5) * 2.3) * 2.35, 1.35 + np.cos((t - 0.5) * 2.3) * 1.75 - 0.35, 0)
    for i in range(N):  # fole em arco
        t = 0.13 + i / (N - 1) * 0.74; c = pos(t); a = (t - 0.5) * 2.3
        S.rbox(tuple(c), (0.1, 1.02 if i % 2 else 0.88, 1.0 if i % 2 else 0.86), 0.09, 'f6e6c8' if i % 2 else '2b2230', k=0.06, R=rotm(rz=-a))
    for sx, t in ((1, 1.0), (-1, 0.0)):
        c = pos(t); a = (t - 0.5) * 2.3; S.rbox(tuple(c), (0.5, 1.25, 1.2), 0.2, red, k=0.03, R=rotm(rz=-a))
        R = rotm(rz=-a); S.rbox(tuple(c + R @ V(0, 0, 0)), (0.2, 1.3, 1.25), 0.15, 'f2c23e', k=0.02, R=R)
    c = pos(0.0); R = rotm(rz=1.15)  # cabeça: bloco da frente vira cara
    S.ell((-1.9, 3.3, -0.3), (1.25, 1.1, 1.2), red, k=0.35)
    fx = lambda x, y: surface_point(S, (-1.9 + x, y, -7), (0, 0, 1))
    for sx in (1, -1):
        p, n = fx(-sx * 0.5, 3.6); eye(S, p, n, 0.85, sx=sx, iris='f2c23e', squash=0.6); RR = frame(n); S.paint(lambda P, p=p, RR=RR: np.maximum(d_ell(P, p + RR[:, 1] * 0.2, V(0.44, 0.24, 0.4), RR), -9), 'a8182c')
    p, n = fx(0, 2.98); RR = frame(n); S.paint(lambda P: d_rbox(P, p, V(0.72, 0.22, 0.6), 0.12, RR), INK); S.paint(lambda P: d_rbox(P, p, V(0.66, 0.16, 0.6), 0.06, RR), 'ffffff')
    for k in range(-3, 4): S.paint(lambda P, k=k: d_rbox(P, p + RR[:, 0] * (k * 0.18), V(0.014, 0.2, 0.6), 0.005, RR), INK)
    for k in (-3, -2, 0, 1, 2): S.paint(lambda P, k=k: d_rbox(P, p + RR[:, 0] * (k * 0.18 + 0.09) + RR[:, 1] * 0.09, V(0.05, 0.09, 0.6), 0.01, RR), INK)
    S.ell((-1.9, 4.35, -0.2), (1.15, 0.2, 1.1), '8a5a30', k=0.04); S.ell((-1.9, 4.6, -0.15), (0.95, 0.5, 0.55), '8a5a30', k=0.12)  # chapéu de couro
    for x in (-0.45, 0, 0.45): p, n = surface_point(S, (-1.9 + x, 4.62, -7), (0, 0, 1)); disc_paint(S, p, n, 0.13, 'f2c23e')
    for y in (1.15, 1.5, 1.85, 2.2): p, n = surface_point(S, (7, y, -0.45), (-1, 0, 0)); disc_paint(S, p, n, 0.15, 'ffffff'); p, n = surface_point(S, (7, y, 0.35), (-1, 0, 0)); disc_paint(S, p, n, 0.15, INK)
    for sx in (1, -1):
        for z in (-0.65, 0.65): S.ell((sx * 2.25, 0.26, z), (0.5, 0.26, 0.42), '5a3a20', k=0.12); S.cap((sx * 2.2, .35, z * .8), (sx * 2.0, 1.1, z * .6), .2, '2b2230', k=.1)
    return S

@reg
def feijoada():
    S = Sculpt('feijoada'); k0 = '3b3338'
    S.ell((0, 1.95, 0), (2.15, 1.65, 2.05), k0, k=0); S.torus((0, 3.05, 0), 1.75, 0.25, '564a52', k=0.12)
    S.carve(lambda P: d_ell(P, V(0, 3.75, 0), V(1.55, 0.95, 1.55)), '3a130c', k=0.05)
    S.ell((0, 2.85, 0), (1.6, 0.35, 1.6), '4a1a10', k=0.02); r = np.random.default_rng(2)
    for i in range(34): a = r.uniform(0, 6.28); q = 1.4 * np.sqrt(r.uniform(0, 1)); S.ell((np.cos(a) * q, 3.15 + r.uniform(0, 0.12), np.sin(a) * q), (0.27, 0.17, 0.18), ['2a100c', '4a1c12', '35140e'][i % 3], k=0.02, R=rotm(ry=r.uniform(0, 3)))
    S.cap((-0.9, 3.35, 0.3), (-0.2, 3.65, 0.75), 0.3, 'c43a2a', k=0.03); S.cap((0.5, 3.35, -0.6), (1.05, 3.5, 0.1), 0.28, 'd9503a', k=0.03); S.rbox((0.1, 3.45, -0.15), (0.38, 0.22, 0.3), 0.1, 'f2b8a0', k=0.02, R=rotm(ry=0.5, rz=0.2))
    S.cyl((1.75, 3.45, -0.55), 0.62, 0.16, 'ff9d2e', rad=0.05, k=0.01, R=rotm(rz=1.25, ry=0.35)); S.paint(lambda P: np.maximum(d_ell(P, V(1.75, 3.45, -0.55), V(0.62, 0.62, 0.62)), 0.5 - np.linalg.norm(P - V(1.75, 3.45, -0.55), axis=1)), 'ffcf6a')
    S.cap((-1.0, 3.3, 0.7), (-2.0, 5.2, 1.1), 0.13, 'b98149', k=0.03); S.ell((-2.05, 5.3, 1.12), (0.2, 0.2, 0.2), 'b98149', k=0.05)
    for sx in (1, -1):
        S.torus((sx * 2.15, 2.35, 0), 0.42, 0.13, '564a52', k=0.06, R=rotm(rx=np.pi / 2)); p, n = Fz(S, -sx * 0.72, 2.25); eye(S, p, n, 0.98, sx=sx, iris='ff7a1a', brow=0.7, ink='120a0e')
        S.paint(lambda P, p=p, R=frame(n): np.maximum(d_ell(P, p, V(0.5, 0.57, 0.3), R), -d_ell(P, p, V(0.43, 0.5, 0.3), R)), 'ff8a2a')
    p, n = Fz(S, 0, 1.35); R = frame(n); S.paint(lambda P: d_rbox(P, p, V(0.75, 0.27, 0.6), 0.2, R), 'ff7a1a'); S.paint(lambda P: d_rbox(P, p, V(0.68, 0.2, 0.6), 0.15, R), 'ffe07a')
    for i in range(5): S.paint(lambda P, i=i: d_cone(P, p + R[:, 0] * (-0.56 + i * 0.28) + R[:, 1] * 0.24, p + R[:, 0] * (-0.56 + i * 0.28) - R[:, 1] * 0.06, 0.14, 0.01), k0)
    for a in (0.6, 2.54, 4.71): S.cap((np.cos(a) * 1.2, 0.8, np.sin(a) * 1.1), (np.cos(a) * 1.45, 0.22, np.sin(a) * 1.35), 0.3, k0, rb=0.24, k=0.15)
    return S

@reg
def boitata():
    S = Sculpt('boitata')
    grad = lambda t: hexc('16b8e8') * (1 - t) + hexc('ff5a1f') * t if t < 0.5 else hexc('ff5a1f') * (2 - 2 * t) * 0.5 + hexc('ff5a1f') * (2 * t - 1) + hexc('ff5a1f') * (1 - t)
    pts = []; n = 60
    for i in range(n):
        t = i / (n - 1); a = t * 2 * np.pi * 2.35 + 2.0
        if t < 0.72: rr = 1.75 - 0.55 * t; y = 0.55 + t * 2.0; pts.append(V(np.cos(a) * rr, y, np.sin(a) * rr + 0.25))
        else: q = (t - 0.72) / 0.28; b = pts[int(0.72 * (n - 1))]; pts.append(b * (1 - q) + V(0, 4.15, -0.55) * q + V(0, 0.35 * np.sin(q * np.pi), 0.75 * np.sin(q * np.pi)))
    cols = ['1899d6', '2fc4ea', 'ffd23f', 'ff9a2a', 'ff5a1f']
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        t = i / (n - 2); f = t * 3.999; j = int(f); c = hexc(cols[j]) * (1 - (f - j)) + hexc(cols[j + 1]) * (f - j); S.cap(a, b, 0.2 + 0.42 * min(1, t * 2.2), c, k=0.05)
    for i in range(4, n - 2, 2):
        a, b = pts[i], pts[i + 1]; o = a - V(0, a[1], 0.25); o = o / (np.linalg.norm(o) + 1e-6); p, nn = surface_point(S, a + o * 1.5 + V(0, 0.15, 0), -o); disc_paint(S, p, nn, 0.12, 'fff3b0')
    S.ell((0, 4.35, -0.95), (1.15, 0.92, 1.2), 'ff5a1f', k=0.3); S.ell((0, 4.0, -1.75), (0.85, 0.5, 0.65), 'ff7a30', k=0.3)
    for sx in (1, -1):
        S.ell((sx * 0.62, 4.85, -1.3), (0.55, 0.55, 0.5), 'ff7a30', k=0.12); p, nn = surface_point(S, (sx * 0.66, 4.9, -7), (0, 0, 1)); R = frame(nn)
        disc_paint(S, p, nn, 0.46, INK); disc_paint(S, p, nn, 0.4, 'fff27a'); S.paint(lambda P, p=p, R=R: d_ell(P, p, V(0.11, 0.33, 0.3), R), INK); disc_paint(S, p + R[:, 0] * 0.15 + R[:, 1] * 0.17, nn, 0.09, 'ffffff')
        p, nn = surface_point(S, (sx * 0.22, 4.12, -7), (0, 0, 1)); disc_paint(S, p, nn, 0.06, INK)
    p, nn = surface_point(S, (0, 3.86, -7), (0, 0, 1)); smile(S, p, nn, 1.1, 0.12, 0.05); S.cap(p + V(0, -0.05, 0.1), p + V(0.1, -0.15, -0.5), 0.05, 'e0263f', k=0.0); S.cap(p + V(0.1, -0.15, -0.5), p + V(0.25, -0.1, -0.75), 0.04, 'e0263f', k=0.01); S.cap(p + V(0.1, -0.15, -0.5), p + V(-0.02, -0.12, -0.78), 0.04, 'e0263f', k=0.01)
    out = {'body': S}; H = Sculpt('boitata__Hair')
    for i, (y, z, h, c) in enumerate(((5.35, -0.9, 0.85, 'ffb52e'), (5.4, -0.3, 1.15, 'ff8a1f'), (4.95, 0.35, 1.0, 'ff5a1f'), (4.3, 0.75, 0.7, 'e8321a'))):
        H.add(lambda P, a=V(0, y - 0.35, z), b=V(0, y + h * 0.8, z + h * 0.55): d_cone(P, a, b, 0.42, 0.06), c, 0.18)
        for sx in (1, -1): H.add(lambda P, a=V(sx * 0.35, y - 0.3, z), b=V(sx * 0.6, y + h * 0.45, z + h * 0.4): d_cone(P, a, b, 0.3, 0.05), c, 0.15)
    out['Hair'] = H; return out

if __name__ == '__main__':
    for nm in sys.argv[1:]:
        r = C[nm](); parts = r if isinstance(r, dict) else {'body': r}; out = {}
        for pn, S in parts.items():
            key = nm if pn == 'body' else nm + '__' + pn; out[key] = S.build('out/' + key, step=float(__import__('os').environ.get('STEP', .035)), tex=int(__import__('os').environ.get('TEX', 1024)))
        json.dump(out, open('out/info_%s.json' % nm, 'w')); print(nm, flush=True)

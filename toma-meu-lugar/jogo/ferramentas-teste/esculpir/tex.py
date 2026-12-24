"""tex.py nome... : desenha o chão de cada região (cor, relevo e brilho), tudo emendando nas bordas.
Saída: <nome>_c.png, <nome>_n.png, <nome>_r.png (1024 px = um ladrilho de uns 22 studs)."""
import sys, numpy as np
from PIL import Image
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter as gf
N = 1024
Y, X = np.mgrid[0:N, 0:N].astype(np.float32)
def hx(h): return np.array([int(h[i:i+2], 16) for i in (0, 2, 4)], np.float32) / 255
def noise(seed, lo, hi, beta=1.0):
    r = np.random.default_rng(seed); f = np.fft.fft2(r.standard_normal((N, N)))
    k = np.hypot(np.fft.fftfreq(N)[:, None], np.fft.fftfreq(N)[None]) * N
    m = np.where((k >= lo) & (k <= hi), 1 / np.maximum(k, 1) ** beta, 0)
    v = np.fft.ifft2(f * m).real; return (v / (v.std() * 2.5)).clip(-1, 1).astype(np.float32)
def sm(x): x = np.clip(x, 0, 1); return x * x * (3 - 2 * x)
def mix(a, b, t): t = np.asarray(t)[..., None]; return a * (1 - t) + b * t
def ramp(t, cols):
    t = np.clip(t, 0, 1) * (len(cols) - 1); i = np.minimum(t.astype(int), len(cols) - 2); c = np.array([hx(x) for x in cols]); return c[i] + (c[i + 1] - c[i]) * (t - i)[..., None]
class T:
    def __init__(s, seed): s.r = np.random.default_rng(seed); s.h = np.zeros((N, N), np.float32); s.c = np.zeros((N, N, 3), np.float32); s.g = np.full((N, N), .9, np.float32); s.seed = seed
    def put(s, n, size, fn, lift=0.0, rough=None, where=None):
        """espalha n carimbos; fn(u,v,r) -> máscara, altura, cor; u,v em [-1,1] já girados"""
        k = 0; t = 0
        while k < n and t < n * 12:
            t += 1
            cx, cy = s.r.integers(0, N, 2)
            if where is not None and not where[cy, cx]: continue
            k += 1
            R = s.r.uniform(*size); m = int(R * 1.05) + 2
            yy, xx = np.mgrid[-m:m + 1, -m:m + 1] / R; a = s.r.uniform(0, 6.283); ca, sa = np.cos(a), np.sin(a)
            u, v = xx * ca + yy * sa, -xx * sa + yy * ca
            M, H, C = fn(u, v, s.r); ix = np.ix_(np.arange(cy - m, cy + m + 1) % N, np.arange(cx - m, cx + m + 1) % N)
            base = s.h[ix]; lvl = np.median(base[M > .5]) if (M > .5).any() else 0
            hh = lvl + lift + H
            # sombra no chão, do lado oposto da luz
            sh = np.roll(np.roll(M, int(R * .1) + 2, 0), int(R * .08) + 1, 1); s.c[ix] *= (1 - .32 * (sh * (1 - M)))[..., None]
            s.c[ix] = mix(s.c[ix], C, M); s.h[ix] = base * (1 - M) + hh * M
            if rough is not None: s.g[ix] = s.g[ix] * (1 - M) + rough * M
    def save(s, name, relief=3.0, ao=1.0, bump=.35):
        h = s.h
        occ = np.clip((gf(h, 9, mode='wrap') - h), -.5, 1); fine = np.clip(gf(h, 3, mode='wrap') - h, -.5, 1)
        c = s.c * np.clip(1 - ao * (occ * .55 + fine * .6), .35, 1.25)[..., None]
        gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)); gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1))
        c *= np.clip(1 - bump * (gx + gy), .72, 1.3)[..., None]
        nx, ny, nz = -gx * relief, gy * relief, np.ones_like(h); L = np.sqrt(nx**2 + ny**2 + 1)
        nm = np.stack([nx / L, ny / L, nz / L], -1) * .5 + .5
        Image.fromarray((c.clip(0, 1) * 255).astype(np.uint8)).save(f'{name}_c.png')
        Image.fromarray((nm * 255).astype(np.uint8)).save(f'{name}_n.png')
        Image.fromarray((s.g.clip(0, 1) * 255).astype(np.uint8)).save(f'{name}_r.png')
        print(name, 'cor media', (c.reshape(-1, 3).mean(0) * 255).astype(int))
def voro(seed, n, jit=1.0, warp=0, sx=1.0):
    r = np.random.default_rng(seed); g = int(np.sqrt(n / sx)); gy = int(g * sx)
    p = np.stack(np.meshgrid(np.arange(g), np.arange(gy), indexing='ij'), -1).reshape(-1, 2).astype(float)
    p[:, 0] += .5 * (p[:, 1] % 2) if gy % 2 == 0 else 0
    p = (p + .5 + r.uniform(-.5, .5, p.shape) * jit) * [N / g, N / gy] % N
    wx, wy = (noise(seed + 1, 2, 12) * warp, noise(seed + 2, 2, 12) * warp) if warp else (0, 0)
    q = np.stack([(X + wx) % N, (Y + wy) % N], -1).reshape(-1, 2) % N; q[q >= N] = 0
    d, i = cKDTree(p, boxsize=N).query(q, k=2, workers=1)
    b = p[i[:, 1]] - p[i[:, 0]]; b -= N * np.round(b / N); e = (d[:, 1]**2 - d[:, 0]**2) / (2 * np.linalg.norm(b, axis=1) + 1e-6)
    return e.reshape(N, N).astype(np.float32), i[:, 0].reshape(N, N), r
# ---- carimbos
def leaf(cols, w=.42, curl=.5):
    def f(u, v, r):
        c = hx(cols[r.integers(len(cols))]) * r.uniform(.8, 1.15); bend = r.uniform(-.25, .25); v = v - bend * (u * u - .4)
        W = w * r.uniform(.75, 1.15) * np.clip(1 - u * u, 0, 1) ** .7 * (1 - .35 * u); e = np.abs(v) / np.maximum(W, 1e-3)
        M = ((e < 1) & (np.abs(u) < .97)).astype(float); M = np.maximum(M, ((np.abs(v) < .03) & (u < -.8) & (u > -1.02)))
        vein = np.exp(-(v / .035) ** 2) + .55 * np.exp(-(((np.abs(v) * 1.1 + u * .75 + 5) % .3 - .15) / .03) ** 2)
        H = .16 * curl * e.clip(0, 1) ** 2 + .1 * np.cos(u * 2) - .06 * vein + .1
        C = c[None, None] * (1 + .16 * (1 - e.clip(0, 1)) - .12 * e.clip(0, 1) ** 4)[..., None]; C = C + (vein * .13)[..., None] * np.array([1, .9, .6]); return M, H, C
    return f
def pebble(cols, sq=.7, h=.3):
    def f(u, v, r):
        c = hx(cols[r.integers(len(cols))]) * r.uniform(.82, 1.15); k = r.uniform(sq, 1); a = np.arctan2(v, u); q = np.hypot(u, v / k) * (1 + .09 * np.sin(3 * a + r.uniform(0, 6)) + .05 * np.sin(5 * a + r.uniform(0, 6)))
        M = sm((1 - q) * 9 / 1.2); H = h * np.sqrt(np.clip(1 - q * q, 0, 1)); return M, H, c[None, None] * (.84 + .3 * np.sqrt(np.clip(1 - q * q, 0, 1)))[..., None]
    return f
def straw(cols, w=.045, h=.12):
    def f(u, v, r):
        c = hx(cols[r.integers(len(cols))]) * r.uniform(.8, 1.15); v = v - r.uniform(-.3, .3) * u * u; W = w * (1 - .5 * np.abs(u)); e = np.abs(v) / W
        M = np.clip((1.3 - e) * 3, 0, 1) * (np.abs(u) < 1); return M, h * np.sqrt(np.clip(1 - e * e, 0, 1)), c[None, None] * (1.08 - .3 * e.clip(0, 1))[..., None]
    return f
def blade(cols, h=.35):
    def f(u, v, r):
        c = hx(cols[r.integers(len(cols))]) * r.uniform(.85, 1.12); v = v - r.uniform(-.5, .5) * (u + 1) ** 2 * .25; W = .1 * np.clip(1 - u, 0, 2) ** .7 * .8; e = np.abs(v) / np.maximum(W, 1e-3)
        M = np.clip((1.2 - e) * 4, 0, 1) * (np.abs(u) < .98); t = (u + 1) / 2; return M, h * t + .05 * (1 - e.clip(0, 1)), c[None, None] * (.55 + .6 * t + .12 * (e < .25))[..., None]
    return f
def clover(u, v, r):
    M = np.zeros_like(u); C = np.ones(u.shape + (3,)) * hx('5f9a45') * r.uniform(.9, 1.15)
    for k in range(3):
        a = k * 2.094; x = u * np.cos(a) + v * np.sin(a) - .48; y = -u * np.sin(a) + v * np.cos(a); q = np.hypot(x, y) / .46; q = np.maximum(q, 1.25 - 4 * np.hypot(x - .46, y)); m = np.clip((1 - q) * 8, 0, 1); M = np.maximum(M, m); C = mix(C, hx('b8d890'), m * np.exp(-((np.hypot(x + .35, y) - .45) / .09) ** 2) * .8)
    return M, .28 * M, C
def flower(pet, eye):
    def f(u, v, r):
        q = np.hypot(u, v); a = np.arctan2(v, u); R = .55 + .42 * np.abs(np.cos(2.5 * a)); M = np.clip((R - q) * 9, 0, 1); C = np.ones(u.shape + (3,)) * hx(pet) * (.8 + .25 * q)[..., None]; e = np.clip((.26 - q) * 12, 0, 1); return M, .3 * M + .12 * e, mix(C, hx(eye), e)
    return f
def bean(cols):
    def f(u, v, r):
        c = hx(cols[r.integers(len(cols))]); y = v + .22 * (1 - u * u); q = np.hypot(u * 1.02, y / .6); s_ = np.sqrt(np.clip(1 - q * q, 0, 1)); M = np.clip((1 - q) * 9, 0, 1)
        C = c[None, None] * (.75 + .5 * s_)[..., None]; C = C + (np.exp(-(((u + .25) / .3) ** 2 + ((y + .2) / .12) ** 2)) * .45)[..., None]; C = mix(C, hx('e8dcc0'), np.exp(-((u / .16) ** 2 + ((v - .3) / .07) ** 2)) * .9); return M, .5 * s_, C
    return f
def shell(u, v, r):
    a = np.arctan2(v, u + .9); q = np.hypot(u + .9, v); M = np.clip((1.75 - q) * 8, 0, 1) * (np.abs(a) < .55); rid = np.cos(a * 26); c = hx(['f4e2d2', 'f0c8b8', 'e8d8e8'][r.integers(3)]); return M, .25 * M * (1.1 - q * .4) + .05 * rid * M, c[None, None] * (.92 + .1 * rid - .12 * np.sin(q * 9))[..., None]
def lichen(cols):
    def f(u, v, r):
        a = np.arctan2(v, u); p = r.uniform(0, 6, 5); q = np.hypot(u, v) * (1.12 + .1 * np.sin(2 * a + p[0]) + .07 * np.sin(3 * a + p[1]) + .045 * np.sin(8 * a + p[2]) + .035 * np.sin(13 * a + p[3]) + .025 * np.sin(21 * a + p[4])); M = np.clip((1 - q) * 8, 0, 1) * (.9 - .55 * np.exp(-((q - .45) / .16) ** 2) * r.uniform(0, 1)); return M, .08 * np.clip(1 - np.abs(q - .8) * 4, 0, 1) * M, np.ones(u.shape + (3,)) * hx(cols[r.integers(len(cols))]) * (.86 + .24 * q)[..., None]
    return f
P = {}
def tex(f): P[f.__name__] = f; return f
DIRT = ['8a6240', 'a5794f', 'b98d60', 'c79e70']
def dirt(s, cols, seed):
    b = noise(seed, 2, 30, 1.2); d = noise(seed + 1, 20, 300, .8); s.h = b * .35 + d * .14; s.c = ramp(.5 + b * .34 + d * .22, cols)
@tex
def estrada():
    s = T(3); dirt(s, ['9a6e48', 'b4875a', 'c99c6c', 'd9b184'], 10); e, i, r = voro(4, 90, 1, 30); k = sm(1 - e / 3.2) * (noise(77, 1, 5) > -.1); s.h -= k * .22; s.c *= (1 - .28 * k)[..., None]
    s.put(420, (4, 9), pebble(['b9a48c', 'a08a74', 'd8c4a4', '8d7a68'])); s.put(70, (12, 26), pebble(['b8a288', '9d8a78', 'cbb494'], h=.45)); s.put(60, (16, 30), straw(['d9bd78', 'c0a058'])); s.put(14, (16, 24), leaf(['b8763a', '8a9a48']))
    s.save('estrada', 5)
@tex
def pedra_feira():
    s = T(5); e, i, r = voro(6, 224, .42, 10, 1.0); n = i.max() + 1; tone = ramp(r.uniform(0, 1, n), ['8e8078', 'a89484', 'bfa68e', '9c8c90', 'b59a84']); up = r.uniform(-.12, .12, n); g = noise(8, 30, 400, .7)
    top = sm(e / 11); s.h = top * (.75 + up[i]) + g * .07 * top + noise(9, 6, 30) * .06; s.c = tone[i] * (1 + .16 * g + .1 * noise(9, 6, 30))[..., None]; grout = mix(np.ones((N, N, 3)) * hx('8a6c50'), hx('6d7a44'), sm(noise(12, 3, 12) * 1.6)); s.c = mix(grout * (1 + .2 * g)[..., None], s.c, sm((e - 3) / 5)); s.g = .85 - .28 * top
    s.put(26, (12, 24), leaf(['6fa03c', '87b548', 'b8763a'], .5)); s.put(60, (3, 5), pebble(['e04a3c', 'f0b428', '3c8cc8', 'e878a8', 'f4f0e0'], h=.05)); s.put(26, (12, 20), straw(['e0c070', 'd8b050'])); s.save('pedra_feira', 6)
@tex
def terreirao():
    s = T(7); dirt(s, ['b48c54', 'c9a266', 'dab87c', 'e6c990'], 20); e, i, r = voro(8, 60, 1, 46); k = sm(1 - e / 4) * sm(noise(14, 1, 5) * 2 + .5); s.h -= k * .3; s.c *= (1 - .32 * k)[..., None]
    mask = noise(15, 2, 7) > .18; s.put(1500, (14, 30), blade(['b9b04e', 'd0bc62', '9aa844', 'c8a24e'], .25), where=mask); s.put(240, (3, 8), pebble(['c8ae88', 'a98c68', 'e0cca4'])); s.put(110, (12, 26), straw(['f0d890', 'dcbc6c'])); s.put(26, (5, 8), flower('fff4d8', 'e8a020'), where=mask); s.save('terreirao', 5)
@tex
def gramado():
    s = T(9); s.c = ramp(.5 + noise(21, 2, 20) * .5, ['50782e', '5e8c36', '70a044']); s.h = noise(22, 2, 30) * .2
    s.put(5200, (16, 34), blade(['6e9c40', '84b04c', '94bc56', '5e8c38', 'a6c862'])); s.put(150, (11, 17), clover, where=noise(23, 2, 6) > .1); s.put(1200, (14, 26), blade(['86bc4c', 'a0cc60', '6aa040'])); s.put(34, (7, 10), flower('fffaf0', 'f0b820')); s.put(16, (6, 9), flower('f4c8e0', 'c05890')); s.put(16, (14, 22), leaf(['a8803c', 'c89a48'])); s.save('gramado', 2.6)
@tex
def folhico():
    s = T(11); dirt(s, ['5a4430', '6c543c', '7c644a'], 30)
    # raízes finas correndo por baixo das folhas
    e, i, r = voro(31, 14, 1, 120); k = np.exp(-(e / 9) ** 2); s.h += k * .9; s.c = mix(s.c, hx('7a5c40') * (1 + .25 * noise(32, 40, 200))[..., None], sm(k * 1.6))
    s.put(900, (26, 46), leaf(['6b4426', '7d5230', '5a3c24', '8c6034'], .4, 1.2), .02); s.put(620, (24, 44), leaf(['a8642c', 'c07c34', '8f5a30', 'b89048', '7c6a30'], .42, 1.4), .04); s.put(110, (22, 36), leaf(['6f8c38', '88a044', 'c8a83c', 'b0482c'], .45, 1.2), .05); s.put(90, (24, 50), straw(['6a5038', '8a6c4c'], .05, .2)); s.put(60, (5, 9), pebble(['8a5a34', '6a4428'], h=.4)); s.save('folhico', 3)
@tex
def lama():
    s = T(13); b = noise(40, 2, 16, 1.3); d = noise(41, 20, 160, 1); s.h = b * .6 + d * .1; s.c = ramp(.5 + b * .5 + d * .1, ['4a3626', '604834', '7a5e44', '8c7052']); wet = sm((-.12 - b) * 7); s.g = .78 - .64 * wet; s.h = np.maximum(s.h, -.16); s.c = mix(s.c, hx('5c6a62') * (1 + .5 * noise(43, 1, 8))[..., None], wet * .75)
    e, i, r = voro(42, 150, 1, 24); k = sm(1 - e / 3.5) * (1 - wet); s.h -= k * .35; s.c *= (1 - .3 * k)[..., None]; s.put(80, (18, 36), straw(['8a7c4a', '6c6838', 'a89860'])); s.put(50, (5, 12), pebble(['94806a', '6e6054'])); s.put(22, (20, 32), leaf(['7c6a34', '5c5a2c', '94602c'])); s.save('lama', 5)
@tex
def praia():
    s = T(15); w = noise(50, 2, 8) * 60; p = np.sin((Y + w) * 2 * np.pi * 22 / N + .8 * noise(51, 4, 14)); g = noise(52, 120, 500, .2); s.h = (p * .5 + .5) ** 1.6 * .45 + g * .05; s.c = ramp(.5 + p * .22 + g * .2 + noise(53, 2, 10) * .2, ['c8a472', 'dcbc88', 'ecd2a2', 'f6e2ba'])
    s.put(46, (8, 15), shell); s.put(160, (3, 7), pebble(['b09a84', 'e8dcd0', '8c7c70', 'd09c78'])); s.put(18, (16, 30), straw(['9c7c54', 'b89468'])); s.save('praia', 4)
@tex
def ardosia():
    s = T(17); w = noise(60, 2, 9) * 70 + noise(61, 8, 40) * 12; lay = ((Y + w) * 15 / N) % 1; k = np.floor((Y + w) * 15 / N) % 15; tone = np.random.default_rng(1).uniform(-1, 1, 15)[k.astype(int)]; d = noise(62, 20, 300, .8); s.h = lay ** 3 * .9 + d * .12 + tone * .1; s.c = ramp(.5 + tone * .25 + d * .22 + .15 * lay, ['5d5868', '736c80', '8c8496', 'a89fae']); e, i, r = voro(63, 26, 1, 50); c = sm(1 - e / 4); s.h -= c * .5; s.c *= (1 - .4 * c)[..., None]
    s.put(60, (12, 44), lichen(['e0a83c', 'd8d4a8', 'c8dca0', 'e88c3c'])); s.put(420, (6, 13), blade(['8a9c4c', 'a8b058'], .2), where=c > .1); s.save('ardosia', 5)
@tex
def pedra_musgo():
    s = T(19); e, i, r = voro(70, 30, 1, 60); n = i.max() + 1; d = noise(71, 12, 300, .9); b = noise(72, 2, 10); s.h = sm(e / 34) * .9 + d * .16; s.c = ramp(np.clip(.5 + d * .25 + r.uniform(-.2, .2, n)[i] + b * .1, 0, 1), ['6c6258', '857a6c', '9c9080', 'b4a894']); m = sm((noise(73, 3, 14) + .55 - e / 40) * 2.2); s.c = mix(s.c, ramp(.5 + d * .5, ['4a6a28', '648838', '86a848']), m); s.h += m * (.22 + .16 * noise(74, 60, 400, .3)); s.put(40, (10, 26), lichen(['d8d4b0', 'c0c89c', 'e0b050'])); s.save('pedra_musgo', 4)
@tex
def neve():
    s = T(21); b = noise(80, 1, 7, 1.4); w = noise(81, 5, 26, 1.2); g = noise(82, 200, 510, 0); wx = noise(83, 2, 7) * 90
    rip = np.sin((Y + wx) * 6.283 * 13 / N + 1.4 * noise(84, 3, 12)); drift = sm(noise(85, 1, 6) * 2.2 + .5); s.h = b * .7 + w * .12 + (rip * .5 + .5) ** 2 * .34 * drift + g * .025; s.c = ramp(.58 + b * .26 + w * .1 + rip * .2 * drift, ['a4c0e4', 'cadff4', 'e8f3fd', 'ffffff']); s.g = .7 - .4 * (g > .82)
    # rastro de passarinho atravessando
    for k in range(17):
        cx, cy = (90 + k * 58) % N, (330 + int(60 * np.sin(k * .5)) + (14 if k % 2 else -14)) % N
        for aa in (-.6, 0, .6, 3.14):
            for t in range(4, 15 if aa < 3 else 9):
                yy, xx = int(cy + np.sin(aa) * t) % N, int(cx + np.cos(aa) * t) % N; s.h[yy-1:yy+2, xx-1:xx+2] -= .12; s.c[yy-1:yy+2, xx-1:xx+2] *= np.array([.9, .95, .99], np.float32)
    s.c = np.minimum(1, s.c + (g > .86)[..., None] * .12); s.put(40, (4, 9), pebble(['f4faff', 'dcecfa'], h=.4)); s.put(16, (16, 30), straw(['8a7460', 'a48c74'], .03, .1)); s.put(9, (14, 20), leaf(['b06a38', '7a8c58'])); s.save('neve', 5, .7)
@tex
def geleira():
    s = T(23); e, i, r = voro(90, 40, 1, 30); n = i.max() + 1; t = r.uniform(0, 1, n)[i]; ang = r.uniform(0, 6.28, n)[i]; tilt = r.uniform(.1, .5, n)[i]; loc = (np.cos(ang) * np.sin(X / N * 6.283 * 3) + np.sin(ang) * np.sin(Y / N * 6.283 * 3)) * tilt; s.h = loc + sm(e / 10) * .5; s.c = ramp(np.clip(t * .5 + loc * .5 + .3, 0, 1), ['8cc0de', 'a8d4ea', 'c4e6f4', 'e2f4fc']); k = sm(1 - e / 3); s.c = mix(s.c, hx('f4fcff'), k * .85); d = noise(91, 6, 40); s.c = mix(s.c, hx('f0faff'), sm(d * 1.5 - .5) * .7); s.g = .28 + .4 * sm(d * 1.5 - .5); s.save('geleira', 5)
@tex
def gelo():
    s = T(25); b = noise(95, 1, 8, 1.2); s.c = ramp(.5 + b * .5, ['5fb4dc', '86cdea', 'aee2f4']); s.g[:] = .12
    for sd, n, w, a in ((96, 7, 3.2, .95), (97, 26, 1.8, .6), (98, 90, 1.1, .3)):
        e, i, r = voro(sd, n, 1, 70); k = np.exp(-(e / w) ** 2) * sm(noise(sd + 9, 1, 6) * 1.5 + .8); s.c = mix(s.c, hx('f8feff'), k * a); s.c = mix(s.c, hx('d8f2fc'), np.exp(-(e / (w * 7)) ** 2) * .22 * a); s.h -= k * .25; s.g += k * .5
    s.put(130, (3, 10), lambda u, v, r: (np.clip((1 - np.hypot(u, v)) * 5, 0, 1) * (.25 + .6 * (np.hypot(u, v) > .7)), 0 * u, np.ones(u.shape + (3,)) * hx('eefaff'))); s.save('gelo', 4, .3)
@tex
def crosta():
    s = T(27); b = noise(100, 2, 14, 1.1); d = noise(101, 20, 300, .8); s.h = b * .4 + d * .2; s.c = ramp(.5 + b * .35 + d * .25, ['644438', '7e5848', '966c58', 'aa8068']); e, i, r = voro(102, 36, 1, 50); k = sm(1 - e / 5); s.h -= k * .6; s.c = mix(s.c, hx('d8602c'), k * sm(noise(103, 1, 6) * 2) * .8); s.c *= (1 - .2 * k)[..., None]
    s.put(130, (15, 23), bean(['2c1a1c', '3a2222', '241618']), -.12, .3); s.put(26, (15, 22), bean(['8a3424', 'a04830']), -.1, .3); s.put(20, (34, 54), leaf(['6c7c3c', '8a8c48', '7c6c38'], .3)); s.put(36, (7, 13), pebble(['e8d8c0', 'f0e4d0'], h=.3)); s.save('crosta', 5)
@tex
def caldo():
    s = T(29); e, i, r = voro(110, 44, 1, 50); d = noise(111, 10, 200, .9); hot = sm(1 - e / 20); s.h = sm((e - 6) / 20) * .8 + d * .16; s.c = mix(ramp(.5 + d * .5, ['4a2018', '6c2e20', '8c4028']), ramp(hot + noise(112, 4, 20) * .15, ['b83818', 'f06820', 'ffb038', 'fff0a0']), sm(hot * 1.5)); s.g = .8 - .5 * hot
    s.put(50, (14, 20), bean(['34181a', '4a2020']), .05, .25); s.save('caldo', 4, .5)
def xilo(name, bg, ink, seed, dens):
    s = T(seed); f = noise(seed + 1, 1, 5, 1.2); w = f * 150; q = ((Y + w) * 34 / N) % 1; th = .24 + .2 * noise(seed + 2, 3, 18); line = sm((th - np.abs(q - .5)) * 14); cut = sm((noise(seed + 3, 8, 50, .6) + .35) * 5); zone = sm(noise(seed + 4, 1, 6) * 3 + dens); L = line * cut * zone; g = noise(seed + 5, 60, 500, .3)
    s.c = mix(ramp(.5 + g * .3 + f * .3, bg), hx(ink) * (1 + .15 * g)[..., None], L * .82); s.h = -L * .5 + g * .06 + f * .3
    e, i, r = voro(seed + 6, 12, 1, 60); k = sm(1 - e / 4.5) * sm(noise(seed + 7, 1, 5) * 2 + .4); s.c = mix(s.c, hx(ink), k * .85); s.h -= k * .4; return s
@tex
def cordel():
    s = xilo('cordel', ['94623e', 'ae7a50', 'c69468'], '6e4830', 31, -.25); s.put(260, (4, 11), pebble(['d8b88c', '8a6044', 'c08a5c', 'a87c58'])); s.put(70, (16, 34), straw(['c8a868', 'a88850'])); s.put(20, (14, 24), leaf(['a88048', '8c7440'])); s.save('cordel', 5)
@tex
def cordel_claro():
    s = xilo('cordel_claro', ['c8a272', 'd6b486', 'e4c89c'], '9c7650', 41, -.1); s.put(200, (4, 10), pebble(['b48c64', '9c7450', 'e8d0a8'])); s.put(50, (16, 32), straw(['d8bc80', 'b89860'])); s.save('cordel_claro', 5)
@tex
def roca():
    s = T(43); w = noise(120, 2, 9) * 36; p = np.sin((Y + w) * 2 * np.pi * 7 / N); d = noise(121, 14, 200, .8); s.h = p * .55 + d * .24; s.c = ramp(.5 + p * .2 + d * .3, ['4c3220', '684628', '845c38', '9c7248']); s.put(700, (5, 14), pebble(['6a4a2e', '7c5836', '583c24'], h=.35)); s.put(330, (26, 58), straw(['e0c478', 'c8a858', 'f0dc98', 'b89048'])); s.put(56, (36, 62), leaf(['d0b868', 'b8a050', '9caa50'], .14)); s.put(60, (5, 7), pebble(['f8c428', 'f0a820', 'ffd850'], h=.35)); s.put(260, (12, 22), blade(['78a040', '94b850'], .3), where=p > .75); s.save('roca', 4)
@tex
def terra():
    s = T(45); dirt(s, ['6c4a30', '86603e', 'a0774e'], 130); s.put(400, (5, 13), pebble(['7a5a3c', '94704a', 'b89a78'])); s.put(40, (20, 40), straw(['a88c60', '8c7048'])); s.save('terra', 5)
if __name__ == '__main__':
    for n in sys.argv[1:] or P: P[n]()

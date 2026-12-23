# Ovos da Mata, da Serra, do Milharal e os cinco de evento (noite, luar, chuva, temporal, raio).
# Uso: python3 ovos2.py [nomes]   -> out/ovo_<nome>.glb
from ovos import *
import ovos
N2 = {}
def egg2(f): N2[f.__name__] = f; ovos.E[f.__name__] = f; return f
def vor(n, seed, warp=.08, fr=5):
    r = np.random.default_rng(seed); th, ph = spread(n, seed * .37); th = np.clip(th + r.normal(0, .09, n), .02, 3.12); ph += r.normal(0, .16, n)
    X = P + np.stack([noise(fr, s, 3) for s in (1, 2, 3)], -1) * warp; d, i = cKDTree(surf(th, ph)).query(X.reshape(-1, 3), k=2)
    return (d[:, 1] - d[:, 0]).reshape(H, W), i[:, 0].reshape(H, W), d[:, 0].reshape(H, W), r
def disc(c, h, t, p, s, col, up=0, sx=1, ed=None, k=1.0):
    x, y, d = local(t, p); q = np.hypot(x / sx, y); m = (1 - sst(s * .9, s * 1.04, q)) * (d < s * 2.2 + .3)
    if ed is not None: c = mix(c, hx(ed), (1 - sst(s * 1.06, s * 1.22, q)) * (d < s * 2.2 + .3) * k)
    return mix(c, hx(col), m * k), h + up * np.sqrt(np.clip(1 - (q / s) ** 2, 0, 1)) * (d < s * 2.2 + .3)
@egg2
def musgo():  # casca de árvore com musgo, cogumelo-orelha e dois olhinhos no escuro do oco
    b = noise(3, 2) * .5 + PH * 9; r1 = abs(np.sin(b + noise(5, 9) * 2.2)); c = mix(solid('4a3020'), hx('8a6440'), sst(.15, .8, r1)); c = mix(c, hx('b08a5c'), sst(.86, 1, r1) * .7); h = .07 * sst(.1, .7, r1) + noise(14, 4) * .012
    m = sst(-.12, .32, noise(2.2, 21) + (Y - 1.9) * .34); fz = noise(26, 5, 3); c = mix(c, mix(solid('2f6b2c'), hx('86c24a'), sst(-.5, .8, fz)), m); h = h * (1 - m * .7) + m * (.09 + fz * .02)
    r = np.random.default_rng(3)
    for k in range(34):  # florzinha do musgo
        t, p = r.uniform(.25, 1.2), r.uniform(0, 6.28); c, h = disc(c, h, t, p, r.uniform(.025, .05), r.choice(['fff3c0', 'ffd0e2', 'ffe06a']), .02)
    for t, p, s in ((1.75, 1.15 * np.pi, .3), (1.98, 1.27 * np.pi, .22), (1.6, .42 * np.pi, .27), (1.86, .33 * np.pi, .2), (2.1, .8 * np.pi, .24)):
        x, y, d = local(t, p); q = np.hypot(x, y * 1.9); ok = (d < .7) & (y > -.18 * s); m = (1 - sst(s * .93, s, q)) * ok; rr = (q / s * 4) % 1; c = mix(c, mix(solid('e0843a'), hx('ffd9a0'), sst(.35, .6, rr)), m); c = mix(c, hx('fff1d8'), m * sst(s * .84, s * .92, q)); h += .17 * m * (1 - (q / s) ** 2 * .4)
    x, y, d = local(1.72, 1.5 * np.pi); q = np.hypot(x / .4, y / .5); ok = d < .95; c = mix(c, hx('6a4428'), (1 - sst(1.1, 1.3, q)) * ok); h += .1 * np.exp(-((q - 1.15) / .16) ** 2) * ok; c = mix(c, hx('140c0a'), (1 - sst(.94, 1.0, q)) * ok); h = np.where((q < 1) & ok, h * .2 - .06, h)
    for sx in (-1, 1): c, h = disc(c, h, 1.70, (1.5 + sx * .045) * np.pi, .105, 'ffe45a', .05, .8); c, h = disc(c, h, 1.70, (1.5 + sx * .042) * np.pi, .045, '140c0a', .01, .6)
    return c, h
@egg2
def cristal():  # pedra de serra rachada: por dentro, ametista acesa
    g, i, d0, r = vor(46, 8, .05, 4); base = np.array([hx(k) for k in ('6f6880', '7e7690', '5c5670', '8d869c')])[r.integers(0, 4, 46)][i]; c = base * (.9 + noise(11, 3)[..., None] * .16); lit = r.uniform(0, 1, 46) > .52; L = lit[i]
    fac = np.array([hx(k) for k in ('8a3df0', 'b46bff', '6a2bd0', 'd79bff', '5ad4ff')])[r.integers(0, 5, 46)][i]; X = noise(7, 12, 2); c = np.where(L[..., None], fac * (.75 + .5 * sst(.0, .5, g))[..., None], c); c = mix(c, hx('ffffff'), L * sst(.72, .95, abs(np.sin(X * 9))) * .35)
    c = mix(c, hx('ffb8ff') * .5 + .5, L * sst(.05, .01, g)); c = mix(c, hx('2b2438'), (~L) * sst(.06, .0, g)); h = np.where(L, .17 * sst(.0, .22, g), .07 * sst(0, .1, g) + noise(12, 5) * .012); li = (~L) * sst(.25, .5, noise(3.2, 33)); c = mix(c, hx('c9d38a'), li * .8); return c, h
@egg2
def palha():  # embrulhado em palha de milho, amarrado com barbante, milho aparecendo no meio
    n = 9; a = PH / (2 * np.pi) * n + noise(1.5, 3) * .12; j = np.floor(a); f = (a - j) * 2 - 1; op = sst(.46, .62, abs(np.angle(np.exp(1j * (PH - 1.5 * np.pi)))) - (.2 * np.sin(np.clip((Y - .55) / 2.3, 0, 1) * np.pi)) + .34)
    st = abs(np.sin(f * 17 + noise(6, 8))); c = mix(solid('d9b872'), hx('f6e6b4'), st * .8); c = mix(c, hx('8fae4a'), sst(1.2, .1, Y) * .75); c = mix(c, hx('a47a3a'), sst(.86, 1, abs(f)) * .8); h = .1 * np.sqrt(np.clip(1 - f ** 2, 0, 1)) + .015 * st
    ky = Y / .19; row = np.floor(ky); kx = PH / (2 * np.pi) * 34 + (row % 2) * .5; e = np.hypot(((kx % 1) * 2 - 1), (ky % 1) * 2 - 1); k = 1 - sst(.75, 1, e); hh = np.sin(np.floor(kx) * 12.9 + row * 78.2) * .5 + .5; gr = mix(solid('ffb81c'), hx('ffe45e'), hh); gr = mix(gr, hx('d84a3a'), (hh > .9) * 1.); gr = mix(gr * .62, gr, k); gr = mix(gr, hx('fffbe0'), (1 - sst(.2, .34, np.hypot((kx % 1) * 2 - .7, (ky % 1) * 2 - 1.3))) * .8)
    c = mix(gr, c, op); h = (.11 * k - .03) * (1 - op) + h * op
    for y0 in (1.0, 2.38):
        tw = np.sin(PH * 46 + (Y - y0) * 60); m = 1 - sst(.055, .07, abs(Y - y0 + .02 * np.sin(PH * 3))); c = mix(c, mix(solid('8a5a2c'), hx('d6a25c'), sst(-.4, .6, tw)), m); h = np.maximum(h, m * (.17 + .02 * tw))
    return c, h
@egg2
def lampiao():  # vidro de lampião com vaga-lume dentro e grade de arame
    y = (Y - 1.55) / 1.5; c = mix(solid('ffe58a'), hx('ff9a1e'), sst(.05, .95, abs(y))); c = mix(c, hx('3a1c4a'), sst(.72, 1.1, abs(y))); h = np.zeros(P.shape[:2]); r = np.random.default_rng(6)
    for k in range(15):
        t, p = r.uniform(.75, 2.3), r.uniform(0, 6.28); x, yy, d = local(t, p); g = np.exp(-(d / .2) ** 2); c = mix(c, hx('f4ff9a'), g * .95); c = mix(c, hx('ffffff'), np.exp(-(d / .07) ** 2)); b = (np.hypot((x + .0) / .032, (yy - .085) / .06) < 1); c = np.where(b[..., None] & (d < .3)[..., None], hx('2b1838'), c)
    q = PH * 7 / (2 * np.pi); w1 = abs((q + Y * .5) % 1 - .5) * 2; w2 = abs((q - Y * .5) % 1 - .5) * 2; m = np.maximum(sst(.9, .95, w1), sst(.9, .95, w2)) * sst(3.2, 2.9, Y) * sst(.25, .45, Y); c = mix(c, hx('5b4a3e'), m); c = mix(c, hx('c8b49a'), np.maximum(sst(.965, .985, w1), sst(.965, .985, w2)) * sst(3.2, 2.9, Y) * sst(.25, .45, Y)); h += .085 * m
    for a0, a1 in ((2.86, 3.5), (-1, .42)):
        m = sst(a0 - .03, a0 + .02, Y) * (1 - sst(a1 - .02, a1 + .03, Y)); c = mix(c, mix(solid('2c6a62'), hx('6fc4ae'), sst(-.6, .9, np.sin(PH * 24))), m); c = mix(c, hx('b65a2a'), m * sst(.25, .6, noise(5, 7)) * .8); h = np.where(m > .5, .1 + .012 * np.sin(PH * 24), h)
    return c, h
@egg2
def luar():  # lua de queijo coalho: buraco, casca tostada e marca de grelha
    c = mix(solid('fff4cf'), hx('ffe2a0'), sst(-.4, .8, noise(2, 4))); h = noise(6, 7) * .015; r = np.random.default_rng(12); th, ph = spread(40, 1.1)
    for t, p in zip(th + r.normal(0, .12, 40), ph + r.normal(0, .25, 40)):
        s = r.choice([.08, .13, .2, .27], p=[.35, .3, .22, .13]); x, y, d = local(np.clip(t, .1, 3), p); q = np.hypot(x, y) / s; ok = d < s * 2 + .2; c = mix(c, hx('fffdf0'), (1 - sst(1.05, 1.3, q)) * ok); c = mix(c, hx('dba85a'), (1 - sst(.86, 1.0, q)) * ok); c = mix(c, hx('b9803a'), (1 - sst(.3, 1, np.hypot(x / s + .25, y / s - .3))) * ok * (q < .95)); h += ok * (.05 * np.exp(-((q - 1.1) / .2) ** 2) - .12 * s / .2 * np.clip(1 - q ** 2, 0, 1))
    u_ = Y * .94 + P[..., 0] * .34; g = abs((u_ / .52) % 1 - .5) * 2; m = sst(.8, .92, g) * sst(-.5, .1, noise(4, 9)); c = mix(c, hx('8a4a1c'), m * .85); c = mix(c, hx('4a2410'), m * sst(.93, 1, g) * .7); h -= .035 * m; return c, h
@egg2
def poca():  # poça de chuva: aneis de pingo, reflexo do céu e um barquinho de papel
    c = mix(solid('1f74c8'), hx('9ce4ff'), sst(.2, 3.2, Y)); c = mix(c, hx('eafaff'), sst(.35, .7, noise(1.6, 5)) * sst(1.2, 2.6, Y) * .7); h = np.zeros(P.shape[:2]); r = np.random.default_rng(9); th, ph = spread(17, .6)
    for t, p in zip(th + r.normal(0, .1, 17), ph + r.normal(0, .2, 17)):
        s = r.uniform(.34, .62); x, y, d = local(np.clip(t, .2, 2.95), p); q = np.hypot(x, y * 1.15); w = np.cos(q / s * 6.283 * 2.5) * np.exp(-(q / s * 1.25) ** 2) * (d < 1.2); c = mix(c, hx('ffffff'), sst(.25, .7, w) * .85); c = mix(c, hx('0f4c94'), sst(.2, .6, -w) * .6); h += .075 * w
    x, y, d = local(1.5, 1.5 * np.pi); ok = d < 1; hull = (abs(x) < .44 - (-.02 - y) * .8) & (y < -.02) & (y > -.24); sail = (y > -.05) & (y < .36) & (abs(x) < (.36 - y) * .62); edge = lambda m: gaussian_filter(m.astype(float), 1.2)
    for m, col in ((hull, 'ff5a4a'), (sail & (x > 0), 'fff8ea'), (sail & (x <= 0), 'ffd9d0')):
        m = m & ok; big = gaussian_filter(m.astype(float), 7) > .12; c = np.where((big & ok)[..., None], hx('16304f'), c) if col == 'ff5a4a' else c
    for m, col in ((hull, 'ff5a4a'), (sail & (x > 0), 'fff8ea'), (sail & (x <= 0), 'ffc9bd')): c = mix(c, hx(col), edge(m & ok))
    h = h * (1 - edge((hull | sail) & ok)) + .1 * gaussian_filter(((hull | sail) & ok).astype(float), 4); return c, h
@egg2
def temporal():  # nuvem carregada em gomos, chuva escorrendo embaixo
    r = np.random.default_rng(4); th, ph = spread(42, .2); th = np.clip(th + r.normal(0, .12, 42), .05, 3.05); ph += r.normal(0, .2, 42); s = r.uniform(.42, .72, 42); q = surf(th, ph); d = np.stack([np.linalg.norm(P - k, axis=-1) / z for k, z in zip(q, s)], -1); b = np.sqrt(np.clip(1 - d ** 2, 0, 1)); bm = b.max(-1); up = sst(.9, 1.5, Y + noise(2.4, 3) * .3)
    c = mix(solid('48507c'), hx('b9c4ec'), sst(.2, .95, bm)); c = mix(c, hx('f4f6ff'), sst(.7, 1, bm) * sst(1.6, 3, Y)); c = mix(c, hx('2c3058'), sst(.5, .1, bm)); lo = mix(solid('243a8a'), hx('4f8df0'), sst(0, 1.3, Y)); ln = abs((PH / (2 * np.pi) * 26 + Y * .7) % 1 - .5) * 2; dash = ((Y * 2.3 + np.sin(np.floor(PH / (2 * np.pi) * 26 + Y * .7) * 7.1) * 3) % 1); dr = sst(.72, .86, ln) * sst(.0, .1, dash) * sst(.75, .6, dash); lo = mix(lo, hx('d6f0ff'), dr); c = mix(lo, c, up); h = (.24 * bm) * up + .05 * dr * (1 - up); return c, h
@egg2
def raio():  # ovo queimado de raio: carvão azul com relâmpago correndo na casca
    g, i, d0, r = vor(90, 15, .06, 6); c = solid('1a1c34') * (.75 + .6 * r.uniform(0, 1, 90)[i])[..., None]; c = mix(c, hx('4a4f86'), sst(.12, .3, g) * .5); h = .05 * sst(0, .12, g); glow = np.zeros(P.shape[:2]); core = glow.copy()
    def seg(t0, p0, t1, p1, w):
        nonlocal glow, core
        a, b = surf(np.float64(t0), np.float64(p0)), surf(np.float64(t1), np.float64(p1)); ab = b - a; u_ = np.clip(((P - a) @ ab) / (ab @ ab), 0, 1); d = np.linalg.norm(P - a - u_[..., None] * ab, axis=-1); glow = np.maximum(glow, np.exp(-(d / (w * 2.6)) ** 2)); core = np.maximum(core, 1 - sst(w * .8, w, d))
    def bolt(t, p, n, w, dp, lv=0):
        for k in range(n):
            t1 = t + r.uniform(.16, .28); p1 = p + (dp if k % 2 else -dp) * r.uniform(.8, 1.4); seg(t, p, t1, p1, w); 
            if lv < 1 and k in (1, 3, 5): bolt(t1, p1, 3, w * .6, -dp * .8, 1)
            t, p = t1, p1
            if t > 2.9: break
    for p0 in (1.5 * np.pi, .82 * np.pi, .2 * np.pi): bolt(.12, p0, 11, .06, .2)
    c = mix(c, hx('2f7dff'), glow * .8); c = mix(c, hx('8fe6ff'), sst(.5, .95, glow)); c = mix(c, hx('fffbd0'), core); return c, h * (1 - glow) + .11 * core + .03 * glow
@egg2
def arcoiris():  # tinta de arco-íris escorrendo em espiral sobre nuvem de algodão, com estrela saltada
    cores = np.array([hx(k) for k in ('ee3f4e', 'fb8a30', 'ffd83e', '5cc85e', '42b4f0', '5a68dc', 'ae5ad0')])
    u = Y / 3.4; w = (PH / (2 * np.pi) + u * 1.55 + noise(2.2, 3) * .035) % 1; t = w * 7; i = np.floor(t).astype(int) % 7; f = t % 1
    c = cores[i]; ed = np.minimum(f, 1 - f); c = mix(c, c * .55, sst(.12, .02, ed)); c = mix(c, hx('ffffff'), sst(.16, .3, f) * sst(.44, .3, f) * .5); h = .1 * np.sqrt(np.clip(1 - (2 * f - 1) ** 2, 0, 1)) + .008 * np.sin(f * 40 + noise(6, 2) * 3)
    # nuvem embaixo, com a tinta pingando por cima
    r = np.random.default_rng(12); n = 30; th = np.pi - r.uniform(.05, 1.12, n); ph = np.arange(n) * 2.4; s = r.uniform(.36, .6, n); q = surf(th, ph); d = np.stack([np.linalg.norm(P - k, axis=-1) / z for k, z in zip(q, s)], -1); bm = np.sqrt(np.clip(1 - d ** 2, 0, 1)).max(-1)
    borda = 1.0 + .34 * np.abs(np.sin(PH * 3.5 + noise(1.5, 7))) ** 3 * -1 + noise(3, 8) * .08; lo = sst(.05, -.05, Y - borda); nv = mix(solid('b8c8ee'), hx('ffffff'), sst(.15, .8, bm)); nv = mix(nv, hx('ffd6ea'), sst(.5, .0, Y) * .35)
    c = mix(c, nv, lo); h = h * (1 - lo) + (.2 * bm) * lo; h += .07 * np.exp(-((Y - borda - .05) / .07) ** 2) * (1 - lo)
    for t0, p0, sz in ((1.0, 1.42 * np.pi, .3), (.62, .95 * np.pi, .2), (1.32, .6 * np.pi, .24), (.8, .12 * np.pi, .26), (1.5, 1.78 * np.pi, .19)):
        x, y, dd = local(t0, p0); a = np.arctan2(x, y); rr = np.hypot(x, y); k = 5; m_ = np.cos(np.pi / k) / np.cos((a % (2 * np.pi / k)) - np.pi / k); lim = sz * (.52 + .48 * (1 - np.abs(((a / (2 * np.pi / k)) % 1) * 2 - 1)) * -1 + .48); ok = dd < sz * 2
        m = (1 - sst(lim * .92, lim, rr)) * ok; o = (1 - sst(lim * 1.12, lim * 1.22, rr)) * ok; c = mix(c, hx('b06a10'), o); c = mix(c, mix(solid('ffd23a'), hx('fff8c8'), sst(lim * .7, 0, rr)), m); h = np.where(o > .5, np.maximum(h, .13), h); h = np.maximum(h, (.13 + .1 * np.clip(1 - rr / np.maximum(lim, 1e-3), 0, 1)) * m)
    return c, h
if __name__ == '__main__':
    for n in (sys.argv[1:] or N2): build(n)

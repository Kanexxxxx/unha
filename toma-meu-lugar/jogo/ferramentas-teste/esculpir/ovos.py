# Ovos do Soco no Ninho: malha com relevo + pintura calculada ponto a ponto em cima da casca.
# Uso: python3 ovos.py [nomes]   -> out/ovo_<nome>.glb, out/info_ovo_<nome>.json
import numpy as np, json, sys, trimesh, colorsys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter
def blur(h, s): return gaussian_filter(h.astype(np.float32), s, mode=('nearest', 'wrap'))
W, H = 1024, 1024
NU, NV = 72, 54
rng = np.random.default_rng(7)
def hx(h): return np.array([int(h[i:i+2], 16) for i in (0, 2, 4)], float) / 255
def surf(th, ph):  # casca lisa, base em y=0
    R = 1.36 * np.sin(th) * (1 - 0.17 * np.cos(th)); y = 1.72 + 1.72 * np.cos(th)
    return np.stack([R * np.cos(ph), y, R * np.sin(ph)], -1)
def nrm(th, ph):
    e = 1e-3; a = surf(th + e, ph) - surf(th - e, ph)
    ph2 = ph; t = np.stack([-np.sin(ph2), 0 * ph2, np.cos(ph2)], -1); n = np.cross(a, t); n = -n / np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9)
    c = np.array([0, 1.72, 0]); s = np.sign(((surf(th, ph) - c) * n).sum(-1, keepdims=True)); return n * np.where(s == 0, 1, s)
u = (np.arange(W) + .5) / W; v = (np.arange(H) + .5) / H
PH, TH = np.meshgrid(u * 2 * np.pi, v * np.pi)
P = surf(TH, PH); Rr = np.hypot(P[..., 0], P[..., 2]); Y = P[..., 1]
def sst(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def noise(freq, seed=0, octv=4):
    r = np.random.default_rng(seed); out = np.zeros(P.shape[:2]); amp = 1; tot = 0
    for o in range(octv):
        for _ in range(5):
            k = r.normal(size=3); k *= freq * 2 ** o / np.linalg.norm(k) * r.uniform(.7, 1.3); out += amp * np.sin(P @ k + r.uniform(0, 6.28)) / 5
        tot += amp; amp *= .5
    return out / tot * 1.6
def mix(c, col, m): return c * (1 - m[..., None]) + np.asarray(col) * m[..., None]
def solid(h): return np.broadcast_to(hx(h), P.shape).copy()
def local(th, ph):  # coordenadas x,y no plano tangente ao ponto (e distância)
    c = surf(np.float64(th), np.float64(ph)); n = nrm(np.array(th), np.array(ph)); x = np.array([-np.sin(ph), 0, np.cos(ph)]); yv = np.cross(x, n); yv *= np.sign(yv[1] + 1e-9)
    d = P - c; return -(d @ x), d @ yv, np.linalg.norm(d, axis=-1)
def spread(n, seed=0, relax=12):  # pontos bem espalhados na casca
    i = np.arange(n) + .5; th = np.arccos(1 - 2 * i / n); ph = np.pi * (1 + 5 ** .5) * i + seed
    return th, ph % (2 * np.pi)
FT = '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
E = {}
def egg(f): E[f.__name__] = f; return f
@egg
def comum():
    c = solid('e2b184'); c = mix(c, hx('f3d6b0'), sst(2.0, 3.4, Y) * .7); c = mix(c, hx('c98a5a'), sst(1.2, 0, Y) * .6); c += (noise(4, 1)[..., None]) * .03
    h = noise(9, 3) * .006; th, ph = spread(230, .3); r = rng; NN = [noise(14, k, 1) for k in range(3)]
    for t, p in zip(th + r.normal(0, .08, 230), ph + r.normal(0, .2, 230)):
        x, y, d = local(t, p); s = r.choice([.02, .035, .05, .09], p=[.45, .3, .18, .07]); m = 1 - sst(s * .75, s * 1.1, np.hypot(x * r.uniform(.8, 1.2), y) + NN[int(p * 99) % 3] * s * .35); c = mix(c, hx(r.choice(['8a5230', 'a8683e', '6e3d22'])), m * r.uniform(.5, .95))
    # carimbo de granja, como o ovo de verdade
    im = Image.new('L', (420, 230), 0); dr = ImageDraw.Draw(im); dr.ellipse((8, 8, 412, 222), outline=255, width=10); dr.text((210, 84), 'D. CHICA', font=ImageFont.truetype(FT, 62), fill=255, anchor='mm'); dr.text((210, 148), 'BOTOU HOJE', font=ImageFont.truetype(FT, 38), fill=255, anchor='mm'); im = im.rotate(9, resample=3)
    st = np.asarray(im, float) / 255
    for p in (1.5 * np.pi, .5 * np.pi):
        x, y, d = local(1.62, p); s = 1.35; ix = ((x / s + .5) * 419); iy = ((.5 - y / (s * .55)) * 229); ok = (d < 1.1) & (ix >= 0) & (ix < 419) & (iy >= 0) & (iy < 229); m = np.zeros(P.shape[:2]); m[ok] = st[iy[ok].astype(int), ix[ok].astype(int)]; m *= .62 + .3 * np.clip(noise(20, 8), -1, 1); c = mix(c, hx('b8322c'), np.clip(m, 0, 1))
    return c, h
def bands(nb, y0=.02, y1=3.42):
    b = (Y - y0) / (y1 - y0) * nb; i = np.clip(np.floor(b), 0, nb - 1); return i.astype(int), (b - i) * 2 - 1
@egg
def raro():  # azulejo português, com um caquinho faltando
    arc = np.cumsum(np.r_[0, np.linalg.norm(np.diff(surf(v * np.pi, 0 * v), axis=0), axis=1)]); arc /= arc[-1]; nb = 9
    b = np.interp(TH, v * np.pi, arc) * nb; i = np.clip(np.floor(b), 0, nb - 1).astype(int); ly = (b - i) * 2 - 1
    mid = np.interp((np.arange(nb) + .5) / nb, arc, v * np.pi); per = 2 * np.pi * 1.36 * np.sin(mid) * (1 - .17 * np.cos(mid)); nt = np.maximum(4, np.round(per / (5.3 / nb))).astype(int)
    a = PH / (2 * np.pi) * nt[i]; j = np.floor(a).astype(int); lx = (a - j) * 2 - 1
    c = solid('f4f6f4'); blue, deep, yel = hx('2360b8'), hx('123a86'), hx('f0b429'); r = np.hypot(lx, ly); rc = np.hypot(1 - abs(lx), 1 - abs(ly)); an = np.arctan2(ly, lx)
    c = mix(c, blue, 1 - sst(.03, .07, abs(rc - .62))); c = mix(c, hx('7fb0ea'), 1 - sst(.4, .45, rc)); c = mix(c, deep, 1 - sst(.2, .24, rc)); c = mix(c, yel, 1 - sst(.09, .13, rc))
    pet = .52 * abs(np.cos(2 * an)) ** .6 + .1; c = mix(c, deep, 1 - sst(-.03, .03, r - pet)); c = mix(c, hx('5d97e0'), 1 - sst(-.03, .03, r - pet * .68)); c = mix(c, yel, 1 - sst(.12, .16, r))
    sd = (i * 37 + j * 91) % 13 / 13; c *= (.94 + .08 * sd)[..., None]
    g = np.maximum(abs(lx), abs(ly)); gr = sst(.93, .97, g); c = mix(c, hx('c9c2b2'), gr); h = -.035 * gr + .012 * (1 - g ** 4) + .008 * sd
    for bi, bj in ((3, 2), (5, 7)):
        m = ((i == bi) & (j == bj) & (lx + ly * .6 + noise(9, 2) * .3 > -.2)).astype(float); c = mix(c, hx('b5643c') + noise(20, 4)[..., None] * .05, m); h = h - m * .05
    return c, h
@egg
def epico():  # chita: tecido florido de festa
    c = solid('d81e5b'); c += (np.sin(PH * 260) * np.sin(TH * 260) * .02)[..., None]; h = np.zeros(P.shape[:2])
    th, ph = spread(34, 1.1); cols = [('ffd23f', 'e85d04'), ('ffffff', 'ffd23f'), ('3f8efc', 'ffffff'), ('ff8fb1', '9d174d'), ('ffa62b', 'ffffff')]
    for k, (t, p) in enumerate(zip(th, ph)):  # folhas primeiro
        x, y, d = local(t, p); an = np.arctan2(y, x)
        for q in range(3):
            a0 = q * 2.1 + k; xx = x * np.cos(a0) + y * np.sin(a0) - .36; yy = -x * np.sin(a0) + y * np.cos(a0); m = (1 - sst(.9, 1.0, np.hypot(xx / .24, yy / (.1 * (1.15 - xx * 1.6)).clip(.03)))) * (d < .9); c = mix(c, hx(['1f9d55', '2dc26b', '0f7a43'][q]), m); c = mix(c, hx('0b5c32'), m * (1 - sst(.008, .02, abs(yy)))); h = np.maximum(h, m * .012)
    for k, (t, p) in enumerate(zip(th, ph)):
        x, y, d = local(t, p); an = np.arctan2(y, x) + k; r = np.hypot(x, y); s = [.34, .27, .3][k % 3]; a, b = cols[k % 5]
        pet = s * (.72 + .28 * abs(np.cos(an * 2.5))); m = (1 - sst(-.012, .012, r - pet)) * (d < .8); e = m * sst(-.05, 0, r - pet + .025)
        c = mix(c, hx(a), m); c = mix(c, hx(a) * .62, np.clip(e, 0, 1) * .8); c = mix(c, hx(b), m * (1 - sst(.0, .03, r - pet * .6)) * (.35 + .65 * (np.cos(an * 15) > .2))); c = mix(c, hx(b), m * (1 - sst(s * .24, s * .3, r))); c = mix(c, hx('5b1a0a'), m * (1 - sst(s * .1, s * .15, r))); h = np.maximum(h, m * (.03 + .02 * (1 - r / s)))
    return c, h
@egg
def lendario():  # talha barroca dourada com medalhões azuis
    c = solid('e8b02e'); h = np.zeros(P.shape[:2]); n = 8; lon = (PH / (2 * np.pi) * n); j = np.floor(lon); lx = (lon - j) * 2 - 1; ax = lx * np.pi / n * Rr
    for y0, sgn in ((.62, 1), (2.72, -1)):  # volutas
        for sx in (-1, 1):
            x = ax * sx - .22; y = (Y - y0) * sgn; r = np.hypot(x, y) + 1e-6; a = np.arctan2(y, x); sp = (np.log(r / .05) / .32 - a) / (2 * np.pi); f = abs((sp % 1) - .5) * 2; m = sst(.25, .75, f) * (1 - sst(.24, .34, r)); h += m * .1
    for y0 in (1.12, 2.22): h += .09 * (1 - sst(.03, .07, abs(Y - y0))) + .05 * (1 - sst(.02, .05, np.hypot(((PH * 24 / np.pi) % 2 - 1) * np.pi / 24 * Rr, Y - y0 - .11 * np.sign(y0 - 1.67))))
    d = np.hypot(ax / .3, (Y - 1.67) / .4); med = 1 - sst(.86, .92, d); rim = 1 - sst(.06, .14, abs(d - 1)); h += rim * .11 + med * .02
    lv = sst(0, 1, 1 - abs(np.sin(PH * n)) ) * sst(2.95, 3.4, Y); h += lv * .08; ha = np.clip(h / .12, 0, 1)
    c = mix(hx('c98518') * np.ones(P.shape), hx('ffcf4a'), sst(0, .6, ha)); c = mix(c, hx('8a4f0c'), sst(.0, -.02, h - blur(h, 14)) * .75); c = mix(c, hx('fff0ae'), sst(.75, 1.1, ha) * .8)
    c = mix(c, hx('1f4fa3'), med); an = np.arctan2(Y - 1.67, ax); r2 = np.hypot(ax, (Y - 1.67)); fl = .2 * abs(np.cos(an * 3)) ** .7 + .03; c = mix(c, hx('fdf6e3'), med * (1 - sst(-.01, .015, r2 - fl))); g = 1 - sst(.05, .07, r2); c = mix(c, hx('e0263f'), g); h += g * .04
    return c, h
@egg
def mitico():  # enrolado em fitinhas coloridas
    turns = 11; q = (TH / np.pi) * turns + PH / (2 * np.pi); i = np.floor(q).astype(int); f = q - i
    pal = ['e63946', 'ffd23f', '2a9df4', '2ec4b6', 'ff7ab6', 'ff8c1a', '7b4fe0', 'fdfdfb', '35b04a']; cc = np.array([hx(x) for x in pal]); c = cc[i % 9].copy()
    im = Image.new('L', (1500, 64), 0); ImageDraw.Draw(im).text((750, 32), 'LEMBRANÇA DO QUINTAL DA DONA CHICA', font=ImageFont.truetype(FT, 50), fill=255, anchor='mm'); t = np.asarray(im, float) / 255
    ln = (-PH / (2 * np.pi) + i * .37) % 1; tx = (ln * 1500).astype(int) % 1500; ty = np.clip((f - .28) / .44 * 63, 0, 63).astype(int); ok = (f > .28) & (f < .72); tm = np.where(ok, t[ty, tx], 0); dark = np.isin(i % 9, [1, 7]); c = np.where((tm * .9)[..., None] > .4, np.where(dark[..., None], hx('1f2a4d'), 1.0), c)
    c = c * (.7 + .3 * sst(0, .22, f) * (1 - .35 * sst(.9, 1, f)))[..., None]; h = .05 * sst(0, .08, f) * (1 - .4 * f) + noise(3, 4) * .015
    c += (np.sin(PH * 300) * .015)[..., None]; return c, h
@egg
def melancia():
    a = PH * 9 + noise(2.2, 5) * 1.5 + np.sin(Y * 9) * .35; s = np.sin(a) + noise(8, 6) * .5; c = solid('8fd14f'); c = mix(c, hx('1c6b34'), sst(-.1, .12, s)); c = mix(c, hx('0e4a24'), sst(.7, 1.1, s) * .6); h = noise(3, 2) * .012
    for p in (1.5 * np.pi, .42 * np.pi):  # talho mostrando a polpa
        x, y, d = local(1.5, p); tri = np.maximum(-y - .42, np.maximum(y * .5 + x * .87 - .4, y * .5 - x * .87 - .4)); near = d < 1.1; m = (1 - sst(-.01, .01, tri)) * near; c = mix(c, hx('eaf7c8'), m); m2 = (1 - sst(-.01, .015, tri + .09)) * near; c = mix(c, hx('ff4d5a'), m2); c = mix(c, hx('ff8088'), m2 * np.clip(noise(12, 9), 0, 1) * .5); h -= m * .1 + m2 * .04
        for sx, sy in ((0, -.1), (-.18, .02), (.19, .03), (-.1, .22), (.11, .24), (-.29, .2), (.3, .22), (0, .38)):
            e = np.hypot((x - sx) / .035, (y + sy) / .06); c = mix(c, hx('2a1512'), (1 - sst(.8, 1.1, e)) * m2)
    return c, h, 'talo'
def phyllo(n):
    th, ph = spread(n); q = surf(th, ph); t = cKDTree(q); d, i = t.query(P.reshape(-1, 3), k=2); return d[:, 0].reshape(H, W), d[:, 1].reshape(H, W), i[:, 0].reshape(H, W), q
@egg
def abacaxi():
    n1 = (PH / (2 * np.pi) * 13 + Y * 2.6); n2 = (PH / (2 * np.pi) * 13 - Y * 2.6); a = n1 - np.floor(n1) - .5; b = n2 - np.floor(n2) - .5; r = np.maximum(abs(a), abs(b)) * 2; h = .17 * (1 - r ** 2.2); e = np.hypot(a, b)
    c = mix(solid('c9741a'), hx('ffc62e'), sst(1.0, .55, r)); c = mix(c, hx('ffe27a'), sst(.55, .2, r) * .6); c = mix(c, hx('7a4313'), 1 - sst(.07, .1, e)); c = mix(c, hx('6d8f2b'), sst(.8, 0, Y) * .55 * sst(.3, .9, r)); h += .05 * (1 - sst(.04, .09, e)); k = sst(3.42, 3.1, Y) * sst(.0, .3, Y); return c, h * k, 'coroa'
@egg
def marajoara():
    c = solid('efe0c0') + noise(6, 1)[..., None] * .03; red, blk = hx('b0401f'), hx('2b1a14'); h = np.zeros(P.shape[:2])
    def band(y0, y1, f):
        nonlocal c, h
        m = ((Y >= y0) & (Y < y1)).astype(float); t = (Y - y0) / (y1 - y0); k, col = f(t); c = mix(c, col, k * m); h = h - .035 * k * m
    def meander(n, inv=False):
        def f(t):
            x = (PH / (2 * np.pi) * n) % 1; X = np.floor(x * 8); T = np.floor(t * 7); pat = np.array([[1,1,1,1,1,1,1,0],[1,0,0,0,0,0,1,0],[1,0,1,1,1,0,1,0],[1,0,1,0,1,0,1,0],[1,0,1,0,0,0,1,0],[1,0,1,1,1,1,1,0],[1,0,0,0,0,0,0,0]]); k = pat[np.clip(T, 0, 6).astype(int), np.clip(X, 0, 7).astype(int)].astype(float); return k, blk
        return f
    def tri(n, col): return lambda t: ((abs(((PH / (2 * np.pi) * n) % 1) - .5) * 2 < t).astype(float), col)
    def line(col): return lambda t: (np.ones_like(t), col)
    band(0, .28, line(red)); band(.36, .66, tri(14, blk)); band(.72, .8, line(red)); band(.9, 1.5, meander(8)); band(1.6, 1.68, line(red)); band(1.76, 2.06, tri(16, red)); band(2.14, 2.22, line(blk)); band(2.32, 2.82, meander(7)); band(2.92, 3.0, line(red)); band(3.06, 3.26, tri(9, blk)); band(3.32, 3.5, line(red))
    return c, h
@egg
def pirarucu():
    nb = 13; b = TH / np.pi * nb; best = np.full(P.shape[:2], -1.0); c = solid('3f5a50'); h = np.zeros(P.shape[:2]); nt = 15
    for k in range(int(nb) + 2, -1, -1):  # de baixo para cima: a de cima cobre
        lx = ((PH / (2 * np.pi) * nt + .5 * (k % 2)) % 1) * 2 - 1; ly = b - k; d = np.hypot(lx, (ly) / 1.25) ; m = (ly > -.6) & (d < 1); t = np.clip(k / nb, 0, 1); base = hx('5f8576') * (1 - t) + hx('d6e4c4') * t * .55 + hx('8fb39a') * t * .45; col = np.broadcast_to(base, P.shape); red = sst(.15, .7, np.full(1, t)); edge = sst(.66, .9, d); cc = mix(col, hx('f02f45') * red + hx('2f5a4b') * (1 - red), edge); cc = mix(cc, hx('eef8e2'), (1 - sst(.0, .35, np.hypot(lx + .25, ly - .25))) * .45); c = np.where(m[..., None], cc, c); h = np.where(m, .05 + .06 * np.clip(ly, 0, 1.25) - .0 * d, h)
    return c, h
@egg
def gelo():
    r = np.random.default_rng(3); th, ph = spread(46); th = np.clip(th + r.normal(0, .13, 46), .05, 3.1); ph = ph + r.normal(0, .25, 46); q = surf(th, ph); t = cKDTree(q); d, i = t.query(P.reshape(-1, 3), k=2); d0 = d[:, 0].reshape(H, W); d1 = d[:, 1].reshape(H, W); i = i[:, 0].reshape(H, W)
    tone = r.uniform(0, 1, 46)[i]; c = mix(solid('62b8e8'), hx('d9f4ff'), tone * .75); e = sst(.07, 0, d1 - d0); c = mix(c, hx('ffffff'), e * .85); shadow = np.zeros(P.shape[:2])
    for p in (1.5 * np.pi, .5 * np.pi):  # vulto dormindo dentro do gelo
        x, y, dd = local(1.65, p); m = 1 - sst(.55, .85, np.hypot(x / .85, (y + .05) / .95) + .0); shadow = np.maximum(shadow, m * (dd < 1.4))
        for sx in (-1, 1): ee = np.hypot((x - sx * .26) / .15, (y - .12 + abs(x - sx * .26) * .5) / .035); shadow = np.where((ee < 1) & (dd < 1), -.8, shadow)
    c = mix(c, hx('1f5f9c'), np.clip(shadow, 0, 1) * .55); c = mix(c, hx('eafaff'), np.clip(-shadow, 0, 1)); fr = sst(2.35, 2.75, Y + noise(6, 5) * .35); c = mix(c, hx('fbffff'), fr); nq = nrm(th, ph); off = ((q[i] - P) * nq[i]).sum(-1); h = np.clip(off, -.14, .1) * .9 * (1 - fr) + fr * .07
    return c, h
@egg
def sorvete():
    c = solid('d9964a'); a = (PH / (2 * np.pi) * 14 + Y * 3) % 1; b = (PH / (2 * np.pi) * 14 - Y * 3) % 1; g = np.minimum(np.minimum(a, 1 - a), np.minimum(b, 1 - b)); c = mix(c, hx('a8662a'), 1 - sst(.05, .12, g)); h = -.03 * (1 - sst(.03, .12, g))
    def drip(y0, n, amp, seed):
        r = np.random.default_rng(seed); s = np.zeros(P.shape[:2])
        for k in range(n):
            p0 = (k + r.uniform(-.2, .2)) / n * 2 * np.pi; dx = np.angle(np.exp(1j * (PH - p0))) * n / 2.6; s = np.maximum(s, np.exp(-dx ** 4 * 3) * r.uniform(.35, 1) * amp)
        return Y - (y0 - s)
    for y0, n, amp, col, seed in ((1.35, 11, .55, 'ffd9e3', 1), (1.35, 11, .52, 'ff8fab', 1), (2.05, 10, .5, 'fff3d6', 2), (2.72, 9, .55, '6b3a22', 3)):
        d = drip(y0, n, amp, seed); m = sst(-.015, .015, d); c = mix(c, hx(col), m); c = mix(c, np.minimum(1, hx(col) * 1.25 + .08), m * (1 - sst(.02, .12, abs(d - .1))) * .5); h = h * (1 - m) + m * (.07 + .05 * (1 - sst(0, .2, d)) + (y0 - 1.3) * .03)
    th, ph = spread(120, 2); pal = ['ff3b6b', 'ffd23f', '3fc1ff', '58d66b', 'ffffff', 'ff9b2f']
    for k, (t, p) in enumerate(zip(th, ph)):
        if t > .95: continue
        x, y, d = local(t, p); an = k * 1.7; xx = x * np.cos(an) + y * np.sin(an); yy = -x * np.sin(an) + y * np.cos(an); m = 1 - sst(.02, .032, np.hypot(np.maximum(abs(xx) - .065, 0), yy)); c = mix(c, hx(pal[k % 6]), m); h += m * .03
    return c, h
@egg
def cordel():
    im = Image.new('L', (2048, 1024), 0); d = ImageDraw.Draw(im)
    def Z(cx, cy, pts, f=255): d.polygon([(cx + x, cy + y) for x, y in pts], fill=f)
    for bx in (0, 1024):
        cx, cy = bx + 270, 420; d.ellipse((cx - 105, cy - 105, cx + 105, cy + 105), fill=255)  # sol com cara
        for k in range(16):
            a = k / 16 * 6.283; r1 = 190 if k % 2 else 160; d.polygon([(cx + np.cos(a - .1) * 118, cy + np.sin(a - .1) * 118), (cx + np.cos(a) * r1, cy + np.sin(a) * r1), (cx + np.cos(a + .1) * 118, cy + np.sin(a + .1) * 118)], fill=255)
        for sx in (-1, 1): d.ellipse((cx + sx * 42 - 20, cy - 34, cx + sx * 42 + 20, cy + 6), fill=0); d.ellipse((cx + sx * 42 - 8, cy - 22, cx + sx * 42 + 8, cy - 6), fill=255); d.line((cx + sx * 20, cy - 58, cx + sx * 66, cy - 50), fill=0, width=9)
        d.polygon([(cx - 10, cy), (cx + 10, cy), (cx + 16, cy + 34), (cx - 16, cy + 34)], fill=0); d.arc((cx - 48, cy + 8, cx + 48, cy + 74), 20, 160, fill=0, width=10)
        mx, my = bx + 560, 690  # mandacaru
        for x0, y0, y1, w in ((0, -330, 60, 34), (-88, -230, -110, 24), (88, -270, -150, 24)): d.rounded_rectangle((mx + x0 - w, my + y0, mx + x0 + w, my + y1), 30, fill=255); [d.line((mx + x0 + q, my + y0 + 24, mx + x0 + q, my + y1 - 10), fill=0, width=5) for q in (-w // 2, 0, w // 2)]
        d.rounded_rectangle((mx - 90, my - 140, mx, my - 100), 18, fill=255); d.rounded_rectangle((mx, my - 180, mx + 90, my - 140), 18, fill=255)
        px, py = bx + 830, 430  # asa-branca
        Z(px, py, [(-120, -10), (-60, -50), (30, -45), (70, -20), (110, -14), (70, 6), (40, 40), (-40, 45)]); Z(px, py, [(-50, -30), (-20, -150), (20, -130), (30, -35)]); Z(px, py, [(-110, -5), (-190, -50), (-180, 0), (-195, 40)]); d.ellipse((px + 48, py - 26, px + 62, py - 12), fill=0); [d.line((px - 30 + q * 14, py - 118 + q * 10, px - 18 + q * 12, py - 40), fill=0, width=5) for q in range(4)]; [d.arc((px - 60 + q * 30, py - 25, px - 30 + q * 30, py + 15), 30, 170, fill=0, width=5) for q in range(3)]
        for q in range(7): x0 = bx + q * 150 + 20; d.polygon([(x0, 800), (x0 + 65, 742), (x0 + 130, 800)], fill=255); d.polygon([(x0 + 35, 800), (x0 + 65, 772), (x0 + 95, 800)], fill=0)
        for q in range(12): x0 = bx + q * 85.3; d.polygon([(x0 + 6, 232), (x0 + 80, 232), (x0 + 43, 180)], fill=255)
    for y0, y1 in ((136, 160), (244, 258), (812, 828), (842, 1024), (0, 120)): d.rectangle((0, y0, 2048, y1), fill=255)
    for k in range(40): a = k * 51.2; d.line((a, 850, a + 22, 1010), fill=0, width=7); d.line((a, 20, a + 22, 112), fill=0, width=7)
    k = np.asarray(im.resize((W, H), 1), float) / 255; k = sst(.35, .6, k + noise(26, 3, 2) * .16); c = solid('f0dfb8') + noise(5, 2)[..., None] * .03; c = mix(c, hx('1d1712'), k); red = (np.hypot(((PH / np.pi) % 1 - .264) * 3.1, (TH / np.pi - .41) * 3) < .32); c = np.where((red & (k < .5))[..., None], hx('e0482e'), c); return c, .028 * k
@egg
def cacto():
    n = 11; a = np.cos(PH * n); r = sst(-1, 1, a); tp = sst(3.42, 2.6, Y) * sst(0, .5, Y); h = .2 * r * tp; c = mix(solid('1f7a4a'), hx('7fd06a'), r); c = mix(c, hx('b6e88a'), sst(.85, 1, r) * .6)
    j = np.round(PH / (2 * np.pi) * n) / n * 2 * np.pi; ax = np.angle(np.exp(1j * (PH - j))) * np.maximum(Rr, .05); yy = ((Y + (np.round(PH / (2 * np.pi) * n) % 2) * .16) / .32) % 1 * .32 - .16; d = np.hypot(ax, yy); an = np.arctan2(yy, ax); sp = 1 - sst(.0, .02, d - .1 * (abs(np.cos(an * 4)) > .93)); c = mix(c, hx('fff8dc'), np.maximum(sp * (d < .13), 1 - sst(.025, .035, d)) * tp); return c, h, 'flor'
@egg
def brasa():
    r = np.random.default_rng(5); th, ph = spread(60); th = np.clip(th + r.normal(0, .1, 60), .02, 3.12); ph += r.normal(0, .2, 60); q = surf(th, ph); X = P + np.stack([noise(5, s, 3) for s in (1, 2, 3)], -1) * .09; d, i = cKDTree(q).query(X.reshape(-1, 3), k=2); g = (d[:, 1] - d[:, 0]).reshape(H, W); i = i[:, 0].reshape(H, W)
    c = solid('2a2326') * (.8 + .5 * r.uniform(0, 1, 60)[i])[..., None] + noise(12, 6)[..., None] * .03; e = sst(.13, .02, g); c = mix(c, hx('b5230c'), sst(.2, .05, g)); c = mix(c, hx('ff7a12'), e); c = mix(c, hx('ffe98a'), sst(.045, .0, g)); hot = sst(1.3, 0, Y); c = mix(c, hx('ff5a10'), hot * .35 * (1 - e)); return c, .09 * sst(.02, .16, g) + .03 * r.uniform(0, 1, 60)[i]
@egg
def boitata():  # cobra de fogo enrolada no ovo, olhos de farol
    turns = 4.6; q = (TH / np.pi) * turns - PH / (2 * np.pi); i = np.floor(q); f = (q - i) * 2 - 1; w = np.sqrt(np.clip(1 - f ** 2, 0, 1)); h = .24 * w * sst(3.44, 3.1, Y) * sst(0, .35, Y); s = i + PH / (2 * np.pi); t = np.clip(TH / np.pi, 0, 1)
    c = mix(solid('ff5a1f'), hx('ffd23f'), sst(.1, .55, t)); c = mix(c, hx('16b8e8'), sst(.55, .95, t)); a = (PH * Rr.clip(.3) * 0 + PH / (2 * np.pi) * 26) % 1; k = abs(a - .5) * 2; dia = abs(k - .5) + abs(f) * .8; c = mix(c, hx('7a1022') * (1 - sst(.5, .9, t))[..., None] + hx('0b3a78') * sst(.5, .9, t)[..., None], 1 - sst(.22, .3, dia)); c = mix(c, hx('fff6c8'), 1 - sst(.05, .1, dia)); c = mix(c, hx('1c0b18'), sst(.86, .98, abs(f))); c = mix(c, hx('fff3b0'), sst(.55, .8, -f) * sst(.95, .8, -f) * .5)
    x, y, d = local(1.05, 1.5 * np.pi); hd = 1 - sst(.92, 1.0, np.hypot(x / .74, y / .5)); c = mix(c, hx('ff6a1f'), hd * (d < 1.2)); h = np.where((hd > .02) & (d < 1.2), np.maximum(h, .2 + .16 * hd * np.sqrt(np.clip(1 - np.hypot(x / .76, y / .52) ** 2, 0, 1))), h)
    for sx in (-1, 1):
        e = np.hypot((x - sx * .3) / .2, (y - .1) / .22); ok = d < 1.2; c = mix(c, hx('1c0b18'), (1 - sst(1.0, 1.12, e)) * ok); c = mix(c, hx('fff27a'), (1 - sst(.84, .94, e)) * ok); c = mix(c, hx('1c0b18'), (1 - sst(.85, 1.1, np.hypot((x - sx * .28) / .055, (y - .1) / .17))) * ok); c = mix(c, hx('ffffff'), (1 - sst(.8, 1, np.hypot((x - sx * .36) / .05, (y - .19) / .05))) * ok); h += .05 * (1 - sst(.7, 1.05, e)) * ok; c = mix(c, hx('1c0b18'), (1 - sst(.02, .03, np.hypot(x - sx * .07, y + .16))) * ok)
    m = (abs(y + .29 - .5 * x * x) < .018) & (abs(x) < .4) & (d < 1.1); c = np.where(m[..., None], hx('1c0b18'), c); return c, h
def cone_ring(kind):
    out = []
    def add(m, col): out.append((m, col))
    if kind == 'coroa':
        for ring, (n, L, tilt, col) in enumerate(((7, .95, 58, '3f8f3a'), (6, 1.15, 34, '56b04a'), (4, 1.3, 12, '7fd061'))):
            for k in range(n):
                a = (k + ring * .5) / n * 6.283; m = trimesh.creation.cone(.17, L, sections=6); m.apply_scale([1, .35, 1]); m.apply_transform(trimesh.transformations.rotation_matrix(np.radians(tilt), [1, 0, 0])); m.apply_transform(trimesh.transformations.rotation_matrix(a, [0, 0, 1])); add(m, col)
        T = trimesh.transformations.rotation_matrix(-np.pi / 2, [1, 0, 0]); off = [0, 3.3, 0]
    elif kind == 'flor':
        for ring, (n, r, tilt, col) in enumerate(((8, .3, 62, 'ff5fa2'), (6, .24, 38, 'ff9cc6'))):
            for k in range(n):
                a = (k + ring * .5) / n * 6.283; m = trimesh.creation.icosphere(2, 1.0); m.apply_scale([.15, .05, .3]); m.apply_translation([0, 0, .28]); m.apply_transform(trimesh.transformations.rotation_matrix(np.radians(tilt), [1, 0, 0])); m.apply_transform(trimesh.transformations.rotation_matrix(a, [0, 0, 1])); add(m, col)
        m = trimesh.creation.icosphere(2, .13); m.apply_translation([0, 0, .14]); add(m, 'ffe14a'); T = trimesh.transformations.rotation_matrix(-np.pi / 2, [1, 0, 0]); off = [0, 3.38, 0]
    else:
        pts = [np.array([0, 0, 0]), np.array([.03, .02, .22]), np.array([.12, .03, .4]), np.array([.27, .03, .48])]
        for a, b in zip(pts, pts[1:]): add(trimesh.creation.capsule(np.linalg.norm(b - a), .065).apply_transform(trimesh.geometry.align_vectors([0, 0, 1], (b - a) / np.linalg.norm(b - a))).apply_translation(a), '6b8f2f')
        T = trimesh.transformations.rotation_matrix(-np.pi / 2, [1, 0, 0]); off = [0, 3.38, 0]
    for m, _ in out: m.apply_transform(T); m.apply_translation(off)
    return out
def build(name):
    r = E[name](); c, h = np.clip(r[0], 0, 1), r[1]; extra = r[2] if len(r) > 2 else None
    hb = blur(h, 9); ao = np.clip(1 + (h - hb) * 9, .55, 1.18); sh = .84 + .16 * sst(-.2, 1.8, Y); c = np.clip(c * (ao * sh)[..., None], 0, 1)
    img = (c * 255).astype(np.uint8); strip = 40; img[-strip:, :] = img[-strip - 1:-strip, :]; img[-strip:, 944:] = (255, 246, 226)  # paleta das peças extras na base (embaixo do ovo)
    jj, ii = np.meshgrid(np.arange(NU + 1), np.arange(NV + 1)); uu = jj / NU; vv = ii / NV; th = np.clip(vv * np.pi, 1e-4, np.pi - 1e-4); ph = uu * 2 * np.pi; ht = blur(h, 3); hh = ht[np.clip((vv * H).astype(int), 0, H - 1), (uu * W).astype(int) % W]; hh[:, -1] = hh[:, 0]; hh[0] = hh[0].mean(); hh[-1] = hh[-1].mean()
    V = (surf(th, ph) + nrm(th, ph) * hh[..., None]).reshape(-1, 3); UV = np.stack([uu, vv], -1).reshape(-1, 2); F = []
    for i in range(NV):
        for j in range(NU):
            a = i * (NU + 1) + j; b = a + 1; d = a + NU + 1; e = d + 1
            if i > 0: F.append((a, b, e))
            if i < NV - 1: F.append((a, e, d))
    F = np.array(F)
    if extra:
        cols = cone_ring(extra); pal = {}
        for m, col in cols:
            k = pal.setdefault(col, len(pal)); img[-strip + 4:, k * 60:k * 60 + 60] = (hx(col) * 255).astype(np.uint8); off = len(V); V = np.vstack([V, m.vertices]); F = np.vstack([F, m.faces + off]); UV = np.vstack([UV, np.tile([(k * 60 + 30) / W, 1 - 14 / H], (len(m.vertices), 1))])
    fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); base = len(F) if not extra else NU * (NV * 2 - 2); cen = V[F].mean(1) - np.array([0, 1.72, 0])
    if (fn[:base] * cen[:base]).sum(1).mean() < 0: F[:base] = F[:base][:, ::-1]
    V[:, 1] -= V[:, 1].min(); im = Image.fromarray(img); im.save('out/ovo_%s.png' % name)
    mat = trimesh.visual.material.PBRMaterial(baseColorTexture=im, metallicFactor=0, roughnessFactor=.6); UVg = UV.copy(); UVg[:, 1] = 1 - UVg[:, 1]
    me = trimesh.Trimesh(V, F, process=False, visual=trimesh.visual.TextureVisuals(uv=UVg, material=mat)); me.export('out/ovo_%s.glb' % name)
    json.dump({'ovo_' + name: {'min': V.min(0).tolist(), 'max': V.max(0).tolist()}}, open('out/info_ovo_%s.json' % name, 'w')); print(name, len(F))
def JAG(ph): return 1.95 + .2 * np.abs(((ph / (2 * np.pi) * 11) % 1) - .5) * 4 - .4 + .1 * np.sin(ph * 3 + 1)
def th_at(y):
    lo = np.full(np.shape(y), 1e-3); hi = np.full(np.shape(y), np.pi - 1e-3)
    for _ in range(40): m = (lo + hi) / 2; b = 1.72 + 1.72 * np.cos(m) > y; lo = np.where(b, m, lo); hi = np.where(b, hi, m)
    return (lo + hi) / 2
def save(name, V, F, UV, tex='out/ovo_comum.png'):
    V = np.asarray(V, float); F = np.asarray(F); UVg = np.array(UV, float); UVg[:, 1] = 1 - UVg[:, 1]; im = Image.open(tex)
    mat = trimesh.visual.material.PBRMaterial(baseColorTexture=im, metallicFactor=0, roughnessFactor=.7) if tex else None
    trimesh.Trimesh(V, F, process=False, visual=trimesh.visual.TextureVisuals(uv=UVg, material=mat)).export('out/%s.glb' % name); json.dump({name: {'min': V.min(0).tolist(), 'max': V.max(0).tolist()}}, open('out/info_%s.json' % name, 'w')); print(name, len(F))
def shell(name, a, b, phs, wrap):  # casca com espessura entre os ângulos a(ph) e b(ph)
    n = 12; m = len(phs); V = []; UV = []; F = []
    for side in (0, 1):
        for i in range(n + 1):
            for p in phs:
                t = a(p) * (1 - i / n) + b(p) * i / n; q = surf(t, p) - nrm(np.array(t), np.array(p)) * (.12 * side); V.append(q); UV.append((p / (2 * np.pi), t / np.pi) if side == 0 else (.97, 1 - 14 / H))
    def g(s, i, j): return s * (n + 1) * m + i * m + j
    for i in range(n):
        for j in range(m - 1):
            F += [(g(0, i, j), g(0, i, j + 1), g(0, i + 1, j + 1)), (g(0, i, j), g(0, i + 1, j + 1), g(0, i + 1, j)), (g(1, i, j), g(1, i + 1, j + 1), g(1, i, j + 1)), (g(1, i, j), g(1, i + 1, j), g(1, i + 1, j + 1))]
    def rim(loop):
        for (i, j), (k, l) in zip(loop, loop[1:]):
            o = len(V)
            for s, x, y in ((0, i, j), (0, k, l), (1, k, l), (1, i, j)): V.append(V[g(s, x, y)]); UV.append((.97, 1 - 14 / H))
            F.extend([(o, o + 1, o + 2), (o, o + 2, o + 3), (o, o + 2, o + 1), (o, o + 3, o + 2)])
    rim([(0, j) for j in range(m)]); rim([(n, j) for j in range(m)])
    if not wrap: rim([(i, 0) for i in range(n + 1)]); rim([(i, m - 1) for i in range(n + 1)])
    F = np.array(F); V = np.array(V); k = 2 * n * (m - 1); fn = np.cross(V[F[0, 1]] - V[F[0, 0]], V[F[0, 2]] - V[F[0, 0]]); mid = n * (m - 1); fn = np.cross(V[F[mid, 1]] - V[F[mid, 0]], V[F[mid, 2]] - V[F[mid, 0]])
    if fn @ (V[F[mid]].mean(0) - np.array([0, 1.72, 0])) * (1 if (mid % 4) < 2 else -1) < 0: F = F[:, ::-1]
    save(name, V, F, UV)
def cracks():
    r = np.random.default_rng(11)
    def ribbon(pts, w0, w1, V, F):
        o = len(V)
        for k, (t, p) in enumerate(pts):
            c = surf(t, p); n = nrm(np.array(t), np.array(p)); a = pts[max(k - 1, 0)]; b = pts[min(k + 1, len(pts) - 1)]; d = surf(b[0], b[1]) - surf(a[0], a[1]); s = np.cross(n, d); s /= np.linalg.norm(s) + 1e-9; w = w0 + (w1 - w0) * k / (len(pts) - 1); V += [c + n * .035 - s * w, c + n * .06, c + n * .035 + s * w]
            if k: F += [(o + 3 * k - 3, o + 3 * k - 2, o + 3 * k + 1), (o + 3 * k - 3, o + 3 * k + 1, o + 3 * k), (o + 3 * k - 2, o + 3 * k - 1, o + 3 * k + 2), (o + 3 * k - 2, o + 3 * k + 2, o + 3 * k + 1)]
    def walk(t, p, at, ap, n):
        out = [(t, p)]
        for k in range(n): z = (-1) ** k; t += at + z * abs(ap) * .55 + r.normal(0, .03); p += (ap + z * abs(at) * .55 + r.normal(0, .03)) / max(np.sin(t), .3); out.append((min(max(t, .1), 3.0), p))
        return out
    for st in (1, 2, 3):
        V = []; F = []; r = np.random.default_rng(11)
        for base in (1.5 * np.pi, .55 * np.pi, .02 * np.pi):
            m = walk(.75, base, .15, .03, 4 + st * 2); ribbon(m, .05 + .018 * st, .012, V, F)
            if st > 1: ribbon(walk(*m[3], .06, .17, 3 + st), .045 + .01 * st, .01, V, F); ribbon(walk(*m[4], .09, -.16, 3 + st), .045 + .01 * st, .01, V, F)
        if st == 3:
            ps = np.linspace(0, 2 * np.pi, 89); ribbon([(float(th_at(JAG(p))), p) for p in ps], .075, .075, V, F)
        F = np.array(F); V = np.array(V); f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); bad = (f * (V[F].mean(1) - np.array([0, 1.72, 0]))).sum(1) < 0; F[bad] = F[bad][:, ::-1]; F = np.vstack([F, F[:, ::-1]]); save('racha%d' % st, V, F, np.full((len(V), 2), (.97, 1 - 14 / H)))
def cascas():
    full = np.linspace(0, 2 * np.pi, 67); shell('casca_topo', lambda p: 1e-3, lambda p: float(th_at(JAG(p))), full, True); shell('casca_base', lambda p: float(th_at(JAG(p))), lambda p: np.pi - 1e-3, full, True)
    ps = np.linspace(1.3 * np.pi, 1.62 * np.pi, 13); shell('casca_caco', lambda p: 1.25 + .16 * abs(((p * 3.1) % 1) - .5) * 2 - .2 * abs(p - 1.46 * np.pi), lambda p: 1.85 + .2 * abs(((p * 2.3) % 1) - .5) * 2, ps, False)
if __name__ == '__main__' and sys.argv[1:] == ['cascas']: cracks(); cascas(); sys.exit()
if __name__ == '__main__':
    for n in (sys.argv[1:] or E): build(n)

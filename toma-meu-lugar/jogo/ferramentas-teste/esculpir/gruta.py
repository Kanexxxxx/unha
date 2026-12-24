# GRUTA DO ECO: boca de pedra que boceja, cristais, ovo de pedra, dentes de pedra e os morcegos. Frente em -Z, base em y=0.
import sys, os, json
src=open('vestir.py').read(); exec(src[:src.index('\n@reg\n')])
P1, P2, P3, MU = '7d7896', '9a94b4', '55506e', '6f9a5a'
def pedra(S, k=1.):  # veios de camada e manchas de musgo por cima
    S.paint(lambda P: np.abs(np.sin(P[:, 1] * 5.2 / k + np.sin(P[:, 0] * 2.1 / k) * .7 + np.sin(P[:, 2] * 1.7 / k) * .5)) - .1, P3, soft=.05)
    S.paint(lambda P: .78 - np.sin(P[:, 0] * 2.3 / k + 1) * np.sin(P[:, 1] * 1.9 / k + P[:, 2] * 2.2 / k), P2, soft=.16)
@reg
def gtboca():  # um gigante de pedra dormindo que ficou preso no bocejo: quem entra passa por baixo dos dentes
    S = Sculpt('gtboca')
    S.ell((0, 1.7, .55), (2.75, 2.75, 1.25), P1, k=0); S.ell((-1.9, .7, .3), (1.05, 1.25, .95), P1, k=.3); S.ell((1.95, .6, .3), (1.0, 1.15, .95), P1, k=.3)
    S.ell((0, 3.05, -.45), (1.85, .42, .55), P1, k=.25)  # sobrancelha de pedra
    S.cap((0, 3.0, -.6), (0, 2.62, -1.02), .3, P2, rb=.36, k=.18)
    pedra(S, 1.1)
    S.paint(lambda P: 3.55 + .32 * np.sin(P[:, 0] * 2.7) + .2 * np.sin(P[:, 0] * 7.1 + 1) + .25 * np.sin(P[:, 2] * 3) - P[:, 1], MU, soft=.05)
    S.carve(lambda P: np.maximum(d_ell(P, V(0, .75, 0), V(1.52, 1.62, 9)), -P[:, 1] - 1), '3a3450', k=.12)
    for s in (1, -1):  # pálpebras fechadas
        S.ell((s * .98, 2.92, -.82), (.5, .3, .3), P2, k=.1); S.paint(lambda P, s=s: np.maximum(np.abs(np.hypot((P[:, 0] - s * .98) / 1.25, P[:, 1] - 3.02) - .3) - .035, np.maximum(P[:, 1] - 2.92, P[:, 2] + .45)), '2c2740')
        for i in range(3): S.cap((s * (.68 + i * .3), 2.72, -1.0), (s * (.62 + i * .36), 2.56, -1.1), .035, '2c2740', k=0)
    for i, (x, h) in enumerate(((-1.02, .42), (-.62, .62), (-.2, .4), (.24, .55), (.66, .38), (1.04, .5))):  # dentes de cima
        y = .75 + 1.6 * np.sqrt(max(0, 1 - (x / 1.52) ** 2)); S.cap((x, y + .1, -.42), (x * .97, y - h, -.46), .19, 'c9c3dc', rb=.03, k=.05)
    for x, h in ((-1.3, .5), (1.32, .42)): S.cap((x, 0, -.6), (x * .96, h, -.6), .2, 'c9c3dc', rb=.04, k=.05)
    return S
@reg
def gtcristal():  # feixe de cristal claro: quem pinta é o jogo
    S = Sculpt('gtcristal'); R = np.random.default_rng(3)
    def prisma(b, t, r, c):
        b, t = V(*b), V(*t); ax = (t - b) / np.linalg.norm(t - b); L = np.linalg.norm(t - b); u = np.cross(ax, V(.3, .1, 1.)); u /= np.linalg.norm(u); w = np.cross(ax, u)
        def d(P):
            q = P - b; h = q @ ax; a, e = q @ u, q @ w; m = np.max([a * np.cos(k * TAU / 6) + e * np.sin(k * TAU / 6) for k in range(6)], 0); return np.maximum(np.maximum(m - r, -h), (m - r + (h - L + r * 1.5) * .62))
        S.add(d, c, k=0)
    prisma((0, -.15, 0), (.05, 1.75, .05), .27, 'ffffff'); prisma((.18, -.15, .02), (.85, 1.15, -.1), .19, 'e9eef6'); prisma((-.18, -.15, .05), (-.8, 1.3, .15), .2, 'f3f6fb')
    prisma((0, -.15, -.16), (.2, .85, -.72), .16, 'dfe6f0'); prisma((-.05, -.15, .2), (-.1, .8, .75), .17, 'eaf0f8'); return S
@reg
def gtovo():  # ovo de pedra do tamanho de uma casa, rachado, com o primeiro pintinho do mundo desenhado em volta
    S = Sculpt('gtovo'); S.ell((0, 1.72, 0), (1.25, 1.7, 1.25), 'a59dba', k=0)
    pedra(S, .8); A = lambda P: np.arctan2(P[:, 0], -P[:, 2])
    S.carve(lambda P: np.maximum(np.abs(P[:, 1] - 1.9 - .16 * np.abs(((A(P) * 4 / np.pi) % 1) * 2 - 1) * 2) - .035, .93 - np.hypot(P[:, 0], P[:, 2])), 'ffe9a0', k=.03)
    for i in range(9): a = i * TAU / 9; S.ell((np.sin(a) * 1.05, .12, np.cos(a) * 1.05), (.42, .3, .4), P1 if i % 2 else P3, k=.1)
    return S
@reg
def gtdente():  # estalactite: origem em cima, ponta para baixo. Virada, vira estalagmite
    S = Sculpt('gtdente')
    for x, z, h, r in ((0, 0, 2.5, .5), (.62, .18, 1.5, .34), (-.5, .3, 1.75, .36), (.1, -.55, 1.15, .28)): S.cap((x, .2, z), (x * 1.06, -h, z * 1.06), r, P1, rb=.03, k=.12)
    for j in range(9): S.paint(lambda P, j=j: np.abs(P[:, 1] + .2 + j * .27 + .04 * np.sin(P[:, 0] * 7)) - .035, P3 if j % 2 else P2)
    return S
MO, MO2, MO3 = '4b3b58', '6b5378', 'b9a3d6'
def cara(S, y, z, vira=1):  # focinho curto, orelhona e olho fechado; vira=-1 de ponta-cabeça
    for s in (1, -1):
        S.cap((s * .2, y + vira * .2, z), (s * .4, y + vira * .72, z + .02), .15, MO, rb=.05, k=.05); S.paint(lambda P, s=s: d_cap(P, V(s * .22, y + vira * .3, z - .16), V(s * .37, y + vira * .62, z - .1), .09, .03), MO3)
        S.paint(lambda P, s=s: np.maximum(np.maximum(np.abs(np.hypot(P[:, 0] - s * .15, P[:, 1] - (y + vira * .06)) - .075) - .018, vira * (P[:, 1] - (y + vira * .06))), P[:, 2] - z), '1d1626')
    S.ell((0, y - vira * .08, z - .3), (.1, .07, .07), MO3, k=.03)
@reg
def gtmorcego():  # dormindo pendurado, enrolado nas asas como quem puxa o cobertor. Origem nos pés, no teto
    S = Sculpt('gtmorcego'); S.ell((0, -.95, 0), (.42, .68, .36), MO, k=0); S.ell((0, -1.62, -.05), (.36, .33, .33), MO2, k=.06)
    for s in (1, -1): S.cap((s * .13, .05, 0), (s * .14, -.34, 0), .05, MO, k=.05); S.ell((s * .2, -.95, -.14), (.27, .72, .3), MO2, k=.02, R=rotm(rz=s * .16)); S.cap((s * .36, -.4, -.1), (s * .02, -1.38, -.38), .045, MO3, rb=.03, k=.02)
    [S.paint(lambda P, s=s, i=i: np.maximum(np.abs(P[:, 0] - s * (.1 + i * .1 + .07 * np.sin((P[:, 1] + .3) * 2.4))) - .014, np.maximum(P[:, 2] + .1, np.abs(P[:, 1] + .9) - .55)), MO) for s in (1, -1) for i in range(3)]; cara(S, -1.62, -.12, -1); return S
@reg
def gtvoa():  # o corpo acordado, sem as asas. Origem no meio
    S = Sculpt('gtvoa'); S.ell((0, 0, .1), (.36, .36, .52), MO, k=0); S.ell((0, .12, -.42), (.36, .34, .34), MO2, k=.08); cara(S, .14, -.48)
    for s in (1, -1): S.ell((s * .16, .22, -.72), (.1, .12, .06), 'ffe26a', k=0); S.paint(lambda P, s=s: d_ell(P, V(s * .15, .21, -.79), V(.035, .07, .05)), '1d1626'); S.cap((s * .14, -.25, .4), (s * .15, -.45, .55), .05, MO3, k=.03)
    return S
def asa(nome, s):  # origem no ombro; três dedos e a borda recortada
    S = Sculpt(nome); D = [(1.9, -.55), (1.75, .35), (1.15, .95)]
    def pano(P):
        x, z = P[:, 0] * s, P[:, 2]; a = np.arctan2(z, x); r = np.hypot(x, z); borda = np.interp(a, [-.45, -.28, -.04, .2, .45, .7, .95, 1.3], [.3, 1.95, 1.45, 1.8, 1.25, 1.52, .95, .6])
        return np.maximum(np.maximum((r - borda) * .6, np.maximum((-.45 - a), (a - 1.3)) * np.maximum(r, .1) * .8), np.abs(P[:, 1] - .12 * np.sin(np.clip(r, 0, 2) * 1.5)) - .035)
    S.add(pano, MO2, k=0)
    for x, z in D: S.cap((0, 0, 0), (s * x * .98, .02, z), .075, MO3, rb=.03, k=.02)
    return S
@reg
def gtasae(): return asa('gtasae', 1)
@reg
def gtasad(): return asa('gtasad', -1)
@reg
def gtlaje():  # laje de pedra lisa onde o povo antigo desenhou: a pintura é outra camada
    S = Sculpt('gtlaje'); S.add(lambda P: np.maximum(np.abs(P[:, 2] - .16) - .2 + .02 * np.sin(P[:, 0] * 6), (np.max([np.abs(P[:, 0]) - 1.75 + .1 * np.sin(P[:, 1] * 3.1), np.abs(P[:, 1] - 1.15) - 1.12 + .1 * np.sin(P[:, 0] * 2.6 + 1), (np.abs(P[:, 0]) + np.abs(P[:, 1] - 1.15) - 2.45) * .7], 0))), 'b8a894', k=0)
    S.paint(lambda P: np.abs(np.sin(P[:, 1] * 3.6 + np.sin(P[:, 0] * 1.6) * .6)) - .05, 'a08e79', soft=.12); return S
if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); out = {'ilha_' + nm: S.build('out/ilha_' + nm, step=float(os.environ.get('STEP', .036)), faces=int(os.environ.get('FACES', 4200)), tex=int(os.environ.get('TEX', 512)))}; json.dump(out, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, out, flush=True)

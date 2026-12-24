# Miudeza de chão: 24 coisinhas, cada uma do seu lugar. Base em y=0, até ~2 de largura. Uso: python3 miudezas.py nomes...
import sys, os, json
src=open('rodas.py').read(); exec(src[:src.index('@reg')])
def reg(f): C[f.__name__] = f; return f
rnd = np.random.default_rng
def folha(S, c, a, L, w, cor, veia, sobe=.16, k=0):  # folha deitada, arqueada, com nervura
    d = V(np.cos(a), 0, np.sin(a)); c = V(*c); ps = [c + d * L * (t - .5) + V(0, sobe * np.sin(t * 3.14) + .05, 0) for t in np.linspace(0, 1, 6)]
    for i in range(5):
        m = (ps[i] + ps[i + 1]) / 2; t = (i + .5) / 5; ww = w * np.sin(np.pi * (t * .86 + .1)) ** .8; s = np.arctan2(ps[i + 1][1] - ps[i][1], L / 5)
        S.ell(tuple(m), (L / 5 * .85, .035, ww), cor, k=.03, R=rotm(ry=-a) @ rotm(rz=s))
    for i in range(5): S.cap(tuple(ps[i] + V(0, .03, 0)), tuple(ps[i + 1] + V(0, .03, 0)), .022, veia, k=.0)
    S.cap(tuple(ps[0]), tuple(ps[0] - d * .16), .025, veia, k=.01)
def tufo(S, n, h, cor1, cor2, ab=.5, r0=.12, seed=1, w=.045):
    r = rnd(seed)
    for i in range(n):
        a = i * 2.4 + r.uniform(-.3, .3); q = ab * r.uniform(.4, 1); H = h * r.uniform(.6, 1); b = V(np.cos(a) * r0 * r.random() * 2, 0, np.sin(a) * r0 * r.random() * 2); m = b + V(np.cos(a) * q * .35, H * .6, np.sin(a) * q * .35); p = b + V(np.cos(a) * q, H * (.96 if i % 3 else .74), np.sin(a) * q)
        c = cor1 if i % 2 else cor2; S.cap(tuple(b), tuple(m), w, c, rb=w * .8, k=.02); S.cap(tuple(m), tuple(p), w * .8, c, rb=.012, k=.01)
def pedra(S, c, r, cor, seed):
    q = rnd(seed); c = V(*c); S.ell(tuple(c), (r, r * .62, r * .8), cor, k=0, R=rotm(ry=q.uniform(0, 3)))
    for _ in range(3): d = q.normal(size=3) * V(1, .3, 1); d /= np.linalg.norm(d); S.ell(tuple(c + d * r * .5), (r * .55, r * .42, r * .5), cor, k=.12)
@reg
def mi_cascalaranja():  # casca de laranja descascada inteira, em mola
    S = Sculpt('mi_cascalaranja'); P = [V(np.cos(t) * (.62 - t * .025), .16 + t * .05, np.sin(t) * (.62 - t * .025)) for t in np.linspace(0, 11.5, 40)]
    for i in range(39): a = np.linspace(0, 11.5, 40)[i]; S.rbox(tuple((P[i] + P[i + 1]) / 2), (.09, .1, .035), .03, 'f28a1e' if i % 2 else 'f7a03a', k=.03, R=rotm(ry=-a - 1.57 + 3.14))
    S.paint(lambda Q: np.hypot(Q[:, 0], Q[:, 2]) - (.6 - (np.arctan2(Q[:, 2], Q[:, 0]) % TAU) * .025 - ((Q[:, 1] - .16) // .31).clip(0, 2) * .15), 'fff0cf'); S.ell((.7, .06, .5), (.09, .06, .07), 'fbe9b8', k=0); S.ell((-.6, .05, -.62), (.08, .05, .06), 'fbe9b8', k=0); return S
@reg
def mi_papelpicado():  # papel de seda e palito de churrasco da festa
    S = Sculpt('mi_papelpicado'); r = rnd(4)
    for i in range(13): a = i * 2.4; q = .25 + .09 * i * .8; S.rbox((np.cos(a) * q, .05 + .03 * (i % 3), np.sin(a) * q), (.15, .018, .11), .012, ['e2387a', 'f2c12e', '2f8f86', 'd8342e', '3a62b8'][i % 5], k=0, R=rotm(r.uniform(-.3, .3), a, r.uniform(-.3, .3)))
    S.cap((-.7, .05, .3), (.5, .09, -.35), .03, 'e0b878', k=0); return S
@reg
def mi_couvefolha():  # folha de couve esquecida, com furinho de lagarta
    S = Sculpt('mi_couvefolha'); r = rnd(2)
    for i in range(11): a = -1.9 + i * .38; S.ell((np.sin(a) * .5, .13 + .06 * (i % 2), .15 - np.cos(a) * .5), (.24, .06, .24), '4f9a4a' if i % 2 else '61ad55', k=.05)
    S.ell((0, .1, 0), (.5, .06, .55), '57a24e', k=.06); S.cap((0, .1, .95), (0, .17, -.35), .055, 'dcefc0', rb=.02, k=.0)
    for s in (1, -1):
        for z in (.2, -.05, -.25): S.cap((0, .16, z), (s * .42, .17, z - .28), .02, 'cfe6b0', k=0)
    for x, z in ((.3, .2), (-.28, -.12)): S.carve(lambda Q, x=x, z=z: np.hypot(Q[:, 0] - x, Q[:, 2] - z) - .08, '3f7d3c')
    return S
@reg
def mi_folhas():  # três folhas secas da mata, curvadas
    S = Sculpt('mi_folhas'); folha(S, (.0, .02, .25), .3, 1.25, .27, 'b8662c', '7c3f1c', .2); folha(S, (.35, .1, -.3), 2.1, 1.0, .22, 'd99a38', '9a6420', .24); folha(S, (-.5, .04, -.2), 1.2, .95, .21, '8c4a2a', '5e2e18', .18); return S
@reg
def mi_cogumelos():  # família de cogumelos azuis (sem tom de pele: a moderação olha a textura aberta)
    S = Sculpt('mi_cogumelos')
    for x, z, h, r in ((0, 0, .72, .4), (.45, .2, .42, .26), (-.36, .3, .32, .2)):
        S.ell((x, h + .04, z), (r, r * .55, r), '3f6fd0', k=.02); S.carve(lambda Q, x=x, h=h, z=z, r=r: np.maximum(np.linalg.norm((Q - V(x, h - .12 * r / .3, z)) / V(r * .92, r * .4, r * .92), axis=1) - 1, Q[:, 1] - h - .02) * r * .4, '8f7fd8', k=.02)
        for j in range(6): a = j * 1.05 + x; S.paint(lambda Q, a=a, x=x, z=z, h=h, r=r: np.linalg.norm(Q - V(x + np.cos(a) * r * .6, h + r * .46, z + np.sin(a) * r * .6), axis=1) - r * .16, 'bdeef2')
        S.cap((x * .8, 0, z * .8), (x, h + r * .2, z), .12 * r / .3, 'c4e4d4', rb=.1 * r / .3, k=.04)
    return S
@reg
def mi_broto():  # broto de samambaia ainda enrolado
    S = Sculpt('mi_broto')
    for q, (ox, oz, h, g) in enumerate(((0, 0, 1.25, .25), (.3, .22, .85, .19), (-.28, .2, .65, .15))):
        S.cap((ox, 0, oz), (ox * 1.2, h * .75, oz), .07, '6f9a3a', rb=.055, k=.02); t = np.linspace(-1.57 * 2, 6.2, 22); P = [V(ox * 1.2 - np.cos(a) * g * (1 - i / 26) - g + g * 2, h * .75 + g * .2 - np.sin(a) * -g * (1 - i / 26), oz) for i, a in enumerate(t)]
        for i in range(21): S.cap(tuple(P[i]), tuple(P[i + 1]), .06 * (1 - i / 30), '7fae44' if i % 2 else '93c052', k=.015)
    for i in range(7): a = i * .9; S.cap((0, 0, .1), (np.cos(a) * .42, .1, .1 + np.sin(a) * .42), .04, '4d7a34', rb=.015, k=.02)
    return S
@reg
def mi_caramujo():  # caramujo de rio: concha em pé, espiral verde-água e petróleo, boca amarela
    S = Sculpt('mi_caramujo'); n = 40
    for i in range(n):
        a = i / n * 4.4 * np.pi; q = .56 * np.exp(-a * .155); S.ell((-np.cos(a) * q * .82, .5 + np.sin(a) * q * .82, (.10 - q * .1)), (q * .5 + .03, q * .5 + .03, q * .62 + .05), '5cc0ae' if (i // 2) % 2 else '1f6478', k=.02)
    S.ell((-.62, .16, .02), (.3, .16, .3), 'e6cf3e', k=.08); S.ell((-.78, .17, .02), (.16, .1, .19), '2c3d6b', k=0); S.ell((.5, .06, .5), (.15, .07, .12), 'd8d0c4', k=0); return S
@reg
def mi_junco():  # tufo de junco com flor branca
    S = Sculpt('mi_junco'); tufo(S, 13, 1.35, '6fa04a', '8dbb58', .55, seed=5)
    for x, z, h in ((.1, .05, 1.35), (-.18, .12, 1.1), (.05, -.22, 1.2)):
        S.cap((0, 0, 0), (x, h, z), .025, '7da850', k=.01)
        for j in range(5): a = j * 1.257; S.ell((x + np.cos(a) * .09, h + .02, z + np.sin(a) * .09), (.08, .03, .05), 'fff8ee', k=.01, R=rotm(ry=-a))
        S.ell((x, h + .04, z), (.05, .04, .05), 'f2c12e', k=0)
    return S
@reg
def mi_capimouro():  # capim-dourado da serra
    S = Sculpt('mi_capimouro'); tufo(S, 12, 1.0, 'd8a83c', 'f0ca62', .5, seed=8)
    for i in range(6): a = i * 1.05; p = V(np.cos(a) * .34, 1.12 + .12 * (i % 2), np.sin(a) * .34); S.cap((0, 0, 0), tuple(p), .018, 'c08c2c', k=.01); S.ell(tuple(p), (.085, .06, .085), 'fbe08a', k=0); S.ell(tuple(p + V(0, .04, 0)), (.045, .035, .045), 'b8742a', k=0)
    return S
@reg
def mi_pedrinhas():  # pedrinhas com líquen
    S = Sculpt('mi_pedrinhas'); pedra(S, (0, .2, 0), .42, 'a49cac', 1); pedra(S, (.62, .12, .2), .24, 'c4b8a8', 2); pedra(S, (-.45, .1, .42), .2, '8c8494', 3)
    r = rnd(3)
    for i in range(7): a = i * 2.4; q = .12 + .05 * i; S.paint(lambda Q, a=a, q=q, i=i: np.linalg.norm(Q - V(np.cos(a) * q, .42 - q * .3, np.sin(a) * q), axis=1) - .07 - .03 * (i % 3), ['e8b04a', 'd8e0a8'][i % 2])
    return S
@reg
def mi_lascas():  # lascas de gelo em pé
    S = Sculpt('mi_lascas')
    for i, (x, z, h, w, a) in enumerate(((0, 0, .95, .17, .1), (.3, .1, .6, .14, .5), (-.28, .14, .7, .13, -.45), (.05, .34, .4, .12, .2), (-.1, -.28, .46, .12, -.2))):
        S.add(lambda P, x=x, z=z, h=h, w=w, a=a: (lambda q: np.maximum(np.maximum(np.abs(q[:, 0]) * .87 + np.abs(q[:, 2]) * .5, np.abs(q[:, 2])) - w * np.clip((h - q[:, 1]) / h * 1.3, 0, 1), -q[:, 1] - .05) * .8)((P - V(x, 0, z)) @ rotm(rz=a)), ['b8e2f6', '9fd2ee', 'd4f0fc'][i % 3], 0)
    S.ell((0, .02, .05), (.62, .1, .52), 'eef8ff', k=.06); return S
@reg
def mi_ervilha():  # vagem aberta com ervilha congelada
    S = Sculpt('mi_ervilha'); 
    for i in range(9): x = -.8 + i * .2; q = .2 * np.sin((i + .7) / 9.4 * np.pi) + .03; S.ell((x, .17 + .05 * np.cos(i * .8), 0), (.15, q * .75, q * 1.25), '5fae52', k=.06)
    S.carve(lambda P: np.linalg.norm((P - V(0, .34, 0)) / V(.78, .2, .17), axis=1) * .17 - .17, 'a8dc84', k=.02)
    for i in range(5): S.ell((-.48 + i * .24, .29, 0), (.13, .13, .13), '86d068', k=0)
    S.ell((.55, .1, .5), (.13,) * 3, '86d068', k=0); S.ell((-.35, .1, -.5), (.12,) * 3, '7cc45e', k=0); S.cap((.88, .2, 0), (1.05, .3, .05), .03, '4c8a42', k=.02)
    S.paint(lambda P: .28 - P[:, 1] + .05 * np.sin(P[:, 0] * 19) * np.sin(P[:, 2] * 23), 'f0faff', soft=.05); return S
@reg
def mi_montinho():  # montinho de neve com graveto e folha
    S = Sculpt('mi_montinho'); S.ell((0, .06, 0), (.85, .3, .7), 'f6fbff', k=0); S.ell((.4, .06, .25), (.5, .2, .4), 'e6f2fb', k=.12); S.ell((-.5, .04, -.2), (.4, .16, .35), 'ffffff', k=.12); S.cap((-.2, .2, .1), (.1, .92, -.05), .06, '7a5a40', rb=.045, k=.01); S.cap((0, .62, 0), (.3, .84, .1), .045, '7a5a40', k=.01); S.ell((.36, .87, .11), (.15, .05, .1), 'c8703a', k=.02); S.ell((.1, .95, -.05), (.12, .08, .12), 'ffffff', k=.02); return S
@reg
def mi_feijoes():  # feijão-preto derramado
    S = Sculpt('mi_feijoes'); r = rnd(6)
    for i in range(7):
        a = i * 2.4; q = .1 + .11 * i; c = V(np.cos(a) * q, .13, np.sin(a) * q); R = rotm(ry=r.uniform(0, 6)); d = R @ V(1, 0, 0); cc = '2c1c26' if i % 4 else '8a3424'
        S.ell(tuple(c + d * .08), (.13, .11, .11), cc, k=.0); S.ell(tuple(c - d * .08), (.13, .11, .11), cc, k=.05); n = R @ V(0, 0, 1); S.ell(tuple(c + n * .11), (.05, .025, .02), 'f4ecdc', k=0, R=R)
    return S
@reg
def mi_louro():  # folhas de louro e dente de alho
    S = Sculpt('mi_louro'); folha(S, (0, .02, .1), .5, 1.3, .22, '7c8c44', 'b8c070', .16); folha(S, (.1, .1, -.2), 2.4, 1.1, .2, '94a04e', 'ccd088', .2); S.ell((-.5, .17, .3), (.15, .19, .15), 'f6ead8', k=0); S.cap((-.5, .3, .3), (-.46, .46, .28), .04, 'e8d4bc', rb=.015, k=.04); S.paint(lambda P: np.maximum(np.sin(np.arctan2(P[:, 2] - .3, P[:, 0] + .5) * 5) * .1 + .04, np.hypot(P[:, 0] + .5, P[:, 2] - .3) - .2), 'd8a8b8', soft=.05); return S
@reg
def mi_coroafrade():  # cacto coroa-de-frade com barrete vermelho
    S = Sculpt('mi_coroafrade'); S.ell((0, .34, 0), (.5, .4, .5), '4c8850', k=0)
    for i in range(11): a = i * TAU / 11; S.cap((np.cos(a) * .5, .12, np.sin(a) * .5), (np.cos(a) * .3, .68, np.sin(a) * .3), .1, '5c9c5a', k=.05); [S.cap((np.cos(a) * q, y, np.sin(a) * q), (np.cos(a) * (q + .13), y + .05, np.sin(a) * (q + .13)), .018, 'f6ead0', rb=.008, k=0) for q, y in ((.58, .3), (.53, .52))]
    S.cyl((0, .78, 0), .24, .24, 'd8443a', rad=.09, k=.02); S.ell((0, .92, 0), (.2, .08, .2), 'f4d8c8', k=.02); [S.ell((np.cos(a) * .13, .97, np.sin(a) * .13), (.045, .07, .045), 'f07ab0', k=0) for a in (0, 2.1, 4.2)]; return S
@reg
def mi_gravetos():  # gravetos secos e pedrinha de barro
    S = Sculpt('mi_gravetos')
    for a, b, r in (((-.8, .07, .2), (.75, .12, -.15), .05), ((-.4, .1, -.5), (.35, .16, .5), .045), ((.2, .1, -.1), (.6, .34, .2), .03), ((-.35, .08, .1), (-.6, .3, .38), .026)): S.cap(a, b, r, 'a8845c', rb=r * .5, k=.015)
    S.paint(lambda P: np.sin(P[:, 0] * 22 + P[:, 2] * 9) - .4, '86643f', soft=.3); pedra(S, (.55, .1, -.5), .2, 'b8794c', 4); pedra(S, (-.7, .07, -.35), .14, 'd8b088', 5); return S
@reg
def mi_capimseco():  # moita rala do sertão
    S = Sculpt('mi_capimseco'); tufo(S, 15, .85, 'c8a45c', 'e0c280', .72, .2, seed=11, w=.04); return S
@reg
def mi_palha():  # palha de milho enrolada
    S = Sculpt('mi_palha')
    for i in range(5): a = i * 1.257 + .3; folha(S, (np.cos(a) * .3, .02 + .03 * i, np.sin(a) * .3), a, .95, .15, 'ecd694' if i % 2 else 'd8ba6c', 'b8944c', .3)
    [S.cap((0, .2, 0), (np.cos(i) * .5, .45 + .05 * (i % 3), np.sin(i) * .5), .014, 'a8642c', k=0) for i in range(7)]; return S
@reg
def mi_sabugo():  # espiga meio comida
    S = Sculpt('mi_sabugo'); S.cap((-.72, .2, 0), (.6, .2, 0), .17, 'e8d0a0', rb=.12, k=0)
    for i in range(9):
        for j in range(9):
            if i > 5 or (i > 3 and j % 3 == 0) or (i > 4 and j % 2): continue
            a = j * TAU / 9 + i * .35; x = -.7 + i * .13; S.ell((x, .2 + np.sin(a) * .18, np.cos(a) * .18), (.075, .06, .06), 'f8c832' if (i + j) % 5 else 'f0a828', k=.01)
    for a in (.4, -.5): folha(S, (-1.0, .02, a * .3), np.pi + a, .7, .13, 'c8d088', '98a858', .12)
    return S
@reg
def mi_trevo():  # trevos, um deles de quatro folhas
    S = Sculpt('mi_trevo')
    for x, z, h, n in ((0, 0, .62, 4), (.42, .2, .42, 3), (-.36, .3, .36, 3), (.05, -.42, .4, 3)):
        S.cap((x * .5, 0, z * .5), (x, h, z), .03, '5a8c3c', k=.01)
        for j in range(n):
            a = j * TAU / n + x
            for s in (.28, -.28): S.ell((x + np.cos(a + s) * .15, h + .02, z + np.sin(a + s) * .15), (.1, .028, .085), '6fae48' if n == 3 else '8cc850', k=.02, R=rotm(ry=-a))
            S.cap((x, h + .05, z), (x + np.cos(a) * .17, h + .05, z + np.sin(a) * .17), .018, 'dcf0b0', k=0)
    return S
@reg
def mi_dentedeleao():  # dente-de-leão: um amarelo, um de sopro
    S = Sculpt('mi_dentedeleao')
    for i in range(6): a = i * 1.05; folha(S, (np.cos(a) * .34, 0, np.sin(a) * .34), a, .62, .09, '5f9a3e', '9cc870', .08)
    S.cap((0, 0, 0), (.12, .95, 0), .045, '8cb45c', k=.01); S.ell((.12, 1.05, 0), (.07,) * 3, 'c8a878', k=0); r = rnd(9)
    for i in range(34): y = 1 - 2 * (i + .5) / 34; a = i * 2.4; q = np.sqrt(1 - y * y); d = V(np.cos(a) * q, y, np.sin(a) * q); c = V(.12, 1.05, 0); S.ell(tuple(c + d * .2), (.075,) * 3, 'ffffff', k=.01)
    S.cap((0, 0, 0), (-.3, .55, .2), .042, '8cb45c', k=.01)
    for i in range(12): a = i * TAU / 12; S.cap((-.3, .57, .2), (-.3 + np.cos(a) * .19, .6 + .03 * (i % 2), .2 + np.sin(a) * .19), .04, 'f8cc2c', rb=.025, k=.01)
    S.ell((-.3, .62, .2), (.08, .05, .08), 'f0a828', k=.01); return S
@reg
def mi_pena():  # pena de galinha carijó
    S = Sculpt('mi_pena'); t = np.linspace(0, 1, 12); P = [V(-.8 + 1.6 * a, .08 + .3 * a ** 2, .12 * np.sin(a * 3)) for a in t]
    for i in range(11): c = (P[i] + P[i + 1]) / 2; w = .3 * np.sin(np.clip((t[i] - .12) / .9, 0, 1) * np.pi) ** .7 + .012; S.ell(tuple(c), (.1, .025, w), 'f7f1e4' if i % 3 else '3a3640', k=.02, R=rotm(rz=.35 * t[i])); S.cap(tuple(P[i] + V(0, .02, 0)), tuple(P[i + 1] + V(0, .02, 0)), .022, 'd8c8a8', k=0)
    return S
if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); out = {'ilha_' + nm: S.build('out/ilha_' + nm, step=float(os.environ.get('STEP', .026)), faces=int(os.environ.get('FACES', 520)), tex=256)}; json.dump(out, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, flush=True)

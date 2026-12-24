# Casas em que se entra. Cada uma sai em três peças: fora (casca), dentro (só a face de dentro, por isso a
# câmera enxerga através dela pelo lado de fora) e porao. Uso: python3 casas.py jaca peixe iglu chapeu bule [fora|dentro|porao|porta|medidas]
from props import *
C.clear()
PAP, K, VM = 'f3e6c8', '241c22', 'c8402f'
DW, DH = .74, 2.3                     # meia largura e altura do vão da porta (frente = -Z)
HX, HZ = (.85, 2.15), (-1.45, 1.15)   # buraco da escada
CEIL, DEEP, RUN, RB = -1.1, -3.9, 3.2, 2.95
def arch(P, w=DW, h=DH, z0=-9., z1=0., x=0., y=0.):  # vão com topo redondo
    X = np.abs(P[:, 0] - x); Y = P[:, 1] - y; s = h - w; d = np.where(Y > s, np.hypot(X, Y - s) - w, np.maximum(X - w, -Y))
    return np.maximum(d, np.maximum(z0 - P[:, 2], P[:, 2] - z1))
def furo(P, y=2.3, z=0., r=.62): return np.maximum(np.hypot(P[:, 1] - y, P[:, 2] - z) - r, 2. - np.abs(P[:, 0]))   # janela redonda dos lados
def poco(P): return np.maximum(np.maximum(HX[0] - P[:, 0], P[:, 0] - HX[1]), np.maximum(np.maximum(HZ[0] - P[:, 2], P[:, 2] - HZ[1]), np.maximum(CEIL - .3 - P[:, 1], P[:, 1] - .4)))
def adega(P): return smax(np.hypot(P[:, 0], P[:, 2]) - RB, np.maximum(DEEP - P[:, 1], P[:, 1] - CEIL), .12)
def tudo(P): return np.full(len(P), -5.)
def tabua(S, c1, c2, w=.42, ymax=.06, ymin=-.3):
    S.paint(lambda P: np.maximum(P[:, 1] - ymax, ymin - P[:, 1]), c1)
    S.paint(lambda P: np.maximum(np.abs(((P[:, 0] + 20) % w) - w / 2) - w / 2 + .035, -9) * -1 + np.where((P[:, 1] < ymax) & (P[:, 1] > ymin), 0, 9), c2)
    S.paint(lambda P: np.where((P[:, 1] < ymax) & (P[:, 1] > ymin), np.abs(np.sin(P[:, 2] * 2.2 + 1.7 * np.floor((P[:, 0] + 20) / w))) - .035, 9), c2)
    S.paint(lambda P: np.where((P[:, 1] < ymax) & (P[:, 1] > ymin), np.abs(np.sin(P[:, 0] * 34 + np.sin(P[:, 2] * 3 + np.floor((P[:, 0] + 20) / w) * 2) * 1.4)) - .09, 9), c2, soft=.25)
def redondo(S, x, y, z, w, h, col): S.rbox((x, y, z), (w, h, w), .08, col, k=.02)
def pote(S, x, y, z, r, h, vidro, tampa): S.cyl((x, y + h / 2, z), r, h, vidro, rad=r * .3, k=0); S.cyl((x, y + h + .04, z), r * .82, .1, tampa, rad=.03, k=0)
def prateleira(S, a, y, larg, prof, col, R0):  # tábua curva encostada na parede, no ângulo a
    S.add(lambda P: np.maximum(np.maximum(R0 - prof - np.hypot(P[:, 0], P[:, 2]), np.hypot(P[:, 0], P[:, 2]) - R0 - .5), np.maximum(np.abs(P[:, 1] - y) - .06, np.abs((np.arctan2(P[:, 2], P[:, 0]) - a + np.pi) % TAU - np.pi) - larg)), col, 0)
def pol(a, r, y): return (np.cos(a) * r, y, np.sin(a) * r)
def cama(S, a, r, colcha, bola, mad):
    c = pol(a, r, 0); R = rotm(ry=np.pi / 2 - a); t = R[:, 0]
    S.rbox((c[0], .28, c[2]), (1.15, .26, .62), .08, mad, k=0, R=R); S.rbox((c[0], .6, c[2]), (1.1, .16, .56), .14, colcha, k=0, R=R)
    q = V(*c) + t * .82; S.rbox((q[0], .82, q[2]), (.26, .14, .42), .13, 'fff8ea', k=0, R=R)
    for s in (1, -1): h = V(*c) + t * 1.2 * s; S.rbox((h[0], .5, h[2]), (.08, .62 if s > 0 else .45, .62), .06, mad, k=0, R=R)
    S.paint(lambda P: np.where((P[:, 1] > .5) & (P[:, 1] < .8) & (np.linalg.norm((P - V(*c))[:, [0, 2]], axis=1) < 1.25), np.hypot((((P - V(*c)) @ R)[:, 0] + 5) % .42 - .21, (((P - V(*c)) @ R)[:, 2] + 5) % .42 - .21) - .1, 9), bola)
def chao(P, ymax=.07, ymin=-.05): return np.where((P[:, 1] < ymax) & (P[:, 1] > ymin), 0., 9.)
def tapete(S, tipo, c, x=-.8, z=.0):  # um tapete por casa: nenhum desenho se repete
    U = lambda P: (P[:, 0] - x, P[:, 2] - z, np.hypot(P[:, 0] - x, P[:, 2] - z), np.arctan2(P[:, 2] - z, P[:, 0] - x)); p = lambda f, q, soft=0.: S.paint(lambda P: f(*U(P)) + chao(P), q, soft)
    if tipo == 'flor':
        p(lambda u, v, r, a: r - 1.15 - .3 * np.abs(np.cos(a * 3)), c[0]); p(lambda u, v, r, a: r - .98 - .27 * np.abs(np.cos(a * 3)), c[1]); p(lambda u, v, r, a: np.maximum(np.abs(np.sin(a * 3)) - .1, r - 1.1), c[0]); p(lambda u, v, r, a: r - .42, c[2]); p(lambda u, v, r, a: np.hypot((u + 9) % .2 - .1, (v + 9) % .2 - .1) - .035 + np.where(r < .4, 0, 9), c[3])
    elif tipo == 'concha':  # leque virado para a porta
        L = lambda u, v, r, a: (np.hypot(u, v - 1.0), np.arctan2(u, 1.0 - v)); borda = lambda q, b: q - 1.95 - .09 * np.abs(np.cos(b * 7)); p(lambda u, v, r, a: np.maximum(borda(*L(u, v, r, a)), np.abs(L(u, v, r, a)[1]) - .8), c[0]); p(lambda u, v, r, a: np.maximum(borda(*L(u, v, r, a)) + .12, np.abs(L(u, v, r, a)[1]) - .74), c[1])
        p(lambda u, v, r, a: np.maximum(np.maximum(np.abs(np.sin(L(u, v, r, a)[1] * 7)) - .16, borda(*L(u, v, r, a)) + .12), np.abs(L(u, v, r, a)[1]) - .74), c[2]); [p(lambda u, v, r, a, k=k: np.maximum(np.abs(L(u, v, r, a)[0] - k) - .035, np.abs(L(u, v, r, a)[1]) - .74), c[2]) for k in (.7, 1.25)]
    elif tipo == 'pelo':  # pele de sorvete derretido
        b = lambda a: 1.2 + .16 * np.sin(a * 3 + 1) + .1 * np.sin(a * 5) + .05 * np.sin(a * 17); p(lambda u, v, r, a: r - b(a), c[0]); p(lambda u, v, r, a: r - b(a) * .78, c[1], .12); p(lambda u, v, r, a: np.sin(a * 40 + r * 6) * np.sin(r * 22) - .55 + np.where(r < b(a), 0, 9), c[2], .3); [p(lambda u, v, r, a, i=i: np.abs((u - .7 * np.cos(i * 1.9)) * np.cos(i) + (v - .7 * np.sin(i * 1.9)) * np.sin(i)) * 3 + np.abs((v - .7 * np.sin(i * 1.9)) * np.cos(i) - (u - .7 * np.cos(i * 1.9)) * np.sin(i)) - .13, c[3 + i % 3]) for i in range(9)]
    elif tipo == 'tear':  # rede de tear, com franja
        q = lambda u, v, a, b: np.maximum(np.abs(u) - a, np.abs(v) - b); p(lambda u, v, r, a: np.maximum(q(u, v, .95, 1.72), np.abs(((u + 9) % .16) - .08) - .045), c[1]); p(lambda u, v, r, a: q(u, v, .95, 1.5), c[0]); [p(lambda u, v, r, a, k=k, w=w: np.maximum(q(u, v, .95, 1.5), np.abs(np.abs(v) - k) - w), c[i]) for k, w, i in ((1.32, .07, 2), (1.08, .05, 3), (.86, .09, 1))]; p(lambda u, v, r, a: np.abs(np.abs(u) + np.abs(v) * .9 - .5) - .06 + np.where(np.abs(v) < .75, 0, 9), c[2]); p(lambda u, v, r, a: np.abs(u) + np.abs(v) * .9 - .24, c[3])
    else:  # renda de crochê
        p(lambda u, v, r, a: r - 1.3 - .12 * np.abs(np.cos(a * 8)), c[0]); [p(lambda u, v, r, a, i=i, rr=rr, n=n, g=g: np.hypot(r - rr, (((a / TAU * n + .5 * (i % 2)) % 1) - .5) * TAU * rr / n) - g, c[1]) for i, (rr, n, g) in enumerate(((1.18, 22, .085), (.92, 15, .1), (.62, 10, .1), (.3, 6, .08)))]; p(lambda u, v, r, a: np.abs(r - 1.05) - .02, c[2]); p(lambda u, v, r, a: np.abs(r - .46) - .02, c[2])
def ladrilho(S, base, a, b, w=.62):  # ladrilho hidráulico de verdade: quatro quartos de flor formam o desenho
    q = lambda P: ((P[:, 0] + 20) % w - w / 2, (P[:, 2] + 20) % w - w / 2); g = lambda P: np.where((P[:, 1] < .06), 0., 9.); S.paint(g, base); S.paint(lambda P: g(P) + np.abs(np.hypot(np.abs(q(P)[0]) - w / 2, np.abs(q(P)[1]) - w / 2) - w * .33) - w * .055, a); S.paint(lambda P: g(P) + np.hypot(*q(P)) - w * (.13 + .07 * np.cos(4 * np.arctan2(q(P)[1], q(P)[0]))), b); S.paint(lambda P: g(P) + w / 2 - .014 - np.maximum(np.abs(q(P)[0]), np.abs(q(P)[1])), '5a4438')
def xadrez(S, a, b, w=.6): S.paint(lambda P: np.where(P[:, 1] < .06, -1., 9.), a); S.paint(lambda P: np.where((P[:, 1] < .06) & ((np.floor((P[:, 0] + P[:, 2] + 40) / w) + np.floor((P[:, 0] - P[:, 2] + 40) / w)) % 2 < .5), -1., 9.), b); S.paint(lambda P: np.where(P[:, 1] < .06, np.minimum(np.abs(((P[:, 0] + P[:, 2] + 40 + w / 2) % w) - w / 2), np.abs(((P[:, 0] - P[:, 2] + 40 + w / 2) % w) - w / 2)) - .012, 9.), '6a5a50')
def batente(S, corpo, col, alt=0., esp=.16, sai=.3):  # moldura do vão acompanhando a casca
    S.add(lambda P: np.maximum(np.maximum(arch(P, DW + esp + .12, DH + esp + .12), -arch(P, DW + .06, DH + .06)), np.maximum(np.maximum(corpo(P) - sai, -corpo(P) - .3), P[:, 2] + 1)) - .03, col, 0)
def olhal(S, corpo, y, r, col, z=0.): S.add(lambda P: np.maximum(np.abs(np.hypot(P[:, 1] - y, P[:, 2] - z) - r - .1) - .13, np.maximum(np.abs(corpo(P)) - .2, 1.5 - np.abs(P[:, 0]))) - .02, col, 0)
def fora(nome, corpo, col, jan=None, bump=None):
    S = Sculpt(nome + '_fora'); S.camadas = True; S.corpo = corpo; f = bump or corpo
    S.add(f, col, 0); S.jan = jan
    return S
def fecha(S, jan):  # oca por dentro + vão; chamado depois da casca e antes do que fica por fora dela
    b = S.corpo; S.carve(lambda P: np.maximum(b(P) + .3, -.1 - P[:, 1]), 'c8b89a', k=0); S.carve(lambda P: arch(P, DW + .05, DH + .05), 'c8b89a', k=0)
    if jan: S.carve(lambda P: furo(P, jan[0], jan[2] if len(jan) > 2 else 0., jan[1] + .03), 'c8b89a', k=0)
    S.drop = lambda c: ((np.abs(b(c) + .3) < .05) & (arch(c, DW + .12, DH + .12) > 0)) | (c[:, 1] < -.55)
def apara(corpo, W, e=.02):  # corta o túnel da porta e das janelas rente à casca, sem serrilhar
    f = np.flatnonzero(corpo(W) > e)
    if len(f):
        A = W[f]; porta_ = (np.abs(A[:, 0]) < DW + .08) & (A[:, 2] < -1.5); D = np.where(porta_[:, None], V(0, 0, 1), np.stack([-np.sign(A[:, 0]), 0 * A[:, 0], 0 * A[:, 0]], 1)); lo = np.zeros(len(f)); hi = np.full(len(f), 2.5)
        for _ in range(22): m = (lo + hi) / 2; o = corpo(A + D * m[:, None]) > e; lo = np.where(o, m, lo); hi = np.where(o, hi, m)
        W[f] = A + D * hi[:, None]
    return W
def dentro(nome, corpo, parede, jan=None):
    S = Sculpt(nome + '_dentro'); S.camadas = True; S.apara = lambda W: apara(corpo, W); S.add(tudo, parede, 0)
    S.cav = lambda P: smax(corpo(P) + .36, -P[:, 1], .05); S.carve(S.cav, parede, k=0)
    S.carve(lambda P: np.maximum(arch(P, z1=-1.5), -P[:, 1]), parede, k=0); S.carve(poco, '8a6a4a', k=0)
    if jan: S.carve(lambda P: furo(P, jan[0], jan[2] if len(jan) > 2 else 0., jan[1]), parede, k=0)
    g = np.stack(np.meshgrid(np.arange(-6, 6, .1), np.arange(.2, 9, .1), np.arange(-7, 7, .1), indexing='ij'), -1).reshape(-1, 3); q = g[corpo(g) < 0]; m = q[np.abs(q[:, 0]) < DW]; mz = m[m[:, 1] < DH]
    S.bounds = ((q[:, 0].min() + .02, -.2, mz[:, 2].min() - .05), (q[:, 0].max() - .02, q[:, 1].max() + .1, q[:, 2].max() + .1)); return S
def porao(nome, parede, chao, teto, degrau):
    S = Sculpt(nome + '_porao'); S.camadas = True; S.add(tudo, parede, 0); S.carve(adega, parede, k=0); S.carve(poco, parede, k=0)
    S.paint(lambda P: P[:, 1] - DEEP - .05, chao); S.paint(lambda P: CEIL - .05 - P[:, 1], teto)
    n = 9
    for i in range(n):
        y = -.3 + (DEEP + .3) * i / n; z = HZ[0] + RUN * (i + .5) / n
        S.rbox((sum(HX) / 2, (y + DEEP) / 2 - .1, z), ((HX[1] - HX[0]) / 2, (y - DEEP) / 2 + .1, RUN / n / 2 + .01), .03, degrau[i % 2], k=0) if y > DEEP + .05 else None
    S.bounds = ((-RB - .1, DEEP - .1, -RB - .1), (RB + .1, -.2, RB + .1)); return S
def degraus(S, cores, quina):  # chamar depois de pintar a parede: o azulejo e o tijolo da parede escorriam para a escada
    n = 9
    for i in range(n):
        y = -.3 + (DEEP + .3) * i / n; z = HZ[0] + RUN * (i + .5) / n
        if y <= DEEP + .05: continue
        f = lambda P, y=y, z=z: d_rbox(P, V(sum(HX) / 2, (y + DEEP) / 2 - .1, z), V((HX[1] - HX[0]) / 2, (y - DEEP) / 2 + .1, RUN / n / 2 + .01), .03) - .03
        S.paint(f, cores[i % 2]); S.paint(lambda P, f=f, y=y, z=z: np.maximum(f(P), np.maximum(z + RUN / n / 2 - .07 - P[:, 2], y - .1 - P[:, 1])), quina)
def porta(nome, col, desenha):  # folha da porta: dobradiça em x = -DW
    S = Sculpt(nome + '_porta'); S.camadas = True; S.add(lambda P: np.maximum(arch(P, DW - .03, DH - .03, -.09, .09), .04 - P[:, 1]) - .01, col, 0); desenha(S); return S

# ================================================================= JACA (feira)
def c_jaca(P): return d_ell(P, V(0, 2.25, 0), V(4.25, 3.9, 4.25))
def jaca_fora():
    def casca(P):
        a = ang(P); q = P - V(0, 2.25, 0); e = np.arcsin(np.clip(q[:, 1] / 3.9, -1, 1)); lin = np.floor(e / .16); n = np.maximum(np.round(26 * np.cos((lin + .5) * .16)), 3)
        u = ((a / TAU * n + .5 * (lin % 2)) % 1) - .5; v = (e / .16) % 1 - .5; return d_ell(P, V(0, 2.25, 0), V(4.25, 3.9, 4.25)) - .2 * np.clip(1 - 2.1 * np.maximum(np.abs(u), np.abs(v)) - .15, 0, 1)
    S = fora('jaca', c_jaca, 'a8ad35', bump=casca)
    S.paint(lambda P: .06 - (casca(P) * 0 + c_jaca(P)), 'd9cf57', soft=.1); S.paint(lambda P: np.sin(ang(P) * 5 + P[:, 1]) * np.sin(P[:, 1] * 1.6 + ang(P) * 2) - .55, '7f9430', soft=.5)
    fecha(S, (2.35, .62)); batente(S, c_jaca, '8a5630', sai=.42); olhal(S, c_jaca, 2.35, .62, '8a5630')
    S.cap((0, 5.9, 0), (.35, 7.2, .1), .42, '7a5230', rb=.3, k=.25); leafblade(S, (.3, 6.9, 0), (1, .5, .3), 2.4, .75, '4f8a3a', .35, '6aa548'); leafblade(S, (.2, 6.8, 0), (-.7, .6, .6), 2.1, .7, '5c9640', .4, '78b052')
    S.cyl((-2.0, 5.3, 1.5), .42, 1.9, 'b5562c', rad=.05, k=.0); S.cyl((-2.0, 6.3, 1.5), .56, .2, '8c4020', rad=.06, k=0)  # chaminé de manilha
    # toldo de chita sobre a porta
    td = lambda P: P - np.stack([0 * P[:, 0], .06 * np.cos(P[:, 0] * TAU / .5), 0 * P[:, 0]], 1); S.add(lambda P: d_rbox(td(P), V(0, 2.95, -4.75), V(1.5, .05, .8), .04, rotm(rx=-.42)), 'e23b52', 0)
    [S.paint(lambda P, x=x, z=z, c=c: np.where((np.abs(P[:, 0]) < 1.6) & (P[:, 2] < -3.95) & (P[:, 1] > 2.45), np.hypot(P[:, 0] - x, P[:, 2] - z) - .13 - .05 * np.cos(5 * np.arctan2(P[:, 2] - z, P[:, 0] - x)), 9), c) for x, z, c in ((-1.1, -4.4, 'ffd23f'), (-.4, -5.0, 'fff3e0'), (.3, -4.45, 'ffb0c4'), (1.0, -5.0, 'ffd23f'), (-1.1, -5.2, '7fd0a0'), (1.15, -4.4, 'fff3e0'))]
    for s in (1, -1): S.cap((s * 1.4, 0, -5.4), (s * 1.4, 2.62, -5.4), .07, '94612f', k=0)
    S.add(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 2]) - 5.1 - .12 * np.sin(ang(P) * 11), np.abs(P[:, 1] + .12) - .18), 'c9a87a', .02); S.paint(lambda P: np.where(P[:, 1] < .1, np.minimum(np.abs(((rad(P) + .0) % .55) - .27) * -1 + .245, np.abs(np.sin(ang(P) * 14 + 3 * np.floor(rad(P) / .55))) - .06), 9), '96774f')
    for x, h, c in ((2.2, .62, 'd8432f'), (2.75, .5, 'f2b42c')): S.ell((x, h * .7, -4.3 + (x - 2.2) * .8), (.42, .4, .42), c, k=0)   # frutas no degrau
    S.rbox((-2.4, .42, -4.35), (.7, .1, .3), .05, 'b9834c', k=0, R=rotm(ry=-.5)); [S.cap((-2.4 + q * .5, 0, -4.35 - q * .27), (-2.4 + q * .5, .4, -4.35 - q * .27), .08, '7c4f2e', k=0) for q in (1, -1)]
    return S
def jaca_dentro():
    S = dentro('jaca', c_jaca, 'f4c84e', (2.35, .62))
    S.paint(lambda P: np.abs(np.sin(ang(P) * 21 + np.sin(P[:, 1] * 2.2) * 1.2)) - .22, 'e2a530', soft=.4); S.paint(lambda P: np.where(P[:, 1] > .1, np.sin(ang(P) * 6) * np.sin(P[:, 1] * 2.4 + 1) - .7, 9), 'fbe08a', soft=.4)
    tabua(S, 'b9834c', '7c4f2e'); tapete(S, 'flor', ['c8402f', 'ff9ab0', 'ffd23f', '8a4a2c'])
    for i in range(7):  # gomos: caroço dourado pendurado no teto
        a = i * TAU / 7 + .3; S.ell(pol(a, 1.55, 5.0), (.34, .6, .34), 'ffd95c', k=.25)
    cama(S, 2.55, 2.45, 'e23b52', 'ffe08a', '8a5630')
    # fogão de lenha azulejado, com panela, no fundo à esquerda
    c = pol(1.55, 2.75, .55); S.rbox(c, (.95, .6, .55), .08, 'f4ead2', k=0); S.paint(lambda P: np.where((np.abs(P[:, 0] - c[0]) < 1) & (np.abs(P[:, 2] - c[2]) < .7) & (P[:, 1] < 1.08) & (P[:, 1] > .1), np.abs(np.hypot((P[:, 0] + 9) % .4 - .2, (P[:, 1] + 9) % .4 - .2) - .12) - .03, 9), '2f5fae')
    S.carve(lambda P: arch(P, .3, .55, 1.9, 2.6, c[0], .2), '2a1c18', k=0); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] - c[0], P[:, 1] - .3) - .2, P[:, 2] - 2.75), 'ff8a2a', soft=.15)
    S.rbox((c[0], 1.18, c[2]), (1.0, .06, .6), .04, '4a4048', k=0); S.cyl((c[0] - .4, 1.45, c[2] - .1), .32, .42, 'c84a30', rad=.08, k=0); S.cyl((c[0] - .4, 1.68, c[2] - .1), .34, .07, 'e8dcc0', rad=.03, k=0); S.cap((c[0] + .45, 1.2, c[2] + .1), (c[0] + .45, 4.6, c[2] + .1), .2, 'b5562c', k=0)
    for y in (1.75, 2.75):
        prateleira(S, -2.2, y, .42, .5, '8a5630', 3.35 if y < 2 else 3.45)
        for i, (col, t) in enumerate((('e8682f', 'fff0d0'), ('c23050', 'ffd23f'), ('f2b42c', '2f8f86'), ('7fae3f', 'fff0d0'))): pote(S, *pol(-2.2 - .32 + i * .21, 3.05 if y < 2 else 3.2, y + .05), .17, .34, col, t)
    S.ell(pol(1.0, 2.62, .32), (.5, .36, .5), 'ffd95c', k=.02); S.ell(pol(.55, 2.75, .3), (.42, .34, .42), 'ffcf45', k=.02)   # pufe de gomo
    return S
def jaca_porao():
    S = porao('jaca', '8a5c38', 'a8794c', '6c4528', ['b9834c', 'a06d3c'])
    S.paint(lambda P: np.where((P[:, 1] > DEEP + .1) & (P[:, 1] < CEIL - .1), np.sin(P[:, 1] * 5 + np.sin(ang(P) * 5) * .8) - .72, 9), '6e4629', soft=.5); [S.paint(lambda P, a=a, y=y: np.linalg.norm((P - V(*pol(a, RB, y))) * V(1, 1.4, 1), axis=1) - .2, 'c0a078') for a, y in ((2.2, -2), (3.3, -3.1), (4.1, -1.8), (5.2, -2.6), (2.9, -2.6), (4.7, -3.2))]; degraus(S, ['b9834c', 'a06d3c'], 'dcae74')
    for a in (1.9, 2.7, 3.6, 4.4): rope(S, bend([pol(a, RB + .1, CEIL), pol(a + .1, RB - .25, -1.9), pol(a - .06, RB - .12, -2.7)]), .13, .04, 'c9a87a', k=.05)
    for y in (-3.0, -2.15):
        prateleira(S, 2.75, y, .75, .55, 'b9834c', RB)
        for i in range(7): pote(S, *pol(2.75 - .62 + i * .205, RB - .28, y + .05), .19, .42 + .1 * (i % 2), ['ff9a3c', 'd6284e', 'ffd23f', '8ec04a', 'c86adf', 'ff6a5a', 'f4c84e'][(i + (3 if y > -2.5 else 0)) % 7], ['fff0d0', 'c8402f'][i % 2])
    redondo(S, *pol(4.1, 2.2, DEEP + .38), .42, .38, 'c98a4a'); redondo(S, *pol(4.55, 2.25, DEEP + .34), .36, .34, 'b9834c'); S.ell(pol(4.1, 2.2, DEEP + .95), (.3, .28, .3), 'd8432f', k=0); S.ell(pol(4.3, 2.2, DEEP + .9), (.24, .24, .24), 'f2b42c', k=0)
    return S
def jaca_porta():
    def d(S):
        S.paint(lambda P: np.abs(((P[:, 0] + 3) % .37) - .185) - .02, '8a3a24'); [S.rbox((0, y, -.02), (.66, .09, .12), .03, '8a5630', k=0) for y in (.5, 1.55)]
        for i in range(5): S.ell((.1 * np.cos(i * 1.257), 1.98 + .1 * np.sin(i * 1.257), -.1), (.07, .07, .05), 'ffd23f', k=.02)
        S.ell((.5, 1.05, -.15), (.08, .08, .08), 'f2b42c', k=0); S.ell((.5, 1.05, .15), (.08, .08, .08), 'f2b42c', k=0)
    return porta('jaca', 'c8603a', d)

# ================================================================= PEIXE (igarapé): a porta é a boca
def c_peixe(P): return smin(d_ell(P, V(0, 2.1, .4), V(4.0, 3.4, 4.9)), d_ell(P, V(0, 1.9, -3.4), V(2.3, 2.1, 1.7)), .8)
def peixe_fora():
    S = fora('peixe', c_peixe, '3f9a86')
    sc = lambda P: (((P[:, 2] + 20) / .62) % 1, ((np.arctan2(P[:, 1] - 2.1, P[:, 0]) * 3.6 / .62 + .5 * (np.floor((P[:, 2] + 20) / .62) % 2)) % 1) - .5)
    S.paint(lambda P: np.where(P[:, 2] > -1.9, np.abs(np.hypot(sc(P)[1] * 1.0, sc(P)[0] - .1) - .62) - .07, 9), '1f6a60', soft=.05); S.paint(lambda P: np.where(P[:, 2] > -1.9, np.hypot(sc(P)[1], sc(P)[0] - .35) - .2, 9), '7fd0a8', soft=.25)
    S.paint(lambda P: 1.5 + .25 * np.sin(P[:, 2] * 2) - P[:, 1] * -1 - 2.6, 'f6e7b0', soft=.4)
    for z in (-.6, 1.3, 3.0): S.paint(lambda P, z=z: np.maximum(np.abs(P[:, 2] - z - .3 * np.sin(P[:, 1] * 2)) - .2, 2.3 - P[:, 1]), '1c3f46', soft=.12)
    fecha(S, (2.1, .55, .6))
    S.add(lambda P: np.maximum(np.maximum(arch(P, DW + .5, DH + .42), -arch(P, DW + .06, DH + .06)), np.maximum(-4.95 - P[:, 2], P[:, 2] + 4.1)) - .12, 'ff9a7a', .15)   # beiço
    olhal(S, c_peixe, 2.1, .55, 'c9a050', .6)
    for s in (1, -1):  # olhão, barbatana
        S.ell((s * 1.85, 3.9, -3.0), (.72, .78, .7), 'fffdf2', k=.05); S.ell((s * 2.1, 4.0, -3.45), (.4, .48, .35), 'f2b42c', k=0); S.ell((s * 2.17, 4.03, -3.66), (.24, .32, .22), '161c22', k=0); S.ell((s * 2.05, 4.2, -3.86), (.09, .1, .06), 'ffffff', k=0)
        for i in range(4): S.cap((s * 3.6, 1.2, -1.2 + i * .1), (s * (5.0 + .15 * i), .55 + i * .5, -.3 + i * .45), .16, ['f28a3c', 'ffb45a'][i % 2], rb=.09, k=.1)
        for i in range(5): t = i / 4 * 2 - 1; S.cap((0, 2.4, 4.9), (0, 2.6 + s * (1.0 + 1.5 * abs(t) ** .5) + t * .3, 7.4 + t * .2 - .3 * (i % 2)), .3, ['f28a3c', 'ffb45a'][i % 2], rb=.14, k=.16)
    for i in range(8): z = -1.6 + i * .62; S.cap((0, 5.15 - .06 * (i - 3) ** 2 * .4, z), (0, 6.55 - .12 * abs(i - 2.5) ** 1.5, z + .55), .17, ['f28a3c', 'ffb45a'][i % 2], rb=.08, k=.1)
    # trapiche de tábua em volta e boia
    S.add(lambda P: np.maximum(d_rbox(P, V(0, -.12, -.4), V(4.6, .14, 5.7), .12), np.hypot(P[:, 0] / 4.6, (P[:, 2] + .2) / 5.7) - 1.16), 'a9764a', .0); S.paint(lambda P: np.where(P[:, 1] < .06, .03 - np.abs(((P[:, 2] + 20) % .5) - .25) * 1, 9) * 1 + 0, '6c4528') if False else S.paint(lambda P: np.where(P[:, 1] < .06, np.abs(((P[:, 2] + 20) % .5) - .25) - .025, 9), '6c4528')
    S.torus((2.3, .5, -5.0), .42, .15, 'e2432f', k=0, R=rotm(rx=1.3)); S.paint(lambda P: np.where(np.linalg.norm(P - V(2.3, .5, -5.0), axis=1) < .7, np.sin(4 * np.arctan2(P[:, 1] - .5, P[:, 0] - 2.3)) - .1, 9), 'fff8ea')
    for s in (1, -1): S.cap((s * 1.9, -.5, -5.6), (s * 1.9, 1.5, -5.6), .13, '7c4f2e', k=0); S.ell((s * 1.9, 1.6, -5.6), (.2, .16, .2), 'f2e2b0', k=0)
    return S
def peixe_dentro():
    S = dentro('peixe', c_peixe, 'e2bd78', (2.1, .55, .6)); tr = lambda P: (np.sin(P[:, 2] * 15) * np.sin(np.arctan2(P[:, 1], P[:, 0]) * 34))
    S.paint(lambda P: tr(P) - .1, 'c99a52', soft=.3); tabua(S, '6fa3a8', '3f6a72')
    for z in (-2.4, -1.1, .2, 1.5, 2.8, 4.0):  # costelas de madeira clara
        S.add(lambda P, z=z: np.maximum(np.maximum(-(c_peixe(P) + .62), c_peixe(P) + .2), np.abs(P[:, 2] - z) - .12) + np.where(P[:, 1] < .1, 1, 0), 'f6ead0', .05)
    cama(S, 1.57, 3.3, '2f7fae', 'bfe8f0', '7c4f2e'); tapete(S, 'concha', ['e8806a', 'ffe2cc', 'f2a88e'], z=.1)
    for i in range(6): t = i / 5; S.cap(pol(2.75 - .3 + .0, 2.85, .1), pol(2.75 - .3, 2.85, .1 + .02), .02, '7c4f2e', k=0) if False else None
    c = pol(2.75, 2.75, .45); S.cyl(c, .5, .9, 'b5562c', rad=.1, k=0); S.torus((c[0], .92, c[2]), .4, .08, '8c4020', k=.02); S.ell((c[0], .86, c[2]), (.36, .05, .36), '6fc4d8', k=0)   # pote d'água
    for i, (col, dx) in enumerate((('c8402f', 0.), ('2f7fae', .28))): a = 3.75 + dx * .5; S.cap(pol(a, 2.72, .1), pol(a, 3.0, 2.3), .06, 'b9834c', k=0); S.ell(pol(a, 3.02, 2.55), (.18, .5, .18), col, k=.03)   # remos
    prateleira(S, .15 + 3.0, 2.0, .3, .5, '7c4f2e', 3.4); [S.ell(pol(2.95 + i * .13, 3.15, 2.2), (.15, .16, .15), q, k=0) for i, q in enumerate(('ffb0c4', 'fff4dc', 'f2b42c'))]
    S.ell(pol(-.75, 2.75, .3), (.5, .34, .5), '4f8a5a', k=.02); S.paint(lambda P: np.where(np.linalg.norm(P - V(*pol(-.75, 2.75, .3)), axis=1) < .75, np.sin(P[:, 0] * 11) * np.sin(P[:, 2] * 11) - .4, 9), '2c5f3c', soft=.2)
    return S
def peixe_porao():
    S = porao('peixe', '2c7f96', 'e6cf98', '1f5f78', ['c99a62', 'b0824c'])
    f = lambda P: (((ang(P) * RB / .46) % 1) - .5, (((P[:, 1] + 20) / .46) % 1) - .5); S.paint(lambda P: np.where((P[:, 1] > DEEP + .12) & (P[:, 1] < CEIL - .08), np.maximum(np.abs(f(P)[0]), np.abs(f(P)[1])) * -1 + .455, 9), 'cfeef0'); S.paint(lambda P: np.where((P[:, 1] > DEEP + .12) & (P[:, 1] < CEIL - .08), np.abs(np.hypot(f(P)[0], f(P)[1]) - .27) - .05, 9), '7fd0dc'); degraus(S, ['c99a62', 'b0824c'], 'f0dcb0')
    for a in (2.35, 3.3, 4.25):  # escotilhas com peixe passando
        c = pol(a, RB - .04, -2.35); R = rotm(ry=-a + np.pi / 2) @ rotm(rx=np.pi / 2); S.torus(c, .62, .13, 'd8a23c', k=0, R=R); S.paint(lambda P, c=c: np.linalg.norm(P - V(*c), axis=1) - .56, '0f4a66'); S.paint(lambda P, c=c: np.linalg.norm(P - V(*c) - V(0, .18, 0), axis=1) - .36, '2a86a8', soft=.3)
        t = V(-np.sin(a), 0, np.cos(a)); S.paint(lambda P, c=c, t=t: d_ell(np.stack([(P - V(*c)) @ t, P[:, 1] - c[1], 0 * P[:, 0]], 1), V(0, 0, 0), V(.26, .15, 1)) + np.where(np.linalg.norm(P - V(*c), axis=1) < .56, 0, 9), 'ffa04a'); S.paint(lambda P, c=c, t=t: np.where(np.linalg.norm(P - V(*c), axis=1) < .56, np.maximum(np.abs(P[:, 1] - c[1]) - (-((P - V(*c)) @ t) - .2), -((P - V(*c)) @ t) - .42), 9), 'ffa04a')
    S.carve(lambda P: np.hypot(P[:, 0] + 1.0, P[:, 2] - .7) - 1.0 if False else d_ell(P, V(-1.0, DEEP, .8), V(.95, .1, .95)), '5fd0dc', k=.03); S.torus((-1.0, DEEP + .02, .8), 1.02, .12, 'f4ead2', k=0); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] + 1.0, P[:, 2] - .8) - .93, P[:, 1] - DEEP - .1), '3fb4cc')
    [S.ell(pol(a, 2.5, DEEP + .1), (.26, .16, .22), q, k=0) for a, q in ((4.9, 'ffb0c4'), (5.15, 'fff4dc'), (2.0, 'f2b42c'))]; S.paint(lambda P: np.where(P[:, 1] < DEEP + .04, np.sin(P[:, 0] * 9) * np.sin(P[:, 2] * 9 + 1) - .8, 9), 'fff4dc', soft=.1)
    return S
def peixe_porta():
    def d(S):  # língua: a porta é a língua do peixe
        S.paint(lambda P: np.abs(P[:, 0]) - .035 - .0 * P[:, 1], 'b8364a', soft=.1); S.paint(lambda P: np.sin(P[:, 0] * 14) * np.sin(P[:, 1] * 12) - .72, 'ff9aa6', soft=.2); S.torus((.42, 1.05, -.14), .13, .04, 'd8a23c', k=0, R=rotm(rx=1.57)); S.torus((.42, 1.05, .14), .13, .04, 'd8a23c', k=0, R=rotm(rx=1.57))
    return porta('peixe', 'e85a6a', d)

# ================================================================= IGLU (freezer): a entrada é uma geladeira velha
def c_iglu(P): return d_ell(P, V(0, .2, 0), V(4.2, 4.3, 4.2))
def geladeira(P): return d_rbox(P, V(0, 1.75, -4.0), V(1.3, 1.9, .9), .3)
def bloco(P, r0=4.2):
    y = np.clip(P[:, 1], -.5, 4.45); e = np.arcsin(np.clip((y - .2) / 4.3, -1, 1)); l = np.floor(e / .235); n = np.maximum(np.round(17 * np.cos((l + .5) * .235)), 3); u = ((ang(P) / TAU * n + .5 * (l % 2)) % 1); v = (e / .235) % 1
    return np.minimum(np.minimum(u, 1 - u) * TAU * r0 * np.cos((l + .5) * .235) / n, np.minimum(v, 1 - v) * .235 * r0), l * 7 + np.floor(ang(P) / TAU * n + .5 * (l % 2))
def iglu_fora():
    S = fora('iglu', c_iglu, 'd6ecf8', bump=lambda P: c_iglu(P) + .13 * np.clip(1 - bloco(P)[0] / .1, 0, 1)); S.paint(lambda P: bloco(P)[0] - .06, '7fb4d8', soft=.05); S.paint(lambda P: .5 - ((bloco(P)[1] * .618) % 1) * .9, 'eef8ff', soft=.6)
    S.add(geladeira, 'f6f2e4', 0); S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 2.95) - .05, geladeira(P) - .03), '2f8f86'); b = lambda P: np.minimum(c_iglu(P), geladeira(P)); S.corpo = b; fecha(S, (1.7, .6)); S.carve(lambda P: np.maximum(geladeira(P) + .25, np.abs(P[:, 0]) - DW - .05), 'c8dce8', k=0) if False else None
    S.add(lambda P: np.maximum(np.maximum(arch(P, DW + .22, DH + .2), -arch(P, DW + .05, DH + .05)), np.abs(P[:, 2] + 4.9) - .12) - .03, '2f8f86', 0)
    S.rbox((0, 3.2, -4.92), (.55, .12, .06), .05, 'c9ced8', k=0); S.ell((.95, 3.2, -4.92), (.1, .1, .08), 'e2432f', k=0); [S.ell((s * .95, y, -4.9), (.13, .13, .06), q, k=0) for s, y, q in ((1, 2.4, 'f2b42c'), (-1, 1.9, '7fae3f'), (1, 1.2, 'c86adf'), (-1, .9, 'e2432f'))]   # ímãs
    olhal(S, c_iglu, 1.7, .6, 'a8d4ee')
    S.add(lambda P: smax(d_ell(P, V(0, .32, 0), V(4.3, 4.35, 4.3)), -(P[:, 1] - 3.55 - .3 * np.sin(ang(P) * 5) - .16 * np.sin(ang(P) * 9 + 1)), .1), 'ffffff', .05); S.ell((0, 3.75, -4.1), (1.35, .28, .95), 'ffffff', k=.08)
    [S.cap((x, 3.62, -5.0), (x, 3.62 - h, -5.02), .1, 'bfe4f8', rb=.02, k=.03) for x, h in ((-1.0, .5), (-.6, .3), (-.2, .42), (.3, .26), (.75, .55), (1.08, .35))]
    S.cap((0, 4.4, .2), (0, 5.4, .2), .1, 'e2b070', k=0); S.rbox((0, 6.15, .2), (.48, .85, .24), .23, 'ff7aa0', k=0); S.paint(lambda P: np.where((P[:, 1] > 6.2 + .12 * np.sin(P[:, 0] * 9)) & (np.abs(P[:, 2] - .2) < .4), -1., 9.), '7a4630'); [S.ell((x, y, z), (.05, .1, .05), q, k=0, R=rotm(rz=x * 5)) for x, y, z, q in ((-.25, 6.6, -.04, 'ffd23f'), (.2, 6.75, -.04, '7fd0f0'), (.05, 6.4, -.04, 'fff'* 2))]
    S.add(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 2] * .94) - 5.3 - .3 * np.sin(ang(P) * 4 + 1), np.abs(P[:, 1] + .16) - .2) - .06, 'eef7ff', .15); S.rbox((0, .02, -5.55), (1.0, .07, .5), .05, 'e2432f', k=0); S.paint(lambda P: np.where((np.abs(P[:, 0]) < 1.02) & (P[:, 2] < -5.0) & (P[:, 1] < .15), np.abs(((P[:, 2] + 20) % .3) - .15) - .05, 9), 'fff8ea')
    return S
def iglu_dentro():
    b = lambda P: np.minimum(np.minimum(c_iglu(P), geladeira(P)), d_rbox(P, V(0, 1.75, -3.2), V(1.3, 1.9, 1.7), .3)); S = dentro('iglu', b, 'cfe8f8', (1.7, .6)); S.paint(lambda P: np.where(P[:, 2] > -3.6, bloco(P)[0] - .05, 9), '8cc0e2', soft=.05); S.paint(lambda P: np.where(P[:, 2] > -3.6, .5 - ((bloco(P)[1] * .618) % 1) * .9, 9), 'e8f6ff', soft=.6); S.paint(lambda P: P[:, 2] + 3.7, 'f4f8f4')
    tabua(S, 'f0d2a0', 'c99a62', w=.5)   # chão de palito de picolé
    tapete(S, 'pelo', ['ff8fb0', 'ffb8cc', 'ffd6e2', '7fd0f0', 'ffd23f', '8ee0a0'], z=.1)
    c = pol(1.6, 3.0, 0); [S.rbox((c[0], y, c[2]), (1.3, h, .68), .1, q, k=0) for y, h, q in ((.2, .2, '6a3c28'), (.5, .16, 'fff4e6'), (.78, .16, 'ff9ab8'))]; S.rbox((c[0] + .95, 1.02, c[2]), (.28, .15, .45), .13, 'ffffff', k=0)   # cama-sanduíche de sorvete
    for a in (2.6, 3.5): p = pol(a, 3.15, 0); S.cap((p[0], 0, p[2]), (p[0], 1.0, p[2]), .09, 'e2b070', k=0); S.ell((p[0], 1.45, p[2]), (.42, .5, .42), ['8ee0c0', 'ffb0c8'][a > 3], k=0); S.ell((p[0], 1.85, p[2]), (.33, .33, .33), ['fff4e6', 'ffd23f'][a > 3], k=.05)   # abajur de casquinha
    c = pol(3.05, 3.1, .5); S.rbox(c, (.45, .5, .8), .08, 'bfe4f8', k=0); [S.ell((c[0] + .05, 1.12, c[2] + z), (.2, .16, .2), q, k=0) for z, q in ((-.45, 'ff7aa0'), (0, 'fff4e6'), (.45, '7a4630'))]
    for i in range(11): a = i * TAU / 11; S.cap(pol(a, 1.2 + .5 * (i % 3), 4.6 - .4 * (i % 3)), pol(a, 1.2 + .5 * (i % 3), 3.75 - .3 * (i % 2)), .13, 'dff4ff', rb=.02, k=.06)
    redondo(S, *pol(-.55, 2.95, .3), .4, .3, 'dff4ff'); return S
def iglu_porao():
    S = porao('iglu', '9fd0ee', 'dceefa', '7fb8e0', ['eaf6ff', 'c8e4f6']); S.paint(lambda P: np.where((P[:, 1] > DEEP + .1) & (P[:, 1] < CEIL - .1), np.sin(ang(P) * 9 + np.sin(P[:, 1] * 4)) * np.sin(P[:, 1] * 3 + ang(P) * 2) - .5, 9), 'd4eefc', soft=.4); degraus(S, ['eaf6ff', 'c8e4f6'], 'ffffff')
    sab = ['ffd23f', 'b8e07a', '5a3a8a', '8ee0c0', '7fd0f0']  # maracujá, limão, açaí, menta e céu-azul
    for i in range(5):  # cubas de sorvete com bola
        p = pol(2.05 + i * .48, 2.4, DEEP + .42); S.cyl(p, .5, .84, 'e8eef4', rad=.08, k=0); S.torus((p[0], p[1] + .4, p[2]), .46, .06, 'b8c4d0', k=0); S.ell((p[0], p[1] + .42, p[2]), (.42, .3, .42), sab[i], k=0); S.ell((p[0] + .1, p[1] + .66, p[2]), (.24, .2, .24), sab[i], k=.05)
    for i in range(12): a = i * 2.4; r = .7 + 1.9 * ((i * .37) % 1); S.cap(pol(a, r, CEIL + .1), pol(a, r, CEIL - .35 - .45 * ((i * .61) % 1)), .17, ['e2b070', 'dff4ff'][i % 2], rb=.02, k=.04) if not (.4 < pol(a, r, 0)[0] < 2.5 and pol(a, r, 0)[2] > -1.9) else None
    prateleira(S, 3.0, -2.1, .7, .42, 'c99a62', RB); [S.cap(pol(3.0 - .55 + i * .22, RB - .22, -2.02), pol(3.0 - .55 + i * .22, RB - .22, -1.6), .05, 'e2b070', rb=.17, k=0) for i in range(6)]
    redondo(S, *pol(4.6, 2.3, DEEP + .35), .4, .36, 'dff4ff'); return S
def iglu_porta():
    def d(S):  # porta de geladeira azul-piscina com puxador
        S.paint(lambda P: np.maximum(np.abs(P[:, 1] - 1.62) - .03, .0 - P[:, 1]), '4a7f86'); S.rbox((.5, 1.15, -.2), (.06, .34, .06), .05, 'd8dee6', k=0); S.rbox((.5, 1.9, -.2), (.06, .16, .06), .05, 'd8dee6', k=0); S.ell((-.3, 1.95, -.1), (.2, .13, .04), 'fff8ea', k=0); S.paint(lambda P: np.where(P[:, 2] > .05, -1., 9.), 'f4f8f4'); [S.rbox((0, y, .2), (.55, .05, .14), .04, 'd8dee6', k=0) for y in (.5, 1.2)]; [S.cyl((x, .75, .2), .1, .4, q, rad=.04, k=0) for x, q in ((-.3, 'ff9a3c'), (0, 'fff8ea'), (.28, '7fae3f'))]
    return porta('iglu', '7fd0c4', d)

# ================================================================= CHAPÉU (sertão): casa de barro com chapéu de couro
def c_chapeu(P): return smax(np.hypot(P[:, 0], P[:, 2]) - 3.95 + .06 * P[:, 1], np.abs(P[:, 1] - 1.6) - 2.6, .3)
def xilo(P, f=1.): return np.abs(np.sin(ang(P) * 13 * f + np.sin(P[:, 1] * 2.4 + ang(P) * 3) * 1.1)) - .12
def chapeu_fora():
    S = fora('chapeu', c_chapeu, 'e9d3a4'); S.paint(lambda P: np.maximum(xilo(P), 1.9 - P[:, 1] + .5 * np.sin(ang(P) * 7)), K, soft=.06); S.paint(lambda P: np.maximum(np.minimum(np.abs(((P[:, 1] + 9) % .52) - .26) - .03, np.abs(np.sin(ang(P) * 12 + 1.57 * (np.floor((P[:, 1] + 9) / .52) % 2))) - .05), P[:, 1] - 1.0 - .35 * np.sin(ang(P) * 5)), '8a4a2c')
    S.paint(lambda P: np.maximum(P[:, 1] - .45, -9), 'c8603a', soft=.03); fecha(S, (1.9, .58)); batente(S, c_chapeu, '2e7f86', sai=.22); olhal(S, c_chapeu, 1.9, .58, '2e7f86')
    # chapéu: copa amassada, aba virada na frente e atrás, estrela e moedas
    S.add(lambda P: smax(d_ell(P, V(0, 4.0, 0), V(3.3, 2.5, 3.1)), 4.05 - P[:, 1], .08), '9a5a30', 0); S.carve(lambda P: d_ell(P, V(0, 6.75, 0), V(.55, .7, 2.6)), '7c4524', k=.35)
    aba = lambda P: 4.05 + np.clip((P[:, 2] ** 2 * .16 - P[:, 0] ** 2 * .035), -.7, 2.1); S.add(lambda P: smax(np.abs(P[:, 1] - aba(P)) * .72 - .1, np.hypot(P[:, 0] / 5.4, P[:, 2] / 4.55) * 4.7 - 4.7, .08), 'a8683a', .05)
    S.torus((0, 4.32, 0), 3.2, .16, '5a3018', k=.02, R=None); S.paint(lambda P: np.where((P[:, 1] > 3.5), np.abs(np.hypot(P[:, 0] / 5.4, P[:, 2] / 4.55) - .93) - .018, 9), 'f0d8a0'); S.paint(lambda P: np.where(P[:, 1] > 4.6, np.abs(np.sin(ang(P) * 8)) - .05 + np.where((P[:, 1] > 5.7), 9, 0), 9), 'f0d8a0')
    def estrela(P, c, r): q = P - V(*c); a = np.arctan2(q[:, 1], q[:, 0]); return np.maximum(np.hypot(q[:, 0], q[:, 1]) - r * (.62 + .38 * np.cos(5 * (a - np.pi / 2)) ** 1), np.abs(q[:, 2]) - .09)
    for x, r, y in ((0, .62, 5.45), (-1.25, .4, 5.2), (1.25, .4, 5.2)): S.add(lambda P, x=x, r=r, y=y: estrela(P, (x, y, -4.3 + .1 * abs(x)), r) - .03, 'f6e0a0', 0)
    for i in range(9): t = (i - 4) / 4; S.ell((t * 2.4, 4.52 + .02 * i % 2, -3.42 + .55 * t * t), (.15, .15, .06), 'f2b42c', k=0)
    S.add(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 2]) - 4.95 - .1 * np.sin(ang(P) * 9), np.abs(P[:, 1] + .14) - .2) - .03, 'b5744a', .02); S.paint(lambda P: np.where(P[:, 1] < .1, np.abs(np.sin(P[:, 0] * 5 + np.sin(P[:, 2] * 4))) - .08, 9), '7c4524', soft=.05)
    p = V(-2.7, .0, -3.7); S.ell((p[0], .55, p[2]), (.42, .5, .42), 'c8603a', k=0); S.cyl((p[0], 1.1, p[2]), .2, .3, 'a84a2c', rad=.05, k=.05); S.cap((p[0], 1.1, p[2]), (p[0], 2.1, p[2]), .18, '4f8a4a', k=0); [S.cap((p[0], 1.55, p[2]), (p[0] + s * .42, 1.6, p[2]), .13, '4f8a4a', k=.05) or S.cap((p[0] + s * .42, 1.6, p[2]), (p[0] + s * .42, 2.0, p[2]), .13, '4f8a4a', k=.05) for s in (1, -1)]; S.ell((p[0], 2.32, p[2]), (.17, .12, .17), 'e23b52', k=0)
    S.cap((1.5, 3.5, -3.95), (3.2, 3.5, -3.0), .05, K, k=0); [S.rbox((1.65 + i * .4, 3.12, -3.98 + i * .23), (.17, .32, .03), .02, q, k=0, R=rotm(ry=-.5)) for i, q in enumerate(('c8402f', 'f2b632', '2e7f86', 'f3e6c8'))]
    return S
def chapeu_dentro():
    S = dentro('chapeu', c_chapeu, 'e0b888', (1.9, .58)); S.paint(lambda P: np.where(P[:, 1] > 1.2, xilo(P, 1.4) - .0, 9), 'b98a5c', soft=.15); S.paint(lambda P: np.where((P[:, 1] < 1.0 + .06 * np.sin(ang(P) * 20)) & (P[:, 1] > .05), -1., 9.), '2e7f86'); S.paint(lambda P: np.abs(P[:, 1] - 1.08) - .06, K)
    S.paint(lambda P: 3.75 - P[:, 1], '9a5a30'); S.paint(lambda P: np.where(P[:, 1] > 3.7, np.abs(np.sin(P[:, 0] * 4)) - .1, 9), '5a3018'); ladrilho(S, 'e8d2a4', 'b8482f', '2e7f86'); tapete(S, 'tear', ['f3e6c8', 'c8402f', '241c22', 'f2b632'], z=-.1)
    [S.cap((-3.4, 3.72, z), (3.4, 3.72, z), .14, '6c4528', k=0) for z in (-2, -.7, .7, 2)]
    cama(S, 1.6, 2.75, 'f2b632', 'c8402f', '6c4528')
    c = pol(2.75, 2.95, 0); S.rbox((c[0], .35, c[2]), (.45, .35, .45), .06, '6c4528', k=0); S.cyl((c[0], 1.05, c[2]), .36, .7, 'c8603a', rad=.08, k=0); S.cyl((c[0], 1.72, c[2]), .33, .6, 'd8764a', rad=.08, k=0); S.cyl((c[0], 2.08, c[2]), .37, .12, 'a84a2c', rad=.04, k=0); S.ell((c[0] + .36, .85, c[2] - .1), (.09, .07, .07), 'f2e2b0', k=0)   # filtro de barro
    a0 = 3.65; S.cap(pol(a0 - .45, 3.35, 2.75), pol(a0 + .45, 3.35, 2.75), .04, K, k=0); [S.add(lambda P, a=a, q=q: d_rbox(P, V(*pol(a, 3.3, 2.38)), V(.24, .33, .03), .02, rotm(ry=np.pi / 2 - a)), q, 0) for a, q in ((a0 - .32, 'f3e6c8'), (a0 - .12, 'f2b632'), (a0 + .08, 'c8402f'), (a0 + .28, '7fb0a8'))]   # cordel no barbante
    c = pol(3.65, 2.95, .42); S.rbox(c, (.45, .42, .75), .06, '6c4528', k=0); S.cyl((c[0], 1.0, c[2]), .13, .3, 'c9ced8', rad=.04, k=0); S.ell((c[0], 1.32, c[2]), (.08, .17, .08), 'ffb02a', k=0)
    redondo(S, *pol(-.55, 2.95, .3), .36, .3, '8a5630'); return S
def chapeu_porao():
    S = porao('chapeu', 'b5744a', 'c88a58', '8a5030', ['d8a070', 'c08a58']); S.paint(lambda P: np.where((P[:, 1] > DEEP + .08) & (P[:, 1] < CEIL - .08), np.minimum(np.abs(((P[:, 1] + 20) % .4) - .2) - .025, np.abs(np.sin(ang(P) * 11 + 1.57 * (np.floor((P[:, 1] + 20) / .4) % 2))) - .05), 9), '7c4524'); degraus(S, ['d8a070', 'c08a58'], 'f0c896')
    S.carve(lambda P: smax(np.hypot(P[:, 0] + 1.05, P[:, 2] - .6) - 1.15, np.maximum(DEEP - .09 - P[:, 1], P[:, 1] - DEEP - .5), .02), '2a8a9a', k=.0); S.torus((-1.05, DEEP + .1, .6), 1.25, .2, 'e0b888', k=0); S.paint(lambda P: np.maximum(np.hypot(P[:, 0] + 1.05, P[:, 2] - .6) - 1.1, P[:, 1] - DEEP - .02), '2f9fb4'); S.paint(lambda P: np.maximum(np.abs(np.sin(np.hypot(P[:, 0] + 1.3, P[:, 2] - .4) * 11)) - .15, np.maximum(np.hypot(P[:, 0] + 1.05, P[:, 2] - .6) - 1.1, P[:, 1] - DEEP - .02)), '8ee0e6', soft=.2)
    for i, (a, h) in enumerate(((3.9, .8), (4.35, .6), (4.75, .9), (2.05, .7))): p = pol(a, 2.32, DEEP); S.ell((p[0], DEEP + h * .55, p[2]), (h * .5, h * .58, h * .5), ['c8603a', 'd8925a', 'a84a2c', 'd8764a'][i], k=0); S.cyl((p[0], DEEP + h * 1.15, p[2]), h * .24, h * .28, ['c8603a', 'd8925a', 'a84a2c', 'd8764a'][i], rad=.04, k=.05); S.paint(lambda P, p=p, h=h: np.where(np.linalg.norm(P - V(p[0], DEEP + h * .55, p[2]), axis=1) < h * .7, np.abs(P[:, 1] - DEEP - h * .6 - .05 * np.sin(ang(P - V(*p)) * 8)) - .035, 9), K)
    # pintura de bicho na parede, em xilogravura: sol e peixe-boi
    for a, y in ((2.9, -2.1),): c = V(*pol(a, RB, y)); t = V(-np.sin(a), 0, np.cos(a)); S.paint(lambda P: np.where(np.linalg.norm(P - c, axis=1) < 1, np.hypot((P - c) @ t, P[:, 1] - y) - .34 - .16 * np.cos(9 * np.arctan2(P[:, 1] - y, (P - c) @ t)), 9), K); S.paint(lambda P: np.where(np.linalg.norm(P - c, axis=1) < 1, np.hypot((P - c) @ t, P[:, 1] - y) - .24, 9), 'f2b632')
    return S
def chapeu_porta():
    def d(S):
        S.paint(lambda P: np.abs(P[:, 0]) - .03, K); S.paint(lambda P: np.abs(np.abs(P[:, 0]) - .38) - .02, '1c545a'); [S.rbox((s * .37, y, -.07), (.24, .3, .07), .03, '3f98a0', k=0) for s in (1, -1) for y in (.6, 1.45)]; S.ell((.14, 1.02, -.14), (.07, .07, .07), 'f2b42c', k=0); S.ell((.14, 1.02, .14), (.07, .07, .07), 'f2b42c', k=0)
    return porta('chapeu', '2e7f86', d)

# ================================================================= BULE (panelão): esmalte azul com lasca
def c_bule(P): r = 4.2 - .19 * np.clip(P[:, 1], 0, 6) - .012 * np.clip(P[:, 1], 0, 6) ** 2; return smax((np.hypot(P[:, 0], P[:, 2]) - r) * .97, np.abs(P[:, 1] - 2.55) - 3.0, .45)
def pinta(P, s=3.4): q = np.floor(P * s); h = np.modf(np.abs(np.sin(q @ V(12.9898, 78.233, 37.719)) * 43758.5453))[0]; c = (q + .5) / s; return np.linalg.norm(P - c, axis=1) - np.where(h > .72, .028 + .05 * (h - .72), -1)
def bule_fora():
    S = fora('bule', c_bule, '2f62b4'); S.paint(pinta, 'f4f6fa'); S.paint(lambda P: np.where(np.hypot(P[:, 0], P[:, 2]) > 2, np.minimum(np.abs(P[:, 1] - .28) - .16, np.abs(P[:, 1] - 5.3) - .14), 9), 'f6f2e4')
    for a, y, r in ((-.4, 3.8, .4), (3.7, 1.2, .5), (2.2, 4.4, .35), (.9, .9, .45)): c = V(*pol(a, 3.9 - .2 * y, y)); S.paint(lambda P, c=c, r=r: np.linalg.norm(P - c, axis=1) - r * (1 + .25 * np.sin(7 * np.arctan2(P[:, 1] - c[1], P[:, 0] - c[0]))) - .05, 'f6f2e4'); S.paint(lambda P, c=c, r=r: np.linalg.norm(P - c, axis=1) - r * (1 + .25 * np.sin(7 * np.arctan2(P[:, 1] - c[1], P[:, 0] - c[0]))) + .06, '3a3036')
    fecha(S, (2.2, .6)); batente(S, c_bule, 'f6f2e4', sai=.25); olhal(S, c_bule, 2.2, .6, 'f6f2e4')
    for x, y, s in ((-1.75, 3.55, 1.), (1.75, 3.55, 1.), (0, 4.15, 1.25)):  # florzinha pintada de bule antigo
        z = -np.sqrt(max((3.9 - .22 * y) ** 2 - x * x, 0)); S.paint(lambda P, x=x, y=y, s=s: np.where(P[:, 2] < -1.5, np.hypot(P[:, 0] - x, P[:, 1] - y) - s * (.26 + .12 * np.cos(5 * np.arctan2(P[:, 1] - y, P[:, 0] - x))), 9), 'ff7a8a'); S.paint(lambda P, x=x, y=y, s=s: np.where(P[:, 2] < -1.5, np.hypot(P[:, 0] - x, P[:, 1] - y) - s * .1, 9), 'ffd23f'); [S.paint(lambda P, x=x, y=y, s=s, q=q: np.where(P[:, 2] < -1.5, d_ell(np.stack([P[:, 0], P[:, 1], 0 * P[:, 0]], 1), V(x + q * .5 * s, y - .2 * s, 0), V(.24 * s, .1 * s, 1), rotm(rz=q * .5)), 9), '7fc46a') for q in (1, -1)]
    # tampa, bico com bafo e alça
    S.ell((0, 5.5, 0), (2.95, 1.25, 2.95), '3a70c4', k=0); S.torus((0, 5.52, 0), 2.9, .16, 'f6f2e4', k=0); S.cyl((0, 6.8, 0), .3, .4, '2f62b4', rad=.08, k=.1); S.ell((0, 7.2, 0), (.5, .42, .5), 'f6f2e4', k=0); S.paint(lambda P: np.where(P[:, 1] > 5.6, pinta(P), 9), 'f4f6fa')
    rope(S, bend([(3.3, 1.7, .9), (4.4, 2.2, 1.2), (5.0, 3.3, 1.4), (5.35, 4.6, 1.5), (6.0, 5.3, 1.7)]), .85, .4, '2f62b4', k=.25); S.torus((6.05, 5.35, 1.72), .42, .11, 'f6f2e4', k=0, R=rotm(rz=-.75)); S.ell((6.12, 5.45, 1.74), (.3, .1, .3), '1c1418', k=0, R=rotm(rz=-.75))
    rope(S, bend([(-3.0, 4.6, .9), (-4.4, 5.0, 1.2), (-5.4, 4.2, 1.45), (-5.5, 2.9, 1.5), (-4.9, 1.8, 1.35), (-3.7, 1.4, 1.0)]), .3, .3, '26282f', k=.1)
    S.add(lambda P: np.maximum(np.hypot(P[:, 0], P[:, 2]) - 5.05, np.abs(P[:, 1] + .16) - .22) - .04, '6a625e', 0); S.paint(lambda P: np.where((P[:, 1] < .1) & (rad(P) > 4.0), np.minimum(np.abs(rad(P) - 4.6) - .03, np.abs(np.sin(ang(P) * 12)) - .05), 9), '3f3a3c'); [S.torus((0, .1, 0), 4.75, .09, 'ff7a24', k=0)]
    return S
def bule_dentro():
    S = dentro('bule', c_bule, 'f2ecdc', (2.2, .6)); S.paint(lambda P: np.where(P[:, 1] > .1, pinta(P, 2.6), 9), '2f62b4'); S.paint(lambda P: np.minimum(np.abs(P[:, 1] - 1.05) - .07, np.abs(P[:, 1] - 4.3) - .1), '2f62b4'); xadrez(S, 'e9dfc8', '6c3c2a'); tapete(S, 'renda', ['fffaf0', 'e0a05a', 'd8402e'])
    c = pol(1.6, 2.65, .62); S.add(lambda P: np.maximum(d_ell(P, V(c[0], .95, c[2]), V(1.25, .95, .78)), P[:, 1] - 1.05) - .03, 'f6f2e4', 0); S.add(lambda P: np.maximum(d_ell(P, V(c[0], 1.02, c[2]), V(1.12, .1, .68)), -9), '6a3c28', 0); S.paint(lambda P: np.where((np.linalg.norm((P - V(*c)) * V(.7, 1, 1), axis=1) < 1.3) & (P[:, 1] < .95), np.abs(P[:, 1] - .7) - .06, 9), 'c8402f'); [S.ell((c[0] - .5 + i * .3, 1.12, c[2] - .15 * (i % 2)), (.17, .13, .17), 'fff4e0', k=.03) for i in range(5)]   # banheira de café com leite
    for a, h in ((2.7, .55), (3.05, .42), (2.88, .95)): p = pol(a, 2.95, h * (.9 if h < .9 else 1.25)); S.ell(p, (.42, .46 if h < .9 else .34, .42), 'c9a070', k=.05); S.paint(lambda P, p=p: np.where(np.linalg.norm(P - V(*p), axis=1) < .6, np.linalg.norm((P - V(*p) + V(*pol(np.arctan2(p[2], p[0]), .4, 0))) * V(1, 1.5, 1), axis=1) - .17, 9), '5a3020')   # saco de café
    for i in range(5): a = 3.45 + i * .14; S.cap(pol(a, 3.12, 2.7), pol(a, 3.12, 1.9), .045, 'c9ced8', k=0); S.ell(pol(a, 3.1, 1.75), (.13, .2, .13), 'dfe4ea', k=.02)
    prateleira(S, 3.73, 2.75, .42, .4, '8a5a3c', 3.3)
    for a, h in ((-.6, .34), (-.95, .28), (.62, .3)): redondo(S, *pol(a, 2.85, h), .36, h, 'fffaf0')   # torrão de açúcar de banco
    return S
def bule_porao():
    S = porao('bule', 'a84a34', '6a5650', '4a3a38', ['8a7468', '75625a']); S.paint(lambda P: np.where((P[:, 1] > DEEP + .08) & (P[:, 1] < CEIL - .08), np.minimum(np.abs(((P[:, 1] + 20) % .34) - .17) - .02, np.abs(np.sin(ang(P) * 13 + 1.57 * (np.floor((P[:, 1] + 20) / .34) % 2))) - .045), 9), '6c2c22'); degraus(S, ['8a7468', '75625a'], 'b8a294')
    c = pol(np.pi, 2.6, DEEP); S.add(lambda P: smax(d_ell(P, V(-2.75, DEEP + .5, 0), V(1.25, 1.75, 1.45)), DEEP - P[:, 1], .02), 'c86a4a', .05)   # forno
    S.carve(lambda P: np.maximum(np.where(P[:, 1] > DEEP + .85, np.hypot(P[:, 2], P[:, 1] - DEEP - .85) - .55, np.maximum(np.abs(P[:, 2]) - .55, DEEP + .3 - P[:, 1])), np.maximum(-2.7 - P[:, 0], P[:, 0] + 1)), '3a1a14', k=.02); S.paint(lambda P: np.where(P[:, 0] < -1.95, np.hypot(P[:, 2], (P[:, 1] - DEEP - .5)) - .42, 9), 'ff7a1f', soft=.3); S.paint(lambda P: np.where(P[:, 0] < -2.2, np.hypot(P[:, 2], (P[:, 1] - DEEP - .42)) - .22, 9), 'ffe07a', soft=.2)
    S.paint(lambda P: np.where((P[:, 0] < -1.3) & (P[:, 1] < -1.9) & (np.abs(P[:, 2]) < 1.5), np.abs(np.where(P[:, 1] > DEEP + .85, np.hypot(P[:, 2], P[:, 1] - DEEP - .85), np.abs(P[:, 2])) - .68) - .1, 9), '7c3a28')
    for i, (a, q) in enumerate(((2.2, 'e2a01f'), (4.05, 'd8402e'), (4.45, '7a9a3a'), (4.85, 'c87a2a'))): p = pol(a, 2.3, DEEP); S.cyl((p[0], DEEP + .35, p[2]), .42, .7, 'd8c09a', rad=.15, k=0); S.torus((p[0], DEEP + .7, p[2]), .36, .1, 'c9ab7c', k=.03); S.ell((p[0], DEEP + .72, p[2]), (.34, .26, .34), q, k=0)   # sacos de tempero
    for i in range(7): a = 3.9 + i * .16; S.cap(pol(a, RB - .3, CEIL), pol(a, RB - .3, CEIL - .3), .03, '7c5a3a', k=0); S.ell(pol(a, RB - .3, CEIL - .5), (.12, .24, .12), ['d8402e', 'f6ead0', '7a9a3a'][i % 3], k=.02)
    return S
def bule_porta():
    def d(S): S.paint(lambda P: np.abs(((P[:, 0] + 3) % .37) - .185) - .018, '5a3020'); S.ell((0, 1.7, -.08), (.26, .3, .08), 'f6f2e4', k=0); S.paint(lambda P: np.where(P[:, 2] < -.09, np.abs(np.hypot(P[:, 0], P[:, 1] - 1.7) - .12) - .03, 9), '5a3020'); S.ell((.5, 1.05, -.15), (.09, .09, .09), 'c9ced8', k=0); S.ell((.5, 1.05, .15), (.09, .09, .09), 'c9ced8', k=0); [S.rbox((0, y, -.03), (.66, .07, .1), .03, '6c3c26', k=0) for y in (.4, 1.2)]
    return porta('bule', '9a5a34', d)

@reg
def _x(): pass
C.clear()
CASAS = ['jaca', 'peixe', 'iglu', 'chapeu', 'bule']; PEC = {'fora': (12000, .06), 'dentro': (11000, .06), 'porao': (9000, .06), 'porta': (1800, .03)}
def medir(nome):  # onde a pessoa bate: raio livre por ângulo, por dentro, no porão e por fora
    n = 28; o = {}
    def raio(f, ys, y0, sinal, r0, r1, xz=(0, 0)):
        R = []
        for i in range(n):
            a = i * TAU / n; rs = np.arange(r0, r1, .04) if sinal > 0 else np.arange(r1, r0, -.04); best = None
            for y in ys:
                P = np.stack([np.cos(a) * rs, np.full(len(rs), y + y0), np.sin(a) * rs], 1); d = f(P); hit = np.flatnonzero(d < 0); q = rs[hit[0]] if len(hit) else (r1 if sinal > 0 else r0); best = q if best is None else (min(best, q) if sinal > 0 else max(best, q))
            R.append(round(float(best), 2))
        return R
    D = globals()[nome + '_dentro'](); B = globals()[nome + '_porao'](); F = globals()[nome + '_fora']()
    o['dentro'] = raio(D.sdf, (.35, .8, 1.3), 0, 1, .5, 6.5); so = lambda P: np.maximum(B.sdf(P), 0) + np.where(B.sdf(P) < 0, -1, 1)
    o['porao'] = raio(B.sdf, (.35, .9, 1.4), DEEP, 1, .3, 4.); o['fora'] = raio(F.corpo, (.3, 1., 1.6), 0, -1, 2.5, 6.5); return o
if __name__ == '__main__':
    quais = [a for a in sys.argv[1:] if a in CASAS] or CASAS; pec = [a for a in sys.argv[1:] if a in PEC] or ([] if 'medidas' in sys.argv else list(PEC))
    for nm in quais:
        for p in pec:
            S = globals()[nm + '_' + p](); k = 'ilha_casa%s_%s' % (nm, p); fc, st = PEC[p]
            out = {k: S.build('out/' + k, step=float(os.environ.get('STEP', st)), faces=int(os.environ.get('FACES', fc)), tex=int(os.environ.get('TEX', 1024 if p != 'porta' else 512)))}
            json.dump(out, open('out/info_%s.json' % k, 'w')); print(nm, p, out[k], flush=True)
        if 'medidas' in sys.argv: json.dump(medir(nm), open('out/medidas_%s.json' % nm, 'w')); print(nm, 'medidas')

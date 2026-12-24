# O BICHO-PAPELÃO: chefe da noite, feito de caixa de mudança. Cada peça tem a junta na origem; +Y para cima, frente em -Z.
import sys, os, json
src=open('vestir.py').read(); exec(src[:src.index('\n@reg\n')])
P1, P2, P3, FITA, DENTRO = 'c9985c', 'a9763f', 'ecd0a0', 'e2c27c', '3b2618'
def tri(P, cx, cy, w, h, up=1):  # triângulo no plano XY (negativo dentro)
    x, y = np.abs(P[:, 0] - cx), (P[:, 1] - cy) * up; return np.maximum(-y, (x / w + y / h - 1) * min(w, h) * .7)
def papel(S, fora=lambda P: P[:, 0] * 0 - 9):  # fibra e amassado; `fora` = onde NÃO é papelão pardo (positivo)
    S.paint(lambda P: .93 - np.sin(P[:, 0] * 2.1 + P[:, 1] * .7) * np.sin(P[:, 1] * 3.3 + P[:, 2] * 1.9) + np.maximum(fora(P), 0) * 9, P2, soft=.12)
    S.paint(lambda P: np.maximum(.985 - np.abs(np.sin(P[:, 1] * 34)), fora(P)), 'bd8b50', soft=.02)
def fita(S, fn): S.paint(fn, FITA)
def seta(P, u, v, cu, cv, s):  # seta impressa, de cabeça para baixo (a caixa está do lado errado)
    a, b = P[:, u] - cu, P[:, v] - cv; haste = np.maximum(np.abs(a) - .07 * s, np.abs(b - .12 * s) - .2 * s); ponta = np.maximum(-(b + .32 * s), (np.abs(a) / .24 + (-b - .32 * s) / -.3 * 1) * .1 - .1 * s)
    bico = np.maximum(b + .06 * s, np.abs(a) - (b + .38 * s) * .75); return np.minimum(haste, bico)
@reg
def papcorpo():  # a caixa grande: rasgada na frente, e o rasgo virou boca
    S = Sculpt('papcorpo'); S.rbox((0, 1.1, 0), (1.28, 1.1, .98), .05, P1, k=0)
    S.carve(lambda P: d_rbox(P, V(0, .98, -.95), V(.98, .44, .62), .05), DENTRO, k=.0)
    papel(S, lambda P: -d_rbox(P, V(0, .98, -.95), V(1.0, .48, .66), .02)); fita(S, lambda P: np.maximum(np.abs(P[:, 0]) - .15, 1.55 - P[:, 1])); fita(S, lambda P: np.maximum(np.maximum(np.abs(P[:, 0] + (P[:, 1] - 1.0) * .5) - .13, .9 - P[:, 2]), np.abs(P[:, 1] - 1.1) - .8))
    for i in range(6): x = -.8 + i * .32; h = .3 + .14 * (i * 7 % 3); S.add(lambda P, x=x, h=h: np.maximum(tri(P, x, 1.45, .17, h, -1), np.abs(P[:, 2] + .95) - .035) - .01, P3, k=.0)
    for i in range(5): x = -.62 + i * .32; h = .24 + .1 * (i * 5 % 3); S.add(lambda P, x=x, h=h: np.maximum(tri(P, x, .52, .16, h, 1), np.abs(P[:, 2] + .97) - .035) - .01, P3, k=.0)
    S.rbox((0, .62, -.42), (.5, .05, .34), .04, 'd8342e', k=.02, R=rotm(rx=.25))  # língua: um pedaço de tapete enrolado
    S.paint(lambda P: np.maximum(np.maximum(np.abs(np.sin(P[:, 0] * 12)) - .3, np.abs(P[:, 1] - .7) - .14), np.abs(P[:, 2] + .5) - .32), 'f2b42c')
    for s in (1, -1):
        for z in (-.36, .3): S.paint(lambda P, s=s, z=z: np.maximum(seta(P, 2, 1, z, 1.15, 1.5), 1.15 - s * P[:, 0]), 'c23a2c')
        S.paint(lambda P, s=s: np.maximum(np.maximum(np.abs(P[:, 1] - .42) - .035, np.abs(P[:, 2]) - .6), 1.15 - s * P[:, 0]), 'c23a2c')
    S.rbox((.62, 2.02, .55), (.42, .3, .05), .02, P3, k=.0, R=rotm(rx=-.9, rz=-.2)); S.rbox((-.98, 1.75, .3), (.36, .3, .4), .04, P2, k=.0, R=rotm(rz=.35, ry=.3)) # caixinha encaixada no ombro
    fita(S, lambda P: np.maximum(np.maximum(np.abs(P[:, 2] - .3) - .06, P[:, 0] + .8), 1.6 - P[:, 1])); return S
@reg
def papcabeca():  # caixa de cabeça para baixo: abas são o cabelo, buracos recortados são os olhos
    S = Sculpt('papcabeca'); S.rbox((0, .66, 0), (.86, .62, .72), .045, P1, k=0)
    S.carve(lambda P: np.maximum(np.maximum(np.abs(P[:, 0] + .4) - .27, np.abs(P[:, 1] - .72 - (P[:, 0] + .4) * -.35) - .2), np.abs(P[:, 2] + .72) - .26), DENTRO, k=.0)
    S.carve(lambda P: np.maximum(np.abs(P[:, 0] - .4) * .9 + np.abs(P[:, 1] - .68) * .8 - .2, np.abs(P[:, 2] + .72) - .26), DENTRO, k=.0)
    papel(S, lambda P: -d_rbox(P, V(0, .72, -.62), V(.72, .28, .2), .02))
    S.rbox((-.4, .7, -.5), (.13, .13, .05), .02, 'ffe14a', k=0, R=rotm(rz=.4)); S.rbox((.4, .68, -.5), (.08, .08, .05), .02, 'ffe14a', k=0, R=rotm(rz=.785))
    for s, a in ((-1, -.38), (1, .52)): S.paint(lambda P, s=s, a=a: np.maximum(np.maximum(np.abs(P[:, 1] - 1.06 - (P[:, 0] - s * .4) * a) - .055 - .02 * np.sin(P[:, 0] * 30), np.abs(P[:, 0] - s * .4) - .34), P[:, 2] + .6), '1f2636')
    for r in (.7, -.7): S.paint(lambda P, r=r: np.maximum(np.maximum(np.abs((P[:, 0]) * np.sin(r) + (P[:, 1] - .36) * np.cos(r)) - .05, np.hypot(P[:, 0], P[:, 1] - .36) - .2), P[:, 2] + .6), FITA)
    for (x, z, rx, rz, w, d) in ((0, -.78, .75, .05, .8, .34), (0, .8, -.5, -.06, .78, .34), (-.95, 0, 0, .8, .34, .62), (.98, .05, 0, -.45, .34, .6)): S.rbox((x, 1.45, z), (w, .035, d) , .015, P3 if z < 0 or x > 0 else P1, k=.0, R=rotm(rx=rx, rz=rz))
    S.paint(lambda P: np.maximum(np.abs(np.sin(P[:, 0] * 26)) - .25, 1.62 - P[:, 1]), P2); return S
def braco(S, cor):
    S.cap((0, 0, 0), (0, -1.15, 0), .235, cor, k=0); S.paint(lambda P: np.abs(np.sin((P[:, 1] * 1.6 + np.arctan2(P[:, 2], P[:, 0]) / TAU) * np.pi * 1.6)) - .1 + np.maximum(-1.12 - P[:, 1], 0) * 9, P2); S.rbox((0, .02, 0), (.32, .3, .32), .05, P1, k=.0, R=rotm(rx=.3, ry=.5))
@reg
def papbracoe():  # canudo de tapete e mão de caixa de sapato, com três abas de dedo
    S = Sculpt('papbracoe'); braco(S, 'd8ab70'); S.rbox((0, -1.5, 0), (.46, .36, .4), .045, '2f8f83', k=.0); S.paint(lambda P: np.maximum(np.abs(P[:, 1] + 1.3) - .05, np.abs(P[:, 0]) - 9), 'fff3dc')
    for i in range(3): S.rbox((-.3 + i * .3, -2.02, -.12), (.125, .24, .05), .03, '4fb0a0', k=.0, R=rotm(rx=-.35)); S.paint(lambda P, i=i: np.maximum(np.maximum(np.abs(P[:, 0] + .3 - i * .3) - .07, np.abs(P[:, 1] + 2.17) - .05), P[:, 2] + .0), 'fff3dc')
    S.rbox((.52, -1.55, -.1), (.05, .22, .12), .03, '4fb0a0', k=.0, R=rotm(rz=.6)); return S
@reg
def papbracod():  # mão de caixa de ovo: seis covinhas cinza-azuladas
    S = Sculpt('papbracod'); braco(S, 'd8ab70'); C1, C2 = '8fa3b4', '6f8496'; S.rbox((0, -1.48, 0), (.62, .16, .42), .05, C1, k=.0)
    for i in range(3):
        for z in (-.2, .2): S.cap((-.38 + i * .38, -1.6, z), (-.38 + i * .38, -1.86, z), .19, C1 if i % 2 else C2, rb=.12, k=.03)
    S.rbox((0, -1.4, .5), (.6, .05, .34), .03, C2, k=.01, R=rotm(rx=.7)); S.paint(lambda P: np.maximum(.9 - np.sin(P[:, 0] * 9) * np.sin(P[:, 2] * 11 + P[:, 1] * 7), P[:, 1] + 1.3), 'b7c6d2'); return S
@reg
def papperna():  # caixote amassado, sapato de caixa de pizza
    S = Sculpt('papperna'); S.rbox((0, -.42, 0), (.44, .52, .44), .05, P1, k=0, R=rotm(ry=.12)); papel(S, lambda P: -.8 - P[:, 1]); fita(S, lambda P: np.abs(P[:, 1] + .35) - .07)
    S.rbox((0, -.98, -.14), (.62, .09, .74), .025, 'f4ecd8', k=.0); S.rbox((0, -.86, -.1), (.63, .05, .75), .02, 'f4ecd8', k=.0, R=rotm(rx=.1)); S.paint(lambda P: np.maximum(np.maximum(np.abs(np.sin(P[:, 0] * 8)) - .35, P[:, 1] + .76), np.abs(P[:, 1] + .98) - .06), 'c23a2c'); return S
@reg
def papcapa():  # capa de plástico-bolha
    S = Sculpt('papcapa'); S.add(lambda P: np.maximum(np.abs(P[:, 2] - .12 * np.sin(P[:, 0] * 4) - (-P[:, 1]) * .22) - .05, np.maximum(np.abs(P[:, 0]) - 1.02 - .16 * (-P[:, 1] / 2.6), np.maximum(P[:, 1], -P[:, 1] - 2.5 - .14 * np.sin(P[:, 0] * 7)))), 'bfe6f2', k=0)
    for j in range(8):
        for i in range(7): x = -.9 + i * .3 + (.15 if j % 2 else 0); y = -.2 - j * .3; z = .12 * np.sin(x * 4) - y * .22; S.ell((x, y, z + .05), (.12, .12, .075), 'e4f7fb', k=.02)
    S.rbox((0, -.02, .0), (1.05, .07, .09), .04, FITA, k=.0); return S
@reg
def papcaixa():  # a caixa que ele joga
    S = Sculpt('papcaixa'); S.rbox((0, 0, 0), (.62, .52, .56), .045, P1, k=0); papel(S); fita(S, lambda P: np.minimum(np.abs(P[:, 0]) - .1, np.abs(P[:, 2]) - .09)); S.rbox((.3, .62, -.1), (.3, .03, .4), .015, P3, k=0, R=rotm(rz=.7)); S.rbox((-.3, .62, .05), (.3, .03, .4), .015, P3, k=0, R=rotm(rz=-.5)); return S
@reg
def paptraca():  # quem dirigia tudo: uma tracinha com lanterna de cabeça
    S = Sculpt('paptraca'); L, L2, L3 = '9a92c8', '7a70b0', 'd9d4f2'
    S.ell((0, .55, .05), (.42, .46, .4), L, k=0); S.ell((0, 1.18, -.02), (.46, .42, .4), L, k=.06); S.torus((0, .86, 0), .36, .13, L3, k=.05)
    for i in range(12): a = i * TAU / 12; S.cap((np.cos(a) * .36, .88, np.sin(a) * .34), (np.cos(a) * .52, .72, np.sin(a) * .48), .09, L3, rb=.04, k=.03)
    for s in (1, -1):
        S.add(lambda P, s=s: d_ell(P, V(s * .72, .82, .32), V(.5, .42, .06), rotm(rz=s * .5, ry=s * -.5)), L3, k=.02); S.add(lambda P, s=s: d_ell(P, V(s * .6, .4, .3), V(.34, .28, .05), rotm(rz=s * -.4, ry=s * -.5)), L, k=.02)
        S.paint(lambda P, s=s: np.maximum(np.abs(P[:, 0] - s * .82) * .75 + np.abs(P[:, 1] - .9) * .55 - .13, .2 - P[:, 2]), '3f7f9c'); S.paint(lambda P, s=s: np.maximum(np.minimum(np.abs(P[:, 0] - s * .82), np.abs(P[:, 1] - .9)) - .025, np.maximum(np.abs(P[:, 0] - s * .82) * .75 + np.abs(P[:, 1] - .9) * .55 - .1, .2 - P[:, 2])), 'ffe14a')
        S.cap((s * .16, 1.5, -.05), (s * .4, 1.98, -.12), .035, L2, k=.02); S.ell((s * .42, 2.0, -.12), (.09, .07, .07), L3, k=.01)
        S.ell((s * .18, 1.2, -.33), (.15, .19, .1), 'fffdf6', k=0); S.paint(lambda P, s=s: d_ell(P, V(s * .16, 1.17, -.43), V(.09, .12, .08)), '1c1a22'); S.paint(lambda P, s=s: d_ell(P, V(s * .13, 1.23, -.45), V(.035, .04, .06)), 'ffffff')
        S.cap((s * .2, .2, -.02), (s * .22, .04, -.08), .08, L2, k=.03); S.cap((s * .34, .68, -.18), (s * .3, .5, -.42), .06, L2, k=.03)
    S.paint(lambda P: np.maximum(np.maximum(np.abs(np.hypot(P[:, 0], P[:, 1] - 1.06) - .07) - .018, P[:, 1] - 1.04), P[:, 2] + .3), '1c1a22')
    S.torus((0, 1.42, 0), .37, .04, 'd8342e', k=.01); S.cyl((0, 1.46, -.4), .1, .14, 'cfd6e2', rad=.03, k=0, R=rotm(rx=1.5708)); S.cyl((0, 1.46, -.48), .075, .04, 'ffe14a', rad=.01, k=0, R=rotm(rx=1.5708)); return S
@reg
def papcaminhao():  # caminhãozinho de mudança enguiçado: frente em -Z, carroceria de ripa, colchão amarrado em cima
    S = Sculpt('papcaminhao'); A, A2, CR, MA, MA2, PR = '3f9c93', '2c756e', 'f3e6c4', 'a8683a', '7f4b28', '2a2730'
    S.rbox((0, .95, -1.75), (1.08, .52, .62), .2, A, k=0); S.rbox((0, 1.62, -1.35), (1.0, .72, .48), .2, A, k=.05); S.rbox((0, .82, -2.3), (.9, .4, .34), .22, A, k=.12)
    S.paint(lambda P: np.maximum(np.maximum(1.02 - P[:, 1], P[:, 1] - 1.16), P[:, 2] + .84), CR)
    S.carve(lambda P: d_rbox(P, V(0, 1.86, -1.86), V(.8, .3, .14), .08, rotm(rx=-.1)), 'a9d4dc', k=.02); S.rbox((0, 1.86, -1.84), (.035, .3, .05), .02, A2, k=.01)
    for s in (1, -1):
        S.carve(lambda P, s=s: d_rbox(P, V(s * 1.04, 1.84, -1.38), V(.1, .28, .3), .07), 'a9d4dc', k=.02); S.rbox((s * 1.09, 1.1, -1.24), (.03, .03, .1), .02, 'd9dde2', k=0)
        S.cyl((s * .58, .98, -2.6), .2, .1, 'd9dde2', rad=.04, k=.01, R=rotm(rx=1.5708)); S.cyl((s * .58, .98, -2.7), .15, .05, 'fff0a8', rad=.02, k=0, R=rotm(rx=1.5708))
        S.cap((s * 1.08, 1.5, -1.8), (s * 1.42, 1.62, -1.86), .025, PR, k=0); S.rbox((s * 1.46, 1.72, -1.88), (.12, .2, .03), .03, 'd9dde2', k=0)
        for z, r in ((-1.95, .44), (1.1, .46), (2.0, .46)):
            S.cyl((s * .98, .42 if s > 0 or z > 0 else .36, z), r, .32, PR, rad=.09, k=0, R=rotm(rz=1.5708)); S.cyl((s * 1.12, .42, z), r * .5, .1, CR, rad=.03, k=0, R=rotm(rz=1.5708)); S.cyl((s * 1.17, .42, z), 0.08, .08, 'f2b42c', rad=.02, k=0, R=rotm(rz=1.5708))
        S.torus((s * .98, .46, -1.95), .52, .09, A2, k=.03, R=rotm(rz=1.5708))
    for i in range(5): S.rbox((-.32 + i * .16, .74, -2.64), (.035, .2, .04), .02, 'd9dde2', k=0)
    S.rbox((0, .42, -2.66), (1.12, .1, .09), .05, 'd9dde2', k=0); S.rbox((.38, .42, -2.77), (.26, .1, .02), .015, CR, k=0)
    S.rbox((0, .78, .95), (1.2, .1, 1.95), .04, MA2, k=0); S.rbox((0, .58, .9), (.5, .14, 1.9), .04, PR, k=0)
    for s in (1, -1):
        for j in range(4): S.rbox((s * 1.18, 1.02 + j * .28, .95), (.045, .1, 1.95), .02, [MA, 'c2834c', MA, 'b5743f'][j], k=0)
        for z in (-.85, .35, 1.55, 2.8): S.rbox((s * 1.24, 1.42, z), (.05, .62, .07), .02, MA2, k=0)
    for j in range(4): S.rbox((0, 1.02 + j * .28, -.98), (1.18, .1, .045), .02, ['c2834c', MA, 'b5743f', MA][j], k=0)
    for (x, y, z, a, b, c, ry, rz) in ((-.55, 1.25, -.35, .5, .42, .46, .1, 0), (.55, 1.2, -.3, .48, .38, .5, -.12, 0), (-.5, 1.18, .75, .52, .36, .5, -.08, 0), (.52, 1.32, .85, .5, .5, .48, .15, 0), (.1, 1.95, -.2, .5, .32, .42, .4, .05), (-.55, 1.8, .7, .4, .28, .36, -.3, -.06)):
        R = rotm(ry=ry, rz=rz); S.rbox((x, y, z), (a, b, c), .04, P1, k=0, R=R); S.add(lambda P, x=x, y=y, z=z, a=a, b=b, c=c, R=R: d_rbox(P, V(x, y, z), V(.09, b + .012, c + .012), .02, R), FITA, k=0)
    S.rbox((.15, 2.52, .75), (.98, .15, 1.5), .13, 'f4efe2', k=0, R=rotm(rx=.16, rz=.05)); S.paint(lambda P: np.maximum(.55 - np.abs(np.sin(P[:, 0] * 9)), d_rbox(P, V(.15, 2.52, .75), V(.985, .155, 1.505), .13, rotm(rx=.16, rz=.05)) - .006), '6d9fd0')  # colchão listrado
    for z in (.1, 1.35): S.add(lambda P, z=z: np.maximum(np.abs(np.hypot(P[:, 0] - .1, (P[:, 1] - 1.75) * 1.15) - 1.2) - .035, np.maximum(np.abs(P[:, 2] - z) - .05, 1.5 - P[:, 1])), 'e8772e', k=0)
    S.cyl((.62, 1.35, 2.35), .3, .5, 'd8342e', rad=.08, k=0); S.rbox((-.45, 1.2, 2.3), (.5, .4, .36), .16, 'c9603c', k=0); S.rbox((-.45, 1.6, 2.55), (.5, .45, .14), .13, 'c9603c', k=.04)  # poltrona e tambor
    S.cap((.62, 1.7, 2.35), (.62, 2.55, 2.35), .035, 'd9dde2', k=0); S.cap((.62, 2.5, 2.35), (.62, 2.9, 2.35), .42, 'f2b42c', rb=.2, k=0) # abajur
    return S
if __name__ == '__main__':
    for nm in sys.argv[1:]:
        S = C[nm](); out = {'ilha_' + nm: S.build('out/ilha_' + nm, step=float(os.environ.get('STEP', .036)), faces=int(os.environ.get('FACES', 4200)), tex=int(os.environ.get('TEX', 512)))}; json.dump(out, open('out/info_ilha_%s.json' % nm, 'w')); print(nm, out, flush=True)

# Pintura à mão por cima da escultura: luz de cima quente, sombra embaixo fria e colorida (nunca cinza), quina
# clareada, fresta escurecida na própria cor e a textura do material (pelo, casca, tecido, metal, massa, pedra…).
import numpy as np
from sculpt import V, hexc
def _h(n): x = np.sin(n) * 43758.5453; return x - np.floor(x)
def ruido(P, f):  # ruído de valor 3D
    q = P * f; i = np.floor(q); u = q - i; u = u * u * (3 - 2 * u); r = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                k = _h((i[:, 0] + dx) * 127.1 + (i[:, 1] + dy) * 311.7 + (i[:, 2] + dz) * 74.7)
                r = r + k * (u[:, 0] if dx else 1 - u[:, 0]) * (u[:, 1] if dy else 1 - u[:, 1]) * (u[:, 2] if dz else 1 - u[:, 2])
    return r
def fbm(P, f): return ruido(P, f) * .55 + ruido(P + 7.3, f * 2.1) * .3 + ruido(P + 3.1, f * 4.3) * .15
# cada material devolve um multiplicador de luz em volta de 1
_d = V(.12, -1, .5) / np.linalg.norm(V(.12, -1, .5)); _u = np.cross(_d, V(1, 0, 0)); _u /= np.linalg.norm(_u); _v = np.cross(_d, _u)
def pelo(P, N):  # fios finos e curtos, escorrendo para baixo e para trás, com tufos claros espalhados
    w = (fbm(P, 1.1) - .5) * .9; a, b, c = P @ _u + w * .35, P @ _v + w * .3, P @ _d
    fio = ruido(np.stack([a * 19, b * 19, c * 3.4], 1), 1.); fino = ruido(np.stack([a * 38, b * 38, c * 6], 1), 1.); tufo = ruido(np.stack([a * 6.5, b * 6.5, c * 1.7], 1), 1.)
    return 1 + .15 * (fio - .5) + .08 * (fino - .5) + .15 * (tufo - .5)
def pena(P, N):  # fileiras de peninhas em telha
    y = P[:, 1] * 3.6; k = np.floor(y); u = y - k; a = np.arctan2(P[:, 0], -P[:, 2]) * 7 + (k % 2) * .5; v = np.abs(a - np.floor(a) - .5) * 2
    borda = np.clip((u - v * v * .6) * 9, 0, 1); return .9 + .13 * borda + .06 * (1 - u)
def massa(P, N):  # frito: poro, bolha e grão dourado
    return 1 + .2 * (fbm(P, 5.) - .5) + np.where(ruido(P, 13.) > .74, .11, 0) - np.where(ruido(P + 9, 11.) > .8, .13, 0)
def pano(P, N): return 1 + .035 * np.sin(P[:, 0] * 21 + P[:, 2] * 21) * np.sin(P[:, 1] * 21) + .1 * (fbm(P, 1.6) - .5)
def metal(P, N): return 1 + .16 * (ruido(np.stack([P[:, 0] * .8, P[:, 1] * 24, P[:, 2] * .8], 1), 1.) - .5) + .1 * (fbm(P, 1.6) - .5)
def pedra(P, N): return 1 + .26 * (fbm(P, 3.) - .5)
def couro(P, N):  # escama ou pele grossa: células
    q = P * 5.2; i = np.floor(q); m = np.full(len(P), 9.); m2 = m.copy()
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                c = i + V(dx, dy, dz); s = c[:, 0] * 127.1 + c[:, 1] * 311.7 + c[:, 2] * 74.7
                d = np.linalg.norm(q - c - np.stack([_h(s), _h(s + 1.7), _h(s + 3.9)], 1), axis=1); m2 = np.where(d < m, m, np.minimum(m2, d)); m = np.minimum(m, d)
    return .88 + .17 * np.clip((m2 - m) * 3.2, 0, 1)
def fruta(P, N): return 1 + .12 * (fbm(P, 2.4) - .5) + np.where(ruido(P, 17.) > .8, .07, 0)
def gelo(P, N): return 1 + .14 * (fbm(P, 2.) - .5) + np.where(ruido(P, 21.) > .84, .13, 0)
def madeira(P, N): return 1 + .24 * (ruido(np.stack([P[:, 0] * 9, P[:, 1] * 1.1, P[:, 2] * 9], 1), 1.) - .5)
def liso(P, N): return 1 + .05 * (fbm(P, 1.5) - .5)
MAT = dict(pelo=pelo, pena=pena, massa=massa, pano=pano, metal=metal, pedra=pedra, couro=couro, fruta=fruta, gelo=gelo, madeira=madeira, liso=liso)
def lum(c): return c @ V(.3, .59, .11)
def luz(S, P, N, c, ao, caixa, mat='liso', mats=None):
    """c = cor chapada; caixa = (ymin, ymax) do bicho inteiro; mats = [(cor hex, material)] troca o material por cor"""
    m = MAT[mat](P, N)
    for cor, nome in mats or ():
        w = np.linalg.norm(c - hexc(cor), axis=1) < .14
        if w.any(): m[w] = MAT[nome](P[w], N[w])
    # luz de cima, sombra embaixo: dá volume mesmo quando o jogo ilumina chapado
    y = np.clip((P[:, 1] - caixa[0]) / max(caixa[1] - caixa[0], .1), 0, 1); up = N[:, 1] * .5 + .5; g = .55 * up + .45 * y
    L = lum(c)[:, None]; sat = np.clip(L + (c - L) * 1.28, 0, 1)  # sombra mais saturada que a luz
    frio = V(.80, .78, .98); quente = V(1.09, 1.055, .985)
    q = np.clip(g[:, None] * 1.25, 0, 1); q = q * q * (3 - 2 * q); cor = (sat * (1 - q) + c * q) * (frio * (1 - q) + quente * q)
    # fresta: escurece para a própria cor, mais funda e viva
    k = (1 - ao)[:, None]; fundo = np.clip(sat ** 1.55 * V(.72, .62, .78), 0, 1); cor = cor * (1 - .78 * k) + fundo * .78 * k
    # quina: onde a pedra é fina a tinta gasta e clareia
    h = .13; conv = np.clip((S.sdf(P - N * h) + h) / h, 0, 1)[:, None]; clara = np.clip(cor * 1.16 + .07, 0, 1); cor = cor * (1 - .62 * conv) + clara * .62 * conv
    # beirada iluminada por trás
    return np.clip(cor * m[:, None], 0, 1)

# Volume do olho (globo saltado e pálpebra de verdade) e as caras de olho fechado, moldadas na pele de cada bicho.
import json, numpy as np, trimesh
from PIL import Image, ImageDraw
from sculpt import V, frame, d_ell, d_cap, hexc
import base4
I = json.load(open('../render/olhos/info.json'))
# pálpebra: quando em volta do olho há máscara, chapéu ou bico, a amostra erra; aqui vai a cor certa da cara
PALPEBRA = dict(siri='e8502e', coruja='2f5fb8', ourico='c98a52', barata='a85a2a', chinelo='fff2dc', frevo='e8a04c', galinha='fff2de', lua='fbeeb8', maritaca='a4e860', pintolixo='ffd02e', potefeijao='8a3620', tatubola='c4895e', quati='7a4224', sagui='6e5f56', tanajura='a8432e', coxinha='f0923a', ursoisopor='eef3f8', tucano='38a8d8', rasgamortalha='c9bdc4', boiuna='1d4a4e')
import re as _re
_c2 = dict(_re.findall(r"^\s*(\w+): \{.*?c2: '#(\w{6})'", open('../render/olhos/lista.js').read(), _re.M))
def dono_id(S): return getattr(S, 'olho_id', None) or S.name.split('__')[0]
def olhos_de(S, extra=()):  # todos os olhos do bicho: (nome, ponto, frente, tamanho, escultura)
    o = []
    for q in [S, *extra]:
        for e in getattr(q, 'desenhados', []): o.append((*e, q))
    if not o:  # os três monstros de olho pintado à mão
        for p, n, d, sq in getattr(S, 'olhos', []): o.append((dono_id(S) + ('_R' if p[0] <= 0 else '_L'), np.array(p), np.array(n), 1.5 * d * 1.1, S))
    return o
def pele(S, p, n, L):  # cor da pele em volta do olho, sem a tinta do olho
    if dono_id(S) in PALPEBRA: return hexc(PALPEBRA[dono_id(S)])
    ds = getattr(S, 'desenhados', [])
    if len(ds) == 2: return np.mean([amostra(S, *e[1:]) for e in ds], 0)  # os dois olhos com a mesma pálpebra
    return amostra(S, p, n, L)
def risco(c, nome, tinta):  # em cara escura o risco preto some: usa a luz do próprio olho
    return hexc(_c2.get(nome[:-2], 'ffd23a')) if np.dot(c, (.3, .59, .11)) < .27 else hexc(tinta)
def amostra(S, p, n, L):
    R = frame(n); Q = np.stack([p + R[:, 0] * L * a + R[:, 1] * L * b for a, b in ((.44, 0), (-.44, 0), (0, -.45), (.32, -.34), (-.32, -.34), (.3, .36), (-.3, .36))]); N = S.normal(Q); Q = Q - N * np.clip(S.sdf(Q), -.4, .4)[:, None]
    c = S.color(Q); g = c @ V(.3, .59, .11); return c[np.argsort(g)[len(g) // 2]]
def dono(P, p):  # peça onde este olho mora
    v = {n: abs(float(q.sdf(p[None])[0])) for n, q in P.items()}; return min(v, key=v.get)
def volume(S, P):
    novas = []
    for nome, p, n, L in S.desenhados:
        q = I[nome]; R = frame(n); w = np.array(q['volta']); ponto = lambda u, v, h=0.: p + R[:, 0] * (u / 512 - .5) * L + R[:, 1] * (.5 - v / 512) * L + n * h
        cx, cy = (w[:, 0].min() + w[:, 0].max()) / 2, (w[:, 1].min() + w[:, 1].max()) / 2; rx, ry = np.ptp(w[:, 0]) / 1024 * L, np.ptp(w[:, 1]) / 1024 * L
        c = pele(S, p, n, L); pc = dono(P, p); o = ponto(cx, cy); prof = min(rx, ry)
        globo = (lambda Q, o=o, R=R, r=V(rx * 1.02, ry * 1.02, prof * .36): d_ell(Q, o - R[:, 2] * r[2] * .28, r, R), np.asarray(c), .05, False)
        # pálpebra: acompanha o contorno de cima e morre nos cantos
        alto = w[w[:, 1] < cy + 6]; alto = alto[np.argsort(alto[:, 0])]; pts = []
        for i, (u, v) in enumerate(alto[::2]):
            t = i / max(len(alto[::2]) - 1, 1); d = V(u - cx, v - cy); d /= np.linalg.norm(d) + 1e-9; pts.append((ponto(u + d[0] * 17, v + d[1] * 17, prof * .06), L * (.018 + .03 * np.sin(np.pi * np.clip(t, .04, .96)))))
        pts = [(a - S.normal(a[None])[0] * np.clip(S.sdf(a[None])[0], -.35, .35), r) for a, r in pts]
        lid = lambda Q, pts=pts: np.minimum.reduce([d_cap(Q, pts[i][0], pts[i + 1][0], pts[i][1], pts[i + 1][1]) for i in range(len(pts) - 1)])
        novas += [(pc, globo), (pc, (lid, np.clip(np.asarray(c) * .93, 0, 1), L * .05, False))]
    for pc, f in novas:
        S.shapes.append(f); P[pc].shapes.append(f); S.__dict__.setdefault('marcas', []).append(pc if pc in set(S.marcas) else '')
    base4.indexa(S)
def fechados(S0, P, extra=()):
    o = []; por = {}
    for e in olhos_de(S0, extra): por.setdefault(dono(P, e[1]), []).append(e)
    for k, cara in enumerate(('Pisca', 'Feliz')):
        for j, (pai, L_) in enumerate(por.items()):
            ms = []; T = 128; im = Image.new('RGB', (T * len(L_), T)); dr = None
            for i, (nome, p, n, L, S) in enumerate(L_):
                q = I[nome]; R = frame(n); w = np.array(q['volta']); c = np.array([w[:, 0].min() + w[:, 0].max(), w[:, 1].min() + w[:, 1].max()]) / 2; g = c + (w - c) * 1.1
                # leque: centro, anéis e contorno, projetado na pele
                an = [c[None]] + [c + (g - c) * f for f in (.35, .7, 1.)]; uv = np.concatenate(an); m = len(w); f = [[0, 1 + a, 1 + (a + 1) % m] for a in range(m)]
                for r in range(2): f += [t for a in range(m) for t in ([1 + r * m + a, 1 + (r + 1) * m + a, 1 + (r + 1) * m + (a + 1) % m], [1 + r * m + a, 1 + (r + 1) * m + (a + 1) % m, 1 + r * m + (a + 1) % m])]
                X = p + np.outer((uv[:, 0] / 512 - .5) * L, R[:, 0]) + np.outer((.5 - uv[:, 1] / 512) * L, R[:, 1]) + n * L * .4
                for _ in range(24): X = X - n * np.clip(S.sdf(X), -.2, .2)[:, None] * .9
                X = X + S.normal(X) * .022; F = np.array(f); fn = np.cross(X[F[:, 1]] - X[F[:, 0]], X[F[:, 2]] - X[F[:, 0]])
                if (fn @ n).mean() < 0: F = F[:, ::-1]
                pc = np.clip(pele(S, p, n, L), 0, 1); a = Image.new('RGB', (512, 512), tuple(int(x * 255) for x in pc)); d = ImageDraw.Draw(a); ink = tuple(int(x * 255) for x in risco(pc, nome, q['tinta'])); rx, ry = np.ptp(w[:, 0]) / 2, np.ptp(w[:, 1]) / 2
                for y in range(512):  # sombra suave da pálpebra
                    z = np.clip((y - (c[1] - ry)) / (2 * ry), 0, 1); d.line([(0, y), (512, y)], fill=tuple(int(255 * min(1, x * (1.04 - .2 * z))) for x in pc))
                s = -1 if cara == 'Feliz' else 1; arco = lambda u: (c[0] + u * rx * .86, c[1] + ry * .12 + s * ry * .34 * (1 - u * u) - (s < 0) * -ry * .1)
                for u in np.linspace(-1, 1, 160): x, y = arco(u); r = 7 + 15 * (1 - abs(u) ** 2.2); d.ellipse([x - r, y - r, x + r, y + r], fill=ink)
                if cara == 'Pisca':
                    fora = 1 if nome.endswith('_R') else -1
                    for z in range(2 + min(q['cil'], 2)): x, y = arco(fora * (.92 - z * .26)); d.line([(x, y), (x + fora * (46 - z * 12), y + 30 + z * 8)], fill=ink, width=13)
                im.paste(a.resize((T, T), Image.LANCZOS), (T * i, 0)); U = np.stack([(uv[:, 0].clip(4, 508) / 512 + i) / len(L_), 1 - uv[:, 1].clip(4, 508) / 512], 1); ms.append((X, F, U))
            off = np.cumsum([0] + [len(x[0]) for x in ms]); X = np.concatenate([x[0] for x in ms]); F = np.concatenate([x[1] + off[i] for i, x in enumerate(ms)]); U = np.concatenate([x[2] for x in ms]); m = trimesh.Trimesh(X, F, process=False)
            m.visual = trimesh.visual.TextureVisuals(uv=U, image=im, material=trimesh.visual.material.PBRMaterial(baseColorTexture=im, metallicFactor=0., roughnessFactor=.55)); o.append((cara + (str(j + 1) if j else ''), m, pai))
    return o

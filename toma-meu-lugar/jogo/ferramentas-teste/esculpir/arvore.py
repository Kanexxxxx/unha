# Oficina de árvore: tronco esculpido + folha de verdade (cada folha é uma lâmina dobrada, com nervura) + fruta assada no galho.
# A malha final é uma só: tronco usa os 11/16 de cima da textura; folhas, miolo e frutas usam oito tiras embaixo.
from props import *
from PIL import Image, ImageDraw, ImageFilter
import trimesh
TX, TIRA = 1024, 320; CW = TX // 8
def hx(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
def U3(v): v = np.asarray(v, float); return v / max(np.linalg.norm(v), 1e-9)
def tira(fn):  # fn(u -1..1, v 0..1) -> rgb 0..255
    v, u = np.meshgrid(np.linspace(1, 0, TIRA), np.linspace(-1, 1, CW), indexing='ij'); return np.clip(fn(u, v), 0, 255)
def mix(a, b, t): return a + (b - a) * np.clip(t, 0, 1)[..., None]
def pfolha(base, ponta, nerv, n=9, borda=None, seed=0, largura=.05):
    g = np.random.default_rng(seed); a, b, c = hx(base), hx(ponta), hx(nerv); f1, f2 = g.uniform(0, 9, 2)
    def fn(u, v):
        q = mix(a, b, v * .75 + .18 * np.sin(u * 5 + f1) * np.sin(v * 11 + f2)); q = q * (1 - .16 * (u < 0))[..., None]
        ve = np.abs(((v * n - np.abs(u) * 1.6) % 1) - .5); q = mix(q, c, np.clip(1 - (.5 - ve) / .12, 0, 1) * .0 + (ve > .44) * .55 * (1 - np.abs(u) * .6))
        q = mix(q, c, (np.abs(u) < largura * (1.3 - v)) * .95)
        if borda: q = mix(q, hx(borda), np.clip((np.abs(u) - .74) / .26, 0, 1) * .7)
        return q
    return tira(fn)
def pmiolo(a, b, seed=1):  # massa escura do fundo da copa, com sombra de folha
    g = np.random.default_rng(seed); im = Image.new('RGB', (CW, TIRA), tuple(int(x) for x in hx(a))); d = ImageDraw.Draw(im)
    for i in range(330):
        x, y, t, L = g.uniform(-8, CW + 8), g.uniform(-8, TIRA + 8), g.uniform(0, 6.28), g.uniform(9, 17); c = mix(hx(a), hx(b), np.array(g.uniform(0, 1)))
        ux, uy = np.cos(t), np.sin(t); d.polygon([(x - ux * L, y - uy * L), (x - uy * L * .32, y + ux * L * .32), (x + ux * L, y + uy * L), (x + uy * L * .32, y - ux * L * .32)], fill=tuple(int(k) for k in np.ravel(c)))
    return np.asarray(im, float)
def pfruta(cor, topo, sol=None, pinta=None, seed=2, gomo=0):
    g = np.random.default_rng(seed); pts = g.uniform([-1, 0], [1, 1], (60, 2))
    def fn(u, v):
        q = mix(hx(cor), hx(topo), np.clip(v * 1.6 - .8, 0, 1))
        if sol: q = mix(q, hx(sol), np.exp(-((u - .3) ** 2 / .16 + (v - .55) ** 2 / .1)))
        if gomo: q = q * (1 - .22 * (np.abs(np.sin(u * gomo * np.pi / 2)) < .16))[..., None]
        if pinta:
            d = np.min([np.hypot((u - x) * 1.4, (v - y) * 2) for x, y in pts], 0); q = mix(q, hx(pinta), (d < .055) * .85)
        return q
    return tira(fn)
class Arvore:
    def __init__(self, nome): self.nome = nome; self.S = Sculpt(nome); self.v, self.f, self.n, self.uv, self.t = [], [], [], [], [np.zeros((TIRA, CW, 3)) + 90 for _ in range(8)]; self.k = 0; self.g = np.random.default_rng(sum(map(ord, nome)))
    def _add(self, v, f, n, uv):
        self.v.append(np.asarray(v, float)); self.f.append(np.asarray(f, int) + self.k); self.n.append(np.asarray(n, float)); self.uv.append(np.asarray(uv, float)); self.k += len(v)
    def _uv(self, cel, u, t):  # cel 0..7, u 0..1, t 0..1
        m = .06; return ((cel + m + u * (1 - 2 * m)) / 8, (TIRA / TX) * (.02 + .96 * t))
    def folha(self, p, d, up, L, w, cel, cai=.2, dobra=.35, fora=None, larga=.42, dupla=False, fina=False):
        p = np.asarray(p, float); d = U3(d); s = U3(np.cross(d, up)); nn = U3(np.cross(s, d)); fora = nn if fora is None else U3(fora)
        def P(t, x): return p + d * L * t + s * w * x + nn * abs(x) * w * dobra + np.array([0, -cai * L * t * t, 0])
        N = U3(nn * .45 + fora)
        if fina: vs = [P(0, 0), P(larga, 1), P(larga, -1), P(1, 0)]; uv = [(.5, 0), (1, larga), (0, larga), (.5, 1)]; fs = [[0, 1, 2], [1, 3, 2]]
        else: h, y = larga * .55, min(larga * 1.5, .8); vs = [P(0, 0), P(h, .86), P(h, -.86), P(y, .8), P(y, -.8), P(1, 0)]; uv = [(.5, 0), (.93, h), (.07, h), (.9, y), (.1, y), (.5, 1)]; fs = [[0, 1, 2], [1, 3, 2], [2, 3, 4], [3, 5, 4]]
        a = np.array(vs); fs = np.array(fs); nf = np.cross(a[fs[0][1]] - a[fs[0][0]], a[fs[0][2]] - a[fs[0][0]])
        if np.dot(nf, nn) < 0: fs = fs[:, ::-1]
        ns = np.array([U3(N + s * x * .35) for x in ([0, 1, -1, 0] if fina else [0, 1, -1, 1, -1, 0])]); uu = [self._uv(cel, *q) for q in uv]
        self._add(vs, fs, ns, uu)
        if dupla: self._add(vs, fs[:, ::-1], ns * np.array([1, .3, 1]), uu)
    def bola(self, c, r, cel=4, sub=2, ruga=.08):  # miolo da copa
        m = trimesh.creation.icosphere(subdivisions=sub); v = m.vertices; q = 1 + ruga * np.sin(v[:, 0] * 7 + c[0]) * np.sin(v[:, 1] * 6) * np.sin(v[:, 2] * 7 + c[2]); r = np.broadcast_to(r, 3)
        F = m.faces; T = v[F].reshape(-1, 3); a = np.arctan2(T[:, 2], T[:, 0]) / np.pi; a = a.reshape(-1, 3); a = np.where(a - a[:, :1] > 1, a - 2, np.where(a - a[:, :1] < -1, a + 2, a)).ravel()
        uv = [self._uv(cel, abs(((x * 2) % 2) - 1), abs(((y + 1) * .9 % 2) - 1)) for x, y in zip(a, T[:, 1])]
        self._add(T * r * np.repeat(q[F].ravel()[:, None], 3, 1) + np.asarray(c), np.arange(len(T)).reshape(-1, 3), T, uv)
    def fruta(self, p, perfil, cel=5, lados=7, d=(0, -1, 0), giro=0.):  # perfil: [(ao longo, raio)...]; pende na direção d
        d = U3(d); a = U3(np.cross(d, (0.3, .2, 1))); b = np.cross(d, a); p = np.asarray(p, float); Lm = perfil[-1][0]; V_, N_, U_ = [], [], []; F_ = []
        for i, (h, r) in enumerate(perfil):
            j0 = perfil[max(i - 1, 0)]; j1 = perfil[min(i + 1, len(perfil) - 1)]; sl = -(j1[1] - j0[1]) / max(j1[0] - j0[0], 1e-6)
            for j in range(lados + 1):
                t = j / lados * TAU + giro; o = a * np.cos(t) + b * np.sin(t); V_.append(p + d * h + o * r); N_.append(U3(o + d * sl)); U_.append(self._uv(cel, j / lados, 1 - h / Lm))
        w = lados + 1
        for i in range(len(perfil) - 1):
            for j in range(lados): q = i * w + j; F_ += [[q, q + 1, q + w], [q + 1, q + w + 1, q + w]]
        V_, F_, N_ = np.array(V_), np.array(F_), np.array(N_); t = F_[lados]; nf = np.cross(V_[t[1]] - V_[t[0]], V_[t[2]] - V_[t[0]])
        if np.dot(nf, N_[t[0]]) < 0: F_ = F_[:, ::-1]
        self._add(V_, F_, N_, U_)
    def pontos(self, blocos, n, baixo=-.75):  # pontos espalhados na casca da copa (união de elipsoides): (ponto, para fora, bloco)
        A = np.array([(r[0] * r[1] * r[2]) ** (2 / 3) for _, r in blocos]); o = []
        for j, (c, r) in enumerate(blocos):
            c = np.asarray(c, float); r = np.asarray(r, float); m = int(n * A[j] / A.sum()) + 1
            for i in range(m):
                y = 1 - 2 * (i + .5) / m; q = np.sqrt(1 - y * y); a = i * 2.39996 + j
                if y < baixo: continue
                e = np.array([np.cos(a) * q, y, np.sin(a) * q]) + self.g.normal(size=3) * .05; p = c + e * r
                if any(k != j and (((p - np.asarray(c2)) / np.asarray(r2)) ** 2).sum() < .8 for k, (c2, r2) in enumerate(blocos)): continue
                o.append((p, U3(e / r), j))
        return o
    def tufo(self, p, N, m, L, w, cels, abre=.9, cai=.25, **k):  # roseta: flor e ponteira
        t = U3(np.cross(N, (.2, 1, .1))); b = np.cross(N, t); g = self.g; a0 = g.uniform(0, 6.28)
        for i in range(m):
            a = a0 + i * TAU / m + g.uniform(-.25, .25); lado = t * np.cos(a) + b * np.sin(a); ab = abre * g.uniform(.75, 1.2); d = U3(N * (1 - ab * .55) + lado * ab); q = g.uniform(.8, 1.18)
            self.folha(np.asarray(p) + lado * L * .06, d, N + lado * -.2, L * q, w * q, cels[int(g.integers(len(cels)))], cai=cai, fora=N, **k)
    def ramo(self, p, N, m, L, w, cels, solta=.55, cai=.2, peso=.75, **k):  # raminho: folhas uma por cima da outra, caindo para fora como telha
        g = self.g; q = np.array([0, -1., 0]); q = q - N * np.dot(q, N); q = U3(q) if np.linalg.norm(q) > .15 else U3(np.cross(N, g.normal(size=3))); b = np.cross(N, q)
        q = U3(q + b * g.uniform(-.7, .7)); b = np.cross(N, q)
        for i in range(m):
            l = (-1 if i % 2 else 1); h = (i // 2) / max((m - 1) / 2, 1); o = np.asarray(p) + q * L * (h * .75 - .45) + b * l * L * .07 + N * (g.uniform(-.05, .1) * L - h * .08 * L)
            ab = (l * .95 * (1 - h * .55) if i < m - 1 or m % 2 == 0 else 0) + g.uniform(-.2, .2); d = U3(q * np.cos(ab) * peso + b * np.sin(ab) + N * (solta + g.uniform(-.2, .25))); e = g.uniform(.82, 1.2)
            self.folha(o, d, N + b * l * -.15, L * e, w * e, cels[int(g.integers(len(cels)))], cai=cai, fora=N, **k)
    def cor_altura(self, p, N, lo, hi):  # em cima pega sol, embaixo sombra
        h = (p[1] - lo) / max(hi - lo, 1e-6) * .65 + .35 * (N[1] * .5 + .5); h += self.g.uniform(-.14, .14); return [0] if h < .34 else [1] if h < .62 else [1, 2] if h < .76 else [2]
    def salva(self, faces=2600, tex=1024, step=.06):
        out = 'out/ilha_' + self.nome; self.S.build(out, step=step, faces=faces, tex=tex); g = trimesh.load(out + '.glb', process=False, force='mesh')
        tv, tf, tn, tu = np.asarray(g.vertices), np.asarray(g.faces), np.asarray(g.vertex_normals), np.asarray(g.visual.uv).copy(); im = Image.open(out + '.png').convert('RGB')
        AL = TX - TIRA; o = Image.new('RGB', (TX, TX)); o.paste(im.resize((TX, AL), Image.LANCZOS), (0, 0))
        for i, t in enumerate(self.t): o.paste(Image.fromarray(np.clip(t, 0, 255).astype(np.uint8)).resize((CW, TIRA)), (i * CW, AL))
        tu[:, 1] = TIRA / TX + tu[:, 1] * AL / TX
        v = np.vstack([tv] + self.v); f = np.vstack([tf] + [q + len(tv) for q in self.f]); n = np.vstack([tn] + self.n); uv = np.vstack([tu] + self.uv)
        m = trimesh.Trimesh(v, f, vertex_normals=n, process=False); m.visual = trimesh.visual.TextureVisuals(uv=uv, image=o, material=trimesh.visual.material.PBRMaterial(baseColorTexture=o, metallicFactor=0., roughnessFactor=.8)); m.export(out + '.glb'); o.save(out + '.png')
        bb = m.bounds; i = {'tris': len(f), 'min': bb[0].round(3).tolist(), 'max': bb[1].round(3).tolist()}; json.dump({'ilha_' + self.nome: i}, open('out/info_ilha_%s.json' % self.nome, 'w')); print(self.nome, i, len(v), 'pontos', flush=True)
def galho(S, pts, r0, r1, col, k=.12, m=4):  # galho torto e afinando
    from base4 import curva
    p = curva(pts, m); n = len(p) - 1; [S.cap(p[i], p[i + 1], r0 + (r1 - r0) * i / n, col, rb=r0 + (r1 - r0) * (i + 1) / n, k=k) for i in range(n)]
def raizes(S, n, r, a, col, y=.8, fora=1.4, seed=0):
    g = np.random.default_rng(seed)
    for i in range(n): t = i * TAU / n + g.uniform(-.25, .25); q = fora * g.uniform(.8, 1.2); S.cap((np.cos(t) * a * .4, y, np.sin(t) * a * .4), (np.cos(t) * q, -.22, np.sin(t) * q), r, col, rb=r * .4, k=.25)

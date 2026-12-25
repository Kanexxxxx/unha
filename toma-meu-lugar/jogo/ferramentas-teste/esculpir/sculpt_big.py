# Escultor por campo de distância: formas que se fundem lisas (argila), rosto pintado na textura.
# Saída: .glb com malha simplificada, UV (xatlas) e textura 1024 com cor + oclusão suave.
import numpy as np, trimesh, xatlas, fast_simplification
from skimage import measure
from PIL import Image

def V(*a): return np.array(a, dtype=np.float64)

def rotm(rx=0.0, ry=0.0, rz=0.0):
    cx, sx = np.cos(rx), np.sin(rx); cy, sy = np.cos(ry), np.sin(ry); cz, sz = np.cos(rz), np.sin(rz)
    X = np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]]); Y = np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]]); Z = np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]])
    return Y @ X @ Z

def hexc(h):
    h = h.lstrip('#'); return np.array([int(h[i:i+2], 16) for i in (0, 2, 4)], dtype=np.float64) / 255

# ---- distâncias -------------------------------------------------------------------------
def _local(P, c, R):
    q = P - c
    return q @ R if R is not None else q   # R colunas = eixos locais; q@R = coords locais

def d_ell(P, c, r, R=None):
    q = _local(P, c, R); r = np.asarray(r, float)
    k0 = np.linalg.norm(q / r, axis=1); k1 = np.linalg.norm(q / (r * r), axis=1)
    return k0 * (k0 - 1.0) / np.maximum(k1, 1e-9)

def d_cap(P, a, b, ra, rb=None):
    rb = ra if rb is None else rb
    a = np.asarray(a, float); b = np.asarray(b, float)
    ba = b - a; pa = P - a
    h = np.clip((pa @ ba) / (ba @ ba), 0, 1)
    return np.linalg.norm(pa - h[:, None] * ba, axis=1) - (ra + (rb - ra) * h)

def d_rbox(P, c, half, rad, R=None):
    q = np.abs(_local(P, c, R)) - (np.asarray(half, float) - rad)
    return np.linalg.norm(np.maximum(q, 0), axis=1) + np.minimum(q.max(axis=1), 0) - rad

def d_cyl(P, c, r, h, rad=0.0, R=None):
    q = _local(P, c, R)
    d = np.stack([np.linalg.norm(q[:, [0, 2]], axis=1) - (r - rad), np.abs(q[:, 1]) - (h / 2 - rad)], 1)
    return np.minimum(d.max(axis=1), 0) + np.linalg.norm(np.maximum(d, 0), axis=1) - rad

def d_torus(P, c, R0, r, R=None):
    q = _local(P, c, R)
    return np.linalg.norm(np.stack([np.linalg.norm(q[:, [0, 2]], axis=1) - R0, q[:, 1]], 1), axis=1) - r

def d_cone(P, a, b, ra, rb):  # tronco de cone arredondado = cápsula de raio variável
    return d_cap(P, a, b, ra, rb)

def smin(a, b, k):
    if k <= 0: return np.minimum(a, b)
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)

def smax(a, b, k):
    return -smin(-a, -b, k)

# ---- modelo ------------------------------------------------------------------------------
class Sculpt:
    def __init__(self, name):
        self.name = name; self.shapes = []; self.paints = []

    # forma que soma volume; k = quanto ela "derrete" no que já existe
    def add(self, fn, color, k=0.25, sub=False):
        self.shapes.append((fn, hexc(color) if isinstance(color, str) else np.asarray(color, float), k, sub)); self.__dict__.setdefault('marcas', []).append(getattr(self, 'peca', '')); return self

    def ell(self, c, r, color, k=0.25, R=None): return self.add(lambda P, c=V(*c), r=V(*r), R=R: d_ell(P, c, r, R), color, k)
    def cap(self, a, b, ra, color, rb=None, k=0.2): return self.add(lambda P, a=V(*a), b=V(*b): d_cap(P, a, b, ra, rb), color, k)
    def rbox(self, c, half, rad, color, k=0.2, R=None): return self.add(lambda P, c=V(*c), h=V(*half): d_rbox(P, c, h, rad, R), color, k)
    def cyl(self, c, r, h, color, rad=0.1, k=0.2, R=None): return self.add(lambda P, c=V(*c): d_cyl(P, c, r, h, rad, R), color, k)
    def torus(self, c, R0, r, color, k=0.1, R=None): return self.add(lambda P, c=V(*c): d_torus(P, c, R0, r, R), color, k)
    def carve(self, fn, color, k=0.08): return self.add(fn, color, k, sub=True)

    # tinta: só muda a cor da superfície dentro do volume
    def paint(self, fn, color, soft=0.0):
        self.paints.append((fn, hexc(color) if isinstance(color, str) else np.asarray(color, float), soft)); self.__dict__.setdefault('depeca', []).append(getattr(self, 'peca', '')); self.quando = getattr(self, 'quando', []) + [len(self.shapes)]; return self

    def sdf(self, P, with_index=False):
        d = None; idx = None; raw = []
        for i, (fn, col, k, sub) in enumerate(self.shapes):
            di = fn(P)
            raw.append(di)
            if d is None:
                d = di; idx = np.zeros(len(P), int)
            elif sub:
                d = smax(d, -di, k)
            else:
                closer = di < d
                d = smin(d, di, k); idx = np.where(closer, i, idx)
        return (d, raw) if with_index else d

    def color(self, P):
        d, raw = self.sdf(P, True)
        # cor do corpo: mistura suave entre as formas mais próximas (sem costura dura)
        W = []; C = []
        for i, (fn, col, k, sub) in enumerate(self.shapes):
            di = raw[i]
            if sub: di = np.abs(di)
            w = np.exp(-np.abs(di) / 0.035) * (np.abs(di) < 0.6)
            W.append(w); C.append(col)
        W = np.stack(W, 1) + 1e-12; C = np.stack(C, 0)
        col = (W @ C) / W.sum(1, keepdims=True)
        dono = np.argmin(np.abs(np.stack(raw, 1)), 1) if getattr(self, 'camadas', False) else None  # tinta não pega em peça posta depois dela
        for j, (fn, pc, soft) in enumerate(self.paints):
            if soft == 'adesivo':
                c, a = fn(P); col = col * (1 - a[:, None]) + c * a[:, None]; continue
            di = fn(P)
            a = np.clip(0.5 - di / max(soft, 0.004), 0, 1) if soft > 0 else np.clip(0.5 - di / 0.006, 0, 1)
            if dono is not None: a = a * (dono < self.quando[j])
            col = col * (1 - a[:, None]) + pc[None, :] * a[:, None]
        return col

    def mascara(self, P):  # onde tem adesivo (olho): não leva sombra nem textura de material
        m = np.zeros(len(P))
        for fn, pc, soft in self.paints:
            if soft == 'adesivo': m = np.maximum(m, fn(P)[1])
        return m

    def caixa_toda(self):
        if '_cx' not in self.__dict__:
            g = np.stack(np.meshgrid(np.arange(-7, 7, .25), np.arange(-1, 11, .2), np.arange(-7, 7, .25), indexing='ij'), -1).reshape(-1, 3); q = g[self.sdf(g) < .1]; self._cx = (q[:, 1].min(), q[:, 1].max())
        return self._cx

    def normal(self, P, e=0.01):
        n = np.stack([self.sdf(P + V(e, 0, 0)) - self.sdf(P - V(e, 0, 0)),
                      self.sdf(P + V(0, e, 0)) - self.sdf(P - V(0, e, 0)),
                      self.sdf(P + V(0, 0, e)) - self.sdf(P - V(0, 0, e))], 1)
        return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)

    def ao(self, P, N):
        occ = np.zeros(len(P)); sca = 1.0; d0 = self.sdf(P)
        for i in range(5):
            h = 0.05 + 0.12 * i
            occ += (h + d0 - self.sdf(P + N * h)) * sca; sca *= 0.72
        return np.clip(1 - 1.1 * occ, 0, 1)

    # ---- malha ------------------------------------------------------------------------
    def build(self, out, step=0.035, faces=11000, tex=1024, pad=0.3):
        # caixa: amostra grossa para achar os limites
        box = getattr(self, 'bounds', None)  # peça oca: caixa dada de fora, a malha fica aberta nos cortes
        lo = np.array([-9.0, -4.0, -9.0]); hi = np.array([9.0, 15.0, 9.0])
        g = np.stack(np.meshgrid(*[np.arange(lo[i], hi[i], 0.25) for i in range(3)], indexing='ij'), -1).reshape(-1, 3)
        inside = g[self.sdf(g) < 0.12]
        lo = inside.min(0) - pad; hi = inside.max(0) + pad
        if box: lo, hi = np.array(box[0], float), np.array(box[1], float)
        axes = [np.arange(lo[i], hi[i] + step, step) for i in range(3)]
        G = np.stack(np.meshgrid(*axes, indexing='ij'), -1)
        vol = np.empty(G.shape[:3])
        flat = G.reshape(-1, 3); fv = vol.reshape(-1)
        # banda estreita: só calcula fino perto da superfície
        k = 5; sh = [int(np.ceil(n / k)) + 1 for n in vol.shape]
        cg = np.stack(np.meshgrid(*[lo[i] + (np.arange(sh[i]) * k + k / 2) * step for i in range(3)], indexing='ij'), -1).reshape(-1, 3)
        cv = np.concatenate([self.sdf(cg[s:s + 200000]) for s in range(0, len(cg), 200000)]).reshape(sh)
        ii = [np.arange(n) // k for n in vol.shape]
        up = cv[np.ix_(*ii)]; fv[:] = up.reshape(-1); near = np.flatnonzero(np.abs(fv) < k * step * 1.9)
        for s in range(0, len(near), 200000):
            q = near[s:s + 200000]; fv[q] = self.sdf(flat[q])
        verts, fcs, _, _ = measure.marching_cubes(vol, 0.0, spacing=(step, step, step))
        verts = verts + lo
        # skimage já orienta para fora (valor cresce para fora)
        # suaviza ANTES de reduzir (depois, com triângulo grande, entortaria parede reta)
        dense = trimesh.Trimesh(verts, fcs, process=False); trimesh.smoothing.filter_taubin(dense, iterations=6)
        v2, f2 = fast_simplification.simplify(np.asarray(dense.vertices, np.float32), fcs.astype(np.int32), target_count=faces) if len(fcs) > faces else (dense.vertices, fcs)
        mesh = trimesh.Trimesh(v2, f2, process=True); V0 = np.array(mesh.vertices); W = V0.copy()
        for _ in range(3):
            n = self.normal(W); W = W - n * np.clip(self.sdf(W), -.06, .06)[:, None]
        # vértice que, ao encostar na superfície, puxou triângulo pelo ar volta para onde estava
        def air(V):
            T = V[mesh.faces]; return np.maximum.reduce([self.sdf(T.mean(1))] + [self.sdf((T[:, i] + T[:, (i + 1) % 3]) / 2) for i in range(3)])
        bad = np.unique(mesh.faces[(air(W) > .1) & (air(W) > air(V0) + .02)]); W[bad] = V0[bad]; mesh.vertices = W
        self.air = float((air(W) > .12).mean())
        if getattr(self, 'apara', None): mesh.vertices = self.apara(np.array(mesh.vertices)); mesh.update_faces(mesh.area_faces > 1e-7)
        # farelo: pedacinho solto com meia dúzia de triângulos
        cc = trimesh.graph.connected_components(mesh.face_adjacency, nodes=np.arange(len(mesh.faces)), min_len=16)
        keep = np.zeros(len(mesh.faces), bool)
        for c in cc: keep[c] = True
        if getattr(self, 'drop', None): keep &= ~self.drop(mesh.vertices[mesh.faces].mean(1))
        mesh.update_faces(keep); mesh.remove_unreferenced_vertices()
        vmap, idx, uvs = xatlas.parametrize(mesh.vertices, mesh.faces)
        V3 = mesh.vertices[vmap]; F = idx
        img = self.bake(V3, F, uvs, tex)
        img = img.resize((tex, tex), Image.LANCZOS)
        normals = self.normal(V3)
        m = trimesh.Trimesh(V3, F, vertex_normals=normals, process=False)
        m.visual = trimesh.visual.TextureVisuals(uv=uvs, image=img,
            material=trimesh.visual.material.PBRMaterial(baseColorTexture=img, metallicFactor=0.0, roughnessFactor=0.55))
        m.export(out + '.glb'); img.save(out + '.png')
        bb = m.bounds
        return {'ar': round(self.air, 4), 'tris': len(F), 'min': bb[0].round(3).tolist(), 'max': bb[1].round(3).tolist()}

    def bake(self, V3, F, uvs, S):
        P = []; pix = []
        T = uvs[F] * S  # (n,3,2)
        for t in range(len(F)):
            a, b, c = T[t]
            x0, y0 = np.floor(np.minimum(np.minimum(a, b), c)).astype(int) - 1
            x1, y1 = np.ceil(np.maximum(np.maximum(a, b), c)).astype(int) + 1
            xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1, S)), np.arange(max(y0, 0), min(y1, S)))
            q = np.stack([xs.ravel() + 0.5, ys.ravel() + 0.5], 1)
            v0 = b - a; v1 = c - a; v2 = q - a
            den = v0[0] * v1[1] - v1[0] * v0[1]
            if abs(den) < 1e-12: continue
            l1 = (v2[:, 0] * v1[1] - v1[0] * v2[:, 1]) / den
            l2 = (v0[0] * v2[:, 1] - v2[:, 0] * v0[1]) / den
            l0 = 1 - l1 - l2
            e = -min(1.2 / max(np.sqrt(abs(den)), 1e-6), 0.25)  # folga de ~1 pixel na borda
            ok = (l0 >= e) & (l1 >= e) & (l2 >= e)
            if not ok.any(): continue
            strict = (l0 >= 0) & (l1 >= 0) & (l2 >= 0)
            w = np.clip(np.stack([l0[ok], l1[ok], l2[ok]], 1), 0, None); w /= w.sum(1, keepdims=True)
            P.append(w @ V3[F[t]]); pix.append(np.concatenate([q[ok].astype(int), strict[ok][:, None].astype(int)], 1))
        P = np.concatenate(P); pix = np.concatenate(pix)
        N = self.normal(P)
        col = np.zeros((len(P), 3))
        for s in range(0, len(P), 300000):
            sl = slice(s, s + 300000)
            c = self.color(P[sl]); ao = self.ao(P[sl], N[sl])
            col[sl] = c * (0.62 + 0.38 * ao[:, None])
        img = np.zeros((S, S, 3)); mask = np.zeros((S, S), bool)
        for flag in (0, 1):  # borda primeiro, depois o miolo por cima
            k = pix[:, 2] == flag
            img[S - 1 - pix[k, 1], pix[k, 0]] = col[k]; mask[S - 1 - pix[k, 1], pix[k, 0]] = True
        # preenche o fundo com a cor da ilha mais próxima (sem costura escura no mipmap)
        from scipy import ndimage
        _, (iy, ix) = ndimage.distance_transform_edt(~mask, return_indices=True)
        img = img[iy, ix]
        img = np.nan_to_num(np.clip(img, 0, 1))
        return Image.fromarray((img * 255).astype(np.uint8))

# ---- rosto (tinta) -----------------------------------------------------------------------
# lugar na superfície: raio a partir de `origin` na direção (yaw, pitch); devolve ponto e normal
def surface_point(S, origin, direction):
    o = np.asarray(origin, float); d = np.asarray(direction, float); d = d / np.linalg.norm(d)
    t = 0.0
    for _ in range(200):
        p = o + d * t; dist = S.sdf(p[None])[0]
        if dist < 0.002: break
        t += max(dist * 0.8, 0.003)
    n = S.normal(p[None])[0]
    return p, n

def frame(n, up=V(0, 1, 0)):
    z = -n / np.linalg.norm(n)  # -Z local aponta para fora? usamos colunas x,y,n
    x = np.cross(up, n)
    if np.linalg.norm(x) < 1e-3: x = np.cross(V(0, 0, 1), n)
    x /= np.linalg.norm(x); y = np.cross(n, x)
    return np.stack([x, y, n], 1)  # colunas: direita, cima, fora

# olho desenhado (render/olhos): cada bicho tem o seu, colado na pele como adesivo
OLHOS_D = '/tmp/claude-0/s/139897283381/scratchpad/render/olhos/out/'; _IM = {}; SO_BASE = False
def adesivo(S, p, n, d, sx, id=None, k=None):
    import os
    id = id or getattr(S, 'olho_id', None) or S.name.split('__')[0]
    if id == 'galocha' and p[1] > 4.2: id = 'sapo'
    f = OLHOS_D + '%s_%s_%s.png' % (id, 'R' if sx > 0 else 'L', 'base' if SO_BASE else 'cheio')
    if not os.path.exists(f): return False
    L = 1.5 * d * (k or getattr(S, 'olho_k', 1.1)); p = np.array(p); S.__dict__.setdefault('desenhados', []).append((id + ('_R' if sx > 0 else '_L'), p, np.array(n), L)); return colar(S, f, p, n, L)
def colar(S, f, p, n, L, fundo=.42):  # cola um desenho (png com transparência) na pele, de frente para n
    if f not in _IM: _IM[f] = np.asarray(Image.open(f).convert('RGBA').resize((512, 512))).astype(float) / 255
    im = _IM[f]; R = frame(n); p = np.array(p)
    def cola(P):
        q = (P - p) @ R; u = (.5 + q[:, 0] / L) * 512 - .5; v = (.5 - q[:, 1] / L) * 512 - .5; ok = (u > 0) & (v > 0) & (u < 510) & (v < 510) & (np.abs(q[:, 2]) < L * fundo)
        c = np.zeros((len(P), 3)); a = np.zeros(len(P)); U, W = u[ok], v[ok]; i, j = U.astype(int), W.astype(int); fu, fv = (U - i)[:, None], (W - j)[:, None]
        r = (im[j, i] * (1 - fu) + im[j, i + 1] * fu) * (1 - fv) + (im[j + 1, i] * (1 - fu) + im[j + 1, i + 1] * fu) * fv
        c[ok] = r[:, :3]; a[ok] = r[:, 3]; return c, a
    S.paints.append((cola, None, 'adesivo')); S.__dict__.setdefault('depeca', []).append(getattr(S, 'peca', '')); S.quando = getattr(S, 'quando', []) + [len(S.shapes)]; return True

def eye(S, p, n, d, iris=None, look=(0.0, 0.0), squash=1.0, ink='201826', sx=1, brow=None, browUp=0.0, happy=False):
    R = frame(n)
    x, y = R[:, 0], R[:, 1]
    def at(u, v): return p + x * u + y * v
    if adesivo(S, p, n, d, sx):
        if brow is not None:  # sobrancelha afinada na ponta
            a = at(-sx * d * 0.36, d * (0.78 + browUp) - brow * d * 0.24); b = at(sx * d * 0.4, d * (0.78 + browUp) + brow * d * 0.24)
            S.paint(lambda P, a=a, b=b: d_cap(P, a, b, d * 0.125, d * 0.05), ink)
        return
    def disc(c, rx, ry, rot=0.0):
        Rr = R @ rotm(0, 0, rot)
        return lambda P, c=c, Rr=Rr: d_ell(P, c, V(rx, ry, 0.3), Rr)
    if happy:
        for i in range(9):
            t = i / 8 * 2 - 1
            c = at(t * d * 0.4, -d * 0.3 * t * t * -1 - d * 0.05)
            S.paint(lambda P, c=c: np.linalg.norm(P - c, axis=1) - d * 0.09, ink)
        return
    S.paint(disc(p, d * 0.43, d * 0.5 * squash), ink)
    if iris:
        S.paint(lambda P, c=at(0, -d * 0.24 * squash), inner=disc(p, d * 0.43, d * 0.5 * squash):
                np.maximum(d_ell(P, c, V(d * 0.33, d * 0.2 * squash, 0.3), R), inner(P)), iris, soft=0.03)
    lx, ly = look
    S.paint(disc(at(-d * 0.15 + lx * d * 0.12, d * 0.2 * squash + ly * d * 0.1), d * 0.17, d * 0.17 * squash), 'ffffff')
    S.paint(disc(at(d * 0.17 + lx * d * 0.08, -d * 0.2 * squash), d * 0.075, d * 0.075 * squash), 'ffffff')
    if brow is not None:
        a = at(-sx * d * 0.3, d * (0.68 + browUp) - brow * d * 0.2)
        b = at(sx * d * 0.36, d * (0.68 + browUp) + brow * d * 0.2)
        S.paint(lambda P, a=a, b=b: d_cap(P, a, b, d * 0.11), ink)

def stroke(S, pts, th, color):
    for a, b in zip(pts[:-1], pts[1:]):
        S.paint(lambda P, a=a, b=b: d_cap(P, a, b, th), color)

def smile(S, p, n, w, curve, th, color='201826'):
    R = frame(n); x, y = R[:, 0], R[:, 1]
    pts = [p + x * (t * w / 2) + y * (curve * t * t) for t in np.linspace(-1, 1, 9)]
    stroke(S, pts, th, color)

def mouth_open(S, p, n, w, h, inner='5c222e', tongue='ff7680'):
    R = frame(n)
    S.paint(lambda P: d_ell(P, p, V(w / 2, h / 2, 0.5), R), inner)
    S.paint(lambda P: np.maximum(d_ell(P, p + R[:, 1] * (-h * 0.28), V(w * 0.32, h * 0.25, 0.5), R), d_ell(P, p, V(w / 2, h / 2, 0.5), R)), tongue)

def blush(S, p, n, w, color='ff8fa6'):
    R = frame(n)
    S.paint(lambda P: d_ell(P, p, V(w / 2, w * 0.3, 0.5), R), color, soft=0.04)

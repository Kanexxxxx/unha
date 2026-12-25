import os
# Ferramentas comuns das levas novas (chars4 em diante): olho de brasa, pelo em mecha, dente, garra, escama.
import sys, os, json, sculpt_big; sys.modules['sculpt'] = sculpt_big
import numpy as np
from sculpt import *
INK = '201826'; TAU = 2 * np.pi; C = {}
def reg(fn): C[fn.__name__] = fn; return fn
def Fz(S, x, y): return surface_point(S, (x, y, -9), (0, 0, 1))
def ang(P): return np.arctan2(P[:, 2], P[:, 0])
def rad(P): return np.hypot(P[:, 0], P[:, 2])
def seg(S, pts, r0, r1, col, k=.05):
    pts = [V(*p) for p in pts]; n = len(pts) - 1
    for i in range(n): S.cap(pts[i], pts[i + 1], r0 + (r1 - r0) * i / n, col, rb=r0 + (r1 - r0) * (i + 1) / n, k=k)
def curva(pts, m=5):  # Catmull-Rom: poucos pontos viram uma linha lisa
    p = [V(*q) for q in pts]; p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]; o = []
    for i in range(1, len(p) - 2):
        for t in np.arange(m) / m: o.append(.5 * (2 * p[i] + (p[i + 1] - p[i - 1]) * t + (2 * p[i - 1] - 5 * p[i] + 4 * p[i + 1] - p[i + 2]) * t * t + (3 * p[i] - p[i - 1] - 3 * p[i + 1] + p[i + 2]) * t ** 3))
    return o + [p[-2]]
def cone(S, a, b, r, col, rb=.03, k=.04): S.add(lambda P, a=V(*a), b=V(*b): d_cone(P, a, b, r, rb), col, k)
def mirror(fn, name):
    S = Sculpt(name); fn(S, 1); T = Sculpt(name[:-1] + 'R'); fn(T, -1); return S, T
def olho(S, p, n, d, **o):  # olho de brinquedo; fica anotado para a pálpebra
    S.__dict__.setdefault('olhos', []).append((p, n, d, o.get('squash', 1.0))); eye(S, p, n, d, **o)
def brasa(S, p, n, d, cor, sx, a=.35, miolo='fff6c0', fenda=True, fundo='0c0812', corte=.12):
    # olho aceso no fundo da órbita: borda escura que some na pele, íris acesa cortada pela pálpebra, fenda
    S.__dict__.setdefault('olhos', []).append((p, n, d, .8))
    if adesivo(S, p, n, d, sx): return
    R = frame(n) @ rotm(rz=sx * a); q = lambda P: (P - p) @ R
    S.paint(lambda P: d_ell(P, p, V(d * .66, d * .5, .5), R), fundo, soft=.12)
    iris = lambda P, s=1.: np.maximum(d_ell(P, p, V(d * .46 * s, d * .36 * s, .5), R), q(P)[:, 1] - d * corte)
    S.paint(lambda P: iris(P), cor); S.paint(lambda P: np.maximum(d_ell(P, p - R[:, 1] * d * .16, V(d * .34, d * .16, .5), R), iris(P)), miolo, soft=.12)
    if fenda: S.paint(lambda P: np.maximum(d_ell(P, p, V(d * .07, d * .34, .5), frame(n)), iris(P)), '14060c')
    S.paint(lambda P: np.linalg.norm(P - p - R[:, 0] * -d * .17 - R[:, 1] * d * .02, axis=1) - d * .065, 'ffffff')
def pelo(S, c, r, n, comp, col, seed=1, filtro=None, cai=.4, base=.26, k=.09, ponta=None):  # mechas em volta de um elipsoide
    g = np.random.default_rng(seed); c = V(*c); r = V(*r)
    for i in range(n):
        y = 1 - 2 * (i + .5) / n; q = np.sqrt(1 - y * y); a = i * 2.39996; d = V(q * np.cos(a), y, q * np.sin(a))
        if filtro and not filtro(d): continue
        o = c + d * r * .93; L = comp * g.uniform(.75, 1.25); e = o + d * L * .75 + V(0, -cai * L, 0)
        cone(S, o, e, base, col, k=k)
        if ponta: S.paint(lambda P, e=e, L=L: np.linalg.norm(P - e, axis=1) - L * .5, ponta, soft=.18)
def dentes(S, pts, L, r, col='f6ecd2', dy=-1, dz=-.15):
    for p in pts: p = V(*p); cone(S, p, p + V(0, dy * L, dz * L), r, col, k=.01)
def garras(S, c, n, L, r, col, d=(0, -.35, -1), abre=.22, k=.03):
    c = V(*c); d = V(*d)
    for i in range(n): t = i - (n - 1) / 2; o = c + V(t * abre, 0, 0); m = o + d * L * .55 + V(0, L * .18, 0); seg(S, [o, m, o + d * L], r, r * .25, col, k=k)
def salva(nm):
    r = C[nm](); parts = r if isinstance(r, dict) else {'body': r}; out = {}; D = os.environ.get('SAI', 'rasc/')
    for pn, S in parts.items():
        key = nm if pn == 'body' else nm + '__' + pn; b = pn == 'body'
        out[key] = S.build(D + key, step=float(os.environ.get('STEP', .045)), faces=int(os.environ.get('FACES', 9000)) if b else 7000 if pn in ('Head', 'Extra') else 3000, tex=int(os.environ.get('TEX', 1024)) if b or pn in ('Head', 'Extra') else 512)
        if b and getattr(S, 'olhos', None):
            L = []
            for p, n, d, sq in S.olhos[:2]:
                R = frame(n); Q = np.stack([p + R[:, 0] * d * a + R[:, 1] * d * e for a, e in ((.72, 0), (-.72, 0), (0, -.7), (.55, -.5), (-.55, -.5))]); Q = Q - S.normal(Q) * S.sdf(Q)[:, None]
                L.append(dict(p=p.tolist(), n=n.tolist(), w=d * .43, h=d * .5 * sq, c=(np.median(S.color(Q), axis=0) * .93).tolist()))
            json.dump(L, open(D + 'olhos_%s.json' % nm, 'w'))
    json.dump(out, open(D + 'info_%s.json' % nm, 'w')); print(nm, flush=True)

# ---- escultor rápido: só calcula perto da superfície e assa a sombra nos vértices (mesmo desenho, ~8x menos conta)
from skimage import measure
import trimesh, xatlas, fast_simplification
from scipy import ndimage
def _sdf(S, P, n=200000):
    o = np.empty(len(P))
    for s in range(0, len(P), n): o[s:s + n] = S.sdf(P[s:s + n])
    return o
from scipy.spatial import cKDTree
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../tools/py')))
import pymeshlab
def _enxuga(self, v, fc, faces):
    # menos triângulos sem furar nem costurar pedaços vizinhos: quádricas com peso no plano, sem virar triângulo, sem mudar a topologia
    if len(fc) > faces:
        ms = pymeshlab.MeshSet(verbose=False); ms.add_mesh(pymeshlab.Mesh(v, fc)); ms.meshing_decimation_quadric_edge_collapse(targetfacenum=faces, qualitythr=.4 if os.environ.get('TOPO', '1') == '1' else .05, preservenormal=os.environ.get('TOPO', '1') == '1', preservetopology=os.environ.get('TOPO', '1') == '1', optimalplacement=True, planarquadric=True, planarweight=.004, autoclean=True)
        q = ms.current_mesh(); v2, f2 = q.vertex_matrix(), q.face_matrix()
        if len(f2) > faces * 1.06: v2, f2 = fast_simplification.simplify(v2.astype(np.float32), f2.astype(np.int32), target_count=int(faces), agg=2)
    else: v2, f2 = v, fc
    m = trimesh.Trimesh(v2, f2, process=False)
    for _ in range(2): P = m.vertices; m.vertices = P - self.normal(P) * np.clip(self.sdf(P), -.04, .04)[:, None]
    # farelo solto: casca minúscula que não encosta em nada
    cc_ = trimesh.graph.connected_components(m.face_adjacency, nodes=np.arange(len(m.faces)), min_len=1); keep = np.zeros(len(m.faces), bool)
    for c in cc_: keep[c] = len(c) >= 8 and np.ptp(m.triangles[c].reshape(-1, 3), 0).max() > .12  # dente e bigode ficam
    m.update_faces(keep); m.remove_unreferenced_vertices()
    return m
def build(self, out, step=.035, faces=11000, tex=1024, pad=.3):
    lo = np.array([-10., -1., -10.]); hi = np.array([10., 13., 10.])
    g = np.stack(np.meshgrid(*[np.arange(lo[i], hi[i], .25) for i in range(3)], indexing='ij'), -1).reshape(-1, 3); g = g[_sdf(self, g) < .16]; lo = g.min(0) - pad; hi = g.max(0) + pad
    M = 5; n = [int(np.ceil((hi[i] - lo[i]) / step / M)) for i in range(3)]; cs = step * M
    cc = np.stack(np.meshgrid(*[np.arange(k + 1) for k in n], indexing='ij'), -1); cv = _sdf(self, (cc * cs + lo).reshape(-1, 3)).reshape(cc.shape[:3])
    vol = ndimage.zoom(cv, [(k * M + 1) / (k + 1) for k in n], order=1, grid_mode=False)  # longe: estimativa
    a = np.stack([cv[i:i + n[0], j:j + n[1], k:k + n[2]] for i in (0, 1) for j in (0, 1) for k in (0, 1)]); near = np.abs(a).min(0) < cs * 1.9; near |= (a.min(0) < 0) & (a.max(0) > 0)
    near = ndimage.binary_dilation(near); f = np.zeros(vol.shape, bool); up = np.repeat(np.repeat(np.repeat(near, M, 0), M, 1), M, 2); f[:-1, :-1, :-1] = up; f = ndimage.binary_dilation(f)
    ix = np.argwhere(f); vol[f] = _sdf(self, ix * step + lo)
    v, fc, _, _ = measure.marching_cubes(vol, 0., spacing=(step,) * 3); v = v + lo
    alvo = v[::max(1, len(v) // 40000)]
    for vez, mais in enumerate((1, 1.25)):  # confere: nada de furo, nada de pele faltando; se faltou, mais triângulos
        m = _enxuga(self, v, fc, int(faces * mais)); d, _ = cKDTree(trimesh.sample.sample_surface(m, 60000, seed=1)[0]).query(alvo); falta = float(np.quantile(d, .9995)); e = np.sort(np.concatenate([m.faces[:, [0, 1]], m.faces[:, [1, 2]], m.faces[:, [2, 0]]]), 1); u, c = np.unique(e, axis=0, return_counts=True); b = u[c == 1]; furo = float(np.linalg.norm(m.vertices[b[:, 0]] - m.vertices[b[:, 1]], axis=1).sum()) if len(b) else 0.
        if falta < .12 and furo < .25: break
    if falta >= .1 or furo >= .25: print('  !! pele', os.path.basename(out), 'falta %.2f furo %.2f' % (falta, furo), flush=True)
    vm, F, uv = xatlas.parametrize(m.vertices, m.faces); V3 = m.vertices[vm]; img = _bake(self, V3, F, uv, tex * 3 // 2).resize((tex, tex), Image.LANCZOS)
    o = trimesh.Trimesh(V3, F, vertex_normals=self.normal(V3), process=False)
    o.visual = trimesh.visual.TextureVisuals(uv=uv, image=img, material=trimesh.visual.material.PBRMaterial(baseColorTexture=img, metallicFactor=0., roughnessFactor=.55)); o.export(out + '.glb'); img.save(out + '.png')
    return {'tris': len(F), 'min': o.bounds[0].round(3).tolist(), 'max': o.bounds[1].round(3).tolist()}
def _bake(self, V3, F, uv, S):
    # sombra: nos vértices, nos meios de aresta e no centro de cada triângulo; dentro dele interpola por quadrantes
    T = V3[F]; mid = np.stack([(T[:, 0] + T[:, 1]) / 2, (T[:, 1] + T[:, 2]) / 2, (T[:, 2] + T[:, 0]) / 2], 1); Q = np.concatenate([V3, mid.reshape(-1, 3)]); ao = np.concatenate([self.ao(Q[s:s + 60000], self.normal(Q[s:s + 60000])) for s in range(0, len(Q), 60000)])
    av = ao[:len(V3)][F]; am = ao[len(V3):].reshape(-1, 3); PP = []; pix = []; A = []; tt = uv[F] * S
    for t in range(len(F)):
        a, b, c = tt[t]; x0, y0 = np.floor(np.minimum(np.minimum(a, b), c)).astype(int) - 1; x1, y1 = np.ceil(np.maximum(np.maximum(a, b), c)).astype(int) + 1
        xs, ys = np.meshgrid(np.arange(max(x0, 0), min(x1, S)), np.arange(max(y0, 0), min(y1, S))); q = np.stack([xs.ravel() + .5, ys.ravel() + .5], 1); v0 = b - a; v1 = c - a; d = q - a; den = v0[0] * v1[1] - v1[0] * v0[1]
        if abs(den) < 1e-12: continue
        l1 = (d[:, 0] * v1[1] - v1[0] * d[:, 1]) / den; l2 = (v0[0] * d[:, 1] - d[:, 0] * v0[1]) / den; l0 = 1 - l1 - l2; e = -min(1.2 / max(np.sqrt(abs(den)), 1e-6), .25); ok = (l0 >= e) & (l1 >= e) & (l2 >= e)
        if not ok.any(): continue
        st = (l0 >= 0) & (l1 >= 0) & (l2 >= 0); w = np.clip(np.stack([l0[ok], l1[ok], l2[ok]], 1), 0, None); w /= w.sum(1, keepdims=True); PP.append(w @ T[t])
        A.append((w * (2 * w - 1)) @ av[t] + 4 * (w[:, 0] * w[:, 1] * am[t, 0] + w[:, 1] * w[:, 2] * am[t, 1] + w[:, 2] * w[:, 0] * am[t, 2])); pix.append(np.concatenate([q[ok].astype(int), st[ok][:, None].astype(int)], 1))
    P = np.concatenate(PP); pix = np.concatenate(pix); A = np.clip(np.concatenate(A), 0, 1); col = np.empty((len(P), 3))
    dono = getattr(self, 'full', None) or self; import materiais, pintura; mat = getattr(self, 'mat', None) or getattr(dono, 'mat', None) or materiais.de(dono.name)
    for s in range(0, len(P), 150000):
        p = P[s:s + 150000]; c = self.color(p); a = A[s:s + 150000]
        if mat is None: col[s:s + 150000] = c * (.62 + .38 * a[:, None]); continue
        k = dono.mascara(p)[:, None]; col[s:s + 150000] = pintura.luz(dono, p, self.normal(p), c, a, getattr(self, 'cx', None) or dono.caixa_toda(), mat, getattr(dono, 'mats', None)) * (1 - k) + c * k
    img = np.zeros((S, S, 3)); mk = np.zeros((S, S), bool)
    for fl in (0, 1): k = pix[:, 2] == fl; img[S - 1 - pix[k, 1], pix[k, 0]] = col[k]; mk[S - 1 - pix[k, 1], pix[k, 0]] = True
    _, (iy, ix) = ndimage.distance_transform_edt(~mk, return_indices=True); return Image.fromarray((np.nan_to_num(np.clip(img[iy, ix], 0, 1)) * 255).astype(np.uint8))
Sculpt.build = build

# ---- poda por célula: cada pedaço do espaço só consulta as formas que passam por ali
CEL = 1.0; ORI = np.array([-11., -3., -11.]); DIM = np.array([22, 18, 22])
_c = np.stack(np.meshgrid(*[(np.arange(k) + .5) * CEL for k in DIM], indexing='ij'), -1).reshape(-1, 3) + ORI
_o = np.stack(np.meshgrid(*[(-.34, 0., .34)] * 3, indexing='ij'), -1).reshape(-1, 3)
_G = (_c[:, None] + _o[None]).reshape(-1, 3)
def indexa(S):  # forma entra na célula se em algum ponto dela estiver a menos de ~meio passo
    S.lst = [[] for _ in range(len(_c))]
    for i, (fn, col, k, sub) in enumerate(S.shapes):
        d = np.empty(len(_G))
        for s in range(0, len(_G), 120000): d[s:s + 120000] = fn(_G[s:s + 120000])
        for c in np.flatnonzero(d.reshape(-1, 27).min(1) < .78): S.lst[c].append(i)
_sdf0, _color0 = Sculpt.sdf, Sculpt.color
def _grupos(P):
    q = np.clip(((P - ORI) / CEL).astype(int), 0, DIM - 1); key = (q[:, 0] * DIM[1] + q[:, 1]) * DIM[2] + q[:, 2]; o = np.argsort(key, kind='stable'); ks = key[o]; cut = np.flatnonzero(np.diff(ks)) + 1
    return [(key[g[0]], g) for g in np.split(o, cut)] if len(P) else []
def sdf(self, P, with_index=False):
    if with_index or not hasattr(self, 'lst'): return _sdf0(self, P, with_index)
    out = np.full(len(P), .6)
    for c, g in _grupos(P):
        Q = P[g]; d = None
        for i in self.lst[c]:
            fn, col, k, sub = self.shapes[i]; di = fn(Q)
            if d is None: d = di if not sub else np.full(len(Q), .6)
            else: d = smax(d, -di, k) if sub else smin(d, di, k)
        if d is not None: out[g] = d
    return out
def color(self, P):
    if not hasattr(self, 'lst'): return _color0(self, P)
    col = np.full((len(P), 3), .5); nit = getattr(self, 'nitido', False)  # nítido: cor não escorre de uma peça para a outra
    if nit: nomes = {n: i for i, n in enumerate(dict.fromkeys(self.marcas))}; mk = np.array([nomes[m] for m in self.marcas]); quem = np.zeros(len(P), int)
    cam = getattr(self, 'camadas', False) and not nit  # camadas: tinta não pega em peça posta depois dela, e a cor não escorre
    if cam: dona = np.zeros(len(P), int)
    for c, g in _grupos(P):
        Q = P[g]; num = np.zeros((len(Q), 3)); den = np.full(len(Q), 1e-30); perto = np.full(len(Q), 9.)
        for i in self.lst[c]:
            fn, cc, k, sub = self.shapes[i]; d = np.abs(fn(Q))
            if nit: m = d < perto; perto[m] = d[m]; q = quem[g]; q[m] = mk[i]; quem[g] = q
            if cam: m = d < perto; perto[m] = d[m]; q = dona[g]; q[m] = i; dona[g] = q
            w = np.exp(-d / (min(.012 + k * .11, .05) if nit or cam else .035)); num += w[:, None] * cc; den += w
        col[g] = num / den[:, None]
    for j, (fn, pc, soft) in enumerate(self.paints):
        so = (quem == nomes.get(self.depeca[j], 0)) if nit else (dona < self.quando[j]) if cam else None
        if soft == 'adesivo':
            c, a = fn(P); a = a * so if so is not None else a; m = a > 0; col[m] = col[m] * (1 - a[m, None]) + c[m] * a[m, None]; continue
        a = np.clip(.5 - fn(P) / (max(soft, .004) if soft > 0 else .006), 0, 1); a = a * so if so is not None else a; m = a > 0
        if m.any(): col[m] = col[m] * (1 - a[m, None]) + pc * a[m, None]
    return col
Sculpt.sdf = sdf; Sculpt.color = color; _b0 = build
def build(self, out, **k): indexa(self); return _b0(self, out, **k)
Sculpt.build = build

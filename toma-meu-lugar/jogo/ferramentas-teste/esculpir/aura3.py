# Recorte estufado: cada desenho de render/aura3 vira peça 3D com frente e costas arredondadas.
# As camadas de luz (fora, meio, miolo) assentam uma sobre a outra, então o miolo claro aparece dos dois lados.
import json, os, sys, numpy as np, trimesh
from PIL import Image
from scipy import ndimage as nd
from scipy.spatial import Delaunay
from skimage import measure
D = '../render/aura3/out/'; I = json.load(open(D + 'info.json')); SIG = dict(fora='f', meio='m', miolo='c', olho='o', tinta='t')
GROSSO = dict(fitona1=.022, fitona2=.022, fitona3=.022, fitona4=.022, mastro=.035, fuxico1=.09, fuxico2=.09, fuxico3=.09, resplendor=.03, cetro=.03, aro=.03, floco=.035, mortalha=.02, folhona=.03, bananeira=.03, asaborbo=.02, flamula1=.015, flamula2=.015, flamula3=.015, flamula4=.015, pipa1=.02, pipa2=.02, pipa3=.02, morcego=.03, galho=.045, soprador=.035, luacheia=.07, petala=.03)
CURVA = dict(soprador=.0, mortalha=.5, vulto=.55, garra=.3, folhona=.35, bananeira=.3, lingua1=.18, lingua2=.18, onda=.2, galho=.3)  # quanto se dobra para a frente nas beiras (abraça o corpo)
FINO = dict(mastro=13, bananeira=13, galho=13, resplendor=9, cetro=9, aro=10, floco=10, clave=10)  # desenho de traço fino pede ponto mais junto
def alfa(n, k): return np.asarray(Image.open(D + '%s__%s.png' % (n, k)).convert('RGBA')).astype(float)[..., 3] / 255
def malha(n, k):
    A = np.pad(alfa(n, k), 2); base = np.pad(alfa(n, 'fora' if 'fora' in I[n]['camadas'] else k), 2); passo = FINO.get(n, 17)
    dt = nd.distance_transform_edt(base > .5); R = 58.; esp = GROSSO.get(n, .06); ordem = dict(fora=0, tinta=0, meio=1, miolo=2, olho=3)[k]
    pts = []
    for c in measure.find_contours(nd.gaussian_filter(A, 1.), .5):
        if len(c) < 14: continue
        s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(c, axis=0), axis=1))]; m = max(5, int(s[-1] / passo))
        q = measure.approximate_polygon(c, 1.6)[:-1]; u = np.linspace(0, s[-1], m, endpoint=False); e = np.c_[np.interp(u, s, c[:, 0]), np.interp(u, s, c[:, 1])]
        z = [p for p in q]  # quinas de verdade primeiro; depois recheia onde ficou longe
        for p in e:
            if min(np.hypot(*(p - o)) for o in z) > passo * .62: z.append(p)
        pts += z
    borda = len(pts); d2 = nd.distance_transform_edt(A > .5); g = 44 if n not in FINO else 26
    for i, y in enumerate(np.arange(4, A.shape[0], g * .87)):
        for x in np.arange(4 + (i % 2) * g / 2, A.shape[1], g):
            if d2[int(y), int(x)] > g * .42: pts.append((y, x))
    if k == 'tinta':  # traço fino ganha uma espinha no meio, senão fica chapado
        from skimage.morphology import skeletonize
        for y, x in np.argwhere(skeletonize(A > .5)):
            if d2[y, x] > 4 and all(np.hypot(y - a, x - b) > max(9, min(g * .6, d2[y, x] * .8)) for a, b in pts): pts.append((y, x))
    P = np.array(pts); T = Delaunay(P).simplices; dentro = lambda q: nd.map_coordinates(A, q.T, order=1) > .5
    a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]; ok = np.ones(len(T), bool)
    for w in ((1/3, 1/3, 1/3), (.46, .46, .08), (.46, .08, .46), (.08, .46, .46)): ok &= nd.map_coordinates(A, (a * w[0] + b * w[1] + c * w[2]).T, order=1) > .42
    T = T[ok]; us = np.unique(T); mp = -np.ones(len(P), int); mp[us] = range(len(us)); P = P[us]; T = mp[T]; br = us < borda
    dd = nd.map_coordinates(dt, P.T, order=1); z = esp * np.sqrt(np.clip(1 - (1 - np.minimum(dd / R, 1)) ** 2, 0, 1)); z = np.where(br & (ordem == 0), 0, z) + .012 * ordem
    X = np.c_[(P[:, 1] - 2) / 512 - .5, 1 - (P[:, 0] - 2) / 512 - (.5 if I[n]['centro'] else 0)]; N = len(P); f = CURVA.get(n, 0) * X[:, 0] ** 2
    V = np.r_[np.c_[X, z - f], np.c_[X, -z - f]]; F = np.r_[T, T[:, ::-1] + N]
    if ordem == 0 and k != 'tinta': F = np.where(np.isin(F, np.flatnonzero(br) + N), F - N, F)  # costura frente e costas na borda
    v0 = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); F = F if v0[:len(T), 2].sum() > 0 else F[:, ::-1]
    uv = np.r_[X * 0, X * 0]; uv[:, 0] = np.r_[X[:, 0], X[:, 0]] + .5; uv[:, 1] = np.r_[X[:, 1], X[:, 1]] + (.5 if I[n]['centro'] else 0)
    m = trimesh.Trimesh(V, F, process=False); m._uv = uv; keep = np.unique(F); m2 = trimesh.Trimesh(V[keep], np.searchsorted(keep, F), process=False); m2._uv = uv[keep]; return m2
if __name__ == '__main__':
    info = {}; tot = 0
    for n in (sys.argv[1:] or I):
        for k in I[n]['camadas']:
            m = malha(n, k); nome = 'ki_%s_%s' % (n, SIG[k])
            if k == 'tinta':
                im = Image.open(D + '%s__tinta.png' % n).convert('RGBA'); a = np.asarray(im).astype(float); q = a[..., 3] > 200; dd, ix = nd.distance_transform_edt(~q, return_distances=True, return_indices=True); rgb = a[ix[0], ix[1], :3]; rgb[dd > 10] = (92, 104, 120); rgb = rgb.astype(np.uint8); im = Image.fromarray(rgb); im.save('out/%s.png' % nome)
                m.visual = trimesh.visual.TextureVisuals(uv=m._uv, material=trimesh.visual.material.PBRMaterial(baseColorTexture=im, metallicFactor=0, roughnessFactor=.9))
            else: m.visual = trimesh.visual.ColorVisuals(m, vertex_colors=np.full((len(m.vertices), 4), 255, np.uint8))
            assert np.isfinite(m.vertex_normals).all(); m.export('out/%s.glb' % nome, include_normals=True); info[nome] = dict(min=m.bounds[0].tolist(), max=m.bounds[1].tolist(), tris=len(m.faces)); tot += len(m.faces); print(nome, len(m.faces))
    if not sys.argv[1:]:  # pauta: cinco linhas em anel, raio 1
        V, F, n = [], [], 48
        for q in range(5):
            y = (q - 2) * .05; w = .0055
            for i in range(n):
                t = i / n * 2 * np.pi; o = .035 * np.sin(t * 3)
                for r, h in ((1 + w, 0), (1, w), (1 - w, 0), (1, -w)): V.append((np.cos(t) * r, y + o + h, np.sin(t) * r))
            for i in range(n):
                for k in range(4): a_, b_ = (q * n + i) * 4 + k, (q * n + i) * 4 + (k + 1) % 4; c_, d_ = (q * n + (i + 1) % n) * 4 + k, (q * n + (i + 1) % n) * 4 + (k + 1) % 4; F += [(a_, b_, c_), (b_, d_, c_)]
        m = trimesh.Trimesh(np.array(V), np.array(F), process=False); trimesh.repair.fix_normals(m, multibody=True); m.visual = trimesh.visual.ColorVisuals(m, vertex_colors=np.full((len(m.vertices), 4), 255, np.uint8)); m.export('out/ki_cinco_f.glb', include_normals=True); info['ki_cinco_f'] = dict(min=m.bounds[0].tolist(), max=m.bounds[1].tolist(), tris=len(m.faces))
    old = json.load(open('out/info_ki3.json')) if os.path.exists('out/info_ki3.json') else {}; old.update(info); old = {k: v for k, v in old.items() if os.path.exists('out/%s.glb' % k)}; json.dump(old, open('out/info_ki3.json', 'w')); print(len(info), 'peças', tot, 'triângulos')

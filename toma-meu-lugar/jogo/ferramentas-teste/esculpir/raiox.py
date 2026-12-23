# Raio-x das peças: acusa buraco (borda aberta), pedaço solto no ar e textura estranha.
# Uso: python3 raiox.py nome1 nome2 ... (sem nomes = tudo em out/)
import sys, glob, os, numpy as np, trimesh, concurrent.futures as cf
def one(n):
    m = trimesh.load('out/%s.glb' % n, force='mesh', process=False)
    g = trimesh.Trimesh(m.vertices.round(4), m.faces, process=True); g.merge_vertices(merge_tex=True, merge_norm=True)
    e = np.sort(g.edges, 1); u, c = np.unique(e, axis=0, return_counts=True); op = u[c == 1]
    L = float(np.linalg.norm(g.vertices[op[:, 0]] - g.vertices[op[:, 1]], axis=1).sum()) if len(op) else 0
    parts = g.split(only_watertight=False); solto = []
    if len(parts) > 1:
        from scipy.spatial import cKDTree
        S = [p.sample(400) for p in parts]; vis = {int(np.argmax([len(p.faces) for p in parts]))}; todo = set(range(len(parts))) - vis
        ch = True
        while ch and todo:
            ch = False; T = cKDTree(np.concatenate([S[i] for i in vis]))
            for i in list(todo):
                if T.query(S[i])[0].min() < .28 or trimesh.Trimesh.contains is None: vis.add(i); todo.discard(i); ch = True
        solto = [(parts[i].bounds.mean(0).round(1).tolist(), len(parts[i].faces)) for i in todo]
    bad = L > .6 or solto or not np.isfinite(m.vertices).all()
    return ('!! ' if bad else 'ok ') + '%-24s borda aberta %.1f  pedaços %d  soltos %s' % (n, L, len(parts), solto[:4])
N = sys.argv[1:] or sorted(os.path.basename(p)[:-4] for p in glob.glob('out/*.glb'))
if __name__ == '__main__':
    with cf.ProcessPoolExecutor(2) as ex:
        for r in ex.map(one, N): print(r, flush=True)

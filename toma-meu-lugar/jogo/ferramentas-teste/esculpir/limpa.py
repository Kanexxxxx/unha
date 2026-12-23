# Tira do .glb os pedaços soltos no ar que o raio-x acusou (sem mexer em textura). Uso: python3 limpa.py nome...
import sys, numpy as np, trimesh
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
for n in sys.argv[1:]:
    s = trimesh.load('out/%s.glb' % n, process=False); m = list(s.geometry.values())[0] if hasattr(s, 'geometry') else s
    _, inv = np.unique(np.asarray(m.vertices).round(4), axis=0, return_inverse=True); inv = inv.reshape(-1); F = inv[m.faces]; k = inv.max() + 1
    e = np.concatenate([F[:, :2], F[:, 1:]]); _, lab = connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (k, k)), directed=False); fl = lab[F[:, 0]]
    ids, cnt = np.unique(fl, return_counts=True); keep = {ids[cnt.argmax()]}; todo = set(ids) - keep; C = {i: m.triangles_center[fl == i] for i in ids}; ch = True
    P = {i: np.concatenate([C[i], m.vertices[m.faces[fl == i]].reshape(-1, 3)]) for i in ids}
    while ch and todo:
        ch = False; T = cKDTree(np.concatenate([P[i] for i in keep]))
        for i in list(todo):
            if T.query(P[i])[0].min() < .24: keep.add(i); todo.discard(i); ch = True
    if todo: m.update_faces(~np.isin(fl, list(todo))); m.remove_unreferenced_vertices(); m.export('out/%s.glb' % n)
    print(n, 'tirou', len(todo), 'pedaços; ficou', len(m.faces))

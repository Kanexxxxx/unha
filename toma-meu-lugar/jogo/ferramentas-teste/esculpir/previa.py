import trimesh, colorsys
from articula import *
def um(id):
    S, extra = abre(id); FS, dono, fi = reparte(id, S); m = trimesh.load('out/%s.glb' % id, force='mesh'); V = m.vertices
    ns = ['Corpo'] + [n for n, _, a in fi if not a.get('pronta')]; best = np.full(len(V), 9.); who = np.zeros(len(V), int)
    for i, c, p, z, s in FS:
        if s: continue
        d = np.abs(S.shapes[i][0](V)); q = d < best - 1e-6; best[q] = d[q]; who[q] = ns.index(dono.get(i, 'Corpo'))
    for n, _, a in fi:
        if 'corte' in a: g = eval(a['corte'][0], dict(x=V[:, 0], y=V[:, 1], z=V[:, 2])); who[g < 0] = ns.index(n)
        if 'casca' in a: q = (np.abs(S.shapes[a['casca']][0](V)) < .05) & (V[:, 0] * a['lado'] > 0); who[q] = ns.index(n)
    cor = np.array([[205, 205, 205]] + [[int(255 * v) for v in colorsys.hsv_to_rgb((k * .381) % 1, .85, 1 if k % 2 else .7)] for k in range(len(ns))]); C = np.concatenate([cor[who], np.full((len(V), 1), 255)], 1)
    o = trimesh.Trimesh(V, m.faces, vertex_colors=C.astype(np.uint8), process=False); o.export('prev/%s.glb' % id)
    json.dump({id: dict(min=V.min(0).tolist(), max=V.max(0).tolist())}, open('prev/info_%s.json' % id, 'w'))
    falta = [(i, c[:3], tuple(np.round(p, 1)), tuple(np.round(z, 1))) for i, c, p, z, s in FS if i not in dono and not s]
    return id, len(set(dono.values())), falta
if __name__ == '__main__':
    from multiprocessing import Pool
    os.makedirs('prev', exist_ok=True)
    with Pool(4) as p:
        for id, n, fa in p.imap(um, sys.argv[1:] or list(F)): print(id, n, 'corpo:', len(fa), [x[0] for x in fa][:40], flush=True)

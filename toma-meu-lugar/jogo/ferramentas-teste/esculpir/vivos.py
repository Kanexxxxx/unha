# Esculpe corpo + peças de cada bicho e junta tudo num .glb só (um envio por bicho). python3 vivos.py nomes…
# -> vivo/<id>.glb, vivo/info_<id>.json {peças: min/max, hub, pai, jeito…}
from articula import *
import trimesh, time
from sculpt import Sculpt
D = 'prova/' if os.environ.get('RAP') else 'vivo/'
class Pedaco(Sculpt):
    full = None; reg = None; escuro = None; vinco = 0.
    def sdf(self, P, with_index=False):
        d = Sculpt.sdf(self, P)
        if self.reg is None: return d
        r = self.reg(P); h = np.maximum(self.vinco - np.abs(d - r), 0) / max(self.vinco, 1e-9); return np.maximum(d, r) + h * h * self.vinco / 4  # beirada do corte arredondada
    def color(self, P):
        if self.escuro is None and self.reg is None: return self.full.color(P)
        d = self.full.sdf(P); Q = P - self.full.normal(P) * np.where(d < -.03, d, 0)[:, None]  # miolo do corte: cor da pele mais perto
        c = self.full.color(Q)
        if self.escuro is not None: c[self.escuro(P)] = hexc('33141a')
        return c
    def ao(self, P, N):  # sombra do bicho inteiro, sem escurecer demais o que fica dentro da junta
        return np.maximum(self.full.ao(P, N), .35)
def copia(S, nome, idx):
    p = Pedaco(nome); p.full = S; so = False
    for i in idx:
        if S.shapes[i][3] and not so: continue
        so = True; p.shapes.append(S.shapes[i])
    return p
def junta(P, hub, raio, eixo):
    q = P - V(*hub)
    if eixo == 'x': q = q[:, 1:]
    if eixo == 'z': q = q[:, :2]
    return np.linalg.norm(q, axis=1) - raio
def caixa(S):
    g = np.stack(np.meshgrid(*[np.arange(a, b, .25) for a, b in ((-6, 6), (-1, 9), (-6, 6))], indexing='ij'), -1).reshape(-1, 3)
    q = g[S.sdf(g) < .16]; return q.min(0) - .2, q.max(0) + .2
def encontro(A, B):  # onde as duas peças se cruzam = onde dobra
    lo, hi = caixa(A); g = np.stack(np.meshgrid(*[np.arange(lo[i], hi[i], .07) for i in range(3)], indexing='ij'), -1).reshape(-1, 3); a, b = A.sdf(g), B.sdf(g)
    m = (a < 0) & (b < 0)
    if m.sum() < 4: m = np.zeros(len(g), bool); m[np.argsort(np.maximum(a, b))[:12]] = True
    return g[m].mean(0)
def monta(id):
    S, extra = abre(id); base4.indexa(S); FS, dono, fi = reparte(id, S); n = len(S.shapes); subs = {i for i in range(n) if S.shapes[i][3]}
    P = {}; cortes = []; casca = None
    for nome, jeito, a in fi:
        if a.get('pronta'): continue
        if 'corte' in a:
            conta, raio = a['corte'][:2]; ex = a['corte'][2] if len(a['corte']) > 2 else None; cod = compile(conta, nome, 'eval')
            g = lambda Q, cod=cod: eval(cod, dict(x=Q[:, 0], y=Q[:, 1], z=Q[:, 2])); j = lambda Q, h=a['hub'], r=raio, ex=ex: junta(Q, h, r, ex)
            p = copia(S, nome, [i for i in range(n) if i not in dono]); p.vinco = .16; p.reg = lambda Q, g=g, j=j: np.minimum(g(Q), j(Q)); cortes.append(lambda Q, g=g, j=j: np.minimum(-g(Q), j(Q)))
        elif 'casca' in a:
            casca = a['casca']; c, rr = (0, 2., .4), (1.68, 1.46, 1.62); miolo = lambda Q: d_ell(Q, V(*c), V(*rr)); L = a['lado']
            p = copia(S, nome, [casca] + sorted(subs)); p.reg = lambda Q, L=L: np.maximum(.02 - Q[:, 0] * L, -miolo(Q)); p.escuro = lambda Q: miolo(Q) < .035
        else: p = copia(S, nome, sorted({i for i in dono if dono[i] == nome} | {i for i in subs if i not in dono or dono[i] == nome}))
        P[nome] = p
    P['Corpo'] = copia(S, 'Corpo', [i for i in range(n) if i not in dono])
    if casca is not None:
        P['Corpo'].shapes = [(miolo, hexc('241c28'), .1, False)] + P['Corpo'].shapes[1:]
        P['Corpo'].reg = lambda Q: np.full(len(Q), -9.)
        fl = S.color
        def cor(Q, fl=fl):
            c_ = fl(Q); m = np.abs(miolo(Q)) < .03; q = Q[m]; k = np.tile(hexc('2a2230'), (m.sum(), 1))
            asa = np.minimum(d_ell(q, V(.62, 3.2, .7), V(.5, .7, 1.25)), d_ell(q, V(-.62, 3.2, .7), V(.5, .7, 1.25)))  # asinha fina dobrada debaixo da casca
            k[asa < 0] = hexc('e8d8a8'); k[np.abs(asa) < .05] = hexc('a8803c'); c_[m] = k; return c_
        P['Corpo'].color = cor
    if cortes: P['Corpo'].vinco = .16; P['Corpo'].reg = lambda Q: np.maximum.reduce([g(Q) for g in cortes])
    ficha = {}
    for nome, jeito, a in fi:
        pai = a.get('pai', 'Corpo'); hub = a.get('hub')
        if hub is None: hub = encontro(P[nome], P[pai]).tolist()
        ficha[nome] = dict(jeito=jeito, pai=pai, hub=[float(h) for h in hub], lado=a['lado'], **{k: a[k] for k in 'abd' if k in a})
    return S, P, fi, ficha, extra
def lisa(m, nome):  # luz lisa: a normal do vértice junta todos os triângulos que passam por aquele ponto, mesmo onde a pintura tem emenda
    q = np.round(m.vertices * 2000).astype(np.int64); _, inv = np.unique(q, axis=0, return_inverse=True); inv = inv.ravel(); T = m.vertices[m.faces]
    e = [T[:, (i + 1) % 3] - T[:, i] for i in range(3)]; N = m.face_normals; s = np.zeros((inv.max() + 1, 3)); L = [np.linalg.norm(x, axis=1) + 1e-9 for x in e]
    for i in range(3): w = np.arccos(np.clip(-(e[i] * e[(i + 2) % 3]).sum(1) / (L[i] * L[(i + 2) % 3]), -1, 1)); np.add.at(s, inv[m.faces[:, i]], N * w[:, None])
    s /= np.linalg.norm(s, axis=1, keepdims=True) + 1e-9; o = trimesh.Trimesh(m.vertices, m.faces, vertex_normals=s[inv], process=False); o.visual = m.visual; o.visual.material.name = nome; return o
def alisa(id):  # só refaz as normais do que já está esculpido
    sc = trimesh.Scene()
    for nome in json.load(open(D + 'info_%s.json' % id))['pecas']:
        f = D + 'p/%s.glb' % (id if nome == 'Corpo' else id + '__' + nome); m = lisa(trimesh.load(f, force='mesh', process=False), nome); m.export(f, include_normals=True); sc.add_geometry(m, node_name=nome, geom_name=nome)
    sc.export(D + id + '.glb', include_normals=True); return id
def faz(id, so=None):  # so = refaz só estas peças ('rosto' = a que tem a cara)
    t = time.time(); S, P, fi, ficha, extra = monta(id); sc = trimesh.Scene(); info = {}
    # olho de cada peça: quem tem o olho leva a textura grande
    ol = []
    for m in __import__('re').finditer(r'\n\t%s = \{ (\{ p = .*) \},' % id, OLHOS): ol = [V(*[float(x) for x in q.split(',')]) for q in __import__('re').findall(r'p = Vector3.new\(([^)]*)\)', m[1])]
    if id == 'boitata': ol = [V(-.62, 4.6, -1.9), V(.62, 4.6, -1.9)]
    if id == 'ventilador': ol = [V(-.62, 2.1, -1.4), V(.62, 2.1, -1.4)]
    if len(getattr(S, 'desenhados', [])): ol = [V(*q[1]) for q in S.desenhados if '_boca' not in q[0]] or ol
    face = [min(P, key=lambda k: abs(float(P[k].sdf(o[None])[0]))) for o in ol]
    if not ol and getattr(S, 'olhos', None): ol = [V(*q[0]) for q in S.olhos]
    if id == 'ursoisopor': face = ['Head', 'Head']  # a cara é a tampa, que já vem pronta
    if len(getattr(S, 'desenhados', [])): import olhar; olhar.volume(S, P)
    lo, hi = caixa(S); P.update({n: extra[n] for n, _, a in fi if a.get('pronta')})
    if so and 'rosto' in so: so = set(so) - {'rosto'} | set(face)
    for nome, p in P.items():
        if so and nome not in so: continue
        a, b = caixa(p); tam = float(np.linalg.norm(b - a)) / float(np.linalg.norm(hi - lo)); rosto = nome in face
        fc = 4400 if rosto and nome != 'Corpo' else 3400 if nome.startswith('Fole') else 5200 if nome == 'Corpo' and len(P) < 5 else 3800 if nome == 'Corpo' else 2200 if p.__dict__.get('vinco') else int(np.clip(4600 * tam ** 1.4, 260, 1500)); tx = 1024 if rosto else 512 if nome == 'Corpo' or nome.startswith('Fole') or tam > .55 else 256 if tam > .22 else 128
        fc = getattr(S, 'tris', {}).get(nome, fc)
        fc, tx = (2100, 512) if rosto and len(set(face)) > 2 else (fc, tx); rap = bool(os.environ.get('RAP')); k = p.build(D + 'tmp_%s_%s' % (id, nome), step=(.045 if tam > .3 else .032) * (1.7 if rap else 1), faces=fc // (2 if rap else 1), tex=tx // (2 if rap else 1)); info[nome] = dict(min=k['min'], max=k['max'], tris=k['tris'])
        m = trimesh.load(D + 'tmp_%s_%s.glb' % (id, nome), force='mesh', process=False); m = lisa(m, nome); m.export(D + 'p/%s.glb' % (id if nome == 'Corpo' else id + '__' + nome), include_normals=True); sc.add_geometry(m, node_name=nome, geom_name=nome)
        for e in ('glb', 'png'): os.remove(D + 'tmp_%s_%s.%s' % (id, nome, e))
    import olhar
    if olhar.olhos_de(S, extra.values()):  # olho fechado e olho feliz: moldados na cara dele, escondidos até a hora
        for nome, m, pai in olhar.fechados(S, P, extra.values()): m = lisa(m, nome); m.export(D + 'p/%s__%s.glb' % (id, nome), include_normals=True); sc.add_geometry(m, node_name=nome, geom_name=nome); info[nome] = dict(min=m.bounds[0].tolist(), max=m.bounds[1].tolist(), tris=len(m.faces)); ficha[nome] = dict(jeito='rosto', pai=pai, hub=m.bounds.mean(0).tolist(), lado=0)
    if so:
        V_ = json.load(open(D + 'info_%s.json' % id)); info = {**{k: v for k, v in V_['pecas'].items() if k[:5] not in ('Pisca', 'Feliz')}, **info}; json.dump(dict(pecas=info, ficha=ficha, face=face), open(D + 'info_%s.json' % id, 'w')); alisa(id); return 'parte %s %s %.0fs' % (id, sorted(so), time.time() - t)
    sc.export(D + id + '.glb', include_normals=True); json.dump(dict(pecas=info, ficha=ficha, face=face), open(D + 'info_%s.json' % id, 'w'))
    return '%s %d peças %d triângulos %.0fs rosto em %s' % (id, len(info), sum(i['tris'] for i in info.values()), time.time() - t, face)
def sopisca(id):  # refaz só o olho fechado/feliz, sem mexer no resto
    import olhar; S, P, fi, ficha, extra = monta(id)
    if len(getattr(S, 'desenhados', [])): olhar.volume(S, P)
    P.update({n: extra[n] for n, _, a in fi if a.get('pronta')}); I_ = json.load(open(D + 'info_%s.json' % id)); info, fc = I_['pecas'], I_['ficha']
    for k in [k for k in info if k[:5] in ('Pisca', 'Feliz')]: info.pop(k); fc.pop(k)
    for nome, m, pai in olhar.fechados(S, P, extra.values()): m = lisa(m, nome); m.export(D + 'p/%s__%s.glb' % (id, nome), include_normals=True); info[nome] = dict(min=m.bounds[0].tolist(), max=m.bounds[1].tolist(), tris=len(m.faces)); fc[nome] = dict(jeito='rosto', pai=pai, hub=m.bounds.mean(0).tolist(), lado=0)
    json.dump(I_, open(D + 'info_%s.json' % id, 'w')); alisa(id); return 'ok ' + id
def tenta(id):
    try: id, *so = id.split(':'); return faz(id, so[0].split(',') if so else None)
    except Exception as e: return 'ERRO %s %r' % (id, e)
OLHOS = open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Olhos.luau').read()
if __name__ == '__main__' and sys.argv[1:2] == ['--alisa']:
    from multiprocessing import Pool
    with Pool(4) as p: print(len(p.map(alisa, list(F))))
elif __name__ == '__main__' and sys.argv[1:2] == ['--pisca']:
    from multiprocessing import Pool
    with Pool(3) as p:
        for l in p.imap_unordered(sopisca, sys.argv[2:]): print(l, flush=True)
elif __name__ == '__main__':
    from multiprocessing import Pool
    os.makedirs(D + 'p', exist_ok=True); ns = sys.argv[1:] or list(F)
    if len(ns) == 1: print(tenta(ns[0]))
    else:
        with Pool(4) as p:
            for l in p.imap_unordered(tenta, ns, chunksize=1): print(l, flush=True)

# Fruta solta (mesmo desenho da que vem assada na copa) e os pontos de onde ela pende em cada árvore -> server/World/PomarPontos.luau
import arvores2 as M
from arvore import *
A = M.A; OUT = '/home/user/unha/toma-meu-lugar/jogo/src/server/World/PomarPontos.luau'
ESP = {'cajueiro': 'caju', 'laranjeira': 'laranja', 'pessegueiro': 'pessego', 'geladinheira': 'geladinho', 'coxinheira': 'coxinha', 'umbuzeiro': 'umbu', 'abacateiro': 'abacate', 'jatobao': 'jatoba', 'mangueira': 'manga'}
linhas = []
for arv, fr in ESP.items():
    guarda = []; f0 = Arvore.fruta
    def f(self, p, perfil, cel=5, lados=7, d=(0, -1, 0), giro=0.): guarda.append((np.asarray(p, float), perfil, cel, lados, d)); return f0(self, p, perfil, cel, lados, d, giro)
    Arvore.fruta = f; T = A[arv](); Arvore.fruta = f0
    g = [q for q in guarda if q[1][-1][0] > .4 and len(q[1]) > 3]; ang = sorted(g, key=lambda q: np.arctan2(q[0][2], q[0][0])); pts = [ang[int((i + .5) * len(ang) / 5)] for i in range(5)]
    pf, cel, lados = g[0][1], g[0][2], g[0][3]; N = Arvore('solta_' + fr); N.t = T.t; N.fruta((0, 0, 0), pf, cel, lados + 1)
    if fr == 'caju': N.fruta((.03, -.7, 0), [(0, .03), (.09, .09), (.2, .08), (.26, .01)], 6, 6, d=(.35, -1, 0))
    v, fs, n, uv = np.vstack(N.v), np.vstack(N.f), np.vstack(N.n), np.vstack(N.uv); im = Image.new('RGB', (512, 160)); [im.paste(Image.fromarray(np.clip(t, 0, 255).astype(np.uint8)).resize((64, 160)), (i * 64, 0)) for i, t in enumerate(N.t)]
    uv = uv.copy(); uv[:, 1] *= TX / TIRA; im = im.resize((512, 256))
    m = trimesh.Trimesh(v, fs, vertex_normals=n, process=False); m.visual = trimesh.visual.TextureVisuals(uv=uv, image=im, material=trimesh.visual.material.PBRMaterial(baseColorTexture=im, metallicFactor=0., roughnessFactor=.6)); nm = 'ilha_solta_' + fr
    m.export('out/%s.glb' % nm); im.save('out/%s.png' % nm); b = m.bounds; json.dump({nm: {'tris': len(fs), 'min': b[0].round(3).tolist(), 'max': b[1].round(3).tolist()}}, open('out/info_%s.json' % nm, 'w'))
    o = [(q[0] + V(q[0][0], 0, q[0][2]) / max(np.hypot(q[0][0], q[0][2]), .1) * .22 + V(0, .06, 0)).round(2) for q in pts]
    linhas.append('\t%s = { fruta = "%s", pontos = { %s } },' % (arv, fr, ', '.join('Vector3.new(%g, %g, %g)' % tuple(p) for p in o))); print(arv, fr, len(g), len(fs), b.round(2).tolist())
open(OUT, 'w').write('--!strict\n-- Gerado por ferramentas-teste/esculpir/soltas.py: de onde pende a fruta solta de cada árvore (tamanho 1).\nreturn {\n' + '\n'.join(linhas) + '\n} :: { [string]: { fruta: string, pontos: { Vector3 } } }\n')

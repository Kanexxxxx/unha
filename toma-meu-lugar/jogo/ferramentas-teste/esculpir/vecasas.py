# python3 vecasas.py saida.png casas... : por fora, por dentro (corte de boneca) e porão
import sys, json, subprocess, os
from PIL import Image
out = sys.argv[1]; cs = sys.argv[2:]; R = os.path.abspath('../render'); items = []; views = {}
for i, c in enumerate(cs):
    x = i * 60
    for j, p in enumerate(('fora', 'dentro', 'porao')):
        items.append(['../mesh/out/ilha_casa%s_%s.glb' % (c, p), x, j * 60, 0])
    views['h%d_0' % i] = [x - 7, 5.5, -15.5, x + .3, 2.9, 0, 40]; views['h%d_1' % i] = [x - 1.5, 9.5, 120 / 2 - 9, x, 1.3, 60, 46]; views['h%d_2' % i] = [x - 3, 5, 120 - 8.5, x, -2.9, 120, 42]
# câmeras em paralelo não: um navegador só
subprocess.run(['node', 'shootglb_t.js', json.dumps(items), json.dumps(views), 'shots4', '560', '520'], cwd=R, check=True)
o = Image.new('RGB', (560 * len(cs), 1560), (188, 212, 230))
for i in range(len(cs)):
    for j in range(3): im = Image.open(R + '/shots4/h%d_%d.png' % (i, j)).convert('RGBA'); o.paste(im, (i * 560, j * 520), im)
o.save(out)

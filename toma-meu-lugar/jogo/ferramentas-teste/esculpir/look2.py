# grade: python3 look2.py saida.png [3q] nomes...  (inclui as peças nome__X na mesma posição)
import sys, json, glob, subprocess, os
from PIL import Image
out = sys.argv[1]; args = sys.argv[2:]; tq = args and args[0] == '3q'
if tq: args = args[1:]
info = {}
for f in glob.glob('out/info_*.json'): info.update(json.load(open(f)))
items = []; views = {}
for i, n in enumerate(args):
    x = (i % 4) * 22.0; z = (i // 4) * 22.0
    for k in info:
        if k == n or k.startswith(n + '__'): items.append(['../mesh/out/%s.glb' % k, x, z, 0])
    b = info[n]; h = max(b['max'][1], 4.5); w = max(b['max'][0] - b['min'][0], h)
    cy = h * 0.5; d = w * 1.55 + 4
    views['g%d' % i] = ([x - d * 0.55, cy + 1.8, z - d * 0.85, x, cy, z, 38] if tq else [x, cy + 1.2, z - d, x, cy, z, 38])
R = os.path.abspath('../render')
subprocess.run(['node', 'shootglb.js', json.dumps(items), json.dumps(views), 'shots4', '500', '500'], cwd=R, check=True)
cols = 4; rows = (len(args) + 3) // 4
o = Image.new('RGB', (500 * cols, 500 * rows), (207, 226, 240))
for i in range(len(args)): o.paste(Image.open(R + '/shots4/g%d.png' % i), ((i % 4) * 500, (i // 4) * 500))
o.resize((1400, int(1400 * rows / cols))).save(out)

# Gera src/server/World/TrecoMeshIds.luau a partir de ids.json (envio) e out/info_*.json (tamanhos).
import json, glob, os, numpy as np
info = {}
for f in glob.glob('out/info_*.json'): info.update(json.load(open(f)))
ids = json.load(open('ids.json')) if os.path.exists('ids.json') else {}
fix = json.load(open('fix.json')) if os.path.exists('fix.json') else {}
rot = fix.get('rot', [0, 0, 0]); scale = fix.get('swap', [0, 1, 2])
th = np.radians(8)
hubs = {
    'chinelo': {'Hair': [0, 3.0 + 0.6 * np.cos(th) - 0.5 * np.sin(th), 0.6 * np.sin(th) + 0.5 * np.cos(th)]},
    'ventilador': {'Blades': [0, 4.2, 0]}, 'panela': {'Valve': [0, 3.55, 0]},
    'tucano': {'Blades': [2.3, 0.48, -0.9]}, 'saci': {'Swirl': [0, 1.2, 0]}, 'curupira': {'Hair': [0, 4.6, 0]}, 'boitata': {'Hair': [0, 4.9, 0]},
    'vagalume': {'WingL': [.6, 4.0, .6], 'WingR': [-.6, 4.0, .6]}, 'morcego': {'WingL': [1.15, 3.0, .3], 'WingR': [-1.15, 3.0, .3]},
    'galotempo': {'WingL': [1.3, 2.4, .1], 'WingR': [-1.3, 2.4, .1], 'Hair': [0, 2.4, 1.45]}, 'frevo': {'Blades': [0, 5.3, 0]}, 'gatochoque': {'Tail': [0, 1.12, .85]},
    'oncapreta': {'Tail': [0, 2.1, 2.7]},
    'lobisomem': {'Tail': [0, 1.7, 1.3]},
    'jacare': {'Tail': [0, 1.5, 2.5]},
    'caramelo': {'Tail': [0, 1.9, 1.7]},
    'calango': {'Tail': [0, 0.95, 0.9]},
    'sagui': {'Tail': [0, 0.9, 0.85]},
    'tatubola': {'Tail': [0, 1.1, 2.0]},
    'tamandua': {'Tail': [0, 2.0, 2.0]},
    'loboguara': {'Tail': [0, 3.5, 2.1]},
    'mariposa': {'WingL': [0.56, 2.95, 0.52], 'WingR': [-0.54, 2.96, 0.51]},
    'queroquero': {'WingL': [0.82, 2.77, 0.16], 'WingR': [-0.82, 2.79, 0.15]},
    'maritaca': {'WingL': [0.78, 2.63, 0.1], 'WingR': [-0.76, 2.64, 0.1]},
    'arara': {'WingL': [0.78, 2.85, 0.1], 'WingR': [-0.74, 2.84, 0.14]},
}
def v(a): return 'Vector3.new(%s)' % ', '.join('%.3f' % x for x in a)
L = ['--!strict', '-- GERADO por ferramentas (mesh/gen_luau.py). Não editar à mão.',
     '-- Modelos esculpidos (malha lisa + rosto pintado na textura) enviados para a conta dona do jogo.',
     '-- size/center em studs, no espaço do Treco (base em y = 0, cara para -Z).', '',
     'export type Entry = { model: number, image: number, size: Vector3, center: Vector3 }', '',
     'local M = {}', 'M.rot = CFrame.Angles(math.rad(%g), math.rad(%g), math.rad(%g))' % tuple(rot),
     'M.list = {} :: { [string]: Entry }', 'M.hubs = {} :: { [string]: { [string]: Vector3 } }']
for k in sorted(info):
    e = ids.get(k, {})
    if not e.get('model'): continue
    b = info[k]; mn = np.array(b['min']); mx = np.array(b['max'])
    L.append('M.list["%s"] = { model = %d, image = %d, size = %s, center = %s }' % (k, e['model'], e.get('image') or 0, v(mx - mn), v((mx + mn) / 2)))
for k, d in hubs.items():
    L.append('M.hubs["%s"] = { %s }' % (k, ', '.join('%s = %s' % (p, v(h)) for p, h in d.items())))
L += ['', 'return M', '']
open('/home/user/unha/toma-meu-lugar/jogo/src/server/World/TrecoMeshIds.luau', 'w').write('\n'.join(L))
print(len([k for k in info if ids.get(k, {}).get('model')]), 'modelos')

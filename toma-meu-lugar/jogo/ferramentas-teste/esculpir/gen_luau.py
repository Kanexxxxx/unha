# Gera src/server/World/TrecoMeshIds.luau a partir de ids.json (envio) e out/info_*.json (tamanhos).
import json, glob, os, numpy as np
info = {}
for f in glob.glob('out/info_*.json'): info.update(json.load(open(f)))
ids = json.load(open('ids.json')) if os.path.exists('ids.json') else {}
fix = json.load(open('fix.json')) if os.path.exists('fix.json') else {}
rot = fix.get('rot', [0, 0, 0]); scale = fix.get('swap', [0, 1, 2])
th = np.radians(8)
def v(a): return ' '.join('%.3f' % x for x in a)
L = ['--!strict', '-- GERADO por ferramentas (mesh/gen_luau.py). Não editar à mão.',
     '-- Modelos esculpidos (malha lisa + rosto pintado na textura) enviados para a conta dona do jogo.',
     '-- Cada linha: nome modelo imagem junto(1/0) tamanho(3) centro(3), em studs, no espaço do Treco (base em y = 0, cara para -Z).',
     '-- modelo 0 = peça que vem dentro do arquivo do bicho.', '',
     'export type Entry = { model: number, image: number, size: Vector3, center: Vector3, junto: boolean }', '', 'local DADOS = [[']
def linha(k, modelo, imagem, junto, mn, mx): L.append('%s %d %d %d %s %s' % (k, modelo, imagem, junto, v(mx - mn), v((mx + mn) / 2)))
# bichos em pedaços: um arquivo por bicho; as peças entram com model = 0 (vêm dentro do arquivo do bicho)
vids = json.load(open('ids_vivo.json')) if os.path.exists('ids_vivo.json') else {}
for f in sorted(glob.glob('vivo/info_*.json')):
    k = os.path.basename(f)[5:-5]
    if k not in vids: continue
    for x in [x for x in info if x == k or x.startswith(k + '__')]: del info[x]
    for n, b in json.load(open(f))['pecas'].items():
        mn = np.array(b['min']); mx = np.array(b['max']); c = n == 'Corpo'
        linha(k if c else k + '__' + n, vids[k]['model'] if c else 0, 0, c, mn, mx)
for k in sorted(info):
    e = ids.get(k, {})
    if not e.get('model'): continue
    b = info[k]; mn = np.array(b['min']); mx = np.array(b['max'])
    linha(k, e['model'], e.get('image') or 0, 0, mn, mx)
L += [']]', '', 'local list: { [string]: Entry } = {}', 'for l in string.gmatch(DADOS, "[^\\n]+") do',
      '	local c = string.split(l, " ")', '	local function n(i: number): number', '		return tonumber(c[i]) or 0', '	end',
      '	list[c[1]] = { model = n(2), image = n(3), junto = n(4) == 1, size = Vector3.new(n(5), n(6), n(7)), center = Vector3.new(n(8), n(9), n(10)) }', 'end', '',
      'return { list = list, rot = CFrame.Angles(math.rad(%g), math.rad(%g), math.rad(%g)) }' % tuple(rot), '']
open('/home/user/unha/toma-meu-lugar/jogo/src/server/World/TrecoMeshIds.luau', 'w').write('\n'.join(L))
print(len([k for k in info if ids.get(k, {}).get('model')]), 'modelos')

"""Põe as texturas de chão no projeto (MaterialService). Uso: python3 chao.py ids_img.json default.project.json
Cada textura vira um MaterialVariant e assume um material de terreno que as peças do jogo não usam."""
import json, sys
ids = json.load(open(sys.argv[1])); p = json.load(open(sys.argv[2]))
MAT = {'Pavement': 'estrada', 'Cobblestone': 'pedra_feira', 'Limestone': 'terreirao', 'LeafyGrass': 'gramado', 'Ground': 'folhico', 'Mud': 'lama', 'Sand': 'praia', 'Slate': 'ardosia', 'Rock': 'pedra_musgo', 'Snow': 'neve', 'Glacier': 'geleira', 'Ice': 'gelo', 'Basalt': 'crosta', 'CrackedLava': 'caldo', 'Sandstone': 'cordel', 'Salt': 'cordel_claro', 'Asphalt': 'roca'}
svc = {'$className': 'MaterialService', '$properties': {m + 'Name': n for m, n in MAT.items()}}
for m, n in MAT.items():
    a = {k: 'rbxassetid://%s' % ids[f'{n}_{k}'] for k in 'cnr'}
    svc[n] = {'$className': 'MaterialVariant', '$properties': {'BaseMaterial': m, 'ColorMap': a['c'], 'NormalMap': a['n'], 'RoughnessMap': a['r'], 'StudsPerTile': 22, 'MaterialPattern': 'Organic'}}
svc['terra'] = {'$className': 'MaterialVariant', '$properties': {**svc['folhico']['$properties'], **{k: 'rbxassetid://%s' % ids['terra_' + c] for k, c in (('ColorMap', 'c'), ('NormalMap', 'n'), ('RoughnessMap', 'r'))}, 'StudsPerTile': 14}}  # canteiro e piso do ninho (peças, não terreno)
p['tree']['MaterialService'] = svc
json.dump(p, open(sys.argv[2], 'w'), indent=2, ensure_ascii=False)

# Envia cada .glb (e a textura .png) para a conta dona do jogo e guarda os ids em ids.json.
# Uso: python3 upload.py nome1 nome2 ...   (sem nomes = todos os out/*.glb que ainda não subiram)
import json, os, sys, time, subprocess, glob

UNIVERSE = "10773597787"
def _owner():
    r = subprocess.run(['curl', '-s', 'https://apis.roblox.com/cloud/v2/universes/' + UNIVERSE, '-H', 'x-api-key: proxy-injected'], capture_output=True, text=True)
    return json.loads(r.stdout)['user'].split('/')[1]  # dono do jogo (não fica escrito no repositório)
USER = _owner()
IDS = 'ids.json'
ids = json.load(open(IDS)) if os.path.exists(IDS) else {}

def curl(args):
    r = subprocess.run(['curl', '-s'] + args, capture_output=True, text=True)
    return json.loads(r.stdout) if r.stdout.strip().startswith('{') else {'raw': r.stdout}

def send(path, kind, name, mime):
    req = json.dumps({"assetType": kind, "displayName": name, "description": "Soco no Ninho - " + name,
                      "creationContext": {"creator": {"userId": USER}}})
    for attempt in range(6):
        r = curl(['-X', 'POST', 'https://apis.roblox.com/assets/v1/assets', '-H', 'x-api-key: proxy-injected',
                  '--form-string', 'request=' + req, '-F', 'fileContent=@%s;type=%s' % (path, mime)])
        if 'path' in r: break
        print('  tentativa', attempt, r); time.sleep(5 * (attempt + 1))
    else:
        return None
    op = r['path']
    for _ in range(60):
        o = curl(['https://apis.roblox.com/assets/v1/' + op, '-H', 'x-api-key: proxy-injected'])
        if o.get('done'):
            resp = o.get('response', {})
            if 'assetId' in resp: return int(resp['assetId'])
            print('  erro', o); return None
        time.sleep(2)
    print('  demorou demais', op); return None

names = sys.argv[1:] or sorted(os.path.basename(p)[:-4] for p in glob.glob('out/*.glb'))
for n in names:
    if n in ids and ids[n].get('model'):
        continue
    e = ids.get(n, {})
    if not e.get('model'):
        e['model'] = send('out/%s.glb' % n, 'Model', 'SNN_' + n, 'model/gltf-binary')
    e.setdefault('image', 0)  # a textura já vai dentro do .glb
    ids[n] = e; print(n, e, flush=True)
    json.dump(ids, open(IDS, 'w'), indent=1)

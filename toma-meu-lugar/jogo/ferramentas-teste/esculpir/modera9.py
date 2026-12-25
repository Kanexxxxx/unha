import json,subprocess,concurrent.futures as F
ids=json.load(open('ids.json')); N=json.load(open('../leve/envia.json')); im=json.load(open('ids_img.json'))
q=[(n,ids[n]['model']) for n in N]+[(k,v['id'] if isinstance(v,dict) else v) for k,v in im.items() if k in('gente_mapa','pg_igarape')]
def g(a):
    r=subprocess.run(['curl','-s','-m','25','https://apis.roblox.com/assets/v1/assets/%s'%a[1],'-H','x-api-key: proxy-injected'],capture_output=True,text=True).stdout
    try: return a[0],json.loads(r).get('moderationResult',{}).get('moderationState')
    except Exception: return a[0],r[:80]
from collections import Counter
with F.ThreadPoolExecutor(4) as x: R=list(x.map(g,q))
print(Counter(b for _,b in R)); print([r for r in R if r[1]!='Approved' and 'pproved' not in str(r[1])][:10])

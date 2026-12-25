import json,subprocess,concurrent.futures as f
S='/tmp/claude-0/s/139897283381/scratchpad/'
A={}
i=json.load(open(S+'mesh/ids.json')); im=json.load(open(S+'mesh/ids_img.json')); v=json.load(open(S+'mesh/ids_vivo.json')); so=json.load(open(S+'som/ids_som.json'))
N='arraia boifitas ourico siri anta coruja jabuti peixeboi'.split()
g=lambda x:x.get('model') if isinstance(x,dict) else x
for k,x in i.items():
    if any(t in k for t in ('fitona','fuxico','mastro')) or any(k.endswith('_'+n) or k==n for n in N): A[k]=g(x)
for k,x in v.items():
    if k.split('__')[0] in N: A[k]=g(x)
for k,x in im.items():
    if k.startswith(('ab_','album3','em_fitas')) or any(k.endswith('_'+n) for n in N): A[k]=g(x)
for k in ('bichos13','aberturas14'): A[k]=g(so[k])
def q(kv):
    r=subprocess.run(['curl','-s','https://apis.roblox.com/assets/v1/assets/%s'%kv[1],'-H','x-api-key: proxy-injected'],capture_output=True,text=True).stdout
    try: return kv[0],json.loads(r)['moderationResult']['moderationState']
    except Exception: return kv[0],r[:80]
R=list(f.ThreadPoolExecutor(6).map(q,A.items())); print(len(R),[x for x in R if x[1]!='Approved'][:20])

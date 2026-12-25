import re,json,glob
S='/tmp/claude-0/s/139897283381/scratchpad/'; tri={}
for f in glob.glob(S+'mesh/out/info_ilha_*.json'):
    for k,v in json.load(open(f)).items(): tri[k]=v.get('tris',0)
for a,c in re.findall(r'JV(\w+)\|(\{.*\})',open(S+'tests/_r_horizonte.txt').read()):
    c=json.loads(c); print(a,'triangulos ainda desenhados (mundo todo, sem LOD)',round(sum(tri.get(k,0)*n for k,n in c.items())/1e6,1),'mi')

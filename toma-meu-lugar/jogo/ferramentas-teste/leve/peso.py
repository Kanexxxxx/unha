import re,struct,json,os,sys,io
from PIL import Image
S='/tmp/claude-0/s/139897283381/scratchpad/'
t=''.join(re.findall(r'NM(.*)',open(S+'tests/_peso2.txt').read()))
def glb(p):
    b=open(p,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); bin_=b[28+n:]
    tri=0
    for m in j['meshes']:
        for q in m['primitives']: tri+=j['accessors'][q.get('indices',q['attributes']['POSITION'])]['count']//3
    px=[]
    for i in j.get('images',[]):
        v=j['bufferViews'][i['bufferView']]; o=v.get('byteOffset',0); px.append(Image.open(io.BytesIO(bin_[o:o+v['byteLength']])).size)
    return tri,px
tot=0;uni=0;tex={};R=[];falta=[]
for w in t.split():
    k,c=w.rsplit(':',1); c=int(c); p=None
    for q in (f'mesh/out/{k}.glb',f'mesh/out/vivos/{k}.glb',f'mesh/vivos/{k}.glb'):
        if os.path.exists(S+q): p=S+q;break
    if not p: falta.append((k,c)); continue
    tri,px=glb(p); tot+=tri*c; uni+=tri; m=sum(a*b for a,b in px); tex[k]=m; R.append((tri*c,tri,c,k,px))
print('triangulos no mundo',tot,'unicos',uni,'malhas',len(R),'sem arquivo',falta[:20],len(falta))
print('texturas',len(tex),'Mpx',round(sum(tex.values())/1e6,1),'~MB comprimido(1B/px+mip)',round(sum(tex.values())*1.33/1e6))
for r in sorted(R,reverse=True)[:25]: print(r)

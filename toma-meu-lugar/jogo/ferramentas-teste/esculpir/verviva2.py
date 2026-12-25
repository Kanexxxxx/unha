# verviva.py <saida.png> bichos… : todas as peles (uma por peça) dos vivo/<id>.glb numa folha
import sys,json,struct,io
from PIL import Image,ImageDraw
T=168; L=[]
for n in sys.argv[2:]:
    b=open(f'vivo/{n}.glb','rb').read(); l=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+l]); bi=20+l+8
    for k,m in enumerate(j.get('images',[])):
        v=j['bufferViews'][m['bufferView']]; a=bi+v.get('byteOffset',0); L.append((n+' '+j['materials'][k].get('name','?') if k<len(j['materials']) else n,Image.open(io.BytesIO(b[a:a+v['byteLength']])).convert('RGB').resize((T-4,T-4))))
c=12; im=Image.new('RGB',(c*T,((len(L)-1)//c+1)*(T+16)),(60,60,90)); d=ImageDraw.Draw(im)
for i,(n,t) in enumerate(L): im.paste(t,((i%c)*T+2,(i//c)*(T+16)+16)); d.text(((i%c)*T+4,(i//c)*(T+16)+2),n,fill=(255,255,255))
im.save(sys.argv[1]); print(len(L),im.size)

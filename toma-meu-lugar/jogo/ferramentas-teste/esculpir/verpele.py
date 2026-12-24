# verpele.py <saida.png> nomes… : tira a pele (textura aberta) de cada .glb e monta uma folha para olhar com calma
import sys,json,struct,io
from PIL import Image,ImageDraw
o,ns=sys.argv[1],sys.argv[2:]; T=360; c=min(5,len(ns)); im=Image.new('RGB',(c*T,((len(ns)-1)//c+1)*(T+18)),(255,0,255)); d=ImageDraw.Draw(im)
for i,n in enumerate(ns):
    b=open(f'out/{n}.glb','rb').read(); l=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+l]); bi=20+l+8
    for m in j.get('images',[])[:1]:
        v=j['bufferViews'][m['bufferView']]; a=bi+v.get('byteOffset',0); t=Image.open(io.BytesIO(b[a:a+v['byteLength']])).convert('RGB').resize((T-4,T-4)); im.paste(t,((i%c)*T+2,(i//c)*(T+18)+18))
    d.text(((i%c)*T+4,(i//c)*(T+18)+3),n,fill=(255,255,255))
im.save(o)

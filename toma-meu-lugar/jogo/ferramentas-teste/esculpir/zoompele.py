import sys,json,struct,io
from PIL import Image,ImageDraw
im=Image.new('RGB',(4*400,((len(sys.argv)-3)//4+1)*416)); d=ImageDraw.Draw(im)
for i,a in enumerate(sys.argv[2:]):
    b=open(f'vivo/p/{a}.glb','rb').read(); l=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+l]); v=j['bufferViews'][j['images'][0]['bufferView']]; o=20+l+8+v.get('byteOffset',0)
    im.paste(Image.open(io.BytesIO(b[o:o+v['byteLength']])).convert('RGB').resize((400,400)),(i%4*400,i//4*416+16)); d.text((i%4*400+4,i//4*416+2),a,fill='white')
im.save(sys.argv[1])

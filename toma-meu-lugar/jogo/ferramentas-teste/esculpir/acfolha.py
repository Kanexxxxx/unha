import json,subprocess,os,sys
from PIL import Image
n=sys.argv[2:]; items=[];views={}
for i,k in enumerate(n):
    x=i*8.; items.append(['../mesh/out/ac_%s.glb'%k,x,0,0]); views['a%d'%i]=[x-1.6,2.6,-5.2,x,.4,0,36]
R=os.path.abspath('../render'); subprocess.run(['node','shootglb.js',json.dumps(items),json.dumps(views),'shots4','420','420'],cwd=R,check=True)
o=Image.new('RGB',(420*5,840))
for i in range(len(n)): o.paste(Image.open(R+'/shots4/a%d.png'%i),((i%5)*420,(i//5)*420))
o.save(sys.argv[1])

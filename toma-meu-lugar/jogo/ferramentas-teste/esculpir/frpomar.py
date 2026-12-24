import sys,json,subprocess
from PIL import Image
o,cols,*ns=sys.argv[1:]; cols=int(cols); L=[]; views={}
for i,n in enumerate(ns): L.append(['../mesh/out/ach_%s.glb'%n,i*12,0,0]); views['fr%d'%i]=[i*12+1.0,2.1,-4.6,i*12,1.05,0,34]
subprocess.run(['node','shootglb.js',json.dumps(L),json.dumps(views),'shots4','420','420'],cwd='../render',check=True)
r=-(-len(ns)//cols); im=Image.new('RGB',(420*cols,420*r))
for i in range(len(ns)): im.paste(Image.open('../render/shots4/fr%d.png'%i),(420*(i%cols),420*(i//cols)))
im.save(o)

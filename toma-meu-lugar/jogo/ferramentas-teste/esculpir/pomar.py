# pomar.py saida cols nomes... : cada árvore na sua foto (de pé, câmera na altura de quem olha)
import sys,json,subprocess
from PIL import Image
o,cols,*ns=sys.argv[1:]; cols=int(cols); L=[]; views={}
for i,n in enumerate(ns):
    b=json.load(open('out/info_ilha_%s.json'%n))['ilha_'+n]; h=b['max'][1]; x=i*40; L.append(['../mesh/out/ilha_%s.glb'%n,x,0,0]); d=max(h,(b['max'][0]-b['min'][0])*.95)*1.5
    views['pm%d'%i]=[x+d*.35,h*.42,-d,x,h*.5,0,42]
subprocess.run(['node','shootglb.js',json.dumps(L),json.dumps(views),'shots4','700','700'],cwd='../render',check=True)
r=-(-len(ns)//cols); im=Image.new('RGB',(700*cols,700*r))
for i in range(len(ns)): im.paste(Image.open('../render/shots4/pm%d.png'%i),(700*(i%cols),700*(i//cols)))
im.save(o)

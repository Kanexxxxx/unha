# foto das duas rodas montadas (pé + disco + cabeça), de frente e de lado
import json,subprocess,os,sys
from PIL import Image
tem=lambda n: os.path.exists('out/ilha_%s.glb'%n)
L=[];q=1.1
def poe(ns,x,dy):
    for n,y,z in ns:
        if tem(n): L.append(['../mesh/out/ilha_%s.glb'%n,x,y,z])
poe([('tachope',0,0),('tachobico',0,0),('tacho',1.0,-.35)],0,0); poe([('boipe',0,0),('boicabeca',0,0),('boidisco',1.0,-.1)],20,0)
V={'ra':[1.5,6,-17,0,5.8,0,42],'rb':[24,6.5,-18,20,6,0,44],'rc':[3,10.6,-6,0,9.8,0,40],'rd':[23,11,-7.5,20,10.3,0,46]}
subprocess.run(['node','shootglb.js',json.dumps(L),json.dumps(V),'shots4','760','760'],cwd='../render',check=True)
im=Image.new('RGB',(1520,1520)); [im.paste(Image.open('../render/shots4/%s.png'%n),(760*(i%2),760*(i//2))) for i,n in enumerate(V)]; im.save(sys.argv[1])

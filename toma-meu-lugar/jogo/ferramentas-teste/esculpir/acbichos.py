import json,subprocess,os,sys,glob
from PIL import Image,ImageDraw
O=json.load(open('cabecas_final.json')); ks=sorted(O); sel=sys.argv[2:] or ks
hats=['palha','coroa','bone','cangaceiro','panela','laco','flor','antena']
SINK={'palha':.30,'coroa':.42,'bone':.42,'cangaceiro':.36,'panela':.40,'laco':.1,'flor':.12,'antena':.12}
WID={'palha':1,'coroa':.95,'bone':1,'cangaceiro':1,'panela':.98,'laco':.62,'flor':.72,'antena':.8}
items=[];views={}
for i,k in enumerate(sel):
    o=O[k]; x=i*14.
    for f in glob.glob('out/%s.glb'%k)+glob.glob('out/%s__*.glb'%k): items.append(['../mesh/'+f,x,0,0])
    h=hats[i%len(hats)]; s=o['r']*WID[h]; t=o['top']
    items.append(['../mesh/out/ac_%s.glb'%h,x+t[0],t[2],0,t[1]-SINK[h]*o['r'],s])
    e=o['eye']; g=o['gap']/.56; items.append(['../mesh/out/ac_oculos.glb',x+e[0],e[2]-.2*1,0,e[1],g])
    views['b%d'%i]=[x-3.2,5.2,-11.5,x,3.1,0,38]
R=os.path.abspath('../render'); subprocess.run(['node','shootglb.js',json.dumps(items),json.dumps(views),'shots4','300','300'],cwd=R,check=True)
n=len(sel); o=Image.new('RGB',(300*7,300*((n+6)//7)))
for i in range(n):
    im=Image.open(R+'/shots4/b%d.png'%i).convert('RGB'); ImageDraw.Draw(im).text((8,8),sel[i],fill=(20,20,20)); o.paste(im,((i%7)*300,(i//7)*300))
o.save(sys.argv[1])

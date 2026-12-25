# ver8.sh saida ids… : esculpe os rascunhos da leva e fotografa frente, perfil e costas
S=/tmp/claude-0/s/139897283381/scratchpad; o=$1; shift; cd $S/mesh; export OPENBLAS_NUM_THREADS=1
for n in $@; do (timeout 100 python3 chars8.py $n > /tmp/c8_$n.txt 2>&1 || tail -3 /tmp/c8_$n.txt) & done; wait
cd $S/render; python3 - $o $@ <<'P'
import sys,glob,json,subprocess
from PIL import Image
o,*ids=sys.argv[1:]; I=[];V={}
for i,n in enumerate(ids):
    x=i*40
    for f in sorted(glob.glob(f'../mesh/rasc/{n}.glb')+glob.glob(f'../mesh/rasc/{n}__*.glb')): I.append([f,x,0,0])
    h,d=2.8,11.5
    V[n+'_f']=[x-d*.35,h+d*.12,-d*.92,x,h,0,38]; V[n+'_l']=[x+d*.95,h+d*.15,-d*.2,x,h,0,38]; V[n+'_c']=[x+d*.6,h+d*.5,d*.65,x,h,0,38]
print(subprocess.run(['node','shootglb.js',json.dumps(I),json.dumps(V),'n8','640','640'],capture_output=True,text=True,timeout=100).stdout[-200:])
W=Image.new('RGB',(640*len(ids),1920))
for i,n in enumerate(ids):
    for k,s in enumerate('flc'): W.paste(Image.open(f'n8/{n}_{s}.png').convert('RGB'),(i*640,k*640))
W.save(o)
P

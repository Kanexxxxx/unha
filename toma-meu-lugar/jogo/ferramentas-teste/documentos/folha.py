import sys
from PIL import Image
c=int(sys.argv[2]); q=sys.argv[3:]; W=Image.new('RGB',(c*430,-(-len(q)//c)*404),'#6a8a5a')
for i,n in enumerate(q): im=Image.open(f'prova/doc_{n}.png').convert('RGBA').resize((426,400),Image.LANCZOS); W.paste(im,((i%c)*430,(i//c)*404),im)
W.save(sys.argv[1])

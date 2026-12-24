import sys
from PIL import Image
o=sys.argv[1]; c=int(sys.argv[2]); ids=sys.argv[3:]
w=1640//c; h=w//2
W=Image.new('RGB',(c*w,-(-len(ids)//c)*h))
for i,n in enumerate(ids): W.paste(Image.open(f'prova/{n}.png').convert('RGB').resize((w,h)),(i%c*w,i//c*h))
W.save(o)

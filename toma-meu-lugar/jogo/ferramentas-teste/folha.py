# python3 folha.py saida.png cols nome1 nome2 ... (p_<nome>.png, 844x390)
import sys
from PIL import Image
out,cols,q=sys.argv[1],int(sys.argv[2]),sys.argv[3:]
o=Image.new('RGB',(cols*850,-(-len(q)//cols)*396))
for i,n in enumerate(q): o.paste(Image.open(f'p_{n}.png').convert('RGB').resize((844,390)),((i%cols)*850,(i//cols)*396))
o.save(out)

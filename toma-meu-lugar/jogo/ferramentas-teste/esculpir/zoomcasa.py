# zoomcasa.py saida nome:x0:y0:x1:y1 (fração 0..1) …
import sys, trimesh, io
from PIL import Image
o,*L=sys.argv[1:]; W=Image.new('RGB',(600*len(L),600))
for i,l in enumerate(L):
    n,*b=l.split(':'); b=[float(v) for v in b]; s=trimesh.load('out/'+n+'.glb'); g=list(s.geometry.values())[0] if hasattr(s,'geometry') else s; t=g.visual.material.baseColorTexture.convert('RGB'); w,h=t.size
    W.paste(t.crop((int(b[0]*w),int(b[1]*h),int(b[2]*w),int(b[3]*h))).resize((600,600),Image.LANCZOS),(i*600,0))
W.save(o)

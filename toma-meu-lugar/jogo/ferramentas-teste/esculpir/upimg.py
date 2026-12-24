# Envia out/<nome>.png como imagem e guarda em ids_img.json. Uso: python3 upimg.py fx_coracao ...
import json, os, sys
D=os.environ.get('D','out/'); nomes=sys.argv[1:]; sys.argv=['x','--']; assert nomes, 'diga quais imagens'
src=open('upload.py').read(); assert src.count("\nnames = [")==1; exec(src.split("\nnames = [")[0]); names=nomes  # so o send(), nunca o envio geral
P='ids_img.json'; im=json.load(open(P)) if os.path.exists(P) else {}
import concurrent.futures as cf
def one(n):
    if n in im: return
    i=send((D+'%s.png')%n,'Image','SNN_'+n,'image/png'); print(n,i,flush=True)
    if i: im[n]=i
with cf.ThreadPoolExecutor(4) as ex: list(ex.map(one,names))
json.dump(im,open(P,'w'),indent=1)

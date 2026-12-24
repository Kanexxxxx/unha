# Sobe áudio (out/<nome>.ogg) uma vez só, guarda em ids_som.json. Uso: python3 upsom.py fita1 ...
import json,os,sys
names=sys.argv[1:]; assert names, "diga qual fita"; sys.argv=['x','--']; os.chdir('../mesh'); src=open("upload.py").read(); assert src.count("\nnames = [")==1; src=src.split("\nnames = [")[0]; exec(src); os.chdir('../som')
P='ids_som.json'; im=json.load(open(P)) if os.path.exists(P) else {}
for n in names:
    if n in im: print('já subiu',n); continue
    i=send('out/%s.ogg'%n,'Audio','SNN_'+n,'audio/ogg'); print(n,i,flush=True)
    if i: im[n]=i; json.dump(im,open(P,'w'),indent=1)
    else: break

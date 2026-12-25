# sobe as capas com uso aberto (o ícone do jogo exige) e guarda os números em ids_img.json. python3 upcapa.py nomes…
import sys,json,os
N=sys.argv[1:]; ok=set(open('revisadas.txt').read().split()); assert N and not set(N)-ok,'olhe antes'
if os.path.exists('../ENVIO_TRAVADO'): sys.exit('TRAVADO')
sys.argv=['x']+N; src=open('upload.py').read(); src=src.replace('"creationContext": {"creator": {"userId": USER}}','"creationContext": {"creator": {"userId": USER}, "assetPrivacy": "openUse"}'); exec(src.split("\nnames = [")[0])
P='ids_img.json'; im=json.load(open(P))
for n in N:
    if n in im: continue
    i=send('out/%s.png'%n,'Image','SNN_'+n,'image/png'); print(n,i)
    if i: im[n]=i; json.dump(im,open(P,'w'),indent=1)

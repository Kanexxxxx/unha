# Folhas de figurinhas: 36 bichos por folha de 1024 (6 x 6, 168 px). Uso: python3 retratos_album.py folhas | luau
# "folhas" monta out/album_N.png a partir de render/docs/b/<id>.png; depois de olhar e enviar (upimg.py), "luau" escreve shared/Retratos.luau.
import sys,json,os
from PIL import Image,ImageFilter
sys.path.insert(0,'.'); import base4,lista
ids=sorted(lista.T); T=168; N=6; V=os.environ.get('V','3'); nome=lambda f:'album%s_%d'%(V,f+1)
if sys.argv[1]=='folhas':
    for f in range(-(-len(ids)//36)):
        W=Image.new('RGBA',(1024,1024))
        for k,i in enumerate(ids[f*36:f*36+36]):
            m=Image.open('../render/docs/b/%s.png'%i).convert('RGBA'); m=m.crop(m.getbbox()); e=min(160/m.width,160/m.height)
            m=m.resize((round(m.width*e),round(m.height*e)),Image.LANCZOS); a=m.getchannel('A'); m=m.filter(ImageFilter.UnsharpMask(1.1,70,2)); m.putalpha(a)
            W.alpha_composite(m,(k%N*T+(T-m.width)//2,k//N*T+T-4-m.height))
        W.save('out/%s.png'%nome(f)); print(nome(f))
else:
    im=json.load(open('ids_img.json')); F=['"rbxassetid://%s"'%im[nome(f)] for f in range(-(-len(ids)//36))]
    L=['--!strict','-- GERADO por ferramentas-teste/esculpir/retratos_album.py. Retrato de cada bicho, 36 por folha (6 x 6, 168 px).','-- Uma imagem só no lugar de dezenas de quadros 3D: o álbum abre na hora no celular.','local FOLHAS = { %s }'%', '.join(F),'local LADO = %d'%T,'local ONDE: { [string]: { number } } = {']
    L+=['\t%s = { %d, %d, %d },'%(i,k//36+1,k%36%N*T,k%36//N*T) for k,i in enumerate(ids)]
    L+=['}','','local Retratos = {}','-- põe o retrato num ImageLabel; devolve false se o bicho ainda não tem retrato','function Retratos.poe(l: ImageLabel | ImageButton, id: string): boolean','\tlocal q = ONDE[id]','\tif not q then','\t\treturn false','\tend','\tl.Image = FOLHAS[q[1]]','\tl.ImageRectOffset = Vector2.new(q[2], q[3])','\tl.ImageRectSize = Vector2.new(LADO, LADO)','\treturn true','end','','return Retratos','']
    open('/home/user/unha/toma-meu-lugar/jogo/src/shared/Retratos.luau','w').write('\n'.join(L))

import sys
from PIL import Image, ImageDraw, ImageFont
S='/tmp/claude-0/s/139897283381/scratchpad/render/'
import glob
F=[x for x in glob.glob('/usr/share/fonts/**/*.ttf',recursive=True) if 'Bold' in x and 'Mono' not in x and 'Oblique' not in x][0]
def folha(itens,cols,saida,w=800,h=466):
    r=-(-len(itens)//cols); c=Image.new('RGB',(cols*w+(cols+1)*14,r*(h+14)+14),'#221d2c'); d=ImageDraw.Draw(c); f=ImageFont.truetype(F,30)
    for i,(p,q,n) in enumerate(itens):
        im=Image.open(S+p).convert('RGB')
        if q is not None: im=im.crop((0,583*q,1000,583*q+583))
        im=im.resize((w,int(im.height*w/im.width)),Image.LANCZOS).crop((0,0,w,h)); x,y=14+(i%cols)*(w+14),14+(i//cols)*(h+14); c.paste(im,(x,y)); tw=d.textlength(n,font=f); d.rectangle((x,y+h-50,x+tw+32,y+h),fill='#221d2c'); d.text((x+16,y+h-44),n,font=f,fill='#ffe9b8')
    c.save(S+saida,quality=90)
if sys.argv[1]=='m': folha([('_m1.png',0,'Orelhão Choco'),('_m2.png',1,'Pinguim da Batatinha'),('_m3.png',1,'Galinhossauro'),('_m4.png',0,'Chaleira Nervosa'),('_m5.png',1,'Tampa Voadora'),('_m6.png',1,'Jacaré Escorregador'),('_m7.png',1,'Pau de Sebo'),('_gr.png',1,'Gruta do Eco'),('_gr2.png',0,'Dentro da gruta: o salão'),('_gr2.png',1,'Dentro da gruta: um dos túneis')],2,'lugares_estranhos.jpg')
else: folha([('shots4/ch_dorme_a.png',None,'De dia ele dorme'),('shots4/ch_pisa_a.png',None,'Pisão'),('shots4/ch_joga_a.png',None,'Joga caixa'),('shots4/ch_soco_a.png',None,'Leva soco'),('shots4/ch_fim_a.png',None,'Perdeu: vira caixa de novo'),('shots4/ch_copo_a.png',None,'Em qual caixa ele está?')],2,'chefe.jpg')

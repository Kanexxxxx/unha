from PIL import Image
W=Image.new('RGB',(1720,1040),(70,90,110))
for n,p in (('ab_porta',(0,0)),('ab_parede',(520,0)),('ab_olho',(520,520)),('ab_chave',(520,840)),('ab_dente1',(1040,0)),('ab_dente2',(1330,380))):
    i=Image.open(f'out/{n}.png').convert('RGBA'); W.paste(i,p,i)
W.save('/tmp/abp.png')
